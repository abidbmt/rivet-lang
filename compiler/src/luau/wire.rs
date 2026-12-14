//! A remote's values packed into one buffer by their shape, and read back.
//!
//! Each side writes `rivet_pack.<remote>`, which packs the values it sends,
//! and `rivet_unpack.<remote>`, which reads what the other side sent. A
//! server reads what a client sent as a cheat may have written it: every read
//! is bounded, every value checked as Rivet checks it, and any misfit drops
//! the call. A client takes what the server sent as it is.
//!
//! The format, in order of the values and of each struct's fields:
//! - int: zigzag, then 7 bits a byte, low first, the high bit on all but the
//!   last. Past 2^52 either way, eight bytes `0x80`, then the f64.
//! - number: f64. bool: one byte, 0 or 1. An enum without values: its case's
//!   index from 0, one byte (two past 256 cases).
//! - string: its length in bytes as a count, then its bytes.
//! - Vector3, Vector2, Color3: their numbers as f32, which Roblox keeps them
//!   in. CFrame: its twelve components as f32.
//! - An enum with values: its case, as above, then that case's values.
//! - optional: one byte, 0 for nil or 1, then the value.
//! - list: a count, then the items. map: a count, then each key and value.
//!   A client sends at most `ITEM_CAP` items in each, unless `@limit` names
//!   the value.
//! - Instances, Roblox enums and other Roblox values: nothing in the buffer.
//!   They go in a table beside it, in order, as Roblox sends them.

use super::{Writer, field_access, is_luau_name};
use crate::typed::{EnumId, FnId, Remote, StructId};
use crate::types::{Ty, TypeId};

/// How a value of a type is packed.
#[derive(Clone)]
enum Shape {
    Int,
    Number,
    Bool,
    /// A string, with the most characters a client may send in it.
    Str(u32),
    /// An enum without values, kept in Luau as its case's name.
    Case(EnumId),
    /// An enum whose cases hold values, kept in Luau as a table: the case's
    /// name, then its values.
    Cases(EnumId),
    Vector3,
    Vector2,
    Color3,
    CFrame,
    /// A value Roblox sends itself, in the table beside the buffer.
    Beside(TypeId),
    Opt(Box<Shape>),
    /// A list, with the most items a client may send in it.
    List(Box<Shape>, u32),
    /// A map, with the most items a client may send in it.
    Map(Box<Shape>, Box<Shape>, u32),
    Struct(StructId),
}

/// A case's index, name, and each value's name and shape.
type CaseShapes = (u32, String, Vec<(String, Shape)>);

/// Lines of Luau, with their own indent.
struct Gen<'w, 'a> {
    w: &'w Writer<'a>,
    lines: Vec<String>,
    depth: usize,
    fresh: u32,
    /// Reading what a client sent: bound every read and check every value.
    guarded: bool,
    /// Nothing is packed yet, so the buffer has its first room.
    first: bool,
    /// The values take the same bytes every call, in a buffer of their own.
    fixed: bool,
    /// Where the values start: 2 for an `@latest` remote, whose first two
    /// bytes number the call.
    start: u32,
}

/// The bytes the buffer a remote packs into starts with (runtime.rs, WIRE).
const FIRST_ROOM: u32 = 256;

impl Gen<'_, '_> {
    fn line(&mut self, text: &str) {
        self.lines
            .push(format!("{}{text}", "\t".repeat(self.depth)));
    }

    fn name(&mut self, base: &str) -> String {
        self.fresh += 1;
        format!("{base}{}", self.fresh)
    }

    fn fail(&mut self, test: &str) {
        self.line(&format!("if {test} then"));
        self.depth += 1;
        self.line("return false");
        self.depth -= 1;
        self.line("end");
    }

    /// The most bytes a value of this shape takes, when that is known.
    fn most(&self, s: &Shape) -> Option<u32> {
        match s {
            Shape::Int => Some(16),
            Shape::Number => Some(8),
            Shape::Bool => Some(1),
            Shape::Case(e) => Some(self.case_width(*e)),
            Shape::Vector3 | Shape::Color3 => Some(12),
            Shape::Vector2 => Some(8),
            Shape::CFrame => Some(48),
            Shape::Beside(_) => Some(0),
            Shape::Opt(t) => self.most(t).map(|m| m + 1),
            Shape::Str(_) | Shape::List(..) | Shape::Map(..) => None,
            Shape::Struct(s) => {
                let mut sum = 0;
                for (_, t, _) in &self.w.p.structs[*s as usize].fields {
                    sum += self.most(&self.w.wire_shape(*t, None))?;
                }
                Some(sum)
            }
            Shape::Cases(e) => {
                let mut widest = 0;
                for case in self.w.case_shapes(*e) {
                    let mut sum = 0;
                    for (_, t) in &case {
                        sum += self.most(t)?;
                    }
                    widest = widest.max(sum);
                }
                Some(self.case_width(*e) + widest)
            }
        }
    }

    /// The bytes a value of this shape always takes, when they never vary.
    fn exact(&self, s: &Shape) -> Option<u32> {
        match s {
            Shape::Int
            | Shape::Opt(_)
            | Shape::Str(_)
            | Shape::List(..)
            | Shape::Map(..)
            | Shape::Cases(_) => None,
            Shape::Struct(st) => {
                let mut sum = 0;
                for (_, t, _) in &self.w.p.structs[*st as usize].fields {
                    sum += self.exact(&self.w.wire_shape(*t, None))?;
                }
                Some(sum)
            }
            _ => self.most(s),
        }
    }

    fn case_width(&self, e: EnumId) -> u32 {
        if self.w.p.enums[e as usize].cases.len() <= 256 {
            1
        } else {
            2
        }
    }

    fn room(&mut self, n: u32) {
        let first = std::mem::replace(&mut self.first, false);
        if n > 0 && !self.fixed && !(first && self.start + n <= FIRST_ROOM) {
            self.line(&format!("if at + {n} > room then"));
            self.depth += 1;
            self.line(&format!("grow(at + {n})"));
            self.depth -= 1;
            self.line("end");
        }
    }

    /// Packs values in order: each run of values whose size is known asks
    /// for room once.
    fn pack_all(&mut self, items: &[(String, Shape)]) {
        let mut i = 0;
        while i < items.len() {
            let mut j = i;
            let mut sum = 0;
            while j < items.len()
                && let Some(m) = self.most(&items[j].1)
            {
                sum += m;
                j += 1;
            }
            if j > i {
                self.room(sum);
                for (v, s) in &items[i..j] {
                    self.pack_known(v, s);
                }
                i = j;
            } else {
                let (v, s) = &items[i];
                self.pack_grown(v, s);
                self.first = false;
                i += 1;
            }
        }
    }

    /// A value whose most bytes are known, with room for them already.
    fn pack_known(&mut self, v: &str, s: &Shape) {
        match s {
            Shape::Int => self.line(&format!("at = int(at, {v})")),
            Shape::Number => {
                self.line(&format!("buffer.writef64(out, at, {v})"));
                self.line("at += 8");
            }
            Shape::Bool => {
                self.line(&format!("buffer.writeu8(out, at, if {v} then 1 else 0)"));
                self.line("at += 1");
            }
            Shape::Case(e) => self.write_case(*e, v),
            Shape::Cases(e) => {
                let c = self.name("c");
                self.line(&format!("local {c} = {v}[1]"));
                self.write_case(*e, &c);
                self.each_case(*e, v, &c, |g, items| {
                    for (f, t) in items {
                        g.pack_known(f, t);
                    }
                });
            }
            Shape::Vector3 | Shape::Vector2 | Shape::Color3 => {
                let parts: &[&str] = match s {
                    Shape::Vector3 => &["X", "Y", "Z"],
                    Shape::Vector2 => &["X", "Y"],
                    _ => &["R", "G", "B"],
                };
                for (k, p) in parts.iter().enumerate() {
                    self.line(&format!("buffer.writef32(out, at + {}, {v}.{p})", k * 4));
                }
                self.line(&format!("at += {}", parts.len() * 4));
            }
            Shape::CFrame => {
                let c: Vec<String> = (0..12).map(|_| self.name("c")).collect();
                self.line("do");
                self.depth += 1;
                self.line(&format!("local {} = {v}:GetComponents()", c.join(", ")));
                for (k, n) in c.iter().enumerate() {
                    self.line(&format!("buffer.writef32(out, at + {}, {n})", k * 4));
                }
                self.depth -= 1;
                self.line("end");
                self.line("at += 48");
            }
            Shape::Beside(_) => {
                self.line("xn += 1");
                self.line(&format!("x[xn] = {v}"));
            }
            Shape::Opt(t) => {
                self.line(&format!("if {v} == nil then"));
                self.depth += 1;
                self.line("buffer.writeu8(out, at, 0)");
                self.line("at += 1");
                self.depth -= 1;
                self.line("else");
                self.depth += 1;
                self.line("buffer.writeu8(out, at, 1)");
                self.line("at += 1");
                self.pack_known(v, t);
                self.depth -= 1;
                self.line("end");
            }
            Shape::Struct(st) => {
                let items = self.fields(v, *st);
                for (f, t) in &items {
                    self.pack_known(f, t);
                }
            }
            Shape::Str(_) | Shape::List(..) | Shape::Map(..) => unreachable!(),
        }
    }

    /// An enum's case, by its name in `v`, as its index.
    fn write_case(&mut self, e: EnumId, v: &str) {
        let name = &self.w.p.enums[e as usize].name;
        if self.case_width(e) == 1 {
            self.line(&format!("buffer.writeu8(out, at, cases_{name}[{v}])"));
            self.line("at += 1");
        } else {
            self.line(&format!("buffer.writeu16(out, at, cases_{name}[{v}])"));
            self.line("at += 2");
        }
    }

    /// An `if` chain over the cases of `e` that hold values, by the case's
    /// name in `c`: each runs `each` with the values of `v`, in order.
    fn each_case(
        &mut self,
        e: EnumId,
        v: &str,
        c: &str,
        mut each: impl FnMut(&mut Self, &[(String, Shape)]),
    ) {
        let cases: Vec<(String, Vec<(String, Shape)>)> = self.w.p.enums[e as usize]
            .cases
            .iter()
            .map(|case| case.name.clone())
            .zip(self.w.case_shapes(e))
            .filter(|(_, fields)| !fields.is_empty())
            .collect();
        for (i, (name, fields)) in cases.iter().enumerate() {
            let word = if i == 0 { "if" } else { "elseif" };
            self.line(&format!("{word} {c} == \"{name}\" then"));
            self.depth += 1;
            let items: Vec<(String, Shape)> = fields
                .iter()
                .enumerate()
                .map(|(k, (_, t))| (format!("{v}[{}]", k + 2), t.clone()))
                .collect();
            each(self, &items);
            self.depth -= 1;
        }
        if !cases.is_empty() {
            self.line("end");
        }
    }

    /// A value that may take any number of bytes: it asks for its own room.
    fn pack_grown(&mut self, v: &str, s: &Shape) {
        match s {
            Shape::Str(_) => self.line(&format!("at = str(at, {v})")),
            Shape::Opt(t) => {
                self.room(1);
                self.line(&format!("if {v} == nil then"));
                self.depth += 1;
                self.line("buffer.writeu8(out, at, 0)");
                self.line("at += 1");
                self.depth -= 1;
                self.line("else");
                self.depth += 1;
                self.line("buffer.writeu8(out, at, 1)");
                self.line("at += 1");
                self.pack_all(&[(v.to_string(), (**t).clone())]);
                self.depth -= 1;
                self.line("end");
            }
            Shape::Cases(e) => {
                let c = self.name("c");
                self.line(&format!("local {c} = {v}[1]"));
                self.room(self.case_width(*e));
                self.write_case(*e, &c);
                self.each_case(*e, v, &c, |g, items| g.pack_all(items));
            }
            Shape::List(t, _) => {
                let (l, i, item) = (self.name("l"), self.name("i"), self.name("v"));
                self.line(&format!("local {l} = {v}"));
                self.room(8);
                self.line(&format!("at = uint(at, #{l})"));
                self.line(&format!("for {i} = 1, #{l} do"));
                self.depth += 1;
                self.line(&format!("local {item} = {l}[{i}]"));
                self.pack_all(&[(item, (**t).clone())]);
                self.depth -= 1;
                self.line("end");
            }
            Shape::Map(k, t, _) => {
                let (m, n, key, val) = (
                    self.name("m"),
                    self.name("n"),
                    self.name("k"),
                    self.name("v"),
                );
                self.line(&format!("local {m}, {n} = {v}, 0"));
                self.line(&format!("for _ in {m} do"));
                self.line(&format!("\t{n} += 1"));
                self.line("end");
                self.room(8);
                self.line(&format!("at = uint(at, {n})"));
                self.line(&format!("for {key}, {val} in {m} do"));
                self.depth += 1;
                self.pack_all(&[(key, (**k).clone()), (val, (**t).clone())]);
                self.depth -= 1;
                self.line("end");
            }
            Shape::Struct(st) => {
                let items = self.fields(v, *st);
                self.pack_all(&items);
            }
            _ => unreachable!(),
        }
    }

    /// A struct's fields, in the order written, read from `v`.
    fn fields(&self, v: &str, s: StructId) -> Vec<(String, Shape)> {
        self.w.p.structs[s as usize]
            .fields
            .iter()
            .map(|(n, t, _)| {
                (
                    format!("{v}{}", field_access(n)),
                    self.w.wire_shape(*t, None),
                )
            })
            .collect()
    }

    /// Room for `n` bytes to read at `at`, when reading a client's buffer.
    fn bound(&mut self, n: u32) {
        if self.guarded && !self.fixed {
            self.fail(&format!("at + {n} > len"));
        }
    }

    /// Reads an enum's case into a new local `v`, as its name.
    fn read_case(&mut self, e: EnumId, v: &str) {
        let name = self.w.p.enums[e as usize].name.clone();
        let width = self.case_width(e);
        self.bound(width);
        let read = if width == 1 { "readu8" } else { "readu16" };
        self.line(&format!(
            "local {v} = names_{name}[buffer.{read}(b, at) + 1]"
        ));
        self.line(&format!("at += {width}"));
        if self.guarded {
            self.fail(&format!("{v} == nil"));
        }
    }

    /// Reads one value into a new local `v`.
    fn unpack(&mut self, v: &str, s: &Shape) {
        match s {
            Shape::Int => {
                self.line(&format!("local {v}"));
                self.line(&format!("{v}, at = readint(b, at, len)"));
                if self.guarded {
                    self.fail(&format!("{v} == nil"));
                }
            }
            Shape::Number => {
                self.bound(8);
                self.line(&format!("local {v} = buffer.readf64(b, at)"));
                self.line("at += 8");
                if self.guarded {
                    self.fail(&format!("{v} * 0 ~= 0"));
                }
            }
            Shape::Bool => {
                self.bound(1);
                if self.guarded {
                    let c = self.name("c");
                    self.line(&format!("local {c} = buffer.readu8(b, at)"));
                    self.fail(&format!("{c} > 1"));
                    self.line(&format!("local {v} = {c} == 1"));
                } else {
                    self.line(&format!("local {v} = buffer.readu8(b, at) == 1"));
                }
                self.line("at += 1");
            }
            Shape::Case(e) => self.read_case(*e, v),
            Shape::Cases(e) => {
                let c = self.name("c");
                self.read_case(*e, &c);
                self.line(&format!("local {v}"));
                let cases: Vec<CaseShapes> = self.w.p.enums[*e as usize]
                    .cases
                    .iter()
                    .enumerate()
                    .map(|(i, case)| (i as u32, case.name.clone()))
                    .zip(self.w.case_shapes(*e))
                    .map(|((i, n), f)| (i, n, f))
                    .collect();
                for (k, (i, name, fields)) in cases.iter().enumerate() {
                    if cases.len() == 1 {
                        self.line("do");
                    } else if k + 1 == cases.len() {
                        self.line("else");
                    } else {
                        let word = if k == 0 { "if" } else { "elseif" };
                        self.line(&format!("{word} {c} == \"{name}\" then"));
                    }
                    self.depth += 1;
                    if fields.is_empty() {
                        // A case with no values is the side's one table for
                        // it, when it has one, so `==` holds.
                        let made = match self.w.declared_cases.get(&(*e, *i)) {
                            Some(n) => n.clone(),
                            None => format!("{{\"{name}\"}}"),
                        };
                        self.line(&format!("{v} = {made}"));
                    } else {
                        let mut got = vec![format!("\"{name}\"")];
                        for (_, t) in fields {
                            let x = self.name("v");
                            self.unpack(&x, t);
                            got.push(x);
                        }
                        self.line(&format!("{v} = {{{}}}", got.join(", ")));
                    }
                    self.depth -= 1;
                }
                self.line("end");
            }
            Shape::Vector3 | Shape::Vector2 | Shape::Color3 | Shape::CFrame => {
                let (make, n, check) = match s {
                    Shape::Vector3 => (
                        "Vector3.new",
                        3,
                        Some(format!("({v}.X + {v}.Y + {v}.Z) * 0 ~= 0")),
                    ),
                    Shape::Vector2 => ("Vector2.new", 2, Some(format!("({v}.X + {v}.Y) * 0 ~= 0"))),
                    Shape::Color3 => (
                        "Color3.new",
                        3,
                        Some(format!("({v}.R + {v}.G + {v}.B) * 0 ~= 0")),
                    ),
                    _ => ("CFrame.new", 12, None),
                };
                self.bound(n * 4);
                let reads: Vec<String> = (0..n)
                    .map(|k| {
                        if k == 0 {
                            "buffer.readf32(b, at)".to_string()
                        } else {
                            format!("buffer.readf32(b, at + {})", k * 4)
                        }
                    })
                    .collect();
                if check.is_none() && self.guarded {
                    // A CFrame's twelve numbers are checked before it is made.
                    let cs: Vec<String> = (0..n).map(|_| self.name("c")).collect();
                    self.line(&format!("local {} = {}", cs.join(", "), reads.join(", ")));
                    self.fail(&format!("({}) * 0 ~= 0", cs.join(" + ")));
                    self.line(&format!("local {v} = {make}({})", cs.join(", ")));
                } else {
                    self.line(&format!("local {v} = {make}({})", reads.join(", ")));
                }
                self.line(&format!("at += {}", n * 4));
                if self.guarded
                    && let Some(c) = check
                {
                    self.fail(&c);
                }
            }
            Shape::Str(cap) => {
                let n = self.name("n");
                self.line(&format!("local {n}"));
                self.line(&format!("{n}, at = readuint(b, at, len)"));
                if self.guarded {
                    self.fail(&format!(
                        "{n} == nil or {n} > {} or at + {n} > len",
                        *cap as u64 * 4
                    ));
                }
                self.line(&format!("local {v} = buffer.readstring(b, at, {n})"));
                self.line(&format!("at += {n}"));
                if self.guarded {
                    self.fail(&format!("(utf8.len({v}) or {}) > {cap}", *cap as u64 + 1));
                }
            }
            Shape::Beside(t) => {
                self.line("xn += 1");
                self.line(&format!("local {v} = x[xn]"));
                if self.guarded {
                    let test = self.w.check(*t, v);
                    self.fail(&format!("not ({test})"));
                }
            }
            Shape::Opt(t) => {
                self.bound(1);
                let (tag, got) = (self.name("t"), self.name("v"));
                self.line(&format!("local {v}"));
                self.line(&format!("local {tag} = buffer.readu8(b, at)"));
                self.line("at += 1");
                self.line(&format!("if {tag} == 1 then"));
                self.depth += 1;
                self.unpack(&got, t);
                self.line(&format!("{v} = {got}"));
                self.depth -= 1;
                if self.guarded {
                    self.line(&format!("elseif {tag} ~= 0 then"));
                    self.depth += 1;
                    self.line("return false");
                    self.depth -= 1;
                }
                self.line("end");
            }
            Shape::List(t, cap) => {
                let (n, i, item) = (self.name("n"), self.name("i"), self.name("v"));
                self.line(&format!("local {n}"));
                self.line(&format!("{n}, at = readuint(b, at, len)"));
                if self.guarded {
                    self.fail(&format!("{n} == nil or {n} > {cap} or {n} > len - at"));
                }
                self.line(&format!("local {v} = table.create({n})"));
                self.line(&format!("for {i} = 1, {n} do"));
                self.depth += 1;
                self.unpack(&item, t);
                self.line(&format!("{v}[{i}] = {item}"));
                self.depth -= 1;
                self.line("end");
            }
            Shape::Map(k, t, cap) => {
                let (n, key, val) = (self.name("n"), self.name("k"), self.name("v"));
                self.line(&format!("local {n}"));
                self.line(&format!("{n}, at = readuint(b, at, len)"));
                if self.guarded {
                    self.fail(&format!("{n} == nil or {n} > {cap} or {n} > len - at"));
                }
                self.line(&format!("local {v} = {{}}"));
                self.line(&format!("for _ = 1, {n} do"));
                self.depth += 1;
                self.unpack(&key, k);
                self.unpack(&val, t);
                self.line(&format!("{v}[{key}] = {val}"));
                self.depth -= 1;
                self.line("end");
            }
            Shape::Struct(st) => {
                let def = &self.w.p.structs[*st as usize];
                let fields: Vec<(String, Shape)> = def
                    .fields
                    .iter()
                    .map(|(n, t, _)| (n.clone(), self.w.wire_shape(*t, None)))
                    .collect();
                self.line(&format!("local {v}"));
                self.line("do");
                self.depth += 1;
                let mut parts = Vec::new();
                for (n, t) in &fields {
                    let got = self.name("v");
                    self.unpack(&got, t);
                    if is_luau_name(n) {
                        parts.push(format!("{n} = {got}"));
                    } else {
                        parts.push(format!("[\"{n}\"] = {got}"));
                    }
                }
                self.line(&format!("{v} = {{{}}}", parts.join(", ")));
                self.depth -= 1;
                self.line("end");
            }
        }
    }
}

impl Writer<'_> {
    /// How a value of this type is packed. `cap` is `@limit`'s for it: the
    /// most characters of a string, or items of a list or map, a client may
    /// send in it. What it holds has the usual caps.
    fn wire_shape(&self, ty: TypeId, cap: Option<u32>) -> Shape {
        use crate::typed::{ITEM_CAP, STRING_CAP};
        match self.p.types.get(ty) {
            Ty::Int => Shape::Int,
            Ty::Number => Shape::Number,
            Ty::Bool => Shape::Bool,
            Ty::String => Shape::Str(cap.unwrap_or(STRING_CAP)),
            Ty::OwnEnum(e, _) if self.p.enums[*e as usize].has_data() => Shape::Cases(*e),
            Ty::OwnEnum(e, _) => Shape::Case(*e),
            Ty::Data(d) => match crate::roblox::api().datatypes[*d as usize].name.as_str() {
                "Vector3" => Shape::Vector3,
                "Vector2" => Shape::Vector2,
                "Color3" => Shape::Color3,
                "CFrame" => Shape::CFrame,
                _ => Shape::Beside(ty),
            },
            Ty::Optional(t) => Shape::Opt(Box::new(self.wire_shape(*t, cap))),
            Ty::List(t) => {
                Shape::List(Box::new(self.wire_shape(*t, None)), cap.unwrap_or(ITEM_CAP))
            }
            Ty::Map(k, v) => Shape::Map(
                Box::new(self.wire_shape(*k, None)),
                Box::new(self.wire_shape(*v, None)),
                cap.unwrap_or(ITEM_CAP),
            ),
            Ty::Struct(s, _) => Shape::Struct(*s),
            _ => Shape::Beside(ty),
        }
    }

    /// The shapes of each case's values, in order, case by case.
    fn case_shapes(&self, e: EnumId) -> Vec<Vec<(String, Shape)>> {
        self.p.enums[e as usize]
            .cases
            .iter()
            .map(|c| {
                c.fields
                    .iter()
                    .map(|(n, t)| (n.clone(), self.wire_shape(*t, None)))
                    .collect()
            })
            .collect()
    }

    /// The values a remote carries, past a server remote's player.
    pub(super) fn wire_values(&self, f: FnId) -> &[crate::typed::LocalId] {
        let func = &self.p.fns[f as usize];
        if func.remote == Remote::Server {
            &func.params[1..]
        } else {
            &func.params[..]
        }
    }

    /// Whether a value of the shape goes in the table beside the buffer.
    fn beside(&self, s: &Shape) -> bool {
        match s {
            Shape::Beside(_) => true,
            Shape::Opt(t) | Shape::List(t, _) => self.beside(t),
            Shape::Map(k, v, _) => self.beside(k) || self.beside(v),
            Shape::Struct(st) => self.p.structs[*st as usize]
                .fields
                .iter()
                .any(|(_, t, _)| self.beside(&self.wire_shape(*t, None))),
            Shape::Cases(e) => self
                .case_shapes(*e)
                .iter()
                .flatten()
                .any(|(_, t)| self.beside(t)),
            _ => false,
        }
    }

    fn enums_in(&self, s: &Shape, out: &mut Vec<EnumId>) {
        match s {
            Shape::Case(e) if !out.contains(e) => out.push(*e),
            Shape::Cases(e) if !out.contains(e) => {
                out.push(*e);
                for (_, t) in self.case_shapes(*e).iter().flatten() {
                    self.enums_in(t, out);
                }
            }
            Shape::Opt(t) | Shape::List(t, _) => self.enums_in(t, out),
            Shape::Map(k, v, _) => {
                self.enums_in(k, out);
                self.enums_in(v, out);
            }
            Shape::Struct(st) => {
                for (_, t, _) in &self.p.structs[*st as usize].fields {
                    self.enums_in(&self.wire_shape(*t, None), out);
                }
            }
            _ => {}
        }
    }

    /// Each value of the remote with its shape, and its cap as a string.
    fn remote_shapes(&self, f: FnId) -> Vec<Shape> {
        let func = &self.p.fns[f as usize];
        self.wire_values(f)
            .iter()
            .map(|&l| {
                let cap = func.caps.iter().find(|c| c.0 == l).map(|c| c.1);
                self.wire_shape(self.p.locals[l as usize].ty, cap)
            })
            .collect()
    }

    /// Whether packing a remote's values makes its calls smaller. Roblox
    /// sends an int as 8 bytes, an enum's case by its name, and a struct's
    /// keys and a list's types with every call; a number, string, bool,
    /// vector, color, CFrame, Instance or Roblox enum goes as tightly as a
    /// buffer would hold it, so a remote of only those is sent as it is.
    pub(super) fn packs(&self, f: FnId) -> bool {
        fn smaller(s: &Shape) -> bool {
            match s {
                Shape::Int
                | Shape::Case(_)
                | Shape::Cases(_)
                | Shape::List(..)
                | Shape::Map(..) => true,
                Shape::Struct(_) => true,
                Shape::Opt(t) => smaller(t),
                _ => false,
            }
        }
        self.p.fns[f as usize].latest || self.remote_shapes(f).iter().any(smaller)
    }

    /// The packing and reading of every remote that this side sends or hears
    /// and that packing makes smaller, in one block: `rivet_pack` and
    /// `rivet_unpack`.
    pub(super) fn wire(&mut self, remotes: &[FnId]) {
        let used: Vec<FnId> = remotes.iter().copied().filter(|&f| self.packs(f)).collect();
        if used.is_empty() {
            return;
        }
        let mut enums = Vec::new();
        for &f in &used {
            for s in self.remote_shapes(f) {
                self.enums_in(&s, &mut enums);
            }
        }
        self.line("local rivet_pack, rivet_unpack = {}, {}");
        self.line("do");
        self.indent += 1;
        self.lines(crate::runtime::WIRE);
        for &e in &enums {
            let def = &self.p.enums[e as usize];
            let mut to_index = String::new();
            let mut names = Vec::new();
            for (i, c) in def.cases.iter().enumerate() {
                if is_luau_name(&c.name) {
                    to_index.push_str(&format!("{} = {i}, ", c.name));
                } else {
                    to_index.push_str(&format!("[\"{}\"] = {i}, ", c.name));
                }
                names.push(format!("\"{}\"", c.name));
            }
            let to_index = to_index.trim_end_matches(", ");
            self.line(&format!("local cases_{} = {{{to_index}}}", def.name));
            self.line(&format!(
                "local names_{} = {{{}}}",
                def.name,
                names.join(", ")
            ));
        }
        for &f in &used {
            let func = &self.p.fns[f as usize];
            let sends =
                (func.remote == Remote::Client) == (self.side == crate::typed::Side::Server);
            let shapes = self.remote_shapes(f);
            let name = func.name.clone();
            let has_beside = shapes.iter().any(|s| self.beside(s));
            // A test on Roblox plays the players' clients on the server: it
            // packs what they send and reads what they hear there too.
            let ways: &[bool] = if self.play && self.side == crate::typed::Side::Server {
                &[true, false]
            } else if sends {
                &[true]
            } else {
                &[false]
            };
            for &sends in ways {
                let shapes = shapes.clone();
                let mut g = Gen {
                    w: self,
                    lines: Vec::new(),
                    depth: 0,
                    fresh: 0,
                    guarded: func.remote == Remote::Server,
                    first: true,
                    fixed: false,
                    start: if func.latest { 2 } else { 0 },
                };
                if sends {
                    let vs: Vec<String> = (1..=shapes.len()).map(|i| format!("a{i}")).collect();
                    g.line(&format!("function rivet_pack.{name}({})", vs.join(", ")));
                    g.depth += 1;
                    // Values of a size that never varies go straight into a
                    // buffer of that size; the rest into the shared one, copied
                    // out at the end.
                    let fixed: Option<u32> = shapes.iter().map(|s| g.exact(s)).sum();
                    g.fixed = fixed.is_some();
                    match fixed {
                        Some(n) => g.line(&format!(
                            "local out, at = buffer.create({}), {}",
                            n + g.start,
                            g.start
                        )),
                        None => g.line(&format!("local at = {}", g.start)),
                    }
                    if has_beside {
                        g.line("local x, xn = {}, 0");
                    }
                    let items: Vec<(String, Shape)> = vs.iter().cloned().zip(shapes).collect();
                    g.pack_all(&items);
                    let done = if g.fixed { "out" } else { "taken(at)" };
                    g.line(&if has_beside {
                        format!("return {done}, x")
                    } else {
                        format!("return {done}")
                    });
                    g.depth -= 1;
                    g.line("end");
                } else {
                    g.line(&format!("function rivet_unpack.{name}(b, x)"));
                    g.depth += 1;
                    if g.guarded {
                        g.fail("type(b) ~= \"buffer\"");
                        if has_beside {
                            g.fail("type(x) ~= \"table\"");
                        }
                    }
                    // Values of a size that never varies are checked against it
                    // once, not read by read.
                    let fixed: Option<u32> = shapes.iter().map(|s| g.exact(s)).sum();
                    g.fixed = fixed.is_some();
                    match fixed {
                        Some(n) => {
                            if g.guarded {
                                g.fail(&format!("buffer.len(b) ~= {}", n + g.start));
                            }
                            g.line(&format!("local at = {}", g.start));
                        }
                        None => g.line(&format!("local len, at = buffer.len(b), {}", g.start)),
                    }
                    if has_beside {
                        g.line("local xn = 0");
                    }
                    let vs: Vec<String> = (1..=shapes.len()).map(|i| format!("a{i}")).collect();
                    for (v, s) in vs.iter().zip(&shapes) {
                        g.unpack(v, s);
                    }
                    if g.guarded {
                        if !g.fixed {
                            g.fail("at ~= len");
                        }
                        g.line(&format!("return true, {}", vs.join(", ")));
                    } else {
                        g.line(&format!("return {}", vs.join(", ")));
                    }
                    g.depth -= 1;
                    g.line("end");
                }
                let lines = g.lines;
                for l in lines {
                    self.line(&l);
                }
            }
        }
        self.indent -= 1;
        self.line("end");
    }
}

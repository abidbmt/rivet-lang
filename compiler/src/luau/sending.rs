//! How a library writes a value into a message as what changed in it, and
//! reads it back: the functions of a `Sending[T]` (framework/sending.rivet),
//! written for each type a program makes one of.
//!
//! A value is written against another of its type that both sides hold, or
//! against the type's zero where they hold none: 0, `false`, an empty text or
//! list, `nil`, an enum's first case.
//!
//! - A struct: a bit for each field, in whole bytes, set where the field is
//!   sent differently, then each such field in order. A bool field is its
//!   bit alone.
//! - An int, and a number in steps (`@sent(nearest: ...)`): the difference,
//!   as a remote sends an int. A number of 2^22 steps or more is told from 0,
//!   since a Vector3 holds no more than 24 bits of it.
//! - Any other number: f64. A string, a Vector3, a Color3, a CFrame: whole,
//!   as a remote sends it. A CFrame in steps: its place as three such numbers,
//!   then its turn (`runtime::WIRE`, `frames`).
//! - An enum with values: its case, then the values as a struct's fields,
//!   against the other's when it is of the same case.
//! - An optional: 0 for `nil`, or 1 and the value.
//! - A list, a map: its count, then each item against the one in its place.

use super::wire::{INT_MOST, Rounded, Shape, Shapes, Step};
use super::{Writer, field_access, is_luau_name};
use crate::typed::EnumId;
use crate::types::{Ty, TypeId};

/// A struct's fields, or a case's values: how each is read, and its shape.
type Fields = Vec<(String, Shape)>;

/// What a function does for a case that holds values, by its place, its name
/// and its values.
type EachCase<'e, G> = dyn FnMut(&mut G, usize, &str, &[(String, Shape)]) + 'e;

/// Writes the functions of each shape once, those of what it holds first.
struct Gen<'w, 'a> {
    w: &'w Writer<'a>,
    lines: Vec<String>,
    depth: usize,
    fresh: u32,
    /// Each shape that has functions of its own, by its text (`key`): its
    /// place here is the number in their names.
    made: Vec<String>,
    /// The functions are fields of one table, since a Luau function holds no
    /// more than 200 locals.
    many: bool,
}

/// The most shapes whose functions are locals: each has at most seven names.
const FEW: usize = 24;

/// How many steps apart two numbers worked out on two machines may be, and
/// count as one: both began at rounded ones, and what follows from several of
/// them is off by more than a step.
const NEAR: f64 = 4.0;

/// The bits of a byte, by the field's place in it.
fn bit(i: usize) -> u32 {
    1 << (i % 8)
}

/// A shape as text: two that read the same are packed the same.
fn key(s: &Shape) -> String {
    match s {
        Shape::Int | Shape::Fixed(..) => "int".to_string(),
        Shape::Packed(_) => unreachable!("a field is sent on its own here"),
        Shape::Number => "number".to_string(),
        Shape::Nearest(what, step, turn) => {
            let what = match what {
                Rounded::Number => "number",
                Rounded::Vector3 => "Vector3",
                Rounded::Vector2 => "Vector2",
                Rounded::CFrame => "CFrame",
            };
            let turn = turn.map_or(String::new(), |t| t.in_one_of_a_turn());
            format!("{what}/{}/{turn}", step.in_one())
        }
        Shape::Bool => "bool".to_string(),
        Shape::Str(_) => "string".to_string(),
        Shape::Case(e) => format!("case {e}"),
        Shape::Cases(ty) | Shape::Struct(ty) | Shape::Beside(ty) => format!("type {ty:?}"),
        Shape::Vector3 => "Vector3".to_string(),
        Shape::Vector2 => "Vector2".to_string(),
        Shape::Color3 => "Color3".to_string(),
        Shape::CFrame => "CFrame".to_string(),
        Shape::Opt(t) => format!("{}?", key(t)),
        Shape::List(t, _) => format!("[{}]", key(t)),
        Shape::Map(k, v, _) => format!("[{}: {}]", key(k), key(v)),
    }
}

/// A field of a table written out, `name = value`.
fn entry(name: &str, value: &str) -> String {
    if is_luau_name(name) {
        format!("{name} = {value}")
    } else {
        format!("[\"{name}\"] = {value}")
    }
}

impl Gen<'_, '_> {
    fn line(&mut self, text: &str) {
        self.lines
            .push(format!("{}{text}", "\t".repeat(self.depth)));
    }

    /// The lines between `head` and `end`, a tab further in.
    fn block(&mut self, head: &str, inside: impl FnOnce(&mut Self)) {
        self.line(head);
        self.depth += 1;
        inside(self);
        self.depth -= 1;
        self.line("end");
    }

    fn name(&mut self, base: &str) -> String {
        self.fresh += 1;
        format!("{base}{}", self.fresh)
    }

    fn shapes(&self) -> Shapes<'_> {
        self.w.sent_shapes()
    }

    /// A struct's fields, or a case's values, as `made(value)` reads each.
    fn fields(&self, ty: TypeId) -> Fields {
        let fields = self.shapes().each_field(ty).into_iter();
        fields.map(|(n, s)| (field_access(&n), s)).collect()
    }

    fn cases(&self, ty: TypeId) -> Vec<(String, Fields)> {
        let e = self.shapes().enum_of(ty);
        let names = self.w.p.enums[e as usize].cases.iter();
        names
            .zip(self.shapes().case_shapes(ty))
            .map(|(case, values)| {
                let values = values.into_iter().enumerate();
                let values = values.map(|(i, (_, s))| (format!("[{}]", i + 2), s));
                (case.name.clone(), values.collect())
            })
            .collect()
    }

    /// Whether a shape has functions of its own.
    fn own(s: &Shape) -> bool {
        matches!(
            s,
            Shape::Struct(_) | Shape::Cases(_) | Shape::List(..) | Shape::Map(..)
        )
    }

    /// The name of a shape's function, `write3`.
    fn call(&self, what: &str, s: &Shape) -> String {
        let key = key(s);
        let i = self.made.iter().position(|k| *k == key);
        let i = i.expect("a shape's functions come before what holds it") + 1;
        format!("{}{what}{i}", if self.many { "f." } else { "" })
    }

    fn function(&mut self, what: &str, s: &Shape, args: &str, inside: impl FnOnce(&mut Self)) {
        let name = self.call(what, s);
        let word = if self.many { "" } else { "local " };
        self.block(&format!("@native {word}function {name}({args})"), inside);
    }

    /// The type's zero, as a value written out or a name of one.
    fn zero(&self, s: &Shape) -> String {
        match s {
            Shape::Int | Shape::Fixed(..) | Shape::Number | Shape::Case(_) => "0".to_string(),
            Shape::Nearest(Rounded::Number, ..) => "0".to_string(),
            Shape::Bool => "false".to_string(),
            Shape::Str(_) => "\"\"".to_string(),
            Shape::Vector3 | Shape::Nearest(Rounded::Vector3, ..) => "Vector3.zero".to_string(),
            Shape::Vector2 | Shape::Nearest(Rounded::Vector2, ..) => "Vector2.zero".to_string(),
            Shape::Color3 => "black".to_string(),
            Shape::CFrame | Shape::Nearest(Rounded::CFrame, ..) => "CFrame.identity".to_string(),
            Shape::Opt(_) => "nil".to_string(),
            Shape::Cases(ty) => {
                let first = &self.cases(*ty)[0].0;
                format!("{}{}", self.call("zero", s), field_access(first))
            }
            Shape::Struct(_) => self.call("zero", s),
            Shape::List(..) | Shape::Map(..) => "none".to_string(),
            Shape::Packed(_) | Shape::Beside(_) => unreachable!("not sent so"),
        }
    }

    /// Whether `a` is sent differently from `b`.
    fn differs(&self, a: &str, b: &str, s: &Shape) -> String {
        match s {
            Shape::Nearest(Rounded::Number, step, _) => {
                let n = step.in_one();
                format!("{a} ~= {b} and math.round({a} * {n}) ~= math.round({b} * {n})")
            }
            Shape::Nearest(Rounded::Vector3, step, _) => {
                format!("apart({a}, {b}, {})", step.in_one())
            }
            Shape::Nearest(Rounded::Vector2, step, _) => {
                format!("apart2({a}, {b}, {})", step.in_one())
            }
            Shape::Nearest(Rounded::CFrame, step, turn) => {
                let turn = turn.map_or("0".to_string(), |t| t.in_one_of_a_turn());
                format!("framed({a}, {b}, {}, {turn})", step.in_one())
            }
            Shape::Opt(t) => {
                let within = self.differs(a, b, t);
                format!("({a} == nil) ~= ({b} == nil) or {a} ~= nil and ({within})")
            }
            s if Self::own(s) => format!("{}({a}, {b})", self.call("differs", s)),
            _ => format!("{a} ~= {b}"),
        }
    }

    /// Whether `a`, which this side worked out, may be what `b`, as the
    /// other side told it, stands for: within a step, and a number sent
    /// whole within what adding in another order makes of it.
    fn agrees(&self, a: &str, b: &str, s: &Shape) -> String {
        let step = |s: &Step| format!("{}", s.0 * (NEAR + 0.01));
        match s {
            Shape::Number => format!("same({a}, {b})"),
            Shape::Nearest(Rounded::Number, by, _) => {
                format!("not (math.abs({a} - {b}) > {})", step(by))
            }
            Shape::Nearest(Rounded::Vector3, by, _) => format!("near({a}, {b}, {})", step(by)),
            Shape::Nearest(Rounded::Vector2, by, _) => format!("near2({a}, {b}, {})", step(by)),
            Shape::Nearest(Rounded::CFrame, by, turn) => {
                let turn = turn.map_or(1e-5, |t| t.0 * NEAR);
                format!("nearframe({a}, {b}, {}, {turn})", step(by))
            }
            Shape::Opt(t) => {
                let within = self.agrees(a, b, t);
                format!("({a} == nil) == ({b} == nil) and ({a} == nil or {within})")
            }
            s if Self::own(s) => format!("{}({a}, {b})", self.call("agrees", s)),
            _ => format!("{a} == {b}"),
        }
    }

    /// A value as another of its own, sharing nothing that changes.
    fn copy(&self, a: &str, s: &Shape) -> String {
        match s {
            Shape::Opt(t) if Self::own(t) => {
                format!("if {a} == nil then nil else {}", self.copy(a, t))
            }
            s if Self::own(s) => format!("{}({a})", self.call("copy", s)),
            _ => a.to_string(),
        }
    }

    /// Whether what a message rounds away, or leaves out, can be told from
    /// this side's own: not in a list of structs or a map, whose items may have
    /// moved.
    fn fills(s: &Shape) -> bool {
        match s {
            Shape::Nearest(..) | Shape::Struct(_) | Shape::Cases(_) => true,
            Shape::List(t, _) => matches!(**t, Shape::Nearest(..)),
            Shape::Opt(t) => Self::fills(t),
            _ => false,
        }
    }

    /// `a` as a value of its own, with what a message rounded away as it is in
    /// `mine`, where that is within a step of it, and each field that is never
    /// sent.
    fn filled(&self, a: &str, mine: &str, s: &Shape) -> String {
        match s {
            Shape::Nearest(what, step, turn) => {
                let by = step.0;
                let close = match what {
                    Rounded::Number => {
                        return format!("if math.abs({a} - {mine}) > {by} then {a} else {mine}");
                    }
                    Rounded::Vector3 => format!("near({mine}, {a}, {by})"),
                    Rounded::Vector2 => format!("near2({mine}, {a}, {by})"),
                    Rounded::CFrame => {
                        let turn = turn.map_or(1e-5, |t| t.0);
                        format!("nearframe({mine}, {a}, {by}, {turn})")
                    }
                };
                format!("if {close} then {mine} else {a}")
            }
            Shape::Opt(t) if Self::fills(t) => {
                let copy = self.copy(a, t);
                let both = self.filled(a, mine, t);
                format!("if {a} == nil then nil elseif {mine} == nil then {copy} else {both}")
            }
            s if Self::fills(s) => format!("{}({a}, {mine})", self.call("filled", s)),
            s => self.copy(a, s),
        }
    }

    /// The most bytes a value takes besides those its own functions ask room
    /// for.
    fn most(&self, s: &Shape) -> u32 {
        match s {
            Shape::Opt(t) => 1 + self.most(t),
            Shape::Nearest(Rounded::CFrame, ..) => 3 * INT_MOST + 1 + 48,
            s if Self::own(s) => 0,
            Shape::Str(_) => 0,
            s => {
                let size = self.shapes().size(s, INT_MOST, &mut Vec::new());
                size.most.expect("only a text or a list has no most")
            }
        }
    }

    fn room(&mut self, n: u32) {
        if n > 0 {
            self.line(&format!("if at + {n} > room then"));
            self.line(&format!("\tgrow(at + {n})"));
            self.line("end");
        }
    }

    /// Writes `a` against `b`, whether it differs or not. A value that asks
    /// for its own room may have filled what there was for those after it,
    /// `rest` bytes.
    fn put(&mut self, a: &str, b: &str, s: &Shape, rest: u32) {
        match s {
            Shape::Int | Shape::Fixed(..) => self.line(&format!("at = int(at, {a} - {b})")),
            Shape::Number => {
                self.line(&format!("buffer.writef64(out, at, {a})"));
                self.line("at += 8");
            }
            Shape::Nearest(what, step, turn) => {
                let n = step.in_one();
                match what {
                    Rounded::Number => self.line(&format!("at = place(at, {a}, {b}, {n})")),
                    Rounded::Vector3 => self.line(&format!("at = places(at, {a}, {b}, {n})")),
                    Rounded::Vector2 => self.line(&format!("at = places2(at, {a}, {b}, {n})")),
                    Rounded::CFrame => {
                        let turn = turn.map_or("0".to_string(), |t| t.in_one_of_a_turn());
                        self.line(&format!("at = frames(at, {a}, {b}, {n}, {turn})"));
                    }
                }
            }
            Shape::Bool => {
                self.line(&format!("buffer.writeu8(out, at, if {a} then 1 else 0)"));
                self.line("at += 1");
            }
            Shape::Case(e) => {
                let (ty, n) = self.case_type(*e);
                self.line(&format!("buffer.write{ty}(out, at, {a})"));
                self.line(&format!("at += {n}"));
            }
            Shape::Vector3 | Shape::Vector2 | Shape::Color3 => {
                let parts: &[&str] = match s {
                    Shape::Vector3 => &["X", "Y", "Z"],
                    Shape::Vector2 => &["X", "Y"],
                    _ => &["R", "G", "B"],
                };
                for (i, p) in parts.iter().enumerate() {
                    self.line(&format!("buffer.writef32(out, at + {}, {a}.{p})", i * 4));
                }
                self.line(&format!("at += {}", parts.len() * 4));
            }
            Shape::CFrame => self.line(&format!("at = frames(at, {a}, {b}, -1, 0)")),
            Shape::Str(_) => {
                self.line(&format!("at = str(at, {a})"));
                self.room(rest);
            }
            Shape::Opt(t) => {
                self.line(&format!("if {a} == nil then"));
                self.line("\tbuffer.writeu8(out, at, 0)");
                self.line("\tat += 1");
                self.line("else");
                self.depth += 1;
                self.line("buffer.writeu8(out, at, 1)");
                self.line("at += 1");
                let was = self.or_zero(b, t);
                self.put(a, &was, t, rest);
                self.depth -= 1;
                self.line("end");
            }
            s => {
                let write = self.call("write", s);
                self.line(&format!("at = {write}(at, {a}, {b}, true)"));
                self.room(rest);
            }
        }
    }

    /// `b`, or the zero of the shape where it is `nil`, as a name.
    fn or_zero(&mut self, b: &str, s: &Shape) -> String {
        let zero = self.zero(s);
        if zero == "nil" {
            return b.to_string();
        }
        let was = self.name("was");
        self.line(&format!("local {was} = {b}"));
        self.block(&format!("if {was} == nil then"), |g| {
            g.line(&format!("{was} = {zero}"));
        });
        was
    }

    /// Reads a value into `into`, against `b`.
    fn get(&mut self, into: &str, b: &str, s: &Shape) {
        match s {
            Shape::Int | Shape::Fixed(..) => {
                let d = self.name("d");
                self.line(&format!("local {d}"));
                self.line(&format!("{d}, at = readint(b, at, len)"));
                self.line(&format!("{into} = {b} + {d}"));
            }
            Shape::Number => {
                self.line(&format!("{into} = buffer.readf64(b, at)"));
                self.line("at += 8");
            }
            Shape::Nearest(what, step, turn) => {
                let n = step.in_one();
                let read = match what {
                    Rounded::Number => format!("readplace(b, at, len, {b}, {n})"),
                    Rounded::Vector3 => format!("readplaces(b, at, len, {b}, {n})"),
                    Rounded::Vector2 => format!("readplaces2(b, at, len, {b}, {n})"),
                    Rounded::CFrame => {
                        let turn = turn.map_or("0".to_string(), |t| t.in_one_of_a_turn());
                        format!("readframes(b, at, len, {b}, {n}, {turn})")
                    }
                };
                self.line(&format!("{into}, at = {read}"));
            }
            Shape::Bool => {
                self.line(&format!("{into} = buffer.readu8(b, at) == 1"));
                self.line("at += 1");
            }
            Shape::Case(e) => {
                let (ty, n) = self.case_type(*e);
                self.line(&format!("{into} = buffer.read{ty}(b, at)"));
                self.line(&format!("at += {n}"));
            }
            Shape::Vector3 | Shape::Vector2 | Shape::Color3 => {
                let (make, n) = match s {
                    Shape::Vector3 => ("vector.create", 3),
                    Shape::Vector2 => ("Vector2.new", 2),
                    _ => ("Color3.new", 3),
                };
                let reads: Vec<String> = (0..n)
                    .map(|i| format!("buffer.readf32(b, at + {})", i * 4))
                    .collect();
                self.line(&format!("{into} = {make}({})", reads.join(", ")));
                self.line(&format!("at += {}", n * 4));
            }
            Shape::CFrame => {
                self.line(&format!("{into}, at = readframes(b, at, len, {b}, -1, 0)"));
            }
            Shape::Str(_) => {
                let n = self.name("n");
                self.line(&format!("local {n}"));
                self.line(&format!("{n}, at = readuint(b, at, len)"));
                self.line(&format!("{into} = buffer.readstring(b, at, {n})"));
                self.line(&format!("at += {n}"));
            }
            Shape::Opt(t) => {
                self.line("at += 1");
                self.line("if buffer.readu8(b, at - 1) == 0 then");
                self.line(&format!("\t{into} = nil"));
                self.line("else");
                self.depth += 1;
                let was = self.or_zero(b, t);
                self.get(into, &was, t);
                self.depth -= 1;
                self.line("end");
            }
            s => {
                let read = self.call("read", s);
                self.line(&format!("{into}, at = {read}(b, at, len, {b})"));
            }
        }
    }

    fn case_type(&self, e: EnumId) -> (&'static str, u32) {
        if self.w.p.enums[e as usize].cases.len() <= 256 {
            ("u8", 1)
        } else {
            ("u16", 2)
        }
    }

    /// Writes the bytes that say which of these differ, and those that do;
    /// `p` is where the bytes go, and `at` past them. Gives the names that
    /// hold the bytes.
    fn write_changed(&mut self, fields: &[(String, Shape)], a: &str, b: &str) -> Vec<String> {
        let masks: Vec<String> = (0..fields.len().div_ceil(8))
            .map(|i| format!("m{}", i + 1))
            .collect();
        if masks.is_empty() {
            return masks;
        }
        let zeros = vec!["0"; masks.len()];
        self.line(&format!(
            "local {} = {}",
            masks.join(", "),
            zeros.join(", ")
        ));
        let rest = fields.iter().map(|(_, s)| self.most(s)).sum();
        for (i, (f, s)) in fields.iter().enumerate() {
            let (x, y) = (format!("{a}{f}"), format!("{b}{f}"));
            let mark = format!("{} += {}", masks[i / 8], bit(i));
            match s {
                Shape::Struct(_) | Shape::Cases(_) => {
                    let (n, write) = (self.name("n"), self.call("write", s));
                    self.line(&format!("local {n} = {write}(at, {x}, {y}, false)"));
                    self.block(&format!("if {n} ~= at then"), |g| {
                        g.line(&mark);
                        g.line(&format!("at = {n}"));
                        g.room(rest);
                    });
                }
                Shape::Bool => {
                    let differs = self.differs(&x, &y, s);
                    self.block(&format!("if {differs} then"), |g| g.line(&mark));
                }
                // What is rounded to be compared is written as it is.
                Shape::Nearest(Rounded::Number, step, _) => {
                    let (x, y, one) = (self.held(x), self.held(y), step.in_one());
                    self.block(&format!("if {x} ~= {y} then"), |g| {
                        let now = g.held(format!("math.round({x} * {one})"));
                        let was = g.held(format!("math.round({y} * {one})"));
                        g.block(&format!("if {now} ~= {was} then"), |g| {
                            g.line(&mark);
                            g.line(&format!("at = steps(at, {now}, {was})"));
                        });
                    });
                }
                Shape::Nearest(Rounded::Vector3, step, _) => {
                    let (n, one) = (self.name("n"), step.in_one());
                    self.line(&format!("local {n} = moved(at, {x}, {y}, {one})"));
                    self.block(&format!("if {n} ~= at then"), |g| {
                        g.line(&mark);
                        g.line(&format!("at = {n}"));
                    });
                }
                _ => {
                    // What is read often is read once.
                    let (x, y) = (self.held(x), self.held(y));
                    let differs = self.differs(&x, &y, s);
                    self.block(&format!("if {differs} then"), |g| {
                        g.line(&mark);
                        g.put(&x, &y, s, rest);
                    });
                }
            }
        }
        masks
    }

    fn held(&mut self, v: String) -> String {
        let n = self.name("v");
        self.line(&format!("local {n} = {v}"));
        n
    }

    fn write_masks(&mut self, masks: &[String], p: &str) {
        for (i, m) in masks.iter().enumerate() {
            let at = if i == 0 {
                p.to_string()
            } else {
                format!("{p} + {i}")
            };
            self.line(&format!("buffer.writeu8(out, {at}, {m})"));
        }
    }

    /// Reads what `write_changed` wrote into `v`, a copy of `s`.
    fn read_changed(&mut self, fields: &[(String, Shape)]) {
        let masks = fields.len().div_ceil(8);
        if masks == 0 {
            return;
        }
        let names: Vec<String> = (0..masks).map(|i| format!("m{}", i + 1)).collect();
        let reads: Vec<String> = (0..masks)
            .map(|i| format!("buffer.readu8(b, at + {i})"))
            .collect();
        self.line(&format!(
            "local {} = {}",
            names.join(", "),
            reads.join(", ")
        ));
        self.line(&format!("at += {masks}"));
        for (i, (f, s)) in fields.iter().enumerate() {
            let head = format!("if bit32.btest({}, {}) then", names[i / 8], bit(i));
            let (into, was) = (format!("v{f}"), format!("s{f}"));
            self.block(&head, |g| match s {
                Shape::Bool => g.line(&format!("{into} = not {was}")),
                _ => g.get(&into, &was, s),
            });
        }
    }

    /// The functions of a shape that has its own, after those of what it
    /// holds.
    fn make(&mut self, s: &Shape) {
        match s {
            Shape::Opt(t) => return self.make(t),
            s if !Self::own(s) || self.made.contains(&key(s)) => return,
            Shape::Struct(ty) => {
                for (_, t) in self.fields(*ty) {
                    self.make(&t);
                }
            }
            Shape::Cases(ty) => {
                for (_, t) in self.cases(*ty).into_iter().flat_map(|(_, values)| values) {
                    self.make(&t);
                }
            }
            Shape::List(t, _) => self.make(t),
            Shape::Map(k, v, _) => {
                self.make(k);
                self.make(v);
            }
            _ => {}
        }
        self.made.push(key(s));
        self.fresh = 0;
        match s {
            Shape::Struct(ty) => self.a_struct(s, *ty),
            Shape::Cases(ty) => self.an_enum(s, *ty),
            Shape::List(t, _) => self.a_list(s, t),
            Shape::Map(k, v, _) => self.a_map(s, k, v),
            _ => {}
        }
    }

    fn a_struct(&mut self, s: &Shape, ty: TypeId) {
        let fields = self.fields(ty);
        let names: Vec<String> = self
            .shapes()
            .each_field(ty)
            .into_iter()
            .map(|f| f.0)
            .collect();
        let zeros: Vec<String> = names
            .iter()
            .zip(&fields)
            .map(|(n, (_, t))| entry(n, &self.zero(t)))
            .collect();
        // A value struct is the one its side makes of its values.
        let value = self.value_struct(ty);
        let zero = match &value {
            Some(make) => {
                let zeros: Vec<String> = fields.iter().map(|(_, t)| self.zero(t)).collect();
                format!("{make}({})", zeros.join(", "))
            }
            None => format!("{{{}}}", zeros.join(", ")),
        };
        self.zeros(s, &zero);

        let left_out = self.w.left_out(ty);
        self.function("copy", s, "a", |g| {
            if value.is_some() {
                g.line("return a");
                return;
            }
            let mut parts: Vec<String> = names
                .iter()
                .zip(&fields)
                .map(|(n, (f, t))| entry(n, &g.copy(&format!("a{f}"), t)))
                .collect();
            parts.extend(left_out.iter().map(|(n, v)| entry(n, v)));
            g.line(&format!("return {{{}}}", parts.join(", ")));
        });
        self.function("filled", s, "a, mine", |g| {
            if value.is_some() {
                g.line("return a");
                return;
            }
            let mut parts: Vec<String> = names
                .iter()
                .zip(&fields)
                .map(|(n, (f, t))| {
                    let filled = g.filled(&format!("a{f}"), &format!("mine{f}"), t);
                    entry(n, &filled)
                })
                .collect();
            let mine = left_out.iter();
            parts.extend(mine.map(|(n, _)| entry(n, &format!("mine{}", field_access(n)))));
            g.line(&format!("return {{{}}}", parts.join(", ")));
        });
        self.compared(s, |g| {
            let of = |(f, t): &(String, Shape)| (format!("a{f}"), format!("b{f}"), t.clone());
            g.compare(&fields.iter().map(of).collect::<Vec<_>>());
        });
        self.function("write", s, "at, v, s, must", |g| {
            let masks = fields.len().div_ceil(8) as u32;
            let most: u32 = fields.iter().map(|(_, t)| g.most(t)).sum();
            g.room(masks + most);
            g.line("local p = at");
            if masks == 0 {
                g.line("return at");
                return;
            }
            g.line(&format!("at += {masks}"));
            let names = g.write_changed(&fields, "v", "s");
            g.block(
                &format!("if {} == 0 and not must then", names.join(" + ")),
                |g| {
                    g.line("return p");
                },
            );
            g.write_masks(&names, "p");
            g.line("return at");
        });
        self.function("read", s, "b, at, len, s", |g| {
            let copy = match value {
                Some(_) => "table.clone".to_string(),
                None => g.call("copy", s),
            };
            g.line(&format!("local v = {copy}(s)"));
            g.read_changed(&fields);
            match &value {
                Some(make) => {
                    let values: Vec<String> = fields.iter().map(|(f, _)| format!("v{f}")).collect();
                    g.line(&format!("return {make}({}), at", values.join(", ")));
                }
                None => g.line("return v, at"),
            }
        });
    }

    /// What makes the type's one table for its values, where it is a value
    /// struct.
    fn value_struct(&self, ty: TypeId) -> Option<String> {
        let &Ty::Struct(s, _) = self.w.p.types.get(ty) else {
            return None;
        };
        let def = &self.w.p.structs[s as usize];
        def.value.then(|| format!("rivet_make_{}", def.name))
    }

    /// `zero3`, which nothing changes.
    fn zeros(&mut self, s: &Shape, value: &str) {
        let name = self.call("zero", s);
        let word = if self.many { "" } else { "local " };
        self.line(&format!("{word}{name} = {value}"));
    }

    /// `differs3` and `agrees3`, by what `each` writes for both.
    fn compared(&mut self, s: &Shape, each: impl Fn(&mut Comparing)) {
        for agrees in [false, true] {
            let what = if agrees { "agrees" } else { "differs" };
            self.function(what, s, "a, b", |g| {
                each(&mut Comparing { g, agrees });
            });
        }
    }

    fn an_enum(&mut self, s: &Shape, ty: TypeId) {
        let e = self.shapes().enum_of(ty);
        let (int, width) = self.case_type(e);
        let cases = self.cases(ty);
        // A case that holds nothing is the side's one table for it, when it
        // has one, so `==` holds.
        let zeros: Vec<String> = cases
            .iter()
            .enumerate()
            .map(|(i, (name, values))| {
                let made = match self.w.declared_cases.get(&(e, i as u32)) {
                    Some(n) => n.clone(),
                    None => {
                        let mut parts = vec![format!("\"{name}\"")];
                        parts.extend(values.iter().map(|(_, t)| self.zero(t)));
                        let made = format!("{{{}}}", parts.join(", "));
                        if values.is_empty() {
                            format!("table.freeze({made})")
                        } else {
                            made
                        }
                    }
                };
                entry(name, &made)
            })
            .collect();
        self.zeros(s, &format!("{{{}}}", zeros.join(", ")));
        let zero = self.call("zero", s);
        let holding: Vec<(usize, &(String, Fields))> = cases
            .iter()
            .enumerate()
            .filter(|(_, (_, values))| !values.is_empty())
            .collect();
        let chain =
            |g: &mut Self, test: &dyn Fn(usize, &str) -> String, each: &mut EachCase<'_, Self>| {
                for (k, (i, (name, values))) in holding.iter().enumerate() {
                    let word = if k == 0 { "if" } else { "elseif" };
                    g.line(&format!("{word} {} then", test(*i, name)));
                    g.depth += 1;
                    each(g, *i, name, values);
                    g.depth -= 1;
                }
                g.line("end");
            };
        let named = |_: usize, name: &str| format!("c == \"{name}\"");

        self.function("copy", s, "a", |g| {
            g.line("local c = a[1]");
            chain(g, &named, &mut |g, _, name, values| {
                let mut parts = vec![format!("\"{name}\"")];
                parts.extend(values.iter().map(|(f, t)| g.copy(&format!("a{f}"), t)));
                g.line(&format!("return {{{}}}", parts.join(", ")));
            });
            g.line("return a");
        });
        self.function("filled", s, "a, mine", |g| {
            g.line("local c = a[1]");
            let copy = g.call("copy", s);
            g.block("if c ~= mine[1] then", |g| {
                g.line(&format!("return {copy}(a)"))
            });
            chain(g, &named, &mut |g, _, name, values| {
                let mut parts = vec![format!("\"{name}\"")];
                parts.extend(
                    values
                        .iter()
                        .map(|(f, t)| g.filled(&format!("a{f}"), &format!("mine{f}"), t)),
                );
                g.line(&format!("return {{{}}}", parts.join(", ")));
            });
            g.line("return a");
        });
        for agrees in [false, true] {
            let what = if agrees { "agrees" } else { "differs" };
            self.function(what, s, "a, b", |g| {
                g.line("local c = a[1]");
                g.block("if c ~= b[1] then", |g| {
                    g.line(&format!("return {}", !agrees));
                });
                chain(g, &named, &mut |g, _, _, values| {
                    let of =
                        |(f, t): &(String, Shape)| (format!("a{f}"), format!("b{f}"), t.clone());
                    let fields: Vec<_> = values.iter().map(of).collect();
                    Comparing { g, agrees }.compare(&fields);
                });
                g.line(&format!("return {agrees}"));
            });
        }
        self.function("write", s, "at, v, s, must", |g| {
            g.line("local c, p = v[1], at");
            g.block("if c ~= s[1] then", |g| {
                g.line(&format!("s, must = {zero}[c], true"));
            });
            let most = holding.iter().map(|(_, (_, values))| {
                let sum: u32 = values.iter().map(|(_, t)| g.most(t)).sum();
                sum + values.len().div_ceil(8) as u32
            });
            let most = most.max().unwrap_or(0);
            g.room(width + most);
            chain(g, &named, &mut |g, i, _, values| {
                let bytes = values.len().div_ceil(8) as u32;
                g.line(&format!("at += {}", width + bytes));
                let masks = g.write_changed(values, "v", "s");
                let still = format!("if {} == 0 and not must then", masks.join(" + "));
                g.block(&still, |g| g.line("return p"));
                g.line(&format!("buffer.write{int}(out, p, {i})"));
                g.write_masks(&masks, &format!("p + {width}"));
                g.line("return at");
            });
            if holding.len() < cases.len() {
                g.block("if not must then", |g| g.line("return p"));
                let mut index = String::new();
                let mut left = cases.len() - holding.len();
                for (i, (name, values)) in cases.iter().enumerate() {
                    if values.is_empty() {
                        left -= 1;
                        let word = if index.is_empty() { "if" } else { " elseif" };
                        // The last one needs no test.
                        index += &match (left, index.is_empty()) {
                            (0, true) => format!("{i}"),
                            (0, false) => format!(" else {i}"),
                            _ => format!("{word} c == \"{name}\" then {i}"),
                        };
                    }
                }
                g.line(&format!("buffer.write{int}(out, at, {index})"));
            }
            g.line(&format!("return at + {width}"));
        });
        self.function("read", s, "b, at, len, s", |g| {
            g.line(&format!("local c = buffer.read{int}(b, at)"));
            g.line(&format!("at += {width}"));
            chain(g, &|i, _| format!("c == {i}"), &mut |g, _, name, values| {
                g.block(&format!("if s[1] ~= \"{name}\" then"), |g| {
                    g.line(&format!("s = {zero}{}", field_access(name)));
                });
                let copy = g.call("copy", s);
                g.line(&format!("local v = {copy}(s)"));
                g.read_changed(values);
                g.line("return v, at");
            });
            for (i, (name, values)) in cases.iter().enumerate() {
                if values.is_empty() {
                    g.block(&format!("if c == {i} then"), |g| {
                        g.line(&format!("return {zero}{}, at", field_access(name)));
                    });
                }
            }
            g.line("return s, at");
        });
    }

    fn a_list(&mut self, s: &Shape, t: &Shape) {
        self.function("copy", s, "a", |g| {
            if Self::own(t) || matches!(t, Shape::Opt(t) if Self::own(t)) {
                g.line("local v = table.create(#a)");
                g.block("for i = 1, #a do", |g| {
                    g.line("local x = a[i]");
                    g.line(&format!("v[i] = {}", g.copy("x", t)));
                });
                g.line("return v");
            } else {
                g.line("return table.move(a, 1, #a, 1, table.create(#a))");
            }
        });
        if Self::fills(s) {
            self.function("filled", s, "a, mine", |g| {
                g.line("local v = table.create(#a)");
                g.block("for i = 1, #a do", |g| {
                    g.line("local x, y = a[i], mine[i]");
                    let both = g.filled("x", "y", t);
                    g.line(&format!("v[i] = if y == nil then x else ({both})"));
                });
                g.line("return v");
            });
        }
        self.compared(s, |c| {
            let (agrees, g) = (c.agrees, &mut *c.g);
            g.block("if #a ~= #b then", |g| {
                g.line(&format!("return {}", !agrees))
            });
            g.block("for i = 1, #a do", |g| {
                g.line("local x, y = a[i], b[i]");
                let test = Comparing { g, agrees }.unlike("x", "y", t);
                g.block(&format!("if {test} then"), |g| {
                    g.line(&format!("return {}", !agrees));
                });
            });
            g.line(&format!("return {agrees}"));
        });
        self.function("write", s, "at, v, s, must", |g| {
            g.block(
                &format!("if not must and not {}(v, s) then", g.call("differs", s)),
                |g| g.line("return at"),
            );
            g.line("local n = #v");
            g.room(8);
            g.line("at = uint(out, at, n)");
            g.block("for i = 1, n do", |g| {
                g.line("local a = v[i]");
                let most = g.most(t);
                g.room(most);
                let was = g.or_zero("s[i]", t);
                g.put("a", &was, t, 0);
            });
            g.line("return at");
        });
        self.function("read", s, "b, at, len, s", |g| {
            g.line("local n");
            g.line("n, at = readuint(b, at, len)");
            g.line("local v = table.create(n)");
            g.block("for i = 1, n do", |g| {
                let was = g.or_zero("s[i]", t);
                g.get("v[i]", &was, t);
            });
            g.line("return v, at");
        });
    }

    fn a_map(&mut self, s: &Shape, k: &Shape, t: &Shape) {
        self.function("copy", s, "a", |g| {
            g.line("local v = {}");
            g.block("for k, x in a do", |g| {
                g.line(&format!("v[k] = {}", g.copy("x", t)));
            });
            g.line("return v");
        });
        self.compared(s, |c| {
            let (agrees, g) = (c.agrees, &mut *c.g);
            g.block("for k, x in a do", |g| {
                g.line("local y = b[k]");
                let test = Comparing { g, agrees }.unlike("x", "y", t);
                g.block(&format!("if y == nil or {test} then"), |g| {
                    g.line(&format!("return {}", !agrees));
                });
            });
            g.block("for k in b do", |g| {
                g.block("if a[k] == nil then", |g| {
                    g.line(&format!("return {}", !agrees));
                });
            });
            g.line(&format!("return {agrees}"));
        });
        self.function("write", s, "at, v, s, must", |g| {
            g.block(
                &format!("if not must and not {}(v, s) then", g.call("differs", s)),
                |g| g.line("return at"),
            );
            g.line("local n = 0");
            g.block("for _ in v do", |g| g.line("n += 1"));
            g.room(8);
            g.line("at = uint(out, at, n)");
            g.block("for k, a in v do", |g| {
                let (key, most) = (g.zero(k), g.most(k) + g.most(t));
                g.room(most);
                g.put("k", &key, k, g.most(t));
                let was = g.or_zero("s[k]", t);
                g.put("a", &was, t, 0);
            });
            g.line("return at");
        });
        self.function("read", s, "b, at, len, s", |g| {
            g.line("local n");
            g.line("n, at = readuint(b, at, len)");
            g.line("local v = {}");
            g.block("for _ = 1, n do", |g| {
                let key = g.zero(k);
                g.line("local k");
                g.get("k", &key, k);
                let was = g.or_zero("s[k]", t);
                g.line("local x");
                g.get("x", &was, t);
                g.line("v[k] = x");
            });
            g.line("return v, at");
        });
    }
}

/// One of the two ways to compare: whether two values are sent differently,
/// or whether one agrees with what was told.
struct Comparing<'g, 'w, 'a> {
    g: &'g mut Gen<'w, 'a>,
    agrees: bool,
}

impl Comparing<'_, '_, '_> {
    /// True where the two are not alike.
    fn unlike(&self, a: &str, b: &str, s: &Shape) -> String {
        if self.agrees {
            format!("not ({})", self.g.agrees(a, b, s))
        } else {
            self.g.differs(a, b, s)
        }
    }

    /// Returns what all of the fields say together.
    fn compare(&mut self, fields: &[(String, String, Shape)]) {
        if fields.is_empty() {
            let agrees = self.agrees;
            self.g.line(&format!("return {agrees}"));
            return;
        }
        for (a, b, s) in fields {
            let test = self.unlike(a, b, s);
            let agrees = self.agrees;
            self.g.block(&format!("if {test} then"), |g| {
                g.line(&format!("return {}", !agrees));
            });
        }
        let agrees = self.agrees;
        self.g.line(&format!("return {agrees}"));
    }
}

impl Writer<'_> {
    /// The shapes the program makes a `Sending` of, in the order of
    /// `Program::sendings`.
    pub(super) fn sending_shapes(&self) -> Vec<Shape> {
        let all = self.p.sendings.iter();
        all.map(|&ty| self.sent_shapes().shape(ty, None)).collect()
    }

    /// `rivet_sends`, which gives the functions of the program's `Sending`
    /// by its place from 1, inside the block that holds `runtime::WIRE`.
    pub(super) fn sendings(&self) -> Vec<String> {
        let shapes = self.sending_shapes();
        if shapes.is_empty() {
            return Vec::new();
        }
        let made = |many: bool| {
            let mut g = Gen {
                w: self,
                lines: Vec::new(),
                depth: 1,
                fresh: 0,
                made: Vec::new(),
                many,
            };
            for s in &shapes {
                g.make(s);
            }
            g
        };
        let mut g = made(false);
        if g.made.len() > FEW {
            g = made(true);
        }
        let own = std::mem::take(&mut g.lines);
        g.depth = 0;
        g.line("rivet_sends = (function()");
        g.depth = 1;
        g.line("local black, none = Color3.new(), table.freeze({})");
        g.lines
            .extend(crate::runtime::SENDING.lines().map(|l| format!("\t{l}")));
        if g.many {
            g.line("local f = {}");
        }
        g.lines.extend(own);
        g.line("local all = {");
        g.depth += 1;
        for s in &shapes {
            g.fresh = 0;
            let zero = g.zero(s);
            g.line("{");
            g.depth += 1;
            g.line("write = function(at, v, s)");
            g.depth += 1;
            let most = g.most(s);
            g.room(most);
            g.line(&format!("if s == nil then s = {zero} end"));
            g.put("v", "s", s, 0);
            g.line("return at");
            g.depth -= 1;
            g.line("end,");
            g.line("read = function(b, at, s)");
            g.depth += 1;
            g.line("local len, v = buffer.len(b), nil");
            g.line(&format!("if s == nil then s = {zero} end"));
            g.get("v", "s", s);
            g.line("return v, at");
            g.depth -= 1;
            g.line("end,");
            let (differs, agrees) = (g.differs("a", "b", s), g.agrees("a", "b", s));
            g.line(&format!("differs = function(a, b) return {differs} end,"));
            g.line(&format!("agrees = function(a, b) return {agrees} end,"));
            let copy = g.copy("a", s);
            g.line(&format!("copy = function(a) return {copy} end,"));
            let filled = g.filled("a", "mine", s);
            g.line(&format!("filled = function(a, mine) return {filled} end,"));
            g.line("taken = taken,");
            g.line("put = put,");
            g.depth -= 1;
            g.line("},");
        }
        g.depth -= 1;
        g.line("}");
        g.line("return function(i) return all[i] end");
        g.depth = 0;
        g.line("end)()");
        g.lines
    }
}

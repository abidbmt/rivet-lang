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
//!   last. Past 2^52 either way, eight bytes `0x80`, then the f64. A struct's
//!   int field whose every value fits 1, 2 or 4 bytes (`crate::ranges`):
//!   those bytes, signed when it can be below 0. Such fields, bools and
//!   enums without values next to each other in a struct, when their counts
//!   of values multiply to fit fewer bytes than each alone: one number of 1
//!   to 6 bytes, low first, each field a digit in its own base from its
//!   least, the first lowest (`Pack`). A client's field out of its bounds
//!   drops the call.
//! - number: f64. A number, Vector3, Vector2 or CFrame field marked
//!   `@sent(nearest: 1 / 256)`: each of its numbers in such steps, as an int
//!   is; a CFrame's turn, when it says how fine, as which of its
//!   quaternion's four numbers is the largest, one byte, and the other three
//!   in steps of a quarter as much; and whole when not, as nine f32. A field
//!   marked `@sent(never)`: nothing.
//! - bool: one byte, 0 or 1. An enum without values: its case's
//!   place from 0, which is its value in Luau, one byte (two past 256 cases).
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

use crate::fast::HashMap;

use super::{Writer, field_access, is_luau_name};
use crate::ranges::Bounds;
use crate::typed::{
    EnumId, FnId, LocalId, Place, Program, Remote, Sent, Side, StructId, TExprId, TExprKind, TStmt,
};
use crate::types::{Ty, TypeId};

/// A client remote whose own function reads its buffer. Its last value is a
/// list of structs, which the function goes over in one `for` at its top
/// level and reads nowhere else, and whose items have only their fields
/// read. The function takes the buffer, `rivet_b`, and the table beside it,
/// `rivet_x`; the `for` reads each item's fields into locals, so no table is
/// made for any item, nor for the list.
#[derive(Clone)]
pub(super) struct Fuse {
    /// The list, and the `for`'s name for each item.
    pub list: LocalId,
    pub item: LocalId,
    /// What each item is: a struct.
    pub ty: TypeId,
    /// Each field the loop reads, by name, with its local.
    pub fields: HashMap<String, String>,
    /// Each Vector3, Vector2 or Color3 field the loop reads only the parts
    /// of, `e.at.X`, by name, with a local for each part, in order; the
    /// value itself is never made.
    pub parts: HashMap<String, Vec<(String, String)>>,
    /// Names given such a field, `let at = e.at`, by name, with the field:
    /// they are never written, and their parts are its parts' locals.
    pub aliases: HashMap<LocalId, crate::name::Name>,
    /// The bytes of each item, when they never vary: the `for` then goes
    /// over where each item starts.
    pub each: Option<u32>,
}

impl Fuse {
    /// The local of a part of the item's field, when the loop reads the
    /// field only by its parts.
    pub fn part(&self, p: &Program, o: TExprId, part: &str) -> Option<&str> {
        let field = match &p.expr(o).kind {
            TExprKind::Field(i, f) if matches!(p.expr(*i).kind, TExprKind::Local(l) if l == self.item) => {
                f
            }
            TExprKind::Local(l) => self.aliases.get(l)?,
            _ => return None,
        };
        let parts = self.parts.get(field.as_str())?;
        parts
            .iter()
            .find(|(n, _)| n == part)
            .map(|(_, l)| l.as_str())
    }
}

/// A server remote whose own function reads its buffer: it checks and reads
/// each value at its top, and returns at once on a call that doesn't fit,
/// so no reader is called for it and no values handed back. A Vector3 value
/// the function reads only by its parts, `at.X`, is read as its three
/// numbers, and the vector is never made.
#[derive(Clone, Default)]
pub(super) struct Hear {
    /// Each such value, with a local for each part, in order.
    pub parts: HashMap<LocalId, Vec<(String, String)>>,
}

impl Hear {
    /// The local of a part of a value read by its parts.
    pub fn part(&self, p: &Program, o: TExprId, part: &str) -> Option<&str> {
        let TExprKind::Local(l) = p.expr(o).kind else {
            return None;
        };
        self.parts
            .get(&l)?
            .iter()
            .find(|(n, _)| n == part)
            .map(|(_, l)| l.as_str())
    }
}

/// How a call packs one value in place, where it is made (`Writer::in_place`).
pub(super) enum Slot {
    /// `buffer.write<ty>` of the value as it is: an enum's case, or a number.
    As(&'static str),
    /// A bool, as 1 or 0.
    Bool,
    /// A Vector3, Vector2 or Color3: each part an f32, by its Luau name.
    Parts(&'static [&'static str]),
}

/// The parts of a value of the shape, as Luau names them, in the order it
/// is packed.
fn parts_of(s: &Shape) -> &'static [&'static str] {
    match s {
        Shape::Vector3 => &["X", "Y", "Z"],
        Shape::Vector2 => &["X", "Y"],
        Shape::Color3 => &["R", "G", "B"],
        _ => &[],
    }
}

/// A struct's int field that fits a fixed width: Luau's name for it in
/// `buffer.write...`, and its bytes.
pub(crate) type Width = (&'static str, u32);

/// The first of u8, i8, u16, i16, u32 and i32 that holds every value an int
/// field's bounds allow.
fn width(b: Bounds) -> Option<Width> {
    let fits = |lo: f64, hi: f64| b.lo >= lo && b.hi <= hi;
    Some(if fits(0.0, 255.0) {
        ("u8", 1)
    } else if fits(-128.0, 127.0) {
        ("i8", 1)
    } else if fits(0.0, 65535.0) {
        ("u16", 2)
    } else if fits(-32768.0, 32767.0) {
        ("i16", 2)
    } else if fits(0.0, 4294967295.0) {
        ("u32", 4)
    } else if fits(-2147483648.0, 2147483647.0) {
        ("i32", 4)
    } else {
        return None;
    })
}

/// The least and most a fixed width holds.
fn width_bounds((ty, n): Width) -> (f64, f64) {
    let top = 2f64.powi(8 * n as i32);
    if ty.starts_with('i') {
        (-top / 2.0, top / 2.0 - 1.0)
    } else {
        (0.0, top - 1.0)
    }
}

/// A field packed as one digit of a number that holds fields next to each
/// other (`Pack`): its name, and what it holds.
#[derive(Clone)]
pub(crate) struct Digit {
    name: String,
    kind: DigitKind,
    /// How many values it can be: the digit's base.
    n: u64,
}

#[derive(Clone, Copy)]
pub(crate) enum DigitKind {
    /// An int, from its least, which is the digit's 0.
    Int(f64),
    /// A bool: 1 for `true`.
    Bool,
    /// An enum without values: its case's place from 0.
    Case,
}

/// Fields next to each other whose bounds multiply to fit fewer bytes than
/// each takes alone: the digits of one number, the first field lowest,
/// each in its own base. The number takes `bytes`, 1 to 6.
#[derive(Clone)]
pub(crate) struct Pack {
    digits: Vec<Digit>,
    bytes: u32,
}

/// The most a pack holds: six bytes, under 2^53, so a double keeps every
/// sum and product exact.
const PACK_BYTES: u32 = 6;

impl Pack {
    /// How many values the digits make together.
    fn count(&self) -> u64 {
        self.digits.iter().map(|d| d.n).product()
    }

    /// What each digit is multiplied by.
    fn scales(&self) -> Vec<u64> {
        let mut scale = 1;
        self.digits
            .iter()
            .map(|d| {
                let s = scale;
                scale *= d.n;
                s
            })
            .collect()
    }
}

/// The fewest whole bytes that hold `count` values, up to `PACK_BYTES`.
fn bytes_for(count: u128) -> Option<u32> {
    (1..=PACK_BYTES).find(|&k| count <= 1u128 << (8 * k))
}

/// The writes of a number of `bytes`: each piece's type, where it starts,
/// and what it is a part of (its scale in the number).
fn pieces(bytes: u32) -> &'static [(&'static str, u32, u64)] {
    match bytes {
        1 => &[("u8", 0, 1)],
        2 => &[("u16", 0, 1)],
        3 => &[("u16", 0, 1), ("u8", 2, 1 << 16)],
        4 => &[("u32", 0, 1)],
        5 => &[("u32", 0, 1), ("u8", 4, 1 << 32)],
        _ => &[("u32", 0, 1), ("u16", 4, 1 << 32)],
    }
}

/// A number as Luau writes it, whole.
fn whole(n: f64) -> String {
    format!("{}", n as i64)
}

/// What the squares of a vector's numbers may come to. Roblox's vectors are 32
/// bits, and the length of a longer one is infinite, though its numbers are not.
pub(super) const FAR: f64 = 3.4e38;

/// Whether numbers read are no vector with a length: one is not a number, or
/// they are too far apart. `far` is `FAR` in the numbers' own steps.
fn endless(numbers: &[String], far: f64) -> String {
    let squares: Vec<String> = numbers.iter().map(|n| format!("{n} * {n}")).collect();
    format!("not ({} < {far:e})", squares.join(" + "))
}

/// What `@sent(nearest: ...)` rounds: a number, or a value made of them.
#[derive(Clone, Copy, PartialEq)]
pub(crate) enum Rounded {
    Number,
    Vector3,
    Vector2,
    CFrame,
}

/// How fine a number is sent, `1 / 256`: a value in such steps, and back.
#[derive(Clone, Copy)]
pub(crate) struct Step(pub f64);

impl Step {
    /// How many steps make 1, as Luau reads it.
    pub fn in_one(self) -> String {
        match self.parts() {
            Some(n) => whole(n),
            None => format!("{}", 1.0 / self.0),
        }
    }

    /// The same for a quaternion's numbers, for a turn that is off by less
    /// than this in radians: an angle changes twice as much as they do, and
    /// rounding three of them moves the one left out too.
    pub fn in_one_of_a_turn(self) -> String {
        Step(self.0 / 4.0).in_one()
    }

    /// How many steps make 1, when that is a whole number: a value times it,
    /// rounded and divided by it again is the double nearest the decimal.
    fn parts(self) -> Option<f64> {
        let n = (1.0 / self.0).round();
        (n >= 1.0 && (1.0 / self.0 - n).abs() <= n * 1e-12).then_some(n)
    }

    /// `v` in steps, whole.
    fn count(self, v: &str) -> String {
        match self.parts() {
            Some(1.0) => format!("math.round({v})"),
            Some(n) => format!("math.round({v} * {})", whole(n)),
            None => format!("math.round({v} / {})", self.0),
        }
    }

    /// The value that `n` steps are.
    fn value(self, n: &str) -> String {
        match self.parts() {
            Some(1.0) => n.to_string(),
            Some(k) => format!("{n} / {}", whole(k)),
            None => format!("{n} * {}", self.0),
        }
    }
}

/// The most bytes an int takes: past 2^52 its f64 goes after eight more.
pub(crate) const INT_MOST: u32 = 16;

/// The most bytes an int takes below that, as the editor says it.
pub(crate) const INT_USUAL: u32 = 8;

/// How a value of a type is packed.
#[derive(Clone)]
pub(crate) enum Shape {
    Int,
    /// A struct's int field of a fixed width, with the bounds of what the
    /// program puts in it.
    Fixed(Width, Bounds),
    /// A struct's fields packed as one number, in place of the first; the
    /// struct's value is what each is read from.
    Packed(Pack),
    Number,
    /// A value whose numbers are sent in steps, `@sent(nearest: 1 / 256)`,
    /// and a CFrame's turn in steps of its own, when it says how fine.
    Nearest(Rounded, Step, Option<Step>),
    Bool,
    /// A string, with the most characters a client may send in it.
    Str(u32),
    /// An enum without values, kept in Luau as its case's place from 0.
    Case(EnumId),
    /// An enum whose cases hold values, kept in Luau as a table: the case's
    /// name, then its values. Its type, which says what a generic one's
    /// cases hold.
    Cases(TypeId),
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
    /// A struct, by its type, which says what a generic one's fields hold.
    Struct(TypeId),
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
    /// Bytes past `at` written or read already, which `at` does not count
    /// yet: each value goes at `at + pend`, and `at` moves once, at `flush`.
    pend: u32,
    /// Reading the items of a list whose room was checked for all at once.
    checked: bool,
    /// What the names it reads with begin with: `rivet_` when a client
    /// remote's own function reads its buffer (`Fuse`), among its names.
    pre: &'static str,
    /// Each list value's count, by the value, when packing into a buffer of
    /// the exact size.
    counts: Vec<(String, String)>,
    /// A call that doesn't fit returns nothing, from a server remote's own
    /// function (`Hear`), rather than `false` from a reader.
    drops: bool,
    /// The values are one list whose items take the same bytes each: its
    /// count is the buffer's length over theirs, and is not packed.
    lone: bool,
}

/// The bytes the buffer a remote packs into starts with (runtime.rs, WIRE).
const FIRST_ROOM: u32 = 256;

/// The most cases of an enum written by an `if` chain on the name, not by a
/// lookup.
const FEW_CASES: usize = 4;

impl Gen<'_, '_> {
    fn line(&mut self, text: &str) {
        self.lines
            .push(format!("{}{text}", "\t".repeat(self.depth)));
    }

    fn name(&mut self, base: &str) -> String {
        loop {
            self.fresh += 1;
            let n = format!("{}{base}{}", self.pre, self.fresh);
            if self.pre.is_empty() || !self.w.taken.contains(&n) {
                return n;
            }
        }
    }

    /// One of the names it reads with: `b`, `at`, `len`, `x`, `xn`, the
    /// readers and the enums' names.
    fn n(&self, base: &str) -> String {
        format!("{}{base}", self.pre)
    }

    /// Where the next value goes, `k` bytes on.
    fn here(&self, k: u32) -> String {
        match self.pend + k {
            0 => self.n("at"),
            o => format!("{} + {o}", self.n("at")),
        }
    }

    /// Moves `at` past what was written or read since it last moved.
    fn flush(&mut self) {
        if self.pend > 0 {
            let n = std::mem::take(&mut self.pend);
            self.line(&format!("{} += {n}", self.n("at")));
        }
    }

    fn fail(&mut self, test: &str) {
        self.line(&format!("if {test} then"));
        self.depth += 1;
        self.line(if self.drops { "return" } else { "return false" });
        self.depth -= 1;
        self.line("end");
    }

    /// The most bytes a value of this shape takes, when that is known.
    fn most(&self, s: &Shape) -> Option<u32> {
        self.w.sent_shapes().size(s, INT_MOST, &mut Vec::new()).most
    }

    /// The bytes a value of this shape always takes, when they never vary.
    fn exact(&self, s: &Shape) -> Option<u32> {
        if self.w.sent_shapes().varies(s) {
            return None;
        }
        self.most(s)
    }

    /// Whether a value of this shape puts a byte or more in the buffer: an
    /// Instance goes in the table beside it, and so may a whole struct.
    fn in_buffer(&self, s: &Shape) -> bool {
        match s {
            Shape::Beside(_) => false,
            Shape::Struct(st) => self
                .w
                .field_shapes(*st)
                .iter()
                .any(|(_, t)| self.in_buffer(t)),
            _ => true,
        }
    }

    fn case_width(&self, e: EnumId) -> u32 {
        self.w.sent_shapes().case_width(e)
    }

    fn room(&mut self, n: u32) {
        self.flush();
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
            Shape::Int => {
                self.flush();
                self.line(&format!("at = int(at, {v})"));
            }
            Shape::Fixed((ty, n), _) => {
                self.line(&format!("buffer.write{ty}(out, {}, {v})", self.here(0)));
                self.pend += n;
            }
            Shape::Packed(pack) => self.pack_digits(v, pack),
            Shape::Number => {
                self.line(&format!("buffer.writef64(out, {}, {v})", self.here(0)));
                self.pend += 8;
            }
            Shape::Nearest(what, step, turn) => self.pack_steps(v, *what, *step, *turn),
            Shape::Bool => {
                self.line(&format!(
                    "buffer.writeu8(out, {}, if {v} then 1 else 0)",
                    self.here(0)
                ));
                self.pend += 1;
            }
            Shape::Case(e) => {
                let (ty, n) = self.case_type(*e);
                self.line(&format!("buffer.write{ty}(out, {}, {v})", self.here(0)));
                self.pend += n;
            }
            Shape::Cases(ty) => {
                let c = self.name("c");
                self.line(&format!("local {c} = {v}[1]"));
                self.write_case(self.w.enum_of(*ty), &c);
                self.each_case(*ty, v, &c, |g, items| {
                    for (f, t) in items {
                        g.pack_known(f, t);
                    }
                });
            }
            Shape::Vector3 | Shape::Vector2 | Shape::Color3 => {
                let parts = parts_of(s);
                let v = self.once(v);
                for (k, p) in parts.iter().enumerate() {
                    let at = self.here(k as u32 * 4);
                    self.line(&format!("buffer.writef32(out, {at}, {v}.{p})"));
                }
                self.pend += parts.len() as u32 * 4;
            }
            Shape::CFrame => {
                let c: Vec<String> = (0..12).map(|_| self.name("c")).collect();
                self.line("do");
                self.depth += 1;
                self.line(&format!("local {} = {v}:GetComponents()", c.join(", ")));
                for (k, n) in c.iter().enumerate() {
                    let at = self.here(k as u32 * 4);
                    self.line(&format!("buffer.writef32(out, {at}, {n})"));
                }
                self.depth -= 1;
                self.line("end");
                self.pend += 48;
            }
            Shape::Beside(t) => {
                let sent = if self.guarded {
                    v.to_string()
                } else {
                    self.w.sent_beside(*t, v, false)
                };
                self.line("xn += 1");
                self.line(&format!("x[xn] = {sent}"));
            }
            Shape::Opt(t) => {
                self.flush();
                self.line(&format!("if {v} == nil then"));
                self.depth += 1;
                self.line("buffer.writeu8(out, at, 0)");
                self.line("at += 1");
                self.depth -= 1;
                self.line("else");
                self.depth += 1;
                self.line("buffer.writeu8(out, at, 1)");
                self.pend = 1;
                match &**t {
                    Shape::Beside(i) if !self.guarded => {
                        let sent = self.w.sent_beside(*i, v, true);
                        self.line("xn += 1");
                        self.line(&format!("x[xn] = {sent}"));
                    }
                    t => self.pack_known(v, t),
                }
                self.flush();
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

    /// A name for a value read more than once: a field's is read once, not
    /// once a part.
    fn once(&mut self, v: &str) -> String {
        if v.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_') {
            return v.to_string();
        }
        let p = self.name("p");
        self.line(&format!("local {p} = {v}"));
        p
    }

    /// A value's numbers, each in its steps.
    fn pack_steps(&mut self, v: &str, what: Rounded, step: Step, turn: Option<Step>) {
        self.flush();
        let parts: &[&str] = match what {
            Rounded::Number => {
                self.line(&format!("at = int(at, {})", step.count(v)));
                return;
            }
            Rounded::Vector2 => &["X", "Y"],
            Rounded::Vector3 | Rounded::CFrame => &["X", "Y", "Z"],
        };
        let v = self.once(v);
        for part in parts {
            let count = step.count(&format!("{v}.{part}"));
            self.line(&format!("at = int(at, {count})"));
        }
        if what != Rounded::CFrame {
            return;
        }
        match turn {
            Some(turn) => {
                let n = turn.in_one_of_a_turn();
                self.line(&format!("at = turned(at, {v}, {n})"));
            }
            None => {
                let c: Vec<String> = (0..9).map(|_| self.name("c")).collect();
                self.line("do");
                self.depth += 1;
                self.line(&format!(
                    "local _, _, _, {} = {v}:GetComponents()",
                    c.join(", ")
                ));
                for (k, n) in c.iter().enumerate() {
                    let at = self.here(k as u32 * 4);
                    self.line(&format!("buffer.writef32(out, {at}, {n})"));
                }
                self.depth -= 1;
                self.line("end");
                self.pend += 36;
            }
        }
    }

    /// Reads a value sent in steps into a new local `v`.
    fn unpack_steps(&mut self, v: &str, what: Rounded, step: Step, turn: Option<Step>) {
        let (b, at, len) = (self.n("b"), self.n("at"), self.n("len"));
        self.flush();
        let count = match what {
            Rounded::Number => 1,
            Rounded::Vector2 => 2,
            Rounded::Vector3 | Rounded::CFrame => 3,
        };
        let readsteps = self.n("readsteps");
        let ns: Vec<String> = (0..count).map(|_| self.name("n")).collect();
        self.line(&format!("local {}", ns.join(", ")));
        for n in &ns {
            self.line(&format!("{n}, {at} = {readsteps}({b}, {at}, {len})"));
        }
        if self.guarded {
            // A count is read or nothing is, so the last one missing says
            // whether any is; a client's is also a number that ends.
            let missing: Vec<String> = ns.iter().map(|n| format!("{n} == nil")).collect();
            self.fail(&missing.join(" or "));
            self.fail(&match what {
                Rounded::Number => format!("{} * 0 ~= 0", ns[0]),
                _ => endless(&ns, FAR / (step.0 * step.0)),
            });
        }
        let values: Vec<String> = ns.iter().map(|n| step.value(n)).collect();
        match what {
            Rounded::Number => self.line(&format!("local {v} = {}", values[0])),
            Rounded::Vector2 => {
                self.line(&format!("local {v} = Vector2.new({})", values.join(", ")))
            }
            Rounded::Vector3 => {
                self.line(&format!("local {v} = vector.create({})", values.join(", ")))
            }
            Rounded::CFrame => match turn {
                Some(turn) => {
                    let q: Vec<String> = (0..4).map(|_| self.name("q")).collect();
                    self.line(&format!("local {}", q.join(", ")));
                    self.line(&format!(
                        "{}, {at} = {}({b}, {at}, {len}, {})",
                        q.join(", "),
                        self.n("readturned"),
                        turn.in_one_of_a_turn()
                    ));
                    if self.guarded {
                        self.fail(&format!("{} == nil", q[0]));
                    }
                    self.line(&format!(
                        "local {v} = CFrame.new({}, {})",
                        values.join(", "),
                        q.join(", ")
                    ));
                }
                None => {
                    self.bound(36);
                    let cs: Vec<String> = (0..9).map(|_| self.name("c")).collect();
                    let reads: Vec<String> = (0..9)
                        .map(|k| format!("buffer.readf32({b}, {})", self.here(k * 4)))
                        .collect();
                    self.line(&format!("local {} = {}", cs.join(", "), reads.join(", ")));
                    if self.guarded {
                        self.fail(&endless(&cs, FAR));
                    }
                    self.line(&format!(
                        "local {v} = CFrame.new({}, {})",
                        values.join(", "),
                        cs.join(", ")
                    ));
                    self.pend += 36;
                }
            },
        }
    }

    /// How a case's place is written and read: `u8`, or `u16` past 256
    /// cases, and its bytes.
    fn case_type(&self, e: EnumId) -> (&'static str, u32) {
        if self.case_width(e) == 1 {
            ("u8", 1)
        } else {
            ("u16", 2)
        }
    }

    /// The case of an enum with values, by its name in `v`, as its place.
    fn write_case(&mut self, e: EnumId, v: &str) {
        let def = &self.w.p.enums[e as usize];
        let (ty, n) = self.case_type(e);
        // A few cases are told apart by `==` on the name, which beats
        // looking it up in native code; more by `cases_`.
        let index = if def.cases.len() == 1 {
            "0".to_string()
        } else if def.cases.len() <= FEW_CASES {
            let last = def.cases.len() - 1;
            let mut chain = String::new();
            for (i, c) in def.cases[..last].iter().enumerate() {
                let word = if i == 0 { "if" } else { " elseif" };
                chain.push_str(&format!("{word} {v} == \"{}\" then {i}", c.name));
            }
            chain.push_str(&format!(" else {last}"));
            chain
        } else {
            format!("cases_{}[{v}]", def.name)
        };
        self.line(&format!("buffer.write{ty}(out, {}, {index})", self.here(0)));
        self.pend += n;
    }

    /// An `if` chain over the cases of an enum that hold values, by the case's
    /// name in `c`: each runs `each` with the values of `v`, in order.
    fn each_case(
        &mut self,
        ty: TypeId,
        v: &str,
        c: &str,
        mut each: impl FnMut(&mut Self, &[(String, Shape)]),
    ) {
        let def = &self.w.p.enums[self.w.enum_of(ty) as usize];
        let cases: Vec<(String, Vec<(String, Shape)>)> = def
            .cases
            .iter()
            .map(|case| case.name.clone())
            .zip(self.w.case_shapes(ty))
            .filter(|(_, fields)| !fields.is_empty())
            .collect();
        self.flush();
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
            self.flush();
            self.depth -= 1;
        }
        if !cases.is_empty() {
            self.line("end");
        }
    }

    /// A value that may take any number of bytes: it asks for its own room.
    fn pack_grown(&mut self, v: &str, s: &Shape) {
        match s {
            Shape::Str(_) => {
                self.flush();
                self.line(&format!("at = str(at, {v})"));
            }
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
                self.pend = 1;
                self.pack_all(&[(v.to_string(), (**t).clone())]);
                self.flush();
                self.depth -= 1;
                self.line("end");
            }
            Shape::Cases(ty) => {
                self.flush();
                let e = self.w.enum_of(*ty);
                let c = self.name("c");
                self.line(&format!("local {c} = {v}[1]"));
                self.room(self.case_width(e));
                self.write_case(e, &c);
                self.each_case(*ty, v, &c, |g, items| g.pack_all(items));
            }
            Shape::List(t, _) => {
                self.flush();
                let (l, i, item) = (self.name("l"), self.name("i"), self.name("v"));
                // In a buffer of the exact size, the list's count is known.
                let known = self
                    .counts
                    .iter()
                    .find(|(x, _)| x == v)
                    .map(|c| c.1.clone());
                let n = match known {
                    Some(n) => {
                        self.line(&format!("local {l} = {v}"));
                        n
                    }
                    None => {
                        let n = self.name("n");
                        self.line(&format!("local {l} = {v}"));
                        self.line(&format!("local {n} = #{l}"));
                        n
                    }
                };
                // Items whose most bytes are known ask for room once, for
                // them all and the count.
                let most = self.most(t).filter(|&m| m > 0);
                match most {
                    _ if self.fixed => {}
                    Some(m) => {
                        self.first = false;
                        self.line(&format!("if at + 8 + {n} * {m} > room then"));
                        self.line(&format!("\tgrow(at + 8 + {n} * {m})"));
                        self.line("end");
                    }
                    None => self.room(8),
                }
                if !self.lone {
                    self.line(&format!("at = uint(out, at, {n})"));
                }
                self.line(&format!("for {i} = 1, {n} do"));
                self.depth += 1;
                self.line(&format!("local {item} = {l}[{i}]"));
                if most.is_some() {
                    self.pack_known(&item, t);
                } else {
                    self.pack_all(&[(item, (**t).clone())]);
                }
                self.flush();
                self.depth -= 1;
                self.line("end");
            }
            Shape::Map(k, t, _) => {
                self.flush();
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
                self.line(&format!("at = uint(out, at, {n})"));
                self.line(&format!("for {key}, {val} in {m} do"));
                self.depth += 1;
                self.pack_all(&[(key, (**k).clone()), (val, (**t).clone())]);
                self.flush();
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
    fn fields(&self, v: &str, ty: TypeId) -> Vec<(String, Shape)> {
        self.w
            .field_shapes(ty)
            .into_iter()
            .map(|(n, t)| match t {
                Shape::Packed(_) => (v.to_string(), t),
                _ => (format!("{v}{}", field_access(&n)), t),
            })
            .collect()
    }

    /// The fields of a pack, read from the struct `v`, written as one
    /// number: each digit times its scale, summed.
    fn pack_digits(&mut self, v: &str, pack: &Pack) {
        let mut terms = Vec::new();
        for (d, scale) in pack.digits.iter().zip(pack.scales()) {
            if d.n == 1 {
                continue;
            }
            let field = format!("{v}{}", field_access(&d.name));
            let times = |x: String| {
                if scale == 1 {
                    x
                } else {
                    format!("{x} * {scale}")
                }
            };
            terms.push(match d.kind {
                DigitKind::Bool => format!("(if {field} then {scale} else 0)"),
                DigitKind::Int(lo) if lo != 0.0 => {
                    let from = if lo < 0.0 {
                        format!("{field} + {}", whole(-lo))
                    } else {
                        format!("{field} - {}", whole(lo))
                    };
                    if scale == 1 {
                        from
                    } else {
                        times(format!("({from})"))
                    }
                }
                _ => times(field),
            });
        }
        let sum = if terms.is_empty() {
            "0".to_string()
        } else {
            terms.join(" + ")
        };
        match *pieces(pack.bytes) {
            [(ty, _, _)] => {
                self.line(&format!("buffer.write{ty}(out, {}, {sum})", self.here(0)));
            }
            [(low, _, _), (high, at, scale)] => {
                let n = self.name("p");
                self.line(&format!("local {n} = {sum}"));
                self.line(&format!(
                    "buffer.write{low}(out, {}, {n} % {scale})",
                    self.here(0)
                ));
                self.line(&format!(
                    "buffer.write{high}(out, {}, {n} // {scale})",
                    self.here(at)
                ));
            }
            _ => unreachable!(),
        }
        self.pend += pack.bytes;
    }

    /// Reads a pack's number and each of its fields that has a local into
    /// it, in order. A client's number must be below the count of values
    /// the digits make, so each field is within its bounds.
    fn unpack_digits(&mut self, pack: &Pack, locals: &[Option<&str>]) {
        let b = self.n("b");
        self.bound(pack.bytes);
        let w = self.name("w");
        let reads: Vec<String> = pieces(pack.bytes)
            .iter()
            .map(|&(ty, at, scale)| {
                let read = format!("buffer.read{ty}({b}, {})", self.here(at));
                if scale == 1 {
                    read
                } else {
                    format!("{read} * {scale}")
                }
            })
            .collect();
        self.line(&format!("local {w} = {}", reads.join(" + ")));
        self.pend += pack.bytes;
        let count = pack.count();
        if self.guarded && (count as u128) < 1u128 << (8 * pack.bytes) {
            self.fail(&format!("{w} >= {count}"));
        }
        for ((d, scale), local) in pack.digits.iter().zip(pack.scales()).zip(locals) {
            let Some(local) = local else {
                continue;
            };
            let digit = if d.n == 1 {
                "0".to_string()
            } else {
                let down = if scale == 1 {
                    w.clone()
                } else {
                    format!("{w} // {scale}")
                };
                // The top digit is what is left: the number is below the
                // count.
                if scale * d.n == count {
                    down
                } else {
                    format!("{down} % {}", d.n)
                }
            };
            let value = match d.kind {
                DigitKind::Int(lo) if d.n == 1 => whole(lo),
                DigitKind::Int(lo) if lo > 0.0 => format!("{digit} + {}", whole(lo)),
                DigitKind::Int(lo) if lo < 0.0 => format!("{digit} - {}", whole(-lo)),
                DigitKind::Bool => format!("{digit} == 1"),
                _ => digit,
            };
            self.line(&format!("local {local} = {value}"));
        }
    }

    /// Room for `n` bytes to read at `at`, when reading a client's buffer.
    fn bound(&mut self, n: u32) {
        if self.guarded && !self.fixed && !self.checked {
            let len = self.n("len");
            self.fail(&format!("{} > {len}", self.here(n)));
        }
    }

    /// Reads an enum's case into a new local `v`, as its place from 0; a
    /// client's is checked to be one of the cases.
    fn read_case(&mut self, e: EnumId, v: &str) {
        let count = self.w.p.enums[e as usize].cases.len();
        let (ty, width) = self.case_type(e);
        self.bound(width);
        let b = self.n("b");
        self.line(&format!(
            "local {v} = buffer.read{ty}({b}, {})",
            self.here(0)
        ));
        self.pend += width;
        if self.guarded && count < 1 << (8 * width) {
            self.fail(&format!("{v} > {}", count - 1));
        }
    }

    /// Reads one value into a new local `v`.
    fn unpack(&mut self, v: &str, s: &Shape) {
        let (b, at, len) = (self.n("b"), self.n("at"), self.n("len"));
        let (x, xn) = (self.n("x"), self.n("xn"));
        let (readint, readuint) = (self.n("readint"), self.n("readuint"));
        match s {
            Shape::Int => {
                self.flush();
                self.line(&format!("local {v}"));
                self.line(&format!("{v}, {at} = {readint}({b}, {at}, {len})"));
                if self.guarded {
                    self.fail(&format!("{v} == nil"));
                }
            }
            Shape::Fixed((ty, n), bounds) => {
                self.bound(*n);
                self.line(&format!(
                    "local {v} = buffer.read{ty}({b}, {})",
                    self.here(0)
                ));
                self.pend += n;
                // A client's field holds only what the program puts in it,
                // as a packed one does.
                let (lo, hi) = width_bounds((ty, *n));
                if self.guarded {
                    let mut out = Vec::new();
                    if bounds.lo > lo {
                        out.push(format!("{v} < {}", whole(bounds.lo)));
                    }
                    if bounds.hi < hi {
                        out.push(format!("{v} > {}", whole(bounds.hi)));
                    }
                    if !out.is_empty() {
                        self.fail(&out.join(" or "));
                    }
                }
            }
            Shape::Packed(_) => unreachable!("a pack is read with its struct"),
            Shape::Number => {
                self.bound(8);
                self.line(&format!(
                    "local {v} = buffer.readf64({b}, {})",
                    self.here(0)
                ));
                self.pend += 8;
                if self.guarded {
                    self.fail(&format!("{v} * 0 ~= 0"));
                }
            }
            Shape::Nearest(what, step, turn) => self.unpack_steps(v, *what, *step, *turn),
            Shape::Bool => {
                self.bound(1);
                let here = self.here(0);
                if self.guarded {
                    let c = self.name("c");
                    self.line(&format!("local {c} = buffer.readu8({b}, {here})"));
                    self.fail(&format!("{c} > 1"));
                    self.line(&format!("local {v} = {c} == 1"));
                } else {
                    self.line(&format!("local {v} = buffer.readu8({b}, {here}) == 1"));
                }
                self.pend += 1;
            }
            Shape::Case(e) => self.read_case(*e, v),
            Shape::Cases(ty) => {
                let e = self.w.enum_of(*ty);
                let c = self.name("c");
                self.read_case(e, &c);
                self.flush();
                self.line(&format!("local {v}"));
                let cases: Vec<CaseShapes> = self.w.p.enums[e as usize]
                    .cases
                    .iter()
                    .enumerate()
                    .map(|(i, case)| (i as u32, case.name.clone()))
                    .zip(self.w.case_shapes(*ty))
                    .map(|((i, n), f)| (i, n, f))
                    .collect();
                for (k, (i, name, fields)) in cases.iter().enumerate() {
                    if cases.len() == 1 {
                        self.line("do");
                    } else if k + 1 == cases.len() {
                        self.line("else");
                    } else {
                        let word = if k == 0 { "if" } else { "elseif" };
                        self.line(&format!("{word} {c} == {i} then"));
                    }
                    self.depth += 1;
                    if fields.is_empty() {
                        // A case with no values is the side's one table for
                        // it, when it has one, so `==` holds.
                        let made = match self.w.declared_cases.get(&(e, *i)) {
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
                    self.flush();
                    self.depth -= 1;
                }
                self.line("end");
            }
            Shape::Vector3 | Shape::Vector2 | Shape::Color3 | Shape::CFrame => {
                // `vector.create` is Roblox's Vector3 made by a fast call.
                let (make, n, check) = match s {
                    Shape::Vector3 => (
                        "vector.create",
                        3,
                        Some(format!("vector.dot({v}, {v}) * 0 ~= 0")),
                    ),
                    Shape::Vector2 => ("Vector2.new", 2, None),
                    Shape::Color3 => (
                        "Color3.new",
                        3,
                        Some(format!("({v}.R + {v}.G + {v}.B) * 0 ~= 0")),
                    ),
                    _ => ("CFrame.new", 12, None),
                };
                self.bound(n * 4);
                let reads: Vec<String> = (0..n)
                    .map(|k| format!("buffer.readf32({b}, {})", self.here(k * 4)))
                    .collect();
                if check.is_none() && self.guarded {
                    // A CFrame's twelve numbers, and a Vector2's two, are checked
                    // before it is made.
                    let cs: Vec<String> = (0..n).map(|_| self.name("c")).collect();
                    self.line(&format!("local {} = {}", cs.join(", "), reads.join(", ")));
                    self.fail(&endless(&cs, FAR));
                    self.line(&format!("local {v} = {make}({})", cs.join(", ")));
                } else {
                    self.line(&format!("local {v} = {make}({})", reads.join(", ")));
                }
                self.pend += n * 4;
                if self.guarded
                    && let Some(c) = check
                {
                    self.fail(&c);
                }
            }
            Shape::Str(cap) => {
                self.flush();
                let n = self.name("n");
                self.line(&format!("local {n}"));
                self.line(&format!("{n}, {at} = {readuint}({b}, {at}, {len})"));
                if self.guarded {
                    self.fail(&format!(
                        "{n} == nil or {n} > {} or {at} + {n} > {len}",
                        *cap as u64 * 4
                    ));
                }
                self.line(&format!("local {v} = buffer.readstring({b}, {at}, {n})"));
                self.line(&format!("{at} += {n}"));
                if self.guarded {
                    self.fail(&format!("(utf8.len({v}) or {}) > {cap}", *cap as u64 + 1));
                }
            }
            Shape::Beside(t) => {
                self.line(&format!("{xn} += 1"));
                self.line(&format!("local {v} = {x}[{xn}]"));
                if self.guarded {
                    let test = self.w.check(*t, v);
                    self.fail(&format!("not ({test})"));
                }
            }
            Shape::Opt(t) => {
                self.bound(1);
                let (tag, got) = (self.name("t"), self.name("v"));
                self.line(&format!("local {v}"));
                self.line(&format!(
                    "local {tag} = buffer.readu8({b}, {})",
                    self.here(0)
                ));
                self.pend += 1;
                self.flush();
                self.line(&format!("if {tag} == 1 then"));
                self.depth += 1;
                self.unpack(&got, t);
                self.line(&format!("{v} = {got}"));
                self.flush();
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
                self.flush();
                let (n, i, item) = (self.name("n"), self.name("i"), self.name("v"));
                // Items of the same bytes each are checked for room once.
                let each = self.exact(t).filter(|&e| e > 0);
                let was = self.checked;
                if self.lone
                    && let Some(e) = each
                {
                    // The count is the buffer's length over the items'.
                    self.line(&format!("local {n} = {len} // {e}"));
                    if self.guarded {
                        self.fail(&format!("{len} % {e} ~= 0 or {n} > {cap}"));
                        self.checked = true;
                    }
                } else {
                    self.line(&format!("local {n}"));
                    self.line(&format!("{n}, {at} = {readuint}({b}, {at}, {len})"));
                }
                if self.guarded && !(self.lone && each.is_some()) {
                    // Items beside the buffer take none of it: the table
                    // beside holds them, and each is checked as it is read.
                    let room = match each {
                        Some(e) => format!(" or {n} * {e} > {len} - {at}"),
                        None if self.in_buffer(t) => format!(" or {n} > {len} - {at}"),
                        None => String::new(),
                    };
                    self.fail(&format!("{n} == nil or {n} > {cap}{room}"));
                    self.checked = was || each.is_some();
                }
                self.line(&format!("local {v} = table.create({n})"));
                self.line(&format!("for {i} = 1, {n} do"));
                self.depth += 1;
                self.unpack(&item, t);
                self.line(&format!("{v}[{i}] = {item}"));
                self.flush();
                self.depth -= 1;
                self.line("end");
                self.checked = was;
            }
            Shape::Map(k, t, cap) => {
                self.flush();
                let (n, key, val) = (self.name("n"), self.name("k"), self.name("v"));
                self.line(&format!("local {n}"));
                self.line(&format!("{n}, {at} = {readuint}({b}, {at}, {len})"));
                if self.guarded {
                    self.fail(&format!("{n} == nil or {n} > {cap} or {n} > {len} - {at}"));
                }
                self.line(&format!("local {v} = {{}}"));
                self.line(&format!("for _ = 1, {n} do"));
                self.depth += 1;
                self.unpack(&key, k);
                self.unpack(&val, t);
                self.line(&format!("{v}[{key}] = {val}"));
                self.flush();
                self.depth -= 1;
                self.line("end");
            }
            Shape::Struct(st) => {
                let fields = self.w.field_shapes(*st);
                self.line(&format!("local {v}"));
                self.line("do");
                self.depth += 1;
                let mut got = Vec::new();
                for (n, t) in &fields {
                    if let Shape::Packed(pack) = t {
                        let read: Vec<(String, String)> = pack
                            .digits
                            .iter()
                            .map(|d| (d.name.clone(), self.name("v")))
                            .collect();
                        let locals: Vec<Option<&str>> =
                            read.iter().map(|(_, l)| Some(l.as_str())).collect();
                        self.unpack_digits(pack, &locals);
                        got.extend(read);
                        continue;
                    }
                    let local = self.name("v");
                    self.unpack(&local, t);
                    got.push((n.clone(), local));
                }
                got.extend(self.w.left_out(*st));
                let mut parts = Vec::new();
                for (n, value) in got {
                    if is_luau_name(&n) {
                        parts.push(format!("{n} = {value}"));
                    } else {
                        parts.push(format!("[\"{n}\"] = {value}"));
                    }
                }
                self.line(&format!("{v} = {{{}}}", parts.join(", ")));
                self.depth -= 1;
                self.line("end");
            }
        }
    }
}

/// How the values that a program's remotes carry are packed, by their type:
/// what this file writes, and what the editor says of a remote's bytes.
pub(crate) struct Shapes<'a> {
    pub p: &'a Program,
    /// The bounds of each struct's int field (`ranges::int_fields`).
    pub bounds: &'a HashMap<(StructId, usize), Bounds>,
}

/// The bytes a value takes: the least, and the most when it has one.
#[derive(Clone, Copy, Debug, PartialEq, Default)]
pub struct Size {
    pub least: u32,
    pub most: Option<u32>,
}

impl Size {
    pub fn just(n: u32) -> Size {
        Size {
            least: n,
            most: Some(n),
        }
    }

    pub fn and(self, o: Size) -> Size {
        Size {
            least: self.least + o.least,
            most: self.most.zip(o.most).map(|(a, b)| a + b),
        }
    }
}

impl Shape {
    /// The shape with its numbers sent in steps: a list's, a map's and an
    /// optional's too.
    fn rounded(self, step: Step, turn: Option<Step>) -> Shape {
        match self {
            Shape::Number => Shape::Nearest(Rounded::Number, step, None),
            Shape::Vector3 => Shape::Nearest(Rounded::Vector3, step, None),
            Shape::Vector2 => Shape::Nearest(Rounded::Vector2, step, None),
            Shape::CFrame => Shape::Nearest(Rounded::CFrame, step, turn),
            Shape::Opt(t) => Shape::Opt(Box::new(t.rounded(step, turn))),
            Shape::List(t, cap) => Shape::List(Box::new(t.rounded(step, turn)), cap),
            Shape::Map(k, v, cap) => Shape::Map(k, Box::new(v.rounded(step, turn)), cap),
            other => other,
        }
    }
}

impl Shapes<'_> {
    /// What a struct or an enum that a remote carries holds.
    fn held(&self, ty: TypeId) -> &[TypeId] {
        self.p.carried.get(&ty).map_or(&[], |held| held)
    }

    /// The bytes a value of the shape takes. An int's most is `int`. A type
    /// that holds itself, found among those it is `within`, is a mistake the
    /// checker told: it takes no known bytes.
    pub fn size(&self, s: &Shape, int: u32, within: &mut Vec<TypeId>) -> Size {
        let steps = |n: u32| Size {
            least: n,
            most: Some(n * int),
        };
        match s {
            Shape::Int => steps(1),
            Shape::Fixed((_, n), _) => Size::just(*n),
            Shape::Packed(pack) => Size::just(pack.bytes),
            Shape::Number => Size::just(8),
            Shape::Nearest(what, _, turn) => match (what, turn) {
                (Rounded::Number, _) => steps(1),
                (Rounded::Vector2, _) => steps(2),
                (Rounded::Vector3, _) => steps(3),
                (Rounded::CFrame, None) => steps(3).and(Size::just(36)),
                (Rounded::CFrame, Some(_)) => steps(6).and(Size::just(1)),
            },
            Shape::Bool => Size::just(1),
            Shape::Case(e) => Size::just(self.case_width(*e)),
            Shape::Vector3 | Shape::Color3 => Size::just(12),
            Shape::Vector2 => Size::just(8),
            Shape::CFrame => Size::just(48),
            Shape::Beside(_) => Size::just(0),
            Shape::Str(_) | Shape::List(..) | Shape::Map(..) => Size {
                least: 1,
                most: None,
            },
            Shape::Opt(t) => Size {
                least: 1,
                most: self.size(t, int, within).most.map(|m| m + 1),
            },
            Shape::Struct(ty) | Shape::Cases(ty) if self.p.holds_itself(*ty, within) => {
                Size::default()
            }
            Shape::Struct(ty) => {
                within.push(*ty);
                let size = self.sum(&self.field_shapes(*ty), int, within);
                within.pop();
                size
            }
            Shape::Cases(ty) => {
                within.push(*ty);
                let cases = self.case_shapes(*ty);
                let sizes: Vec<Size> = cases.iter().map(|c| self.sum(c, int, within)).collect();
                within.pop();
                Size::just(self.case_width(self.enum_of(*ty))).and(Size {
                    least: sizes.iter().map(|s| s.least).min().unwrap_or(0),
                    most: sizes
                        .iter()
                        .map(|s| s.most)
                        .try_fold(0, |a, m| m.map(|m| a.max(m))),
                })
            }
        }
    }

    fn sum(&self, fields: &[(String, Shape)], int: u32, within: &mut Vec<TypeId>) -> Size {
        fields.iter().fold(Size::just(0), |sum, (_, t)| {
            sum.and(self.size(t, int, within))
        })
    }

    /// Whether values of the shape can take different bytes, though each
    /// takes at most `size`'s.
    fn varies(&self, s: &Shape) -> bool {
        match s {
            Shape::Int
            | Shape::Nearest(..)
            | Shape::Opt(_)
            | Shape::Str(_)
            | Shape::List(..)
            | Shape::Map(..)
            | Shape::Cases(_) => true,
            Shape::Struct(st) => self.field_shapes(*st).iter().any(|(_, t)| self.varies(t)),
            _ => false,
        }
    }

    /// The bytes of an enum's case.
    fn case_width(&self, e: EnumId) -> u32 {
        if self.p.enums[e as usize].cases.len() <= 256 {
            1
        } else {
            2
        }
    }

    /// How a value of this type is packed. `cap` is `@limit`'s for it: the
    /// most characters of a string, or items of a list or map, a client may
    /// send in it. What it holds has the usual caps.
    pub fn shape(&self, ty: TypeId, cap: Option<u32>) -> Shape {
        use crate::typed::{ITEM_CAP, STRING_CAP};
        match self.p.types.get(ty) {
            Ty::Int => Shape::Int,
            Ty::Number | Ty::Moment => Shape::Number,
            Ty::Bool => Shape::Bool,
            Ty::String | Ty::Rich => Shape::Str(cap.unwrap_or(STRING_CAP)),
            Ty::OwnEnum(e, _) if self.p.enums[*e as usize].has_data() => Shape::Cases(ty),
            Ty::OwnEnum(e, _) => Shape::Case(*e),
            Ty::Data(d, _) => match crate::roblox::api().datatypes[*d as usize].name.as_str() {
                "Vector3" => Shape::Vector3,
                "Vector2" => Shape::Vector2,
                "Color3" => Shape::Color3,
                "CFrame" => Shape::CFrame,
                _ => Shape::Beside(ty),
            },
            Ty::Optional(t) => Shape::Opt(Box::new(self.shape(*t, cap))),
            Ty::List(t) => Shape::List(Box::new(self.shape(*t, None)), cap.unwrap_or(ITEM_CAP)),
            Ty::Map(k, v) => Shape::Map(
                Box::new(self.shape(*k, None)),
                Box::new(self.shape(*v, None)),
                cap.unwrap_or(ITEM_CAP),
            ),
            Ty::Struct(..) => Shape::Struct(ty),
            _ => Shape::Beside(ty),
        }
    }

    /// A struct's fields that are sent, in the order written, each with the
    /// shape it takes alone: an int field its fixed width when it has one.
    pub fn each_field(&self, ty: TypeId) -> Vec<(String, Shape)> {
        let &Ty::Struct(s, _) = self.p.types.get(ty) else {
            unreachable!("only a struct has fields")
        };
        let def = &self.p.structs[s as usize];
        def.fields
            .iter()
            .zip(self.held(ty))
            .enumerate()
            .filter(|(_, ((n, _, _), _))| !def.unsent(n))
            .map(|(i, ((n, _, _), t))| {
                let shape = match self.bounds.get(&(s, i)).and_then(|&b| Some((width(b)?, b))) {
                    Some((w, b)) => Shape::Fixed(w, b),
                    None => self.shape(*t, None),
                };
                let shape = match def.sent(n) {
                    Some(Sent::Nearest { step, turn }) => shape.rounded(Step(step), turn.map(Step)),
                    _ => shape,
                };
                (n.to_string(), shape)
            })
            .collect()
    }

    /// A struct's fields as a remote packs them: `each_field`, where those
    /// next to each other whose bounds multiply to fit fewer bytes are one
    /// `Pack`, with no name, in place of them.
    fn field_shapes(&self, ty: TypeId) -> Vec<(String, Shape)> {
        let one = self.each_field(ty);
        // Each field that can be a digit, with the bytes it takes alone.
        let digits: Vec<Option<(Digit, u32)>> = one
            .iter()
            .map(|(name, shape)| {
                let (kind, n, alone) = match shape {
                    Shape::Fixed((_, bytes), b) => {
                        (DigitKind::Int(b.lo), (b.hi - b.lo) as u64 + 1, *bytes)
                    }
                    Shape::Bool => (DigitKind::Bool, 2, 1),
                    Shape::Case(e) => {
                        let cases = self.p.enums[*e as usize].cases.len();
                        (
                            DigitKind::Case,
                            cases.max(1) as u64,
                            if cases <= 256 { 1 } else { 2 },
                        )
                    }
                    _ => return None,
                };
                let name = name.clone();
                Some((Digit { name, kind, n }, alone))
            })
            .collect();
        let mut out = Vec::new();
        let mut i = 0;
        while i < one.len() {
            if digits[i].is_none() {
                out.push(one[i].clone());
                i += 1;
                continue;
            }
            let mut j = i;
            while j < one.len() && digits[j].is_some() {
                j += 1;
            }
            let run: Vec<&(Digit, u32)> = digits[i..j].iter().flatten().collect();
            for (start, end) in pack_run(&run) {
                if end - start == 1 {
                    out.push(one[i + start].clone());
                } else {
                    let digits: Vec<Digit> = run[start..end].iter().map(|d| d.0.clone()).collect();
                    let count = digits.iter().map(|d| d.n as u128).product();
                    let bytes = bytes_for(count).expect("a pack fits its bytes");
                    out.push((String::new(), Shape::Packed(Pack { digits, bytes })));
                }
            }
            i = j;
        }
        out
    }

    /// The shapes of each case's values, in order, case by case.
    pub fn case_shapes(&self, ty: TypeId) -> Vec<Vec<(String, Shape)>> {
        let mut held = self.held(ty).iter();
        self.p.enums[self.enum_of(ty) as usize]
            .cases
            .iter()
            .map(|c| {
                c.fields
                    .iter()
                    .zip(held.by_ref())
                    .map(|((n, _), &t)| (n.clone(), self.shape(t, None)))
                    .collect()
            })
            .collect()
    }

    /// The enum a type is.
    pub fn enum_of(&self, ty: TypeId) -> EnumId {
        match self.p.types.get(ty) {
            Ty::OwnEnum(e, _) => *e,
            _ => unreachable!("only an enum has cases"),
        }
    }
}

impl Writer<'_> {
    pub(super) fn sent_shapes(&self) -> Shapes<'_> {
        Shapes {
            p: self.p,
            bounds: &self.facts.bounds,
        }
    }

    fn field_shapes(&self, ty: TypeId) -> Vec<(String, Shape)> {
        self.sent_shapes().field_shapes(ty)
    }

    fn case_shapes(&self, ty: TypeId) -> Vec<Vec<(String, Shape)>> {
        self.sent_shapes().case_shapes(ty)
    }

    fn enum_of(&self, ty: TypeId) -> EnumId {
        self.sent_shapes().enum_of(ty)
    }

    /// Notes the default of each field that no remote sends, written out.
    pub(super) fn note_unsent(&mut self) {
        let mut found = Vec::new();
        for &ty in self.p.carried.keys() {
            let &Ty::Struct(s, _) = self.p.types.get(ty) else {
                continue;
            };
            let def = &self.p.structs[s as usize];
            for (name, _, default) in &def.fields {
                if let Some(d) = default.filter(|_| def.unsent(name)) {
                    found.push(((s, *name), d));
                }
            }
        }
        for (field, default) in found {
            let value = self.value(default).text;
            self.unsent.insert(field, value);
        }
    }

    /// The fields of a struct that no remote sends, each with its default.
    pub(super) fn left_out(&self, ty: TypeId) -> Vec<(String, String)> {
        let &Ty::Struct(s, _) = self.p.types.get(ty) else {
            return Vec::new();
        };
        let def = &self.p.structs[s as usize];
        def.fields
            .iter()
            .filter(|(n, _, d)| def.unsent(n) && d.is_some())
            .map(|(n, _, _)| (n.to_string(), self.unsent[&(s, *n)].clone()))
            .collect()
    }

    /// Which client remotes on this side have their function read the buffer
    /// itself (`Fuse`).
    pub(super) fn plan_fuses(&self, remotes: &[FnId]) -> HashMap<FnId, Fuse> {
        remotes
            .iter()
            .filter_map(|&f| self.plan_fuse(f).map(|z| (f, z)))
            .collect()
    }

    fn plan_fuse(&self, f: FnId) -> Option<Fuse> {
        let p = self.p;
        let func = &p.fns[f as usize];
        if self.side != Side::Client
            || self.play
            || self.testing
            || func.remote != Remote::Client
            || func.latest
            || !self.packs(f)
        {
            return None;
        }
        let &list = self.wire_values(f).last()?;
        let Ty::List(t) = p.types.get(p.locals[list as usize].ty) else {
            return None;
        };
        let &Ty::Struct(s, _) = p.types.get(*t) else {
            return None;
        };
        if self.storage.columns.contains_key(&list) {
            return None;
        }
        let is = |e, l: LocalId| matches!(p.expr(e).kind, TExprKind::Local(x) if x == l);
        // The one `for` over the list, at the function's top level, and the
        // list read nowhere else.
        let mut found = None;
        for st in &func.body.stmts {
            if let TStmt::Each {
                key: None,
                var: Some(item),
                list: over,
                body,
                ..
            } = st
                && is(*over, list)
            {
                found = Some((*item, body));
            }
        }
        let (item, body) = found?;
        let mut uses = 0;
        p.each_expr_in_block(&func.body, &mut |e| uses += is(e, list) as usize);
        if uses != 1 || self.storage.items.contains_key(&item) {
            return None;
        }
        // The item has only its fields read.
        let (mut whole, mut read) = (0, Vec::new());
        p.each_expr_in_block(body, &mut |e| match &p.expr(e).kind {
            TExprKind::Local(x) if *x == item => whole += 1,
            TExprKind::Field(o, name) if is(*o, item) => read.push(name.to_string()),
            _ => {}
        });
        if whole != read.len() {
            return None;
        }
        // A Vector3, Vector2 or Color3 field read only by its parts, as is
        // or through names given it that are never written, is read as its
        // parts.
        let mut part_of: HashMap<TExprId, Vec<String>> = HashMap::default();
        let mut local_uses: HashMap<LocalId, usize> = HashMap::default();
        p.each_expr_in_block(body, &mut |e| match &p.expr(e).kind {
            TExprKind::Field(o, part) => part_of.entry(*o).or_default().push(part.to_string()),
            TExprKind::Local(l) => *local_uses.entry(*l).or_default() += 1,
            _ => {}
        });
        let mut lets: Vec<(LocalId, TExprId)> = Vec::new();
        let mut written: Vec<LocalId> = Vec::new();
        stmts_within(p, body, &mut |st| match st {
            TStmt::Let { local, value, .. } => lets.push((*local, *value)),
            TStmt::Assign {
                place: Place::Local(l),
                ..
            } => written.push(*l),
            _ => {}
        });
        let only_parts = |e: TExprId, names: &[&str]| {
            let used = part_of.get(&e).map_or(0, |v| v.len());
            used > 0 && part_of[&e].iter().all(|n| names.contains(&n.as_str()))
        };
        let shapes = self.field_shapes(*t);
        let mut parts: HashMap<String, Vec<(String, String)>> = HashMap::default();
        let mut aliases: HashMap<LocalId, crate::name::Name> = HashMap::default();
        for (name, shape) in &shapes {
            let names = parts_of(shape);
            if names.is_empty() || !read.contains(name) {
                continue;
            }
            let mut found = Vec::new();
            let mut fits = true;
            p.each_expr_in_block(body, &mut |e| {
                if let TExprKind::Field(o, f) = &p.expr(e).kind
                    && f == name
                    && is(*o, item)
                {
                    if only_parts(e, names) {
                        return;
                    }
                    // `let at = e.at`, where `at` has only its parts read.
                    match lets.iter().find(|(_, v)| *v == e) {
                        Some(&(a, _))
                            if !written.contains(&a)
                                && local_uses.get(&a).copied().unwrap_or(0)
                                    == part_of
                                        .iter()
                                        .filter(|(o, _)| is(**o, a))
                                        .map(|(_, v)| v.len())
                                        .sum::<usize>()
                                && part_of
                                    .iter()
                                    .filter(|(o, _)| is(**o, a))
                                    .all(|(o, _)| only_parts(*o, names)) =>
                        {
                            found.push(a)
                        }
                        _ => fits = false,
                    }
                }
            });
            if fits {
                parts.insert(name.clone(), Vec::new());
                for a in found {
                    aliases.insert(a, name.as_str().into());
                }
            }
        }
        let base = &self.names[item as usize];
        let mut taken: Vec<String> = Vec::new();
        let mut free = |n: String| {
            let mut n = n;
            while self.taken.contains(&n) || taken.contains(&n) {
                n.push('_');
            }
            taken.push(n.clone());
            n
        };
        let mut fields: HashMap<String, String> = HashMap::default();
        // Each field with its shape, a packed one's digits each by name, and
        // one that is never sent as any that is read whole.
        let unsent = self.left_out(*t);
        let mut each: Vec<(&String, &Shape)> = Vec::new();
        each.extend(unsent.iter().map(|(name, _)| (name, &Shape::Number)));
        for (name, shape) in &shapes {
            match shape {
                Shape::Packed(pack) => each.extend(pack.digits.iter().map(|d| (&d.name, shape))),
                _ => each.push((name, shape)),
            }
        }
        for (name, shape) in each {
            if !read.contains(name) {
                continue;
            }
            let field = if is_luau_name(name) {
                format!("{base}_{name}")
            } else {
                let i = p.structs[s as usize]
                    .fields
                    .iter()
                    .position(|f| &f.0 == name);
                format!("{base}_{}", i.unwrap_or(0))
            };
            if let Some(list) = parts.get_mut(name) {
                for part in parts_of(shape) {
                    list.push((part.to_string(), free(format!("{field}_{part}"))));
                }
            } else {
                fields.insert(name.clone(), free(field));
            }
        }
        let each = self.reader().exact(&Shape::Struct(*t)).filter(|&n| n > 0);
        Some(Fuse {
            list,
            item,
            ty: *t,
            fields,
            parts,
            aliases,
            each,
        })
    }

    /// A remote whose values all take the same bytes every call and are each
    /// one number, an enum's case, a bool or a vector: its call packs them
    /// where it is made, into a buffer of their size, with no packer called.
    /// The size, and each value's place and slot.
    pub(super) fn in_place(&self, f: FnId) -> Option<(u32, Vec<(u32, Slot)>)> {
        let func = &self.p.fns[f as usize];
        if func.latest || func.ret != crate::types::UNIT || !self.packs(f) {
            return None;
        }
        let mut at = 0;
        let mut slots = Vec::new();
        for shape in self.remote_shapes(f) {
            let (slot, n) = match &shape {
                Shape::Case(e) if self.p.enums[*e as usize].cases.len() <= 256 => {
                    (Slot::As("u8"), 1)
                }
                Shape::Case(_) => (Slot::As("u16"), 2),
                Shape::Number => (Slot::As("f64"), 8),
                Shape::Bool => (Slot::Bool, 1),
                Shape::Vector3 | Shape::Vector2 | Shape::Color3 => {
                    let parts = parts_of(&shape);
                    (Slot::Parts(parts), 4 * parts.len() as u32)
                }
                _ => return None,
            };
            slots.push((at, slot));
            at += n;
        }
        Some((at, slots))
    }

    /// The bytes of each item of a remote whose only value is a list of
    /// items that each take the same bytes: its count is the buffer's length
    /// over theirs, so it is not packed.
    pub(super) fn lone_list(&self, f: FnId) -> Option<u32> {
        if self.p.fns[f as usize].latest {
            return None;
        }
        match self.remote_shapes(f).as_slice() {
            [Shape::List(t, _)] => self.reader().exact(t).filter(|&n| n > 0),
            _ => None,
        }
    }

    /// Which server remotes on this side have their function read the buffer
    /// itself (`Hear`): each that packs and gives back nothing.
    pub(super) fn plan_hears(&self, remotes: &[FnId]) -> HashMap<FnId, Hear> {
        remotes
            .iter()
            .filter_map(|&f| self.plan_hear(f).map(|h| (f, h)))
            .collect()
    }

    fn plan_hear(&self, f: FnId) -> Option<Hear> {
        let p = self.p;
        let func = &p.fns[f as usize];
        if self.side != Side::Server
            || self.testing
            || func.remote != Remote::Server
            || func.product.is_some()
            || func.ret != crate::types::UNIT
            || !self.packs(f)
        {
            return None;
        }
        let mut hear = Hear::default();
        let values = self.wire_values(f);
        for (&l, shape) in values.iter().zip(self.remote_shapes(f)) {
            if !matches!(shape, Shape::Vector3) {
                continue;
            }
            // Every use of the value is a read of one of its parts.
            let (mut uses, mut parts) = (0, 0);
            p.each_expr_in_block(&func.body, &mut |e| match &p.expr(e).kind {
                TExprKind::Local(x) if *x == l => uses += 1,
                TExprKind::Field(o, part)
                    if matches!(p.expr(*o).kind, TExprKind::Local(x) if x == l)
                        && matches!(part.as_str(), "X" | "Y" | "Z") =>
                {
                    parts += 1
                }
                _ => {}
            });
            if uses == 0 || uses != parts {
                continue;
            }
            let base = &self.names[l as usize];
            let mut locals = Vec::new();
            for part in ["X", "Y", "Z"] {
                let mut n = format!("{base}_{part}");
                while self.taken.contains(&n) || locals.iter().any(|(_, m)| *m == n) {
                    n.push('_');
                }
                locals.push((part.to_string(), n));
            }
            hear.parts.insert(l, locals);
        }
        Some(hear)
    }

    /// The top of a server remote's own function (`Hear`): checks what came
    /// and reads each value into the function's name for it, returning on a
    /// call that doesn't fit.
    pub(super) fn hear_head(&self, f: FnId, hear: &Hear) -> Vec<String> {
        let values = self.wire_values(f);
        let shapes = self.remote_shapes(f);
        let beside = shapes.iter().any(|s| self.beside(s));
        let mut g = self.reader();
        g.guarded = true;
        g.drops = true;
        g.lone = self.lone_list(f).is_some();
        g.fail("type(rivet_b) ~= \"buffer\"");
        if beside {
            g.fail("type(rivet_x) ~= \"table\"");
        }
        let fixed: Option<u32> = shapes.iter().map(|s| g.exact(s)).sum();
        g.fixed = fixed.is_some();
        match fixed {
            Some(n) => {
                g.fail(&format!("buffer.len(rivet_b) ~= {n}"));
                g.line("local rivet_at = 0");
            }
            None => g.line("local rivet_len, rivet_at = buffer.len(rivet_b), 0"),
        }
        if beside {
            g.line("local rivet_xn = 0");
        }
        for (&l, s) in values.iter().zip(&shapes) {
            match hear.parts.get(&l) {
                Some(parts) => {
                    g.bound(12);
                    let mut reads = Vec::new();
                    for (k, (_, local)) in parts.iter().enumerate() {
                        reads.push(format!("buffer.readf32(rivet_b, {})", g.here(k as u32 * 4)));
                        let _ = local;
                    }
                    let names: Vec<String> = parts.iter().map(|(_, n)| n.clone()).collect();
                    g.line(&format!(
                        "local {} = {}",
                        names.join(", "),
                        reads.join(", ")
                    ));
                    g.pend += 12;
                    g.fail(&endless(&names, FAR));
                }
                None => g.unpack(&self.names[l as usize], s),
            }
        }
        if !g.fixed {
            let at = g.here(0);
            g.fail(&format!("{at} ~= rivet_len"));
        }
        g.lines
    }

    /// A reader for a client remote's own function (`Fuse`): reads the values
    /// before the list into the function's names for them, then the list's
    /// count into `rivet_n`.
    pub(super) fn fuse_head(&self, f: FnId) -> Vec<String> {
        let values = self.wire_values(f);
        let shapes = self.remote_shapes(f);
        let mut g = self.reader();
        if shapes.iter().any(|s| self.beside(s)) {
            g.line("local rivet_xn = 0");
        }
        g.line("local rivet_len, rivet_at = buffer.len(rivet_b), 0");
        let last = values.len() - 1;
        for (&l, s) in values[..last].iter().zip(&shapes) {
            g.unpack(&self.names[l as usize], s);
        }
        g.flush();
        match self.lone_list(f) {
            // The count is the buffer's length over the items'.
            Some(n) => g.line(&format!("local rivet_n = rivet_len // {n}")),
            None => {
                g.line("local rivet_n");
                g.line("rivet_n, rivet_at = rivet_readuint(rivet_b, rivet_at, rivet_len)");
            }
        }
        g.lines
    }

    /// The first lines of each turn of a `Fuse`'s `for`: the item's fields
    /// that the loop reads, into their locals, past the rest. Items of the
    /// same bytes each start where the `for` says, and `rivet_at` stays.
    pub(super) fn fuse_item(&self, z: &Fuse) -> Vec<String> {
        let mut g = self.reader();
        for (name, value) in self.left_out(z.ty) {
            if let Some(local) = z.fields.get(&name) {
                g.line(&format!("local {local} = {value}"));
            }
        }
        for (name, shape) in self.field_shapes(z.ty) {
            if let Shape::Packed(pack) = &shape {
                let locals: Vec<Option<&str>> = pack
                    .digits
                    .iter()
                    .map(|d| z.fields.get(&d.name).map(|l| l.as_str()))
                    .collect();
                if locals.iter().any(|l| l.is_some()) {
                    g.unpack_digits(pack, &locals);
                } else {
                    g.pend += pack.bytes;
                }
                continue;
            }
            if let Some(parts) = z.parts.get(&name) {
                for (_, local) in parts {
                    let at = g.here(0);
                    g.line(&format!("local {local} = buffer.readf32(rivet_b, {at})"));
                    g.pend += 4;
                }
                continue;
            }
            match z.fields.get(&name) {
                Some(local) => g.unpack(local, &shape),
                None => match g.exact(&shape) {
                    Some(n) if !self.beside(&shape) => g.pend += n,
                    _ => {
                        let skipped = g.name("v");
                        g.unpack(&skipped, &shape);
                    }
                },
            }
        }
        if z.each.is_none() {
            g.flush();
        }
        g.lines
    }

    /// A reader of what the server sent, among a function's own names.
    fn reader(&self) -> Gen<'_, '_> {
        Gen {
            w: self,
            lines: Vec::new(),
            depth: 0,
            fresh: 0,
            guarded: false,
            first: true,
            fixed: false,
            start: 0,
            pend: 0,
            checked: false,
            pre: "rivet_",
            counts: Vec::new(),
            drops: false,
            lone: false,
        }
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

    /// Whether packing or reading a value of the shape loops: a list or a
    /// map, at any depth.
    fn loops(&self, s: &Shape) -> bool {
        self.any(s, &|s| matches!(s, Shape::List(..) | Shape::Map(..)))
    }

    /// Whether the shape, or one it holds at any depth, `is`.
    fn any(&self, s: &Shape, is: &dyn Fn(&Shape) -> bool) -> bool {
        is(s)
            || match s {
                Shape::Opt(t) | Shape::List(t, _) => self.any(t, is),
                Shape::Map(k, v, _) => self.any(k, is) || self.any(v, is),
                Shape::Struct(st) => self.field_shapes(*st).iter().any(|(_, t)| self.any(t, is)),
                Shape::Cases(ty) => {
                    let mut cases = self.case_shapes(*ty).into_iter().flatten();
                    cases.any(|(_, t)| self.any(&t, is))
                }
                _ => false,
            }
    }

    /// Whether a value of the type is an Instance.
    fn is_instance(&self, ty: TypeId) -> bool {
        matches!(self.p.types.get(ty), Ty::Class(_) | Ty::Tag(_))
    }

    /// Whether it is an `InstanceHandle` the game made.
    fn is_handle(&self, ty: TypeId) -> bool {
        matches!(self.p.types.get(ty), Ty::Data(d, _)
            if crate::roblox::api().datatypes[*d as usize].name == "InstanceHandle")
    }

    /// How the server sends a value beside the buffer. An Instance goes as
    /// its handle, in whose place `rivet_there` puts it on the client. In a
    /// table goes what nothing waits for: one that may be `nil`, and, marked,
    /// a handle the game made, which stays one.
    fn sent_beside(&self, ty: TypeId, v: &str, optional: bool) -> String {
        if self.is_instance(ty) {
            if optional {
                format!("{{InstanceHandle.new({v})}}")
            } else {
                format!("InstanceHandle.new({v})")
            }
        } else if self.is_handle(ty) {
            format!("{{{v}, true}}")
        } else {
            v.to_string()
        }
    }

    /// Whether a client remote sends an Instance, or a handle the game made.
    pub(super) fn sends_instances(&self, f: FnId) -> bool {
        self.p.fns[f as usize].remote == Remote::Client
            && self
                .remote_shapes(f)
                .iter()
                .any(|s| self.beside_any(s, &|ty| self.is_instance(ty) || self.is_handle(ty)))
    }

    /// The values a client remote's function needs there before it runs, as
    /// `chest` or `packet.near.body`: every Instance whose type is not
    /// optional.
    fn awaited(&self, f: FnId) -> Vec<String> {
        let func = &self.p.fns[f as usize];
        let mut out = Vec::new();
        if func.remote == Remote::Client {
            for (&l, s) in self.wire_values(f).iter().zip(self.remote_shapes(f)) {
                self.awaited_in(&s, self.p.locals[l as usize].name.clone(), &mut out);
            }
        }
        out
    }

    fn awaited_in(&self, s: &Shape, path: String, out: &mut Vec<String>) {
        let mut each = |fields: Vec<(String, Shape)>| {
            for (name, t) in fields {
                self.awaited_in(&t, format!("{path}.{name}"), out);
            }
        };
        match s {
            Shape::Beside(ty) if self.is_instance(*ty) => out.push(path),
            Shape::Opt(t) if matches!(**t, Shape::Beside(_)) => {}
            Shape::Opt(t) | Shape::List(t, _) => self.awaited_in(t, path, out),
            Shape::Map(k, v, _) => {
                self.awaited_in(k, path.clone(), out);
                self.awaited_in(v, path, out);
            }
            Shape::Struct(ty) => each(self.field_shapes(*ty)),
            Shape::Cases(ty) => each(self.case_shapes(*ty).into_iter().flatten().collect()),
            _ => {}
        }
    }

    /// The client's connection of remote `f`, `heard` its handler: one that
    /// needs Instances there runs once they are (`runtime::THERE`).
    pub(super) fn once_there(&self, f: FnId, heard: String) -> String {
        if !self.sends_instances(f) {
            return heard;
        }
        let needed: Vec<String> = self.awaited(f).iter().map(|n| format!("`{n}`")).collect();
        let name = &self.p.fns[f as usize].name;
        format!(
            "rivet_there(\"{name}\", \"{}\", {heard})",
            needed.join(" or ")
        )
    }

    /// The values of client remote `f` as the server sends them, those from
    /// the `first` on: packed, or as they are.
    pub(super) fn sent_client(&self, f: FnId, args: &mut Vec<String>, first: usize) {
        if self.packs(f) {
            let packed = format!(
                "rivet_pack.{}({})",
                self.p.fns[f as usize].name,
                args[first..].join(", ")
            );
            args.truncate(first);
            args.push(packed);
            return;
        }
        for (s, a) in self.remote_shapes(f).iter().zip(&mut args[first..]) {
            let (s, optional) = match s {
                Shape::Opt(t) => (&**t, true),
                s => (s, false),
            };
            if let Shape::Beside(ty) = s
                && a != "nil"
            {
                *a = self.sent_beside(*ty, a, optional);
            }
        }
    }

    /// Whether a remote's packed values have a table beside the buffer.
    pub(super) fn remote_beside(&self, f: FnId) -> bool {
        self.remote_shapes(f).iter().any(|s| self.beside(s))
    }

    /// Whether a value of the shape goes in the table beside the buffer.
    fn beside(&self, s: &Shape) -> bool {
        self.beside_any(s, &|_| true)
    }

    /// Whether the shape holds a value beside the buffer of a type that `is`.
    fn beside_any(&self, s: &Shape, is: &dyn Fn(TypeId) -> bool) -> bool {
        self.any(s, &|s| matches!(s, Shape::Beside(ty) if is(*ty)))
    }

    fn enums_in(&self, s: &Shape, out: &mut Vec<EnumId>) {
        match s {
            Shape::Case(e) if !out.contains(e) => out.push(*e),
            Shape::Cases(ty) => {
                let e = self.enum_of(*ty);
                if !out.contains(&e) {
                    out.push(e);
                }
                for (_, t) in self.case_shapes(*ty).iter().flatten() {
                    self.enums_in(t, out);
                }
            }
            Shape::Opt(t) | Shape::List(t, _) => self.enums_in(t, out),
            Shape::Map(k, v, _) => {
                self.enums_in(k, out);
                self.enums_in(v, out);
            }
            Shape::Struct(st) => {
                for (_, t) in &self.field_shapes(*st) {
                    self.enums_in(t, out);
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
                self.sent_shapes().shape(self.p.locals[l as usize].ty, cap)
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
                | Shape::Fixed(..)
                | Shape::Packed(_)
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
        let sendings = self.sends;
        if used.is_empty() && !sendings {
            return;
        }
        let mut enums = Vec::new();
        for &f in &used {
            for s in self.remote_shapes(f) {
                self.enums_in(&s, &mut enums);
            }
        }
        // A client remote's own function that reads its buffer reads with
        // these (`Fuse`).
        let steps = |s: &Shape| self.any(s, &|s| matches!(s, Shape::Nearest(..)));
        let turns = |s: &Shape| {
            self.any(s, &|s| {
                matches!(s, Shape::Nearest(Rounded::CFrame, _, Some(_)))
            })
        };
        let shapes: Vec<Shape> = used.iter().flat_map(|&f| self.remote_shapes(f)).collect();
        let steps = sendings || shapes.iter().any(steps);
        let turns = sendings || shapes.iter().any(turns);
        let mut shared = Vec::new();
        if !self.fuses.is_empty() || !self.hears.is_empty() {
            shared.extend(["readuint".to_string(), "readint".to_string()]);
            if steps {
                shared.push("readsteps".to_string());
            }
            if turns {
                shared.push("readturned".to_string());
            }
        }
        if !shared.is_empty() {
            let names: Vec<String> = shared.iter().map(|n| format!("rivet_{n}")).collect();
            self.line(&format!("local {}", names.join(", ")));
        }
        if !used.is_empty() {
            self.line("local rivet_pack, rivet_unpack = {}, {}");
        }
        if sendings {
            self.line("local rivet_sends");
        }
        self.line("do");
        self.indent += 1;
        self.lines(&crate::runtime::wire(steps, turns));
        for line in self.sendings() {
            self.line(&line);
        }
        // An enum with values is a table whose first item is its case's
        // name: a few cases are written by an `if` chain on it (`write_case`),
        // more by `cases_`.
        for &e in &enums {
            let def = &self.p.enums[e as usize];
            if !def.has_data() || def.cases.len() <= FEW_CASES {
                continue;
            }
            let mut to_index = String::new();
            for (i, c) in def.cases.iter().enumerate() {
                if is_luau_name(&c.name) {
                    to_index.push_str(&format!("{} = {i}, ", c.name));
                } else {
                    to_index.push_str(&format!("[\"{}\"] = {i}, ", c.name));
                }
            }
            let to_index = to_index.trim_end_matches(", ");
            self.line(&format!("local cases_{} = {{{to_index}}}", def.name));
        }
        if !shared.is_empty() {
            let to: Vec<String> = shared.iter().map(|n| format!("rivet_{n}")).collect();
            self.line(&format!("{} = {}", to.join(", "), shared.join(", ")));
        }
        for &f in &used {
            let func = &self.p.fns[f as usize];
            let sends =
                (func.remote == Remote::Client) == (self.side == crate::typed::Side::Server);
            let shapes = self.remote_shapes(f);
            let name = func.name.clone();
            let has_beside = shapes.iter().any(|s| self.beside(s));
            // A remote that carries a list or a map runs as native code where
            // Roblox has it, as Rivet's own loops do (`native_fns`).
            let native = if shapes.iter().any(|s| self.loops(s)) {
                "@native "
            } else {
                ""
            };
            // A test on Roblox plays the players' clients on the server: it
            // packs what they send and reads what they hear there too.
            let ways: &[bool] = if self.play && self.side == crate::typed::Side::Server {
                &[true, false]
            } else if sends {
                &[true]
            } else {
                &[false]
            };
            // A remote whose function reads its own buffer (`Fuse`) keeps
            // its reader too: the checks read what the server sent with it.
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
                    pend: 0,
                    checked: false,
                    pre: "",
                    counts: Vec::new(),
                    drops: false,
                    lone: self.lone_list(f).is_some(),
                };
                if sends {
                    let vs: Vec<String> = (1..=shapes.len()).map(|i| format!("a{i}")).collect();
                    g.line(&format!(
                        "{native}function rivet_pack.{name}({})",
                        vs.join(", ")
                    ));
                    g.depth += 1;
                    // Values whose size is known once each list's count is go
                    // straight into a buffer of that size; the rest into the
                    // shared one, copied out at the end.
                    let mut sum = g.start;
                    let mut counted = Vec::new();
                    let mut sized = true;
                    for (v, s) in vs.iter().zip(&shapes) {
                        match (g.exact(s), s) {
                            (Some(n), _) => sum += n,
                            (None, Shape::List(t, _)) if let Some(n) = g.exact(t) => {
                                counted.push((v.clone(), n));
                            }
                            _ => sized = false,
                        }
                    }
                    g.fixed = sized;
                    if sized {
                        let mut size: Vec<String> = Vec::new();
                        if sum > 0 || counted.is_empty() {
                            size.push(sum.to_string());
                        }
                        for (v, n) in counted {
                            let count = g.name("n");
                            g.line(&format!("local {count} = #{v}"));
                            if !g.lone {
                                size.push(format!("uintsize({count})"));
                            }
                            if n > 0 {
                                size.push(format!("{count} * {n}"));
                            }
                            g.counts.push((v, count));
                        }
                        let size = size.join(" + ");
                        g.line(&format!(
                            "local out, at = buffer.create({size}), {}",
                            g.start
                        ));
                    } else {
                        g.line(&format!("local at = {}", g.start));
                    }
                    if has_beside {
                        g.line("local x, xn = {}, 0");
                    }
                    let items: Vec<(String, Shape)> = vs.iter().cloned().zip(shapes).collect();
                    g.pack_all(&items);
                    if !g.fixed {
                        g.flush();
                    }
                    let done = if g.fixed { "out" } else { "taken(at)" };
                    g.line(&if has_beside {
                        format!("return {done}, x")
                    } else {
                        format!("return {done}")
                    });
                    g.depth -= 1;
                    g.line("end");
                } else {
                    g.line(&format!("{native}function rivet_unpack.{name}(b, x)"));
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
                            let at = g.here(0);
                            g.fail(&format!("{at} ~= len"));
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

/// How a run of fields next to each other that can each be a digit is cut
/// into packs: each piece's start and end, a piece of one field left as it
/// is. The fewest bytes, then the fewest fields packed, then the fewest
/// writes.
fn pack_run(run: &[&(Digit, u32)]) -> Vec<(usize, usize)> {
    type Cost = (u32, usize, usize);
    let m = run.len();
    let mut best: Vec<Option<(Cost, usize)>> = vec![None; m + 1];
    best[0] = Some(((0, 0, 0), 0));
    for end in 1..=m {
        let mut count: u128 = 1;
        for start in (0..end).rev() {
            count *= run[start].0.n as u128;
            let cost = if end - start == 1 {
                (run[start].1, 0, 1)
            } else {
                let Some(bytes) = bytes_for(count) else {
                    break;
                };
                (bytes, end - start, pieces(bytes).len())
            };
            let Some((before, _)) = best[start] else {
                continue;
            };
            let total = (before.0 + cost.0, before.1 + cost.1, before.2 + cost.2);
            if best[end].is_none_or(|(b, _)| total < b) {
                best[end] = Some((total, start));
            }
        }
    }
    let mut cuts = Vec::new();
    let mut end = m;
    while end > 0 {
        let start = best[end].expect("every end is reached").1;
        cuts.push((start, end));
        end = start;
    }
    cuts.reverse();
    cuts
}

/// Calls `f` on every statement within a block, in the blocks inside it and
/// in the functions declared there too.
fn stmts_within(p: &Program, b: &crate::typed::Block, f: &mut dyn FnMut(&TStmt)) {
    for inner in crate::effects::blocks_within(p, b) {
        for st in &inner.stmts {
            f(st);
            if let TStmt::Fn { f: id, .. } = st {
                stmts_within(p, &p.fns[*id as usize].body, f);
            }
        }
    }
}

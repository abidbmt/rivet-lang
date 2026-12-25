//! The game's numbers in a play build: the one `rivet dev` sends to Studio, and
//! the one `rivet place --sliders` makes.
//!
//! A number written in a top-level `let` or `var`, or as a field's default,
//! is read there from a table, `rivet_n`, where every other build has it
//! folded in. So `rivet dev` can change it while a match runs, on the server
//! and on every client (`runtime::NUMBERS`), and the game's code says
//! nothing of it. Two builds whose Luau differs in that table alone are the
//! same code with other numbers (`code`).
//!
//! What becomes of each number:
//!
//! - A `let` of plain values, `let SPEED = 16` or `let STRIDE = SPEED / 2`,
//!   is worked out where it is read, so each read gives the newest.
//! - One inside a value the top level makes once and keeps, `let GUN =
//!   Gun(damage: 30)` or a `synced var numbers = Numbers()` made of defaults,
//!   is written into that value when it changes, unless the game has put
//!   something else there since: a function for each such name does it, which
//!   the game's module hands to `rivet_tuned`.
//! - A default is read each time a struct is made.
//!
//! What only the lines that run once at the start read stays as it was until
//! the match starts again. `When` says so for each number.

use std::collections::{HashMap, HashSet};

use crate::source::{SourceFile, Span};
use crate::typed::*;
use crate::types::{BOOL, INT, NIL, NUMBER, Ty, TypeId, UNIT};

/// When a changed number shows in a running match.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum When {
    /// At once.
    Now,
    /// In what the game makes from then on.
    New,
    /// At once, but not in what the game made of it at its start.
    Part,
    /// Once the match starts again.
    Start,
    /// Never: nothing reads it.
    Unused,
}

impl When {
    pub fn name(self) -> &'static str {
        match self {
            When::Now => "now",
            When::New => "new",
            When::Part => "part",
            When::Start => "start",
            When::Unused => "unused",
        }
    }
}

/// One number written in the game's files; its place in the table is its
/// place in `Program::numbers`, from 1.
#[derive(Debug, Clone, PartialEq)]
pub struct Number {
    /// Where it is written, its `-` included.
    pub span: Span,
    pub value: f64,
    /// Whether it is an int.
    pub whole: bool,
    /// What the panel calls it, `Walking.walk_speed`, `RIFLE.damage` or
    /// `SPAWN.X`; empty for one of several in a sum, which has no name.
    pub name: String,
    pub when: When,
}

/// The framework's function that says which step runs next, which only a
/// play build calls (framework/numbers.rivet).
const AT: &str = "numbers_at";

/// What it calls in the Luau (`runtime::NUMBERS`): the numbers that change at
/// this step change there.
pub const STEP: &str = "rivet_numbers_at";

/// A top-level value that holds more numbers than this, a map's heights or
/// a sound's samples, stays as it is written.
const MOST_IN_ONE: usize = 400;

/// So many numbers go into one function that writes them again, since Luau
/// lets a function hold only so much.
const MOST_WRITTEN: usize = 60;

/// Readies the numbers of a checked program: opens them to change in a play
/// build, and takes the framework's calls for them out of any other.
pub fn ready(p: &mut Program, file: &SourceFile) {
    let at = p
        .fns
        .iter()
        .position(|f| f.name == AT && part_name(file, f.span) == crate::framework::NUMBERS);
    if file.in_studio.is_none() && !file.sliders {
        if let Some(at) = at {
            close(p, at as FnId);
        }
        return;
    }
    if let Some(at) = at {
        let params = p.fns[at].params.clone();
        let span = p.fns[at].span;
        let args = params
            .iter()
            .map(|&l| p.add(TExprKind::Local(l), p.locals[l as usize].ty, span))
            .collect();
        let expr = p.add(TExprKind::Static(STEP.into(), args), UNIT, span);
        p.fns[at].body = Block {
            stmts: vec![TStmt::Expr { expr, span }],
            tail: None,
        };
    }
    open(p, file);
}

/// Takes out the function that says which step runs, and each call of it.
fn close(p: &mut Program, at: FnId) {
    let calls: HashSet<TExprId> = (0..p.exprs.len() as TExprId)
        .filter(|&e| {
            matches!(&p.expr(e).kind, TExprKind::Call(f, _)
                if matches!(p.expr(*f).kind, TExprKind::Fn(g) if g == at))
        })
        .collect();
    let goes = |s: &TStmt| match s {
        TStmt::Fn { f, .. } => *f == at,
        TStmt::Expr { expr, .. } => calls.contains(expr),
        _ => false,
    };
    p.body.stmts.retain(|s| !goes(s));
    for f in &mut p.fns {
        f.body.stmts.retain(|s| !goes(s));
    }
}

/// The name of the file a place in the text is in.
fn part_name(file: &SourceFile, span: Span) -> &str {
    let at = file.parts.partition_point(|p| p.start <= span.start);
    &file.parts[at.max(1) - 1].name
}

/// Whether a file is the game's own, not the framework's or a package's.
fn own(file: &SourceFile, span: Span) -> bool {
    let name = part_name(file, span);
    !crate::framework::owns(name) && crate::source::package_of(name).is_none()
}

/// What reads a value the top level keeps: a struct's field, or a name.
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
enum Reader {
    Field(StructId, String),
    Local(LocalId),
}

struct Opening<'f> {
    file: &'f SourceFile,
    found: Vec<Number>,
    /// Each number's place in `found`, by where it is written.
    by_place: HashMap<u32, u32>,
}

fn open(p: &mut Program, file: &SourceFile) {
    let mut o = Opening {
        file,
        found: Vec::new(),
        by_place: HashMap::new(),
    };
    // The numbers, in the order they are written.
    let mut roots: Vec<(Span, String, TExprId)> = Vec::new();
    for s in &p.structs {
        for (name, _, default) in &s.fields {
            if let Some(d) = default {
                roots.push((p.expr(*d).span, format!("{}.{name}", s.name), *d));
            }
        }
    }
    for s in &p.body.stmts {
        if let TStmt::Let { local, value, .. } = s {
            let name = p.locals[*local as usize].name.clone();
            roots.push((p.expr(*value).span, name, *value));
        }
    }
    roots.sort_by_key(|r| r.0.start);
    // A struct made with fewer values than it has fields was given the rest
    // from its own defaults: those are the defaults' numbers, found under
    // the names they have there.
    let mut filled = Vec::new();
    for (span, name, root) in roots {
        if own(file, span) {
            o.collect(p, root, &name, &mut filled);
        }
    }
    for e in filled {
        if let Some(&n) = o.by_place.get(&p.expr(e).span.start) {
            p.exprs[e as usize].kind = TExprKind::Tuned(n, false);
        }
    }
    if o.found.is_empty() {
        return;
    }
    let order = {
        let mut order: Vec<usize> = (0..o.found.len()).collect();
        order.sort_by_key(|&i| o.found[i].span.start);
        order
    };
    let mut moved = vec![0u32; order.len()];
    for (to, &from) in order.iter().enumerate() {
        moved[from] = to as u32;
    }
    o.found = order.iter().map(|&i| o.found[i].clone()).collect();
    for e in &mut p.exprs {
        if let TExprKind::Tuned(n, _) = &mut e.kind {
            *n = moved[*n as usize] + 1;
        }
    }
    inline(p);
    let kept = keep(p);
    let uses = Uses::of(p);
    for (i, n) in o.found.iter_mut().enumerate() {
        n.when = uses.when(i as u32 + 1, &kept);
    }
    let starts = starts(p);
    for (n, number) in o.found.iter_mut().enumerate() {
        if starts.contains(&(n as u32 + 1)) && matches!(number.value, 0.0 | 1.0 | -1.0) {
            number.name.clear();
        }
    }
    write_again(p, kept);
    p.numbers = o.found;
}

impl Opening<'_> {
    /// Opens every number written under `e`, a value's outermost expression,
    /// and gives those a default filled in.
    fn collect(&mut self, p: &mut Program, e: TExprId, name: &str, filled: &mut Vec<TExprId>) {
        let all = p.expr(e).span;
        let mut inside = Vec::new();
        numbers_in(p, e, name, true, &mut inside);
        if inside.len() > MOST_IN_ONE {
            return;
        }
        for (e, name) in inside {
            let at = p.expr(e).span;
            if all.start <= at.start && at.end <= all.end {
                self.number(p, e, name);
            } else {
                filled.push(e);
            }
        }
    }

    fn number(&mut self, p: &mut Program, e: TExprId, name: String) {
        let span = p.expr(e).span;
        let Some(value) = written(p, self.file, e) else {
            return;
        };
        if let Some(&n) = self.by_place.get(&span.start) {
            p.exprs[e as usize].kind = TExprKind::Tuned(n, false);
            return;
        }
        let n = self.found.len() as u32;
        self.by_place.insert(span.start, n);
        self.found.push(Number {
            span,
            value,
            whole: p.expr(e).ty == INT,
            name,
            when: When::Unused,
        });
        p.exprs[e as usize].kind = TExprKind::Tuned(n, false);
    }
}

/// The value of a number written out as is, with its `-`; `None` for one the
/// checker made, and for anything else.
fn written(p: &Program, file: &SourceFile, e: TExprId) -> Option<f64> {
    let (value, digits) = match &p.expr(e).kind {
        TExprKind::Number(n) => (*n, e),
        TExprKind::Neg(a) => match p.expr(*a).kind {
            TExprKind::Number(n) => (-n, *a),
            _ => return None,
        },
        _ => return None,
    };
    if !matches!(p.expr(e).ty, INT | NUMBER) || value == 0.0 && value.is_sign_negative() {
        return None;
    }
    let span = p.expr(digits).span;
    let text = file.text.get(span.start as usize..span.end as usize)?;
    text.starts_with(|c: char| c.is_ascii_digit())
        .then_some(value)
}

/// Every number under a value, each with its name: the way to it from the
/// top level's name or the field. One alone in arithmetic keeps the name;
/// several have none.
fn numbers_in(p: &Program, e: TExprId, name: &str, named: bool, out: &mut Vec<(TExprId, String)>) {
    let part = |more: &str| {
        if named {
            format!("{name}{more}")
        } else {
            String::new()
        }
    };
    match &p.expr(e).kind {
        TExprKind::Number(_) => out.push((e, part(""))),
        TExprKind::Neg(a) if matches!(p.expr(*a).kind, TExprKind::Number(_)) => {
            out.push((e, part("")))
        }
        TExprKind::NewStruct(_, given) => {
            for (f, v) in given {
                numbers_in(p, *v, &part(&format!(".{f}")), named, out);
            }
        }
        TExprKind::NewList(items) => {
            for (i, v) in items.iter().enumerate() {
                numbers_in(p, *v, &part(&format!("[{}]", i + 1)), named, out);
            }
        }
        TExprKind::NewMap(entries) => {
            for (k, v) in entries {
                let key = match &p.expr(*k).kind {
                    TExprKind::String(s) => format!("[\"{s}\"]"),
                    TExprKind::Number(n) => format!("[{n}]"),
                    TExprKind::EnumItem(_, item) => format!("[.{item}]"),
                    TExprKind::NewCase(en, c, vs) if vs.is_empty() => {
                        format!("[.{}]", p.enums[*en as usize].cases[*c as usize].name)
                    }
                    _ => {
                        numbers_in(p, *v, "", false, out);
                        continue;
                    }
                };
                numbers_in(p, *v, &part(&key), named, out);
            }
        }
        TExprKind::Static(path, args) if path == "Vector3.new" || path == "Vector2.new" => {
            for (a, axis) in args.iter().zip([".X", ".Y", ".Z"]) {
                numbers_in(p, *a, &part(axis), named, out);
            }
        }
        _ if plain_node(p, e) => {
            let mut inside = Vec::new();
            for c in p.children(e) {
                numbers_in(p, c, name, named, &mut inside);
            }
            if inside.len() > 1 {
                for (_, name) in &mut inside {
                    name.clear();
                }
            }
            out.extend(inside);
        }
        _ => {}
    }
}

/// Whether this node, its own values aside, is arithmetic, or one of
/// Roblox's plain values made of numbers: working it out again gives the
/// same, and nobody can tell.
fn plain_node(p: &Program, e: TExprId) -> bool {
    match &p.expr(e).kind {
        TExprKind::Binary(op, ..) => {
            matches!(op, BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div)
                && !matches!(p.types.get(p.expr(e).ty), Ty::String | Ty::Rich)
        }
        TExprKind::Neg(_) => true,
        TExprKind::Static(path, _) => matches!(
            path.as_str(),
            "Vector3.new"
                | "Vector2.new"
                | "CFrame.new"
                | "CFrame.Angles"
                | "Color3.new"
                | "Color3.fromRGB"
                | "Color3.fromHSV"
                | "UDim.new"
                | "UDim2.new"
                | "UDim2.fromScale"
                | "UDim2.fromOffset"
                | "NumberRange.new"
                | "math.rad"
                | "math.deg"
                | "math.sqrt"
                | "math.abs"
                | "math.floor"
                | "math.ceil"
                | "math.min"
                | "math.max"
        ),
        _ => false,
    }
}

/// Whether a value is plain and holds an opened number.
fn plain(p: &Program, e: TExprId) -> bool {
    fn walk(p: &Program, e: TExprId, open: &mut bool) -> bool {
        match &p.expr(e).kind {
            TExprKind::Tuned(..) => {
                *open = true;
                true
            }
            TExprKind::Number(_) => true,
            TExprKind::Global(g) => g.starts_with("math.") || g.ends_with(".zero"),
            _ => plain_node(p, e) && p.children(e).into_iter().all(|c| walk(p, c, open)),
        }
    }
    let mut open = false;
    walk(p, e, &mut open) && open
}

/// A copy of a plain value, of the numbers as they are, or with `was`, as
/// they were before the last change.
fn copy(p: &mut Program, e: TExprId, was: bool) -> TExprId {
    let x = p.expr(e).clone();
    let kind = match x.kind {
        TExprKind::Tuned(n, _) => TExprKind::Tuned(n, was),
        TExprKind::Binary(op, a, b) => {
            let a = copy(p, a, was);
            TExprKind::Binary(op, a, copy(p, b, was))
        }
        TExprKind::Neg(a) => TExprKind::Neg(copy(p, a, was)),
        TExprKind::Static(path, args) => {
            TExprKind::Static(path, args.into_iter().map(|a| copy(p, a, was)).collect())
        }
        k => k,
    };
    p.add(kind, x.ty, x.span)
}

/// Puts a top-level `let`'s plain value where it is read.
fn inline(p: &mut Program) {
    let lets: Vec<(LocalId, TExprId)> = p
        .body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Let { local, value, .. }
                if !p.locals[*local as usize].mutable && !p.again.contains(local) =>
            {
                Some((*local, *value))
            }
            _ => None,
        })
        .collect();
    // Where each name is read. A value made here reads none.
    let mut reads: HashMap<LocalId, Vec<TExprId>> = HashMap::new();
    for (e, x) in p.exprs.iter().enumerate() {
        if let TExprKind::Local(l) = x.kind {
            reads.entry(l).or_default().push(e as TExprId);
        }
    }
    for (local, value) in lets {
        if !plain(p, value) {
            continue;
        }
        for e in reads.remove(&local).unwrap_or_default() {
            let new = copy(p, value, false);
            // An int goes where a number does: the read keeps its own type.
            p.exprs[e as usize].kind = p.exprs[new as usize].kind.clone();
        }
    }
}

/// A plain value inside one the top level keeps: how to reach it, what it is
/// worked out from, and what reads it.
struct Kept {
    local: LocalId,
    /// What must hold to reach it: lists long enough, entries there.
    tests: Vec<TExprId>,
    /// The place itself; `None` where only a new match changes it.
    place: Option<TExprId>,
    value: TExprId,
    numbers: Vec<u32>,
    reader: Reader,
}

/// The numbers a value reads.
fn numbers_of(p: &Program, e: TExprId) -> Vec<u32> {
    let mut out = Vec::new();
    p.each_expr(e, &mut |x| {
        if let TExprKind::Tuned(n, _) = p.expr(x).kind {
            out.push(n);
        }
    });
    out
}

/// Every plain value in what the top level makes once and keeps.
fn keep(p: &mut Program) -> Vec<Kept> {
    let lets: Vec<(LocalId, TExprId)> = p
        .body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Let { local, value, .. } => Some((*local, *value)),
            _ => None,
        })
        .collect();
    let mut out = Vec::new();
    for (local, value) in lets {
        let mutable = p.locals[local as usize].mutable;
        if !mutable && plain(p, value) {
            continue;
        }
        let ty = p.types.strip_optional(p.locals[local as usize].ty);
        let at = p.add(TExprKind::Local(local), ty, p.expr(value).span);
        let mut walk = Keep {
            local,
            out: Vec::new(),
        };
        walk.value(p, at, value, &[], Reader::Local(local), true);
        if walk.out.len() <= MOST_IN_ONE {
            out.extend(walk.out);
        }
    }
    out
}

struct Keep {
    local: LocalId,
    out: Vec<Kept>,
}

impl Keep {
    fn value(
        &mut self,
        p: &mut Program,
        at: TExprId,
        value: TExprId,
        tests: &[TExprId],
        reader: Reader,
        reached: bool,
    ) {
        let span = p.expr(value).span;
        let fixed = matches!(&p.expr(value).kind, TExprKind::NewStruct(s, _) if p.structs[*s as usize].value);
        if plain(p, value) || fixed {
            let numbers = numbers_of(p, value);
            if !numbers.is_empty() {
                self.out.push(Kept {
                    local: self.local,
                    tests: tests.to_vec(),
                    // A value struct is made anew, which `was` can't be told
                    // from.
                    place: (reached && !fixed).then_some(at),
                    value,
                    numbers,
                    reader,
                });
            }
            return;
        }
        match p.expr(value).kind.clone() {
            TExprKind::NewStruct(s, given) => {
                for (f, ty, default) in p.structs[s as usize].fields.clone() {
                    let Some(v) = given
                        .iter()
                        .find(|(n, _)| *n == f)
                        .map(|(_, v)| *v)
                        .or(default)
                    else {
                        continue;
                    };
                    let ty = self.inner(p, ty, v);
                    let place = p.add(TExprKind::Field(at, f.clone()), ty, span);
                    self.value(p, place, v, tests, Reader::Field(s, f), reached);
                }
            }
            TExprKind::NewList(items) => {
                for (i, v) in items.into_iter().enumerate() {
                    if !matches!(p.expr(v).kind, TExprKind::Tuned(..))
                        && numbers_under(p, v).is_empty()
                    {
                        continue;
                    }
                    let n = p.add(TExprKind::Number(i as f64 + 1.0), INT, span);
                    let len = p.add(TExprKind::ListLen(at), INT, span);
                    let long = p.add(TExprKind::Binary(BinOp::Ge, len, n), BOOL, span);
                    let mut tests = tests.to_vec();
                    tests.push(long);
                    let ty = p.expr(v).ty;
                    let place = p.add(TExprKind::ListIndex(at, n), ty, span);
                    self.value(p, place, v, &tests, reader.clone(), reached);
                }
            }
            TExprKind::NewMap(entries) => {
                for (k, v) in entries {
                    let ty = p.expr(v).ty;
                    let simple = matches!(
                        p.expr(k).kind,
                        TExprKind::String(_) | TExprKind::Number(_) | TExprKind::EnumItem(..)
                    ) || matches!(&p.expr(k).kind, TExprKind::NewCase(_, _, vs) if vs.is_empty());
                    let place = p.add(TExprKind::Index(at, k), ty, span);
                    let nil = p.add(TExprKind::Nil, NIL, span);
                    let there = p.add(TExprKind::Binary(BinOp::Ne, place, nil), BOOL, span);
                    let mut tests = tests.to_vec();
                    tests.push(there);
                    self.value(p, place, v, &tests, reader.clone(), reached && simple);
                }
            }
            // The values of an enum's case have no place of their own, and
            // the rest is made by a call.
            _ => {
                for v in numbers_under(p, value) {
                    self.out.push(Kept {
                        local: self.local,
                        tests: Vec::new(),
                        place: None,
                        value,
                        numbers: vec![v],
                        reader: reader.clone(),
                    });
                }
            }
        }
    }

    /// The type of what a field holds here: a value given to an optional
    /// field is there.
    fn inner(&self, p: &Program, field: TypeId, value: TExprId) -> TypeId {
        if p.types.is_optional(field) {
            p.types.strip_optional(p.expr(value).ty)
        } else {
            field
        }
    }
}

/// The numbers that only start what the game changes itself: a `var` or a
/// field it sets. With 0, 1 or -1 such a number is a count or a mark at rest,
/// which nobody tunes; `health: number = 100` is one somebody does.
fn starts(p: &Program) -> HashSet<u32> {
    let mut set: HashSet<Reader> = HashSet::new();
    for b in crate::effects::all_blocks(p) {
        for s in &b.stmts {
            match s {
                TStmt::Assign {
                    place: Place::Field(o, f),
                    ..
                } => {
                    if let Ty::Struct(s, _) | Ty::Entity(s) =
                        p.types.get(p.types.strip_optional(p.expr(*o).ty))
                    {
                        set.insert(Reader::Field(*s, f.clone()));
                    }
                }
                TStmt::Assign {
                    place: Place::Local(l),
                    ..
                } => {
                    set.insert(Reader::Local(*l));
                }
                _ => {}
            }
        }
    }
    let mut out = HashSet::new();
    let mut note = |e: TExprId| {
        if let TExprKind::Tuned(n, _) = p.expr(e).kind {
            out.insert(n);
        }
    };
    for (s, def) in p.structs.iter().enumerate() {
        for (f, _, default) in &def.fields {
            if let Some(d) = default
                && set.contains(&Reader::Field(s as StructId, f.clone()))
            {
                note(*d);
            }
        }
    }
    for x in &p.exprs {
        if let TExprKind::NewStruct(s, given) = &x.kind {
            for (f, v) in given {
                if set.contains(&Reader::Field(*s, f.clone())) {
                    note(*v);
                }
            }
        }
    }
    for s in &p.body.stmts {
        if let TStmt::Let { local, value, .. } = s
            && set.contains(&Reader::Local(*local))
        {
            note(*value);
        }
    }
    out
}

/// The numbers a value holds, those of its structs' defaults included.
fn numbers_under(p: &Program, e: TExprId) -> Vec<u32> {
    let mut out = Vec::new();
    let mut todo = vec![e];
    while let Some(e) = todo.pop() {
        match &p.expr(e).kind {
            TExprKind::Tuned(n, _) => out.push(*n),
            TExprKind::NewStruct(s, given) => {
                for (f, _, default) in &p.structs[*s as usize].fields {
                    if let Some(d) = default
                        && !given.iter().any(|(n, _)| n == f)
                    {
                        todo.push(*d);
                    }
                }
            }
            _ => {}
        }
        todo.extend(p.children(e));
    }
    out
}

/// Adds the functions that put changed numbers into what the top level
/// keeps, each right after the `let` that makes it, on each side that has
/// one.
fn write_again(p: &mut Program, kept: Vec<Kept>) {
    let mut by_local: HashMap<LocalId, Vec<Kept>> = HashMap::new();
    for k in kept {
        if k.place.is_some() {
            by_local.entry(k.local).or_default().push(k);
        }
    }
    let ty = p.types.add(Ty::Fn(Vec::new(), UNIT));
    for s in std::mem::take(&mut p.body.stmts) {
        let made = match &s {
            TStmt::Let { local, span, .. } => {
                by_local.remove(local).map(|kept| (*local, *span, kept))
            }
            _ => None,
        };
        p.body.stmts.push(s);
        let Some((local, span, kept)) = made else {
            continue;
        };
        let side = p.locals[local as usize].side;
        let client = p.client_locals.get(local as usize).copied() == Some(true);
        for kept in kept.chunks(MOST_WRITTEN) {
            let mut body = Block::default();
            for k in kept {
                body.stmts.push(put(p, k, span));
            }
            let f = p.fns.len() as FnId;
            let name = format!("rivet_tune_{}", p.locals[local as usize].name);
            p.fns.push(Function {
                name,
                generics: Vec::new(),
                params: Vec::new(),
                many: false,
                defaults: Vec::new(),
                ret: UNIT,
                until: false,
                body,
                span,
                side,
                remote: Remote::No,
                limit: None,
                caps: Vec::new(),
                product: None,
                latest: false,
                event: false,
                ruling: None,
                test: None,
                helper: None,
                empty: false,
            });
            p.client_fns.resize(f as usize, false);
            p.client_fns.push(client);
            p.server_skips.resize(f as usize, false);
            p.server_skips.push(false);
            p.body.stmts.push(TStmt::Fn { f, span });
            let tell = |p: &mut Program| {
                let f = p.add(TExprKind::Fn(f), ty, span);
                let expr = p.add(TExprKind::Static("rivet_tuned".into(), vec![f]), UNIT, span);
                TStmt::Expr { expr, span }
            };
            if client {
                let body = Block {
                    stmts: vec![tell(p)],
                    tail: None,
                };
                p.body.stmts.push(TStmt::Client { body, span });
            }
            if side != Side::Client {
                let s = tell(p);
                p.body.stmts.push(s);
            }
        }
    }
}

/// A copy of the way to a place, node for node: the optimizer changes an
/// expression where it is, so each is written in one place alone.
fn way(p: &mut Program, e: TExprId) -> TExprId {
    let x = p.expr(e).clone();
    let kind = match x.kind {
        TExprKind::Field(o, f) => TExprKind::Field(way(p, o), f),
        TExprKind::ListLen(l) => TExprKind::ListLen(way(p, l)),
        TExprKind::ListIndex(l, i) => {
            let l = way(p, l);
            TExprKind::ListIndex(l, way(p, i))
        }
        TExprKind::Index(m, k) => {
            let m = way(p, m);
            TExprKind::Index(m, way(p, k))
        }
        TExprKind::Binary(op, a, b) => {
            let a = way(p, a);
            TExprKind::Binary(op, a, way(p, b))
        }
        k => k,
    };
    p.add(kind, x.ty, x.span)
}

/// `if place == was { place = now }`, inside the tests that reach it.
fn put(p: &mut Program, k: &Kept, span: Span) -> TStmt {
    let place = k.place.expect("a place to write");
    let (read, place) = (way(p, place), way(p, place));
    let tests: Vec<TExprId> = k.tests.iter().rev().map(|&t| way(p, t)).collect();
    let was = copy(p, k.value, true);
    let now = copy(p, k.value, false);
    let same = p.add(TExprKind::Binary(BinOp::Eq, read, was), BOOL, span);
    let to = match p.expr(place).kind.clone() {
        TExprKind::Local(l) => Place::Local(l),
        TExprKind::Field(o, f) => Place::Field(o, f),
        TExprKind::ListIndex(l, i) => Place::ListIndex(l, i),
        TExprKind::Index(m, k) => Place::Index(m, k),
        _ => unreachable!("`Keep` makes only these"),
    };
    let mut s = TStmt::Assign {
        place: to,
        value: now,
        span,
    };
    for cond in std::iter::once(same).chain(tests) {
        let expr = p.add(
            TExprKind::If {
                cond,
                bind: None,
                then: Block {
                    stmts: vec![s],
                    tail: None,
                },
                els: None,
            },
            UNIT,
            span,
        );
        s = TStmt::Expr { expr, span };
    }
    s
}

/// Where the program reads its numbers: in lines that run once as it starts,
/// or in lines that run later, or again.
#[derive(Default)]
struct Uses {
    numbers: HashMap<u32, Runs>,
    readers: HashMap<Reader, Runs>,
    /// Each number a struct made while the match runs starts with.
    made: HashSet<u32>,
}

#[derive(Default, Clone, Copy)]
struct Runs {
    start: bool,
    later: bool,
}

impl Runs {
    fn add(&mut self, later: bool) {
        if later {
            self.later = true;
        } else {
            self.start = true;
        }
    }
}

struct Walk<'p> {
    p: &'p Program,
    uses: Uses,
    /// Each function's body still to read, and whether it runs later.
    todo: Vec<(FnId, bool)>,
    seen: HashSet<(FnId, bool)>,
}

impl Uses {
    fn of(p: &Program) -> Uses {
        let mut w = Walk {
            p,
            uses: Uses::default(),
            todo: Vec::new(),
            seen: HashSet::new(),
        };
        for s in &p.body.stmts {
            match s {
                // What a kept value is made of is read by its readers.
                TStmt::Let { value, .. } => w.kept(*value),
                TStmt::Fn { f, .. } if p.fns[*f as usize].tests() => {}
                TStmt::Fn { f, .. }
                    if p.fns[*f as usize].remote != Remote::No
                        || p.fns[*f as usize].ruling.is_some() =>
                {
                    w.call(*f, true);
                }
                s => w.stmt(s, false),
            }
        }
        for x in &p.exports {
            let methods = x.methods.iter().flat_map(|(_, m)| m);
            for (_, f) in x.fns.iter().chain(methods) {
                w.call(*f, true);
            }
        }
        while let Some((f, later)) = w.todo.pop() {
            w.block(&p.fns[f as usize].body, later);
            for d in p.fns[f as usize].defaults.iter().flatten() {
                w.expr(*d, later);
            }
        }
        w.uses
    }

    fn when(&self, n: u32, kept: &[Kept]) -> When {
        let mut runs = self.numbers.get(&n).copied().unwrap_or_default();
        for k in kept.iter().filter(|k| k.numbers.contains(&n)) {
            let read = self.readers.get(&k.reader).copied().unwrap_or_default();
            runs.start |= read.start || k.place.is_none() && read.later;
            runs.later |= read.later && k.place.is_some();
        }
        match (runs.later, runs.start) {
            (true, false) => When::Now,
            (true, true) => When::Part,
            (false, _) if self.made.contains(&n) => When::New,
            (false, true) => When::Start,
            (false, false) => When::Unused,
        }
    }
}

impl Walk<'_> {
    fn call(&mut self, f: FnId, later: bool) {
        if self.seen.insert((f, later)) {
            self.todo.push((f, later));
        }
    }

    fn block(&mut self, b: &Block, later: bool) {
        for s in &b.stmts {
            self.stmt(s, later);
        }
        if let Some(t) = b.tail {
            self.expr(t, later);
        }
    }

    fn stmt(&mut self, s: &TStmt, later: bool) {
        for e in crate::effects::stmt_roots(s) {
            self.expr(e, later);
        }
        match s {
            TStmt::While { body, .. }
            | TStmt::On { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. }
            | TStmt::Defer { body, .. } => self.block(body, true),
            TStmt::Range { body, .. } | TStmt::Each { body, .. } | TStmt::Client { body, .. } => {
                self.block(body, later)
            }
            TStmt::Let { .. } | TStmt::Expr { .. } | TStmt::Assign { .. } | TStmt::Fn { .. } => {}
        }
    }

    /// A top-level name's value: only what is read to make it.
    fn kept(&mut self, e: TExprId) {
        match &self.p.expr(e).kind {
            TExprKind::Tuned(..) => {}
            TExprKind::NewStruct(..) | TExprKind::NewList(_) | TExprKind::NewMap(_) => {
                for c in self.p.children(e) {
                    self.kept(c);
                }
            }
            _ if plain(self.p, e) => {}
            _ => self.expr(e, false),
        }
    }

    fn read(&mut self, r: Reader, later: bool) {
        self.uses.readers.entry(r).or_default().add(later);
    }

    /// The defaults a new value of a struct takes, but those given.
    fn makes(&mut self, s: StructId, given: &[&str], later: bool) {
        if !later {
            return;
        }
        for (f, _, default) in &self.p.structs[s as usize].fields {
            if let Some(d) = default
                && !given.contains(&f.as_str())
            {
                for n in numbers_under(self.p, *d) {
                    self.uses.made.insert(n);
                }
            }
        }
    }

    /// A value given to a field of something made here, which keeps it.
    fn given(&mut self, e: TExprId, later: bool) {
        if later && plain(self.p, e) {
            self.uses.made.extend(numbers_of(self.p, e));
        } else {
            self.expr(e, later);
        }
    }

    fn expr(&mut self, e: TExprId, later: bool) {
        let p = self.p;
        let x = p.expr(e);
        match &x.kind {
            TExprKind::Tuned(n, _) => self.uses.numbers.entry(*n).or_default().add(later),
            TExprKind::Local(l) => self.read(Reader::Local(*l), later),
            TExprKind::Field(o, f) => {
                if let Ty::Struct(s, _) | Ty::Entity(s) =
                    p.types.get(p.types.strip_optional(p.expr(*o).ty))
                {
                    self.read(Reader::Field(*s, f.clone()), later);
                }
            }
            TExprKind::NewStruct(s, given) => {
                let names: Vec<&str> = given.iter().map(|(n, _)| n.as_str()).collect();
                self.makes(*s, &names, later);
                for (_, v) in given {
                    self.given(*v, later);
                }
                return;
            }
            TExprKind::EntityAdd(s, given) => {
                self.makes(*s, &[], later);
                for (_, v) in given {
                    self.given(*v, later);
                }
                return;
            }
            TExprKind::PlayerOf(s, _)
            | TExprKind::PlayerAdded(s)
            | TExprKind::PlayerReset(s)
            | TExprKind::SavedOf(s, _)
            | TExprKind::SavedLoaded(s) => self.makes(*s, &[], true),
            TExprKind::Call(f, args) => {
                if let TExprKind::Fn(g) = p.expr(*f).kind {
                    self.call(g, later);
                    for &a in args {
                        self.expr(a, later);
                    }
                    return;
                }
            }
            // A function given away runs whenever it is called.
            TExprKind::Fn(f) => self.call(*f, true),
            _ => {}
        }
        let in_place = p.in_place_fn(e).is_some();
        for c in p.children(e) {
            match &p.expr(c).kind {
                TExprKind::Closure { body, .. } if in_place => self.block(body, later),
                _ => self.expr(c, later),
            }
        }
        let inside = later || matches!(x.kind, TExprKind::Closure { .. });
        for b in p.inner_blocks(e) {
            self.block(b, inside);
        }
        if let TExprKind::Match { arms, .. } = &x.kind {
            for arm in arms {
                for pat in &arm.pats {
                    if let Pattern::Value(v) = pat {
                        self.expr(*v, later);
                    }
                }
                if let Some(g) = arm.guard {
                    self.expr(g, later);
                }
            }
        }
    }
}

/// The table's line in a side's Luau starts with this.
pub const TABLE: &str = "local rivet_n: {number} = ";

/// What stands for the code's own name until both sides are written.
pub const CODE: &str = "RIVET_CODE";

/// The table's line, with each number as Luau reads it back.
pub fn table(numbers: &[Number]) -> String {
    let all: Vec<String> = numbers
        .iter()
        .map(|n| crate::luau::number(n.value))
        .collect();
    format!("{TABLE}{{{}}}", all.join(", "))
}

/// Names the code of a play build, its numbers and line maps aside: two
/// builds with one name differ in numbers alone.
pub fn code(sides: &[&str]) -> String {
    let mut plain = String::new();
    for text in sides {
        for line in text.lines() {
            let start = line.trim_start();
            if !start.starts_with(TABLE) && !start.starts_with("local map, files, shift = ") {
                plain.push_str(line);
                plain.push('\n');
            }
        }
    }
    let hash = crate::archive::blake3(plain.as_bytes());
    crate::archive::hex(&hash[..8])
}

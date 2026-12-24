//! A function that runs again after going back, checked before the game runs.
//!
//! A library that runs a function, goes back, and runs it again marks the
//! field that holds it: `@again step: fn(Thing, Step)` (`StructDef::again`).
//! What the function was given goes back with it, and nothing else does, so it
//! may change only that, and what it makes itself. It may not read what is
//! another when it runs again: the clock, chance, an Instance. A library that
//! says where it never runs again marks that too, `@once server: bool`: under
//! `if at.server` everything is allowed.
//!
//! This pass finds every function given to such a field, by its name, written
//! in place, or handed on through parameters, and walks it and each function
//! it calls. For a change, it asks where the changed thing came from
//! (`Walk::from`): a name from outside is the mistake; what it was given, or
//! made, is fine, and so is anything it can't tell. A mistake in the
//! framework's or a package's code is told at the game's call.
//!
//! A step written in a test may note what it saw in the test's own names.
//!
//! A map comes in another order on each side, so a loop over one may only do
//! what comes out the same in any order: `order`.
//!
//! What it can't see: a function value that comes from outside, such as one in
//! a struct's field or a trait's method; what a Luau package does; and what a
//! ray meets, which is as it was only where the world stands still. For those
//! `rivet.act` runs each step twice in Studio.

use std::cell::Cell;
use std::collections::{HashMap, HashSet};
use std::rc::Rc;

mod order;

use crate::diag::Diagnostic;
use crate::roblox::api;
use crate::source::{Part, Span};
use crate::typed::*;
use crate::types::{Ty, TypeId};

/// The mistakes, and the names from outside that these functions change.
pub fn check(p: &Program, parts: &[Part]) -> (Vec<Diagnostic>, HashSet<LocalId>) {
    let mut names = HashSet::new();
    let mut out: Vec<Diagnostic> = Vec::new();
    if p.structs.iter().all(|s| s.again.is_empty()) {
        return (out, names);
    }
    let known = Known::new(p);
    for (field, value) in marked(p, &known) {
        let mut roots = Vec::new();
        known.functions(p, value, &mut HashSet::new(), &mut roots);
        for root in roots {
            let mut w = Walk::new(p, parts, &known, &field, root);
            let frame = Frame::new(p, root, None, None);
            w.body(root, &frame);
            names.extend(w.names);
            // One step may be given twice, and two may call one function.
            for (_, d) in w.found {
                if !out.iter().any(|o| o.span.start == d.span.start) {
                    out.push(d);
                }
            }
        }
    }
    (out, names)
}

/// Asks of a value whether it comes out the same when it is worked out again
/// in another place, and working it out changes nothing but what it makes:
/// so each side can make its own (`crate::check::both`).
pub struct SameAgain<'a> {
    p: &'a Program,
    parts: &'a [Part],
    known: Known,
}

impl<'a> SameAgain<'a> {
    pub fn new(p: &'a Program, parts: &'a [Part]) -> Self {
        let known = Known::new(p);
        SameAgain { p, parts, known }
    }

    /// `Err` where it doesn't, with what it does, where that is short to say.
    pub fn ask(&self, value: TExprId) -> Result<(), Option<String>> {
        let mut w = Walk::new(self.p, self.parts, &self.known, "", Code::Value(value));
        let frame = Rc::new(Frame {
            names: HashMap::new(),
            given: None,
            around: None,
            depth: 0,
        });
        w.expr(value, &frame);
        let changed = || {
            let l = w.names.iter().min()?;
            Some(format!("changes `{}`", self.p.locals[*l as usize].name))
        };
        match w.told {
            None => Ok(()),
            Some(Kind::Clock) => Err(Some("reads a clock".to_string())),
            Some(Kind::Chance) => Err(Some("rolls a number".to_string())),
            Some(Kind::Order) => Err(Some("goes by a map's order".to_string())),
            Some(Kind::Change) => Err(changed()),
            Some(_) => Err(None),
        }
    }
}

/// Each value given to a marked field, with the field's name: where the
/// struct is made, where the field is set, and the field's own default.
fn marked(p: &Program, known: &Known) -> Vec<(String, TExprId)> {
    let is = |s: StructId, f: &str| p.structs[s as usize].again.iter().any(|a| a == f);
    let mut out = Vec::new();
    for e in &p.exprs {
        if let TExprKind::NewStruct(s, fields) = &e.kind {
            out.extend(fields.iter().filter(|(f, _)| is(*s, f)).cloned());
        }
    }
    for s in &p.structs {
        for (f, _, default) in &s.fields {
            if let Some(d) = default
                && s.again.contains(f)
            {
                out.push((f.clone(), *d));
            }
        }
    }
    for (o, f, value) in &known.set_fields {
        if let Ty::Struct(s, _) = p.types.get(p.expr(*o).ty)
            && is(*s, f)
        {
            out.push((f.clone(), *value));
        }
    }
    out
}

/// A function to walk: a named one, or a function value by its expression.
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
enum Code {
    Fn(FnId),
    Value(TExprId),
}

impl Code {
    fn body(self, p: &Program) -> &Block {
        match self {
            Code::Fn(f) => &p.fns[f as usize].body,
            Code::Value(e) => match &p.expr(e).kind {
                TExprKind::Closure { body, .. } => body,
                _ => unreachable!("a function value's code is a closure"),
            },
        }
    }

    fn params(self, p: &Program) -> &[LocalId] {
        match self {
            Code::Fn(f) => &p.fns[f as usize].params,
            Code::Value(e) => match &p.expr(e).kind {
                TExprKind::Closure { params, .. } => params,
                _ => &[],
            },
        }
    }
}

/// What the whole program says of its names and calls.
#[derive(Default)]
struct Known {
    /// What each name is made or set as.
    values: HashMap<LocalId, Vec<TExprId>>,
    /// Each function's parameters, by their place.
    params: HashMap<LocalId, (FnId, usize)>,
    /// The values of each call of a function.
    calls: HashMap<FnId, Vec<Vec<TExprId>>>,
    /// Each field set: the struct, the field and the value.
    set_fields: Vec<(TExprId, String, TExprId)>,
    /// The names a `test` declares: a step written in a test may note there
    /// what it saw.
    tests: HashMap<LocalId, Vec<Source>>,
    /// The lists that something sorts.
    sorted: HashSet<LocalId>,
}

impl Known {
    fn new(p: &Program) -> Known {
        let mut k = Known::default();
        for (i, f) in p.fns.iter().enumerate() {
            for (n, &l) in f.params.iter().enumerate() {
                k.params.insert(l, (i as FnId, n));
            }
            if f.tests() {
                names_in(p, &f.body, &mut k.tests);
            }
        }
        let mut blocks: Vec<&Block> = vec![&p.body];
        blocks.extend(p.fns.iter().map(|f| &f.body));
        for id in 0..p.exprs.len() as TExprId {
            blocks.extend(p.inner_blocks(id));
            if let TExprKind::Call(f, args) = &p.expr(id).kind
                && let TExprKind::Fn(g) = p.expr(*f).kind
            {
                k.calls.entry(g).or_default().push(args.clone());
            }
        }
        order::sorted(p, &mut k);
        while let Some(b) = blocks.pop() {
            for s in &b.stmts {
                match s {
                    TStmt::Let { local, value, .. } => {
                        k.values.entry(*local).or_default().push(*value)
                    }
                    TStmt::Assign { place, value, .. } => match place {
                        Place::Local(l) => k.values.entry(*l).or_default().push(*value),
                        Place::Field(o, f) => k.set_fields.push((*o, f.clone(), *value)),
                        _ => {}
                    },
                    _ => {}
                }
                blocks.extend(stmt_blocks(s));
            }
        }
        k
    }

    /// The functions a value may be, as far as names, parameters, branches
    /// and what a function gives back tell.
    fn functions(&self, p: &Program, e: TExprId, seen: &mut HashSet<LocalId>, out: &mut Vec<Code>) {
        let add = |c: Code, out: &mut Vec<Code>| {
            if !out.contains(&c) {
                out.push(c);
            }
        };
        match &p.expr(e).kind {
            TExprKind::Fn(f) => add(Code::Fn(*f), out),
            TExprKind::Closure { .. } => add(Code::Value(e), out),
            TExprKind::Local(l) => {
                if !seen.insert(*l) {
                    return;
                }
                for &v in self.values.get(l).into_iter().flatten() {
                    self.functions(p, v, seen, out);
                }
                if let Some((f, n)) = self.params.get(l) {
                    for args in self.calls.get(f).into_iter().flatten() {
                        if let Some(&a) = args.get(*n) {
                            self.functions(p, a, seen, out);
                        }
                    }
                }
            }
            TExprKind::Call(f, _) => {
                if let TExprKind::Fn(g) = p.expr(*f).kind {
                    for v in returns(p, &p.fns[g as usize].body) {
                        self.functions(p, v, seen, out);
                    }
                }
            }
            _ => {
                for v in branches(p, e) {
                    self.functions(p, v, seen, out);
                }
            }
        }
    }
}

/// The blocks a statement holds.
fn stmt_blocks(s: &TStmt) -> Option<&Block> {
    match s {
        TStmt::While { body, .. }
        | TStmt::Range { body, .. }
        | TStmt::Each { body, .. }
        | TStmt::On { body, .. }
        | TStmt::After { body, .. }
        | TStmt::Spawn { body, .. }
        | TStmt::Client { body, .. }
        | TStmt::Defer { body, .. } => Some(body),
        _ => None,
    }
}

/// The values one of which `e` is, when it is a choice between some.
fn branches(p: &Program, e: TExprId) -> Vec<TExprId> {
    match &p.expr(e).kind {
        TExprKind::If { then, els, .. } => then
            .tail
            .into_iter()
            .chain(els.as_ref().and_then(|b| b.tail))
            .collect(),
        TExprKind::Match { arms, .. } => arms.iter().filter_map(|a| a.body.tail).collect(),
        TExprKind::Coalesce(a, b) | TExprKind::OrElse(a, b) => vec![*a, *b],
        TExprKind::MakeOk(Some(a))
        | TExprKind::Try(a)
        | TExprKind::TryCall(a)
        | TExprKind::Catch(a)
        | TExprKind::Await(a)
        | TExprKind::AsClass(a, _) => vec![*a],
        _ => Vec::new(),
    }
}

/// What a function gives back: its last line, and each `return`'s value, those
/// of function values inside it aside.
fn returns(p: &Program, b: &Block) -> Vec<TExprId> {
    fn expr(p: &Program, e: TExprId, out: &mut Vec<TExprId>) {
        match &p.expr(e).kind {
            TExprKind::Closure { .. } => return,
            TExprKind::Return(Some(v)) => out.push(*v),
            _ => {}
        }
        for c in p.children(e) {
            expr(p, c, out);
        }
        for b in p.inner_blocks(e) {
            block(p, b, out);
            if let Some(t) = b.tail {
                expr(p, t, out);
            }
        }
    }
    fn block(p: &Program, b: &Block, out: &mut Vec<TExprId>) {
        for s in &b.stmts {
            for e in crate::effects::stmt_roots(s) {
                expr(p, e, out);
            }
            if let TStmt::While { body, .. }
            | TStmt::Range { body, .. }
            | TStmt::Each { body, .. } = s
            {
                block(p, body, out);
            }
        }
    }
    let mut out = Vec::new();
    block(p, b, &mut out);
    if let Some(t) = b.tail {
        expr(p, t, &mut out);
        out.push(t);
    }
    out
}

/// A way into a value: a struct's field, an item of a list, map or set, a
/// case's value, or a tuple's part.
#[derive(Clone, PartialEq, Debug)]
enum Step {
    Field(String),
    Item,
    Case(u32, usize),
    Part(u32),
}

/// Where a name inside a function gets what it holds.
#[derive(Clone, Copy)]
enum Source {
    Value(TExprId),
    /// An item of this list, map or set.
    ItemOf(TExprId),
    /// The value at a place of this case of an enum's value.
    CaseOf(TExprId, u32, usize),
    /// The function's own value at this place.
    Param(usize),
}

/// A run of a function: its names, the call that gave its values, and the
/// frame a function value was written in.
struct Frame {
    names: HashMap<LocalId, Vec<Source>>,
    given: Option<(Vec<TExprId>, Rc<Frame>)>,
    around: Option<Rc<Frame>>,
    depth: u32,
}

impl Frame {
    fn new(
        p: &Program,
        code: Code,
        given: Option<(Vec<TExprId>, Rc<Frame>)>,
        around: Option<Rc<Frame>>,
    ) -> Rc<Frame> {
        let mut names: HashMap<LocalId, Vec<Source>> = HashMap::new();
        for (i, &l) in code.params(p).iter().enumerate() {
            names.insert(l, vec![Source::Param(i)]);
        }
        names_in(p, code.body(p), &mut names);
        let depth = given.as_ref().map_or(0, |(_, f)| f.depth + 1);
        Rc::new(Frame {
            names,
            given,
            around,
            depth,
        })
    }
}

/// Every name a block declares, in the function values inside it too, with
/// what it may hold.
fn names_in(p: &Program, b: &Block, out: &mut HashMap<LocalId, Vec<Source>>) {
    for s in &b.stmts {
        match s {
            TStmt::Let { local, value, .. } => {
                out.entry(*local).or_default().push(Source::Value(*value))
            }
            TStmt::Assign {
                place: Place::Local(l),
                value,
                ..
            } => {
                // A name from outside that is set stays one from outside.
                if let Some(v) = out.get_mut(l) {
                    v.push(Source::Value(*value));
                }
            }
            TStmt::Range { var: Some(l), .. } => {
                out.entry(*l).or_default();
            }
            TStmt::Each { key, var, list, .. } => {
                for l in key.iter().chain(var) {
                    out.entry(*l).or_default().push(Source::ItemOf(*list));
                }
            }
            TStmt::On { params, .. } => {
                for l in params {
                    out.entry(*l).or_default();
                }
            }
            _ => {}
        }
        for e in crate::effects::stmt_roots(s) {
            names_of(p, e, out);
        }
        if let Some(b) = stmt_blocks(s) {
            names_in(p, b, out);
        }
    }
    if let Some(t) = b.tail {
        names_of(p, t, out);
    }
}

fn names_of(p: &Program, e: TExprId, out: &mut HashMap<LocalId, Vec<Source>>) {
    match &p.expr(e).kind {
        TExprKind::If {
            cond,
            bind: Some(l),
            ..
        } => out.entry(*l).or_default().push(Source::Value(*cond)),
        TExprKind::Match { scrutinee, arms } => {
            for arm in arms {
                for pat in &arm.pats {
                    if let Pattern::Case(c, names) = pat {
                        for (i, l) in names.iter().enumerate() {
                            if let Some(l) = l {
                                out.entry(*l)
                                    .or_default()
                                    .push(Source::CaseOf(*scrutinee, *c, i));
                            }
                        }
                    }
                }
                if let Some(g) = arm.guard {
                    names_of(p, g, out);
                }
            }
        }
        TExprKind::Closure { params, .. } => {
            for l in params {
                out.entry(*l).or_default();
            }
        }
        TExprKind::Retain(list, f) | TExprKind::Sort(list, f) | TExprKind::ListFn(_, list, f) => {
            if let TExprKind::Closure { params, .. } = &p.expr(*f).kind {
                for l in params {
                    out.entry(*l).or_default().push(Source::ItemOf(*list));
                }
            }
        }
        _ => {}
    }
    for c in p.children(e) {
        names_of(p, c, out);
    }
    for b in p.inner_blocks(e) {
        names_in(p, b, out);
    }
}

/// A thing from outside the function: a name, or a struct whose things the
/// whole game shares.
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
enum Outside {
    Name(LocalId),
    Struct(StructId),
}

/// What a call's value is to the function called, as far as it changes what
/// is found there: calls that agree are walked once.
#[derive(Clone, PartialEq, Eq, Hash)]
enum Given {
    Fine,
    Outside(Outside),
    /// Made by the caller, by the expression that makes it: it may hold
    /// something from outside.
    Made(TExprId),
    /// A function value, by its code.
    Code(Code),
    /// A bool that is true only where the function never runs again.
    Once,
}

/// Mistakes that are one kind on one line are told once.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Kind {
    Change,
    Clock,
    Chance,
    Read,
    Undone,
    Sent,
    Later,
    Order,
}

struct Walk<'a> {
    p: &'a Program,
    parts: &'a [Part],
    known: &'a Known,
    /// The marked field that holds the function, which messages name.
    field: &'a str,
    root: Code,
    seen: HashSet<(Code, Vec<Given>)>,
    /// The calls walked through to get here.
    calls: Vec<Span>,
    /// The statement being walked.
    line: Span,
    /// How much `from` has looked at for one question.
    fuel: Cell<u32>,
    found: Vec<((Span, Kind), Diagnostic)>,
    /// The first mistake there was, also one with no call of the game's to
    /// tell it at.
    told: Option<Kind>,
    /// The names from outside it changes.
    names: HashSet<LocalId>,
}

impl<'a> Walk<'a> {
    fn new(
        p: &'a Program,
        parts: &'a [Part],
        known: &'a Known,
        field: &'a str,
        root: Code,
    ) -> Walk<'a> {
        Walk {
            p,
            parts,
            known,
            field,
            root,
            seen: HashSet::new(),
            calls: Vec::new(),
            line: Span::default(),
            fuel: Cell::new(0),
            found: Vec::new(),
            told: None,
            names: HashSet::new(),
        }
    }

    fn body(&mut self, code: Code, frame: &Rc<Frame>) {
        self.block(code.body(self.p), frame);
    }

    // ---- Where a value came from ----

    fn outside_of(&self, e: TExprId, frame: &Rc<Frame>) -> Option<Outside> {
        self.fuel.set(2000);
        self.from(e, &[], frame)
    }

    /// The thing from outside that `e` is, or that is found at `path` inside
    /// it; `None` when it was given, made here, or nobody can tell.
    fn from(&self, e: TExprId, path: &[Step], frame: &Rc<Frame>) -> Option<Outside> {
        let fuel = self.fuel.get();
        if fuel == 0 || path.len() > 12 {
            return None;
        }
        self.fuel.set(fuel - 1);
        let p = self.p;
        let into = |step: Step| -> Vec<Step> {
            std::iter::once(step).chain(path.iter().cloned()).collect()
        };
        match &p.expr(e).kind {
            TExprKind::Local(l) => match find(frame, *l) {
                None => Some(Outside::Name(*l)),
                Some((sources, at)) => sources.iter().find_map(|s| match s {
                    Source::Value(v) => self.from(*v, path, &at),
                    Source::ItemOf(v) => self.from(*v, &into(Step::Item), &at),
                    Source::CaseOf(v, c, i) => self.from(*v, &into(Step::Case(*c, *i)), &at),
                    Source::Param(i) => {
                        let (args, caller) = at.given.as_ref()?;
                        self.from(*args.get(*i)?, path, caller)
                    }
                }),
            },
            // An Instance's property is the engine's: `walk` tells of it.
            TExprKind::Field(o, _) if self.instance(*o).is_some() => None,
            TExprKind::Field(o, f) => self.from(*o, &into(Step::Field(f.clone())), frame),
            TExprKind::Index(o, _)
            | TExprKind::ListIndex(o, _)
            | TExprKind::ListRemove(o, _)
            | TExprKind::Remove(o, _)
            | TExprKind::Pop(o)
            | TExprKind::ListFn(ListFn::Find | ListFn::Last | ListFn::Least, o, _) => {
                self.from(*o, &into(Step::Item), frame)
            }
            TExprKind::TupleGet(o, i) => self.from(*o, &into(Step::Part(*i)), frame),
            TExprKind::Entities(s) | TExprKind::Tagged(s) => {
                (path.first() == Some(&Step::Item)).then_some(Outside::Struct(*s))
            }
            TExprKind::SavedOf(s, _) | TExprKind::PlayerOf(s, _) | TExprKind::SavedMine(s) => {
                Some(Outside::Struct(*s))
            }
            TExprKind::Call(f, args) => {
                let (code, around) = self.callee(*f, frame)?;
                if frame.depth > 12 {
                    return None;
                }
                let inner = Frame::new(p, code, Some((args.clone(), frame.clone())), around);
                returns(p, code.body(p))
                    .into_iter()
                    .find_map(|v| self.from(v, path, &inner))
            }
            // Something new, which may hold something from outside.
            kind => {
                let Some((first, rest)) = path.split_first() else {
                    return branches(p, e)
                        .into_iter()
                        .find_map(|v| self.from(v, path, frame));
                };
                match (kind, first) {
                    (TExprKind::NewStruct(_, fields), Step::Field(f)) => {
                        let (_, v) = fields.iter().find(|(n, _)| n == f)?;
                        self.from(*v, rest, frame)
                    }
                    (TExprKind::NewList(items), Step::Item) => {
                        items.iter().find_map(|v| self.from(*v, rest, frame))
                    }
                    (TExprKind::NewMap(entries), Step::Item) => {
                        entries.iter().find_map(|(_, v)| self.from(*v, rest, frame))
                    }
                    (TExprKind::NewCase(_, c, values), Step::Case(d, i)) if c == d => {
                        self.from(*values.get(*i)?, rest, frame)
                    }
                    (TExprKind::Tuple(items), Step::Part(i)) => {
                        self.from(*items.get(*i as usize)?, rest, frame)
                    }
                    // A copy, a part or a set of a list holds the same items.
                    (TExprKind::ListFn(ListFn::Filter, l, _) | TExprKind::NewSet(l), _) => {
                        self.from(*l, path, frame)
                    }
                    (TExprKind::ListFn(ListFn::Map, _, f), Step::Item) => match &p.expr(*f).kind {
                        TExprKind::Closure { body, .. } => self.from(body.tail?, rest, frame),
                        _ => None,
                    },
                    (TExprKind::Builtin(Builtin::SubList, args), _) => {
                        self.from(*args.first()?, path, frame)
                    }
                    (TExprKind::Static(name, args), _) if name == "table.clone" => {
                        self.from(*args.first()?, path, frame)
                    }
                    _ => branches(p, e)
                        .into_iter()
                        .find_map(|v| self.from(v, path, frame)),
                }
            }
        }
    }

    /// The code a call runs, and the frame around it: a function by its name,
    /// a function value written in the step, or a `fn` inside a block.
    fn callee(&self, f: TExprId, frame: &Rc<Frame>) -> Option<(Code, Option<Rc<Frame>>)> {
        let p = self.p;
        match &p.expr(f).kind {
            TExprKind::Fn(g) => {
                let def = &p.fns[*g as usize];
                (def.remote == Remote::No && !def.event).then_some((Code::Fn(*g), None))
            }
            TExprKind::Closure { .. } => Some((Code::Value(f), Some(frame.clone()))),
            TExprKind::Local(l) => match find(frame, *l) {
                Some((sources, at)) => match sources {
                    [Source::Value(v)] => self.callee(*v, &at),
                    [Source::Param(i)] => {
                        let (args, caller) = at.given.as_ref()?;
                        self.callee(*args.get(*i)?, caller)
                    }
                    _ => None,
                },
                None => match self.known.values.get(l)?.as_slice() {
                    [v] if matches!(p.expr(*v).kind, TExprKind::Closure { .. }) => {
                        Some((Code::Value(*v), None))
                    }
                    [v] if matches!(p.expr(*v).kind, TExprKind::Fn(_)) => self.callee(*v, frame),
                    _ => None,
                },
            },
            _ => None,
        }
    }

    // ---- Where the function never runs again ----

    /// Whether `cond` is true only where the function never runs again, and
    /// whether it is false only there: `at.server`, `not at.server`.
    fn once(&self, cond: TExprId, frame: &Rc<Frame>) -> (bool, bool) {
        match &self.p.expr(cond).kind {
            TExprKind::Field(o, f) => match self.p.types.get(self.p.expr(*o).ty) {
                Ty::Struct(s, _) => (self.p.structs[*s as usize].once.contains(f), false),
                _ => (false, false),
            },
            TExprKind::Not(c) => {
                let (yes, no) = self.once(*c, frame);
                (no, yes)
            }
            TExprKind::Binary(BinOp::And, a, b) => {
                let (a, b) = (self.once(*a, frame), self.once(*b, frame));
                (a.0 || b.0, a.1 && b.1)
            }
            TExprKind::Binary(BinOp::Or, a, b) => {
                let (a, b) = (self.once(*a, frame), self.once(*b, frame));
                (a.0 && b.0, a.1 || b.1)
            }
            TExprKind::Local(l) => match find(frame, *l) {
                Some(([Source::Value(v)], at)) => self.once(*v, &at),
                Some(([Source::Param(i)], at)) => match at.given.as_ref() {
                    Some((args, caller)) if *i < args.len() => self.once(args[*i], caller),
                    _ => (false, false),
                },
                _ => (false, false),
            },
            _ => (false, false),
        }
    }

    // ---- The walk ----

    /// The lines of a block, in order. After `if not at.server { return }`
    /// the rest runs only where the function never runs again.
    fn block(&mut self, b: &Block, frame: &Rc<Frame>) {
        let line = self.line;
        for s in &b.stmts {
            self.line = s.span();
            self.stmt(s, frame);
            if let TStmt::Expr { expr, .. } = s
                && let TExprKind::If {
                    cond,
                    bind: None,
                    then,
                    els: None,
                } = &self.p.expr(*expr).kind
                && self.once(*cond, frame).1
                && crate::on_client::leaves(self.p, then)
            {
                self.line = line;
                return;
            }
        }
        if let Some(t) = b.tail {
            self.line = self.p.expr(t).span;
            self.expr(t, frame);
        }
        self.line = line;
    }

    fn stmt(&mut self, s: &TStmt, frame: &Rc<Frame>) {
        match s {
            TStmt::On { span, .. } => {
                let help = self.keeps_since(frame);
                self.tell(*span, Kind::Later, "`on` listens once more each time", help);
                return;
            }
            TStmt::After { span, .. } => {
                let help = self.keeps_since(frame);
                self.tell(
                    *span,
                    Kind::Later,
                    "what `after` started the first time still runs",
                    help,
                );
                return;
            }
            TStmt::Fn { .. } | TStmt::Client { .. } => return,
            _ => {}
        }
        for e in crate::effects::stmt_roots(s) {
            self.expr(e, frame);
        }
        if let TStmt::Assign { place, span, .. } = s {
            self.assign(place, *span, frame);
        }
        if let TStmt::Each {
            key,
            var,
            list,
            body,
            ..
        } = s
        {
            self.order(&[*key, *var], *list, body, frame);
        }
        if let Some(b) = stmt_blocks(s) {
            self.block(b, frame);
        }
    }

    /// A loop over a map or a set, which have no set order.
    fn order(
        &mut self,
        names: &[Option<LocalId>; 2],
        list: TExprId,
        body: &Block,
        frame: &Rc<Frame>,
    ) {
        let ty = self.p.types.strip_optional(self.p.expr(list).ty);
        let (what, keys) = match self.p.types.get(ty) {
            Ty::Map(..) => ("map", "its keys"),
            Ty::Set(_) => ("set", "its values"),
            _ => return,
        };
        let span = self.p.expr(list).span;
        if !self.own(&span) {
            return;
        }
        if let Some(left) = self.by_order(names, body, frame) {
            let what = format!("a {what} comes in no set order, so {left}");
            let help = format!("put {keys} in a list, `sort` it, and go through that");
            self.tell(span, Kind::Order, &what, help);
        }
    }

    fn assign(&mut self, place: &Place, span: Span, frame: &Rc<Frame>) {
        match place {
            Place::Local(l) => {
                if find(frame, *l).is_none() {
                    self.changes(Outside::Name(*l), span, frame);
                }
            }
            Place::Field(o, f) => match self.instance(*o) {
                Some(class) => self.touches(&format!("{}'s `{f}`", a(&class)), span, frame),
                None => self.change(*o, span, frame),
            },
            Place::Index(o, _) | Place::ListIndex(o, _) => self.change(*o, span, frame),
        }
    }

    fn expr(&mut self, e: TExprId, frame: &Rc<Frame>) {
        let p = self.p;
        let span = p.expr(e).span;
        match &p.expr(e).kind {
            TExprKind::If {
                cond, then, els, ..
            } => {
                self.expr(*cond, frame);
                let (yes, no) = self.once(*cond, frame);
                if !yes {
                    self.block(then, frame);
                }
                if let Some(b) = els
                    && !no
                {
                    self.block(b, frame);
                }
                return;
            }
            // `at.server and give(...)`: the right side runs only there.
            TExprKind::Binary(op @ (BinOp::And | BinOp::Or), a, b) => {
                self.expr(*a, frame);
                let (yes, no) = self.once(*a, frame);
                if !(if *op == BinOp::And { yes } else { no }) {
                    self.expr(*b, frame);
                }
                return;
            }
            TExprKind::Match { scrutinee, arms } => {
                self.expr(*scrutinee, frame);
                for arm in arms {
                    if let Some(g) = arm.guard {
                        self.expr(g, frame);
                        // `Fired if at.server => ...`
                        if self.once(g, frame).0 {
                            continue;
                        }
                    }
                    self.block(&arm.body, frame);
                }
                return;
            }
            TExprKind::Closure { body, .. } => {
                self.block(body, frame);
                return;
            }

            // What it changes.
            TExprKind::Push(o, _)
            | TExprKind::Clear(o)
            | TExprKind::Retain(o, _)
            | TExprKind::Sort(o, _)
            | TExprKind::ListRemove(o, _)
            | TExprKind::Pop(o)
            | TExprKind::Remove(o, _)
            | TExprKind::SetAdd(o, _) => self.change(*o, span, frame),
            TExprKind::EntityAdd(s, _) => {
                let what = format!("{} is added each time", a(&p.structs[*s as usize].name));
                let help = self.keep_it(frame);
                self.tell(span, Kind::Undone, &what, help);
            }
            TExprKind::EntityRemove(s, o) => {
                if self.outside_of(*o, frame).is_some() {
                    self.changes(Outside::Struct(*s), span, frame);
                }
            }
            TExprKind::PlayerReset(s)
            | TExprKind::PlayerLifeReset(s, _)
            | TExprKind::SavedTrade(s, ..) => self.changes(Outside::Struct(*s), span, frame),
            TExprKind::SavedSave(s, _) => {
                let what = format!("`{}` is saved each time", p.structs[*s as usize].name);
                let help = self.once_told(frame);
                self.tell(span, Kind::Undone, &what, help);
            }

            TExprKind::SavedHold(s, ..) => {
                let what = format!("`{}` is held each time", p.structs[*s as usize].name);
                let help = self.once_told(frame);
                self.tell(span, Kind::Undone, &what, help);
            }

            TExprKind::SavedAsk(g, ..) => self.sends(*g, span, frame),

            // The engine's things.
            TExprKind::Field(o, f) => {
                if let Some(class) = self.instance(*o)
                    && !stays(&class, f)
                {
                    self.reads(&format!("{}'s `{f}`", a(&class)), span, frame);
                    return;
                }
            }
            TExprKind::Method(o, m, args) => {
                if self.method(*o, m, args, span, frame) {
                    return;
                }
            }
            TExprKind::Child(_, s, i)
            | TExprKind::ChildWait(_, s, i)
            | TExprKind::Attr(_, s, i)
            | TExprKind::AttrWait(_, s, i) => {
                let def = &p.structs[*s as usize];
                let what = format!("{}'s `{}`", a(&def.name), def.fields[*i as usize].0);
                self.reads(&what, span, frame);
                return;
            }
            TExprKind::Tagged(s) => {
                let what = format!("which `{}`s there are", p.structs[*s as usize].name);
                self.reads(&what, span, frame);
                return;
            }
            TExprKind::InputState(s, i) => {
                let def = &p.structs[*s as usize];
                let what = format!(
                    "what the player holds of `{}.{}`",
                    def.name, def.fields[*i as usize].0
                );
                self.reads(&what, span, frame);
                return;
            }
            TExprKind::SetAttr(_, s, i, _) => {
                let def = &p.structs[*s as usize];
                let what = format!("{}'s `{}`", a(&def.name), def.fields[*i as usize].0);
                self.touches(&what, span, frame);
            }
            TExprKind::TagAdd(s, ..) | TExprKind::TagRemove(s, _) => {
                let what = format!("which `{}`s there are", p.structs[*s as usize].name);
                self.touches(&what, span, frame);
            }
            TExprKind::NewInstance(class, _) => {
                self.makes(class, span, frame);
                return;
            }
            TExprKind::AssetOf(s, i, _) => {
                let def = &p.structs[*s as usize];
                let name = &def.fields[*i as usize].0;
                self.touches(&format!("`{}.{name}`", def.name), span, frame);
                return;
            }
            TExprKind::Animate(s, ..) => {
                let name = p.structs[*s as usize].name.clone();
                self.touches(&format!("the moves of `{name}`"), span, frame);
                return;
            }

            TExprKind::Static(path, args) => self.library(path, args, span, frame),
            TExprKind::FireAll(f, _) => self.sends(*f, span, frame),
            TExprKind::Call(f, args) => self.call(*f, args, span, frame),

            // Only their values count.
            TExprKind::Number(_)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::Nil
            | TExprKind::Local(_)
            | TExprKind::Fn(_)
            | TExprKind::Global(_)
            | TExprKind::Service(_)
            | TExprKind::Binary(..)
            | TExprKind::Not(_)
            | TExprKind::Neg(_)
            | TExprKind::Builtin(..)
            | TExprKind::Index(..)
            | TExprKind::NewStruct(..)
            | TExprKind::NewMap(_)
            | TExprKind::NewList(_)
            | TExprKind::ListIndex(..)
            | TExprKind::ListLen(_)
            | TExprKind::IsCase(..)
            | TExprKind::Join(..)
            | TExprKind::ListFn(..)
            | TExprKind::Contains(..)
            | TExprKind::MapLen(_)
            | TExprKind::MapEmpty(..)
            | TExprKind::NewSet(_)
            | TExprKind::Interp(_)
            | TExprKind::NewCase(..)
            | TExprKind::SavedOf(..)
            | TExprKind::SavedLoaded(_)
            | TExprKind::SavedNotLoaded(_)
            | TExprKind::SavedMine(_)
            | TExprKind::PlayerOf(..)
            | TExprKind::PlayerAdded(_)
            | TExprKind::PlayerLife(_)
            | TExprKind::EnumItem(..)
            | TExprKind::Coalesce(..)
            | TExprKind::MakeOk(_)
            | TExprKind::MakeErr(_)
            | TExprKind::Try(_)
            | TExprKind::TryCall(_)
            | TExprKind::Catch(_)
            | TExprKind::OrElse(..)
            | TExprKind::Return(_)
            | TExprKind::Break(_)
            | TExprKind::Continue
            | TExprKind::AsClass(..)
            | TExprKind::AsTag(..)
            | TExprKind::AsKids(..)
            | TExprKind::AsKidsSure(..)
            | TExprKind::AsKidsWait(..)
            | TExprKind::EventWait(_)
            | TExprKind::TagSignal(..)
            | TExprKind::EntityHas(..)
            | TExprKind::EntityLen(_)
            | TExprKind::Entities(_)
            | TExprKind::Await(_)
            | TExprKind::Tuple(_)
            | TExprKind::TupleGet(..)
            | TExprKind::InputContext(_)
            | TExprKind::InputAction(..)
            | TExprKind::InputOf(..)
            | TExprKind::InputSignal(..)
            | TExprKind::AssetTemplate(..)
            | TExprKind::Animates(..)
            | TExprKind::Play(..)
            | TExprKind::Error => {}
            // Written after this pass.
            TExprKind::Follow(..)
            | TExprKind::Given(..)
            | TExprKind::Again(_)
            | TExprKind::RowField(..)
            | TExprKind::Show(_)
            | TExprKind::ShowItem(..)
            | TExprKind::Remake { .. }
            | TExprKind::Dirty(..)
            | TExprKind::Synced(_)
            | TExprKind::Tuned(..) => {}
        }
        for c in p.children(e) {
            self.expr(c, frame);
        }
    }

    /// A call of the game's own code: what it does counts as the step's.
    fn call(&mut self, f: TExprId, args: &[TExprId], span: Span, frame: &Rc<Frame>) {
        if let TExprKind::Fn(g) = self.p.expr(f).kind {
            let def = &self.p.fns[g as usize];
            if def.remote != Remote::No {
                return self.sends(g, span, frame);
            }
            if def.event {
                let what = format!("`{}` is called each time", def.name);
                let help = self.once_told(frame);
                return self.tell(span, Kind::Sent, &what, help);
            }
        }
        let Some((code, around)) = self.callee(f, frame) else {
            return;
        };
        let given: Vec<Given> = args.iter().map(|&a| self.given(a, frame)).collect();
        if frame.depth > 40 || !self.seen.insert((code, given)) {
            return;
        }
        let inner = Frame::new(self.p, code, Some((args.to_vec(), frame.clone())), around);
        self.calls.push(span);
        let line = self.line;
        self.body(code, &inner);
        self.line = line;
        self.calls.pop();
    }

    fn given(&self, e: TExprId, frame: &Rc<Frame>) -> Given {
        if self.once(e, frame).0 {
            return Given::Once;
        }
        if matches!(self.p.types.get(self.p.expr(e).ty), Ty::Fn(..)) {
            return self
                .callee(e, frame)
                .map_or(Given::Fine, |(code, _)| Given::Code(code));
        }
        if !self.can_change(self.p.expr(e).ty) {
            return Given::Fine;
        }
        match self.outside_of(e, frame) {
            Some(o) => Given::Outside(o),
            None => self.made(e, frame).map_or(Given::Fine, Given::Made),
        }
    }

    /// The expression that makes what `e` is, when it is made here.
    fn made(&self, e: TExprId, frame: &Rc<Frame>) -> Option<TExprId> {
        match &self.p.expr(e).kind {
            TExprKind::NewStruct(..)
            | TExprKind::NewList(_)
            | TExprKind::NewMap(_)
            | TExprKind::NewCase(..)
            | TExprKind::Tuple(_)
            | TExprKind::ListFn(ListFn::Filter | ListFn::Map, ..) => Some(e),
            TExprKind::Static(path, _) if path == "table.clone" => Some(e),
            TExprKind::Local(l) => match find(frame, *l)? {
                ([Source::Value(v), ..], at) => self.made(*v, &at),
                ([Source::Param(i)], at) => {
                    let (args, caller) = at.given.as_ref()?;
                    self.made(*args.get(*i)?, caller)
                }
                _ => None,
            },
            _ => None,
        }
    }

    /// Whether something can change a value of this type in place.
    fn can_change(&self, t: TypeId) -> bool {
        !matches!(
            self.p.types.get(self.p.types.strip_optional(t)),
            Ty::Bool
                | Ty::Int
                | Ty::Number
                | Ty::String
                | Ty::Nil
                | Ty::Unit
                | Ty::Moment
                | Ty::Rich
                | Ty::Enum(_)
        )
    }

    /// The class of the Instance `e` is, if it is one.
    fn instance(&self, e: TExprId) -> Option<String> {
        let ty = self.p.types.strip_optional(self.p.expr(e).ty);
        let c = self.p.types.class_of(ty)?;
        Some(api().classes[c as usize].name.clone())
    }

    /// `object.Name(args)`; whether nothing in it is left to look at.
    fn method(
        &mut self,
        o: TExprId,
        name: &str,
        args: &[TExprId],
        span: Span,
        frame: &Rc<Frame>,
    ) -> bool {
        let Some(class) = self.instance(o) else {
            // A `Random` from outside goes on from where it was, and a
            // `RaycastParams` from outside keeps what is put in it.
            if let Ty::Data(d, _) = self
                .p
                .types
                .get(self.p.types.strip_optional(self.p.expr(o).ty))
            {
                let kind = api().datatypes[*d as usize].name.as_str();
                if kind == "Random" && name != "Clone" || name == "AddToFilter" {
                    self.change(o, span, frame);
                }
                if kind == "Random"
                    && name == "Shuffle"
                    && let Some(&list) = args.first()
                {
                    self.change(list, span, frame);
                }
            }
            return false;
        };
        if name == "GetServerTimeNow" {
            self.clock("`workspace.GetServerTimeNow()`", span, frame);
            return true;
        }
        if RAYS.contains(&name) || STAYS_FNS.contains(&name) {
            return false;
        }
        let what = format!("{}'s `{name}()`", a(&class));
        let looks = ["Get", "Find", "Is", "Has", "Wait"];
        if name == "Clone" {
            self.makes(&class, span, frame);
        } else if looks.iter().any(|w| name.starts_with(w)) {
            self.reads(&format!("what {what} gives"), span, frame);
        } else {
            self.touches(&format!("what {what} does"), span, frame);
        }
        true
    }

    /// A call of one of Luau's or Roblox's libraries.
    fn library(&mut self, path: &str, args: &[TExprId], span: Span, frame: &Rc<Frame>) {
        match path {
            "rivet_now" => self.clock("`Moment.now()`", span, frame),
            "os.clock" | "time" | "tick" | "elapsedTime" | "DateTime.now" => {
                self.clock(&format!("`{path}()`"), span, frame)
            }
            // With a date of its own, neither reads the clock.
            "os.time" if args.is_empty() => self.clock("`os.time()`", span, frame),
            "os.date" if args.len() < 2 => self.clock("`os.date()`", span, frame),
            "math.random" => self.chance("`math.random()`", span, frame),
            "Random.new" if args.is_empty() => self.chance("`Random()`", span, frame),
            "task.delay" | "task.defer" | "task.spawn" => {
                let help = self.keeps_since(frame);
                let what = format!("what `{path}` started the first time still runs");
                self.tell(span, Kind::Later, &what, help);
            }
            "Instance.new" | "Instance.fromExisting" => self.makes("Instance", span, frame),
            _ => {
                if let Some(to) = crate::effects::library_changes(path, args) {
                    self.change(to, span, frame);
                }
            }
        }
    }

    // ---- What is told ----

    /// A change of what `e` is: a mistake when that is from outside.
    fn change(&mut self, e: TExprId, span: Span, frame: &Rc<Frame>) {
        if let Some(o) = self.outside_of(e, frame) {
            self.changes(o, span, frame);
        }
    }

    fn changes(&mut self, o: Outside, span: Span, frame: &Rc<Frame>) {
        let name = match o {
            Outside::Name(l) if self.known.tests.contains_key(&l) => return,
            Outside::Name(l) => {
                self.names.insert(l);
                &self.p.locals[l as usize].name
            }
            Outside::Struct(s) => &self.p.structs[s as usize].name,
        };
        let what = format!("`{name}` doesn't go back with it");
        let mut help = self.keep_it(frame);
        if let Some(once) = self.once_field(frame) {
            help += &format!("; what only the server does goes under {once}");
        }
        self.tell(span, Kind::Change, &what, help);
    }

    fn reads(&mut self, what: &str, span: Span, frame: &Rc<Frame>) {
        let what = format!("{what} doesn't go back with it");
        let help = match (self.ways(frame), self.thing(frame)) {
            (Some((at, s)), Some(f)) if self.has(s, "place") => format!(
                "`{at}.place({f})` is where it stood then; what else is needed is kept in `{f}`"
            ),
            _ => self.keep_it(frame),
        };
        self.tell(span, Kind::Read, &what, help);
    }

    fn touches(&mut self, what: &str, span: Span, frame: &Rc<Frame>) {
        let help = self.once_told(frame);
        self.tell(span, Kind::Undone, &format!("{what} isn't undone"), help);
    }

    fn makes(&mut self, class: &str, span: Span, frame: &Rc<Frame>) {
        let help = self.once_told(frame);
        let what = format!("{} is made each time", a(class));
        self.tell(span, Kind::Undone, &what, help);
    }

    fn sends(&mut self, f: FnId, span: Span, frame: &Rc<Frame>) {
        let what = format!("`{}` is sent each time", self.p.fns[f as usize].name);
        let help = self.once_told(frame);
        self.tell(span, Kind::Sent, &what, help);
    }

    fn clock(&mut self, what: &str, span: Span, frame: &Rc<Frame>) {
        let help = match self.ways(frame) {
            Some((at, s)) if self.has(s, "now") => {
                format!("`{at}.now()` is the time of the step that runs")
            }
            _ => "take the time from what it is given".to_string(),
        };
        let what = format!("{what} is another time then");
        self.tell(span, Kind::Clock, &what, help);
    }

    fn chance(&mut self, what: &str, span: Span, frame: &Rc<Frame>) {
        let seed = match self.ways(frame) {
            Some((at, s)) if self.p.structs[s as usize].field_index("tick").is_some() => {
                format!("{at}.tick")
            }
            _ => "seed".to_string(),
        };
        let help = format!(
            "a `Random` made from what it is given gives the same each time: `Random({seed}).NextNumber()`"
        );
        let what = format!("{what} is another number then");
        self.tell(span, Kind::Chance, &what, help);
    }

    /// Whether this is the game's own code: not the framework's or a package's.
    fn own(&self, s: &Span) -> bool {
        let i = self
            .parts
            .iter()
            .rposition(|part| part.start <= s.start)
            .unwrap_or(0);
        self.parts.get(i).is_none_or(|part| {
            !crate::framework::owns(&part.name) && !part.name.starts_with("packages/")
        })
    }

    /// The mistake, at the game's own line: in the framework or a package, at
    /// the call that led there.
    fn tell(&mut self, span: Span, kind: Kind, what: &str, help: String) {
        self.told.get_or_insert(kind);
        let (at, line) = if self.own(&span) {
            (span, self.line)
        } else {
            match self.calls.iter().rev().find(|s| self.own(s)) {
                Some(&s) => (s, s),
                None => return,
            }
        };
        if self.found.iter().any(|(k, _)| *k == (line, kind)) {
            return;
        }
        let message = format!(
            "`{}` can go back and run this again, and {what}",
            self.field
        );
        self.found
            .push(((line, kind), Diagnostic::new(at, message).help(help)));
    }

    // ---- What to write instead, in the names used there ----

    /// The parameter that is asked about the run, `at`, and its struct: the
    /// one with a marked `@once`, or a `now`.
    fn ways(&self, frame: &Rc<Frame>) -> Option<(String, StructId)> {
        let asked = |s: StructId| !self.p.structs[s as usize].once.is_empty() || self.has(s, "now");
        self.struct_param(frame, &asked)
    }

    /// The parameter whose fields go back, `f`.
    fn thing(&self, frame: &Rc<Frame>) -> Option<String> {
        let &first = self.root.params(self.p).first()?;
        let Ty::Struct(s, _) = self.p.types.get(self.p.locals[first as usize].ty) else {
            return None;
        };
        let s = *s;
        self.struct_param(frame, &|t| t == s).map(|(name, _)| name)
    }

    /// A struct among the values of the function this is in, or else of the
    /// one that runs again.
    fn struct_param(
        &self,
        frame: &Rc<Frame>,
        fits: &dyn Fn(StructId) -> bool,
    ) -> Option<(String, StructId)> {
        let p = self.p;
        let mut here: Vec<(usize, LocalId)> = frame
            .names
            .iter()
            .filter_map(|(&l, s)| match s.as_slice() {
                [Source::Param(i)] => Some((*i, l)),
                _ => None,
            })
            .collect();
        here.sort();
        here.into_iter()
            .map(|(_, l)| l)
            .chain(self.root.params(p).iter().copied())
            .find_map(|l| {
                let local = &p.locals[l as usize];
                match p.types.get(local.ty) {
                    Ty::Struct(s, _) if fits(*s) && local.name != "_" => {
                        Some((local.name.clone(), *s))
                    }
                    _ => None,
                }
            })
    }

    fn has(&self, s: StructId, method: &str) -> bool {
        self.p.structs[s as usize]
            .methods
            .iter()
            .any(|(n, _)| n == method)
    }

    /// `if at.server`, where the function never runs again.
    fn once_field(&self, frame: &Rc<Frame>) -> Option<String> {
        let (at, s) = self.ways(frame)?;
        let field = self.p.structs[s as usize].once.first()?;
        Some(format!("`if {at}.{field}`"))
    }

    fn keep_it(&self, frame: &Rc<Frame>) -> String {
        match self.thing(frame) {
            Some(f) => format!("keep it in `{f}`, which does"),
            None => "keep it in what it is given, which does".to_string(),
        }
    }

    fn keeps_since(&self, frame: &Rc<Frame>) -> String {
        match self.thing(frame) {
            Some(f) => format!("keep in `{f}` since when, and look at it in each step"),
            None => "keep since when in what it is given, and look at it each time".to_string(),
        }
    }

    fn once_told(&self, frame: &Rc<Frame>) -> String {
        let once = self.once_field(frame);
        match self.ways(frame) {
            Some((at, s)) if self.has(s, "tell") => format!(
                "`{at}.tell(...)` it, which everyone hears once{}",
                once.map_or(String::new(), |w| format!(
                    "; what only the server does goes under {w}"
                ))
            ),
            _ => match once {
                Some(w) => format!("it runs once under {w}"),
                None => "do it after, from what the function left in what it was given".to_string(),
            },
        }
    }
}

/// The frame that declares a name, and what it holds there.
fn find(frame: &Rc<Frame>, l: LocalId) -> Option<(&[Source], Rc<Frame>)> {
    let mut f = frame;
    loop {
        if let Some(s) = f.names.get(&l) {
            return Some((s, f.clone()));
        }
        f = f.around.as_ref()?;
    }
}

/// `a Player`, `an Instance`.
fn a(name: &str) -> String {
    let an = name.starts_with(['A', 'E', 'I', 'O', 'U']);
    format!("{} {name}", if an { "an" } else { "a" })
}

/// What an Instance says that never changes while the game runs.
fn stays(class: &str, name: &str) -> bool {
    match name {
        "ClassName" => true,
        "Gravity" => class == "Workspace",
        "LocalPlayer" => class == "Players",
        "UserId" | "Name" | "DisplayName" | "AccountAge" => class == "Player",
        "PlaceId" | "GameId" | "JobId" | "PlaceVersion" => class == "DataModel",
        _ => false,
    }
}

/// Roblox's ways to ask what is in the world's way. Whether what they meet
/// stands still, only the game knows.
const RAYS: &[&str] = &[
    "Raycast",
    "Blockcast",
    "Spherecast",
    "Shapecast",
    "GetPartBoundsInBox",
    "GetPartBoundsInRadius",
    "GetPartsInPart",
];

/// Methods that give the same each time.
const STAYS_FNS: &[&str] = &["IsA", "IsServer", "IsClient", "IsStudio"];

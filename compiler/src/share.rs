//! Shared reads: a value read again, when nothing between could have changed
//! it, is read once into a local, and a value a loop reads that the loop
//! cannot change is read once before it.
//!
//! The reads shared are a struct's field, a data type's field, a list's
//! length, a list's place, an Instance's child and a tag struct's field:
//! `enemy.next`, `offset.Magnitude`, `PATH.len()`, `PATH[next]`,
//! `chest.Prize`, `rock.ore`. Each is written down as a key; two
//! expressions with the same key read the same value while the key lives.
//! A key dies when code that could change it runs ([`crate::effects`] says
//! what): `enemy.next += 1` kills every Enemy's `next`, a call kills what
//! the function sets, `enemies.push(e)` kills every `[Enemy]`'s length. A
//! child or a tag field dies at anything that changes the engine or fires
//! one of its signals, such as a property set: under Immediate signals any
//! script's handler runs inside it, and may move the child or set the
//! attribute.
//!
//! A read is moved up to the line before the statement it first runs in,
//! then every later read while the key lives uses the local:
//!
//! - **Within a block**, when the first read runs every time that statement
//!   does, before any branch, and the key is read at least twice.
//! - **Out of a loop**, when the loop cannot change the key and the key's
//!   names are all from outside it. The read then runs once, even if the loop
//!   runs no turn or the branch that reads it never runs: these reads never
//!   fail and have no effects, so that changes nothing a program can see.
//!   One of a name that may be `nil`, `last.count` where a test said it is
//!   there, is read before the loop only where the test was before it too.
//!
//! - **A top-level name, in a function's loop**, when the name never changes
//!   and the loop cannot yield: `local PATH = PATH` before the loop, so the
//!   loop reads a local, not an upvalue. Only a yield lets the top level run
//!   meanwhile. A list kept by field is left out: its loops read its columns
//!   once already.
//!
//! A list's place, `PATH[next]`, can fail past the list's end. It is shared
//! only within a block, and only when it is the first thing its statement
//! does: the error comes at the same line, after the same effects (hard
//! limit 1).
//!
//! The top level runs once, and its lines are split between the server and
//! each client, so nothing is moved there; the blocks inside it are done.

use crate::fast::HashSet;

use crate::effects::{Analysis, Effects, does, stmt_roots};
use crate::typed::*;
use crate::types::{Ty, TypeId, UNIT};

#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub(crate) enum Key {
    Local(LocalId),
    Num(u64),
    /// A field, with the struct it belongs to; none for a data type's, such
    /// as a Vector3's, which never changes.
    Field(Box<Key>, Option<StructId>, Name),
    /// A list's length, with the list's type.
    Len(Box<Key>, TypeId),
    /// A list's place, with the list's type.
    Item(Box<Key>, Box<Key>, TypeId),
    /// An Instance's child, by the type with children and the child's place
    /// in it, and whether the read stops when the child is gone (one not
    /// marked `?`).
    Child(Box<Key>, StructId, u32, bool),
    /// A tag struct's field, read from the Instance's attribute.
    Attr(Box<Key>, StructId, u32),
}

impl Key {
    /// Whether reading it can stop with an error.
    fn fails(&self) -> bool {
        match self {
            Key::Local(_) | Key::Num(_) => false,
            Key::Field(b, _, _) | Key::Len(b, _) | Key::Attr(b, _, _) => b.fails(),
            Key::Child(b, _, _, sure) => *sure || b.fails(),
            Key::Item(..) => true,
        }
    }

    /// Whether `e` is a read of the same kind, before its own key is made.
    fn may_be(&self, p: &Program, e: TExprId) -> bool {
        match (self, &p.expr(e).kind) {
            (Key::Field(_, _, f), TExprKind::Field(_, g)) => f == g,
            (Key::Local(l), TExprKind::Local(m)) => l == m,
            (Key::Num(_), TExprKind::Number(_))
            | (Key::Len(..), TExprKind::ListLen(_))
            | (Key::Item(..), TExprKind::ListIndex(..))
            | (Key::Child(..), TExprKind::Child(..))
            | (Key::Attr(..), TExprKind::Attr(..)) => true,
            _ => false,
        }
    }

    fn mentions(&self, ls: &HashSet<LocalId>) -> bool {
        match self {
            Key::Local(l) => ls.contains(l),
            Key::Num(_) => false,
            Key::Field(b, _, _) | Key::Len(b, _) | Key::Child(b, ..) | Key::Attr(b, ..) => {
                b.mentions(ls)
            }
            Key::Item(b, i, _) => b.mentions(ls) || i.mentions(ls),
        }
    }

    pub(crate) fn killed_by(&self, e: &Effects) -> bool {
        if e.all {
            return true;
        }
        match self {
            Key::Local(l) => e.sets_local(*l),
            Key::Num(_) => false,
            Key::Field(b, s, f) => {
                s.is_some_and(|s| e.sets_field(s, *f) || e.removes(s)) || b.killed_by(e)
            }
            Key::Len(b, t) => e.resizes(*t) || b.killed_by(e),
            Key::Item(b, i, t) => {
                e.resizes(*t) || e.sets_items(*t) || b.killed_by(e) || i.killed_by(e)
            }
            Key::Child(b, ..) | Key::Attr(b, ..) => e.moves_instances() || b.killed_by(e),
        }
    }

    /// A name for the local that holds it.
    fn name(&self, p: &Program) -> String {
        let field = |s: &StructId, i: &u32| p.structs[*s as usize].fields[*i as usize].0;
        let base = |k: &Key| match k {
            Key::Local(l) => p.locals[*l as usize].name.clone(),
            Key::Field(_, _, f) => f.to_string(),
            Key::Child(_, s, i, _) | Key::Attr(_, s, i) => field(s, i).to_string(),
            _ => "value".to_string(),
        };
        match self {
            Key::Field(b, _, f) => format!("{}_{f}", base(b)),
            Key::Child(b, s, i, _) | Key::Attr(b, s, i) => format!("{}_{}", base(b), field(s, i)),
            Key::Len(b, _) => format!("{}_len", base(b)),
            Key::Item(b, _, _) => format!("{}_item", base(b)),
            _ => "value".to_string(),
        }
    }
}

/// The key of a read that can be shared, if `e` is one.
pub(crate) fn key(p: &Program, e: TExprId) -> Option<Key> {
    match &p.expr(e).kind {
        TExprKind::Local(l) => Some(Key::Local(*l)),
        TExprKind::Number(n) => Some(Key::Num(n.to_bits())),
        TExprKind::Field(o, f) => {
            // An enum with values lives in its struct's fields, read in parts.
            if let Ty::OwnEnum(en, _) = p.types.get(p.expr(e).ty)
                && p.enums[*en as usize].has_data()
            {
                return None;
            }
            match p.types.get(p.expr(*o).ty) {
                Ty::Struct(s, _) => Some(Key::Field(Box::new(key(p, *o)?), Some(*s), *f)),
                // A grouped entity's field, which no read can find removed;
                // its keys are left to the writer, which knows them per group.
                Ty::Entity(s) if p.grouped.contains(s) && !p.is_entity_key(*s, f) => {
                    Some(Key::Field(Box::new(key(p, *o)?), Some(*s), *f))
                }
                // A Luau package's table can change at any call.
                Ty::Data(d, _) if crate::roblox::api().datatypes[*d as usize].package => None,
                Ty::Data(..) => Some(Key::Field(Box::new(key(p, *o)?), None, *f)),
                _ => None,
            }
        }
        TExprKind::ListLen(l) => Some(Key::Len(Box::new(key(p, *l)?), p.expr(*l).ty)),
        TExprKind::ListIndex(l, i) => Some(Key::Item(
            Box::new(key(p, *l)?),
            Box::new(key(p, *i)?),
            p.expr(*l).ty,
        )),
        TExprKind::Child(o, s, i) => {
            let ty = p.structs[*s as usize].fields[*i as usize].1;
            let sure = !p.types.is_optional(ty);
            Some(Key::Child(Box::new(key(p, *o)?), *s, *i, sure))
        }
        TExprKind::Attr(o, s, i) => Some(Key::Attr(Box::new(key(p, *o)?), *s, *i)),
        _ => None,
    }
}

fn candidate(p: &Program, e: TExprId) -> Option<Key> {
    key(p, e).filter(|k| !matches!(k, Key::Local(_) | Key::Num(_)))
}

pub fn share_reads(p: &mut Program) {
    let a = Analysis::new(p);
    // Struct defaults are one expression for every struct made: never
    // touched.
    let mut shared = HashSet::default();
    for s in &p.structs {
        for (_, _, d) in &s.fields {
            if let Some(d) = d {
                p.each_expr(*d, &mut |e| {
                    shared.insert(e);
                });
            }
        }
    }
    // The top level's names that never change: inside a function they are
    // read from outside it, so a loop there reads them once before it. A
    // list kept by field is left alone: its loops read its columns once.
    let columns = crate::storage::kept_by_field(p, &a);
    let top = p
        .body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Let { local, .. }
                if !p.locals[*local as usize].mutable && !columns.contains_key(local) =>
            {
                Some(*local)
            }
            _ => None,
        })
        .collect();
    let mut s = Sharer {
        a,
        shared,
        top,
        in_function: false,
        there: Vec::new(),
    };
    let mut body = std::mem::take(&mut p.body);
    s.nested_in_block(p, &mut body);
    p.body = body;
    s.in_function = true;
    for f in 0..p.fns.len() {
        let mut body = std::mem::take(&mut p.fns[f].body);
        s.block(p, &mut body);
        p.fns[f].body = body;
    }
}

struct Sharer {
    a: Analysis,
    shared: HashSet<TExprId>,
    top: HashSet<LocalId>,
    /// In a function, a handler's or timer's body or a closure, where the
    /// top level's names are read from outside.
    in_function: bool,
    /// The names of a type that may be `nil` that a test before this line
    /// found there. A test the checker followed further than `tested` does
    /// leaves a read where it is.
    there: Vec<LocalId>,
}

/// What a condition says is there, when it holds and when it doesn't.
fn tested(p: &Program, cond: TExprId) -> (Vec<LocalId>, Vec<LocalId>) {
    fn name(p: &Program, e: TExprId) -> Vec<LocalId> {
        match p.expr(e).kind {
            TExprKind::Local(l) if !p.locals[l as usize].mutable => vec![l],
            // `hit is Part`.
            TExprKind::AsClass(x, _) | TExprKind::AsTag(x, _) => name(p, x),
            _ => Vec::new(),
        }
    }
    let nil = |e: TExprId| matches!(p.expr(e).kind, TExprKind::Nil);
    let and = |mut a: Vec<LocalId>, b: Vec<LocalId>| {
        a.extend(b);
        a
    };
    match &p.expr(cond).kind {
        TExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b) if nil(*a) || nil(*b) => {
            let there = name(p, if nil(*a) { *b } else { *a });
            match op {
                BinOp::Ne => (there, Vec::new()),
                _ => (Vec::new(), there),
            }
        }
        TExprKind::IsCase(x, ..) => (name(p, *x), Vec::new()),
        TExprKind::Not(c) => {
            let (yes, no) = tested(p, *c);
            (no, yes)
        }
        TExprKind::Binary(BinOp::And, a, b) => (and(tested(p, *a).0, tested(p, *b).0), Vec::new()),
        TExprKind::Binary(BinOp::Or, a, b) => (Vec::new(), and(tested(p, *a).1, tested(p, *b).1)),
        _ => (Vec::new(), Vec::new()),
    }
}

/// Whether a block's last line leaves it, so nothing after it runs.
fn leaves(p: &Program, b: &Block) -> bool {
    let last = match (b.tail, b.stmts.last()) {
        (Some(t), _) => t,
        (None, Some(TStmt::Expr { expr, .. })) => *expr,
        _ => return false,
    };
    matches!(
        p.expr(last).kind,
        TExprKind::Return(_)
            | TExprKind::Break(_)
            | TExprKind::Continue
            | TExprKind::Builtin(Builtin::Error, _)
    )
}

/// What a statement says is there once it has run.
fn tested_by(p: &Program, s: &TStmt) -> Vec<LocalId> {
    let TStmt::Expr { expr, .. } = s else {
        return Vec::new();
    };
    match &p.expr(*expr).kind {
        TExprKind::If {
            cond,
            bind: None,
            then,
            els,
        } => {
            let (yes, no) = tested(p, *cond);
            match els {
                _ if leaves(p, then) => no,
                Some(els) if leaves(p, els) => yes,
                _ => Vec::new(),
            }
        }
        _ => Vec::new(),
    }
}

/// A read of a key, where the walk found it.
struct Occ {
    node: TExprId,
    /// The statement it sits in, counted from the walk's first.
    stmt: usize,
    /// It may not run: in a branch, or in a loop.
    conditional: bool,
    in_loop: bool,
    /// Something that acts (a call, a write, a check) ran before it.
    after_act: bool,
}

/// A walk over code in the order it runs, finding the reads of one key while
/// it lives.
struct Scan<'a> {
    p: &'a Program,
    a: &'a Analysis,
    shared: &'a HashSet<TExprId>,
    k: &'a Key,
    live: bool,
    cond: u32,
    looped: u32,
    acted: bool,
    stmt: usize,
    found: Vec<Occ>,
}

impl Scan<'_> {
    fn stmts(&mut self, stmts: &[TStmt], tail: Option<TExprId>) {
        for (i, s) in stmts.iter().enumerate() {
            // Once the key is dead, no read after it is one of its.
            if !self.live {
                return;
            }
            self.stmt = i;
            self.statement(s);
        }
        if let Some(t) = tail {
            self.stmt = stmts.len();
            self.expr(t);
        }
    }

    fn block(&mut self, b: &Block) {
        for s in &b.stmts {
            self.statement(s);
        }
        if let Some(t) = b.tail {
            self.expr(t);
        }
    }

    fn statement(&mut self, s: &TStmt) {
        if !self.live {
            return;
        }
        match s {
            TStmt::Let { value, .. } => self.expr(*value),
            TStmt::Expr { expr, .. } => self.expr(*expr),
            TStmt::Assign { place, .. } => {
                for e in stmt_roots(s) {
                    self.expr(e);
                }
                self.acted = true;
                if self.live && self.a.write_does(self.p, place, |d| self.k.killed_by(d)) {
                    self.live = false;
                }
            }
            TStmt::While { cond, body, .. } => {
                let mut eff = self.a.expr(self.p, *cond);
                eff.add(&self.a.block(self.p, body));
                self.looped(&eff, |s| {
                    s.expr(*cond);
                    s.block(body);
                });
            }
            TStmt::Range { from, to, body, .. } => {
                self.expr(*from);
                self.expr(*to);
                let eff = self.a.block(self.p, body);
                self.looped(&eff, |s| s.block(body));
            }
            TStmt::Each { list, body, .. } => {
                self.expr(*list);
                let eff = self.a.block(self.p, body);
                self.looped(&eff, |s| s.block(body));
            }
            // A `spawn` block runs now, up to its first wait, as a function
            // of its own, and so may a handler (`effects::direct_stmt`): what
            // it changes ends the key.
            TStmt::On { .. } | TStmt::After { .. } | TStmt::Spawn { .. } => {
                for e in stmt_roots(s) {
                    self.expr(e);
                }
                self.acted = true;
                let eff = self.a.stmt(self.p, s);
                if self.k.killed_by(&eff) {
                    self.live = false;
                }
            }
            // A `defer` runs when its block ends, which is after every line
            // the walk reaches in that block: its reads are its own, and
            // what it changes ends the key here already.
            TStmt::Defer { .. } => {
                self.acted = true;
                let eff = self.a.stmt(self.p, s);
                if self.k.killed_by(&eff) {
                    self.live = false;
                }
            }
            TStmt::Fn { .. } | TStmt::Client { .. } => {}
        }
    }

    /// A loop: a key it can change is dead in it and after it; else its
    /// reads count, as reads that may run many times or none.
    fn looped(&mut self, eff: &Effects, walk: impl FnOnce(&mut Self)) {
        if self.k.killed_by(eff) {
            self.live = false;
        }
        self.looped += 1;
        self.cond += 1;
        walk(self);
        self.cond -= 1;
        self.looped -= 1;
        self.acted = true;
    }

    /// Branches that run in place of each other, from the same start; the
    /// key lives after only if it lives at the end of each. `none` adds the
    /// way that runs no branch.
    fn branches(&mut self, ways: &[&dyn Fn(&mut Self)], none: bool) {
        let start = self.live;
        let mut end = start;
        self.cond += 1;
        for way in ways {
            self.live = start;
            way(self);
            end &= self.live;
        }
        self.cond -= 1;
        self.live = if none { end && start } else { end };
    }

    fn expr(&mut self, e: TExprId) {
        if !self.live {
            return;
        }
        if self.k.may_be(self.p, e)
            && !self.shared.contains(&e)
            && key(self.p, e).as_ref() == Some(self.k)
        {
            self.found.push(Occ {
                node: e,
                stmt: self.stmt,
                conditional: self.cond > 0,
                in_loop: self.looped > 0,
                after_act: self.acted,
            });
            return;
        }
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::If {
                cond, then, els, ..
            } => {
                self.expr(*cond);
                match els {
                    Some(els) => self.branches(
                        &[&|s: &mut Self| s.block(then), &|s: &mut Self| s.block(els)],
                        false,
                    ),
                    None => self.branches(&[&|s: &mut Self| s.block(then)], true),
                }
            }
            TExprKind::Match { scrutinee, arms } => {
                self.expr(*scrutinee);
                // Guards run in turn until an arm fits; each arm's body runs
                // after the guards above it.
                let start = self.live;
                let mut end = true;
                self.cond += 1;
                for arm in arms {
                    if let Some(g) = arm.guard {
                        self.expr(g);
                    }
                    let guarded = self.live;
                    self.block(&arm.body);
                    end &= self.live;
                    self.live = guarded;
                }
                self.cond -= 1;
                self.live = start && end && self.live;
            }
            TExprKind::Binary(BinOp::And | BinOp::Or, a, b)
            | TExprKind::Coalesce(a, b)
            | TExprKind::OrElse(a, b) => {
                self.expr(*a);
                let b = *b;
                self.branches(&[&|s: &mut Self| s.expr(b)], true);
            }
            TExprKind::Retain(l, keep)
            | TExprKind::Sort(l, keep)
            | TExprKind::ListFn(_, l, keep) => {
                self.expr(*l);
                match &p.expr(*keep).kind {
                    TExprKind::Closure { body, .. } => {
                        let eff = self.a.block(p, body);
                        self.looped(&eff, |s| s.block(body));
                    }
                    _ => self.expr(*keep),
                }
                self.act(e);
            }
            // Runs only where it is called, which is `retain`, above.
            TExprKind::Closure { .. } => {}
            _ => {
                for c in p.children(e) {
                    self.expr(c);
                }
                self.act(e);
            }
        }
    }

    /// What the node does itself, after its values.
    fn act(&mut self, e: TExprId) {
        if does(self.p, e).in_order() {
            self.acted = true;
        }
        if self.live && self.a.node_does(self.p, e, |d| self.k.killed_by(d)) {
            self.live = false;
        }
    }
}

impl Sharer {
    /// One block: at each statement, the reads moved up before it, then the
    /// blocks inside it.
    fn block(&mut self, p: &mut Program, b: &mut Block) {
        let there = self.there.len();
        let mut j = 0;
        while j <= b.stmts.len() {
            if j == b.stmts.len() && b.tail.is_none() {
                break;
            }
            self.forward(p, b, j);
            // A `while` may run no turn at all, and often runs none: reads
            // moved out of it go under an `if` of its test, so they run only
            // when the loop does.
            // The test is copied before any read in it is moved.
            let guard = match b.stmts.get(j) {
                Some(TStmt::While { cond, .. }) if guardable(p, *cond) => Some(copy_test(p, *cond)),
                _ => None,
            };
            let mut inside: Vec<TStmt> = Vec::new();
            // What the test says is there is so where those reads go.
            let before = self.there.len();
            if let Some(test) = guard {
                self.there.extend(tested(p, test).0);
            }
            while let Some((k, first, lifted)) = self.hoist(p, b, j) {
                let span = match b.stmts.get(j) {
                    Some(s) => s.span(),
                    None => p.expr(b.tail.unwrap()).span,
                };
                let ty = p.expr(first).ty;
                let local = p.locals.len() as LocalId;
                let (name, made) = match k {
                    Key::Local(l) => (p.locals[l as usize].name.clone(), Made::Copy(l)),
                    _ => (k.name(p), Made::Read),
                };
                p.locals.push(Local {
                    name,
                    ty,
                    mutable: false,
                    span,
                    side: Side::Both,
                    made,
                });
                let value = copy(p, first);
                let mut occs = self.scan(p, b, j, &k);
                let guarded = guard.is_some() && lifted;
                if guarded {
                    occs.retain(|o| o.stmt == 0);
                }
                for o in occs {
                    p.exprs[o.node as usize].kind = TExprKind::Local(local);
                }
                let st = TStmt::Let { local, value, span };
                if guarded {
                    inside.push(st);
                } else {
                    b.stmts.insert(j, st);
                    j += 1;
                }
            }
            self.there.truncate(before);
            match b.stmts.get_mut(j) {
                Some(s) => {
                    let mut s = std::mem::replace(
                        s,
                        TStmt::Fn {
                            f: 0,
                            span: crate::source::Span { start: 0, end: 0 },
                        },
                    );
                    self.nested_in_stmt(p, &mut s);
                    b.stmts[j] = s;
                }
                None => {
                    if let Some(t) = b.tail {
                        self.nested_in_expr(p, t);
                    }
                }
            }
            if let Some(test) = guard
                && !inside.is_empty()
            {
                let w = b.stmts.remove(j);
                let span = w.span();
                inside.push(w);
                let e = p.add(
                    TExprKind::If {
                        cond: test,
                        bind: None,
                        then: Block {
                            stmts: inside,
                            tail: None,
                        },
                        els: None,
                    },
                    UNIT,
                    span,
                );
                b.stmts.insert(j, TStmt::Expr { expr: e, span });
            }
            if let Some(s) = b.stmts.get(j) {
                self.there.extend(tested_by(p, s));
            }
            j += 1;
        }
        self.there.truncate(there);
    }

    /// Whether the read is of a name that may be `nil`, and no test before
    /// this line said it is there: read any earlier, it could stop.
    fn untested(&self, p: &Program, k: &Key) -> bool {
        match k {
            Key::Local(l) => {
                p.types.is_optional(p.locals[*l as usize].ty) && !self.there.contains(l)
            }
            Key::Num(_) => false,
            Key::Field(b, ..) | Key::Len(b, _) | Key::Child(b, ..) | Key::Attr(b, ..) => {
                self.untested(p, b)
            }
            Key::Item(b, i, _) => self.untested(p, b) || self.untested(p, i),
        }
    }

    /// A struct's field set at statement `j` and read again while nothing
    /// could change it: the value goes into a local first, the field is set
    /// from it, and the reads after read the local. `mob.position += d` then
    /// `mob.position.X` reads the field once, not twice, and native code
    /// knows the local's type (the towers' step, 3.2 to 2.4 ms native). The
    /// object must be a read that cannot fail and that the value cannot
    /// change, so working the value out first changes no order. Whether it
    /// did.
    fn forward(&self, p: &mut Program, b: &mut Block, j: usize) -> bool {
        let Some(TStmt::Assign {
            place: Place::Field(o, f),
            value,
            span,
        }) = b.stmts.get(j)
        else {
            return false;
        };
        let (o, f, value, span) = (*o, *f, *value, *span);
        let s = match p.types.get(p.expr(o).ty) {
            Ty::Struct(s, _) => *s,
            Ty::Entity(s) if p.grouped.contains(s) && !p.is_entity_key(*s, &f) => *s,
            _ => return false,
        };
        if p.structs[s as usize].tag.is_some() {
            return false;
        }
        let ty = match p.structs[s as usize]
            .fields
            .iter()
            .find(|(n, _, _)| *n == f)
        {
            Some((_, t, _)) => *t,
            None => return false,
        };
        // An enum with values lives in its struct's fields, read in parts.
        if let Ty::OwnEnum(en, _) = p.types.get(ty)
            && p.enums[*en as usize].has_data()
        {
            return false;
        }
        let Some(base) = key(p, o) else {
            return false;
        };
        if base.fails() || base.killed_by(&self.a.expr(p, value)) {
            return false;
        }
        let k = Key::Field(Box::new(base), Some(s), f);
        let occs = self.scan(p, b, j + 1, &k);
        if occs.is_empty() {
            return false;
        }
        let local = p.locals.len() as LocalId;
        p.locals.push(Local {
            name: k.name(p),
            ty,
            mutable: false,
            span,
            side: Side::Both,
            made: Made::Read,
        });
        for occ in occs {
            p.exprs[occ.node as usize].kind = TExprKind::Local(local);
        }
        let read = p.add(TExprKind::Local(local), ty, p.expr(value).span);
        if let TStmt::Assign { value: v, .. } = &mut b.stmts[j] {
            *v = read;
        }
        b.stmts.insert(j, TStmt::Let { local, value, span });
        true
    }

    /// The live reads of `k` from statement `j` on.
    fn scan(&self, p: &Program, b: &Block, j: usize, k: &Key) -> Vec<Occ> {
        let mut s = Scan {
            p,
            a: &self.a,
            shared: &self.shared,
            k,
            live: true,
            cond: 0,
            looped: 0,
            acted: false,
            stmt: 0,
            found: Vec::new(),
        };
        s.stmts(&b.stmts[j.min(b.stmts.len())..], b.tail);
        s.found
    }

    /// A read to move before statement `j` (or the block's last value), with
    /// the read the local's value is copied from.
    fn hoist(&self, p: &Program, b: &Block, j: usize) -> Option<(Key, TExprId, bool)> {
        let (roots, is_loop, declared) = match b.stmts.get(j) {
            Some(s) => (
                stmt_nodes(p, s),
                matches!(
                    s,
                    TStmt::While { .. } | TStmt::Range { .. } | TStmt::Each { .. }
                ),
                declared_in_stmt(p, s),
            ),
            None => {
                let t = b.tail?;
                let mut nodes = Vec::new();
                post_order(p, t, &mut nodes);
                (nodes, false, declared_in_expr(p, t))
            }
        };
        // A top-level name is read once before a loop that cannot let the
        // top level run on, which only a yield does.
        let top = is_loop && self.in_function && {
            let e = self.a.stmt(p, &b.stmts[j]);
            !e.all && !e.yields
        };
        let mut tried = HashSet::default();
        for e in roots {
            if self.shared.contains(&e) {
                continue;
            }
            let k = match (&p.expr(e).kind, candidate(p, e)) {
                (_, Some(k)) => k,
                (TExprKind::Local(l), None) if top && self.top.contains(l) => Key::Local(*l),
                _ => continue,
            };
            if k.mentions(&declared) || !tried.insert(k.clone()) {
                continue;
            }
            if !matches!(k, Key::Local(_)) && self.untested(p, &k) {
                continue;
            }
            let occs = self.scan(p, b, j, &k);
            let Some(first) = occs.first() else { continue };
            if first.stmt != 0 {
                continue;
            }
            let lifted = is_loop && first.in_loop && !k.fails();
            let weight: usize = occs.iter().map(|o| if o.in_loop { 2 } else { 1 }).sum();
            let shared = !matches!(k, Key::Local(_))
                && !first.conditional
                && !first.in_loop
                && weight >= 2
                && (!k.fails() || !first.after_act);
            if lifted || shared {
                return Some((k, first.node, lifted));
            }
        }
        None
    }

    /// The blocks inside a statement, each done as a block of its own. The
    /// bodies of handlers, timers and client blocks run on their own, later.
    fn nested_in_stmt(&mut self, p: &mut Program, s: &mut TStmt) {
        for e in stmt_roots(s) {
            self.nested_in_expr(p, e);
        }
        match s {
            TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
                self.block(p, body)
            }
            TStmt::On { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. }
            | TStmt::Defer { body, .. } => self.function(p, body),
            TStmt::Client { body, .. } => self.block(p, body),
            TStmt::Fn { .. } | TStmt::Let { .. } | TStmt::Expr { .. } | TStmt::Assign { .. } => {}
        }
    }

    /// The top level's statements: only the blocks inside them.
    fn nested_in_block(&mut self, p: &mut Program, b: &mut Block) {
        for j in 0..b.stmts.len() {
            let mut s = std::mem::replace(
                &mut b.stmts[j],
                TStmt::Fn {
                    f: 0,
                    span: crate::source::Span { start: 0, end: 0 },
                },
            );
            self.nested_in_stmt(p, &mut s);
            b.stmts[j] = s;
        }
        if let Some(t) = b.tail {
            self.nested_in_expr(p, t);
        }
    }

    fn nested_in_expr(&mut self, p: &mut Program, e: TExprId) {
        let rows = match p.expr(e).kind {
            TExprKind::Remake {
                keyed: true, body, ..
            } => Some(body),
            _ => None,
        };
        for c in p.children(e) {
            if Some(c) == rows {
                self.rows(p, c);
            } else {
                self.nested_in_expr(p, c);
            }
        }
        let mut kind = std::mem::replace(&mut p.exprs[e as usize].kind, TExprKind::Error);
        match &mut kind {
            TExprKind::If {
                cond, then, els, ..
            } => {
                let (yes, no) = tested(p, *cond);
                self.where_there(yes, |s| s.block(p, then));
                if let Some(els) = els {
                    self.where_there(no, |s| s.block(p, els));
                }
            }
            TExprKind::Match { arms, .. } => {
                for arm in arms.iter_mut() {
                    if let Some(g) = arm.guard {
                        self.nested_in_expr(p, g);
                    }
                    self.block(p, &mut arm.body);
                }
            }
            TExprKind::Closure { body, .. } => self.function(p, body),
            _ => {}
        }
        p.exprs[e as usize].kind = kind;
    }

    fn where_there(&mut self, there: Vec<LocalId>, run: impl FnOnce(&mut Self)) {
        let mark = self.there.len();
        self.there.extend(there);
        run(self);
        self.there.truncate(mark);
    }

    /// The function value that makes kept rows: its loop stays its only
    /// line, which the writer knows rows by, so nothing moves up before it.
    fn rows(&mut self, p: &mut Program, made: TExprId) {
        let mut kind = std::mem::replace(&mut p.exprs[made as usize].kind, TExprKind::Error);
        if let TExprKind::Closure { body, .. } = &mut kind {
            let outer = std::mem::replace(&mut self.in_function, true);
            self.nested_in_block(p, body);
            self.in_function = outer;
        }
        p.exprs[made as usize].kind = kind;
    }

    /// The body of a function of its own in the Luau.
    fn function(&mut self, p: &mut Program, body: &mut Block) {
        let outer = std::mem::replace(&mut self.in_function, true);
        self.block(p, body);
        self.in_function = outer;
    }
}

/// The expression nodes a statement holds, children before parents, in the
/// blocks inside it too, but not in handlers, timers or declared functions.
fn stmt_nodes(p: &Program, s: &TStmt) -> Vec<TExprId> {
    let mut out = Vec::new();
    for e in stmt_roots(s) {
        post_order(p, e, &mut out);
    }
    match s {
        TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
            block_nodes(p, body, &mut out)
        }
        _ => {}
    }
    out
}

fn block_nodes(p: &Program, b: &Block, out: &mut Vec<TExprId>) {
    for s in &b.stmts {
        out.extend(stmt_nodes(p, s));
    }
    if let Some(t) = b.tail {
        post_order(p, t, out);
    }
}

fn post_order(p: &Program, e: TExprId, out: &mut Vec<TExprId>) {
    for c in p.children(e) {
        post_order(p, c, out);
    }
    if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
        for arm in arms {
            if let Some(g) = arm.guard {
                post_order(p, g, out);
            }
        }
    }
    match &p.expr(e).kind {
        TExprKind::Closure { .. } => {}
        _ => {
            for b in p.inner_blocks(e) {
                block_nodes(p, b, out);
            }
        }
    }
    if let Some(body) = p.in_place_fn(e) {
        block_nodes(p, body, out);
    }
    out.push(e);
}

/// Every name a statement declares, in the blocks inside it too.
fn declared_in_stmt(p: &Program, s: &TStmt) -> HashSet<LocalId> {
    let mut out = HashSet::default();
    let b = Block {
        stmts: vec![s.clone()],
        tail: None,
    };
    declared_in_block(p, &b, &mut out);
    out
}

pub(crate) fn declared_in_expr(p: &Program, e: TExprId) -> HashSet<LocalId> {
    let b = Block {
        stmts: Vec::new(),
        tail: Some(e),
    };
    let mut out = HashSet::default();
    declared_in_block(p, &b, &mut out);
    out
}

pub(crate) fn declared_in_block(p: &Program, b: &Block, out: &mut HashSet<LocalId>) {
    for inner in crate::effects::blocks_within(p, b) {
        for s in &inner.stmts {
            match s {
                TStmt::Let { local, .. } => {
                    out.insert(*local);
                }
                TStmt::Range { var, .. } => out.extend(*var),
                TStmt::Each { key, var, .. } => {
                    out.extend(*key);
                    out.extend(*var);
                }
                TStmt::On { params, .. } => out.extend(params.iter().copied()),
                _ => {}
            }
        }
    }
    p.each_expr_in_block(b, &mut |e| match &p.expr(e).kind {
        TExprKind::If { bind, .. } => out.extend(*bind),
        TExprKind::Match { arms, .. } => {
            for arm in arms {
                for pat in &arm.pats {
                    if let Pattern::Case(_, binds) = pat {
                        out.extend(binds.iter().flatten().copied());
                    }
                }
            }
        }
        TExprKind::Closure { params, .. } => out.extend(params.iter().copied()),
        _ => {}
    });
}

/// A new copy of a read, node for node.
/// Whether a loop's test can run twice, once more before the loop, with
/// nothing anyone can see: reads that never fail, compared, and not `true`,
/// which always runs a turn.
fn guardable(p: &Program, cond: TExprId) -> bool {
    fn plain(p: &Program, e: TExprId, size: &mut usize) -> bool {
        *size += 1;
        if *size > 8 {
            return false;
        }
        match &p.expr(e).kind {
            TExprKind::Bool(_) | TExprKind::Number(_) | TExprKind::Nil => true,
            TExprKind::Not(a) => plain(p, *a, size),
            TExprKind::Binary(op, a, b) => {
                matches!(
                    op,
                    BinOp::Eq
                        | BinOp::Ne
                        | BinOp::Lt
                        | BinOp::Le
                        | BinOp::Gt
                        | BinOp::Ge
                        | BinOp::And
                        | BinOp::Or
                ) && plain(p, *a, size)
                    && plain(p, *b, size)
            }
            _ => key(p, e).is_some_and(|k| !k.fails()),
        }
    }
    !matches!(p.expr(cond).kind, TExprKind::Bool(true)) && plain(p, cond, &mut 0)
}

/// A copy of a test [`guardable`] takes.
fn copy_test(p: &mut Program, e: TExprId) -> TExprId {
    let x = p.expr(e).clone();
    let kind = match x.kind {
        TExprKind::Not(a) => TExprKind::Not(copy_test(p, a)),
        TExprKind::Binary(op, a, b) => {
            let a = copy_test(p, a);
            TExprKind::Binary(op, a, copy_test(p, b))
        }
        k @ (TExprKind::Bool(_) | TExprKind::Nil) => k,
        _ => return copy(p, e),
    };
    p.add(kind, x.ty, x.span)
}

fn copy(p: &mut Program, e: TExprId) -> TExprId {
    let x = p.expr(e).clone();
    let kind = match x.kind {
        TExprKind::Field(o, f) => TExprKind::Field(copy(p, o), f),
        TExprKind::ListLen(l) => TExprKind::ListLen(copy(p, l)),
        TExprKind::ListIndex(l, i) => {
            let l = copy(p, l);
            TExprKind::ListIndex(l, copy(p, i))
        }
        TExprKind::Child(o, s, i) => TExprKind::Child(copy(p, o), s, i),
        TExprKind::Attr(o, s, i) => TExprKind::Attr(copy(p, o), s, i),
        k @ (TExprKind::Local(_) | TExprKind::Number(_)) => k,
        _ => unreachable!("only reads with a key are copied"),
    };
    p.add(kind, x.ty, x.span)
}

//! A change to what a followed `var` holds, made through another name.
//!
//! `for row in rows { row.coins += 1 }`, `let first = rows[1]` then
//! `first.coins += 1`, `pay(rows[1])`: each changes what `rows` holds, and
//! none says its name. What follows `rows` runs again after these too, told
//! by the type of the struct changed, since two names may hold one, and by
//! where a list or map was made. Only a field, list or map that what follows
//! the `var` reads counts, so a loop that moves every enemy says nothing to a
//! label that shows how many there are.
//!
//! A `var` at the top level is told where the change is written. One in a
//! function is told after the call that changes it, since no other function
//! sees it. A loop that waits for nothing tells them once, when it is done.

use std::collections::{BTreeSet, HashMap, HashSet};

use super::made::Made;
use super::{Through, Touch, changed, jump_out, merge, reads_block, reads_expr, type_keys};
use crate::typed::Remote;
use crate::typed::{At, Block, Builtin, FnId, ListFn, LocalId, Made as MadeBy, Place, Program};
use crate::typed::{ShowKey, StructId, TExprId, TExprKind, TStmt};
use crate::types::Ty;

/// What code changes and a screen reads: a field of any struct of a kind, or
/// what is in a list, map or set, known by where it was made.
#[derive(Clone, PartialEq, Eq, PartialOrd, Ord)]
pub enum What {
    Field(StructId, String),
    In(TExprId),
}

pub type Whats = BTreeSet<What>;

/// The `var`s that hold structs, lists or maps, with what each holds by
/// type. A synced one is followed by type already.
pub fn holders(p: &Program) -> HashMap<LocalId, BTreeSet<ShowKey>> {
    let locals = p.locals.iter().enumerate();
    locals
        .filter(|(_, l)| l.mutable && l.made == MadeBy::No)
        .filter(|(i, _)| !p.synced.iter().any(|&(s, _)| s as usize == *i))
        .map(|(i, l)| (i as LocalId, type_keys(p, l.ty)))
        .filter(|(_, keys)| !keys.is_empty())
        .collect()
}

/// What a statement or loop is known by.
pub fn id_of(s: &TStmt) -> Option<TExprId> {
    crate::effects::stmt_roots(s).first().copied()
}

/// The followed `var`s that code changes through another name.
pub struct Held {
    made: Made,
    top: HashSet<LocalId>,
    /// Each, with what the things that follow it read of what it holds.
    pub read: HashMap<LocalId, Whats>,
    /// What each function changes, through what it calls, besides what it
    /// made itself and gave to nobody yet.
    writes: Vec<Whats>,
}

impl Held {
    /// Of `holds`, those `found` follows and code changes another way.
    pub fn new(
        p: &Program,
        holds: &HashMap<LocalId, BTreeSet<ShowKey>>,
        top: &HashSet<LocalId>,
        found: &Through,
    ) -> Held {
        let made = Made::new(p);
        let mut read = read(p, holds, found, &made);
        let nobody = HashMap::new();
        let walk = |b: &Block| {
            let mut w = Walk::new(p, &made, top, &nobody, &[]);
            w.block(b, None);
            (w.writes, w.calls)
        };
        let (mut writes, calls): (Vec<Whats>, Vec<HashSet<FnId>>) =
            p.fns.iter().map(|f| walk(&f.body)).unzip();
        let mut written = walk(&p.body).0;
        written.extend(writes.iter().flatten().cloned());
        read.retain(|_, r| {
            r.retain(|w| written.contains(w));
            !r.is_empty()
        });
        loop {
            let mut more = false;
            for f in 0..writes.len() {
                for &g in &calls[f] {
                    if g as usize != f {
                        let theirs = writes[g as usize].clone();
                        let before = writes[f].len();
                        writes[f].extend(theirs);
                        more |= writes[f].len() > before;
                    }
                }
            }
            if !more {
                break;
            }
        }
        Held {
            made,
            top: top.clone(),
            read,
            writes,
        }
    }

    /// After which statement, loop or last line each `var` is told, by
    /// [`id_of`] and by the last line itself.
    pub fn told(&self, p: &Program) -> HashMap<TExprId, BTreeSet<LocalId>> {
        let mut out = HashMap::new();
        if self.read.is_empty() {
            return out;
        }
        for b in p.fns.iter().map(|f| &f.body).chain([&p.body]) {
            let mut w = Walk::new(p, &self.made, &self.top, &self.read, &self.writes);
            w.block(b, None);
            out.extend(w.told);
        }
        out
    }
}

/// What the things that follow each `var` read of what it holds.
fn read(
    p: &Program,
    holds: &HashMap<LocalId, BTreeSet<ShowKey>>,
    found: &Through,
    made: &Made,
) -> HashMap<LocalId, Whats> {
    let all: BTreeSet<ShowKey> = holds.values().flatten().cloned().collect();
    let mut by_fn: Vec<Touch> = p
        .fns
        .iter()
        .map(|f| reads_block(p, &all, &f.body))
        .collect();
    loop {
        let mut more = false;
        for f in 0..by_fn.len() {
            for g in by_fn[f].calls.clone() {
                let theirs = by_fn[g as usize].clone();
                more |= merge(&mut by_fn[f], &theirs);
            }
        }
        if !more {
            break;
        }
    }
    // What one value or block reads, and the `let`s it reads by name.
    let reads = |e: TExprId| -> BTreeSet<ShowKey> {
        let mut out = Touch::default();
        let mut todo = vec![e];
        let mut seen: HashSet<LocalId> = HashSet::new();
        while let Some(e) = todo.pop() {
            let mut t = Touch::default();
            reads_expr(p, &all, e, &mut t);
            for g in t.calls.clone() {
                merge(&mut t, &by_fn[g as usize]);
            }
            merge(&mut out, &t);
            p.each_expr(e, &mut |x| {
                if let TExprKind::Local(l) = p.expr(x).kind
                    && let Some(&v) = found.again.get(&l)
                    && seen.insert(l)
                {
                    todo.push(v);
                }
            });
        }
        out.keys
    };
    let mut out: HashMap<LocalId, Whats> = HashMap::new();
    let mut note = |keys: &BTreeSet<ShowKey>, read: &dyn Fn() -> BTreeSet<ShowKey>| {
        let vars: Vec<LocalId> = keys
            .iter()
            .filter_map(|k| match k {
                ShowKey::Local(l) if holds.contains_key(l) => Some(*l),
                _ => None,
            })
            .collect();
        if vars.is_empty() {
            return;
        }
        let read = read();
        for l in vars {
            let whats = out.entry(l).or_default();
            for k in read.intersection(&holds[&l]) {
                if let ShowKey::Field(s, f) = k {
                    whats.insert(What::Field(*s, f.clone()));
                    whats.extend(made.field(*s, f).map(What::In));
                } else {
                    whats.extend(made.local(l).map(What::In));
                }
            }
        }
    };
    for (e, j, keys) in &found.props {
        if let TExprKind::NewInstance(_, props) = &p.expr(*e).kind {
            note(keys, &|| reads(props[*j].1));
        }
    }
    for (e, keys) in &found.remakes {
        if let TExprKind::Remake { body, .. } = p.expr(*e).kind {
            note(keys, &|| reads(body));
        }
    }
    // A value given to a function is read where the function reads its
    // parameter.
    for (a, keys) in &found.given {
        note(keys, &|| {
            let mut out = reads(*a);
            for x in &p.exprs {
                if let TExprKind::Call(f, args) = &x.kind
                    && args.contains(a)
                    && let TExprKind::Fn(g) = p.expr(*f).kind
                {
                    out.extend(by_fn[g as usize].keys.iter().cloned());
                }
            }
            out
        });
    }
    out
}

/// Whether a value is a struct, list, map or set made as it is worked out.
fn makes(p: &Program, e: TExprId) -> bool {
    match &p.expr(e).kind {
        TExprKind::NewStruct(..)
        | TExprKind::NewList(_)
        | TExprKind::NewMap(_)
        | TExprKind::NewSet(_)
        | TExprKind::ListFn(ListFn::Filter | ListFn::Map, ..)
        | TExprKind::Builtin(Builtin::SubList, _) => true,
        TExprKind::Static(name, _) => name == "table.clone",
        TExprKind::Coalesce(a, b) => makes(p, *a) && makes(p, *b),
        TExprKind::If { .. } | TExprKind::Match { .. } => p
            .inner_blocks(e)
            .iter()
            .all(|b| b.tail.is_some_and(|t| makes(p, t))),
        _ => false,
    }
}

/// Goes through a block in order, with the names seen there.
struct Walk<'a> {
    p: &'a Program,
    made: &'a Made,
    top: &'a HashSet<LocalId>,
    /// The `var`s followed, with what is read of each.
    read: &'a HashMap<LocalId, Whats>,
    by_fn: &'a [Whats],
    /// Those of a function or block, once declared.
    scope: Vec<LocalId>,
    /// What was made here and given to nobody yet: no `var` holds it.
    fresh: HashSet<LocalId>,
    writes: Whats,
    calls: HashSet<FnId>,
    told: HashMap<TExprId, BTreeSet<LocalId>>,
}

impl<'a> Walk<'a> {
    fn new(
        p: &'a Program,
        made: &'a Made,
        top: &'a HashSet<LocalId>,
        read: &'a HashMap<LocalId, Whats>,
        by_fn: &'a [Whats],
    ) -> Self {
        Walk {
            p,
            made,
            top,
            read,
            by_fn,
            scope: Vec::new(),
            fresh: HashSet::new(),
            writes: Whats::new(),
            calls: HashSet::new(),
            told: HashMap::new(),
        }
    }

    /// `after`: the loop whose end tells what its lines change.
    fn block(&mut self, b: &Block, after: Option<TExprId>) {
        let seen = self.scope.len();
        for s in &b.stmts {
            let id = id_of(s);
            let here = after.or(id);
            match s {
                TStmt::Assign {
                    place: Place::Field(o, f),
                    ..
                } => {
                    if let Ty::Struct(s, _) | Ty::Entity(s) = self.p.types.get(self.p.expr(*o).ty) {
                        let whats = vec![What::Field(*s, f.clone())];
                        self.change(whats, *o, here, true);
                    }
                }
                TStmt::Assign {
                    place: Place::Index(o, _) | Place::ListIndex(o, _),
                    ..
                } => self.change_in(*o, here, true),
                _ => {}
            }
            for e in crate::effects::stmt_roots(s) {
                let said = matches!(s, TStmt::Expr { .. });
                self.expr(e, here, after, said);
            }
            match s {
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. } => {
                    // Its next turn may change what this one gave away.
                    self.gives_block(body);
                    let once = !self.waits(body) && jump_out(self.p, body, 1).is_none();
                    self.block(body, after.or(id.filter(|_| once)));
                }
                TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } => {
                    self.gives_block(body);
                    self.block(body, None);
                }
                TStmt::Let { .. }
                | TStmt::Expr { .. }
                | TStmt::Assign { .. }
                | TStmt::Fn { .. } => {}
            }
            self.gives_stmt(s);
            if let TStmt::Let { local, value, .. } = s {
                if makes(self.p, *value) {
                    self.fresh.insert(*local);
                }
                if self.read.contains_key(local) && !self.top.contains(local) {
                    self.scope.push(*local);
                }
            }
        }
        if let Some(t) = b.tail {
            self.expr(t, after.or(Some(t)), after, false);
            self.gives(t, false);
        }
        self.scope.truncate(seen);
    }

    /// `here`: where what it changes is told. `said` when it is a line of its
    /// own, whose change of a `var` by name `Mark` tells itself.
    fn expr(&mut self, e: TExprId, here: Option<TExprId>, after: Option<TExprId>, said: bool) {
        if let Some((_, target)) = changed(self.p, e) {
            self.change_in(target, here, said);
        }
        match &self.p.expr(e).kind {
            TExprKind::Call(f, _) => {
                if let TExprKind::Fn(g) = self.p.expr(*f).kind
                    && self.p.fns[g as usize].remote == Remote::No
                    && let Some(theirs) = self.by_fn.get(g as usize)
                {
                    for l in self.scope.clone() {
                        if !self.read[&l].is_disjoint(theirs) {
                            self.tell(l, here);
                        }
                    }
                }
            }
            TExprKind::Fn(g) if self.p.fns[*g as usize].remote == Remote::No => {
                self.calls.insert(*g);
            }
            TExprKind::Closure { body, .. } => {
                self.gives_block(body);
                self.block(body, None);
                return;
            }
            _ => {}
        }
        for c in self.p.children(e) {
            self.expr(c, here, after, false);
        }
        // Each block of an `if` or `match` tells what its own lines change,
        // unless a loop around them does.
        for b in self.p.inner_blocks(e) {
            self.block(b, after);
        }
    }

    /// A change in the list, map or set `target` gives.
    fn change_in(&mut self, target: TExprId, here: Option<TExprId>, said: bool) {
        let whats = self.made.changed(target).map(What::In).collect();
        self.change(whats, target, here, said);
    }

    /// A change of `whats`, reached through `target`.
    fn change(&mut self, whats: Vec<What>, target: TExprId, here: Option<TExprId>, said: bool) {
        let mut root = target;
        while let TExprKind::Field(o, _) | TExprKind::Index(o, _) | TExprKind::ListIndex(o, _) =
            &self.p.expr(root).kind
        {
            root = *o;
        }
        let root = match self.p.expr(root).kind {
            TExprKind::Local(l) if self.fresh.contains(&l) => return,
            TExprKind::Local(l) => Some(l),
            _ => None,
        };
        for w in whats {
            let told: Vec<LocalId> = self
                .read
                .iter()
                .filter(|(l, read)| {
                    !(said && Some(**l) == root)
                        && read.contains(&w)
                        && (self.top.contains(l) || self.scope.contains(l))
                })
                .map(|(l, _)| *l)
                .collect();
            for l in told {
                self.tell(l, here);
            }
            self.writes.insert(w);
        }
    }

    fn tell(&mut self, l: LocalId, here: Option<TExprId>) {
        if let Some(at) = here {
            self.told.entry(at).or_default().insert(l);
        }
    }

    fn waits(&self, b: &Block) -> bool {
        let mut found = false;
        self.p.walk_block(b, &mut |at| {
            found |=
                matches!(at, At::Expr(e) if matches!(self.p.expr(e).kind, TExprKind::Await(_)));
            !found
        });
        found
    }

    /// What was made here and is given to something else: a `var` may hold
    /// it from now on. `through` when only a field of it, or a place in it,
    /// is read or set.
    fn gives(&mut self, e: TExprId, through: bool) {
        if self.fresh.is_empty() {
            return;
        }
        let x = self.p.expr(e);
        let target = changed(self.p, e).map(|(_, t)| t);
        match &x.kind {
            TExprKind::Local(l) => {
                if !through {
                    self.fresh.remove(l);
                }
            }
            TExprKind::Field(o, _)
            | TExprKind::ListLen(o)
            | TExprKind::ListIndex(o, _)
            | TExprKind::Index(o, _) => {
                let plain = through || type_keys(self.p, x.ty).is_empty();
                self.gives(*o, plain);
                for c in self.p.children(e) {
                    if c != *o {
                        self.gives(c, false);
                    }
                }
            }
            // A function value may run at any time.
            TExprKind::Closure { body, .. } => {
                self.p.each_expr_in_block(body, &mut |x| {
                    if let TExprKind::Local(l) = self.p.expr(x).kind {
                        self.fresh.remove(&l);
                    }
                });
            }
            _ => {
                for c in self.p.children(e) {
                    self.gives(c, Some(c) == target);
                }
                for b in self.p.inner_blocks(e) {
                    self.gives_block(b);
                }
            }
        }
    }

    fn gives_stmt(&mut self, s: &TStmt) {
        let through = match s {
            TStmt::Assign {
                place: Place::Field(o, _) | Place::Index(o, _) | Place::ListIndex(o, _),
                ..
            } => Some(*o),
            _ => None,
        };
        for e in crate::effects::stmt_roots(s) {
            self.gives(e, Some(e) == through);
        }
    }

    fn gives_block(&mut self, b: &Block) {
        if self.fresh.is_empty() {
            return;
        }
        for b in crate::effects::blocks_within(self.p, b) {
            for s in &b.stmts {
                self.gives_stmt(s);
            }
            if let Some(t) = b.tail {
                self.gives(t, false);
            }
        }
    }
}

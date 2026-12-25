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
//!
//! What a `let` at the top level holds is often a game's own state, such as
//! the fighters of a round, that the code of each frame changes many times
//! over. Telling at each of those changes would work the same line out
//! hundreds of times a frame, so nothing is told: what reads it is worked out
//! once a frame, as what reads the clock is.

use std::collections::BTreeSet;
use std::sync::Arc;

use super::made::Made;
use super::{
    Facts, Sent, Through, Touch, changed, closure_body, fresh, jump_out, making, merge, parts,
    reads_block, reads_expr, through_calls, waits,
};
use crate::both;
use crate::effects::{runs_on, with_reached};
use crate::fast::{HashMap, HashSet};
use crate::luau::limits::FRAME_EVENTS;
use crate::typed::{At, Remote, Side};
use crate::typed::{Block, Builtin, FnId, ListFn, LocalId, Place, Program};
use crate::typed::{Name, ShowKey, StructId, TExprId, TExprKind, TStmt};
use crate::types::Ty;

/// What code changes and a screen reads: a field of any struct of a kind, or
/// what is in a list, map or set, known by where it was made.
#[derive(Clone, PartialEq, Eq, PartialOrd, Ord)]
pub enum What {
    Field(StructId, Name),
    In(TExprId),
}

pub type Whats = BTreeSet<What>;

/// The names that hold structs, lists or maps, with what each holds by
/// type: each `var`, and the `let`s a screen follows into. A synced one is
/// followed by type already.
pub fn holders(p: &Program, facts: &Facts, mk: &Sent) -> HashMap<LocalId, BTreeSet<ShowKey>> {
    let locals = p.locals.iter().enumerate();
    locals
        .filter(|(i, _)| mk.follows(p, *i as LocalId))
        .filter(|(i, _)| !p.synced.iter().any(|&(s, _)| s as usize == *i))
        .map(|(i, l)| (i as LocalId, (*facts.keys(l.ty)).clone()))
        .filter(|(_, keys)| !keys.is_empty())
        .collect()
}

/// What a statement or loop is known by.
pub fn id_of(s: &TStmt) -> Option<TExprId> {
    crate::effects::stmt_roots(s).first().copied()
}

/// The followed `var`s that code changes through another name.
pub struct Held {
    made: Arc<Made>,
    top: HashSet<LocalId>,
    /// Each, with what the things that follow it read of what it holds.
    pub read: HashMap<LocalId, Whats>,
    /// What each function changes, through what it calls, besides what it
    /// made itself and gave to nobody yet.
    writes: Vec<Arc<Whats>>,
    /// What is read once a frame of each name: what the code of each frame
    /// changes in a `let` at the top level, and what code that doesn't see
    /// it may change in a function's own.
    often: HashMap<LocalId, Whats>,
    /// The names of a function told where their own code changes them too.
    seen: HashSet<LocalId>,
    /// What each thing that follows reads of each name.
    by: Readers,
    /// The functions whose changes nothing follows.
    makers: HashSet<FnId>,
}

/// What follows: the property of an Instance made there, a block, or a value
/// given to a function.
pub type Reader = (TExprId, Option<usize>);
/// What each of those reads, by the name it reads it through.
type Readers = HashMap<Reader, Vec<(LocalId, Whats)>>;

impl Held {
    /// Of `holds`, those `found` follows and code changes another way.
    pub fn new(
        p: &Program,
        facts: &Facts,
        holds: &HashMap<LocalId, BTreeSet<ShowKey>>,
        top: &HashSet<LocalId>,
        found: &Through,
        asks: &HashSet<TExprId>,
        made: Arc<Made>,
    ) -> Held {
        let all = every(p, holds);
        let main = p.fns.len() as FnId;
        let read = || {
            let (read, by) = read(p, &all, holds, found, asks, &made);
            let makers = fresh::makers(p, facts, &all, top, &|l| read.contains_key(&l));
            (read, by, makers)
        };
        let walked = || {
            let nobody = HashMap::default();
            let mut own: HashMap<LocalId, Whats> = HashMap::default();
            // Each name declared in a function, with whether it is given to
            // other code, and the function.
            let mut shared: HashMap<LocalId, (bool, FnId)> = HashMap::default();
            let mut walk = |b: &Block, g: FnId| {
                let mut w = Walk::new(facts, &made, top, &nobody, &[]);
                w.block(b, None);
                for (l, whats) in w.own {
                    own.entry(l).or_default().extend(whats);
                }
                shared.extend(w.lets.iter().map(|&l| (l, (!w.alone.contains(&l), g))));
                (w.writes, w.calls)
            };
            let fns = (0..).zip(&p.fns);
            let (writes, calls): (Vec<Whats>, Vec<HashSet<FnId>>) =
                fns.map(|(g, f)| walk(&f.body, g)).unzip();
            let of_main = walk(&p.body, main).0;
            let now = Now::new(facts, &made, top);
            (own, shared, writes, calls, of_main, now)
        };
        let ((mut read, by, makers), (own, shared, writes, calls, of_main, now)) =
            both(read, walked);
        // What each changes itself.
        let direct = (0..).zip(writes.iter().cloned());
        let mut direct: Vec<(FnId, Whats)> = direct.filter(|(g, _)| !makers.contains(g)).collect();
        direct.push((main, of_main));
        let written: Whats = direct.iter().flat_map(|(_, w)| w).cloned().collect();
        for (l, whats) in now.changes_itself(&by) {
            if let Some(read) = read.get_mut(&l) {
                read.retain(|w| !whats.contains(w));
            }
        }
        read.retain(|l, r| {
            let own = own.get(l);
            r.retain(|w| written.contains(w) || own.is_some_and(|o| o.contains(w)));
            !r.is_empty()
        });
        let writes = with_called(writes, &calls);
        let lets = read.iter().filter(|(l, _)| !p.locals[**l as usize].mutable);
        let lets: HashMap<LocalId, Whats> = lets
            .filter(|(l, _)| top.contains(l))
            .map(|(l, r)| (*l, r.clone()))
            .collect();
        // A machine's own code alone changes what a `client let` holds.
        let mut often: HashMap<LocalId, Whats> = HashMap::default();
        let there = |side: Side, other: Side| {
            let there = lets
                .iter()
                .filter(|(l, _)| p.locals[**l as usize].side != other);
            let there: HashMap<LocalId, Whats> = there.map(|(l, r)| (*l, r.clone())).collect();
            if there.is_empty() {
                return HashMap::default();
            }
            each_frame(p, facts, &made, top, &there, &runs_on(p, side))
        };
        let (server, client) = both(
            || there(Side::Server, Side::Client),
            || there(Side::Client, Side::Server),
        );
        for (l, whats) in server.into_iter().chain(client) {
            often.entry(l).or_default().extend(whats);
        }
        for (&l, r) in read.iter().filter(|(l, _)| !top.contains(l)) {
            match shared.get(&l) {
                // It is given to nobody, so only the code around it changes
                // what it holds.
                Some((false, _)) => {}
                Some((true, by)) => {
                    let others = direct.iter().filter(|(g, _)| g != by);
                    let others = others.flat_map(|(_, w)| w);
                    let others: Whats = others.filter(|w| r.contains(w)).cloned().collect();
                    if !others.is_empty() {
                        often.insert(l, others);
                    }
                }
                None => {
                    often.insert(l, r.clone());
                }
            }
        }
        Held {
            made,
            top: top.clone(),
            read,
            writes,
            often,
            seen: shared.into_keys().filter(|l| !top.contains(l)).collect(),
            by,
            makers,
        }
    }

    /// Makes what this follows of each `let` what it reads there: nothing,
    /// when no code changes that, or what is read once a frame.
    pub fn keys(&self, p: &Program, at: Reader, keys: &mut BTreeSet<ShowKey>) {
        for (l, whats) in self.by.get(&at).into_iter().flatten() {
            let changed = self.read.get(l).into_iter();
            let changed: Vec<&What> = changed.flat_map(|r| whats.intersection(r)).collect();
            if !p.locals[*l as usize].mutable && changed.iter().all(|w| self.only_often(*l, w)) {
                keys.remove(&ShowKey::Local(*l));
            }
            let often = self.often.get(l);
            if often.is_some_and(|o| changed.iter().any(|w| o.contains(w))) {
                keys.insert(ShowKey::Often(*l));
            }
        }
    }

    fn only_often(&self, l: LocalId, w: &What) -> bool {
        !self.seen.contains(&l) && self.often.get(&l).is_some_and(|o| o.contains(w))
    }

    /// The fields code changes that something here follows.
    pub fn fields(&self) -> HashSet<(StructId, Name)> {
        let whats = self.read.values().flatten();
        whats
            .filter_map(|w| match w {
                What::Field(s, f) => Some((*s, *f)),
                What::In(_) => None,
            })
            .collect()
    }

    /// After which statement, loop or last line each `var` is told, by
    /// [`id_of`] and by the last line itself.
    pub fn told(&self, p: &Program, facts: &Facts) -> HashMap<TExprId, BTreeSet<LocalId>> {
        let mut out = HashMap::default();
        let mut read = self.read.clone();
        read.retain(|l, whats| {
            whats.retain(|w| !self.only_often(*l, w));
            !whats.is_empty()
        });
        if read.is_empty() {
            return out;
        }
        let fns = p.fns.iter().enumerate();
        let fns = fns.filter(|(g, _)| !self.makers.contains(&(*g as FnId)));
        for b in fns.map(|(_, f)| &f.body).chain([&p.body]) {
            let mut w = Walk::new(facts, &self.made, &self.top, &read, &self.writes);
            w.block(b, None);
            out.extend(w.told);
        }
        out
    }
}

/// Adds to what each function changes what those it calls do.
fn with_called(writes: Vec<Whats>, calls: &[HashSet<FnId>]) -> Vec<Arc<Whats>> {
    let calls = calls.iter();
    let calls: Vec<Vec<usize>> = calls
        .map(|c| c.iter().map(|&g| g as usize).collect())
        .collect();
    with_reached(writes, &calls, |a, b| a.extend(b.iter().cloned()))
}

/// What code changes now: what the functions change as they are called, and
/// not what they leave to run later.
struct Now<'a, 'p> {
    facts: &'a Facts<'p>,
    made: &'a Made,
    top: &'a HashSet<LocalId>,
    later: HashSet<TExprId>,
    /// What each function changes, through what it calls.
    writes: Vec<Arc<Whats>>,
}

impl<'a, 'p> Now<'a, 'p> {
    fn new(facts: &'a Facts<'p>, made: &'a Made, top: &'a HashSet<LocalId>) -> Now<'a, 'p> {
        let mut now = Now {
            facts,
            made,
            top,
            later: making::later(facts.p),
            writes: Vec::new(),
        };
        let fns = facts.p.fns.iter();
        let (writes, calls): (Vec<Whats>, Vec<HashSet<FnId>>) =
            fns.map(|f| now.walk(|w| w.block(&f.body, None))).unzip();
        now.writes = with_called(writes, &calls);
        now
    }

    fn walk(&self, f: impl FnOnce(&mut Walk)) -> (Whats, HashSet<FnId>) {
        let nobody = HashMap::default();
        let mut w = Walk::new(self.facts, self.made, self.top, &nobody, &[]);
        w.later = Some(&self.later);
        f(&mut w);
        (w.writes, w.calls)
    }

    /// What each thing that follows a `let` changes itself as it is worked
    /// out: a function that keeps in a map what it worked out before. Nothing
    /// follows that, or it would run in circles.
    fn changes_itself(&self, by: &Readers) -> HashMap<LocalId, Whats> {
        let p = self.facts.p;
        let mut out: HashMap<LocalId, Whats> = HashMap::default();
        let reads = by
            .iter()
            .flat_map(|(at, list)| list.iter().map(move |l| (*at, l)))
            .filter(|(_, (l, _))| !p.locals[*l as usize].mutable);
        for ((e, j), (l, whats)) in reads {
            let value = match (&p.expr(e).kind, j) {
                (TExprKind::NewInstance(_, props), Some(j)) => props[j].1,
                (TExprKind::Remake { body, .. }, _) => *body,
                _ => e,
            };
            let (mut changes, calls) = self.walk(|w| match &p.expr(value).kind {
                TExprKind::Closure { body, .. } => w.block(body, None),
                _ => w.expr(value, None, None, false),
            });
            for g in calls {
                changes.extend(self.writes[g as usize].iter().cloned());
            }
            let itself = whats.intersection(&changes).cloned();
            out.entry(*l).or_default().extend(itself);
        }
        out
    }
}

/// What the code of each frame changes in these: in a handler of a frame's
/// event, and in what that calls. A function value it calls may be any that
/// takes as many values. `runs` is what may run where these are.
fn each_frame(
    p: &Program,
    facts: &Facts,
    made: &Made,
    top: &HashSet<LocalId>,
    lets: &HashMap<LocalId, Whats>,
    runs: &HashSet<TExprId>,
) -> HashMap<LocalId, Whats> {
    let frame = |signal: TExprId| match &p.expr(signal).kind {
        TExprKind::Field(o, event) => {
            matches!(&p.expr(*o).kind, TExprKind::Service(s) if s == "RunService")
                && FRAME_EVENTS.contains(&event.as_str())
        }
        _ => false,
    };
    let blocks = facts.blocks();
    let mut called: HashSet<TExprId> = HashSet::default();
    for &e in runs {
        if let TExprKind::Call(f, _) = &p.expr(e).kind {
            called.insert(*f);
        }
    }
    // Each function value kept in a `let` that is only called there.
    let mut named: HashMap<LocalId, TExprId> = HashMap::default();
    for b in blocks {
        named.extend(b.stmts.iter().filter_map(|s| match s {
            TStmt::Let { local, value, .. } if !p.locals[*local as usize].mutable => {
                Some((*local, *value))
            }
            _ => None,
        }));
    }
    named.retain(|_, e| matches!(p.expr(*e).kind, TExprKind::Closure { .. }));
    for e in runs {
        if let TExprKind::Local(l) = p.expr(*e).kind
            && !called.contains(e)
        {
            named.remove(&l);
        }
    }
    let kept: HashSet<TExprId> = named.values().copied().collect();
    let mut values: Vec<(usize, &Block)> = Vec::new();
    for e in runs {
        if let TExprKind::Closure { params, body } = &p.expr(*e).kind
            && !kept.contains(e)
        {
            values.push((params.len(), body));
        }
    }
    let mut todo: Vec<&Block> = Vec::new();
    for b in blocks {
        todo.extend(b.stmts.iter().filter_map(|s| match s {
            TStmt::On { signal, body, .. } if frame(*signal) && runs.contains(signal) => Some(body),
            _ => None,
        }));
    }
    for e in runs {
        if let TExprKind::Fn(g) = p.expr(*e).kind
            && !called.contains(e)
        {
            let f = &p.fns[g as usize];
            values.push((f.params.len(), &f.body));
        }
    }
    let mut out: HashMap<LocalId, Whats> = HashMap::default();
    let mut fns: HashSet<FnId> = HashSet::default();
    let mut fns_kept: HashSet<TExprId> = HashSet::default();
    let mut takes: HashSet<usize> = HashSet::default();
    while let Some(b) = todo.pop() {
        let mut w = Walk::new(facts, made, top, lets, &[]);
        w.block(b, None);
        for (l, whats) in w.others {
            out.entry(l).or_default().extend(whats);
        }
        for g in w.calls {
            if fns.insert(g) {
                todo.push(&p.fns[g as usize].body);
            }
        }
        p.each_expr_in_block(b, &mut |e| {
            let TExprKind::Call(f, args) = &p.expr(e).kind else {
                return;
            };
            let own = match p.expr(*f).kind {
                TExprKind::Fn(_) => return,
                TExprKind::Local(l) => named.get(&l),
                _ => None,
            };
            if let Some(own) = own {
                if let Some(b) = closure_body(p, *own).filter(|_| fns_kept.insert(*own)) {
                    todo.push(b);
                }
            } else if takes.insert(args.len()) {
                let these = values.iter().filter(|(n, _)| *n == args.len());
                todo.extend(these.map(|(_, b)| *b));
            }
        });
    }
    out
}

/// All that these names hold, by type.
fn every(p: &Program, holds: &HashMap<LocalId, BTreeSet<ShowKey>>) -> Sent {
    let keys = holds.values().flatten().cloned().collect();
    Sent::by_type(p, keys, HashSet::default())
}

/// What the things that follow each `var` read of what it holds, and what
/// each of those things reads.
fn read(
    p: &Program,
    all: &Sent,
    holds: &HashMap<LocalId, BTreeSet<ShowKey>>,
    found: &Through,
    asks: &HashSet<TExprId>,
    made: &Made,
) -> (HashMap<LocalId, Whats>, Readers) {
    let blocks = p.fns.iter().map(|f| &f.body);
    let by_fn = through_calls(blocks.map(|b| reads_block(p, all, b)).collect());
    // What one value or block reads, and the `let`s it reads by name.
    let reads = |e: TExprId| -> BTreeSet<ShowKey> {
        let mut out = Touch::default();
        let mut todo = vec![e];
        let mut seen: HashSet<LocalId> = HashSet::default();
        while let Some(e) = todo.pop() {
            let mut t = Touch::default();
            reads_expr(p, all, e, &mut t);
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
    let mut out: HashMap<LocalId, Whats> = HashMap::default();
    let mut by: Readers = HashMap::default();
    let mut note = |at: Reader, keys: &BTreeSet<ShowKey>, read: &dyn Fn() -> BTreeSet<ShowKey>| {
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
            let mut whats = Whats::new();
            for k in read.intersection(&holds[&l]) {
                if let ShowKey::Field(s, f) = k {
                    whats.insert(What::Field(*s, *f));
                    whats.extend(made.field(*s, f).map(What::In));
                } else {
                    whats.extend(made.local(l).map(What::In));
                }
            }
            out.entry(l).or_default().extend(whats.iter().cloned());
            by.entry(at).or_default().push((l, whats));
        }
    };
    for (e, j, keys) in &found.props {
        if let TExprKind::NewInstance(_, props) = &p.expr(*e).kind {
            note((*e, Some(*j)), keys, &|| reads(props[*j].1));
        }
    }
    for (e, keys) in &found.remakes {
        if let TExprKind::Remake { body, .. } = p.expr(*e).kind {
            // The parts of an `if` follow what they read themselves, unless a
            // name its head gives is compared by what it holds.
            let heads = parts::heads(p, *e, asks).unwrap_or_else(|| vec![body]);
            note((*e, None), keys, &|| {
                heads.iter().flat_map(|&h| reads(h)).collect()
            });
        }
    }
    // A value given to a function is read where the function reads its
    // parameter.
    for (a, keys) in &found.given {
        note((*a, None), keys, &|| {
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
    (out, by)
}

/// Whether a value is a struct, list, map or set made as it is worked out.
pub fn makes(p: &Program, e: TExprId) -> bool {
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
            .all(|b| b.tail.is_some_and(|t| makes(p, t))),
        _ => false,
    }
}

/// Goes through a block in order, with the names seen there.
struct Walk<'a, 'p> {
    p: &'a Program,
    facts: &'a Facts<'p>,
    made: &'a Made,
    top: &'a HashSet<LocalId>,
    /// The `var`s followed, with what is read of each.
    read: &'a HashMap<LocalId, Whats>,
    by_fn: &'a [Arc<Whats>],
    /// Those of a function or block, once declared.
    scope: Vec<LocalId>,
    /// What was made here and given to nobody yet: no `var` holds it.
    fresh: HashSet<LocalId>,
    /// Those of them given to nobody at all, and every name declared here.
    alone: HashSet<LocalId>,
    lets: HashSet<LocalId>,
    writes: Whats,
    /// What it changes of each `let` whose value nothing else holds yet.
    own: HashMap<LocalId, Whats>,
    /// What it changes of each followed name, but for a `var` by its name.
    others: HashMap<LocalId, Whats>,
    calls: HashSet<FnId>,
    told: HashMap<TExprId, BTreeSet<LocalId>>,
    /// Given to leave out what runs later (`making`), with the function values
    /// that do.
    later: Option<&'a HashSet<TExprId>>,
}

impl<'a, 'p> Walk<'a, 'p> {
    fn new(
        facts: &'a Facts<'p>,
        made: &'a Made,
        top: &'a HashSet<LocalId>,
        read: &'a HashMap<LocalId, Whats>,
        by_fn: &'a [Arc<Whats>],
    ) -> Self {
        Walk {
            p: facts.p,
            facts,
            made,
            top,
            read,
            by_fn,
            scope: Vec::new(),
            fresh: HashSet::default(),
            alone: HashSet::default(),
            lets: HashSet::default(),
            writes: Whats::new(),
            own: HashMap::default(),
            others: HashMap::default(),
            calls: HashSet::default(),
            told: HashMap::default(),
            later: None,
        }
    }

    fn runs(&self, at: At) -> bool {
        self.later.is_none_or(|later| making::runs(at, later))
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
                        let whats = vec![What::Field(*s, *f)];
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
                _ if !self.runs(At::Stmt(s)) => {}
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. } => {
                    // Its next turn may change what this one gave away.
                    self.gives_block(body);
                    let once = !waits(self.p, body) && jump_out(self.p, body, 1).is_none();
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
                self.lets.insert(*local);
                if makes(self.p, *value) {
                    self.fresh.insert(*local);
                    self.alone.insert(*local);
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
    /// own, whose change of a `var` by name `Mark` tells itself; of a `let`
    /// it is told here, as any other.
    fn expr(&mut self, e: TExprId, here: Option<TExprId>, after: Option<TExprId>, said: bool) {
        for target in changed(self.p, e) {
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
                if self.runs(At::Expr(e)) {
                    self.gives_block(body);
                    self.block(body, None);
                }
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
        let by_name = match self.p.expr(root).kind {
            TExprKind::Local(l) if self.fresh.contains(&l) => {
                if !self.p.locals[l as usize].mutable {
                    if let Some(read) = self.read.get(&l)
                        && whats.iter().any(|w| read.contains(w))
                    {
                        self.tell(l, here);
                    }
                    self.own.entry(l).or_default().extend(whats);
                }
                return;
            }
            TExprKind::Local(l) => (said && self.p.locals[l as usize].mutable).then_some(l),
            _ => None,
        };
        for w in whats {
            let told: Vec<LocalId> = self
                .read
                .iter()
                .filter(|(l, read)| {
                    Some(**l) != by_name
                        && read.contains(&w)
                        && (self.top.contains(l) || self.scope.contains(l))
                })
                .map(|(l, _)| *l)
                .collect();
            for l in told {
                self.others.entry(l).or_default().insert(w.clone());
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

    /// What was made here and is given to something else: a `var` may hold
    /// it from now on. `through` when only a field of it, or a place in it,
    /// is read or set.
    fn gives(&mut self, e: TExprId, through: bool) {
        if self.fresh.is_empty() {
            return;
        }
        let x = self.p.expr(e);
        let targets = changed(self.p, e);
        match &x.kind {
            TExprKind::Local(l) => {
                if !through {
                    self.give(*l);
                }
            }
            TExprKind::Field(o, _)
            | TExprKind::ListLen(o)
            | TExprKind::ListIndex(o, _)
            | TExprKind::Index(o, _) => {
                let plain = through || self.facts.keys(x.ty).is_empty();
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
                        self.give(l);
                    }
                });
            }
            _ => {
                for c in self.p.children(e) {
                    self.gives(c, targets.contains(&c));
                }
                for b in self.p.inner_blocks(e) {
                    self.gives_block(b);
                }
            }
        }
    }

    fn give(&mut self, l: LocalId) {
        self.fresh.remove(&l);
        self.alone.remove(&l);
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

//! Entity structs: which field reads can use the slot in hand.
//!
//! An `entity struct`'s things live in one table of columns, one per field,
//! and a thing keeps its slot while it lives. A handle is a whole number
//! that names the slot and which of the slot's things it is. Inside
//! `for mote in Mote`, the loop knows the slot, and a function finds its
//! entity parameters' slots once, as a loop over a list of handles does for
//! its name and a `let` for the handle it names, so at `-O1` a field read
//! is `Mote_at[slot]` rather than `Mote.at[rivet_slot(Mote, mote)]`, but
//! only while nothing since can have removed a thing, or waited: a slot
//! freed may hold another thing, and a removed one must still stop with an
//! error, as it does at `-O0` (hard limit 1).
//!
//! The walk follows the order code runs in. Its state is whether a removal
//! may have happened since the iteration or call began, or `None` where
//! code can't be reached, after `continue`, `break` or `return`.

use crate::fast::HashSet;

use crate::effects::Analysis;
use crate::typed::*;
use crate::types::Ty;

/// The nodes naming `var` that may use the slot: the object of a `Field` or
/// of a field assignment, and a value given to a function, which then gets
/// the slot beside it. A loop's slot holds a thing; a function's may be
/// `nil`, for one removed before the call, so the first read on each way
/// through checks it, and those reads are the second set.
pub fn fresh_reads(
    p: &Program,
    a: &Analysis,
    var: LocalId,
    sid: StructId,
    body: &Block,
    checked: bool,
) -> (HashSet<TExprId>, HashSet<TExprId>) {
    fresh_reads_after(p, a, var, sid, &body.stmts, body.tail, checked)
}

/// The same for a name a block gives part way through, `let target =
/// m.unit(id) ?? return`: what follows it in the block. Its slot may be
/// `nil`, as a function's may.
pub fn fresh_reads_after(
    p: &Program,
    a: &Analysis,
    var: LocalId,
    sid: StructId,
    stmts: &[TStmt],
    tail: Option<TExprId>,
    checked: bool,
) -> (HashSet<TExprId>, HashSet<TExprId>) {
    let mut w = Walk {
        p,
        a,
        var,
        sid,
        fresh: HashSet::default(),
        first: HashSet::default(),
        record: true,
    };
    w.stmts(
        stmts,
        tail,
        Some(S {
            removed: false,
            checked,
        }),
    );
    (w.fresh, w.first)
}

/// Whether one of `reads` sits in a loop among these statements, so it may
/// run many times though it is written once.
pub fn read_in_loop(
    p: &Program,
    stmts: &[TStmt],
    tail: Option<TExprId>,
    reads: &HashSet<TExprId>,
) -> bool {
    fn expr(p: &Program, e: TExprId, reads: &HashSet<TExprId>) -> bool {
        if matches!(p.expr(e).kind, TExprKind::Closure { .. }) {
            return false;
        }
        if let Some(body) = p.in_place_fn(e) {
            let mut found = false;
            p.each_expr_in_block(body, &mut |e| found |= reads.contains(&e));
            if found {
                return true;
            }
        }
        p.children(e).into_iter().any(|c| expr(p, c, reads))
            || p.inner_blocks(e)
                .into_iter()
                .any(|b| read_in_loop(p, &b.stmts, b.tail, reads))
    }
    stmts.iter().any(|st| match st {
        TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
            let mut found = false;
            p.each_expr_in_block(body, &mut |e| found |= reads.contains(&e));
            found
        }
        TStmt::Let { .. } | TStmt::Expr { .. } | TStmt::Assign { .. } => {
            crate::effects::stmt_roots(st)
                .into_iter()
                .any(|e| expr(p, e, reads))
        }
        _ => false,
    }) || tail.is_some_and(|t| expr(p, t, reads))
}

struct Walk<'a> {
    p: &'a Program,
    a: &'a Analysis,
    var: LocalId,
    sid: StructId,
    fresh: HashSet<TExprId>,
    first: HashSet<TExprId>,
    /// Off inside code that runs later or again: a function value, a
    /// handler, a nested loop that may remove.
    record: bool,
}

/// Whether a removal may have happened, and whether the slot is known to
/// hold the thing, since the iteration or call began.
#[derive(Clone, Copy, PartialEq)]
struct S {
    removed: bool,
    checked: bool,
}

type State = Option<S>;

fn join(a: State, b: State) -> State {
    match (a, b) {
        (None, x) | (x, None) => x,
        (Some(x), Some(y)) => Some(S {
            removed: x.removed || y.removed,
            checked: x.checked && y.checked,
        }),
    }
}

fn gone(st: State) -> State {
    st.map(|s| S { removed: true, ..s })
}

fn fresh(st: State) -> bool {
    st.is_some_and(|s| !s.removed)
}

impl Walk<'_> {
    /// A read at the slot: the first on its way through checks it.
    fn check(&mut self, o: TExprId, st: State) -> State {
        let mut s = st?;
        if !s.checked {
            self.first.insert(o);
            s.checked = true;
        }
        Some(s)
    }

    fn is_var(&self, o: TExprId) -> bool {
        self.p.expr(o).kind == TExprKind::Local(self.var)
    }

    /// Code that runs later, or more than once: its reads never use the row.
    fn later(&mut self, b: &Block) {
        let was = std::mem::replace(&mut self.record, false);
        self.block(
            b,
            Some(S {
                removed: true,
                checked: false,
            }),
        );
        self.record = was;
    }

    fn block(&mut self, b: &Block, st: State) -> State {
        self.stmts(&b.stmts, b.tail, st)
    }

    fn stmts(&mut self, stmts: &[TStmt], tail: Option<TExprId>, mut st: State) -> State {
        for s in stmts {
            st?;
            st = self.stmt(s, st);
        }
        if let Some(t) = tail {
            st?;
            st = self.expr(t, st);
        }
        st
    }

    fn stmt(&mut self, s: &TStmt, st: State) -> State {
        match s {
            TStmt::Let { value, .. } => self.expr(*value, st),
            TStmt::Expr { expr, .. } => self.expr(*expr, st),
            TStmt::Assign { place, value, .. } => {
                let mut st = st;
                let obj = match place {
                    Place::Local(_) => None,
                    Place::Field(o, _) => {
                        st = self.expr(*o, st);
                        Some(*o)
                    }
                    Place::Index(o, k) | Place::ListIndex(o, k) => {
                        st = self.expr(*o, st);
                        st = self.expr(*k, st);
                        None
                    }
                };
                let before = st;
                st = self.expr(*value, st);
                if let Some(o) = obj
                    && self.is_var(o)
                {
                    // The write comes after the value: `x.f += v` reads the
                    // field first, so both go through the handle if `v` may
                    // remove.
                    if self.record && fresh(before) && fresh(st) {
                        self.fresh.insert(o);
                        st = self.check(o, st);
                    } else {
                        self.fresh.remove(&o);
                        self.first.remove(&o);
                    }
                }
                st
            }
            TStmt::While { cond, body, .. } => {
                let loops = self.a.expr(self.p, *cond).removes(self.sid)
                    || self.a.block(self.p, body).removes(self.sid);
                let st = if loops { gone(st) } else { st };
                let st = self.expr(*cond, st);
                let after = self.nested(body, st, loops);
                join(st, after)
            }
            TStmt::Range { from, to, body, .. } => {
                let st = self.expr(*from, st);
                let st = self.expr(*to, st);
                let loops = self.a.block(self.p, body).removes(self.sid);
                let after = self.nested(body, st, loops);
                join(st, after)
            }
            TStmt::Each { list, body, .. } => {
                let st = self.expr(*list, st);
                let loops = self.a.block(self.p, body).removes(self.sid);
                let after = self.nested(body, st, loops);
                join(st, after)
            }
            // They run later, or now until their first wait, and later after
            // it (`effects::direct_stmt`).
            TStmt::On { body, .. } | TStmt::After { body, .. } | TStmt::Spawn { body, .. } => {
                let mut st = st;
                for e in crate::effects::stmt_roots(s) {
                    st = self.expr(e, st);
                }
                self.later(body);
                if self.a.stmt(self.p, s).removes(self.sid) {
                    gone(st)
                } else {
                    st
                }
            }
            // Runs where its block ends, or at a jump out of it: as though
            // now, so nothing after it uses the slot if it may remove.
            TStmt::Defer { body, .. } => {
                self.later(body);
                if self.a.block(self.p, body).removes(self.sid) {
                    gone(st)
                } else {
                    st
                }
            }
            TStmt::Fn { .. } | TStmt::Client { .. } => st,
        }
    }

    /// A loop inside the iteration: if it may remove, every read in it goes
    /// through the handle, since a later pass follows an earlier removal.
    fn nested(&mut self, body: &Block, st: State, removes: bool) -> State {
        let start = if removes { gone(st) } else { st };
        let after = self.block(body, start);
        // `break` and `continue` leave the inner loop, not the iteration:
        // whatever they saw goes on after it.
        if removes { start } else { after.or(start) }
    }

    fn expr(&mut self, e: TExprId, st: State) -> State {
        st?;
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::Field(o, _) => {
                let st = self.expr(*o, st);
                if self.is_var(*o) && self.record && fresh(st) {
                    self.fresh.insert(*o);
                    return self.check(*o, st);
                }
                st
            }
            // A list's function written in place runs now, once for each
            // item, as a loop's lines do.
            TExprKind::Retain(list, _)
            | TExprKind::Sort(list, _)
            | TExprKind::ListFn(_, list, _)
                if let Some(body) = p.in_place_fn(e) =>
            {
                let st = self.expr(*list, st);
                let removes = self.a.block(p, body).removes(self.sid);
                let after = self.nested(body, st, removes);
                join(st, after)
            }
            TExprKind::Closure { body, .. } => {
                self.later(body);
                // It may run now too, as a following property's value does.
                if self.a.block(p, body).removes(self.sid) {
                    gone(st)
                } else {
                    st
                }
            }
            TExprKind::If {
                cond, then, els, ..
            } => {
                let st = self.expr(*cond, st);
                let t = self.block(then, st);
                let e = match els {
                    Some(b) => self.block(b, st),
                    None => st,
                };
                join(t, e)
            }
            TExprKind::Match { scrutinee, arms } => {
                let st = self.expr(*scrutinee, st);
                let mut out = None;
                let mut at = st;
                for arm in arms {
                    let mut s = at;
                    if let Some(g) = arm.guard {
                        s = self.expr(g, s);
                        // A guard that fails goes on to the next arm.
                        at = join(at, s);
                    }
                    out = join(out, self.block(&arm.body, s));
                }
                out
            }
            TExprKind::Binary(BinOp::And | BinOp::Or, a, b)
            | TExprKind::Coalesce(a, b)
            | TExprKind::OrElse(a, b) => {
                let st = self.expr(*a, st);
                join(st, self.expr(*b, st))
            }
            TExprKind::Return(v) => {
                if let Some(v) = v {
                    self.expr(*v, st);
                }
                None
            }
            TExprKind::Break(_) | TExprKind::Continue => None,
            // Other code runs while it waits, and may remove one and add
            // another in its slot.
            TExprKind::Await(x) => gone(self.expr(*x, st)),
            _ => {
                let mut st = st;
                for c in p.children(e) {
                    st = self.expr(c, st);
                }
                // A function called with the thing gets its slot too, if
                // nothing removed one while the values were worked out.
                if let TExprKind::Call(f, args) = &p.expr(e).kind
                    && matches!(p.expr(*f).kind, TExprKind::Fn(_))
                    && self.record
                    && fresh(st)
                {
                    for &x in args {
                        if self.is_var(x) {
                            self.fresh.insert(x);
                        }
                    }
                }
                if self.a.node(p, e).removes(self.sid) {
                    st = gone(st);
                }
                st
            }
        }
    }
}

/// The entity structs kept in groups by their key fields (`StructDef::keys`)
/// rather than in slots, written by `luau/entities.rs`: those whose handles
/// never leave a loop over them, so no code can tell a thing's place. A
/// handle is used only as a loop's own thing, there and then (`one.field`,
/// `Mob.remove(one)`), never kept, passed, compared or asked `has`, and
/// `Mob.add(...)` is a line of its own. A remove ends its turn (it is the
/// last thing done to the thing, in tail position, with no call after it),
/// and nothing a loop runs goes over the same struct again. Chosen from the
/// program alone, so every optimization level keeps things the same way
/// (hard limit 1).
pub fn grouped(p: &Program) -> HashSet<StructId> {
    let mut ok: HashSet<StructId> = (0..p.structs.len() as StructId)
        .filter(|&s| p.structs[s as usize].entity.is_some())
        .collect();
    if ok.is_empty() {
        return ok;
    }
    let a = Analysis::new(p);
    let mut allowed: HashSet<TExprId> = HashSet::default();
    for b in crate::effects::all_blocks(p) {
        for st in &b.stmts {
            if let TStmt::Expr { expr, .. } = st
                && matches!(p.expr(*expr).kind, TExprKind::EntityAdd(..))
            {
                allowed.insert(*expr);
            }
            let TStmt::Each {
                var, list, body, ..
            } = st
            else {
                continue;
            };
            let TExprKind::Entities(s) = p.expr(*list).kind else {
                continue;
            };
            let eff = a.block(p, body);
            if eff.all || eff.looped.contains(&s) {
                ok.remove(&s);
            }
            // What a `defer` runs at a turn's end is kept out of groups.
            let defers = crate::effects::blocks_within(p, body)
                .iter()
                .any(|b| b.stmts.iter().any(|s| matches!(s, TStmt::Defer { .. })));
            if defers {
                ok.remove(&s);
            }
            let Some(v) = *var else {
                continue;
            };
            uses_in_turn(p, v, body, &mut allowed);
            if !removes_end_turns(p, s, v, body) {
                ok.remove(&s);
            }
        }
    }
    for (i, x) in p.exprs.iter().enumerate() {
        let e = i as TExprId;
        match &x.kind {
            TExprKind::EntityHas(s, _) => {
                ok.remove(s);
            }
            TExprKind::EntityAdd(s, _) if !allowed.contains(&e) => {
                ok.remove(s);
            }
            TExprKind::EntityAdd(..) => {}
            _ => {
                if let Ty::Entity(s) = p.types.get(x.ty)
                    && !allowed.contains(&e)
                {
                    ok.remove(s);
                }
            }
        }
    }
    ok
}

/// The names of a loop's thing that its turn uses there and then: as a
/// field's object, a field set's, or what `Mob.remove` takes. Not inside a
/// function value, a handler or a loop over the same struct.
fn uses_in_turn(p: &Program, v: LocalId, b: &Block, out: &mut HashSet<TExprId>) {
    fn expr(p: &Program, v: LocalId, e: TExprId, out: &mut HashSet<TExprId>) {
        let is_v = |o: TExprId| p.expr(o).kind == TExprKind::Local(v);
        match &p.expr(e).kind {
            TExprKind::Closure { .. } => return,
            TExprKind::Field(o, _) | TExprKind::EntityRemove(_, o) if is_v(*o) => {
                out.insert(*o);
            }
            _ => {}
        }
        for c in p.children(e) {
            expr(p, v, c, out);
        }
        for b in p.inner_blocks(e) {
            block(p, v, b, out);
        }
    }
    fn block(p: &Program, v: LocalId, b: &Block, out: &mut HashSet<TExprId>) {
        for st in &b.stmts {
            match st {
                TStmt::Fn { .. }
                | TStmt::On { .. }
                | TStmt::After { .. }
                | TStmt::Spawn { .. }
                | TStmt::Client { .. } => continue,
                TStmt::Assign {
                    place: Place::Field(o, _),
                    ..
                } if p.expr(*o).kind == TExprKind::Local(v) => {
                    out.insert(*o);
                }
                _ => {}
            }
            for e in crate::effects::stmt_roots(st) {
                expr(p, v, e, out);
            }
            match st {
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. } => block(p, v, body, out),
                _ => {}
            }
        }
        if let Some(t) = b.tail {
            expr(p, v, t, out);
        }
    }
    block(p, v, b, out);
}

/// The blocks that end a loop's turn, reached from its body through `if`
/// and `match`: the branches of its last one, and theirs in turn, and any
/// branch whose last line is a `continue`, `break` or `return`. Nothing in
/// the turn runs after them.
pub fn tail_blocks<'a>(p: &'a Program, b: &'a Block, out: &mut Vec<&'a Block>) {
    turn_ends(p, b, true, out);
}

fn last_expr(b: &Block) -> Option<TExprId> {
    match b.tail {
        Some(t) => Some(t),
        None => match b.stmts.last() {
            Some(TStmt::Expr { expr, .. }) => Some(*expr),
            _ => None,
        },
    }
}

fn turn_ends<'a>(p: &'a Program, b: &'a Block, ends: bool, out: &mut Vec<&'a Block>) {
    let last = last_expr(b);
    let roots = b
        .stmts
        .iter()
        .filter_map(|st| match st {
            TStmt::Expr { expr, .. } => Some(*expr),
            _ => None,
        })
        .chain(b.tail);
    for e in roots {
        let branches: Vec<&Block> = match &p.expr(e).kind {
            TExprKind::If { then, els, .. } => std::iter::once(then).chain(els).collect(),
            TExprKind::Match { arms, .. } => arms.iter().map(|a| &a.body).collect(),
            _ => continue,
        };
        for c in branches {
            let jumps = last_expr(c).is_some_and(|x| {
                matches!(
                    p.expr(x).kind,
                    TExprKind::Continue | TExprKind::Break(_) | TExprKind::Return(_)
                )
            });
            let c_ends = (ends && last == Some(e)) || jumps;
            if c_ends {
                out.push(c);
            }
            turn_ends(p, c, c_ends, out);
        }
    }
}

/// The removes of `var` on a block's own level, and the writes of its key
/// fields to `nil`, `true` or `false` there: done where they run.
pub fn direct_in(p: &Program, s: StructId, var: LocalId, b: &Block, out: &mut HashSet<TExprId>) {
    let is_var = |o: TExprId| p.expr(o).kind == TExprKind::Local(var);
    let mut roots: Vec<TExprId> = Vec::new();
    for st in &b.stmts {
        match st {
            TStmt::Expr { expr, .. } => roots.push(*expr),
            TStmt::Assign {
                place: Place::Field(o, f),
                value,
                ..
            } if is_var(*o)
                && p.is_entity_key(s, f)
                && matches!(p.expr(*value).kind, TExprKind::Nil | TExprKind::Bool(_)) =>
            {
                out.insert(*value);
            }
            _ => {}
        }
    }
    roots.extend(b.tail);
    for x in roots {
        if let TExprKind::EntityRemove(_, o) = &p.expr(x).kind
            && is_var(*o)
        {
            out.insert(x);
        }
    }
}

/// Whether every `Mob.remove(one)` in a loop's body ends its turn: nothing
/// that may run after it in the turn reads the thing, counts them, or calls
/// a function. A `continue`, `break` or `return` ends the turn, so
/// `if dead { Mob.remove(mob); continue }` can come before more of the body.
/// Only removes reached through `if` and `match` are looked at: one inside
/// a loop of another kind, or a function value, is never fine.
fn removes_end_turns(p: &Program, s: StructId, v: LocalId, body: &Block) -> bool {
    let mut all = Vec::new();
    p.each_expr_in_block(body, &mut |x| {
        if let TExprKind::EntityRemove(_, o) = &p.expr(x).kind
            && p.expr(*o).kind == TExprKind::Local(v)
        {
            all.push(x);
        }
    });
    if all.is_empty() {
        return true;
    }
    let mut fine = HashSet::default();
    turn_after(p, s, v, body, true, &mut fine);
    all.iter().all(|x| fine.contains(x))
}

/// Walks a block of a loop's turn from its end, with whether all that runs
/// after it in the turn is quiet, and puts each remove of `v` followed only
/// by quiet code into `fine`.
fn turn_after(
    p: &Program,
    s: StructId,
    v: LocalId,
    b: &Block,
    after: bool,
    fine: &mut HashSet<TExprId>,
) {
    let quiet = |e: TExprId| {
        let mut ok = true;
        p.each_expr(e, &mut |y| match &p.expr(y).kind {
            TExprKind::Local(l) if *l == v => ok = false,
            TExprKind::EntityLen(t) | TExprKind::Entities(t) if *t == s => ok = false,
            TExprKind::Call(..) => ok = false,
            _ => {}
        });
        ok
    };
    let quiet_stmt = |st: &TStmt| {
        let mut ok = true;
        p.each_expr_in_stmt(st, &mut |y| match &p.expr(y).kind {
            TExprKind::Local(l) if *l == v => ok = false,
            TExprKind::EntityLen(t) | TExprKind::Entities(t) if *t == s => ok = false,
            TExprKind::Call(..) => ok = false,
            _ => {}
        });
        ok
    };
    let jump = |e: TExprId| {
        matches!(
            p.expr(e).kind,
            TExprKind::Continue | TExprKind::Break(_) | TExprKind::Return(_)
        )
    };
    // One expression standing as a statement or the tail, with whether what
    // runs after it is quiet; whether what runs from its start is.
    let one = |e: TExprId, q: bool, fine: &mut HashSet<TExprId>| -> bool {
        match &p.expr(e).kind {
            TExprKind::EntityRemove(_, o) if p.expr(*o).kind == TExprKind::Local(v) => {
                if q {
                    fine.insert(e);
                }
                false
            }
            TExprKind::If {
                cond, then, els, ..
            } => {
                turn_after(p, s, v, then, q, fine);
                if let Some(els) = els {
                    turn_after(p, s, v, els, q, fine);
                }
                let mut ok = quiet(*cond) && q;
                ok &= quiet_block(p, s, v, then);
                if let Some(els) = els {
                    ok &= quiet_block(p, s, v, els);
                }
                ok
            }
            TExprKind::Match { scrutinee, arms } => {
                for a in arms {
                    turn_after(p, s, v, &a.body, q, fine);
                }
                quiet(*scrutinee)
                    && q
                    && arms
                        .iter()
                        .all(|a| a.guard.is_none_or(quiet) && quiet_block(p, s, v, &a.body))
            }
            _ if jump(e) => quiet(e),
            _ => quiet(e) && q,
        }
    };
    let mut q = after;
    if let Some(t) = b.tail {
        q = one(t, q, fine);
    }
    for st in b.stmts.iter().rev() {
        q = match st {
            TStmt::Expr { expr, .. } => one(*expr, q, fine),
            _ => quiet_stmt(st) && q,
        };
    }
}

/// Whether a block is quiet throughout.
fn quiet_block(p: &Program, s: StructId, v: LocalId, b: &Block) -> bool {
    let mut ok = true;
    p.each_expr_in_block(b, &mut |y| match &p.expr(y).kind {
        TExprKind::Local(l) if *l == v => ok = false,
        TExprKind::EntityLen(t) | TExprKind::Entities(t) if *t == s => ok = false,
        TExprKind::Call(..) => ok = false,
        _ => {}
    });
    ok
}

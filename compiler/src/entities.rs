//! Entity structs: which field reads can use the slot in hand.
//!
//! An `entity struct`'s things live in one table of columns, one per field,
//! and a thing keeps its slot while it lives. A handle is a whole number
//! that names the slot and which of the slot's things it is. Inside
//! `for mote in Mote`, the loop knows the slot, and a function finds its
//! entity parameters' slots once, so at `-O1` a field read is
//! `Mote_at[slot]` rather than `Mote.at[rivet_slot(Mote, mote)]`, but only
//! while nothing since can have removed a thing, or waited: a slot freed
//! may hold another thing, and a removed one must still stop with an
//! error, as it does at `-O0` (hard limit 1).
//!
//! The walk follows the order code runs in. Its state is whether a removal
//! may have happened since the iteration or call began, or `None` where
//! code can't be reached, after `continue`, `break` or `return`.

use std::collections::HashSet;

use crate::effects::Analysis;
use crate::typed::*;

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
    let mut w = Walk {
        p,
        a,
        var,
        sid,
        fresh: HashSet::new(),
        first: HashSet::new(),
        record: true,
    };
    w.block(
        body,
        Some(S {
            removed: false,
            checked,
        }),
    );
    (w.fresh, w.first)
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

    fn block(&mut self, b: &Block, mut st: State) -> State {
        for s in &b.stmts {
            st?;
            st = self.stmt(s, st);
        }
        if let Some(t) = b.tail {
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
            // Runs later: none of it here.
            TStmt::On {
                signal,
                until,
                body,
                ..
            } => {
                let mut st = self.expr(*signal, st);
                if let Some(u) = until {
                    st = self.expr(*u, st);
                }
                self.later(body);
                st
            }
            TStmt::After {
                delay, until, body, ..
            } => {
                let mut st = self.expr(*delay, st);
                if let Some(u) = until {
                    st = self.expr(*u, st);
                }
                self.later(body);
                st
            }
            // Runs now, until its first wait, and later after it.
            TStmt::Spawn { until, body, .. } => {
                let mut st = st;
                if let Some(u) = until {
                    st = self.expr(*u, st);
                }
                self.later(body);
                if self.a.block(self.p, body).removes(self.sid) {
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
            TExprKind::Break | TExprKind::Continue => None,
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

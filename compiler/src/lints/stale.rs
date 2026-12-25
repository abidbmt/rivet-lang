//! A place set, after a wait, from what it held before it:
//!
//! ```text
//! let had = purse.coins
//! let price = await price_of(20)
//! purse.coins = had - price
//! ```
//!
//! What changed the coins while the lines waited is lost. On one line it is
//! an error (`crate::changes::read_across`). Over several it warns, and only
//! where it is sure: an amount, added to or taken from, that nothing reads or
//! sets in between.

use std::cell::OnceCell;
use std::collections::HashSet;

use super::{Lint, Linter};
use crate::changes::{Set, own_line, reads, same_place};
use crate::source::Span;
use crate::typed::*;
use crate::types::Ty;
use crate::waits::{Waits, call_waits, waiting_fns};

/// The lines after `let had = purse.coins`.
struct After<'a> {
    p: &'a Program,
    had: LocalId,
    set: Set<'a>,
    /// Which functions wait; nothing, to look for the lines alone, as if
    /// every line waited.
    waits: Option<&'a Waits>,
    /// Where the place is set from `had`, once a line has waited.
    found: Vec<Span>,
}

impl Linter<'_> {
    pub(super) fn stale(&mut self) {
        let p = self.p;
        let mut shared: Option<HashSet<LocalId>> = None;
        let waits: OnceCell<Waits> = OnceCell::new();
        let mut found = Vec::new();

        for b in self.blocks() {
            for (i, s) in b.stmts.iter().enumerate() {
                let TStmt::Let { local, value, .. } = s else {
                    continue;
                };
                let amount = matches!(
                    p.types.get(p.types.base(p.expr(*value).ty)),
                    Ty::Int | Ty::Number
                );

                if !amount || p.locals[*local as usize].mutable {
                    continue;
                }

                // `counts[key] ?? 0`: an entry, or none yet.
                let read = match p.expr(*value).kind {
                    TExprKind::Coalesce(read, _) => read,
                    _ => *value,
                };
                let Some(place) = place_of(p, read) else {
                    continue;
                };

                if let Read::Place(Place::Local(l)) = place {
                    let shared = shared.get_or_insert_with(|| crate::effects::set_from_inside(p));

                    if !shared.contains(&l) {
                        continue;
                    }
                }

                let run = |waits| {
                    let mut after = After {
                        p,
                        had: *local,
                        set: place.set(),
                        waits,
                        found: Vec::new(),
                    };
                    let _ = after.lines(&b.stmts[i + 1..], b.tail, &mut false);
                    after.found
                };

                // Few lines set a place from a name at all.
                if run(None).is_empty() {
                    continue;
                }

                let sure = run(Some(waits.get_or_init(|| waiting_fns(p))));
                found.extend(sure.into_iter().map(|at| (at, p.expr(read).span)));
            }
        }

        for (at, read) in found {
            let line = self.line(read);
            let what = self.text(read).to_string();
            self.warn(
                Lint::Stale,
                at,
                format!("this sets `{what}` from what it was on line {line}, before the wait, so whatever changed it meanwhile is lost"),
                &format!("change it in one go, `{what} -= ...` or `+= ...`, or read it after the wait"),
            );
        }
    }
}

enum Read {
    Place(Place),
    Attr(TExprId, StructId, u32),
}

impl Read {
    fn set(&self) -> Set<'_> {
        match self {
            Read::Place(place) => Set::Place(place),
            Read::Attr(o, s, i) => Set::Attr(*o, *s, *i),
        }
    }
}

/// The place `e` reads, but for an Instance's property, which code often sets
/// from where it began.
fn place_of(p: &Program, e: TExprId) -> Option<Read> {
    Some(match &p.expr(e).kind {
        TExprKind::Local(l) => Read::Place(Place::Local(*l)),
        TExprKind::Field(o, f)
            if matches!(p.types.get(p.expr(*o).ty), Ty::Struct(..) | Ty::Entity(_)) =>
        {
            Read::Place(Place::Field(*o, f.clone()))
        }
        TExprKind::Index(o, k) => Read::Place(Place::Index(*o, *k)),
        TExprKind::ListIndex(o, k) => Read::Place(Place::ListIndex(*o, *k)),
        TExprKind::Attr(o, s, i) => Read::Attr(*o, *s, *i),
        _ => return None,
    })
}

/// The lines after this one can't be told about.
struct Unsure;

impl After<'_> {
    fn lines(
        &mut self,
        stmts: &[TStmt],
        tail: Option<TExprId>,
        waited: &mut bool,
    ) -> Result<(), Unsure> {
        for s in stmts {
            self.line(s, waited)?;
        }
        match tail {
            Some(e) => self.value(e, waited),
            None => Ok(()),
        }
    }

    fn line(&mut self, s: &TStmt, waited: &mut bool) -> Result<(), Unsure> {
        let p = self.p;

        match s {
            TStmt::Assign { place, value, span } if self.is_place(Set::Place(place)) => {
                self.set_from(*value, *span, *waited);
                Err(Unsure)
            }
            TStmt::Expr { expr, span } => {
                if let TExprKind::SetAttr(o, s, i, value) = p.expr(*expr).kind
                    && self.is_place(Set::Attr(o, s, i))
                {
                    self.set_from(value, *span, *waited);
                    return Err(Unsure);
                }
                self.value(*expr, waited)
            }
            TStmt::Let { value, .. } => self.value(*value, waited),
            _ => {
                let mut touched = false;
                p.walk_stmt(s, &mut |at| {
                    touched |= self.touches(at);
                    !touched
                });

                if touched {
                    return Err(Unsure);
                }

                *waited |= match s {
                    TStmt::While { cond, body, .. } => self.waits(*cond) || self.block_waits(body),
                    TStmt::Range { body, .. } | TStmt::Each { body, .. } => self.block_waits(body),
                    TStmt::Assign { value, .. } => self.waits(*value),
                    _ => false,
                };
                Ok(())
            }
        }
    }

    /// A value a line works out: the lines of an `if` or a `match` that stand
    /// alone, and what it waits for.
    fn value(&mut self, e: TExprId, waited: &mut bool) -> Result<(), Unsure> {
        let p = self.p;
        let (head, blocks): (TExprId, Vec<&Block>) = match &p.expr(e).kind {
            TExprKind::If {
                cond, then, els, ..
            } => (*cond, std::iter::once(then).chain(els).collect()),
            TExprKind::Match { scrutinee, arms } if arms.iter().all(|a| a.guard.is_none()) => {
                (*scrutinee, arms.iter().map(|a| &a.body).collect())
            }
            _ => (e, Vec::new()),
        };
        let mut touched = false;
        p.walk_expr(head, &mut |at| {
            touched |= self.touches(at);
            !touched
        });

        if touched {
            return Err(Unsure);
        }

        *waited |= self.waits(head);
        let before = *waited;

        for b in blocks {
            let mut here = before;
            self.lines(&b.stmts, b.tail, &mut here)?;
            *waited |= here;
        }
        Ok(())
    }

    /// Whether it reads or sets the place.
    fn touches(&self, at: At) -> bool {
        match at {
            At::Expr(e) => {
                reads(self.p, self.set, e)
                    || matches!(self.p.expr(e).kind, TExprKind::SetAttr(o, s, i, _)
                        if self.is_place(Set::Attr(o, s, i)))
            }
            At::Stmt(TStmt::Assign { place, .. }) => self.is_place(Set::Place(place)),
            At::Stmt(_) => false,
        }
    }

    fn is_place(&self, other: Set) -> bool {
        same_place(self.p, self.set, other)
    }

    /// `purse.coins = had - price`.
    fn set_from(&mut self, value: TExprId, span: Span, waited: bool) {
        let waits = waited || self.waits(value);

        if waits && self.adds(value) {
            self.found.push(span);
        }
    }

    /// Whether the value is `had` with something added or taken away.
    fn adds(&self, e: TExprId) -> bool {
        let is = |e: TExprId| matches!(self.p.expr(e).kind, TExprKind::Local(l) if l == self.had);
        match &self.p.expr(e).kind {
            TExprKind::Binary(BinOp::Add, a, b) => {
                is(*a) || is(*b) || self.adds(*a) || self.adds(*b)
            }
            TExprKind::Binary(BinOp::Sub, a, _) => is(*a) || self.adds(*a),
            TExprKind::Static(path, args)
                if matches!(path.as_str(), "math.max" | "math.min" | "math.clamp") =>
            {
                args.iter().any(|&a| self.adds(a))
            }
            _ => false,
        }
    }

    /// Whether the value's own lines wait.
    fn waits(&self, e: TExprId) -> bool {
        let mut found = false;
        self.p.walk_expr(e, &mut |at| self.look(at, &mut found));
        found
    }

    fn block_waits(&self, b: &Block) -> bool {
        let mut found = false;
        self.p.walk_block(b, &mut |at| self.look(at, &mut found));
        found
    }

    fn look(&self, at: At, found: &mut bool) -> bool {
        *found |= match (self.waits, at) {
            (None, _) => true,
            (Some(waits), At::Expr(e)) => call_waits(self.p, waits, e),
            _ => false,
        };
        !*found && own_line(self.p, at)
    }
}

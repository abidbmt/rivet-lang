//! Which of a screen's properties and blocks may read a field of an entity,
//! `foe.health`, through the functions they call and the names they work
//! out again. Such a read stops once the foe was removed, and what it is
//! read for then stays as it was (`runtime`'s `rivet_stay`), rather than
//! stop the line of the game whose change asked for it.

use std::collections::{HashMap, HashSet};

use crate::typed::*;
use crate::types::{Ty, TypeId};

#[derive(Default)]
pub struct Gone {
    /// The functions that may read one.
    fns: HashSet<FnId>,
    /// The types of the function values that may: one nobody can name is any
    /// of its type.
    values: HashSet<TypeId>,
    /// Whether some value given to a parameter a screen follows does.
    given: bool,
    /// Each `let` worked out again where a screen reads it, with its value.
    lets: HashMap<LocalId, TExprId>,
}

/// Whether a stop in it is its own, not that of the lines around it: a
/// handler, or lines that run later or in a thread.
fn apart(at: At) -> bool {
    matches!(
        at,
        At::Stmt(TStmt::On { .. } | TStmt::After { .. } | TStmt::Spawn { .. })
    )
}

impl Gone {
    pub fn new(p: &Program) -> Gone {
        let mut gone = Gone::default();
        let entity = |s: usize| p.structs[s].entity.is_some() && !p.grouped.contains(&(s as _));
        if !(0..p.structs.len()).any(entity) {
            return gone;
        }
        for b in crate::effects::all_blocks(p) {
            for s in &b.stmts {
                if let TStmt::Let { local, value, .. } = s
                    && p.again.contains(local)
                {
                    gone.lets.insert(*local, *value);
                }
            }
        }
        loop {
            let mut more = false;
            for (f, func) in p.fns.iter().enumerate() {
                let f = f as FnId;
                if !gone.fns.contains(&f) && gone.block(p, &func.body) {
                    gone.fns.insert(f);
                    more = true;
                }
            }
            for x in &p.exprs {
                match &x.kind {
                    TExprKind::Closure { body, .. } if !gone.values.contains(&x.ty) => {
                        if gone.block(p, body) {
                            more |= gone.values.insert(x.ty);
                        }
                    }
                    TExprKind::Fn(g) if gone.fns.contains(g) => {
                        more |= gone.values.insert(x.ty);
                    }
                    TExprKind::Given(_, f) if !gone.given => {
                        gone.given = gone.reads(p, *f);
                        more |= gone.given;
                    }
                    _ => {}
                }
            }
            if !more {
                return gone;
            }
        }
    }

    /// Whether working `e` out may read an entity's field, with the names it
    /// works out again first.
    pub fn reads(&self, p: &Program, e: TExprId) -> bool {
        self.through(p, e, &mut HashSet::new())
    }

    fn through(&self, p: &Program, e: TExprId, seen: &mut HashSet<LocalId>) -> bool {
        // What a screen works out again is a function value.
        if self.values.is_empty() {
            return false;
        }
        let mut found = false;
        let mut names: Vec<LocalId> = Vec::new();
        p.walk_expr(e, &mut |at| {
            found |= self.at(p, at);
            if let At::Expr(x) = at {
                names.extend(p.rebinds.get(&x).into_iter().flatten());
            }
            !found && !apart(at)
        });
        found
            || names.into_iter().any(|l| {
                seen.insert(l)
                    && match self.lets.get(&l) {
                        Some(&v) => self.through(p, v, seen),
                        None => self.given,
                    }
            })
    }

    fn block(&self, p: &Program, b: &Block) -> bool {
        let mut found = false;
        p.walk_block(b, &mut |at| {
            found |= self.at(p, at);
            !found && !apart(at)
        });
        found
    }

    fn at(&self, p: &Program, at: At) -> bool {
        let entity = |o: TExprId| matches!(p.types.get(p.expr(o).ty), Ty::Entity(s) if !p.grouped.contains(s));
        let called = |f: TExprId| {
            let ty = p.types.strip_optional(p.expr(f).ty);
            match (&p.expr(f).kind, p.types.get(ty)) {
                (TExprKind::Fn(_) | TExprKind::Closure { .. }, _) => false,
                (_, Ty::Fn(..)) => self.values.contains(&ty),
                _ => !self.values.is_empty(),
            }
        };
        match at {
            At::Stmt(TStmt::Assign { place, .. }) => {
                matches!(place, Place::Field(o, _) if entity(*o))
            }
            At::Stmt(_) => false,
            At::Expr(e) => match &p.expr(e).kind {
                TExprKind::Field(o, _) => entity(*o),
                TExprKind::Fn(g) => self.fns.contains(g),
                TExprKind::Call(f, _)
                | TExprKind::Retain(_, f)
                | TExprKind::Sort(_, f)
                | TExprKind::ListFn(_, _, f) => called(*f),
                _ => false,
            },
        }
    }
}

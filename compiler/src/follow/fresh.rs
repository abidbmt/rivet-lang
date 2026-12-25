//! The functions that only make something new: `valley()`, which lays a map
//! out and gives it, with what only it calls. Nobody has what they make
//! until they give it, so a change in one is no change of what a screen
//! follows.

use std::collections::HashSet;

use super::{Sent, Touch, merge, type_keys, writes_block};
use crate::typed::*;
use crate::types::Ty;

/// What a function's body names.
#[derive(Default)]
struct Names {
    fns: HashSet<FnId>,
    locals: HashSet<LocalId>,
    /// It calls a function value that may name anything.
    calls_any: bool,
}

/// The functions that make something new and can reach nothing `followed`:
/// they are given no struct, list or map, name nothing followed, and name
/// nothing at the top level that holds what they change. `all` has what the
/// followed names hold, by type.
pub fn makers(
    p: &Program,
    all: &Sent,
    top: &HashSet<LocalId>,
    followed: &dyn Fn(LocalId) -> bool,
) -> HashSet<FnId> {
    let names = |b: &Block| {
        let mut out = Names::default();
        p.walk_block(b, &mut |at| {
            let e = match at {
                At::Expr(e) => e,
                At::Stmt(s) => {
                    // `target = boss`: a name set is one named too.
                    if let TStmt::Assign {
                        place: Place::Local(l),
                        ..
                    } = s
                    {
                        out.locals.insert(*l);
                    }
                    // A function's own body is gone through as its own.
                    return !matches!(s, TStmt::Fn { .. });
                }
            };
            match &p.expr(e).kind {
                TExprKind::Fn(g) => {
                    out.fns.insert(*g);
                }
                TExprKind::Local(l) => {
                    out.locals.insert(*l);
                }
                // A function value kept in a name here was written here too,
                // or where this one is called.
                TExprKind::Call(f, _) => {
                    out.calls_any |= match p.expr(*f).kind {
                        TExprKind::Fn(_) => false,
                        TExprKind::Local(l) => top.contains(&l),
                        _ => true,
                    };
                }
                _ => {}
            }
            true
        });
        out
    };
    let by_fn: Vec<Names> = p.fns.iter().map(|f| names(&f.body)).collect();
    let changes = writes(p, all);
    let alone = |g: FnId, reach: &HashSet<FnId>| {
        let held = |l: &LocalId| type_keys(p, p.locals[*l as usize].ty);
        let given = |l: &LocalId| {
            let ty = p.types.get(p.locals[*l as usize].ty);
            matches!(ty, Ty::Fn(..) | Ty::Block(_) | Ty::Any | Ty::Param(_)) || !held(l).is_empty()
        };
        let quiet = |f: &FnId| {
            let names = &by_fn[*f as usize];
            !names.calls_any
                && names.locals.iter().all(|l| {
                    !followed(*l)
                        && (!top.contains(l) || held(l).is_disjoint(&changes[g as usize].keys))
                })
        };
        !p.fns[g as usize].params.iter().any(given) && reach.iter().all(quiet)
    };
    let mut roots: HashSet<FnId> = HashSet::new();
    let mut makers: HashSet<FnId> = HashSet::new();
    for g in 0..p.fns.len() as FnId {
        if changes[g as usize].keys.is_empty() {
            continue;
        }
        let mut reach: HashSet<FnId> = HashSet::new();
        let mut next = vec![g];
        while let Some(g) = next.pop() {
            if reach.insert(g) {
                next.extend(&by_fn[g as usize].fns);
            }
        }
        if alone(g, &reach) {
            roots.insert(g);
            makers.extend(reach);
        }
    }
    if makers.is_empty() {
        return makers;
    }
    let mut others = names(&p.body).fns;
    loop {
        let before = others.len();
        for (g, names) in by_fn.iter().enumerate() {
            let g = g as FnId;
            if !makers.contains(&g) || others.contains(&g) && !roots.contains(&g) {
                others.extend(&names.fns);
            }
        }
        if others.len() == before {
            break;
        }
    }
    makers.retain(|g| roots.contains(g) || !others.contains(g));
    makers
}

/// What each function changes, through what it calls.
pub fn writes(p: &Program, all: &Sent) -> Vec<Touch> {
    let blocks = p.fns.iter().map(|f| &f.body);
    let mut out: Vec<Touch> = blocks.map(|b| writes_block(p, all, b)).collect();
    loop {
        let mut more = false;
        for f in 0..out.len() {
            for g in out[f].calls.clone() {
                let theirs = out[g as usize].clone();
                more |= merge(&mut out[f], &theirs);
            }
        }
        if !more {
            return out;
        }
    }
}

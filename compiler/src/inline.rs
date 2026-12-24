//! Small functions written in place of their calls.
//!
//! Luau does this itself, but only for a `local function` that stands before
//! whoever calls it. In a large game most don't: a module holds 200 locals,
//! and the functions past them live in a table ([`crate::luau`]'s `top`).
//! There a function of one line costs more to call than to work out.
//!
//! Only a function nobody can tell was called is written in place: its value
//! is one expression that changes nothing, waits for nothing and can't stop,
//! so no message, trace or order of effects differs. Of one that only does
//! something `if` so, such as
//!
//! ```rivet
//! fn fresh(self) {
//!     if self.torn.len() > 0 {
//!         self.renew()
//!     }
//! }
//! ```
//!
//! the test is written in place, and the call stays, behind it.

use std::collections::HashSet;

use crate::source::Span;
use crate::typed::*;
use crate::types::{INT, NUMBER, Ty, TypeId, UNIT};

/// The most parts, names and numbers among them, of what is written in place.
const MOST: usize = 16;

/// How often it is done again: a function that calls a small one may be small
/// itself once that is written in place.
const ROUNDS: usize = 3;

/// Luau's own functions that give a value for any numbers.
const PLAIN: &[&str] = &[
    "Vector2.new",
    "Vector3.new",
    "math.abs",
    "math.acos",
    "math.asin",
    "math.atan",
    "math.atan2",
    "math.cos",
    "math.deg",
    "math.exp",
    "math.lerp",
    "math.max",
    "math.min",
    "math.rad",
    "math.sign",
    "math.sin",
    "math.sqrt",
    "math.tan",
];

/// What is written in place of a call.
#[derive(Clone, Copy)]
enum Small {
    /// The function's value.
    Value(TExprId),
    /// The test everything it does is behind; the call stays there.
    Test(TExprId),
}

pub fn small_functions(p: &mut Program) {
    // Calls behind their test already.
    let mut stay: HashSet<TExprId> = HashSet::new();
    for _ in 0..ROUNDS {
        let lines: HashSet<TExprId> = crate::optimize::blocks(p)
            .iter()
            .flat_map(|b| &b.stmts)
            .filter_map(|s| match s {
                TStmt::Expr { expr, .. } => Some(*expr),
                _ => None,
            })
            .collect();
        let small: Vec<Option<Small>> = (0..p.fns.len()).map(|f| small(p, f as FnId)).collect();
        let mut any = false;
        for e in 0..p.exprs.len() as TExprId {
            let TExprKind::Call(f, args) = &p.expr(e).kind else {
                continue;
            };
            let TExprKind::Fn(g) = p.expr(*f).kind else {
                continue;
            };
            let Some(what) = small[g as usize] else {
                continue;
            };
            let stays = matches!(what, Small::Test(_)) && !lines.contains(&e);
            if stays || stay.contains(&e) || noted(p, e) || !fits(p, g, what, args, p.expr(e).ty) {
                continue;
            }
            any = true;
            let args = args.clone();
            let given: Vec<(LocalId, TExprId)> =
                p.fns[g as usize].params.iter().copied().zip(args).collect();
            let span = p.expr(e).span;
            let kind = match what {
                Small::Value(v) => {
                    let v = put(p, v, &given, span);
                    p.expr(v).kind.clone()
                }
                Small::Test(test) => {
                    let cond = put(p, test, &given, span);
                    let call = p.expr(e).clone();
                    let call = p.add(call.kind, call.ty, span);
                    stay.insert(call);
                    TExprKind::If {
                        cond,
                        bind: None,
                        then: Block {
                            stmts: vec![TStmt::Expr { expr: call, span }],
                            tail: None,
                        },
                        els: None,
                    }
                }
            };
            p.exprs[e as usize].kind = kind;
        }
        if !any {
            break;
        }
    }
}

/// What may be written in place of a call of this function, if it is small.
fn small(p: &Program, f: FnId) -> Option<Small> {
    let def = &p.fns[f as usize];
    if def.params.len() > MOST
        || def.remote != Remote::No
        || def.event
        || def.many
        || def.until
        || def.ruling.is_some()
        || def.tests()
        || p.lazy.contains_key(&f)
    {
        return None;
    }
    let plain = |e: TExprId| {
        let mut parts = 0;
        (calm(p, e, &mut parts) && parts <= MOST).then_some(e)
    };
    let last = match (def.body.stmts.as_slice(), def.body.tail) {
        ([], Some(t)) => t,
        ([TStmt::Expr { expr, .. }], None) => *expr,
        _ => return None,
    };
    match &p.expr(last).kind {
        TExprKind::If {
            cond,
            bind: None,
            els: None,
            ..
        } if def.ret == UNIT => plain(*cond).map(Small::Test),
        _ if def.ret == p.expr(last).ty && def.ret != UNIT => plain(last).map(Small::Value),
        _ => None,
    }
}

/// Whether working a value out changes nothing, stops nowhere and calls none
/// of the game's functions, and of how many parts it is.
fn calm(p: &Program, e: TExprId, parts: &mut usize) -> bool {
    *parts += 1;
    if noted(p, e) {
        return false;
    }
    let x = p.expr(e);
    let number = |e: TExprId| matches!(p.types.get(p.expr(e).ty), Ty::Int | Ty::Number);
    let vector = |e: TExprId| p.types.is_vector3(p.expr(e).ty);
    match &x.kind {
        TExprKind::Local(_) => true,
        // A generic struct's method knows its item only by name.
        _ if p.types.has_param(x.ty) => false,
        TExprKind::Number(_) | TExprKind::Bool(_) | TExprKind::Nil | TExprKind::String(_) => true,
        TExprKind::Global(g) => matches!(g.as_str(), "math.pi" | "math.huge"),
        TExprKind::Field(o, _) => {
            let plain = match p.types.get(p.expr(*o).ty) {
                Ty::Struct(s, _) => plain_struct(p, *s),
                _ => vector(*o),
            };
            plain && calm(p, *o, parts)
        }
        TExprKind::ListLen(l) => calm(p, *l, parts),
        TExprKind::Not(a) => calm(p, *a, parts),
        TExprKind::Neg(a) => (number(*a) || vector(*a)) && calm(p, *a, parts),
        TExprKind::Binary(op, a, b) => {
            let ok = match op {
                BinOp::And | BinOp::Or => p.expr(*a).ty == p.expr(*b).ty,
                BinOp::Add | BinOp::Sub => number(*a) && number(*b) || vector(*a) && vector(*b),
                BinOp::Mul | BinOp::Div => (number(*a) || vector(*a)) && (number(*b) || vector(*b)),
                // An int's may be of nothing, which stops.
                BinOp::Mod => number(*a) && number(*b) && x.ty == NUMBER,
                BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge | BinOp::Eq | BinOp::Ne => {
                    number(*a) && number(*b)
                }
                _ => false,
            };
            ok && calm(p, *a, parts) && calm(p, *b, parts)
        }
        TExprKind::IsCase(a, _, values) => values.is_empty() && calm(p, *a, parts),
        TExprKind::If {
            cond,
            bind: None,
            then,
            els: Some(els),
            ..
        } => {
            let side = |b: &Block, parts: &mut usize| {
                b.stmts.is_empty() && b.tail.is_some_and(|t| calm(p, t, parts))
            };
            calm(p, *cond, parts) && side(then, parts) && side(els, parts)
        }
        TExprKind::Static(path, args) => {
            let rounds =
                x.ty == INT && !matches!(path.as_str(), "math.abs" | "math.max" | "math.min");
            !rounds
                && PLAIN.contains(&path.as_str())
                && args.iter().all(|&a| number(a) && calm(p, a, parts))
        }
        _ => false,
    }
}

/// Whether the checker noted something of this very expression, which a copy
/// of it would lose.
fn noted(p: &Program, e: TExprId) -> bool {
    p.blocks.contains_key(&e)
        || p.goes_proven.contains(&e)
        || p.rebinds.contains_key(&e)
        || p.logged.contains_key(&e)
}

/// A struct whose fields are read from its own table and nowhere else.
fn plain_struct(p: &Program, s: StructId) -> bool {
    let def = &p.structs[s as usize];
    !def.saved
        && !def.per_player
        && !def.asset
        && def.tag.is_none()
        && def.children.is_none()
        && def.entity.is_none()
        && def.input.is_none()
}

/// Whether a call's values can stand where the function reads them: a name or
/// a constant anywhere, and one worked out only if that changes nothing and
/// is done no more than once.
fn fits(p: &Program, g: FnId, what: Small, args: &[TExprId], ty: TypeId) -> bool {
    let def = &p.fns[g as usize];
    let (Small::Value(e) | Small::Test(e)) = what;
    let again = matches!(what, Small::Test(_));
    ty == def.ret
        && args.len() == def.params.len()
        && def
            .params
            .iter()
            .zip(args)
            .all(|(&l, &a)| match p.expr(a).kind {
                TExprKind::Local(_)
                | TExprKind::Number(_)
                | TExprKind::Bool(_)
                | TExprKind::Nil => true,
                _ => {
                    let read = matches!(p.expr(a).kind, TExprKind::Field(o, _)
                    if matches!(p.expr(o).kind, TExprKind::Local(_)));
                    calm(p, a, &mut 0) && (read || !again && reads(p, e, l) <= 1)
                }
            })
}

/// How many times a value reads a name.
fn reads(p: &Program, e: TExprId, l: LocalId) -> usize {
    let mut n = usize::from(p.expr(e).kind == TExprKind::Local(l));
    for c in p.children(e) {
        n += reads(p, c, l);
    }
    for b in p.inner_blocks(e) {
        n += b.tail.map_or(0, |t| reads(p, t, l));
    }
    n
}

/// A copy of a function's value with what the call gives in its parameters'
/// places, on the call's own line.
fn put(p: &mut Program, e: TExprId, given: &[(LocalId, TExprId)], span: Span) -> TExprId {
    let x = p.expr(e).clone();
    let mut ty = x.ty;
    let again = |p: &mut Program, e: TExprId| put(p, e, given, span);
    let kind = match x.kind {
        TExprKind::Local(l) => match given.iter().find(|(to, _)| *to == l) {
            Some(&(_, value)) => {
                if p.types.has_param(ty) {
                    ty = p.expr(value).ty;
                }
                let value = put(p, value, &[], span);
                p.expr(value).kind.clone()
            }
            None => TExprKind::Local(l),
        },
        TExprKind::Field(o, f) => TExprKind::Field(again(p, o), f),
        TExprKind::ListLen(l) => TExprKind::ListLen(again(p, l)),
        TExprKind::Not(a) => TExprKind::Not(again(p, a)),
        TExprKind::Neg(a) => TExprKind::Neg(again(p, a)),
        TExprKind::Binary(op, a, b) => {
            let a = again(p, a);
            TExprKind::Binary(op, a, again(p, b))
        }
        TExprKind::Static(path, args) => {
            let args = args.into_iter().map(|a| again(p, a)).collect();
            TExprKind::Static(path, args)
        }
        TExprKind::If {
            cond,
            bind,
            mut then,
            mut els,
        } => {
            let cond = again(p, cond);
            then.tail = then.tail.map(|t| again(p, t));
            if let Some(els) = &mut els {
                els.tail = els.tail.map(|t| again(p, t));
            }
            TExprKind::If {
                cond,
                bind,
                then,
                els,
            }
        }
        TExprKind::IsCase(a, en, case) => TExprKind::IsCase(again(p, a), en, case),
        k => k,
    };
    p.add(kind, ty, span)
}

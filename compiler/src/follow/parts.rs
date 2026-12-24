//! A block among an Instance's children whose head is worked out every
//! frame, as what it reads is the clock, a property Roblox changes without
//! telling, or what the code of each frame changes.
//!
//! `if Moment.now() < ends { ... }` is made again only when the answer
//! changes: its head becomes a function value of its own, which gives the
//! number of the part to make. The rows of a `for` are kept while their
//! items are the same. Any other block can't tell, and would be made again
//! every frame: an error, or a warning where the frame's code is only known
//! by type.

use std::collections::{BTreeSet, HashMap, HashSet};

use super::{Through, closure_body, heard, names, remake_heads};
use crate::diag::Diagnostic;
use crate::source::Span;
use crate::typed::*;
use crate::types::{INT, Ty, TypeId};

fn body(p: &Program, e: TExprId) -> Option<&Block> {
    match &p.expr(e).kind {
        TExprKind::Remake { body, .. } => closure_body(p, *body),
        _ => None,
    }
}

/// Whether a block is a `for`, which makes a row for each item.
pub fn is_rows(p: &Program, e: TExprId) -> bool {
    let first = body(p, e).and_then(|b| b.stmts.first());
    matches!(first, Some(TStmt::Each { .. } | TStmt::Range { .. }))
}

/// Whether what a `for`'s items hold may hold itself: too much to compare
/// every frame.
pub fn loops(p: &Program, e: TExprId) -> bool {
    fn ty(p: &Program, t: TypeId, on: &mut Vec<TypeId>) -> bool {
        if on.contains(&t) {
            return true;
        }
        on.push(t);
        let found = match p.types.get(t) {
            Ty::Struct(s, _) => {
                let fields = &p.structs[*s as usize].fields;
                fields.iter().any(|(_, t, _)| ty(p, *t, on))
            }
            Ty::OwnEnum(e, _) => {
                let cases = &p.enums[*e as usize].cases;
                cases
                    .iter()
                    .any(|c| c.fields.iter().any(|(_, t)| ty(p, *t, on)))
            }
            Ty::List(t) | Ty::Set(t) | Ty::Optional(t) => ty(p, *t, on),
            Ty::Map(k, v) => ty(p, *k, on) || ty(p, *v, on),
            Ty::Tuple(ts) => ts.iter().any(|t| ty(p, *t, on)),
            _ => false,
        };
        on.pop();
        found
    }
    match body(p, e).and_then(|b| b.stmts.first()) {
        Some(TStmt::Each { list, .. }) => ty(p, p.expr(*list).ty, &mut Vec::new()),
        _ => false,
    }
}

/// The `if` or `match` a block is, when its parts read no name its head
/// gives: `if let` and a case's values do.
pub fn splits(p: &Program, e: TExprId) -> bool {
    fn ok(p: &Program, e: TExprId) -> bool {
        match &p.expr(e).kind {
            TExprKind::If { bind, els, .. } => {
                bind.is_none()
                    && els
                        .as_ref()
                        .is_none_or(|b| nested(p, b).is_none_or(|e| ok(p, e)))
            }
            TExprKind::Match { arms, .. } => arms.iter().all(|a| {
                let mut plain = a.pats.iter();
                plain.all(
                    |p| !matches!(p, Pattern::Case(_, names) if names.iter().any(Option::is_some)),
                )
            }),
            _ => false,
        }
    }
    let Some(b) = body(p, e) else {
        return false;
    };
    matches!(b.stmts.as_slice(), [TStmt::Expr { expr, .. }] if b.tail.is_none() && ok(p, *expr))
}

/// The `if` or `match` that is all of an `else`.
fn nested(p: &Program, b: &Block) -> Option<TExprId> {
    let e = match (b.stmts.as_slice(), b.tail) {
        ([TStmt::Expr { expr, .. }], None) => *expr,
        ([], Some(t)) => t,
        _ => return None,
    };
    matches!(p.expr(e).kind, TExprKind::If { .. }).then_some(e)
}

/// What a block that [`splits`] reads: its head alone, since its parts
/// follow what they read themselves.
pub fn heads(p: &Program, e: TExprId) -> Option<Vec<TExprId>> {
    let TExprKind::Remake { body, .. } = p.expr(e).kind else {
        return None;
    };
    splits(p, e).then(|| remake_heads(p, body))
}

/// Takes a block's head out of it: `if a { x } else if b { y }` becomes the
/// head `if a { 1 } else if b { 2 } else { 0 }`, and a body that is given
/// what it gives.
pub fn split(p: &mut Program, e: TExprId) {
    let Some(b) = body(p, e) else { return };
    let (Some(TStmt::Expr { expr, .. }), TExprKind::Remake { body, .. }) =
        (b.stmts.first(), &p.expr(e).kind)
    else {
        return;
    };
    let (expr, body, span) = (*expr, *body, p.expr(e).span);
    let part = p.locals.len() as LocalId;
    p.locals.push(Local {
        name: "part".into(),
        ty: INT,
        mutable: false,
        span,
        side: Side::Both,
        made: Made::Read,
    });
    let head = split_in(p, expr, part, &mut 0);
    let fty = p.types.add(Ty::Fn(Vec::new(), INT));
    let closure = p.add(
        TExprKind::Closure {
            params: Vec::new(),
            body: only(head),
        },
        fty,
        span,
    );
    let again = p.add(TExprKind::Again(closure), fty, span);
    if let TExprKind::Closure { params, .. } = &mut p.exprs[body as usize].kind {
        params.push(part);
    }
    if let TExprKind::Remake { part, .. } = &mut p.exprs[e as usize].kind {
        *part = Some(again);
    }
}

/// A block that is one value.
fn only(e: TExprId) -> Block {
    Block {
        stmts: Vec::new(),
        tail: Some(e),
    }
}

/// The head of an `if` or `match`, which gives a number; its own head reads
/// that number from `part`.
fn split_in(p: &mut Program, e: TExprId, part: LocalId, n: &mut u32) -> TExprId {
    let span = p.expr(e).span;
    let number = |p: &mut Program, n: u32| p.add(TExprKind::Number(f64::from(n)), INT, span);
    let is = |p: &mut Program, n: u32| {
        let l = p.add(TExprKind::Local(part), INT, span);
        let n = p.add(TExprKind::Number(f64::from(n)), INT, span);
        p.add(TExprKind::Binary(BinOp::Eq, l, n), crate::types::BOOL, span)
    };
    let kind = std::mem::replace(&mut p.exprs[e as usize].kind, TExprKind::Error);
    match kind {
        TExprKind::If {
            cond,
            bind,
            then,
            els,
        } => {
            *n += 1;
            let at = *n;
            let other = match els.as_ref().and_then(|b| nested(p, b)) {
                Some(inner) => split_in(p, inner, part, n),
                None => number(p, 0),
            };
            let one = number(p, at);
            let cond_is = is(p, at);
            p.exprs[e as usize].kind = TExprKind::If {
                cond: cond_is,
                bind,
                then,
                els,
            };
            let head = TExprKind::If {
                cond,
                bind: None,
                then: only(one),
                els: Some(only(other)),
            };
            p.add(head, INT, span)
        }
        TExprKind::Match { scrutinee, arms } => {
            let ty = p.expr(e).ty;
            let first = *n + 1;
            *n += arms.len() as u32;
            let mut bodies = Vec::new();
            let mut heads = Vec::new();
            for (i, mut a) in arms.into_iter().enumerate() {
                let one = number(p, first + i as u32);
                bodies.push(std::mem::replace(&mut a.body, only(one)));
                heads.push(a);
            }
            let mut out: Option<Block> = None;
            for (i, then) in bodies.into_iter().enumerate().rev() {
                let kind = TExprKind::If {
                    cond: is(p, first + i as u32),
                    bind: None,
                    then,
                    els: out.take(),
                };
                let expr = p.add(kind, ty, span);
                out = Some(Block {
                    stmts: vec![TStmt::Expr { expr, span }],
                    tail: None,
                });
            }
            let whole = match out.and_then(|b| b.stmts.into_iter().next()) {
                Some(TStmt::Expr { expr, .. }) => p.expr(expr).kind.clone(),
                _ => TExprKind::Error,
            };
            p.exprs[e as usize].kind = whole;
            let head = TExprKind::Match {
                scrutinee,
                arms: heads,
            };
            p.add(head, INT, span)
        }
        kind => {
            p.exprs[e as usize].kind = kind;
            number(p, 0)
        }
    }
}

/// In a block that asks once a frame, what reads the same things is read once
/// a frame too, whatever else it reads: told at once of something else, it
/// would read them before the block did. `if foe.target != nil` is made again
/// first, and `"{coins} {foe.target!.name}"` in it goes with it.
pub fn wait(p: &Program, found: &mut Through) {
    let often = |keys: &BTreeSet<ShowKey>| keys.iter().any(|k| matches!(k, ShowKey::Often(_)));
    let asks: Vec<(TExprId, BTreeSet<ShowKey>)> = found
        .remakes
        .iter()
        .filter(|(_, keys)| often(keys))
        .cloned()
        .collect();
    for (e, asked) in asks {
        let Some(b) = body(p, e) else { continue };
        let mut inside: HashSet<TExprId> = HashSet::new();
        p.each_expr_in_block(b, &mut |x| {
            inside.insert(x);
        });
        let props = found.props.iter_mut().map(|(x, _, keys)| (x, keys));
        let blocks = found.remakes.iter_mut().map(|(x, keys)| (x, keys));
        let given = found.given.iter_mut().map(|(x, keys)| (x, keys));
        for (x, keys) in props.chain(blocks).chain(given) {
            if inside.contains(x) && often(keys) {
                keys.retain(|k| quiet_key(k) || asked.contains(k));
            }
        }
    }
}

/// The blocks worked out every frame, themselves or through a function a
/// value is given to.
pub struct Frames {
    /// Each value given to a function that reaches a block's head, with the
    /// function and its parameter.
    heads: Vec<(TExprId, FnId, LocalId)>,
    pub errors: Vec<Diagnostic>,
    pub warnings: Vec<Diagnostic>,
    /// The parameters that may be given what changes every frame.
    often: HashSet<LocalId>,
}

/// What a set of keys has that changes every frame without telling.
fn quiet(keys: &BTreeSet<ShowKey>) -> BTreeSet<ShowKey> {
    keys.iter().filter(|k| quiet_key(k)).cloned().collect()
}

fn quiet_key(k: &ShowKey) -> bool {
    matches!(k, ShowKey::Clock | ShowKey::Often(_)) || heard::silent(k)
}

type Given = Vec<(TExprId, BTreeSet<ShowKey>)>;

impl Frames {
    pub fn new(p: &Program, heads: &[(TExprId, FnId, BTreeSet<ShowKey>)]) -> Frames {
        let mut params: HashMap<(TExprId, FnId), LocalId> = HashMap::new();
        for x in &p.exprs {
            if let TExprKind::Call(f, args) = &x.kind
                && let TExprKind::Fn(g) = p.expr(*f).kind
            {
                let of = args.iter().zip(&p.fns[g as usize].params);
                params.extend(of.map(|(&a, &l)| ((a, g), l)));
            }
        }
        let param = |&(a, g, _): &(TExprId, FnId, BTreeSet<ShowKey>)| {
            params.get(&(a, g)).map(|&l| (a, g, l))
        };
        Frames {
            heads: heads.iter().filter_map(param).collect(),
            errors: Vec::new(),
            warnings: Vec::new(),
            often: HashSet::new(),
        }
    }

    /// Whether what follows these is worked out every frame.
    pub fn has(&self, keys: &BTreeSet<ShowKey>) -> bool {
        let given = |k: &ShowKey| matches!(k, ShowKey::Given(l) if self.often.contains(l));
        keys.iter().any(given) || !quiet(keys).is_empty()
    }

    /// Says of each block that is not `able` to be worked out every frame
    /// what in its head would have it so; what only the code of each frame
    /// changes, it no longer follows.
    pub fn check(
        &mut self,
        p: &Program,
        remakes: &mut Given,
        given: &mut Given,
        able: &dyn Fn(&Program, TExprId) -> bool,
    ) {
        let bad = |e: &TExprId| !able(p, *e);
        // The parameters such a block's head reads, themselves or through
        // the function they are given on to.
        let mut to: HashSet<LocalId> = HashSet::new();
        for (_, keys) in remakes.iter().filter(|(e, _)| bad(e)) {
            to.extend(params(keys));
        }
        loop {
            let before = to.len();
            for (a, _, l) in &self.heads {
                if to.contains(l) {
                    let on = given.iter().filter(|(x, _)| x == a);
                    to.extend(on.flat_map(|(_, keys)| params(keys)));
                }
            }
            if to.len() == before {
                break;
            }
        }
        for (e, keys) in remakes.iter_mut().filter(|(e, _)| bad(e)) {
            self.say(p, p.expr(*e).span, keys, None, is_rows(p, *e));
        }
        for (a, keys) in given.iter_mut() {
            let mut heads = self.heads.iter();
            if let Some((_, f, _)) = heads.find(|(x, _, l)| x == a && to.contains(l)) {
                let f = *f;
                self.say(p, p.expr(*a).span, keys, Some(f), false);
            }
        }
        loop {
            let before = self.often.len();
            for (a, keys) in given.iter() {
                if self.has(keys) {
                    let of = self.heads.iter().filter(|(x, _, _)| x == a);
                    let of: Vec<LocalId> = of.map(|(_, _, l)| *l).collect();
                    self.often.extend(of);
                }
            }
            if self.often.len() == before {
                break;
            }
        }
    }

    fn say(
        &mut self,
        p: &Program,
        at: Span,
        keys: &mut BTreeSet<ShowKey>,
        through: Option<FnId>,
        rows: bool,
    ) {
        let quiet = quiet(keys);
        if quiet.is_empty() {
            return;
        }
        let often = |k: &ShowKey| matches!(k, ShowKey::Often(_));
        let block = match through {
            None => "it".to_string(),
            Some(_) => "the block".to_string(),
        };
        let reads = |what: String| match through {
            None => format!("this block reads {what}"),
            Some(f) => format!(
                "this reads {what}, and `{}` makes a block from it",
                p.fns[f as usize].name
            ),
        };
        if quiet.iter().all(often) {
            let message = format!(
                "{}, so {block} is made once and won't follow that",
                reads(format!(
                    "what the code of each frame changes in {}",
                    names(p, &quiet)
                ))
            );
            let help = if rows {
                "keep the rows it shows in a `var`, and set that when they change"
            } else {
                "ask it in a plain `if`, which is made again only when its answer changes, or keep what it shows in a `var`"
            };
            self.warnings
                .push(Diagnostic::warning(crate::lints::Lint::SetOnce, at, message).help(help));
            keys.retain(|k| !often(k));
            return;
        }
        let clock = quiet.contains(&ShowKey::Clock);
        let what = if clock {
            "the clock".to_string()
        } else {
            let silent = quiet.into_iter().filter(|k| !often(k)).collect();
            format!(
                "{}, which Roblox changes without telling",
                names(p, &silent)
            )
        };
        let test = if clock {
            "Moment.now() < ends"
        } else {
            "part.Position.Y < 0"
        };
        let help = if rows {
            format!(
                "read it in a row's property, which is set again every frame: `Visible: {test}`"
            )
        } else {
            format!(
                "ask it in a plain `if`, which is made again only when its answer changes: `if {test} {{ ... }}`"
            )
        };
        let message = format!(
            "{}, so {block} would be made again every frame",
            reads(what)
        );
        self.errors.push(Diagnostic::new(at, message).help(help));
    }
}

fn params(keys: &BTreeSet<ShowKey>) -> impl Iterator<Item = LocalId> + '_ {
    keys.iter().filter_map(|k| match k {
        ShowKey::Given(l) => Some(*l),
        _ => None,
    })
}

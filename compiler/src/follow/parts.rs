//! An `if` or `match` among an Instance's children is made again only when
//! its head gives another answer: the head becomes a function value of its
//! own, which gives the number of the part to make and what it names.
//! `if picked.len() > 0 { ... }` stays while `picked` grows, and
//! `if let foe = target { ... }` while `target` is set to the same foe. Not
//! one whose own lines read what its head does (`plain`), and not one that
//! holds on to something inside what it names (`itself`): those are made
//! again after every change.
//!
//! What a head reads may be the clock, a property Roblox changes without
//! telling, or what the code of each frame changes: then it is asked every
//! frame. The rows of a `for` are kept while their items are the same. A
//! block that names what it read then, unless that is an entity, or that
//! can't tell its answer, could be made again every frame: an error, or a
//! warning where the frame's code is only known by type.

use crate::fast::{HashMap, HashSet};
use std::collections::BTreeSet;

use super::itself::Hold;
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

/// The names a block's head gives, `if let foe = target`, that its parts
/// read.
pub fn names_read(p: &Program, e: TExprId) -> Vec<LocalId> {
    let mut out: Vec<LocalId> = Vec::new();
    let mut add = |names: Vec<LocalId>, part: &Block| {
        p.each_expr_in_block(part, &mut |x| {
            if let TExprKind::Local(l) = p.expr(x).kind
                && names.contains(&l)
                && !out.contains(&l)
            {
                out.push(l);
            }
        });
    };
    let first = body(p, e).and_then(|b| b.stmts.first());
    let mut next = match first {
        Some(TStmt::Expr { expr, .. }) => Some(*expr),
        _ => None,
    };
    while let Some(e) = next.take() {
        match &p.expr(e).kind {
            TExprKind::If {
                bind, then, els, ..
            } => {
                add(bind.iter().copied().collect(), then);
                next = els.as_ref().and_then(|b| nested(p, b));
            }
            TExprKind::Match { arms, .. } => {
                for a in arms {
                    add(super::lets::pattern_names(std::slice::from_ref(a)), &a.body);
                }
            }
            _ => {}
        }
    }
    out
}

/// How two values of a type are told apart: by what they hold, `true`, or as
/// they are; `None` when neither will do, as for a list of entities, whose
/// copy would copy each of them.
fn by_what_it_holds(p: &Program, ty: TypeId) -> Option<bool> {
    fn copies(p: &Program, t: TypeId, on: &mut Vec<TypeId>) -> bool {
        if on.contains(&t) {
            return false;
        }
        on.push(t);
        let ok = match p.types.get(t) {
            Ty::Struct(s, _) => {
                let fields = &p.structs[*s as usize].fields;
                fields.iter().all(|(_, t, _)| copies(p, *t, on))
            }
            Ty::OwnEnum(e, _) => {
                let mut held = p.enums[*e as usize].cases.iter().flat_map(|c| &c.fields);
                held.all(|(_, t)| copies(p, *t, on))
            }
            Ty::List(t) | Ty::Set(t) | Ty::Optional(t) => copies(p, *t, on),
            Ty::Map(k, v) => copies(p, *k, on) && copies(p, *v, on),
            Ty::Tuple(ts) => ts.iter().all(|t| copies(p, *t, on)),
            _ => one(p, t),
        };
        on.pop();
        ok
    }
    fn one(p: &Program, t: TypeId) -> bool {
        matches!(
            p.types.get(t),
            Ty::Bool
                | Ty::Int
                | Ty::Number
                | Ty::Moment
                | Ty::String
                | Ty::Rich
                | Ty::Nil
                | Ty::Class(_)
                | Ty::Tag(_)
                | Ty::Kids(_)
                | Ty::Data(..)
                | Ty::Enum(_)
        )
    }
    let of = p.types.strip_optional(ty);
    if one(p, of) || matches!(p.types.get(of), Ty::Entity(_)) {
        return Some(false);
    }
    copies(p, of, &mut Vec::new()).then_some(true)
}

pub fn is_entity(p: &Program, l: LocalId) -> bool {
    let of = p.types.strip_optional(p.locals[l as usize].ty);
    matches!(p.types.get(of), Ty::Entity(_))
}

/// The entities among the names an `if` or `match` gives its parts, or a
/// `for` its rows.
pub fn entities(p: &Program, e: TExprId) -> Vec<LocalId> {
    let mut out = names_read(p, e);
    if let Some(TStmt::Each { key, var, .. }) = body(p, e).and_then(|b| b.stmts.first()) {
        out.extend(key.iter().chain(var));
    }
    out.retain(|&l| is_entity(p, l));
    out
}

/// Whether a block makes a row for each of some entities.
pub fn rows_of_entities(p: &Program, e: TExprId) -> bool {
    is_rows(p, e) && !entities(p, e).is_empty()
}

/// Whether each name its head gives is an entity.
pub fn names_entities(p: &Program, e: TExprId) -> bool {
    names_read(p, e).into_iter().all(|l| is_entity(p, l))
}

/// The names a block's head gives that hold no more than what is compared:
/// a line that reads through one needs no other word of a change.
pub fn compared(p: &Program, e: TExprId) -> Vec<LocalId> {
    let mut out = names_read(p, e);
    out.retain(|&l| {
        let ty = p.locals[l as usize].ty;
        let class = p.types.class_of(p.types.strip_optional(ty)).is_some();
        !class && !is_entity(p, l) && by_what_it_holds(p, ty).is_some()
    });
    out
}

/// Whether what follows `keys` is told of a change to `k`: one of them, or
/// what one of their names holds.
pub fn told(
    holds: &HashMap<LocalId, BTreeSet<ShowKey>>,
    keys: &BTreeSet<ShowKey>,
    k: &ShowKey,
) -> bool {
    let within =
        |n: &ShowKey| matches!(n, ShowKey::Local(l) if holds.get(l).is_some_and(|h| h.contains(k)));
    keys.contains(k) || keys.iter().any(within)
}

/// The blocks that ask their head first, and are made again only when it
/// gives another answer: each `if` and `match` but those whose own lines
/// read what the head does, which only making them again would run again.
pub fn asks(
    p: &Program,
    found: &Through,
    holds: &HashMap<LocalId, BTreeSet<ShowKey>>,
    own: &HashMap<TExprId, BTreeSet<ShowKey>>,
    held: &HashMap<TExprId, Hold>,
) -> HashSet<TExprId> {
    let asks = |e: TExprId, keys: &BTreeSet<ShowKey>| {
        let one = body(p, e).is_some_and(
            |b| matches!(b.stmts.as_slice(), [TStmt::Expr { .. }] if b.tail.is_none()),
        );
        let how: Option<Vec<bool>> = names_read(p, e)
            .into_iter()
            .map(|l| by_what_it_holds(p, p.locals[l as usize].ty))
            .collect();
        // An entity is the very one, and a struct beside it what it holds.
        let how = how.is_some_and(|how| !how.contains(&true) || entities(p, e).is_empty());
        one && how
            && held.get(&e) != Some(&Hold::Inside)
            && !own
                .get(&e)
                .into_iter()
                .flatten()
                .any(|k| told(holds, keys, k))
    };
    let blocks = found.remakes.iter().filter(|(e, _)| !is_rows(p, *e));
    blocks
        .filter(|(e, keys)| asks(*e, keys))
        .map(|(e, _)| *e)
        .collect()
}

/// What a block reads whose parts follow what they read themselves: its head
/// alone.
pub fn heads(p: &Program, e: TExprId, asks: &HashSet<TExprId>) -> Option<Vec<TExprId>> {
    let TExprKind::Remake { body, .. } = p.expr(e).kind else {
        return None;
    };
    let as_they_are = || {
        let how = |l: LocalId| by_what_it_holds(p, p.locals[l as usize].ty);
        names_read(p, e).into_iter().all(|l| how(l) == Some(false))
    };
    (splits(p, e) || asks.contains(&e) && as_they_are()).then(|| remake_heads(p, body))
}

/// Takes a block's head out of it: `if a { x } else if b { y }` becomes the
/// head `if a { 1 } else if b { 2 } else { 0 }`, and a body that is given
/// what it gives. The names the head gives are given with it:
/// `if let foe = target` gives `(1, foe)` or `(0, nil)`.
pub fn split(p: &mut Program, e: TExprId) {
    let Some(b) = body(p, e) else { return };
    let (Some(TStmt::Expr { expr, .. }), TExprKind::Remake { body, .. }) =
        (b.stmts.first(), &p.expr(e).kind)
    else {
        return;
    };
    let (expr, body, span) = (*expr, *body, p.expr(e).span);
    let names = names_read(p, e);
    let part = p.locals.len() as LocalId;
    p.locals.push(Local {
        name: "part".into(),
        ty: INT,
        mutable: false,
        span,
        side: Side::Both,
        made: Made::Read,
    });
    let gives = match names.is_empty() {
        true => INT,
        false => {
            let mut parts = vec![INT];
            for &l in &names {
                let ty = p.locals[l as usize].ty;
                parts.push(p.types.optional(ty));
            }
            p.types.add(Ty::Tuple(parts))
        }
    };
    let mut head = Head {
        part,
        names,
        gives,
        n: 0,
        own: HashMap::default(),
    };
    let top = head.split(p, expr);
    let (names, head) = (head.names, top);
    let fty = p.types.add(Ty::Fn(Vec::new(), gives));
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
        params.extend(names);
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

/// A head as it is taken out of its block.
struct Head {
    /// What the body reads the part's number from.
    part: LocalId,
    /// The names the body is given besides.
    names: Vec<LocalId>,
    /// What the head gives.
    gives: TypeId,
    /// The parts found so far.
    n: u32,
    /// The head's own name for each that a pattern gives.
    own: HashMap<LocalId, LocalId>,
}

impl Head {
    /// The head of an `if` or `match`, which gives a number; what is left of
    /// it reads that number.
    fn split(&mut self, p: &mut Program, e: TExprId) -> TExprId {
        let span = p.expr(e).span;
        let kind = std::mem::replace(&mut p.exprs[e as usize].kind, TExprKind::Error);
        match kind {
            TExprKind::If {
                cond,
                bind,
                then,
                els,
            } => {
                self.n += 1;
                let at = self.n;
                let other = match els.as_ref().and_then(|b| nested(p, b)) {
                    Some(inner) => self.split(p, inner),
                    None => self.answer(p, 0, &[], span),
                };
                let given: Vec<LocalId> = bind.iter().copied().collect();
                let bind = bind.map(|l| self.own_name(p, l));
                let one = self.answer(p, at, &given, span);
                let cond_is = self.is(p, at, span);
                p.exprs[e as usize].kind = TExprKind::If {
                    cond: cond_is,
                    bind: None,
                    then,
                    els,
                };
                let head = TExprKind::If {
                    cond,
                    bind,
                    then: only(one),
                    els: Some(only(other)),
                };
                p.add(head, self.gives, span)
            }
            TExprKind::Match { scrutinee, arms } => {
                let ty = p.expr(e).ty;
                let first = self.n + 1;
                self.n += arms.len() as u32;
                let mut bodies = Vec::new();
                let mut heads = Vec::new();
                for (i, mut a) in arms.into_iter().enumerate() {
                    let given = super::lets::pattern_names(std::slice::from_ref(&a));
                    for pat in &mut a.pats {
                        if let Pattern::Case(_, names) = pat {
                            for l in names.iter_mut().flatten() {
                                *l = self.own_name(p, *l);
                            }
                        }
                    }
                    if let Some(g) = a.guard {
                        self.rename(p, g);
                    }
                    let one = self.answer(p, first + i as u32, &given, span);
                    bodies.push(std::mem::replace(&mut a.body, only(one)));
                    heads.push(a);
                }
                let mut out: Option<Block> = None;
                for (i, then) in bodies.into_iter().enumerate().rev() {
                    let kind = TExprKind::If {
                        cond: self.is(p, first + i as u32, span),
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
                p.add(head, self.gives, span)
            }
            kind => {
                p.exprs[e as usize].kind = kind;
                self.answer(p, 0, &[], span)
            }
        }
    }

    /// The number of a part, with each name the body is given: those of
    /// `given`, and `nil` for another part's.
    fn answer(&self, p: &mut Program, n: u32, given: &[LocalId], span: Span) -> TExprId {
        let number = p.add(TExprKind::Number(f64::from(n)), INT, span);
        if self.names.is_empty() {
            return number;
        }
        let mut items = vec![number];
        for l in &self.names {
            let ty = p.locals[*l as usize].ty;
            let ty = p.types.optional(ty);
            let kind = match given.contains(l) {
                true => TExprKind::Local(self.own[l]),
                false => TExprKind::Nil,
            };
            items.push(p.add(kind, ty, span));
        }
        p.add(TExprKind::Tuple(items), self.gives, span)
    }

    fn is(&self, p: &mut Program, n: u32, span: Span) -> TExprId {
        let l = p.add(TExprKind::Local(self.part), INT, span);
        let n = p.add(TExprKind::Number(f64::from(n)), INT, span);
        p.add(TExprKind::Binary(BinOp::Eq, l, n), crate::types::BOOL, span)
    }

    /// The head's own name for one its body has as a parameter.
    fn own_name(&mut self, p: &mut Program, l: LocalId) -> LocalId {
        if !self.names.contains(&l) {
            return l;
        }
        *self.own.entry(l).or_insert_with(|| {
            let local = p.locals[l as usize].clone();
            p.locals.push(local);
            p.locals.len() as LocalId - 1
        })
    }

    fn rename(&self, p: &mut Program, guard: TExprId) {
        let mut reads: Vec<(TExprId, LocalId)> = Vec::new();
        p.each_expr(guard, &mut |x| {
            if let TExprKind::Local(l) = p.expr(x).kind
                && let Some(&own) = self.own.get(&l)
            {
                reads.push((x, own));
            }
        });
        for (x, own) in reads {
            p.exprs[x as usize].kind = TExprKind::Local(own);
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
        let mut inside: HashSet<TExprId> = HashSet::default();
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
        let mut params: HashMap<(TExprId, FnId), LocalId> = HashMap::default();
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
            often: HashSet::default(),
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
        let mut to: HashSet<LocalId> = HashSet::default();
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

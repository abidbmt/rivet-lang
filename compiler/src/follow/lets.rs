//! A `let` that holds a struct, list or map, which a screen follows as it
//! follows a `var`.
//!
//! `let bag = Window()` always names one Window, and `bag.open = true` changes
//! what is in it. A `let` of a screen function is worked out again where the
//! screen reads it, when its value follows something (`through`); one that
//! code changes can't be, or the change would be lost, so it stays the one it
//! is and is followed into.

use crate::fast::{HashMap, HashSet};
use std::collections::BTreeSet;

use super::{Sent, fresh, held, holds_instance, root, stmt_block, type_keys};
use crate::source::Span;
use crate::typed::*;
use crate::types::TypeId;

/// Every `let` that holds a struct, list or map.
pub fn holding(p: &Program) -> HashSet<LocalId> {
    let stmts = blocks(p).into_iter().flat_map(|b| &b.stmts);
    stmts
        .filter_map(|s| match s {
            TStmt::Let { local, .. } => Some(*local),
            _ => None,
        })
        .filter(|&l| holds(p, l))
        .collect()
}

/// Those a screen follows into: all but a screen's own that no code changes,
/// which are worked out again where the screen reads them.
pub fn followed(p: &Program, screens: &HashMap<LocalId, TExprId>) -> HashSet<LocalId> {
    let mut lets = holding(p);
    let own = |l: &LocalId| lets.contains(l) && held::makes(p, screens[l]);
    let made: HashSet<LocalId> = screens.keys().copied().filter(own).collect();
    let changed = match made.is_empty() {
        true => HashSet::default(),
        false => changed(p, made),
    };
    lets.retain(|l| !screens.contains_key(l) || changed.contains(l));
    lets
}

/// Which of these `let`s code changes: through its name, or in a function
/// it is given to, a method of its own among them.
fn changed(p: &Program, mut lets: HashSet<LocalId>) -> HashSet<LocalId> {
    let mut keys = BTreeSet::new();
    for &l in &lets {
        keys.extend(type_keys(p, p.locals[l as usize].ty));
    }
    let all = Sent::by_type(p, keys, HashSet::default());
    let by_fn = fresh::writes(p, &all);
    let mut out: HashSet<LocalId> = HashSet::default();
    for b in blocks(p) {
        for s in &b.stmts {
            if let TStmt::Assign {
                place: Place::Field(o, _) | Place::Index(o, _) | Place::ListIndex(o, _),
                ..
            } = s
            {
                out.extend(root(p, *o));
            }
        }
    }
    // What a value of each type holds, by type.
    let mut holds: HashMap<TypeId, BTreeSet<ShowKey>> = HashMap::default();
    for (e, x) in p.exprs.iter().enumerate() {
        let targets = super::changed(p, e as TExprId);
        out.extend(targets.into_iter().filter_map(|t| root(p, t)));
        if let TExprKind::Call(f, args) = &x.kind
            && let TExprKind::Fn(g) = p.expr(*f).kind
        {
            for &a in args {
                let Some(l) = root(p, a) else { continue };
                let ty = p.expr(a).ty;
                let holds = holds.entry(ty).or_insert_with(|| type_keys(p, ty));
                if !holds.is_disjoint(&by_fn[g as usize].keys) {
                    out.insert(l);
                }
            }
        }
    }
    lets.retain(|l| out.contains(l));
    lets
}

/// Whether a name holds a struct, list or map and always the same one.
fn holds(p: &Program, l: LocalId) -> bool {
    let l = &p.locals[l as usize];
    !l.mutable && l.made == Made::No && !type_keys(p, l.ty).is_empty()
}

/// The parameters that hold a struct, list or map no screen follows for
/// them: `fn tag(foe: Foe)`. One is followed where every call gives it what
/// is: a value worked out again (`given`), or a name of a block that is made
/// again (`bound`), itself or through a parameter that is.
pub fn params(p: &Program, given: &HashSet<TExprId>, bound: &HashSet<LocalId>) -> HashSet<LocalId> {
    let mut calls: HashMap<LocalId, Vec<TExprId>> = HashMap::default();
    let mut called: HashSet<TExprId> = HashSet::default();
    for x in &p.exprs {
        if let TExprKind::Call(f, args) = &x.kind
            && let TExprKind::Fn(g) = p.expr(*f).kind
        {
            called.insert(*f);
            for (&a, &l) in args.iter().zip(&p.fns[g as usize].params) {
                calls.entry(l).or_default().push(a);
            }
        }
    }
    let all: HashSet<LocalId> = p.fns.iter().flat_map(|f| f.params.clone()).collect();
    // Those of a function Roblox or a function value calls.
    let mut out: HashSet<LocalId> = HashSet::default();
    for f in p.fns.iter().filter(|f| f.remote != Remote::No || f.event) {
        out.extend(&f.params);
    }
    for (e, x) in p.exprs.iter().enumerate() {
        if let TExprKind::Fn(g) = x.kind
            && !called.contains(&(e as TExprId))
        {
            out.extend(&p.fns[g as usize].params);
        }
    }
    loop {
        let before = out.len();
        for (&l, args) in &calls {
            let follows = |a: &TExprId| {
                given.contains(a)
                    || root(p, *a).is_some_and(|r| {
                        bound.contains(&r) || all.contains(&r) && !out.contains(&r)
                    })
            };
            if !args.iter().all(follows) {
                out.insert(l);
            }
        }
        if out.len() == before {
            break;
        }
    }
    out.retain(|&l| holds(p, l));
    out
}

/// The names a loop, a handler, a function value, `if let` or a `match` gives to a
/// struct, list or map: `for foe in foes { tag }`.
pub fn given_names(p: &Program) -> HashSet<LocalId> {
    let mut out = HashSet::default();
    for b in blocks(p) {
        for s in &b.stmts {
            match s {
                TStmt::Each { key, var, .. } => out.extend(key.iter().chain(var)),
                TStmt::On { params, .. } => out.extend(params),
                _ => {}
            }
        }
    }
    for x in &p.exprs {
        match &x.kind {
            TExprKind::Closure { params, .. } => out.extend(params),
            TExprKind::If { bind, .. } => out.extend(bind),
            TExprKind::Match { arms, .. } => out.extend(pattern_names(arms)),
            _ => {}
        }
    }
    out.retain(|&l| holds(p, l));
    out
}

pub(super) fn pattern_names(arms: &[Arm]) -> Vec<LocalId> {
    let pats = arms.iter().flat_map(|a| &a.pats);
    pats.flat_map(|p| match p {
        Pattern::Case(_, names) => names.iter().flatten().copied().collect(),
        _ => Vec::new(),
    })
    .collect()
}

/// The names the heads of these blocks give, `for foe in foes`: such a block
/// is made again, or its row set again, when what one holds changes.
pub fn bound(p: &Program, remakes: &mut dyn Iterator<Item = TExprId>) -> HashSet<LocalId> {
    let mut out = HashSet::default();
    for e in remakes {
        let TExprKind::Remake { body, .. } = &p.expr(e).kind else {
            continue;
        };
        let Some(b) = super::closure_body(p, *body) else {
            continue;
        };
        for s in &b.stmts {
            match s {
                TStmt::Each { key, var, .. } => out.extend(key.iter().chain(var)),
                TStmt::Expr { expr, .. } => {
                    let mut next = Some(*expr);
                    while let Some(e) = next.take() {
                        match &p.expr(e).kind {
                            TExprKind::If { bind, els, .. } => {
                                out.extend(bind);
                                next = els.as_ref().and_then(|b| match b.stmts.as_slice() {
                                    [TStmt::Expr { expr, .. }] => Some(*expr),
                                    _ => b.tail,
                                });
                            }
                            TExprKind::Match { arms, .. } => out.extend(pattern_names(arms)),
                            _ => {}
                        }
                    }
                }
                _ => {}
            }
        }
    }
    out
}

/// Every block of the program, those of function values among them.
pub fn blocks(p: &Program) -> Vec<&Block> {
    let bodies = p.fns.iter().map(|f| &f.body).chain([&p.body]);
    let closures = p.exprs.iter().filter_map(|x| match &x.kind {
        TExprKind::Closure { body, .. } => Some(body),
        _ => None,
    });
    let within = |b| crate::effects::blocks_within(p, b);
    bodies.chain(closures).flat_map(within).collect()
}

/// Every `let` that makes a screen, with its value: in a screen function, or
/// among an Instance's children, and not in what runs later. A `let` anywhere
/// else keeps the value it was given.
pub fn of_screens(p: &Program) -> HashMap<LocalId, TExprId> {
    let mut out = HashMap::default();
    for f in &p.fns {
        if holds_instance(p, f.ret) {
            view_block(p, &f.body, &mut out);
        }
    }
    for x in &p.exprs {
        if let TExprKind::Remake { body, .. } = &x.kind
            && let TExprKind::Closure { body, .. } = &p.expr(*body).kind
        {
            view_block(p, body, &mut out);
        }
    }
    let named = Named::new(p);
    for b in blocks(p) {
        for s in &b.stmts {
            if let TStmt::Let { local, value, span } = s
                && follows(p, *local)
                && named.makes(*span)
            {
                out.insert(*local, *value);
            }
        }
    }
    out
}

/// The lines of the blocks that name what they make (`Program::named_blocks`),
/// which stand among the lines around them.
pub(super) struct Named<'a> {
    blocks: &'a [Span],
    /// What runs later: a handler, a function value.
    later: Vec<Span>,
}

impl Named<'_> {
    pub fn new(p: &Program) -> Named<'_> {
        let mut later = Vec::new();
        if !p.named_blocks.is_empty() {
            for b in blocks(p) {
                later.extend(b.stmts.iter().filter(|s| runs_later(s)).map(|s| s.span()));
            }
            let remade: HashSet<TExprId> = p
                .exprs
                .iter()
                .filter_map(|x| match &x.kind {
                    TExprKind::Remake { body, .. } => Some(*body),
                    _ => None,
                })
                .collect();
            let closures = p.exprs.iter().enumerate().filter(|(e, x)| {
                matches!(x.kind, TExprKind::Closure { .. }) && !remade.contains(&(*e as TExprId))
            });
            later.extend(closures.map(|(_, x)| x.span));
        }
        Named {
            blocks: &p.named_blocks,
            later,
        }
    }

    /// Whether a line runs as such a block is made.
    pub fn makes(&self, line: Span) -> bool {
        let around = self.blocks.iter().filter(|b| b.holds(line));
        let Some(block) = around.min_by_key(|b| b.end - b.start) else {
            return false;
        };
        let later = |l: &&Span| l.holds(line) && block.holds(**l);
        self.later.iter().find(later).is_none()
    }
}

/// Whether the lines of a statement run later than those around it, by a
/// handler or on a thread.
pub(super) fn runs_later(s: &TStmt) -> bool {
    matches!(
        s,
        TStmt::On { .. }
            | TStmt::After { .. }
            | TStmt::Spawn { .. }
            | TStmt::Client { .. }
            | TStmt::Defer { .. }
    )
}

/// Whether a `let` follows what it was worked out from. What `let (a, b) =
/// pair` takes apart follows as `pair` does.
fn follows(p: &Program, l: LocalId) -> bool {
    let l = &p.locals[l as usize];
    !l.mutable && matches!(l.made, Made::No | Made::Parts)
}

fn view_block(p: &Program, b: &Block, out: &mut HashMap<LocalId, TExprId>) {
    for s in &b.stmts {
        if let TStmt::Let { local, value, .. } = s
            && follows(p, *local)
        {
            out.insert(*local, *value);
        }
        for e in crate::effects::stmt_roots(s) {
            view_expr(p, e, out);
        }
        if !runs_later(s)
            && let Some(inner) = stmt_block(s)
        {
            view_block(p, inner, out);
        }
    }
    if let Some(e) = b.tail {
        view_expr(p, e, out);
    }
}

fn view_expr(p: &Program, e: TExprId, out: &mut HashMap<LocalId, TExprId>) {
    match &p.expr(e).kind {
        // Run later, or by what it is given to.
        TExprKind::Closure { .. } => return,
        TExprKind::Remake { owner, body, .. } => {
            view_expr(p, *owner, out);
            if let TExprKind::Closure { body, .. } = &p.expr(*body).kind {
                view_block(p, body, out);
            }
            return;
        }
        _ => {}
    }
    for c in p.children(e) {
        view_expr(p, c, out);
    }
    for b in p.inner_blocks(e) {
        view_block(p, b, out);
    }
}

//! `x += v` changes `x` in one go: it works out what `x` is a part of, then
//! `v`, and only then reads `x` and sets it. So what else changed `x` while
//! `v` was worked out stays: a line that waits, `coins -= await price_of(20)`,
//! or one that calls a function that changes `coins` too.
//!
//! `x = x - await f()` says the other: `x` as it was before the wait. What
//! changed it meanwhile is lost, so it is an error ([`read_across`]).

use std::collections::{HashMap, HashSet};

use crate::effects::{self, Analysis, Effects, may_change, set_from_inside};
use crate::source::Span;
use crate::typed::*;
use crate::types::Ty;

/// What a line sets.
#[derive(Clone, Copy)]
pub enum Set<'a> {
    Place(&'a Place),
    /// A tag struct's field, `rock.hits`, an attribute.
    Attr(TExprId, StructId, u32),
}

/// Where `value`, which the line sets the place to, reads the place, and the
/// wait that comes after, while the line still holds what it read. A value
/// given to the call that waits, `x = await grown(x)`, is that call's own,
/// and `x ?? await f()` waits only where `x` holds nothing to lose.
pub fn read_across(p: &Program, set: Set, value: TExprId) -> Option<(TExprId, TExprId)> {
    let kind = &p.expr(value).kind;
    let apart = matches!(
        kind,
        TExprKind::Coalesce(..)
            | TExprKind::OrElse(..)
            | TExprKind::Binary(BinOp::And | BinOp::Or, ..)
            | TExprKind::If { .. }
            | TExprKind::Match { .. }
            | TExprKind::Await(_)
            | TExprKind::Closure { .. }
    );
    let parts = p.children(value);
    if !apart {
        for (i, &part) in parts.iter().enumerate() {
            let waits = parts[i + 1..]
                .iter()
                .find_map(|&later| first_wait(p, later));
            if let Some(wait) = waits
                && let Some(read) = first_read(p, set, part)
            {
                return Some((read, wait));
            }
        }
    }
    let blocks = match kind {
        TExprKind::Closure { .. } => Vec::new(),
        _ => p.inner_blocks(value),
    };
    let tails = blocks.iter().filter_map(|b| b.tail);
    parts
        .into_iter()
        .chain(tails)
        .find_map(|part| read_across(p, set, part))
}

/// Whether `wait` runs whenever `value` is worked out: no `if`, `match`,
/// `and`, `or` or `??` around it says whether it does.
pub fn always_run(p: &Program, value: TExprId, wait: TExprId) -> bool {
    if value == wait {
        return true;
    }

    let parts = p.children(value);
    let always = match p.expr(value).kind {
        TExprKind::Coalesce(..)
        | TExprKind::OrElse(..)
        | TExprKind::Binary(BinOp::And | BinOp::Or, ..) => &parts[..1],
        _ => &parts[..],
    };
    always.iter().any(|&part| always_run(p, part, wait))
}

/// The first wait of `e`'s own lines.
fn first_wait(p: &Program, e: TExprId) -> Option<TExprId> {
    let mut found = None;
    p.walk_expr(e, &mut |at| {
        if found.is_none()
            && let At::Expr(x) = at
            && matches!(p.expr(x).kind, TExprKind::Await(_))
        {
            found = Some(x);
        }
        found.is_none() && own_line(p, at)
    });
    found
}

/// The first read of the place in `e`'s own lines, but for what a call that
/// waits is given.
fn first_read(p: &Program, set: Set, e: TExprId) -> Option<TExprId> {
    let mut found = None;
    p.walk_expr(e, &mut |at| {
        if found.is_none()
            && let At::Expr(x) = at
            && reads(p, set, x)
        {
            found = Some(x);
        }
        let given = matches!(at, At::Expr(x) if matches!(p.expr(x).kind, TExprKind::Await(_)));
        found.is_none() && !given && own_line(p, at)
    });
    found
}

/// Whether what is inside runs where the line runs, not later or on a thread
/// of its own.
pub fn own_line(p: &Program, at: At) -> bool {
    match at {
        At::Expr(e) => !matches!(p.expr(e).kind, TExprKind::Closure { .. }),
        At::Stmt(s) => !matches!(
            s,
            TStmt::On { .. }
                | TStmt::After { .. }
                | TStmt::Spawn { .. }
                | TStmt::Client { .. }
                | TStmt::Fn { .. }
        ),
    }
}

/// Whether `e` reads the place.
pub fn reads(p: &Program, set: Set, e: TExprId) -> bool {
    match (set, &p.expr(e).kind) {
        (Set::Place(Place::Local(l)), TExprKind::Local(m)) => l == m,
        (Set::Place(Place::Field(o, f)), TExprKind::Field(q, g)) => f == g && same(p, *o, *q),
        (Set::Place(Place::Index(o, k)), TExprKind::Index(q, j))
        | (Set::Place(Place::ListIndex(o, k)), TExprKind::ListIndex(q, j)) => {
            same(p, *o, *q) && same(p, *k, *j)
        }
        (Set::Attr(o, s, i), TExprKind::Attr(q, t, j)) => s == *t && i == *j && same(p, o, *q),
        _ => false,
    }
}

/// Whether two lines set the same place.
pub fn same_place(p: &Program, a: Set, b: Set) -> bool {
    match (a, b) {
        (Set::Place(a), Set::Place(b)) => match (a, b) {
            (Place::Local(l), Place::Local(m)) => l == m,
            (Place::Field(o, f), Place::Field(q, g)) => f == g && same(p, *o, *q),
            (Place::Index(o, k), Place::Index(q, j))
            | (Place::ListIndex(o, k), Place::ListIndex(q, j)) => {
                same(p, *o, *q) && same(p, *k, *j)
            }
            _ => false,
        },
        (Set::Attr(o, s, i), Set::Attr(q, t, j)) => s == t && i == j && same(p, o, q),
        _ => false,
    }
}

/// Whether two expressions name the same thing: names, fields of one, places
/// of one, and written values.
fn same(p: &Program, a: TExprId, b: TExprId) -> bool {
    match (&p.expr(a).kind, &p.expr(b).kind) {
        (TExprKind::Local(a), TExprKind::Local(b)) => a == b,
        (TExprKind::Number(a), TExprKind::Number(b)) => a == b,
        (TExprKind::String(a), TExprKind::String(b)) => a == b,
        (TExprKind::Bool(a), TExprKind::Bool(b)) => a == b,
        (TExprKind::EnumItem(a, x), TExprKind::EnumItem(b, y)) => a == b && x == y,
        (TExprKind::NewCase(a, x, v), TExprKind::NewCase(b, y, w)) => {
            a == b && x == y && v.is_empty() && w.is_empty()
        }
        (TExprKind::Field(a, f), TExprKind::Field(b, g)) => f == g && same(p, *a, *b),
        (TExprKind::Index(a, i), TExprKind::Index(b, j))
        | (TExprKind::ListIndex(a, i), TExprKind::ListIndex(b, j)) => {
            same(p, *a, *b) && same(p, *i, *j)
        }
        _ => false,
    }
}

/// Writes each `x += v` whose `v` may change `x`, or do something before
/// reading `x` stops, as the lines it stands for:
///
/// ```text
/// purse.coins -= await price_of(20)
///
/// let value = await price_of(20)
/// purse.coins -= value
/// ```
///
/// What the place is read through, `list` and `i` of `list[i]`, is worked out
/// before `v`, as for `list[i] = v`: the line names its place as it begins.
pub fn value_first(p: &mut Program) {
    let changes = std::mem::take(&mut p.changes);

    if !changes.values().any(|&v| effects::acts(p, v)) {
        return;
    }

    let mut found: Vec<Change> = Vec::new();
    let mut seen: HashSet<TExprId> = HashSet::new();
    let analysis = Analysis::new(p);
    let shared = set_from_inside(p);

    for b in crate::optimize::blocks(p) {
        for s in &b.stmts {
            let (set, value, span) = match s {
                TStmt::Assign { place, value, span } => (Set::Place(place), *value, *span),
                TStmt::Expr { expr, span } => match p.expr(*expr).kind {
                    TExprKind::SetAttr(o, s, i, v) => (Set::Attr(o, s, i), v, *span),
                    _ => continue,
                },
                _ => continue,
            };
            let Some(&by) = changes.get(&value) else {
                continue;
            };

            let stops = stops_first(p, set, by);

            if !seen.insert(value) || !stops && !may_change(p, by) {
                continue;
            }

            let does = analysis.expr(p, by);

            if stops || comes_first(p, &does, &shared, set) {
                let through = match set {
                    Set::Place(Place::Local(_)) => Vec::new(),
                    Set::Place(Place::Field(o, _)) => vec![*o],
                    Set::Attr(o, ..) => vec![o],
                    Set::Place(Place::Index(o, k) | Place::ListIndex(o, k)) => vec![*o, *k],
                };
                let apart = acts(&does) || through.iter().any(|&e| effects::acts(p, e));
                let through = match apart {
                    true => through.into_iter().filter(|&e| !stays(p, e)).collect(),
                    false => Vec::new(),
                };
                found.push(Change {
                    value,
                    by,
                    through,
                    span,
                });
            }
        }
    }

    let mut lines: HashMap<TExprId, Vec<TStmt>> = HashMap::new();

    for change in found {
        let mut held = Vec::new();

        for e in change.through {
            held.push(hold(p, e, "held", change.span));
        }

        held.push(hold(p, change.by, "value", change.span));
        lines.insert(change.value, held);
    }

    put_before(p, &lines);
}

struct Change {
    /// What the place is set to, `x + v`.
    value: TExprId,
    /// `v`.
    by: TExprId,
    /// What the place is read through, where that or `v` may change what the
    /// other reads.
    through: Vec<TExprId>,
    span: Span,
}

/// Whether `v` and the place may both stop the line, `list[i] += other[j]`:
/// where neither has that place, the line stops at `other[j]`. Of two things
/// that are gone, either may be named.
fn stops_first(p: &Program, set: Set, by: TExprId) -> bool {
    let entity = |o: TExprId| matches!(p.types.get(p.expr(o).ty), Ty::Entity(_));

    match set {
        Set::Place(Place::ListIndex(..)) => effects::acts(p, by),
        Set::Place(Place::Field(o, _)) if entity(*o) => {
            let mut found = false;
            p.each_expr(by, &mut |x| {
                let never = match p.expr(x).kind {
                    TExprKind::Field(q, _) => entity(q),
                    // Vectors add as numbers do.
                    TExprKind::Binary(..) | TExprKind::Neg(_) => p.expr(x).ty != crate::types::INT,
                    _ => false,
                };
                found |= effects::does(p, x).stops && !never;
            });
            found
        }
        _ => false,
    }
}

/// Whether it matters that `v`, which does this, is worked out before the
/// place is read.
fn comes_first(p: &Program, does: &Effects, shared: &HashSet<LocalId>, set: Set) -> bool {
    // Anything another function sets may change, too.
    let any = does.yields || does.all || does.given;
    let engine = any || does.roblox || does.engine;

    match set {
        Set::Attr(..) => engine,
        Set::Place(Place::Local(l)) => does.locals.contains(l) || any && shared.contains(l),
        Set::Place(Place::Field(o, f)) => match p.types.get(p.expr(*o).ty) {
            Ty::Struct(s, _) => any || does.sets_field(*s, f),
            // A thing that is gone stops the line.
            Ty::Entity(_) => acts(does),
            _ => engine,
        },
        Set::Place(Place::Index(m, _)) => {
            any || does.sets_map(p.types.strip_optional(p.expr(*m).ty))
        }
        // A place past the list's end stops the line. And with `v` worked out
        // already, one test is enough for the read and the change.
        Set::Place(Place::ListIndex(..)) => true,
    }
}

/// Whether running it does anything but give a value.
fn acts(does: &Effects) -> bool {
    let calls = does.calls.clone();
    *does
        != Effects {
            calls,
            ..Effects::default()
        }
}

/// Whether reading `e` later gives the same: a name that never changes, or a
/// written value.
fn stays(p: &Program, e: TExprId) -> bool {
    match p.expr(e).kind {
        TExprKind::Local(l) => !p.locals[l as usize].mutable,
        TExprKind::Number(_) | TExprKind::String(_) | TExprKind::Bool(_) => true,
        _ => false,
    }
}

/// A `let` that holds what `e` gives, and `e` as that name wherever it stands.
fn hold(p: &mut Program, e: TExprId, name: &str, span: Span) -> TStmt {
    let TExpr { kind, ty, span: at } = p.expr(e).clone();
    let value = p.add(kind, ty, at);
    let local = p.locals.len() as LocalId;
    p.locals.push(Local {
        name: name.to_string(),
        ty,
        mutable: false,
        span: at,
        side: Side::Both,
        made: Made::Read,
    });
    p.exprs[e as usize].kind = TExprKind::Local(local);
    TStmt::Let { local, value, span }
}

/// Puts each line's `let`s before it, by the value the line sets.
fn put_before(p: &mut Program, lines: &HashMap<TExprId, Vec<TStmt>>) {
    fn block(
        attrs: &HashMap<TExprId, TExprId>,
        b: &mut Block,
        lines: &HashMap<TExprId, Vec<TStmt>>,
    ) {
        let first = |s: &TStmt| {
            let value = match s {
                TStmt::Assign { value, .. } => value,
                TStmt::Expr { expr, .. } => attrs.get(expr)?,
                _ => return None,
            };
            lines.get(value)
        };

        if b.stmts.iter().any(|s| first(s).is_some()) {
            let old = std::mem::take(&mut b.stmts);

            for s in old {
                b.stmts.extend(first(&s).into_iter().flatten().cloned());
                b.stmts.push(s);
            }
        }

        for s in &mut b.stmts {
            match s {
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. }
                | TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } => block(attrs, body, lines),
                TStmt::Let { .. }
                | TStmt::Expr { .. }
                | TStmt::Assign { .. }
                | TStmt::Fn { .. } => {}
            }
        }
    }

    let attrs: HashMap<TExprId, TExprId> = (0..)
        .zip(&p.exprs)
        .filter_map(|(e, x)| match x.kind {
            TExprKind::SetAttr(_, _, _, v) if lines.contains_key(&v) => Some((e, v)),
            _ => None,
        })
        .collect();

    block(&attrs, &mut p.body, lines);

    for f in &mut p.fns {
        block(&attrs, &mut f.body, lines);
    }

    for x in &mut p.exprs {
        match &mut x.kind {
            TExprKind::If { then, els, .. } => {
                block(&attrs, then, lines);

                if let Some(els) = els {
                    block(&attrs, els, lines);
                }
            }
            TExprKind::Match { arms, .. } => {
                for arm in arms {
                    block(&attrs, &mut arm.body, lines);
                }
            }
            TExprKind::Closure { body, .. } => block(&attrs, body, lines),
            _ => {}
        }
    }
}

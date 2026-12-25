//! Lists that never get shorter, and lists that always have the same length.
//!
//! A list's place is tested each time it is read or set: `towers[t]` stops
//! when `t` is past the end. A list that only ever grows keeps every place
//! it once had, so once `towers[t]` has been tested, the same `t` needs no
//! test again while it holds the same value. Lists that grow together, by a
//! `push` each in the same lines, have the same length whenever other code
//! runs, so a test of one place stands for the same place of each of them:
//! `towers[t]`, then `nearest[t]` and `best[t]` with no test.
//!
//! A list counts when it is named by a `let` with a list written out, and
//! its name is only ever read for a place, set at a place, counted, pushed
//! onto or looped over: never passed on, so nothing else can make it
//! shorter. A copy the optimizer makes of a top-level name for a loop
//! (`Made::Copy`) is the same list.

use crate::effects::{all_blocks, stmt_roots};
use crate::fast::HashMap;
use crate::typed::*;

/// What is known of the lengths of a program's lists.
pub struct Lengths {
    /// Every list that never gets shorter, by its name and the names of its
    /// copies, with the group of lists that always have its length.
    pub steady: HashMap<LocalId, u32>,
    /// Lists that keep the length they were made with, by name and the names
    /// of their copies: lists that never get shorter and are never pushed
    /// onto, as a table of constants is. A place below that length needs no
    /// test.
    pub fixed: HashMap<LocalId, usize>,
}

impl Lengths {
    pub fn of(p: &Program) -> Lengths {
        let blocks = all_blocks(p);
        let kept = kept(p, &blocks);
        Lengths {
            fixed: fixed(&kept),
            steady: steady(p, &blocks, kept),
        }
    }
}

fn steady(p: &Program, blocks: &[&Block], kept: Kept) -> HashMap<LocalId, u32> {
    let Kept {
        made,
        made_in,
        copies,
        steady,
        any_push,
    } = kept;
    let root = |l: LocalId| copies.get(&l).copied().unwrap_or(l);
    let mut out: HashMap<LocalId, u32> = HashMap::default();
    // Where each is pushed onto: a block and the statement's place in it.
    let mut pushes: HashMap<LocalId, Vec<(*const Block, usize, TExprId)>> = HashMap::default();
    for &b in blocks {
        for (i, st) in b.stmts.iter().enumerate() {
            if let TStmt::Expr { expr, .. } = st
                && let TExprKind::Push(l, v) = &p.expr(*expr).kind
                && let TExprKind::Local(n) = p.expr(*l).kind
            {
                pushes
                    .entry(root(n))
                    .or_default()
                    .push((b as *const Block, i, *v));
            }
        }
    }
    // Lists pushed once each, one after another in the same lines, with
    // values that call nothing, and made the same length.
    let mut group_of: HashMap<LocalId, u32> = HashMap::default();
    let mut next = 0u32;
    let mut runs: HashMap<(*const Block, usize), Vec<LocalId>> = HashMap::default();
    for &l in &steady {
        let one = pushes.get(&l).filter(|v| v.len() == 1 && any_push[&l] == 1);
        if let Some(v) = one {
            let (b, i, value) = v[0];
            if !calls(p, value) {
                runs.entry((b, i)).or_default().push(l);
                continue;
            }
        }
        group_of.insert(l, next);
        next += 1;
    }
    // Join pushes in neighbouring statements of one block.
    let mut sites: Vec<(*const Block, usize)> = runs.keys().copied().collect();
    sites.sort();
    let mut i = 0;
    while i < sites.len() {
        let mut j = i;
        while j + 1 < sites.len()
            && sites[j + 1].0 == sites[i].0
            && sites[j + 1].1 == sites[j].1 + 1
        {
            j += 1;
        }
        // One group per length the lists were made with and the lines that
        // made them, so none is made again while the others grow.
        let mut by_len: HashMap<(usize, *const Block), u32> = HashMap::default();
        for site in &sites[i..=j] {
            for &l in &runs[site] {
                let g = *by_len.entry((made[&l], made_in[&l])).or_insert_with(|| {
                    next += 1;
                    next - 1
                });
                group_of.insert(l, g);
            }
        }
        i = j + 1;
    }
    for (&l, &g) in &group_of {
        out.insert(l, g);
    }
    for (&c, &l) in &copies {
        if let Some(&g) = group_of.get(&l) {
            out.insert(c, g);
        }
    }
    out
}

/// What [`Lengths`] starts from.
struct Kept {
    /// The lists named by a `let` with a list written out, and their length.
    made: HashMap<LocalId, usize>,
    made_in: HashMap<LocalId, *const Block>,
    /// Each copy's list.
    copies: HashMap<LocalId, LocalId>,
    /// The lists that never get shorter.
    steady: Vec<LocalId>,
    /// How many pushes each has.
    any_push: HashMap<LocalId, usize>,
}

fn kept(p: &Program, blocks: &[&Block]) -> Kept {
    // The lists named by a `let` with a list written out, and their length.
    let mut made: HashMap<LocalId, usize> = HashMap::default();
    let mut made_in: HashMap<LocalId, *const Block> = HashMap::default();
    let mut copies: HashMap<LocalId, LocalId> = HashMap::default();
    for &b in blocks {
        for st in &b.stmts {
            if let TStmt::Let { local, value, .. } = st {
                match &p.expr(*value).kind {
                    TExprKind::NewList(items) => {
                        made.insert(*local, items.len());
                        made_in.insert(*local, b as *const Block);
                    }
                    TExprKind::Local(l) if p.locals[*local as usize].made == Made::Copy(*l) => {
                        copies.insert(*local, *l);
                    }
                    _ => {}
                }
            }
        }
    }
    let root = |l: LocalId| copies.get(&l).copied().unwrap_or(l);
    // The program's expressions: the optimizer leaves some it replaced in
    // the list, which no code reaches.
    let mut live: Vec<TExprId> = Vec::new();
    p.each_expr_of_code(&mut |x| live.push(x));
    for st in &p.structs {
        for (_, _, d) in &st.fields {
            if let Some(d) = d {
                p.each_expr(*d, &mut |x| live.push(x));
            }
        }
    }
    live.sort_unstable();
    live.dedup();
    // The places a list's name may stand.
    let mut fine: crate::fast::HashSet<TExprId> = crate::fast::HashSet::default();
    for x in live.iter().map(|&e| p.expr(e)) {
        match &x.kind {
            TExprKind::ListIndex(l, _) | TExprKind::ListLen(l) | TExprKind::Push(l, _) => {
                fine.insert(*l);
            }
            _ => {}
        }
    }
    for &b in blocks {
        for st in &b.stmts {
            match st {
                TStmt::Each { list, .. } => {
                    fine.insert(*list);
                }
                TStmt::Assign {
                    place: Place::ListIndex(l, _),
                    ..
                } => {
                    fine.insert(*l);
                }
                TStmt::Let { local, value, .. } if copies.contains_key(local) => {
                    fine.insert(*value);
                }
                _ => {}
            }
        }
    }
    let mut bad = crate::fast::HashSet::default();
    for &e in &live {
        if let TExprKind::Local(l) = p.expr(e).kind
            && made.contains_key(&root(l))
            && !fine.contains(&e)
        {
            bad.insert(root(l));
        }
    }
    // Any setting of the name itself, `towers = []`, counts against it too.
    for &b in blocks {
        for st in &b.stmts {
            if let TStmt::Assign {
                place: Place::Local(l),
                ..
            } = st
            {
                bad.insert(root(*l));
            }
        }
    }
    let steady: Vec<LocalId> = made.keys().copied().filter(|l| !bad.contains(l)).collect();
    let mut any_push: HashMap<LocalId, usize> = HashMap::default();
    for x in live.iter().map(|&e| p.expr(e)) {
        if let TExprKind::Push(l, _) = &x.kind
            && let TExprKind::Local(n) = p.expr(*l).kind
        {
            *any_push.entry(root(n)).or_default() += 1;
        }
    }
    Kept {
        made,
        made_in,
        copies,
        steady,
        any_push,
    }
}

fn fixed(k: &Kept) -> HashMap<LocalId, usize> {
    let mut out: HashMap<LocalId, usize> = k
        .steady
        .iter()
        .filter(|l| !k.any_push.contains_key(l))
        .map(|l| (*l, k.made[l]))
        .collect();
    for (&c, l) in &k.copies {
        if let Some(&n) = out.get(l) {
            out.insert(c, n);
        }
    }
    out
}

/// Whether working out `e` calls anything, which could read a list between
/// two pushes.
fn calls(p: &Program, e: TExprId) -> bool {
    let mut found = false;
    p.each_expr(e, &mut |x| {
        if matches!(
            p.expr(x).kind,
            TExprKind::Call(..)
                | TExprKind::Method(..)
                | TExprKind::Static(..)
                | TExprKind::NewInstance(..)
                | TExprKind::Closure { .. }
        ) {
            found = true;
        }
    });
    found
}

/// The places of steady lists a statement reads or sets every time it runs
/// to its end, as `(list, index)` names: not those behind `and`, `or`, `??`
/// or a branch.
pub fn tested_by(p: &Program, steady: &HashMap<LocalId, u32>, st: &TStmt) -> Vec<(u32, LocalId)> {
    fn expr(
        p: &Program,
        steady: &HashMap<LocalId, u32>,
        e: TExprId,
        out: &mut Vec<(u32, LocalId)>,
    ) {
        match &p.expr(e).kind {
            TExprKind::Binary(BinOp::And | BinOp::Or, a, _)
            | TExprKind::Coalesce(a, _)
            | TExprKind::OrElse(a, _) => {
                expr(p, steady, *a, out);
                return;
            }
            TExprKind::If { cond, .. } => {
                expr(p, steady, *cond, out);
                return;
            }
            TExprKind::Match { scrutinee, .. } => {
                expr(p, steady, *scrutinee, out);
                return;
            }
            TExprKind::Closure { .. } => return,
            TExprKind::ListIndex(l, i) => {
                if let Some(k) = place(p, steady, *l, *i) {
                    out.push(k);
                }
            }
            _ => {}
        }
        for c in p.children(e) {
            expr(p, steady, c, out);
        }
    }
    let mut out = Vec::new();
    match st {
        TStmt::Assign {
            place: Place::ListIndex(l, i),
            ..
        } => {
            if let Some(k) = place(p, steady, *l, *i) {
                out.push(k);
            }
            for e in stmt_roots(st) {
                expr(p, steady, e, &mut out);
            }
        }
        TStmt::Let { .. } | TStmt::Expr { .. } | TStmt::Assign { .. } => {
            for e in stmt_roots(st) {
                expr(p, steady, e, &mut out);
            }
        }
        _ => {}
    }
    out
}

/// A steady list's place at an index named by a name that never changes.
pub fn place(
    p: &Program,
    steady: &HashMap<LocalId, u32>,
    l: TExprId,
    i: TExprId,
) -> Option<(u32, LocalId)> {
    let TExprKind::Local(l) = p.expr(l).kind else {
        return None;
    };
    let TExprKind::Local(i) = p.expr(i).kind else {
        return None;
    };
    let g = *steady.get(&l)?;
    if p.locals[i as usize].mutable {
        return None;
    }
    Some((g, i))
}

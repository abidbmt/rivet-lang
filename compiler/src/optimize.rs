//! The optimizer: typed program in, typed program out, with the same behaviour.
//!
//! Hard limit 1 in plan.md: an optimization may make a game faster or smaller,
//! never different. The same results, the same order of effects, the same
//! mistakes caught. Every test runs at every level and must print the same.
//!
//! Each pass is a function from `Program` to `Program` (or edits it in place),
//! so passes can be added, reordered and tested alone.

use crate::storage::Storage;
use crate::typed::*;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Level {
    /// No optimization: the Luau follows the Rivet line for line.
    O0,
    /// The default: small functions written in place ([`crate::inline`]),
    /// constants folded, unread `let`s dropped, reads shared
    /// ([`crate::share`]), checks that never fire left out
    /// ([`crate::proofs`]), and values laid out for speed
    /// ([`crate::storage`]).
    O1,
}

impl Level {
    pub const ALL: [Level; 2] = [Level::O0, Level::O1];

    pub fn name(self) -> &'static str {
        match self {
            Level::O0 => "-O0",
            Level::O1 => "-O1",
        }
    }

    pub fn parse(s: &str) -> Option<Level> {
        match s {
            "-O0" => Some(Level::O0),
            "-O1" => Some(Level::O1),
            _ => None,
        }
    }
}

/// The program at this level, and where it keeps its values: one list per
/// field, enum values in their struct's fields. `-O0` keeps a table each, so
/// the tests compare the two.
pub fn optimize(program: Program, level: Level) -> (Program, Storage) {
    let mut p = program;
    crate::changes::value_first(&mut p);
    p.name_apart();
    match level {
        Level::O0 => (p, Storage::default()),
        Level::O1 => {
            if !p.counted {
                crate::inline::small_functions(&mut p);
            }
            fold_constants(&mut p);
            remove_unused_lets(&mut p);
            crate::share::share_reads(&mut p);
            let effects = crate::proofs::prove(&mut p);
            let storage = crate::storage::storage(&p, effects);
            (p, storage)
        }
    }
}

/// Every block of the program: the top level and each function's body, and
/// the blocks inside them, outermost first.
pub(crate) fn blocks(p: &Program) -> Vec<&Block> {
    fn walk<'a>(p: &'a Program, b: &'a Block, out: &mut Vec<&'a Block>) {
        out.push(b);
        for s in &b.stmts {
            match s {
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. }
                | TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } => walk(p, body, out),
                TStmt::Fn { f, .. } => walk(p, &p.fns[*f as usize].body, out),
                TStmt::Let { .. } | TStmt::Expr { .. } | TStmt::Assign { .. } => {}
            }
        }
        // Blocks inside expressions: `if`, `match`, function values.
        let mut exprs = Vec::new();
        for s in &b.stmts {
            stmt_exprs(s, &mut exprs);
        }
        exprs.extend(b.tail);
        let mut i = 0;
        while i < exprs.len() {
            let e = exprs[i];
            i += 1;
            for inner in p.inner_blocks(e) {
                walk(p, inner, out);
            }
            if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
                for arm in arms {
                    for pat in &arm.pats {
                        if let Pattern::Value(v) = pat {
                            exprs.push(*v);
                        }
                    }
                    exprs.extend(arm.guard);
                }
            }
            exprs.extend(p.children(e));
        }
    }
    let mut out = Vec::new();
    walk(p, &p.body, &mut out);
    out
}

/// The expressions a statement holds directly.
fn stmt_exprs(s: &TStmt, out: &mut Vec<TExprId>) {
    match s {
        TStmt::Let { value, .. } => out.push(*value),
        TStmt::Expr { expr, .. } => out.push(*expr),
        TStmt::Assign { place, value, .. } => {
            match place {
                Place::Local(_) => {}
                Place::Field(o, _) => out.push(*o),
                Place::Index(o, k) | Place::ListIndex(o, k) => out.extend([*o, *k]),
            }
            out.push(*value);
        }
        TStmt::While { cond, .. } => out.push(*cond),
        TStmt::Range { from, to, .. } => out.extend([*from, *to]),
        TStmt::Each { list, .. } => out.push(*list),
        TStmt::On { signal, until, .. } => out.extend(std::iter::once(*signal).chain(*until)),
        TStmt::After { delay, until, .. } => out.extend(std::iter::once(*delay).chain(*until)),
        TStmt::Spawn { until, .. } => out.extend(*until),
        TStmt::Fn { .. } | TStmt::Client { .. } | TStmt::Defer { .. } => {}
    }
}

/// Every expression the program runs, each once, children before parents.
fn reachable(p: &Program) -> Vec<TExprId> {
    let mut roots = Vec::new();
    for b in blocks(p) {
        for s in &b.stmts {
            stmt_exprs(s, &mut roots);
        }
        roots.extend(b.tail);
    }
    let mut seen = vec![false; p.exprs.len()];
    let mut out = Vec::new();
    fn visit(p: &Program, e: TExprId, seen: &mut [bool], out: &mut Vec<TExprId>) {
        if std::mem::replace(&mut seen[e as usize], true) {
            return;
        }
        for c in p.children(e) {
            visit(p, c, seen, out);
        }
        // A `match`'s guards and values run too, though no block holds them.
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for arm in arms {
                for pat in &arm.pats {
                    if let Pattern::Value(v) = pat {
                        visit(p, *v, seen, out);
                    }
                }
                if let Some(g) = arm.guard {
                    visit(p, g, seen, out);
                }
            }
        }
        out.push(e);
    }
    for r in roots {
        visit(p, r, &mut seen, &mut out);
    }
    out
}

/// Works out arithmetic on constants at compile time, and puts a `let`'s
/// value in place of its name where that value is a constant.
///
/// A fold that would give NaN or an infinity is left for run time, so the
/// value's bits, and how it prints, stay exactly what Luau gives. Only `+ - *
/// / //` and minus are folded: Rust and Luau give the same bits for those.
fn fold_constants(p: &mut Program) {
    // The value of each `let`, which never changes.
    let mut let_value: Vec<Option<TExprId>> = vec![None; p.locals.len()];
    for b in blocks(p) {
        for s in &b.stmts {
            if let TStmt::Let { local, value, .. } = s
                && !p.locals[*local as usize].mutable
            {
                let_value[*local as usize] = Some(*value);
            }
        }
    }
    let mut done = vec![false; p.exprs.len()];
    for e in reachable(p) {
        fold(p, e, &let_value, &mut done);
    }
}

fn fold(p: &mut Program, e: TExprId, let_value: &[Option<TExprId>], done: &mut [bool]) {
    if std::mem::replace(&mut done[e as usize], true) {
        return;
    }
    for c in p.children(e) {
        fold(p, c, let_value, done);
    }
    let folded = match &p.exprs[e as usize].kind {
        TExprKind::Local(l) => match let_value[*l as usize] {
            Some(v) => {
                fold(p, v, let_value, done);
                match &p.exprs[v as usize].kind {
                    k @ (TExprKind::Number(_) | TExprKind::String(_) | TExprKind::Bool(_)) => {
                        Some(k.clone())
                    }
                    _ => None,
                }
            }
            None => None,
        },
        TExprKind::Neg(a) => match p.exprs[*a as usize].kind {
            // An int has no `-0` of its own (`-n` is written `0 - n`).
            TExprKind::Number(n) if n == 0.0 && p.exprs[e as usize].ty == crate::types::INT => {
                finite(0.0)
            }
            TExprKind::Number(n) => finite(-n),
            _ => None,
        },
        TExprKind::Binary(op, a, b) => {
            match (&p.exprs[*a as usize].kind, &p.exprs[*b as usize].kind) {
                (TExprKind::Number(x), TExprKind::Number(y)) => match op {
                    BinOp::Add => finite(x + y),
                    BinOp::Sub => finite(x - y),
                    BinOp::Mul => finite(x * y),
                    BinOp::Div => finite(x / y),
                    // Luau's `//` is `floor(a / b)`, bit for bit
                    // (VM/src/lnumutils.h, luai_numidiv); by 0 it stops or
                    // gives an infinity, which is left for run time.
                    BinOp::FloorDiv if *y != 0.0 => finite((x / y).floor()),
                    _ => None,
                },
                (TExprKind::String(x), TExprKind::String(y)) if *op == BinOp::Join => {
                    Some(TExprKind::String(format!("{x}{y}")))
                }
                _ => None,
            }
        }
        _ => None,
    };
    if let Some(kind) = folded {
        p.exprs[e as usize].kind = kind;
    }
}

fn finite(n: f64) -> Option<TExprKind> {
    n.is_finite().then_some(TExprKind::Number(n))
}

/// Drops a `let` whose name is never read and whose value does nothing else.
/// Runs until nothing more drops, so a `let` read only by a dropped `let` is
/// dropped too.
fn remove_unused_lets(p: &mut Program) {
    loop {
        let mut read = vec![false; p.locals.len()];
        for e in reachable(p) {
            if let TExprKind::Local(l) = p.exprs[e as usize].kind {
                read[l as usize] = true;
            }
        }
        let mut dropped = false;
        let keep = |p: &Program, s: &TStmt| match s {
            TStmt::Let { local, value, .. } => {
                read[*local as usize] || p.locals[*local as usize].mutable || p.has_effects(*value)
            }
            _ => true,
        };
        let mut body = std::mem::take(&mut p.body);
        dropped |= retain_block(p, &mut body, &keep);
        p.body = body;
        for f in 0..p.fns.len() {
            let mut body = std::mem::take(&mut p.fns[f].body);
            dropped |= retain_block(p, &mut body, &keep);
            p.fns[f].body = body;
        }
        if !dropped {
            break;
        }
    }
}

/// Keeps the statements `keep` says to, in this block and the statement
/// blocks inside it. Whether any was dropped.
fn retain_block(p: &mut Program, b: &mut Block, keep: &dyn Fn(&Program, &TStmt) -> bool) -> bool {
    let before = b.stmts.len();
    b.stmts.retain(|s| keep(p, s));
    let mut dropped = b.stmts.len() != before;
    for s in &mut b.stmts {
        match s {
            TStmt::While { body, .. }
            | TStmt::Range { body, .. }
            | TStmt::Each { body, .. }
            | TStmt::On { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. }
            | TStmt::Client { body, .. }
            | TStmt::Defer { body, .. } => dropped |= retain_block(p, body, keep),
            _ => {}
        }
    }
    dropped
}

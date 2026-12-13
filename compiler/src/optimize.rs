//! The optimizer: typed program in, typed program out, with the same behaviour.
//!
//! Hard limit 1 in plan.md: an optimization may make a game faster or smaller,
//! never different. The same results, the same order of effects, the same
//! mistakes caught. Every test runs at every level and must print the same.
//!
//! Each pass is a function from `Program` to `Program` (or edits it in place),
//! so passes can be added, reordered and tested alone.

use crate::typed::*;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Level {
    /// No optimization: the Luau follows the Rivet line for line.
    O0,
    /// The default.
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

pub fn optimize(program: Program, level: Level) -> Program {
    match level {
        Level::O0 => program,
        Level::O1 => {
            let mut p = program;
            fold_constants(&mut p);
            remove_unused_lets(&mut p);
            p
        }
    }
}

/// Works out arithmetic on constants at compile time, and puts a `let`'s
/// value in place of its name where that value is a constant.
///
/// A fold that would give NaN or an infinity is left for run time, so the
/// value's bits, and how it prints, stay exactly what Luau gives.
fn fold_constants(p: &mut Program) {
    let mut constant: Vec<Option<TExprKind>> = vec![None; p.locals.len()];
    // Children are always added before their parents, so walking the array in
    // order folds every child first. Statements come in source order, so a
    // `let`'s value is folded before any use of its name.
    let mut next = 0usize;
    for si in 0..p.stmts.len() {
        let root = match &p.stmts[si] {
            TStmt::Let { value, .. } => *value,
            TStmt::Expr { expr, .. } => *expr,
        } as usize;
        for i in next..=root {
            let folded = match &p.exprs[i].kind {
                TExprKind::Local(l) => constant[*l as usize].clone(),
                TExprKind::Neg(a) => match p.exprs[*a as usize].kind {
                    TExprKind::Number(n) => finite(-n),
                    _ => None,
                },
                TExprKind::Binary(op, a, b) => {
                    match (&p.exprs[*a as usize].kind, &p.exprs[*b as usize].kind) {
                        (TExprKind::Number(x), TExprKind::Number(y)) => finite(match op {
                            BinOp::Add => x + y,
                            BinOp::Sub => x - y,
                            BinOp::Mul => x * y,
                            BinOp::Div => x / y,
                        }),
                        _ => None,
                    }
                }
                _ => None,
            };
            if let Some(kind) = folded {
                p.exprs[i].kind = kind;
            }
        }
        next = root + 1;
        if let TStmt::Let { local, value, .. } = &p.stmts[si]
            && let k @ (TExprKind::Number(_) | TExprKind::String(_)) =
                &p.exprs[*value as usize].kind
        {
            constant[*local as usize] = Some(k.clone());
        }
    }
}

fn finite(n: f64) -> Option<TExprKind> {
    n.is_finite().then_some(TExprKind::Number(n))
}

/// Drops a `let` whose name is never read and whose value does nothing else.
/// Walks backwards, so a `let` read only by a dropped `let` is dropped too.
fn remove_unused_lets(p: &mut Program) {
    fn mark(p: &Program, e: TExprId, used: &mut [bool]) {
        match &p.expr(e).kind {
            TExprKind::Local(l) => used[*l as usize] = true,
            TExprKind::Binary(_, a, b) => {
                mark(p, *a, used);
                mark(p, *b, used);
            }
            TExprKind::Neg(a) => mark(p, *a, used),
            TExprKind::Call(_, args) => args.iter().for_each(|&a| mark(p, a, used)),
            _ => {}
        }
    }
    let mut used = vec![false; p.locals.len()];
    let mut keep = vec![true; p.stmts.len()];
    for (i, s) in p.stmts.iter().enumerate().rev() {
        match s {
            TStmt::Let { local, value, .. } => {
                if used[*local as usize] || p.has_effects(*value) {
                    mark(p, *value, &mut used);
                } else {
                    keep[i] = false;
                }
            }
            TStmt::Expr { expr, .. } => mark(p, *expr, &mut used),
        }
    }
    let mut i = 0;
    p.stmts.retain(|_| {
        i += 1;
        keep[i - 1]
    });
}

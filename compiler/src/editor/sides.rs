//! Where each line runs: on the server, on each player's client, or on
//! both. The checker keeps a name off the wrong side (`check.rs`, `sides`);
//! this says which side a plain `fn` came to run on, by the same walk, for
//! the mark each editor shows in its margin.

use std::collections::HashMap;

use super::analysis::Analysis;
use crate::source::Span;
use crate::syntax::tree::{CaseMember, DeclKind, Member, StmtKind, Tree};
use crate::typed::{FnId, LocalId, Program, Remote, Side, TExprId, TExprKind, TStmt};

/// A piece of a file that runs, and where.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Mark {
    /// From its first word to its last.
    pub span: Span,
    pub side: Side,
}

/// Where each function runs, by index: on the server, on each client. The
/// checker works out the clients' half too, but only for a program with no
/// mistakes, and an editor asks while there are some.
pub fn reach(p: &Program) -> Vec<[bool; 2]> {
    let less = crate::on_client::left_out(p);
    let runs = [p, less.as_ref().unwrap_or(p)];
    let mut seen = vec![[false, false]; p.fns.len()];
    let mut exprs: Vec<(usize, TExprId)> = Vec::new();
    // What each plain value both sides have is worked out from: a client
    // that reads one works it out for itself.
    let mut shared: HashMap<LocalId, TExprId> = HashMap::new();
    for s in &p.body.stmts {
        let side = match s {
            TStmt::Client { .. } => 1,
            TStmt::Fn { f, .. } => {
                let func = &p.fns[*f as usize];
                let side = match func.side {
                    Side::Server => 0,
                    Side::Client => 1,
                    Side::Both => continue,
                };
                seen[*f as usize][side] = true;
                let body = &runs[side].fns[*f as usize].body;
                runs[side].each_expr_in_block(body, &mut |e| exprs.push((side, e)));
                continue;
            }
            TStmt::Let { local, value, .. } => match p.locals[*local as usize].side {
                Side::Client => 1,
                Side::Server => 0,
                Side::Both => {
                    shared.insert(*local, *value);
                    0
                }
            },
            _ => 0,
        };
        runs[side].each_expr_in_stmt(s, &mut |e| exprs.push((side, e)));
    }
    // What those lines call, and what that calls in turn.
    while let Some((side, e)) = exprs.pop() {
        match runs[side].expr(e).kind {
            TExprKind::Fn(f) => {
                let func = &p.fns[f as usize];
                if func.side == Side::Both
                    && func.remote == Remote::No
                    && !std::mem::replace(&mut seen[f as usize][side], true)
                {
                    let body = &runs[side].fns[f as usize].body;
                    runs[side].each_expr_in_block(body, &mut |e| exprs.push((side, e)));
                }
            }
            TExprKind::Local(l) if side == 1 => {
                if let Some(value) = shared.remove(&l) {
                    runs[1].each_expr(value, &mut |e| exprs.push((1, e)));
                }
            }
            _ => {}
        }
    }
    seen
}

/// Where a function runs, or `None` when the game never runs it.
pub fn side_of(reach: &[[bool; 2]], f: FnId) -> Option<Side> {
    match reach.get(f as usize)? {
        [true, true] => Some(Side::Both),
        [true, false] => Some(Side::Server),
        [false, true] => Some(Side::Client),
        _ => None,
    }
}

/// Each piece of the program that runs, in order. A struct, an enum, a
/// `use` and a plain value, which both sides have, run nowhere, and a `fn`
/// nothing calls has no mark.
pub fn marks(a: &Analysis) -> Vec<Mark> {
    let p = &a.program;
    let reach = reach(p);
    let fns: HashMap<u32, FnId> = p
        .fns
        .iter()
        .enumerate()
        .map(|(i, f)| (f.span.start, i as FnId))
        .collect();
    let mut out = Vec::new();
    // The top level's own lines and `client` blocks.
    for s in &p.body.stmts {
        let side = match s {
            TStmt::Fn { .. } => continue,
            TStmt::Client { .. } => Side::Client,
            TStmt::Let { local, .. } => match p.locals[*local as usize].side {
                Side::Both => continue,
                side => side,
            },
            _ => Side::Server,
        };
        let span = s.span();
        out.push(Mark { span, side });
    }
    let mut mark = |name: Span, span: Span| {
        if let Some(&f) = fns.get(&name.start)
            && !p.fns[f as usize].event
            && let Some(side) = side_of(&reach, f)
        {
            out.push(Mark { span, side });
        }
    };
    for (name, span) in declared(&a.tree) {
        mark(name, span);
    }
    out.sort_by_key(|m| (m.span.start, std::cmp::Reverse(m.span.end)));
    out.dedup_by_key(|m| m.span.start);
    out
}

/// Every function the files declare at their top level or in a struct, enum,
/// trait or `impl`: its name, and all of it.
pub fn declared(tree: &Tree) -> Vec<(Span, Span)> {
    let mut out = Vec::new();
    let mut method = |m: &crate::syntax::tree::Method| {
        if let Some(body) = &m.f.body {
            let start = m.mods.first().map_or(m.f.name.span.start, |w| w.span.start);
            let span = Span {
                start,
                end: body.span.end,
            };
            out.push((m.f.name.span, span));
        }
    };
    let mut fns = Vec::new();
    for &s in &tree.top {
        let s = tree.stmt(s);
        let StmtKind::Decl { decl, .. } = &s.kind else {
            continue;
        };
        match decl {
            DeclKind::Fn(f) => fns.push((f.name.span, s.span)),
            DeclKind::Struct { members, .. } => {
                for m in members {
                    if let Member::Method(m) = m {
                        method(m);
                    }
                }
            }
            DeclKind::Enum { members, .. } => {
                for m in members {
                    if let CaseMember::Method(m) = m {
                        method(m);
                    }
                }
            }
            DeclKind::Trait { methods, .. } | DeclKind::Impl { methods, .. } => {
                methods.iter().for_each(&mut method);
            }
            _ => {}
        }
    }
    out.extend(fns);
    out
}

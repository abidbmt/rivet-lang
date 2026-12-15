//! A function's opening checks, read where it is called. When its first
//! lines are `if test { error("...") }` on its own values, and a call
//! writes those values out, the test is worked out at the call: a call that
//! would surely stop is an error there, with the function's own message.
//! `every(0)` is one, from the prelude's `every`, so a check written in the
//! framework reads as the compiler's own.
//!
//! Only what is written is known: a number, a string, `true` or `false`,
//! `-` before a number. A test that reads anything else, or a value the
//! call doesn't write out, says nothing.

use std::collections::HashMap;

use crate::diag::Diagnostic;
use crate::source::Span;
use crate::typed::*;

#[derive(Clone, PartialEq)]
enum Value {
    Number(f64),
    String(String),
    Bool(bool),
}

pub fn check(p: &Program) -> Vec<Diagnostic> {
    let mut out = Vec::new();
    for e in &p.exprs {
        let TExprKind::Call(callee, args) = &e.kind else {
            continue;
        };
        let TExprKind::Fn(id) = p.expr(*callee).kind else {
            continue;
        };
        let f = &p.fns[id as usize];
        let mut known = HashMap::new();
        let mut at = HashMap::new();
        for (&param, &arg) in f.params.iter().zip(args) {
            if let Some(v) = written(p, arg) {
                known.insert(param, v);
                at.insert(param, p.expr(arg).span);
            }
        }
        if known.is_empty() {
            continue;
        }
        for s in &f.body.stmts {
            let Some((test, message)) = opening(p, s) else {
                break;
            };
            if value(p, test, &known) != Some(Value::Bool(true)) {
                continue;
            }
            let Some(text) = text(p, message, &known) else {
                break;
            };
            let span = first_read(p, test, &at).unwrap_or(e.span);
            out.push(Diagnostic::new(span, text).coded("values").help(format!(
                "`{}` checks this before it starts, and stops",
                f.name
            )));
            break;
        }
    }
    out
}

/// A value written out at the call.
fn written(p: &Program, e: TExprId) -> Option<Value> {
    match &p.expr(e).kind {
        TExprKind::Number(n) => Some(Value::Number(*n)),
        TExprKind::String(s) => Some(Value::String(s.clone())),
        TExprKind::Bool(b) => Some(Value::Bool(*b)),
        TExprKind::Neg(a) => match p.expr(*a).kind {
            TExprKind::Number(n) => Some(Value::Number(-n)),
            _ => None,
        },
        _ => None,
    }
}

/// `if test { error(message) }`, with no `else`: an opening check.
fn opening(p: &Program, s: &TStmt) -> Option<(TExprId, TExprId)> {
    let TStmt::Expr { expr, .. } = s else {
        return None;
    };
    let TExprKind::If {
        cond,
        bind: None,
        then,
        els: None,
    } = &p.expr(*expr).kind
    else {
        return None;
    };
    let [TStmt::Expr { expr: stop, .. }] = then.stmts.as_slice() else {
        return None;
    };
    if then.tail.is_some() {
        return None;
    }
    match &p.expr(*stop).kind {
        TExprKind::Builtin(Builtin::Error, args) if args.len() == 1 => Some((*cond, args[0])),
        _ => None,
    }
}

/// What a test or a part of one is, when every value it reads is known.
fn value(p: &Program, e: TExprId, known: &HashMap<LocalId, Value>) -> Option<Value> {
    use Value::*;
    Some(match &p.expr(e).kind {
        TExprKind::Local(l) => known.get(l)?.clone(),
        TExprKind::Not(a) => match value(p, *a, known)? {
            Bool(b) => Bool(!b),
            _ => return None,
        },
        TExprKind::Neg(a) => match value(p, *a, known)? {
            Number(n) => Number(-n),
            _ => return None,
        },
        TExprKind::Binary(op, a, b) => {
            let (a, b) = (value(p, *a, known)?, value(p, *b, known)?);
            match (op, a, b) {
                (BinOp::And, Bool(a), Bool(b)) => Bool(a && b),
                (BinOp::Or, Bool(a), Bool(b)) => Bool(a || b),
                (BinOp::Eq, a, b) => Bool(a == b),
                (BinOp::Ne, a, b) => Bool(a != b),
                (BinOp::Lt, Number(a), Number(b)) => Bool(a < b),
                (BinOp::Le, Number(a), Number(b)) => Bool(a <= b),
                (BinOp::Gt, Number(a), Number(b)) => Bool(a > b),
                (BinOp::Ge, Number(a), Number(b)) => Bool(a >= b),
                _ => return None,
            }
        }
        _ => written(p, e)?,
    })
}

/// The message, with each value it shows known.
fn text(p: &Program, e: TExprId, known: &HashMap<LocalId, Value>) -> Option<String> {
    let show = |v: Value| match v {
        Value::Number(n) => crate::luau::number(n),
        Value::String(s) => s,
        Value::Bool(b) => b.to_string(),
    };
    match &p.expr(e).kind {
        TExprKind::String(s) => Some(s.clone()),
        TExprKind::Interp(pieces) => {
            let mut out = String::new();
            for piece in pieces {
                match piece {
                    Piece::Text(t) => out.push_str(t),
                    Piece::Value(v) => out.push_str(&show(value(p, *v, known)?)),
                }
            }
            Some(out)
        }
        _ => None,
    }
}

/// Where the call writes the first value the test reads.
fn first_read(p: &Program, e: TExprId, at: &HashMap<LocalId, Span>) -> Option<Span> {
    match &p.expr(e).kind {
        TExprKind::Local(l) => at.get(l).copied(),
        TExprKind::Not(a) | TExprKind::Neg(a) => first_read(p, *a, at),
        TExprKind::Binary(_, a, b) => first_read(p, *a, at).or_else(|| first_read(p, *b, at)),
        _ => None,
    }
}

//! A list asked by a word that makes or finds more than is wanted: `any`,
//! `count`, `first` and `len` say what `find(...) != nil`,
//! `filter(...).len()` and `find(|_| true)` were written for.

use super::{Lint, Linter};
use crate::diag::{Diagnostic, Fix};
use crate::source::Span;
use crate::typed::*;

/// What is asked of a count or of an item: whether there is one, or none.
enum Asked {
    Some,
    None,
}

impl Linter<'_> {
    pub(super) fn list_words(&mut self, e: TExprId) {
        let p = self.p;
        let x = p.expr(e);
        let (text, inner) = match &x.kind {
            TExprKind::Binary(op, a, b) => {
                let Some((of, asked)) = asked(p, *op, *a, *b) else {
                    return;
                };
                let Some((list, f, word)) = list_fn(p, of) else {
                    return;
                };
                let (Some(l), Some(test)) = (self.of(list), self.of(f)) else {
                    return;
                };
                let always = always(p, f);
                if word == ListFn::Find && !always || matches!(word, ListFn::Filter | ListFn::Count)
                {
                    let not = if matches!(asked, Asked::None) {
                        "not "
                    } else {
                        ""
                    };
                    (format!("{not}{l}.any({test})"), of)
                } else if word == ListFn::Find {
                    let sign = if matches!(asked, Asked::None) {
                        "=="
                    } else {
                        ">"
                    };
                    (format!("{l}.len() {sign} 0"), of)
                } else {
                    return;
                }
            }
            TExprKind::ListLen(of) => {
                let Some((list, f, ListFn::Filter)) = list_fn(p, *of) else {
                    return;
                };
                let (Some(l), Some(test)) = (self.of(list), self.of(f)) else {
                    return;
                };
                (format!("{l}.count({test})"), *of)
            }
            // What `first()` is, but for its own function, which isn't in
            // the code.
            TExprKind::ListFn(ListFn::Find, list, f) if always(p, *f) => {
                let Some(l) = self.of(*list) else {
                    return;
                };
                if p.expr(*f).span == x.span {
                    return;
                }
                (format!("{l}.first()"), e)
            }
            _ => return,
        };
        // A `find` under a `!= nil` is told of with it.
        if !self.asked.insert(e) || self.text(x.span).contains("--") {
            return;
        }
        self.asked.insert(inner);
        if let TExprKind::Binary(_, a, _) = x.kind {
            self.asked.insert(a);
        }
        let short = if text.contains('\n') {
            format!("{} ...", text.lines().next().unwrap_or("").trim_end())
        } else {
            text.clone()
        };
        let fix = Fix::Replace {
            title: format!("Write `{short}`"),
            span: x.span,
            text,
        };
        let what = format!("a list has a word for this: `{short}`");
        self.out
            .push(Diagnostic::warning(Lint::ListWord, x.span, what).sure(fix));
    }

    fn of(&self, e: TExprId) -> Option<String> {
        let Span { start, end } = self.p.expr(e).span;
        (start < end).then(|| self.text(self.p.expr(e).span).to_string())
    }
}

/// `x != nil`, `x == nil`, and `xs.len()` compared with 0 or 1.
fn asked(p: &Program, op: BinOp, a: TExprId, b: TExprId) -> Option<(TExprId, Asked)> {
    match (&p.expr(a).kind, &p.expr(b).kind) {
        (TExprKind::ListFn(ListFn::Find, ..), TExprKind::Nil) => match op {
            BinOp::Ne => Some((a, Asked::Some)),
            BinOp::Eq => Some((a, Asked::None)),
            _ => None,
        },
        (x, &TExprKind::Number(n)) => {
            let of = match x {
                TExprKind::ListLen(l) => *l,
                TExprKind::ListFn(ListFn::Count, ..) => a,
                _ => return None,
            };
            match (op, n as i64) {
                (BinOp::Gt | BinOp::Ne, 0) | (BinOp::Ge, 1) => Some((of, Asked::Some)),
                (BinOp::Eq | BinOp::Le, 0) | (BinOp::Lt, 1) => Some((of, Asked::None)),
                _ => None,
            }
        }
        _ => None,
    }
}

fn list_fn(p: &Program, e: TExprId) -> Option<(TExprId, TExprId, ListFn)> {
    match p.expr(e).kind {
        TExprKind::ListFn(which, l, f) => Some((l, f, which)),
        _ => None,
    }
}

/// `|_| true`: every item fits.
fn always(p: &Program, f: TExprId) -> bool {
    match &p.expr(f).kind {
        TExprKind::Closure { body, .. } => {
            body.stmts.is_empty()
                && body
                    .tail
                    .is_some_and(|t| matches!(p.expr(t).kind, TExprKind::Bool(true)))
        }
        _ => false,
    }
}

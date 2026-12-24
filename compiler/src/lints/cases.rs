//! A `match` that asks for one case alone: `is .Down` asks which case it is,
//! and `if let Down(until) = man.doing` takes what the case holds.

use super::{Lint, Linter};
use crate::diag::{Diagnostic, Fix};
use crate::source::Span;
use crate::syntax::tree::{self, ExprId, ExprKind, PatKind, StmtKind};
use crate::typed::*;
use crate::types::Ty;

impl Linter<'_> {
    pub(super) fn one_case(&mut self, m: TExprId, tm: ExprId) {
        let ExprKind::Match { scrutinee, arms } = &self.tree.expr(tm).kind else {
            return;
        };
        let [one, rest] = arms.as_slice() else {
            return;
        };
        if one.pats.len() != 1 || one.guard.is_some() || rest.guard.is_some() {
            return;
        }
        let TExprKind::Match { scrutinee: of, .. } = self.p.expr(m).kind else {
            return;
        };
        let ty = self.p.types.get(self.p.expr(of).ty).clone();
        let (pat, body) = match rest.pats.as_slice() {
            [q] if self.blank(*q) => (one.pats[0], one.body),
            // `Ok(_) => {}` is the rest of a Result, before or after.
            [q] if matches!(ty, Ty::Result(..)) => {
                if self.empty(rest.body) && self.takes_nothing(*q) {
                    (one.pats[0], one.body)
                } else if self.empty(one.body) && self.takes_nothing(one.pats[0]) {
                    (*q, rest.body)
                } else {
                    return;
                }
            }
            _ => return,
        };
        let asks = |c: &str, not: bool| {
            let has_data = matches!(ty, Ty::OwnEnum(e, _) if self.p.enums[e as usize].has_data());
            let op = match (has_data, not) {
                (true, false) => "is",
                (true, true) => "is not",
                (false, false) => "==",
                (false, true) => "!=",
            };
            format!("{} {op} .{c}", self.operand(*scrutinee))
        };
        let case = match (&ty, self.takes_nothing(pat)) {
            (Ty::OwnEnum(..) | Ty::Enum(_), true) => self.case_of(pat),
            _ => None,
        };
        let span = self.tree.expr(tm).span;
        // `match x { Down => true, _ => false }`.
        if let (Some(yes), Some(no)) = (self.says(one.body), self.says(rest.body)) {
            let Some(case) = case.filter(|_| yes != no) else {
                return;
            };
            let text = asks(&case, no);
            self.one_case_warn(
                span,
                format!("this `match` only asks which case it is: `{text}`"),
                text,
            );
            return;
        }
        if !self.empty(if body == one.body {
            rest.body
        } else {
            one.body
        }) || self.empty(body)
        {
            return;
        }
        let head = match case {
            Some(case) => format!("if {}", asks(&case, false)),
            None if matches!(ty, Ty::OwnEnum(..) | Ty::Result(..)) && !self.takes_nothing(pat) => {
                let pat = self.text(self.tree.pat(pat).span);
                format!(
                    "if let {pat} = {}",
                    self.text(self.tree.expr(*scrutinee).span)
                )
            }
            None => return,
        };
        let at = self.tree.stmt(body).span;
        // The body stands a step further left than it did in the arm.
        let start = self.file.text[..span.start as usize]
            .rfind('\n')
            .map_or(0, |i| i + 1);
        let line = &self.file.text[start..];
        let indent = &line[..line.len() - line.trim_start_matches(' ').len()];
        let block = if matches!(self.tree.stmt(body).kind, StmtKind::Block(_)) {
            let mut lines = self.text(at).lines();
            let first = lines.next().unwrap_or("").to_string();
            lines.fold(first, |out, l| {
                out + "\n" + l.strip_prefix("    ").unwrap_or(l)
            })
        } else {
            format!("{{\n{indent}    {}\n{indent}}}", self.text(at))
        };
        // What stands around the arm's body would go with the `match`.
        let around = [
            Span {
                start: span.start,
                end: at.start,
            },
            Span {
                start: at.end,
                end: span.end,
            },
        ];
        let said = around.iter().any(|&s| self.text(s).contains("--"));
        let message = format!("this `match` asks for one case alone: `{head} {{ ... }}`");
        if said {
            self.warn(Lint::OneCase, span, message, "");
            return;
        }
        self.one_case_warn(span, message, format!("{head} {block}"));
    }

    fn one_case_warn(&mut self, span: Span, message: String, text: String) {
        let first = text
            .lines()
            .next()
            .unwrap_or("")
            .trim_end_matches('{')
            .trim();
        let title = format!("Write `{first}`");
        let fix = Fix::Replace { title, span, text };
        self.out
            .push(Diagnostic::warning(Lint::OneCase, span, message).sure(fix));
    }

    fn blank(&self, q: tree::PatId) -> bool {
        matches!(&self.tree.pat(q).kind, PatKind::Name(n) if n == "_")
    }

    /// A case named with nothing taken out of it: `Down`, `Down(_)`.
    fn takes_nothing(&self, q: tree::PatId) -> bool {
        match &self.tree.pat(q).kind {
            PatKind::Name(_) => true,
            PatKind::Case { args, .. } => args
                .as_ref()
                .is_none_or(|a| a.iter().all(|&x| self.blank(x))),
            _ => false,
        }
    }

    fn case_of(&self, q: tree::PatId) -> Option<String> {
        match &self.tree.pat(q).kind {
            PatKind::Name(n) if n != "_" => Some(n.clone()),
            PatKind::Case { path, .. } => path.last().map(|n| n.text.clone()),
            _ => None,
        }
    }

    /// `true` or `false`, when that is all an arm gives.
    fn says(&self, body: tree::StmtId) -> Option<bool> {
        match &self.tree.stmt(body).kind {
            StmtKind::Expr(e) => match self.tree.expr(*e).kind {
                ExprKind::Bool(b) => Some(b),
                _ => None,
            },
            _ => None,
        }
    }

    fn empty(&self, body: tree::StmtId) -> bool {
        match &self.tree.stmt(body).kind {
            StmtKind::Block(b) => b.stmts.is_empty(),
            StmtKind::Expr(e) => matches!(self.tree.expr(*e).kind, ExprKind::Unit),
            _ => false,
        }
    }

    /// An expression as it stands before `is` or `==`.
    fn operand(&self, e: ExprId) -> String {
        let x = self.tree.expr(e);
        let text = self.text(x.span);
        match x.kind {
            ExprKind::Binary(..)
            | ExprKind::Prefix(..)
            | ExprKind::Is(..)
            | ExprKind::IsCase(..)
            | ExprKind::If { .. }
            | ExprKind::Match { .. }
            | ExprKind::Closure { .. } => format!("({text})"),
            _ => text.to_string(),
        }
    }
}

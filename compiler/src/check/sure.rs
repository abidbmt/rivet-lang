//! What a test makes sure: after `x != nil`, `x` is there.
//!
//! A `let`, a parameter and a loop's name never change, so what a test said
//! of one holds from there on: on the right of `and`, in the `if`'s block,
//! and after an `if x == nil { ... }` whose block leaves. `told` lists what
//! the tests before the line being checked said, and every block that may not
//! run drops at its end what it learned (`block_stmts`), so nothing holds
//! where its test may not have run.

use super::*;

/// What a test said of a value: that it isn't `nil`.
#[derive(Clone, PartialEq, Debug)]
pub(super) enum Told {
    /// A name that never changes, so it isn't `nil` from here on.
    Sure(LocalId),
    /// A `var`, a field or a map's entry, by its text: it may have changed
    /// since, so it stays what it was, and the message at its next read says
    /// why.
    Asked(String),
}

/// What holds on both ways into the same line.
fn both(a: &[Told], b: &[Told]) -> Vec<Told> {
    a.iter().filter(|t| b.contains(t)).cloned().collect()
}

fn joined(mut a: Vec<Told>, b: Vec<Told>) -> Vec<Told> {
    for t in b {
        if !a.contains(&t) {
            a.push(t);
        }
    }
    a
}

impl Checker<'_> {
    /// Whether a test before this line made the name sure.
    pub(super) fn is_sure(&self, l: LocalId) -> bool {
        self.told.contains(&Told::Sure(l))
    }

    /// Whether a test before this line asked for the value written so, which
    /// may have changed since.
    pub(super) fn was_asked(&self, text: &str) -> bool {
        self.told
            .iter()
            .any(|t| matches!(t, Told::Asked(a) if a == text))
    }

    /// What a value that isn't `nil` says.
    pub(super) fn there(&self, e: ExprId) -> Vec<Told> {
        match &self.tree.expr(e).kind {
            ExprKind::Name(n) => match self.lookup(n) {
                Some(Binding::Local(l)) if !self.p.locals[l as usize].mutable => {
                    vec![Told::Sure(l)]
                }
                Some(Binding::Local(_)) => vec![Told::Asked(n.clone())],
                _ => Vec::new(),
            },
            ExprKind::Field(..) | ExprKind::OptField(..) | ExprKind::Index(..) => {
                vec![Told::Asked(self.text_of(e))]
            }
            _ => Vec::new(),
        }
    }

    /// `let player = player ?? return` past a test that made `player` sure:
    /// the line does nothing, and `player` is already the name it makes.
    pub(super) fn named_again(&mut self, name: &str, value: ExprId, span: Span) -> bool {
        let (op, x) = match self.tree.expr(value).kind {
            ExprKind::Binary(tree::BinOp::Coalesce, x, _) => ("??", x),
            ExprKind::Unwrap(x) => ("!", x),
            _ => return false,
        };
        let same = matches!(&self.tree.expr(x).kind, ExprKind::Name(n) if n == name);
        let Some(Binding::Local(l)) = self.lookup(name).filter(|_| same) else {
            return false;
        };
        if !self.is_sure(l) {
            return false;
        }
        self.saw(x);
        self.diags.push(
            Diagnostic::new(
                self.tree.expr(x).span,
                format!(
                    "`{op}` is for a value that may be nil, and `{name}` isn't: it was tested before this"
                ),
            )
            .help(format!("take the line out: `{name}` is sure from its test on"))
            .old_form(Fix::RemoveLine {
                title: "Take the line out".to_string(),
                span,
            }),
        );
        true
    }

    /// What a condition says when it holds, and when it doesn't.
    pub(super) fn told_by(&self, cond: ExprId) -> (Vec<Told>, Vec<Told>) {
        use tree::BinOp as B;
        match &self.tree.expr(cond).kind {
            ExprKind::Binary(op @ (B::Ne | B::Eq), a, b) => {
                let nil = |x: ExprId| matches!(self.tree.expr(x).kind, ExprKind::Nil);
                let there = match (nil(*a), nil(*b)) {
                    (false, true) => self.there(*a),
                    (true, false) => self.there(*b),
                    _ => Vec::new(),
                };
                if *op == B::Ne {
                    (there, Vec::new())
                } else {
                    (Vec::new(), there)
                }
            }
            ExprKind::Prefix(PrefixOp::Not, x) => {
                let (yes, no) = self.told_by(*x);
                (no, yes)
            }
            // `a and b` fails when `a` did, or when `a` held and `b` didn't.
            ExprKind::Binary(B::And, a, b) => {
                let ((ay, an), (by, bn)) = (self.told_by(*a), self.told_by(*b));
                let no = both(&an, &joined(ay.clone(), bn));
                (joined(ay, by), no)
            }
            ExprKind::Binary(B::Or, a, b) => {
                let ((ay, an), (by, bn)) = (self.told_by(*a), self.told_by(*b));
                let yes = both(&ay, &joined(an.clone(), by));
                (yes, joined(an, bn))
            }
            // Nothing that is `nil` is of a class, or is one of its cases.
            ExprKind::Is(x, not, _) | ExprKind::IsCase(x, not, _) => {
                let there = self.there(*x);
                match not {
                    false => (there, Vec::new()),
                    true => (Vec::new(), there),
                }
            }
            _ => (Vec::new(), Vec::new()),
        }
    }

    /// Checks something that runs only once `told` holds, and forgets both
    /// after it.
    pub(super) fn where_told<T>(
        &mut self,
        told: Vec<Told>,
        check: impl FnOnce(&mut Self) -> T,
    ) -> T {
        let mark = self.told.len();
        self.told.extend(told);
        let out = check(self);
        self.told.truncate(mark);
        out
    }

    /// Checks something that runs at another time or on another machine than
    /// the lines before it: what they tested says nothing there.
    pub(super) fn untold<T>(&mut self, check: impl FnOnce(&mut Self) -> T) -> T {
        let told = std::mem::take(&mut self.told);
        let out = check(self);
        self.told = told;
        out
    }

    /// One way through an `if` or a `match`: its lines, checked with what its
    /// test said, and what holds at their end, or `None` when they leave.
    pub(super) fn one_way<T>(
        &mut self,
        told: Vec<Told>,
        check: impl FnOnce(&mut Self) -> T,
    ) -> (T, Option<Vec<Told>>) {
        self.left = Some(Vec::new());
        let out = self.where_told(told.clone(), check);
        let end = self.left.take().map(|l| joined(told, l));
        (out, end)
    }

    /// After an `if` or a `match`, what every way that comes back says. When
    /// none does, the lines after it never run.
    pub(super) fn ways_met(&mut self, ways: Vec<Option<Vec<Told>>>) {
        let met = ways
            .into_iter()
            .flatten()
            .reduce(|a, b| both(&a, &b));
        match met {
            Some(told) => self.told.extend(told),
            None => self.gone = true,
        }
    }

    /// Whether a line at the top of a file runs apart from those above it: a
    /// function or a type, which any line may reach first, a `test`, which
    /// may begin with an empty game, and what runs on the client.
    pub(super) fn runs_apart(&self, id: StmtId) -> bool {
        match &self.tree.stmt(id).kind {
            StmtKind::Decl { mods, decl, .. } => {
                !split_pub(mods).0.is_empty()
                    || !matches!(decl, DeclKind::Let { .. } | DeclKind::Var { .. })
            }
            StmtKind::Passed { callee, .. } => {
                let mut c = *callee;
                if let ExprKind::Call(f, _) = &self.tree.expr(c).kind {
                    c = *f;
                }
                matches!(&self.tree.expr(c).kind, ExprKind::Name(n)
                    if matches!(n.as_str(), "client" | "test" | "bench" | "story"))
            }
            _ => false,
        }
    }
}

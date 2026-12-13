//! Syntax tree to typed program: resolves names and works out types. Every
//! mistake it finds is a compile error, collected so one run shows them all.

use std::collections::HashMap;

use crate::diag::Diagnostic;
use crate::source::Span;
use crate::syntax::tree::{ExprId, ExprKind, StmtKind, Tree};
use crate::typed::*;

pub fn check(tree: &Tree) -> Result<Program, Vec<Diagnostic>> {
    let mut c = Checker {
        tree,
        program: Program::default(),
        scope: HashMap::new(),
        diags: Vec::new(),
    };
    for stmt in &tree.stmts {
        match &stmt.kind {
            StmtKind::Let {
                name,
                name_span,
                value,
            } => {
                let value = c.expr(*value);
                let ty = c.program.expr(value).ty;
                if ty == Type::Unit {
                    let span = c.program.expr(value).span;
                    c.diags.push(Diagnostic::new(
                        span,
                        format!("`{name}` would hold nothing: this gives no value"),
                    ));
                }
                if let Type::Builtin(b) = ty {
                    let span = c.program.expr(value).span;
                    c.diags.push(Diagnostic::new(
                        span,
                        format!(
                            "`{}` is a built-in function, which cannot be held in a name yet",
                            b.name()
                        ),
                    ));
                }
                let local = c.program.locals.len() as LocalId;
                c.program.locals.push(Local {
                    name: name.clone(),
                    ty,
                    span: *name_span,
                });
                c.scope.insert(name.clone(), local);
                c.program.stmts.push(TStmt::Let {
                    local,
                    value,
                    span: stmt.span,
                });
            }
            StmtKind::Expr(e) => {
                let expr = c.expr(*e);
                if !matches!(c.program.expr(expr).kind, TExprKind::Call(..))
                    && c.program.expr(expr).ty != Type::Error
                {
                    c.diags
                        .push(Diagnostic::new(stmt.span, "this value is not used"));
                }
                c.program.stmts.push(TStmt::Expr {
                    expr,
                    span: stmt.span,
                });
            }
        }
    }
    if c.diags.is_empty() {
        Ok(c.program)
    } else {
        Err(c.diags)
    }
}

struct Checker<'a> {
    tree: &'a Tree,
    program: Program,
    /// Name to the local it means now. A later `let` of the same name hides
    /// the earlier one from then on.
    scope: HashMap<String, LocalId>,
    diags: Vec<Diagnostic>,
}

impl Checker<'_> {
    fn expr(&mut self, id: ExprId) -> TExprId {
        let e = self.tree.expr(id);
        let span = e.span;
        match &e.kind {
            ExprKind::Number(n) => self.program.add(TExprKind::Number(*n), Type::Number, span),
            ExprKind::String(s) => {
                self.program
                    .add(TExprKind::String(s.clone()), Type::String, span)
            }
            ExprKind::Name(name) => {
                if let Some(&local) = self.scope.get(name) {
                    let ty = self.program.locals[local as usize].ty;
                    return self.program.add(TExprKind::Local(local), ty, span);
                }
                if let Some(b) = Builtin::ALL.into_iter().find(|b| b.name() == name) {
                    return self
                        .program
                        .add(TExprKind::Builtin(b), Type::Builtin(b), span);
                }
                let mut d = Diagnostic::new(span, format!("no name `{name}` here"));
                if let Some(near) = self.nearest_name(name) {
                    d = d.help(format!("did you mean `{near}`?"));
                }
                self.diags.push(d);
                self.program.add(TExprKind::Error, Type::Error, span)
            }
            ExprKind::Binary(op, a, b) => {
                let (op, a, b) = (*op, self.expr(*a), self.expr(*b));
                let (ta, tb) = (self.program.expr(a).ty, self.program.expr(b).ty);
                let ty = if ta == Type::Error || tb == Type::Error {
                    Type::Error
                } else if ta == Type::Number && tb == Type::Number {
                    Type::Number
                } else {
                    let (bad, bad_ty) = if ta != Type::Number { (a, ta) } else { (b, tb) };
                    self.diags.push(Diagnostic::new(
                        self.program.expr(bad).span,
                        format!(
                            "`{}` needs two numbers, and this is {}",
                            op.symbol(),
                            bad_ty.describe()
                        ),
                    ));
                    Type::Error
                };
                self.program.add(TExprKind::Binary(op, a, b), ty, span)
            }
            ExprKind::Neg(a) => {
                let a = self.expr(*a);
                let ta = self.program.expr(a).ty;
                let ty = match ta {
                    Type::Number => Type::Number,
                    Type::Error => Type::Error,
                    other => {
                        self.diags.push(Diagnostic::new(
                            self.program.expr(a).span,
                            format!("`-` needs a number, and this is {}", other.describe()),
                        ));
                        Type::Error
                    }
                };
                self.program.add(TExprKind::Neg(a), ty, span)
            }
            ExprKind::Call(callee, args) => self.call(*callee, args, span),
        }
    }

    fn call(&mut self, callee: ExprId, args: &[ExprId], span: Span) -> TExprId {
        let callee = self.expr(callee);
        let callee_ty = self.program.expr(callee).ty;
        let args: Vec<TExprId> = args.iter().map(|&a| self.expr(a)).collect();
        let builtin = match callee_ty {
            Type::Builtin(b) => b,
            Type::Error => {
                return self
                    .program
                    .add(TExprKind::Call(Builtin::Print, args), Type::Error, span);
            }
            other => {
                self.diags.push(Diagnostic::new(
                    self.program.expr(callee).span,
                    format!("this is {}, which cannot be called", other.describe()),
                ));
                return self
                    .program
                    .add(TExprKind::Call(Builtin::Print, args), Type::Error, span);
            }
        };
        let name = builtin.name();
        if args.len() != 1 {
            self.diags.push(Diagnostic::new(
                span,
                format!("`{name}` takes one value, and this gives it {}", args.len()),
            ));
        } else {
            let arg = self.program.expr(args[0]);
            let ok = match builtin {
                Builtin::Print => matches!(arg.ty, Type::Number | Type::String | Type::Error),
                Builtin::Error => matches!(arg.ty, Type::String | Type::Error),
            };
            if !ok {
                let wants = match builtin {
                    Builtin::Print => "a number or a string",
                    Builtin::Error => "a string",
                };
                self.diags.push(Diagnostic::new(
                    arg.span,
                    format!("`{name}` takes {wants}, and this is {}", arg.ty.describe()),
                ));
            }
        }
        self.program
            .add(TExprKind::Call(builtin, args), Type::Unit, span)
    }

    /// The known name closest in spelling to a mistyped one, if any is close.
    fn nearest_name(&self, wrong: &str) -> Option<String> {
        let known = self
            .scope
            .keys()
            .map(String::as_str)
            .chain(Builtin::ALL.iter().map(|b| b.name()));
        let limit = (wrong.chars().count() / 3).max(1);
        known
            .map(|k| (edit_distance(wrong, k), k))
            .filter(|&(d, _)| d <= limit)
            .min()
            .map(|(_, k)| k.to_string())
    }
}

fn edit_distance(a: &str, b: &str) -> usize {
    let a: Vec<char> = a.chars().collect();
    let b: Vec<char> = b.chars().collect();
    let mut row: Vec<usize> = (0..=b.len()).collect();
    for i in 1..=a.len() {
        let mut prev = row[0];
        row[0] = i;
        for j in 1..=b.len() {
            let cur = row[j];
            row[j] = if a[i - 1] == b[j - 1] {
                prev
            } else {
                1 + prev.min(row[j]).min(row[j - 1])
            };
            prev = cur;
        }
    }
    row[b.len()]
}

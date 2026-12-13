//! Syntax tree to typed program: resolves names and works out types. Every
//! mistake it finds is a compile error, collected so one run shows them all.
//!
//! The parser reads every form in language.md. This checker takes only the
//! built ones; a planned form is an error that names it, until the back half
//! builds it.

use std::collections::HashMap;

use crate::diag::Diagnostic;
use crate::source::Span;
use crate::syntax::tree::{
    self, Arg, DeclKind, ExprId, ExprKind, PatKind, PrefixOp, StmtKind, Tree,
};
use crate::typed::*;

pub fn check(tree: &Tree) -> Result<Program, Vec<Diagnostic>> {
    let mut c = Checker {
        tree,
        program: Program::default(),
        scope: HashMap::new(),
        diags: Vec::new(),
    };
    for &id in &tree.top {
        let stmt = tree.stmt(id);
        match &stmt.kind {
            StmtKind::Decl { attrs, mods, decl } if attrs.is_empty() && mods.is_empty() => {
                let DeclKind::Let {
                    pat,
                    ty: None,
                    value,
                } = decl
                else {
                    c.planned(stmt.span, decl_name(decl));
                    continue;
                };
                let pat = tree.pat(*pat);
                let PatKind::Name(name) = &pat.kind else {
                    c.planned(pat.span, "a pattern after `let`");
                    continue;
                };
                c.let_(name, pat.span, *value, stmt.span);
            }
            StmtKind::Decl { attrs, mods, .. } => {
                let span = match (attrs.first(), mods.first()) {
                    (Some(a), _) => a.span,
                    (None, Some(m)) => m.span,
                    (None, None) => stmt.span,
                };
                c.planned(span, "a game form or `@` option before a declaration");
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
            other => c.planned(stmt.span, stmt_name(other)),
        }
    }
    if c.diags.is_empty() {
        Ok(c.program)
    } else {
        Err(c.diags)
    }
}

fn decl_name(d: &DeclKind) -> &'static str {
    match d {
        DeclKind::Let { .. } => "a type after `let`",
        DeclKind::Var { .. } => "`var`",
        DeclKind::Fn(_) => "`fn`",
        DeclKind::Struct { .. } => "`struct`",
        DeclKind::Enum { .. } => "`enum`",
        DeclKind::Trait { .. } => "`trait`",
        DeclKind::Impl { .. } => "`impl`",
        DeclKind::TypeAlias { .. } => "`type`",
        DeclKind::Use { .. } | DeclKind::UseLuau { .. } => "`use`",
    }
}

fn stmt_name(s: &StmtKind) -> &'static str {
    match s {
        StmtKind::Block(_) => "a block on its own",
        StmtKind::Assign(..) => "changing a value",
        StmtKind::Passed { .. } => "a call followed by a block",
        StmtKind::On { .. } => "`on`",
        StmtKind::While(..) => "`while`",
        StmtKind::For(..) => "`for`",
        StmtKind::Loop(_) => "`loop`",
        StmtKind::Expr(_) | StmtKind::Decl { .. } => unreachable!("handled by the caller"),
    }
}

fn expr_name(e: &ExprKind) -> &'static str {
    match e {
        ExprKind::Interp(_) => "a `{value}` in a string",
        ExprKind::Bool(_) => "`true` or `false`",
        ExprKind::Nil => "`nil`",
        ExprKind::SelfValue => "`self`",
        ExprKind::Unit => "`()`",
        ExprKind::Tuple(_) => "a tuple",
        ExprKind::List(_) => "a list",
        ExprKind::Map(_) => "a map",
        ExprKind::Case(_) => "a case such as `.Walking`",
        ExprKind::If { .. } => "`if`",
        ExprKind::Match { .. } => "`match`",
        ExprKind::Closure { .. } => "a function value, `|x| ...`",
        ExprKind::Return(_) => "`return`",
        ExprKind::Break => "`break`",
        ExprKind::Continue => "`continue`",
        ExprKind::Binary(..) => "this operator",
        ExprKind::Prefix(PrefixOp::Not, _) => "`not`",
        ExprKind::Prefix(PrefixOp::Await, _) => "`await`",
        ExprKind::Prefix(PrefixOp::Try, _) => "`try`",
        ExprKind::Is(..) => "`is`",
        ExprKind::As(..) => "`as`",
        ExprKind::AsOpt(..) => "`as?`",
        ExprKind::Index(..) => "indexing, `x[i]`",
        ExprKind::Field(..) => "a field, `x.name`",
        ExprKind::OptField(..) => "`?.`",
        ExprKind::Unwrap(_) => "`!`",
        ExprKind::Number(_)
        | ExprKind::String(_)
        | ExprKind::Name(_)
        | ExprKind::Prefix(PrefixOp::Neg, _)
        | ExprKind::Call(..) => unreachable!("built"),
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
    fn planned(&mut self, span: Span, what: &str) {
        self.diags.push(
            Diagnostic::new(span, format!("{what} is planned, not built yet"))
                .help("language.md lists what is built and what is planned"),
        );
    }

    fn let_(&mut self, name: &str, name_span: Span, value: ExprId, span: Span) {
        let value = self.expr(value);
        let ty = self.program.expr(value).ty;
        if ty == Type::Unit {
            let span = self.program.expr(value).span;
            self.diags.push(Diagnostic::new(
                span,
                format!("`{name}` would hold nothing: this gives no value"),
            ));
        }
        if let Type::Builtin(b) = ty {
            let span = self.program.expr(value).span;
            self.diags.push(Diagnostic::new(
                span,
                format!(
                    "`{}` is a built-in function, which cannot be held in a name yet",
                    b.name()
                ),
            ));
        }
        let local = self.program.locals.len() as LocalId;
        self.program.locals.push(Local {
            name: name.to_string(),
            ty,
            span: name_span,
        });
        self.scope.insert(name.to_string(), local);
        self.program.stmts.push(TStmt::Let { local, value, span });
    }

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
                let op = match op {
                    tree::BinOp::Add => BinOp::Add,
                    tree::BinOp::Sub => BinOp::Sub,
                    tree::BinOp::Mul => BinOp::Mul,
                    tree::BinOp::Div => BinOp::Div,
                    other => {
                        self.planned(span, &format!("`{}`", other.symbol()));
                        return self.program.add(TExprKind::Error, Type::Error, span);
                    }
                };
                let (a, b) = (self.expr(*a), self.expr(*b));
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
            ExprKind::Prefix(PrefixOp::Neg, a) => {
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
            other => {
                self.planned(span, expr_name(other));
                self.program.add(TExprKind::Error, Type::Error, span)
            }
        }
    }

    fn call(&mut self, callee: ExprId, args: &[Arg], span: Span) -> TExprId {
        if let Some(name) = args.iter().find_map(|a| a.name.as_ref()) {
            self.planned(name.span, "a named value in a call");
            return self.program.add(TExprKind::Error, Type::Error, span);
        }
        let callee = self.expr(callee);
        let callee_ty = self.program.expr(callee).ty;
        let args: Vec<TExprId> = args.iter().map(|a| self.expr(a.value)).collect();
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

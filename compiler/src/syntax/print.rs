//! A syntax tree back to Rivet text, four spaces an indent, with parentheses
//! only where the reading needs them. Reading the text back gives the same
//! tree: the nesting test checks it for every form inside every other.
//!
//! Comments are not in the tree, so they are not printed; this is the start of
//! `rivet fmt`, not yet all of it.

use std::fmt::Write as _;

use super::tree::*;

/// How tightly each kind of expression binds, loosest first. An operand
/// that binds looser than its place needs is put in parentheses.
const L_ANY: u8 = 0;
const L_COALESCE: u8 = 1;
const L_OR: u8 = 2;
const L_AND: u8 = 3;
const L_NOT: u8 = 4;
const L_CMP: u8 = 5;
const L_RANGE: u8 = 6;
const L_ADD: u8 = 7;
const L_MUL: u8 = 8;
const L_CAST: u8 = 9;
const L_UNARY: u8 = 10;
const L_POW: u8 = 11;
const L_POSTFIX: u8 = 12;

pub fn print(tree: &Tree) -> String {
    let mut p = Printer {
        tree,
        out: String::new(),
        indent: 0,
    };
    for &s in &tree.top {
        p.stmt(s);
        p.out.push('\n');
    }
    p.out
}

/// One expression, on its own.
pub fn print_expr(tree: &Tree, e: ExprId) -> String {
    let mut p = Printer {
        tree,
        out: String::new(),
        indent: 0,
    };
    p.expr(e, L_ANY);
    p.out
}

/// One type, on its own: `[Player: int]?`.
pub fn print_type(tree: &Tree, t: TypeId) -> String {
    let mut p = Printer {
        tree,
        out: String::new(),
        indent: 0,
    };
    p.ty(t);
    p.out
}

/// One pattern, on its own.
pub fn print_pat(tree: &Tree, pat: PatId) -> String {
    let mut p = Printer {
        tree,
        out: String::new(),
        indent: 0,
    };
    p.pat(pat);
    p.out
}

struct Printer<'a> {
    tree: &'a Tree,
    out: String,
    indent: usize,
}

fn level(kind: &ExprKind) -> u8 {
    match kind {
        ExprKind::Closure { .. }
        | ExprKind::Return(_)
        | ExprKind::Break(_)
        | ExprKind::Continue(_) => L_ANY,
        ExprKind::Binary(op, ..) => match op {
            BinOp::Coalesce => L_COALESCE,
            BinOp::Or => L_OR,
            BinOp::And => L_AND,
            BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge => L_CMP,
            BinOp::Range => L_RANGE,
            BinOp::Add | BinOp::Sub => L_ADD,
            BinOp::Mul | BinOp::Div | BinOp::FloorDiv | BinOp::Mod => L_MUL,
            BinOp::Pow => L_POW,
        },
        ExprKind::Prefix(PrefixOp::Not, _) => L_NOT,
        ExprKind::Prefix(..) => L_UNARY,
        ExprKind::Is(..) | ExprKind::IsCase(..) => L_CMP,
        ExprKind::As(..) | ExprKind::AsOpt(..) => L_CAST,
        _ => L_POSTFIX,
    }
}

/// A number as text that reads back to the same bits. Only finite numbers
/// that are not negative reach here: minus is its own node.
pub fn number(n: f64, whole: bool) -> String {
    if whole {
        // All its digits: `1e22` would read back as not whole.
        format!("{n:.0}")
    } else {
        // Debug keeps a `.0` or an exponent, so it reads back as not whole.
        format!("{n:?}")
    }
}

fn escape(out: &mut String, s: &str) {
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '{' => out.push_str("\\{"),
            '}' => out.push_str("\\}"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c => out.push(c),
        }
    }
}

impl Printer<'_> {
    fn newline(&mut self) {
        self.out.push('\n');
        for _ in 0..self.indent {
            self.out.push_str("    ");
        }
    }

    fn block(&mut self, b: &Block) {
        if b.stmts.is_empty() {
            self.out.push_str("{}");
            return;
        }
        self.out.push('{');
        self.indent += 1;
        for &s in &b.stmts {
            self.newline();
            self.stmt(s);
        }
        self.indent -= 1;
        self.newline();
        self.out.push('}');
    }

    fn stmt(&mut self, s: StmtId) {
        match &self.tree.stmt(s).kind {
            StmtKind::Expr(e) => {
                // A line that starts with `.` would continue the one above.
                let mut text = String::new();
                std::mem::swap(&mut text, &mut self.out);
                self.expr(*e, L_ANY);
                std::mem::swap(&mut text, &mut self.out);
                if text.starts_with('.') {
                    let _ = write!(self.out, "({text})");
                } else {
                    self.out.push_str(&text);
                }
            }
            StmtKind::Block(b) => self.block(b),
            StmtKind::Assign(op, a, b) => {
                self.expr(*a, L_POSTFIX);
                let _ = write!(self.out, " {} ", op.symbol());
                self.expr(*b, L_ANY);
            }
            StmtKind::Passed {
                callee,
                until,
                params,
                block,
            } => {
                self.expr(*callee, L_POSTFIX);
                self.until(until);
                self.passed(params, block);
            }
            StmtKind::Lasts(call, u) => {
                self.expr(*call, L_POSTFIX);
                self.until(&Some(u.clone()));
            }
            StmtKind::On {
                signal,
                until,
                params,
                block,
            } => {
                self.out.push_str("on ");
                self.expr(*signal, L_POSTFIX);
                self.until(until);
                self.passed(params, block);
            }
            StmtKind::While(c, b) => {
                self.out.push_str("while ");
                self.cond(c);
                self.out.push(' ');
                self.block(b);
            }
            StmtKind::For(p, e, b) => {
                self.out.push_str("for ");
                self.pat(*p);
                self.out.push_str(" in ");
                self.expr(*e, L_ANY);
                self.out.push(' ');
                self.block(b);
            }
            StmtKind::Loop(b) => {
                self.out.push_str("loop ");
                self.block(b);
            }
            StmtKind::Label(l, s) => {
                let _ = write!(self.out, "{}: ", l.text);
                self.stmt(*s);
            }
            StmtKind::Decl { attrs, mods, decl } => {
                self.attrs_mods(attrs, mods);
                self.decl(decl);
            }
        }
    }

    fn until(&mut self, until: &Option<Until>) {
        if let Some(u) = until {
            let _ = write!(self.out, " {} ", u.word.text);
            self.expr(u.owner, L_POSTFIX);
        }
    }

    fn passed(&mut self, params: &Option<Vec<Param>>, block: &Block) {
        self.out.push(' ');
        if let Some(ps) = params {
            self.cparams(ps);
            self.out.push(' ');
        }
        self.block(block);
    }

    fn attrs_mods(&mut self, attrs: &[Attr], mods: &[Name]) {
        for a in attrs {
            let _ = write!(self.out, "@{}", a.name.text);
            if let Some(args) = &a.args {
                self.out.push('(');
                self.args(args);
                self.out.push(')');
            }
            self.newline();
        }
        for m in mods {
            self.out.push_str(&m.text);
            self.out.push(' ');
        }
    }

    fn decl(&mut self, d: &DeclKind) {
        match d {
            DeclKind::Let {
                pat,
                ty,
                value,
                children,
                until,
                mutable,
            } => {
                self.out.push_str(if *mutable { "var " } else { "let " });
                self.pat(*pat);
                if let Some(t) = ty {
                    self.out.push_str(": ");
                    self.ty(*t);
                }
                self.out.push_str(" = ");
                if children.is_none() && until.is_none() {
                    self.expr(*value, L_ANY);
                } else {
                    self.expr(*value, L_POSTFIX);
                    self.until(until);
                }
                if let Some(b) = children {
                    self.passed(&None, b);
                }
            }
            DeclKind::Var { name, ty, value } => {
                let _ = write!(self.out, "var {}", name.text);
                if let Some(t) = ty {
                    self.out.push_str(": ");
                    self.ty(*t);
                }
                if let Some(v) = value {
                    self.out.push_str(" = ");
                    self.expr(*v, L_ANY);
                }
            }
            DeclKind::Fn(f) => self.fn_decl(f),
            DeclKind::Struct {
                name,
                generics,
                supers,
                members,
            } => {
                let _ = write!(self.out, "struct {}", name.text);
                self.generics(generics);
                if !supers.is_empty() {
                    self.out.push_str(": ");
                    self.bounds(supers);
                }
                self.out.push(' ');
                self.members(members.len(), |p, i| match &members[i] {
                    Member::Field {
                        attrs,
                        name,
                        ty,
                        default,
                        until,
                    } => {
                        p.attrs_mods(attrs, &[]);
                        let _ = write!(p.out, "{}: ", name.text);
                        p.ty(*ty);
                        if let Some(d) = default {
                            p.out.push_str(" = ");
                            p.expr(*d, L_ANY);
                        }
                        p.until(until);
                    }
                    Member::Method(m) => p.method(m),
                });
            }
            DeclKind::Enum {
                name,
                generics,
                supers,
                members,
            } => {
                let _ = write!(self.out, "enum {}", name.text);
                self.generics(generics);
                if !supers.is_empty() {
                    self.out.push_str(": ");
                    self.bounds(supers);
                }
                self.out.push(' ');
                self.members(members.len(), |p, i| match &members[i] {
                    CaseMember::Case { name, fields, goes } => {
                        p.out.push_str(&name.text);
                        if let Some(fs) = fields {
                            p.out.push('(');
                            for (j, f) in fs.iter().enumerate() {
                                if j > 0 {
                                    p.out.push_str(", ");
                                }
                                if let Some(n) = &f.name {
                                    let _ = write!(p.out, "{}: ", n.text);
                                }
                                p.ty(f.ty);
                            }
                            p.out.push(')');
                        }
                        if let Some(goes) = goes {
                            p.out.push_str(" ->");
                            for (j, g) in goes.iter().enumerate() {
                                p.out.push_str(if j > 0 { " | " } else { " " });
                                p.out.push_str(&g.text);
                            }
                        }
                    }
                    CaseMember::Method(m) => p.method(m),
                });
            }
            DeclKind::Text {
                name,
                language,
                lines,
                ..
            } => {
                let _ = write!(self.out, "{} in {} ", name.text, language.text);
                self.members(lines.len(), |p, i| {
                    let line = &lines[i];
                    p.out.push_str(&line.name.text);
                    if let Some(values) = &line.values {
                        p.out.push('(');
                        for (j, (n, ty)) in values.iter().enumerate() {
                            if j > 0 {
                                p.out.push_str(", ");
                            }
                            p.out.push_str(&n.text);
                            if let Some(t) = ty {
                                p.out.push_str(": ");
                                p.ty(*t);
                            }
                        }
                        p.out.push(')');
                    }
                    p.out.push_str(" => ");
                    p.stmt(line.body);
                });
            }
            DeclKind::Trait {
                name,
                generics,
                methods,
            } => {
                let _ = write!(self.out, "trait {}", name.text);
                self.generics(generics);
                self.out.push(' ');
                self.members(methods.len(), |p, i| p.method(&methods[i]));
            }
            DeclKind::Impl {
                trait_,
                ty,
                methods,
            } => {
                self.out.push_str("impl ");
                if let Some(t) = trait_ {
                    self.ty(*t);
                    self.out.push_str(" for ");
                }
                self.ty(*ty);
                self.out.push(' ');
                self.members(methods.len(), |p, i| p.method(&methods[i]));
            }
            DeclKind::TypeAlias {
                name,
                generics,
                ty,
                children,
                distinct,
            } => {
                let _ = write!(self.out, "type {}", name.text);
                self.generics(generics);
                self.out.push_str(if *distinct { ": " } else { " = " });
                self.ty(*ty);
                if let Some(cs) = children {
                    self.children(cs);
                }
            }
            DeclKind::Use { path, kind } => {
                self.out.push_str("use ");
                self.path(path);
                match kind {
                    UseKind::Plain => {}
                    UseKind::As(n) => {
                        let _ = write!(self.out, " as {}", n.text);
                    }
                    UseKind::Names(ns) => {
                        let ns: Vec<&str> = ns.iter().map(|n| n.text.as_str()).collect();
                        let _ = write!(self.out, ".{{{}}}", ns.join(", "));
                    }
                }
            }
            DeclKind::RunLuau { path } => {
                self.out.push_str("use \"");
                escape(&mut self.out, path);
                self.out.push('"');
            }
            DeclKind::UseLuau { path, name, items } => {
                self.out.push_str("use \"");
                escape(&mut self.out, path);
                let _ = write!(self.out, "\" as {}", name.text);
                if !items.is_empty() {
                    self.out.push(' ');
                    self.members(items.len(), |p, i| match &items[i] {
                        LuauItem::Fn(f) => p.fn_decl(f),
                        LuauItem::Let(n, t) => {
                            let _ = write!(p.out, "let {}: ", n.text);
                            p.ty(*t);
                        }
                    });
                }
            }
        }
    }

    /// `{ ... }` with one member a line.
    fn members(&mut self, count: usize, mut each: impl FnMut(&mut Self, usize)) {
        if count == 0 {
            self.out.push_str("{}");
            return;
        }
        self.out.push('{');
        self.indent += 1;
        for i in 0..count {
            self.newline();
            each(self, i);
        }
        self.indent -= 1;
        self.newline();
        self.out.push('}');
    }

    fn children(&mut self, cs: &[Child]) {
        self.out.push(' ');
        self.members(cs.len(), |p, i| {
            let _ = write!(p.out, "{}: ", cs[i].name.text);
            p.ty(cs[i].ty);
            if let Some(kids) = &cs[i].children {
                p.children(kids);
            }
        });
    }

    fn method(&mut self, m: &Method) {
        self.attrs_mods(&m.attrs, &m.mods);
        self.fn_decl(&m.f);
    }

    fn fn_decl(&mut self, f: &FnDecl) {
        let _ = write!(self.out, "fn {}", f.name.text);
        self.generics(&f.generics);
        self.out.push('(');
        for (i, p) in f.params.iter().enumerate() {
            if i > 0 {
                self.out.push_str(", ");
            }
            self.param(p);
        }
        self.out.push(')');
        if let Some(r) = f.ret {
            self.out.push_str(" -> ");
            self.ty(r);
        }
        if let Some(u) = &f.until {
            let _ = write!(self.out, " until {}", u.text);
        }
        if let Some(b) = &f.body {
            self.out.push(' ');
            self.block(b);
        }
    }

    fn param(&mut self, p: &Param) {
        if p.is_self {
            self.out.push_str("self");
            return;
        }
        self.out.push_str(&p.name.text);
        if let Some(t) = p.ty {
            self.out.push_str(": ");
            self.ty(t);
            if p.many {
                self.out.push_str("...");
            }
        }
        if let Some(d) = p.default {
            self.out.push_str(" = ");
            self.expr(d, L_ANY);
        }
    }

    fn cparams(&mut self, ps: &[Param]) {
        self.out.push('|');
        for (i, p) in ps.iter().enumerate() {
            if i > 0 {
                self.out.push_str(", ");
            }
            self.param(p);
        }
        self.out.push('|');
    }

    fn generics(&mut self, gs: &[Generic]) {
        if gs.is_empty() {
            return;
        }
        self.out.push('[');
        for (i, g) in gs.iter().enumerate() {
            if i > 0 {
                self.out.push_str(", ");
            }
            self.out.push_str(&g.name.text);
            if !g.bounds.is_empty() {
                self.out.push_str(": ");
                self.bounds(&g.bounds);
            }
        }
        self.out.push(']');
    }

    fn bounds(&mut self, bs: &[TypeId]) {
        for (i, &b) in bs.iter().enumerate() {
            if i > 0 {
                self.out.push_str(" + ");
            }
            self.ty(b);
        }
    }

    fn path(&mut self, path: &[Name]) {
        for (i, n) in path.iter().enumerate() {
            if i > 0 {
                self.out.push('.');
            }
            self.out.push_str(&n.text);
        }
    }

    fn cond(&mut self, c: &Cond) {
        match c {
            Cond::Expr(e) => self.expr(*e, L_ANY),
            Cond::Let(p, e) => {
                self.out.push_str("let ");
                self.pat(*p);
                self.out.push_str(" = ");
                self.expr(*e, L_ANY);
            }
        }
    }

    fn args(&mut self, args: &[Arg]) {
        for (i, a) in args.iter().enumerate() {
            if i > 0 {
                self.out.push_str(", ");
            }
            if let Some(n) = &a.name {
                let _ = write!(self.out, "{}: ", n.text);
            }
            self.expr(a.value, L_ANY);
            if a.spread {
                self.out.push_str("...");
            }
        }
    }

    fn exprs(&mut self, xs: &[ExprId]) {
        for (i, &x) in xs.iter().enumerate() {
            if i > 0 {
                self.out.push_str(", ");
            }
            self.expr(x, L_ANY);
        }
    }

    /// Writes `e`, in parentheses if it binds looser than `min`.
    fn expr(&mut self, e: ExprId, min: u8) {
        let kind = &self.tree.expr(e).kind;
        if level(kind) < min {
            self.out.push('(');
            self.expr(e, L_ANY);
            self.out.push(')');
            return;
        }
        match kind {
            ExprKind::Number(n, whole) => self.out.push_str(&number(*n, *whole)),
            ExprKind::String(s) => {
                self.out.push('"');
                escape(&mut self.out, s);
                self.out.push('"');
            }
            ExprKind::Interp(pieces) => {
                self.out.push('"');
                for p in pieces {
                    match p {
                        Piece::Text(s) => escape(&mut self.out, s),
                        Piece::Expr(x) => {
                            self.out.push('{');
                            self.expr(*x, L_ANY);
                            self.out.push('}');
                        }
                    }
                }
                self.out.push('"');
            }
            ExprKind::Bool(b) => {
                let _ = write!(self.out, "{b}");
            }
            ExprKind::Nil => self.out.push_str("nil"),
            ExprKind::Name(n) => self.out.push_str(n),
            ExprKind::SelfValue => self.out.push_str("self"),
            ExprKind::Unit => self.out.push_str("()"),
            ExprKind::Tuple(xs) => {
                self.out.push('(');
                self.exprs(xs);
                self.out.push(')');
            }
            ExprKind::List(xs) => {
                self.out.push('[');
                self.exprs(xs);
                self.out.push(']');
            }
            ExprKind::Map(entries) => {
                if entries.is_empty() {
                    self.out.push_str("[:]");
                } else {
                    self.out.push('[');
                    for (i, (k, v)) in entries.iter().enumerate() {
                        if i > 0 {
                            self.out.push_str(", ");
                        }
                        self.expr(*k, L_ANY);
                        self.out.push_str(": ");
                        self.expr(*v, L_ANY);
                    }
                    self.out.push(']');
                }
            }
            ExprKind::Case(n) => {
                let _ = write!(self.out, ".{}", n.text);
            }
            ExprKind::If { cond, then, els } => {
                self.out.push_str("if ");
                self.cond(cond);
                self.out.push(' ');
                self.block(then);
                match els {
                    None => {}
                    Some(Else::Block(b)) => {
                        self.out.push_str(" else ");
                        self.block(b);
                    }
                    Some(Else::If(e)) => {
                        self.out.push_str(" else ");
                        self.expr(*e, L_POSTFIX);
                    }
                }
            }
            ExprKind::Match { scrutinee, arms } => {
                self.out.push_str("match ");
                self.expr(*scrutinee, L_ANY);
                self.out.push(' ');
                self.members(arms.len(), |p, i| {
                    let arm = &arms[i];
                    for (j, &pat) in arm.pats.iter().enumerate() {
                        if j > 0 {
                            p.out.push_str(" | ");
                        }
                        p.pat(pat);
                    }
                    if let Some(g) = arm.guard {
                        p.out.push_str(" if ");
                        p.expr(g, L_ANY);
                    }
                    p.out.push_str(" => ");
                    p.stmt(arm.body);
                });
            }
            ExprKind::Closure { params, ret, body } => {
                self.cparams(params);
                self.out.push(' ');
                if let Some(r) = ret {
                    self.out.push_str("-> ");
                    self.ty(*r);
                    self.out.push(' ');
                }
                match body {
                    ClosureBody::Expr(x) => self.expr(*x, L_ANY),
                    ClosureBody::Block(b) => self.block(b),
                }
            }
            ExprKind::Return(v) => {
                self.out.push_str("return");
                if let Some(v) = v {
                    self.out.push(' ');
                    self.expr(*v, L_ANY);
                }
            }
            ExprKind::Break(l) => {
                self.out.push_str("break");
                if let Some(l) = l {
                    let _ = write!(self.out, " {}", l.text);
                }
            }
            ExprKind::Continue(l) => {
                self.out.push_str("continue");
                if let Some(l) = l {
                    let _ = write!(self.out, " {}", l.text);
                }
            }
            ExprKind::Binary(op, a, b) => {
                let (left, right) = match op {
                    BinOp::Coalesce => (L_OR, L_COALESCE),
                    BinOp::Or => (L_OR, L_AND),
                    BinOp::And => (L_AND, L_NOT),
                    BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge => {
                        (L_RANGE, L_RANGE)
                    }
                    BinOp::Range => (L_ADD, L_ADD),
                    BinOp::Add | BinOp::Sub => (L_ADD, L_MUL),
                    BinOp::Mul | BinOp::Div | BinOp::FloorDiv | BinOp::Mod => (L_MUL, L_CAST),
                    BinOp::Pow => (L_POSTFIX, L_UNARY),
                };
                self.expr(*a, left);
                let _ = write!(self.out, " {} ", op.symbol());
                let jump = matches!(
                    self.tree.expr(*b).kind,
                    ExprKind::Return(_) | ExprKind::Break(_) | ExprKind::Continue(_)
                );
                if *op == BinOp::Coalesce && jump {
                    self.expr(*b, L_ANY);
                } else {
                    self.expr(*b, right);
                }
            }
            ExprKind::Prefix(op, a) => {
                self.out.push_str(op.symbol());
                let inner = if *op == PrefixOp::Not { L_NOT } else { L_UNARY };
                let mut text = String::new();
                std::mem::swap(&mut text, &mut self.out);
                self.expr(*a, inner);
                std::mem::swap(&mut text, &mut self.out);
                // `--` starts a comment, and a word needs a space after it.
                if *op != PrefixOp::Neg || text.starts_with('-') {
                    self.out.push(' ');
                }
                self.out.push_str(&text);
            }
            ExprKind::Is(a, not, t) => {
                self.expr(*a, L_RANGE);
                self.out.push_str(if *not { " is not " } else { " is " });
                self.ty(*t);
            }
            ExprKind::IsCase(a, not, case) => {
                self.expr(*a, L_RANGE);
                self.out
                    .push_str(if *not { " is not ." } else { " is ." });
                self.out.push_str(&case.text);
            }
            ExprKind::As(a, t) => {
                self.expr(*a, L_CAST);
                self.out.push_str(" as ");
                self.ty(*t);
            }
            ExprKind::AsOpt(a, t) => {
                self.expr(*a, L_CAST);
                self.out.push_str(" as? ");
                self.ty(*t);
            }
            ExprKind::Call(f, args) => {
                self.expr(*f, L_POSTFIX);
                self.out.push('(');
                self.args(args);
                self.out.push(')');
            }
            ExprKind::Index(a, xs) => {
                self.expr(*a, L_POSTFIX);
                self.out.push('[');
                self.exprs(xs);
                self.out.push(']');
            }
            ExprKind::Field(a, n) => {
                self.expr(*a, L_POSTFIX);
                let _ = write!(self.out, ".{}", n.text);
            }
            ExprKind::OptField(a, n) => {
                self.expr(*a, L_POSTFIX);
                let _ = write!(self.out, "?.{}", n.text);
            }
            ExprKind::Unwrap(a) => {
                self.expr(*a, L_POSTFIX);
                self.out.push('!');
            }
        }
    }

    fn ty(&mut self, t: TypeId) {
        match &self.tree.ty(t).kind {
            TypeKind::Path(path, args) => {
                self.path(path);
                if !args.is_empty() {
                    self.out.push('[');
                    self.types(args);
                    self.out.push(']');
                }
            }
            TypeKind::List(a) => {
                self.out.push('[');
                self.ty(*a);
                self.out.push(']');
            }
            TypeKind::Map(k, v) => {
                self.out.push('[');
                self.ty(*k);
                self.out.push_str(": ");
                self.ty(*v);
                self.out.push(']');
            }
            TypeKind::Unit => self.out.push_str("()"),
            TypeKind::Tuple(xs) => {
                self.out.push('(');
                self.types(xs);
                self.out.push(')');
            }
            TypeKind::Fn(ps, r) => {
                self.out.push_str("fn(");
                self.types(ps);
                self.out.push(')');
                if let Some(r) = r {
                    self.out.push_str(" -> ");
                    self.ty(*r);
                }
            }
            TypeKind::Call(n, ps) => {
                self.out.push_str(&n.text);
                self.out.push('(');
                self.types(ps);
                self.out.push(')');
            }
            TypeKind::Optional(a) => {
                // `fn() -> T?` returns an optional; `T??` would read as `??`.
                if matches!(
                    self.tree.ty(*a).kind,
                    TypeKind::Fn(..) | TypeKind::Optional(_)
                ) {
                    self.out.push('(');
                    self.ty(*a);
                    self.out.push(')');
                } else {
                    self.ty(*a);
                }
                self.out.push('?');
            }
        }
    }

    fn types(&mut self, ts: &[TypeId]) {
        for (i, &t) in ts.iter().enumerate() {
            if i > 0 {
                self.out.push_str(", ");
            }
            self.ty(t);
        }
    }

    fn lit(&mut self, l: &Lit) {
        match l {
            Lit::Number(n, whole) if *n < 0.0 || (*n == 0.0 && n.is_sign_negative()) => {
                let _ = write!(self.out, "-{}", number(-n, *whole));
            }
            Lit::Number(n, whole) => self.out.push_str(&number(*n, *whole)),
            Lit::String(s) => {
                self.out.push('"');
                escape(&mut self.out, s);
                self.out.push('"');
            }
            Lit::Bool(b) => {
                let _ = write!(self.out, "{b}");
            }
            Lit::Nil => self.out.push_str("nil"),
        }
    }

    fn pat(&mut self, p: PatId) {
        match &self.tree.pat(p).kind {
            PatKind::Name(n) => self.out.push_str(n),
            PatKind::Case { path, args } => {
                self.path(path);
                if let Some(args) = args {
                    self.out.push('(');
                    for (i, &a) in args.iter().enumerate() {
                        if i > 0 {
                            self.out.push_str(", ");
                        }
                        self.pat(a);
                    }
                    self.out.push(')');
                }
            }
            PatKind::Tuple(xs) => {
                self.out.push('(');
                for (i, &x) in xs.iter().enumerate() {
                    if i > 0 {
                        self.out.push_str(", ");
                    }
                    self.pat(x);
                }
                self.out.push(')');
            }
            PatKind::Named(n, q) => {
                let _ = write!(self.out, "{}: ", n.text);
                self.pat(*q);
            }
            PatKind::Is(n, t) => {
                let _ = write!(self.out, "{} is ", n.text);
                self.ty(*t);
            }
            PatKind::Lit(l) => self.lit(l),
            PatKind::Range(a, b) => {
                self.lit(a);
                self.out.push_str("..");
                self.lit(b);
            }
        }
    }
}

//! Syntax tree to typed program: resolves names and works out types. Every
//! mistake it finds is a compile error, collected so one run shows them all.
//!
//! The parser reads every form in language.md. This checker takes the built
//! ones; a planned form is an error that names it, until it is built.
//!
//! Types flow both ways: an expression is checked with the type its place
//! wants, when the place says one, so `.Neon` knows its enum and `[:]` its
//! map.

use std::collections::HashMap;

use crate::diag::Diagnostic;
use crate::roblox::{self, Member, Sig, api};
use crate::source::Span;
use crate::syntax::tree::{
    self, Arg, AssignOp, Cond, DeclKind, Else, ExprId, ExprKind, PatKind, PrefixOp, StmtId,
    StmtKind, Tree, TypeKind,
};
use crate::typed::*;
use crate::types::{BOOL, ERROR, INT, NEVER, NIL, NUMBER, STRING, Ty, TypeId, UNIT};

pub fn check(tree: &Tree) -> Result<Program, Vec<Diagnostic>> {
    let mut c = Checker {
        tree,
        p: Program::default(),
        scopes: vec![HashMap::new()],
        top: HashMap::new(),
        diags: Vec::new(),
        fns: vec![FnCtx {
            ret: None,
            loops: 0,
        }],
    };
    c.declare_top();
    let body = c.block_stmts(&tree.top, Want::Nothing, Span::default());
    c.p.body = body;
    if c.diags.is_empty() {
        c.top_level_order();
    }
    if c.diags.is_empty() {
        Ok(c.p)
    } else {
        c.diags.sort_by_key(|d| d.span.start);
        Err(c.diags)
    }
}

/// What a block's last line is for.
#[derive(Clone, Copy, PartialEq)]
enum Want {
    /// Nothing: every line is a statement.
    Nothing,
    /// A value, of this type if the place says one.
    Value(Option<TypeId>),
}

#[derive(Clone, Copy)]
enum Binding {
    Local(LocalId),
    Fn(FnId),
    Struct(StructId),
}

/// The function being checked.
struct FnCtx {
    /// What `return` gives back; `None` at the top level, where `return` is
    /// not allowed.
    ret: Option<TypeId>,
    /// How many loops `break` and `continue` are inside.
    loops: u32,
}

/// Names that are not values but hold values: `math`, `Vector3`, `Enum`,
/// `Enum.PartType`.
#[derive(Clone, Copy)]
enum Space {
    Library(usize),
    DataType(usize),
    Enums,
    Enum(usize),
}

struct Checker<'a> {
    tree: &'a Tree,
    p: Program,
    /// Locals by name, innermost scope last. A later `let` of the same name
    /// hides the earlier one from then on.
    scopes: Vec<HashMap<String, LocalId>>,
    /// Functions and structs of the file, seen from everywhere in it.
    top: HashMap<String, Binding>,
    diags: Vec<Diagnostic>,
    fns: Vec<FnCtx>,
}

fn decl_name(d: &DeclKind) -> &'static str {
    match d {
        DeclKind::Let { .. } => "a pattern after `let`",
        DeclKind::Var { .. } => "`var` without a value",
        DeclKind::Fn(_) => "this kind of `fn`",
        DeclKind::Struct { .. } => "this kind of `struct`",
        DeclKind::Enum { .. } => "`enum`",
        DeclKind::Trait { .. } => "`trait`",
        DeclKind::Impl { .. } => "`impl`",
        DeclKind::TypeAlias { .. } => "`type`",
        DeclKind::Use { .. } | DeclKind::UseLuau { .. } => "`use`",
    }
}

fn expr_name(e: &ExprKind) -> &'static str {
    match e {
        ExprKind::Interp(_) => "a `{value}` in a string",
        ExprKind::SelfValue => "`self`",
        ExprKind::Unit => "`()`",
        ExprKind::Tuple(_) => "a tuple",
        ExprKind::List(_) => "a list",
        ExprKind::Map(_) => "a map with entries",
        ExprKind::Match { .. } => "`match`",
        ExprKind::Closure { .. } => "a function value, `|x| ...`",
        ExprKind::Prefix(PrefixOp::Await, _) => "`await`",
        ExprKind::Prefix(PrefixOp::Try, _) => "`try`",
        ExprKind::Is(..) => "`is`",
        ExprKind::As(..) => "`as`",
        ExprKind::OptField(..) => "`?.`",
        ExprKind::Unwrap(_) => "`!`",
        _ => "this form",
    }
}

impl<'a> Checker<'a> {
    /// The top level runs line by line, so a line there can use only the
    /// functions declared above it, and the functions those use.
    fn top_level_order(&mut self) {
        let p = &self.p;
        let mut declared_at = vec![usize::MAX; p.fns.len()];
        for (i, s) in p.body.stmts.iter().enumerate() {
            if let TStmt::Fn { f, .. } = s {
                declared_at[*f as usize] = i;
            }
        }
        let uses = |b: &Block| {
            let mut out = Vec::new();
            p.each_expr_in_block(b, &mut |e| {
                if let TExprKind::Fn(f) = p.expr(e).kind {
                    out.push((f, p.expr(e).span));
                }
            });
            out
        };
        let calls: Vec<Vec<FnId>> = p
            .fns
            .iter()
            .map(|f| uses(&f.body).into_iter().map(|(g, _)| g).collect())
            .collect();
        let mut errors = Vec::new();
        for (i, s) in p.body.stmts.iter().enumerate() {
            if matches!(s, TStmt::Fn { .. }) {
                continue;
            }
            let mut direct = Vec::new();
            p.each_expr_in_stmt(s, &mut |e| {
                if let TExprKind::Fn(f) = p.expr(e).kind {
                    direct.push((f, p.expr(e).span));
                }
            });
            for (f, span) in direct {
                // Everything `f` uses, and what those use.
                let mut seen = vec![false; p.fns.len()];
                let mut stack = vec![(f, f)];
                while let Some((via, g)) = stack.pop() {
                    if std::mem::replace(&mut seen[g as usize], true) {
                        continue;
                    }
                    if declared_at[g as usize] > i {
                        let name = &p.fns[g as usize].name;
                        let msg = if g == f {
                            format!(
                                "`{name}` is declared further down, and the top level runs in order"
                            )
                        } else {
                            format!(
                                "`{}` uses `{name}`, which is declared further down, and the top level runs in order",
                                p.fns[via as usize].name
                            )
                        };
                        errors.push(
                            Diagnostic::new(span, msg)
                                .help(format!("move this line below `fn {name}`")),
                        );
                        break;
                    }
                    for &h in &calls[g as usize] {
                        stack.push((g, h));
                    }
                }
            }
        }
        self.diags.extend(errors);
    }

    // ---- Messages ----

    fn error(&mut self, span: Span, msg: impl Into<String>) {
        self.diags.push(Diagnostic::new(span, msg));
    }

    fn planned(&mut self, span: Span, what: &str) {
        self.diags.push(
            Diagnostic::new(span, format!("{what} is planned, not built yet"))
                .help("language.md lists what is built and what is planned"),
        );
    }

    fn name_of(&self, ty: TypeId) -> String {
        self.p.types.name(ty)
    }

    fn err_expr(&mut self, span: Span) -> TExprId {
        self.p.add(TExprKind::Error, ERROR, span)
    }

    /// Checks that `e` fits `want`, with a message naming both if not.
    fn expect(&mut self, e: TExprId, want: TypeId) {
        let ty = self.p.expr(e).ty;
        if !self.p.types.fits(ty, want) {
            let span = self.p.expr(e).span;
            let mut d = Diagnostic::new(
                span,
                format!(
                    "expected {}, and this is {}",
                    self.name_of(want),
                    self.name_of(ty)
                ),
            );
            let inner = self.p.types.strip_optional(ty);
            if self.p.types.fits(inner, want) {
                d = d.help("it may be nil: handle that with `??`");
            } else if let (Ty::Class(have), Ty::Class(need)) =
                (self.p.types.get(inner), self.p.types.get(want))
                && api().is_a(*need as usize, *have as usize)
            {
                let need = self.name_of(want);
                d = d.help(format!(
                    "it may be another kind of {}: check with `as? {need}`, as in `x as? {need} ?? return`",
                    self.name_of(inner)
                ));
            }
            self.diags.push(d);
        }
    }

    fn expr_to(&mut self, id: ExprId, want: TypeId) -> TExprId {
        let e = self.expr(id, Some(want));
        self.expect(e, want);
        e
    }

    // ---- Names ----

    fn lookup(&self, name: &str) -> Option<Binding> {
        for scope in self.scopes.iter().rev() {
            if let Some(&l) = scope.get(name) {
                return Some(Binding::Local(l));
            }
        }
        self.top.get(name).copied()
    }

    fn new_local(&mut self, name: &str, ty: TypeId, mutable: bool, span: Span) -> LocalId {
        let id = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name: name.to_string(),
            ty,
            mutable,
            span,
        });
        if name != "_" {
            self.scopes.last_mut().unwrap().insert(name.to_string(), id);
        }
        id
    }

    /// The known name closest in spelling to a mistyped one, if any is close.
    fn nearest<'n>(wrong: &str, known: impl Iterator<Item = &'n str>) -> Option<String> {
        let limit = (wrong.chars().count() / 3).max(1);
        known
            .map(|k| (edit_distance(&wrong.to_lowercase(), &k.to_lowercase()), k))
            .filter(|&(d, _)| d <= limit)
            .min()
            .map(|(_, k)| k.to_string())
    }

    fn unknown_name(&mut self, name: &str, span: Span) -> TExprId {
        let api = api();
        let locals: Vec<String> = self
            .scopes
            .iter()
            .flat_map(|s| s.keys().cloned())
            .chain(self.top.keys().cloned())
            .collect();
        let near = Self::nearest(
            name,
            locals
                .iter()
                .map(String::as_str)
                .chain(Builtin::ALL.iter().map(|b| b.name()))
                .chain(
                    api.classes
                        .iter()
                        .filter(|c| c.service || c.creatable)
                        .map(|c| c.name.as_str()),
                )
                .chain(api.datatypes.iter().map(|d| d.name.as_str()))
                .chain(api.libraries.iter().map(|l| l.name.as_str()))
                .chain(["workspace", "game", "Enum", "after"]),
        );
        let mut d = Diagnostic::new(span, format!("no name `{name}` here"));
        if let Some(near) = near {
            d = d.help(format!("did you mean `{near}`?"));
        }
        self.diags.push(d);
        self.err_expr(span)
    }

    // ---- Types written in the code ----

    fn ty(&mut self, id: tree::TypeId) -> TypeId {
        let t = self.tree.ty(id);
        let span = t.span;
        match &t.kind {
            TypeKind::Path(path, args) if args.is_empty() => {
                let names: Vec<&str> = path.iter().map(|n| n.text.as_str()).collect();
                self.named_type(&names, span)
            }
            TypeKind::Path(..) => {
                self.planned(span, "a generic type");
                ERROR
            }
            TypeKind::List(t) => {
                let t = self.ty(*t);
                self.p.types.add(Ty::List(t))
            }
            TypeKind::Map(k, v) => {
                let (k, v) = (self.ty(*k), self.ty(*v));
                self.p.types.add(Ty::Map(k, v))
            }
            TypeKind::Unit => UNIT,
            TypeKind::Optional(t) => {
                let t = self.ty(*t);
                self.p.types.optional(t)
            }
            TypeKind::Tuple(_) => {
                self.planned(span, "a tuple type");
                ERROR
            }
            TypeKind::Fn(ps, r) => {
                let ps = ps.iter().map(|p| self.ty(*p)).collect();
                let r = r.map_or(UNIT, |r| self.ty(r));
                self.p.types.add(Ty::Fn(ps, r))
            }
        }
    }

    fn named_type(&mut self, names: &[&str], span: Span) -> TypeId {
        let api = api();
        match names {
            ["int"] => INT,
            ["number"] => NUMBER,
            ["string"] => STRING,
            ["bool"] => BOOL,
            [name] => {
                if let Some(Binding::Struct(s)) = self.top.get(*name) {
                    return self.p.types.add(Ty::Struct(*s));
                }
                if let Some(c) = api.class(name) {
                    return self.p.types.add(Ty::Class(c as u32));
                }
                if let Some(&d) = api.datatype_index.get(*name) {
                    return self.p.types.add(Ty::Data(d as u32));
                }
                let near = Self::nearest(
                    name,
                    ["int", "number", "string", "bool"]
                        .into_iter()
                        .chain(api.classes.iter().map(|c| c.name.as_str()))
                        .chain(api.datatypes.iter().map(|d| d.name.as_str()))
                        .chain(self.top.keys().map(String::as_str)),
                );
                let mut d = Diagnostic::new(span, format!("no type `{name}`"));
                if let Some(near) = near {
                    d = d.help(format!("did you mean `{near}`?"));
                }
                self.diags.push(d);
                ERROR
            }
            ["Enum", name] => match api.enum_index.get(*name) {
                Some(&e) => self.p.types.add(Ty::Enum(e as u32)),
                None => {
                    self.error(span, format!("Roblox has no enum `{name}`"));
                    ERROR
                }
            },
            _ => {
                self.error(span, format!("no type `{}`", names.join(".")));
                ERROR
            }
        }
    }

    // ---- The file's functions and structs ----

    /// Names every struct and function of the top level first, so the code
    /// can use them in any order.
    fn declare_top(&mut self) {
        let tree = self.tree;
        // Struct names first, then their fields, which may name each other.
        let mut structs = Vec::new();
        for &id in &tree.top {
            if let StmtKind::Decl {
                attrs,
                mods,
                decl:
                    DeclKind::Struct {
                        name,
                        generics,
                        supers,
                        members,
                    },
            } = &tree.stmt(id).kind
            {
                if !attrs.is_empty()
                    || !mods.is_empty()
                    || !generics.is_empty()
                    || !supers.is_empty()
                {
                    continue; // named as planned when the statement is reached
                }
                if self.top.contains_key(&name.text) {
                    self.error(name.span, format!("`{}` is already declared", name.text));
                    continue;
                }
                let sid = self.p.structs.len() as StructId;
                self.p.structs.push(StructDef {
                    name: name.text.clone(),
                    fields: Vec::new(),
                });
                self.p.types.struct_names.push(name.text.clone());
                self.top.insert(name.text.clone(), Binding::Struct(sid));
                structs.push((sid, members));
            }
        }
        for (sid, members) in structs {
            let mut fields = Vec::new();
            for m in members {
                match m {
                    tree::Member::Field { name, ty, default } => {
                        let t = self.ty(*ty);
                        if fields
                            .iter()
                            .any(|(n, _, _): &(String, _, _)| *n == name.text)
                        {
                            self.error(name.span, format!("`{}` is already a field", name.text));
                        }
                        let d = default.map(|d| self.expr_to(d, t));
                        fields.push((name.text.clone(), t, d));
                    }
                    tree::Member::Method(m) => self.planned(m.f.name.span, "a method"),
                }
            }
            self.p.structs[sid as usize].fields = fields;
        }
        for &id in &tree.top {
            if let StmtKind::Decl {
                attrs,
                mods,
                decl: DeclKind::Fn(f),
            } = &tree.stmt(id).kind
                && attrs.is_empty()
                && mods.is_empty()
            {
                if self.top.contains_key(&f.name.text) {
                    self.error(
                        f.name.span,
                        format!("`{}` is already declared", f.name.text),
                    );
                    continue;
                }
                if let Some(fid) = self.fn_signature(f) {
                    self.top.insert(f.name.text.clone(), Binding::Fn(fid));
                }
            }
        }
    }

    /// A function's parameters and result, before its body is checked.
    fn fn_signature(&mut self, f: &tree::FnDecl) -> Option<FnId> {
        if !f.generics.is_empty() {
            self.planned(f.name.span, "a generic function");
            return None;
        }
        let mut params = Vec::new();
        for p in &f.params {
            if p.is_self {
                self.planned(p.name.span, "`self`");
                return None;
            }
            if p.default.is_some() {
                self.planned(p.name.span, "a parameter's default value");
            }
            let ty = match p.ty {
                Some(t) => self.ty(t),
                None => {
                    self.error(
                        p.name.span,
                        format!("`{}` needs a type: `{}: int`", p.name.text, p.name.text),
                    );
                    ERROR
                }
            };
            let id = self.p.locals.len() as LocalId;
            self.p.locals.push(Local {
                name: p.name.text.clone(),
                ty,
                mutable: false,
                span: p.name.span,
            });
            params.push(id);
        }
        let ret = f.ret.map_or(UNIT, |r| self.ty(r));
        let fid = self.p.fns.len() as FnId;
        self.p.fns.push(Function {
            name: f.name.text.clone(),
            params,
            ret,
            body: Block::default(),
            span: f.name.span,
        });
        Some(fid)
    }

    fn fn_body(&mut self, fid: FnId, body: &tree::Block) {
        let f = &self.p.fns[fid as usize];
        let (params, ret) = (f.params.clone(), f.ret);
        self.scopes.push(HashMap::new());
        for &l in &params {
            let name = self.p.locals[l as usize].name.clone();
            self.scopes.last_mut().unwrap().insert(name, l);
        }
        self.fns.push(FnCtx {
            ret: Some(ret),
            loops: 0,
        });
        let want = if ret == UNIT {
            Want::Nothing
        } else {
            Want::Value(Some(ret))
        };
        let b = self.block_stmts(&body.stmts, want, body.span);
        if ret != UNIT {
            match b.tail {
                Some(t) if self.p.expr(t).ty == UNIT => {
                    let name = self.p.fns[fid as usize].name.clone();
                    let span = self.p.expr(t).span;
                    self.error(
                        span,
                        format!(
                            "`{name}` gives back {}, but its last line gives no value",
                            self.name_of(ret)
                        ),
                    );
                }
                Some(t) => self.expect(t, ret),
                None if !self.ends_in_jump(&b) => {
                    let name = self.p.fns[fid as usize].name.clone();
                    self.error(
                        body.span,
                        format!(
                            "`{name}` gives back {}, but its last line gives no value",
                            self.name_of(ret)
                        ),
                    );
                }
                None => {}
            }
        }
        self.fns.pop();
        self.scopes.pop();
        self.p.fns[fid as usize].body = b;
    }

    /// Whether a block always leaves by `return`, `break` or `continue`.
    fn ends_in_jump(&self, b: &Block) -> bool {
        b.stmts.last().is_some_and(|s| match s {
            TStmt::Expr { expr, .. } => self.p.expr(*expr).ty == NEVER,
            _ => false,
        })
    }

    // ---- Blocks and statements ----

    fn block(&mut self, b: &tree::Block, want: Want) -> Block {
        self.scopes.push(HashMap::new());
        let out = self.block_stmts(&b.stmts, want, b.span);
        self.scopes.pop();
        out
    }

    fn block_stmts(&mut self, stmts: &[StmtId], want: Want, _span: Span) -> Block {
        let mut out = Block::default();
        for (i, &id) in stmts.iter().enumerate() {
            let last = i + 1 == stmts.len();
            if last
                && let Want::Value(hint) = want
                && let StmtKind::Expr(e) = &self.tree.stmt(id).kind
            {
                // The caller checks the value against what it wants, and can
                // name what wanted it.
                out.tail = Some(self.expr(*e, hint));
                continue;
            }
            self.stmt(id, &mut out);
        }
        out
    }

    fn stmt(&mut self, id: StmtId, out: &mut Block) {
        let stmt = self.tree.stmt(id);
        let span = stmt.span;
        match &stmt.kind {
            StmtKind::Decl { attrs, mods, decl } if attrs.is_empty() && mods.is_empty() => {
                self.decl(decl, span, out)
            }
            StmtKind::Decl { attrs, mods, .. } => {
                let at = attrs
                    .first()
                    .map(|a| a.span)
                    .or(mods.first().map(|m| m.span))
                    .unwrap_or(span);
                self.planned(at, "a game form or `@` option before a declaration");
            }
            StmtKind::Expr(e) => {
                let expr = match &self.tree.expr(*e).kind {
                    // An `if` on its own line: its branches give no value.
                    ExprKind::If { cond, then, els } => {
                        let s = self.tree.expr(*e).span;
                        self.if_(cond, then, els.as_ref(), None, false, s)
                    }
                    _ => self.expr(*e, None),
                };
                self.unused(expr);
                out.stmts.push(TStmt::Expr { expr, span });
            }
            StmtKind::Block(_) => self.planned(span, "a block on its own"),
            StmtKind::Assign(op, target, value) => self.assign(*op, *target, *value, span, out),
            StmtKind::Passed {
                callee,
                params,
                block,
            } => self.passed(*callee, params.as_deref(), block, span, out),
            StmtKind::On {
                signal,
                params,
                block,
            } => self.on(*signal, params.as_deref(), block, span, out),
            StmtKind::While(cond, body) => {
                let Cond::Expr(c) = cond else {
                    self.planned(span, "`while let`");
                    return;
                };
                let cond = self.expr_to(*c, BOOL);
                self.fns.last_mut().unwrap().loops += 1;
                let body = self.block(body, Want::Nothing);
                self.fns.last_mut().unwrap().loops -= 1;
                out.stmts.push(TStmt::While { cond, body, span });
            }
            StmtKind::For(pat, iter, body) => self.for_(*pat, *iter, body, span, out),
            StmtKind::Loop(body) => {
                let cond = self.p.add(TExprKind::Bool(true), BOOL, span);
                self.fns.last_mut().unwrap().loops += 1;
                let body = self.block(body, Want::Nothing);
                self.fns.last_mut().unwrap().loops -= 1;
                out.stmts.push(TStmt::While { cond, body, span });
            }
        }
    }

    /// An expression on its own line must do something.
    fn unused(&mut self, e: TExprId) {
        let x = self.p.expr(e);
        let used = match &x.kind {
            TExprKind::Call(..)
            | TExprKind::Method(..)
            | TExprKind::Static(..)
            | TExprKind::Builtin(..)
            | TExprKind::Remove(..)
            | TExprKind::NewInstance(..)
            | TExprKind::Return(_)
            | TExprKind::Break
            | TExprKind::Continue
            | TExprKind::If { .. }
            | TExprKind::Error => true,
            TExprKind::Coalesce(_, b) => self.p.expr(*b).ty == NEVER,
            _ => x.ty == ERROR,
        };
        if !used {
            let span = x.span;
            self.error(span, "this value is not used");
        }
    }

    fn decl(&mut self, decl: &DeclKind, span: Span, out: &mut Block) {
        match decl {
            DeclKind::Let { pat, ty, value } => {
                let pat = self.tree.pat(*pat);
                let PatKind::Name(name) = &pat.kind else {
                    self.planned(pat.span, "a pattern after `let`");
                    return;
                };
                let (name, name_span) = (name.clone(), pat.span);
                self.binding(&name, name_span, *ty, Some(*value), false, span, out);
            }
            DeclKind::Var {
                name,
                ty,
                value: Some(value),
            } => self.binding(&name.text, name.span, *ty, Some(*value), true, span, out),
            DeclKind::Fn(f) => {
                let Some(body) = &f.body else {
                    self.error(f.name.span, format!("`{}` needs a body", f.name.text));
                    return;
                };
                let fid = match self.top.get(&f.name.text) {
                    Some(Binding::Fn(fid)) if self.p.fns[*fid as usize].span == f.name.span => *fid,
                    _ => {
                        self.planned(f.name.span, "a function inside a block");
                        return;
                    }
                };
                self.fn_body(fid, body);
                out.stmts.push(TStmt::Fn { f: fid, span });
            }
            DeclKind::Struct {
                name,
                generics,
                supers,
                ..
            } => {
                if !generics.is_empty() {
                    self.planned(name.span, "a generic struct");
                } else if !supers.is_empty() {
                    self.planned(name.span, "a struct with a base, `struct X: BasePart`");
                } else if self.scopes.len() > 1
                    && !matches!(self.top.get(&name.text), Some(Binding::Struct(_)))
                {
                    self.planned(name.span, "a struct inside a block");
                }
            }
            other => self.planned(span, decl_name(other)),
        }
    }

    #[allow(clippy::too_many_arguments)]
    fn binding(
        &mut self,
        name: &str,
        name_span: Span,
        ty: Option<tree::TypeId>,
        value: Option<ExprId>,
        mutable: bool,
        span: Span,
        out: &mut Block,
    ) {
        let declared = ty.map(|t| self.ty(t));
        let Some(value) = value else { return };
        let v = match declared {
            Some(t) => self.expr_to(value, t),
            None => self.expr(value, None),
        };
        let vty = self.p.expr(v).ty;
        let ty = match declared {
            Some(t) => t,
            None => {
                match self.p.types.get(vty) {
                    Ty::Unit => {
                        let s = self.p.expr(v).span;
                        self.error(
                            s,
                            format!("`{name}` would hold nothing: this gives no value"),
                        );
                    }
                    Ty::Nil => {
                        let s = self.p.expr(v).span;
                        self.error(
                            s,
                            format!("`{name}` needs a type to hold nil: `{name}: Part? = nil`"),
                        );
                    }
                    Ty::Never => {
                        let s = self.p.expr(v).span;
                        self.error(s, format!("`{name}` would never get a value"));
                    }
                    _ => {}
                }
                vty
            }
        };
        if matches!(self.p.expr(v).kind, TExprKind::Fn(_)) {
            let s = self.p.expr(v).span;
            self.planned(s, "a function held in a name");
        }
        let local = self.new_local(name, ty, mutable, name_span);
        out.stmts.push(TStmt::Let {
            local,
            value: v,
            span,
        });
    }

    fn assign(&mut self, op: AssignOp, target: ExprId, value: ExprId, span: Span, out: &mut Block) {
        let t = self.tree.expr(target);
        let tspan = t.span;
        let (place, ty) = match &t.kind {
            ExprKind::Name(name) => match self.lookup(name) {
                Some(Binding::Local(l)) => {
                    let local = &self.p.locals[l as usize];
                    if !local.mutable {
                        let msg = format!("`{name}` is a `let`, which never changes");
                        let help = format!("declare it with `var {name}` to change it");
                        self.diags.push(Diagnostic::new(tspan, msg).help(help));
                    }
                    (Place::Local(l), local.ty)
                }
                Some(_) => {
                    self.error(tspan, format!("`{name}` cannot be changed"));
                    return;
                }
                None => {
                    self.unknown_name(name, tspan);
                    return;
                }
            },
            ExprKind::Field(obj, field) => {
                let o = self.expr(*obj, None);
                let oty = self.p.expr(o).ty;
                match self.p.types.get(oty).clone() {
                    Ty::Class(c) => match api().member(c as usize, &field.text) {
                        Some((_, Member::Prop { ty, readonly })) => {
                            if *readonly {
                                self.error(
                                    field.span,
                                    format!("`{}` can be read but not set", field.text),
                                );
                            }
                            let ty = self.p.types.from_api(ty);
                            (Place::Field(o, field.text.clone()), ty)
                        }
                        Some(_) => {
                            self.error(field.span, format!("`{}` is not a property", field.text));
                            return;
                        }
                        None => {
                            self.no_member(c as usize, field);
                            return;
                        }
                    },
                    Ty::Struct(_) => {
                        self.planned(tspan, "changing a struct's field");
                        return;
                    }
                    Ty::Error => return,
                    _ => {
                        let msg =
                            format!("{} has no field `{}` to set", self.name_of(oty), field.text);
                        self.error(field.span, msg);
                        return;
                    }
                }
            }
            ExprKind::Index(obj, keys) if keys.len() == 1 => {
                let o = self.expr(*obj, None);
                let oty = self.p.expr(o).ty;
                match self.p.types.get(oty).clone() {
                    Ty::Map(k, v) => {
                        let key = self.expr_to(keys[0], k);
                        (Place::Index(o, key), v)
                    }
                    Ty::Error => return,
                    _ => {
                        let msg = format!("{} cannot be indexed", self.name_of(oty));
                        self.error(tspan, msg);
                        return;
                    }
                }
            }
            _ => {
                self.error(tspan, "this cannot be changed");
                return;
            }
        };
        let value = if op == AssignOp::Set {
            self.expr_to(value, ty)
        } else {
            let bop = match op {
                AssignOp::Add => tree::BinOp::Add,
                AssignOp::Sub => tree::BinOp::Sub,
                AssignOp::Mul => tree::BinOp::Mul,
                AssignOp::Div => tree::BinOp::Div,
                AssignOp::FloorDiv => tree::BinOp::FloorDiv,
                AssignOp::Mod => tree::BinOp::Mod,
                AssignOp::Pow => tree::BinOp::Pow,
                AssignOp::Set => unreachable!(),
            };
            let current = match &place {
                Place::Local(l) => self.p.add(TExprKind::Local(*l), ty, tspan),
                Place::Field(o, f) => self.p.add(TExprKind::Field(*o, f.clone()), ty, tspan),
                Place::Index(o, k) => {
                    self.planned(tspan, "changing a map's entry with `+=`");
                    let _ = (o, k);
                    return;
                }
            };
            let rhs = self.expr(value, Some(ty));
            let e = self.arith(bop, current, rhs, span);
            let got = self.p.expr(e).ty;
            if !self.p.types.fits(got, ty) {
                let (holds, gives) = (self.name_of(ty), self.name_of(got));
                let d = Diagnostic::new(
                    span,
                    format!("this holds {holds}, and this change gives {gives}"),
                );
                let d = if ty == INT && got == NUMBER {
                    d.help("a number written whole is an int: give it a type, as in `var x: number = 3`")
                } else {
                    d
                };
                self.diags.push(d);
            }
            e
        };
        out.stmts.push(TStmt::Assign { place, value, span });
    }

    /// `after(5) { ... }`.
    fn passed(
        &mut self,
        callee: ExprId,
        params: Option<&[tree::Param]>,
        block: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        let c = self.tree.expr(callee);
        if let ExprKind::Call(f, args) = &c.kind
            && let ExprKind::Name(name) = &self.tree.expr(*f).kind
            && name == "after"
            && self.lookup(name).is_none()
        {
            if params.is_some() {
                self.error(span, "`after` gives its block no values");
            }
            if args.len() != 1 || args[0].name.is_some() {
                self.error(
                    c.span,
                    "`after` takes one value, the seconds to wait: `after(5)`",
                );
                return;
            }
            let delay = self.expr_to(args[0].value, NUMBER);
            let body = self.handler(&[], block);
            out.stmts.push(TStmt::After { delay, body, span });
            return;
        }
        self.planned(span, "this call followed by a block");
    }

    /// The body of a handler, which runs later: its own function, where
    /// `return` leaves the handler.
    fn handler(&mut self, params: &[(LocalId, String)], block: &tree::Block) -> Block {
        self.scopes.push(HashMap::new());
        for (l, name) in params {
            if name != "_" {
                self.scopes.last_mut().unwrap().insert(name.clone(), *l);
            }
        }
        self.fns.push(FnCtx {
            ret: Some(UNIT),
            loops: 0,
        });
        let b = self.block_stmts(&block.stmts, Want::Nothing, block.span);
        self.fns.pop();
        self.scopes.pop();
        b
    }

    /// `on signal |a, b| { ... }`.
    fn on(
        &mut self,
        signal: ExprId,
        params: Option<&[tree::Param]>,
        block: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        let s = self.expr(signal, None);
        let sty = self.p.expr(s).ty;
        let given = match self.p.types.get(sty).clone() {
            Ty::Signal(ps) => ps,
            Ty::Error => return,
            _ => {
                let msg = format!(
                    "`on` needs an event, such as `part.Touched`, and this is {}",
                    self.name_of(sty)
                );
                let at = self.p.expr(s).span;
                self.error(at, msg);
                return;
            }
        };
        let params = params.unwrap_or(&[]);
        if params.len() > given.len() {
            let at = params[given.len()].name.span;
            let msg = format!(
                "this event gives {} value{}",
                given.len(),
                if given.len() == 1 { "" } else { "s" }
            );
            self.error(at, msg);
        }
        let mut locals = Vec::new();
        for (p, &ty) in params.iter().zip(&given) {
            if let Some(t) = p.ty {
                let written = self.ty(t);
                if !self.p.types.fits(ty, written) {
                    let msg = format!(
                        "this event gives {}, not {}",
                        self.name_of(ty),
                        self.name_of(written)
                    );
                    self.error(p.name.span, msg);
                }
            }
            let id = self.p.locals.len() as LocalId;
            self.p.locals.push(Local {
                name: p.name.text.clone(),
                ty,
                mutable: false,
                span: p.name.span,
            });
            locals.push((id, p.name.text.clone()));
        }
        let body = self.handler(&locals, block);
        out.stmts.push(TStmt::On {
            signal: s,
            params: locals.into_iter().map(|(l, _)| l).collect(),
            body,
            span,
        });
    }

    fn for_(
        &mut self,
        pat: tree::PatId,
        iter: ExprId,
        body: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        let it = self.tree.expr(iter);
        let ExprKind::Binary(tree::BinOp::Range, from, to) = &it.kind else {
            let list = self.expr(iter, None);
            let lty = self.p.expr(list).ty;
            let item = match self.p.types.get(lty).clone() {
                Ty::List(t) => t,
                Ty::Error => ERROR,
                Ty::Map(..) => {
                    self.planned(it.span, "`for` over a map");
                    return;
                }
                _ => {
                    let msg = format!(
                        "`for` goes over a range, `1..10`, or a list, and this is {}",
                        self.name_of(lty)
                    );
                    self.error(it.span, msg);
                    return;
                }
            };
            let p = self.tree.pat(pat);
            let PatKind::Name(name) = &p.kind else {
                self.planned(p.span, "this pattern after `for`");
                return;
            };
            self.scopes.push(HashMap::new());
            let var = (name != "_").then(|| self.new_local(name, item, false, p.span));
            self.fns.last_mut().unwrap().loops += 1;
            let body = self.block_stmts(&body.stmts, Want::Nothing, body.span);
            self.fns.last_mut().unwrap().loops -= 1;
            self.scopes.pop();
            out.stmts.push(TStmt::Each {
                var,
                list,
                body,
                span,
            });
            return;
        };
        let from = self.expr_to(*from, INT);
        let to = self.expr_to(*to, INT);
        let p = self.tree.pat(pat);
        let PatKind::Name(name) = &p.kind else {
            self.planned(p.span, "this pattern after `for`");
            return;
        };
        self.scopes.push(HashMap::new());
        let var = (name != "_").then(|| self.new_local(name, INT, false, p.span));
        self.fns.last_mut().unwrap().loops += 1;
        let body = self.block_stmts(&body.stmts, Want::Nothing, body.span);
        self.fns.last_mut().unwrap().loops -= 1;
        self.scopes.pop();
        out.stmts.push(TStmt::Range {
            var,
            from,
            to,
            body,
            span,
        });
    }

    // ---- Expressions ----

    fn expr(&mut self, id: ExprId, hint: Option<TypeId>) -> TExprId {
        let e = self.tree.expr(id);
        let span = e.span;
        match &e.kind {
            ExprKind::Number(n, whole) => {
                let ty = if *whole { INT } else { NUMBER };
                self.p.add(TExprKind::Number(*n), ty, span)
            }
            ExprKind::String(s) => self.p.add(TExprKind::String(s.clone()), STRING, span),
            ExprKind::Bool(b) => self.p.add(TExprKind::Bool(*b), BOOL, span),
            ExprKind::Nil => {
                let ty = match hint {
                    Some(t) if self.p.types.is_optional(t) => t,
                    _ => NIL,
                };
                self.p.add(TExprKind::Nil, ty, span)
            }
            ExprKind::Name(name) => self.name(name, span),
            ExprKind::Map(entries) if entries.is_empty() => match hint.map(|t| self.p.types.get(t))
            {
                Some(Ty::Map(..)) => self.p.add(TExprKind::NewMap, hint.unwrap(), span),
                _ => {
                    self.error(
                        span,
                        "an empty map needs its type: `let scores: [Player: int] = [:]`",
                    );
                    self.err_expr(span)
                }
            },
            ExprKind::Case(name) => self.case(name, hint, span),
            ExprKind::If { cond, then, els } => {
                self.if_(cond, then, els.as_ref(), hint, true, span)
            }
            ExprKind::Return(value) => {
                let Some(ret) = self.fns.last().unwrap().ret else {
                    self.error(
                        span,
                        "`return` is for functions and handlers; this is the top level",
                    );
                    return self.err_expr(span);
                };
                let v = match value {
                    Some(v) => {
                        if ret == UNIT {
                            let s = self.tree.expr(*v).span;
                            self.error(s, "this function gives no value back");
                        }
                        Some(self.expr_to(*v, ret))
                    }
                    None => {
                        if ret != UNIT && ret != ERROR {
                            let msg = format!("`return` needs a value: {}", self.name_of(ret));
                            self.error(span, msg);
                        }
                        None
                    }
                };
                self.p.add(TExprKind::Return(v), NEVER, span)
            }
            ExprKind::Break | ExprKind::Continue => {
                if self.fns.last().unwrap().loops == 0 {
                    let word = if matches!(e.kind, ExprKind::Break) {
                        "break"
                    } else {
                        "continue"
                    };
                    self.error(span, format!("`{word}` needs a loop around it"));
                    return self.err_expr(span);
                }
                let kind = if matches!(e.kind, ExprKind::Break) {
                    TExprKind::Break
                } else {
                    TExprKind::Continue
                };
                self.p.add(kind, NEVER, span)
            }
            ExprKind::Binary(op, a, b) => self.binary(*op, *a, *b, hint, span),
            ExprKind::Prefix(PrefixOp::Neg, a) => {
                let a = self.expr(*a, hint);
                let ty = self.p.expr(a).ty;
                match self.p.types.get(ty) {
                    Ty::Int | Ty::Number | Ty::Error => self.p.add(TExprKind::Neg(a), ty, span),
                    Ty::Data(_) => self.p.add(TExprKind::Neg(a), ty, span),
                    _ => {
                        let msg = format!("`-` needs a number, and this is {}", self.name_of(ty));
                        let s = self.p.expr(a).span;
                        self.error(s, msg);
                        self.err_expr(span)
                    }
                }
            }
            ExprKind::Prefix(PrefixOp::Not, a) => {
                let a = self.expr_to(*a, BOOL);
                self.p.add(TExprKind::Not(a), BOOL, span)
            }
            ExprKind::AsOpt(value, ty) => {
                let v = self.expr(*value, None);
                let to = self.ty(*ty);
                let vty = self.p.expr(v).ty;
                let from = self.p.types.strip_optional(vty);
                match (self.p.types.get(from).clone(), self.p.types.get(to).clone()) {
                    (Ty::Class(a), Ty::Class(b)) => {
                        let api = api();
                        if !api.is_a(b as usize, a as usize) && !api.is_a(a as usize, b as usize) {
                            let msg =
                                format!("{} is never {}", self.name_of(from), self.name_of(to));
                            self.error(span, msg);
                        }
                        let name = api.classes[b as usize].name.clone();
                        let ty = self.p.types.optional(to);
                        self.p.add(TExprKind::AsClass(v, name), ty, span)
                    }
                    (Ty::Error, _) | (_, Ty::Error) => self.err_expr(span),
                    _ => {
                        self.planned(span, "`as?` other than from one Roblox class to another");
                        self.err_expr(span)
                    }
                }
            }
            ExprKind::Call(callee, args) => self.call(*callee, args, hint, span),
            ExprKind::Field(obj, field) => self.field(*obj, field, span),
            ExprKind::Index(obj, keys) => {
                let o = self.expr(*obj, None);
                let oty = self.p.expr(o).ty;
                match self.p.types.get(oty).clone() {
                    Ty::Map(k, v) if keys.len() == 1 => {
                        let key = self.expr_to(keys[0], k);
                        let ty = self.p.types.optional(v);
                        self.p.add(TExprKind::Index(o, key), ty, span)
                    }
                    Ty::Error => self.err_expr(span),
                    _ => {
                        let msg = format!("{} cannot be indexed", self.name_of(oty));
                        self.error(span, msg);
                        self.err_expr(span)
                    }
                }
            }
            other => {
                self.planned(span, expr_name(other));
                self.err_expr(span)
            }
        }
    }

    fn name(&mut self, name: &str, span: Span) -> TExprId {
        match self.lookup(name) {
            Some(Binding::Local(l)) => {
                let ty = self.p.locals[l as usize].ty;
                return self.p.add(TExprKind::Local(l), ty, span);
            }
            Some(Binding::Fn(f)) => {
                let f_ = &self.p.fns[f as usize];
                let params = f_
                    .params
                    .iter()
                    .map(|&l| self.p.locals[l as usize].ty)
                    .collect();
                let ty = self.p.types.add(Ty::Fn(params, f_.ret));
                return self.p.add(TExprKind::Fn(f), ty, span);
            }
            Some(Binding::Struct(_)) => {
                self.error(
                    span,
                    format!("`{name}` is a struct; make one with `{name}(field: value)`"),
                );
                return self.err_expr(span);
            }
            None => {}
        }
        let api = api();
        if Builtin::ALL.iter().any(|b| b.name() == name) {
            self.error(span, format!("`{name}` is a built-in function: call it"));
            return self.err_expr(span);
        }
        if let Some(c) = api.class(name)
            && api.classes[c].service
        {
            let ty = self.p.types.add(Ty::Class(c as u32));
            return self.p.add(TExprKind::Service(name.to_string()), ty, span);
        }
        if let Some(roblox::Global::Value(t)) = api.globals.get(name)
            && !matches!(t, roblox::ApiType::Any)
            && matches!(name, "workspace" | "game" | "script")
        {
            let ty = self.p.types.from_api(t);
            return self.p.add(TExprKind::Global(name.to_string()), ty, span);
        }
        if api.library_index.contains_key(name)
            || api.datatype_index.contains_key(name)
            || name == "Enum"
        {
            self.error(
                span,
                format!("`{name}` holds functions and values; use one: `{name}.…`"),
            );
            return self.err_expr(span);
        }
        if api.class(name).is_some_and(|c| api.classes[c].creatable) {
            self.error(
                span,
                format!("`{name}` is a class; make one with `{name}(Name: \"x\")`"),
            );
            return self.err_expr(span);
        }
        self.unknown_name(name, span)
    }

    /// What a name that is not a value holds: `math`, `Vector3`, `Enum`.
    fn space(&self, id: ExprId) -> Option<Space> {
        let api = api();
        match &self.tree.expr(id).kind {
            ExprKind::Name(n) if self.lookup(n).is_none() => {
                if n == "Enum" {
                    Some(Space::Enums)
                } else if let Some(&l) = api.library_index.get(n.as_str()) {
                    Some(Space::Library(l))
                } else {
                    api.datatype_index
                        .get(n.as_str())
                        .map(|&d| Space::DataType(d))
                }
            }
            ExprKind::Field(obj, f) => match self.space(*obj)? {
                Space::Enums => api.enum_index.get(&f.text).map(|&e| Space::Enum(e)),
                _ => None,
            },
            _ => None,
        }
    }

    fn case(&mut self, name: &tree::Name, hint: Option<TypeId>, span: Span) -> TExprId {
        let want = hint.map(|t| self.p.types.strip_optional(t));
        match want.map(|t| self.p.types.get(t).clone()) {
            Some(Ty::Enum(e)) => self.enum_item(e as usize, name, want.unwrap(), span),
            Some(Ty::Error) => self.err_expr(span),
            _ => {
                self.error(
                    span,
                    format!(
                        "`.{}` needs to know its enum here: write it whole, `Enum.Material.{}`",
                        name.text, name.text
                    ),
                );
                self.err_expr(span)
            }
        }
    }

    fn enum_item(&mut self, e: usize, item: &tree::Name, ty: TypeId, span: Span) -> TExprId {
        let en = &api().enums[e];
        if !en.items.iter().any(|(n, _)| *n == item.text) {
            let near = Self::nearest(&item.text, en.items.iter().map(|(n, _)| n.as_str()));
            let mut d = Diagnostic::new(
                item.span,
                format!("`Enum.{}` has no `{}`", en.name, item.text),
            );
            if let Some(near) = near {
                d = d.help(format!("did you mean `{near}`?"));
            }
            self.diags.push(d);
            return self.err_expr(span);
        }
        self.p.add(
            TExprKind::EnumItem(en.name.clone(), item.text.clone()),
            ty,
            span,
        )
    }

    fn no_member(&mut self, class: usize, field: &tree::Name) {
        let api = api();
        let names = api.member_names(class);
        let near = Self::nearest(&field.text, names.into_iter());
        let mut d = Diagnostic::new(
            field.span,
            format!("{} has no `{}`", api.classes[class].name, field.text),
        );
        if let Some(near) = near {
            d = d.help(format!("did you mean `{near}`?"));
        }
        self.diags.push(d);
    }

    fn field(&mut self, obj: ExprId, field: &tree::Name, span: Span) -> TExprId {
        let api = api();
        match self.space(obj) {
            Some(Space::Library(l)) => {
                let lib = &api.libraries[l];
                if let Some(t) = lib.consts.get(&field.text) {
                    let ty = self.p.types.from_api(t);
                    return self.p.add(
                        TExprKind::Global(format!("{}.{}", lib.name, field.text)),
                        ty,
                        span,
                    );
                }
                if lib.functions.iter().any(|(n, _)| *n == field.text) {
                    self.error(
                        span,
                        format!("`{}.{}` is a function: call it", lib.name, field.text),
                    );
                } else {
                    let near = Self::nearest(
                        &field.text,
                        lib.functions
                            .iter()
                            .map(|(n, _)| n.as_str())
                            .chain(lib.consts.keys().map(String::as_str)),
                    );
                    let mut d = Diagnostic::new(
                        field.span,
                        format!("`{}` has no `{}`", lib.name, field.text),
                    );
                    if let Some(near) = near {
                        d = d.help(format!("did you mean `{near}`?"));
                    }
                    self.diags.push(d);
                }
                return self.err_expr(span);
            }
            Some(Space::DataType(d)) => {
                let dt = &api.datatypes[d];
                if let Some(t) = dt.consts.get(&field.text) {
                    let ty = self.p.types.from_api(t);
                    return self.p.add(
                        TExprKind::Global(format!("{}.{}", dt.name, field.text)),
                        ty,
                        span,
                    );
                }
                self.error(
                    field.span,
                    format!("`{}` has no value `{}`", dt.name, field.text),
                );
                return self.err_expr(span);
            }
            Some(Space::Enums) => {
                if api.enum_index.contains_key(&field.text) {
                    self.error(
                        span,
                        format!("`Enum.{}` is an enum; name one of its items", field.text),
                    );
                } else {
                    let near =
                        Self::nearest(&field.text, api.enums.iter().map(|e| e.name.as_str()));
                    let mut d =
                        Diagnostic::new(field.span, format!("Roblox has no enum `{}`", field.text));
                    if let Some(near) = near {
                        d = d.help(format!("did you mean `{near}`?"));
                    }
                    self.diags.push(d);
                }
                return self.err_expr(span);
            }
            Some(Space::Enum(e)) => {
                let ty = self.p.types.add(Ty::Enum(e as u32));
                return self.enum_item(e, field, ty, span);
            }
            None => {}
        }
        if let ExprKind::Name(n) = &self.tree.expr(obj).kind
            && n == "Enum"
            && self.lookup(n).is_none()
        {
            self.error(field.span, format!("Roblox has no enum `{}`", field.text));
            return self.err_expr(span);
        }
        let o = self.expr(obj, None);
        let oty = self.p.expr(o).ty;
        match self.p.types.get(oty).clone() {
            Ty::Class(c) => match api.member(c as usize, &field.text) {
                Some((_, Member::Prop { ty, .. })) => {
                    let ty = self.p.types.from_api(ty);
                    self.p
                        .add(TExprKind::Field(o, field.text.clone()), ty, span)
                }
                Some((_, Member::Event(params))) => {
                    let ps = params
                        .iter()
                        .map(|p| self.p.types.from_api(&p.ty))
                        .collect();
                    let ty = self.p.types.add(Ty::Signal(ps));
                    self.p
                        .add(TExprKind::Field(o, field.text.clone()), ty, span)
                }
                Some((_, Member::Method(_))) => {
                    self.error(
                        field.span,
                        format!(
                            "`{}` is a method: call it, `{}(...)`",
                            field.text, field.text
                        ),
                    );
                    self.err_expr(span)
                }
                Some((_, Member::Callback(_))) => {
                    self.planned(field.span, "a Roblox callback");
                    self.err_expr(span)
                }
                None => {
                    self.no_member(c as usize, field);
                    self.err_expr(span)
                }
            },
            Ty::Data(d) => match api.datatypes[d as usize].fields.get(&field.text) {
                Some(t) => {
                    let ty = self.p.types.from_api(t);
                    self.p
                        .add(TExprKind::Field(o, field.text.clone()), ty, span)
                }
                None => {
                    let dt = &api.datatypes[d as usize];
                    let near = Self::nearest(&field.text, dt.fields.keys().map(String::as_str));
                    let mut diag =
                        Diagnostic::new(field.span, format!("{} has no `{}`", dt.name, field.text));
                    if let Some(near) = near {
                        diag = diag.help(format!("did you mean `{near}`?"));
                    }
                    self.diags.push(diag);
                    self.err_expr(span)
                }
            },
            Ty::Struct(s) => {
                let def = &self.p.structs[s as usize];
                match def.fields.iter().find(|(n, _, _)| *n == field.text) {
                    Some((_, ty, _)) => {
                        let ty = *ty;
                        self.p
                            .add(TExprKind::Field(o, field.text.clone()), ty, span)
                    }
                    None => {
                        let near = Self::nearest(
                            &field.text,
                            def.fields.iter().map(|(n, _, _)| n.as_str()),
                        );
                        let mut d = Diagnostic::new(
                            field.span,
                            format!("`{}` has no field `{}`", def.name, field.text),
                        );
                        if let Some(near) = near {
                            d = d.help(format!("did you mean `{near}`?"));
                        }
                        self.diags.push(d);
                        self.err_expr(span)
                    }
                }
            }
            Ty::Optional(inner) => {
                let msg = format!(
                    "this may be nil ({}), so it has no `{}` yet",
                    self.name_of(oty),
                    field.text
                );
                let _ = inner;
                let at = self.p.expr(o).span;
                self.diags.push(
                    Diagnostic::new(at, msg)
                        .help("handle the nil first: `let x = value ?? return`"),
                );
                self.err_expr(span)
            }
            Ty::Error => self.err_expr(span),
            _ => {
                let msg = format!("{} has no field `{}`", self.name_of(oty), field.text);
                self.error(field.span, msg);
                self.err_expr(span)
            }
        }
    }

    fn if_(
        &mut self,
        cond: &Cond,
        then: &tree::Block,
        els: Option<&Else>,
        hint: Option<TypeId>,
        as_value: bool,
        span: Span,
    ) -> TExprId {
        let Cond::Expr(c) = cond else {
            self.planned(span, "`if let`");
            return self.err_expr(span);
        };
        let c = self.expr_to(*c, BOOL);
        // As a statement, the branches give no value; as a value, both must
        // give one.
        let want = if as_value {
            Want::Value(hint)
        } else {
            Want::Nothing
        };
        let then_b = self.block(then, want);
        let els_b = match els {
            None => None,
            Some(Else::Block(b)) => Some(self.block(b, want)),
            Some(Else::If(e)) => {
                let inner = match &self.tree.expr(*e).kind {
                    ExprKind::If { cond, then, els } => {
                        let s = self.tree.expr(*e).span;
                        self.if_(cond, then, els.as_ref(), hint, as_value, s)
                    }
                    _ => self.expr(*e, hint),
                };
                Some(Block {
                    stmts: Vec::new(),
                    tail: Some(inner),
                })
            }
        };
        let ty = if as_value {
            let tt = self.block_type(&then_b);
            let et = match &els_b {
                Some(b) => self.block_type(b),
                None => {
                    self.error(span, "an `if` that gives a value needs an `else`");
                    ERROR
                }
            };
            match self.p.types.join(tt, et) {
                Some(t) => t,
                None => {
                    let msg = format!(
                        "the branches give different types: {} and {}",
                        self.name_of(tt),
                        self.name_of(et)
                    );
                    self.error(span, msg);
                    ERROR
                }
            }
        } else {
            UNIT
        };
        self.p.add(
            TExprKind::If {
                cond: c,
                then: then_b,
                els: els_b,
            },
            ty,
            span,
        )
    }

    fn block_type(&self, b: &Block) -> TypeId {
        match b.tail {
            Some(t) => self.p.expr(t).ty,
            None if self.ends_in_jump(b) => NEVER,
            None => UNIT,
        }
    }

    // ---- Operators ----

    fn binary(
        &mut self,
        op: tree::BinOp,
        a: ExprId,
        b: ExprId,
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        use tree::BinOp as B;
        match op {
            B::Coalesce => {
                let hint_a = hint.map(|t| self.p.types.optional(t));
                let a = self.expr(a, hint_a);
                let aty = self.p.expr(a).ty;
                if !self.p.types.is_optional(aty) && aty != ERROR {
                    let msg = format!(
                        "`??` needs a value that may be nil, and this is {}",
                        self.name_of(aty)
                    );
                    let s = self.p.expr(a).span;
                    self.error(s, msg);
                }
                let inner = self.p.types.strip_optional(aty);
                let b = self.expr(b, Some(hint.unwrap_or(inner)));
                let bty = self.p.expr(b).ty;
                let ty = match self.p.types.join(inner, bty) {
                    Some(t) => t,
                    None => {
                        let msg = format!(
                            "`??` gives {} or {}, which do not fit together",
                            self.name_of(inner),
                            self.name_of(bty)
                        );
                        self.error(span, msg);
                        ERROR
                    }
                };
                self.p.add(TExprKind::Coalesce(a, b), ty, span)
            }
            B::And | B::Or => {
                let a = self.expr_to(a, BOOL);
                let b = self.expr_to(b, BOOL);
                let op = if op == B::And { BinOp::And } else { BinOp::Or };
                self.p.add(TExprKind::Binary(op, a, b), BOOL, span)
            }
            B::Eq | B::Ne => {
                let a = self.expr(a, None);
                let aty = self.p.expr(a).ty;
                let b = self.expr(b, Some(aty));
                let bty = self.p.expr(b).ty;
                let t = &self.p.types;
                if !(t.fits(aty, bty) || t.fits(bty, aty)) {
                    let msg = format!(
                        "{} and {} are never equal",
                        self.name_of(aty),
                        self.name_of(bty)
                    );
                    self.error(span, msg);
                }
                let op = if op == B::Eq { BinOp::Eq } else { BinOp::Ne };
                self.p.add(TExprKind::Binary(op, a, b), BOOL, span)
            }
            B::Lt | B::Le | B::Gt | B::Ge => {
                let a = self.expr(a, None);
                let b = self.expr(b, None);
                let (aty, bty) = (self.p.expr(a).ty, self.p.expr(b).ty);
                let num = |t: &Ty| matches!(t, Ty::Int | Ty::Number | Ty::Error);
                let ok = (num(self.p.types.get(aty)) && num(self.p.types.get(bty)))
                    || (aty == STRING && bty == STRING);
                if !ok {
                    let msg = format!(
                        "`{}` compares two numbers or two strings; these are {} and {}",
                        op.symbol(),
                        self.name_of(aty),
                        self.name_of(bty)
                    );
                    self.error(span, msg);
                }
                let op = match op {
                    B::Lt => BinOp::Lt,
                    B::Le => BinOp::Le,
                    B::Gt => BinOp::Gt,
                    _ => BinOp::Ge,
                };
                self.p.add(TExprKind::Binary(op, a, b), BOOL, span)
            }
            B::Range => {
                self.error(span, "a range, `a..b`, goes after `for x in`");
                self.err_expr(span)
            }
            B::Add | B::Sub | B::Mul | B::Div | B::FloorDiv | B::Mod | B::Pow => {
                let a = self.expr(a, hint);
                let b = self.expr(b, hint);
                self.arith(op, a, b, span)
            }
        }
    }

    /// Arithmetic on two checked operands: numbers, strings joined with `+`,
    /// or Roblox data types where Roblox defines the operator.
    fn arith(&mut self, op: tree::BinOp, a: TExprId, b: TExprId, span: Span) -> TExprId {
        use tree::BinOp as B;
        let (aty, bty) = (self.p.expr(a).ty, self.p.expr(b).ty);
        if aty == ERROR || bty == ERROR {
            return self.err_expr(span);
        }
        let top = match op {
            B::Add => BinOp::Add,
            B::Sub => BinOp::Sub,
            B::Mul => BinOp::Mul,
            B::Div => BinOp::Div,
            B::FloorDiv => BinOp::FloorDiv,
            B::Mod => BinOp::Mod,
            _ => BinOp::Pow,
        };
        let (ta, tb) = (self.p.types.get(aty).clone(), self.p.types.get(bty).clone());
        let ty = match (&ta, &tb) {
            (Ty::Int, Ty::Int) if matches!(op, B::Add | B::Sub | B::Mul | B::FloorDiv | B::Mod) => {
                Some(INT)
            }
            (Ty::Int | Ty::Number, Ty::Int | Ty::Number) => Some(NUMBER),
            (Ty::String, Ty::String) if op == B::Add => {
                return self
                    .p
                    .add(TExprKind::Binary(BinOp::Join, a, b), STRING, span);
            }
            _ => self.data_op(aty, op.symbol(), bty),
        };
        match ty {
            Some(ty) => self.p.add(TExprKind::Binary(top, a, b), ty, span),
            None => {
                let msg = if op == B::Add && (aty == STRING || bty == STRING) {
                    format!(
                        "`+` joins two strings or adds two numbers, and these are {} and {}",
                        self.name_of(aty),
                        self.name_of(bty)
                    )
                } else {
                    format!(
                        "`{}` does not work on {} and {}",
                        op.symbol(),
                        self.name_of(aty),
                        self.name_of(bty)
                    )
                };
                self.error(span, msg);
                self.err_expr(span)
            }
        }
    }

    /// An operator Roblox defines on its data types, such as `Vector3 * number`.
    fn data_op(&mut self, a: TypeId, op: &str, b: TypeId) -> Option<TypeId> {
        let api = api();
        for t in [a, b] {
            if let Ty::Data(d) = self.p.types.get(t).clone() {
                for (ta, o, tb, r) in &api.datatypes[d as usize].ops {
                    if o != op {
                        continue;
                    }
                    let (ta, tb) = (self.p.types.from_api(ta), self.p.types.from_api(tb));
                    if self.p.types.fits(a, ta) && self.p.types.fits(b, tb) {
                        return Some(self.p.types.from_api(r));
                    }
                }
            }
        }
        None
    }

    // ---- Calls ----

    fn call(&mut self, callee: ExprId, args: &[Arg], hint: Option<TypeId>, span: Span) -> TExprId {
        let _ = hint;
        let api = api();
        let c = self.tree.expr(callee);
        match &c.kind {
            ExprKind::Name(name) if self.lookup(name).is_none() => {
                if let Some(b) = Builtin::ALL.into_iter().find(|b| b.name() == name) {
                    return self.builtin(b, args, span);
                }
                if let Some(&d) = api.datatype_index.get(name.as_str()) {
                    let dt = &api.datatypes[d];
                    let forms: Vec<&Sig> = dt
                        .constructors
                        .iter()
                        .filter(|(n, _)| n == "new")
                        .map(|(_, s)| s)
                        .collect();
                    if forms.is_empty() {
                        self.error(c.span, format!("`{name}` cannot be made this way"));
                        return self.err_expr(span);
                    }
                    let path = format!("{name}.new");
                    let (args, ret) = self.sig_args(&path, &forms, args, span);
                    return self.p.add(TExprKind::Static(path, args), ret, span);
                }
                if let Some(cl) = api.class(name) {
                    return self.new_instance(cl, args, span);
                }
            }
            ExprKind::Name(name) => {
                if let Some(Binding::Struct(s)) = self.lookup(name) {
                    return self.new_struct(s, args, span);
                }
            }
            ExprKind::Field(obj, method) => {
                match self.space(*obj) {
                    Some(Space::Library(l)) => {
                        let lib = &api.libraries[l];
                        let forms: Vec<&Sig> = lib
                            .functions
                            .iter()
                            .filter(|(n, _)| *n == method.text)
                            .map(|(_, s)| s)
                            .collect();
                        if forms.is_empty() {
                            return self.field(*obj, method, span);
                        }
                        let path = format!("{}.{}", lib.name, method.text);
                        let (args, ret) = self.sig_args(&path, &forms, args, span);
                        return self.p.add(TExprKind::Static(path, args), ret, span);
                    }
                    Some(Space::DataType(d)) => {
                        let dt = &api.datatypes[d];
                        let forms: Vec<&Sig> = dt
                            .constructors
                            .iter()
                            .chain(&dt.statics)
                            .filter(|(n, _)| *n == method.text)
                            .map(|(_, s)| s)
                            .collect();
                        if forms.is_empty() {
                            let near = Self::nearest(
                                &method.text,
                                dt.constructors
                                    .iter()
                                    .chain(&dt.statics)
                                    .map(|(n, _)| n.as_str()),
                            );
                            let mut d = Diagnostic::new(
                                method.span,
                                format!("`{}` has no function `{}`", dt.name, method.text),
                            );
                            if let Some(near) = near {
                                d = d.help(format!("did you mean `{near}`?"));
                            }
                            self.diags.push(d);
                            return self.err_expr(span);
                        }
                        let path = format!("{}.{}", dt.name, method.text);
                        let (args, ret) = self.sig_args(&path, &forms, args, span);
                        return self.p.add(TExprKind::Static(path, args), ret, span);
                    }
                    Some(Space::Enums | Space::Enum(_)) => {
                        self.error(c.span, "an enum item cannot be called");
                        return self.err_expr(span);
                    }
                    None => {}
                }
                return self.method(*obj, method, args, span);
            }
            _ => {}
        }
        let f = self.expr(callee, None);
        let fty = self.p.expr(f).ty;
        match self.p.types.get(fty).clone() {
            Ty::Fn(params, ret) => {
                if let Some(a) = args.iter().find_map(|a| a.name.as_ref()) {
                    self.planned(a.span, "a named value in a call to a Rivet function");
                }
                if args.len() != params.len() {
                    let msg = format!(
                        "this takes {} value{}, and is given {}",
                        params.len(),
                        if params.len() == 1 { "" } else { "s" },
                        args.len()
                    );
                    self.error(span, msg);
                }
                let args = args
                    .iter()
                    .zip(params.iter().chain(std::iter::repeat(&ERROR)))
                    .map(|(a, &t)| self.expr_to(a.value, t))
                    .collect();
                self.p.add(TExprKind::Call(f, args), ret, span)
            }
            Ty::Error => self.err_expr(span),
            _ => {
                let msg = format!("this is {}, which cannot be called", self.name_of(fty));
                let s = self.p.expr(f).span;
                self.error(s, msg);
                self.err_expr(span)
            }
        }
    }

    fn builtin(&mut self, b: Builtin, args: &[Arg], span: Span) -> TExprId {
        let name = b.name();
        if args.len() != 1 || args[0].name.is_some() {
            for a in args {
                self.expr(a.value, None);
            }
            self.error(
                span,
                format!("`{name}` takes one value, and this gives it {}", args.len()),
            );
            return self.err_expr(span);
        }
        let arg = self.expr(args[0].value, None);
        let ty = self.p.expr(arg).ty;
        let ok = match b {
            Builtin::Print => matches!(
                self.p.types.get(ty),
                Ty::Int | Ty::Number | Ty::String | Ty::Bool | Ty::Error
            ),
            Builtin::Error => matches!(self.p.types.get(ty), Ty::String | Ty::Error),
        };
        if !ok {
            let wants = match b {
                Builtin::Print => "a number, a string or a bool",
                Builtin::Error => "a string",
            };
            let msg = format!("`{name}` takes {wants}, and this is {}", self.name_of(ty));
            let s = self.p.expr(arg).span;
            self.error(s, msg);
        }
        self.p.add(TExprKind::Builtin(b, vec![arg]), UNIT, span)
    }

    /// Checks positional values against the forms a Roblox function has, by
    /// count; gives the checked values and what the call gives back.
    fn sig_args(
        &mut self,
        path: &str,
        forms: &[&Sig],
        args: &[Arg],
        span: Span,
    ) -> (Vec<TExprId>, TypeId) {
        if let Some(n) = args.iter().find_map(|a| a.name.as_ref()) {
            self.error(
                n.span,
                format!("`{path}` takes its values in order, without names"),
            );
        }
        let n = args.len();
        let fits = |s: &&&Sig| {
            let required = s.params.iter().filter(|p| !p.optional).count();
            n >= required && (n <= s.params.len() || s.rest.is_some())
        };
        let Some(sig) = forms.iter().find(fits).copied() else {
            let counts: Vec<String> = forms
                .iter()
                .map(|s| {
                    let required = s.params.iter().filter(|p| !p.optional).count();
                    if required == s.params.len() {
                        required.to_string()
                    } else {
                        format!("{required} to {}", s.params.len())
                    }
                })
                .collect();
            self.error(
                span,
                format!(
                    "`{path}` takes {} values, and is given {n}",
                    counts.join(" or ")
                ),
            );
            for a in args {
                self.expr(a.value, None);
            }
            return (Vec::new(), ERROR);
        };
        let mut out = Vec::new();
        for (i, a) in args.iter().enumerate() {
            let want = match sig.params.get(i) {
                Some(p) => self.p.types.from_api(&p.ty),
                None => self.p.types.from_api(sig.rest.as_ref().unwrap()),
            };
            out.push(self.expr_to(a.value, want));
        }
        let ret = match &sig.ret {
            roblox::ApiType::Tuple(ts) if !ts.is_empty() => {
                self.planned(
                    span,
                    "a Roblox function that gives back more than one value",
                );
                ERROR
            }
            r => self.p.types.from_api(r),
        };
        (out, ret)
    }

    /// `object.Name(args)`.
    fn method(&mut self, obj: ExprId, name: &tree::Name, args: &[Arg], span: Span) -> TExprId {
        let api = api();
        let o = self.expr(obj, None);
        let oty = self.p.expr(o).ty;
        match self.p.types.get(oty).clone() {
            Ty::Class(c) => match api.member(c as usize, &name.text) {
                Some((_, Member::Method(sig))) => {
                    let path = format!("{}.{}", api.classes[c as usize].name, name.text);
                    let (args, ret) = self.sig_args(&path, &[sig], args, span);
                    self.p
                        .add(TExprKind::Method(o, name.text.clone(), args), ret, span)
                }
                Some(_) => {
                    self.error(name.span, format!("`{}` is not a method", name.text));
                    self.err_expr(span)
                }
                None => {
                    self.no_member(c as usize, name);
                    self.err_expr(span)
                }
            },
            Ty::Data(d) => match api.datatypes[d as usize].methods.get(&name.text) {
                Some(sig) => {
                    let path = format!("{}.{}", api.datatypes[d as usize].name, name.text);
                    let (args, ret) = self.sig_args(&path, &[sig], args, span);
                    self.p
                        .add(TExprKind::Method(o, name.text.clone(), args), ret, span)
                }
                None => {
                    let dt = &api.datatypes[d as usize];
                    self.error(
                        name.span,
                        format!("{} has no method `{}`", dt.name, name.text),
                    );
                    self.err_expr(span)
                }
            },
            Ty::Map(k, _) if name.text == "remove" => {
                if args.len() != 1 || args[0].name.is_some() {
                    self.error(span, "`remove` takes one value, the key");
                    return self.err_expr(span);
                }
                let key = self.expr_to(args[0].value, k);
                self.p.add(TExprKind::Remove(o, key), UNIT, span)
            }
            Ty::Map(..) => {
                self.error(name.span, format!("a map has no method `{}`", name.text));
                self.err_expr(span)
            }
            Ty::Optional(_) => {
                let msg = format!(
                    "this may be nil ({}), so it has no `{}` yet",
                    self.name_of(oty),
                    name.text
                );
                let at = self.p.expr(o).span;
                self.diags.push(
                    Diagnostic::new(at, msg)
                        .help("handle the nil first: `let x = value ?? return`"),
                );
                self.err_expr(span)
            }
            Ty::Error => self.err_expr(span),
            _ => {
                let msg = format!("{} has no method `{}`", self.name_of(oty), name.text);
                self.error(name.span, msg);
                self.err_expr(span)
            }
        }
    }

    /// `Part(Name: "Coin", Parent: workspace)`.
    fn new_instance(&mut self, class: usize, args: &[Arg], span: Span) -> TExprId {
        let api = api();
        let cl = &api.classes[class];
        if !cl.creatable {
            let msg = if cl.service {
                format!(
                    "`{}` is a service: use it by its name, without `(...)`",
                    cl.name
                )
            } else {
                format!("Roblox does not let scripts make a `{}`", cl.name)
            };
            self.error(span, msg);
            return self.err_expr(span);
        }
        let mut props: Vec<(String, TExprId)> = Vec::new();
        for a in args {
            let Some(name) = &a.name else {
                let s = self.tree.expr(a.value).span;
                self.error(
                    s,
                    format!(
                        "name the property: `{}(Name: \"x\", Parent: workspace)`",
                        cl.name
                    ),
                );
                continue;
            };
            if props.iter().any(|(n, _)| *n == name.text) {
                self.error(name.span, format!("`{}` is set twice", name.text));
            }
            match api.member(class, &name.text) {
                Some((_, Member::Prop { ty, readonly })) => {
                    if *readonly {
                        self.error(
                            name.span,
                            format!("`{}` can be read but not set", name.text),
                        );
                    }
                    let ty = self.p.types.from_api(ty);
                    let v = self.expr_to(a.value, ty);
                    props.push((name.text.clone(), v));
                }
                Some(_) => {
                    self.error(name.span, format!("`{}` is not a property", name.text));
                }
                None => self.no_member(class, name),
            }
        }
        let ty = self.p.types.add(Ty::Class(class as u32));
        self.p
            .add(TExprKind::NewInstance(cl.name.clone(), props), ty, span)
    }

    /// `Kind(value: 1, size: 2.5)`.
    fn new_struct(&mut self, s: StructId, args: &[Arg], span: Span) -> TExprId {
        let def = self.p.structs[s as usize].clone();
        let mut given: Vec<(String, TExprId)> = Vec::new();
        for a in args {
            let Some(name) = &a.name else {
                let at = self.tree.expr(a.value).span;
                self.error(at, format!("name the field: `{}(field: value)`", def.name));
                continue;
            };
            let Some((_, ty, _)) = def.fields.iter().find(|(n, _, _)| *n == name.text) else {
                let near = Self::nearest(&name.text, def.fields.iter().map(|(n, _, _)| n.as_str()));
                let mut d = Diagnostic::new(
                    name.span,
                    format!("`{}` has no field `{}`", def.name, name.text),
                );
                if let Some(near) = near {
                    d = d.help(format!("did you mean `{near}`?"));
                }
                self.diags.push(d);
                continue;
            };
            if given.iter().any(|(n, _)| *n == name.text) {
                self.error(name.span, format!("`{}` is given twice", name.text));
            }
            let v = self.expr_to(a.value, *ty);
            given.push((name.text.clone(), v));
        }
        let missing: Vec<&str> = def
            .fields
            .iter()
            .filter(|(n, _, d)| d.is_none() && !given.iter().any(|(g, _)| g == n))
            .map(|(n, _, _)| n.as_str())
            .collect();
        if !missing.is_empty() {
            self.error(
                span,
                format!(
                    "`{}` needs {}",
                    def.name,
                    missing
                        .iter()
                        .map(|m| format!("`{m}`"))
                        .collect::<Vec<_>>()
                        .join(", ")
                ),
            );
        }
        for (n, _, d) in &def.fields {
            if let Some(d) = d
                && !given.iter().any(|(g, _)| g == n)
            {
                given.push((n.clone(), *d));
            }
        }
        let ty = self.p.types.add(Ty::Struct(s));
        self.p.add(TExprKind::NewStruct(s, given), ty, span)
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

//! The syntax tree: what the text said, before names and types are known.
//! Expressions, statements, types and patterns each live in one array and
//! point at each other by index, so the tree is a few large allocations rather
//! than one per node.
//!
//! `Tree::sexp` writes a tree without its spans, so two trees can be compared:
//! the nesting test prints a tree, reads it back and compares the two.

use std::fmt::Write as _;

use crate::source::Span;

pub type ExprId = u32;
pub type StmtId = u32;
pub type TypeId = u32;
pub type PatId = u32;

#[derive(Debug, Clone, PartialEq)]
pub struct Name {
    pub text: String,
    pub span: Span,
}

/// `until owner` before a passed block.
#[derive(Debug, Clone, PartialEq)]
pub struct Until {
    pub word: Name,
    pub owner: ExprId,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BinOp {
    Coalesce,
    Or,
    And,
    Eq,
    Ne,
    Lt,
    Le,
    Gt,
    Ge,
    Range,
    Add,
    Sub,
    Mul,
    Div,
    FloorDiv,
    Mod,
    Pow,
}

impl BinOp {
    pub fn symbol(self) -> &'static str {
        match self {
            BinOp::Coalesce => "??",
            BinOp::Or => "or",
            BinOp::And => "and",
            BinOp::Eq => "==",
            BinOp::Ne => "!=",
            BinOp::Lt => "<",
            BinOp::Le => "<=",
            BinOp::Gt => ">",
            BinOp::Ge => ">=",
            BinOp::Range => "..",
            BinOp::Add => "+",
            BinOp::Sub => "-",
            BinOp::Mul => "*",
            BinOp::Div => "/",
            BinOp::FloorDiv => "//",
            BinOp::Mod => "%",
            BinOp::Pow => "^",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PrefixOp {
    Not,
    Neg,
    Await,
    Try,
    Catch,
}

impl PrefixOp {
    pub fn symbol(self) -> &'static str {
        match self {
            PrefixOp::Not => "not",
            PrefixOp::Neg => "-",
            PrefixOp::Await => "await",
            PrefixOp::Try => "try",
            PrefixOp::Catch => "catch",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AssignOp {
    Set,
    Add,
    Sub,
    Mul,
    Div,
    FloorDiv,
    Mod,
    Pow,
}

impl AssignOp {
    pub fn symbol(self) -> &'static str {
        match self {
            AssignOp::Set => "=",
            AssignOp::Add => "+=",
            AssignOp::Sub => "-=",
            AssignOp::Mul => "*=",
            AssignOp::Div => "/=",
            AssignOp::FloorDiv => "//=",
            AssignOp::Mod => "%=",
            AssignOp::Pow => "^=",
        }
    }
}

#[derive(Debug, Clone, PartialEq)]
pub enum Piece {
    Text(String),
    Expr(ExprId),
}

#[derive(Debug, Clone, PartialEq)]
pub struct Arg {
    pub name: Option<Name>,
    pub value: ExprId,
    /// `prices...`: a list's values given as values.
    pub spread: bool,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Block {
    pub stmts: Vec<StmtId>,
    pub span: Span,
}

#[derive(Debug, Clone, PartialEq)]
pub enum Cond {
    Expr(ExprId),
    Let(PatId, ExprId),
}

#[derive(Debug, Clone, PartialEq)]
pub enum Else {
    Block(Block),
    If(ExprId),
}

#[derive(Debug, Clone, PartialEq)]
pub struct Arm {
    /// More than one for `a | b => ...`.
    pub pats: Vec<PatId>,
    pub guard: Option<ExprId>,
    pub body: StmtId,
}

#[derive(Debug, Clone, PartialEq)]
pub enum ClosureBody {
    Expr(ExprId),
    Block(Block),
}

/// A parameter of a function or a closure. `self` has `is_self` and no type.
#[derive(Debug, Clone, PartialEq)]
pub struct Param {
    pub name: Name,
    pub is_self: bool,
    pub ty: Option<TypeId>,
    pub default: Option<ExprId>,
    /// `prices: int...`: any number of values, a list of them inside.
    pub many: bool,
}

#[derive(Debug, Clone, PartialEq)]
pub enum ExprKind {
    /// A number, and whether it was written whole: `48`, not `48.0`.
    Number(f64, bool),
    String(String),
    Interp(Vec<Piece>),
    Bool(bool),
    Nil,
    Name(String),
    SelfValue,
    Unit,
    Tuple(Vec<ExprId>),
    List(Vec<ExprId>),
    Map(Vec<(ExprId, ExprId)>),
    /// `.Walking`: a case whose type is known from where it is.
    Case(Name),
    If {
        cond: Cond,
        then: Block,
        els: Option<Else>,
    },
    Match {
        scrutinee: ExprId,
        arms: Vec<Arm>,
    },
    Closure {
        params: Vec<Param>,
        ret: Option<TypeId>,
        body: ClosureBody,
    },
    Return(Option<ExprId>),
    /// `break`, or `break outer` for the loop named `outer`.
    Break(Option<Name>),
    Continue(Option<Name>),
    Binary(BinOp, ExprId, ExprId),
    Prefix(PrefixOp, ExprId),
    /// `x is Part`, and with `true`, `x is not Part`.
    Is(ExprId, bool, TypeId),
    /// `x is .Down`, and with `true`, `x is not .Down`: which case it is,
    /// whatever that case holds.
    IsCase(ExprId, bool, Name),
    As(ExprId, TypeId),
    AsOpt(ExprId, TypeId),
    Call(ExprId, Vec<Arg>),
    Index(ExprId, Vec<ExprId>),
    Field(ExprId, Name),
    OptField(ExprId, Name),
    Unwrap(ExprId),
}

#[derive(Debug, Clone, PartialEq)]
pub struct Expr {
    pub kind: ExprKind,
    pub span: Span,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Attr {
    pub name: Name,
    pub args: Option<Vec<Arg>>,
    pub span: Span,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Generic {
    pub name: Name,
    pub bounds: Vec<TypeId>,
}

#[derive(Debug, Clone, PartialEq)]
pub struct FnDecl {
    pub name: Name,
    pub generics: Vec<Generic>,
    pub params: Vec<Param>,
    pub ret: Option<TypeId>,
    /// `fn every(seconds: number, turn: block) until life`: it lasts until
    /// what its call's `until` says, which `life` is inside.
    pub until: Option<Name>,
    pub body: Option<Block>,
}

/// A method: a function inside a struct, enum, trait or `impl`, with its
/// attributes and the words before it.
#[derive(Debug, Clone, PartialEq)]
pub struct Method {
    pub attrs: Vec<Attr>,
    pub mods: Vec<Name>,
    pub f: FnDecl,
}

#[derive(Debug, Clone, PartialEq)]
pub enum Member {
    Field {
        attrs: Vec<Attr>,
        name: Name,
        ty: TypeId,
        default: Option<ExprId>,
        /// `= false until life`: what the field's value lasts until, when it
        /// goes back to its default.
        until: Option<Until>,
    },
    Method(Method),
}

#[derive(Debug, Clone, PartialEq)]
pub struct CaseField {
    pub name: Option<Name>,
    pub ty: TypeId,
}

#[derive(Debug, Clone, PartialEq)]
pub enum CaseMember {
    Case {
        name: Name,
        /// `None` for a case with no parentheses.
        fields: Option<Vec<CaseField>>,
        /// The cases it goes to, `-> Listen | Chase`: `None` when it says
        /// none, as every case of an enum that isn't a state machine.
        goes: Option<Vec<Name>>,
    },
    Method(Method),
}

/// A child an Instance holds by name, in a `type` with children:
/// `Glow: BasePart?`, or `Controller: AnimationController { ... }`.
#[derive(Debug, Clone, PartialEq)]
pub struct Child {
    pub name: Name,
    pub ty: TypeId,
    pub children: Option<Vec<Child>>,
}

/// What a game uses of a Luau module of the place: a function, written as
/// one with no body, or a value, `let VERSION: string`.
#[derive(Debug, Clone, PartialEq)]
pub enum LuauItem {
    Fn(FnDecl),
    Let(Name, TypeId),
}

/// A line of a `text` block: `Rare(who: string, odds: int) => "..."` where
/// the lines are declared, `Rare(who, odds) => "..."` in another language.
#[derive(Debug, Clone, PartialEq)]
pub struct TextLine {
    pub name: Name,
    /// Each value's name, and its type where the line is declared. `None`
    /// for a line with no parentheses.
    pub values: Option<Vec<(Name, Option<TypeId>)>>,
    pub body: StmtId,
}

#[derive(Debug, Clone, PartialEq)]
pub enum UseKind {
    Plain,
    As(Name),
    Names(Vec<Used>),
}

/// A name in a `use`'s braces: `Way`, or `Way as MoveWay` where this file
/// calls it another way.
#[derive(Debug, Clone, PartialEq)]
pub struct Used {
    pub name: Name,
    pub called: Option<Name>,
}

impl Used {
    /// What this file calls it.
    pub fn here(&self) -> &Name {
        self.called.as_ref().unwrap_or(&self.name)
    }

    /// All that is written of it.
    pub fn span(&self) -> Span {
        self.name.span.to(self.here().span)
    }

    /// As it is written.
    pub fn text(&self) -> String {
        match &self.called {
            Some(called) => format!("{} as {}", self.name.text, called.text),
            None => self.name.text.clone(),
        }
    }
}

#[derive(Debug, Clone, PartialEq)]
pub enum DeclKind {
    Let {
        pat: PatId,
        ty: Option<TypeId>,
        value: ExprId,
        /// `let panel = Frame(...) { ... }`: the children of the Instance made.
        children: Option<Block>,
        /// `let glow = Highlight(...) until round`: what the Instance made
        /// lasts until.
        until: Option<Until>,
        /// `var (a, b) = f()`: a tuple taken apart into names that change.
        mutable: bool,
    },
    Var {
        name: Name,
        ty: Option<TypeId>,
        value: Option<ExprId>,
    },
    Fn(FnDecl),
    Struct {
        name: Name,
        generics: Vec<Generic>,
        supers: Vec<TypeId>,
        members: Vec<Member>,
    },
    Enum {
        name: Name,
        generics: Vec<Generic>,
        /// `enum Ore: Priced`: the traits it is.
        supers: Vec<TypeId>,
        members: Vec<CaseMember>,
    },
    Trait {
        name: Name,
        generics: Vec<Generic>,
        methods: Vec<Method>,
    },
    Impl {
        trait_: Option<TypeId>,
        ty: TypeId,
        methods: Vec<Method>,
    },
    /// `type Chest = Model { Glow: BasePart? }`: with children, an
    /// Instance's class and the children it holds by name.
    /// `type Coins: int`, with `distinct`: a type of its own made of an
    /// int, a number or a string, which no other passes for.
    TypeAlias {
        name: Name,
        generics: Vec<Generic>,
        ty: TypeId,
        children: Option<Vec<Child>>,
        distinct: bool,
    },
    Use {
        path: Vec<Name>,
        kind: UseKind,
    },
    /// `text Say in Spanish { Rare(who) => "..." }`: a game's lines in one
    /// language. `made` is the method `text.rs` writes from it, which the
    /// checker reads; the parser leaves it `None`.
    Text {
        name: Name,
        language: Name,
        lines: Vec<TextLine>,
        made: Option<Box<Method>>,
    },
    /// `use "@game/..." as shop { fn init() }`: a Luau module of the place,
    /// with what the game uses of it.
    UseLuau {
        path: String,
        name: Name,
        items: Vec<LuauItem>,
    },
    /// `use "@game/..."`, with no name: a Luau module of the place the
    /// server requires as the game starts, in order, for what it does.
    RunLuau {
        path: String,
    },
}

#[derive(Debug, Clone, PartialEq)]
pub enum StmtKind {
    Expr(ExprId),
    Block(Block),
    Assign(AssignOp, ExprId, ExprId),
    /// `after(5) { ... }`: a call followed by a block it is passed.
    Passed {
        callee: ExprId,
        /// `after(5) until arena { ... }`: what it lasts until.
        until: Option<Until>,
        params: Option<Vec<Param>>,
        block: Block,
    },
    /// `Heavy.animate(body) until log`: a call that starts something, and
    /// what it lasts until.
    Lasts(ExprId, Until),
    /// `on signal until owner |a| { ... }`.
    On {
        signal: ExprId,
        until: Option<Until>,
        params: Option<Vec<Param>>,
        block: Block,
    },
    While(Cond, Block),
    For(PatId, ExprId, Block),
    Loop(Block),
    /// `outer: for ...`: a loop named, for `break outer` and `continue
    /// outer` inside another loop in it.
    Label(Name, StmtId),
    Decl {
        attrs: Vec<Attr>,
        mods: Vec<Name>,
        decl: DeclKind,
    },
}

#[derive(Debug, Clone, PartialEq)]
pub struct Stmt {
    pub kind: StmtKind,
    pub span: Span,
}

#[derive(Debug, Clone, PartialEq)]
pub enum TypeKind {
    /// `Part`, `shop.Item`, `Set[int]`.
    Path(Vec<Name>, Vec<TypeId>),
    List(TypeId),
    Map(TypeId, TypeId),
    Unit,
    Tuple(Vec<TypeId>),
    Fn(Vec<TypeId>, Option<TypeId>),
    /// `block(Player, Lifetime)`: a name with types in parentheses. Only
    /// `block` is one, the lines a call is given after it.
    Call(Name, Vec<TypeId>),
    Optional(TypeId),
}

#[derive(Debug, Clone, PartialEq)]
pub struct Type {
    pub kind: TypeKind,
    pub span: Span,
}

#[derive(Debug, Clone, PartialEq)]
pub enum Lit {
    Number(f64, bool),
    String(String),
    Bool(bool),
    Nil,
}

#[derive(Debug, Clone, PartialEq)]
pub enum PatKind {
    /// A name to bind, `_`, or a case named alone, such as `Walking`.
    Name(String),
    /// `Walking(x)`, `Goal.Walking`, `Goal.Hitting(b, t)`.
    Case {
        path: Vec<Name>,
        args: Option<Vec<PatId>>,
    },
    Tuple(Vec<PatId>),
    /// `x: col` among a struct's or a case's values: the value named `x`,
    /// taken by the pattern after `:`.
    Named(Name, PatId),
    Is(Name, TypeId),
    Lit(Lit),
    Range(Lit, Lit),
}

#[derive(Debug, Clone, PartialEq)]
pub struct Pat {
    pub kind: PatKind,
    pub span: Span,
}

#[derive(Debug, Default, Clone)]
pub struct Tree {
    pub exprs: Vec<Expr>,
    pub stmts: Vec<Stmt>,
    pub types: Vec<Type>,
    pub pats: Vec<Pat>,
    /// The file's statements, in order.
    pub top: Vec<StmtId>,
    /// Where the `let` of each `if let` and `while let` is, by its pattern.
    pub lets: std::collections::HashMap<PatId, Span>,
    /// What stands after a `??` with an operator in it and no brackets round
    /// it, `size - 2` in `left ?? size - 2`.
    pub unbracketed: std::collections::HashSet<ExprId>,
    /// Each `a and b` that stands beside an `or` with no brackets round it, in
    /// the order they are written.
    pub loose_ands: Vec<ExprId>,
}

impl Tree {
    pub fn add(&mut self, kind: ExprKind, span: Span) -> ExprId {
        self.exprs.push(Expr { kind, span });
        (self.exprs.len() - 1) as ExprId
    }

    pub fn add_stmt(&mut self, kind: StmtKind, span: Span) -> StmtId {
        self.stmts.push(Stmt { kind, span });
        (self.stmts.len() - 1) as StmtId
    }

    pub fn add_type(&mut self, kind: TypeKind, span: Span) -> TypeId {
        self.types.push(Type { kind, span });
        (self.types.len() - 1) as TypeId
    }

    pub fn add_pat(&mut self, kind: PatKind, span: Span) -> PatId {
        self.pats.push(Pat { kind, span });
        (self.pats.len() - 1) as PatId
    }

    pub fn expr(&self, id: ExprId) -> &Expr {
        &self.exprs[id as usize]
    }

    pub fn stmt(&self, id: StmtId) -> &Stmt {
        &self.stmts[id as usize]
    }

    pub fn ty(&self, id: TypeId) -> &Type {
        &self.types[id as usize]
    }

    pub fn pat(&self, id: PatId) -> &Pat {
        &self.pats[id as usize]
    }

    /// The whole file as an S-expression, without spans.
    pub fn sexp(&self) -> String {
        let mut out = String::new();
        for &s in &self.top {
            self.sx_stmt(&mut out, s);
            out.push('\n');
        }
        out
    }

    pub fn sexp_expr(&self, e: ExprId) -> String {
        let mut out = String::new();
        self.sx_expr(&mut out, e);
        out
    }

    /// A block as `sexp` writes it: two blocks that read the same give the
    /// same text, whatever their layout and comments.
    pub fn sexp_block(&self, b: &Block) -> String {
        let mut out = String::new();
        self.sx_block(&mut out, b);
        out
    }

    pub fn sexp_stmt(&self, s: StmtId) -> String {
        let mut out = String::new();
        self.sx_stmt(&mut out, s);
        out
    }

    fn sx_list<T>(&self, out: &mut String, items: &[T], f: impl Fn(&Self, &mut String, &T)) {
        out.push('[');
        for (i, x) in items.iter().enumerate() {
            if i > 0 {
                out.push(' ');
            }
            f(self, out, x);
        }
        out.push(']');
    }

    fn sx_opt<T>(&self, out: &mut String, x: &Option<T>, f: impl Fn(&Self, &mut String, &T)) {
        match x {
            Some(x) => f(self, out, x),
            None => out.push('_'),
        }
    }

    fn sx_block(&self, out: &mut String, b: &Block) {
        out.push_str("(block ");
        self.sx_list(out, &b.stmts, |t, o, &s| t.sx_stmt(o, s));
        out.push(')');
    }

    fn sx_args(&self, out: &mut String, args: &[Arg]) {
        self.sx_list(out, args, |t, o, a| {
            if let Some(n) = &a.name {
                let _ = write!(o, "{}:", n.text);
            }
            t.sx_expr(o, a.value);
        });
    }

    fn sx_cond(&self, out: &mut String, c: &Cond) {
        match c {
            Cond::Expr(e) => self.sx_expr(out, *e),
            Cond::Let(p, e) => {
                out.push_str("(let ");
                self.sx_pat(out, *p);
                out.push(' ');
                self.sx_expr(out, *e);
                out.push(')');
            }
        }
    }

    fn sx_params(&self, out: &mut String, ps: &[Param]) {
        self.sx_list(out, ps, |t, o, p| {
            o.push('(');
            o.push_str(if p.is_self { "self" } else { &p.name.text });
            o.push(' ');
            t.sx_opt(o, &p.ty, |t, o, &ty| t.sx_type(o, ty));
            o.push(' ');
            t.sx_opt(o, &p.default, |t, o, &e| t.sx_expr(o, e));
            o.push(')');
        });
    }

    pub(crate) fn sx_expr(&self, out: &mut String, e: ExprId) {
        match &self.expr(e).kind {
            ExprKind::Number(n, whole) => {
                let _ = write!(out, "{}", super::print::number(*n, *whole));
            }
            ExprKind::String(s) => {
                let _ = write!(out, "{s:?}");
            }
            ExprKind::Interp(pieces) => {
                out.push_str("(interp");
                for p in pieces {
                    out.push(' ');
                    match p {
                        Piece::Text(s) => {
                            let _ = write!(out, "{s:?}");
                        }
                        Piece::Expr(e) => self.sx_expr(out, *e),
                    }
                }
                out.push(')');
            }
            ExprKind::Bool(b) => {
                let _ = write!(out, "{b}");
            }
            ExprKind::Nil => out.push_str("nil"),
            ExprKind::Name(n) => out.push_str(n),
            ExprKind::SelfValue => out.push_str("self"),
            ExprKind::Unit => out.push_str("()"),
            ExprKind::Tuple(xs) => {
                out.push_str("(tuple ");
                self.sx_list(out, xs, |t, o, &x| t.sx_expr(o, x));
                out.push(')');
            }
            ExprKind::List(xs) => {
                out.push_str("(list ");
                self.sx_list(out, xs, |t, o, &x| t.sx_expr(o, x));
                out.push(')');
            }
            ExprKind::Map(xs) => {
                out.push_str("(map ");
                self.sx_list(out, xs, |t, o, &(k, v)| {
                    t.sx_expr(o, k);
                    o.push(':');
                    t.sx_expr(o, v);
                });
                out.push(')');
            }
            ExprKind::Case(n) => {
                let _ = write!(out, "(case {})", n.text);
            }
            ExprKind::If { cond, then, els } => {
                out.push_str("(if ");
                self.sx_cond(out, cond);
                out.push(' ');
                self.sx_block(out, then);
                out.push(' ');
                self.sx_opt(out, els, |t, o, e| match e {
                    Else::Block(b) => t.sx_block(o, b),
                    Else::If(e) => t.sx_expr(o, *e),
                });
                out.push(')');
            }
            ExprKind::Match { scrutinee, arms } => {
                out.push_str("(match ");
                self.sx_expr(out, *scrutinee);
                out.push(' ');
                self.sx_list(out, arms, |t, o, a| {
                    o.push('(');
                    t.sx_list(o, &a.pats, |t, o, &p| t.sx_pat(o, p));
                    o.push(' ');
                    t.sx_opt(o, &a.guard, |t, o, &g| t.sx_expr(o, g));
                    o.push(' ');
                    t.sx_stmt(o, a.body);
                    o.push(')');
                });
                out.push(')');
            }
            ExprKind::Closure { params, ret, body } => {
                out.push_str("(fn ");
                self.sx_params(out, params);
                out.push(' ');
                self.sx_opt(out, ret, |t, o, &r| t.sx_type(o, r));
                out.push(' ');
                match body {
                    ClosureBody::Expr(e) => self.sx_expr(out, *e),
                    ClosureBody::Block(b) => self.sx_block(out, b),
                }
                out.push(')');
            }
            ExprKind::Return(v) => {
                out.push_str("(return ");
                self.sx_opt(out, v, |t, o, &v| t.sx_expr(o, v));
                out.push(')');
            }
            ExprKind::Break(None) => out.push_str("(break)"),
            ExprKind::Continue(None) => out.push_str("(continue)"),
            ExprKind::Break(Some(l)) => {
                let _ = write!(out, "(break {})", l.text);
            }
            ExprKind::Continue(Some(l)) => {
                let _ = write!(out, "(continue {})", l.text);
            }
            ExprKind::Binary(op, a, b) => {
                let _ = write!(out, "({} ", op.symbol());
                self.sx_expr(out, *a);
                out.push(' ');
                self.sx_expr(out, *b);
                out.push(')');
            }
            ExprKind::Prefix(op, a) => {
                let _ = write!(out, "({} ", op.symbol());
                self.sx_expr(out, *a);
                out.push(')');
            }
            ExprKind::IsCase(a, not, case) => {
                let _ = write!(out, "({} ", if *not { "is-not" } else { "is" });
                self.sx_expr(out, *a);
                let _ = write!(out, " .{})", case.text);
            }
            ExprKind::Is(a, _, t) | ExprKind::As(a, t) | ExprKind::AsOpt(a, t) => {
                let word = match &self.expr(e).kind {
                    ExprKind::Is(_, false, _) => "is",
                    ExprKind::Is(..) => "is-not",
                    ExprKind::As(..) => "as",
                    _ => "as?",
                };
                let _ = write!(out, "({word} ");
                self.sx_expr(out, *a);
                out.push(' ');
                self.sx_type(out, *t);
                out.push(')');
            }
            ExprKind::Call(f, args) => {
                out.push_str("(call ");
                self.sx_expr(out, *f);
                out.push(' ');
                self.sx_args(out, args);
                out.push(')');
            }
            ExprKind::Index(a, xs) => {
                out.push_str("(index ");
                self.sx_expr(out, *a);
                out.push(' ');
                self.sx_list(out, xs, |t, o, &x| t.sx_expr(o, x));
                out.push(')');
            }
            ExprKind::Field(a, n) => {
                out.push_str("(. ");
                self.sx_expr(out, *a);
                let _ = write!(out, " {})", n.text);
            }
            ExprKind::OptField(a, n) => {
                out.push_str("(?. ");
                self.sx_expr(out, *a);
                let _ = write!(out, " {})", n.text);
            }
            ExprKind::Unwrap(a) => {
                out.push_str("(! ");
                self.sx_expr(out, *a);
                out.push(')');
            }
        }
    }

    fn sx_generics(&self, out: &mut String, gs: &[Generic]) {
        self.sx_list(out, gs, |t, o, g| {
            o.push('(');
            o.push_str(&g.name.text);
            o.push(' ');
            t.sx_list(o, &g.bounds, |t, o, &b| t.sx_type(o, b));
            o.push(')');
        });
    }

    fn sx_fn(&self, out: &mut String, f: &FnDecl) {
        let _ = write!(out, "(fn {} ", f.name.text);
        self.sx_generics(out, &f.generics);
        out.push(' ');
        self.sx_params(out, &f.params);
        out.push(' ');
        self.sx_opt(out, &f.ret, |t, o, &r| t.sx_type(o, r));
        if let Some(u) = &f.until {
            let _ = write!(out, " (until {})", u.text);
        }
        out.push(' ');
        self.sx_opt(out, &f.body, |t, o, b| t.sx_block(o, b));
        out.push(')');
    }

    fn sx_attrs_mods(&self, out: &mut String, attrs: &[Attr], mods: &[Name]) {
        for a in attrs {
            let _ = write!(out, "@{}", a.name.text);
            if let Some(args) = &a.args {
                self.sx_args(out, args);
            }
            out.push(' ');
        }
        for m in mods {
            out.push_str(&m.text);
            out.push(' ');
        }
    }

    fn sx_method(&self, out: &mut String, m: &Method) {
        out.push('(');
        self.sx_attrs_mods(out, &m.attrs, &m.mods);
        self.sx_fn(out, &m.f);
        out.push(')');
    }

    fn sx_stmt(&self, out: &mut String, s: StmtId) {
        match &self.stmt(s).kind {
            StmtKind::Expr(e) => self.sx_expr(out, *e),
            StmtKind::Block(b) => self.sx_block(out, b),
            StmtKind::Assign(op, a, b) => {
                let _ = write!(out, "({} ", op.symbol());
                self.sx_expr(out, *a);
                out.push(' ');
                self.sx_expr(out, *b);
                out.push(')');
            }
            StmtKind::Passed {
                callee,
                until,
                params,
                block,
            } => {
                out.push_str("(passed ");
                self.sx_expr(out, *callee);
                out.push(' ');
                if let Some(u) = until {
                    let _ = write!(out, "({} ", u.word.text);
                    self.sx_expr(out, u.owner);
                    out.push_str(") ");
                }
                self.sx_opt(out, params, |t, o, p| t.sx_params(o, p));
                out.push(' ');
                self.sx_block(out, block);
                out.push(')');
            }
            StmtKind::Lasts(call, u) => {
                out.push_str("(lasts ");
                self.sx_expr(out, *call);
                let _ = write!(out, " ({} ", u.word.text);
                self.sx_expr(out, u.owner);
                out.push_str("))");
            }
            StmtKind::On {
                signal,
                until,
                params,
                block,
            } => {
                out.push_str("(on ");
                self.sx_expr(out, *signal);
                out.push(' ');
                if let Some(u) = until {
                    let _ = write!(out, "({} ", u.word.text);
                    self.sx_expr(out, u.owner);
                    out.push_str(") ");
                }
                self.sx_opt(out, params, |t, o, p| t.sx_params(o, p));
                out.push(' ');
                self.sx_block(out, block);
                out.push(')');
            }
            StmtKind::While(c, b) => {
                out.push_str("(while ");
                self.sx_cond(out, c);
                out.push(' ');
                self.sx_block(out, b);
                out.push(')');
            }
            StmtKind::For(p, e, b) => {
                out.push_str("(for ");
                self.sx_pat(out, *p);
                out.push(' ');
                self.sx_expr(out, *e);
                out.push(' ');
                self.sx_block(out, b);
                out.push(')');
            }
            StmtKind::Loop(b) => {
                out.push_str("(loop ");
                self.sx_block(out, b);
                out.push(')');
            }
            StmtKind::Label(l, s) => {
                let _ = write!(out, "(label {} ", l.text);
                self.sx_stmt(out, *s);
                out.push(')');
            }
            StmtKind::Decl { attrs, mods, decl } => {
                out.push('(');
                self.sx_attrs_mods(out, attrs, mods);
                self.sx_decl(out, decl);
                out.push(')');
            }
        }
    }

    fn sx_decl(&self, out: &mut String, d: &DeclKind) {
        match d {
            DeclKind::Let {
                pat,
                ty,
                value,
                children,
                until,
                mutable,
            } => {
                out.push_str(if *mutable { "var " } else { "let " });
                self.sx_pat(out, *pat);
                out.push(' ');
                self.sx_opt(out, ty, |t, o, &ty| t.sx_type(o, ty));
                out.push(' ');
                self.sx_expr(out, *value);
                if let Some(u) = until {
                    let _ = write!(out, " ({} ", u.word.text);
                    self.sx_expr(out, u.owner);
                    out.push(')');
                }
                if let Some(b) = children {
                    out.push(' ');
                    self.sx_block(out, b);
                }
            }
            DeclKind::Var { name, ty, value } => {
                let _ = write!(out, "var {} ", name.text);
                self.sx_opt(out, ty, |t, o, &ty| t.sx_type(o, ty));
                out.push(' ');
                self.sx_opt(out, value, |t, o, &v| t.sx_expr(o, v));
            }
            DeclKind::Text {
                name,
                language,
                lines,
                ..
            } => {
                let _ = write!(out, "text {} {} ", name.text, language.text);
                self.sx_list(out, lines, |t, o, line| {
                    let _ = write!(o, "({} ", line.name.text);
                    t.sx_opt(o, &line.values, |t, o, vs| {
                        t.sx_list(o, vs, |t, o, (n, ty)| {
                            let _ = write!(o, "({} ", n.text);
                            t.sx_opt(o, ty, |t, o, &ty| t.sx_type(o, ty));
                            o.push(')');
                        })
                    });
                    o.push(' ');
                    t.sx_stmt(o, line.body);
                    o.push(')');
                });
            }
            DeclKind::Fn(f) => self.sx_fn(out, f),
            DeclKind::Struct {
                name,
                generics,
                supers,
                members,
            } => {
                let _ = write!(out, "struct {} ", name.text);
                self.sx_generics(out, generics);
                out.push(' ');
                self.sx_list(out, supers, |t, o, &s| t.sx_type(o, s));
                out.push(' ');
                self.sx_list(out, members, |t, o, m| match m {
                    Member::Field {
                        attrs,
                        name,
                        ty,
                        default,
                        until,
                    } => {
                        o.push('(');
                        t.sx_attrs_mods(o, attrs, &[]);
                        let _ = write!(o, "{} ", name.text);
                        t.sx_type(o, *ty);
                        o.push(' ');
                        t.sx_opt(o, default, |t, o, &d| t.sx_expr(o, d));
                        if let Some(u) = until {
                            o.push_str(" (until ");
                            t.sx_expr(o, u.owner);
                            o.push(')');
                        }
                        o.push(')');
                    }
                    Member::Method(m) => t.sx_method(o, m),
                });
            }
            DeclKind::Enum {
                name,
                generics,
                supers,
                members,
            } => {
                let _ = write!(out, "enum {} ", name.text);
                self.sx_generics(out, generics);
                out.push(' ');
                if !supers.is_empty() {
                    self.sx_list(out, supers, |t, o, &s| t.sx_type(o, s));
                    out.push(' ');
                }
                self.sx_list(out, members, |t, o, m| match m {
                    CaseMember::Case { name, fields, goes } => {
                        let _ = write!(o, "({} ", name.text);
                        t.sx_opt(o, fields, |t, o, fs| {
                            t.sx_list(o, fs, |t, o, f| {
                                if let Some(n) = &f.name {
                                    let _ = write!(o, "{}:", n.text);
                                }
                                t.sx_type(o, f.ty);
                            })
                        });
                        if let Some(goes) = goes {
                            o.push_str(" ->");
                            for g in goes {
                                let _ = write!(o, " {}", g.text);
                            }
                        }
                        o.push(')');
                    }
                    CaseMember::Method(m) => t.sx_method(o, m),
                });
            }
            DeclKind::Trait {
                name,
                generics,
                methods,
            } => {
                let _ = write!(out, "trait {} ", name.text);
                self.sx_generics(out, generics);
                out.push(' ');
                self.sx_list(out, methods, |t, o, m| t.sx_method(o, m));
            }
            DeclKind::Impl {
                trait_,
                ty,
                methods,
            } => {
                out.push_str("impl ");
                self.sx_opt(out, trait_, |t, o, &tr| t.sx_type(o, tr));
                out.push(' ');
                self.sx_type(out, *ty);
                out.push(' ');
                self.sx_list(out, methods, |t, o, m| t.sx_method(o, m));
            }
            DeclKind::TypeAlias {
                name,
                generics,
                ty,
                children,
                distinct,
            } => {
                let _ = write!(
                    out,
                    "type{} {} ",
                    if *distinct { ":" } else { "" },
                    name.text
                );
                self.sx_generics(out, generics);
                out.push(' ');
                self.sx_type(out, *ty);
                if let Some(cs) = children {
                    out.push(' ');
                    self.sx_children(out, cs);
                }
            }
            DeclKind::Use { path, kind } => {
                out.push_str("use ");
                let names: Vec<&str> = path.iter().map(|n| n.text.as_str()).collect();
                out.push_str(&names.join("."));
                match kind {
                    UseKind::Plain => {}
                    UseKind::As(n) => {
                        let _ = write!(out, " as {}", n.text);
                    }
                    UseKind::Names(ns) => {
                        let ns: Vec<String> = ns.iter().map(Used::text).collect();
                        let _ = write!(out, " {{{}}}", ns.join(" "));
                    }
                }
            }
            DeclKind::RunLuau { path } => {
                let _ = write!(out, "use {path:?}");
            }
            DeclKind::UseLuau { path, name, items } => {
                let _ = write!(out, "use {path:?} as {}", name.text);
                for item in items {
                    out.push(' ');
                    match item {
                        LuauItem::Fn(f) => self.sx_fn(out, f),
                        LuauItem::Let(n, t) => {
                            let _ = write!(out, "(let {} ", n.text);
                            self.sx_type(out, *t);
                            out.push(')');
                        }
                    }
                }
            }
        }
    }

    fn sx_children(&self, out: &mut String, cs: &[Child]) {
        self.sx_list(out, cs, |t, o, c| {
            let _ = write!(o, "({}: ", c.name.text);
            t.sx_type(o, c.ty);
            if let Some(cs) = &c.children {
                o.push(' ');
                t.sx_children(o, cs);
            }
            o.push(')');
        });
    }

    pub(crate) fn sx_type(&self, out: &mut String, t: TypeId) {
        match &self.ty(t).kind {
            TypeKind::Path(path, args) => {
                let names: Vec<&str> = path.iter().map(|n| n.text.as_str()).collect();
                out.push_str(&names.join("."));
                if !args.is_empty() {
                    self.sx_list(out, args, |t, o, &a| t.sx_type(o, a));
                }
            }
            TypeKind::List(a) => {
                out.push_str("(list ");
                self.sx_type(out, *a);
                out.push(')');
            }
            TypeKind::Map(k, v) => {
                out.push_str("(map ");
                self.sx_type(out, *k);
                out.push(' ');
                self.sx_type(out, *v);
                out.push(')');
            }
            TypeKind::Unit => out.push_str("()"),
            TypeKind::Tuple(xs) => {
                out.push_str("(tuple ");
                self.sx_list(out, xs, |t, o, &x| t.sx_type(o, x));
                out.push(')');
            }
            TypeKind::Fn(ps, r) => {
                out.push_str("(fn ");
                self.sx_list(out, ps, |t, o, &p| t.sx_type(o, p));
                out.push(' ');
                self.sx_opt(out, r, |t, o, &r| t.sx_type(o, r));
                out.push(')');
            }
            TypeKind::Call(n, ps) => {
                let _ = write!(out, "(call {} ", n.text);
                self.sx_list(out, ps, |t, o, &p| t.sx_type(o, p));
                out.push(')');
            }
            TypeKind::Optional(a) => {
                out.push_str("(? ");
                self.sx_type(out, *a);
                out.push(')');
            }
        }
    }

    fn sx_lit(out: &mut String, l: &Lit) {
        match l {
            Lit::Number(n, whole) => {
                let _ = write!(out, "{}", super::print::number(*n, *whole));
            }
            Lit::String(s) => {
                let _ = write!(out, "{s:?}");
            }
            Lit::Bool(b) => {
                let _ = write!(out, "{b}");
            }
            Lit::Nil => out.push_str("nil"),
        }
    }

    pub(crate) fn sx_pat(&self, out: &mut String, p: PatId) {
        match &self.pat(p).kind {
            PatKind::Name(n) => out.push_str(n),
            PatKind::Case { path, args } => {
                let names: Vec<&str> = path.iter().map(|n| n.text.as_str()).collect();
                let _ = write!(out, "(case {} ", names.join("."));
                self.sx_opt(out, args, |t, o, a| {
                    t.sx_list(o, a, |t, o, &p| t.sx_pat(o, p))
                });
                out.push(')');
            }
            PatKind::Tuple(xs) => {
                out.push_str("(tuple ");
                self.sx_list(out, xs, |t, o, &x| t.sx_pat(o, x));
                out.push(')');
            }
            PatKind::Named(n, q) => {
                let _ = write!(out, "(named {} ", n.text);
                self.sx_pat(out, *q);
                out.push(')');
            }
            PatKind::Is(n, t) => {
                let _ = write!(out, "(is {} ", n.text);
                self.sx_type(out, *t);
                out.push(')');
            }
            PatKind::Lit(l) => Self::sx_lit(out, l),
            PatKind::Range(a, b) => {
                out.push_str("(.. ");
                Self::sx_lit(out, a);
                out.push(' ');
                Self::sx_lit(out, b);
                out.push(')');
            }
        }
    }
}

//! The typed program: every name resolved to the thing it means, every
//! expression with its type. The optimizer and the Luau writer read only this,
//! never the syntax tree, so the syntax can change without touching them.
//!
//! Like the syntax tree, expressions live in one array and point at each other
//! by index. Locals are numbered; names matter only for messages and for the
//! Luau writer's choice of names.

use crate::source::Span;

/// The operators the typed program has so far. Its own list, not the syntax
/// tree's: the checker picks the meaning, such as adding or joining.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BinOp {
    Add,
    Sub,
    Mul,
    Div,
}

impl BinOp {
    pub fn symbol(self) -> &'static str {
        match self {
            BinOp::Add => "+",
            BinOp::Sub => "-",
            BinOp::Mul => "*",
            BinOp::Div => "/",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Type {
    Number,
    String,
    /// What a call that gives nothing gives, such as `print(x)`.
    Unit,
    /// A built-in function; only callable, not a value yet.
    Builtin(Builtin),
    /// The type of an expression that already has an error, so one mistake
    /// gives one message.
    Error,
}

impl Type {
    pub fn describe(self) -> &'static str {
        match self {
            Type::Number => "a number",
            Type::String => "a string",
            Type::Unit => "nothing",
            Type::Builtin(_) => "a built-in function",
            Type::Error => "an error",
        }
    }
}

/// Functions every Rivet program has. Each maps to Luau's own.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Builtin {
    Print,
    Error,
}

impl Builtin {
    pub const ALL: [Builtin; 2] = [Builtin::Print, Builtin::Error];

    pub fn name(self) -> &'static str {
        match self {
            Builtin::Print => "print",
            Builtin::Error => "error",
        }
    }
}

pub type LocalId = u32;
pub type TExprId = u32;

#[derive(Debug, Clone)]
pub struct Local {
    pub name: String,
    pub ty: Type,
    pub span: Span,
}

#[derive(Debug, Clone, PartialEq)]
pub enum TExprKind {
    Number(f64),
    String(String),
    Local(LocalId),
    Binary(BinOp, TExprId, TExprId),
    Neg(TExprId),
    Call(Builtin, Vec<TExprId>),
    /// A built-in named but not called. The checker lets it through only as
    /// the callee of a call, so it never reaches the optimizer.
    Builtin(Builtin),
    /// Where the checker found a mistake. Never reaches the optimizer.
    Error,
}

#[derive(Debug, Clone)]
pub struct TExpr {
    pub kind: TExprKind,
    pub ty: Type,
    pub span: Span,
}

#[derive(Debug, Clone)]
pub enum TStmt {
    Let {
        local: LocalId,
        value: TExprId,
        span: Span,
    },
    Expr {
        expr: TExprId,
        span: Span,
    },
}

impl TStmt {
    pub fn span(&self) -> Span {
        match self {
            TStmt::Let { span, .. } | TStmt::Expr { span, .. } => *span,
        }
    }
}

#[derive(Debug, Default)]
pub struct Program {
    pub locals: Vec<Local>,
    pub exprs: Vec<TExpr>,
    pub stmts: Vec<TStmt>,
}

impl Program {
    pub fn add(&mut self, kind: TExprKind, ty: Type, span: Span) -> TExprId {
        self.exprs.push(TExpr { kind, ty, span });
        (self.exprs.len() - 1) as TExprId
    }

    pub fn expr(&self, id: TExprId) -> &TExpr {
        &self.exprs[id as usize]
    }

    /// Whether running the expression can do anything besides give its value:
    /// print, stop with an error, or wait.
    pub fn has_effects(&self, id: TExprId) -> bool {
        match &self.expr(id).kind {
            TExprKind::Number(_)
            | TExprKind::String(_)
            | TExprKind::Local(_)
            | TExprKind::Builtin(_)
            | TExprKind::Error => false,
            TExprKind::Binary(_, a, b) => self.has_effects(*a) || self.has_effects(*b),
            TExprKind::Neg(a) => self.has_effects(*a),
            TExprKind::Call(..) => true,
        }
    }
}

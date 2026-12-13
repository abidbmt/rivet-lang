//! The syntax tree: what the text said, before names and types are known.
//! Expressions live in one array and point at each other by index, so the tree
//! is a few large allocations rather than one per node.

use crate::source::Span;

pub type ExprId = u32;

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

#[derive(Debug, Clone)]
pub enum ExprKind {
    Number(f64),
    String(String),
    Name(String),
    Binary(BinOp, ExprId, ExprId),
    Neg(ExprId),
    Call(ExprId, Vec<ExprId>),
}

#[derive(Debug, Clone)]
pub struct Expr {
    pub kind: ExprKind,
    pub span: Span,
}

#[derive(Debug, Clone)]
pub enum StmtKind {
    Let {
        name: String,
        name_span: Span,
        value: ExprId,
    },
    Expr(ExprId),
}

#[derive(Debug, Clone)]
pub struct Stmt {
    pub kind: StmtKind,
    pub span: Span,
}

#[derive(Debug, Default)]
pub struct Tree {
    pub stmts: Vec<Stmt>,
    pub exprs: Vec<Expr>,
}

impl Tree {
    pub fn add(&mut self, kind: ExprKind, span: Span) -> ExprId {
        self.exprs.push(Expr { kind, span });
        (self.exprs.len() - 1) as ExprId
    }

    pub fn expr(&self, id: ExprId) -> &Expr {
        &self.exprs[id as usize]
    }
}

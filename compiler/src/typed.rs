//! The typed program: every name resolved to the thing it means, every
//! expression with its type. The optimizer and the Luau writer read only this,
//! never the syntax tree, so the syntax can change without touching them.
//!
//! Expressions live in one array and point at each other by index. Locals and
//! functions are numbered; names matter only for messages and for the Luau
//! writer's choice of names.

use crate::source::Span;
use crate::types::{TypeId, Types};

pub use crate::types::StructId;

pub type LocalId = u32;
pub type TExprId = u32;
pub type FnId = u32;

/// Operators, each with one meaning: the checker picked it from the types.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BinOp {
    Add,
    Sub,
    Mul,
    Div,
    FloorDiv,
    Mod,
    Pow,
    /// `+` on two strings.
    Join,
    Eq,
    Ne,
    Lt,
    Le,
    Gt,
    Ge,
    And,
    Or,
}

impl BinOp {
    /// The operator as Rivet writes it, for messages.
    pub fn symbol(self) -> &'static str {
        match self {
            BinOp::Add | BinOp::Join => "+",
            BinOp::Sub => "-",
            BinOp::Mul => "*",
            BinOp::Div => "/",
            BinOp::FloorDiv => "//",
            BinOp::Mod => "%",
            BinOp::Pow => "^",
            BinOp::Eq => "==",
            BinOp::Ne => "!=",
            BinOp::Lt => "<",
            BinOp::Le => "<=",
            BinOp::Gt => ">",
            BinOp::Ge => ">=",
            BinOp::And => "and",
            BinOp::Or => "or",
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

#[derive(Debug, Clone)]
pub struct Local {
    pub name: String,
    pub ty: TypeId,
    /// Declared with `var`.
    pub mutable: bool,
    pub span: Span,
}

#[derive(Debug, Clone)]
pub struct StructDef {
    pub name: String,
    /// Each field's name, type and default value.
    pub fields: Vec<(String, TypeId, Option<TExprId>)>,
}

#[derive(Debug, Clone)]
pub struct Function {
    pub name: String,
    pub params: Vec<LocalId>,
    pub ret: TypeId,
    pub body: Block,
    pub span: Span,
}

#[derive(Debug, Clone, Default, PartialEq)]
pub struct Block {
    pub stmts: Vec<TStmt>,
    /// The last line, when it gives the block's value.
    pub tail: Option<TExprId>,
}

/// Where an assignment writes.
#[derive(Debug, Clone, PartialEq)]
pub enum Place {
    Local(LocalId),
    /// A property, a struct's field.
    Field(TExprId, String),
    /// A map's entry.
    Index(TExprId, TExprId),
}

#[derive(Debug, Clone, PartialEq)]
pub enum TStmt {
    /// `let` and `var`.
    Let {
        local: LocalId,
        value: TExprId,
        span: Span,
    },
    Expr {
        expr: TExprId,
        span: Span,
    },
    Assign {
        place: Place,
        value: TExprId,
        span: Span,
    },
    While {
        cond: TExprId,
        body: Block,
        span: Span,
    },
    /// `for i in a..b`, both ends in.
    Range {
        var: Option<LocalId>,
        from: TExprId,
        to: TExprId,
        body: Block,
        span: Span,
    },
    /// `for x in list`.
    Each {
        var: Option<LocalId>,
        list: TExprId,
        body: Block,
        span: Span,
    },
    /// A named function declared here.
    Fn {
        f: FnId,
        span: Span,
    },
    /// `on signal |a, b| { ... }`.
    On {
        signal: TExprId,
        params: Vec<LocalId>,
        body: Block,
        span: Span,
    },
    /// `after(seconds) { ... }`.
    After {
        delay: TExprId,
        body: Block,
        span: Span,
    },
}

impl TStmt {
    pub fn span(&self) -> Span {
        match self {
            TStmt::Let { span, .. }
            | TStmt::Expr { span, .. }
            | TStmt::Assign { span, .. }
            | TStmt::While { span, .. }
            | TStmt::Range { span, .. }
            | TStmt::Each { span, .. }
            | TStmt::Fn { span, .. }
            | TStmt::On { span, .. }
            | TStmt::After { span, .. } => *span,
        }
    }
}

#[derive(Debug, Clone, PartialEq)]
pub enum TExprKind {
    Number(f64),
    String(String),
    Bool(bool),
    Nil,
    Local(LocalId),
    /// A named function, as a value or to call.
    Fn(FnId),
    /// A Luau global the program reads, such as `workspace`.
    Global(String),
    /// A Roblox service, such as `Players`, read once at the top.
    Service(String),
    Binary(BinOp, TExprId, TExprId),
    Not(TExprId),
    Neg(TExprId),
    /// A call of a function value.
    Call(TExprId, Vec<TExprId>),
    /// `object:Name(args)`: a Roblox method.
    Method(TExprId, String, Vec<TExprId>),
    /// `Color3.fromRGB(args)`, `math.random(args)`: a dotted Luau function.
    Static(String, Vec<TExprId>),
    Builtin(Builtin, Vec<TExprId>),
    /// `object.Name`: a property, a field, a data type's field.
    Field(TExprId, String),
    /// `map[key]`.
    Index(TExprId, TExprId),
    /// `map.remove(key)`.
    Remove(TExprId, TExprId),
    /// `Part(Name: "x", Parent: workspace)`: `Parent` is always set last.
    NewInstance(String, Vec<(String, TExprId)>),
    /// A struct, with its fields in the order written.
    NewStruct(StructId, Vec<(String, TExprId)>),
    /// An empty map, `[:]`.
    NewMap,
    /// `Enum.PartType.Cylinder`.
    EnumItem(String, String),
    If {
        cond: TExprId,
        then: Block,
        els: Option<Block>,
    },
    /// `a ?? b`: `b` runs only when `a` is nil.
    Coalesce(TExprId, TExprId),
    Return(Option<TExprId>),
    Break,
    Continue,
    /// `value as? Class`: the value when it is a `Class`, else nil.
    AsClass(TExprId, String),
    /// Where the checker found a mistake. Never reaches the optimizer.
    Error,
}

#[derive(Debug, Clone)]
pub struct TExpr {
    pub kind: TExprKind,
    pub ty: TypeId,
    pub span: Span,
}

#[derive(Default)]
pub struct Program {
    pub types: Types,
    pub locals: Vec<Local>,
    pub exprs: Vec<TExpr>,
    pub fns: Vec<Function>,
    pub structs: Vec<StructDef>,
    /// The file's top level, in order.
    pub body: Block,
}

impl Program {
    pub fn add(&mut self, kind: TExprKind, ty: TypeId, span: Span) -> TExprId {
        self.exprs.push(TExpr { kind, ty, span });
        (self.exprs.len() - 1) as TExprId
    }

    pub fn expr(&self, id: TExprId) -> &TExpr {
        &self.exprs[id as usize]
    }

    /// The expressions `id` reads directly, in the order they run.
    pub fn children(&self, id: TExprId) -> Vec<TExprId> {
        match &self.expr(id).kind {
            TExprKind::Number(_)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::Nil
            | TExprKind::Local(_)
            | TExprKind::Fn(_)
            | TExprKind::Global(_)
            | TExprKind::Service(_)
            | TExprKind::NewMap
            | TExprKind::EnumItem(..)
            | TExprKind::Break
            | TExprKind::Continue
            | TExprKind::Error => Vec::new(),
            TExprKind::Binary(_, a, b) | TExprKind::Index(a, b) | TExprKind::Remove(a, b) => {
                vec![*a, *b]
            }
            TExprKind::Coalesce(a, b) => vec![*a, *b],
            TExprKind::Not(a) | TExprKind::Neg(a) | TExprKind::Field(a, _) => vec![*a],
            TExprKind::AsClass(a, _) => vec![*a],
            TExprKind::Return(a) => a.iter().copied().collect(),
            TExprKind::Call(f, args) => std::iter::once(*f).chain(args.iter().copied()).collect(),
            TExprKind::Method(o, _, args) => {
                std::iter::once(*o).chain(args.iter().copied()).collect()
            }
            TExprKind::Static(_, args) | TExprKind::Builtin(_, args) => args.clone(),
            TExprKind::NewInstance(_, props) | TExprKind::NewStruct(_, props) => {
                props.iter().map(|(_, v)| *v).collect()
            }
            TExprKind::If { cond, .. } => vec![*cond],
        }
    }

    /// Whether running the expression can do anything besides give its value:
    /// call something, change something, stop with an error, or leave.
    pub fn has_effects(&self, id: TExprId) -> bool {
        match &self.expr(id).kind {
            TExprKind::Call(..)
            | TExprKind::Method(..)
            | TExprKind::Static(..)
            | TExprKind::Builtin(..)
            | TExprKind::Remove(..)
            | TExprKind::NewInstance(..)
            | TExprKind::Return(_)
            | TExprKind::Break
            | TExprKind::Continue
            | TExprKind::AsClass(..)
            | TExprKind::Error => true,
            // Reading a Roblox property can run engine code, and reading nil's
            // field stops with an error.
            TExprKind::Field(..) | TExprKind::Index(..) => true,
            // Arithmetic on numbers has no effects; on Roblox data types it
            // calls the engine, and a mistake stops with an error.
            TExprKind::Binary(..) | TExprKind::Neg(_) | TExprKind::Not(_) => {
                self.children(id).iter().any(|&c| self.has_effects(c))
                    || !matches!(
                        self.types.get(self.expr(id).ty),
                        crate::types::Ty::Int
                            | crate::types::Ty::Number
                            | crate::types::Ty::Bool
                            | crate::types::Ty::String
                    )
            }
            TExprKind::If { cond, then, els } => {
                self.has_effects(*cond)
                    || self.block_has_effects(then)
                    || els.as_ref().is_some_and(|b| self.block_has_effects(b))
            }
            _ => self.children(id).iter().any(|&c| self.has_effects(c)),
        }
    }

    /// Calls `f` on `e` and every expression inside it, blocks included.
    pub fn each_expr(&self, e: TExprId, f: &mut dyn FnMut(TExprId)) {
        f(e);
        if let TExprKind::If { then, els, .. } = &self.expr(e).kind {
            self.each_expr_in_block(then, f);
            if let Some(b) = els {
                self.each_expr_in_block(b, f);
            }
        }
        for c in self.children(e) {
            self.each_expr(c, f);
        }
    }

    pub fn each_expr_in_block(&self, b: &Block, f: &mut dyn FnMut(TExprId)) {
        for s in &b.stmts {
            self.each_expr_in_stmt(s, f);
        }
        if let Some(t) = b.tail {
            self.each_expr(t, f);
        }
    }

    /// Calls `f` on every expression of a statement, blocks included, and a
    /// declared function's body.
    pub fn each_expr_in_stmt(&self, s: &TStmt, f: &mut dyn FnMut(TExprId)) {
        let (exprs, blocks): (Vec<TExprId>, Vec<&Block>) = match s {
            TStmt::Let { value, .. } => (vec![*value], vec![]),
            TStmt::Expr { expr, .. } => (vec![*expr], vec![]),
            TStmt::Assign { place, value, .. } => {
                let mut v = match place {
                    Place::Local(_) => vec![],
                    Place::Field(o, _) => vec![*o],
                    Place::Index(o, k) => vec![*o, *k],
                };
                v.push(*value);
                (v, vec![])
            }
            TStmt::While { cond, body, .. } => (vec![*cond], vec![body]),
            TStmt::Range { from, to, body, .. } => (vec![*from, *to], vec![body]),
            TStmt::Each { list, body, .. } => (vec![*list], vec![body]),
            TStmt::On { signal, body, .. } => (vec![*signal], vec![body]),
            TStmt::After { delay, body, .. } => (vec![*delay], vec![body]),
            TStmt::Fn { f: id, .. } => (vec![], vec![&self.fns[*id as usize].body]),
        };
        for e in exprs {
            self.each_expr(e, f);
        }
        for b in blocks {
            self.each_expr_in_block(b, f);
        }
    }

    pub fn block_has_effects(&self, b: &Block) -> bool {
        !b.stmts.is_empty() || b.tail.is_some_and(|t| self.has_effects(t))
    }
}

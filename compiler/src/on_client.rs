//! What of the program a client never runs: what stands where an `@once` bool
//! is true. `@once server: bool` is true on the server alone, so on a client
//! every read of it is false, and `if at.server { ... }` is left out there:
//! the block may name what only the server has, and no client is sent it.
//!
//! [`left_out`] gives the program without those blocks. The checker walks it
//! for what a client runs (`check.rs`, `sides`), and the client's module is
//! written from it, so what is checked and what is written are one thing.
//!
//! It knows a condition by what is written in the function itself: the field,
//! `not`, `and`, `or`, and a `let` of these. A bool given to another function
//! is any bool there.

use crate::fast::HashMap;

use crate::diag::Diagnostic;
use crate::source::Span;
use crate::typed::*;
use crate::types::{Ty, TypeId};

/// Whether some struct marks a bool `@once`.
pub fn marks(p: &Program) -> bool {
    p.structs.iter().any(|s| !s.once.is_empty())
}

/// Whether `e` reads a bool marked `@once`: `at.server`.
pub fn reads_mark(p: &Program, e: TExprId) -> bool {
    match &p.expr(e).kind {
        TExprKind::Field(o, f) => {
            let ty = p.types.strip_optional(p.expr(*o).ty);
            matches!(p.types.get(ty), Ty::Struct(s, _) if p.structs[*s as usize].once.contains(f))
        }
        _ => false,
    }
}

/// What the conditions of a program are on every client.
pub struct Known<'a> {
    p: &'a Program,
    /// What each `let` holds, for the bools.
    lets: HashMap<LocalId, TExprId>,
}

impl Known<'_> {
    fn new(p: &Program) -> Known<'_> {
        let mut lets = HashMap::default();
        for b in crate::follow::blocks(p) {
            for s in &b.stmts {
                if let TStmt::Let { local, value, .. } = s {
                    let l = &p.locals[*local as usize];
                    if !l.mutable && l.ty == crate::types::BOOL {
                        lets.insert(*local, *value);
                    }
                }
            }
        }
        Known { p, lets }
    }

    /// The same for the program as a client runs it, or `None` where no bool is
    /// marked: what the checker asks.
    pub fn marked(p: &Program) -> Option<Known<'_>> {
        marks(p).then(|| Known::new(p))
    }

    /// `Some(false)` for a condition that is false on every client,
    /// `at.server`, `Some(true)` for one that is true there, `not at.server`.
    fn on_client(&self, e: TExprId) -> Option<bool> {
        match &self.p.expr(e).kind {
            TExprKind::Field(..) => reads_mark(self.p, e).then_some(false),
            TExprKind::Not(a) => self.on_client(*a).map(|b| !b),
            TExprKind::Binary(op @ (BinOp::And | BinOp::Or), a, b) => {
                // `and` ends at the first false one, `or` at the first true one.
                let ends = *op == BinOp::Or;
                match (self.on_client(*a), self.on_client(*b)) {
                    (Some(x), _) | (_, Some(x)) if x == ends => Some(ends),
                    (Some(_), Some(_)) => Some(!ends),
                    _ => None,
                }
            }
            TExprKind::Local(l) => self.on_client(*self.lets.get(l)?),
            _ => None,
        }
    }

    // ---- What the checker tells ----

    /// Whether a value given to a marked bool is `false` on a client.
    fn is_false(&self, e: TExprId) -> bool {
        matches!(self.p.expr(e).kind, TExprKind::Bool(false)) || self.on_client(e) == Some(false)
    }

    fn never_true(&self, field: &str, value: TExprId) -> Diagnostic {
        Diagnostic::new(
            self.p.expr(value).span,
            format!("`{field}` is true on the server alone, and this runs on the client"),
        )
        .help(format!(
            "`{field}: false`: `@once` marks it, so a client leaves out what stands under it"
        ))
    }

    /// A struct a client makes with a marked bool that isn't `false`.
    pub fn made_there(&self, s: StructId, fields: &[(Name, TExprId)]) -> Option<Diagnostic> {
        let once = &self.p.structs[s as usize].once;
        let (f, v) = fields
            .iter()
            .find(|(f, v)| once.contains(f) && !self.is_false(*v))?;
        Some(self.never_true(f, *v))
    }

    /// A line of a client's that sets one to what isn't `false`.
    pub fn set_there(&self, s: &TStmt) -> Option<Diagnostic> {
        let TStmt::Assign {
            place: Place::Field(o, f),
            value,
            ..
        } = s
        else {
            return None;
        };
        let ty = self.p.types.strip_optional(self.p.expr(*o).ty);
        let Ty::Struct(s, _) = self.p.types.get(ty) else {
            return None;
        };
        (self.p.structs[*s as usize].once.contains(f) && !self.is_false(*value))
            .then(|| self.never_true(f, *value))
    }

    /// How the marked bool is written where `at` stands, `at.server`: through
    /// a value its function is given, or one a function value around it is.
    fn written(&self, within: Option<FnId>, at: Span) -> Option<String> {
        let p = self.p;
        let of = |l: &LocalId| {
            let l = &p.locals[*l as usize];
            match p.types.get(p.types.strip_optional(l.ty)) {
                Ty::Struct(s, _) => {
                    let once = p.structs[*s as usize].once.first()?;
                    Some(format!("{}.{once}", l.name))
                }
                _ => None,
            }
        };
        let given = within.map(|f| &p.fns[f as usize].params);
        given.into_iter().flatten().find_map(of).or_else(|| {
            let around = |s: Span| s.start <= at.start && at.end <= s.end;
            p.exprs.iter().find_map(|x| match &x.kind {
                TExprKind::Closure { params, .. } if around(x.span) => params.iter().find_map(of),
                _ => None,
            })
        })
    }

    /// The mistake `d` of a client, in the function `within`, told where a
    /// step can mend it. A function that isn't told which side it runs on is
    /// called by one that is: the call goes under `if at.server`.
    pub fn told(
        &self,
        reached: &HashMap<FnId, (TExprId, Option<FnId>)>,
        within: Option<FnId>,
        d: &Diagnostic,
    ) -> Option<Diagnostic> {
        let p = self.p;
        let goes = |bool: &str| {
            format!(
                "what only the server does goes under `if {bool} {{ ... }}`, which no client is sent"
            )
        };
        if let Some(bool) = self.written(within, d.span) {
            return Some(d.clone().help(goes(&bool)));
        }
        // Each function is reached once, so this ends.
        let mut within = within;
        while let Some(f) = within
            && let Some(&(call, by)) = reached.get(&f)
        {
            within = by;
            let at = p.expr(call).span;
            let Some(bool) = self.written(by, at) else {
                continue;
            };
            let name = &p.fns[f as usize].name;
            let why = d
                .message
                .split_once(", and this runs on ")
                .or_else(|| d.message.split_once("; this runs on "))
                .map_or(d.message.as_str(), |(why, _)| why);
            let msg = format!("`{name}` can't run on the client: {why}");
            return Some(Diagnostic::new(at, msg).help(goes(&bool)));
        }
        None
    }
}

/// Whether a block always leaves where it stands: past
/// `if not at.server { return }`, the rest runs on the server alone.
pub fn leaves(p: &Program, b: &Block) -> bool {
    let last = match (b.tail, b.stmts.last()) {
        (Some(t), _) => t,
        (None, Some(TStmt::Expr { expr, .. })) => *expr,
        _ => return false,
    };
    matches!(
        p.expr(last).kind,
        TExprKind::Return(_)
            | TExprKind::Break(_)
            | TExprKind::Continue
            | TExprKind::Builtin(Builtin::Error, _)
    )
}

/// The program as a client runs it, without what stands where an `@once` bool
/// is true; `None` where nothing does.
pub fn left_out(p: &Program) -> Option<Program> {
    if !marks(p) {
        return None;
    }
    let known = Known::new(p);
    let there: HashMap<TExprId, bool> = (0..p.exprs.len() as TExprId)
        .filter(|&e| p.expr(e).ty == crate::types::BOOL)
        .filter_map(|e| Some((e, known.on_client(e)?)))
        .collect();
    if there.is_empty() {
        return None;
    }
    let mut out = Without {
        there: &there,
        same: HashMap::default(),
        p: p.clone(),
    };
    // First what each expression is there, then the lines around them.
    let all = 0..p.exprs.len();
    for e in all.clone() {
        out.expr(e as TExprId);
    }
    let same = std::mem::take(&mut out.same);
    for &e in same.keys() {
        let mut from = e;
        while let Some(&next) = same.get(&from) {
            from = next;
        }
        out.p.exprs[e as usize].kind = out.p.exprs[from as usize].kind.clone();
    }
    for e in all {
        let mut kind = std::mem::replace(&mut out.p.exprs[e].kind, TExprKind::Error);
        match &mut kind {
            TExprKind::If { then, els, .. } => {
                std::iter::once(then).chain(els).for_each(|b| out.block(b))
            }
            TExprKind::Match { arms, .. } => {
                arms.iter_mut().for_each(|a| out.block(&mut a.body));
            }
            TExprKind::Closure { body, .. } => out.block(body),
            _ => {}
        }
        out.p.exprs[e].kind = kind;
    }
    let mut body = std::mem::take(&mut out.p.body);
    out.block(&mut body);
    out.p.body = body;
    for f in 0..out.p.fns.len() {
        let mut body = std::mem::take(&mut out.p.fns[f].body);
        out.block(&mut body);
        out.ends(&mut body);
        out.p.fns[f].body = body;
    }
    Some(out.p)
}

/// Whether a condition only reads fields and compares them, so it needn't be
/// asked where nothing hangs on it.
fn only_asks(p: &Program, e: TExprId) -> bool {
    let read = match &p.expr(e).kind {
        TExprKind::Local(_)
        | TExprKind::Number(_)
        | TExprKind::String(_)
        | TExprKind::Bool(_)
        | TExprKind::Nil => true,
        TExprKind::Field(o, _) => {
            matches!(p.types.get(p.types.base(p.expr(*o).ty)), Ty::Struct(..))
        }
        TExprKind::Not(_) | TExprKind::Binary(..) | TExprKind::IsCase(..) => true,
        _ => false,
    };
    read && p.children(e).into_iter().all(|c| only_asks(p, c))
}

struct Without<'a> {
    /// Each condition that is one thing on every client.
    there: &'a HashMap<TExprId, bool>,
    /// Each expression that gives there what another in it gives.
    same: HashMap<TExprId, TExprId>,
    p: Program,
}

impl Without<'_> {
    fn expr(&mut self, e: TExprId) {
        let ty = self.p.expr(e).ty;
        let mut kind = std::mem::replace(&mut self.p.exprs[e as usize].kind, TExprKind::Error);
        match &mut kind {
            // `at.server and secret()`: the right side never runs.
            TExprKind::Binary(op @ (BinOp::And | BinOp::Or), a, _)
                if self.there.get(a) == Some(&(*op == BinOp::Or)) =>
            {
                self.same.insert(e, *a);
            }
            TExprKind::If {
                cond,
                bind: None,
                then,
                els,
            } => match (self.there.get(cond), els.as_mut()) {
                (Some(&first), Some(other)) => {
                    if !first {
                        *then = std::mem::take(other);
                    }
                    match then.tail {
                        // One value, whatever the condition says.
                        Some(t)
                            if then.stmts.is_empty()
                                && self.moves(t)
                                && only_asks(&self.p, *cond) =>
                        {
                            self.same.insert(e, t);
                        }
                        _ => {
                            if !first {
                                *cond = self.not(*cond);
                            }
                            *els = self.none(then, ty);
                        }
                    }
                }
                (Some(false), None) => *then = Block::default(),
                _ => {}
            },
            TExprKind::Match { arms, .. } => {
                arms.retain(|a| a.guard.is_none_or(|g| self.there.get(&g) != Some(&false)));
            }
            _ => {}
        }
        self.p.exprs[e as usize].kind = kind;
    }

    fn block(&mut self, b: &mut Block) {
        let there = self.there;
        let p = &self.p;
        // An `if` whose block is left out, where asking does nothing else.
        b.stmts.retain(|s| match s {
            TStmt::Expr { expr, .. } => !matches!(
                &p.expr(*expr).kind,
                TExprKind::If { cond, bind: None, then, els: None }
                    if there.get(cond) == Some(&false)
                        && *then == Block::default()
                        && only_asks(p, *cond)
            ),
            _ => true,
        });
        // What is past `if not at.server { return }`.
        let past = b.stmts.iter().position(|s| match s {
            TStmt::Expr { expr, .. } => matches!(
                &p.expr(*expr).kind,
                TExprKind::If { cond, bind: None, then, els: None }
                    if there.get(cond) == Some(&true) && leaves(p, then)
            ),
            _ => false,
        });
        if let Some(i) = past {
            b.stmts.truncate(i + 1);
            if let Some(t) = b.tail {
                let of = self.p.expr(t).clone();
                b.tail = Some(self.p.add(TExprKind::Nil, of.ty, of.span));
            }
        }
        for s in &mut b.stmts {
            match s {
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. }
                | TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } => self.block(body),
                _ => {}
            }
        }
    }

    /// A function's last line `if not at.server { return }`, with nothing
    /// after it on a client, is no line there.
    fn ends(&self, body: &mut Block) {
        let Some(TStmt::Expr { expr, .. }) = body.stmts.last().filter(|_| body.tail.is_none())
        else {
            return;
        };
        let p = &self.p;
        let leaves = |b: &Block| {
            let last = match (b.stmts.as_slice(), b.tail) {
                ([], Some(t)) => t,
                ([TStmt::Expr { expr, .. }], None) => *expr,
                _ => return false,
            };
            matches!(p.expr(last).kind, TExprKind::Return(None))
        };
        if let TExprKind::If {
            cond,
            bind: None,
            then,
            els: None,
        } = &p.expr(*expr).kind
            && self.there.get(cond) == Some(&true)
            && leaves(then)
            && only_asks(p, *cond)
        {
            body.stmts.pop();
        }
    }

    /// Whether an expression may stand where another did: what the program
    /// keeps beside one by its place in the list stays with that one.
    fn moves(&self, e: TExprId) -> bool {
        matches!(
            self.p.expr(e).kind,
            TExprKind::Number(_)
                | TExprKind::String(_)
                | TExprKind::Bool(_)
                | TExprKind::Nil
                | TExprKind::Local(_)
                | TExprKind::Field(..)
                | TExprKind::EnumItem(..)
                | TExprKind::Binary(..)
                | TExprKind::Not(_)
                | TExprKind::Neg(_)
                | TExprKind::Call(..)
                | TExprKind::NewList(_)
                | TExprKind::NewCase(..)
                | TExprKind::NewStruct(..)
                | TExprKind::If { .. }
        )
    }

    fn not(&mut self, e: TExprId) -> TExprId {
        let of = self.p.expr(e).clone();
        self.p.add(TExprKind::Not(e), of.ty, of.span)
    }

    /// The other branch of an `if` that always takes `then` on a client: `nil`
    /// where the `if` gives a value.
    fn none(&mut self, then: &Block, ty: TypeId) -> Option<Block> {
        let span = self.p.expr(then.tail?).span;
        let nil = self.p.add(TExprKind::Nil, ty, span);
        Some(Block {
            stmts: Vec::new(),
            tail: Some(nil),
        })
    }
}

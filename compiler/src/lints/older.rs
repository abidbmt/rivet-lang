//! Lints that point to the form Rivet has for a job: code that checks and
//! does what it says, written the way Luau would, where a form of Rivet says
//! it shorter, checks more, or works on every device. Each names the form,
//! as docs/style.md does, and goes when the code is written in it.

use std::collections::{HashMap, HashSet};

use super::{Lint, Linter};
use crate::diag::Fix;
use crate::source::Span;
use crate::syntax::tree::{
    self, AssignOp, BinOp as TBinOp, Block as TBlock, Cond, DeclKind, Else, ExprId, ExprKind,
    StmtKind, TypeKind,
};
use crate::typed::*;
use crate::types::Ty;

/// The Mouse's buttons, which an `input struct` binds as `.MouseLeftButton`
/// and `.MouseRightButton`.
/// The properties that show an image by its id, each one an `Image` field of
/// an `asset struct` fills: Roblox's API types them `ContentId`.
const IMAGES: [&str; 30] = [
    "ActivatedCursorIcon",
    "BottomImage",
    "CameraButtonIcon",
    "ColorMap",
    "CursorIcon",
    "FallbackImage",
    "Graphic",
    "HoverImage",
    "Icon",
    "Image",
    "MetalnessMap",
    "MidImage",
    "MoonTextureId",
    "MouseIcon",
    "NormalMap",
    "PantsTemplate",
    "PressedImage",
    "RoughnessMap",
    "ShirtTemplate",
    "SkyboxBk",
    "SkyboxDn",
    "SkyboxFt",
    "SkyboxLf",
    "SkyboxRt",
    "SkyboxUp",
    "SunTextureId",
    "Texture",
    "TextureID",
    "TextureId",
    "TopImage",
];

const MOUSE_BUTTONS: [&str; 4] = ["Button1Down", "Button1Up", "Button2Down", "Button2Up"];

impl<'a> Linter<'a> {
    /// Whether the file that holds `at` names the enum, so a fix may write
    /// its name there.
    fn names_enum(&self, e: EnumId, at: Span) -> bool {
        let part = self.file.part_at(at.start);
        let here = |s: &Span| self.file.part_at(s.start) == part;
        self.names
            .defs
            .iter()
            .any(|(s, sym)| *sym == crate::names::Sym::Enum(e) && here(s))
            || self
                .uses
                .get(&crate::names::Sym::Enum(e))
                .is_some_and(|spans| spans.iter().any(here))
    }

    // ---- On the syntax tree: how the code is written. ----

    /// `x = x + v`, which `x += v` says: of a name, a field or a list's
    /// place; and `m[k] = (m[k] ?? 0) + v`, a count kept per key, which
    /// `m[k] += v` says, since `+=` starts a missing entry at 0.
    pub(super) fn compound(&mut self, span: Span, op: AssignOp, target: ExprId, value: ExprId) {
        if op != AssignOp::Set {
            return;
        }
        let ExprKind::Binary(bop, a, b) = &self.tree.expr(value).kind else {
            return;
        };
        let with = match bop {
            TBinOp::Add => "+=",
            TBinOp::Sub => "-=",
            TBinOp::Mul => "*=",
            TBinOp::Div => "/=",
            TBinOp::FloorDiv => "//=",
            TBinOp::Mod => "%=",
            TBinOp::Pow => "^=",
            _ => return,
        };
        // A place read twice the same: names, fields and written values,
        // so `+=` reading it once changes nothing.
        if !self.same_place(target) {
            return;
        }
        let place = self.tree.sexp_expr(target);
        let from_zero = matches!(bop, TBinOp::Add | TBinOp::Sub)
            && matches!(self.tree.expr(target).kind, ExprKind::Index(..))
            && matches!(
                &self.tree.expr(*a).kind,
                ExprKind::Binary(TBinOp::Coalesce, read, zero)
                    if self.tree.sexp_expr(*read) == place
                        && matches!(self.tree.expr(*zero).kind, ExprKind::Number(n, _) if n == 0.0)
            );
        if !from_zero && self.tree.sexp_expr(*a) != place {
            return;
        }
        let what = self.text(self.tree.expr(target).span).to_string();
        let by = self.text(self.tree.expr(*b).span).to_string();
        let message = if from_zero {
            format!(
                "this counts `{what}` from 0 by hand: `{what} {with} ...` starts a missing entry at 0"
            )
        } else {
            format!("this sets `{what}` from itself: `{what} {with} ...` says it")
        };
        let new = format!("{what} {with} {by}");
        self.warn_fix(
            Lint::Compound,
            span,
            message,
            &format!("write `{new}`"),
            Fix::Replace {
                title: format!("Write `{new}`"),
                span,
                text: new.clone(),
            },
        );
    }

    /// A name, a field of one, or a place of a list or map indexed by
    /// such values and values written out: reading it twice reads the same.
    fn same_place(&self, e: ExprId) -> bool {
        match &self.tree.expr(e).kind {
            ExprKind::Name(_) | ExprKind::SelfValue => true,
            ExprKind::Field(o, _) => self.same_place(*o),
            ExprKind::Index(o, keys) => {
                keys.len() == 1 && self.same_place(*o) && self.plain_value(keys[0])
            }
            _ => false,
        }
    }

    fn plain_value(&self, e: ExprId) -> bool {
        match &self.tree.expr(e).kind {
            ExprKind::Number(..) | ExprKind::String(_) | ExprKind::Bool(_) | ExprKind::Case(_) => {
                true
            }
            ExprKind::Binary(op, a, b) => {
                matches!(
                    op,
                    TBinOp::Add | TBinOp::Sub | TBinOp::Mul | TBinOp::FloorDiv | TBinOp::Mod
                ) && self.plain_value(*a)
                    && self.plain_value(*b)
            }
            _ => self.same_place(e),
        }
    }

    /// `"a" + b`: a string joined with `+`, which `"a{b}"` says. Only the
    /// outermost `+` of a chain is said.
    pub(super) fn joined(&mut self, e: ExprId, said: &mut HashSet<(u32, u32)>) {
        let x = self.tree.expr(e);
        let ExprKind::Binary(TBinOp::Add, a, b) = &x.kind else {
            return;
        };
        if said
            .iter()
            .any(|&(s, end)| s <= x.span.start && x.span.end <= end)
        {
            return;
        }
        let text = |id: ExprId| {
            matches!(
                self.tree.expr(id).kind,
                ExprKind::String(_) | ExprKind::Interp(_)
            )
        };
        if !text(*a) && !text(*b) && !self.joins_text(*a) {
            return;
        }
        said.insert((x.span.start, x.span.end));
        self.warn(
            Lint::Joined,
            x.span,
            "a string joined with `+`: one string with `{ }` says it".into(),
            "write the values inside the string, as `\"{name} has {coins} coins\"`",
        );
    }

    /// Whether a `+` chain's left side is itself a `+` with text in it.
    fn joins_text(&self, e: ExprId) -> bool {
        match &self.tree.expr(e).kind {
            ExprKind::Binary(TBinOp::Add, a, b) => {
                matches!(
                    self.tree.expr(*b).kind,
                    ExprKind::String(_) | ExprKind::Interp(_)
                ) || matches!(
                    self.tree.expr(*a).kind,
                    ExprKind::String(_) | ExprKind::Interp(_)
                ) || self.joins_text(*a)
            }
            _ => false,
        }
    }

    /// An `if` chain whose every test compares one value with a written
    /// one, three tests or more, which a `match` on the value says.
    pub(super) fn if_to_match(&mut self, e: ExprId) {
        let mut subject: Option<String> = None;
        let mut tests = 0;
        let mut at = e;
        loop {
            let ExprKind::If { cond, els, .. } = &self.tree.expr(at).kind else {
                return;
            };
            let Cond::Expr(c) = cond else {
                return;
            };
            let Some(s) = self.compared(*c) else {
                return;
            };
            match &subject {
                Some(was) if *was != s => return,
                Some(_) => {}
                None => subject = Some(s),
            }
            tests += 1;
            match els {
                Some(Else::If(next)) => at = *next,
                _ => break,
            }
        }
        if tests < 3 {
            return;
        }
        let ExprKind::If {
            cond: Cond::Expr(c),
            ..
        } = &self.tree.expr(e).kind
        else {
            return;
        };
        let name = self.subject_text(*c);
        let at = self.tree.expr(e).span;
        self.warn(
            Lint::IfChain,
            Span {
                start: at.start,
                end: at.start + 2,
            },
            format!("each branch of this `if` compares `{name}` with a value: a `match` says it"),
            &format!("write `match {name} {{ ... }}`, an arm for each value, `a | b` for either"),
        );
    }

    /// `x == .Q`, or `x == .Q or x == .E`: the compared value as the tree
    /// writes it, when it calls nothing and the other side is written out.
    fn compared(&self, c: ExprId) -> Option<String> {
        match &self.tree.expr(c).kind {
            ExprKind::Binary(TBinOp::Eq, a, b) => {
                let written = |id: ExprId| {
                    matches!(
                        self.tree.expr(id).kind,
                        ExprKind::Case(_) | ExprKind::Number(..) | ExprKind::String(_)
                    )
                };
                let x = if written(*b) {
                    *a
                } else if written(*a) {
                    *b
                } else {
                    return None;
                };
                if written(x) || !self.calls_nothing(x) {
                    return None;
                }
                Some(self.tree.sexp_expr(x))
            }
            ExprKind::IsCase(x, false, _) => {
                self.calls_nothing(*x).then(|| self.tree.sexp_expr(*x))
            }
            ExprKind::Binary(TBinOp::Or, a, b) => {
                let l = self.compared(*a)?;
                (self.compared(*b)? == l).then_some(l)
            }
            _ => None,
        }
    }

    fn subject_text(&self, c: ExprId) -> String {
        match &self.tree.expr(c).kind {
            ExprKind::Binary(TBinOp::Or, a, _) => self.subject_text(*a),
            ExprKind::IsCase(x, ..) => self.text(self.tree.expr(*x).span).to_string(),
            ExprKind::Binary(TBinOp::Eq, a, b) => {
                let side = if matches!(
                    self.tree.expr(*b).kind,
                    ExprKind::Case(_) | ExprKind::Number(..) | ExprKind::String(_)
                ) {
                    *a
                } else {
                    *b
                };
                self.text(self.tree.expr(side).span).to_string()
            }
            _ => String::new(),
        }
    }

    /// `x!` where a test just said `x` is there: inside `if x != nil`, or
    /// after `x == nil or` in the same test. `if let`, `?.` and `??` take it
    /// out once.
    pub(super) fn tested_then_forced(&mut self, e: ExprId) {
        let ExprKind::If {
            cond: Cond::Expr(c),
            then,
            ..
        } = &self.tree.expr(e).kind
        else {
            return;
        };
        let mut there: Vec<String> = Vec::new();
        self.tested_there(*c, &mut there);
        let mut found: Vec<Span> = Vec::new();
        for p in &there {
            self.forced_in_block(then, p, &mut found);
        }
        self.forced_in_test(*c, &mut found);
        found.sort_by_key(|s| s.start);
        found.dedup();
        for at in found {
            let what = self.text(at).trim_end_matches('!').to_string();
            self.warn(
                Lint::TestThenForce,
                at,
                format!("`{what}` was just tested against `nil`, and `!` takes it out again"),
                &format!(
                    "take it out once: `if let x = {what} {{ ... }}`, or read through it with `?.` and `??`"
                ),
            );
        }
    }

    /// What a test says is there when it is true: `x != nil`, alone or
    /// joined with `and`.
    fn tested_there(&self, c: ExprId, out: &mut Vec<String>) {
        match &self.tree.expr(c).kind {
            ExprKind::Binary(TBinOp::Ne, a, b) => {
                if matches!(self.tree.expr(*b).kind, ExprKind::Nil) && self.calls_nothing(*a) {
                    out.push(self.tree.sexp_expr(*a));
                }
            }
            ExprKind::Binary(TBinOp::And, a, b) => {
                self.tested_there(*a, out);
                self.tested_there(*b, out);
            }
            _ => {}
        }
    }

    /// `x == nil or ... x! ...` and `x != nil and ... x! ...`, in one test.
    fn forced_in_test(&self, c: ExprId, found: &mut Vec<Span>) {
        let ExprKind::Binary(op @ (TBinOp::Or | TBinOp::And), a, b) = &self.tree.expr(c).kind
        else {
            return;
        };
        let want = if *op == TBinOp::Or {
            TBinOp::Eq
        } else {
            TBinOp::Ne
        };
        if let ExprKind::Binary(t, x, n) = &self.tree.expr(*a).kind
            && *t == want
            && matches!(self.tree.expr(*n).kind, ExprKind::Nil)
            && self.calls_nothing(*x)
        {
            let p = self.tree.sexp_expr(*x);
            self.forced_in_expr(*b, &p, found);
        }
        self.forced_in_test(*a, found);
        self.forced_in_test(*b, found);
    }

    fn forced_in_block(&self, b: &TBlock, p: &str, found: &mut Vec<Span>) {
        for &s in &b.stmts {
            match &self.tree.stmt(s).kind {
                StmtKind::Expr(e) => self.forced_in_expr(*e, p, found),
                StmtKind::Assign(_, t, v) => {
                    // Set again, it may be `nil` after: stop looking.
                    if self.tree.sexp_expr(*t) == p {
                        return;
                    }
                    self.forced_in_expr(*t, p, found);
                    self.forced_in_expr(*v, p, found);
                }
                StmtKind::Decl {
                    decl: DeclKind::Let { value, .. },
                    ..
                } => self.forced_in_expr(*value, p, found),
                StmtKind::Decl {
                    decl: DeclKind::Var { value: Some(v), .. },
                    ..
                } => self.forced_in_expr(*v, p, found),
                _ => {}
            }
        }
    }

    fn forced_in_expr(&self, e: ExprId, p: &str, found: &mut Vec<Span>) {
        let x = self.tree.expr(e);
        match &x.kind {
            ExprKind::Unwrap(a) => {
                if self.tree.sexp_expr(*a) == p {
                    found.push(x.span);
                }
                self.forced_in_expr(*a, p, found);
            }
            ExprKind::Binary(_, a, b) => {
                self.forced_in_expr(*a, p, found);
                self.forced_in_expr(*b, p, found);
            }
            ExprKind::Prefix(_, a)
            | ExprKind::Is(a, _, _)
            | ExprKind::IsCase(a, _, _)
            | ExprKind::As(a, _)
            | ExprKind::AsOpt(a, _)
            | ExprKind::Field(a, _)
            | ExprKind::OptField(a, _) => self.forced_in_expr(*a, p, found),
            ExprKind::Call(callee, args) => {
                self.forced_in_expr(*callee, p, found);
                for a in args {
                    self.forced_in_expr(a.value, p, found);
                }
            }
            ExprKind::Index(o, keys) => {
                self.forced_in_expr(*o, p, found);
                for &k in keys {
                    self.forced_in_expr(k, p, found);
                }
            }
            ExprKind::Interp(pieces) => {
                for piece in pieces {
                    if let tree::Piece::Expr(x) = piece {
                        self.forced_in_expr(*x, p, found);
                    }
                }
            }
            ExprKind::Tuple(items) | ExprKind::List(items) => {
                for &i in items {
                    self.forced_in_expr(i, p, found);
                }
            }
            ExprKind::If { cond, then, els } => {
                if let Cond::Expr(c) = cond {
                    self.forced_in_expr(*c, p, found);
                }
                self.forced_in_block(then, p, found);
                match els {
                    Some(Else::Block(b)) => self.forced_in_block(b, p, found),
                    Some(Else::If(x)) => self.forced_in_expr(*x, p, found),
                    None => {}
                }
            }
            _ => {}
        }
    }

    /// A file's `let` or `var` that is a map keyed by `Player`: what a
    /// `player struct` keeps, made as each player joins and gone as they
    /// leave.
    pub(super) fn player_maps(&mut self) {
        for &s in &self.tree.top.clone() {
            let StmtKind::Decl { decl, .. } = &self.tree.stmt(s).kind else {
                continue;
            };
            let (ty, at) = match decl {
                DeclKind::Let {
                    ty: Some(t), pat, ..
                } => (*t, self.tree.pat(*pat).span),
                DeclKind::Var {
                    ty: Some(t), name, ..
                } => (*t, name.span),
                _ => continue,
            };
            let TypeKind::Map(key, _) = &self.tree.ty(ty).kind else {
                continue;
            };
            let TypeKind::Path(path, args) = &self.tree.ty(*key).kind else {
                continue;
            };
            if path.len() != 1 || path[0].text != "Player" || !args.is_empty() {
                continue;
            }
            let name = self.text(at).to_string();
            self.warn(
                Lint::PlayerMap,
                at,
                format!("`{name}` keeps a value for each player, by hand"),
                "make it a `player struct`, which is made as each player joins and gone as they leave; `X.of(player)` reads it",
            );
        }
    }

    /// `let model = Model(...)` with no `Parent`, its parts put in it by
    /// `Parent: model`, then `model.Parent = workspace`: a tree built by
    /// hand, which one tree, `Model(..., Parent: workspace) { ... }`, says.
    pub(super) fn tree_by_hand(&mut self, stmts: &[tree::StmtId]) {
        for (i, &s) in stmts.iter().enumerate() {
            let StmtKind::Decl {
                decl:
                    DeclKind::Let {
                        pat,
                        value,
                        children: None,
                        mutable: false,
                        ..
                    },
                ..
            } = &self.tree.stmt(s).kind
            else {
                continue;
            };
            let tree::PatKind::Name(name) = &self.tree.pat(*pat).kind else {
                continue;
            };
            let Some(class) = self.class_made(*value) else {
                continue;
            };
            if self.parent_given(*value).is_some() {
                continue;
            }
            let mut filled = false;
            for &t in &stmts[i + 1..] {
                if self.puts_in(t, name) {
                    filled = true;
                    continue;
                }
                let StmtKind::Assign(AssignOp::Set, target, _) = &self.tree.stmt(t).kind else {
                    continue;
                };
                let ExprKind::Field(o, f) = &self.tree.expr(*target).kind else {
                    continue;
                };
                if f.text != "Parent" || !self.is_name(*o, name) {
                    continue;
                }
                if filled {
                    let at = self.tree.stmt(t).span;
                    let api = crate::roblox::api();
                    let model = api.class("Model");
                    let primary = if api
                        .class(&class)
                        .zip(model)
                        .is_some_and(|(c, m)| api.is_a(c, m))
                    {
                        format!(", and `{name}.PrimaryPart = ...` goes inside")
                    } else {
                        String::new()
                    };
                    self.warn(
                        Lint::TreeByHand,
                        at,
                        format!("`{name}` is built by hand: made, its children put in it, then put in its parent"),
                        &format!("give `Parent` in `{class}(...)` and make its children in a block after it, so the whole tree goes in at once: a `let` there is seen after the block{primary}"),
                    );
                }
                break;
            }
        }
    }

    /// `let glow = Highlight(...)`, then `on round.ended { glow.Destroy() }`
    /// in the same block: an Instance destroyed by hand when a `Lifetime`
    /// ends, which `let glow = Highlight(...) until round` says.
    pub(super) fn destroyed_by_hand(&mut self, stmts: &[tree::StmtId]) {
        let mut made: HashMap<&str, String> = HashMap::new();
        for &s in stmts {
            match &self.tree.stmt(s).kind {
                StmtKind::Decl {
                    decl:
                        DeclKind::Let {
                            pat,
                            value,
                            until: None,
                            mutable: false,
                            ..
                        },
                    ..
                } => {
                    if let tree::PatKind::Name(name) = &self.tree.pat(*pat).kind
                        && let Some(class) = self.class_made(*value)
                    {
                        made.insert(name.as_str(), class);
                    }
                }
                StmtKind::On {
                    signal,
                    until: None,
                    params: None,
                    block,
                } => {
                    let ExprKind::Field(owner, f) = &self.tree.expr(*signal).kind else {
                        continue;
                    };
                    let at = self.tree.expr(*owner).span;
                    let life = self
                        .p
                        .exprs
                        .iter()
                        .any(|x| x.span == at && x.ty == crate::types::LIFETIME);
                    if f.text != "ended" || !life {
                        continue;
                    }
                    let owner = self.text(at).to_string();
                    for &t in &block.stmts {
                        let StmtKind::Expr(e) = &self.tree.stmt(t).kind else {
                            continue;
                        };
                        let ExprKind::Call(callee, args) = &self.tree.expr(*e).kind else {
                            continue;
                        };
                        let ExprKind::Field(o, m) = &self.tree.expr(*callee).kind else {
                            continue;
                        };
                        let ExprKind::Name(x) = &self.tree.expr(*o).kind else {
                            continue;
                        };
                        let Some(class) = made.get(x.as_str()) else {
                            continue;
                        };
                        if m.text != "Destroy" || !args.is_empty() {
                            continue;
                        }
                        let span = self.tree.stmt(t).span;
                        self.warn(
                            Lint::DestroyedByHand,
                            span,
                            format!("`{x}` is destroyed by hand when `{owner}` ends"),
                            &format!("write `until {owner}` after the Instance made, `let {x} = {class}(...) until {owner}`, and take this line out"),
                        );
                    }
                }
                _ => {}
            }
        }
    }

    /// The Roblox class a call makes, `Model(...)`, when it makes one.
    fn class_made(&self, e: ExprId) -> Option<String> {
        let ExprKind::Call(f, _) = &self.tree.expr(e).kind else {
            return None;
        };
        let ExprKind::Name(class) = &self.tree.expr(*f).kind else {
            return None;
        };
        crate::roblox::api().class(class)?;
        let made = self.p.exprs.iter().any(|x| {
            x.span == self.tree.expr(e).span
                && matches!(&x.kind, TExprKind::NewInstance(c, _) if c == class)
        });
        made.then(|| class.clone())
    }

    /// The `Parent:` a call of a class is given, if any.
    fn parent_given(&self, e: ExprId) -> Option<ExprId> {
        let ExprKind::Call(_, args) = &self.tree.expr(e).kind else {
            return None;
        };
        args.iter()
            .find(|a| a.name.as_ref().is_some_and(|n| n.text == "Parent"))
            .map(|a| a.value)
    }

    fn is_name(&self, e: ExprId, name: &str) -> bool {
        matches!(&self.tree.expr(e).kind, ExprKind::Name(n) if n == name)
    }

    /// Whether a line puts an Instance in `name`: `Part(..., Parent: name)`,
    /// alone, named, with a block or set once (`UICorner(Parent: name).CornerRadius = r`),
    /// or `x.Parent = name`.
    fn puts_in(&self, s: tree::StmtId, name: &str) -> bool {
        let made = match &self.tree.stmt(s).kind {
            StmtKind::Expr(e) => *e,
            StmtKind::Passed { callee, .. } => *callee,
            StmtKind::Decl {
                decl: DeclKind::Let { value, .. },
                ..
            } => *value,
            StmtKind::Assign(AssignOp::Set, target, value) => {
                let ExprKind::Field(made, f) = &self.tree.expr(*target).kind else {
                    return false;
                };
                if f.text == "Parent" {
                    return self.is_name(*value, name);
                }
                *made
            }
            _ => return false,
        };
        self.parent_given(made)
            .is_some_and(|v| self.is_name(v, name))
    }

    // ---- On the typed program: what the code means. ----

    /// The older forms in a line of the typed program: its own, then each
    /// expression in it.
    pub(super) fn older_in_stmt(&mut self, s: &TStmt) {
        match s {
            TStmt::On {
                signal,
                params,
                body,
                ..
            } => {
                self.input_by_hand(*signal);
                self.until_body(*signal, params, body);
            }
            TStmt::Spawn { until, body, span } => self.repeat_by_hand(*span, *until, body),
            TStmt::Range {
                var: Some(i),
                from,
                to,
                body,
                ..
            } => self.index_loop(*i, *from, *to, body),
            TStmt::Assign {
                place: Place::Field(_, name),
                span,
                ..
            } if name == "SoundId" || name == "AnimationId" => self.asset_id(*span, name),
            TStmt::Assign {
                place: Place::Field(_, name),
                value,
                span,
            } if IMAGES.contains(&name.as_str()) => self.image_id(*span, *value),
            _ => {}
        }
    }

    pub(super) fn older_in_expr(&mut self, e: TExprId) {
        let p = self.p;
        let x = p.expr(e);
        match &x.kind {
            // `[.Stone, .Copper, .Iron]`, every case of `Ore` in order,
            // which `Ore.cases` says; `Ore.cases` itself is no list written.
            TExprKind::NewList(items)
                if items.len() >= 2
                    && self.text(x.span).starts_with('[')
                    && crate::luau::every_case(p, e).is_some() =>
            {
                let TExprKind::NewCase(en, _, _) = p.expr(items[0]).kind else {
                    return;
                };
                let def = &p.enums[en as usize];
                if !def.params.is_empty() {
                    return;
                }
                let whole = format!("{}.cases", def.name);
                let message = format!(
                    "every case of `{}`, written out: `{whole}` is this list, and holds a case added later too",
                    def.name
                );
                if self.names_enum(en, x.span) {
                    self.warn_sure(
                        Lint::EveryCase,
                        x.span,
                        message,
                        &format!("write `{whole}`"),
                        Fix::Replace {
                            title: format!("Write `{whole}`"),
                            span: x.span,
                            text: whole.clone(),
                        },
                    );
                } else {
                    self.warn(
                        Lint::EveryCase,
                        x.span,
                        message,
                        &format!("write `{whole}`, with a `use` of `{}`", def.name),
                    );
                }
            }
            TExprKind::Static(path, args) => {
                if path == "math.floor"
                    && let [arg] = args.as_slice()
                    && let TExprKind::Binary(BinOp::Div, a, b) = &p.expr(*arg).kind
                    && self.is_int(*a)
                    && self.is_int(*b)
                {
                    self.warn(
                        Lint::WholeDivision,
                        x.span,
                        "`math.floor` of two ints divided: `//` divides them as ints".into(),
                        "write `a // b`, which gives an int",
                    );
                }
                let instead = match path.as_str() {
                    "task.spawn" | "task.defer" => "`spawn { ... }`",
                    "task.delay" => "`after(seconds) { ... }`",
                    _ => "",
                };
                if let Some((whose, method)) = self.table_method(path, x.span, args) {
                    self.warn(
                        Lint::TableCall,
                        x.span,
                        format!("{whose} own method does `{path}` in Rivet"),
                        &format!("write `{method}`"),
                    );
                }
                if !instead.is_empty() {
                    self.warn(
                        Lint::TaskCall,
                        x.span,
                        format!(
                            "`{path}` runs a function value, which can't wait, and a stop in it names no Rivet line"
                        ),
                        &format!("write {instead}: its block can wait, ends with `until`, and its stops name their lines"),
                    );
                }
            }
            TExprKind::Method(o, name, args)
                if name == "GetPlayers"
                    && args.is_empty()
                    && matches!(&p.expr(*o).kind, TExprKind::Service(s) if s == "Players") =>
            {
                self.warn_fix(
                    Lint::LoadingPlayers,
                    x.span,
                    "`Players.GetPlayers()` counts players still loading, or watching a pre-roll ad, who can't play yet".into(),
                    "write `Players.playing()`, who can play now; `on Players.entered` runs as each one can",
                    Fix::Replace {
                        title: "Write `Players.playing()`".to_string(),
                        span: x.span,
                        text: "Players.playing()".to_string(),
                    },
                );
            }
            TExprKind::Method(o, name, args)
                if name == "GetPlayerFromCharacter"
                    && matches!(&p.expr(*o).kind, TExprKind::Service(s) if s == "Players")
                    && args.first().is_some_and(|&a| self.reads_parent(a)) =>
            {
                self.warn(
                    Lint::PlayerFromParent,
                    x.span,
                    "a player found from a part's parent: an accessory's handle, or a part deeper in a character, has another parent, so this finds nobody".into(),
                    "a player coming into a part is `on part.entered |player, stay|`; the player whose character holds a part, however deep, is `player_of(part)` from `rivet.hits`",
                );
            }
            TExprKind::Method(o, name, args)
                if name == "GetServerTimeNow"
                    && args.is_empty()
                    && matches!(p.types.get(p.expr(*o).ty), Ty::Class(c)
                        if crate::roblox::api().classes[*c as usize].name == "Workspace") =>
            {
                self.warn(
                    Lint::ServerTime,
                    x.span,
                    "`GetServerTimeNow()` is the clock every side shares, as a bare number".into(),
                    "write `Moment.now()`, the same clock as a moment: seconds added to one give a moment, two compare, and a screen that reads it follows the clock",
                );
            }
            TExprKind::Method(o, name, _)
                if (name == "GetTagged" || name == "GetInstanceAddedSignal")
                    && matches!(&p.expr(*o).kind, TExprKind::Service(s) if s == "CollectionService") =>
            {
                self.warn(
                    Lint::TagByHand,
                    x.span,
                    format!("`{name}` finds tagged things by a tag nothing checks"),
                    "name the tag in a `tag struct X: Class { }`: `on X.added` runs for each, those there already too, and `for x in X` goes over them",
                );
            }
            TExprKind::Field(o, name)
                if (name == "Hit" || name == "Target")
                    && matches!(p.types.get(p.expr(*o).ty), Ty::Class(c)
                        if crate::roblox::api().classes[*c as usize].name.ends_with("Mouse")) =>
            {
                self.warn(
                    Lint::MouseAim,
                    x.span,
                    format!(
                        "a mouse's `{name}` is where a mouse last was: on a gamepad there is none, and on touch it is the last tap"
                    ),
                    "make the control an `Aim` in an `input struct`, `@keys(.MouseLeftButton, .ButtonR2) throw: Aim`; its press gives `aim.at` and `aim.part` on every device",
                );
            }
            TExprKind::Method(_, name, _) if name == "WaitForChild" => {
                self.warn(
                    Lint::WaitForChild,
                    x.span,
                    "`WaitForChild` waits for a child by a name nothing checks".into(),
                    "name what it holds in a `type`, then `await x as? T`; a child marked `?` is waited for with `await x.Child`",
                );
            }
            // Only an Instance the code makes, not one the checker writes for
            // a form, such as `@leaderboard`'s folder.
            TExprKind::NewInstance(class, props)
                if self.text(x.span).starts_with(class.as_str()) =>
            {
                for (name, value) in props {
                    if name == "SoundId" || name == "AnimationId" {
                        self.asset_id(x.span, name);
                    }
                    if IMAGES.contains(&name.as_str()) {
                        self.image_id(p.expr(*value).span, *value);
                    }
                    if name == "Name"
                        && class == "Folder"
                        && matches!(&p.expr(*value).kind, TExprKind::String(s) if s == "leaderstats")
                    {
                        self.warn(
                            Lint::Leaderstats,
                            x.span,
                            "a leaderboard made by hand".into(),
                            "write `@leaderboard` before each saved or player struct field it shows; its column follows the field",
                        );
                    }
                }
            }
            TExprKind::Binary(BinOp::Add, a, b) => self.lerp_by_hand(e, *a, *b),
            TExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b) => {
                let (other, written) = match (&p.expr(*a).kind, &p.expr(*b).kind) {
                    (_, TExprKind::Bool(v)) => (*a, *v),
                    (TExprKind::Bool(v), _) => (*b, *v),
                    _ => return,
                };
                if !matches!(p.types.get(p.expr(other).ty), Ty::Bool) {
                    return;
                }
                let what = self.text(p.expr(other).span).to_string();
                let plain = (*op == BinOp::Eq) == written;
                let fix = if plain {
                    format!("`{what}`")
                } else {
                    format!("`not {what}`")
                };
                self.warn(
                    Lint::BoolCompare,
                    x.span,
                    format!("a bool compared with `{written}`: {fix} says it"),
                    &format!("write {fix}"),
                );
            }
            _ => {}
        }
    }

    /// `a + (b - a) * t` of numbers, with `a` read the same twice, or the
    /// same with its `+` or `*` turned around: a lerp written out, which
    /// `math.lerp(a, b, t)` says, exact at both ends (`a + (b - a) * 1` can
    /// miss `b` by its last digit) at the same cost. Only where the rewrite
    /// changes nothing else: `b` runs nothing that could change `a` between
    /// its two reads, and in a turned form `b` and `t` run nothing, since
    /// `math.lerp` works them out in another order.
    fn lerp_by_hand(&mut self, e: TExprId, left: TExprId, right: TExprId) {
        let p = self.p;
        let numeric = |x: TExprId| matches!(p.types.get(p.expr(x).ty), Ty::Int | Ty::Number);
        if !matches!(p.types.get(p.expr(e).ty), Ty::Number) {
            return;
        }
        // `a + m` or `m + a`, where `m` is `(b - a) * t` or `t * (b - a)`.
        let found = [(left, right, true), (right, left, false)]
            .into_iter()
            .find_map(|(a, m, a_first)| {
                let TExprKind::Binary(BinOp::Mul, x, y) = &p.expr(m).kind else {
                    return None;
                };
                [(*x, *y, true), (*y, *x, false)]
                    .into_iter()
                    .find_map(|(d, t, d_first)| match &p.expr(d).kind {
                        TExprKind::Binary(BinOp::Sub, b, a2) if same_read(p, a, *a2) => {
                            Some((a, *b, t, a_first && d_first))
                        }
                        _ => None,
                    })
            });
        let Some((a, b, t, in_order)) = found else {
            return;
        };
        if ![a, b, t].into_iter().all(numeric) || !quiet(p, b) || !(in_order || quiet(p, t)) {
            return;
        }
        let place = self.text(p.expr(a).span);
        let lerp = format!(
            "math.lerp({place}, {}, {})",
            self.text(p.expr(b).span),
            self.text(p.expr(t).span)
        );
        // `a += (b - a) * t` is a whole line, which sets `a`.
        let whole = p.expr(e).span;
        let sets = p.expr(a).span.end <= whole.end
            && self
                .text(Span {
                    start: p.expr(a).span.end,
                    end: whole.end,
                })
                .trim_start()
                .starts_with("+=");
        let new = if sets {
            format!("{place} = {lerp}")
        } else {
            lerp
        };
        let span = self.grouped(whole);
        self.warn_sure(
            Lint::LerpByHand,
            span,
            "a lerp written out can miss its end by the last digit".into(),
            &format!("write `{new}`: exact at both ends, at the same cost"),
            Fix::Replace {
                title: format!("Write `{new}`"),
                span,
                text: new.clone(),
            },
        );
    }

    /// A span with the parentheses that group it, `(a + b)` in `(a + b) * 2`,
    /// which a call put in its place no longer needs. Never a call's own.
    fn grouped(&self, span: Span) -> Span {
        let text = self.file.text.as_bytes();
        let (mut s, mut e) = (span.start as usize, span.end as usize);
        loop {
            let before = text[..s].iter().rposition(|c| !c.is_ascii_whitespace());
            let after = text[e..].iter().position(|c| !c.is_ascii_whitespace());
            let (Some(open), Some(close)) = (before, after.map(|i| e + i)) else {
                break;
            };
            if text[open] != b'(' || text[close] != b')' {
                break;
            }
            // A `(` after a name, `)`, `]`, `!` or `?` is a call's.
            let grouping = open == 0
                || matches!(
                    text[open - 1],
                    b' ' | b'\t'
                        | b'\n'
                        | b'('
                        | b'['
                        | b'{'
                        | b','
                        | b'='
                        | b'+'
                        | b'-'
                        | b'*'
                        | b'/'
                        | b'%'
                        | b'^'
                        | b'<'
                        | b'|'
                        | b':'
                );
            if !grouping {
                break;
            }
            (s, e) = (open, close + 1);
        }
        Span {
            start: s as u32,
            end: e as u32,
        }
    }

    /// `spawn { loop { await task.wait(n) ... } }`: a repeat that waits its
    /// seconds after each turn, so it loses up to a frame each turn, and ends
    /// for good at a turn's stop, which `every(n) { ... }` says. Only one
    /// whose seconds can't change and whose turns never leave the loop, which
    /// `every` reads once and has no way to say.
    fn repeat_by_hand(&mut self, span: Span, until: Option<TExprId>, body: &Block) {
        let p = self.p;
        let [
            TStmt::While {
                cond, body: turn, ..
            },
        ] = body.stmts.as_slice()
        else {
            return;
        };
        if body.tail.is_some() || !matches!(p.expr(*cond).kind, TExprKind::Bool(true)) {
            return;
        }
        let Some(TStmt::Expr { expr, .. }) = turn.stmts.first() else {
            return;
        };
        let call = match p.expr(*expr).kind {
            TExprKind::Await(call) => call,
            _ => *expr,
        };
        let TExprKind::Static(path, args) = &p.expr(call).kind else {
            return;
        };
        let [seconds] = args.as_slice() else {
            return;
        };
        let steady = match p.expr(*seconds).kind {
            TExprKind::Number(_) => true,
            TExprKind::Local(l) => !p.locals[l as usize].mutable,
            _ => false,
        };
        if path != "task.wait" || !steady || leaves_loop(p, &turn.stmts[1..], turn.tail) {
            return;
        }
        let n = self.text(p.expr(*seconds).span).to_string();
        // Where it runs once, at the top level, `every` needs no `until`;
        // inside a function it says what it lasts until, as a `spawn` there
        // may not.
        let once = p.body.stmts.iter().any(|s| match s {
            TStmt::Client { body, .. } => body.stmts.iter().any(|c| c.span() == span),
            _ => s.span() == span,
        });
        let until = match until {
            Some(u) => format!(" until {}", self.text(p.expr(u).span)),
            None if once => String::new(),
            None => " until arena".to_string(),
        };
        self.warn(
            Lint::RepeatByHand,
            span,
            "this repeat waits after each turn, so it falls behind by up to a frame a turn, and its first stop ends it".into(),
            &format!("write `every({n}){until} {{ ... }}`: it keeps its schedule, and a stop ends that turn alone"),
        );
    }

    /// `for i in 1..list.len()` that reads the list only at `list[i]`:
    /// `for item in list` walks the items, and `for (i, item) in
    /// list.enumerate()` the items with their places. Only where the two
    /// do the same: the list is a name, or a field of one, that the loop
    /// never sets, resizes or writes an item of, and no `list[i]` is read
    /// later than its turn, in a function value or an `on`, `after`,
    /// `spawn` or `defer`.
    fn index_loop(&mut self, i: LocalId, from: TExprId, to: TExprId, body: &Block) {
        let p = self.p;
        if !matches!(p.expr(from).kind, TExprKind::Number(n) if n == 1.0) {
            return;
        }
        let TExprKind::ListLen(list) = p.expr(to).kind else {
            return;
        };
        if !self.steady(list, body) {
            return;
        }
        let at_i = |e: TExprId| {
            matches!(p.expr(e).kind, TExprKind::ListIndex(l, k)
                if matches!(p.expr(k).kind, TExprKind::Local(x) if x == i) && same_list(p, l, list))
        };
        let (mut reads, mut places) = (0, 0);
        p.each_expr_in_block(body, &mut |e| {
            reads += usize::from(p.expr(e).kind == TExprKind::Local(i));
            places += usize::from(at_i(e));
        });
        if places == 0 {
            return;
        }
        // A function value made here, or a block run later, that reads
        // `list[i]`: it reads the list when it runs.
        let mut in_place: HashSet<TExprId> = HashSet::new();
        p.each_expr_in_block(body, &mut |e| {
            if let TExprKind::Retain(_, f) | TExprKind::Sort(_, f) | TExprKind::ListFn(_, _, f) =
                &p.expr(e).kind
            {
                in_place.insert(*f);
            }
        });
        let reads_place = |b: &Block| {
            let mut found = false;
            p.each_expr_in_block(b, &mut |e| found |= at_i(e));
            found
        };
        let mut later = false;
        p.each_expr_in_block(body, &mut |e| {
            if let TExprKind::Closure { body: b, .. } = &p.expr(e).kind
                && !in_place.contains(&e)
            {
                later |= reads_place(b);
            }
        });
        for b in crate::effects::blocks_within(p, body) {
            for s in &b.stmts {
                match s {
                    TStmt::On { body: b, .. }
                    | TStmt::After { body: b, .. }
                    | TStmt::Spawn { body: b, .. }
                    | TStmt::Defer { body: b, .. } => later |= reads_place(b),
                    TStmt::Assign {
                        place: Place::ListIndex(l, _),
                        ..
                    } if same_list(p, *l, list) => return,
                    _ => {}
                }
            }
        }
        if later {
            return;
        }
        let name = p.locals[i as usize].name.clone();
        let l = self.text(p.expr(list).span).to_string();
        let span = Span {
            start: p.expr(from).span.start,
            end: p.expr(to).span.end,
        };
        if reads == places {
            self.warn(
                Lint::IndexLoop,
                span,
                format!(
                    "`{name}` is used only to read `{l}[{name}]`: `for item in {l}` walks the items"
                ),
                &format!("write `for item in {l}`, with `item` for each `{l}[{name}]`"),
            );
        } else {
            self.warn(
                Lint::IndexLoop,
                span,
                format!("`{name}` reads `{l}[{name}]` and is used on its own: `{l}.enumerate()` gives both"),
                &format!("write `for ({name}, item) in {l}.enumerate()`, with `item` for each `{l}[{name}]`"),
            );
        }
    }

    /// Whether a list is a name, or a field of one, that nothing in the
    /// loop sets, resizes or writes an item of. A loop that calls into
    /// Roblox or a function value may run any code, so then the list is
    /// steady when no code anywhere changes it.
    fn steady(&mut self, list: TExprId, body: &Block) -> bool {
        let p = self.p;
        let (a, anywhere) = self.analysis.get_or_insert_with(|| {
            (
                crate::effects::Analysis::new(p),
                crate::effects::anywhere(p),
            )
        });
        let mut eff = a.block(p, body);
        if eff.all {
            eff = anywhere.clone();
        }
        let lty = p.expr(list).ty;
        if eff.resized.contains(&lty) || eff.items.contains(&lty) {
            return false;
        }
        let mut e = list;
        loop {
            match &p.expr(e).kind {
                TExprKind::Local(l) => return !eff.locals.contains(l),
                TExprKind::Field(o, f) => {
                    let Ty::Struct(s, _) = p.types.get(p.expr(*o).ty) else {
                        return false;
                    };
                    if eff.fields.contains(&(*s, f.clone())) {
                        return false;
                    }
                    e = *o;
                }
                _ => return false,
            }
        }
    }

    /// The method that says a call of Luau's `table` library on a list or
    /// a map, as it is written: `table.insert(xs, 3)` is `xs.push(3)`.
    fn table_method(
        &self,
        path: &str,
        span: Span,
        args: &[TExprId],
    ) -> Option<(&'static str, String)> {
        // Only a call the code writes, not one the checker makes for a form,
        // such as `copy()`'s.
        if !self.text(span).starts_with(path) {
            return None;
        }
        let (&first, rest) = args.split_first()?;
        let ty = self.p.types.get(self.p.expr(first).ty);
        let list = matches!(ty, Ty::List(_));
        if !list && !matches!(ty, Ty::Map(..)) {
            return None;
        }
        let of = self.text(self.p.expr(first).span);
        let of = if of
            .chars()
            .all(|c| c.is_alphanumeric() || c == '_' || c == '.')
        {
            of.to_string()
        } else {
            if list { "list" } else { "map" }.to_string()
        };
        let text: Vec<&str> = rest
            .iter()
            .map(|&a| self.text(self.p.expr(a).span))
            .collect();
        let method = match (path, text.as_slice()) {
            ("table.insert", [value]) if list => format!("{of}.push({value})"),
            ("table.remove", []) if list => format!("{of}.pop()"),
            ("table.remove", [at]) if list => format!("{of}.remove({at})"),
            ("table.concat", [sep]) if list => format!("{of}.join({sep})"),
            ("table.sort", []) if list => format!("{of}.sort(|a, b| a < b)"),
            ("table.sort", [by]) if list => format!("{of}.sort({by})"),
            ("table.clone", []) => format!("{of}.copy()"),
            ("table.clear", []) => format!("{of}.clear()"),
            _ => return None,
        };
        Some((if list { "a list's" } else { "a map's" }, method))
    }

    fn is_int(&self, e: TExprId) -> bool {
        matches!(self.p.types.get(self.p.expr(e).ty), Ty::Int)
    }

    fn asset_id(&mut self, span: Span, name: &str) {
        let (kind, a) = if name == "SoundId" {
            ("Sound", "a")
        } else {
            ("Animation", "an")
        };
        self.warn(
            Lint::AssetId,
            span,
            format!("{a} {kind}'s id written where it plays"),
            &format!(
                "name it once in an `asset struct`, `@id(...) name: {kind}`, and play it by name"
            ),
        );
    }

    /// An image's id written as a string where it shows: an `Image` field of
    /// an `asset struct` names it once. Only a written id warns, not a
    /// string the code makes, such as a player's thumbnail.
    fn image_id(&mut self, span: Span, value: TExprId) {
        let TExprKind::String(s) = &self.p.expr(value).kind else {
            return;
        };
        let id = s
            .strip_prefix("rbxassetid://")
            .is_some_and(|n| !n.is_empty())
            || s.starts_with("rbxasset://")
            || s.contains("roblox.com/asset");
        if id {
            self.warn(
                Lint::AssetId,
                span,
                "an image's id written where it shows".into(),
                "name it once in an `asset struct`, `@id(...) name: Image`, and show it by name",
            );
        }
    }

    /// Whether a value is a part's `Parent`, through `as?`, `??` and the
    /// `let`s it was named by: where a hand-written touch looks for the
    /// character.
    fn reads_parent(&self, e: TExprId) -> bool {
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::Field(_, name) => name == "Parent",
            TExprKind::AsClass(x, _)
            | TExprKind::AsKids(x, _)
            | TExprKind::AsKidsSure(x, _, _, _)
            | TExprKind::Coalesce(x, _)
            | TExprKind::OrElse(x, _) => self.reads_parent(*x),
            TExprKind::Local(l) => self.lets.get(l).is_some_and(|&v| self.reads_parent(v)),
            _ => false,
        }
    }

    /// `until body` inside `on player.CharacterAdded |body|`, or a
    /// `Lifetime(within: body)`, where `body` is the character or a part of
    /// it named from it: what it ends runs on in a dead character, until the
    /// body is destroyed at the next spawn. A life from `on Players.spawned`
    /// ends at the death.
    fn until_body(&mut self, signal: TExprId, params: &[LocalId], body: &Block) {
        let p = self.p;
        let TExprKind::Field(o, name) = &p.expr(signal).kind else {
            return;
        };
        let player = crate::roblox::api().class("Player").unwrap() as u32;
        if name != "CharacterAdded" || p.types.class_of(p.expr(*o).ty) != Some(player) {
            return;
        }
        let Some(&first) = params.first() else {
            return;
        };
        let mut bodies = vec![first];
        let mut found = Vec::new();
        ends_with_body(p, body, &mut bodies, &mut found);
        for e in found {
            let x = p.expr(e);
            let named = match &x.kind {
                TExprKind::Local(l) => p.locals[*l as usize].name.clone(),
                _ => "body".to_string(),
            };
            self.warn(
                Lint::UntilBody,
                x.span,
                format!(
                    "`{named}` is destroyed seconds after the character dies, at its next spawn, so what ends with it runs on in a dead body"
                ),
                "end it with the character's life: `on Players.spawned |player, character, life|`, then `until life`; a life ends at death, a respawn or leaving",
            );
        }
    }

    /// `on UserInputService.InputBegan` and a Mouse's buttons: controls read
    /// by hand, for a keyboard and mouse only.
    fn input_by_hand(&mut self, signal: TExprId) {
        let p = self.p;
        let TExprKind::Field(o, name) = &p.expr(signal).kind else {
            return;
        };
        let by_hand = match &p.expr(*o).kind {
            TExprKind::Service(s) => {
                s == "UserInputService" && (name == "InputBegan" || name == "InputEnded")
            }
            _ => {
                MOUSE_BUTTONS.contains(&name.as_str())
                    && matches!(p.types.get(p.expr(*o).ty), Ty::Class(c)
                        if crate::roblox::api().classes[*c as usize].name.ends_with("Mouse"))
            }
        };
        if !by_hand {
            return;
        }
        self.warn(
            Lint::InputByHand,
            p.expr(signal).span,
            format!("controls read from `{name}` by hand, for a keyboard and mouse alone"),
            "name each control in an `input struct`, or a `client input struct` for screens, with its key, gamepad button and touch button",
        );
    }
}

/// The `until`s of a block, and its `Lifetime(within: x)`s, whose `x` is one
/// of `bodies`, into `found`; a `let` of a value read from one of them that
/// is an Instance joins `bodies`. A function declared inside is its own.
fn ends_with_body(p: &Program, b: &Block, bodies: &mut Vec<LocalId>, found: &mut Vec<TExprId>) {
    let is_body = |bodies: &[LocalId], e: TExprId| matches!(p.expr(e).kind, TExprKind::Local(l) if bodies.contains(&l));
    for s in &b.stmts {
        match s {
            TStmt::Let { local, value, .. } => {
                let ty = p.types.strip_optional(p.locals[*local as usize].ty);
                let instance = matches!(p.types.get(ty), Ty::Class(_) | Ty::Kids(_));
                let mut reads = false;
                p.each_expr(*value, &mut |e| reads |= is_body(bodies, e));
                if instance && reads {
                    bodies.push(*local);
                }
            }
            TStmt::On { until, .. } | TStmt::After { until, .. } | TStmt::Spawn { until, .. } => {
                if let Some(u) = until
                    && is_body(bodies, *u)
                {
                    found.push(*u);
                }
            }
            _ => {}
        }
        if matches!(s, TStmt::Fn { .. }) {
            continue;
        }
        match s {
            TStmt::While { body, .. }
            | TStmt::Range { body, .. }
            | TStmt::Each { body, .. }
            | TStmt::On { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. } => ends_with_body(p, body, bodies, found),
            _ => {}
        }
        p.each_expr_in_stmt(s, &mut |e| {
            if let TExprKind::Static(path, args) = &p.expr(e).kind
                && path == "rivet_life"
                && let [w] = args.as_slice()
                && is_body(bodies, *w)
                && !found.contains(w)
            {
                found.push(*w);
            }
        });
    }
}

/// Whether a turn of a loop leaves it or goes on to its next turn early: a
/// `break`, `continue` or `return` outside any loop inside it. A `break outer`
/// from one inside is a `break` after that loop, so it counts too.
fn leaves_loop(p: &Program, stmts: &[TStmt], tail: Option<TExprId>) -> bool {
    let mut found = false;
    let check = |e: TExprId, found: &mut bool| {
        let mut seen = Vec::new();
        p.each_expr(e, &mut |x| seen.push(x));
        *found |= seen.iter().any(|&x| {
            matches!(
                p.expr(x).kind,
                TExprKind::Break(_) | TExprKind::Continue | TExprKind::Return(_)
            )
        });
    };
    for s in stmts {
        match s {
            // Inside another loop, `break` and `continue` are that loop's.
            TStmt::While { cond, body, .. } => {
                check(*cond, &mut found);
                found |= returns(p, body);
            }
            TStmt::Range { from, to, body, .. } => {
                check(*from, &mut found);
                check(*to, &mut found);
                found |= returns(p, body);
            }
            TStmt::Each { list, body, .. } => {
                check(*list, &mut found);
                found |= returns(p, body);
            }
            _ => {
                let mut exprs = Vec::new();
                p.each_expr_in_stmt(s, &mut |e| exprs.push(e));
                found |= exprs.iter().any(|&x| {
                    matches!(
                        p.expr(x).kind,
                        TExprKind::Break(_) | TExprKind::Continue | TExprKind::Return(_)
                    )
                });
            }
        }
    }
    if let Some(t) = tail {
        check(t, &mut found);
    }
    found
}

/// Whether a block holds a `return`, at any depth.
fn returns(p: &Program, b: &Block) -> bool {
    let mut found = false;
    p.each_expr_in_block(b, &mut |e| {
        found |= matches!(p.expr(e).kind, TExprKind::Return(_));
    });
    found
}

/// Whether two values are one read twice, the same each time and running
/// nothing: the same name, through the same fields. Not a number written
/// out: `1 + (level - 1) * 0.12` grows from 1, and is no lerp.
fn same_read(p: &Program, a: TExprId, b: TExprId) -> bool {
    match (&p.expr(a).kind, &p.expr(b).kind) {
        (TExprKind::Local(x), TExprKind::Local(y)) => x == y,
        (TExprKind::Field(o, f), TExprKind::Field(q, g)) => f == g && same_read(p, *o, *q),
        _ => false,
    }
}

/// Whether working a value out runs nothing that could change another or
/// stop: names, fields, numbers, and `+ - * / ^` and Luau's `math` on them,
/// but `math.random`.
fn quiet(p: &Program, e: TExprId) -> bool {
    match &p.expr(e).kind {
        TExprKind::Number(_) | TExprKind::Local(_) | TExprKind::Global(_) => true,
        TExprKind::Field(o, _) | TExprKind::Neg(o) => quiet(p, *o),
        TExprKind::Binary(BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div | BinOp::Pow, a, b) => {
            quiet(p, *a) && quiet(p, *b)
        }
        TExprKind::Static(path, args) => {
            path.starts_with("math.") && path != "math.random" && args.iter().all(|&a| quiet(p, a))
        }
        _ => false,
    }
}

/// Whether two reads name the same list: the same name, through the same
/// fields.
fn same_list(p: &Program, a: TExprId, b: TExprId) -> bool {
    match (&p.expr(a).kind, &p.expr(b).kind) {
        (TExprKind::Local(x), TExprKind::Local(y)) => x == y,
        (TExprKind::Field(o, f), TExprKind::Field(q, g)) => f == g && same_list(p, *o, *q),
        _ => false,
    }
}

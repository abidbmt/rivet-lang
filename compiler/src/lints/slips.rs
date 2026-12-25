//! More slips that said nothing, each made by somebody in a game that passed
//! its tests: a loop at a file's top that never ends, a list a loop takes
//! from as it walks it, a value set twice, a trade of two saves in two
//! writes. `silent.rs` holds the one that needs the order things run in.

use crate::fast::HashSet;
use std::collections::BTreeSet;

use super::Linter;
use crate::lints::Lint;
use crate::names::Sym;
use crate::source::Span;
use crate::syntax::tree::{
    BinOp as TBinOp, Block as TBlock, Cond, DeclKind, Else, ExprId, ExprKind, PrefixOp, StmtId,
    StmtKind,
};
use crate::typed::*;
use crate::types::Ty;

/// The numbers a test takes: `n >= 5` is from 5, 5 in, up.
#[derive(Clone, Copy)]
struct Reach {
    from: f64,
    from_in: bool,
    to: f64,
    to_in: bool,
}

impl Reach {
    fn holds(&self, r: &Reach) -> bool {
        (self.from < r.from || self.from == r.from && (self.from_in || !r.from_in))
            && (self.to > r.to || self.to == r.to && (self.to_in || !r.to_in))
    }
}

impl<'a> Linter<'a> {
    /// Those read from the syntax tree.
    pub(super) fn slips_written(&mut self) {
        self.top_loops();
        self.shared_keys();
        let p = self.p;
        let made: HashSet<(u32, u32)> = (p.exprs.iter())
            .filter(|x| matches!(x.kind, TExprKind::NewInstance(..)))
            .map(|x| (x.span.start, x.span.end))
            .collect();
        let blocks = self.tree.stmts.iter().filter_map(|s| match &s.kind {
            StmtKind::Passed { callee, block, .. } => Some((*callee, block)),
            StmtKind::Decl {
                decl:
                    DeclKind::Let {
                        value,
                        children: Some(block),
                        ..
                    },
                ..
            } => Some((*value, block)),
            _ => None,
        });
        for (parent, block) in blocks.collect::<Vec<_>>() {
            let at = self.tree.expr(parent).span;
            if made.contains(&(at.start, at.end)) || self.gives_instance(parent).is_some() {
                self.parent_lost(block);
            }
        }
        for i in 0..self.tree.exprs.len() {
            if self.else_ifs.contains(&(i as ExprId)) {
                continue;
            }
            let mut tests = Vec::new();
            let mut at = i as ExprId;
            while let ExprKind::If { cond, els, .. } = &self.tree.expr(at).kind {
                if let Cond::Expr(c) = cond {
                    tests.push(*c);
                }
                match els {
                    Some(Else::If(next)) => at = *next,
                    _ => break,
                }
            }
            if tests.len() > 1 {
                self.covered(&tests);
            }
        }
    }

    /// `loop { ... }` that waits, straight in a file: the lines after it
    /// never run, and the game's tests never begin.
    fn top_loops(&mut self) {
        for &s in &self.tree.top.clone() {
            let stmt = self.tree.stmt(s);
            let body = match &stmt.kind {
                StmtKind::Loop(b) => b,
                StmtKind::While(Cond::Expr(c), b)
                    if matches!(self.tree.expr(*c).kind, ExprKind::Bool(true)) =>
                {
                    b
                }
                _ => continue,
            };
            let mut left = false;
            let mut waits = None;
            self.own_exprs(body, &mut |l, e| match &l.tree.expr(e).kind {
                ExprKind::Break(_) | ExprKind::Return(_) => left = true,
                ExprKind::Prefix(PrefixOp::Await, call) => {
                    waits.get_or_insert(*call);
                }
                _ => {}
            });
            let Some(wait) = waits else { continue };
            if left {
                continue;
            }
            let first = body.stmts.first().map(|&s| &self.tree.stmt(s).kind);
            let mut help =
                "run it beside the rest of the file: `spawn { loop { ... } }`".to_string();
            if let Some(StmtKind::Expr(e)) = first
                && matches!(&self.tree.expr(*e).kind, ExprKind::Prefix(PrefixOp::Await, c) if *c == wait)
                && let ExprKind::Call(f, args) = &self.tree.expr(wait).kind
                && self.text(self.tree.expr(*f).span) == "task.wait"
                && let [n] = args.as_slice()
            {
                help = format!(
                    "`every({}) {{ ... }}` runs the lines after its wait again and again, beside the rest of the file",
                    self.text(self.tree.expr(n.value).span)
                );
            }
            let at = Span {
                start: stmt.span.start,
                end: body.span.start,
            };
            self.warn(
                Lint::TopLoop,
                at,
                "this loop never ends, so the file never does: no line after it runs, and the game's tests never begin".into(),
                &help,
            );
        }
    }

    /// Calls `f` on each expression of a block that its own run reaches:
    /// not those of a handler, a timer, a `spawn` or a function in it.
    fn own_exprs(&self, b: &TBlock, f: &mut dyn FnMut(&Self, ExprId)) {
        for &s in &b.stmts {
            self.own_stmt(s, f);
        }
    }

    fn own_stmt(&self, s: StmtId, f: &mut dyn FnMut(&Self, ExprId)) {
        match &self.tree.stmt(s).kind {
            StmtKind::Expr(e) => self.own_expr(*e, f),
            StmtKind::Block(b) | StmtKind::Loop(b) => self.own_exprs(b, f),
            StmtKind::Assign(_, a, b) => {
                self.own_expr(*a, f);
                self.own_expr(*b, f);
            }
            StmtKind::While(c, b) => {
                match c {
                    Cond::Expr(e) | Cond::Let(_, e) => self.own_expr(*e, f),
                }
                self.own_exprs(b, f);
            }
            StmtKind::For(_, e, b) => {
                self.own_expr(*e, f);
                self.own_exprs(b, f);
            }
            StmtKind::Label(_, s) => self.own_stmt(*s, f),
            StmtKind::Decl {
                decl: DeclKind::Let { value, .. },
                ..
            } => self.own_expr(*value, f),
            StmtKind::Decl {
                decl: DeclKind::Var { value: Some(v), .. },
                ..
            } => self.own_expr(*v, f),
            _ => {}
        }
    }

    fn own_expr(&self, e: ExprId, f: &mut dyn FnMut(&Self, ExprId)) {
        f(self, e);
        match &self.tree.expr(e).kind {
            ExprKind::If { cond, then, els } => {
                match cond {
                    Cond::Expr(c) | Cond::Let(_, c) => self.own_expr(*c, f),
                }
                self.own_exprs(then, f);
                match els {
                    Some(Else::Block(b)) => self.own_exprs(b, f),
                    Some(Else::If(e)) => self.own_expr(*e, f),
                    None => {}
                }
            }
            ExprKind::Match { scrutinee, arms } => {
                self.own_expr(*scrutinee, f);
                for a in arms {
                    self.own_stmt(a.body, f);
                }
            }
            ExprKind::Call(c, args) => {
                self.own_expr(*c, f);
                for a in args {
                    self.own_expr(a.value, f);
                }
            }
            ExprKind::Binary(_, a, b) => {
                self.own_expr(*a, f);
                self.own_expr(*b, f);
            }
            ExprKind::Prefix(_, a)
            | ExprKind::Field(a, _)
            | ExprKind::OptField(a, _)
            | ExprKind::Unwrap(a)
            | ExprKind::Is(a, _, _)
            | ExprKind::IsCase(a, _, _)
            | ExprKind::As(a, _)
            | ExprKind::AsOpt(a, _)
            | ExprKind::Return(Some(a)) => self.own_expr(*a, f),
            _ => {}
        }
    }

    /// The game's function a call names, when it gives an Instance.
    fn gives_instance(&self, e: ExprId) -> Option<FnId> {
        let f = self.fn_called(e)?;
        let ret = self.p.fns[f as usize].ret;
        crate::follow::holds_instance(self.p, ret).then_some(f)
    }

    /// The function a call names, when it is one of the game's.
    fn fn_called(&self, e: ExprId) -> Option<FnId> {
        let ExprKind::Call(callee, _) = &self.tree.expr(e).kind else {
            return None;
        };
        let at = self.tree.expr(*callee).span;
        self.p
            .exprs
            .iter()
            .find(|x| x.span == at)
            .and_then(|x| match x.kind {
                TExprKind::Fn(f) => Some(f),
                _ => None,
            })
    }

    /// The Instance a block's line makes among the children, if it makes one.
    fn child_made(&self, s: StmtId) -> Option<ExprId> {
        match &self.tree.stmt(s).kind {
            StmtKind::Expr(e) => Some(*e),
            StmtKind::Passed { callee, .. } => Some(*callee),
            StmtKind::Decl {
                decl: DeclKind::Let { value, .. },
                ..
            } => Some(*value),
            _ => None,
        }
    }

    /// Where a function puts the ScreenGui it makes and gives: its `Parent`,
    /// which is set after its children are made, where it has any.
    fn screen_parent(&self, f: FnId) -> Option<TExprId> {
        let p = self.p;
        let body = &p.fns[f as usize].body;
        let tail = body.tail?;
        let (made, name) = match p.expr(tail).kind {
            TExprKind::Local(l) => {
                let made = body.stmts.iter().find_map(|s| match s {
                    TStmt::Let { local, value, .. } if *local == l => Some(*value),
                    _ => None,
                });
                (made?, Some(l))
            }
            _ => (tail, None),
        };
        let TExprKind::NewInstance(class, props) = &p.expr(made).kind else {
            return None;
        };
        if class != "ScreenGui" {
            return None;
        }
        let after = body.stmts.iter().find_map(|s| match s {
            TStmt::Assign {
                place: Place::Field(o, prop),
                value,
                ..
            } if prop == "Parent"
                && matches!(p.expr(*o).kind, TExprKind::Local(l) if Some(l) == name) =>
            {
                Some(*value)
            }
            _ => None,
        });
        let said = props.iter().find(|(n, _)| n == "Parent");
        said.map(|(_, v)| *v).or(after)
    }

    /// `ScreenGui(Name: "Market") { trade(gui) }`, where `trade` makes a
    /// ScreenGui and says its own `Parent`: the block puts it in the market.
    fn parent_lost(&mut self, block: &TBlock) {
        for &s in &block.stmts {
            let Some(e) = self.child_made(s) else {
                continue;
            };
            let Some(f) = self.gives_instance(e) else {
                continue;
            };
            let Some(parent) = self.screen_parent(f) else {
                continue;
            };
            let name = self.p.fns[f as usize].name.clone();
            let parent = self.text(self.p.expr(parent).span).to_string();
            let line = self.text(self.tree.expr(e).span).to_string();
            self.warn(
                Lint::ParentLost,
                self.tree.expr(e).span,
                format!("`{name}` puts its ScreenGui in `{parent}`, but a line of this block goes in the block's Instance, so its `Parent` is lost"),
                &format!("make it on a line of its own before the block: `let _ = {line}`"),
            );
        }
    }

    /// What a test of one value against a number takes: the value, as the
    /// tree writes it, and the numbers.
    fn reach(&self, e: ExprId) -> Option<(String, Reach)> {
        let ExprKind::Binary(op, a, b) = &self.tree.expr(e).kind else {
            return None;
        };
        let (value, n, op) = match (self.written_number(*a), self.written_number(*b)) {
            (None, Some(n)) => (*a, n, *op),
            (Some(n), None) => (
                *b,
                n,
                match op {
                    TBinOp::Lt => TBinOp::Gt,
                    TBinOp::Le => TBinOp::Ge,
                    TBinOp::Gt => TBinOp::Lt,
                    TBinOp::Ge => TBinOp::Le,
                    op => *op,
                },
            ),
            _ => return None,
        };
        let all = (f64::NEG_INFINITY, f64::INFINITY);
        let (from, from_in, to, to_in) = match op {
            TBinOp::Lt => (all.0, false, n, false),
            TBinOp::Le => (all.0, false, n, true),
            TBinOp::Gt => (n, false, all.1, false),
            TBinOp::Ge => (n, true, all.1, false),
            TBinOp::Eq => (n, true, n, true),
            _ => return None,
        };
        let reach = Reach {
            from,
            from_in,
            to,
            to_in,
        };
        self.calls_nothing(value)
            .then(|| (self.tree.sexp_expr(value), reach))
    }

    /// `if n >= 1 { } else if n >= 5 { }`: whatever the second takes, the
    /// first took.
    fn covered(&mut self, tests: &[ExprId]) {
        for (i, &t) in tests.iter().enumerate() {
            // The same test again is said already.
            let text = self.tree.sexp_expr(t);
            if tests[..i].iter().any(|&a| self.tree.sexp_expr(a) == text) {
                continue;
            }
            let mut parts = vec![t];
            let mut k = 0;
            while k < parts.len() {
                if let ExprKind::Binary(TBinOp::And, a, b) = self.tree.expr(parts[k]).kind {
                    parts.extend([a, b]);
                }
                k += 1;
            }
            let found = parts.iter().find_map(|&x| {
                let (value, r) = self.reach(x)?;
                tests[..i].iter().find(|&&a| {
                    let above = self.reach(a);
                    above.is_some_and(|(v, all)| v == value && all.holds(&r))
                })
            });
            if let Some(&a) = found {
                let above = self.tree.expr(a).span;
                let message = format!(
                    "`{}` on line {} takes all of these already, so this branch never runs",
                    self.text(above),
                    self.line(above)
                );
                let span = self.tree.expr(t).span;
                self.warn(Lint::Covered, span, message, "put this test above that one");
            }
        }
    }

    /// Those read from the typed program.
    pub(super) fn slips_run(&mut self) {
        self.skipped();
        self.stale();
        self.set_twice();
        self.unseen();
        self.untraded();
        for x in &self.p.exprs {
            if let TExprKind::NewInstance(_, props) = &x.kind {
                self.place_lost(props);
            }
        }
    }

    /// `Part(Position: p, CFrame: c)`: the CFrame says where it is too, so
    /// the place written first is lost.
    fn place_lost(&mut self, props: &[(Name, TExprId)]) {
        let Some(frame) = props.iter().position(|(n, _)| n == "CFrame") else {
            return;
        };
        for (name, v) in &props[..frame] {
            if ["Position", "Orientation", "Rotation"].contains(&name.as_str()) {
                self.warn(
                    Lint::SetTwice,
                    self.p.expr(*v).span,
                    format!("`CFrame` after it says where the part is and how it is turned, so this `{name}` is lost"),
                    &format!("remove `{name}`, or work it into the `CFrame`"),
                );
            }
        }
    }

    /// Whether two expressions name the same place.
    fn one_place(&self, a: TExprId, b: TExprId) -> bool {
        match (&self.p.expr(a).kind, &self.p.expr(b).kind) {
            (TExprKind::Local(x), TExprKind::Local(y)) => x == y,
            (TExprKind::Field(x, f), TExprKind::Field(y, g)) => f == g && self.one_place(*x, *y),
            _ => false,
        }
    }

    /// `for x in list { list.remove(1) }`: the rest move down a place, and
    /// the loop passes over the next.
    fn skipped(&mut self) {
        let p = self.p;
        // The top level's lists each function takes something out of.
        let mut takes: Vec<BTreeSet<LocalId>> = Vec::new();
        let mut calls: Vec<BTreeSet<FnId>> = Vec::new();
        for f in &p.fns {
            let mut t = BTreeSet::new();
            let mut c = BTreeSet::new();
            p.walk_block(&f.body, &mut |at| {
                match at {
                    At::Expr(e) => match &p.expr(e).kind {
                        TExprKind::Closure { .. } => return false,
                        TExprKind::ListRemove(l, _) => {
                            if let TExprKind::Local(l) = p.expr(*l).kind
                                && !f.params.contains(&l)
                            {
                                t.insert(l);
                            }
                        }
                        TExprKind::Call(g, _) => {
                            if let TExprKind::Fn(g) = p.expr(*g).kind {
                                c.insert(g);
                            }
                        }
                        _ => {}
                    },
                    At::Stmt(s) => {
                        if matches!(s, TStmt::On { .. } | TStmt::After { .. } | TStmt::Fn { .. }) {
                            return false;
                        }
                    }
                }
                true
            });
            takes.push(t);
            calls.push(c);
        }
        loop {
            let mut more = false;
            for f in 0..takes.len() {
                for g in calls[f].clone() {
                    for l in takes[g as usize].clone() {
                        more |= takes[f].insert(l);
                    }
                }
            }
            if !more {
                break;
            }
        }
        self.taken_under(&takes);
        let mut found: Vec<(Span, String, String)> = Vec::new();
        for b in self.blocks() {
            for s in &b.stmts {
                let TStmt::Each { list, body, .. } = s else {
                    continue;
                };
                self.taken(body, *list, &takes, &mut found);
            }
        }
        for (span, what, list) in found {
            self.warn(
                Lint::Skipped,
                span,
                format!("{what} takes an item out of `{list}` while this loop walks it, so the loop passes over the next one"),
                &format!("keep the items that stay with `{list}.retain(|item| ...)`, or walk a copy, `for item in {list}.copy()`"),
            );
        }
    }

    /// `foes.retain(|foe| { foes.pop() ... })`: a function that takes items
    /// out of the list that `retain`, `sort` or another goes over. The first
    /// two stop at that, and the others pass over the next item.
    fn taken_under(&mut self, takes: &[BTreeSet<LocalId>]) {
        let p = self.p;
        let mut found = Vec::new();
        for x in &p.exprs {
            let (list, f, word) = match x.kind {
                TExprKind::Retain(list, f) => (list, f, "retain"),
                TExprKind::Sort(list, f) => (list, f, "sort"),
                TExprKind::ListFn(which, list, f) => match which {
                    ListFn::Find => (list, f, "find"),
                    ListFn::Filter => (list, f, "filter"),
                    ListFn::Map => (list, f, "map"),
                    ListFn::Any => (list, f, "any"),
                    ListFn::All => (list, f, "all"),
                    ListFn::Count => (list, f, "count"),
                    ListFn::Least => (list, f, "least"),
                    ListFn::Last => continue,
                },
                _ => continue,
            };
            let TExprKind::Closure { body, .. } = &p.expr(f).kind else {
                continue;
            };
            p.walk_block(body, &mut |at| {
                let At::Expr(e) = at else { return true };
                let what = match &p.expr(e).kind {
                    TExprKind::Closure { .. } => return false,
                    TExprKind::ListRemove(l, _)
                    | TExprKind::Pop(l)
                    | TExprKind::Clear(l)
                    | TExprKind::Retain(l, _)
                        if self.one_place(*l, list) =>
                    {
                        Some("this".to_string())
                    }
                    TExprKind::Call(g, _) => match (&p.expr(*g).kind, &p.expr(list).kind) {
                        (TExprKind::Fn(g), TExprKind::Local(l))
                            if takes[*g as usize].contains(l) =>
                        {
                            Some(format!("`{}`", p.fns[*g as usize].name))
                        }
                        _ => None,
                    },
                    _ => None,
                };
                if let Some(what) = what {
                    let list = self.text(p.expr(list).span).to_string();
                    found.push((p.expr(e).span, what, list, word));
                }
                true
            });
        }
        for (span, what, list, word) in found {
            let then = match word {
                "retain" | "sort" => "which stops there",
                _ => "which then leaves some out",
            };
            let help = match word {
                "retain" => "`retain` takes out each item its function gives `false` for".into(),
                _ => format!("take them out once `{word}` is done"),
            };
            self.warn(
                Lint::Skipped,
                span,
                format!("{what} takes items out of `{list}` while `{word}` goes over it, {then}"),
                &help,
            );
        }
    }

    /// Each line of `b` that takes an item out of `list` and goes on with
    /// the loop.
    fn taken(
        &self,
        b: &Block,
        list: TExprId,
        takes: &[BTreeSet<LocalId>],
        out: &mut Vec<(Span, String, String)>,
    ) {
        let p = self.p;
        let leaves =
            |e: TExprId| matches!(p.expr(e).kind, TExprKind::Return(_) | TExprKind::Break(_));
        let left = b.tail.is_some_and(leaves)
            || b.stmts
                .iter()
                .any(|s| matches!(s, TStmt::Expr { expr, .. } if leaves(*expr)));
        if left {
            return;
        }
        let name = self.text(p.expr(list).span).to_string();
        let mut roots: Vec<TExprId> = b.stmts.iter().flat_map(super::stmt_exprs).collect();
        roots.extend(b.tail);
        while let Some(e) = roots.pop() {
            match &p.expr(e).kind {
                TExprKind::Closure { .. } => continue,
                TExprKind::ListRemove(l, _) if self.one_place(*l, list) => {
                    out.push((p.expr(e).span, "this".into(), name.clone()));
                }
                TExprKind::Call(g, _) => {
                    if let TExprKind::Fn(g) = p.expr(*g).kind
                        && let TExprKind::Local(l) = p.expr(list).kind
                        && takes[g as usize].contains(&l)
                    {
                        let g = &p.fns[g as usize].name;
                        out.push((p.expr(e).span, format!("`{g}`"), name.clone()));
                    }
                }
                _ => {}
            }
            roots.extend(p.children(e));
            for inner in p.inner_blocks(e) {
                self.taken(inner, list, takes, out);
            }
        }
        for s in &b.stmts {
            if let TStmt::While { body, .. }
            | TStmt::Range { body, .. }
            | TStmt::Each { body, .. } = s
            {
                self.taken(body, list, takes, out);
            }
        }
    }

    /// `lava.Color = red` then `lava.Color = orange`: the first is lost. Not
    /// a switch, `Enabled`, which code turns off and on to start it again.
    fn set_twice(&mut self) {
        let p = self.p;
        let mut found = Vec::new();
        for b in self.blocks() {
            for w in b.stmts.windows(2) {
                let [
                    TStmt::Assign {
                        place: Place::Field(o, f),
                        value: v,
                        span: first,
                    },
                    TStmt::Assign {
                        place: Place::Field(q, g),
                        value: w,
                        span: second,
                    },
                ] = w
                else {
                    continue;
                };
                if f == g
                    && self.one_place(*o, *q)
                    && matches!(p.types.get(p.expr(*o).ty), Ty::Class(..))
                    && !matches!(p.types.get(p.expr(*v).ty), Ty::Bool)
                    && !self.runs(*v)
                    && !self.runs(*w)
                    && !self.reads(*w, *q, g)
                {
                    found.push((*first, *second));
                }
            }
        }
        for (first, second) in found {
            let line = self.line(second);
            let text = self.text(first);
            let name = text.split(" = ").next().unwrap_or(text).to_string();
            self.warn(
                Lint::SetTwice,
                first,
                format!("line {line} sets `{name}` again, so this value is lost"),
                "remove the line, or set what it was meant for",
            );
        }
    }

    /// Whether a value reads the property `f` of `o`.
    fn reads(&self, value: TExprId, o: TExprId, f: &str) -> bool {
        let mut found = false;
        self.p.each_expr(value, &mut |e| {
            found |= matches!(&self.p.expr(e).kind, TExprKind::Field(q, g) if f == g && self.one_place(o, *q));
        });
        found
    }

    /// Whether working a value out runs the game's code or a method, which
    /// may do more than give it.
    fn runs(&self, value: TExprId) -> bool {
        let mut found = false;
        self.p.each_expr(value, &mut |e| {
            found |= matches!(
                self.p.expr(e).kind,
                TExprKind::Call(..) | TExprKind::Method(..) | TExprKind::Await(_)
            );
        });
        found
    }

    /// `from.coins -= n` and `to.coins += n` of two players' saves: a server
    /// that stops between the two writes loses it or doubles it.
    fn untraded(&mut self) {
        let p = self.p;
        let mut found: Vec<(Span, String, String)> = Vec::new();
        let mut trades: BTreeSet<LocalId> = BTreeSet::new();
        for x in &p.exprs {
            if let TExprKind::SavedTrade(_, _, _, f) = x.kind
                && let TExprKind::Closure { params, .. } = &p.expr(f).kind
            {
                trades.extend(params);
            }
        }
        for b in self.blocks() {
            let mut moves: Vec<(LocalId, &str, StructId, bool, Span)> = Vec::new();
            for s in &b.stmts {
                let TStmt::Assign {
                    place: Place::Field(o, f),
                    value,
                    span,
                } = s
                else {
                    continue;
                };
                let TExprKind::Local(l) = p.expr(*o).kind else {
                    continue;
                };
                if trades.contains(&l) {
                    continue;
                }
                let Ty::Struct(sid, _) = p.types.get(p.expr(*o).ty) else {
                    continue;
                };
                if !p.structs[*sid as usize].saved {
                    continue;
                }
                let up = match &p.expr(*value).kind {
                    TExprKind::Binary(BinOp::Add, ..) => true,
                    TExprKind::Binary(BinOp::Sub, ..) => false,
                    _ => continue,
                };
                if let Some((_, f, s, ..)) = moves
                    .iter()
                    .find(|(m, g, s, u, _)| *m != l && g == f && s == sid && *u != up)
                {
                    found.push((*span, p.structs[*s as usize].name.clone(), f.to_string()));
                }
                moves.push((l, f, *sid, up, *span));
            }
        }
        for (span, name, field) in found {
            self.warn(
                Lint::Untraded,
                span,
                format!("two players' `{field}` change one after the other, so a server that stops between their saves loses it or doubles it"),
                &format!("change both in `{name}.trade(a, b, |x, y| {{ ... }})`, which saves both or neither"),
            );
        }
    }

    /// `Players.CharacterAutoLoads = false` in a game whose server makes its
    /// world: `StreamingEnabled` sends a player what is near their character,
    /// so one with none is sent little but what is near the world's middle.
    fn unseen(&mut self) {
        let p = self.p;
        let mut at = None;
        let mut seen = false;
        for b in self.blocks() {
            for s in &b.stmts {
                if let TStmt::Assign {
                    place: Place::Field(_, f),
                    value,
                    span,
                } = s
                {
                    let off = matches!(p.expr(*value).kind, TExprKind::Bool(false));
                    match f.as_str() {
                        "CharacterAutoLoads" if off => at = Some(*span),
                        "ReplicationFocus" => seen = true,
                        _ => {}
                    }
                }
            }
        }
        let Some(at) = at else { return };
        seen |= p.exprs.iter().any(|x| {
            matches!(&x.kind, TExprKind::Method(_, m, _) if m == "LoadCharacterAsync" || m == "LoadCharacter")
        });
        let kept = self
            .file
            .dir
            .as_ref()
            .and_then(|d| std::fs::read_to_string(d.join("place/Workspace.rbxmx")).ok());
        seen |= kept.is_some_and(|k| k.contains("\"StreamingEnabled\">false"));
        if seen {
            return;
        }
        // What the server's own lines run, and what they make.
        let api = crate::roblox::api();
        let part = api.class("BasePart");
        let mut runs: Vec<&Block> = vec![&p.body];
        let mut met: BTreeSet<FnId> = BTreeSet::new();
        for (i, f) in p.fns.iter().enumerate() {
            if f.remote == Remote::Server && !f.tests() {
                met.insert(i as FnId);
                runs.push(&f.body);
            }
        }
        let mut makes = false;
        while let Some(b) = runs.pop() {
            let mut more: Vec<&Block> = Vec::new();
            p.walk_block(b, &mut |x| {
                match x {
                    At::Stmt(TStmt::Client { .. } | TStmt::Fn { .. }) => return false,
                    At::Stmt(TStmt::Let { local, .. }) => {
                        return p.locals[*local as usize].side != Side::Client;
                    }
                    At::Stmt(_) => {}
                    At::Expr(e) => match &p.expr(e).kind {
                        TExprKind::Fn(g) => {
                            let f = &p.fns[*g as usize];
                            if f.side != Side::Client && !f.tests() && met.insert(*g) {
                                more.push(&f.body);
                            }
                        }
                        TExprKind::NewInstance(class, _)
                            if api
                                .class(class)
                                .zip(part)
                                .is_some_and(|(c, part)| api.is_a(c, part)) =>
                        {
                            makes = true;
                        }
                        _ => {}
                    },
                }
                true
            });
            runs.extend(more);
        }
        if makes {
            self.warn(
                Lint::Unseen,
                at,
                "a player with no character is sent only what is near the world's middle, not the rest of what the server makes".into(),
                "set the player's `ReplicationFocus` to a part near what they see, or make the scenery on each client",
            );
        }
    }

    /// Two actions of one `input struct` with the same key: one press does
    /// both. A headset's `vr:` isn't read, since what it stands for is told
    /// by hand.
    fn shared_keys(&mut self) {
        for def in &self.p.inputs {
            let fields = &self.p.structs[def.sid as usize].fields;
            let mut of: Vec<(&str, &str)> = Vec::new();
            for action in &def.actions {
                let mut keys: Vec<&str> = action
                    .keys
                    .iter()
                    .flat_map(|k| k.parts().into_iter().map(|(key, _)| key))
                    .collect();
                keys.sort_unstable();
                keys.dedup();
                for key in keys {
                    let Some(&(_, first)) = of.iter().find(|(k, _)| *k == key) else {
                        of.push((key, &action.name));
                        continue;
                    };
                    let at = fields.iter().position(|f| f.0 == action.name);
                    let at = at.and_then(|i| {
                        let field = Sym::Field(def.sid, i as u32);
                        let mut defs = self.names.defs.iter();
                        defs.find(|(_, s)| *s == field).map(|(at, _)| *at)
                    });
                    self.warn(
                        Lint::SharedKey,
                        at.unwrap_or_default(),
                        format!("`.{key}` does both `{first}` and `{}`: one press does the two at once", action.name),
                        "give one of them another key; two that are never wanted at once, a driver's and a gunner's, each go in an `input struct` of their own",
                    );
                }
            }
        }
    }
}

//! `await` marks every call that can wait.
//!
//! While a call waits, other code runs: handlers, timers, other threads. The
//! player may have left and the part may be gone when it returns (pain 17).
//! So a call that can wait is written `await call(...)`, and `await` before a
//! call that never waits is a mistake too: the mark always means something.
//!
//! A call can wait when it is a Roblox method or library function that
//! yields (`yields` in api.txt), or a Rivet function whose own lines wait.
//! So can a tag struct's Instance field, read with `await`: it waits until
//! the Instance is on this side.
//! A handler, a timer or a `spawn` block runs on its own thread, so a wait in
//! one does not make the function around it wait. A function value cannot
//! wait, since it may run where Luau cannot yield; a `fn` inside a block can,
//! as a top-level one can, when it is only ever called.

use crate::diag::Diagnostic;
use crate::effects::stmt_roots;
use crate::fast::{HashMap, HashSet};
use crate::roblox::{Member, api};
use crate::typed::*;

/// What can wait: each function, by its index, and each `fn` inside a
/// block, by the local that holds it.
#[derive(Debug, Clone, Default)]
pub struct Waits {
    pub fns: Vec<bool>,
    pub locals: HashSet<LocalId>,
}

pub fn check(p: &Program) -> Vec<Diagnostic> {
    let waits = waiting_fns(p);
    let mut c = Check {
        p,
        waits: &waits,
        callees: HashSet::default(),
        diags: Vec::new(),
        children: false,
        defer: false,
        entities: None,
    };
    c.block(&p.body, false);
    for (i, f) in p.fns.iter().enumerate() {
        c.block(&f.body, false);
        // A product's save is written as soon as its lines end, so it is
        // given exactly once: nothing may happen in between.
        if f.product.is_some() && waits.fns[i] {
            let at = first_wait(p, &waits, &f.body).unwrap_or(f.span);
            c.diags.push(
                Diagnostic::new(
                    at,
                    format!(
                        "`{}` is a product, which can't wait: its save is written as soon as its lines end, so the purchase is given exactly once",
                        f.name
                    ),
                )
                .help("wait in a `spawn { }`, which runs on after the save"),
            );
        }
        if f.ruling.is_some() && waits.fns[i] {
            let at = first_wait(p, &waits, &f.body).unwrap_or(f.span);
            c.diags.push(
                Diagnostic::new(
                    at,
                    format!(
                        "`{}` is a `saved remote fn`, which can't wait: what it does to the save is kept whole, and nothing else may change it in between",
                        f.name
                    ),
                )
                .help(format!(
                    "wait before it is called, or after, in `on {} |...| {{ }}`",
                    f.name
                )),
            );
        }
    }
    c.diags
}

/// Which functions can wait: one whose own lines wait, or call one that
/// does. So does a `fn` inside a block.
pub fn waiting_fns(p: &Program) -> Waits {
    let mut inner = Vec::new();
    inner_fns(p, &p.body, &mut inner);
    for f in &p.fns {
        inner_fns(p, &f.body, &mut inner);
    }
    let nobody = Waits {
        fns: vec![false; p.fns.len()],
        locals: HashSet::default(),
    };
    let first = p.fns.len();
    let named = inner.iter().enumerate();
    let named: HashMap<LocalId, usize> = named.map(|(i, &(l, _))| (l, first + i)).collect();
    let (mut itself, mut calls) = (Vec::new(), Vec::new());
    let bodies = p.fns.iter().map(|f| &f.body);
    for b in bodies.chain(inner.iter().map(|&(_, b)| b)) {
        let mut called: Vec<usize> = Vec::new();
        itself.push(any_own(p, b, &mut |e| {
            if let TExprKind::Call(f, _) = p.expr(e).kind {
                match p.expr(f).kind {
                    TExprKind::Fn(g) => called.push(g as usize),
                    TExprKind::Local(l) => called.extend(named.get(&l)),
                    _ => {}
                }
            }
            call_waits(p, &nobody, e)
        }));
        // A remote sends a message, and its caller goes on.
        called.retain(|&g| g >= first || p.fns[g].remote == Remote::No);
        calls.push(called);
    }
    let waits = crate::effects::reaching(&calls, |f| itself[f]);
    let locals = inner.iter().zip(&waits[first..]);
    Waits {
        locals: locals.filter(|(_, w)| **w).map(|((l, _), _)| *l).collect(),
        fns: waits[..first].to_vec(),
    }
}

/// Each `fn` inside a block, anywhere in `b`: its local and its body.
fn inner_fns<'p>(p: &'p Program, b: &'p Block, out: &mut Vec<(LocalId, &'p Block)>) {
    fn expr<'p>(p: &'p Program, e: TExprId, out: &mut Vec<(LocalId, &'p Block)>) {
        for c in p.children(e) {
            expr(p, c, out);
        }
        for b in p.inner_blocks(e) {
            inner_fns(p, b, out);
        }
    }
    for s in &b.stmts {
        if let TStmt::Let { local, value, .. } = s
            && p.inner_fns.contains(local)
            && let TExprKind::Closure { body, .. } = &p.expr(*value).kind
        {
            out.push((*local, body));
        }
        for e in stmt_roots(s) {
            expr(p, e, out);
        }
        match s {
            TStmt::While { body, .. }
            | TStmt::Range { body, .. }
            | TStmt::Each { body, .. }
            | TStmt::Defer { body, .. }
            | TStmt::On { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. }
            | TStmt::Client { body, .. } => inner_fns(p, body, out),
            _ => {}
        }
    }
    if let Some(t) = b.tail {
        expr(p, t, out);
    }
}

/// Whether running the call itself can wait, its values aside.
pub fn call_waits(p: &Program, waits: &Waits, e: TExprId) -> bool {
    let api = api();
    match &p.expr(e).kind {
        // A block runs to its end, and may wait.
        TExprKind::Call(f, _)
            if matches!(p.types.get(p.expr(*f).ty), crate::types::Ty::Block(_)) =>
        {
            true
        }
        TExprKind::Call(f, _) => match p.expr(*f).kind {
            // A remote sends a message and goes on, unless its client waits
            // for the value it gives back.
            TExprKind::Fn(g) => match p.fns[g as usize].remote {
                Remote::No => waits.fns[g as usize],
                Remote::Server => p.fns[g as usize].ret != crate::types::UNIT,
                Remote::Client => false,
            },
            // A `fn` inside a block, called by its name.
            TExprKind::Local(l) => waits.locals.contains(&l),
            _ => false,
        },
        TExprKind::Method(o, name, _) => match p.types.class_of(p.expr(*o).ty) {
            Some(c) => matches!(
                api.member(c as usize, name),
                Some((_, Member::Method(sig))) if sig.yields
            ),
            None => false,
        },
        TExprKind::Static(path, _) => {
            let (lib, name) = path.split_once('.').unwrap_or((path, ""));
            api.libraries
                .iter()
                .find(|l| l.name == lib)
                .is_some_and(|l| l.functions.iter().any(|(n, s)| n == name && s.yields))
        }
        // `await rock.target` waits for the Instance to be on this side.
        TExprKind::AttrWait(..) => true,
        // `await body as? Character` and `await player.Backpack` wait for
        // children to come.
        TExprKind::AsKidsWait(..) | TExprKind::ChildWait(..) => true,
        // `await scored` waits until the event is next called.
        TExprKind::EventWait(..) => true,
        // `await Hoard.trade(a, b, ...)` waits until both saves are written.
        TExprKind::SavedTrade(..) => true,
        // `await Hoard.save(player)` waits until the store has it.
        TExprKind::SavedSave(..) => true,
        // `await Hoard.hold(user, until: body)` waits until it has loaded.
        TExprKind::SavedHold(..) => true,
        // `await strike(user, why)` waits for the server that has the save.
        TExprKind::SavedAsk(..) => true,
        // A test player's join waits for their saves to load, a leave for
        // them to be written.
        TExprKind::Play(Play::Join | Play::Leave | Play::Ask(_), _) => true,
        // A test player's call of a remote that gives back a value waits
        // for it.
        TExprKind::Play(Play::Call(f), _) => p.fns[*f as usize].ret != crate::types::UNIT,
        TExprKind::Play(
            Play::Last(_) | Play::Input(..) | Play::Screen | Play::Crash | Play::Outage,
            _,
        ) => false,
        gives_kinds!() | asks_kinds!() => false,
        TExprKind::NewMap(_)
        | TExprKind::NewSet(_)
        | TExprKind::Field(..)
        | TExprKind::Child(..)
        | TExprKind::AsKidsSure(..)
        | TExprKind::Binary(..)
        | TExprKind::Neg(_)
        | TExprKind::ListIndex(..)
        | TExprKind::Entities(_)
        | TExprKind::Return(_)
        | TExprKind::Break(_)
        | TExprKind::Continue
        | TExprKind::Error => false,
        // The call inside is what waits.
        TExprKind::Try(_) | TExprKind::TryCall(_) | TExprKind::Catch(_) => false,
        // They change something and go on.
        TExprKind::Builtin(..)
        | TExprKind::FireAll(..)
        | TExprKind::Remove(..)
        | TExprKind::Push(..)
        | TExprKind::Clear(_)
        | TExprKind::ListRemove(..)
        | TExprKind::Pop(_)
        | TExprKind::SetAdd(..)
        | TExprKind::NewInstance(..)
        | TExprKind::SetAttr(..)
        | TExprKind::TagAdd(..)
        | TExprKind::TagRemove(..)
        | TExprKind::EntityAdd(..)
        | TExprKind::EntityRemove(..)
        | TExprKind::AssetOf(..)
        | TExprKind::Animate(..)
        | TExprKind::PlayerReset(_)
        | TExprKind::PlayerLifeReset(..)
        | TExprKind::Dirty(..)
        | TExprKind::Synced(_) => false,
        // The functions these run can't wait.
        TExprKind::Retain(..)
        | TExprKind::Sort(..)
        | TExprKind::ListFn(..)
        | TExprKind::Follow(..)
        | TExprKind::RowField(..)
        | TExprKind::Given(..)
        | TExprKind::Again(_)
        | TExprKind::Show(_)
        | TExprKind::ShowItem(..)
        | TExprKind::Remake { .. } => false,
    }
}

/// Where a block's own lines first wait: the `await`, or the call.
fn first_wait(p: &Program, waits: &Waits, b: &Block) -> Option<crate::source::Span> {
    if let Some(at) = b.stmts.iter().find_map(|s| stmt_wait(p, waits, s)) {
        return Some(at);
    }
    b.tail
        .filter(|&t| expr_waits(p, waits, t))
        .map(|t| wait_in(p, waits, t))
}

/// Where a line first waits, if it does: the `await`, or the call.
pub fn stmt_wait(p: &Program, waits: &Waits, s: &TStmt) -> Option<crate::source::Span> {
    if let Some(e) = stmt_roots(s).into_iter().find(|&e| expr_waits(p, waits, e)) {
        return Some(wait_in(p, waits, e));
    }
    match s {
        TStmt::While { body, .. }
        | TStmt::Range { body, .. }
        | TStmt::Each { body, .. }
        | TStmt::Defer { body, .. } => first_wait(p, waits, body),
        _ => None,
    }
}

/// The waiting call inside an expression that waits, with its `await`.
fn wait_in(p: &Program, waits: &Waits, e: TExprId) -> crate::source::Span {
    if let TExprKind::Await(a) = p.expr(e).kind
        && call_waits(p, waits, a)
    {
        return p.expr(e).span;
    }
    if call_waits(p, waits, e) {
        return p.expr(e).span;
    }
    for c in p.children(e) {
        if expr_waits(p, waits, c) {
            return wait_in(p, waits, c);
        }
    }
    for b in p.inner_blocks(e) {
        if let Some(at) = first_wait(p, waits, b) {
            return at;
        }
    }
    p.expr(e).span
}

/// Whether a block's own lines can wait: not those of the handlers, timers,
/// `spawn` blocks, functions and function values inside it.
pub fn block_waits(p: &Program, waits: &Waits, b: &Block) -> bool {
    any_own(p, b, &mut |e| call_waits(p, waits, e))
}

fn expr_waits(p: &Program, waits: &Waits, e: TExprId) -> bool {
    any_in(p, e, &mut |e| call_waits(p, waits, e))
}

/// Whether `is` says yes to an expression of a block's own lines.
fn any_own(p: &Program, b: &Block, is: &mut impl FnMut(TExprId) -> bool) -> bool {
    b.stmts.iter().any(|s| {
        stmt_roots(s).iter().any(|&e| any_in(p, e, is))
            || match s {
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. }
                | TStmt::Defer { body, .. } => any_own(p, body, is),
                _ => false,
            }
    }) || b.tail.is_some_and(|t| any_in(p, t, is))
}

/// The same of an expression and those in it, but for a function value's.
fn any_in(p: &Program, e: TExprId, is: &mut impl FnMut(TExprId) -> bool) -> bool {
    if is(e) || p.children(e).iter().any(|&c| any_in(p, c, is)) {
        return true;
    }
    match &p.expr(e).kind {
        TExprKind::Closure { .. } => false,
        TExprKind::Match { arms, .. } => {
            let mut guards = arms.iter().filter_map(|a| a.guard);
            guards.any(|g| any_in(p, g, is)) || arms.iter().any(|a| any_own(p, &a.body, is))
        }
        TExprKind::If { then, els, .. } => {
            any_own(p, then, is) || els.as_ref().is_some_and(|b| any_own(p, b, is))
        }
        _ => false,
    }
}

/// A wait in a `defer`'s block.
const DEFER_WAITS: &str = "a `defer` can't wait: it may run as `until` ends its thread, and that cleanup can't be held up";
const DEFER_WAITS_HELP: &str =
    "wait before the `defer`, or start a `spawn { }` in it for what has to wait";

struct Check<'a> {
    p: &'a Program,
    waits: &'a Waits,
    /// The `fn`s inside blocks that are called here, by the call's callee.
    callees: HashSet<TExprId>,
    diags: Vec<Diagnostic>,
    /// Among an Instance's children, which are made at once.
    children: bool,
    /// In a `defer`'s block, which may run as `until` ends its thread.
    defer: bool,
    /// Inside a `for x in Mote` over an entity struct, which can't wait.
    entities: Option<StructId>,
}

impl Check<'_> {
    fn block(&mut self, b: &Block, in_closure: bool) {
        for s in &b.stmts {
            self.stmt(s, in_closure);
        }
        if let Some(t) = b.tail {
            self.expr(t, false, in_closure);
        }
    }

    fn stmt(&mut self, s: &TStmt, in_closure: bool) {
        // A `fn` inside a block runs where it is called, which waits for
        // it: its lines are a function's.
        if let TStmt::Let { local, value, .. } = s
            && self.p.inner_fns.contains(local)
            && let TExprKind::Closure { body, .. } = &self.p.expr(*value).kind
        {
            let was = (
                std::mem::replace(&mut self.children, false),
                std::mem::replace(&mut self.defer, false),
                self.entities.take(),
            );
            self.block(body, false);
            (self.children, self.defer, self.entities) = was;
            return;
        }
        for e in stmt_roots(s) {
            self.expr(e, false, in_closure);
        }
        match s {
            TStmt::Each { list, body, .. }
                if let TExprKind::Entities(sid) = self.p.expr(*list).kind =>
            {
                let was = self.entities.replace(sid);
                self.block(body, in_closure);
                self.entities = was;
            }
            TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
                self.block(body, in_closure)
            }
            TStmt::Defer { body, .. } => {
                let was = std::mem::replace(&mut self.defer, true);
                self.block(body, in_closure);
                self.defer = was;
            }
            // These run on threads of their own, where waiting is fine.
            TStmt::On { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. }
            | TStmt::Client { body, .. } => {
                let was = std::mem::replace(&mut self.children, false);
                let in_defer = std::mem::replace(&mut self.defer, false);
                let in_loop = self.entities.take();
                self.block(body, false);
                self.children = was;
                self.defer = in_defer;
                self.entities = in_loop;
            }
            // Checked once, from the program's list of functions.
            TStmt::Fn { .. } | TStmt::Let { .. } | TStmt::Expr { .. } | TStmt::Assign { .. } => {}
        }
    }

    fn expr(&mut self, e: TExprId, awaited: bool, in_closure: bool) {
        let p = self.p;
        let x = p.expr(e);
        let waits = call_waits(p, self.waits, e);
        if let TExprKind::Call(f, _) = &x.kind {
            self.callees.insert(*f);
        }
        // A `fn` that waits, as a value: it may run where nothing can.
        if let TExprKind::Local(l) = x.kind
            && self.waits.locals.contains(&l)
            && !self.callees.contains(&e)
        {
            let name = &p.locals[l as usize].name;
            self.diags.push(
                Diagnostic::new(
                    x.span,
                    format!("`{name}` can wait, so it is only called: as a value it may run where nothing can"),
                )
                .help(format!("call it, `await {name}(...)`, or wait outside it")),
            );
        }
        if let TExprKind::Remake { owner, body, .. } = &x.kind {
            self.expr(*owner, false, in_closure);
            if let TExprKind::Closure { body: b, .. } = &p.expr(*body).kind {
                let was = std::mem::replace(&mut self.children, true);
                self.block(b, true);
                self.children = was;
            }
            return;
        }
        if let TExprKind::Await(inner) = &x.kind {
            if in_closure && self.children {
                self.diags.push(
                    Diagnostic::new(
                        x.span,
                        "an Instance's children are made all at once, so nothing among them can wait",
                    )
                    .help("wait before making the Instance"),
                );
            } else if in_closure {
                self.diags.push(
                    Diagnostic::new(
                        x.span,
                        "a function value can't wait: it may run where nothing can",
                    )
                    .help("lines that run on their own go in `spawn { ... }`, which can wait; else write a named `fn`, or wait outside the `|...|`"),
                );
            } else if self.defer {
                self.diags
                    .push(Diagnostic::new(x.span, DEFER_WAITS).help(DEFER_WAITS_HELP));
            } else if let Some(sid) = self.entities {
                let name = &p.structs[sid as usize].name;
                self.diags.push(
                    Diagnostic::new(
                        x.span,
                        format!(
                            "a loop over `{name}`s can't wait: other code may remove them meanwhile"
                        ),
                    )
                    .help(
                        "keep what to wait for in a list, and wait after the loop, or in a `spawn`",
                    ),
                );
            } else if let TExprKind::Attr(_, s, i) = p.expr(*inner).kind {
                let name = &p.structs[s as usize].fields[i as usize].0;
                let d = Diagnostic::new(
                    x.span,
                    format!(
                        "`{name}` is read at once: only a field that holds an Instance can be waited for"
                    ),
                );
                self.diags.push(d);
            } else if !call_waits(p, self.waits, *inner)
                && !matches!(p.expr(*inner).kind, TExprKind::Error)
            {
                let d = Diagnostic::new(
                    x.span,
                    "`await` goes before a call that can wait, and this one never does",
                );
                self.diags.push(d);
            }
            self.expr(*inner, true, in_closure);
            return;
        }
        if waits && !awaited {
            let name = self.called(e);
            let msg = format!(
                "{name} can wait, and other code runs meanwhile: write `await` before the call"
            );
            let d = Diagnostic::new(x.span, msg);
            let d = if in_closure && self.children {
                d.help(
                    "an Instance's children are made all at once: wait before making the Instance",
                )
            } else if in_closure {
                d.help(
                    "a function value can't wait: lines that run on their own go in `spawn { ... }`, which can; else write a named `fn`, or wait outside the `|...|`",
                )
            } else if self.defer {
                Diagnostic::new(x.span, DEFER_WAITS).help(DEFER_WAITS_HELP)
            } else {
                d
            };
            self.diags.push(d);
        }
        for c in p.children(e) {
            self.expr(c, false, in_closure);
        }
        if let TExprKind::Match { arms, .. } = &x.kind {
            for a in arms {
                if let Some(g) = a.guard {
                    self.expr(g, false, in_closure);
                }
            }
        }
        let closure = matches!(x.kind, TExprKind::Closure { .. });
        // A block given after a call runs as an `on` block does, on a thread
        // of its own where waiting is fine.
        if closure && matches!(p.types.get(x.ty), crate::types::Ty::Block(_)) {
            let was = std::mem::replace(&mut self.children, false);
            let in_defer = std::mem::replace(&mut self.defer, false);
            let in_loop = self.entities.take();
            for b in p.inner_blocks(e) {
                self.block(b, false);
            }
            self.children = was;
            self.defer = in_defer;
            self.entities = in_loop;
            return;
        }
        for b in p.inner_blocks(e) {
            self.block(b, in_closure || closure);
        }
    }

    /// The name of what a call calls, for messages.
    fn called(&self, e: TExprId) -> String {
        match &self.p.expr(e).kind {
            TExprKind::Call(f, _) => match self.p.expr(*f).kind {
                TExprKind::Fn(g) => format!("`{}`", self.p.fns[g as usize].name),
                TExprKind::Local(l) => format!("`{}`", self.p.locals[l as usize].name),
                _ => "this call".into(),
            },
            TExprKind::Method(_, name, _) => format!("`{name}`"),
            TExprKind::Static(path, _) => format!("`{path}`"),
            TExprKind::Play(Play::Join, _) => "`join`".into(),
            TExprKind::Play(Play::Leave, _) => "`leave`".into(),
            _ => "this call".into(),
        }
    }
}

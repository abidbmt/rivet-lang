//! Tests off Roblox: what each `test` reaches, and that all of it can run on
//! Luau's own runtime, where Roblox's services and Instances are not. Waits
//! run on a clock of the test's own (`runtime::TESTS`).
//!
//! A test is a function the game never calls. `rivet test` writes a module of
//! the tests and only what they reach: the functions they call, the top-level
//! `let`s and `var`s those read, and the game's own top lines that may change
//! what they read (`top`), which run first. The other top lines never run
//! there. A test that reaches anything that needs Roblox runs on a server
//! instead, where the whole game starts first: so a test sees the same game
//! wherever it runs.

use std::collections::{BTreeSet, HashMap};
use std::path::Path;
use std::process::Command;
use std::sync::atomic::AtomicBool;

use crate::source::{SourceFile, Span};
use crate::typed::*;
use crate::types::Ty;
use crate::waits::{Waits, stmt_wait, waiting_fns};

mod top;

/// What the tests reach, by index: these go into the tests' module.
#[derive(Default, Clone)]
pub struct Reach {
    pub fns: Vec<bool>,
    pub locals: Vec<bool>,
    /// The game's own top lines the tests run first, by where each starts.
    pub lines: BTreeSet<u32>,
    /// The tests that reach something only Roblox has, which run on real
    /// Roblox instead, each with what it reaches first and where.
    pub roblox: Vec<(FnId, String)>,
    /// This module is the game itself with its tests on Roblox, for a Luau
    /// execution task (`runtime::PLAY`), not the tests off Roblox.
    pub on_roblox: bool,
    /// The tests off Roblox, with a line before each statement where
    /// `rivet debug` can stop (`crate::debug`).
    pub debug: bool,
    /// This module is the client's, with its stories and none of its own
    /// starting lines, for `rivet story` (`runtime::STORIES`).
    pub stories: bool,
}

/// Luau's own libraries, which its runtime has off Roblox too. A Vector3 is
/// Luau's vector, made through a stand-in of `Vector3.new`, and `task` runs on
/// the test's own clock, which `os.clock` and `os.time` read (`runtime::TESTS`).
/// Whether a dotted name is a Luau package's.
fn is_package(path: &str) -> bool {
    let api = crate::roblox::api();
    api.library_index
        .get(path.split('.').next().unwrap())
        .is_some_and(|&l| api.libraries[l].package && api.libraries[l].place.is_none())
}

const OFF_ROBLOX: &[&str] = &[
    "math.",
    "string.",
    "table.",
    "bit32.",
    "utf8.",
    "buffer.",
    "vector.",
    "os.clock",
    "os.time",
    "rivet_now",
    "rivet_see",
    "Vector3.new",
    "Vector3.one",
    "Vector3.xAxis",
    "Vector3.yAxis",
    "Vector3.zAxis",
    "Vector3.zero",
    "task.wait",
    "task.delay",
    "task.spawn",
    "task.defer",
    "task.cancel",
];

/// Leaves the tests and benches with `only` in their name, or of the file it
/// names, `battle.rivet`: `rivet test --only`. The rest are as if not written.
pub fn keep_only(p: &mut Program, file: &SourceFile, only: &str) {
    let mut gone = vec![false; p.fns.len()];
    for s in &p.body.stmts {
        let TStmt::Fn { f, span, .. } = s else {
            continue;
        };
        let part = &file.parts[file.part_at(span.start)].name;
        gone[*f as usize] = p.fns[*f as usize].test.as_ref().is_some_and(|name| {
            !p.stories.contains(f) && !name.contains(only) && !is_file(part, only)
        });
    }
    leave_out(p, gone);
}

/// Leaves the stories with `only` in their name.
pub fn keep_stories(p: &mut Program, only: &str) {
    let mut gone = vec![false; p.fns.len()];
    for &f in &p.stories {
        let name = &p.fns[f as usize].test;
        gone[f as usize] = name.as_ref().is_none_or(|name| !name.contains(only));
    }
    leave_out(p, gone);
}

fn leave_out(p: &mut Program, gone: Vec<bool>) {
    p.body
        .stmts
        .retain(|s| !matches!(s, TStmt::Fn { f, .. } if gone[*f as usize]));
    p.benches.retain(|&f| !gone[f as usize]);
    p.stories.retain(|&f| !gone[f as usize]);
    for (f, gone) in p.fns.iter_mut().zip(gone) {
        if gone {
            f.test = None;
        }
    }
}

/// Whether `only` names a file: `battle.rivet`, or `mission/boss.rivet`.
fn is_file(part: &str, only: &str) -> bool {
    only.ends_with(".rivet")
        && part
            .strip_suffix(only)
            .is_some_and(|before| before.is_empty() || before.ends_with('/'))
}

/// Takes out of the live game each remote that only tests call, such as the
/// `ask` a test sends a client to read its side: anybody's client could call
/// it there. Each function that calls one goes with it, since nothing of the
/// game's reaches that either.
pub fn leave_out_remotes(p: &mut Program) {
    let named = |p: &Program, e: TExprId| match p.expr(e).kind {
        TExprKind::Fn(f) | TExprKind::FireAll(f, _) | TExprKind::Play(Play::Ask(f), _) => Some(f),
        _ => None,
    };
    let calls: Vec<Vec<FnId>> = p
        .fns
        .iter()
        .map(|def| {
            let mut out = Vec::new();
            p.each_expr_in_block(&def.body, &mut |e| out.extend(named(p, e)));
            out
        })
        .collect();
    let reached = |mut work: Vec<FnId>| {
        let mut seen = vec![false; calls.len()];
        while let Some(f) = work.pop() {
            if !std::mem::replace(&mut seen[f as usize], true) {
                work.extend(&calls[f as usize]);
            }
        }
        seen
    };
    let all = 0..p.fns.len() as FnId;
    let by_tests = reached(all.clone().filter(|&f| p.fns[f as usize].tests()).collect());
    let mut roots = Vec::new();
    for s in p
        .body
        .stmts
        .iter()
        .filter(|s| !matches!(s, TStmt::Fn { .. }))
    {
        p.each_expr_in_stmt(s, &mut |e| roots.extend(named(p, e)));
    }
    for x in &p.exports {
        let methods = x.methods.iter().flat_map(|(_, ms)| ms);
        roots.extend(x.fns.iter().chain(methods).map(|(_, f)| *f));
    }
    // What no code names may still run: a purchase, a method the language
    // calls itself, a function nobody calls yet.
    roots.extend(
        all.clone()
            .filter(|&f| !by_tests[f as usize] || p.fns[f as usize].product.is_some()),
    );
    let live = reached(roots);
    let mut gone: Vec<bool> = all
        .clone()
        .map(|f| {
            let def = &p.fns[f as usize];
            // The live game never asks a client for a value.
            let asked = def.remote == Remote::Client && def.ret != crate::types::UNIT;
            asked || def.remote != Remote::No && by_tests[f as usize] && !live[f as usize]
        })
        .collect();
    loop {
        let more: Vec<usize> = (0..gone.len())
            .filter(|&i| !gone[i] && !p.fns[i].tests())
            .filter(|&i| calls[i].iter().any(|&g| gone[g as usize]))
            .collect();
        if more.is_empty() {
            break;
        }
        for i in more {
            gone[i] = true;
        }
    }
    p.body
        .stmts
        .retain(|s| !matches!(s, TStmt::Fn { f, .. } if gone[*f as usize]));
    for (f, gone) in p.fns.iter_mut().zip(gone) {
        if gone {
            f.remote = Remote::No;
        }
    }
}

/// Whether the test that runs begins with the game as it is, not empty: the
/// name each of the game's top lines asks in a program with an empty test.
pub const FULL: &str = "rivet_full";

/// With an empty test, the game's own top lines each go in an `if` that asks
/// whether this test wants them. One that never ends goes on a thread of its
/// own, as `loops_apart` puts it. A game with no empty test is left as it is.
pub fn guard_lines(p: &mut Program) {
    if !p.fns.iter().any(|f| f.empty) {
        return;
    }
    let lines = std::mem::take(&mut p.top_lines);
    let line_of = |s: &TStmt| {
        let at = s.span();
        let own = !matches!(s, TStmt::Fn { .. } | TStmt::Client { .. });
        lines
            .iter()
            .find(|l| own && l.start <= at.start && at.start < l.end)
            .copied()
    };
    let mut out: Vec<TStmt> = Vec::new();
    let mut open: Option<(Span, Vec<TStmt>)> = None;
    let close = |p: &mut Program, open: &mut Option<(Span, Vec<TStmt>)>, out: &mut Vec<TStmt>| {
        let Some((span, mut stmts)) = open.take() else {
            return;
        };
        if stmts.iter().any(|s| matches!(s, TStmt::While { .. })) {
            let body = Block { stmts, tail: None };
            stmts = vec![TStmt::Spawn {
                until: None,
                body,
                span,
            }];
        }
        let full = TExprKind::Static(FULL.into(), Vec::new());
        let cond = p.add(full, crate::types::BOOL, span);
        let when = TExprKind::If {
            cond,
            bind: None,
            then: Block { stmts, tail: None },
            els: None,
        };
        let expr = p.add(when, crate::types::UNIT, span);
        out.push(TStmt::Expr { expr, span });
    };
    for s in std::mem::take(&mut p.body.stmts) {
        match (line_of(&s), &mut open) {
            (Some(l), Some((at, stmts))) if *at == l => stmts.push(s),
            (Some(l), _) => {
                close(p, &mut open, &mut out);
                open = Some((l, vec![s]));
            }
            (None, _) => {
                close(p, &mut open, &mut out);
                out.push(s);
            }
        }
    }
    close(p, &mut open, &mut out);
    p.body.stmts = out;
}

/// What the program's tests reach. A test that reaches something only Roblox
/// has runs on real Roblox instead, and reaches nothing here.
pub fn reach(p: &Program, file: &SourceFile) -> Reach {
    let mut lets: HashMap<LocalId, TExprId> = HashMap::new();
    for s in &p.body.stmts {
        if let TStmt::Let { local, value, .. } = s {
            lets.insert(*local, *value);
        }
    }
    let mut r = Reach {
        fns: vec![false; p.fns.len()],
        locals: vec![false; p.locals.len()],
        ..Reach::default()
    };
    let packages = Needs::of(file);
    let tops = top::lines(p);
    let waits = waiting_fns(p);
    for (f, def) in p.fns.iter().enumerate() {
        if def.test.is_none() || p.stories.contains(&(f as FnId)) {
            continue;
        }
        let mut w = Walk {
            p,
            lets: &lets,
            seen_fns: vec![false; p.fns.len()],
            seen_locals: vec![false; p.locals.len()],
            path: Vec::new(),
            found: None,
            reads: top::Reads::default(),
            packages: &packages,
        };
        w.seen_fns[f] = true;
        w.block(&def.body);
        let (lines, needs) = if def.empty {
            Default::default()
        } else {
            // No time passes and nobody comes while a bench that doesn't wait
            // runs, so the game's `on` blocks and timers have no turn.
            let still = p.benches.contains(&(f as FnId)) && !waits.fns[f];
            w.top(&tops, &waits, still.then_some(file))
        };
        if let Some((what, at, path)) = w.found {
            let through = match path.as_slice() {
                [] => String::new(),
                [one] => format!(", by way of `{one}`"),
                [rest @ .., last] => {
                    let names: Vec<String> = rest.iter().map(|n| format!("`{n}`")).collect();
                    format!(", by way of {} and `{last}`", names.join(", "))
                }
            };
            let part = &file.parts[file.part_at(at.start)];
            let line = file.line(at.start);
            let at = format!("{what} at {}:{line}{through}", part.name);
            let why = match needs {
                None => format!("it reaches {at}"),
                Some(l) => {
                    let part = &file.parts[file.part_at(l)];
                    let line = file.line(l);
                    format!(
                        "the game's line at {}:{line} changes what it reads, and reaches {at}",
                        part.name
                    )
                }
            };
            r.roblox.push((f as FnId, why));
            continue;
        }
        r.lines.extend(lines);
        r.fns[f] = true;
        for (i, seen) in w.seen_fns.iter().enumerate() {
            r.fns[i] |= seen;
        }
        for (i, seen) in w.seen_locals.iter().enumerate() {
            r.locals[i] |= seen;
        }
    }
    r
}

/// With `rivet test --coverage`: every other function that could run off
/// Roblox goes into the tests' module too, with what it reaches, so the lines
/// of one no test calls count as not run.
pub fn testable(p: &Program, file: &SourceFile, r: &mut Reach) {
    let packages = Needs::of(file);
    let mut lets: HashMap<LocalId, TExprId> = HashMap::new();
    for s in &p.body.stmts {
        if let TStmt::Let { local, value, .. } = s {
            lets.insert(*local, *value);
        }
    }
    for (f, def) in p.fns.iter().enumerate() {
        // A test can't make an Instance to give one that needs it.
        let needs_instance = def.params.iter().any(|&l| {
            matches!(
                p.types.get(p.locals[l as usize].ty),
                Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_)
            )
        });
        if def.tests()
            || r.fns[f]
            || def.remote != Remote::No
            || def.side == Side::Client
            || needs_instance
        {
            continue;
        }
        let mut w = Walk {
            p,
            lets: &lets,
            seen_fns: vec![false; p.fns.len()],
            seen_locals: vec![false; p.locals.len()],
            path: Vec::new(),
            found: None,
            reads: top::Reads::default(),
            packages: &packages,
        };
        w.seen_fns[f] = true;
        w.block(&def.body);
        if w.found.is_some() {
            continue;
        }
        for (i, seen) in w.seen_fns.iter().enumerate() {
            r.fns[i] |= seen;
        }
        for (i, seen) in w.seen_locals.iter().enumerate() {
            r.locals[i] |= seen;
        }
    }
}

/// Whether a line of the game's only begins what runs later: an `on` block,
/// an `after` or an `every`, whose first turn is a while off.
fn waits_its_turn(file: &SourceFile, s: &TStmt) -> bool {
    let text = &file.text[s.span().start as usize..];
    matches!(s, TStmt::On { .. } | TStmt::After { .. })
        || (matches!(s, TStmt::Expr { .. })
            && (text.starts_with("on ") || text.starts_with("every(")))
}

/// What each Luau package the game calls asks of Roblox (`packages::needs`),
/// found once.
struct Needs<'a> {
    files: &'a [(String, String)],
    found: std::cell::RefCell<HashMap<String, Option<String>>>,
}

impl<'a> Needs<'a> {
    fn of(file: &'a SourceFile) -> Needs<'a> {
        Needs {
            files: match &file.packages {
                Some(p) => &p.layout.test_files,
                None => &[],
            },
            found: Default::default(),
        }
    }

    fn needs(&self, alias: &str) -> Option<String> {
        self.found
            .borrow_mut()
            .entry(alias.to_string())
            .or_insert_with(|| {
                crate::packages::needs::first(self.files, alias, &crate::standin::only_robloxs)
            })
            .clone()
    }
}

struct Walk<'a> {
    p: &'a Program,
    lets: &'a HashMap<LocalId, TExprId>,
    seen_fns: Vec<bool>,
    seen_locals: Vec<bool>,
    /// The functions and names walked through to get here.
    path: Vec<String>,
    /// The first thing found that needs Roblox: what, where, and the path.
    found: Option<(String, Span, Vec<String>)>,
    /// What it reads of the game's, for the top lines that may change it.
    reads: top::Reads,
    packages: &'a Needs<'a>,
}

impl Walk<'_> {
    /// The game's own top lines that may change what the test reads, by where
    /// each starts, with what those reach in turn. Stops at one that needs
    /// Roblox, and gives it: so does one after the game's first wait, since
    /// only a server starts a test while the game's lines still run.
    fn top(
        &mut self,
        lines: &[top::Line],
        waits: &Waits,
        still: Option<&SourceFile>,
    ) -> (BTreeSet<u32>, Option<u32>) {
        let mut out = BTreeSet::new();
        let waited = lines
            .iter()
            .find_map(|l| Some((l.stmt.span().start, stmt_wait(self.p, waits, l.stmt)?)));
        while self.found.is_none() {
            let next = lines.iter().find(|l| {
                let own = match l.stmt {
                    TStmt::Let { local, .. } => self.seen_locals[*local as usize],
                    _ => false,
                };
                let unheard = still.is_some_and(|f| waits_its_turn(f, l.stmt));
                !own && !unheard && !out.contains(&l.stmt.span().start) && l.shows(&self.reads)
            });
            let Some(line) = next else { break };
            let start = line.stmt.span().start;
            out.insert(start);
            match line.stmt {
                TStmt::Let { local, span, .. } => self.local(*local, *span),
                s => self.stmt(s),
            }
            if let Some((_, at)) = waited.filter(|w| w.0 <= start) {
                self.stop("a wait".into(), at);
            }
            if self.found.is_some() {
                return (out, Some(start));
            }
        }
        (out, None)
    }

    fn stop(&mut self, what: String, at: Span) {
        if self.found.is_none() {
            self.found = Some((what, at, self.path.clone()));
        }
    }

    fn block(&mut self, b: &Block) {
        for s in &b.stmts {
            if self.found.is_some() {
                return;
            }
            self.stmt(s);
        }
        if let Some(t) = b.tail {
            self.expr(t);
        }
    }

    fn stmt(&mut self, s: &TStmt) {
        match s {
            TStmt::On { span, .. } => self.stop("an `on` handler".into(), *span),
            TStmt::After {
                delay, until, body, ..
            } => {
                self.expr(*delay);
                if let Some(u) = until {
                    self.expr(*u);
                }
                self.block(body);
            }
            TStmt::Spawn { until, body, .. } => {
                if let Some(u) = until {
                    self.expr(*u);
                }
                self.block(body);
            }
            TStmt::Client { span, .. } => self.stop("a `client` block".into(), *span),
            TStmt::Let { value, .. } | TStmt::Expr { expr: value, .. } => self.expr(*value),
            TStmt::Assign { place, value, .. } => {
                match place {
                    Place::Local(l) => self.local(*l, s.span()),
                    Place::Field(o, _) => self.expr(*o),
                    Place::Index(o, k) | Place::ListIndex(o, k) => {
                        self.expr(*o);
                        self.expr(*k);
                    }
                }
                self.expr(*value);
            }
            TStmt::While { cond, body, .. } => {
                self.expr(*cond);
                self.block(body);
            }
            TStmt::Range { from, to, body, .. } => {
                self.expr(*from);
                self.expr(*to);
                self.block(body);
            }
            TStmt::Each { list, body, .. } => {
                self.expr(*list);
                self.block(body);
            }
            TStmt::Defer { body, .. } => self.block(body),
            TStmt::Fn { .. } => {}
        }
    }

    /// A top-level name: it goes into the module, with the value it is
    /// declared with.
    fn local(&mut self, l: LocalId, _at: Span) {
        if self.seen_locals[l as usize] {
            return;
        }
        let Some(&value) = self.lets.get(&l) else {
            return;
        };
        self.seen_locals[l as usize] = true;
        self.reads.local(self.p, l);
        self.path.push(self.p.locals[l as usize].name.clone());
        self.expr(value);
        self.path.pop();
    }

    fn call(&mut self, g: FnId) {
        if self.seen_fns[g as usize] {
            return;
        }
        self.seen_fns[g as usize] = true;
        let f = &self.p.fns[g as usize];
        self.path.push(f.name.clone());
        self.block(&f.body);
        self.path.pop();
    }

    fn expr(&mut self, e: TExprId) {
        if self.found.is_some() {
            return;
        }
        let x = self.p.expr(e);
        let span = x.span;
        match &x.kind {
            // A Luau package runs off Roblox too, from the tests' own copy,
            // unless it names something only Roblox has.
            TExprKind::Global(path) | TExprKind::Static(path, _) if is_package(path) => {
                let alias = path.split('.').next().unwrap();
                if let Some(name) = self.packages.needs(alias) {
                    return self.stop(format!("`{name}`, inside the package `{alias}`,"), span);
                }
            }
            TExprKind::Method(o, _, _) if matches!(self.p.types.get(self.p.expr(*o).ty), Ty::Data(d, _) if crate::roblox::api().datatypes[*d as usize].package) =>
                {}
            TExprKind::Static(path, _) if path == FULL => {}
            // `math.pi` and `math.huge` are Luau's own.
            TExprKind::Global(name)
                if !name.starts_with("math.") && !OFF_ROBLOX.contains(&name.as_str()) =>
            {
                return self.stop(format!("`{name}`"), span);
            }
            TExprKind::Service(name) => return self.stop(format!("`{name}`"), span),
            TExprKind::Method(o, name, _)
                if self.p.types.is_vector3(self.p.expr(*o).ty)
                    && crate::luau::vector_off_roblox(name) => {}
            TExprKind::Method(_, name, _) => {
                return self.stop(format!("Roblox's method `{name}`"), span);
            }
            TExprKind::Static(path, _) if !OFF_ROBLOX.iter().any(|p| path.starts_with(p)) => {
                return self.stop(format!("`{path}`"), span);
            }
            TExprKind::NewInstance(class, _) => {
                return self.stop(format!("a new `{class}`"), span);
            }
            TExprKind::FireAll(f, _) => {
                let name = &self.p.fns[*f as usize].name;
                return self.stop(format!("the remote `{name}`"), span);
            }
            // The game's own event runs its `on` blocks, which the game's
            // module holds: the test runs on the stand-in server, or Roblox.
            TExprKind::Call(f, _) | TExprKind::EventWait(f)
                if let TExprKind::Fn(g) = self.p.expr(*f).kind
                    && self.p.fns[g as usize].event =>
            {
                let name = &self.p.fns[g as usize].name;
                return self.stop(format!("the event `{name}`, which `on` blocks hear"), span);
            }
            TExprKind::Call(f, _)
                if let TExprKind::Fn(g) = self.p.expr(*f).kind
                    && self.p.fns[g as usize].remote != Remote::No =>
            {
                let name = &self.p.fns[g as usize].name;
                return self.stop(format!("the remote `{name}`"), span);
            }
            TExprKind::SavedOf(s, _)
            | TExprKind::SavedTrade(s, ..)
            | TExprKind::SavedSave(s, _)
            | TExprKind::SavedHold(s, ..)
            | TExprKind::SavedLoaded(s)
            | TExprKind::SavedNotLoaded(s)
            | TExprKind::SavedMine(s)
            | TExprKind::PlayerOf(s, _)
            | TExprKind::PlayerAdded(s)
            | TExprKind::PlayerReset(s) => {
                let name = &self.p.structs[*s as usize].name;
                return self.stop(format!("a player's `{name}`"), span);
            }
            TExprKind::SavedAsk(f, ..) => {
                let name = &self.p.fns[*f as usize].name;
                return self.stop(format!("the saved remote `{name}`"), span);
            }
            TExprKind::EnumItem(en, item) => {
                return self.stop(format!("`Enum.{en}.{item}`"), span);
            }
            TExprKind::Attr(_, st, _)
            | TExprKind::AttrWait(_, st, _)
            | TExprKind::SetAttr(_, st, _, _)
            | TExprKind::TagAdd(st, ..)
            | TExprKind::TagRemove(st, _)
            | TExprKind::TagSignal(st, _)
            | TExprKind::Tagged(st)
            | TExprKind::AsTag(_, st) => {
                let name = &self.p.structs[*st as usize].name;
                return self.stop(format!("the tag struct `{name}`"), span);
            }
            TExprKind::AsClass(_, class) => return self.stop(format!("`as? {class}`"), span),
            TExprKind::AsKids(_, st)
            | TExprKind::AsKidsSure(_, st, _, _)
            | TExprKind::Child(_, st, _)
            | TExprKind::AsKidsWait(_, st)
            | TExprKind::ChildWait(_, st, _) => {
                let name = &self.p.structs[*st as usize].name;
                return self.stop(format!("the children of a `{name}`"), span);
            }
            TExprKind::Follow(..) | TExprKind::RowField(..) | TExprKind::Remake { .. } => {
                return self.stop("a screen".into(), span);
            }
            TExprKind::Field(o, name)
                if matches!(self.p.types.get(self.p.expr(*o).ty), Ty::Class(_)) =>
            {
                return self.stop(format!("the property `{name}`"), span);
            }
            TExprKind::Play(what, _) => {
                return self.stop(
                    match what {
                        Play::Join => "`join`".into(),
                        Play::Leave => "`leave`".into(),
                        Play::Call(f) | Play::Ask(f) => {
                            format!("the remote `{}`", self.p.fns[*f as usize].name)
                        }
                        Play::Last(f) => {
                            format!("the remote `{}`", self.p.fns[*f as usize].name)
                        }
                        Play::Input(..) | Play::Screen => "a player's input".into(),
                        Play::Crash => "`crash`".into(),
                        Play::Outage => "`outage`".into(),
                    },
                    span,
                );
            }
            TExprKind::Local(l) => self.local(*l, span),
            TExprKind::Fn(g) => self.call(*g),
            _ => {}
        }
        for c in self.p.children(e) {
            self.expr(c);
        }
        for b in self.p.inner_blocks(e) {
            self.block(b);
        }
        if let TExprKind::Match { arms, .. } = &x.kind {
            for arm in arms {
                for pat in &arm.pats {
                    if let Pattern::Value(v) = pat {
                        self.expr(*v);
                    }
                }
                if let Some(g) = arm.guard {
                    self.expr(g);
                }
            }
        }
    }
}

/// How one test went.
pub struct Outcome {
    pub name: String,
    pub passed: bool,
    /// For a failure: where and why, and anything the test printed; for a
    /// test on Roblox that was not run, why it runs there.
    pub detail: String,
    /// It ran on real Roblox.
    pub on_roblox: bool,
    /// It runs on Roblox, and was not run.
    pub skipped: bool,
    /// It passed, though a player's side stopped where the stand-in can't say
    /// what Roblox does, so what it checks may not have run.
    pub part: bool,
    /// It ended without running one of the `expect`s it holds, as a test
    /// that returns early can: it passed, and checked nothing.
    pub unchecked: bool,
    /// It passed and printed something, which `detail` leaves out.
    pub hides: bool,
    /// Each line that it printed on Roblox.
    pub said: Vec<String>,
}

/// The `test fn`s a test calls, itself or through one another.
pub fn helpers(p: &Program, body: &Block) -> Vec<FnId> {
    let mut out: Vec<FnId> = Vec::new();
    let mut next = 0;
    let look = |b: &Block, out: &mut Vec<FnId>| {
        p.each_expr_in_block(b, &mut |e| {
            if let TExprKind::Fn(g) = p.expr(e).kind
                && p.fns[g as usize].helper.is_some()
                && !out.contains(&g)
            {
                out.push(g);
            }
        });
    };
    look(body, &mut out);
    while next < out.len() {
        look(&p.fns[out[next] as usize].body, &mut out);
        next += 1;
    }
    out
}

/// Each test that presses what only a player's own client hears, by name,
/// and the first such action: `Keys.reload`. It runs on the stand-in alone,
/// where that client's program runs: a test server has no client.
pub fn on_clients(p: &Program) -> HashMap<String, String> {
    let mut out = HashMap::new();
    for def in &p.fns {
        let Some(name) = &def.test else { continue };
        let mut look = |e: TExprId| {
            let k = match p.expr(e).kind {
                TExprKind::Play(Play::Input(_, k), _) => k,
                TExprKind::Play(Play::Screen, _) => {
                    out.entry(name.clone())
                        .or_insert_with(|| "a press on their screen".into());
                    return;
                }
                TExprKind::Play(Play::Ask(f), _) => {
                    out.entry(name.clone())
                        .or_insert_with(|| format!("`{}`", p.fns[f as usize].name));
                    return;
                }
                _ => return,
            };
            for &(sid, i, _) in &p.input_plays[k as usize] {
                let a = &p.input(sid).actions[i as usize];
                if a.hears == Hears::Nothing {
                    out.entry(name.clone()).or_insert_with(|| {
                        format!("`{}.{}`", p.structs[sid as usize].name, a.name)
                    });
                }
            }
        };
        p.each_expr_in_block(&def.body, &mut look);
        for h in helpers(p, &def.body) {
            p.each_expr_in_block(&p.fns[h as usize].body, &mut look);
        }
    }
    out
}

/// Each of the game's lines a stop passed through (`runtime::WHERE`), as a
/// report says it, with Rivet's own Luau and the framework's left out, and
/// whether the first is a line of the test itself.
fn passed_through(came: &str) -> (Vec<String>, bool) {
    let lines: Vec<String> = came
        .lines()
        .filter_map(|l| {
            let Some(at) = l.strip_prefix("  at ") else {
                return Some(l.to_string());
            };
            if !at.contains(".rivet:") || at.starts_with("rivet/") {
                return None;
            }
            // The test's function is `test`, or `test_` after another, and
            // `test___4` for the fifth (`luau::free_name`).
            Some(match at.rsplit_once("in test") {
                Some((at, rest))
                    if rest.bytes().all(|b| b == b'_')
                        || rest
                            .strip_prefix("___")
                            .is_some_and(|n| n.bytes().all(|b| b.is_ascii_digit())) =>
                {
                    format!("  at {at}in the test")
                }
                _ => l.to_string(),
            })
        })
        .collect();
    let own = matches!(&lines[..], [one] if one.ends_with(", in the test"));
    (lines, own)
}

/// What a report says of a stop: its message, then each of the game's lines
/// it passed through. A stop in the test's own line names no other.
pub fn stopped(why: &str) -> String {
    let (what, came) = why.split_once('\n').unwrap_or((why, ""));
    let (lines, own) = passed_through(came);
    // What Roblox itself refuses comes without a place.
    let placed = what
        .split_once(": ")
        .and_then(|(at, _)| at.rsplit_once(':'))
        .is_some_and(|(file, line)| !file.contains(' ') && line.parse::<u32>().is_ok());
    let first = lines
        .first()
        .filter(|_| !placed)
        .and_then(|l| l.strip_prefix("  at "))
        .and_then(|l| l.split(", ").next());
    let at = first.map_or(String::new(), |at| format!("{at}: "));
    let mut out = format!("stopped with an error: {at}{what}");
    for l in lines.iter().filter(|_| !own) {
        out.push('\n');
        out.push_str(l);
    }
    out
}

/// What a report says of an `expect` that failed: its line and both sides,
/// then, for one in a `test fn`, the lines that called it, down to the
/// test's own.
pub fn unexpected(why: &str) -> String {
    let at = why.find("\n  at ").unwrap_or(why.len());
    let (what, came) = why.split_at(at);
    let (lines, _) = passed_through(came.trim_start_matches('\n'));
    let mut out = what.to_string();
    // The first is the `expect`'s own line, which it begins with, but where
    // Luau copied `rivet_expect` into the helper, as Roblox's servers do.
    let itself = what
        .split_once(": ")
        .map(|(at, _)| format!("  at {at},"))
        .unwrap_or_default();
    let named = lines.first().is_some_and(|l| l.starts_with(&itself));
    for l in lines.iter().skip(named as usize) {
        out.push('\n');
        out.push_str(l);
    }
    out
}

/// Every test of the program in the order written, with the outcomes of
/// those that ran: a test on Roblox that did not run says why it runs there.
pub fn merge(
    p: &Program,
    r: &Reach,
    mut off: Vec<Outcome>,
    mut roblox: Option<Vec<Outcome>>,
) -> Vec<Outcome> {
    let mut out = Vec::new();
    for (f, def) in p.fns.iter().enumerate() {
        let Some(name) = &def.test else { continue };
        if p.stories.contains(&(f as FnId)) {
            continue;
        }
        let why = r
            .roblox
            .iter()
            .find(|(g, _)| *g as usize == f)
            .map(|(_, w)| w);
        let ran = match (why, roblox.as_mut()) {
            (None, _) => off
                .iter()
                .position(|o| &o.name == name)
                .map(|i| off.remove(i)),
            (Some(_), Some(list)) => list
                .iter()
                .position(|o| &o.name == name)
                .map(|i| list.remove(i)),
            (Some(_), None) => None,
        };
        out.push(ran.unwrap_or_else(|| Outcome {
            name: name.clone(),
            passed: true,
            detail: format!(
                "runs on Roblox, with --roblox: {}",
                why.map_or("", |w| w.as_str())
            ),
            on_roblox: true,
            skipped: true,
            unchecked: false,
            part: false,
            hides: false,
            said: Vec::new(),
        }));
    }
    out
}

/// What Luau printed, out then errors, with its lines ended by `\n`: Luau on
/// Windows ends them with `\r\n`. An error of the script's ends Luau with 1.
/// Any other end is Luau's own: what it hadn't printed is lost, and a last
/// line says so (`DIED`).
pub fn printed(out: &std::process::Output) -> String {
    let said =
        lf(&String::from_utf8_lossy(&out.stdout)) + &lf(&String::from_utf8_lossy(&out.stderr));
    if out.status.success() || out.status.code() == Some(1) {
        return said;
    }
    #[cfg(unix)]
    let killed = std::os::unix::process::ExitStatusExt::signal(&out.status) == Some(9);
    #[cfg(not(unix))]
    let killed = false;
    let why = if killed {
        ": most often the computer ended it because no memory was left. Run this test by itself"
    } else {
        ""
    };
    format!("{said}\n{DIED}: {}{why}\n", out.status)
}

/// How the line begins that says that the Luau program itself came to an end.
pub const DIED: &str = "Luau itself stopped here";

/// `\r\n` as `\n`.
pub fn lf(text: &str) -> String {
    text.replace("\r\n", "\n")
}

/// Runs each test of a tests' module, each in a Luau of its own so that no
/// test sees what another changed, with Luau's line numbers turned into
/// Rivet's.
pub fn run(module: &crate::luau::Luau, luau: &Path) -> Result<Vec<Outcome>, String> {
    run_counting(module, luau, false).map(|(outcomes, _)| outcomes)
}

/// `run`, given up after the test it is at once `stop` is set.
pub fn run_until(
    module: &crate::luau::Luau,
    luau: &Path,
    stop: &AtomicBool,
) -> Result<Vec<Outcome>, String> {
    run_in(module, luau, false, Some(stop)).map(|(outcomes, _)| outcomes)
}

/// Which Rivet lines the tests ran, by the line map's count of lines: a line
/// ran when any of the Luau written for it did.
pub struct Coverage {
    pub ran: BTreeSet<u32>,
    pub missed: BTreeSet<u32>,
}

/// `run`, and with `coverage` the lines the tests ran, from Luau's own
/// `--coverage` over every test.
pub fn run_counting(
    module: &crate::luau::Luau,
    luau: &Path,
    coverage: bool,
) -> Result<(Vec<Outcome>, Option<Coverage>), String> {
    run_in(module, luau, coverage, None)
}

fn run_in(
    module: &crate::luau::Luau,
    luau: &Path,
    coverage: bool,
    stop: Option<&AtomicBool>,
) -> Result<(Vec<Outcome>, Option<Coverage>), String> {
    let dir = std::env::temp_dir().join(format!(
        "rivet-test-{}-{}",
        std::process::id(),
        RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let file = dir.join("tests.luau");
    for (rel, text) in &module.beside {
        let path = dir.join(rel);
        std::fs::create_dir_all(path.parent().unwrap()).map_err(|e| e.to_string())?;
        std::fs::write(&path, text).map_err(|e| e.to_string())?;
    }
    let result = std::fs::write(&file, uninlined(&module.text))
        .map_err(|e| e.to_string())
        .and_then(|()| run_each(module, luau, &file, coverage.then_some(dir.as_path()), stop));
    let _ = std::fs::remove_dir_all(&dir);
    let (outcomes, hits) = result?;
    Ok((outcomes, hits.map(|h| covered(module, &h))))
}

/// A module as a test runs it here: at Luau's level 2, which a module with an
/// `@native` function always has, a small function is written into the one
/// that calls it, and a stop couldn't name each line it came through.
pub fn uninlined(text: &str) -> String {
    text.replacen("--!optimize 2\n", "--!optimize 1\n", 1)
        .replace("@native local function", "local function")
        .replace("@native function", "function")
}

/// A Luau given by a path made absolute, since its run starts in another
/// folder; a bare name is left to the PATH.
pub fn absolute(luau: &Path) -> std::path::PathBuf {
    if luau.components().count() > 1 {
        std::path::absolute(luau).unwrap_or_else(|_| luau.to_path_buf())
    } else {
        luau.to_path_buf()
    }
}

/// Luau for a game's test, with its memory in pages of 2 MB where Linux's C library can ask for them: a large game's things
/// lie spread over 500 MB, and a test of it takes a fifteenth less time (measured 30 December 2026). Elsewhere the word
/// means nothing.
pub fn luau(path: &Path) -> Command {
    let mut command = Command::new(absolute(path));
    if std::env::var_os("GLIBC_TUNABLES").is_none() {
        command.env("GLIBC_TUNABLES", "glibc.malloc.hugetlb=1");
    }
    command
}

static RUNS: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

/// Each test's outcome, and with a folder to count in, how many times each
/// Luau line ran over all of them.
#[allow(clippy::type_complexity)]
fn run_each(
    module: &crate::luau::Luau,
    luau: &Path,
    file: &Path,
    counting: Option<&Path>,
    stop: Option<&AtomicBool>,
) -> Result<(Vec<Outcome>, Option<HashMap<u32, u64>>), String> {
    // Run from the file's own folder, by its bare name, so Luau names it
    // the same on every system and finds the packages beside it: on Windows
    // a full path comes back with its slashes turned and its folders
    // shortened.
    let here = file.parent().unwrap_or(Path::new("."));
    let chunk = format!(
        "./{}",
        file.file_name().unwrap_or_default().to_string_lossy()
    );
    let luau = &absolute(luau);
    // Lines are counted into one file, so then one test runs at a time.
    let hits = std::sync::Mutex::new(HashMap::new());
    let go = |args: &[String], count: bool| -> Result<String, String> {
        let counting = counting.filter(|_| count);
        let mut hits = counting.map(|dir| (dir, hits.lock().unwrap()));
        let mut command = Command::new(luau);
        command.current_dir(here);
        if hits.is_some() {
            command.arg("--coverage");
        }
        let out = command
            .arg(&chunk)
            .arg("-a")
            .args(args)
            .output()
            .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
        let mut text = printed(&out);
        if let Some((dir, hits)) = &mut hits {
            text = count_lines(&text, dir, None, hits)?;
        }
        Ok(module.map.translate(&text, &chunk))
    };
    let list = go(&[], false)?;
    if let Some(died) = list.lines().find(|l| l.starts_with(DIED)) {
        return Err(died.to_string());
    }
    let names: Vec<&str> = list.lines().collect();
    let outcomes = crate::cores::on_each(names.len(), |i| {
        if stop.is_some_and(|s| s.load(std::sync::atomic::Ordering::Relaxed)) {
            return Err("stopped".into());
        }
        let out = go(&[(i + 1).to_string()], true)?;
        let (printed, result) = match out.rsplit_once("--rivet--\n") {
            Some((p, r)) => (p.to_string(), r.trim_end().to_string()),
            None => (String::new(), format!("error\n{}", out.trim_end())),
        };
        let (passed, unchecked, why) = went(&result);
        let mut detail = why;
        let shows = !passed || WEIGH.load(std::sync::atomic::Ordering::Relaxed);
        let hides = !shows && !printed.trim().is_empty();
        if shows && !printed.is_empty() {
            detail.push_str(if detail.is_empty() {
                "it printed:\n"
            } else {
                "\nit printed:\n"
            });
            detail.push_str(printed.trim_end());
        }
        Ok(Outcome {
            name: names[i].to_string(),
            passed,
            detail,
            on_roblox: false,
            skipped: false,
            unchecked,
            part: false,
            hides,
            said: Vec::new(),
        })
    });
    let outcomes = outcomes.into_iter().collect::<Result<_, String>>()?;
    Ok((outcomes, counting.map(|_| hits.into_inner().unwrap())))
}

impl Coverage {
    /// What two runs counted, as one: a line ran when it did in either.
    pub fn with(mut self, other: Coverage) -> Coverage {
        self.ran.extend(other.ran);
        self.missed.extend(other.missed);
        self.missed.retain(|l| !self.ran.contains(l));
        self
    }
}

/// Luau's counts turned into Rivet lines: the game's own, without its tests,
/// the framework and its packages.
pub fn covered(module: &crate::luau::Luau, hits: &HashMap<u32, u64>) -> Coverage {
    let mut ran = BTreeSet::new();
    let mut seen = BTreeSet::new();
    for (&luau, &n) in hits {
        let Some(&line) = module.map.lines.get(luau as usize - 1) else {
            continue;
        };
        if line == 0 || module.tests.iter().any(|&(a, b)| a <= line && line <= b) {
            continue;
        }
        // The framework's and a package's have tests of their own.
        let place = module.map.place(line);
        let file = place.rsplit_once(':').map_or(place.as_str(), |(f, _)| f);
        if crate::framework::owns(file) || crate::source::package_of(file).is_some() {
            continue;
        }
        seen.insert(line);
        if n > 0 {
            ran.insert(line);
        }
    }
    let missed = seen.difference(&ran).copied().collect();
    Coverage { ran, missed }
}

/// What `rivet test --coverage` adds to the report: how many lines ran, and
/// each line that didn't, with its text.
///
/// ```text
/// coverage: 52 of 55 lines ran
///   rules.rivet:44      return 0
///   orbs.rivet:12-13    if hit.team == .Red {
/// ```
pub fn coverage_report(c: &Coverage, file: &SourceFile, map: &crate::linemap::LineMap) -> String {
    let all = c.ran.len() + c.missed.len();
    let mut out = format!("coverage: {} of {all} lines ran\n", c.ran.len());
    // Lines one after another are one entry, with the first one's text.
    let mut runs: Vec<(u32, u32)> = Vec::new();
    for &l in &c.missed {
        match runs.last_mut() {
            Some((_, last))
                if same_file(map, *last, l)
                    && (*last + 1 == l || only_blank_between(file, *last, l)) =>
            {
                *last = l
            }
            _ => runs.push((l, l)),
        }
    }
    let places: Vec<String> = runs
        .iter()
        .map(|&(a, b)| {
            let first = map.place(a);
            if a == b {
                first
            } else {
                let to = map.place(b);
                format!("{first}-{}", to.rsplit(':').next().unwrap_or(""))
            }
        })
        .collect();
    let width = places.iter().map(String::len).max().unwrap_or(0) + 2;
    for (place, (a, _)) in places.iter().zip(&runs) {
        out.push_str(&format!("  {place:width$}{}\n", file.line_text(*a).trim()));
    }
    out
}

fn same_file(map: &crate::linemap::LineMap, a: u32, b: u32) -> bool {
    let file = |l: u32| map.place(l).rsplit_once(':').map(|(f, _)| f.to_string());
    file(a) == file(b)
}

/// Whether the lines between two are blank or comments, so the two read as one
/// stretch of lines.
fn only_blank_between(file: &SourceFile, a: u32, b: u32) -> bool {
    (a + 1..b).all(|l| {
        let t = file.line_text(l).trim();
        t.is_empty() || t.starts_with("--") || t == "}"
    })
}

/// Adds what a run under Luau's `--coverage` counted, in `coverage.out` in
/// `dir`, to `hits`: of every file it ran, or of the one named, by its name
/// without `.luau`. Gives what it printed without Luau's line about it.
pub fn count_lines(
    text: &str,
    dir: &Path,
    only: Option<&str>,
    hits: &mut HashMap<u32, u64>,
) -> Result<String, String> {
    let report = std::fs::read_to_string(dir.join("coverage.out"))
        .map_err(|e| format!("Luau wrote no coverage ({e})"))?;
    let mut counts = only.is_none();
    for line in report.lines() {
        if let Some(file) = line.strip_prefix("SF:") {
            counts = only.is_none_or(|name| {
                let file = file.rsplit(['/', '\\']).next().unwrap_or(file);
                file.trim_end_matches(".luau") == name
            });
        } else if let Some((l, n)) = line.strip_prefix("DA:").and_then(|l| l.split_once(','))
            && counts
            && let (Ok(l), Ok(n)) = (l.parse::<u32>(), n.parse::<u64>())
        {
            *hits.entry(l).or_default() += n;
        }
    }
    Ok(text
        .lines()
        .filter(|l| !l.starts_with("Coverage dump written to"))
        .map(|l| format!("{l}\n"))
        .collect())
}

/// The report `rivet test` prints:
///
/// ```text
/// ok    a kill gives one point
/// FAIL  the smaller team gets the newcomer
///       rules.rivet:31: expect(pick_team(3, 2) == .Blue)
///         left:  .Red
///         right: .Blue
/// 2 tests: 1 passed, 1 failed
/// ```
pub fn report(outcomes: &[Outcome]) -> String {
    let mut out = String::new();
    for o in outcomes {
        out.push_str(if o.skipped {
            "skip  "
        } else if o.part {
            "part  "
        } else if o.passed {
            "ok    "
        } else {
            "FAIL  "
        });
        out.push_str(&o.name);
        if o.on_roblox && !o.skipped {
            out.push_str(", on Roblox");
        }
        if o.passed && o.unchecked {
            out.push_str(", but it checked nothing");
        }
        out.push('\n');
        for line in o.detail.lines() {
            out.push_str("      ");
            out.push_str(line);
            out.push('\n');
        }
    }
    // A test Roblox's limit kept from running neither passed nor failed.
    let failed = outcomes.iter().filter(|o| !o.passed && !o.skipped).count();
    let skipped = outcomes.iter().filter(|o| o.skipped).count();
    let n = outcomes.len();
    let part = outcomes.iter().filter(|o| o.part).count();
    let mut not_run = String::new();
    if part > 0 {
        not_run.push_str(&format!(", {part} in part"));
    }
    if skipped > 0 {
        not_run.push_str(&format!(", {skipped} on Roblox not run"));
    }
    let unchecked = outcomes.iter().filter(|o| o.passed && o.unchecked).count();
    let empty = if unchecked > 0 {
        format!(" ({unchecked} checked nothing)")
    } else {
        String::new()
    };
    out.push_str(&format!(
        "{n} test{}: {} passed{empty}, {failed} failed{not_run}\n",
        if n == 1 { "" } else { "s" },
        n - failed - skipped - part
    ));
    out
}

/// How many tests printed something that the report leaves out, and what
/// shows it; empty when none did.
pub fn hidden(outcomes: &[Outcome]) -> String {
    match outcomes.iter().filter(|o| o.hides).count() {
        0 => String::new(),
        1 => "1 test printed something: --verbose shows it\n".to_string(),
        n => format!("{n} tests printed something: --verbose shows it\n"),
    }
}

/// The Roblox a run on Roblox met: the server's build, as `version()` gives
/// it, and each of the place's switches for a change Roblox rolls out, as
/// `PlaceSettings:GetActiveRollouts()` names them and `GetRolloutState`
/// gives each, its enum's name taken off: `("SignalBehavior", "Deferred")`.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Server {
    pub version: String,
    pub switches: Vec<(String, String)>,
    /// What Roblox said each asset id asked about is (`assets_head`): the
    /// name of its `Enum.AssetType`, `none` when Roblox doesn't have it, or
    /// `error` and what went wrong.
    pub assets: Vec<(u64, String)>,
}

/// `report`, its last line naming the Roblox the tests on it ran on:
/// `12 tests: 12 passed, 0 failed, 7 on Roblox 0.751.0.7511587`; with
/// `turned_on`, how `--next` or `--switches` set the place's switches, and with
/// `verbose`, each of the place's switches a line after it.
pub fn report_on(
    outcomes: &[Outcome],
    server: Option<&Server>,
    turned_on: Option<&str>,
    verbose: bool,
) -> String {
    let mut out = report(outcomes);
    let Some(server) = server else {
        return out;
    };
    let ran = outcomes
        .iter()
        .filter(|o| o.on_roblox && !o.skipped)
        .count();
    out.pop();
    out.push_str(&format!(", {ran} on Roblox {}", server.version));
    if let Some(how) = turned_on {
        out.push_str(&format!(" {how}"));
    }
    out.push('\n');
    if verbose {
        out.push_str("the place's switches, as the server read them:\n");
        for (name, value) in &server.switches {
            out.push_str(&format!("  {name} = {value}\n"));
        }
    }
    out
}

/// Takes what the driver says first of its server (`driver.luau`) out of what
/// it printed, and reads it: the server's build, each of the place's
/// switches, and what Roblox said of each asset id.
pub fn take_server(printed: &str) -> (String, Option<Server>) {
    let mut rest = String::new();
    let mut server: Option<Server> = None;
    for line in printed.lines() {
        if let Some(v) = line.strip_prefix("--rivet-roblox-- ") {
            server.get_or_insert_with(Server::default).version = v.trim().to_string();
        } else if let Some(s) = line.strip_prefix("--rivet-switch-- ") {
            let (name, value) = s.split_once(' ').unwrap_or((s, ""));
            let value = value.trim();
            let value = value.rsplit('.').next().unwrap_or(value);
            server
                .get_or_insert_with(Server::default)
                .switches
                .push((name.to_string(), value.to_string()));
        } else if let Some(a) = line.strip_prefix("--rivet-asset-- ") {
            let (id, said) = a.split_once(' ').unwrap_or((a, ""));
            if let Ok(id) = id.parse() {
                server
                    .get_or_insert_with(Server::default)
                    .assets
                    .push((id, said.trim().to_string()));
            }
        } else {
            rest.push_str(line);
            rest.push('\n');
        }
    }
    (rest, server)
}

/// An id an asset struct names, as `rivet test --roblox` asks Roblox about
/// it: `Look.coin`, its field, the id, and the field's kind.
#[derive(Clone, Debug, PartialEq)]
pub struct AssetId {
    pub name: String,
    pub field: String,
    pub id: u64,
    pub kind: &'static str,
}

/// Each id on Roblox the program's asset structs name, by `@id` or by
/// `@file` from `assets.lock`, in the order written. Roblox's own files
/// (`rbxasset://`) and files not yet uploaded have none.
pub fn asset_ids(program: &Program) -> Vec<AssetId> {
    let mut out = Vec::new();
    for d in &program.assets {
        let name = &program.structs[d.sid as usize].name;
        for item in &d.items {
            let Some(id) = item
                .id
                .strip_prefix("rbxassetid://")
                .and_then(|n| n.split('&').next()?.parse().ok())
            else {
                continue;
            };
            out.push(AssetId {
                name: format!("{name}.{}", item.name),
                field: item.name.clone(),
                id,
                kind: if item.image {
                    "Image"
                } else if item.model {
                    "Model"
                } else if item.sound {
                    "Sound"
                } else {
                    "Animation"
                },
            });
        }
    }
    out
}

/// The Luau, on one line, that asks `MarketplaceService:GetProductInfo`
/// about each id, 8 at a time, and prints a line for each that
/// `take_server` reads: `--rivet-asset-- 522635514 Animation`. A request
/// Roblox refuses for too many is asked again, up to 4 times; it waits a
/// minute at most. On the test place in 2026-12, each took 33 to 50 ms in
/// the middle, 2 s at worst (research/assets.md).
pub fn assets_head(ids: &[u64]) -> String {
    if ids.is_empty() {
        return String::new();
    }
    let mut seen = BTreeSet::new();
    let list: Vec<String> = ids
        .iter()
        .filter(|id| seen.insert(**id))
        .map(|id| id.to_string())
        .collect();
    format!(
        "do local m, kinds, ids, k, left = game:GetService(\"MarketplaceService\"), {{}}, {{{}}}, 0, 0; \
         for _, e in Enum.AssetType:GetEnumItems() do kinds[e.Value] = e.Name end; \
         local function ask() while true do k += 1; local id = ids[k]; if id == nil then break end; local said; \
         for try = 1, 4 do local ok, info = pcall(m.GetProductInfo, m, id, Enum.InfoType.Asset); \
         if ok then said = kinds[info.AssetTypeId] or `type {{info.AssetTypeId}}`; break end; \
         local why = (string.gsub(tostring(info), \"%s+\", \" \")); \
         if string.find(why, \"HTTP 404\") or string.find(why, \"not a valid assetId\") then said = \"none\"; break end; \
         said = `error {{why}}`; task.wait(try) end; \
         print(`--rivet-asset-- {{id}} {{said}}`) end; left -= 1 end; \
         for _ = 1, math.min(8, #ids) do left += 1; task.spawn(ask) end; \
         local t = os.clock(); while left > 0 and os.clock() - t < 60 do task.wait() end end; ",
        list.join(", ")
    )
}

/// Runs `assets_head` alone on a server, for a program none of whose tests
/// runs on Roblox: the server it met, with the answers.
pub fn ask_assets(ids: &[u64], place: (u64, u64)) -> Result<Option<Server>, String> {
    let pool = Pool::new(Vec::new());
    let mut run = Together::new(None, &pool, place, None, ids);
    run.go().map_err(crate::cloud::Fail::text)?;
    Ok(run.server)
}

/// How the asset ids went on Roblox: one outcome, failed with a line for
/// each id Roblox doesn't have, or has as another kind than its field's.
pub fn asset_outcome(ids: &[AssetId], said: &[(u64, String)]) -> Outcome {
    let mut wrong = Vec::new();
    for a in ids {
        let Some((_, is)) = said.iter().find(|(id, _)| *id == a.id) else {
            wrong.push(format!(
                "Roblox didn't answer about `{}`, asset {}",
                a.name, a.id
            ));
            continue;
        };
        let want = match a.kind {
            "Sound" => "Audio",
            k => k,
        };
        if is == want {
            continue;
        }
        if is == "none" {
            wrong.push(format!(
                "`{}` is asset {}, which Roblox doesn't have",
                a.name, a.id
            ));
        } else if let Some(why) = is.strip_prefix("error") {
            wrong.push(format!(
                "Roblox didn't answer about `{}`, asset {}: {}",
                a.name,
                a.id,
                why.trim()
            ));
        } else {
            let is = if is == "Audio" { "Sound" } else { is.as_str() };
            let an = if is.starts_with(['A', 'E', 'I', 'O', 'U']) {
                "an"
            } else {
                "a"
            };
            let mut line = format!(
                "`{}` is asset {}, {an} {is}, but `{}` is {} {}",
                a.name,
                a.id,
                a.field,
                if a.kind == "Sound" { "a" } else { "an" },
                a.kind
            );
            if is == "Decal" && a.kind == "Image" {
                line.push_str(
                    ": a decal holds its image under another id, which a script must use",
                );
            }
            wrong.push(line);
        }
    }
    let n = ids.len();
    Outcome {
        name: format!(
            "{} asset id{}, each one Roblox has, of its field's kind",
            n,
            if n == 1 { "" } else { "s" }
        ),
        passed: wrong.is_empty(),
        detail: wrong.join("\n"),
        on_roblox: true,
        skipped: false,
        unchecked: false,
        part: false,
        hides: false,
        said: Vec::new(),
    }
}

/// The test place's game and place: `$RIVET_UNIVERSE_ID` and
/// `$RIVET_PLACE_ID`, or `tools/roblox-test-place.json` in the folder given
/// or one above it.
pub fn test_place(from: &Path) -> Result<(u64, u64), String> {
    if let (Ok(u), Ok(p)) = (
        std::env::var("RIVET_UNIVERSE_ID"),
        std::env::var("RIVET_PLACE_ID"),
    ) && let (Ok(u), Ok(p)) = (u.trim().parse(), p.trim().parse())
    {
        return Ok((u, p));
    }
    let start = from.canonicalize().unwrap_or_else(|_| from.to_path_buf());
    for dir in start.ancestors() {
        let path = dir.join("tools").join("roblox-test-place.json");
        if let Ok(text) = std::fs::read_to_string(&path) {
            let json =
                crate::json::Json::parse(&text).map_err(|e| format!("{}: {e}", path.display()))?;
            let u = crate::cloud::number(json.get("universe"));
            let p = crate::cloud::number(json.get("place"));
            if let (Some(u), Some(p)) = (u, p) {
                return Ok((u, p));
            }
            return Err(format!("{} names no universe and place", path.display()));
        }
    }
    Err(
        "no test place: set $RIVET_UNIVERSE_ID and $RIVET_PLACE_ID, or write \
         tools/roblox-test-place.json as {\"universe\": ..., \"place\": ...}"
            .into(),
    )
}

/// The place `rivet test --roblox --next` saves its versions to, so the test
/// place's history stays as it is: `$RIVET_SCRATCH_PLACE_ID`, or `scratch`
/// in `tools/roblox-test-place.json` in the folder given or one above it.
pub fn scratch_place(from: &Path) -> Option<u64> {
    if let Ok(p) = std::env::var("RIVET_SCRATCH_PLACE_ID") {
        return p.trim().parse().ok();
    }
    let start = from.canonicalize().unwrap_or_else(|_| from.to_path_buf());
    start.ancestors().find_map(|dir| {
        let text =
            std::fs::read_to_string(dir.join("tools").join("roblox-test-place.json")).ok()?;
        crate::cloud::number(crate::json::Json::parse(&text).ok()?.get("scratch"))
    })
}

/// The longest a test on Roblox may run, in seconds.
const ROBLOX_LIMIT: u32 = 240;

/// The order tests on Roblox run in: as given, or for checking that none
/// needs another by `$RIVET_ORDER` shuffled by a number, or `alone`, each on
/// a server of its own.
fn ordered(picks: &[usize]) -> (Vec<usize>, bool) {
    let mut order = picks.to_vec();
    let asked = std::env::var("RIVET_ORDER").unwrap_or_default();
    if let Ok(seed) = asked.trim().parse::<u64>() {
        // Fisher and Yates's shuffle over a small linear generator.
        let mut x = seed.wrapping_mul(0x9E37_79B9_7F4A_7C15) | 1;
        for i in (1..order.len()).rev() {
            x = x
                .wrapping_mul(6_364_136_223_846_793_005)
                .wrapping_add(1_442_695_040_888_963_407);
            order.swap(i, ((x >> 33) % (i as u64 + 1)) as usize);
        }
    }
    (order, asked.trim() == "alone")
}

/// The end of the task that puts the driver on a server. It reads the place's
/// switches for the driver, since `PlaceSettings` is nil to a Script.
const PUT_DRIVER: &str = r#"local switches = Instance.new("StringValue")
switches.Name = "Switches"
pcall(function()
	local s = game:GetService("PlaceSettings")
	local lines = {}
	for _, n in s:GetActiveRollouts() do
		table.insert(lines, `--rivet-switch-- {n} {tostring(s:GetRolloutState(n))}`)
	end
	switches.Value = table.concat(lines, "\n")
end)
switches.Parent = driver
driver.Parent = game:GetService("ServerStorage")
return true
"#;

/// The tests as the driver reads them: their numbers, from 1.
fn pick_list(order: &[usize]) -> String {
    let picks: Vec<String> = order.iter().map(|i| (i + 1).to_string()).collect();
    picks.join(" ")
}

/// The Luau that puts the driver on a server: the driver's Script, with the
/// tests' Script in it, and in that the game's packages and what it keeps of
/// its place, sent as models in base64, whose Scripts may be of any length.
fn install_script(
    module: Option<&crate::luau::Luau>,
    order: &[usize],
    last: bool,
    careful: bool,
    assets: &[u64],
) -> Result<String, String> {
    use crate::place::{Dom, Instance, Value};
    let driver = include_str!("driver.luau")
        .replace("RIVET_PICKS", &pick_list(order))
        .replace("RIVET_LAST", if last { "true" } else { "false" })
        .replace("RIVET_CAREFUL", if careful { "true" } else { "false" })
        .replace("RIVET_PROPERTIES", &service_properties())
        .replace("-- RIVET_ASSETS", &assets_head(assets))
        .replace("RIVET_LIMIT", &ROBLOX_LIMIT.to_string());
    let mut dom = Dom::default();
    let mut script = |name: &str, context: u32, source: String, parent: Option<usize>| {
        let mut s = Instance::new("Script", name);
        s.set("RunContext", Value::Enum(context));
        s.set("Source", Value::String(source.into_bytes()));
        dom.add(s, parent)
    };
    // `RunContext.Server` runs in ServerStorage; the test's own, `Legacy`,
    // waits there until its copy is put in ServerScriptService.
    let root = script("RivetDriver", 1, driver, None);
    let text = module.map_or(String::new(), |m| task_script(m, true));
    script("RivetTest", 0, text, Some(root));
    let mut out = format!(
        "local function model(text) return game:GetService(\"SerializationService\"):DeserializeInstancesAsync(\
         game:GetService(\"EncodingService\"):Base64Decode(buffer.fromstring(text)))[1] end\n\
         local driver = model(\"{}\")\n",
        crate::sync::base64(&dom.write()?)
    );
    if let Some(m) = module.filter(|m| m.packages.is_some() || !m.kept.is_empty()) {
        out.push_str(&format!(
            "model(\"{}\").Parent = driver.RivetTest\n",
            crate::sync::base64(&crate::project::input_model(m.packages.as_ref(), &m.kept)?)
        ));
    }
    out.push_str(PUT_DRIVER);
    Ok(out)
}

/// For each service a test may leave changed, and each Instance of the place
/// Roblox makes itself, the properties a script can set, as a Luau table.
fn service_properties() -> String {
    const LOOKED_AFTER: &[&str] = &[
        "Workspace",
        "Terrain",
        "Camera",
        "Lighting",
        "Players",
        "ReplicatedFirst",
        "ReplicatedStorage",
        "ServerScriptService",
        "ServerStorage",
        "SoundService",
        "StarterGui",
        "StarterPack",
        "StarterPlayer",
        "StarterPlayerScripts",
        "StarterCharacterScripts",
        "Teams",
        "TextChatService",
        "ChatWindowConfiguration",
        "ChatInputBarConfiguration",
        "BubbleChatConfiguration",
        "ChannelTabsConfiguration",
        "MaterialService",
        "LocalizationService",
        "ProximityPromptService",
        "HttpService",
    ];
    let api = crate::roblox::base();
    let mut out = String::from("{");
    for name in LOOKED_AFTER {
        let Some(class) = api.class(name) else {
            continue;
        };
        let mut props: Vec<&str> = api
            .member_names(class)
            .into_iter()
            .filter(|p| !matches!(*p, "Parent" | "Name" | "Archivable"))
            .filter(|p| {
                matches!(
                    api.member(class, p),
                    Some((
                        _,
                        crate::roblox::Member::Prop {
                            readonly: false,
                            ..
                        }
                    ))
                )
            })
            .collect();
        props.sort_unstable();
        props.dedup();
        let list: Vec<String> = props.iter().map(|p| format!("\"{p}\"")).collect();
        out.push_str(&format!(" {name} = {{ {} }},", list.join(", ")));
    }
    out.push_str(" }");
    out
}

/// The task that waits for the driver: until it is done or out of tests, for
/// some seconds, or when eager until one more result is in. It says how many
/// Rivet has and which tests the server has to run, and gives how the driver ended, empty while it runs, then each result past
/// those.
const ASK: &str = r#"local driver = game:GetService("ServerStorage"):FindFirstChild("RivetDriver")
local over = driver and driver:WaitForChild("Over", 10)
if over == nil then
	error("Rivet's driver did not start", 0)
end
driver:SetAttribute("have", RIVET_HAVE)
if driver.Picks.Value ~= "RIVET_PICKS" then
	driver.Picks.Value = "RIVET_PICKS"
	driver:SetAttribute("idle", false)
end
driver:SetAttribute("last", RIVET_LAST)
local asked = os.clock()
while over.Value == "" and os.clock() - asked < RIVET_WAIT
	and (RIVET_LAST or not driver:GetAttribute("idle"))
	and not (RIVET_EAGER and driver:GetAttribute("results") > RIVET_HAVE) do
	task.wait()
end
local out = { over.Value }
for i = RIVET_HAVE + 1, driver:GetAttribute("results") do
	table.insert(out, driver[tostring(i)].Value)
end
return table.unpack(out)
"#;

/// The tests no server has yet, which each server takes some of as it goes:
/// a long game's tests run on several at once.
struct Pool {
    left: std::sync::Mutex<std::collections::VecDeque<usize>>,
    /// How many servers take from it.
    servers: std::sync::atomic::AtomicUsize,
    /// How many tests there are, and how many results are in.
    all: usize,
    done: std::sync::atomic::AtomicUsize,
    /// Whether it was said that the place has no server free to help.
    told: AtomicBool,
}

impl Pool {
    fn new(order: Vec<usize>) -> Self {
        Pool {
            all: order.len(),
            left: std::sync::Mutex::new(order.into()),
            servers: 1.into(),
            done: 0.into(),
            told: false.into(),
        }
    }

    fn len(&self) -> usize {
        self.left.lock().unwrap().len()
    }

    /// The next tests for one server: half its share of those left, so that
    /// the servers end near one another whatever each test lasts. A few
    /// tests go to the first whole.
    fn take(&self) -> Vec<usize> {
        let servers = self.servers.load(std::sync::atomic::Ordering::Relaxed);
        let mut left = self.left.lock().unwrap();
        let n = if self.all <= FEW {
            left.len()
        } else {
            left.len().div_ceil(2 * servers.max(1))
        };
        left.drain(..n).collect()
    }

    fn give_back(&self, tests: &mut Vec<usize>) {
        let mut left = self.left.lock().unwrap();
        for test in tests.drain(..).rev() {
            left.push_front(test);
        }
    }
}

/// How many more servers than one a game's tests may run on: a place holds
/// five, for every run at once. Who finds none free waits, and one of these
/// ends as soon as no test is left for it.
const HELPERS: usize = 4;

/// So many tests run on one server, however long they take.
const FEW: usize = 4;

/// How long a game's tests run on one server before others help it.
const ALONE_FOR: std::time::Duration = std::time::Duration::from_secs(15);

/// Tests run one after another on a running server of the test place
/// (`servers.rs`, `driver.luau`), with another server only where one died, or
/// where a test left what can't be put back.
struct Together<'a> {
    module: Option<&'a crate::luau::Luau>,
    pool: &'a Pool,
    /// The tests this server took and has yet to run, in order.
    left: Vec<usize>,
    /// Those that need a new server's data stores.
    again: Vec<usize>,
    alone: bool,
    place: (u64, u64),
    version: Option<u64>,
    /// The asset ids still to ask Roblox about.
    assets: &'a [u64],
    /// Whether a server has yet to say what it is.
    fresh: bool,
    /// Whether it only helps the first: it doesn't wait for a server when
    /// the place has none free.
    helps: bool,
    server: Option<Server>,
    /// What each test that ran said, by its number.
    said: HashMap<usize, String>,
    /// How many seconds each lasted, in the order they ran.
    lasted: Vec<(usize, String)>,
    servers: usize,
}

/// How a server's part of the tests ended.
enum Part {
    Done,
    /// What a test left that can't be put back.
    Unclean(String),
    /// The server died, after how many of its results were in.
    Died(usize),
}

impl<'a> Together<'a> {
    fn new(
        module: Option<&'a crate::luau::Luau>,
        pool: &'a Pool,
        place: (u64, u64),
        version: Option<u64>,
        assets: &'a [u64],
    ) -> Self {
        Together {
            module,
            pool,
            left: Vec::new(),
            again: Vec::new(),
            alone: false,
            place,
            version,
            assets,
            fresh: true,
            helps: false,
            server: None,
            said: HashMap::new(),
            lasted: Vec::new(),
            servers: 0,
        }
    }

    /// Runs every test left. When it stops early, what is in `said` stays.
    fn go(&mut self) -> Result<(), crate::cloud::Fail> {
        let mut careful = false;
        let mut deaths = 0;
        loop {
            if self.left.is_empty() {
                self.left = self.pool.take();
            }
            if self.left.is_empty() {
                self.left = std::mem::take(&mut self.again);
            }
            if self.left.is_empty() && !self.fresh {
                break;
            }
            let n = if self.alone { 1 } else { self.left.len() };
            let part: Vec<usize> = self.left.iter().take(n).copied().collect();
            match self.on_one_server(&part, careful)? {
                Part::Done => {}
                Part::Unclean(what) => {
                    eprintln!("the tests left go on a new server: {what}");
                }
                // The server died in one of the tests whose results aren't
                // in. The next server starts a test only once the one before
                // is in, so when it dies too, the first left is the one.
                Part::Died(got) => {
                    if careful && got > 0 {
                        let test = self.left.remove(0);
                        self.is_in(
                            test,
                            "--rivet--\nerror\nRoblox's server stopped while this test ran, \
                             as one does that runs out of memory"
                                .to_string(),
                        );
                        careful = false;
                        continue;
                    }
                    deaths += 1;
                    if deaths > 3 + self.said.len() {
                        return Err("Roblox's servers stopped before a test began".into());
                    }
                    eprintln!("Roblox's server stopped in a test: the tests left go on a new one");
                    careful = true;
                }
            }
        }
        Ok(())
    }

    fn on_one_server(&mut self, part: &[usize], careful: bool) -> Result<Part, crate::cloud::Fail> {
        use crate::servers::{Done, GameServer};
        // What the server has to run, which grows as it takes more.
        let mut given = part.to_vec();
        let mut last = careful || self.alone || self.pool.len() == 0;
        let script = install_script(self.module, part, last, careful, self.assets)?;
        let server = GameServer::start(self.place, self.version, !self.helps)?;
        self.servers += 1;
        match server.run(&script, 1, 30)? {
            Done::Gave(_) => {}
            Done::Failed(why) => {
                return Err(format!("the tests could not be put on Roblox's server: {why}").into());
            }
            Done::Dead => return Ok(Part::Died(0)),
        }
        let began = std::time::Instant::now();
        let mut have = 0;
        let mut stops = 0;
        // Asked again after 2 seconds, then 4, up to 20: each question costs
        // two requests of the 45 a minute every run shares.
        let mut wait = 2;
        loop {
            let ask = ASK
                .replace("RIVET_HAVE", &have.to_string())
                .replace("RIVET_PICKS", &pick_list(&given))
                .replace("RIVET_LAST", if last { "true" } else { "false" })
                .replace("RIVET_WAIT", &wait.to_string())
                .replace("RIVET_EAGER", if careful { "true" } else { "false" });
            let gave = match server.run(&ask, if careful { 2 } else { wait + 1 }, wait)? {
                Done::Gave(gave) => gave,
                // A test that never waits stops every task with it, until
                // Roblox stops the test.
                Done::Failed(why) if why.contains("allowed execution time") && stops < 10 => {
                    stops += 1;
                    std::thread::sleep(std::time::Duration::from_secs(3));
                    continue;
                }
                Done::Failed(why) => return Err(format!("on Roblox's server, {why}").into()),
                Done::Dead => return Ok(Part::Died(have)),
            };
            // Each value comes as the JSON of itself, in a string.
            let mut gave = gave.iter().map(|v| {
                let text = v.str().unwrap_or("");
                match crate::json::Json::parse(text) {
                    Ok(j) if j.str().is_some() => j.str().unwrap_or("").to_string(),
                    _ => text.to_string(),
                }
            });
            let how = gave.next().unwrap_or_default();
            for text in gave {
                have += 1;
                let (n, text) = text.split_once('\n').unwrap_or((&text, ""));
                let (n, lasted) = n.split_once(' ').unwrap_or((n, ""));
                match n.parse::<usize>() {
                    Ok(0) => self.head(text),
                    // It needs a new server's data stores: last, so that the
                    // others need no server but this one.
                    Ok(n) if text.trim() == "--rivet-again--" => {
                        self.left.retain(|&i| i != n - 1);
                        self.again.push(n - 1);
                        eprintln!(
                            "one test runs again on a new server: it asks the data stores for \
                             more than one that ran others may"
                        );
                    }
                    Ok(n) => {
                        self.left.retain(|&i| i != n - 1);
                        self.is_in(n - 1, text.to_string());
                        self.lasted.push((n - 1, lasted.to_string()));
                    }
                    Err(_) => return Err(format!("Rivet's driver gave {n:?}").into()),
                }
            }
            if let Some(what) = how.strip_prefix("unclean ") {
                return Ok(Part::Unclean(what.to_string()));
            } else if !how.is_empty() {
                return Ok(Part::Done);
            }
            // With one test to go, the next are at hand before it ends; near
            // the end a server takes them only once it has none, so that none
            // waits behind a long one while another server is free.
            let servers = self.pool.servers.load(std::sync::atomic::Ordering::Relaxed);
            let early = usize::from(self.pool.len() > 2 * servers);
            if !last && self.left.len() <= early {
                let more = self.pool.take();
                last = more.is_empty();
                given.extend(&more);
                self.left.extend(more);
                wait = 2;
                continue;
            }
            if wait == 20 && !self.helps {
                eprintln!(
                    "{} of {} tests on Roblox are in, after {} s{}",
                    self.pool.done.load(std::sync::atomic::Ordering::Relaxed),
                    self.pool.all,
                    began.elapsed().as_secs(),
                    if servers > 1 {
                        format!(", on {servers} servers")
                    } else {
                        String::new()
                    }
                );
            }
            wait = if careful { 5 } else { (wait * 2).min(20) };
        }
    }

    fn is_in(&mut self, test: usize, said: String) {
        self.said.insert(test, said);
        self.pool
            .done
            .fetch_add(1, std::sync::atomic::Ordering::Relaxed);
    }

    /// Runs tests on one more server, once the first has gone on for a while
    /// and some are left. What it doesn't get to goes back.
    fn help(mut self, over: &std::sync::atomic::AtomicBool) -> Self {
        use std::sync::atomic::Ordering::Relaxed;
        (self.fresh, self.helps) = (false, true);
        loop {
            // The place may have no server free now, and one a little later.
            let began = std::time::Instant::now();
            while began.elapsed() < ALONE_FOR {
                if over.load(Relaxed) || self.pool.len() == 0 {
                    return self;
                }
                std::thread::sleep(std::time::Duration::from_millis(200));
            }
            self.pool.servers.fetch_add(1, Relaxed);
            let went = self.go();
            self.pool.servers.fetch_sub(1, Relaxed);
            self.left.append(&mut self.again);
            self.pool.give_back(&mut self.left);
            match went {
                Err(crate::cloud::Fail::Busy(why)) => {
                    if !self.pool.told.swap(true, Relaxed) {
                        eprintln!("no more servers yet to share the tests: {why}");
                    }
                }
                Err(why) => {
                    eprintln!("a server that helped stopped: {}", why.text());
                    return self;
                }
                Ok(()) => return self,
            }
        }
    }

    /// Reads what a server says of itself before its first test.
    fn head(&mut self, text: &str) {
        let (rest, server) = take_server(text);
        if self.fresh {
            self.server = server;
            self.fresh = false;
            self.assets = &[];
            for name in rest
                .lines()
                .filter_map(|l| l.strip_prefix("--rivet-place-script-- "))
            {
                eprintln!("the test place's own Script {name} was stopped before the tests");
            }
        }
    }
}

/// Runs the tests numbered in `picks` on Roblox, one after another on one
/// running server of the test place, on its saved `version` when one is
/// named, else its latest; gives their outcomes in the order of `picks`, and
/// the Roblox they met. Nothing is saved to the place, and the data stores
/// keep nothing. The server is asked about `assets` too (`assets_head`). When
/// Roblox's limit holds for too long, the tests that have not run say so, and
/// the results that are in stay.
pub fn run_picked(
    module: &crate::luau::Luau,
    names: &[String],
    picks: &[usize],
    place: (u64, u64),
    version: Option<u64>,
    assets: &[u64],
) -> Result<(Vec<Outcome>, Option<Server>), String> {
    if picks.is_empty() {
        return Ok((Vec::new(), None));
    }
    let (mut order, alone) = ordered(picks);
    let on_roblox: Vec<String> = names.iter().map(|n| format!("{n}, on Roblox")).collect();
    if std::env::var_os("RIVET_ORDER").is_none() {
        crate::cores::longest_first(&mut order, |i| &on_roblox[i]);
    }
    let pool = Pool::new(order);
    let mut run = Together::new(Some(module), &pool, place, version, assets);
    run.alone = alone;
    let over = AtomicBool::new(false);
    let went = std::thread::scope(|s| {
        let helpers: Vec<_> = (0..if alone { 0 } else { HELPERS })
            .map(|_| {
                let helper = Together::new(Some(module), &pool, place, version, &[]);
                s.spawn(|| helper.help(&over))
            })
            .collect();
        let went = run.go();
        over.store(true, std::sync::atomic::Ordering::Relaxed);
        for h in helpers {
            let h = h.join().expect("a server's thread doesn't panic");
            run.said.extend(h.said);
            run.lasted.extend(h.lasted);
            run.servers += h.servers;
        }
        // What a helper could not get to.
        went.and_then(|()| run.go())
    });
    for (i, lasted) in &run.lasted {
        if let Ok(seconds) = lasted.trim().parse::<f64>() {
            crate::cores::lasted(&on_roblox[*i], (seconds * 1000.) as u128);
        }
    }
    let stopped = match went {
        Ok(()) => String::new(),
        Err(crate::cloud::Fail::Other(why)) if run.said.is_empty() => return Err(why),
        Err(why) => why.text(),
    };
    let outcomes = picks
        .iter()
        .map(|&i| match run.said.get(&i) {
            Some(said) => outcome(module, &names[i], said),
            None => Outcome {
                name: names[i].clone(),
                passed: false,
                detail: format!("not run: {stopped}"),
                on_roblox: true,
                skipped: true,
                unchecked: false,
                part: false,
                hides: false,
                said: Vec::new(),
            },
        })
        .collect();
    if WEIGH.load(std::sync::atomic::Ordering::Relaxed) {
        let n = run.servers;
        eprintln!(
            "on {n} server{} of Roblox's, in this order:",
            if n == 1 { "" } else { "s" }
        );
        for (i, lasted) in &run.lasted {
            eprintln!("  {lasted:>6} s  {}", names[*i]);
        }
    }
    Ok((outcomes, run.server))
}

/// Set by `rivet test --verbose`: each test that reaches Roblox weighs what
/// the server sent each player, and every test's printed lines are shown.
pub static WEIGH: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

/// `game` where the program hands it on or compares it, as Roblox's own: `part.IsDescendantOf(game)`. What is asked of it,
/// `game:GetService(…)`, stays the test's, whose services hold the test's players (`runtime::PLAY`).
fn real_game(text: &str) -> String {
    let word = |c: char| c.is_ascii_alphanumeric() || c == '_';
    let mut out = String::with_capacity(text.len());
    let mut rest = text;
    while let Some(first) = rest.chars().next() {
        // A text, a comment or a word as one piece.
        let piece = match first {
            '"' | '\'' | '`' => {
                let mut end = None;
                let mut chars = rest.char_indices().skip(1);
                while let Some((at, c)) = chars.next() {
                    match c {
                        '\\' => {
                            chars.next();
                        }
                        c if c == first => {
                            end = Some(at + 1);
                            break;
                        }
                        _ => {}
                    }
                }
                end.unwrap_or(rest.len())
            }
            '-' if rest.starts_with("--") => rest.find('\n').unwrap_or(rest.len()),
            c if word(c) => rest.find(|c| !word(c)).unwrap_or(rest.len()),
            c => c.len_utf8(),
        };
        let (now, after) = rest.split_at(piece);
        let asked = after.trim_start_matches(' ').chars().next();
        let before = out.trim_end();
        let field =
            before.ends_with(['.', ':']) && !before.ends_with("..") || after.starts_with(" = ");
        if now == "game" && !field && !matches!(asked, Some('.' | ':' | '[')) {
            out.push_str("rivet_play.game");
        } else {
            out.push_str(now);
        }
        rest = after;
    }
    out
}

/// The Luau a task runs for any test: the game's module as the body of
/// a function, its first line on the same line as the function's head so
/// its line numbers stay, then the stand-in server and the runner.
/// On Roblox it is a Script that is told which test by its attribute
/// `rivet_pick` (`driver.luau`), and holds the game's packages; on the
/// stand-in server, `S.pick` says which, and the packages are the tests'
/// copy beside the task (`standin.rs`).
pub fn task_script(module: &crate::luau::Luau, on_roblox: bool) -> String {
    let body = module
        .text
        .strip_suffix("return nil\n")
        .unwrap_or(&module.text);
    let body = &top::loops_apart(body);
    let kept = !module.kept.is_empty();
    let (mut head, body) = match &module.packages {
        _ if on_roblox && (module.packages.is_some() || kept) => (
            "local rivet_input = script:WaitForChild(\"Rivet\"); local rivet_packages = rivet_input:FindFirstChild(\"Packages\"); ".to_string(),
            body.replace("script.Parent.Packages", "rivet_packages"),
        ),
        Some(_) if !on_roblox => (String::new(), stand_in_requires(body)),
        _ => (String::new(), body.to_string()),
    };
    let body = if on_roblox { real_game(&body) } else { body };
    if kept {
        let from = if on_roblox {
            "rivet_input.Kept"
        } else {
            "rivet_kept(rivet_s)"
        };
        head.push_str(&PUT_KEPT.replace("KEPT", from));
        if on_roblox {
            head.push_str(&service_settings(&module.kept));
        }
    }
    let (started, pick, play) = if on_roblox {
        (
            "script:SetAttribute(\"rivet_started\", true); ",
            "script:GetAttribute(\"rivet_pick\")".to_string(),
            crate::runtime::PLAY
                .strip_suffix("return nil")
                .map(|p| format!("{p}script:SetAttribute(\"rivet_done\", true)"))
                .map(|p| {
                    p.replacen(
                        "while rivet_result == nil and",
                        "while script:GetAttribute(\"rivet_stop\") == nil and rivet_result == nil and",
                        1,
                    )
                }),
        )
    } else {
        ("", "rivet_s.pick".to_string(), None)
    };
    format!(
        "{started}{head}local rivet_program = function(game, Instance, InstanceHandle, rivet_play) {body}end\n{}\n{}\n",
        crate::runtime::WHERE,
        play.as_deref()
            .unwrap_or(crate::runtime::PLAY)
            .replace(
                "RIVET_STORES",
                if on_roblox {
                    crate::runtime::OWN_STORES
                } else {
                    "rivet_s.stores"
                }
            )
            .replace(
                "RIVET_HERE",
                if on_roblox {
                    "nil"
                } else {
                    "rivet_s.people(debug.info(1, \"sl\"))"
                }
            )
            .replace("RIVET_PICK", &pick)
            .replace("RIVET_LIMIT", &ROBLOX_LIMIT.to_string())
            .replace(
                "RIVET_WEIGH",
                if WEIGH.load(std::sync::atomic::Ordering::Relaxed) {
                    "true"
                } else {
                    "false"
                },
            )
    )
}

/// The settings of a service the game keeps, `place/Players.rbxmx`, set as
/// the task starts, on its first line: each a script can set, and leaves the
/// task with what Roblox doesn't let it. A value of many parts, such as a
/// `ColorSequence`, is left out.
fn service_settings(kept: &[crate::project::Kept]) -> String {
    use crate::place::Value;
    let api = crate::roblox::base_for(true);
    let mut out = String::new();
    for k in kept.iter().filter(|k| k.path.len() == 1) {
        let service = &k.dom.instances[k.dom.roots[0]];
        let Some(class) = api.class(&service.class) else {
            continue;
        };
        for (name, value) in &service.props {
            let set = matches!(
                api.member(class, name),
                Some((
                    _,
                    crate::roblox::Member::Prop {
                        readonly: false,
                        ..
                    }
                ))
            );
            let v = match value {
                Value::Bool(b) => b.to_string(),
                Value::Int32(n) => n.to_string(),
                Value::Int64(n) => n.to_string(),
                Value::Float32(n) if n.is_finite() => n.to_string(),
                Value::Float64(n) if n.is_finite() => n.to_string(),
                // Roblox takes an item's number for the item.
                Value::Enum(n) => n.to_string(),
                Value::String(s) => match std::str::from_utf8(s) {
                    Ok(s) => crate::luau::quoted(s),
                    Err(_) => continue,
                },
                Value::Color3([r, g, b]) => format!("Color3.new({r}, {g}, {b})"),
                Value::Vector3([x, y, z]) => format!("Vector3.new({x}, {y}, {z})"),
                _ => continue,
            };
            if set && name != "Name" {
                out.push_str(&format!(
                    "pcall(function() game:GetService(\"{}\").{name} = {v} end) ",
                    k.path[0]
                ));
            }
        }
    }
    out
}

/// Puts each instance a game keeps of its place (`project::input_model`) in
/// the task's world before the game runs, as a place built by Rivet holds it
/// (`project::put_kept`): in its service, under Folders made where a name on
/// the way isn't there, in place of anything of its name. What Roblox won't
/// let go, such as `StarterPlayer.StarterCharacterScripts`, gets the kept
/// instance's children instead, and so does a service, `place/Lighting.rbxmx`.
/// One line, so the game's lines keep their numbers.
const PUT_KEPT: &str = "local function rivet_put(at, name, new) local old = at:FindFirstChild(name) while old and pcall(old.Destroy, old) do old = at:FindFirstChild(name) end if old then for _, c in new:GetChildren() do c.Parent = old end else new.Parent = at end end for _, k in KEPT:GetChildren() do local path = string.split(k.Name, \"/\") local at, new = game:GetService(path[1]), k:GetChildren()[1] if #path == 1 then for _, c in new:GetChildren() do rivet_put(at, c.Name, c) end continue end for j = 2, #path - 1 do local c = at:FindFirstChild(path[j]) if c == nil then c = Instance.new(\"Folder\") c.Name = path[j] c.Parent = at end at = c end rivet_put(at, path[#path], new) end; ";

/// `require(script.Parent.Packages.name)` as the stand-in server finds it:
/// `rivet_require("./Packages/name")`, the tests' copy beside the task.
pub fn stand_in_requires(body: &str) -> String {
    const FROM: &str = "require(script.Parent.Packages.";
    let mut out = String::new();
    let mut rest = body;
    while let Some(at) = rest.find(FROM) {
        out.push_str(&rest[..at]);
        let after = &rest[at + FROM.len()..];
        let end = after.find(')').unwrap_or(after.len());
        out.push_str(&format!("rivet_require(\"./Packages/{}\")", &after[..end]));
        rest = &after[(end + 1).min(after.len())..];
    }
    out.push_str(rest);
    out
}

/// How a test went, from what its run says after `--rivet--`: whether it
/// passed, whether it checked nothing, and why.
pub fn went(result: &str) -> (bool, bool, String) {
    match result.split_once('\n') {
        None if result == "ok" => (true, false, String::new()),
        // A warning Roblox printed after the outcome, such as a data
        // store's queue, doesn't change it.
        Some(("ok", _)) => (true, false, String::new()),
        Some(("unchecked", at)) => (
            true,
            true,
            format!(
                "it ended without running an `expect`: the first is at {}",
                at.lines().next().unwrap_or("")
            ),
        ),
        Some(("expect", why)) => (false, false, unexpected(why)),
        Some(("error", why)) => (false, false, stopped(why)),
        _ => (false, false, result.to_string()),
    }
}

/// How a test went on Roblox, from what the driver heard of it.
fn outcome(module: &crate::luau::Luau, name: &str, said: &str) -> Outcome {
    let printed = module.map.translate(said, "ServerScriptService.RivetTest");
    let (before, result) = match printed.rsplit_once("--rivet--\n") {
        Some((b, r)) => (b.to_string(), r.trim_end().to_string()),
        None => (
            printed.clone(),
            "error\nthe test ended without a result".to_string(),
        ),
    };
    let (passed, unchecked, why) = went(&result);
    let mut detail = why;
    // What the game and the test printed, without the errors already named.
    // Each test sets its own stores' limits, and Roblox warns of it when a
    // server runs more than one.
    let before: Vec<&str> = before
        .lines()
        .filter(|l| !l.trim().is_empty())
        .filter(|l| !l.starts_with("[warning] SetRateLimitForRequestType: "))
        .collect();
    let shows = !passed || WEIGH.load(std::sync::atomic::Ordering::Relaxed);
    let hides = !shows && !before.is_empty();
    if shows && !before.is_empty() {
        detail.push_str(if detail.is_empty() {
            "it printed:\n"
        } else {
            "\nit printed:\n"
        });
        detail.push_str(&before.join("\n"));
    }
    Outcome {
        name: name.to_string(),
        passed,
        detail,
        on_roblox: true,
        skipped: false,
        unchecked,
        part: false,
        hides,
        said: before.iter().map(|l| l.to_string()).collect(),
    }
}

/// How one `bench` went under `rivet bench`: on Luau's interpreter and with
/// its native code, or why it was not timed.
pub struct Timing {
    pub name: String,
    /// Each way it ran: `interpreted` or `native`, the middle run's seconds,
    /// half the spread of the middle half of the runs, as a share of the
    /// middle, and how many runs.
    pub ways: Vec<(&'static str, f64, f64, u64)>,
    /// Why it was not timed, or how it failed.
    pub detail: String,
    pub passed: bool,
}

/// Times each `bench` of a tests' module, `budget` seconds each way: on
/// Luau's interpreter, then with its native code, as a Roblox server runs a
/// function marked `@native`. Each runs in a Luau of its own, as a test does.
pub fn bench(
    module: &crate::luau::Luau,
    luau: &Path,
    benches: &[String],
    budget: f64,
) -> Result<Vec<Timing>, String> {
    let dir = std::env::temp_dir().join(format!(
        "rivet-bench-{}-{}",
        std::process::id(),
        RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let file = dir.join("tests.luau");
    let result = (|| {
        for (rel, text) in &module.beside {
            let path = dir.join(rel);
            std::fs::create_dir_all(path.parent().unwrap()).map_err(|e| e.to_string())?;
            std::fs::write(&path, text).map_err(|e| e.to_string())?;
        }
        std::fs::write(&file, &module.text).map_err(|e| e.to_string())?;
        // By its bare name, from its folder, as `run_each` does and for its reason.
        let chunk = "./tests.luau";
        let luau = &absolute(luau);
        let go = |native: bool, args: &[String]| -> Result<String, String> {
            let mut command = Command::new(luau);
            command.current_dir(&dir);
            if native {
                command.arg("--codegen");
            }
            let out = command
                .arg(chunk)
                .arg("-a")
                .args(args)
                .output()
                .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
            Ok(module.map.translate(&printed(&out), chunk))
        };
        let list = go(false, &[])?;
        let mut timings = Vec::new();
        for (i, name) in list.lines().enumerate() {
            if !benches.iter().any(|b| b == name) {
                continue;
            }
            let mut t = Timing {
                name: name.to_string(),
                ways: Vec::new(),
                detail: String::new(),
                passed: true,
            };
            for (way, native) in [("interpreted", false), ("native", true)] {
                let out = go(native, &[(i + 1).to_string(), budget.to_string()])?;
                let (said, result) = match out.rsplit_once("--rivet--\n") {
                    Some((p, r)) => (p.to_string(), r.trim_end().to_string()),
                    None => (String::new(), format!("error\n{}", out.trim_end())),
                };
                let lines: Vec<&str> = result.lines().collect();
                let numbers: Vec<f64> = lines
                    .iter()
                    .skip(1)
                    .filter_map(|l| l.parse().ok())
                    .collect();
                match (lines.first(), numbers.as_slice()) {
                    (Some(&"bench"), &[mid, low, high, runs]) => {
                        let spread = if mid > 0.0 {
                            (high - low) / 2.0 / mid
                        } else {
                            0.0
                        };
                        t.ways.push((way, mid, spread, runs as u64));
                    }
                    _ => {
                        t.passed = false;
                        let why = match result.split_once('\n') {
                            Some(("expect", why)) => unexpected(why),
                            Some(("error", why)) => stopped(why),
                            _ => result.clone(),
                        };
                        t.detail = why;
                        if !said.trim().is_empty() {
                            t.detail.push_str("\nit printed:\n");
                            t.detail.push_str(said.trim_end());
                        }
                        break;
                    }
                }
            }
            timings.push(t);
        }
        Ok(timings)
    })();
    let _ = std::fs::remove_dir_all(&dir);
    result
}

/// Seconds as a person reads them: `3.47 ms`, `812 ns`.
pub fn seconds(s: f64) -> String {
    let (v, unit) = if s >= 1.0 {
        (s, "s")
    } else if s >= 1e-3 {
        (s * 1e3, "ms")
    } else if s >= 1e-6 {
        (s * 1e6, "µs")
    } else {
        (s * 1e9, "ns")
    };
    if v >= 100.0 {
        format!("{v:.0} {unit}")
    } else if v >= 10.0 {
        format!("{v:.1} {unit}")
    } else {
        format!("{v:.2} {unit}")
    }
}

/// A share as a percent: `2`, or `0.4` below 10.
fn percent(share: f64) -> String {
    let p = share * 100.0;
    if p < 10.0 {
        format!("{p:.1}")
    } else {
        format!("{p:.0}")
    }
}

/// A count with its thousands apart: `276,479`.
pub(crate) fn thousands(n: u64) -> String {
    let digits = n.to_string();
    let mut out = String::new();
    for (i, c) in digits.chars().enumerate() {
        if i > 0 && (digits.len() - i).is_multiple_of(3) {
            out.push(',');
        }
        out.push(c);
    }
    out
}

/// `rivet bench`'s report: each bench, then each way it ran.
///
/// ```text
/// a step of 2,000 enemies
///       interpreted   3.47 ms a run   ±2%   288 runs
///       native        1.09 ms a run   ±1%   917 runs
/// ```
pub fn bench_report(timings: &[Timing]) -> String {
    let mut out = String::new();
    for t in timings {
        out.push_str(if t.passed { "" } else { "FAIL  " });
        out.push_str(&t.name);
        out.push('\n');
        for (way, mid, spread, runs) in &t.ways {
            out.push_str(&format!(
                "      {way:<12}{:>9} a run   ±{}%   {} run{}\n",
                seconds(*mid),
                percent(*spread),
                thousands(*runs),
                if *runs == 1 { "" } else { "s" }
            ));
        }
        for line in t.detail.lines() {
            out.push_str("      ");
            out.push_str(line);
            out.push('\n');
        }
    }
    out
}

#[cfg(test)]
mod pool {
    use super::*;

    #[test]
    fn a_program_on_roblox_hands_on_the_real_game() {
        let text = "local a = game:GetService(\"Players\")\nif b:IsDescendantOf(game) and c.Parent == game then -- game\n\
                    print(`game {1}`, \"game\", { game = 1 }.game, my_game, game.PlaceId, \"\" .. tostring(game))\nend\n";
        let real = "local a = game:GetService(\"Players\")\nif b:IsDescendantOf(rivet_play.game) and c.Parent == rivet_play.game then -- game\n\
                    print(`game {1}`, \"game\", { game = 1 }.game, my_game, game.PlaceId, \"\" .. tostring(rivet_play.game))\nend\n";
        assert_eq!(real_game(text), real);
    }

    #[test]
    fn servers_share_a_long_game_s_tests() {
        let pool = Pool::new((0..20).collect());
        assert_eq!(pool.take(), (0..10).collect::<Vec<_>>());
        pool.servers.store(3, std::sync::atomic::Ordering::Relaxed);
        assert_eq!(pool.take(), [10, 11]);
        // What a server didn't get to is next.
        pool.give_back(&mut vec![4, 5]);
        assert_eq!(pool.take(), [4, 5]);
        let mut rest = Vec::new();
        while pool.len() > 0 {
            rest.extend(pool.take());
        }
        assert_eq!(rest, (12..20).collect::<Vec<_>>());
        assert!(pool.take().is_empty());
    }

    #[test]
    fn a_few_tests_stay_on_one_server() {
        assert_eq!(Pool::new(vec![2, 0, 1]).take(), [2, 0, 1]);
    }
}

#[cfg(all(test, unix))]
mod ends {
    use super::*;

    fn after(line: &str) -> String {
        let out = Command::new("sh").args(["-c", line]).output().unwrap();
        printed(&out)
    }

    #[test]
    fn a_luau_that_was_ended_from_outside_says_so() {
        let killed = after("echo before; kill -9 $$");
        assert!(killed.starts_with("before\n"), "{killed}");
        assert!(killed.contains(DIED), "{killed}");
        assert!(killed.contains("no memory was left"), "{killed}");
        assert_eq!(after("echo fine"), "fine\n");
        assert_eq!(after("echo its own error; exit 1"), "its own error\n");
    }
}

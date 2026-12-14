//! Tests off Roblox: what each `test` reaches, and that all of it can run on
//! Luau's own runtime, where Roblox's services and Instances are not. Waits
//! run on a clock of the test's own (`runtime::TESTS`).
//!
//! A test is a function the game never calls. `rivet test` writes a module of
//! the tests and only what they reach: the functions they call, and the
//! top-level `let`s and `var`s those read, each with the value it is declared
//! with. The game's other top-level lines never run there. Anything a test
//! reaches that needs Roblox is a compile error at the test, naming the path
//! to it, so a test that compiles runs the same off Roblox as in the game.

use std::collections::{BTreeSet, HashMap};
use std::path::Path;
use std::process::Command;

use crate::diag::Diagnostic;
use crate::source::{SourceFile, Span};
use crate::typed::*;
use crate::types::Ty;

/// What the tests reach, by index: these go into the tests' module.
#[derive(Default, Clone)]
pub struct Reach {
    pub fns: Vec<bool>,
    pub locals: Vec<bool>,
}

/// Luau's own libraries, which its runtime has off Roblox too. A Vector3 is
/// Luau's vector, made through a stand-in of `Vector3.new`, and `task` runs on
/// the test's own clock, which `os.clock` and `os.time` read (`runtime::TESTS`).
/// Whether a dotted name is a Luau package's.
fn is_package(path: &str) -> bool {
    let api = crate::roblox::api();
    api.library_index
        .get(path.split('.').next().unwrap())
        .is_some_and(|&l| api.libraries[l].package)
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
    "Vector3.new",
    "task.wait",
    "task.delay",
    "task.spawn",
    "task.defer",
    "task.cancel",
];

/// What the program's tests reach, and an error for each test that reaches
/// something only Roblox has.
pub fn reach(p: &Program, file: &SourceFile) -> (Reach, Vec<Diagnostic>) {
    let mut lets: HashMap<LocalId, TExprId> = HashMap::new();
    for s in &p.body.stmts {
        if let TStmt::Let { local, value, .. } = s {
            lets.insert(*local, *value);
        }
    }
    let mut r = Reach {
        fns: vec![false; p.fns.len()],
        locals: vec![false; p.locals.len()],
    };
    let mut diags = Vec::new();
    for (f, def) in p.fns.iter().enumerate() {
        if def.test.is_none() {
            continue;
        }
        let mut w = Walk {
            p,
            lets: &lets,
            seen_fns: vec![false; p.fns.len()],
            seen_locals: vec![false; p.locals.len()],
            path: Vec::new(),
            found: None,
        };
        w.seen_fns[f] = true;
        w.block(&def.body);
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
            diags.push(
                Diagnostic::new(
                    def.span,
                    format!(
                        "this test reaches {what} at {}:{}{through}: tests run off Roblox, without its services or Instances",
                        part.name,
                        file.line(at.start)
                    ),
                )
                .help("test the logic in a function that takes and gives plain values"),
            );
            continue;
        }
        r.fns[f] = true;
        for (i, seen) in w.seen_fns.iter().enumerate() {
            r.fns[i] |= seen;
        }
        for (i, seen) in w.seen_locals.iter().enumerate() {
            r.locals[i] |= seen;
        }
    }
    (r, diags)
}

/// With `rivet test --coverage`: every other function that could run off
/// Roblox goes into the tests' module too, with what it reaches, so the lines
/// of one no test calls count as not run.
pub fn testable(p: &Program, r: &mut Reach) {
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
        if def.test.is_some()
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

struct Walk<'a> {
    p: &'a Program,
    lets: &'a HashMap<LocalId, TExprId>,
    seen_fns: Vec<bool>,
    seen_locals: Vec<bool>,
    /// The functions and names walked through to get here.
    path: Vec<String>,
    /// The first thing found that needs Roblox: what, where, and the path.
    found: Option<(String, Span, Vec<String>)>,
}

impl Walk<'_> {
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
            // A Luau package runs off Roblox too, from the tests' own copy.
            TExprKind::Global(path) | TExprKind::Static(path, _) if is_package(path) => {}
            TExprKind::Method(o, _, _) if matches!(self.p.types.get(self.p.expr(*o).ty), Ty::Data(d) if crate::roblox::api().datatypes[*d as usize].package) =>
                {}
            // `math.pi` and `math.huge` are Luau's own.
            TExprKind::Global(name) if !name.starts_with("math.") => {
                return self.stop(format!("`{name}`"), span);
            }
            TExprKind::Service(name) => return self.stop(format!("`{name}`"), span),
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
            TExprKind::Call(f, _)
                if let TExprKind::Fn(g) = self.p.expr(*f).kind
                    && self.p.fns[g as usize].remote != Remote::No =>
            {
                let name = &self.p.fns[g as usize].name;
                return self.stop(format!("the remote `{name}`"), span);
            }
            TExprKind::SavedOf(s, _) | TExprKind::SavedLoaded(s) | TExprKind::SavedMine(s) => {
                let name = &self.p.structs[*s as usize].name;
                return self.stop(format!("a player's `{name}`"), span);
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
            TExprKind::AsKids(_, st) | TExprKind::Child(_, st, _) => {
                let name = &self.p.structs[*st as usize].name;
                return self.stop(format!("the children of a `{name}`"), span);
            }
            TExprKind::Follow(..) | TExprKind::Remake { .. } => {
                return self.stop("a screen".into(), span);
            }
            TExprKind::Field(o, name)
                if matches!(self.p.types.get(self.p.expr(*o).ty), Ty::Class(_)) =>
            {
                return self.stop(format!("the property `{name}`"), span);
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
    /// For a failure: where and why, and anything the test printed.
    pub detail: String,
}

/// Runs each test of a tests' module, each in a Luau of its own so that no
/// test sees what another changed, with Luau's line numbers turned into
/// Rivet's.
pub fn run(module: &crate::luau::Luau, luau: &Path) -> Result<Vec<Outcome>, String> {
    run_counting(module, luau, false).map(|(outcomes, _)| outcomes)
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
    let result = std::fs::write(&file, &module.text)
        .map_err(|e| e.to_string())
        .and_then(|()| run_each(module, luau, &file, coverage.then_some(dir.as_path())));
    let _ = std::fs::remove_dir_all(&dir);
    let (outcomes, hits) = result?;
    Ok((outcomes, hits.map(|h| covered(module, &h))))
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
) -> Result<(Vec<Outcome>, Option<HashMap<u32, u64>>), String> {
    let chunk = file.to_string_lossy().into_owned();
    let mut hits: Option<HashMap<u32, u64>> = counting.map(|_| HashMap::new());
    let mut go = |args: &[String], count: bool| -> Result<String, String> {
        let mut command = Command::new(luau);
        if let Some(dir) = counting.filter(|_| count) {
            command.arg("--coverage").current_dir(dir);
        }
        let out = command
            .arg(file)
            .arg("-a")
            .args(args)
            .output()
            .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
        let mut text = String::from_utf8_lossy(&out.stdout).into_owned()
            + &String::from_utf8_lossy(&out.stderr);
        if let (Some(dir), Some(hits)) = (counting.filter(|_| count), hits.as_mut()) {
            text = text
                .lines()
                .filter(|l| !l.starts_with("Coverage dump written to"))
                .map(|l| format!("{l}\n"))
                .collect();
            let report = std::fs::read_to_string(dir.join("coverage.out"))
                .map_err(|e| format!("Luau wrote no coverage ({e})"))?;
            for (line, n) in report
                .lines()
                .filter_map(|l| l.strip_prefix("DA:")?.split_once(','))
                .filter_map(|(l, n)| Some((l.parse::<u32>().ok()?, n.parse::<u64>().ok()?)))
            {
                *hits.entry(line).or_default() += n;
            }
        }
        Ok(module.map.translate(&text, &chunk))
    };
    let list = go(&[], false)?;
    let names: Vec<&str> = list.lines().collect();
    let mut outcomes = Vec::new();
    for (i, name) in names.iter().enumerate() {
        let out = go(&[(i + 1).to_string()], true)?;
        let (printed, result) = match out.rsplit_once("--rivet--\n") {
            Some((p, r)) => (p.to_string(), r.trim_end().to_string()),
            None => (String::new(), format!("error\n{}", out.trim_end())),
        };
        let (passed, why) = match result.split_once('\n') {
            None if result == "ok" => (true, String::new()),
            Some(("expect", why)) => (false, why.to_string()),
            Some(("error", why)) => (false, format!("stopped with an error: {why}")),
            _ => (false, result.clone()),
        };
        let mut detail = why;
        if !passed && !printed.is_empty() {
            detail.push_str("\nit printed:\n");
            detail.push_str(printed.trim_end());
        }
        outcomes.push(Outcome {
            name: name.to_string(),
            passed,
            detail,
        });
    }
    Ok((outcomes, hits))
}

/// Luau's counts turned into Rivet lines, leaving out the tests' own lines
/// and Rivet's own Luau.
fn covered(module: &crate::luau::Luau, hits: &HashMap<u32, u64>) -> Coverage {
    let mut ran = BTreeSet::new();
    let mut seen = BTreeSet::new();
    for (&luau, &n) in hits {
        let Some(&line) = module.map.lines.get(luau as usize - 1) else {
            continue;
        };
        if line == 0 || module.tests.iter().any(|&(a, b)| a <= line && line <= b) {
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
        out.push_str(if o.passed { "ok    " } else { "FAIL  " });
        out.push_str(&o.name);
        out.push('\n');
        for line in o.detail.lines() {
            out.push_str("      ");
            out.push_str(line);
            out.push('\n');
        }
    }
    let failed = outcomes.iter().filter(|o| !o.passed).count();
    let n = outcomes.len();
    out.push_str(&format!(
        "{n} test{}: {} passed, {failed} failed\n",
        if n == 1 { "" } else { "s" },
        n - failed
    ));
    out
}

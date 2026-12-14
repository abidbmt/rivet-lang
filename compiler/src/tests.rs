//! Tests off Roblox: what each `test` reaches, and that all of it can run on
//! Luau's own runtime, where Roblox's services, Instances and waits are not.
//!
//! A test is a function the game never calls. `rivet test` writes a module of
//! the tests and only what they reach: the functions they call, and the
//! top-level `let`s and `var`s those read, each with the value it is declared
//! with. The game's other top-level lines never run there. Anything a test
//! reaches that needs Roblox is a compile error at the test, naming the path
//! to it, so a test that compiles runs the same off Roblox as in the game.

use std::collections::HashMap;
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
/// Luau's vector, made through a stand-in of `Vector3.new` (`runtime::TESTS`).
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
                        "this test reaches {what} at {}:{}{through}: tests run off Roblox, without its services, Instances or waits",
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
            TStmt::After { span, .. } => self.stop("an `after` timer".into(), *span),
            TStmt::Spawn { span, .. } => self.stop("a `spawn` block".into(), *span),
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
    let dir = std::env::temp_dir().join(format!(
        "rivet-test-{}-{}",
        std::process::id(),
        RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let file = dir.join("tests.luau");
    let result = std::fs::write(&file, &module.text)
        .map_err(|e| e.to_string())
        .and_then(|()| run_each(module, luau, &file));
    let _ = std::fs::remove_dir_all(&dir);
    result
}

static RUNS: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

fn run_each(module: &crate::luau::Luau, luau: &Path, file: &Path) -> Result<Vec<Outcome>, String> {
    let chunk = file.to_string_lossy().into_owned();
    let go = |args: &[String]| -> Result<String, String> {
        let out = Command::new(luau)
            .arg(file)
            .arg("-a")
            .args(args)
            .output()
            .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
        let text = String::from_utf8_lossy(&out.stdout).into_owned()
            + &String::from_utf8_lossy(&out.stderr);
        Ok(module.map.translate(&text, &chunk))
    };
    let list = go(&[])?;
    let names: Vec<&str> = list.lines().collect();
    let mut outcomes = Vec::new();
    for (i, name) in names.iter().enumerate() {
        let out = go(&[(i + 1).to_string()])?;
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
    Ok(outcomes)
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

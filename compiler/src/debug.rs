//! `rivet debug`: Rivet's own debugger, for a program's tests off Roblox.
//! An editor starts it and talks the Debug Adapter Protocol on its stdin and
//! stdout, as it does `rivet lsp`.
//!
//! The tests are written at -O0 with a line before each statement and last
//! value, `rivet_at(id, names...)`, that can stop there (`Stop`). Luau's
//! command line can't wait for the editor, so a test runs to where it should
//! stop, prints what its names hold and its frames, and runs on to its end
//! without stopping again. Each step runs it again from the start, counting
//! the lines it passes: a test runs the same way each time, its clock is the
//! test's own (`runtime::TESTS`), so the next stop is the step after the last.

use std::collections::HashMap;
use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::Command;

use crate::json::{Json, obj};
use crate::luau::Luau;
use crate::source::SourceFile;
use crate::typed::*;
use crate::types::{Ty, TypeId};

/// The most names a place that can stop is given, the nearest: Luau calls
/// take 255 values at most, and the frame's registers are shared.
pub const MOST: usize = 60;

/// A place the tests can stop: its line, as the line map counts it, and the
/// names it sees, which its `rivet_at` is given in this order.
#[derive(Clone, Debug)]
pub struct Stop {
    pub line: u32,
    pub locals: Vec<LocalId>,
}

/// The names each statement and last value sees, by where it starts. A
/// function at the top sees its own, not the file's.
pub fn scopes(p: &Program) -> HashMap<u32, Vec<LocalId>> {
    let mut s = Scopes {
        p,
        out: HashMap::new(),
    };
    s.block(&p.body, &mut Vec::new());
    // A function reached from no statement, such as a struct's method.
    for f in &p.fns {
        let first = f
            .body
            .stmts
            .first()
            .map(|s| s.span().start)
            .or_else(|| f.body.tail.map(|t| p.expr(t).span.start));
        if first.is_some_and(|at| !s.out.contains_key(&at)) {
            s.inner(&f.body, &mut Vec::new(), &f.params);
        }
    }
    s.out
}

struct Scopes<'a> {
    p: &'a Program,
    out: HashMap<u32, Vec<LocalId>>,
}

impl Scopes<'_> {
    fn push(&self, seen: &mut Vec<LocalId>, l: LocalId) {
        let local = &self.p.locals[l as usize];
        if local.made == Made::No && local.name != "_" {
            seen.push(l);
        }
    }

    fn block(&mut self, b: &Block, seen: &mut Vec<LocalId>) {
        let top = std::ptr::eq(b, &self.p.body);
        let n = seen.len();
        for s in &b.stmts {
            self.out
                .entry(s.span().start)
                .or_insert_with(|| seen.clone());
            self.stmt(s, seen, top);
            if let TStmt::Let { local, .. } = s {
                self.push(seen, *local);
            }
        }
        if let Some(t) = b.tail {
            let at = self.p.expr(t).span.start;
            self.out.entry(at).or_insert_with(|| seen.clone());
            self.expr(t, seen);
        }
        seen.truncate(n);
    }

    /// A block that sees `names` besides what is seen around it.
    fn inner(&mut self, b: &Block, seen: &mut Vec<LocalId>, names: &[LocalId]) {
        let n = seen.len();
        for &l in names {
            self.push(seen, l);
        }
        self.block(b, seen);
        seen.truncate(n);
    }

    /// A body that runs later: at the top it sees only its own names.
    fn later(&mut self, b: &Block, seen: &mut Vec<LocalId>, names: &[LocalId], top: bool) {
        if top {
            self.inner(b, &mut Vec::new(), names);
        } else {
            self.inner(b, seen, names);
        }
    }

    fn stmt(&mut self, s: &TStmt, seen: &mut Vec<LocalId>, top: bool) {
        let p = self.p;
        match s {
            TStmt::Let { value, .. } => self.expr(*value, seen),
            TStmt::Expr { expr, .. } => self.expr(*expr, seen),
            TStmt::Assign { place, value, .. } => {
                match place {
                    Place::Local(_) => {}
                    Place::Field(o, _) => self.expr(*o, seen),
                    Place::Index(o, k) | Place::ListIndex(o, k) => {
                        self.expr(*o, seen);
                        self.expr(*k, seen);
                    }
                }
                self.expr(*value, seen);
            }
            TStmt::While { cond, body, .. } => {
                self.expr(*cond, seen);
                self.inner(body, seen, &[]);
            }
            TStmt::Range {
                var,
                from,
                to,
                body,
                ..
            } => {
                self.expr(*from, seen);
                self.expr(*to, seen);
                let names: Vec<LocalId> = var.iter().copied().collect();
                self.inner(body, seen, &names);
            }
            TStmt::Each {
                key,
                var,
                list,
                body,
                ..
            } => {
                self.expr(*list, seen);
                let names: Vec<LocalId> = key.iter().chain(var.iter()).copied().collect();
                self.inner(body, seen, &names);
            }
            TStmt::Fn { f, .. } => {
                let def = &p.fns[*f as usize];
                self.later(&def.body, seen, &def.params, top);
            }
            TStmt::On {
                signal,
                until,
                params,
                body,
                ..
            } => {
                self.expr(*signal, seen);
                if let Some(u) = until {
                    self.expr(*u, seen);
                }
                self.later(body, seen, params, top);
            }
            TStmt::After {
                delay, until, body, ..
            } => {
                self.expr(*delay, seen);
                if let Some(u) = until {
                    self.expr(*u, seen);
                }
                self.later(body, seen, &[], top);
            }
            TStmt::Spawn { until, body, .. } => {
                if let Some(u) = until {
                    self.expr(*u, seen);
                }
                self.later(body, seen, &[], top);
            }
            TStmt::Client { body, .. } | TStmt::Defer { body, .. } => {
                self.later(body, seen, &[], top)
            }
        }
    }

    fn expr(&mut self, e: TExprId, seen: &mut Vec<LocalId>) {
        let p = self.p;
        for c in p.children(e) {
            self.expr(c, seen);
        }
        match &p.expr(e).kind {
            TExprKind::If {
                bind, then, els, ..
            } => {
                let names: Vec<LocalId> = bind.iter().copied().collect();
                self.inner(then, seen, &names);
                if let Some(b) = els {
                    self.inner(b, seen, &[]);
                }
            }
            TExprKind::Match { arms, .. } => {
                for arm in arms {
                    let names: Vec<LocalId> = match arm.pats.as_slice() {
                        [Pattern::Case(_, ls)] => ls.iter().flatten().copied().collect(),
                        _ => Vec::new(),
                    };
                    let n = seen.len();
                    for &l in &names {
                        self.push(seen, l);
                    }
                    if let Some(g) = arm.guard {
                        self.expr(g, seen);
                    }
                    self.block(&arm.body, seen);
                    seen.truncate(n);
                }
            }
            TExprKind::Closure { params, body } => self.inner(body, seen, params),
            _ => {}
        }
    }
}

/// The Luau at the top of the tests' module for `rivet debug`. The values
/// after the test's number say where to stop: `continue` at a line in the
/// list, `next` at the next line no deeper, `in` at the next line, `out` at
/// the next line less deep, each after the count of lines already passed.
pub const HOOK: &str = r#"-- Where rivet debug stops: how, after how many lines, how deep, and at which.
local rivet_debug_mode: string?, rivet_debug_from: string?, rivet_debug_level: string?, rivet_debug_list: string? = select(2, ...)
local rivet_debug_after = tonumber(rivet_debug_from) or 0
local rivet_debug_depth = tonumber(rivet_debug_level) or 0
local rivet_debug_ids = {}
for id in string.gmatch(rivet_debug_list or "", "%d+") do
	rivet_debug_ids[tonumber(id) :: number] = true
end
local rivet_debug_count = 0
local rivet_debug_done = rivet_debug_mode == nil
-- Each thread's last line at each depth: its place, its names' values and
-- its function, so a frame further out shows what it held.
local rivet_debug_seen = setmetatable({}, { __mode = "k" })
local rivet_debug_chunk = debug.info(1, "s")
local function rivet_debug_json(v: any, deep: number): string
	local t = type(v)
	if v == nil then
		return "null"
	elseif t == "boolean" then
		return tostring(v)
	elseif t == "number" then
		if v ~= v or v == math.huge or v == -math.huge then
			return `\{"n":"{v}"}`
		end
		return tostring(v)
	elseif t == "string" then
		local text = string.gsub(v, '[%c"\\]', function(c)
			return string.format("\\u%04x", string.byte(c))
		end)
		return `"{text}"`
	elseif t == "vector" then
		return `\{"v":[{v.x},{v.y},{v.z}]}`
	elseif t == "table" then
		if deep > 5 then
			return '{"o":"…"}'
		end
		local parts = {}
		local more = false
		for k, x in v do
			if #parts == 100 then
				more = true
				break
			end
			table.insert(parts, `[{rivet_debug_json(k, deep + 1)},{rivet_debug_json(x, deep + 1)}]`)
		end
		return `\{"t":[{table.concat(parts, ",")}],"more":{more}}`
	end
	return `\{"o":{rivet_debug_json(tostring(v), 0)}}`
end
local function rivet_at(id: number, ...: any)
	if rivet_debug_done then
		return
	end
	rivet_debug_count += 1
	local levels = 2
	while debug.info(levels + 1, "s") ~= nil do
		levels += 1
	end
	local thread = coroutine.running()
	local seen = rivet_debug_seen[thread]
	if seen == nil then
		seen = {}
		rivet_debug_seen[thread] = seen
	end
	seen[levels] = { id, table.pack(...), debug.info(2, "f") }
	if rivet_debug_count <= rivet_debug_after then
		return
	end
	local mode = rivet_debug_mode
	if
		not (
			rivet_debug_ids[id]
			or mode == "in"
			or (mode == "next" and levels <= rivet_debug_depth)
			or (mode == "out" and levels < rivet_debug_depth)
		)
	then
		return
	end
	rivet_debug_done = true
	local frames = {}
	for i = 2, levels do
		local source, line, f = debug.info(i, "slf")
		if source == rivet_debug_chunk and line > 0 then
			local s = seen[levels - i + 2]
			if s ~= nil and s[3] == f then
				local values = {}
				for j = 1, s[2].n do
					values[j] = rivet_debug_json(s[2][j], 0)
				end
				table.insert(frames, `[{line},{s[1]},[{table.concat(values, ",")}]]`)
			else
				table.insert(frames, `[{line},null,[]]`)
			end
		end
	end
	print(`\1rivet-stop \{"count":{rivet_debug_count},"depth":{levels},"frames":[{table.concat(frames, ",")}]}`)
end"#;

/// How a run goes on from the last stop.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Step {
    /// To a line with a breakpoint.
    Continue,
    /// To the next line in this function or one it returns to.
    Next,
    /// To the next line, in a function it calls too.
    In,
    /// To the next line in a function it returns to.
    Out,
}

impl Step {
    fn arg(self) -> &'static str {
        match self {
            Step::Continue => "continue",
            Step::Next => "next",
            Step::In => "in",
            Step::Out => "out",
        }
    }
}

/// Where a run stopped: how many lines it had passed, how deep it was, and
/// its frames, innermost first.
#[derive(Clone, Debug)]
pub struct Halt {
    pub count: u64,
    pub depth: u32,
    pub frames: Vec<Frame>,
}

#[derive(Clone, Debug)]
pub struct Frame {
    pub luau_line: u32,
    /// The place the frame last passed, and its names' values.
    pub stop: Option<usize>,
    pub values: Vec<Json>,
}

/// One run of one test.
pub struct Run {
    /// What the test printed, up to its end.
    pub printed: Vec<String>,
    pub halt: Option<Halt>,
    pub outcome: crate::tests::Outcome,
}

/// A program's tests, written and ready to run.
pub struct Debuggee {
    pub program: Program,
    pub module: Luau,
    pub file: SourceFile,
    /// The folder the program's files are named from.
    pub dir: PathBuf,
    pub tests: Vec<String>,
    folder: PathBuf,
    luau: PathBuf,
}

impl Drop for Debuggee {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.folder);
    }
}

/// The project a path is in: the nearest folder above it with `main.rivet`,
/// or the file alone.
pub fn project_of(path: &Path) -> PathBuf {
    let start = if path.is_dir() {
        path
    } else {
        path.parent().unwrap_or(Path::new("."))
    };
    start
        .ancestors()
        .find(|d| d.join("main.rivet").is_file())
        .map_or_else(|| path.to_path_buf(), Path::to_path_buf)
}

impl Debuggee {
    pub fn load(path: &Path, luau: &Path) -> Result<Debuggee, String> {
        let path = project_of(path);
        let (file, dir) = if path.is_dir() {
            crate::packages::install(&path, &mut |l| eprintln!("{l}"))?;
            (crate::project::load(&path)?, path.clone())
        } else {
            let text =
                std::fs::read_to_string(&path).map_err(|e| format!("{}: {e}", path.display()))?;
            let name = path
                .file_name()
                .map_or("main.rivet".into(), |n| n.to_string_lossy().into_owned());
            let dir = path.parent().unwrap_or(Path::new(".")).to_path_buf();
            (SourceFile::alone(name, text), dir)
        };
        let (program, module) = crate::debug_tests(&file)
            .map_err(|d| crate::diag::render_all(&d, &file))?
            .ok_or_else(|| {
                format!(
                    "{} has no tests that run off Roblox: write one as `test(\"what it checks\") {{ ... }}`",
                    path.display()
                )
            })?;
        let folder = std::env::temp_dir().join(format!(
            "rivet-debug-{}-{}",
            std::process::id(),
            RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
        ));
        std::fs::create_dir_all(&folder).map_err(|e| e.to_string())?;
        for (rel, text) in &module.beside {
            let p = folder.join(rel);
            std::fs::create_dir_all(p.parent().unwrap()).map_err(|e| e.to_string())?;
            std::fs::write(&p, text).map_err(|e| e.to_string())?;
        }
        std::fs::write(folder.join("tests.luau"), &module.text).map_err(|e| e.to_string())?;
        let mut d = Debuggee {
            program,
            module,
            file,
            dir,
            tests: Vec::new(),
            folder,
            luau: luau.to_path_buf(),
        };
        let out = Command::new(&d.luau)
            .arg(d.folder.join("tests.luau"))
            .output()
            .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
        d.tests = crate::tests::printed(&out)
            .lines()
            .map(str::to_string)
            .collect();
        Ok(d)
    }

    /// Runs test `test` (from 0) until it should stop, and on to its end.
    pub fn run(
        &self,
        test: usize,
        step: Step,
        after: u64,
        depth: u32,
        ids: &[usize],
    ) -> Result<Run, String> {
        let file = self.folder.join("tests.luau");
        let mut list: Vec<String> = ids.iter().map(usize::to_string).collect();
        list.push("-".into());
        let out = Command::new(&self.luau)
            .arg(&file)
            .arg("-a")
            .arg((test + 1).to_string())
            .arg(step.arg())
            .arg(after.to_string())
            .arg(depth.to_string())
            .arg(list.join(","))
            .output()
            .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
        let text = crate::tests::printed(&out);
        let text = self.module.map.translate(&text, &file.to_string_lossy());
        let mut printed = Vec::new();
        let mut halt = None;
        let mut result = None;
        let mut lines = text.lines();
        for line in lines.by_ref() {
            if let Some(j) = line.strip_prefix("\u{1}rivet-stop ") {
                halt = Some(halt_of(&crate::json::parse(j)?)?);
            } else if line == "--rivet--" {
                result = Some(lines.by_ref().collect::<Vec<_>>().join("\n"));
                break;
            } else {
                printed.push(line.to_string());
            }
        }
        let result = result.unwrap_or_else(|| format!("error\n{}", printed.join("\n")));
        let (passed, detail) = match result.split_once('\n') {
            None if result == "ok" => (true, String::new()),
            Some(("ok", _)) => (true, String::new()),
            Some(("expect", why)) => (false, why.to_string()),
            Some(("error", why)) => (false, crate::tests::stopped(why)),
            _ => (false, result.clone()),
        };
        Ok(Run {
            printed,
            halt,
            outcome: crate::tests::Outcome {
                name: self.tests.get(test).cloned().unwrap_or_default(),
                passed,
                detail,
                on_roblox: false,
                skipped: false,
                physics: false,
                part: false,
            },
        })
    }

    /// A file's own name in the program, from its path.
    fn part_of(&self, path: &Path) -> Option<usize> {
        let name = if self.file.parts.len() == 1 {
            path.file_name()?.to_string_lossy().into_owned()
        } else {
            let full = std::fs::canonicalize(path).ok()?;
            let dir = std::fs::canonicalize(&self.dir).ok()?;
            full.strip_prefix(dir)
                .ok()?
                .to_string_lossy()
                .replace('\\', "/")
        };
        self.file.parts.iter().position(|p| p.name == name)
    }

    /// Where a breakpoint at `line` of a file goes: that line or the first
    /// below it that can stop, within five. Gives the file's line.
    pub fn place(&self, path: &Path, line: u32) -> Option<u32> {
        let part = self.part_of(path)?;
        let before = self.file.parts[part].lines_before;
        let last = self
            .file
            .parts
            .get(part + 1)
            .map_or(u32::MAX, |p| p.lines_before);
        (line..line + 6)
            .map(|l| before + l)
            .take_while(|&g| g <= last)
            .find(|g| self.module.stops.iter().any(|s| s.line == *g))
            .map(|g| g - before)
    }

    /// The places that stop at a file's line, found with [`Debuggee::place`].
    pub fn stops_at(&self, path: &Path, line: u32) -> Vec<usize> {
        let Some(part) = self.part_of(path) else {
            return Vec::new();
        };
        let g = self.file.parts[part].lines_before + line;
        (0..self.module.stops.len())
            .filter(|&i| self.module.stops[i].line == g)
            .collect()
    }

    /// A line as the line map counts it, as a file's path and its own line.
    pub fn where_is(&self, line: u32) -> (String, PathBuf, u32) {
        let i = self
            .file
            .parts
            .iter()
            .rposition(|p| p.lines_before < line)
            .unwrap_or(0);
        let part = &self.file.parts[i];
        (
            part.name.clone(),
            self.dir.join(&part.name),
            line - part.lines_before,
        )
    }

    /// The Rivet function a Luau line is in.
    fn function_at(&self, luau_line: u32) -> String {
        self.module
            .functions
            .iter()
            .filter(|(start, _)| *start <= luau_line)
            .max_by_key(|(start, _)| *start)
            .map_or_else(|| "the tests".to_string(), |(_, name)| name.clone())
    }

    /// A frame's names and what they hold.
    pub fn names(&self, frame: &Frame) -> Vec<(String, Node)> {
        let Some(stop) = frame.stop.and_then(|s| self.module.stops.get(s)) else {
            return Vec::new();
        };
        stop.locals
            .iter()
            .enumerate()
            .map(|(i, &l)| {
                let local = &self.program.locals[l as usize];
                let v = frame.values.get(i).unwrap_or(&Json::Null);
                (local.name.clone(), node(&self.program, local.ty, v))
            })
            .collect()
    }
}

static RUNS: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

fn halt_of(j: &Json) -> Result<Halt, String> {
    let n = |j: &Json| j.num().unwrap_or(0.0);
    let frames = j
        .at("frames")
        .arr()
        .iter()
        .map(|f| {
            let parts = f.arr();
            Frame {
                luau_line: parts.first().map_or(0.0, n) as u32,
                stop: parts.get(1).and_then(Json::num).map(|s| s as usize),
                values: parts.get(2).map_or(Vec::new(), |v| v.arr().to_vec()),
            }
        })
        .collect();
    Ok(Halt {
        count: n(j.at("count")) as u64,
        depth: n(j.at("depth")) as u32,
        frames,
    })
}

/// A value as the debugger shows it: its text in Rivet, its type, and what
/// it holds by name, for a struct, enum, list or map.
#[derive(Clone, Debug)]
pub struct Node {
    pub text: String,
    pub ty: String,
    pub kids: Vec<(String, Node)>,
}

fn leaf(text: String, ty: String) -> Node {
    Node {
        text,
        ty,
        kids: Vec::new(),
    }
}

/// The texts of what a value holds, as `a, b, c`, cut short when long.
fn joined(items: impl Iterator<Item = String>, more: bool) -> String {
    let mut out = String::new();
    for (i, t) in items.enumerate() {
        if i > 0 {
            out.push_str(", ");
        }
        if out.chars().count() + t.chars().count() > 80 {
            out.push('…');
            return out;
        }
        out.push_str(&t);
    }
    if more {
        out.push_str(", …");
    }
    out
}

fn entries(v: &Json) -> Vec<(&Json, &Json)> {
    v.at("t")
        .arr()
        .iter()
        .filter_map(|e| match e.arr() {
            [k, x] => Some((k, x)),
            _ => None,
        })
        .collect()
}

fn more(v: &Json) -> bool {
    matches!(v.get("more"), Some(Json::Bool(true)))
}

fn scalar(v: &Json) -> Option<String> {
    Some(match v {
        Json::Null => "nil".into(),
        Json::Bool(b) => b.to_string(),
        Json::Num(n) => n.clone(),
        Json::Str(s) => format!("{s:?}"),
        Json::Obj(_) => {
            if let Some(n) = v.get_str("n") {
                match n {
                    "inf" => "math.huge".into(),
                    "-inf" => "-math.huge".into(),
                    _ => "0 / 0".into(),
                }
            } else if let Some(o) = v.get_str("o") {
                o.to_string()
            } else {
                let xyz: Vec<String> = v.get("v")?.arr().iter().filter_map(scalar).collect();
                format!("Vector3({})", xyz.join(", "))
            }
        }
        Json::Arr(_) => return None,
    })
}

fn key_index(k: &Json) -> Option<usize> {
    k.num()
        .filter(|n| n.fract() == 0.0 && *n >= 1.0)
        .map(|n| n as usize)
}

/// A value Rivet's types don't describe here, by its shape.
fn plain(v: &Json, ty: String) -> Node {
    if let Some(t) = scalar(v) {
        return leaf(t, ty);
    }
    let es = entries(v);
    let list = es
        .iter()
        .enumerate()
        .all(|(i, (k, _))| key_index(k) == Some(i + 1));
    let kids: Vec<(String, Node)> = es
        .iter()
        .map(|(k, x)| {
            let name = if list {
                format!("[{}]", scalar(k).unwrap_or_default())
            } else {
                scalar(k).unwrap_or_else(|| "?".into())
            };
            (name, plain(x, String::new()))
        })
        .collect();
    let text = if list {
        format!(
            "[{}]",
            joined(kids.iter().map(|(_, n)| n.text.clone()), more(v))
        )
    } else if kids.is_empty() {
        "[:]".into()
    } else {
        format!(
            "[{}]",
            joined(
                kids.iter().map(|(k, n)| format!("{k}: {}", n.text)),
                more(v)
            )
        )
    };
    Node { text, ty, kids }
}

/// A value as its Rivet type shows it.
pub fn node(p: &Program, ty: TypeId, v: &Json) -> Node {
    let name = p.types.name(ty);
    match p.types.get(ty) {
        Ty::Optional(t) if !v.is_null() => Node {
            ty: name,
            ..node(p, *t, v)
        },
        Ty::List(t) => {
            let mut es = entries(v);
            es.sort_by_key(|(k, _)| key_index(k));
            let kids: Vec<(String, Node)> = es
                .iter()
                .map(|(k, x)| {
                    (
                        format!("[{}]", scalar(k).unwrap_or_default()),
                        node(p, *t, x),
                    )
                })
                .collect();
            let text = format!(
                "[{}]",
                joined(kids.iter().map(|(_, n)| n.text.clone()), more(v))
            );
            Node {
                text,
                ty: name,
                kids,
            }
        }
        Ty::Set(t) => {
            let kids: Vec<(String, Node)> = entries(v)
                .iter()
                .enumerate()
                .map(|(i, (k, _))| (format!("{}", i + 1), node(p, *t, k)))
                .collect();
            let text = format!(
                "Set([{}])",
                joined(kids.iter().map(|(_, n)| n.text.clone()), more(v))
            );
            Node {
                text,
                ty: name,
                kids,
            }
        }
        Ty::Map(k, t) => {
            let kids: Vec<(String, Node)> = entries(v)
                .iter()
                .map(|(key, x)| (node(p, *k, key).text, node(p, *t, x)))
                .collect();
            let text = if kids.is_empty() && !more(v) {
                "[:]".to_string()
            } else {
                format!(
                    "[{}]",
                    joined(
                        kids.iter().map(|(k, n)| format!("{k}: {}", n.text)),
                        more(v)
                    )
                )
            };
            Node {
                text,
                ty: name,
                kids,
            }
        }
        Ty::Struct(s, _) if matches!(v, Json::Obj(_)) && v.get("t").is_some() => {
            let def = &p.structs[*s as usize];
            let es = entries(v);
            let kids: Vec<(String, Node)> = def
                .fields
                .iter()
                .map(|(f, fty, _)| {
                    let x = es
                        .iter()
                        .find(|(k, _)| k.str() == Some(f))
                        .map_or(&Json::Null, |(_, x)| *x);
                    (f.clone(), node(p, *fty, x))
                })
                .collect();
            let text = format!(
                "{}({})",
                def.name,
                joined(kids.iter().map(|(k, n)| format!("{k}: {}", n.text)), false)
            );
            Node {
                text,
                ty: name,
                kids,
            }
        }
        Ty::OwnEnum(e, _) => {
            let def = &p.enums[*e as usize];
            let es = entries(v);
            let (case, values): (Option<usize>, Vec<&Json>) = match v {
                Json::Num(_) => (v.num().map(|n| n as usize), Vec::new()),
                Json::Str(s) => (def.cases.iter().position(|c| &c.name == s), Vec::new()),
                _ => {
                    let mut es = es.clone();
                    es.sort_by_key(|(k, _)| key_index(k));
                    let first = es.first().map(|(_, x)| *x);
                    let case = match first {
                        Some(Json::Str(s)) => def.cases.iter().position(|c| &c.name == s),
                        Some(n @ Json::Num(_)) => n.num().map(|n| n as usize),
                        _ => None,
                    };
                    (case, es.iter().skip(1).map(|(_, x)| *x).collect())
                }
            };
            let Some(c) = case.and_then(|c| def.cases.get(c)) else {
                return plain(v, name);
            };
            let kids: Vec<(String, Node)> = c
                .fields
                .iter()
                .enumerate()
                .map(|(i, (f, fty))| {
                    (
                        f.clone(),
                        node(p, *fty, values.get(i).copied().unwrap_or(&Json::Null)),
                    )
                })
                .collect();
            let text = if kids.is_empty() {
                format!(".{}", c.name)
            } else {
                format!(
                    ".{}({})",
                    c.name,
                    joined(kids.iter().map(|(k, n)| format!("{k}: {}", n.text)), false)
                )
            };
            Node {
                text,
                ty: name,
                kids,
            }
        }
        Ty::Result(t, e) => {
            let es = entries(v);
            let err = es.len() == 2
                && es.iter().any(|(k, x)| {
                    key_index(k) == Some(1) && matches!(x, Json::Obj(_)) && entries(x).is_empty()
                });
            let (case, inner) = if err {
                let x = es
                    .iter()
                    .find(|(k, _)| key_index(k) == Some(2))
                    .map_or(&Json::Null, |(_, x)| *x);
                ("Err", node(p, *e, x))
            } else {
                ("Ok", node(p, *t, v))
            };
            Node {
                text: format!("{case}({})", inner.text),
                ty: name,
                kids: vec![("value".into(), inner)],
            }
        }
        Ty::Entity(s) => leaf(
            format!(
                "{} {}",
                p.structs[*s as usize].name,
                scalar(v).unwrap_or_default()
            ),
            name,
        ),
        Ty::Fn(..) => leaf("fn".into(), name),
        _ => plain(v, name),
    }
}

/// `rivet debug`: the Debug Adapter Protocol on stdin and stdout.
pub fn serve(luau: PathBuf) -> Result<(), String> {
    let stdin = std::io::stdin();
    let mut input = stdin.lock();
    let mut s = Session {
        luau,
        out: Box::new(std::io::stdout()),
        ..Session::default()
    };
    while let Some(m) = crate::editor::server::read_message(&mut input) {
        if s.handle(&m) {
            break;
        }
    }
    Ok(())
}

struct Session {
    luau: PathBuf,
    out: Box<dyn Write>,
    seq: u64,
    debuggee: Option<Debuggee>,
    /// Each file's breakpoints, as the editor gave them.
    lines: Vec<(PathBuf, Vec<u32>)>,
    ids: Vec<usize>,
    /// The tests to run, by index, and which is running.
    order: Vec<usize>,
    at: usize,
    halt: Option<Halt>,
    /// How many of the running test's printed lines were sent.
    sent: usize,
    refs: Vec<Vec<(String, Node)>>,
    outcomes: Vec<crate::tests::Outcome>,
}

impl Default for Session {
    fn default() -> Session {
        Session {
            luau: PathBuf::new(),
            out: Box::new(std::io::sink()),
            seq: 0,
            debuggee: None,
            lines: Vec::new(),
            ids: Vec::new(),
            order: Vec::new(),
            at: 0,
            halt: None,
            sent: 0,
            refs: Vec::new(),
            outcomes: Vec::new(),
        }
    }
}

impl Session {
    fn send(&mut self, mut m: Json) {
        self.seq += 1;
        if let Json::Obj(fields) = &mut m {
            fields.insert(0, ("seq".into(), Json::from(self.seq as usize)));
        }
        let body = m.write();
        let _ = write!(self.out, "Content-Length: {}\r\n\r\n{body}", body.len());
        let _ = self.out.flush();
    }

    fn respond(&mut self, req: &Json, body: Json) {
        self.send(obj![
            ("type", "response"),
            ("request_seq", req.at("seq").clone()),
            ("success", true),
            ("command", req.at("command").clone()),
            ("body", body),
        ]);
    }

    fn refuse(&mut self, req: &Json, message: &str) {
        self.send(obj![
            ("type", "response"),
            ("request_seq", req.at("seq").clone()),
            ("success", false),
            ("command", req.at("command").clone()),
            ("message", message),
            (
                "body",
                obj![(
                    "error",
                    obj![("id", 1u32), ("format", message), ("showUser", true)]
                )]
            ),
        ]);
    }

    fn event(&mut self, name: &str, body: Json) {
        self.send(obj![("type", "event"), ("event", name), ("body", body)]);
    }

    fn output(&mut self, text: &str) {
        self.event(
            "output",
            obj![("category", "stdout"), ("output", text.to_string())],
        );
    }

    /// Handles one request; true once the editor is done.
    fn handle(&mut self, req: &Json) -> bool {
        let args = req.at("arguments");
        match req.get_str("command").unwrap_or("") {
            "initialize" => self.respond(
                req,
                obj![
                    ("supportsConfigurationDoneRequest", true),
                    ("supportsTerminateRequest", true),
                    ("supportsEvaluateForHovers", true),
                ],
            ),
            "launch" => {
                let program = args.get_str("program").unwrap_or(".");
                match Debuggee::load(Path::new(program), &self.luau) {
                    Ok(d) => {
                        let only = args.get_str("test");
                        self.order = (0..d.tests.len())
                            .filter(|&i| only.is_none_or(|t| d.tests[i] == t))
                            .collect();
                        self.debuggee = Some(d);
                        self.respond(req, obj![]);
                        self.event("initialized", obj![]);
                    }
                    Err(e) => self.refuse(req, &e),
                }
            }
            "setBreakpoints" => {
                let path = PathBuf::from(args.at("source").get_str("path").unwrap_or(""));
                let lines: Vec<u32> = args
                    .at("breakpoints")
                    .arr()
                    .iter()
                    .filter_map(|b| b.at("line").num())
                    .map(|n| n as u32)
                    .collect();
                let placed: Vec<Json> = lines
                    .iter()
                    .map(
                        |&l| match self.debuggee.as_ref().and_then(|d| d.place(&path, l)) {
                            Some(at) => obj![("verified", true), ("line", at)],
                            None => obj![
                                ("verified", false),
                                ("line", l),
                                ("message", "no line of the tests off Roblox runs here")
                            ],
                        },
                    )
                    .collect();
                self.lines.retain(|(p, _)| *p != path);
                self.lines.push((path, lines));
                self.place_all();
                self.respond(req, obj![("breakpoints", placed)]);
            }
            "setExceptionBreakpoints" => self.respond(req, obj![("breakpoints", Vec::new())]),
            "configurationDone" => {
                self.respond(req, obj![]);
                self.at = 0;
                self.start();
            }
            "threads" => {
                let name = self.running().unwrap_or_else(|| "tests".into());
                self.respond(
                    req,
                    obj![("threads", vec![obj![("id", 1u32), ("name", name)]])],
                );
            }
            "stackTrace" => {
                let frames = self.frames();
                let n = frames.len();
                self.respond(req, obj![("stackFrames", frames), ("totalFrames", n)]);
            }
            "scopes" => {
                let frame = args.at("frameId").num().unwrap_or(0.0) as usize;
                let names = self.frame_names(frame);
                let r = self.keep(names);
                self.respond(
                    req,
                    obj![(
                        "scopes",
                        vec![obj![
                            ("name", "Locals"),
                            ("variablesReference", r),
                            ("expensive", false),
                        ]]
                    )],
                );
            }
            "variables" => {
                let r = args.at("variablesReference").num().unwrap_or(0.0) as usize;
                let kids = r
                    .checked_sub(1)
                    .and_then(|i| self.refs.get(i))
                    .cloned()
                    .unwrap_or_default();
                let vars: Vec<Json> = kids.into_iter().map(|(n, v)| self.variable(n, v)).collect();
                self.respond(req, obj![("variables", vars)]);
            }
            "evaluate" => {
                let frame = args.at("frameId").num().unwrap_or(1.0) as usize;
                let what = args.get_str("expression").unwrap_or("").trim().to_string();
                let found = self
                    .frame_names(frame.max(1))
                    .into_iter()
                    .find(|(n, _)| *n == what);
                match found {
                    Some((_, v)) => {
                        let text = v.text.clone();
                        let ty = v.ty.clone();
                        let r = if v.kids.is_empty() {
                            0
                        } else {
                            self.keep(v.kids)
                        };
                        self.respond(
                            req,
                            obj![("result", text), ("type", ty), ("variablesReference", r)],
                        );
                    }
                    None => self.refuse(req, &format!("`{what}` isn't a name here")),
                }
            }
            "continue" => {
                self.respond(req, obj![("allThreadsContinued", true)]);
                self.go(Step::Continue);
            }
            "next" => {
                self.respond(req, obj![]);
                self.go(Step::Next);
            }
            "stepIn" => {
                self.respond(req, obj![]);
                self.go(Step::In);
            }
            "stepOut" => {
                self.respond(req, obj![]);
                self.go(Step::Out);
            }
            "pause" => self.respond(req, obj![]),
            "terminate" => {
                self.respond(req, obj![]);
                self.event("terminated", obj![]);
            }
            "disconnect" => {
                self.respond(req, obj![]);
                return true;
            }
            other => {
                let message = format!("rivet debug doesn't do `{other}`");
                self.refuse(req, &message);
            }
        }
        false
    }

    fn running(&self) -> Option<String> {
        let d = self.debuggee.as_ref()?;
        d.tests.get(*self.order.get(self.at)?).cloned()
    }

    fn place_all(&mut self) {
        let Some(d) = &self.debuggee else {
            return;
        };
        let mut ids = Vec::new();
        for (path, lines) in &self.lines {
            for &l in lines {
                if let Some(at) = d.place(path, l) {
                    ids.extend(d.stops_at(path, at));
                }
            }
        }
        ids.sort_unstable();
        ids.dedup();
        self.ids = ids;
    }

    fn keep(&mut self, kids: Vec<(String, Node)>) -> usize {
        if kids.is_empty() {
            return 0;
        }
        self.refs.push(kids);
        self.refs.len()
    }

    fn variable(&mut self, name: String, v: Node) -> Json {
        let text = v.text.clone();
        let ty = v.ty.clone();
        let r = self.keep(v.kids);
        obj![
            ("name", name),
            ("value", text),
            ("type", ty),
            ("variablesReference", r),
        ]
    }

    fn frames(&self) -> Vec<Json> {
        let (Some(d), Some(h)) = (&self.debuggee, &self.halt) else {
            return Vec::new();
        };
        h.frames
            .iter()
            .enumerate()
            .map(|(i, f)| {
                let line = match (i, f.stop.and_then(|s| d.module.stops.get(s))) {
                    (0, Some(s)) => s.line,
                    _ => d.module.map.rivet_line(f.luau_line).unwrap_or(1),
                };
                let (name, path, line) = d.where_is(line);
                let mut function = d.function_at(f.luau_line);
                if let (true, Some(test)) = (function == "test", self.running()) {
                    function = format!("test({test:?})");
                }
                obj![
                    ("id", i + 1),
                    ("name", function),
                    ("line", line),
                    ("column", 1u32),
                    (
                        "source",
                        obj![
                            ("name", name),
                            ("path", path.to_string_lossy().into_owned())
                        ]
                    ),
                ]
            })
            .collect()
    }

    fn frame_names(&self, frame: usize) -> Vec<(String, Node)> {
        let (Some(d), Some(h)) = (&self.debuggee, &self.halt) else {
            return Vec::new();
        };
        frame
            .checked_sub(1)
            .and_then(|i| h.frames.get(i))
            .map_or_else(Vec::new, |f| d.names(f))
    }

    /// Runs the test at `self.at` from its start.
    fn start(&mut self) {
        self.sent = 0;
        self.halt = None;
        self.run(Step::Continue, 0, 0);
    }

    fn go(&mut self, step: Step) {
        match self.halt.take() {
            Some(h) => self.run(step, h.count, h.depth),
            None => self.start(),
        }
    }

    fn run(&mut self, step: Step, after: u64, depth: u32) {
        let (mut step, mut after, mut depth) = (step, after, depth);
        loop {
            let Some(d) = &self.debuggee else {
                return;
            };
            let Some(&test) = self.order.get(self.at) else {
                let failed = self.outcomes.iter().any(|o| !o.passed);
                let report = crate::tests::report(&self.outcomes);
                self.output(&report);
                self.event("terminated", obj![]);
                self.event("exited", obj![("exitCode", u32::from(failed))]);
                return;
            };
            let run = match d.run(test, step, after, depth, &self.ids) {
                Ok(r) => r,
                Err(e) => {
                    self.output(&format!("{e}\n"));
                    self.event("terminated", obj![]);
                    return;
                }
            };
            let new: Vec<String> = run.printed.iter().skip(self.sent).cloned().collect();
            self.sent = run.printed.len();
            if !new.is_empty() {
                self.output(&(new.join("\n") + "\n"));
            }
            if let Some(h) = run.halt {
                // A stop prints nothing after it: the lines it printed up to
                // there are the ones sent.
                let top = h.frames.first().and_then(|f| f.stop);
                let reason = if top.is_some_and(|t| self.ids.contains(&t)) {
                    "breakpoint"
                } else {
                    "step"
                };
                self.refs.clear();
                self.halt = Some(h);
                self.event(
                    "stopped",
                    obj![
                        ("reason", reason),
                        ("threadId", 1u32),
                        ("allThreadsStopped", true)
                    ],
                );
                return;
            }
            self.outcomes.push(run.outcome);
            self.at += 1;
            self.sent = 0;
            (step, after, depth) = (Step::Continue, 0, 0);
        }
    }
}

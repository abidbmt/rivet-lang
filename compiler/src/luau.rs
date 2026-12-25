//! The Luau writer: typed program to Luau text, and the line map beside it.
//!
//! The Luau is laid out for speed, not to look like the Rivet: an optimization
//! may move, merge or drop lines. The line map is what keeps errors pointing at
//! the Rivet line (hard limit 1 in plan.md).
//!
//! Rivet is made of expressions where Luau has statements: an `if` gives a
//! value, `x ?? return` leaves a function, an Instance is made with its
//! properties in one expression. Such an expression is written as statements
//! before the line that uses it, with its value in a local. Anything that
//! line works out before it, and that the statements could change, is put in
//! a local first, so everything still runs in the order written.

use crate::fast::{HashMap, HashSet};
use std::collections::BTreeSet;
use std::fmt::Write as _;

use crate::linemap::LineMap;
use crate::native::{Code, Native};
use crate::source::SourceFile;
use crate::storage::Storage;
use crate::tests::Reach;
use crate::typed::*;
use crate::types::{NEVER, Ty, TypeId};

mod entities;
pub mod exports;
mod gone;
mod hidden;
mod hides;
pub mod limits;
mod sending;
mod top;
pub(crate) mod wire;

pub use crate::typed::Side;

pub struct Luau {
    pub text: String,
    pub map: LineMap,
    /// It uses Roblox, so it runs only there, not on Luau's command line.
    pub roblox: bool,
    /// Each test's first and last line, as the line map counts them, so
    /// coverage leaves the tests' own lines out.
    pub tests: Vec<(u32, u32)>,
    /// The Luau line each Rivet function, handler, timer, `spawn` block and
    /// remote starts on, with its Rivet name, so a profile names them.
    pub functions: Vec<(u32, String)>,
    /// Files that go beside the module when it runs off Roblox, by their
    /// path from its folder: the tests' copy of the game's Luau packages.
    pub beside: Vec<(String, String)>,
    /// The typed module of each of the game's files Luau code can require,
    /// by its path in the side's `Rivet` folder (`exports::modules`).
    pub modules: Vec<(String, String)>,
    /// On Roblox, the server's `Packages` folder, which a test's task is sent
    /// as its binary input.
    pub packages: Option<crate::packages::tree::Item>,
    /// What the game keeps of its place (`project::kept`), which a test's
    /// task puts in its world before the game runs.
    pub kept: Vec<crate::project::Kept>,
    /// Where the Luau still passes one of Luau's limits after writing around
    /// them, at the Rivet line: each is a compile error.
    pub past: Vec<crate::diag::Diagnostic>,
    /// Each function's name in the Luau.
    pub fn_names: Vec<String>,
    /// In the tests' module `rivet debug` runs, each place it can stop, in
    /// the order of their ids (`crate::debug`).
    pub stops: Vec<crate::debug::Stop>,
    /// For writing around Luau's limits: the lines of each block written as
    /// a function's or a scope's, in the order reached, and each `let`
    /// declared as a Luau local, with the lines its statement took and its
    /// Luau name.
    regions: Vec<(u32, u32)>,
    lets: Vec<(u32, u32, LocalId, String)>,
    /// Each line that begins with `@native ` because `Native` keeps what it
    /// begins, with that: where native code has no room for all of them, the
    /// word goes, and nothing else of the text (`left_out`).
    natives: Vec<(u32, Kept)>,
    /// Values that took lines of their own where `needs_stmts` had said they
    /// don't, so what was written before them may be in the wrong order: the
    /// module is written again, knowing.
    surprises: HashSet<TExprId>,
}

/// What `Native` keeps, or leaves out for want of room.
enum Kept {
    Code(Code),
    /// The function that makes a struct's values, native while one of these
    /// makes one where code runs often (`hot_exprs`).
    Pool(Vec<TExprId>),
}

/// The word that has Roblox run a function as native code.
const NATIVE: &str = "@native ";

/// The lines of `natives` whose word goes, as `native` leaves out what they
/// begin.
fn left_out(p: &Program, native: &Native, natives: &[(u32, Kept)]) -> HashSet<u32> {
    let pools = natives.iter().any(|(_, k)| matches!(k, Kept::Pool(_)));
    let hot = if pools {
        hot_exprs(p, native)
    } else {
        Default::default()
    };
    let goes = natives.iter().filter(|(_, kept)| match kept {
        Kept::Code(c) => !native.keeps(*c),
        Kept::Pool(made) => !made.iter().any(|e| hot.contains(e)),
    });
    goes.map(|(line, _)| *line).collect()
}

/// `text` without `NATIVE` at the start of these lines.
fn without_native(text: &str, lines: &HashSet<u32>) -> String {
    let mut out = String::with_capacity(text.len());
    for (n, line) in (1..).zip(text.split_inclusive('\n')) {
        let (indent, code) = line.split_at(line.len() - line.trim_start_matches('\t').len());
        out.push_str(indent);
        out.push_str(match code.strip_prefix(NATIVE) {
            Some(rest) if lines.contains(&n) => rest,
            _ => code,
        });
    }
    out
}

/// Vector3's methods written with Luau's vector library, which Roblox runs as
/// fast calls, about 40% faster: each gives the same result as the method on
/// Roblox 0.750 for all 78,400 pairs of values tried, NaN and infinities
/// among them (bench/vector-twins/roblox.out). `Angle`, `Lerp`, `Max` and
/// `Min` differ on some, so they stay methods.
const VECTOR_TWINS: &[(&str, &str)] = &[
    ("Abs", "abs"),
    ("Ceil", "ceil"),
    ("Floor", "floor"),
    ("Sign", "sign"),
    ("Cross", "cross"),
    ("Dot", "dot"),
];

/// Vector3's methods that a test off Roblox has besides (`Vector3` in
/// `runtime::TESTS`), since a Luau vector has no methods of its own.
const VECTORS_OFF_ROBLOX: &[&str] = &["Lerp", "Max", "Min"];

/// Whether a method of a Vector3 runs off Roblox too.
pub fn vector_off_roblox(method: &str) -> bool {
    VECTOR_TWINS.iter().any(|(m, _)| *m == method) || VECTORS_OFF_ROBLOX.contains(&method)
}

/// Luau's reserved words, which no Luau local may be named.
const LUAU_KEYWORDS: &[&str] = &[
    "and", "break", "continue", "do", "else", "elseif", "end", "false", "for", "function", "if",
    "in", "local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while",
];

/// Globals the written Luau may name besides the ones the program reads. A
/// Rivet name that matches one is renamed, so the global is never hidden.
const LUAU_GLOBALS_USED: &[&str] = &[
    "print",
    "error",
    "require",
    "game",
    "script",
    "math",
    "string",
    "table",
    "task",
    "Instance",
    "Enum",
    "workspace",
    "plugin",
    "typeof",
    "type",
    "vector",
    "utf8",
    "buffer",
    "bit32",
    "os",
    "pcall",
    "tostring",
    "warn",
    "setmetatable",
];

pub fn write(program: &Program, file: &SourceFile, header: &str) -> Luau {
    write_side(program, &Storage::default(), file, header, Side::Server)
}

/// Whether any of the program runs on each player's client.
pub fn has_client(program: &Program) -> bool {
    // Functions alone run nowhere: a framework file's `client fn` that no
    // client code calls makes no client.
    program.body.stmts.iter().any(|s| {
        belongs(program, s, Side::Client, None)
            && !matches!(s, TStmt::Fn { f, .. } if program.fns[*f as usize].remote == Remote::No)
    })
}

/// Whether a top-level statement is written into this side's module, or
/// with `tests`, into the tests' module: only what the tests reach.
fn belongs(p: &Program, s: &TStmt, side: Side, tests: Option<&Reach>) -> bool {
    // The client with its stories: its names and functions, none of its
    // starting lines.
    if let Some(r) = tests
        && r.stories
    {
        return match s {
            TStmt::Client { .. } => false,
            TStmt::Fn { f, .. } if p.stories.contains(f) => true,
            _ => belongs(p, s, side, None),
        };
    }
    // The game, with its tests on Roblox.
    if let Some(r) = tests
        && r.on_roblox
    {
        if let TStmt::Fn { f, .. } = s
            && p.fns[*f as usize].test.is_some()
        {
            return r.roblox.iter().any(|(g, _)| g == f);
        }
        if let TStmt::Fn { f, .. } = s
            && p.fns[*f as usize].helper.is_some()
        {
            return side == Side::Server;
        }
        return belongs_here(p, s, side);
    }
    if let Some(r) = tests {
        return match s {
            TStmt::Fn { f, .. } => r.fns[*f as usize],
            TStmt::Let { local, .. } => r.locals[*local as usize],
            // The game's own lines that change what the tests read.
            _ => r.lines.contains(&s.span().start),
        };
    }
    if let TStmt::Fn { f, .. } = s
        && side == Side::Server
        && p.server_skips.get(*f as usize).copied().unwrap_or(false)
    {
        return false;
    }
    belongs_here(p, s, side)
}

/// Whether a top-level statement belongs on this side, whatever reaches it:
/// in a build with tests on Roblox, where a test may call what the game
/// doesn't.
fn belongs_here(p: &Program, s: &TStmt, side: Side) -> bool {
    match s {
        TStmt::Client { .. } => side == Side::Client,
        TStmt::Fn { f, .. } if p.fns[*f as usize].tests() => false,
        TStmt::Fn { f, .. } => match side {
            Side::Client => p.client_fns.get(*f as usize).copied().unwrap_or(false),
            _ => p.fns[*f as usize].side != Side::Client,
        },
        TStmt::Let { local, .. } => match side {
            Side::Client => p
                .client_locals
                .get(*local as usize)
                .copied()
                .unwrap_or(false),
            _ => p.locals[*local as usize].side != Side::Client,
        },
        _ => side != Side::Client,
    }
}

/// The module of one side: the server's, or each player's client's.
pub fn write_side(
    program: &Program,
    storage: &Storage,
    file: &SourceFile,
    header: &str,
    side: Side,
) -> Luau {
    write_module(program, storage, file, header, side, None)
}

/// The module `rivet test` runs off Roblox: the tests, what they reach, and
/// a runner that runs the test its first value names, or lists them all.
pub fn write_tests(
    program: &Program,
    storage: &Storage,
    file: &SourceFile,
    header: &str,
    reach: &Reach,
) -> Luau {
    write_module(program, storage, file, header, Side::Server, Some(reach))
}

/// The game's server module with its tests on Roblox, for a Luau execution
/// task: it gives back the tests, and a test player given to Roblox is its
/// stand-in Instance (`runtime::PLAY`).
/// The client's module with its stories, for `rivet story` on the stand-in
/// server: the client's names and functions, and a runner that shows the
/// story its first value names, or lists them all.
pub fn write_stories(
    program: &Program,
    storage: &Storage,
    file: &SourceFile,
    header: &str,
) -> Luau {
    let reach = Reach {
        stories: true,
        ..Reach::default()
    };
    write_module(program, storage, file, header, Side::Client, Some(&reach))
}

pub fn write_roblox_tests(
    program: &Program,
    storage: &Storage,
    file: &SourceFile,
    header: &str,
    reach: &Reach,
) -> Luau {
    write_module(program, storage, file, header, Side::Server, Some(reach))
}

fn write_module(
    program: &Program,
    storage: &Storage,
    file: &SourceFile,
    header: &str,
    side: Side,
    tests: Option<&Reach>,
) -> Luau {
    // Luau's own count, on what was written. The module's own names past it
    // go into tables (`top`), and a function past it moves the locals it
    // reads least into a table of its own, until none is or nothing more can
    // move.
    let mut reads = vec![0usize; program.locals.len()];
    for e in &program.exprs {
        if let TExprKind::Local(l) = e.kind {
            reads[l as usize] += 1;
        }
    }
    // Whether it takes `rivet_top` shows once it is written; a guess saves
    // writing a big game twice.
    let names = program
        .body
        .stmts
        .iter()
        .filter(|s| matches!(s, TStmt::Let { .. } | TStmt::Fn { .. }))
        .filter(|s| belongs(program, s, side, tests))
        .count();
    let mut spill = Spill {
        top: names as u32 > ROOM.locals,
        ..Spill::default()
    };
    let mut native = Native::of(program, |s| belongs(program, s, side, tests));
    let facts = Facts::of(program, file);
    let mut sure = false;
    let mut round = 0;
    loop {
        let mut out = write_with(
            program, &facts, storage, file, header, side, &spill, &native, tests,
        );
        if !out.surprises.is_empty() {
            // What was written before such a value may run after it, so it
            // is written again, knowing.
            spill.takes_lines.extend(out.surprises.drain());
            continue;
        }
        let mut read = limits::Read::new(&out.text);
        let moves = top::choose(&mut read, ROOM);
        if moves != spill.top && (moves || !sure) {
            // Written again, with the line that makes the tables or without.
            spill.top = moves;
            sure |= moves;
            continue;
        }
        let report = read.report(ROOM);
        if !report.past.is_empty() {
            if round < ROUNDS && spill.grow(program, storage, &out, &report, &reads) {
                round += 1;
                continue;
            }
            out.past = past_limits(&out, &read.report(limits::LUAU), file);
        }
        // What native code has no room for loses the word alone, so the
        // module is not written again for it.
        let mut lines = HashSet::default();
        let mut trimmed: Option<String> = None;
        loop {
            let text = trimmed.as_ref().unwrap_or(&out.text);
            let (sizes, all) = crate::native::sizes(text, &report.functions);
            if all <= crate::native::MOST
                || !native.trim(&sizes, &out.fn_names, all - crate::native::MOST)
            {
                break;
            }
            lines = left_out(program, &native, &out.natives);
            trimmed = Some(without_native(&out.text, &lines));
        }
        if spill.top {
            // `read` holds the places of the names in the whole text.
            out.text = without_native(&top::write(&out.text, &read), &lines);
        } else if let Some(text) = trimmed {
            out.text = text;
        }
        return out;
    }
}

/// How many times a module is written again, each time with more locals in
/// tables, before what is left past Luau's limits is an error.
const ROUNDS: usize = 8;

/// The limits the writer keeps the Luau under, a little below Luau's own:
/// what the count can't see, such as a call Luau inlines, has room.
const ROOM: limits::Limits = limits::Limits {
    locals: 190,
    registers: 245,
    upvalues: 190,
};

/// Luau takes a register for each term of a sum or a joined string, and two
/// more than its values for a string with values in it: past this many, the
/// writer builds it in pieces of this many, in the order written.
const PIECE: usize = 32;

/// Luau's parser reads each `elseif` a level deeper than the one before, and
/// stops at 1,000: past this many arms, a `match` goes on in another chain
/// after the first, which runs when none of the first's arms fit.
const ARMS: usize = 200;

/// The operators a chain of terms takes in turn, read from the left: `a + b
/// - c`, `a * b / c`, and joined strings.
fn chain_family(op: BinOp) -> Option<u8> {
    match op {
        BinOp::Add | BinOp::Sub => Some(0),
        BinOp::Mul | BinOp::Div | BinOp::FloorDiv | BinOp::Mod => Some(1),
        BinOp::Join => Some(2),
        _ => None,
    }
}

/// Each place the module still passes Luau's own limits, as an error at its
/// Rivet line.
fn past_limits(
    out: &Luau,
    report: &limits::Report,
    file: &SourceFile,
) -> Vec<crate::diag::Diagnostic> {
    // Where a line passes two limits, the one it names is the one the code
    // there can fix: a function's parameters take registers too.
    let mut passes: Vec<&limits::Past> = report.past.iter().collect();
    passes.sort_by_key(|p| p.limit == limits::Limit::Registers);
    let mut errors: Vec<crate::diag::Diagnostic> = Vec::new();
    for past in passes {
        let line = out.map.rivet_line(past.line).unwrap_or(1);
        let span = line_span(file, line);
        let (message, help) = match past.limit {
            limits::Limit::Locals => (
                "more than 200 values are alive here at once, and a Luau function keeps 200"
                    .to_string(),
                "Rivet moves `let`s past that into a table, but not parameters, loop names or a `match`'s names: take fewer, or split the function",
            ),
            limits::Limit::Registers => (
                format!(
                    "this needs {} registers at once, and a Luau function has 255",
                    past.count
                ),
                "a call with that many values, or values nested that deep: split it into parts",
            ),
            limits::Limit::Upvalues => (
                format!(
                    "this function reads {} names of the functions around it, and Luau allows 200",
                    past.count
                ),
                "pass some of them in a struct",
            ),
            limits::Limit::Depth => (
                "this is nested deeper than the 1,000 levels Luau reads".to_string(),
                "split it into functions",
            ),
        };
        if errors.iter().any(|d| d.span.start == span.start) {
            continue;
        }
        errors.push(crate::diag::Diagnostic::new(span, message).help(help));
    }
    errors
}

/// The span of Rivet line `line`, from its first character to its end.
fn line_span(file: &SourceFile, line: u32) -> crate::source::Span {
    let mut start = 0;
    for _ in 1..line {
        match file.text[start..].find('\n') {
            Some(i) => start += i + 1,
            None => break,
        }
    }
    let rest = &file.text[start..];
    let end = start + rest.find('\n').unwrap_or(rest.len());
    let first = start + (rest.len() - rest.trim_start_matches([' ', '\t']).len()).min(end - start);
    crate::source::Span::new(first, end.max(first + 1))
}

/// A chain's first term, then each step's operation, operator and term.
type Chain = (TExprId, Vec<(TExprId, BinOp, TExprId)>);

/// The locals of functions moved into tables of their own, and whether the
/// module makes `rivet_top` for its own names.
#[derive(Default)]
struct Spill {
    top: bool,
    /// Locals moved into the table of a block written as a function's or a
    /// scope's, by the order the writer reaches it (`Luau::regions`).
    inner: HashMap<LocalId, usize>,
    /// Each such block's table, by the name of its function.
    tables: HashMap<usize, String>,
    /// Values that turned out to take lines of their own, where
    /// `needs_stmts` had said they don't (`Luau::surprises`).
    takes_lines: HashSet<TExprId>,
}

impl Spill {
    /// More locals into tables, where `report` finds the Luau past `ROOM`:
    /// of each function past it, the `let`s holding a register there that are
    /// read least, as many as it is past by, and ten more. Gives whether any
    /// moved. A local made new each time round a loop, which a closure keeps,
    /// stays: a table would share it between the closures.
    fn grow(
        &mut self,
        p: &Program,
        storage: &Storage,
        out: &Luau,
        report: &limits::Report,
        reads: &[usize],
    ) -> bool {
        let mut moved = false;
        for past in &report.past {
            let limit = match past.limit {
                limits::Limit::Locals => ROOM.locals,
                limits::Limit::Registers => ROOM.registers,
                limits::Limit::Upvalues => ROOM.upvalues,
                limits::Limit::Depth => continue,
            };
            let need = past.count.saturating_sub(limit) as usize;
            // (reads, later first, the local, its block and function)
            let mut can: Vec<(usize, u32, LocalId, usize, usize)> = Vec::new();
            for &i in &past.holding {
                let local = &report.locals[i];
                // The module's own have had their turn (`top`).
                if local.function == 0 || local.fixed || (local.captured && local.in_loop) {
                    continue;
                }
                let Some(&(_, _, l, _)) = out.lets.iter().find(|(first, last, _, name)| {
                    *first <= local.line && local.line <= *last && *name == local.name
                }) else {
                    continue;
                };
                if self.inner.contains_key(&l)
                    || storage.columns.contains_key(&l)
                    || !matches!(p.locals[l as usize].made, Made::No | Made::Read)
                    || p.shows
                        .iter()
                        .any(|k| matches!(k, ShowKey::Local(m) if *m == l))
                {
                    continue;
                }
                let f = &report.functions[local.function];
                // The outermost block written inside the function that holds
                // the line: its table is in reach of all of it.
                let found = out
                    .regions
                    .iter()
                    .enumerate()
                    .filter(|(_, (first, last))| {
                        f.line < *first
                            && *last <= f.end
                            && *first <= local.line
                            && local.line <= *last
                    })
                    .min_by_key(|(_, (first, _))| *first);
                let Some((k, _)) = found else {
                    continue;
                };
                let later = u32::MAX - local.line;
                can.push((reads[l as usize], later, l, k, local.function));
            }
            if can.is_empty() || can.len() < need {
                // Moving them all would not be enough: the limit is passed by
                // something else, an error.
                continue;
            }
            can.sort();
            for (_, _, l, k, f) in can.into_iter().take(need + 10) {
                let name = report.functions[f].name.clone();
                self.tables.entry(k).or_insert_with(|| match name {
                    Some(n) if is_luau_name(&n) => format!("rivet_locals_{n}"),
                    _ => "rivet_locals".to_string(),
                });
                self.inner.insert(l, k);
                moved = true;
            }
        }
        moved
    }
}

/// What the writer asks of the whole program: it stays as it is however many
/// times the module is written, so each is worked out once.
struct Facts<'a> {
    /// Which functions can wait, so a thread that can't is timed.
    waiting: crate::waits::Waits,
    /// Names set from inside a function or a handler (`read_late`).
    set_from_inside: HashSet<LocalId>,
    /// The bounds of each struct's int field whose every value the program
    /// bounds (`ranges::int_fields`): a remote packs it in the bytes they
    /// need, alone or with the fields beside it.
    bounds: HashMap<(StructId, usize), crate::ranges::Bounds>,
    /// Functions that give their sums back untested: [`WholeFn`].
    whole_fns: HashMap<FnId, WholeFn>,
    /// The ints whose `-0` is made `0` ([`one_zero`]).
    one_zero: HashSet<TExprId>,
    /// Lists that never get shorter, or never change their length.
    lengths: crate::lists::Lengths,
    /// The bounds of int values, for an index that stays within a list.
    ranges: crate::ranges::Ranges<'a>,
    /// What code changes; made when first needed.
    analysis: std::cell::OnceCell<crate::effects::Analysis>,
}

impl<'a> Facts<'a> {
    fn of(p: &'a Program, file: &SourceFile) -> Facts<'a> {
        Facts {
            waiting: crate::waits::waiting_fns(p),
            set_from_inside: crate::effects::set_from_inside(p),
            bounds: match &p.bounds {
                Some(whole) => whole.clone(),
                None => crate::ranges::int_fields(p),
            },
            whole_fns: whole_fns(p, file),
            one_zero: one_zero(p),
            lengths: crate::lists::Lengths::of(p),
            ranges: crate::ranges::Ranges::of(p),
            analysis: std::cell::OnceCell::new(),
        }
    }
}

#[allow(clippy::too_many_arguments)]
fn write_with<'a>(
    program: &'a Program,
    facts: &'a Facts<'a>,
    storage: &'a Storage,
    file: &'a SourceFile,
    header: &str,
    side: Side,
    spill: &'a Spill,
    native: &'a Native,
    tests: Option<&Reach>,
) -> Luau {
    let testing = tests.is_some_and(|r| !r.on_roblox && !r.stories);
    let story = tests.is_some_and(|r| r.stories);
    let mut reserved = reserved_names(program);
    for n in ["Vector3", "Vector2", "Color3", "CFrame"] {
        reserved.insert(n.to_string());
    }
    // Names the written Luau makes for itself.
    // A product has no RemoteEvent: Roblox's purchase prompt stands for it.
    let remotes: Vec<FnId> = (0..program.fns.len() as FnId)
        .filter(|&f| {
            program.fns[f as usize].remote != Remote::No
                && program.fns[f as usize].product.is_none()
        })
        .collect();
    let mut remote_names = vec![None; program.fns.len()];
    for &f in &remotes {
        remote_names[f as usize] = Some(format!("remote_{}", program.fns[f as usize].name));
    }
    let own = own_names(program);
    let mut case_consts = HashMap::default();
    for e in &program.exprs {
        if let TExprKind::NewCase(en, c, vs) = &e.kind
            && vs.is_empty()
            && program.enums[*en as usize].has_data()
            && !case_consts.contains_key(&(*en, *c))
        {
            let def = &program.enums[*en as usize];
            let n = format!("{}_{}", def.name, def.cases[*c as usize].name);
            let n = free_name(&game_name(&n, &own), &reserved, &HashSet::default());
            reserved.insert(n.clone());
            case_consts.insert((*en, *c), n);
        }
    }
    let once = if storage.made_once {
        made_once(program, &mut reserved)
    } else {
        Vec::new()
    };
    // A struct whose table the Luau keeps in a local of the struct's name.
    let struct_names: Vec<String> = program
        .structs
        .iter()
        .map(|s| {
            if !(s.saved || s.per_player || s.entity.is_some()) {
                return s.name.clone();
            }
            let n = free_name(&game_name(&s.name, &own), &reserved, &HashSet::default());
            reserved.insert(n.clone());
            n
        })
        .collect();
    // Two files may each have a function of the same name: the later is
    // renamed, since the Luau is one module. The game's are named before
    // the framework's, so a game's `step` stays `step`.
    let framework = |span: crate::source::Span| {
        crate::framework::owns(&file.parts[file.part_at(span.start)].name)
    };
    let mut fn_taken = reserved.clone();
    let mut fn_order: Vec<usize> = (0..program.fns.len()).collect();
    fn_order.sort_by_key(|&i| framework(program.fns[i].span));
    let dones: HashSet<FnId> = program.dones().collect();
    let mut fn_named: Vec<(usize, String)> = fn_order
        .into_iter()
        .map(|i| (i, &program.fns[i]))
        .map(|(i, f)| {
            // A method, `Signal.fire`, is the local function `Signal_fire`;
            // an operator's, `Money.+`, is `Money_add`, by Luau's metamethods.
            let name = match f.name.rsplit_once('.') {
                Some((owner, op)) if crate::check::is_operator(op) => {
                    let word = match op {
                        "+" => "add",
                        "-" if f.params.len() == 1 => "unm",
                        "-" => "sub",
                        "*" => "mul",
                        "/" => "div",
                        "//" => "idiv",
                        "%" => "mod",
                        _ => "pow",
                    };
                    format!("{owner}_{word}")
                }
                _ => f.name.replace('.', "_"),
            };
            let done = f.ruling.is_none() && dones.contains(&(i as FnId));
            let name = if done { format!("{name}_done") } else { name };
            let n = free_name(&game_name(&name, &own), &fn_taken, &HashSet::default());
            fn_taken.insert(n.clone());
            (i, n)
        })
        .collect();
    fn_named.sort();
    let fn_names: Vec<String> = fn_named.into_iter().map(|(_, n)| n).collect();
    // A local never takes a function's name: the functions are named at the
    // top, and a local of the same name would hide one.
    let mut for_locals = reserved.clone();
    for_locals.extend(fn_names.iter().cloned());
    let mut names = local_names(program, &for_locals, &|l: &Local| framework(l.span));
    // Each block's table takes a name no other takes, and each of its
    // locals a field of its own: two locals of one name may both be there.
    let mut tables = HashMap::default();
    if !spill.inner.is_empty() {
        let mut taken: HashSet<String> = for_locals.clone();
        taken.extend(names.iter().cloned());
        taken.extend(program.locals.iter().map(|l| l.name.clone()));
        let mut regions: Vec<(&usize, &String)> = spill.tables.iter().collect();
        regions.sort();
        for (&k, base) in regions {
            let n = free_name(base, &taken, &HashSet::default());
            taken.insert(n.clone());
            reserved.insert(n.clone());
            for_locals.insert(n.clone());
            tables.insert(k, n);
        }
        let mut inner: Vec<(&LocalId, &usize)> = spill.inner.iter().collect();
        inner.sort();
        let mut fields: HashMap<usize, HashSet<String>> = HashMap::default();
        for (&l, k) in inner {
            let used = fields.entry(*k).or_default();
            let field = free_name(&names[l as usize], used, &HashSet::default());
            used.insert(field.clone());
            names[l as usize] = format!("{}.{field}", tables[k]);
        }
    }
    // A loop over a list kept one list per field names each column it uses
    // `<list>_<field>`, a name no Rivet name or other column takes.
    let mut taken: HashSet<String> = for_locals.clone();
    taken.extend(names.iter().cloned());
    taken.extend(program.locals.iter().map(|l| l.name.clone()));
    let mut cols = HashMap::default();
    let mut lists: Vec<(&LocalId, &StructId)> = storage.columns.iter().collect();
    lists.sort();
    for (&l, &s) in lists {
        for key in storage.keys(program, s) {
            let n = free_name(
                &format!("{}_{key}", names[l as usize]),
                &taken,
                &HashSet::default(),
            );
            taken.insert(n.clone());
            cols.insert((l, key), n);
        }
    }
    let body = Block {
        stmts: program
            .body
            .stmts
            .iter()
            .filter(|s| belongs(program, s, side, tests))
            .cloned()
            .collect(),
        tail: None,
    };
    let mut w = Writer {
        p: program,
        facts,
        logs: uses_roblox(program) || side == Side::Client,
        hides: hides::hides(program, &names),
        names,
        fn_names,
        early: HashSet::default(),
        file,
        text: String::new(),
        map: LineMap::for_file(file),
        indent: 0,
        temps: 0,
        at: 0,
        side,
        remote_names,
        case_consts,
        declared_cases: HashMap::default(),
        once_values: HashMap::default(),
        walk: None,
        kept: HashMap::default(),
        checks: Vec::new(),
        kid_reads: Vec::new(),
        struct_names,
        storage,
        cols,
        followed: HashSet::default(),
        clock_follows: false,
        ticks: HashMap::default(),
        tick_order: Vec::new(),
        tick_fields: HashMap::default(),
        ticks_written: 0,
        at_top: false,
        row_each: None,
        row: None,
        patch_rows: false,
        order_rows: false,
        own_rows: false,
        listens: false,
        gone: gone::Gone::default(),
        stays_here: false,
        hidden: hidden::Hidden::default(),
        costs: false,
        always: false,
        spilled: spill.inner.keys().copied().collect(),
        regions: Vec::new(),
        lets: Vec::new(),
        tables,
        testing,
        marked: HashSet::default(),
        voices: false,
        story,
        play: tests.is_some_and(|r| r.on_roblox),
        debug: tests
            .filter(|r| r.debug)
            .map(|_| crate::debug::scopes(program)),
        stops: Vec::new(),
        covered: HashSet::default(),
        gives: crate::types::UNIT,
        fresh: HashSet::default(),
        rows: HashMap::default(),
        columns: HashMap::default(),
        slot_params: HashMap::default(),
        unchecked: HashSet::default(),
        taken,
        own_shows: HashMap::default(),
        again_names: HashMap::default(),
        again_unread: HashSet::default(),
        given_fns: HashMap::default(),
        input_watches: Vec::new(),
        frames: Vec::new(),
        given: HashMap::default(),
        lines: 0,
        takes_lines: &spill.takes_lines,
        surprises: HashSet::default(),
        placed: Default::default(),
        functions: Vec::new(),
        native,
        natives: Vec::new(),
        unsent: HashMap::default(),
        sends: false,
        fuses: HashMap::default(),
        fuse: None,
        hears: HashMap::default(),
        hear: None,
        ent: Vec::new(),
        heard_row: 0,
        fn_text: 0,
        promoted: Vec::new(),
        tested: vec![HashSet::default()],
    };
    // Studio checks and lints every script with no `--!` line; Rivet has
    // checked this one already. Luau's level 2 inlines local functions. Live
    // games run at 2 already, and Studio's tests at 1 unless a script asks
    // (decisions.md).
    w.line("--!nocheck");
    w.line("--!nolint");
    // `rivet debug` shows every function's frame: Luau inlines none at 1.
    w.line(if w.debug.is_some() {
        "--!optimize 1"
    } else {
        "--!optimize 2"
    });
    w.line(header);
    if spill.top {
        // Luau keeps 200 locals at most: the names read least live here.
        w.line(&format!("local {} = {{}}", top::TABLE));
    }
    let mut used = Vec::new();
    for s in &body.stmts {
        program.each_expr_in_stmt(s, &mut |e| used.push(e));
    }
    if testing {
        // With no test picked, their names, before any line of the game runs.
        w.line("if (...) == nil then");
        w.indent += 1;
        for s in &body.stmts {
            if let TStmt::Fn { f, .. } = s
                && let Some(name) = &program.fns[*f as usize].test
            {
                let mut n = String::new();
                string(&mut n, name);
                w.line(&format!("print({n})"));
            }
        }
        w.line("return nil");
        w.indent -= 1;
        w.line("end");
        if w.debug.is_some() {
            w.lines(crate::debug::HOOK);
        }
        w.lines(crate::runtime::EXPECT);
        if !program.benches.is_empty() {
            w.lines(crate::runtime::BENCH);
        }
        w.lines(crate::runtime::WHERE);
        w.lines(crate::runtime::TESTS);
    } else if w.play {
        w.lines(crate::runtime::EXPECT);
        if !program.benches.is_empty() {
            w.lines(crate::runtime::BENCH_ONCE);
        }
    }
    // The tests that can end without checking anything: what each says of
    // it, after its function in the tests' list.
    let mut unsure: HashMap<&str, String> = HashMap::default();
    if testing || w.play {
        for s in &body.stmts {
            if let TStmt::Fn { f, .. } = s
                && !program.benches.contains(f)
                && let Some(name) = &program.fns[*f as usize].test
                && let Some(checks) = unsure_checks(program, &program.fns[*f as usize].body)
            {
                // The test's own first, else its first helper's.
                let own = program.fns[*f as usize].span;
                let first = checks.iter().map(|&e| program.expr(e).span);
                let first = first
                    .min_by_key(|s| (s.start < own.start || s.start > own.end, s.start))
                    .unwrap();
                let at = w.place_of(first);
                unsure.insert(name, format!(", false, {at}, rivet_checked"));
                w.marked.extend(checks);
            }
        }
    }
    if !unsure.is_empty() {
        w.line("local rivet_checked = { false }");
    }
    // The tests that begin with an empty game, by number.
    if (testing || w.play) && program.fns.iter().any(|f| f.empty) {
        let here = body.stmts.iter().filter_map(|s| match s {
            TStmt::Fn { f, .. } if program.fns[*f as usize].test.is_some() => {
                Some(program.fns[*f as usize].empty)
            }
            _ => None,
        });
        let empty: Vec<String> = (1..)
            .zip(here)
            .filter(|(_, e)| *e)
            .map(|(i, _)| format!("[{i}] = true"))
            .collect();
        let pick = if testing {
            "tonumber((...))"
        } else {
            "rivet_play.pick"
        };
        w.line(&format!(
            "local {} = not ({{ {} }} :: any)[{pick}]",
            crate::tests::FULL,
            empty.join(", ")
        ));
    }
    for s in services(program, &used) {
        w.line(&format!("local {s} = game:GetService(\"{s}\")"));
    }
    // A play build's numbers, which `rivet dev` can change in a match.
    if !program.numbers.is_empty() {
        w.line(&crate::numbers::table(&program.numbers));
        if testing {
            w.lines(crate::runtime::NUMBERS_KEPT);
        } else {
            w.lines(&crate::runtime::numbers(side == Side::Server));
        }
    }
    // Each Luau package this side calls, from the side's own `Packages`
    // folder; off Roblox, the tests' copy of it beside their module.
    let packages = packages_used(program, &used);
    let api = crate::roblox::api();
    if testing
        && packages
            .iter()
            .any(|a| api.libraries[api.library_index[a]].place.is_none())
    {
        w.line(&format!(
            "do local r = require(\"./Packages/{}\"); r.task, r.warn, r.os, r.Vector3 = task, warn, os, Vector3 end",
            crate::packages::STAND_IN_MODULE
        ));
    }
    // A Luau module the game runs for what it does, as the game starts,
    // in the order written, before any it calls; tests run without them.
    if side == Side::Server && tests.is_none() {
        for path in &program.runs {
            w.line(&format!("require(\"{path}\")"));
        }
    }
    let mut place_modules = Vec::new();
    for alias in packages {
        let lib = &api.libraries[api.library_index[&alias]];
        if let Some(path) = &lib.place {
            place_modules.push((alias, path.clone(), lib.functions.clone()));
        } else if testing {
            w.line(&format!("local {alias} = require(\"./Packages/{alias}\")"));
        } else {
            w.line(&format!(
                "local {alias} = require(script.Parent.Packages.{alias})"
            ));
        }
    }
    // A Luau module of the place, by its path, checked at once for each
    // function the game says it has.
    if !place_modules.is_empty() {
        w.lines(crate::runtime::LUAU_MODULE);
    }
    for (alias, path, fns) in place_modules {
        let mut names = String::new();
        for (name, _) in &fns {
            let _ = write!(names, ", \"{name}\"");
        }
        w.line(&format!(
            "local {alias} = rivet_luau_module(require(\"{path}\"), \"{path}\"{names})"
        ));
    }
    let past_end = used.iter().any(|&e| {
        matches!(program.expr(e).kind, TExprKind::ListIndex(..))
            && !program.proven.in_range.contains(&e)
    }) || has_list_write(program, &body);
    if past_end {
        w.lines(crate::runtime::PAST_END);
    }
    let defer = uses_defer(program, &body);
    if defer {
        w.lines(crate::runtime::DEFER);
    }
    // Every thread this side starts reports a stop with its Rivet lines.
    let blocks = used.iter().any(|&e| {
        matches!(program.expr(e).kind, TExprKind::Closure { .. })
            && matches!(program.types.get(program.expr(e).ty), Ty::Block(_))
    });
    // What follows the clock runs every frame, on a thread of its own.
    let clocked = |shows: &[u32]| {
        (shows.iter()).any(|&i| matches!(program.shows[i as usize], ShowKey::Clock))
    };
    let on_clock = used.iter().any(|&e| match &program.expr(e).kind {
        TExprKind::Follow(shows, _)
        | TExprKind::Remake { shows, .. }
        | TExprKind::Given(shows, _) => clocked(shows),
        _ => false,
    });
    let threads = !testing && (blocks || on_clock || uses_threads(program, &body, side));
    // The line that reads its own number; `RIVET_LINE` becomes it once the
    // parts are spaced apart.
    let mut own_line = None;
    if threads {
        own_line = Some(w.text.lines().count() + 3);
        w.heard_row = w.heard_row();
        let events = body
            .stmts
            .iter()
            .any(|s| matches!(s, TStmt::Fn { f, .. } if program.fns[*f as usize].event));
        w.lines(&crate::runtime::threads(defer, w.heard_row, events));
    }
    if used.iter().any(|&e| {
        matches!(&program.expr(e).kind, TExprKind::Call(f, _)
            if matches!(program.types.get(program.expr(*f).ty), Ty::Block(_)))
    }) {
        w.lines(crate::runtime::RUN);
    }
    if w.logs && used.iter().any(|&e| logged(program, e).is_some()) {
        w.lines(crate::runtime::LOGS);
    }
    if used.iter().any(|&e| checked_division(program, e)) {
        w.lines(crate::runtime::NONZERO);
    }
    for (path, _, text) in crate::runtime::LERPS {
        let is = |e: TExprId| matches!(&program.expr(e).kind, TExprKind::Static(p, _) if p == path);
        if used.iter().any(|&e| is(e)) {
            w.lines(text);
        }
    }
    if used.iter().any(|&e| whole_call(program, e)) {
        w.lines(crate::runtime::WHOLE);
    }
    if used
        .iter()
        .any(|&e| matches!(program.expr(e).kind, TExprKind::ListRemove(..)))
    {
        w.lines(crate::runtime::LIST_REMOVE);
    }
    if used
        .iter()
        .any(|&e| matches!(program.expr(e).kind, TExprKind::Sort(..)))
    {
        w.lines(crate::runtime::SORT);
    }
    if used.iter().any(|&e| {
        matches!(program.expr(e).kind, TExprKind::Retain(l, f) | TExprKind::Sort(l, f)
            if w.may_resize(l, f))
    }) {
        w.lines(crate::runtime::TAKEN);
    }
    if used
        .iter()
        .any(|&e| matches!(program.expr(e).kind, TExprKind::MapLen(_)))
    {
        w.lines(crate::runtime::MAP_LEN);
    }
    for (b, text) in [
        (Builtin::ParseInt, crate::runtime::INT_PARSE),
        (Builtin::ParseNumber, crate::runtime::NUMBER_PARSE),
        (Builtin::Quote, crate::runtime::QUOTE),
        (Builtin::SubList, crate::runtime::SUB_LIST),
        (Builtin::Escape, crate::runtime::RICH),
        (Builtin::Hex, crate::runtime::HEX),
    ] {
        if used
            .iter()
            .any(|&e| matches!(program.expr(e).kind, TExprKind::Builtin(x, _) if x == b))
        {
            w.lines(text);
        }
    }
    let used_static = |name: &str| {
        used.iter()
            .any(|&e| matches!(&program.expr(e).kind, TExprKind::Static(path, _) if path == name))
    };
    let mut made: BTreeSet<StructId> = used
        .iter()
        .filter_map(|&e| match program.expr(e).kind {
            TExprKind::NewStruct(s, _) if program.structs[s as usize].value => Some(s),
            _ => None,
        })
        .collect();
    // A `Sending` makes those it reads: no remote carries one.
    let reads: BTreeSet<StructId> = if used_static("rivet_sends") {
        let carried = program.carried.keys();
        let structs = carried.filter_map(|&ty| match *program.types.get(ty) {
            Ty::Struct(s, _) if program.structs[s as usize].value => Some(s),
            _ => None,
        });
        structs.collect()
    } else {
        BTreeSet::new()
    };
    made.extend(&reads);
    if !made.is_empty() {
        let used_set: HashSet<TExprId> = used.iter().copied().collect();
        let once: Vec<&(String, Vec<TExprId>)> = once
            .iter()
            .filter(|(_, es)| es.iter().any(|e| used_set.contains(e)))
            .collect();
        let made_once: HashSet<TExprId> =
            once.iter().flat_map(|(_, es)| es.iter().copied()).collect();
        let hot = hot_exprs(program, w.native);
        w.lines(crate::runtime::VALUE_POOL);
        for &s in &made {
            // Made where code runs often: native, as the code there is.
            let made = used.iter().copied().filter(|&e| {
                matches!(program.expr(e).kind, TExprKind::NewStruct(x, _) if x == s)
                    && !made_once.contains(&e)
            });
            let made: Vec<TExprId> = made.filter(|e| hot.contains(e)).collect();
            let read = reads.contains(&s);
            if !read && !made.is_empty() {
                // The line after the pool's own.
                let line = w.map.lines.len() as u32 + 2;
                w.natives.push((line, Kept::Pool(made.clone())));
            }
            w.lines(&value_pool(program, s, read || !made.is_empty()));
        }
        for (name, es) in once {
            let text = w.value(es[0]).text;
            w.line(&format!("local {name} = {text}"));
            for &e in es {
                w.once_values.insert(e, name.clone());
            }
        }
    }
    if used.iter().any(|&e| {
        matches!(program.expr(e).kind, TExprKind::NewSet(l)
            if !matches!(program.expr(l).kind, TExprKind::NewList(_)))
    }) {
        w.lines(crate::runtime::SET_OF);
    }
    if used
        .iter()
        .any(|&e| is_call(program, e) && optional_tuple(program, program.expr(e).ty).is_some())
    {
        w.lines(crate::runtime::TUPLE);
    }
    let results = used.iter().any(|&e| {
        matches!(program.types.get(program.expr(e).ty), Ty::Result(..))
            || matches!(program.expr(e).kind, TExprKind::TryCall(_))
    });
    if results {
        w.lines(crate::runtime::RESULT);
    }
    // The entity structs this side's code uses, each one table of columns.
    let mut entities: Vec<StructId> = Vec::new();
    for &e in &used {
        let x = program.expr(e);
        let sid = match &x.kind {
            TExprKind::EntityAdd(s, _)
            | TExprKind::EntityRemove(s, _)
            | TExprKind::EntityHas(s, _)
            | TExprKind::EntityLen(s)
            | TExprKind::Entities(s) => Some(*s),
            _ => match program.types.get(x.ty) {
                Ty::Entity(s) => Some(*s),
                _ => None,
            },
        };
        if let Some(s) = sid
            && !entities.contains(&s)
        {
            entities.push(s);
        }
    }
    entities.sort();
    if entities.iter().any(|s| !program.grouped.contains(s)) {
        w.lines(crate::runtime::ENTITIES);
    }
    for &s in &entities {
        if program.grouped.contains(&s) {
            w.group_table(s);
        } else {
            w.entity_table(s);
        }
    }
    let tag_kinds = |e: &TExprId| {
        matches!(
            program.expr(*e).kind,
            TExprKind::AsTag(..)
                | TExprKind::Attr(..)
                | TExprKind::AttrWait(..)
                | TExprKind::SetAttr(..)
                | TExprKind::TagAdd(..)
                | TExprKind::TagRemove(..)
                | TExprKind::TagSignal(..)
                | TExprKind::Tagged(_)
        )
    };
    let tags = !testing && used.iter().any(tag_kinds);
    // Whether a tag struct set here has texts that may be too long together.
    let asked = used.iter().any(|&e| match program.expr(e).kind {
        TExprKind::SetAttr(_, s, ..) | TExprKind::TagAdd(s, ..) => {
            crate::attributes::may_pass(program, s)
        }
        _ => false,
    });
    // What this side's properties and blocks follow, and the saved structs a
    // client reads as `.mine`.
    let mut followed: HashSet<u32> = HashSet::default();
    let mut mirrored: Vec<StructId> = Vec::new();
    let mut keyed_rows = false;
    let mut patch_rows = false;
    let mut order_rows = false;
    let mut own_rows = false;
    for &e in &used {
        match &program.expr(e).kind {
            TExprKind::Remake {
                shows,
                keyed: true,
                itself,
                fields,
                order,
                ..
            } if !shows.is_empty() => {
                keyed_rows = true;
                patch_rows |= !fields.is_empty();
                order_rows |= order.is_some();
                own_rows |= itself;
                followed.extend(shows.iter().copied())
            }
            TExprKind::Follow(shows, _)
            | TExprKind::Remake { shows, .. }
            | TExprKind::Given(shows, _) => followed.extend(shows.iter().copied()),
            TExprKind::SavedMine(s) if side == Side::Client && !mirrored.contains(s) => {
                mirrored.push(*s)
            }
            _ => {}
        }
    }
    mirrored.sort();
    for (s, shows) in &program.mine_shows {
        if mirrored.contains(s) {
            followed.extend(shows.iter().copied());
        }
    }
    w.followed = followed.clone();
    w.clock_follows = followed
        .iter()
        .any(|&i| matches!(program.shows[i as usize], ShowKey::Clock));
    let hears = (followed.iter()).any(|&i| matches!(program.shows[i as usize], ShowKey::Heard));
    w.listens = hears;
    w.gone = gone::Gone::new(program);
    // A story shows its screen whether it is switched on or not, and so
    // nothing in one waits.
    if side == Side::Client && !testing && !story && w.clock_follows {
        let changes = |e| w.analysis().node(program, e);
        w.hidden = hidden::Hidden::new(program, &changes, &used);
    }
    w.costs = threads && w.clock_follows;
    let screens = crate::runtime::Screens {
        waits: w.hidden.any(),
        costs: w.costs,
        hears,
        gone: used.iter().any(|&e| match &program.expr(e).kind {
            TExprKind::Follow(_, f) | TExprKind::RowField(_, f) => w.gone.reads(program, *f),
            TExprKind::Remake {
                shows, body, part, ..
            } => {
                !shows.is_empty()
                    && std::iter::once(body)
                        .chain(part)
                        .any(|&f| w.gone.reads(program, f))
            }
            _ => false,
        }),
    };
    w.patch_rows = patch_rows;
    w.order_rows = order_rows;
    w.own_rows = own_rows;
    w.stays_here = screens.gone;
    // A followed `var` of a function or block has a set of its own; the
    // top level's are in `rivet_shows`, made once.
    let top: HashSet<LocalId> = program
        .body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Let { local, .. } => Some(*local),
            _ => None,
        })
        .collect();
    let mut own: Vec<LocalId> = followed
        .iter()
        .filter_map(|&i| match program.shows[i as usize] {
            ShowKey::Local(l) if !top.contains(&l) && !w.spilled.contains(&l) => Some(l),
            _ => None,
        })
        .collect();
    own.sort();
    for l in own {
        let n = free_name(
            &format!("{}_shows", w.names[l as usize]),
            &w.taken,
            &HashSet::default(),
        );
        w.taken.insert(n.clone());
        w.own_shows.insert(l, n);
    }
    // A parameter a screen follows comes with a function that works its
    // value out again and the sets that value follows; a `let` a screen
    // reads, with the function alone.
    let mut again: Vec<(LocalId, bool)> = program
        .lazy
        .values()
        .flatten()
        .map(|&l| (l, true))
        .chain(program.again.iter().map(|&l| (l, false)))
        .collect();
    again.sort();
    for (l, given) in again {
        let base = program.locals[l as usize].name.clone();
        let get = free_name(&format!("{base}_get"), &w.taken, &HashSet::default());
        w.taken.insert(get.clone());
        let sets = if given {
            let n = free_name(&format!("{base}_sets"), &w.taken, &HashSet::default());
            w.taken.insert(n.clone());
            n
        } else {
            String::new()
        };
        w.again_names.insert(l, (get, sets));
    }
    // A `let` read only inside what works it out again needs no local.
    let mut inside: HashMap<LocalId, HashSet<TExprId>> = HashMap::default();
    for (&f, ls) in &program.rebinds {
        let mut ids = Vec::new();
        program.each_expr(f, &mut |x| ids.push(x));
        for &l in ls {
            inside.entry(l).or_default().extend(ids.iter().copied());
        }
    }
    w.again_unread = program.again.clone();
    for (i, x) in program.exprs.iter().enumerate() {
        if let TExprKind::Local(l) = x.kind
            && program.again.contains(&l)
            && !inside
                .get(&l)
                .is_some_and(|ids| ids.contains(&(i as TExprId)))
        {
            w.again_unread.remove(&l);
        }
    }
    // `let glow = Highlight(...) until round`: an Instance tied, to a
    // `Lifetime` or to another Instance, in a table that destroys it.
    w.sends = used_static("rivet_sends");
    let until = uses_until(program, &body)
        || used_static("rivet_until")
        || !followed.is_empty()
        || used.iter().any(|&e| {
            matches!(program.expr(e).kind, TExprKind::Animate(_, _, Some(u)) if program.expr(u).ty != crate::types::LIFETIME)
        });
    if until {
        w.lines(&crate::runtime::until(defer && threads));
    }
    // `Moment.now()` reads the frame's moment while what follows the clock
    // is worked out, and Roblox's server time at any other time.
    if w.clock_follows {
        w.line("local rivet_clock: number? = nil");
    }
    // A state machine's checks, and the lifetimes of its places' cases.
    let mut checked_enums: BTreeSet<EnumId> = BTreeSet::new();
    let mut states = false;
    for &e in &used {
        match &program.expr(e).kind {
            TExprKind::Builtin(Builtin::Go, args) if !program.goes_proven.contains(&e) => {
                if let TExprKind::Number(n) = program.expr(args[0]).kind {
                    checked_enums.insert(n as EnumId);
                }
            }
            TExprKind::Builtin(Builtin::Went, args) => {
                if let TExprKind::Number(n) = program.expr(args[0]).kind
                    && program.lived.contains(&(n as EnumId))
                {
                    states = true;
                }
            }
            TExprKind::Builtin(Builtin::StateLife, _) => states = true,
            _ => {}
        }
    }
    if !checked_enums.is_empty() {
        w.lines(crate::runtime::GO);
        for eid in checked_enums {
            w.lines(&goes_table(program, eid));
        }
    }
    if states
        || used
            .iter()
            .any(|&e| program.expr(e).ty == crate::types::LIFETIME)
    {
        w.lines(&crate::runtime::life(defer && threads, until));
    }
    if states {
        w.lines(crate::runtime::STATE_LIFE);
    }
    let mine_sent = side == Side::Server
        && !testing
        && !program.mine_shows.is_empty()
        && program.structs.iter().any(|s| s.saved || s.per_player);
    let syncs = side == Side::Server && !testing && !program.synced.is_empty();
    let saves = side == Side::Server && !testing && program.structs.iter().any(|s| s.saved);
    // An `if` or `match` whose head gives names too.
    let named = used.iter().any(|&e| w.head_gives(e).is_some());
    if keyed_rows || named || mine_sent || syncs || saves {
        w.lines(crate::runtime::SAME);
    }
    if syncs {
        w.lines(crate::runtime::SYNC);
    }
    if tags && followed.is_empty() {
        w.lines(&crate::runtime::tags(asked));
    }
    if !followed.is_empty() {
        w.plan_ticks(&body);
        if screens.costs {
            w.lines(crate::runtime::hidden::COSTS);
        }
        // Each screen has columns of its own for a line's properties, so
        // what waits knows them all.
        if screens.waits || !w.tick_order.is_empty() {
            let lists: Vec<String> = w
                .tick_order
                .iter()
                .map(|v| {
                    let t = &w.ticks[v];
                    format!(
                        "{{ {} }}",
                        vec!["{}"; 3 + t.caps.len() + t.fields.len()].join(", ")
                    )
                })
                .collect();
            let lists = format!("{{ {} }}", lists.join(", ")).replace("{  }", "{}");
            w.line(&format!(
                "local rivet_ticks: {{ {{ {{ any }} }} }} = {lists}"
            ));
            if screens.costs {
                let names: Vec<String> = w
                    .tick_order
                    .iter()
                    .map(|v| w.named_at(&format!("`{}`", w.ticks[v].prop), program.expr(*v).span))
                    .collect();
                let names = format!("{{ {} }}", names.join(", ")).replace("{  }", "{}");
                w.line(&format!("local rivet_tick_names = {names}"));
            }
        }
        if screens.waits {
            w.lines(crate::runtime::hidden::HIDDEN);
        }
        w.lines(&crate::runtime::follow(screens));
        if screens.waits {
            w.lines(crate::runtime::hidden::ALWAYS);
        }
        if followed
            .iter()
            .any(|&i| matches!(program.shows[i as usize], ShowKey::Given(_)))
        {
            w.lines(crate::runtime::GIVEN);
        }
        let part = |e| {
            matches!(
                program.expr(e).kind,
                TExprKind::Remake { part: Some(_), .. }
            )
        };
        if used.iter().any(|&e| part(e) && w.head_gives(e).is_none()) {
            w.lines(&crate::runtime::part_alone(screens));
        }
        if keyed_rows || named {
            w.lines(crate::runtime::COPY);
        }
        if named {
            w.lines(&crate::runtime::part_named(screens));
        }
        if keyed_rows {
            w.lines(&crate::runtime::rows(
                patch_rows, order_rows, own_rows, screens,
            ));
        }
        if !w.tick_order.is_empty() {
            w.lines(&crate::runtime::tick(screens));
            if w.tick_order.iter().any(|&v| w.gone.reads(program, v)) {
                w.lines(crate::runtime::TICK_GONE);
            }
        }
        let mut shown: Vec<u32> = followed.iter().copied().collect();
        shown.sort();
        // One set for each thing followed, by its index in the program; a
        // `var` of a function or block has its own instead.
        let own = |i: u32| match &program.shows[i as usize] {
            ShowKey::Local(l) => w.own_shows.contains_key(l),
            // Given by each call, beside the value.
            ShowKey::Given(_) => true,
            _ => false,
        };
        let last = shown.iter().copied().filter(|&i| !own(i)).max();
        let own_shows: HashSet<u32> = shown.iter().copied().filter(|&i| own(i)).collect();
        if let Some(last) = last {
            w.line("local rivet_shows = {");
            w.indent += 1;
            for i in 0..=last {
                let what = match &program.shows[i as usize] {
                    ShowKey::Local(l) => program.locals[*l as usize].name.clone(),
                    ShowKey::Field(s, f) => {
                        format!("{}.{f}", program.types.struct_names[*s as usize])
                    }
                    ShowKey::List(t) => format!("the items of every {}", program.types.name(*t)),
                    ShowKey::Map(t) => format!("the entries of every {}", program.types.name(*t)),
                    ShowKey::Attr(s, f) => {
                        let def = &program.structs[*s as usize];
                        format!("{}.{}", def.name, def.fields[*f as usize].0)
                    }
                    ShowKey::Tagged(s) => format!("every {}", program.structs[*s as usize].name),
                    ShowKey::Prop(class, prop) | ShowKey::Of(class, prop) => {
                        format!("{class}.{prop}")
                    }
                    ShowKey::Clock | ShowKey::Often(_) => "the clock".into(),
                    ShowKey::Heard => "what Roblox changes".into(),
                    ShowKey::Input(s, f) => {
                        let def = &program.structs[*s as usize];
                        format!("{}.{}", def.name, def.fields[*f as usize].0)
                    }
                    // Given by each call, beside the value.
                    ShowKey::Given(_) => String::new(),
                };
                if followed.contains(&i) && !own_shows.contains(&i) {
                    let hears = matches!(program.shows[i as usize], ShowKey::Heard);
                    let set = if hears {
                        "rivet_set(true)"
                    } else {
                        "rivet_set()"
                    };
                    w.line(&format!("{set}, -- {what}"));
                } else {
                    w.line("false,");
                }
            }
            w.indent -= 1;
            w.line("}");
        }
        // Attributes and tags change on either side, or in Studio: their
        // signals run what follows them.
        let watched = shown.iter().any(|&i| {
            matches!(
                program.shows[i as usize],
                ShowKey::Attr(..) | ShowKey::Tagged(_)
            )
        });
        if tags {
            w.lines(&crate::runtime::tags(asked));
        }
        if watched {
            w.lines(crate::runtime::TAG_WATCH);
        }
        // A service's property changes when Roblox says: its changed signal
        // runs what follows it.
        for &i in &shown {
            match &program.shows[i as usize] {
                ShowKey::Prop(service, prop) => w.line(&format!(
                    "game:GetService(\"{service}\"):GetPropertyChangedSignal(\"{prop}\"):Connect(function() rivet_show(rivet_shows[{}]) end)",
                    i + 1
                )),
                ShowKey::Input(s, a) => w.input_watches.push((*s, *a, i + 1)),
                // The clock moves every frame: on a client before it is
                // drawn, on the server after its physics.
                // Each line's loop of the properties that follow it runs
                // last, after what follows it as a function of its own.
                ShowKey::Clock => {
                    let frame = match side {
                        Side::Client => "PreRender",
                        _ => "Heartbeat",
                    };
                    let set = format!("rivet_shows[{}]", i + 1);
                    let all = match w.tick_order.is_empty() {
                        true => "rivet_show",
                        false => "rivet_tick_all",
                    };
                    let on = format!("game:GetService(\"RunService\").{frame}:Connect");
                    if !threads {
                        w.line(&format!(
                            "{on}(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall({all}, {set}) rivet_clock = nil if not ok then error(message, 0) end end)"
                        ));
                        continue;
                    }
                    if screens.waits {
                        w.line(&format!("rivet_clocked = {set}"));
                    }
                    w.line(&format!("{on}(rivet_thread(\"screens\", @native function()"));
                    w.indent += 1;
                    w.line("local from = os.clock()");
                    w.line("rivet_clock = workspace:GetServerTimeNow()");
                    if screens.waits {
                        w.line("rivet_show(rivet_always)");
                        w.line("rivet_frame()");
                    } else {
                        w.line(&format!("{all}({set})"));
                    }
                    w.line("rivet_clock = nil");
                    w.line("rivet_spend(os.clock() - from)");
                    w.indent -= 1;
                    w.line("end, true, function() rivet_clock = nil end))");
                }
                _ => {}
            }
        }
        for &i in &shown {
            let (s, attr) = match &program.shows[i as usize] {
                ShowKey::Attr(s, f) => (
                    *s,
                    Some(&program.structs[*s as usize].fields[*f as usize].0),
                ),
                ShowKey::Tagged(s) => (*s, None),
                _ => continue,
            };
            let def = &program.structs[s as usize];
            let class = &crate::roblox::api().classes[def.tag.unwrap() as usize].name;
            let attr = attr.map_or("nil".to_string(), |a| format!("\"{a}\""));
            w.line(&format!(
                "rivet_watch_tag(\"{}\", \"{class}\", {attr}, rivet_shows[{}])",
                def.name,
                i + 1
            ));
        }
    }
    // A reader for each tag struct field this side reads.
    let mut attrs: Vec<(StructId, u32, bool)> = used
        .iter()
        .filter_map(|&e| match program.expr(e).kind {
            TExprKind::Attr(_, s, i) => Some((s, i, false)),
            TExprKind::AttrWait(_, s, i) => Some((s, i, true)),
            _ => None,
        })
        .collect();
    attrs.sort();
    attrs.dedup();
    // An attribute keeps a case by its name, which Studio shows and edits:
    // the names of each enum a tag field this side reads or writes holds.
    let mut named: Vec<EnumId> = Vec::new();
    for &e in &used {
        let fields: Vec<(StructId, u32)> = match &program.expr(e).kind {
            TExprKind::Attr(_, s, i) | TExprKind::AttrWait(_, s, i) => vec![(*s, *i)],
            TExprKind::SetAttr(_, s, i, _) => vec![(*s, *i)],
            TExprKind::TagAdd(s, _, values) => values.iter().map(|(i, _)| (*s, *i)).collect(),
            _ => Vec::new(),
        };
        for (s, i) in fields {
            if let Some(en) = w.plain_enum(program.structs[s as usize].fields[i as usize].1)
                && !named.contains(&en)
            {
                named.push(en);
            }
        }
    }
    named.sort();
    for en in named {
        let line = format!(
            "local rivet_names_{} = {}",
            program.enums[en as usize].name,
            w.case_names(en)
        );
        w.line(&line);
    }
    for (s, i, wait) in attrs {
        w.attr_reader(s, i, wait);
    }
    // The types with children this side checks or reads, each a table, the
    // ones a table names first.
    let mut kids: Vec<StructId> = Vec::new();
    let mut waits = false;
    let mut stops = false;
    for &e in &used {
        match program.expr(e).kind {
            TExprKind::AsKids(_, s) => w.kids_order(s, &mut kids),
            TExprKind::AsKidsSure(_, s, _, _) => {
                w.kids_order(s, &mut kids);
                stops = true;
            }
            TExprKind::AsKidsWait(_, s) => {
                w.kids_order(s, &mut kids);
                waits = true;
            }
            TExprKind::ChildWait(_, s, i) => {
                let ty = program.structs[s as usize].fields[i as usize].1;
                if let Ty::Kids(k) = program.types.get(program.types.strip_optional(ty)) {
                    w.kids_order(*k, &mut kids);
                }
                waits = true;
            }
            _ => {}
        }
    }
    if !testing {
        // Each helper only when this side uses it: every one is a local, and
        // a big game is near Luau's limit.
        let (mut child, mut sure) = (false, false);
        for &e in &used {
            if let TExprKind::Child(_, s, i) = program.expr(e).kind {
                let ty = program.structs[s as usize].fields[i as usize].1;
                if program.types.is_optional(ty) {
                    child = true;
                } else {
                    sure = true;
                }
            }
        }
        if !kids.is_empty() || waits {
            w.lines(&crate::runtime::as_kids(hears));
        }
        if stops {
            w.lines(crate::runtime::AS_KIDS_SURE);
        }
        if waits {
            w.lines(crate::runtime::WAIT_KIDS);
        }
        if child {
            w.lines(crate::runtime::CHILD);
        }
        if sure {
            w.lines(crate::runtime::CHILD_SURE);
        }
    }
    for s in kids {
        w.kids_table(s);
    }
    // The types with children a `let x = ... ?? return` checks and the
    // lines after it read the children of: a function each, which gives the
    // children it found too.
    let mut checks: Vec<StructId> = Vec::new();
    let mut note = |b: &Block| {
        for (i, st) in b.stmts.iter().enumerate() {
            if let Some((local, s)) = w.checked(st)
                && !checks.contains(&s)
                && !w.kid_reads(&b.stmts[i + 1..], b.tail, local).is_empty()
            {
                checks.push(s);
            }
        }
    };
    for s in &body.stmts {
        each_block_in_stmt(program, s, &mut note);
    }
    for &s in &checks {
        w.kids_check(s);
    }
    w.checks = checks;
    // The cases this side writes, and the defaults of the structs it makes.
    let mut wanted = HashSet::default();
    let mut note = |e: TExprId| {
        if let TExprKind::NewCase(en, c, vs) = &program.expr(e).kind
            && vs.is_empty()
            && !storage.in_parts.contains(&e)
        {
            wanted.insert((*en, *c));
        }
    };
    for &e in &used {
        note(e);
        if let TExprKind::NewStruct(_, fields) = &program.expr(e).kind {
            for (_, v) in fields {
                program.each_expr(*v, &mut note);
            }
        }
    }
    for (s, st) in program.structs.iter().enumerate() {
        if (side == Side::Server || mirrored.contains(&(s as StructId)))
            && let Some(f) = st.fresh
        {
            program.each_expr(f, &mut note);
        }
    }
    // A case read whole out of a struct's fields is its shared table again.
    for &en in &storage.whole {
        for (c, case) in program.enums[en as usize].cases.iter().enumerate() {
            if case.fields.is_empty() {
                wanted.insert((en, c as u32));
            }
        }
    }
    let mut consts: Vec<((EnumId, u32), String)> = w
        .case_consts
        .iter()
        .filter(|(k, _)| wanted.contains(*k))
        .map(|(k, v)| (*k, v.clone()))
        .collect();
    consts.sort();
    for ((en, c), n) in &consts {
        let case = &program.enums[*en as usize].cases[*c as usize].name;
        w.line(&format!("local {n} = table.freeze({{\"{case}\"}})"));
    }
    w.declared_cases = consts.into_iter().collect();
    let heard = program
        .inputs
        .iter()
        .any(|d| program.structs[d.sid as usize].input == Some(Side::Server));
    if (!remotes.is_empty() || heard) && !testing {
        w.note_unsent();
        w.fuses = w.plan_fuses(&remotes);
        w.hears = w.plan_hears(&remotes);
        w.remotes(&remotes);
        w.wire(&remotes);
    } else if w.sends {
        w.note_unsent();
        w.wire(&[]);
    }
    if !program.inputs.is_empty() && !testing {
        w.inputs();
    }
    if !program.assets.is_empty() {
        w.assets(&used);
    }
    let saved: Vec<StructId> = (0..program.structs.len() as StructId)
        .filter(|&s| program.structs[s as usize].saved)
        .collect();
    // The structs each client reads as `.mine`, which the server sends.
    let mine: Vec<StructId> = program.mine_shows.iter().map(|(s, _)| *s).collect();
    let players_mine = mine.iter().any(|&s| program.structs[s as usize].per_player);
    let codec = side == Side::Server && !testing && (!saved.is_empty() || players_mine);
    // A game that saves no set leaves a set's Luau out, and one whose
    // clients' copies hold no player a player's.
    let kept = program.kept();
    let cases = program.kept_enums(&kept);
    let sets = keeps(program, &kept, &cases, &|ty| matches!(ty, Ty::Set(_)));
    let players = keeps(
        program,
        &kept,
        &cases,
        &|ty| matches!(ty, Ty::Class(c) if crate::roblox::api().classes[*c as usize].name == "Player"),
    );
    if codec {
        w.lines(&crate::runtime::codec(
            sets,
            !cases.is_empty(),
            !saved.is_empty(),
            players,
        ));
        if !mine.is_empty() {
            w.lines(crate::runtime::MIRROR);
        }
        if players_mine {
            w.lines(crate::runtime::MIRROR_KIND);
        }
    }
    // A game that never trades leaves the trade's Luau out, and one that
    // holds no save the hold's.
    let trades = program
        .exprs
        .iter()
        .any(|e| matches!(e.kind, TExprKind::SavedTrade(..)));
    let holds = program
        .exprs
        .iter()
        .any(|e| matches!(e.kind, TExprKind::SavedHold(..)));
    let asks = program.fns.iter().any(|f| f.ruling.is_some());
    if side == Side::Server && !saved.is_empty() && !testing {
        w.lines(&crate::runtime::saved(
            &crate::runtime::Saving {
                trades,
                holds,
                asks,
                play: w.play,
            },
            &program.sent_away,
        ));
    }
    if codec {
        w.shapes(&kept, &cases);
    }
    if side == Side::Server && !saved.is_empty() && !testing {
        for &s in &saved {
            w.saved(s, mine.contains(&s), trades || asks);
        }
    }
    let per_player: Vec<StructId> = (0..program.structs.len() as StructId)
        .filter(|&s| program.structs[s as usize].per_player)
        .collect();
    if side == Side::Server && !per_player.is_empty() && !testing {
        let lives = per_player
            .iter()
            .any(|&s| !program.structs[s as usize].life.is_empty());
        w.lines(&crate::runtime::per_player(lives, w.play));
        for &s in &per_player {
            w.per_player(s, mine.contains(&s));
        }
        if w.play {
            // A test player's join and leave wait for these to be made and gone.
            w.line("rivet_play.joined = rivet_joined");
        }
        w.line("rivet_per_player_start()");
    }
    if side == Side::Client && !mirrored.is_empty() {
        w.lines(&crate::runtime::codec(
            sets,
            !cases.is_empty(),
            false,
            players,
        ));
        if story {
            w.lines(crate::runtime::MINE_STORY);
        } else {
            w.lines(&crate::runtime::mine(sets));
        }
        w.shapes(&kept, &cases);
        for &s in &mirrored {
            w.mine(s);
        }
    }
    // A function that nothing above it names is written `local function`,
    // which Luau can inline and calls faster. The rest are named first, so the
    // file's functions can call each other in any order.
    w.early = named_early(program, &body);
    // The game's own events, made before any line can call one or listen.
    let events: Vec<FnId> = body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Fn { f, .. } if program.fns[*f as usize].event => Some(*f),
            _ => None,
        })
        .filter(|&f| !dones.contains(&f) || heard_done(program, f))
        .collect();
    if !events.is_empty() {
        w.lines(crate::runtime::EVENTS);
    }
    for &f in &events {
        let name = w.fn_names[f as usize].clone();
        w.line(&format!("local {name} = rivet_event()"));
    }
    let top_fns: Vec<String> = body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Fn { f, .. } if w.early.contains(f) && !program.fns[*f as usize].event => {
                Some(w.fn_names[*f as usize].clone())
            }
            _ => None,
        })
        .collect();
    if !top_fns.is_empty() {
        w.line(&format!("local {}", top_fns.join(", ")));
    }
    w.at_top = true;
    w.block(&body, &Tail::Discard);
    w.at = 0;
    if story {
        // Show the story the first value names, or with none, list them.
        let stories: Vec<(&str, String)> = body
            .stmts
            .iter()
            .filter_map(|s| match s {
                TStmt::Fn { f, .. } if program.stories.contains(f) => program.fns[*f as usize]
                    .test
                    .as_deref()
                    .map(|n| (n, w.fn_names[*f as usize].clone())),
                _ => None,
            })
            .collect();
        w.line("local rivet_stories = {");
        w.indent += 1;
        for (name, f) in stories {
            let mut n = String::new();
            string(&mut n, name);
            w.line(&format!("{{{n}, {f}}},"));
        }
        w.indent -= 1;
        w.line("}");
        w.lines(crate::runtime::STORIES);
        let moved = w.space_apart();
        let mut text = w.text;
        if let Some(line) = own_line {
            text = text.replacen("RIVET_LINE", &moved[line - 1].to_string(), 1);
        }
        if threads {
            text = text.replacen("\"RIVET_MAP\"", &thread_map(&w.map), 1);
            text = text.replacen("RIVET_FILES", &thread_files(&w.map, file), 1);
        }
        return Luau {
            text,
            map: w.map,
            roblox: true,
            tests: Vec::new(),
            functions: w.functions,
            beside: Vec::new(),
            modules: Vec::new(),
            packages: None,
            kept: Vec::new(),
            past: Vec::new(),
            fn_names: w.fn_names,
            stops: Vec::new(),
            regions: w.regions,
            surprises: w.surprises,
            lets: w.lets,
            natives: w.natives,
        };
    }
    if testing {
        // Run the test the first value names, by its place in the order they
        // are written, file by file.
        let tests: Vec<(&str, String, bool)> = body
            .stmts
            .iter()
            .filter_map(|s| match s {
                TStmt::Fn { f, .. } => program.fns[*f as usize].test.as_deref().map(|n| {
                    (
                        n,
                        w.fn_names[*f as usize].clone(),
                        program.benches.contains(f),
                    )
                }),
                _ => None,
            })
            .collect();
        w.line("local rivet_tests = {");
        w.indent += 1;
        for (name, f, bench) in tests {
            let mut n = String::new();
            string(&mut n, name);
            if bench {
                w.line(&format!("{{{n}, {f}, true}},"));
            } else {
                let checks = unsure.get(name).map_or("", |s| s.as_str());
                w.line(&format!("{{{n}, {f}{checks}}},"));
            }
        }
        w.indent -= 1;
        w.line("}");
        w.lines(crate::runtime::TEST_RUNNER);
        w.space_apart();
        return Luau {
            text: w.text,
            map: w.map,
            roblox: false,
            tests: test_lines(program, file),
            functions: w.functions,
            beside: Vec::new(),
            modules: Vec::new(),
            packages: None,
            kept: Vec::new(),
            past: Vec::new(),
            fn_names: w.fn_names,
            stops: w.stops,
            regions: w.regions,
            surprises: w.surprises,
            lets: w.lets,
            natives: w.natives,
        };
    }
    if side == Side::Server && !saved.is_empty() {
        // Players load only once the top level has run, so every `on
        // Progress.added` hears each of them.
        let kinds: Vec<String> = saved
            .iter()
            .map(|&s| w.struct_names[s as usize].clone())
            .collect();
        // Each product, by its id: the saved struct that records its
        // purchases, its name, and its function.
        let products: Vec<String> = program
            .fns
            .iter()
            .enumerate()
            .filter_map(|(i, f)| {
                // One not made on Roblox yet can't be bought, so nothing
                // waits for its purchases.
                let id = f.product.as_ref()?.id?;
                let l = *f.params.get(1)?;
                let Ty::Struct(s, _) = program.types.get(program.locals[l as usize].ty) else {
                    return None;
                };
                let mut name = String::new();
                string(&mut name, &f.name);
                let mut started = String::new();
                string(&mut started, &format!("product `{}`", f.name));
                Some(format!(
                    "[{id}] = {{ {}, {name}, rivet_thread({started}, {}, true) }}",
                    w.struct_names[*s as usize], w.fn_names[i]
                ))
            })
            .collect();
        if w.play {
            // A test player's join waits for these to load.
            let line = format!("rivet_play.kinds = {{{}}}", kinds.join(", "));
            w.line(&line);
        }
        w.rulings();
        // A test's `crash` reaches the saves through `rivet_play`.
        let play = if w.play { ", rivet_play" } else { "" };
        if products.is_empty() {
            let none = if w.play { ", nil" } else { "" };
            w.line(&format!(
                "rivet_saved_start({{{}}}{none}{play})",
                kinds.join(", ")
            ));
        } else {
            w.line(&format!(
                "rivet_saved_start({{{}}}, {{ {} }}{play})",
                kinds.join(", "),
                products.join(", ")
            ));
        }
    }
    if w.play {
        // The tests on Roblox, for the task to run one of.
        let tests: Vec<(&str, String)> = body
            .stmts
            .iter()
            .filter_map(|s| match s {
                TStmt::Fn { f, .. } => program.fns[*f as usize]
                    .test
                    .as_deref()
                    .map(|n| (n, w.fn_names[*f as usize].clone())),
                _ => None,
            })
            .collect();
        w.line("return {");
        w.indent += 1;
        for (name, f) in tests {
            let mut n = String::new();
            string(&mut n, name);
            let checks = unsure.get(name).map_or("", |s| s.as_str());
            w.line(&format!("{{{n}, {f}{checks}}},"));
        }
        w.indent -= 1;
        w.line("}");
    } else if tests.is_none() && !exports::exported(program, side).is_empty() {
        // A ModuleScript must give exactly one value: here what each file
        // gives Luau code, for its typed module.
        w.line("return {");
        w.indent += 1;
        for x in exports::exported(program, side) {
            let mut path = String::new();
            string(&mut path, &x.export.path);
            if x.fns.is_empty() && x.owners.is_empty() {
                w.line(&format!("[{path}] = {{}},"));
                continue;
            }
            w.line(&format!("[{path}] = {{"));
            w.indent += 1;
            for (name, f) in x.fns {
                let line = format!("{} = {},", field_key(name), w.fn_names[f as usize]);
                w.line(&line);
            }
            for o in x.owners {
                w.line(&format!("{} = {{", field_key(o.name)));
                w.indent += 1;
                for (i, case) in o.cases.iter().enumerate() {
                    w.line(&format!("{} = {i},", field_key(case)));
                }
                for (name, f) in o.methods {
                    let line = format!("{} = {},", field_key(name), w.fn_names[f as usize]);
                    w.line(&line);
                }
                w.indent -= 1;
                w.line("},");
            }
            w.indent -= 1;
            w.line("},");
        }
        w.indent -= 1;
        w.line("}");
    } else {
        // A ModuleScript must give exactly one value.
        w.line("return nil");
    }
    // Who reads the Luau sees places, `mob[2]`: which field each is.
    let placed = w.placed.take();
    if !placed.is_empty() && tests.is_none() {
        w.line(
            "-- The structs written as arrays, each with its fields in the order of their places:",
        );
        for s in placed {
            let keys = storage.arrays[&s].join(", ");
            w.line(&format!("-- {}: {keys}", program.structs[s as usize].name));
        }
    }
    let modules = if tests.is_none() {
        let module = if side == Side::Client {
            "client"
        } else {
            "main"
        };
        exports::modules(program, side, module)
    } else {
        Vec::new()
    };
    let moved = w.space_apart();
    let mut text = w.text;
    if let Some(line) = own_line {
        text = text.replacen("RIVET_LINE", &moved[line - 1].to_string(), 1);
    }
    if threads {
        text = text.replacen("\"RIVET_MAP\"", &thread_map(&w.map), 1);
        text = text.replacen("RIVET_FILES", &thread_files(&w.map, file), 1);
    }
    Luau {
        text,
        map: w.map,
        roblox: uses_roblox(program) || side == Side::Client || !program.runs.is_empty(),
        tests: test_lines(program, file),
        functions: w.functions,
        beside: Vec::new(),
        modules,
        packages: None,
        kept: Vec::new(),
        past: Vec::new(),
        fn_names: w.fn_names,
        stops: Vec::new(),
        regions: w.regions,
        surprises: w.surprises,
        lets: w.lets,
        natives: w.natives,
    }
}

/// Where each line of Luau starts a part: the indent of each line that
/// starts a statement, among the statements of a block, and `None` for the
/// lines that carry one on (deeper lines, `end`, `else`, `}`).
fn luau_parts(lines: &[&str]) -> Vec<Option<usize>> {
    let mut out = vec![None; lines.len()];
    // Whether the last line at each indent opens a block: not a table, nor
    // a call's values.
    let mut opens: Vec<bool> = Vec::new();
    for (i, l) in lines.iter().enumerate() {
        if l.trim().is_empty() {
            continue;
        }
        let d = luau_tabs(l);
        let inside_block = d == 0 || opens.get(d - 1).copied().unwrap_or(false);
        if inside_block && !luau_closes(l) {
            out[i] = Some(d);
        }
        opens.resize(d, false);
        opens.push(!l.trim_end().ends_with(['{', '(', '[', ',']));
    }
    out
}

fn luau_tabs(l: &str) -> usize {
    l.len() - l.trim_start_matches('\t').len()
}

/// Whether a line of Luau carries on a statement: `end`, `else`, `}`.
fn luau_closes(l: &str) -> bool {
    let t = l.trim_start();
    let word = |w: &str| {
        t.strip_prefix(w)
            .is_some_and(|r| !r.starts_with(|c: char| c.is_alphanumeric() || c == '_'))
    };
    word("end") || word("else") || word("elseif") || word("until") || t.starts_with(['}', ')', ']'])
}

/// Luau laid out as `rivet fmt` lays out Rivet (decisions.md, "Parts stand
/// apart"): a blank line before and after each statement that takes more
/// than one line, and before a comment that follows code. Gives the new
/// 1-based number of each old line.
fn space_luau(text: &str) -> (String, Vec<usize>) {
    let lines: Vec<&str> = text.lines().collect();
    let parts = luau_parts(&lines);
    let comment = |l: &str| l.trim_start().starts_with("--");
    let mut blank_before = vec![false; lines.len()];
    // Whether the last part at each indent, in the block being read, took
    // more than one line.
    let mut last: Vec<Option<bool>> = Vec::new();
    let mut i = 0;
    while i < lines.len() {
        if lines[i].trim().is_empty() {
            i += 1;
            continue;
        }
        let Some(d) = parts[i] else {
            // A line that closes a block ends what was read inside it.
            last.truncate(luau_tabs(lines[i]) + 1);
            i += 1;
            continue;
        };
        last.truncate(d + 1);
        last.resize(d + 1, None);
        // Comments above a statement go with it.
        let mut code = i;
        while code + 1 < lines.len() && comment(lines[code]) && parts[code + 1] == Some(d) {
            code += 1;
        }
        let commented = code > i;
        // Its lines: up to the next line as far out that starts a part.
        let mut end = code + 1;
        while end < lines.len()
            && (lines[end].trim().is_empty()
                || luau_tabs(lines[end]) > d
                || (luau_tabs(lines[end]) == d && parts[end].is_none()))
        {
            end += 1;
        }
        let multi = end - code > 1;
        if let Some(was_multi) = last[d]
            && (was_multi || multi || commented)
            && !lines[i - 1].trim().is_empty()
        {
            blank_before[i] = true;
        }
        last[d] = Some(multi);
        // Lines deeper than it are read for parts of their own.
        i = code + 1;
    }
    let mut out = String::with_capacity(text.len() + text.len() / 16);
    let mut moved = Vec::with_capacity(lines.len());
    let mut n = 0;
    for (l, &blank) in lines.iter().zip(&blank_before) {
        if blank {
            out.push('\n');
            n += 1;
        }
        out.push_str(l);
        out.push('\n');
        n += 1;
        moved.push(n);
    }
    (out, moved)
}

/// The line map as `rivet_thread` reads it: a Luau line, then the Rivet line
/// from there on, at each change, as one string.
fn thread_map(map: &LineMap) -> String {
    let mut out = String::from("\"");
    let mut last = None;
    for (i, &line) in map.lines.iter().enumerate() {
        if last != Some(line) {
            if last.is_some() {
                out.push(' ');
            }
            out.push_str(&format!("{} {line}", i + 1));
            last = Some(line);
        }
    }
    out.push('"');
    out
}

/// Each file, with the lines before it, as a Luau list.
fn thread_files(map: &LineMap, file: &SourceFile) -> String {
    let mut parts = Vec::new();
    if map.files.is_empty() {
        let mut n = String::new();
        string(&mut n, &file.name);
        parts.push(format!("{n}, 0"));
    } else {
        for (name, before) in &map.files {
            let mut n = String::new();
            string(&mut n, name);
            parts.push(format!("{n}, {before}"));
        }
    }
    format!("{{{}}}", parts.join(", "))
}

/// Whether a side starts a thread of its own: a handler, a timer, a `spawn`
/// block or a remote it hears.
fn uses_threads(p: &Program, body: &Block, side: Side) -> bool {
    let mut blocks = crate::effects::blocks_within(p, body);
    for s in &body.stmts {
        if let TStmt::Fn { f, .. } = s {
            blocks.extend(crate::effects::blocks_within(p, &p.fns[*f as usize].body));
        }
    }
    let starts = blocks.iter().any(|b| {
        b.stmts.iter().any(|s| {
            matches!(
                s,
                TStmt::On { .. } | TStmt::After { .. } | TStmt::Spawn { .. }
            )
        })
    });
    starts
        || p.fns.iter().any(|f| {
            matches!(
                (f.remote, side),
                (Remote::Server, Side::Server) | (Remote::Client, Side::Client)
            ) || f.ruling.is_some() && side == Side::Server
        })
}

/// `rivet_goes_Watch`: for each case, counted from 1, the cases it goes to;
/// with each case's name and what it goes to, as `runtime::GO`'s error says.
fn goes_table(p: &Program, eid: EnumId) -> String {
    let def = &p.enums[eid as usize];
    let quote = |t: &str| {
        let mut s = String::new();
        string(&mut s, t);
        s
    };
    let names: Vec<String> = def.cases.iter().map(|c| quote(&c.name)).collect();
    let mut out = format!(
        "local rivet_goes_{} = {{\n\tnames = {{ {} }},\n\tways = {{\n",
        def.name,
        names.join(", ")
    );
    for (c, case) in def.cases.iter().enumerate() {
        let way = if case.goes.is_empty() {
            format!("{} is an end: it goes nowhere", case.name)
        } else {
            format!("{} goes to {}", case.name, def.goes_text(c as u32))
        };
        out.push_str(&format!("\t\t{},\n", quote(&way)));
    }
    out.push_str("\t},\n");
    for c in &def.cases {
        let to: Vec<String> = c
            .goes
            .iter()
            .map(|t| format!("[{}] = true", t + 1))
            .collect();
        if to.is_empty() {
            out.push_str("\t{},\n");
        } else {
            out.push_str(&format!("\t{{ {} }},\n", to.join(", ")));
        }
    }
    out.push('}');
    out
}

/// Whether a side's code says `until` an Instance anywhere: on a handler,
/// timer or `spawn` block, in its top level or a function it declares.
fn uses_until(p: &Program, body: &Block) -> bool {
    let mut blocks = crate::effects::blocks_within(p, body);
    for s in &body.stmts {
        if let TStmt::Fn { f, .. } = s {
            blocks.extend(crate::effects::blocks_within(p, &p.fns[*f as usize].body));
        }
    }
    blocks.iter().any(|b| {
        b.stmts.iter().any(|s| match s {
            TStmt::On { until: Some(u), .. }
            | TStmt::After { until: Some(u), .. }
            | TStmt::Spawn { until: Some(u), .. } => p.expr(*u).ty != crate::types::LIFETIME,
            _ => false,
        })
    })
}

/// Whether a side's code says `defer` anywhere, in its top level or a
/// function it declares.
fn uses_defer(p: &Program, body: &Block) -> bool {
    let mut blocks = crate::effects::blocks_within(p, body);
    for s in &body.stmts {
        if let TStmt::Fn { f, .. } = s {
            blocks.extend(crate::effects::blocks_within(p, &p.fns[*f as usize].body));
        }
    }
    blocks
        .iter()
        .any(|b| b.stmts.iter().any(|s| matches!(s, TStmt::Defer { .. })))
}

/// Whether a block writes a list's place, `list[i] = v`.
fn has_list_write(p: &Program, b: &Block) -> bool {
    let mut found = false;
    fn walk(p: &Program, b: &Block, found: &mut bool) {
        for s in &b.stmts {
            match s {
                TStmt::Assign {
                    place: Place::ListIndex(_, k),
                    ..
                } if !p.proven.in_range_set.contains(k) => *found = true,
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. }
                | TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } => walk(p, body, found),
                TStmt::Fn { f, .. } => walk(p, &p.fns[*f as usize].body, found),
                _ => {}
            }
            let mut inner = Vec::new();
            p.each_expr_in_stmt(s, &mut |e| inner.push(e));
            for e in inner {
                for ib in p.inner_blocks(e) {
                    walk(p, ib, found);
                }
            }
        }
    }
    walk(p, b, &mut found);
    found
}

/// Whether the game hears that a `saved remote fn` was done, `on strike`.
fn heard_done(p: &Program, done: FnId) -> bool {
    p.exprs
        .iter()
        .any(|e| matches!(e.kind, TExprKind::Fn(f) if f == done))
}

/// Whether a data store keeps such a type, or `.mine` sends one: a field of a
/// kept struct, or a player struct's field a client reads, holds one, inside
/// an optional, a list, a map or a set; or a `saved remote fn` is given or
/// gives one.
fn keeps(p: &Program, kept: &[bool], cases: &[EnumId], such: &dyn Fn(&Ty) -> bool) -> bool {
    let has = |p: &Program, ty: crate::types::TypeId| {
        let mut todo = vec![ty];
        while let Some(t) = todo.pop() {
            let ty = p.types.get(t);
            if such(ty) {
                return true;
            }
            match ty {
                Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => todo.push(*t),
                Ty::Map(k, v) => todo.extend([*k, *v]),
                _ => {}
            }
        }
        false
    };
    let mine = p.mine_fields.iter().any(|(s, names)| {
        p.structs[*s as usize]
            .fields
            .iter()
            .any(|(name, ty, _)| names.contains(name) && has(p, *ty))
    });
    let in_case = cases.iter().any(|&e| {
        let held = p.enums[e as usize].cases.iter().flat_map(|c| &c.fields);
        held.into_iter().any(|(_, ty)| has(p, *ty))
    });
    mine || in_case
        || p.asked().into_iter().any(|ty| has(p, ty))
        || p.structs
            .iter()
            .zip(kept)
            .any(|(s, &k)| k && s.fields.iter().any(|(_, ty, _)| has(p, *ty)))
}

/// The `expect`s of a test that can end without running one: none of them
/// is a line of the test's own that every way through it reaches, as when it
/// may `return` first or holds them all in an `if`. A `test fn` it calls
/// counts as its lines do. Nothing for a test that always checks something,
/// or that holds no `expect`: that one checks that nothing stops.
fn unsure_checks(p: &Program, body: &Block) -> Option<Vec<TExprId>> {
    let mut checks = Vec::new();
    let mut look = |e: TExprId| {
        if is_check(p, e) {
            checks.push(e);
        }
    };
    p.each_expr_in_block(body, &mut look);
    for h in crate::tests::helpers(p, body) {
        p.each_expr_in_block(&p.fns[h as usize].body, &mut look);
    }
    if surely_checks(p, body, &mut Vec::new()) {
        return None;
    }
    (!checks.is_empty()).then_some(checks)
}

/// Each test's first and last line, for `Luau::tests`.
fn test_lines(p: &Program, file: &SourceFile) -> Vec<(u32, u32)> {
    p.fns
        .iter()
        .filter(|f| f.tests())
        .map(|f| f.helper.unwrap_or(f.span))
        .map(|s| (file.text_line(s.start), file.text_line(s.end)))
        .collect()
}

/// Whether the parenthesis this text starts with is closed by its last letter.
fn around(text: &str) -> bool {
    let mut open = 0;
    for (i, c) in text.char_indices() {
        match c {
            '(' => open += 1,
            ')' => open -= 1,
            _ => {}
        }
        if open == 0 {
            return i > 0 && i + 1 == text.len();
        }
    }
    false
}

fn is_check(p: &Program, e: TExprId) -> bool {
    matches!(
        p.expr(e).kind,
        TExprKind::Builtin(
            Builtin::Expect | Builtin::ExpectCmp(_) | Builtin::ExpectAll,
            _
        )
    )
}

/// Whether every way through a test, or a `test fn`, runs an `expect`.
fn surely_checks(p: &Program, body: &Block, within: &mut Vec<FnId>) -> bool {
    let leaves = std::cell::Cell::new(false);
    let mut look = |e: TExprId| {
        if matches!(
            p.expr(e).kind,
            TExprKind::Return(_) | TExprKind::Try(_) | TExprKind::TryCall(_)
        ) {
            leaves.set(true);
        }
    };
    let mut checks = |e: TExprId| {
        if is_check(p, e) {
            return true;
        }
        let TExprKind::Call(f, _) = &p.expr(e).kind else {
            return false;
        };
        let TExprKind::Fn(g) = p.expr(*f).kind else {
            return false;
        };
        if p.fns[g as usize].helper.is_none() || within.contains(&g) {
            return false;
        }
        within.push(g);
        let sure = surely_checks(p, &p.fns[g as usize].body, within);
        within.pop();
        sure
    };
    for s in &body.stmts {
        p.each_expr_in_stmt(s, &mut look);
        if leaves.get() {
            return false;
        }
        if let TStmt::Expr { expr: e, .. } | TStmt::Let { value: e, .. } = s
            && checks(*e)
        {
            return true;
        }
    }
    body.tail.is_some_and(|e| {
        p.each_expr(e, &mut look);
        !leaves.get() && checks(e)
    })
}

/// Whether the program needs Roblox to run: an Instance, a service, an
/// event, a Roblox global, data type or enum.
/// The top-level functions that some code above their own declaration names.
fn named_early(p: &Program, body: &Block) -> HashSet<FnId> {
    let mut declared = HashSet::default();
    let mut early = HashSet::default();
    for s in &body.stmts {
        let own = match s {
            TStmt::Fn { f, .. } => Some(*f),
            _ => None,
        };
        p.each_expr_in_stmt(s, &mut |e| {
            let g = match &p.expr(e).kind {
                TExprKind::Fn(g) | TExprKind::FireAll(g, _) => *g,
                _ => return,
            };
            if Some(g) != own && !declared.contains(&g) {
                early.insert(g);
            }
        });
        if let Some(f) = own {
            declared.insert(f);
        }
    }
    early
}

/// Whether a block runs a loop, in its own lines: not in a function value,
/// handler, timer or `spawn` block inside it, which are functions of their
/// own in the Luau.
/// Whether a block holds a `defer` in its own lines or blocks inside them,
/// not in a handler, timer or `spawn` block of its own.
fn has_defer(p: &Program, b: &Block) -> bool {
    b.stmts.iter().any(|s| match s {
        TStmt::Defer { .. } => true,
        TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
            has_defer(p, body)
        }
        _ => {
            let mut found = false;
            for e in crate::effects::stmt_roots(s) {
                for inner in p.inner_blocks(e) {
                    found |= has_defer(p, inner);
                }
            }
            found
        }
    })
}

/// `e` without the `await` marks around it.
fn unawaited(p: &Program, mut e: TExprId) -> TExprId {
    while let TExprKind::Await(a) = p.expr(e).kind {
        e = a;
    }
    e
}

/// Whether `e` is a call: one that gives a tuple gives Luau's several
/// values.
fn is_call(p: &Program, e: TExprId) -> bool {
    matches!(
        p.expr(unawaited(p, e)).kind,
        TExprKind::Call(..)
            | TExprKind::Method(..)
            | TExprKind::Static(..)
            | TExprKind::EventWait(..)
            | TExprKind::Play(Play::Call(_) | Play::Ask(_), _)
    )
}

/// How many values `(A, B)?` holds, for an optional tuple's type. A
/// function that gives one gives Luau's several values, or one `nil`.
fn optional_tuple(p: &Program, ty: crate::types::TypeId) -> Option<usize> {
    match p.types.get(ty) {
        Ty::Optional(t) => match p.types.get(*t) {
            Ty::Tuple(ts) => Some(ts.len()),
            _ => None,
        },
        _ => None,
    }
}

/// Whether a function that gives `ty` gives Luau's several values.
fn gives_many(p: &Program, ty: crate::types::TypeId) -> bool {
    matches!(p.types.get(ty), Ty::Tuple(_)) || optional_tuple(p, ty).is_some()
}

/// `t[1], t[2]`: the `k` parts of a tuple held in `t`.
fn parts_of(t: &str, k: usize) -> String {
    (1..=k)
        .map(|i| format!("{t}[{i}]"))
        .collect::<Vec<_>>()
        .join(", ")
}

/// How many characters a text this value of a remote holds may have.
fn text_cap(func: &Function, l: LocalId) -> u32 {
    let said = func.caps.iter().find(|c| c.0 == l);
    said.map_or(crate::typed::STRING_CAP, |c| c.1)
}

/// Whether a list's function is a loop in the Luau: every one but `first()`
/// and `last()`, whose test always holds.
fn loops_there(p: &Program, e: TExprId) -> bool {
    let always = |b: &Block| {
        b.stmts.is_empty()
            && b.tail
                .is_some_and(|t| matches!(p.expr(t).kind, TExprKind::Bool(true)))
    };
    match p.expr(e).kind {
        TExprKind::Retain(..) => true,
        TExprKind::ListFn(..) => !p.in_place_fn(e).is_some_and(always),
        _ => false,
    }
}

pub(crate) fn has_loop(p: &Program, b: &Block) -> bool {
    let mut found = false;
    walk_own(p, b, &mut |s| {
        found |= matches!(
            s,
            TStmt::While { .. } | TStmt::Range { .. } | TStmt::Each { .. }
        );
    });
    if !found {
        p.each_expr_in_block(b, &mut |e| {
            found |= loops_there(p, e);
        });
    }
    found
}

/// Whether Luau can't stop or run long: no loop, no function value, no
/// string, and no call but of `math.floor`, `ceil`, `abs`, `min`, `max`,
/// `sqrt`, `Vector3.new` or `vector.create`.
fn plain_luau(text: &str) -> bool {
    const KEYWORDS: &[&str] = &[
        "and", "or", "not", "if", "then", "elseif", "else", "return", "local", "in", "end", "do",
    ];
    const CALLS: &[&str] = &[
        "math.floor",
        "math.ceil",
        "math.abs",
        "math.min",
        "math.max",
        "math.sqrt",
        "Vector3.new",
        "vector.create",
    ];
    // A long string.
    if text.contains("[[") || text.contains("[=") {
        return false;
    }
    let mut word = String::new();
    // The last word or mark before where the scan is, past spaces.
    let mut last = String::new();
    for line in text.lines() {
        let line = line.split("--").next().unwrap_or("");
        for c in line.chars().chain(std::iter::once(' ')) {
            if c.is_ascii_alphanumeric() || c == '_' || c == '.' || c == ':' {
                word.push(c);
                continue;
            }
            if !word.is_empty() {
                if matches!(
                    word.as_str(),
                    "for" | "while" | "repeat" | "function" | "goto"
                ) {
                    return false;
                }
                last = std::mem::take(&mut word);
            }
            match c {
                '"' | '\'' | '`' => return false,
                '(' => {
                    let call = last == ")"
                        || last == "]"
                        || (!last.is_empty()
                            && !KEYWORDS.contains(&last.as_str())
                            && last
                                .chars()
                                .next()
                                .is_some_and(|f| f.is_ascii_alphabetic() || f == '_'));
                    if call && !CALLS.contains(&last.as_str()) {
                        return false;
                    }
                    last = "(".into();
                }
                ' ' | '\t' => {}
                _ => last = c.to_string(),
            }
        }
    }
    true
}

/// Calls `f` on every statement of a block that runs as part of it, in the
/// blocks inside it too, but not in a function value, handler, timer, `spawn`
/// block or declared function.
/// Whether Luau text is one name, which reads the same each time.
pub(crate) fn is_name(text: &str) -> bool {
    text.chars().all(|c| c.is_ascii_alphanumeric() || c == '_')
        && text.starts_with(|c: char| !c.is_ascii_digit())
}

/// Whether `e` gives an Instance.
fn instance(p: &Program, e: TExprId) -> bool {
    matches!(
        p.types.get(p.expr(e).ty),
        Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_)
    )
}

/// How many times a block's own lines, as they run, name `owner` only to put
/// an Instance in it by its `Parent`, or as the owner of a block among its
/// children: not in a function value, a handler or a block made again later.
fn own_parents(p: &Program, b: &Block, owner: LocalId) -> usize {
    fn is_owner(p: &Program, e: TExprId, owner: LocalId) -> bool {
        p.expr(e).kind == TExprKind::Local(owner)
    }
    fn expr(p: &Program, e: TExprId, owner: LocalId) -> usize {
        let mut n = 0;
        match &p.expr(e).kind {
            TExprKind::NewInstance(_, props) => {
                for (name, v) in props {
                    if name == "Parent" && is_owner(p, *v, owner) {
                        n += 1;
                    } else {
                        n += expr(p, *v, owner);
                    }
                }
                return n;
            }
            TExprKind::Closure { .. } => return 0,
            TExprKind::Remake {
                owner: o,
                shows,
                body,
                ..
            } => {
                n += if is_owner(p, *o, owner) {
                    1
                } else {
                    expr(p, *o, owner)
                };
                if let (true, TExprKind::Closure { body, .. }) =
                    (shows.is_empty(), &p.expr(*body).kind)
                {
                    n += block(p, body, owner);
                }
                return n;
            }
            _ => {}
        }
        for c in p.children(e) {
            n += expr(p, c, owner);
        }
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for arm in arms {
                for pat in &arm.pats {
                    if let Pattern::Value(v) = pat {
                        n += expr(p, *v, owner);
                    }
                }
                if let Some(g) = arm.guard {
                    n += expr(p, g, owner);
                }
            }
        }
        for b in p.inner_blocks(e) {
            n += block(p, b, owner);
        }
        n
    }
    fn block(p: &Program, b: &Block, owner: LocalId) -> usize {
        let mut n = 0;
        for s in &b.stmts {
            match s {
                TStmt::Assign {
                    place: Place::Field(o, f),
                    value,
                    ..
                } if f == "Parent" && is_owner(p, *value, owner) && instance(p, *o) => {
                    n += 1 + expr(p, *o, owner);
                    continue;
                }
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. } => {
                    n += block(p, body, owner);
                }
                _ => {}
            }
            for e in crate::effects::stmt_roots(s) {
                n += expr(p, e, owner);
            }
        }
        if let Some(t) = b.tail {
            n += expr(p, t, owner);
        }
        n
    }
    block(p, b, owner)
}

/// Whether every `Parent` a block sets is `owner`, an Instance the block
/// makes and names (`let x = Frame()`, never set again), or nil; and it calls
/// no function value. The functions it names go in `fns`.
fn parents_made_here(p: &Program, b: &Block, owner: Option<LocalId>, fns: &mut Vec<FnId>) -> bool {
    let blocks = crate::effects::blocks_within(p, b);
    let mut made: HashSet<LocalId> = HashSet::default();
    for b in &blocks {
        for s in &b.stmts {
            if let TStmt::Let { local, value, .. } = s
                && matches!(p.expr(*value).kind, TExprKind::NewInstance(..))
                && !p.locals[*local as usize].mutable
            {
                made.insert(*local);
            }
        }
    }
    let fits = |v: TExprId| match p.expr(v).kind {
        TExprKind::Nil => true,
        TExprKind::Local(l) => Some(l) == owner || made.contains(&l),
        _ => false,
    };
    let mut ok = blocks.iter().all(|b| {
        b.stmts.iter().all(|s| match s {
            TStmt::Assign {
                place: Place::Field(_, f),
                value,
                ..
            } if f == "Parent" => fits(*value),
            _ => true,
        })
    });
    p.each_expr_in_block(b, &mut |e| match &p.expr(e).kind {
        TExprKind::NewInstance(_, props) => {
            ok &= props.iter().all(|(n, v)| n != "Parent" || fits(*v));
        }
        TExprKind::Fn(f) => fns.push(*f),
        TExprKind::Call(c, _) => ok &= matches!(p.expr(*c).kind, TExprKind::Fn(_)),
        _ => {}
    });
    ok
}

/// The last line of a list's function, after which a loop it is written into
/// goes on by itself.
fn last_said(b: &Block) -> Option<TExprId> {
    match b.stmts.last() {
        _ if b.tail.is_some() => b.tail,
        Some(TStmt::Expr { expr, .. }) => Some(*expr),
        _ => None,
    }
}

fn walk_own(p: &Program, b: &Block, f: &mut dyn FnMut(&TStmt)) {
    fn exprs(p: &Program, e: TExprId, f: &mut dyn FnMut(&TStmt)) {
        for c in p.children(e) {
            exprs(p, c, f);
        }
        if !matches!(p.expr(e).kind, TExprKind::Closure { .. }) {
            for inner in p.inner_blocks(e) {
                walk_own(p, inner, f);
            }
        }
    }
    for s in &b.stmts {
        f(s);
        for e in crate::effects::stmt_roots(s) {
            exprs(p, e, f);
        }
        match s {
            TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
                walk_own(p, body, f)
            }
            _ => {}
        }
    }
    if let Some(t) = b.tail {
        exprs(p, t, f);
    }
}

/// An int's `//` or `%` whose right side may be 0: written through
/// `rivet_nonzero`, since an int is always a whole number. One the optimizer
/// proved never 0 (`crate::proofs`) is not.
fn checked_division(p: &Program, e: TExprId) -> bool {
    match &p.expr(e).kind {
        TExprKind::Binary(BinOp::FloorDiv | BinOp::Mod, _, b) => {
            p.expr(e).ty == crate::types::INT
                && !matches!(p.expr(*b).kind, TExprKind::Number(n) if n != 0.0)
                && !p.proven.nonzero.contains(&e)
        }
        _ => false,
    }
}

/// `math.floor`, `ceil` or `round` of a number, which gives an int: written
/// through `rivet_whole`, which stops on an infinity or NaN, unless the
/// number is known to be finite (`finite_bound`).
fn whole_call(p: &Program, e: TExprId) -> bool {
    match &p.expr(e).kind {
        TExprKind::Static(path, args) => {
            matches!(path.as_str(), "math.floor" | "math.ceil" | "math.round")
                && args.len() == 1
                && p.expr(args[0]).ty != crate::types::INT
                && finite_bound(p, args[0]).is_none()
        }
        _ => false,
    }
}

/// The ints Luau would make `-0`, which equals `0` and shows as `-0`, where
/// Rivet gives `0`: `math.round` and `math.ceil` of a little less than 0,
/// written with `+ 0` after them, and `-n` with `n` 0, written `0 - n`. Left
/// out where the two zeros can't be told apart: beside a number other than 0
/// that it is added to, in a comparison, before a `%`, as a place in a list
/// or a loop's end.
fn one_zero(p: &Program) -> HashSet<TExprId> {
    let int = |e: TExprId| p.types.base(p.expr(e).ty) == crate::types::INT;
    let written = |e: TExprId| matches!(p.expr(e).kind, TExprKind::Number(n) if n != 0.0);
    let mut same = HashSet::default();
    for x in &p.exprs {
        match &x.kind {
            TExprKind::Binary(op, a, b) => {
                use BinOp::*;
                if matches!(op, Eq | Ne | Lt | Le | Gt | Ge) {
                    same.extend([*a, *b]);
                } else if matches!(op, Add | Sub | Mod) && written(*b) {
                    same.insert(*a);
                } else if matches!(op, Add | Sub) && written(*a) {
                    same.insert(*b);
                }
            }
            TExprKind::ListIndex(_, i) => {
                same.insert(*i);
            }
            _ => {}
        }
    }
    for b in crate::effects::all_blocks(p) {
        for s in &b.stmts {
            if let TStmt::Range { to, .. } = s {
                same.insert(*to);
            }
        }
    }
    (0..p.exprs.len() as TExprId)
        .filter(|&e| match &p.expr(e).kind {
            TExprKind::Static(path, args) => {
                matches!(path.as_str(), "math.round" | "math.ceil") && args.iter().any(|&a| !int(a))
            }
            TExprKind::Neg(a) => int(e) && !written(*a),
            _ => false,
        })
        .filter(|e| !same.contains(e))
        .collect()
}

/// The most a number can be either way, when it is known to be finite. A
/// server remote's values are checked finite as they come, and are never
/// set again; a part of a Vector3 is an f32, as Luau keeps vectors, so at
/// most 3.4e38. Then `+ - *` of known bounds, `/` by a number written as is,
/// and `-`, while the bound stays finite.
fn finite_bound(p: &Program, e: TExprId) -> Option<f64> {
    let sent = |l: LocalId| {
        !p.locals[l as usize].mutable
            && p.fns.iter().any(|f| {
                f.remote == Remote::Server && f.product.is_none() && f.params[1..].contains(&l)
            })
    };
    let x = p.expr(e);
    let b = match &x.kind {
        TExprKind::Number(n) => n.abs(),
        TExprKind::Local(l)
            if matches!(x.ty, crate::types::INT | crate::types::NUMBER) && sent(*l) =>
        {
            f64::MAX
        }
        TExprKind::Field(o, part)
            if matches!(part.as_str(), "X" | "Y" | "Z")
                && matches!(p.expr(*o).kind, TExprKind::Local(l) if sent(l))
                && matches!(p.types.get(p.expr(*o).ty), Ty::Data(d, _)
                    if crate::roblox::api().datatypes[*d as usize].name == "Vector3") =>
        {
            f64::from(f32::MAX)
        }
        TExprKind::Binary(BinOp::Add | BinOp::Sub, a, b) => {
            finite_bound(p, *a)? + finite_bound(p, *b)?
        }
        TExprKind::Binary(BinOp::Mul, a, b) => finite_bound(p, *a)? * finite_bound(p, *b)?,
        TExprKind::Binary(BinOp::Div, a, b) => match p.expr(*b).kind {
            TExprKind::Number(n) if n != 0.0 => finite_bound(p, *a)? / n.abs(),
            _ => return None,
        },
        TExprKind::Neg(a) => finite_bound(p, *a)?,
        _ => return None,
    };
    b.is_finite().then_some(b)
}

/// An int's arithmetic over `math.floor`, `ceil` or `round` calls, as the
/// calls it reaches through `+ - * // %` and `-`, and the sums between. An
/// infinity or NaN in any of them leaves the result one too, so the whole sum
/// is tested once instead of each call: a test per call costs the hot loops.
fn whole_chain(p: &Program, fns: &HashMap<FnId, WholeFn>, e: TExprId, out: &mut Vec<TExprId>) {
    let x = p.expr(e);
    if x.ty != crate::types::INT {
        return;
    }
    match &x.kind {
        TExprKind::Binary(
            BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::FloorDiv | BinOp::Mod,
            a,
            b,
        ) => {
            let before = out.len();
            whole_chain(p, fns, *a, out);
            whole_chain(p, fns, *b, out);
            if out.len() > before {
                out.push(e);
            }
        }
        TExprKind::Neg(a) => {
            let before = out.len();
            whole_chain(p, fns, *a, out);
            if out.len() > before {
                out.push(e);
            }
        }
        TExprKind::Static(..) if whole_call(p, e) => out.push(e),
        TExprKind::Call(..) if whole_fn_call(p, fns, e).is_some() => out.push(e),
        _ => {}
    }
}

/// A function whose every int it gives back is a sum over `math.floor`,
/// `ceil` or `round` calls on one line, and that is only ever called by
/// name. It gives the sum back untested, and each call is one more part of
/// the caller's sum, tested there once: `cell(p.X) * SIDE + cell(p.Z)` is one
/// test, not one in each call. The stop names the line of the calls in the
/// function, as when the test was there.
#[derive(Clone)]
struct WholeFn {
    line: u32,
    paths: Vec<String>,
    /// The sums it gives back, with their parts: written untested.
    sums: Vec<TExprId>,
}

/// The function a call names, when it is a [`WholeFn`].
fn whole_fn_call(p: &Program, fns: &HashMap<FnId, WholeFn>, e: TExprId) -> Option<FnId> {
    if let TExprKind::Call(c, _) = &p.expr(e).kind
        && let TExprKind::Fn(g) = p.expr(*c).kind
        && fns.contains_key(&g)
    {
        Some(g)
    } else {
        None
    }
}

/// The values a function's body gives back: its last value, through the
/// branches of an `if` or `match` there, and every `return`'s, not counting
/// those of functions inside it.
fn returned(p: &Program, b: &Block, out: &mut Vec<TExprId>) {
    fn last(p: &Program, e: TExprId, out: &mut Vec<TExprId>) {
        match &p.expr(e).kind {
            TExprKind::If { then, els, .. } => {
                for b in std::iter::once(then).chain(els) {
                    if let Some(t) = b.tail {
                        last(p, t, out);
                    }
                }
            }
            TExprKind::Match { arms, .. } => {
                for a in arms {
                    if let Some(t) = a.body.tail {
                        last(p, t, out);
                    }
                }
            }
            _ => out.push(e),
        }
    }
    fn expr(p: &Program, e: TExprId, out: &mut Vec<TExprId>) {
        match &p.expr(e).kind {
            TExprKind::Closure { .. } => return,
            TExprKind::Return(Some(v)) => out.push(*v),
            _ => {}
        }
        for c in p.children(e) {
            expr(p, c, out);
        }
        for b in p.inner_blocks(e) {
            block(p, b, out);
        }
    }
    fn block(p: &Program, b: &Block, out: &mut Vec<TExprId>) {
        for st in &b.stmts {
            match st {
                TStmt::Fn { .. }
                | TStmt::On { .. }
                | TStmt::After { .. }
                | TStmt::Spawn { .. }
                | TStmt::Client { .. } => continue,
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. } => block(p, body, out),
                _ => {}
            }
            for e in crate::effects::stmt_roots(st) {
                expr(p, e, out);
            }
        }
        if let Some(t) = b.tail {
            expr(p, t, out);
        }
    }
    block(p, b, out);
    if let Some(t) = b.tail {
        last(p, t, out);
    }
}

/// Of the candidates, those whose parts all sit on one line, through the
/// calls of each other; with that line. One with parts on two lines, or
/// none, leaves, and the rest are looked at again without it.
fn settle(
    p: &Program,
    file: &SourceFile,
    rets: &HashMap<FnId, Vec<TExprId>>,
    candidates: &HashSet<FnId>,
) -> HashMap<FnId, WholeFn> {
    let blank = WholeFn {
        line: 0,
        paths: Vec::new(),
        sums: Vec::new(),
    };
    let mut fns: HashMap<FnId, WholeFn> = candidates.iter().map(|&g| (g, blank.clone())).collect();
    loop {
        let mut lines: HashMap<FnId, Option<u32>> = fns.keys().map(|&g| (g, None)).collect();
        let mut out: HashSet<FnId> = HashSet::default();
        loop {
            let mut changed = false;
            for &g in fns.keys() {
                if out.contains(&g) {
                    continue;
                }
                let mut seen: HashSet<u32> = HashSet::default();
                for &v in &rets[&g] {
                    let mut chain = Vec::new();
                    whole_chain(p, &fns, v, &mut chain);
                    for &c in &chain {
                        match &p.expr(c).kind {
                            TExprKind::Static(..) => {
                                seen.insert(file.text_line(p.expr(c).span.start));
                            }
                            TExprKind::Call(..) => {
                                let h = whole_fn_call(p, &fns, c).unwrap();
                                if let Some(l) = lines[&h] {
                                    seen.insert(l);
                                }
                            }
                            _ => {}
                        }
                    }
                }
                if seen.len() > 1 {
                    out.insert(g);
                    changed = true;
                } else if let Some(&l) = seen.iter().next()
                    && lines[&g] != Some(l)
                {
                    lines.insert(g, Some(l));
                    changed = true;
                }
            }
            if !changed {
                break;
            }
        }
        let before = fns.len();
        fns.retain(|g, _| !out.contains(g) && lines[g].is_some());
        for (g, w) in fns.iter_mut() {
            w.line = lines[g].unwrap();
        }
        if fns.len() == before {
            return fns;
        }
    }
}

/// The program's [`WholeFn`]s.
fn whole_fns(p: &Program, file: &SourceFile) -> HashMap<FnId, WholeFn> {
    let mut callee = HashSet::default();
    for x in &p.exprs {
        if let TExprKind::Call(c, _) = &x.kind {
            callee.insert(*c);
        }
    }
    let mut as_value = HashSet::default();
    for (i, x) in p.exprs.iter().enumerate() {
        if let TExprKind::Fn(g) = x.kind
            && !callee.contains(&(i as TExprId))
        {
            as_value.insert(g);
        }
    }
    let mut rets: HashMap<FnId, Vec<TExprId>> = HashMap::default();
    for (g, f) in p.fns.iter().enumerate() {
        let g = g as FnId;
        if f.ret != crate::types::INT
            || as_value.contains(&g)
            || f.remote != Remote::No
            || f.ruling.is_some()
            || f.product.is_some()
            || f.test.is_some()
            || !f.generics.is_empty()
        {
            continue;
        }
        let mut out = Vec::new();
        returned(p, &f.body, &mut out);
        rets.insert(g, out);
    }
    // Where a call pays: inside a larger sum or as a list's index.
    let mut part = HashSet::default();
    for x in &p.exprs {
        match &x.kind {
            TExprKind::Binary(
                BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::FloorDiv | BinOp::Mod,
                a,
                b,
            ) if x.ty == crate::types::INT => {
                part.insert(*a);
                part.insert(*b);
            }
            TExprKind::Neg(a) if x.ty == crate::types::INT => {
                part.insert(*a);
            }
            TExprKind::ListIndex(_, i) => {
                part.insert(*i);
            }
            _ => {}
        }
    }
    let mut candidates: HashSet<FnId> = rets.keys().copied().collect();
    loop {
        let fns = settle(p, file, &rets, &candidates);
        // A function stays only where it pays: called inside a larger sum
        // or as an index, or given back by one that pays. Elsewhere the test
        // would only move to each caller.
        let mut pays: HashSet<FnId> = HashSet::default();
        loop {
            let before = pays.len();
            for i in 0..p.exprs.len() {
                let e = i as TExprId;
                let Some(g) = whole_fn_call(p, &fns, e) else {
                    continue;
                };
                if part.contains(&e)
                    || rets
                        .iter()
                        .any(|(h, vs)| pays.contains(h) && vs.contains(&e))
                {
                    pays.insert(g);
                }
            }
            if pays.len() == before {
                break;
            }
        }
        if pays.len() == fns.len() {
            break;
        }
        candidates = pays;
    }
    let mut fns = settle(p, file, &rets, &candidates);
    // The sums, and what the stop names.
    let snapshot = fns.clone();
    for (g, w) in fns.iter_mut() {
        for &v in &rets[g] {
            let mut chain = Vec::new();
            whole_chain(p, &snapshot, v, &mut chain);
            w.sums.extend(chain);
        }
    }
    let mut paths: HashMap<FnId, Vec<String>> = HashMap::default();
    for &g in fns.keys() {
        let mut found: Vec<String> = Vec::new();
        let mut todo = vec![g];
        let mut done = HashSet::default();
        while let Some(h) = todo.pop() {
            if !done.insert(h) {
                continue;
            }
            for &c in &fns[&h].sums {
                match &p.expr(c).kind {
                    TExprKind::Static(path, _) if !found.contains(path) => found.push(path.clone()),
                    TExprKind::Call(..) => {
                        if let Some(k) = whole_fn_call(p, &fns, c) {
                            todo.push(k);
                        }
                    }
                    _ => {}
                }
            }
        }
        paths.insert(g, found);
    }
    for (g, w) in fns.iter_mut() {
        w.paths = paths.remove(g).unwrap();
    }
    fns
}

fn uses_roblox(p: &Program) -> bool {
    const LUAU_LIBRARIES: &[&str] = &[
        "math",
        "string",
        "table",
        "bit32",
        "utf8",
        "os",
        "coroutine",
        "buffer",
        "vector",
    ];
    // The game's own events run a stop's report and a handler that waits on
    // `task`.
    if p.fns.iter().any(|f| f.event) {
        return true;
    }
    p.exprs.iter().any(|e| match &e.kind {
        TExprKind::Service(_)
        | TExprKind::NewInstance(..)
        | TExprKind::EnumItem(..)
        | TExprKind::Method(..)
        | TExprKind::AsClass(..)
        | TExprKind::FireAll(..)
        | TExprKind::SavedOf(..)
        | TExprKind::SavedTrade(..)
        | TExprKind::SavedSave(..)
        | TExprKind::SavedHold(..)
        | TExprKind::SavedAsk(..)
        | TExprKind::SavedLoaded(_)
        | TExprKind::SavedNotLoaded(_)
        | TExprKind::AsTag(..)
        | TExprKind::AsKids(..)
        | TExprKind::AsKidsSure(..)
        | TExprKind::Child(..)
        | TExprKind::AsKidsWait(..)
        | TExprKind::ChildWait(..)
        | TExprKind::Attr(..)
        | TExprKind::AttrWait(..)
        | TExprKind::SetAttr(..)
        | TExprKind::TagAdd(..)
        | TExprKind::TagRemove(..)
        | TExprKind::TagSignal(..)
        | TExprKind::Tagged(_) => true,
        TExprKind::Global(path) | TExprKind::Static(path, _) => {
            !LUAU_LIBRARIES.contains(&path.split('.').next().unwrap())
        }
        _ => false,
    }) || has_roblox_stmt(&p.body)
        || p.fns
            .iter()
            .any(|f| has_roblox_stmt(&f.body) || f.remote != Remote::No)
        || p.structs.iter().any(|s| s.saved)
}

fn has_roblox_stmt(b: &Block) -> bool {
    b.stmts.iter().any(|s| match s {
        TStmt::On { .. } | TStmt::After { .. } | TStmt::Spawn { .. } | TStmt::Client { .. } => true,
        TStmt::While { body, .. }
        | TStmt::Range { body, .. }
        | TStmt::Each { body, .. }
        | TStmt::Defer { body, .. } => has_roblox_stmt(body),
        _ => false,
    })
}

/// Every name a Rivet local must not take in the Luau: keywords, and the
/// globals the written Luau reads.
fn reserved_names(p: &Program) -> HashSet<String> {
    let mut r: HashSet<String> = LUAU_KEYWORDS
        .iter()
        .chain(LUAU_GLOBALS_USED)
        .map(|s| s.to_string())
        .collect();
    for e in &p.exprs {
        match &e.kind {
            TExprKind::Global(path) | TExprKind::Static(path, _) => {
                r.insert(path.split('.').next().unwrap().to_string());
            }
            TExprKind::Service(s) => {
                r.insert(s.clone());
            }
            TExprKind::MapEmpty(..) => {
                r.insert("next".to_string());
            }
            _ => {}
        }
    }
    r
}

/// `name`, or `name_`, `name__`, `name___`, then `name___4`, `name___5`... until
/// it is neither reserved nor another Rivet name, nor the shape of a temporary.
fn free_name(name: &str, reserved: &HashSet<String>, rivet: &HashSet<&str>) -> String {
    if !reserved.contains(name) && !is_temp(name) {
        return name.to_string();
    }
    let mut n = format!("{name}_");
    let mut tried = 1;
    while reserved.contains(&n) || rivet.contains(n.as_str()) {
        tried += 1;
        if tried <= 3 {
            n.push('_');
        } else {
            n = format!("{name}___{tried}");
        }
    }
    n
}

/// Whether text is a temporary's name, `_12`: set once, before anything
/// reads it, so it never needs holding.
fn is_temp(text: &str) -> bool {
    text.len() > 1 && text.starts_with('_') && text[1..].bytes().all(|b| b.is_ascii_digit())
}

/// How the names the writer makes for itself begin: the runtime's and most
/// others with `rivet`, in any case, and those of a remote, an input struct
/// or an asset struct with these.
fn own_names(p: &Program) -> Vec<String> {
    let mut out = Vec::new();
    for f in &p.fns {
        if f.remote != Remote::No {
            out.push(format!("remote_{}", f.name));
        }
    }
    for s in &p.structs {
        if s.input.is_some() {
            out.push(format!("input_{}", s.name));
            out.push(format!("remote_input_{}", s.name));
        }
        if s.asset {
            out.push(format!("asset_{}", s.name));
        }
    }
    out
}

/// A name of the game's in the Luau: one that begins as the writer's own do
/// (`own_names`) goes after `game_`, so it never hides one of those. A name
/// with a space in it, `rivet player`, is one the checker made, which no game
/// can write: it is written with a `_`.
fn game_name(name: &str, own: &[String]) -> String {
    if name.contains(' ') {
        return name.replace(' ', "_");
    }
    let rivet = name
        .get(..5)
        .is_some_and(|s| s.eq_ignore_ascii_case("rivet"));
    if rivet || own.iter().any(|o| name.starts_with(o.as_str())) {
        format!("game_{name}")
    } else {
        name.to_string()
    }
}

fn local_names(
    p: &Program,
    reserved: &HashSet<String>,
    framework: &dyn Fn(&Local) -> bool,
) -> Vec<String> {
    let own = own_names(p);
    let rivet: HashSet<&str> = p
        .locals
        .iter()
        .filter(|l| l.made == Made::No)
        .map(|l| l.name.as_str())
        .chain(p.fns.iter().map(|f| f.name.as_str()))
        .collect();
    // Two files may each have a top-level `let` of the same name: the later
    // is renamed, since the Luau is one module.
    let top: HashSet<LocalId> = p
        .body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Let { local, .. } => Some(*local),
            _ => None,
        })
        .collect();
    // The game's top-level names are named before the framework's.
    let mut top_taken = reserved.clone();
    let mut names: Vec<String> = vec![String::new(); p.locals.len()];
    let mut order: Vec<usize> = (0..p.locals.len()).collect();
    order.sort_by_key(|&i| top.contains(&(i as LocalId)) && framework(&p.locals[i]));
    for i in order {
        let l = &p.locals[i];
        names[i] = if l.name == "_" || l.made != Made::No {
            "_".to_string()
        } else if top.contains(&(i as LocalId)) {
            let n = free_name(&game_name(&l.name, &own), &top_taken, &rivet);
            top_taken.insert(n.clone());
            n
        } else {
            free_name(&game_name(&l.name, &own), reserved, &rivet)
        };
    }
    // A name the optimizer made to hold a value read once is unlike every
    // other, so it hides none. One that holds a top-level name's value takes
    // that name, and hides it where it reads the same.
    let mut taken: HashSet<String> = reserved.clone();
    taken.extend(rivet.iter().map(|n| n.to_string()));
    taken.extend(names.iter().cloned());
    for (i, l) in p.locals.iter().enumerate() {
        match l.made {
            Made::No => {}
            Made::Read => {
                let n = free_name(&game_name(&l.name, &own), &taken, &HashSet::default());
                taken.insert(n.clone());
                names[i] = n;
            }
            Made::Copy(src) => names[i] = names[src as usize].clone(),
            Made::Parts => {
                let n = free_name(&game_name(&l.name, &own), &taken, &HashSet::default());
                taken.insert(n.clone());
                names[i] = n;
            }
        }
    }
    names
}

/// The services these expressions use, in the order of first use.
fn services(p: &Program, used: &[TExprId]) -> Vec<String> {
    let mut seen = Vec::new();
    for &e in used {
        if let TExprKind::Service(s) = &p.expr(e).kind
            && !seen.contains(s)
        {
            seen.push(s.clone());
        }
    }
    seen
}

/// The Luau packages a side's code calls, by the game's names for them, in
/// the order first called.
pub fn packages_used(p: &Program, used: &[TExprId]) -> Vec<String> {
    let api = crate::roblox::api();
    let mut seen = Vec::new();
    for &e in used {
        if let TExprKind::Static(path, _) | TExprKind::Global(path) = &p.expr(e).kind {
            let lib = path.split('.').next().unwrap();
            if api
                .library_index
                .get(lib)
                .is_some_and(|&l| api.libraries[l].package)
                && !seen.iter().any(|s: &String| s == lib)
            {
                seen.push(lib.to_string());
            }
        }
    }
    seen
}

/// What a block's last value is for.
enum Tail {
    /// Nothing: it runs for its effects.
    Discard,
    /// `return` it.
    Return,
    /// Put it in this local.
    Assign(String),
    /// What a list's function says of an item, written into the loop over
    /// the list (`Writer::walk`).
    Item,
}

/// Luau's operator levels, loosest first.
const P_OR: u8 = 1;
const P_AND: u8 = 2;
const P_CMP: u8 = 3;
const P_CONCAT: u8 = 4;
const P_ADD: u8 = 5;
const P_MUL: u8 = 6;
const P_UNARY: u8 = 7;
const P_POW: u8 = 8;
const P_ATOM: u8 = 9;

fn op_info(op: BinOp) -> (&'static str, u8) {
    match op {
        BinOp::Or => ("or", P_OR),
        BinOp::And => ("and", P_AND),
        BinOp::Eq => ("==", P_CMP),
        BinOp::Ne => ("~=", P_CMP),
        BinOp::Lt => ("<", P_CMP),
        BinOp::Le => ("<=", P_CMP),
        BinOp::Gt => (">", P_CMP),
        BinOp::Ge => (">=", P_CMP),
        BinOp::Join => ("..", P_CONCAT),
        BinOp::Add => ("+", P_ADD),
        BinOp::Sub => ("-", P_ADD),
        BinOp::Mul => ("*", P_MUL),
        BinOp::Div => ("/", P_MUL),
        BinOp::FloorDiv => ("//", P_MUL),
        BinOp::Mod => ("%", P_MUL),
        BinOp::Pow => ("^", P_POW),
    }
}

/// Of the names a clock property reads from around it (`caps`), each plain
/// struct it reads only fields of, none of which code writes, so none the
/// property follows: taken out of `caps`, and its fields given, each with a
/// read of it, to keep as columns of their own (`Tick::fields`).
fn field_columns(
    p: &Program,
    f: TExprId,
    follows: &[u32],
    caps: &mut Vec<LocalId>,
) -> Vec<(LocalId, String, TExprId)> {
    let mut fields = Vec::new();
    caps.retain(|&l| {
        let Ty::Struct(s, _) = p.types.get(p.locals[l as usize].ty) else {
            return true;
        };
        let s = *s;
        let def = &p.structs[s as usize];
        if def.saved
            || def.per_player
            || def.tag.is_some()
            || def.children.is_some()
            || def.entity.is_some()
            || def.input.is_some()
            || def.asset
        {
            return true;
        }
        let mut uses = 0;
        let mut reads: Vec<(Name, TExprId)> = Vec::new();
        p.each_expr(f, &mut |e| match &p.expr(e).kind {
            TExprKind::Local(x) if *x == l => uses += 1,
            TExprKind::Field(o, name) if matches!(p.expr(*o).kind, TExprKind::Local(x) if x == l) =>
            {
                reads.push((*name, e));
            }
            _ => {}
        });
        let followed = |name: &str| {
            p.changing.contains(&(s, name.into()))
                || follows.iter().any(|&i| {
                    matches!(&p.shows[i as usize], ShowKey::Field(t, n) if *t == s && n == name)
                })
        };
        if uses == 0
            || uses != reads.len()
            || reads
                .iter()
                .any(|(name, _)| followed(name) || !def.fields.iter().any(|x| x.0 == *name))
        {
            return true;
        }
        for (name, e) in reads {
            if !fields
                .iter()
                .any(|x: &(LocalId, String, TExprId)| x.0 == l && x.1 == name)
            {
                fields.push((l, name.to_string(), e));
            }
        }
        false
    });
    fields
}

/// A property that follows the clock, worked out each frame with the others
/// of its line in one loop, from a row of its own (`runtime::TICK`), rather
/// than as a function of its own in the clock's set.
#[derive(Clone)]
struct Tick {
    /// Its line's list in `rivet_ticks`, from 1.
    list: usize,
    /// The top-level statement it is in: its loop is written before it.
    stmt: usize,
    /// The property it sets.
    prop: String,
    /// The names it reads from around it, kept in its row from `r[4]`.
    caps: Vec<LocalId>,
    /// The fields it reads of a struct named from around it, when it reads
    /// nothing else of it and code writes none of them: each kept in its
    /// row as a column of its own, after `caps`, rather than the struct,
    /// with one read of it to write where the row is made.
    fields: Vec<(LocalId, String, TExprId)>,
    /// The names it declares itself.
    inner: Vec<LocalId>,
}

/// A Luau expression and how tightly it binds.
struct Val {
    text: String,
    prec: u8,
}

impl Val {
    fn atom(text: String) -> Val {
        Val { text, prec: P_ATOM }
    }

    /// The text, as something a field, an index, a method or a call can
    /// follow: Luau wants a table, a string or a number written out there in
    /// parentheses.
    fn at_atom(&self) -> String {
        let written = self
            .text
            .starts_with(|c: char| matches!(c, '{' | '"' | '`') || c.is_ascii_digit());
        if written || self.prec < P_ATOM {
            format!("({})", self.text)
        } else {
            self.text.clone()
        }
    }

    /// The text, in parentheses if it binds looser than `min`.
    fn at(self, min: u8) -> String {
        if self.prec < min {
            format!("({})", self.text)
        } else {
            self.text
        }
    }
}

struct Writer<'a> {
    p: &'a Program,
    facts: &'a Facts<'a>,
    /// The module runs on Roblox, where a `print` or `warn` of a string
    /// with values is a structured line (`log_line`).
    logs: bool,
    names: Vec<String>,
    /// The `if let`s whose name would hide another (`hides`).
    hides: HashSet<LocalId>,
    fn_names: Vec<String>,
    /// Top-level functions named above the line that declares them.
    early: HashSet<FnId>,
    file: &'a SourceFile,
    text: String,
    map: LineMap,
    indent: usize,
    temps: u32,
    /// The Rivet line the lines being written come from.
    at: u32,
    side: Side,
    /// Each remote function's RemoteEvent, by function.
    remote_names: Vec<Option<String>>,
    /// The one table of each case with no values, of an enum with values.
    case_consts: HashMap<(EnumId, u32), String>,
    /// The cases with no values of enums that hold some, whose one table
    /// this side declares, by its name.
    declared_cases: HashMap<(EnumId, u32), String>,
    /// The value structs of constants this side makes once at the top, each
    /// place one is written by its local (`made_once`).
    once_values: HashMap<TExprId, String>,
    /// The children `let body = player.Character ?? return` found when it
    /// checked a type with children, by the local it named, each by its
    /// field: a read of one is its Luau local while nothing has run since
    /// that could move it (`quiet_stmt`).
    kept: HashMap<LocalId, Vec<(u32, String)>>,
    /// The loop over a list whose function's lines are being written into it.
    walk: Option<ListWalk>,
    /// The types with children such a `let` checks with a function of their
    /// own, `rivet_is_Character`, which gives what it found.
    checks: Vec<StructId>,
    /// The children the lines after the `let` being written read while
    /// nothing has run (`kid_reads`), by their fields' places.
    kid_reads: Vec<u32>,
    /// Each saved struct's Luau name, by struct.
    struct_names: Vec<String>,
    /// Where values live: lists kept one list per field, enum values in
    /// their struct's fields.
    storage: &'a Storage,
    /// The local each loop over a list kept by field reads a column through,
    /// by list and column.
    cols: HashMap<(LocalId, String), String>,
    /// The sets of what follows a change (`crate::follow`) that this side's
    /// code reads: a change to anything else runs nothing here.
    followed: HashSet<u32>,
    /// Whether this side follows the clock, so `Moment.now()` reads the
    /// frame's moment while that is worked out.
    clock_follows: bool,
    /// The properties that follow the clock worked out in their line's loop
    /// each frame, by their `Follow` (`plan_ticks`), and that order.
    ticks: HashMap<TExprId, Tick>,
    tick_order: Vec<TExprId>,
    /// Inside a tick's loop, the local each of its field columns is read
    /// into, by struct and field (`Tick::fields`).
    tick_fields: HashMap<(LocalId, String), String>,
    /// How many of `tick_order` have their loop written.
    ticks_written: usize,
    /// The next block written is the module's top level, before whose
    /// statements the ticks' loops go.
    at_top: bool,
    /// The next `for` written is a keyed remake's: each row made by one
    /// function, `rivet_row(item, make)`; with the owner when its rows name
    /// what they put in it themselves (`rivet_made`).
    row_each: Option<Option<LocalId>>,
    /// While a row's function is written: its table's name, and the owner
    /// whose `Parent` sets it names, when it names them.
    row: Option<(String, Option<LocalId>)>,
    /// Some kept rows on this side set a field's properties again by
    /// themselves (`rivet_field`), told the item and field that changed.
    patch_rows: bool,
    /// Some kept rows on this side are laid out by a list, which shows them
    /// by `LayoutOrder`.
    order_rows: bool,
    /// Whether some kept row holds on to its item itself (`Remake`'s
    /// `itself`), so `rivet_rows` compares that too.
    own_rows: bool,
    /// A screen on this side listens to Roblox's own Instances (`rivet_see`).
    listens: bool,
    /// What reads a field of an entity, which may be gone when a change asks
    /// a screen for it (`rivet_stay`).
    gone: gone::Gone,
    /// Whether some screen on this side does.
    stays_here: bool,
    /// What waits while the `ScreenGui` above it is switched off.
    hidden: hidden::Hidden,
    /// Whether each frame's cost is told (`runtime`'s `hidden::COSTS`), and
    /// so a long loop is given its place.
    costs: bool,
    /// The property or block written now never waits.
    always: bool,
    /// Locals kept in a table of their function's, which are
    /// set, not declared.
    spilled: HashSet<LocalId>,
    /// What `Luau::regions` and `Luau::lets` hold, as they are written.
    regions: Vec<(u32, u32)>,
    lets: Vec<(u32, u32, LocalId, String)>,
    /// The table declared at the start of each such block that has one, by
    /// its place in `regions`.
    tables: HashMap<usize, String>,
    /// Writing the tests' module, which runs off Roblox.
    testing: bool,
    /// Each `expect` that says it ran, of the tests that can end without
    /// one (`unsure_checks`).
    marked: HashSet<TExprId>,
    /// This side reads an asset struct's sound, so `Play` and `Stop` on a
    /// `Sound` go through `rivet_sound_play` and `rivet_sound_stop`
    /// (`runtime::VOICES`).
    voices: bool,
    /// Writing the client with its stories (`write_stories`): no remote is
    /// heard, since no server sends.
    story: bool,
    /// Writing the game with its tests on Roblox (`runtime::PLAY`): a test
    /// player is a table, so one given to Roblox is its stand-in Instance.
    play: bool,
    /// For `rivet debug`: the names each statement sees, by where it
    /// starts, and each place written so far that can stop.
    debug: Option<HashMap<u32, Vec<LocalId>>>,
    stops: Vec<crate::debug::Stop>,
    /// What `Luau::functions` holds, as it is written.
    functions: Vec<(u32, String)>,
    /// `math.floor` calls and sums of them inside a sum being written,
    /// which that sum's one test covers (`whole_chain`).
    covered: HashSet<TExprId>,
    /// What the function being written gives back: a tuple as several values.
    gives: crate::types::TypeId,
    /// The functions written `@native`.
    native: &'a Native,
    natives: Vec<(u32, Kept)>,
    /// What each field that no remote sends holds on the other side: its
    /// default, by its struct and its name.
    unsent: HashMap<(StructId, Name), String>,
    /// Whether this side's code reads a `Sending`.
    sends: bool,
    /// The client remotes whose own function reads the buffer
    /// (`wire::Fuse`), by function.
    fuses: HashMap<FnId, wire::Fuse>,
    /// The `Fuse` of the function being written, if it has one.
    fuse: Option<wire::Fuse>,
    /// The server remotes whose own function reads the buffer
    /// (`wire::Hear`), by function, and the one being written.
    hears: HashMap<FnId, wire::Hear>,
    hear: Option<wire::Hear>,
    /// Names of a thing whose field is read or set at the slot in hand, or
    /// that a call passes on with its slot (`crate::entities`).
    fresh: HashSet<TExprId>,
    /// Each thing whose slot is in hand, by its name, in a loop over an
    /// entity struct or a function given one: the slot as a field read
    /// writes it, as a call passes it on, and the columns by field.
    rows: HashMap<LocalId, (String, String, HashMap<String, String>)>,
    /// Each function's entity parameters whose slots it takes beside them,
    /// with the slot's Luau name.
    slot_params: HashMap<FnId, Vec<(LocalId, StructId, String)>>,
    /// The reads at a function's slot that check it first.
    unchecked: HashSet<TExprId>,
    /// The length of a row of the last calls the server heard (`runtime::
    /// HEARD`), or 0 on a side that hears no calls.
    heard_row: usize,
    /// Where the function being written starts in `text`.
    fn_text: usize,
    /// The module's `var`s, each with its Luau name, that the loop being
    /// written keeps in locals, and the local of each it sets (`promote`).
    promoted: Vec<(LocalId, String, String)>,
    /// Places of steady lists tested already, by the blocks written so far.
    tested: Vec<HashSet<(u32, LocalId)>>,
    /// Each entity struct's columns, by field: the module's locals.
    columns: HashMap<(StructId, Name), String>,
    /// Every Luau name the module's Rivet names and columns take.
    taken: HashSet<String>,
    /// The set of what follows a `var` declared in a function or block,
    /// by the `var`: a local of its own, made where the `var` is, so each
    /// call's screen follows its own `var` and ends with it.
    own_shows: HashMap<LocalId, String>,
    /// For each parameter a screen follows (`Program::lazy`), the Luau
    /// names of the function that works its value out again and of the sets
    /// it follows, which its calls give beside it; for each `let` worked out
    /// again (`Program::again`), the function's name alone.
    again_names: HashMap<LocalId, (String, String)>,
    /// Each value given again (`TExprKind::Given`) once written: the Luau
    /// of its function and of the sets it follows, which its call gives.
    given_fns: HashMap<TExprId, (String, String)>,
    /// The `let`s worked out again that only screens read, each where it
    /// works itself out again: no local holds their first value.
    again_unread: HashSet<LocalId>,
    /// Each action's state a property on this side follows, with its set in
    /// `rivet_shows`: its `StateChanged` runs them, once the action is made.
    input_watches: Vec<(StructId, u32, u32)>,
    /// The loops over entity structs kept in groups being written,
    /// innermost last (`luau/entities.rs`).
    ent: Vec<entities::EntLoop>,
    /// The blocks being written, innermost last, with the `defer`s each has
    /// reached so far, and where a function or a loop begins.
    frames: Vec<Frame>,
    /// Values already worked out into a name, which a second use of the
    /// same expression reads: the list and index of `list[i] += v`, read
    /// again for the value.
    given: HashMap<TExprId, String>,
    /// How many lines are written, but for those that only make a function
    /// value, which do nothing where they stand.
    lines: usize,
    /// Values known to take lines of their own, and those found to on this
    /// writing (`Luau::surprises`).
    takes_lines: &'a HashSet<TExprId>,
    surprises: HashSet<TExprId>,
    /// The structs this Luau reads or makes as arrays.
    placed: std::cell::RefCell<std::collections::BTreeSet<StructId>>,
}

/// A value to work out in its turn (`Writer::in_turn`).
enum Turn {
    Value(TExprId),
    /// One whose text is read twice, or out of its turn: always in a local.
    Held(TExprId),
    /// `o.field`, a field kept flat, as its case and each of its slots.
    Slots(TExprId, String, Vec<String>),
}

impl Turn {
    /// What it works out: for `Slots`, the owner.
    fn expr(&self) -> TExprId {
        match self {
            Turn::Value(e) | Turn::Held(e) | Turn::Slots(e, ..) => *e,
        }
    }
}

/// A block being written, for `defer`: a jump out of it runs what it
/// deferred.
/// A loop over a list that a list's function is written into.
#[derive(Clone)]
struct ListWalk {
    which: ListFn,
    /// What the loop is for: the item found, the new list, the count.
    out: String,
    item: String,
    /// `filter`'s length so far, or `least`'s least number so far.
    more: String,
    /// The lines that put an item `filter` keeps at that place.
    put: Vec<String>,
    /// Whether `least`'s are numbers, so the first is less than `math.huge`.
    numbers: bool,
    /// The item's place, for `map`.
    place: String,
    /// The function's last line, after which the loop goes on by itself.
    end: Option<TExprId>,
}

enum Frame {
    /// A function's body begins: `return` leaves the blocks up to here.
    Function,
    /// A loop's body begins: `break` and `continue` leave the blocks up to
    /// here.
    Loop,
    /// A block, with the local of each `defer` it has reached, in order.
    Block(Vec<String>),
}

impl Writer<'_> {
    /// Several lines of fixed Luau, at the current indent.
    fn lines(&mut self, text: &str) {
        for l in text.lines() {
            self.line(l);
        }
    }

    /// The RemoteEvents: the server makes them, in a folder it parents last
    /// so a client finds them all at once; a client waits for that folder.
    fn remotes(&mut self, remotes: &[FnId]) {
        if self.side == Side::Server {
            self.line("local rivet_remotes = Instance.new(\"Folder\")");
            self.line("rivet_remotes.Name = \"RivetRemotes\"");
            for &f in remotes {
                let n = self.remote_names[f as usize].clone().unwrap();
                let name = &self.p.fns[f as usize].name;
                if self.p.fns[f as usize].latest {
                    // Each call goes unreliably; the newest goes again, and
                    // to a player who joins, through a RemoteEvent.
                    self.line(&format!(
                        "local {n} = Instance.new(\"UnreliableRemoteEvent\")"
                    ));
                    self.line(&format!("{n}.Name = \"{name}\""));
                    self.line(&format!("{n}.Parent = rivet_remotes"));
                    self.line(&format!("local {n}_sure = Instance.new(\"RemoteEvent\")"));
                    self.line(&format!("{n}_sure.Name = \"{name}!\""));
                    self.line(&format!("{n}_sure.Parent = rivet_remotes"));
                } else {
                    self.line(&format!("local {n} = Instance.new(\"RemoteEvent\")"));
                    self.line(&format!("{n}.Name = \"{name}\""));
                    self.line(&format!("{n}.Parent = rivet_remotes"));
                }
            }
            let asks = remotes.iter().any(|&f| self.asks(f));
            if asks {
                // Where the server answers remotes that give back a value.
                self.line("local rivet_reply = Instance.new(\"RemoteEvent\")");
                self.line("rivet_reply.Name = \"rivet reply\"");
                self.line("rivet_reply.Parent = rivet_remotes");
            }
            if remotes.iter().any(|&f| self.tells(f)) {
                // Where a client remote gives a test its value.
                self.line("local rivet_told = Instance.new(\"RemoteEvent\")");
                self.line("rivet_told.Name = \"rivet told\"");
                self.line("rivet_told.Parent = rivet_remotes");
            }
            // One for each action of an input struct the server hears.
            for (n, name) in self.input_remotes() {
                self.line(&format!("local {n} = Instance.new(\"RemoteEvent\")"));
                self.line(&format!("{n}.Name = \"{name}\""));
                self.line(&format!("{n}.Parent = rivet_remotes"));
            }
            // And two for its heads and hands.
            for s in self.pose_structs() {
                let n = format!("remote_input_{s}_poses");
                self.line(&format!("local {n} = Instance.new(\"RemoteEvent\")"));
                self.line(&format!("{n}.Name = \"input {s} poses\""));
                self.line(&format!("{n}.Parent = rivet_remotes"));
                self.line(&format!(
                    "local {n}_stream = Instance.new(\"UnreliableRemoteEvent\")"
                ));
                self.line(&format!("{n}_stream.Name = \"input {s} poses~\""));
                self.line(&format!("{n}_stream.Parent = rivet_remotes"));
            }
            self.line("rivet_remotes.Parent = game:GetService(\"ReplicatedStorage\")");
            if asks {
                self.lines(crate::runtime::ANSWER);
            }
            if remotes.iter().any(|&f| {
                self.p.fns[f as usize].remote == Remote::Server && !self.drops(f).is_empty()
            }) {
                let watched = if self.testing || self.play {
                    "true"
                } else {
                    "game:GetService(\"RunService\"):IsStudio()"
                };
                self.lines(&crate::runtime::WATCH.replace("RIVET_WATCHED", watched));
            }
            let latest: Vec<String> = remotes
                .iter()
                .filter(|&&f| self.p.fns[f as usize].latest)
                .map(|&f| self.remote_names[f as usize].clone().unwrap())
                .collect();
            if !latest.is_empty() {
                self.lines(crate::runtime::LATEST);
            }
            for n in latest {
                self.line(&format!("local {n}_latest = rivet_latest({n}, {n}_sure)"));
            }
            let mut limited: Vec<(String, f64)> = remotes
                .iter()
                .filter_map(|&f| {
                    let n = self.remote_names[f as usize].clone().unwrap();
                    self.p.fns[f as usize].limit.map(|l| (n, l))
                })
                .collect();
            // And each action with a `@limit` that the server hears.
            limited.extend(self.input_limits());
            if !limited.is_empty() {
                self.lines(crate::runtime::LIMIT);
            }
            for (n, per_second) in limited {
                self.line(&format!(
                    "local {n}_limit = rivet_limit({})",
                    number(per_second)
                ));
            }
        } else {
            self.line(
                "local rivet_remotes = game:GetService(\"ReplicatedStorage\"):WaitForChild(\"RivetRemotes\")",
            );
            for &f in remotes {
                let n = self.remote_names[f as usize].clone().unwrap();
                let name = &self.p.fns[f as usize].name;
                self.line(&format!(
                    "local {n} = rivet_remotes:WaitForChild(\"{name}\")"
                ));
                if self.p.fns[f as usize].latest {
                    self.line(&format!(
                        "local {n}_sure = rivet_remotes:WaitForChild(\"{name}!\")"
                    ));
                }
            }
            for (n, name) in self.input_remotes() {
                self.line(&format!(
                    "local {n} = rivet_remotes:WaitForChild(\"{name}\")"
                ));
            }
            for s in self.pose_structs() {
                let n = format!("remote_input_{s}_poses");
                self.line(&format!(
                    "local {n} = rivet_remotes:WaitForChild(\"input {s} poses\")"
                ));
                self.line(&format!(
                    "local {n}_stream = rivet_remotes:WaitForChild(\"input {s} poses~\")"
                ));
            }
            if remotes.iter().any(|&f| self.sends_instances(f)) {
                self.lines(crate::runtime::THERE);
            }
            if remotes.iter().any(|&f| self.p.fns[f as usize].latest) {
                self.lines(crate::runtime::NEWEST);
            }
            if remotes.iter().any(|&f| self.asks(f)) {
                self.line("local rivet_reply = rivet_remotes:WaitForChild(\"rivet reply\")");
                self.lines(crate::runtime::ASK);
            }
            if remotes.iter().any(|&f| self.tells(f)) {
                self.line("local rivet_told = rivet_remotes:WaitForChild(\"rivet told\")");
                self.lines(crate::runtime::TELL);
            }
        }
    }

    /// The RemoteEvent of each action of an `input struct` that the server
    /// hears with a `@limit`, and its presses a second.
    fn input_limits(&self) -> Vec<(String, f64)> {
        let mut out = Vec::new();
        for d in &self.p.inputs {
            let def = &self.p.structs[d.sid as usize];
            if def.input != Some(Side::Server) {
                continue;
            }
            for a in &d.actions {
                if let (Some(l), true) = (a.limit, a.hears != Hears::Nothing) {
                    out.push((format!("remote_input_{}_{}", def.name, a.name), l));
                }
            }
        }
        out
    }

    /// The RemoteEvent of each action of an `input struct` that the server
    /// hears: its local and its name, `input Net.swing`.
    fn input_remotes(&self) -> Vec<(String, String)> {
        let mut out = Vec::new();
        for d in &self.p.inputs {
            let def = &self.p.structs[d.sid as usize];
            if def.input != Some(Side::Server) {
                continue;
            }
            for a in &d.actions {
                if a.hears != Hears::Nothing && a.kind != ActionKind::Pose {
                    out.push((
                        format!("remote_input_{}_{}", def.name, a.name),
                        format!("input {}.{}", def.name, a.name),
                    ));
                }
            }
        }
        out
    }

    /// The name of each `input struct` the server hears a head or hand of,
    /// whose client sends them through two remotes of its own: a
    /// RemoteEvent before each press, `input Body poses`, and an
    /// UnreliableRemoteEvent between them, `input Body poses~`.
    fn pose_structs(&self) -> Vec<String> {
        self.p
            .inputs
            .iter()
            .filter(|d| {
                self.p.structs[d.sid as usize].input == Some(Side::Server)
                    && d.actions
                        .iter()
                        .any(|a| a.kind == ActionKind::Pose && a.hears != Hears::Nothing)
            })
            .map(|d| self.p.structs[d.sid as usize].name.clone())
            .collect()
    }

    /// Each `asset struct`'s animations and sounds, by name, with what to
    /// set on each track or sound (`runtime::ASSETS`), and `animate`'s
    /// runtime where a side gives a character moves.
    fn assets(&mut self, used: &[TExprId]) {
        let mut wanted = HashSet::default();
        for &e in used {
            match self.p.expr(e).kind {
                // An image is its id, written where it is read.
                TExprKind::AssetTemplate(..)
                    if matches!(self.p.types.get(self.p.expr(e).ty), Ty::String) => {}
                TExprKind::AssetTemplate(sid, _)
                | TExprKind::AssetOf(sid, ..)
                | TExprKind::Animate(sid, ..)
                | TExprKind::Animates(sid, _) => {
                    wanted.insert(sid);
                }
                _ => {}
            }
        }
        if wanted.is_empty() {
            return;
        }
        self.lines(crate::runtime::ASSETS);
        let sound = crate::roblox::api().class("Sound").map(|c| c as u32);
        self.voices = used.iter().any(|&e| {
            matches!(self.p.expr(e).kind, TExprKind::AssetOf(..))
                && self.p.types.class_of(self.p.expr(e).ty) == sound
        });
        if self.voices {
            self.lines(crate::runtime::VOICES);
        }
        if used.iter().any(|&e| {
            matches!(
                self.p.expr(e).kind,
                TExprKind::Animate(..) | TExprKind::Animates(..)
            )
        }) {
            self.lines(crate::runtime::MOVES);
        }
        let defs = self.p.assets.clone();
        for d in defs.iter().filter(|d| wanted.contains(&d.sid)) {
            let name = self.p.structs[d.sid as usize].name.clone();
            self.line(&format!("local asset_{name} = {{"));
            self.indent += 1;
            for item in d.items.iter().filter(|item| !item.image) {
                let props: Vec<String> = item
                    .props
                    .iter()
                    .map(|(k, v)| format!("{k} = {v}"))
                    .collect();
                let mut id = String::new();
                string(&mut id, &item.id);
                let props = if props.is_empty() {
                    "{}".to_string()
                } else {
                    format!("{{ {} }}", props.join(", "))
                };
                if item.model {
                    self.line(&format!(
                        "{} = {{ name = \"{}\", of = \"{name}\" }},",
                        item.name, item.name
                    ));
                    continue;
                }
                self.line(&format!(
                    "{} = {{ name = \"{}\", class = \"{}\", id = {id}, props = {props} }},",
                    item.name,
                    item.name,
                    if item.sound { "Sound" } else { "Animation" },
                ));
            }
            self.indent -= 1;
            self.line("}");
        }
    }

    /// Each input struct: on the server, what each player's client sends of
    /// the ones it hears (`runtime::HEARD`), each action with what the
    /// server hears of it and its RemoteEvent; on a client, each one's
    /// `InputContext`, with its actions, bindings and touch buttons, each
    /// action sending what the server hears (`runtime::INPUT`).
    fn inputs(&mut self) {
        let defs = self.p.inputs.clone();
        if self.side == Side::Server {
            let shift = |k: &Keys| k.parts().iter().any(|(k, _)| k.ends_with("Shift"));
            let mut actions = defs.iter().flat_map(|d| &d.actions);
            if actions.any(|a| a.keys.iter().any(shift)) {
                self.lines(crate::runtime::INPUT_SHIFT);
            }
            let heard: Vec<&InputDef> = defs
                .iter()
                .filter(|d| self.p.structs[d.sid as usize].input == Some(Side::Server))
                .collect();
            if heard.is_empty() {
                return;
            }
            let aim = heard.iter().any(|d| {
                d.actions
                    .iter()
                    .any(|a| a.kind == ActionKind::Aim && a.hears != Hears::Nothing)
            });
            // Where a stop names the last calls heard, each press and
            // release goes among them, by its event's number.
            let ring = self.heard_row > 0;
            let posed = self.pose_structs();
            self.lines(&crate::runtime::input_heard(aim, ring, !posed.is_empty()));
            for d in heard {
                let name = self.p.structs[d.sid as usize].name.clone();
                self.line(&format!("local input_{name} = rivet_heard({{"));
                self.indent += 1;
                for (i, a) in d.actions.iter().enumerate() {
                    let mut entry = vec![
                        format!("\"{}\"", a.name),
                        format!("\"{}\"", a.kind.name()),
                        a.hears.luau().to_string(),
                    ];
                    // A head or hand: what it tracks and its reach.
                    if let Some((track, reach)) = &a.track {
                        entry.push(format!("\"{track}\""));
                        entry.push(number(*reach));
                        self.line(&format!("{{ {} }},", entry.join(", ")));
                        continue;
                    }
                    if a.hears != Hears::Nothing {
                        entry.push(format!("remote_input_{name}_{}", a.name));
                        let limit = match a.limit {
                            Some(_) => format!("remote_input_{name}_{}_limit", a.name),
                            None => "nil".into(),
                        };
                        entry.push(limit);
                        if ring && a.kind.button() {
                            for which in [0, 1] {
                                let n = self.heard_input_number(d.sid, i as u32, which);
                                entry.push(n.map_or("nil".into(), |n| n.to_string()));
                            }
                        }
                        // A `nil` at the end is left out.
                        while entry.last().is_some_and(|e| e == "nil") {
                            entry.pop();
                        }
                    } else {
                        entry.push("nil".into());
                    }
                    self.line(&format!("{{ {} }},", entry.join(", ")));
                }
                self.indent -= 1;
                if posed.contains(&name) {
                    self.line(&format!(
                        "}}, remote_input_{name}_poses, remote_input_{name}_poses_stream)"
                    ));
                } else {
                    self.line("})");
                }
            }
            if ring {
                for (sid, i, which) in self.heard_inputs() {
                    let n = self.heard_input_number(sid, i, which).unwrap();
                    let def = &self.p.structs[sid as usize];
                    let a = self.action_def(sid, i);
                    let event = ["Pressed", "Released", "StateChanged"][which as usize];
                    let how = match (which, a.kind) {
                        (0, ActionKind::Aim) => ", \"a\"",
                        (2, _) => ", \"v\"",
                        _ => "",
                    };
                    self.line(&format!(
                        "rivet_said[{n}] = {{\"{}.{}.{event}\", false{how}}}",
                        def.name, a.name
                    ));
                }
            }
            return;
        }
        let vr = defs
            .iter()
            .any(|d| d.actions.iter().any(|a| a.vr.is_some()));
        let posed = self.pose_structs();
        self.lines(&crate::runtime::input_client(vr, !posed.is_empty()));
        let aims = |d: &InputDef| d.actions.iter().any(|a| a.kind == ActionKind::Aim);
        if defs.iter().any(aims) {
            self.lines(&crate::runtime::input_aim(!posed.is_empty()));
        }
        let poses = |d: &InputDef| d.actions.iter().any(|a| a.kind == ActionKind::Pose);
        if defs.iter().any(poses) {
            self.lines(crate::runtime::INPUT_POSES);
        }
        for d in &defs {
            let def = &self.p.structs[d.sid as usize];
            let name = def.name.clone();
            let server = def.input == Some(Side::Server);
            let sends_poses = posed.contains(&name);
            // Its heads and hands first, so a press sends where they are.
            if poses(d) {
                self.line(&format!(
                    "local input_{name}_poses, input_{name}_before = rivet_poses({{"
                ));
                self.indent += 1;
                for a in d.actions.iter().filter(|a| a.kind == ActionKind::Pose) {
                    let track = &a.track.as_ref().unwrap().0;
                    let heard = server && a.hears != Hears::Nothing;
                    self.line(&format!("{{ \"{}\", \"{track}\", {heard} }},", a.name));
                }
                self.indent -= 1;
                if sends_poses {
                    self.line(&format!(
                        "}}, remote_input_{name}_poses, remote_input_{name}_poses_stream)"
                    ));
                } else {
                    self.line("})");
                }
            }
            self.line(&format!(
                "local input_{name}, input_{name}_actions = rivet_input(\"{name}\", {{"
            ));
            self.indent += 1;
            for a in &d.actions {
                if a.kind == ActionKind::Pose {
                    continue;
                }
                let keys: Vec<String> = a.keys.iter().map(key_table).collect();
                let touch = match &a.touch {
                    Some(t) => format!("\"{}\"", t.replace('\\', "\\\\").replace('"', "\\\"")),
                    None => "nil".into(),
                };
                let sends = if server && a.hears != Hears::Nothing {
                    format!(", {}, remote_input_{name}_{}", a.hears.luau(), a.name)
                } else {
                    String::new()
                };
                // An `Aim` is a `Bool` to Roblox; its button and what it
                // sends are `rivet_aims`'.
                if a.kind == ActionKind::Aim {
                    let vr = match &a.vr {
                        Some(k) => format!(", nil, nil, {}", vr_table(k)),
                        None => String::new(),
                    };
                    self.line(&format!(
                        "{{ \"{}\", \"Bool\", {{ {} }}, nil{vr} }},",
                        a.name,
                        keys.join(", ")
                    ));
                    continue;
                }
                // A headset's button goes seventh, after what it sends.
                let (touch, sends) = match &a.vr {
                    Some(k) => {
                        let sends = if sends.is_empty() {
                            ", nil, nil".to_string()
                        } else {
                            sends
                        };
                        (touch, format!("{sends}, {}", vr_table(k)))
                    }
                    None => (touch, sends),
                };
                self.line(&format!(
                    "{{ \"{}\", \"{}\", {{ {} }}, {touch}{sends} }},",
                    a.name,
                    a.kind.name(),
                    keys.join(", ")
                ));
            }
            self.indent -= 1;
            if sends_poses {
                self.line(&format!("}}, input_{name}_before)"));
            } else {
                self.line("})");
            }
            if poses(d) {
                self.line(&format!(
                    "for k, v in input_{name}_poses do input_{name}_actions[k] = v end"
                ));
            }
            if !aims(d) {
                continue;
            }
            self.line(&format!(
                "local input_{name}_aims = rivet_aims(input_{name}, input_{name}_actions, {{"
            ));
            self.indent += 1;
            for a in d.actions.iter().filter(|a| a.kind == ActionKind::Aim) {
                let touch = match &a.touch {
                    Some(t) => format!("\"{}\"", t.replace('\\', "\\\\").replace('"', "\\\"")),
                    None => "nil".into(),
                };
                let sends = if server && a.hears != Hears::Nothing {
                    format!(", {}, remote_input_{name}_{}", a.hears.luau(), a.name)
                } else {
                    String::new()
                };
                self.line(&format!("{{ \"{}\", {touch}{sends} }},", a.name));
            }
            self.indent -= 1;
            if sends_poses {
                self.line(&format!("}}, input_{name}_before)"));
            } else {
                self.line("})");
            }
        }
        for (sid, a, set) in std::mem::take(&mut self.input_watches) {
            let def = &self.p.structs[sid as usize];
            let line = format!(
                "input_{}_actions.{}.StateChanged:Connect(function() rivet_show(rivet_shows[{set}]) end)",
                def.name, def.fields[a as usize].0
            );
            self.line(&line);
        }
    }

    /// Whether an input struct's action is an `Aim`.
    fn aims(&self, sid: StructId, i: u32) -> bool {
        let name = &self.p.structs[sid as usize].fields[i as usize].0;
        self.p.inputs.iter().any(|d| {
            d.sid == sid
                && d.actions
                    .iter()
                    .any(|a| a.name == *name && a.kind == ActionKind::Aim)
        })
    }

    /// A synced name's sender, `rivet_syncs[i]`: what it holds now, how it
    /// goes to every client, and to one who joins.
    fn sync_setup(&mut self, i: usize) {
        let (l, f) = self.p.synced[i];
        let name = self.names[l as usize].clone();
        let r = self.remote_names[f as usize].clone().unwrap();
        let mut pack = vec!["v".to_string()];
        self.sent_client(f, &mut pack, 0);
        let pack = &pack[0];
        self.line(&format!(
            "rivet_syncs[{}] = rivet_sync(function() return {name} end, function(v) {r}:FireAllClients({pack}) end, function(p, v) {r}:FireClient(p, {pack}) end)",
            i + 1
        ));
    }

    /// Whether a remote gives back a value, which its client waits for.
    fn asks(&self, f: FnId) -> bool {
        let func = &self.p.fns[f as usize];
        func.remote == Remote::Server && func.ret != crate::types::UNIT
    }

    /// A client remote that gives a test what its player's side holds.
    fn tells(&self, f: FnId) -> bool {
        let func = &self.p.fns[f as usize];
        func.remote == Remote::Client && func.ret != crate::types::UNIT
    }

    /// A saved struct's registration: its name, a fresh one, and the shape
    /// of its fields, which a load checks and a save writes.
    fn saved(&mut self, s: StructId, mirror: bool, trades: bool) {
        let def = &self.p.structs[s as usize];
        let name = self.struct_names[s as usize].clone();
        let fresh = def.fresh.unwrap();
        // The lines are the struct's, so a line map names it.
        let outer = self.at;
        self.at = self.rivet_line(fresh);
        self.line(&format!(
            "local {name} = rivet_saved(\"{}\", function()",
            def.name
        ));
        self.indent += 1;
        let v = self.value(fresh);
        self.line(&format!("return {}", v.text));
        self.indent -= 1;
        let entries = self.fields_shape(s, false);
        self.line("end, {");
        self.indent += 1;
        for e in entries {
            self.line(&e);
        }
        self.indent -= 1;
        let mirror = if mirror { "rivet_dirty" } else { "false" };
        // A trade that is undone puts fields back by hand: what follows
        // this struct's fields, and every list and map, runs again.
        let mut sets: Vec<u32> = self
            .followed
            .iter()
            .copied()
            .filter(|_| trades)
            .filter(|&i| match &self.p.shows[i as usize] {
                ShowKey::Field(f, _) => *f == s,
                ShowKey::List(_) | ShowKey::Map(_) => true,
                _ => false,
            })
            .collect();
        sets.sort_unstable();
        let sets: Vec<String> = sets.into_iter().map(|i| self.show_set(i)).collect();
        if sets.is_empty() {
            self.line(&format!("}}, {mirror})"));
        } else {
            self.line(&format!(
                "}}, {mirror}, function() rivet_show_sets(nil, nil, {}) end)",
                sets.join(", ")
            ));
        }
        if let Some((old, _)) = &def.kept_as {
            self.line(&format!("{name}.store = \"{old}\""));
        }
        if mirror != "false" {
            self.line(&format!(
                "{name}.remote = rivet_mirror_remote(\"{}\")",
                def.name
            ));
        }
        self.at = outer;
    }

    /// Each `saved remote fn`, in its saved struct's `asks` by name: what it
    /// does, the shapes of what it is given and gives, and what tells the
    /// game's `on strike` that it was done.
    fn rulings(&mut self) {
        for f in 0..self.p.fns.len() {
            let Some(r) = self.p.fns[f].ruling else {
                continue;
            };
            let func = &self.p.fns[f];
            let of = self.struct_names[r.of as usize].clone();
            let given: Vec<String> = func.params[1..]
                .iter()
                .map(|&l| {
                    let local = &self.p.locals[l as usize];
                    format!("{{\"{}\", {}}}", local.name, self.shape(local.ty))
                })
                .collect();
            let gives = if func.ret == crate::types::UNIT {
                "nil".to_string()
            } else {
                self.shape(func.ret)
            };
            let heard = heard_done(self.p, r.done);
            let name = func.name.clone();
            let mut started = String::new();
            string(&mut started, &format!("saved remote `{name}`"));
            self.line(&format!("{of}.asks.{name} = {{"));
            self.indent += 1;
            self.line(&format!("given = {{ {} }},", given.join(", ")));
            self.line(&format!("gives = {gives},"));
            self.line(&format!(
                "run = rivet_thread({started}, function(out, ...) out[1] = {}(...) end, true),",
                self.fn_names[f]
            ));
            if heard {
                self.line(&format!(
                    "done = function(...) rivet_fire({}, ...) end,",
                    self.fn_names[r.done as usize]
                ));
            }
            self.indent -= 1;
            self.line("}");
        }
    }

    /// A player struct's registration: a fresh one, and the Luau keys a
    /// reset sets again; and when a client reads it as `.mine`, the shape of
    /// each field it reads, which the server sends it.
    fn per_player(&mut self, s: StructId, mirror: bool) {
        let def = &self.p.structs[s as usize];
        let name = self.struct_names[s as usize].clone();
        let fresh = def.fresh.unwrap();
        // The lines are the struct's, so a line map names it.
        let outer = self.at;
        self.at = self.rivet_line(fresh);
        self.line(&format!("local {name} = rivet_per_player(function()"));
        self.indent += 1;
        let v = self.value(fresh);
        self.line(&format!("return {}", v.text));
        self.indent -= 1;
        let keys: Vec<String> = self
            .storage
            .keys(self.p, s)
            .iter()
            .map(|k| format!("\"{k}\""))
            .collect();
        let life: Vec<String> = def
            .life
            .iter()
            .flat_map(|f| {
                let mut ks = vec![f.to_string()];
                ks.extend(self.storage.flat_slots(s, f));
                ks
            })
            .map(|k| format!("\"{k}\""))
            .collect();
        if life.is_empty() {
            self.line(&format!("end, {{ {} }})", keys.join(", ")));
        } else {
            self.line(&format!(
                "end, {{ {} }}, {{ {} }})",
                keys.join(", "),
                life.join(", ")
            ));
        }
        if mirror {
            let title = def.name.clone();
            let sent = self.p.mirror_fields(s);
            let entries = self.fields_shape_of(s, false, Some(&sent));
            if entries.is_empty() {
                self.line(&format!("rivet_mirror_kind({name}, \"{title}\", {{}})"));
            } else {
                self.line(&format!("rivet_mirror_kind({name}, \"{title}\", {{"));
                self.indent += 1;
                for e in entries {
                    self.line(&e);
                }
                self.indent -= 1;
                self.line("})");
            }
        }
        self.at = outer;
    }

    /// A client's copy of its player's saved struct, `Progress.mine`: its
    /// defaults until the server sends it, and the sets of what follows it.
    fn mine(&mut self, s: StructId) {
        let def = &self.p.structs[s as usize];
        let name = self.struct_names[s as usize].clone();
        let fresh = def.fresh.unwrap();
        let per_player = def.per_player;
        // The lines are the struct's, so a line map names it.
        let outer = self.at;
        self.at = self.rivet_line(fresh);
        self.line(&format!(
            "local {name} = rivet_mine(\"{}\", function()",
            def.name
        ));
        self.indent += 1;
        // A player struct's copy holds only the fields the client reads,
        // each from its default, which may be the server's alone otherwise.
        let sent = if per_player {
            Some(self.p.mirror_fields(s))
        } else {
            None
        };
        if let Some(sent) = &sent {
            let fields = self.p.structs[s as usize].fields.clone();
            let mut parts = Vec::new();
            for (field, _, default) in &fields {
                if !sent.contains(field) {
                    continue;
                }
                let v = match default {
                    Some(d) => self.value(*d).text,
                    None => "nil".to_string(),
                };
                parts.push(format!("{field} = {v}"));
            }
            self.line(&format!("return {{{}}}", parts.join(", ")));
        } else {
            let v = self.value(fresh);
            self.line(&format!("return {}", v.text));
        }
        self.indent -= 1;
        let entries = self.fields_shape_of(s, false, sent.as_deref());
        self.line("end, {");
        self.indent += 1;
        for e in entries {
            self.line(&e);
        }
        self.indent -= 1;
        let shows: Vec<String> = self
            .p
            .mine_shows
            .iter()
            .find(|(m, _)| *m == s)
            .map(|(_, v)| {
                v.iter()
                    .map(|i| format!("rivet_shows[{}]", i + 1))
                    .collect()
            })
            .unwrap_or_default();
        if shows.is_empty() {
            self.line("})");
        } else {
            self.line(&format!("}}, {})", shows.join(", ")));
        }
        self.at = outer;
    }

    /// `rivet_Rock_hits(rock)`: a tag struct's field, read from its
    /// attribute, or under its `@was` name; the default when it is missing or
    /// not of the field's type, as when it was set by hand in Studio. A field
    /// that holds an Instance holds an InstanceHandle: the Instance while it
    /// is on this side and in the game (a destroyed one stays in the handle
    /// on the server), and `rivet_await_Rock_target` waits for it to come.
    fn attr_reader(&mut self, s: StructId, i: u32, wait: bool) {
        let def = &self.p.structs[s as usize];
        let (name, ty, default) = def.fields[i as usize];
        let was = def.was.get(i as usize).cloned().flatten();
        let reader = if wait {
            format!("rivet_await_{}_{name}", def.name)
        } else {
            format!("rivet_{}_{name}", def.name)
        };
        self.line(&format!("local function {reader}(i: Instance): any"));
        self.indent += 1;
        self.line(&format!("local v = i:GetAttribute(\"{name}\")"));
        if let Some(old) = was {
            self.line(&format!(
                "if v == nil then v = i:GetAttribute(\"{old}\") end"
            ));
        }
        let inner = self.p.types.strip_optional(ty);
        if self.p.types.class_of(inner).is_some() {
            self.line("if typeof(v) == \"InstanceHandle\" then");
            self.indent += 1;
            self.line(if wait { "v = v:Wait()" } else { "v = v:Get()" });
            if self.play && self.is_player(inner) {
                self.line("v = rivet_play.player_of(v)");
            }
            let mut test = "v ~= nil and v.Parent ~= nil".to_string();
            match self.p.types.get(inner) {
                Ty::Class(c) if crate::roblox::api().classes[*c as usize].name == "Instance" => {}
                Ty::Class(c) => {
                    let class = &crate::roblox::api().classes[*c as usize].name;
                    test += &format!(" and v:IsA(\"{class}\")");
                }
                Ty::Tag(t) => {
                    let (tag, class) = self.tag_names(*t);
                    test += &format!(" and v:IsA(\"{class}\") and v:HasTag(\"{tag}\")");
                }
                _ => unreachable!("an Instance field holds a class or a tag struct"),
            }
            self.line(&format!("if {test} then"));
        } else if let Some(en) = self.plain_enum(ty) {
            // Kept by the case's name.
            let names = format!("rivet_names_{}", self.p.enums[en as usize].name);
            self.line(&format!(
                "local c = if type(v) == \"string\" then table.find({names}, v) else nil"
            ));
            // A missing one, or one that names no case, takes the default.
            self.line("if c ~= nil then");
        } else {
            let test = self.check(ty, "v");
            self.line(&format!("if {test} then"));
        }
        self.indent += 1;
        self.line(if self.plain_enum(ty).is_some() {
            "return c - 1"
        } else {
            "return v"
        });
        self.indent -= 1;
        self.line("end");
        if self.p.types.class_of(inner).is_some() {
            self.indent -= 1;
            self.line("end");
        }
        match default {
            Some(d) => {
                let v = self.value(d);
                self.line(&format!("return {}", v.text));
            }
            None => self.line("return nil"),
        }
        self.indent -= 1;
        self.line("end");
    }

    /// A type with children's table, by name.
    fn kids_name(&self, s: StructId) -> String {
        format!(
            "rivet_kids_{}",
            self.p.structs[s as usize].name.replace('.', "__")
        )
    }

    /// What a child must be, for the runtime: a class's name, or a type with
    /// children's table.
    fn kid_kind(&self, ty: crate::types::TypeId) -> String {
        match self.p.types.get(self.p.types.strip_optional(ty)) {
            Ty::Kids(k) => self.kids_name(*k),
            Ty::Class(c) => format!("\"{}\"", crate::roblox::api().classes[*c as usize].name),
            _ => unreachable!("a child is a class or a type with children"),
        }
    }

    /// `s` after every table its children not marked `?` name.
    fn kids_order(&self, s: StructId, out: &mut Vec<StructId>) {
        if out.contains(&s) {
            return;
        }
        for (_, ty, _) in &self.p.structs[s as usize].fields {
            if let Ty::Kids(k) = self.p.types.get(*ty) {
                self.kids_order(*k, out);
            }
        }
        out.push(s);
    }

    fn kids_table(&mut self, s: StructId) {
        let def = &self.p.structs[s as usize];
        let class = &crate::roblox::api().classes[def.children.unwrap() as usize].name;
        let mut items = vec![format!("\"{class}\"")];
        for (name, ty, _) in &def.fields {
            if !self.p.types.is_optional(*ty) {
                items.push(format!("\"{name}\""));
                items.push(self.kid_kind(*ty));
            }
        }
        let line = format!("local {} = {{{}}}", self.kids_name(s), items.join(", "));
        self.line(&line);
    }

    /// The children of a type not marked `?`, each by its field's place.
    fn sure_kids(&self, s: StructId) -> Vec<u32> {
        let def = &self.p.structs[s as usize];
        (0..def.fields.len() as u32)
            .filter(|&i| !self.p.types.is_optional(def.fields[i as usize].1))
            .collect()
    }

    fn check_name(&self, s: StructId) -> String {
        format!(
            "rivet_is_{}",
            self.p.structs[s as usize].name.replace('.', "__")
        )
    }

    /// `rivet_is_Character(x, class)`: `x` when it is of the type's class
    /// (looked at unless `class` is false) and holds each child not marked
    /// `?`, of its type, then each of those children; else nil. What
    /// `rivet_as_kids` looks at, in the same order, without its table.
    fn kids_check(&mut self, s: StructId) {
        let def = &self.p.structs[s as usize];
        let class = crate::roblox::api().classes[def.children.unwrap() as usize]
            .name
            .clone();
        let kids: Vec<(String, TypeId)> = self
            .sure_kids(s)
            .into_iter()
            .map(|i| {
                let (name, ty, _) = &def.fields[i as usize];
                (name.to_string(), *ty)
            })
            .collect();
        let none = vec!["nil"; kids.len() + 1].join(", ");
        let name = self.check_name(s);
        self.line(&format!(
            "local function {name}(x: Instance?, class: boolean?)"
        ));
        self.indent += 1;
        self.line(&format!(
            "if x == nil or class ~= false and not x:IsA(\"{class}\") then"
        ));
        self.indent += 1;
        self.line(&format!("return {none}"));
        self.indent -= 1;
        self.line("end");
        let mut found = Vec::new();
        for (i, (child, ty)) in kids.iter().enumerate() {
            let c = format!("c{}", i + 1);
            self.line(&format!("local {c} = x:FindFirstChild(\"{child}\")"));
            let test = match self.p.types.get(*ty) {
                Ty::Kids(k) => format!("rivet_as_kids({c}, {}) == nil", self.kids_name(*k)),
                Ty::Class(k) => format!(
                    "{c} == nil or not {c}:IsA(\"{}\")",
                    crate::roblox::api().classes[*k as usize].name
                ),
                _ => unreachable!("a child is a class or a type with children"),
            };
            self.line(&format!("if {test} then"));
            self.indent += 1;
            if self.listens {
                self.line("rivet_see(x, \"+\")");
            }
            self.line(&format!("return {none}"));
            self.indent -= 1;
            self.line("end");
            found.push(c);
        }
        self.line(&format!("return x, {}", found.join(", ")));
        self.indent -= 1;
        self.line("end");
    }

    /// Each struct a saved field holds, and each enum whose cases hold
    /// values, gets its shape first, empty, so shapes can name each other;
    /// then each is filled.
    fn shapes(&mut self, kept: &[bool], cases: &[EnumId]) {
        let nested: Vec<StructId> = (0..self.p.structs.len() as StructId)
            .filter(|&s| kept[s as usize] && !self.p.structs[s as usize].saved)
            .collect();
        for &s in &nested {
            let name = &self.p.structs[s as usize].name;
            self.line(&format!("local rivet_shape_{name} = {{}}"));
        }
        for &e in cases {
            let name = &self.p.enums[e as usize].name;
            self.line(&format!("local rivet_cases_{name} = {{ tags = {{}} }}"));
        }
        for &e in cases {
            self.cases_shape(e);
        }
        for &s in &nested {
            let name = self.p.structs[s as usize].name.clone();
            let entries = self.fields_shape(s, true);
            self.line(&format!("rivet_shape_{name}.fields = {{"));
            self.indent += 1;
            for e in entries {
                self.line(&e);
            }
            self.indent -= 1;
            self.line("}");
        }
    }

    /// Each case of an enum whose cases hold values: the one table of a case
    /// with none, or each value's name and shape, in order.
    fn cases_shape(&mut self, e: EnumId) {
        let def = self.p.enums[e as usize].clone();
        self.line(&format!("rivet_cases_{}.tags = {{", def.name));
        self.indent += 1;
        for (c, case) in def.cases.iter().enumerate() {
            let held = if case.fields.is_empty() {
                let whole = self
                    .declared_cases
                    .get(&(e, c as u32))
                    .cloned()
                    .unwrap_or_else(|| format!("{{\"{}\"}}", case.name));
                format!("whole = {whole}")
            } else {
                let names = case.kept_names();
                let values: Vec<String> = names
                    .iter()
                    .zip(&case.fields)
                    .map(|(name, (_, ty))| format!("{{\"{name}\", {}}}", self.shape(*ty)))
                    .collect();
                values.join(", ")
            };
            self.line(&format!("{} = {{{held}}},", case.name));
        }
        self.indent -= 1;
        self.line("}");
    }

    /// One entry a field: its name, its shape, a function that gives its
    /// default (for a struct inside a save), and its old name. The default
    /// functions are written first, as lines of their own.
    fn fields_shape(&mut self, s: StructId, defaults: bool) -> Vec<String> {
        self.fields_shape_of(s, defaults, None)
    }

    /// `fields_shape` of the fields named in `only`, or of every field.
    fn fields_shape_of(
        &mut self,
        s: StructId,
        defaults: bool,
        only: Option<&[Name]>,
    ) -> Vec<String> {
        let fields = self.p.structs[s as usize].fields.clone();
        let was = self.p.structs[s as usize].was.clone();
        let mut out = Vec::new();
        for (i, (name, ty, default)) in fields.iter().enumerate() {
            if only.is_some_and(|o| !o.contains(name)) {
                continue;
            }
            let mut parts = vec![format!("\"{name}\""), self.shape(*ty)];
            match default {
                Some(d) if defaults => {
                    let t = self.temp();
                    self.line(&format!("local function {t}()"));
                    self.indent += 1;
                    let v = self.value(*d);
                    self.line(&format!("return {}", v.text));
                    self.indent -= 1;
                    self.line("end");
                    parts.push(t);
                }
                _ => parts.push("nil".into()),
            }
            if let Some(o) = was.get(i).cloned().flatten() {
                parts.push(format!("\"{o}\""));
            }
            out.push(format!("{{{}}},", parts.join(", ")));
        }
        out
    }

    /// The enum, without values, that a value of this type holds, past `?`.
    fn plain_enum(&self, ty: crate::types::TypeId) -> Option<EnumId> {
        match self.p.types.get(self.p.types.strip_optional(ty)) {
            Ty::OwnEnum(e, _) if !self.p.enums[*e as usize].has_data() => Some(*e),
            _ => None,
        }
    }

    /// A tag field's value as its attribute keeps it: a case by its name.
    fn attr_value(&mut self, ty: crate::types::TypeId, v: Val) -> String {
        // In a test on Roblox a test player is a table: its attribute holds
        // the Instance that stands in for it, read back as the player.
        if self.play && self.is_player(ty) {
            return format!("rivet_play.real({})", v.text);
        }
        let Some(en) = self.plain_enum(ty) else {
            return v.text;
        };
        let names = format!("rivet_names_{}", self.p.enums[en as usize].name);
        if self.p.types.is_optional(ty) {
            let t = self.temp();
            self.line(&format!("local {t} = {}", v.text));
            format!("if {t} == nil then nil else {names}[{t} + 1]")
        } else {
            format!("{names}[{} + 1]", v.at(P_ADD))
        }
    }

    /// An enum's case names as a Luau list, in order: a case's place from 0
    /// is its value, so its name is `names[v + 1]`.
    fn case_names(&self, e: EnumId) -> String {
        let names: Vec<String> = self.p.enums[e as usize]
            .cases
            .iter()
            .map(|c| format!("\"{}\"", c.name))
            .collect();
        format!("{{{}}}", names.join(", "))
    }

    /// How a data store keeps a value of type `ty`.
    fn shape(&self, ty: crate::types::TypeId) -> String {
        let api = crate::roblox::api();
        match self.p.types.get(ty) {
            Ty::Int => "\"int\"".into(),
            Ty::Number | Ty::Moment => "\"number\"".into(),
            Ty::String | Ty::Rich => "\"string\"".into(),
            Ty::Bool => "\"bool\"".into(),
            Ty::Data(d, _) => format!("\"{}\"", api.datatypes[*d as usize].name),
            Ty::OwnEnum(e, _) if self.p.enums[*e as usize].has_data() => {
                format!("rivet_cases_{}", self.p.enums[*e as usize].name)
            }
            // A case is kept by its name, so a save outlives a reordering.
            Ty::OwnEnum(e, _) => format!("{{cases = {}}}", self.case_names(*e)),
            Ty::Optional(t) => format!("{{maybe = {}}}", self.shape(*t)),
            Ty::List(t) => format!("{{list = {}}}", self.shape(*t)),
            Ty::Map(k, v) => format!("{{key = {}, map = {}}}", self.shape(*k), self.shape(*v)),
            // Kept as the map it is in Luau, each value a key to `true`.
            Ty::Set(t) => format!("{{key = {}, set = true}}", self.shape(*t)),
            Ty::Struct(s, _) => format!("rivet_shape_{}", self.p.structs[*s as usize].name),
            // Only in a client's `.mine`.
            Ty::Class(_) if self.is_player(ty) => "\"Player\"".into(),
            _ => "\"bool\"".into(),
        }
    }

    /// The test a server runs on a value a client sent, which must hold for
    /// the remote to run.
    fn check(&self, ty: crate::types::TypeId, v: &str) -> String {
        let api = crate::roblox::api();
        match self.p.types.get(ty) {
            Ty::Int => format!("type({v}) == \"number\" and {v} // 1 == {v} and {v} * 0 == 0"),
            Ty::Number | Ty::Moment => format!("type({v}) == \"number\" and {v} * 0 == 0"),
            Ty::String | Ty::Rich => format!("type({v}) == \"string\""),
            Ty::Bool => format!("type({v}) == \"boolean\""),
            Ty::Data(d, _) => {
                let name = &api.datatypes[*d as usize].name;
                match name.as_str() {
                    // One whose numbers end may still have no length: Roblox's
                    // vectors are 32 bits (`endless` in wire.rs).
                    "Vector3" => {
                        format!("typeof({v}) == \"Vector3\" and vector.dot({v}, {v}) * 0 == 0")
                    }
                    "Vector2" => format!(
                        "typeof({v}) == \"Vector2\" and {v}.X * {v}.X + {v}.Y * {v}.Y < {:e}",
                        wire::FAR
                    ),
                    "Color3" => {
                        format!("typeof({v}) == \"Color3\" and ({v}.R + {v}.G + {v}.B) * 0 == 0")
                    }
                    "CFrame" => {
                        let long = ["Position", "XVector", "YVector", "ZVector"]
                            .map(|part| format!("vector.magnitude({v}.{part})"))
                            .join(" + ");
                        format!("typeof({v}) == \"CFrame\" and ({long}) * 0 == 0")
                    }
                    _ => format!("typeof({v}) == \"{name}\""),
                }
            }
            Ty::Enum(e) => {
                let name = &api.enums[*e as usize].name;
                format!("typeof({v}) == \"EnumItem\" and {v}.EnumType == Enum.{name}")
            }
            // In a test on Roblox, a player is its stand-in.
            Ty::Class(c) if self.play && api.classes[*c as usize].name == "Player" => {
                format!("rivet_play.is_player({v})")
            }
            Ty::Class(c) => {
                let name = &api.classes[*c as usize].name;
                format!("typeof({v}) == \"Instance\" and {v}:IsA(\"{name}\")")
            }
            Ty::Tag(s) => {
                let def = &self.p.structs[*s as usize];
                let name = &api.classes[def.tag.unwrap() as usize].name;
                format!(
                    "typeof({v}) == \"Instance\" and {v}:IsA(\"{name}\") and {v}:HasTag(\"{}\")",
                    def.kept_name()
                )
            }
            Ty::OwnEnum(e, _) if self.p.enums[*e as usize].has_data() => {
                let cases: Vec<String> = self.p.enums[*e as usize]
                    .cases
                    .iter()
                    .map(|c| format!("{v} == \"{}\"", c.name))
                    .collect();
                cases.join(" or ")
            }
            Ty::OwnEnum(e, _) => format!(
                "type({v}) == \"number\" and {v} // 1 == {v} and {v} >= 0 and {v} < {}",
                self.p.enums[*e as usize].cases.len()
            ),
            Ty::Optional(t) => format!("{v} == nil or {}", self.check(*t, v)),
            _ => "true".into(),
        }
    }

    /// The test a value a client sent must pass, when it comes as it is and
    /// not packed: its type's, and for a string, valid UTF-8 of at most `cap`
    /// characters. A character takes at most 4 bytes, so `utf8.len` never
    /// walks more than `4 * cap` of them.
    fn sent_check(&self, ty: crate::types::TypeId, v: &str, cap: u32) -> String {
        match self.p.types.get(ty) {
            Ty::String => format!(
                "type({v}) == \"string\" and #{v} <= {} and (utf8.len({v}) or {}) <= {cap}",
                cap as u64 * 4,
                cap as u64 + 1
            ),
            Ty::Optional(t) => format!("{v} == nil or {}", self.sent_check(*t, v, cap)),
            _ => self.check(ty, v),
        }
    }

    /// How a stop writes a value a remote was sent, as Luau: an enum by its
    /// cases' names, `"i"` an Instance by its place, `"c"` a case with values
    /// by its name, `"s"` a string in quotes, `"v"` as it is.
    fn said_how(&self, ty: crate::types::TypeId) -> String {
        let ty = self.p.types.strip_optional(ty);
        match self.p.types.get(ty) {
            Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_) => "\"i\"".into(),
            Ty::OwnEnum(e, _) if self.p.enums[*e as usize].has_data() => "\"c\"".into(),
            Ty::OwnEnum(e, _) => self.case_names(*e),
            Ty::String | Ty::Rich => "\"s\"".into(),
            _ => "\"v\"".into(),
        }
    }

    /// A remote's call whose values pack where it is made (`wire::in_place`):
    /// the values are worked out in order, each written into a buffer of
    /// their size as it comes, and a Vector3 made for the call is written as
    /// its three numbers, never made. What the call sends: the player first
    /// when `first` is 1, then the buffer.
    fn pack_in_place(&mut self, f: FnId, args: &[TExprId], first: usize) -> Option<String> {
        let (size, slots) = self.in_place(f)?;
        // Each value, or a vector's parts when it is made here.
        let mut exprs: Vec<TExprId> = args[..first].to_vec();
        let mut made: Vec<bool> = Vec::new();
        for (&a, (_, slot)) in args[first..].iter().zip(&slots) {
            match (slot, &self.p.expr(a).kind) {
                (wire::Slot::Parts(parts), TExprKind::Static(path, xs))
                    if path == "Vector3.new" && parts.len() == 3 && xs.len() == 3 =>
                {
                    exprs.extend(xs);
                    made.push(true);
                }
                _ => {
                    exprs.push(a);
                    made.push(false);
                }
            }
        }
        let vs = self.values(&exprs);
        let mut vs = vs.into_iter();
        let mut sent: Vec<String> = (0..first).map(|_| vs.next().unwrap().text).collect();
        let b = self.temp();
        self.line(&format!("local {b} = buffer.create({size})"));
        for ((at, slot), made) in slots.iter().zip(made) {
            match slot {
                wire::Slot::As(ty) => {
                    let v = vs.next().unwrap().text;
                    self.line(&format!("buffer.write{ty}({b}, {at}, {v})"));
                }
                wire::Slot::Bool => {
                    let v = vs.next().unwrap().text;
                    self.line(&format!("buffer.writeu8({b}, {at}, if {v} then 1 else 0)"));
                }
                wire::Slot::Parts(parts) => {
                    let whole = if made {
                        None
                    } else {
                        let v = vs.next().unwrap().text;
                        let t = self.temp();
                        self.line(&format!("local {t} = {v}"));
                        Some(t)
                    };
                    for (k, part) in parts.iter().enumerate() {
                        let v = match &whole {
                            Some(t) => format!("{t}.{part}"),
                            None => vs.next().unwrap().text,
                        };
                        self.line(&format!("buffer.writef32({b}, {}, {v})", at + 4 * k as u32));
                    }
                }
            }
        }
        sent.push(b);
        Some(sent.join(", "))
    }

    /// How a stop writes the calls of remote number `heard`: its name, its
    /// reader when its values come packed, and how to write each value.
    fn said_line(&mut self, f: FnId, heard: usize) {
        if self.heard_row == 0 {
            return;
        }
        let func = &self.p.fns[f as usize];
        let reader = if self.packs(f) {
            format!("rivet_unpack.{}", func.name)
        } else {
            "false".into()
        };
        let mut said = vec![format!("\"{}\"", func.name), reader];
        for &l in &func.params[1..] {
            said.push(self.said_how(self.p.locals[l as usize].ty));
        }
        self.line(&format!("rivet_said[{heard}] = {{{}}}", said.join(", ")));
    }

    /// In Studio and in a test, a call the server drops says so: what came
    /// goes through the remote's checks a second time (`runtime::WATCH`), so
    /// the checks a live server runs stay as they are. A call that no
    /// client's own code can get wrong gets no line.
    fn watch_line(&mut self, f: FnId, remote: &str, raw: &[String]) {
        let whys = self.drops(f);
        let why = match whys.as_slice() {
            [] => return,
            [one] => one.clone(),
            [all @ .., last] => format!("{}, or {last}", all.join(", ")),
        };
        let func = &self.p.fns[f as usize];
        let first = if self.asks(f) { "_, " } else { "" };
        let raw = raw.join(", ");
        let fits = if !self.packs(f) {
            let tests: Vec<String> = func.params[1..]
                .iter()
                .map(|&l| {
                    let ty = self.p.locals[l as usize].ty;
                    let name = &self.names[l as usize];
                    format!("({})", self.sent_check(ty, name, text_cap(func, l)))
                })
                .collect();
            format!("function({first}{raw}) return {} end", tests.join(" and "))
        } else if first.is_empty() {
            format!("rivet_unpack.{}", func.name)
        } else {
            format!(
                "function({first}{raw}) return rivet_unpack.{}({raw}) end",
                func.name
            )
        };
        let (mut name, mut text) = (String::new(), String::new());
        string(&mut name, &func.name);
        string(&mut text, &why);
        self.line(&format!("rivet_watch({remote}, {name}, {text}, {fits})"));
    }

    /// Why the server may drop a call of this remote that a client's own code
    /// makes: what the types can't promise.
    fn drops(&self, f: FnId) -> Vec<String> {
        let func = &self.p.fns[f as usize];
        let mut whys: Vec<String> = Vec::new();
        for &l in &func.params[1..] {
            let ty = self.p.locals[l as usize].ty;
            self.may_not_fit(ty, text_cap(func, l), &mut Vec::new(), &mut whys);
        }
        whys
    }

    /// Why the server may drop a value of this type, each once.
    fn may_not_fit(
        &self,
        ty: crate::types::TypeId,
        cap: u32,
        seen: &mut Vec<crate::types::TypeId>,
        out: &mut Vec<String>,
    ) {
        if seen.contains(&ty) {
            return;
        }
        seen.push(ty);
        let mut inner: Vec<crate::types::TypeId> = Vec::new();
        let why = match self.p.types.get(ty) {
            Ty::String | Ty::Rich => Some(format!("a text of more than {cap} characters")),
            Ty::List(t) | Ty::Set(t) => {
                inner.push(*t);
                Some(format!("a list of more than {cap} items"))
            }
            Ty::Map(k, v) => {
                inner.extend([*k, *v]);
                Some(format!("a map of more than {cap} items"))
            }
            Ty::Class(_) | Ty::Tag(_) => {
                Some("an Instance the server doesn't have, as one a client made".to_string())
            }
            Ty::Number => Some("a number that isn't a real one".to_string()),
            Ty::Data(d, _)
                if ["Vector3", "Vector2", "CFrame", "Color3"]
                    .contains(&crate::roblox::api().datatypes[*d as usize].name.as_str()) =>
            {
                Some("a number that isn't a real one".to_string())
            }
            Ty::Optional(t) => {
                // An Instance the server doesn't have comes as `nil`.
                if !matches!(self.p.types.get(*t), Ty::Class(_) | Ty::Tag(_)) {
                    inner.push(*t);
                }
                None
            }
            Ty::Struct(s, _) => {
                inner.extend(self.p.structs[*s as usize].fields.iter().map(|f| f.1));
                None
            }
            Ty::OwnEnum(e, _) => {
                for case in &self.p.enums[*e as usize].cases {
                    inner.extend(case.fields.iter().map(|f| f.1));
                }
                None
            }
            _ => None,
        };
        if let Some(why) = why
            && !out.contains(&why)
        {
            out.push(why);
        }
        for t in inner {
            self.may_not_fit(t, cap, seen, out);
        }
    }

    /// Whether a server remote's function, just written, can't stop and
    /// can't run long: its Rivet calls no function, waits for nothing and
    /// touches nothing of Roblox's, and its Luau has no loop, no function
    /// value and no call but of math that gives a number for any number.
    /// Every check Rivet writes stops through a call, so a function with one
    /// is not plain.
    fn plain_remote(&mut self, f: FnId) -> bool {
        let func = &self.p.fns[f as usize];
        if has_loop(self.p, &func.body) {
            return false;
        }
        let d = self.analysis().block(self.p, &func.body);
        if d.runs_others() {
            return false;
        }
        plain_luau(&self.text[self.fn_text..])
    }

    /// The server remotes this side hears, in order: a row of the last calls
    /// heard names its remote by its place here, from 1.
    fn heard_remotes(&self) -> Vec<FnId> {
        if self.side != Side::Server {
            return Vec::new();
        }
        (0..self.p.fns.len() as FnId)
            .filter(|&f| {
                self.p.fns[f as usize].remote == Remote::Server
                    && self.remote_names[f as usize].is_some()
            })
            .collect()
    }

    fn heard_number(&self, f: FnId) -> usize {
        self.heard_remotes().iter().position(|&g| g == f).unwrap() + 1
    }

    /// After the remotes, each event of an input struct the server hears
    /// that a client's press, release or change fires (`InputSignal`'s
    /// numbers): a stop names a call of each, and a press or release goes
    /// among the last calls heard.
    fn heard_inputs(&self) -> Vec<(StructId, u32, u8)> {
        if self.side != Side::Server {
            return Vec::new();
        }
        let mut out = Vec::new();
        for d in &self.p.inputs {
            if self.p.structs[d.sid as usize].input != Some(Side::Server) {
                continue;
            }
            for (i, a) in d.actions.iter().enumerate() {
                for &which in a.heard_events() {
                    out.push((d.sid, i as u32, which));
                }
            }
        }
        out
    }

    /// An input struct's event's number among the calls heard, after the
    /// remotes', when the server hears it.
    fn heard_input_number(&self, sid: StructId, i: u32, which: u8) -> Option<usize> {
        let at = self
            .heard_inputs()
            .iter()
            .position(|&x| x == (sid, i, which))?;
        Some(self.heard_remotes().len() + at + 1)
    }

    /// The length of a row of the last calls heard: the next row, the
    /// player, the time and remote, then the most values a call comes with:
    /// a press of an `Aim` comes with where it aimed, any other press or
    /// release with none.
    fn heard_row(&self) -> usize {
        let remotes = self.heard_remotes();
        let inputs = self.heard_inputs();
        if remotes.is_empty() && inputs.is_empty() {
            return 0;
        }
        let aims = inputs
            .iter()
            .any(|&(sid, i, which)| which == 0 && self.action_def(sid, i).kind == ActionKind::Aim);
        3 + remotes
            .iter()
            .map(|&f| {
                if !self.packs(f) {
                    self.p.fns[f as usize].params.len() - 1
                } else if self.remote_beside(f) {
                    2
                } else {
                    1
                }
            })
            .chain(aims.then_some(1))
            .max()
            .unwrap_or(0)
    }

    /// Action `i` of input struct `sid`.
    fn action_def(&self, sid: StructId, i: u32) -> &ActionDef {
        let d = self.p.inputs.iter().find(|d| d.sid == sid).unwrap();
        &d.actions[i as usize]
    }

    /// Whether a thread's block can wait: one that can't is timed, and a
    /// run past 4 ms is reported as slow.
    fn can_wait(&self, body: &Block) -> bool {
        crate::waits::block_waits(self.p, &self.facts.waiting, body)
    }

    /// The end of a handler's, timer's or thread's function: one that can't
    /// wait is timed.
    fn thread_close(&self, body: &Block) -> String {
        if self.can_wait(body) {
            "end))".into()
        } else {
            "end, true))".into()
        }
    }

    /// A tag struct's tag, and the name of the class it tags.
    fn tag_names(&self, s: StructId) -> (String, String) {
        let def = &self.p.structs[s as usize];
        let class = crate::roblox::api().classes[def.tag.unwrap() as usize]
            .name
            .clone();
        (def.kept_name().to_string(), class)
    }

    fn line(&mut self, text: &str) {
        for _ in 0..self.indent {
            self.text.push('\t');
        }
        // A statement that starts with `(`, such as `(x or error(...)).f =
        // v`, would read as a call of the line before, so a `;` ends that
        // line; first in a block, there is none to end.
        if text.starts_with('(') && self.after_statement() {
            self.text.push(';');
        }
        self.text.push_str(text);
        self.text.push('\n');
        self.map.push(self.at);
        self.lines += 1;
    }

    /// Spaces the parts of the Luau written apart (`space_luau`), and moves
    /// the line map and the functions' lines with them. Gives the new 1-based
    /// number of each old line.
    fn space_apart(&mut self) -> Vec<usize> {
        let (text, moved) = space_luau(&self.text);
        let mut lines = Vec::with_capacity(self.map.lines.len());
        for (i, &l) in self.map.lines.iter().enumerate() {
            // A blank line counts as the line above it.
            while moved.get(i).is_some_and(|&to| lines.len() + 1 < to) {
                lines.push(lines.last().copied().unwrap_or(0));
            }
            lines.push(l);
        }
        self.map.lines = lines;
        for (line, _) in &mut self.functions {
            if let Some(&to) = moved.get(*line as usize - 1) {
                *line = to as u32;
            }
        }
        let to = |line: &mut u32| {
            if let Some(&n) = moved.get((*line as usize).wrapping_sub(1)) {
                *line = n as u32;
            }
        };
        for (first, last) in &mut self.regions {
            to(first);
            to(last);
        }
        for (first, last, _, _) in &mut self.lets {
            to(first);
            to(last);
        }
        for (line, _) in &mut self.natives {
            to(line);
        }
        self.text = text;
        moved
    }

    /// Whether the last line of code, skipping comments, is at this line's
    /// indent or deeper, so this line follows a statement rather than opens
    /// a block.
    fn after_statement(&self) -> bool {
        let done = self.text.trim_end_matches('\t');
        done.lines()
            .rev()
            .map(|l| (l.len() - l.trim_start_matches('\t').len(), l.trim()))
            .find(|(_, l)| !l.is_empty() && !l.starts_with("--"))
            .is_some_and(|(tabs, _)| tabs >= self.indent)
    }

    fn rivet_line(&self, e: TExprId) -> u32 {
        self.file.text_line(self.p.expr(e).span.start)
    }

    fn temp(&mut self) -> String {
        self.temps += 1;
        format!("_{}", self.temps)
    }

    // ---- Where values live ----

    /// The list kept by field that an expression names, if it does.
    fn columnar(&self, e: TExprId) -> Option<LocalId> {
        match self.p.expr(e).kind {
            TExprKind::Local(l) if self.storage.columns.contains_key(&l) => Some(l),
            _ => None,
        }
    }

    /// The list kept by field that a name holds a place of.
    fn item_of(&self, o: TExprId) -> Option<LocalId> {
        self.storage.item_list(self.p, o)
    }

    /// A field of `o`, written `ov`: `ov.key`, or `list_key[ov]` where `o`
    /// is a place in a list kept one list per field.
    fn field_at(&self, o: TExprId, ov: &str, key: &str) -> String {
        if let Some(read) = self.ent_field(o, ov, key) {
            return read;
        }
        if let Ty::Entity(sid) = self.p.types.get(self.p.expr(o).ty) {
            if self.fresh.contains(&o)
                && let TExprKind::Local(l) = self.p.expr(o).kind
                && let Some((checked, row, cols)) = self.rows.get(&l)
                && let Some(col) = cols.get(key)
            {
                let row = if self.unchecked.contains(&o) {
                    checked
                } else {
                    row
                };
                return format!("{col}[{row}]");
            }
            let e = &self.struct_names[*sid as usize];
            return format!(
                "{}[rivet_slot({e}, {ov})]",
                self.columns[&(*sid, key.into())]
            );
        }
        match self.item_of(o) {
            Some(l) => format!("{}[{ov}]", self.cols[&(l, key.to_string())]),
            None => match self.p.types.get(self.p.expr(o).ty) {
                Ty::Struct(s, _) => format!("{ov}{}", self.key_access(*s, key)),
                _ => format!("{ov}{}", field_access(key)),
            },
        }
    }

    /// A struct's key as its table is read by it: `.health`, or `[2]` where
    /// the struct is an array (`Storage::arrays`).
    fn key_access(&self, s: StructId, key: &str) -> String {
        match self.storage.place(s, key) {
            Some(i) => {
                self.placed.borrow_mut().insert(s);
                format!("[{i}]")
            }
            None => field_access(key),
        }
    }

    /// The slots of a struct field that keeps an enum's case in the
    /// struct's own fields.
    /// Whether `o.field` is a field of a place in a list kept by field whose
    /// column holds `false` for `nil` (`Storage::nil_as_false`).
    fn false_column(&self, o: TExprId, field: &str) -> bool {
        if let Some(f) = self.ent_false_column(o, field) {
            return f;
        }
        self.item_of(o).is_some_and(|l| {
            self.storage
                .nil_as_false(self.p, self.storage.columns[&l], field)
        })
    }

    /// A value going into a column that holds `false` for `nil`.
    fn or_false(&self, e: TExprId, v: Val) -> Val {
        if matches!(self.p.expr(e).kind, TExprKind::Nil) {
            Val::atom("false".into())
        } else if self.p.types.is_optional(self.p.expr(e).ty) {
            Val {
                text: format!("{} or false", v.at(P_OR)),
                prec: P_OR,
            }
        } else {
            v
        }
    }

    fn flat(&self, o: TExprId, field: Name) -> Option<Vec<String>> {
        self.storage.slots(self.p, o, field).cloned()
    }

    /// `field == .Case` on a field kept flat: the field and the case's name.
    fn flat_compare(&self, a: TExprId, b: TExprId) -> Option<(TExprId, String, String)> {
        let one = |x: TExprId, y: TExprId| {
            let TExprKind::Field(o, f) = &self.p.expr(x).kind else {
                return None;
            };
            self.flat(*o, *f)?;
            let TExprKind::NewCase(en, c, vs) = &self.p.expr(y).kind else {
                return None;
            };
            vs.is_empty().then(|| {
                let name = self.p.enums[*en as usize].cases[*c as usize].name.clone();
                (*o, f.to_string(), name)
            })
        };
        one(a, b).or_else(|| one(b, a))
    }

    /// Whether a value that may be nil is read where it is by both halves of
    /// `x ~= nil and x[1] == "Down"`.
    fn asked_twice(&self, x: TExprId) -> bool {
        self.rereadable(x)
            && !matches!(&self.p.expr(x).kind, TExprKind::Field(o, f) if self.false_column(*o, f))
    }

    /// Whether a value a case is compared with can stand after an `and`,
    /// where it may not run.
    fn asked_late(&self, v: TExprId) -> bool {
        self.rereadable(v)
            || matches!(
                self.p.expr(v).kind,
                TExprKind::String(_)
                    | TExprKind::Bool(_)
                    | TExprKind::Nil
                    | TExprKind::EnumItem(..)
                    | TExprKind::NewCase(..)
            )
    }

    /// `x is .Down` and `x == .Put(which)`, or with `not` their opposites:
    /// the case's name compared, which a flat field and a case's table both
    /// hold as text, then each value it must hold.
    fn is_case(&mut self, x: TExprId, case: u32, holds: &[TExprId], not: bool) -> Val {
        let ty = self.p.expr(x).ty;
        let Ty::OwnEnum(en, _) = self.p.types.get(self.p.types.strip_optional(ty)) else {
            unreachable!("only an enum's value is one of its cases")
        };
        let name = self.p.enums[*en as usize].cases[case as usize].name.clone();
        // What runs lines of its own runs them after the value is read.
        let lines = holds.iter().any(|&h| !self.asked_late(h));
        // What says which case it is, where each value is read, and whether
        // the value may be nil.
        let (tag, slots, maybe) = if let TExprKind::Field(o, f) = &self.p.expr(x).kind
            && let Some(slots) = self.flat(*o, *f)
        {
            let (o, f) = (*o, *f);
            let v = self.value(o);
            let ov = if holds.is_empty() || self.rereadable(o) {
                v.at_atom()
            } else {
                self.held(o, v)
            };
            let mut reads = vec![self.field_at(o, &ov, &f)];
            reads.extend(
                slots[..holds.len()]
                    .iter()
                    .map(|k| self.field_at(o, &ov, k)),
            );
            if lines {
                reads = reads
                    .into_iter()
                    .map(|r| self.hold(Val::atom(r)).text)
                    .collect();
            }
            (reads.remove(0), reads, None)
        } else {
            let maybe = self.p.types.is_optional(ty);
            let v = self.value(x);
            let v = if !lines && (!maybe && holds.is_empty() || self.asked_twice(x)) {
                v.at_atom()
            } else {
                self.held(x, v)
            };
            let slots = (0..holds.len())
                .map(|i| format!("{v}[{}]", i + 2))
                .collect();
            (format!("{v}[1]"), slots, maybe.then_some(v))
        };
        let mut wanted = Vec::new();
        for &h in holds {
            let v = self.value(h);
            wanted.push(if self.asked_late(h) { v } else { self.hold(v) });
        }
        let (sym, word) = if not { ("~=", " or ") } else { ("==", " and ") };
        let mut parts: Vec<String> = Vec::new();
        if let Some(v) = maybe {
            parts.push(format!("{v} {} nil", if not { "==" } else { "~=" }));
        }
        parts.push(format!("{tag} {sym} \"{name}\""));
        for (slot, v) in slots.iter().zip(wanted) {
            parts.push(format!("{slot} {sym} {}", v.at(P_CMP + 1)));
        }
        Val {
            prec: match (parts.len(), not) {
                (1, _) => P_CMP,
                (_, false) => P_AND,
                (_, true) => P_OR,
            },
            text: parts.join(word),
        }
    }

    /// A flat field read whole: its case's table again. A case with no
    /// values is the file's one table for it, so `==` still holds.
    fn whole_case(&mut self, o: TExprId, f: &str, slots: &[String]) -> Val {
        let v = self.value(o);
        let ov = if self.rereadable(o) {
            v.at_atom()
        } else {
            self.held(o, v)
        };
        let Ty::OwnEnum(en, _) = self.p.types.get(self.field_type(o, f)) else {
            unreachable!("a flat field holds an enum")
        };
        let en = *en;
        let tag = self.field_at(o, &ov, f);
        let mut parts = vec![tag.clone()];
        parts.extend(slots.iter().map(|k| self.field_at(o, &ov, k)));
        let mut text = format!("{{{}}}", parts.join(", "));
        let mut prec = P_ATOM;
        for (c, case) in self.p.enums[en as usize].cases.iter().enumerate().rev() {
            if let Some(name) = self.case_consts.get(&(en, c as u32))
                && case.fields.is_empty()
            {
                text = format!("if {tag} == \"{}\" then {name} else {text}", case.name);
                prec = 0;
            }
        }
        Val { text, prec }
    }

    /// The type of a struct's field.
    fn field_type(&self, o: TExprId, f: &str) -> crate::types::TypeId {
        let Ty::Struct(s, _) = self.p.types.get(self.p.expr(o).ty) else {
            unreachable!("only a struct's field is kept flat")
        };
        self.p.structs[*s as usize]
            .fields
            .iter()
            .find(|(n, _, _)| n == f)
            .map(|(_, t, _)| *t)
            .unwrap()
    }

    /// The columns of a list kept by field that `item` reads or sets in a
    /// block, in the struct's order.
    fn item_keys(&self, item: LocalId, b: &Block) -> Vec<String> {
        let mut used = HashSet::default();
        let is_item = |o: TExprId| self.p.expr(o).kind == TExprKind::Local(item);
        self.p.each_expr_in_block(b, &mut |e| {
            if let TExprKind::Field(o, f) = &self.p.expr(e).kind
                && is_item(*o)
            {
                used.insert(f.to_string());
            }
        });
        for inner in crate::effects::blocks_within(self.p, b) {
            for st in &inner.stmts {
                if let TStmt::Assign {
                    place: Place::Field(o, f),
                    ..
                } = st
                    && is_item(*o)
                {
                    used.insert(f.to_string());
                }
            }
        }
        let l = self.storage.items[&item];
        let s = self.storage.columns[&l];
        let mut out = Vec::new();
        for (name, _, _) in &self.p.structs[s as usize].fields {
            if used.contains(name.as_str()) {
                out.push(name.to_string());
                if let Some(slots) = self.storage.flat.get(&(s, *name)) {
                    out.extend(slots.iter().cloned());
                }
            }
        }
        out
    }

    /// `local list_a, list_b = list.a, list.b`: the columns a loop reads
    /// through locals.
    fn cache_columns(&mut self, l: LocalId, keys: &[String]) {
        if keys.is_empty() {
            return;
        }
        let list = self.names[l as usize].clone();
        let s = self.storage.columns[&l];
        let names: Vec<String> = keys
            .iter()
            .map(|k| format!("{}: {}", self.cols[&(l, k.clone())], self.column_type(s, k)))
            .collect();
        let reads: Vec<String> = keys
            .iter()
            .map(|k| format!("{list}{}", field_access(k)))
            .collect();
        self.line(&format!(
            "local {} = {}",
            names.join(", "),
            reads.join(", ")
        ));
    }

    /// The length of a list kept by field: its first column that is never
    /// nil, through its local when `cached` holds it.
    fn column_len(&self, l: LocalId, cached: &[String]) -> String {
        let s = self.storage.columns[&l];
        let key = self.storage.length_key(self.p, s);
        if cached.contains(&key) {
            format!("#{}", self.cols[&(l, key)])
        } else {
            format!("#{}{}", self.names[l as usize], field_access(&key))
        }
    }

    /// An entity struct's table, `local Mote = rivet_entity(...)`, and the
    /// function that adds one, its values in the order of the fields.
    fn entity_table(&mut self, s: StructId) {
        let def = &self.p.structs[s as usize];
        let name = def.name.clone();
        // What a stop says: "this Crate was removed".
        let written = &self.p.types.struct_names[s as usize];
        let own = self.struct_names[s as usize].clone();
        let keys: Vec<String> = def.fields.iter().map(|(n, _, _)| n.to_string()).collect();
        let quoted: Vec<String> = keys.iter().map(|k| format!("\"{k}\"")).collect();
        self.line(&format!(
            "local {own} = rivet_entity(\"{written}\", {{{}}})",
            quoted.join(", ")
        ));
        let mut cols = Vec::new();
        let mut reads = Vec::new();
        for k in &keys {
            let col = free_name(&format!("{own}_{k}"), &self.taken, &HashSet::default());
            self.taken.insert(col.clone());
            self.columns.insert((s, k.into()), col.clone());
            cols.push(col);
            reads.push(format!("{own}{}", field_access(k)));
        }
        self.line(&format!("local {} = {}", cols.join(", "), reads.join(", ")));
        let params: Vec<String> = (1..=keys.len()).map(|i| format!("v{i}")).collect();
        self.line(&format!(
            "local function rivet_add_{name}({})",
            params.join(", ")
        ));
        self.indent += 1;
        self.line(&format!("local free = {own}[3]"));
        self.line("local s = #free");
        self.line("if s > 0 then");
        self.indent += 1;
        self.line("local f = free[s]");
        self.line("free[s] = nil");
        self.line("s = f");
        self.indent -= 1;
        self.line("else");
        self.indent += 1;
        self.line(&format!("s = {own}[1] + 1"));
        self.line(&format!("{own}[1] = s"));
        self.indent -= 1;
        self.line("end");
        self.line(&format!("{own}[2] += 1"));
        self.line(&format!("local n = ({own}[4][s] or 0) + 1"));
        self.line(&format!("{own}[4][s] = n"));
        self.line("local h = s + n * 16777216");
        self.line(&format!("{own}[5][s] = h"));
        for (col, v) in cols.iter().zip(&params) {
            self.line(&format!("{col}[s] = {v}"));
        }
        self.line("return h");
        self.indent -= 1;
        self.line("end");
    }

    /// A function's entity parameters whose fields it reads or sets, or
    /// passes on, where nothing since the call began can have removed one.
    /// Each one's slot comes beside the parameters, from a caller that has
    /// it in hand, or `nil`.
    fn slot_params(&mut self, f: FnId) -> Vec<(LocalId, StructId, String)> {
        if let Some(v) = self.slot_params.get(&f) {
            return v.clone();
        }
        let mut out = Vec::new();
        if self.storage.entity_rows {
            let func = &self.p.fns[f as usize];
            for &l in &func.params {
                let Ty::Entity(sid) = self.p.types.get(self.p.locals[l as usize].ty) else {
                    continue;
                };
                let sid = *sid;
                let fresh = crate::entities::fresh_reads(
                    self.p,
                    self.analysis(),
                    l,
                    sid,
                    &func.body,
                    false,
                );
                if fresh.0.is_empty() {
                    continue;
                }
                self.fresh.extend(fresh.0);
                self.unchecked.extend(fresh.1);
                let n = &self.names[l as usize];
                let slot = free_name(&format!("{n}_slot"), &self.taken, &HashSet::default());
                self.taken.insert(slot.clone());
                out.push((l, sid, slot));
            }
        }
        self.slot_params.insert(f, out.clone());
        out
    }

    /// The slots a call gives beside its values: each one in hand, `nil`
    /// for the others; the call leaves out the last `nil`s.
    fn passed_slots(&mut self, f: FnId, args: &[TExprId]) -> Vec<String> {
        let slots = self.slot_params(f);
        let params = &self.p.fns[f as usize].params;
        let out: Vec<String> = slots
            .iter()
            .map(|(l, _, _)| {
                let i = params.iter().position(|p| p == l).unwrap();
                let a = args[i];
                match self.p.expr(a).kind {
                    TExprKind::Local(v) if self.fresh.contains(&a) => self
                        .rows
                        .get(&v)
                        .map_or("nil".to_string(), |(_, pass, _)| pass.clone()),
                    _ => "nil".to_string(),
                }
            })
            .collect();
        out
    }

    /// What a call gives beside its values for each parameter a screen in
    /// the function follows: the function that works the value out again
    /// and the sets it follows, or `nil`s where the value follows nothing.
    fn passed_given(&mut self, f: FnId, args: &[TExprId]) -> Vec<String> {
        let Some(lazy) = self.p.lazy.get(&f).cloned() else {
            return Vec::new();
        };
        let params = &self.p.fns[f as usize].params;
        let mut out = Vec::new();
        for l in lazy {
            let i = params.iter().position(|p| *p == l).unwrap();
            match self.given_fns.get(&args[i]).cloned() {
                Some((get, sets)) => {
                    out.push(get);
                    out.push(sets);
                }
                None => {
                    out.push("nil".into());
                    out.push("nil".into());
                }
            }
        }
        out
    }

    /// At a function's start, the slot of each entity parameter not given
    /// one: `nil` if it was removed already, so a read stops at its line.
    fn find_slots(&mut self, slots: &[(LocalId, StructId, String)]) {
        for (l, sid, slot) in slots {
            let e = self.struct_names[*sid as usize].clone();
            let n = self.names[*l as usize].clone();
            self.line(&format!("if not {slot} then"));
            self.indent += 1;
            self.line(&format!("{slot} = {n} % 16777216"));
            self.line(&format!("if {e}[5][{slot}] ~= {n} then"));
            self.indent += 1;
            self.line(&format!("{slot} = nil"));
            self.indent -= 1;
            self.line("end");
            self.indent -= 1;
            self.line("end");
            let cols = self.p.structs[*sid as usize]
                .fields
                .iter()
                .map(|(k, _, _)| (k.to_string(), self.columns[&(*sid, *k)].clone()))
                .collect();
            self.rows.insert(
                *l,
                (
                    format!("{slot} or rivet_slot({e}, {n})"),
                    slot.clone(),
                    cols,
                ),
            );
        }
    }

    /// A handle named by a loop over a list or map, or by a `let`, whose
    /// fields what follows reads or sets more than once, or in a loop, or
    /// which it passes on, where nothing since can have removed one: its
    /// slot is found once as it is named, `nil` if the thing was removed
    /// already, so the first read on each way through still stops at its
    /// line (`crate::entities`). One just added, `made`, is there. Whether it
    /// was; `rows` then holds it until the caller takes it out.
    fn handle_slot(
        &mut self,
        v: LocalId,
        stmts: &[TStmt],
        tail: Option<TExprId>,
        made: bool,
    ) -> bool {
        if !self.storage.entity_rows
            || self.p.locals[v as usize].mutable
            || self.spilled.contains(&v)
            || self.rows.contains_key(&v)
        {
            return false;
        }
        let Ty::Entity(sid) = self.p.types.get(self.p.locals[v as usize].ty) else {
            return false;
        };
        let sid = *sid;
        if self.p.grouped.contains(&sid) {
            return false;
        }
        let (fresh, first) =
            crate::entities::fresh_reads_after(self.p, self.analysis(), v, sid, stmts, tail, made);
        // One read that runs once is no faster at a slot found first.
        if fresh.is_empty()
            || fresh.len() == 1 && !crate::entities::read_in_loop(self.p, stmts, tail, &fresh)
        {
            return false;
        }
        self.fresh.extend(fresh);
        self.unchecked.extend(first);
        let e = self.struct_names[sid as usize].clone();
        let n = self.names[v as usize].clone();
        let slot = free_name(&format!("{n}_slot"), &self.taken, &HashSet::default());
        self.taken.insert(slot.clone());
        self.line(&format!("local {slot} = {n} % 16777216"));
        let checked = if made {
            slot.clone()
        } else {
            self.line(&format!("if {e}[5][{slot}] ~= {n} then"));
            self.indent += 1;
            self.line(&format!("{slot} = nil"));
            self.indent -= 1;
            self.line("end");
            format!("{slot} or rivet_slot({e}, {n})")
        };
        let cols = self.p.structs[sid as usize]
            .fields
            .iter()
            .map(|(k, _, _)| (k.to_string(), self.columns[&(sid, *k)].clone()))
            .collect();
        self.rows.insert(v, (checked, slot, cols));
        true
    }

    /// Where a handle's name ends: its slot is no longer in hand, and its
    /// Luau name is free again.
    fn drop_handle(&mut self, v: LocalId) {
        if let Some((_, slot, _)) = self.rows.remove(&v) {
            self.taken.remove(&slot);
        }
    }

    /// `Mote.add(at: p)`: the values worked out in the order written, then
    /// given to the struct's add function in the order of its fields.
    fn entity_add(&mut self, s: StructId, values: &[(u32, TExprId)]) -> Val {
        let sorted = values.windows(2).all(|w| w[0].0 < w[1].0);
        let es: Vec<TExprId> = values.iter().map(|(_, v)| *v).collect();
        let force: Vec<bool> = es.iter().map(|&e| !sorted && !self.stable(e)).collect();
        let vs = self.values_forced(&es, &force);
        let def = &self.p.structs[s as usize];
        let mut args = vec!["nil".to_string(); def.fields.len()];
        for ((i, _), v) in values.iter().zip(vs) {
            args[*i as usize] = v.text;
        }
        while args.last().is_some_and(|a| a == "nil") {
            args.pop();
        }
        Val::atom(format!("rivet_add_{}({})", def.name, args.join(", ")))
    }

    /// `for mote in Mote`: every slot used when the loop starts, skipping
    /// those free. A field read nothing could have removed since the
    /// iteration began uses the slot in hand (`crate::entities`).
    fn each_entity(&mut self, s: StructId, var: Option<LocalId>, body: &Block) {
        let own = self.struct_names[s as usize].clone();
        let fresh = match var {
            Some(v) if self.storage.entity_rows => {
                crate::entities::fresh_reads(self.p, self.analysis(), v, s, body, true).0
            }
            _ => HashSet::default(),
        };
        // The columns read or set at the row, in the order of the fields.
        let mut used: HashSet<String> = HashSet::default();
        self.p.each_expr_in_block(body, &mut |e| {
            if let TExprKind::Field(o, f) = &self.p.expr(e).kind
                && fresh.contains(o)
            {
                used.insert(f.to_string());
            }
        });
        for inner in crate::effects::blocks_within(self.p, body) {
            for st in &inner.stmts {
                if let TStmt::Assign {
                    place: Place::Field(o, f),
                    ..
                } = st
                    && fresh.contains(o)
                {
                    used.insert(f.to_string());
                }
            }
        }
        let mut cols = HashMap::default();
        let mut locals = Vec::new();
        let mut reads = Vec::new();
        let ids = self.temp();
        locals.push(ids.clone());
        reads.push(format!("{own}[5]"));
        for (k, _, _) in &self.p.structs[s as usize].fields {
            if used.contains(k.as_str()) {
                let col = free_name(&format!("{own}_{k}"), &self.taken, &HashSet::default());
                locals.push(col.clone());
                self.taken.insert(col.clone());
                reads.push(format!("{own}{}", field_access(k)));
                cols.insert(k.to_string(), col);
            }
        }
        let row = self.temp();
        self.line("do");
        self.indent += 1;
        self.line(&format!(
            "local {} = {}",
            locals.join(", "),
            reads.join(", ")
        ));
        self.line(&format!("for {row} = 1, {own}[1] do"));
        self.indent += 1;
        let item = match var {
            Some(v) => {
                let n = self.names[v as usize].clone();
                self.line(&format!("local {n} = {ids}[{row}]"));
                n
            }
            None => format!("{ids}[{row}]"),
        };
        self.line(&format!("if {item} then"));
        self.indent += 1;
        if let Some(v) = var {
            self.fresh.extend(fresh);
            self.rows.insert(v, (row.clone(), row, cols.clone()));
        }
        self.loop_block(body, &Tail::Discard);
        if let Some(v) = var {
            self.rows.remove(&v);
        }
        for col in cols.values() {
            self.taken.remove(col);
        }
        self.indent -= 1;
        self.line("end");
        self.indent -= 1;
        self.line("end");
        self.indent -= 1;
        self.line("end");
    }

    /// `for item in list` over a list kept by field: `item` is the place.
    fn each_columns(
        &mut self,
        l: LocalId,
        place: Option<LocalId>,
        var: Option<LocalId>,
        body: &Block,
    ) {
        let keys = var.map_or_else(Vec::new, |v| self.item_keys(v, body));
        self.line("do");
        self.indent += 1;
        self.cache_columns(l, &keys);
        let len = self.column_len(l, &keys);
        // The item is its place in the columns.
        let name = var
            .or(place)
            .map_or("_".to_string(), |v| self.names[v as usize].clone());
        self.line(&format!("for {name} = 1, {len} do"));
        self.indent += 1;
        if let (Some(at), Some(_)) = (place, var) {
            let typed = self.typed_name(at);
            self.line(&format!("local {typed} = {name}"));
        }
        self.enter_loop(body);
        self.loop_block(body, &Tail::Discard);
        self.leave_loop();
        self.indent -= 1;
        self.line("end");
        self.indent -= 1;
        self.line("end");
    }

    /// `list.push(value)` onto a list kept by field: the value's fields go
    /// to the end of each column. A struct made in place has its values
    /// worked out first, in the order written; a struct named by a `let`
    /// used for nothing else is copied field by field.
    fn push_columns(&mut self, l: LocalId, v: TExprId) {
        let s = self.storage.columns[&l];
        let list = self.names[l as usize].clone();
        self.line("do");
        self.indent += 1;
        let parts: Vec<(String, String)> = match &self.p.expr(v).kind {
            TExprKind::NewStruct(_, fields) => {
                let fields = fields.clone();
                // Anything that could see the columns runs before they change.
                let parts = self.struct_parts(s, &fields);
                let mut held = Vec::new();
                for (k, text) in parts {
                    if is_plain_text(&text) {
                        held.push((k, text));
                    } else {
                        let t = self.temp();
                        self.line(&format!("local {t} = {text}"));
                        held.push((k, t));
                    }
                }
                held
            }
            TExprKind::Local(fresh) => {
                let name = self.names[*fresh as usize].clone();
                self.storage
                    .keys(self.p, s)
                    .into_iter()
                    .map(|k| {
                        let read = format!("{name}{}", self.key_access(s, &k));
                        (k, read)
                    })
                    .collect()
            }
            _ => unreachable!("the layout keeps by field only lists pushed fresh structs"),
        };
        let n = self.temp();
        let len = self.column_len(l, &[]);
        self.line(&format!("local {n} = {len} + 1"));
        let order = self.storage.keys(self.p, s);
        for k in order {
            let (_, text) = parts.iter().find(|(key, _)| *key == k).unwrap();
            let text = if !self.storage.nil_as_false(self.p, s, &k) {
                text.clone()
            } else if text == "nil" {
                "false".to_string()
            } else {
                format!("{text} or false")
            };
            self.line(&format!("{list}{}[{n}] = {text}", field_access(&k)));
        }
        self.indent -= 1;
        self.line("end");
    }

    /// Whether a block written where it stands holds a `return`, which in the
    /// Luau would leave the function around it.
    fn leaves(&self, body: &Block) -> bool {
        let mut leaves = false;
        self.p.each_expr_in_block(body, &mut |e| {
            leaves |= matches!(self.p.expr(e).kind, TExprKind::Return(_));
        });
        leaves
    }

    /// `list.retain(|item| keep)` on a list kept by field: kept places move
    /// down in every column, and the places left over are cleared. While
    /// nothing has gone from it, nothing moves.
    fn retain_columns(&mut self, l: LocalId, keep: TExprId) {
        let TExprKind::Closure { params, body } = &self.p.expr(keep).kind else {
            unreachable!(
                "the layout keeps by field only lists retained with a function written in place"
            )
        };
        let item = params[0];
        let s = self.storage.columns[&l];
        let keys = self.storage.keys(self.p, s);
        self.line("do");
        self.indent += 1;
        self.cache_columns(l, &keys);
        let n = self.temp();
        let m = self.temp();
        self.line(&format!("local {n} = 0"));
        let len = self.column_len(l, &keys);
        self.line(&format!("local {m} = {len}"));
        // The item is its place.
        let name = self.names[item as usize].clone();
        let written = self.walked(keep).is_some();
        let at = if written {
            self.own_item(item, body)
        } else {
            name.clone()
        };
        let mut put = vec![format!("if {n} ~= {at} then")];
        for k in &keys {
            let c = &self.cols[&(l, k.clone())];
            put.push(format!("\t{c}[{n}] = {c}[{at}]"));
        }
        put.push("end".to_string());
        // One that can't be written into the loop is a function, given the
        // item's place.
        let asked = (!written).then(|| {
            let f = self.temp();
            self.line(&format!("local function {f}({name}: number)"));
            self.indent += 1;
            let outer = std::mem::replace(&mut self.gives, crate::types::BOOL);
            self.fn_block(body, &Tail::Return);
            self.gives = outer;
            self.indent -= 1;
            self.line("end");
            f
        });
        self.line(&format!("for {at} = 1, {m} do"));
        self.indent += 1;
        if at != name {
            self.line(&format!("local {name} = {at}"));
        }
        let walk = ListWalk {
            which: ListFn::Filter,
            out: String::new(),
            item: name.clone(),
            more: n.clone(),
            put,
            numbers: false,
            place: at,
            end: last_said(body),
        };
        match asked {
            None => self.walk_item(item, body, walk),
            Some(f) => {
                self.item_lines(&walk, Val::atom(format!("{f}({name})")), None, false);
            }
        }
        self.indent -= 1;
        self.line("end");
        let i = self.temp();
        self.line(&format!("for {i} = {m}, {n} + 1, -1 do"));
        self.indent += 1;
        for k in &keys {
            let c = &self.cols[&(l, k.clone())];
            self.line(&format!("{c}[{i}] = nil"));
        }
        self.indent -= 1;
        self.line("end");
        self.indent -= 1;
        self.line("end");
    }

    /// The Luau of each column of a struct made in place, by key, its values
    /// worked out in the order written. A value that takes statements, or
    /// one read more than once, is put in a local first.
    fn struct_parts(&mut self, s: StructId, fields: &[(Name, TExprId)]) -> Vec<(String, String)> {
        enum Part {
            Plain(String),
            Case(String, Vec<String>, String, usize),
            Copy(String, Vec<String>),
            Whole(String, Vec<String>),
        }
        let mut parts = Vec::new();
        let mut turns = Vec::new();
        for (n, v) in fields {
            match self.storage.flat.get(&(s, *n)).cloned() {
                None => {
                    parts.push(Part::Plain(n.to_string()));
                    turns.push(Turn::Value(*v));
                }
                Some(slots) => match &self.p.expr(*v).kind {
                    TExprKind::NewCase(en, c, vals) => {
                        let name = self.p.enums[*en as usize].cases[*c as usize].name.clone();
                        parts.push(Part::Case(n.to_string(), slots, name, vals.len()));
                        turns.extend(vals.iter().map(|&x| Turn::Value(x)));
                    }
                    TExprKind::Field(o2, f2) if self.flat(*o2, *f2).is_some() => {
                        let slots2 = self.flat(*o2, *f2).unwrap();
                        parts.push(Part::Copy(n.to_string(), slots));
                        turns.push(Turn::Slots(*o2, f2.to_string(), slots2));
                    }
                    _ => {
                        parts.push(Part::Whole(n.to_string(), slots));
                        turns.push(Turn::Held(*v));
                    }
                },
            }
        }
        let mut vs = self.in_turn(&turns).into_iter();
        let mut out = Vec::new();
        for part in parts {
            match part {
                Part::Plain(n) => out.push((n, vs.next().unwrap().remove(0).text)),
                Part::Case(n, slots, name, count) => {
                    out.push((n, format!("\"{name}\"")));
                    for (i, k) in slots.into_iter().enumerate() {
                        // Slots past the case's values hold `false`, so the
                        // table is made with room for every slot.
                        let v = if i < count {
                            vs.next().unwrap().remove(0).text
                        } else {
                            "false".to_string()
                        };
                        out.push((k, v));
                    }
                }
                Part::Copy(n, slots) => {
                    let read = vs.next().unwrap();
                    out.extend(
                        std::iter::once(n)
                            .chain(slots)
                            .zip(read.into_iter().map(|v| v.text)),
                    );
                }
                Part::Whole(n, slots) => {
                    let t = vs.next().unwrap().remove(0).text;
                    out.push((n, format!("{t}[1]")));
                    for (i, k) in slots.into_iter().enumerate() {
                        out.push((k, format!("{t}[{}]", i + 2)));
                    }
                }
            }
        }
        out
    }

    /// Whether a value is the same wherever in a line it stands: a number, a
    /// string, a new empty list.
    fn written_plainly(&self, e: TExprId) -> bool {
        match &self.p.expr(e).kind {
            TExprKind::Number(_) | TExprKind::String(_) | TExprKind::Bool(_) | TExprKind::Nil => {
                true
            }
            TExprKind::NewList(items) => items.is_empty(),
            _ => false,
        }
    }

    /// A struct's values, worked out in the order written, in the order of
    /// their places: where the two differ, each that could tell goes into a
    /// local first.
    fn in_places(&mut self, parts: Vec<(String, String)>, order: &[String]) -> Vec<String> {
        let in_order = parts
            .iter()
            .filter(|(_, text)| !is_constant_text(text))
            .map(|(n, _)| order.iter().position(|o| o == n))
            .is_sorted();
        let mut held = HashMap::default();
        for (n, text) in parts {
            if in_order || is_plain_text(&text) {
                held.insert(n, text);
            } else {
                let t = self.temp();
                self.line(&format!("local {t} = {text}"));
                held.insert(n, t);
            }
        }
        order
            .iter()
            .map(|n| held.remove(n).unwrap_or_else(|| "nil".into()))
            .collect()
    }

    /// `values`, with the values `force` names put in a local in any case.
    fn values_forced(&mut self, es: &[TExprId], force: &[bool]) -> Vec<Val> {
        let turns: Vec<Turn> = es
            .iter()
            .zip(force)
            .map(|(&e, &f)| if f { Turn::Held(e) } else { Turn::Value(e) })
            .collect();
        self.in_turn(&turns).into_iter().flatten().collect()
    }

    /// Works values out in the order written, and gives the text of each, to
    /// put in one line in that order. This is where Rivet's order is kept: a
    /// value is worked out before the next one starts, whatever the next
    /// does. So a value goes into a local first when what reads it in the
    /// line would come too late:
    ///
    /// - a later value takes lines of its own, which run before the line;
    /// - it is a bare name a later value may set, since Luau reads a local
    ///   only when the operator, the index or the call it is in runs.
    fn in_turn(&mut self, turns: &[Turn]) -> Vec<Vec<Val>> {
        let es: Vec<TExprId> = turns.iter().map(Turn::expr).collect();
        // The last one that takes a line of its own, before which each value
        // takes one too: else it would be worked out after that line.
        let last = (0..turns.len()).rfind(|&i| match &turns[i] {
            Turn::Value(e) => self.needs_stmts(*e) || self.read_late(*e, &es[i + 1..]),
            Turn::Held(e) => !self.stable(*e),
            Turn::Slots(o, ..) => !self.rereadable(*o) || self.needs_stmts(*o),
        });
        let mut out = Vec::new();
        for (i, turn) in turns.iter().enumerate() {
            let e = es[i];
            let v = self.value(e);
            let lines_after = last.is_some_and(|l| i < l);
            let late = self.read_late(e, &es[i + 1..]);
            out.push(match turn {
                Turn::Value(_) if late || (lines_after && !self.stable(e)) => vec![self.hold(v)],
                Turn::Value(_) => vec![v],
                Turn::Held(_) if self.stable(e) => vec![Val::atom(v.at(P_ATOM))],
                Turn::Held(_) => vec![self.hold(v)],
                Turn::Slots(o, f, slots) => {
                    let ov = if !self.rereadable(e) {
                        self.hold(v).text
                    } else {
                        v.at_atom()
                    };
                    let mut vs = vec![Val::atom(self.field_at(*o, &ov, f))];
                    vs.extend(slots.iter().map(|k| Val::atom(self.field_at(*o, &ov, k))));
                    if lines_after {
                        let held: Vec<String> = vs.iter().map(|_| self.temp()).collect();
                        let read: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                        self.line(&format!("local {} = {}", held.join(", "), read.join(", ")));
                        vs = held.into_iter().map(Val::atom).collect();
                    }
                    vs
                }
            });
        }
        out
    }

    /// Whether `e` is a bare name that one of `later`, which run after it,
    /// may set. A name only its own function's lines set is set in lines of
    /// their own, which `needs_stmts` sees; one a function value, a handler
    /// or another function sets (`effects::set_from_inside`) may be set by
    /// any call.
    fn read_late(&self, e: TExprId, later: &[TExprId]) -> bool {
        let TExprKind::Local(l) = self.p.expr(unawaited(self.p, e)).kind else {
            return false;
        };
        !self.given.contains_key(&e)
            && self.facts.set_from_inside.contains(&l)
            && later.iter().any(|&x| {
                crate::effects::may_change(self.p, x)
                    && self.analysis().expr(self.p, x).sets_local(l)
            })
    }

    /// Whether one of these is a bare name a later one may set.
    fn some_late(&self, es: &[TExprId]) -> bool {
        (0..es.len()).any(|i| self.read_late(es[i], &es[i + 1..]))
    }

    /// What code changes, worked out when it is first asked for.
    fn analysis(&self) -> &crate::effects::Analysis {
        let made = || crate::effects::Analysis::new(self.p);
        match &self.storage.effects {
            Some(effects) => effects,
            None => self.facts.analysis.get_or_init(made),
        }
    }

    /// `place = value`: what the place names first, then the value, then the
    /// place is set. A place that isn't there, past a list's end or on an
    /// entity removed, stops only then.
    fn assign(&mut self, place: &Place, value: TExprId) {
        if let Place::Field(o, f) = place
            && self.ent_key_write(*o, f, value)
        {
            return;
        }
        if let Some((o, k)) = self.index_compound(place, value) {
            self.assign_index_compound(place, o, k, value);
            return;
        }
        if let Some((op, rhs)) = self.compound(place, value) {
            let target = match place {
                Place::Field(o, f) => {
                    let ov = self.value(*o);
                    let ov = if self.read_late(*o, &[rhs]) {
                        self.held(*o, ov)
                    } else {
                        ov.at_atom()
                    };
                    self.field_at(*o, &ov, f)
                }
                _ => self.place_name(place),
            };
            let v = self.value(rhs);
            self.line(&format!("{target} {op}= {}", v.text));
            return;
        }
        // `o.f += v` that Luau's `+=` can't write names `o` twice: worked
        // out once, and read again for the value.
        if let Place::Field(o, _) = place
            && !self.rereadable(*o)
            && self.reads_again(value, *o)
        {
            let ov = self.value(*o);
            let name = self.held(*o, ov);
            self.given.insert(*o, name);
            self.assign(place, value);
            self.given.remove(o);
            return;
        }
        let mut made = None;
        let (target, v) = match place {
            Place::Local(l) => (self.names[*l as usize].clone(), self.value(value)),
            Place::Field(o, f) if let Some(slots) = self.flat(*o, *f) => {
                self.assign_flat(*o, f, &slots, value);
                return;
            }
            Place::Field(o, f) => {
                // An entity's slot is found where the line starts, so a
                // value that may remove it, or stop itself, runs first.
                let first = self.may_be_gone(*o, f) && crate::effects::acts(self.p, value);
                let mut vs = self.values_forced(&[*o, value], &[false, first]);
                let v = vs.pop().unwrap();
                let mut v = if matches!(self.p.types.get(self.p.expr(*o).ty), Ty::Class(_)) {
                    self.to_roblox(value, v)
                } else {
                    v
                };
                let mut ov = vs.pop().unwrap().at_atom();
                if self.false_column(*o, f) {
                    v = self.or_false(value, v);
                }
                // A row names what it puts in its owner.
                if f == "Parent"
                    && instance(self.p, *o)
                    && let Some(row) = self.made_in_owner(value)
                {
                    if !is_name(&ov) {
                        let t = self.temp();
                        self.line(&format!("local {t} = {ov}"));
                        ov = t;
                    }
                    made = Some(format!("rivet_made({row}, {ov})"));
                }
                (self.field_at(*o, &ov, f), v)
            }
            Place::Index(o, k) => {
                let mut vs = self.values(&[*o, *k, value]);
                let v = vs.pop().unwrap();
                let k = vs.pop().unwrap();
                let o = vs.pop().unwrap();
                (format!("{}[{}]", o.at_atom(), k.text), v)
            }
            Place::ListIndex(o, k) => {
                // The place must hold a value already: a list has no holes.
                let (o_e, k_e) = (o, k);
                let vs = self.values(&[*o, *k, value]);
                let mut it = vs.into_iter();
                let (ov, kv, vv) = (it.next().unwrap(), it.next().unwrap(), it.next().unwrap());
                let o = self.held(*o, ov);
                let k = self.held(*k, kv);
                let v = if self.p.has_effects(value) && !self.stable(value) {
                    let t = self.temp();
                    self.line(&format!("local {t} = {}", vv.text));
                    Val::atom(t)
                } else {
                    vv
                };
                if !self.tested_place(*o_e, *k_e) && !self.p.proven.in_range_set.contains(k_e) {
                    self.line(&format!(
                        "if {o}[{k}] == nil then rivet_past_end({o}, {k}) end"
                    ));
                }
                (format!("{o}[{k}]"), v)
            }
        };
        self.line(&format!("{target} = {}", v.text));
        if let Some(made) = made {
            self.line(&made);
        }
    }

    /// Whether `value` works out `o`, the same expression, again.
    fn reads_again(&self, value: TExprId, o: TExprId) -> bool {
        let mut found = false;
        self.p.each_expr(value, &mut |x| found |= x == o);
        found
    }

    /// Whether setting `o.field` may find an entity removed, and stop.
    fn may_be_gone(&self, o: TExprId, field: &str) -> bool {
        let entity = matches!(self.p.types.get(self.p.expr(o).ty), Ty::Entity(_));
        let in_hand = || {
            self.fresh.contains(&o)
                && !self.unchecked.contains(&o)
                && matches!(self.p.expr(o).kind, TExprKind::Local(l)
                    if self.rows.get(&l).is_some_and(|(_, _, cols)| cols.contains_key(field)))
        };
        entity && self.ent_at(o).is_none() && !in_hand()
    }

    /// `o.f = value` for a field that keeps its enum's case in the struct's
    /// own fields: the case's name and each of its values, set at once once
    /// all are worked out.
    fn assign_flat(&mut self, o: TExprId, f: &str, slots: &[String], value: TExprId) {
        // As in `assign`: a value that acts runs before the entity is found.
        let first = self.may_be_gone(o, f) && crate::effects::acts(self.p, value);
        let (ov, values) = match &self.p.expr(value).kind {
            TExprKind::NewCase(en, c, vals) => {
                let name = self.p.enums[*en as usize].cases[*c as usize].name.clone();
                let mut es = vec![o];
                es.extend(vals.iter().copied());
                let mut force = vec![first; es.len()];
                force[0] = !self.stable(o);
                let mut it = self.values_forced(&es, &force).into_iter();
                let ov = it.next().unwrap().at_atom();
                let mut values = vec![format!("\"{name}\"")];
                values.extend(it.map(|v| v.text));
                // The slots this case leaves empty let go of what they held.
                values.resize(slots.len() + 1, "false".to_string());
                (ov, values)
            }
            TExprKind::Field(o2, f2) if self.flat(*o2, *f2).is_some() => {
                // Every slot is copied: which the case uses is known only
                // when the code runs.
                let (o2, f2) = (*o2, *f2);
                let slots2 = self.flat(o2, f2).unwrap();
                let force = [!self.stable(o), first || !self.rereadable(o2)];
                let vs = self.values_forced(&[o, o2], &force);
                let o2v = vs[1].at_atom();
                let mut values = vec![self.field_at(o2, &o2v, &f2)];
                values.extend(slots2.iter().map(|k| self.field_at(o2, &o2v, k)));
                (vs[0].at_atom(), values)
            }
            _ => {
                // A case's table, from anywhere else: its parts, by place.
                let force = [!self.stable(o), true];
                let vs = self.values_forced(&[o, value], &force);
                let t = vs[1].at_atom();
                let mut values = vec![format!("{t}[1]")];
                values.extend((0..slots.len()).map(|i| format!("{t}[{}]", i + 2)));
                (vs[0].at_atom(), values)
            }
        };
        let mut targets = vec![self.field_at(o, &ov, f)];
        targets.extend(slots.iter().map(|k| self.field_at(o, &ov, k)));
        self.line(&format!("{} = {}", targets.join(", "), values.join(", ")));
    }

    // ---- What needs statements ----

    /// An int sum over `math.floor` calls not inside another such sum.
    fn whole_root(&self, e: TExprId) -> bool {
        let mut chain = Vec::new();
        whole_chain(self.p, &self.facts.whole_fns, e, &mut chain);
        !chain.is_empty()
    }

    /// The sum `e` over the calls in `chain`, held and tested once: an
    /// infinity or NaN from any call stops, naming the calls.
    fn whole_sum(&mut self, e: TExprId, chain: Vec<TExprId>) -> Val {
        let mut paths: Vec<String> = Vec::new();
        // The line the parts are on, when they are all on one and one of
        // them is a call: the stop names the line in the function.
        let mut lines: HashSet<u32> = HashSet::default();
        let mut calls = false;
        for &c in &chain {
            let mut add = |path: &str| {
                if !paths.iter().any(|p| p == path) {
                    paths.push(path.to_string());
                }
            };
            match &self.p.expr(c).kind {
                TExprKind::Static(path, _) => {
                    add(path);
                    lines.insert(self.rivet_line(c));
                }
                TExprKind::Call(..) => {
                    if let Some(g) = whole_fn_call(self.p, &self.facts.whole_fns, c) {
                        let w = &self.facts.whole_fns[&g];
                        for path in &w.paths {
                            add(path);
                        }
                        lines.insert(w.line);
                        calls = true;
                    }
                }
                _ => {}
            }
        }
        let paths = paths.join(" or ");
        for &c in &chain {
            self.covered.insert(c);
        }
        let v = self.value(e);
        for &c in &chain {
            self.covered.remove(&c);
        }
        let t = self.temp();
        self.line(&format!("local {t} = {}", v.text));
        let saved = self.at;
        if calls && lines.len() == 1 {
            self.at = *lines.iter().next().unwrap();
        }
        let back = self.write_back();
        self.line(&format!(
            "if {t} * 0 ~= 0 then {back}rivet_whole(\"{paths}\") end"
        ));
        self.at = saved;
        Val::atom(t)
    }

    /// Whether writing `e` takes statements before the line that uses it: a
    /// guess that may be wrong only by saying too often that it does. Where
    /// it says too seldom, `value` finds out and the module is written again.
    fn needs_stmts(&self, e: TExprId) -> bool {
        if self.given.contains_key(&e) {
            return false;
        }
        if self.takes_lines.contains(&e) {
            return true;
        }
        let x = self.p.expr(e);
        match &x.kind {
            TExprKind::NewInstance(..)
            | TExprKind::Return(_)
            | TExprKind::Break(_)
            | TExprKind::Continue
            | TExprKind::Match { .. }
            | TExprKind::Push(..)
            | TExprKind::Clear(_)
            | TExprKind::PlayerReset(_)
            | TExprKind::PlayerLifeReset(..)
            | TExprKind::Retain(..)
            | TExprKind::Sort(..)
            | TExprKind::ListFn(..) => true,
            TExprKind::Closure { .. } => false,
            TExprKind::If {
                cond,
                bind,
                then,
                els,
            } => {
                (bind.is_some() && !self.held_local(*cond))
                    || self.needs_stmts(*cond)
                    || !self.simple_branch(then)
                    || !els.as_ref().is_some_and(|b| self.simple_branch(b))
            }
            TExprKind::ListIndex(l, i) => {
                !self.rereadable(*l)
                    || !self.rereadable(*i)
                    || self.may_be_false(x.ty)
                    || self.needs_stmts(*l)
                    || self.needs_stmts(*i)
            }
            TExprKind::Try(_)
            | TExprKind::TryCall(_)
            | TExprKind::Catch(_)
            | TExprKind::OrElse(..) => true,
            TExprKind::Static(..) if whole_call(self.p, e) && !self.covered.contains(&e) => true,
            TExprKind::Call(..)
                if !self.covered.contains(&e)
                    && whole_fn_call(self.p, &self.facts.whole_fns, e).is_some() =>
            {
                true
            }
            TExprKind::Binary(..) | TExprKind::Neg(_)
                if !self.covered.contains(&e) && self.whole_root(e) =>
            {
                true
            }
            TExprKind::Binary(..) if self.long_chain(e).is_some() => true,
            TExprKind::Interp(pieces)
                if pieces
                    .iter()
                    .filter(|p| matches!(p, Piece::Value(_)))
                    .count()
                    > PIECE =>
            {
                true
            }
            TExprKind::Coalesce(..) if self.or_form(e) => false,
            TExprKind::Coalesce(a, b) => {
                !self.stable(*a)
                    || self.needs_stmts(*b)
                    || (self.p.expr(*b).ty == NEVER && !self.stops(*b))
                    || self.needs_stmts(*a)
            }
            TExprKind::AsClass(v, _) => !self.stable(*v),
            TExprKind::Binary(BinOp::And | BinOp::Or, a, b) => {
                self.needs_stmts(*a) || self.needs_stmts(*b)
            }
            TExprKind::Binary(BinOp::Eq | BinOp::Ne, a, b)
                if let Some((o, _, _)) = self.flat_compare(*a, *b) =>
            {
                self.needs_stmts(o)
            }
            TExprKind::IsCase(x, _, holds) => {
                let place = match &self.p.expr(*x).kind {
                    TExprKind::Field(o, f) if self.flat(*o, *f).is_some() => {
                        self.needs_stmts(*o) || !holds.is_empty() && !self.rereadable(*o)
                    }
                    _ => {
                        let once =
                            holds.is_empty() && !self.p.types.is_optional(self.p.expr(*x).ty);
                        self.needs_stmts(*x) || !once && !self.asked_twice(*x) && !self.stable(*x)
                    }
                };
                place
                    || holds
                        .iter()
                        .any(|&h| !self.asked_late(h) || self.needs_stmts(h))
            }
            TExprKind::Field(o, f) if self.flat(*o, *f).is_some() => {
                !self.rereadable(*o) || self.needs_stmts(*o)
            }
            TExprKind::EntityAdd(_, values) => {
                let sorted = values.windows(2).all(|w| w[0].0 < w[1].0);
                values
                    .iter()
                    .any(|(_, v)| (!sorted && !self.stable(*v)) || self.needs_stmts(*v))
                    || self.some_late(&self.p.children(e))
            }
            TExprKind::NewStruct(..) if self.once_values.contains_key(&e) => false,
            TExprKind::NewStruct(s, fields) => {
                // A value struct is made with its fields in the order
                // declared (`value_pool`), and so is an array.
                let def = &self.p.structs[*s as usize];
                let sorted = !(def.value || self.storage.arrays.contains_key(s))
                    || fields
                        .iter()
                        .filter(|(_, v)| !self.written_plainly(*v))
                        .map(|(n, _)| def.field_index(n))
                        .is_sorted();
                fields.iter().any(|(n, v)| {
                    let flat = self.storage.flat.contains_key(&(*s, *n));
                    let takes = match &self.p.expr(*v).kind {
                        TExprKind::NewCase(_, _, vs) if flat => {
                            return vs.iter().any(|&x| self.needs_stmts(x) || !sorted);
                        }
                        TExprKind::Field(o, f) if flat && self.flat(*o, *f).is_some() => {
                            !self.rereadable(*o)
                        }
                        _ => flat && !self.stable(*v),
                    };
                    takes || self.needs_stmts(*v) || (!sorted && !self.stable(*v))
                }) || self.some_late(&self.p.children(e))
            }
            _ => {
                let parts = self.p.children(e);
                parts.iter().any(|&c| self.needs_stmts(c)) || self.some_late(&parts)
            }
        }
    }

    /// A branch that is one value and nothing else, which a Luau
    /// `if ... then ... else` expression can hold.
    /// `man.mate?.doing is .Down`: a test of a value that may be missing,
    /// and what a missing one answers, for `it ~= nil and it.doing == "Down"`.
    fn test_inside(&self, e: TExprId) -> Option<(TExprId, bool)> {
        let TExprKind::If {
            bind: Some(_),
            then,
            els: Some(els),
            ..
        } = &self.p.expr(e).kind
        else {
            return None;
        };
        let TExprKind::Bool(missing) = self.p.expr(els.tail?).kind else {
            return None;
        };
        (els.stmts.is_empty()
            && self.simple_branch(then)
            && self.p.expr(then.tail?).ty == crate::types::BOOL)
            .then(|| (then.tail.unwrap(), missing))
    }

    fn simple_branch(&self, b: &Block) -> bool {
        b.stmts.is_empty()
            && b.tail
                .is_some_and(|t| !self.needs_stmts(t) && self.p.expr(t).ty != NEVER)
    }

    /// `x = x + v` that Luau's `x += v` writes exactly, as the operator and
    /// `v`. Luau reads a field's value before `v`, as Rivet does, and a
    /// local's after it, so a local's `v` must not be able to change it.
    fn compound(&self, place: &Place, value: TExprId) -> Option<(&'static str, TExprId)> {
        let TExprKind::Binary(op, current, rhs) = &self.p.expr(value).kind else {
            return None;
        };
        let op = match op {
            BinOp::Add => "+",
            BinOp::Sub => "-",
            BinOp::Mul => "*",
            BinOp::Div => "/",
            BinOp::FloorDiv => "//",
            BinOp::Mod => "%",
            BinOp::Pow => "^",
            BinOp::Join => "..",
            _ => return None,
        };
        if self.needs_stmts(*rhs) {
            return None;
        }
        if checked_division(self.p, value) {
            return None;
        }
        let same = match (place, &self.p.expr(*current).kind) {
            (Place::Local(l), TExprKind::Local(m)) => l == m && !self.p.has_effects(*rhs),
            (Place::Field(o, f), TExprKind::Field(p, g)) => {
                // Luau finds an entity's slot once, before `v`, which may
                // remove the entity.
                let removes = matches!(self.p.types.get(self.p.expr(*o).ty), Ty::Entity(s)
                    if crate::effects::may_change(self.p, *rhs)
                        && self.analysis().expr(self.p, *rhs).removes(*s));
                o == p && f == g && !removes
            }
            _ => false,
        };
        same.then_some((op, *rhs))
    }

    /// `list[i] += v` or `map[k] += v`: the list or map and the index the
    /// place names and the value reads again, as the checker made it, in an
    /// operator or a struct's operator method.
    fn index_compound(&self, place: &Place, value: TExprId) -> Option<(TExprId, TExprId)> {
        let (Place::ListIndex(o, k) | Place::Index(o, k)) = place else {
            return None;
        };
        let mut found = false;
        self.p.each_expr(value, &mut |x| {
            if let TExprKind::ListIndex(p, q) | TExprKind::Index(p, q) = &self.p.expr(x).kind
                && p == o
                && q == k
            {
                found = true;
            }
        });
        found.then_some((*o, *k))
    }

    /// `list[i] += v` and `map[k] += v`, with the list or map and the index
    /// worked out once. A list's place is tested once, and changed with
    /// Luau's `+=`, when nothing in `v` can change the list or the index; a
    /// map's missing entry is 0.
    fn assign_index_compound(&mut self, place: &Place, o: TExprId, k: TExprId, value: TExprId) {
        // An operator on numbers, or else a struct's operator method.
        let binary = match &self.p.expr(value).kind {
            TExprKind::Binary(op, current, rhs) => Some((*op, *current, *rhs)),
            _ => None,
        };
        let list = matches!(place, Place::ListIndex(..));
        let quiet =
            binary.is_some_and(|(_, _, rhs)| self.reads_only(rhs) && !self.needs_stmts(rhs));
        let vs = self.values(&[o, k]);
        let mut it = vs.into_iter();
        let (ov, kv) = (it.next().unwrap(), it.next().unwrap());
        // Read again as written when nothing between can change it: a name,
        // a struct's field, a case, a sum of ints.
        let again = |w: &Self, e: TExprId| w.stable(e) || (quiet && w.rereadable(e));
        let ot = if again(self, o) {
            ov.at(P_ATOM)
        } else {
            self.held(o, ov)
        };
        let kt = if again(self, k) {
            kv.text
        } else {
            self.held(k, kv)
        };
        let target = format!("{ot}[{kt}]");
        let tested = !list
            || self.tested_place(o, k)
            || self.p.proven.in_range_set.contains(&k)
            || binary
                .is_some_and(|(_, current, _)| quiet && self.p.proven.in_range.contains(&current));
        let luau_op = binary.and_then(|(op, _, rhs)| {
            let sign = match op {
                BinOp::Add => "+",
                BinOp::Sub => "-",
                BinOp::Mul => "*",
                BinOp::Div => "/",
                BinOp::FloorDiv => "//",
                BinOp::Mod => "%",
                BinOp::Pow => "^",
                _ => return None,
            };
            Some((sign, rhs))
        });
        if list
            && quiet
            && !checked_division(self.p, value)
            && let Some((sign, rhs)) = luau_op
        {
            if !tested {
                self.line(&format!(
                    "if {target} == nil then rivet_past_end({ot}, {kt}) end"
                ));
            }
            let v = self.value(rhs);
            self.line(&format!("{target} {sign}= {}", v.text));
            return;
        }
        self.given.insert(o, ot.clone());
        self.given.insert(k, kt.clone());
        let v = self.value(value);
        self.given.remove(&o);
        self.given.remove(&k);
        let v = if list && !tested && !quiet {
            let t = self.temp();
            self.line(&format!("local {t} = {}", v.text));
            Val::atom(t)
        } else {
            v
        };
        if !tested {
            self.line(&format!(
                "if {target} == nil then rivet_past_end({ot}, {kt}) end"
            ));
        }
        self.line(&format!("{target} = {}", v.text));
    }

    /// Whether working out `e` only reads values and does arithmetic on
    /// them, so it changes no list, map or name, and lets nothing else run.
    fn reads_only(&self, e: TExprId) -> bool {
        let mut found = false;
        self.p.each_expr(e, &mut |x| {
            if !matches!(
                self.p.expr(x).kind,
                TExprKind::Number(_)
                    | TExprKind::String(_)
                    | TExprKind::Bool(_)
                    | TExprKind::Nil
                    | TExprKind::Local(_)
                    | TExprKind::Global(_)
                    | TExprKind::Service(_)
                    | TExprKind::EnumItem(..)
                    | TExprKind::Field(..)
                    | TExprKind::Index(..)
                    | TExprKind::ListIndex(..)
                    | TExprKind::ListLen(_)
                    | TExprKind::IsCase(..)
                    | TExprKind::Binary(..)
                    | TExprKind::Neg(_)
                    | TExprKind::Not(_)
                    | TExprKind::Coalesce(..)
            ) {
                found = true;
            }
        });
        !found
    }

    fn place_name(&self, place: &Place) -> String {
        match place {
            Place::Local(l) => self.names[*l as usize].clone(),
            _ => unreachable!("only a local has a name"),
        }
    }

    /// `a ?? b` that Luau's `a or b` writes exactly: `a` can never be
    /// `false`, and neither side takes statements.
    fn or_form(&self, e: TExprId) -> bool {
        let TExprKind::Coalesce(a, b) = &self.p.expr(e).kind else {
            return false;
        };
        let inner = self.p.types.strip_optional(self.p.expr(*a).ty);
        let may_be_false = matches!(
            self.p.types.get(inner),
            Ty::Bool | Ty::Any | Ty::Error | Ty::Never | Ty::Unit
        );
        !may_be_false
            && !self.needs_stmts(*a)
            && !self.needs_stmts(*b)
            && (self.p.expr(*b).ty != NEVER || self.stops(*b))
    }

    /// `error("...")`: a call that never comes back, so `a or error("...")`
    /// writes `a ?? error("...")`.
    fn stops(&self, e: TExprId) -> bool {
        matches!(self.p.expr(e).kind, TExprKind::Builtin(Builtin::Error, _))
    }

    /// A local that never changes, which `if let` can read in place of its
    /// own name.
    fn held_local(&self, e: TExprId) -> bool {
        matches!(self.p.expr(e).kind, TExprKind::Local(l) if !self.p.locals[l as usize].mutable)
    }

    /// An expression whose value statements written before it cannot change,
    /// and which is cheap to read twice.
    fn stable(&self, e: TExprId) -> bool {
        if self.given.contains_key(&e) {
            return true;
        }
        match &self.p.expr(e).kind {
            TExprKind::Number(_)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::Nil
            | TExprKind::Fn(_)
            | TExprKind::Service(_)
            | TExprKind::EnumItem(..) => true,
            TExprKind::Global(g) => !g.contains('.') || g.starts_with("math."),
            TExprKind::Local(l) => !self.p.locals[*l as usize].mutable,
            // A case that holds nothing is a number, or the file's one table.
            TExprKind::NewCase(_, _, vs) => vs.is_empty(),
            _ => false,
        }
    }

    /// An expression that may be worked out a second time, on the way to an
    /// error, and gives the same value: it has no effects and nothing runs
    /// between the two.
    fn rereadable(&self, e: TExprId) -> bool {
        if self.given.contains_key(&e) {
            return true;
        }
        match &self.p.expr(e).kind {
            TExprKind::Number(_) | TExprKind::Local(_) => true,
            TExprKind::Field(o, _) => {
                matches!(self.p.types.get(self.p.expr(*o).ty), Ty::Struct(..))
                    && self.rereadable(*o)
            }
            TExprKind::Binary(op, a, b) => {
                matches!(op, BinOp::Add | BinOp::Sub | BinOp::Mul)
                    && matches!(self.p.types.get(self.p.expr(e).ty), Ty::Int)
                    && self.rereadable(*a)
                    && self.rereadable(*b)
            }
            _ => false,
        }
    }

    /// Whether a value of this type may be Luau's `false`, which `a or b`
    /// cannot tell from nil.
    fn may_be_false(&self, ty: crate::types::TypeId) -> bool {
        matches!(
            self.p.types.get(self.p.types.strip_optional(ty)),
            Ty::Bool | Ty::Any | Ty::Error | Ty::Never | Ty::Unit
        )
    }

    /// Writes several values that run in order (`in_turn`).
    fn values(&mut self, es: &[TExprId]) -> Vec<Val> {
        self.values_forced(es, &vec![false; es.len()])
    }

    // ---- Blocks and statements ----

    fn block(&mut self, b: &Block, tail: &Tail) {
        let ends_turn = if self.ent.is_empty() {
            None
        } else {
            self.tail_start(b)
        };
        // A block that ends in a jump has ended its thing's turn there.
        let final_expr = match b.tail {
            Some(t) => Some(t),
            None => match b.stmts.last() {
                Some(TStmt::Expr { expr, .. }) => Some(*expr),
                _ => None,
            },
        };
        let jumps = final_expr.is_some_and(|e| {
            matches!(
                self.p.expr(e).kind,
                TExprKind::Return(_) | TExprKind::Break(_) | TExprKind::Continue
            )
        });
        let top = std::mem::take(&mut self.at_top);
        self.frames.push(Frame::Block(Vec::new()));
        let n = b.stmts.len();
        self.tested.push(HashSet::default());
        let mut skip = 0;
        let mut handles = Vec::new();
        for (i, s) in b.stmts.iter().enumerate() {
            if top {
                self.tick_loops(i);
            }
            if skip > 0 {
                skip -= 1;
                continue;
            }
            if let Some(k) = self.parts_let(b, i) {
                skip = k;
                continue;
            }
            let last = i + 1 == n && b.tail.is_none() && (ends_turn.is_none() || jumps);
            self.stop_here(s.span().start);
            if !self.kept.is_empty() && !self.quiet_stmt(s) {
                self.kept.clear();
            }
            if let Some((local, _)) = self.checked(s) {
                self.kid_reads = self.kid_reads(&b.stmts[i + 1..], b.tail, local);
            }
            self.stmt(s, last);
            self.kid_reads.clear();
            // A handle named once, at the top level, is read once: its slot
            // found there would gain nothing.
            if let TStmt::Let { local, value, .. } = s
                && self
                    .frames
                    .iter()
                    .any(|f| matches!(f, Frame::Function | Frame::Loop))
                && !self
                    .fuse
                    .as_ref()
                    .is_some_and(|z| z.aliases.contains_key(local))
                && self.handle_slot(
                    *local,
                    &b.stmts[i + 1..],
                    b.tail,
                    matches!(self.p.expr(*value).kind, TExprKind::EntityAdd(..)),
                )
            {
                handles.push(*local);
            }
            // A place it tested stays there for the rest of the block.
            let places = crate::lists::tested_by(self.p, &self.facts.lengths.steady, s);
            self.tested.last_mut().unwrap().extend(places);
        }
        let first = match self.frames.last() {
            Some(Frame::Block(ds)) => ds.first().cloned(),
            _ => None,
        };
        if let Some(t) = b.tail {
            self.stop_here(self.p.expr(t).span.start);
            if !self.kept.is_empty() && !self.quiet(t) {
                self.kept.clear();
            }
        }
        match (first, b.tail) {
            (None, Some(t)) => self.tail(t, tail),
            (None, None) => {}
            // What this block deferred runs at its end: after its last value
            // is worked out, before it is given back.
            (Some(d), Some(t)) if self.p.expr(t).ty != NEVER => match tail {
                Tail::Return if self.constant(t) => {
                    self.line(&format!("rivet_done({d})"));
                    let v = self.returned(t);
                    self.line(&format!("return {v}"));
                }
                Tail::Return => {
                    let r = self.temp();
                    let x = self.p.expr(t);
                    if self.needs_stmts(t)
                        || matches!(x.kind, TExprKind::If { .. } | TExprKind::Match { .. })
                    {
                        self.line(&format!("local {r}"));
                        self.tail(t, &Tail::Assign(r.clone()));
                    } else {
                        let saved = self.at;
                        self.at = self.rivet_line(t);
                        let v = self.value(t);
                        self.line(&format!("local {r} = {}", v.text));
                        self.at = saved;
                    }
                    self.line(&format!("rivet_done({d})"));
                    let r = self.returned_held(&r, t);
                    self.line(&r);
                }
                _ => {
                    self.tail(t, tail);
                    self.line(&format!("rivet_done({d})"));
                }
            },
            (Some(_), Some(t)) => self.tail(t, tail),
            (Some(d), None) => {
                let jumps = b.stmts.last().is_some_and(|s| {
                    matches!(s, TStmt::Expr { expr, .. } if matches!(
                        self.p.expr(*expr).kind,
                        TExprKind::Return(_) | TExprKind::Break(_) | TExprKind::Continue
                    ))
                });
                if !jumps {
                    self.line(&format!("rivet_done({d})"));
                }
            }
        }
        self.tested.pop();
        for l in handles {
            self.drop_handle(l);
        }
        if let Some(dirty) = ends_turn {
            self.tail_end(dirty, jumps);
        }
        self.frames.pop();
    }

    /// A function's body: a `return` in it leaves its blocks, and no others.
    fn fn_block(&mut self, b: &Block, tail: &Tail) {
        // The things in groups being written are out of its reach.
        let outer = std::mem::take(&mut self.ent);
        let walk = self.walk.take();
        self.frames.push(Frame::Function);
        let k = self.regions.len();
        let first = self.map.lines.len() as u32 + 1;
        self.regions.push((first, first));
        if let Some(t) = self.tables.get(&k) {
            // Luau keeps 200 locals at most: the ones read least live here.
            let t = t.clone();
            self.line(&format!("local {t} = {{}}"));
        }
        self.block(b, tail);
        self.regions[k].1 = self.map.lines.len() as u32;
        self.frames.pop();
        self.walk = walk;
        self.ent = outer;
    }

    /// A loop's body: a `break` or `continue` in it leaves its blocks.
    fn loop_block(&mut self, b: &Block, tail: &Tail) {
        self.frames.push(Frame::Loop);
        self.block(b, tail);
        self.frames.pop();
    }

    /// What a jump out to the nearest function (or loop) runs first: the
    /// first `defer` of the outermost block it leaves that has one, which
    /// runs that one and every one after it, last first.
    fn leaving(&self, to_loop: bool) -> Option<String> {
        let mut out = None;
        for f in self.frames.iter().rev() {
            match f {
                Frame::Function => break,
                Frame::Loop if to_loop => break,
                Frame::Loop => {}
                Frame::Block(ds) => {
                    if let Some(d) = ds.first() {
                        out = Some(d.clone());
                    }
                }
            }
        }
        out
    }

    /// The last value of a block, put where `tail` says.
    fn tail(&mut self, e: TExprId, tail: &Tail) {
        let saved = self.at;
        self.at = self.rivet_line(e);
        let x = self.p.expr(e);
        if x.ty == NEVER {
            self.jump_or_value(e, true);
        } else if let TExprKind::If {
            cond,
            bind,
            then,
            els,
        } = &x.kind
            && (self.needs_stmts(e) || !matches!(tail, Tail::Return) || self.gives_parts(e))
            && self.test_inside(e).is_none()
        {
            self.if_stmt(*cond, *bind, then, els.as_ref(), tail);
        } else if let TExprKind::Match { scrutinee, arms } = &x.kind {
            self.match_stmt(*scrutinee, arms, tail);
        } else {
            match tail {
                Tail::Discard => self.expr_stmt(e, true),
                Tail::Return => {
                    let v = self.returned(e);
                    self.line(&format!("return {v}"));
                }
                Tail::Assign(name) => {
                    let v = self.value(e);
                    self.line(&format!("{name} = {}", v.text));
                }
                Tail::Item => {
                    self.item_said(e);
                }
            }
        }
        self.at = saved;
    }

    /// For `rivet debug`: a line that can stop before the statement or last
    /// value at `at`, given what its names hold.
    fn stop_here(&mut self, at: u32) {
        let Some(scopes) = &self.debug else {
            return;
        };
        let Some(seen) = scopes.get(&at) else {
            return;
        };
        let locals: Vec<LocalId> = seen
            .iter()
            .copied()
            .filter(|&l| self.names[l as usize] != "_")
            .collect();
        let locals = locals[locals.len().saturating_sub(crate::debug::MOST)..].to_vec();
        // The debugger may stop here, and other threads run meanwhile.
        self.kept.clear();
        let line = self.file.text_line(at);
        let mut call = format!("rivet_at({}", self.stops.len());
        for &l in &locals {
            call.push_str(", ");
            call.push_str(&self.names[l as usize]);
        }
        call.push(')');
        self.at = line;
        self.line(&call);
        self.stops.push(crate::debug::Stop { line, locals });
    }

    fn stmt(&mut self, s: &TStmt, last: bool) {
        self.at = self.file.text_line(s.span().start);
        match s {
            // A name for an item's field that is read as its parts.
            TStmt::Let { local, .. }
                if self
                    .fuse
                    .as_ref()
                    .is_some_and(|z| z.aliases.contains_key(local)) => {}
            TStmt::Let { local, value, .. } => self.let_(*local, *value),
            TStmt::Expr { expr, .. } => self.expr_stmt(*expr, last),
            TStmt::Assign { place, value, .. } => self.assign(place, *value),
            TStmt::While { cond, body, .. } => {
                self.enter_loop(body);
                if self.needs_stmts(*cond) {
                    self.line("while true do");
                    self.indent += 1;
                    let c = self.value(*cond);
                    self.line(&format!("if not {} then break end", c.at(P_UNARY)));
                } else {
                    let c = self.value(*cond);
                    self.line(&format!("while {} do", c.text));
                    self.indent += 1;
                }
                self.loop_block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end");
                self.leave_loop();
            }
            TStmt::Range {
                var,
                from,
                to,
                body,
                ..
            } => {
                let row = self.row_each.take();
                let mut vs = self.values(&[*from, *to]).into_iter();
                let mut from_text = vs.next().unwrap().text;
                let mut to_text = vs.next().unwrap().text;
                let name = var.map_or("_".to_string(), |l| self.names[l as usize].clone());
                // A row kept while its number stays in the range.
                if let Some(owner) = row {
                    let typed = var.map_or("_".to_string(), |l| self.typed_name(l));
                    let make = self.row_maker(&typed, None, owner, body);
                    self.line(&format!("for {name} = {from_text}, {to_text} do"));
                    self.indent += 1;
                    self.line(&format!("rivet_row({name}, {make})"));
                    self.indent -= 1;
                    self.line("end");
                    return;
                }
                let promoted =
                    self.promote(body, &mut [(*from, &mut from_text), (*to, &mut to_text)]);
                self.line(&format!("for {name} = {from_text}, {to_text} do"));
                self.indent += 1;
                self.enter_loop(body);
                self.loop_block(body, &Tail::Discard);
                self.leave_loop();
                self.indent -= 1;
                self.line("end");
                self.unpromote(promoted);
            }
            TStmt::Each {
                var: Some(item),
                list,
                body,
                ..
            } if self.fuse.as_ref().is_some_and(|z| {
                z.item == *item
                    && matches!(self.p.expr(*list).kind, TExprKind::Local(l) if l == z.list)
            }) =>
            {
                self.fused_each(body)
            }
            TStmt::Each {
                key,
                var,
                list,
                body,
                ..
            } if let Some(c) = self.columnar(*list) => self.each_columns(c, *key, *var, body),
            TStmt::Each {
                var, list, body, ..
            } if let TExprKind::Entities(sid) = self.p.expr(*list).kind => {
                self.enter_loop(body);
                if self.p.grouped.contains(&sid) {
                    self.each_entities(sid, *var, body);
                } else {
                    self.each_entity(sid, *var, body);
                }
                self.leave_loop();
            }
            // `for ore in Ore.cases`: the case numbers counted, with no list.
            TStmt::Each {
                key,
                var,
                list,
                body,
                ..
            } if self.row_each.is_none()
                && let Some(n) = every_case(self.p, *list) =>
            {
                let name = var.map(|v| self.names[v as usize].clone());
                let typed = var.map_or("_".to_string(), |v| self.typed_name(v));
                let promoted = self.promote(body, &mut []);
                match key {
                    Some(k) => {
                        let place = self.names[*k as usize].clone();
                        self.line(&format!("for {} = 1, {n} do", self.typed_name(*k)));
                        self.indent += 1;
                        if name.is_some() {
                            self.line(&format!("local {typed} = {place} - 1"));
                        }
                    }
                    None => {
                        self.line(&format!("for {typed} = 0, {} do", n as i64 - 1));
                        self.indent += 1;
                    }
                }
                self.enter_loop(body);
                self.loop_block(body, &Tail::Discard);
                self.leave_loop();
                self.indent -= 1;
                self.line("end");
                self.unpromote(promoted);
            }
            TStmt::Each {
                var, list, body, ..
            } if self.p.walks_matches(*list) => self.each_match(*var, *list, body),
            TStmt::Each {
                key,
                var,
                list,
                body,
                ..
            } => {
                let row = self.row_each.take();
                let l = self.value(*list);
                let name = var.map_or("_".to_string(), |v| self.names[v as usize].clone());
                let typed = var.map_or("_".to_string(), |v| self.typed_name(v));
                let k = key.map_or("_".to_string(), |k| self.typed_name(k));
                // A map is gone over as it was when the loop began: a copy,
                // when the loop may set or remove one of its keys, besides
                // taking out the key it is on.
                let lty = self.p.expr(*list).ty;
                let mut over = if matches!(self.p.types.get(lty), Ty::Map(..) | Ty::Set(_)) && {
                    let changes = self.analysis().block(self.p, body);
                    match (key, self.p.types.get(lty)) {
                        (Some(k), Ty::Map(..)) => changes.sets_map_besides(lty, *k),
                        (None, Ty::Set(_)) => match var {
                            Some(v) => changes.sets_map_besides(lty, *v),
                            None => changes.sets_map(lty),
                        },
                        _ => changes.sets_map(lty),
                    }
                } {
                    format!("table.clone({})", l.text)
                } else {
                    l.text
                };
                // A row kept while its item stays the same, and at the same
                // place when the row reads it.
                if let Some(owner) = row {
                    let place = key.map(|k| (self.names[k as usize].clone(), k));
                    let make =
                        self.row_maker(&typed, place.as_ref().map(|_| k.as_str()), owner, body);
                    self.line(&format!("for {k}, {typed} in {over} do"));
                    self.indent += 1;
                    match place {
                        Some((at, _)) => self.line(&format!("rivet_row({name}, {make}, {at})")),
                        None => self.line(&format!("rivet_row({name}, {make})")),
                    }
                    self.indent -= 1;
                    self.line("end");
                    return;
                }
                let promoted = self.promote(body, &mut [(*list, &mut over)]);
                self.line(&format!("for {k}, {typed} in {over} do"));
                self.indent += 1;
                let slot = var.filter(|&v| self.handle_slot(v, &body.stmts, body.tail, false));
                self.enter_loop(body);
                self.loop_block(body, &Tail::Discard);
                self.leave_loop();
                if let Some(v) = slot {
                    self.drop_handle(v);
                }
                self.indent -= 1;
                self.line("end");
                self.unpromote(promoted);
            }
            // Made at the top of the module (`write_side`).
            TStmt::Fn { f, .. } if self.p.fns[*f as usize].event => {}
            TStmt::Fn { f, .. } if self.fuses.contains_key(f) => self.fused_fn(*f),
            TStmt::Fn { f, .. } if self.hears.contains_key(f) => self.heard_fn(*f),
            TStmt::Fn { f, .. } => {
                let slots = self.slot_params(*f);
                let func = &self.p.fns[*f as usize];
                let mut params: Vec<String> =
                    func.params.iter().map(|&l| self.typed_name(l)).collect();
                params.extend(slots.iter().map(|(_, _, n)| n.clone()));
                // Each parameter a screen follows: what works its value out
                // again and what that follows, when the call gives them.
                for l in self.p.lazy.get(f).cloned().unwrap_or_default() {
                    let (get, sets) = self.again_names[&l].clone();
                    params.push(get);
                    params.push(sets);
                }
                // Luau copies no function with `...` into the one that calls
                // it, so a failed `expect` still finds the test's line.
                if func.helper.is_some() {
                    params.push("...: any".to_string());
                }
                let head = format!(
                    "{}{}function {}({})",
                    self.native_word(Code::Fn(*f)),
                    if self.early.contains(f) || self.fn_names[*f as usize].contains('.') {
                        ""
                    } else {
                        "local "
                    },
                    self.fn_names[*f as usize],
                    params.join(", ")
                );
                let name = func.name.clone();
                self.named(name);
                self.line(&head);
                self.fn_text = self.text.len();
                self.indent += 1;
                self.find_slots(&slots);
                let func = &self.p.fns[*f as usize];
                let tail = if func.ret == crate::types::UNIT {
                    Tail::Discard
                } else {
                    Tail::Return
                };
                let sums = self
                    .facts
                    .whole_fns
                    .get(f)
                    .map(|w| w.sums.clone())
                    .unwrap_or_default();
                self.covered.extend(sums.iter().copied());
                let outer = std::mem::replace(&mut self.gives, func.ret);
                self.fn_block(&func.body, &tail);
                self.gives = outer;
                for c in &sums {
                    self.covered.remove(c);
                }
                for (l, _, _) in slots {
                    self.drop_handle(l);
                }
                self.indent -= 1;
                self.line("end");
                self.connect_remote(*f);
            }
            TStmt::Client { body, .. } => {
                // `return` leaves the block, so a block that has one is a
                // function, called at once.
                self.line("do");
                self.indent += 1;
                if self.leaves(body) {
                    let t = self.temp();
                    self.line(&format!("local function {t}()"));
                    self.indent += 1;
                    self.fn_block(body, &Tail::Discard);
                    self.indent -= 1;
                    self.line("end");
                    self.line(&format!("{t}()"));
                } else {
                    self.fn_block(body, &Tail::Discard);
                }
                self.indent -= 1;
                self.line("end");
            }
            TStmt::On {
                signal,
                until,
                params,
                body,
                ..
            } => {
                let mut vs =
                    self.values(&std::iter::once(*signal).chain(*until).collect::<Vec<_>>());
                let owner = until.map(|u| (vs.pop().unwrap(), self.tie(u)));
                let s = vs.pop().unwrap();
                let params: Vec<String> = params.iter().map(|&l| self.typed_name(l)).collect();
                let started = self.started("`on`");
                let frame = crate::native::each_frame(self.p, *signal);
                let native = self.native_head(body, frame);
                // A handler of the game's own event runs inside the call,
                // which is timed itself, unless it can wait or holds a
                // `defer`: then on a thread of its own.
                let event = matches!(self.p.expr(*signal).kind,
                    TExprKind::Fn(f) if self.p.fns[f as usize].event);
                let inside = event && !self.can_wait(body) && !has_defer(self.p, body);
                let head = if inside {
                    format!(
                        "rivet_event_on({}, {started}, {native}function({})",
                        s.text,
                        params.join(", ")
                    )
                } else {
                    format!(
                        "{}:{}(rivet_thread({started}, {native}function({})",
                        s.at_atom(),
                        if event { "ConnectThread" } else { "Connect" },
                        params.join(", ")
                    )
                };
                // A handler of a press the server hears names the press
                // when it stops: its number among the calls heard. One that
                // runs inside the call is tied to a `Lifetime` by
                // `rivet_event_on` itself.
                let heard = match self.p.expr(*signal).kind {
                    TExprKind::InputSignal(sid, i, which) if self.heard_row > 0 => {
                        self.heard_input_number(sid, i, which)
                    }
                    _ => None,
                };
                let (close, owner) = match owner {
                    Some((life, "rivet_tie")) if inside => (format!("end, {})", life.text), None),
                    owner if inside => ("end)".to_string(), owner),
                    owner if event => ("end))".to_string(), owner),
                    owner => match heard {
                        Some(n) => {
                            let timed = if self.can_wait(body) { "nil" } else { "true" };
                            (format!("end, {timed}, nil, {n}))"), owner)
                        }
                        None => (self.thread_close(body), owner),
                    },
                };
                self.name_thread("`on`");
                self.handler_body(&head, body, owner, &close);
            }
            TStmt::After {
                delay, until, body, ..
            } => {
                let mut vs =
                    self.values(&std::iter::once(*delay).chain(*until).collect::<Vec<_>>());
                let owner = until.map(|u| (vs.pop().unwrap(), self.tie(u)));
                let d = vs.pop().unwrap();
                let started = self.started("`after`");
                let native = self.native_head(body, false);
                let head = format!(
                    "task.delay({}, rivet_thread({started}, {native}function()",
                    d.text
                );
                let close = self.thread_close(body);
                self.name_thread("`after`");
                self.handler_body(&head, body, owner, &close);
            }
            // The block, as a function put on the thread's list now, run
            // where this block ends (`fn block`, `jump_or_value`).
            TStmt::Defer { body, .. } => {
                // A function value, so a stop's trace names no `_1` in it.
                let d = self.temp();
                self.name_thread("`defer`");
                self.line(&format!("local {d} = rivet_defer(function()"));
                self.indent += 1;
                self.fn_block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end)");
                if let Some(Frame::Block(ds)) = self.frames.last_mut() {
                    ds.push(d);
                }
            }
            TStmt::Spawn { until, body, .. } => {
                let started = self.started("`spawn`");
                match until {
                    None => {
                        let close = self.thread_close(body);
                        self.name_thread("`spawn`");
                        self.handler_body(
                            &format!(
                                "task.spawn(rivet_thread({started}, {}function()",
                                self.native_head(body, false)
                            ),
                            body,
                            None,
                            &close,
                        )
                    }

                    // The thread is made and handed to its owner before it starts,
                    // so a block that destroys the owner at once still ends.
                    Some(u) => {
                        let owner = self.value(*u);
                        let tie = self.tie(*u);
                        self.name_thread("`spawn`");
                        self.line(&format!(
                            "task.spawn({tie}(coroutine.create(rivet_thread({started}, {}function()",
                            self.native_head(body, false)
                        ));
                        self.indent += 1;
                        self.fn_block(body, &Tail::Discard);
                        self.indent -= 1;
                        let timed = if self.can_wait(body) { "" } else { ", true" };
                        self.line(&format!("end{timed})), {}))", owner.text));
                    }
                }
            }
        }
    }

    /// A handler's, timer's or thread's function, `head` then the body then
    /// `close`; with an owner, wrapped in `rivet_until(..., owner)`, which ends
    /// it when the owner is destroyed.
    fn handler_body(
        &mut self,
        head: &str,
        body: &Block,
        owner: Option<(Val, &'static str)>,
        close: &str,
    ) {
        match &owner {
            Some((_, tie)) => self.line(&format!("{tie}({head}")),
            None => self.line(head),
        }
        self.indent += 1;
        self.fn_block(body, &Tail::Discard);
        self.indent -= 1;
        match owner {
            Some((o, _)) => self.line(&format!("{close}, {})", o.text)),
            None => self.line(close),
        }
    }

    /// What ties a handler, timer or thread to its `until`: `rivet_tie` for
    /// a `Lifetime`, `rivet_until` for an Instance.
    fn tie(&self, owner: TExprId) -> &'static str {
        if self.p.expr(owner).ty == crate::types::LIFETIME {
            "rivet_tie"
        } else {
            "rivet_until"
        }
    }

    /// Where a thread starts, as a Luau string for `rivet_thread`: `what`
    /// and the Rivet place, such as "`spawn` at market.rivet:8".
    fn started(&self, what: &str) -> String {
        let mut out = String::new();
        string(&mut out, &format!("{what} at {}", self.map.place(self.at)));
        out
    }

    /// The function the next line starts has this Rivet name, for profiles.
    fn named(&mut self, name: String) {
        let line = self.map.lines.len() as u32 + 1;
        self.functions.push((line, name));
    }

    /// A thread's name in a profile, as its stops name it: "the `spawn` at
    /// market.rivet:8".
    fn name_thread(&mut self, what: &str) {
        let name = format!("the {what} at {}", self.map.place(self.at));
        self.named(name);
    }

    /// A value that is read twice: as it is when it is stable, else in a
    /// local first.
    fn held(&mut self, e: TExprId, v: Val) -> String {
        if self.stable(e) {
            v.at(P_ATOM)
        } else {
            self.hold(v).text
        }
    }

    /// A value in a local of its own, unless it is in one already.
    fn hold(&mut self, v: Val) -> Val {
        if is_temp(&v.text) {
            return v;
        }
        let t = self.temp();
        self.line(&format!("local {t} = {}", v.text));
        Val::atom(t)
    }

    /// A client remote's function that reads its buffer itself
    /// (`wire::Fuse`): the values before the list first, then the list's
    /// items as its `for` goes over them.
    fn fused_fn(&mut self, f: FnId) {
        let func = &self.p.fns[f as usize];
        let head = format!(
            "{}{}function {}(rivet_b: buffer, rivet_x)",
            self.native_word(Code::Fn(f)),
            if self.early.contains(&f) || self.fn_names[f as usize].contains('.') {
                ""
            } else {
                "local "
            },
            self.fn_names[f as usize],
        );
        self.named(func.name.clone());
        self.line(&head);
        self.indent += 1;
        for l in self.fuse_head(f) {
            self.line(&l);
        }
        let sums = self
            .facts
            .whole_fns
            .get(&f)
            .map(|w| w.sums.clone())
            .unwrap_or_default();
        self.covered.extend(sums.iter().copied());
        let outer = self.fuse.replace(self.fuses[&f].clone());
        self.fn_block(&func.body, &Tail::Discard);
        self.fuse = outer;
        for c in &sums {
            self.covered.remove(c);
        }
        self.indent -= 1;
        self.line("end");
        self.connect_remote(f);
    }

    /// A server remote's function that reads its buffer itself
    /// (`wire::Hear`): the values first, checked, then the call's row of the
    /// last calls heard, then its lines.
    fn heard_fn(&mut self, f: FnId) {
        let func = &self.p.fns[f as usize];
        let player = self.names[func.params[0] as usize].clone();
        let raw = if self.remote_beside(f) {
            "rivet_b, rivet_x"
        } else {
            "rivet_b"
        };
        let head = format!(
            "{}{}function {}({player}, {raw})",
            self.native_word(Code::Fn(f)),
            if self.early.contains(&f) || self.fn_names[f as usize].contains('.') {
                ""
            } else {
                "local "
            },
            self.fn_names[f as usize],
        );
        // Only the remote calls it: a profile names it as stops do.
        self.named(format!("the remote `{}`", func.name));
        self.line(&head);
        self.indent += 1;
        if func.limit.is_some() {
            // Too many calls are dropped before anything else runs.
            let remote = self.remote_names[f as usize].clone().unwrap();
            self.line(&format!("if not {remote}_limit({player}) then"));
            self.indent += 1;
            self.line("return");
            self.indent -= 1;
            self.line("end");
        }
        let hear = self.hears[&f].clone();
        for l in self.hear_head(f, &hear) {
            self.line(&l);
        }
        let raw: Vec<String> = raw.split(", ").map(String::from).collect();
        self.heard_row_line(f, &player, &raw);
        self.fn_text = self.text.len();
        let sums = self
            .facts
            .whole_fns
            .get(&f)
            .map(|w| w.sums.clone())
            .unwrap_or_default();
        self.covered.extend(sums.iter().copied());
        let outer = self.hear.replace(hear);
        self.fn_block(&func.body, &Tail::Discard);
        self.hear = outer;
        for c in &sums {
            self.covered.remove(c);
        }
        self.indent -= 1;
        self.line("end");
        self.connect_remote(f);
    }

    /// A server remote's call takes the oldest row of the last calls heard,
    /// so a stop names the calls that led to it: who sent it, the time and
    /// the remote, and its values as they came.
    fn heard_row_line(&mut self, f: FnId, player: &str, raw: &[String]) {
        if self.heard_row == 0 {
            return;
        }
        let heard = self.heard_number(f);
        self.line("local rivet_r = rivet_ring");
        let mut slots = vec![
            "rivet_ring".to_string(),
            "rivet_r[2]".into(),
            "rivet_r[3]".into(),
        ];
        let mut values = vec![
            "rivet_r[1]".to_string(),
            player.to_string(),
            format!("rivet_stamp + {heard}"),
        ];
        for (i, v) in raw.iter().enumerate() {
            slots.push(format!("rivet_r[{}]", i + 4));
            values.push(v.clone());
        }
        self.line(&format!("{} = {}", slots.join(", "), values.join(", ")));
    }

    /// The `for` of a `wire::Fuse`: each turn reads its item's fields first.
    fn fused_each(&mut self, body: &Block) {
        let z = self.fuse.clone().unwrap();
        let promoted = self.promote(body, &mut []);
        match z.each {
            Some(n) => self.line(&format!(
                "for rivet_at = rivet_at, rivet_at + (rivet_n - 1) * {n}, {n} do"
            )),
            None => self.line("for _ = 1, rivet_n do"),
        }
        self.indent += 1;
        self.enter_loop(body);
        for l in self.fuse_item(&z) {
            self.line(&l);
        }
        self.loop_block(body, &Tail::Discard);
        self.leave_loop();
        self.indent -= 1;
        self.line("end");
        self.unpromote(promoted);
    }

    /// The module's `var`s a loop reads or sets, kept in locals while it
    /// runs: a local is read and set in a register, where the module's name
    /// is an upvalue. Each is written back once the loop ends. Only for a
    /// loop that calls nothing, waits for nothing and touches nothing of
    /// Roblox's, so no other code runs while it does, and whose only stops
    /// are tests of whole numbers, which write them back first. Not inside
    /// such a loop: it holds them already. Nor at the top level, where they
    /// are locals. The lines before the loop are written here.
    ///
    /// `heads` are the loop's bounds or list, with the text of each: where
    /// one could change a name, all are worked out before the names are
    /// copied.
    fn promote(
        &mut self,
        body: &Block,
        heads: &mut [(TExprId, &mut String)],
    ) -> Vec<(LocalId, String, String)> {
        // At the top level, the module's names are locals already.
        let in_function = self.frames.iter().any(|f| matches!(f, Frame::Function));
        if !self.promoted.is_empty() || self.testing || !in_function {
            return Vec::new();
        }
        let p = self.p;
        let d = self.analysis().block(p, body);
        if d.runs_others() {
            return Vec::new();
        }
        let mut fits = true;
        walk_own(p, body, &mut |st| {
            fits &= match st {
                TStmt::Let { .. } | TStmt::Expr { .. } => true,
                TStmt::Assign { place, .. } => matches!(place, Place::Local(_) | Place::Field(..)),
                TStmt::While { .. } | TStmt::Range { .. } | TStmt::Each { .. } => true,
                _ => false,
            }
        });
        let mut seen: Vec<LocalId> = Vec::new();
        p.each_expr_in_block(body, &mut |e| {
            fits &= match &p.expr(e).kind {
                TExprKind::Number(_)
                | TExprKind::Bool(_)
                | TExprKind::Not(_)
                | TExprKind::Neg(_)
                | TExprKind::If { .. }
                | TExprKind::Break(_)
                | TExprKind::Continue => true,
                TExprKind::Local(l) => {
                    if !seen.contains(l) {
                        seen.push(*l);
                    }
                    true
                }
                // A stop leaves the loop with nothing written back.
                TExprKind::Field(..) => !crate::effects::does(p, e).stops,
                TExprKind::Binary(..) => !checked_division(p, e),
                TExprKind::NewCase(en, _, values) => {
                    values.is_empty() && !p.enums[*en as usize].has_data()
                }
                TExprKind::Static(path, _) => matches!(
                    path.as_str(),
                    "math.floor" | "math.ceil" | "math.round" | "math.abs" | "math.sqrt"
                ),
                _ => false,
            };
        });
        for l in &d.locals {
            if !seen.contains(l) {
                seen.push(*l);
            }
        }
        if !fits {
            return Vec::new();
        }
        seen.sort();
        let mut held = !heads.iter().any(|(e, _)| crate::effects::may_change(p, *e));
        let mut out = Vec::new();
        for l in seen {
            let local = &p.locals[l as usize];
            if !local.mutable
                || !self.top_vars().contains(&l)
                || !matches!(
                    local.ty,
                    crate::types::INT | crate::types::NUMBER | crate::types::BOOL
                )
                || self.spilled.contains(&l)
                || self.storage.columns.contains_key(&l)
                || p.shows
                    .iter()
                    .any(|k| matches!(k, ShowKey::Local(m) if *m == l))
            {
                continue;
            }
            let outer = self.names[l as usize].clone();
            let mut inner = format!("{outer}_");
            while self.taken.contains(&inner) || out.iter().any(|(_, _, n)| *n == inner) {
                inner.push('_');
            }
            if !held {
                held = true;
                for (e, text) in heads.iter_mut() {
                    **text = self.held(*e, Val::atom(std::mem::take(*text)));
                }
            }
            self.line(&format!("local {inner} = {outer}"));
            self.names[l as usize] = inner.clone();
            out.push((l, outer, inner));
        }
        self.promoted = out.clone();
        // A name the loop only reads is not written back: its third part
        // is empty there.
        for (l, _, inner) in &mut self.promoted {
            if !d.locals.contains(l) {
                inner.clear();
            }
        }
        self.promoted.clone()
    }

    /// After a loop that kept the module's `var`s in locals: each it set is
    /// written back.
    fn unpromote(&mut self, promoted: Vec<(LocalId, String, String)>) {
        if promoted.is_empty() {
            return;
        }
        self.promoted.clear();
        for (l, outer, inner) in promoted {
            self.names[l as usize] = outer.clone();
            if !inner.is_empty() {
                self.line(&format!("{outer} = {inner}"));
            }
        }
    }

    /// The lines that write back the `var`s a loop keeps in locals, before a
    /// stop.
    fn write_back(&self) -> String {
        self.promoted
            .iter()
            .filter(|(_, _, inner)| !inner.is_empty())
            .map(|(_, outer, inner)| format!("{outer} = {inner}; "))
            .collect()
    }

    /// The module's top-level names.
    fn top_vars(&self) -> HashSet<LocalId> {
        let mut top = HashSet::default();
        fn add(b: &Block, top: &mut HashSet<LocalId>) {
            for st in &b.stmts {
                match st {
                    TStmt::Let { local, .. } => {
                        top.insert(*local);
                    }
                    TStmt::Client { body, .. } => add(body, top),
                    _ => {}
                }
            }
        }
        add(&self.p.body, &mut top);
        top
    }

    /// The side that runs a remote hears it: a server checks each value a
    /// client sends, and drops the call if one does not fit.
    fn connect_remote(&mut self, f: FnId) {
        let func = &self.p.fns[f as usize];
        let Some(remote) = self.remote_names[f as usize].clone() else {
            return;
        };
        if self.story {
            return;
        }
        let name = self.fn_names[f as usize].clone();
        // The handler's lines are the remote's own, for the line map.
        self.at = self.file.text_line(func.span.start);
        match (func.remote, self.side) {
            (Remote::Server, Side::Server) => {
                let params: Vec<String> = func
                    .params
                    .iter()
                    .map(|&l| self.names[l as usize].clone())
                    .collect();
                let packed = self.packs(f);
                let mut started = String::new();
                string(&mut started, &format!("remote `{}`", func.name));
                let asks = self.asks(f);
                // The values as they came: a buffer, and the table beside it
                // when it has one, or each value as it is.
                let raw: Vec<String> = if !packed {
                    params[1..].to_vec()
                } else if self.remote_beside(f) {
                    vec!["rivet_b".into(), "rivet_x".into()]
                } else {
                    vec!["rivet_b".into()]
                };
                // A call of a remote that gives back a value comes with its
                // number first, which its answer carries back.
                let mut all = vec![params[0].clone()];
                if asks {
                    all.push("rivet_n".into());
                }
                all.extend(raw.iter().cloned());
                let heard_as = all.join(", ");
                // A dropped call is answered with nothing, so its client
                // doesn't wait forever.
                let drop = if asks {
                    format!("rivet_answer({}, rivet_n)", params[0])
                } else {
                    String::new()
                };
                let heard = self.heard_number(f);
                // A remote that can't stop or run long needs no thread of
                // Rivet's: nothing to report, and nothing to time.
                let plain = !asks && self.plain_remote(f);
                if self.hears.contains_key(&f) {
                    // Its function reads what came itself (`wire::Hear`).
                    if plain {
                        self.line(&format!("{remote}.OnServerEvent:Connect({name})"));
                    } else {
                        let timed = if self.can_wait(&func.body) {
                            "nil"
                        } else {
                            "true"
                        };
                        self.line(&format!(
                            "{remote}.OnServerEvent:Connect(rivet_thread({started}, {name}, {timed}, nil, {heard}))"
                        ));
                    }
                    self.said_line(f, heard);
                    self.watch_line(f, &remote, &raw);
                    return;
                }
                self.named(format!("the remote `{}`", func.name));
                if plain {
                    self.line(&format!(
                        "{remote}.OnServerEvent:Connect(function({heard_as})"
                    ));
                } else {
                    self.line(&format!(
                        "{remote}.OnServerEvent:Connect(rivet_thread({started}, function({heard_as})"
                    ));
                }
                self.indent += 1;
                if asks {
                    self.line("if type(rivet_n) ~= \"number\" then");
                    self.indent += 1;
                    self.line("return");
                    self.indent -= 1;
                    self.line("end");
                }
                if func.limit.is_some() {
                    // Too many calls are dropped before anything else runs.
                    self.line(&format!("if not {remote}_limit({}) then", params[0]));
                    self.indent += 1;
                    if asks {
                        self.line(&drop);
                    }
                    self.line("return");
                    self.indent -= 1;
                    self.line("end");
                }
                if packed {
                    // The values come packed in a buffer: reading checks each
                    // one, and a call that doesn't fit is dropped.
                    self.line(&format!(
                        "local rivet_ok, {} = rivet_unpack.{}({})",
                        params[1..].join(", "),
                        func.name,
                        raw.join(", ")
                    ));
                    self.line("if not rivet_ok then");
                    self.indent += 1;
                    if asks {
                        self.line(&drop);
                    }
                    self.line("return");
                    self.indent -= 1;
                    self.line("end");
                } else {
                    for (&l, n) in func.params.iter().zip(&params).skip(1) {
                        let cap = func
                            .caps
                            .iter()
                            .find(|c| c.0 == l)
                            .map_or(crate::typed::STRING_CAP, |c| c.1);
                        let test = self.sent_check(self.p.locals[l as usize].ty, n, cap);
                        self.line(&format!("if not ({test}) then"));
                        self.indent += 1;
                        if asks {
                            self.line(&drop);
                        }
                        self.line("return");
                        self.indent -= 1;
                        self.line("end");
                    }
                }
                self.heard_row_line(f, &params[0], &raw);
                if asks {
                    // Several values go back as one list.
                    let call = format!("{name}({})", params.join(", "));
                    let call = if matches!(self.p.types.get(func.ret), Ty::Tuple(_)) {
                        format!("{{{call}}}")
                    } else {
                        call
                    };
                    // An Instance goes as its handle, and whether the client
                    // waits for it.
                    let sent = match self.p.types.get(func.ret) {
                        Ty::Class(_) | Ty::Tag(_) => format!("InstanceHandle.new({call}), true"),
                        Ty::Optional(t)
                            if matches!(self.p.types.get(*t), Ty::Class(_) | Ty::Tag(_)) =>
                        {
                            format!("InstanceHandle.new({call}), false")
                        }
                        _ => call,
                    };
                    self.line(&format!(
                        "rivet_answer({}, rivet_n, true, {sent})",
                        params[0]
                    ));
                } else {
                    self.line(&format!("{name}({})", params.join(", ")));
                }
                self.indent -= 1;
                let timed = if self.can_wait(&func.body) {
                    "nil"
                } else {
                    "true"
                };
                let stopped = if asks { "rivet_unanswered" } else { "nil" };
                if plain {
                    self.line("end)");
                } else {
                    self.line(&format!("end, {timed}, {stopped}, {heard}))"));
                }
                self.said_line(f, heard);
                self.watch_line(f, &remote, &raw);
            }
            (Remote::Client, Side::Client) => {
                let mut started = String::new();
                string(&mut started, &format!("remote `{}`", func.name));
                let mut timed = if self.can_wait(&func.body) {
                    ""
                } else {
                    ", true"
                }
                .to_string();
                let mut name = name;
                if self.tells(f) {
                    let told = format!("{remote}_told");
                    // Several values go as one list.
                    let run = if matches!(self.p.types.get(func.ret), Ty::Tuple(_)) {
                        format!("function(...) return {{{name}(...)}} end")
                    } else {
                        name
                    };
                    self.line(&format!(
                        "local {told} = rivet_tell(\"{}\", {run})",
                        func.name
                    ));
                    name = told;
                    timed = ", nil, rivet_untold".into();
                }
                if func.latest {
                    // A call older than the last that ran is dropped, from
                    // either remote.
                    self.line(&format!(
                        "local {remote}_heard = rivet_thread({started}, rivet_newest(function(...)"
                    ));
                    self.indent += 1;
                    self.line(&format!("{name}(rivet_unpack.{}(...))", func.name));
                    self.indent -= 1;
                    self.line(&format!("end){timed})"));
                    let heard = self.once_there(f, format!("{remote}_heard"));
                    if heard != format!("{remote}_heard") {
                        self.line(&format!("{remote}_heard = {heard}"));
                    }
                    self.line(&format!("{remote}.OnClientEvent:Connect({remote}_heard)"));
                    self.line(&format!(
                        "{remote}_sure.OnClientEvent:Connect({remote}_heard)"
                    ));
                } else if !self.packs(f) || self.fuses.contains_key(&f) {
                    // The function takes the values as sent, or reads the
                    // buffer itself.
                    let heard =
                        self.once_there(f, format!("rivet_thread({started}, {name}{timed})"));
                    self.line(&format!("{remote}.OnClientEvent:Connect({heard})"));
                } else {
                    // `heard` is the handler's first line, and what closes it.
                    let mark = "function(...)";
                    let heard =
                        self.once_there(f, format!("rivet_thread({started}, {mark}end{timed})"));
                    let (open, close) = heard.split_once(mark).unwrap();
                    self.line(&format!("{remote}.OnClientEvent:Connect({open}{mark}"));
                    self.indent += 1;
                    self.line(&format!("{name}(rivet_unpack.{}(...))", func.name));
                    self.indent -= 1;
                    self.line(&format!("{close})"));
                }
            }
            _ => {}
        }
    }

    fn let_(&mut self, local: LocalId, value: TExprId) {
        let typed = self.typed_name(local);
        let first = self.map.lines.len() as u32 + 1;
        self.let_as(local, value, typed);
        if !self.spilled.contains(&local) {
            let last = self.map.lines.len() as u32;
            let name = self.names[local as usize].clone();
            self.lets.push((first, last, local, name));
        }
        if self.side == Side::Server
            && !self.testing
            && let Some(i) = self.p.synced.iter().position(|(l, _)| *l == local)
        {
            self.sync_setup(i);
        }
        if let Some(n) = self.own_shows.get(&local) {
            let line = format!("local {n} = rivet_set()");
            self.line(&line);
        }
    }

    /// The Luau that names the set of what follows show key `i`; for a
    /// parameter's `Given`, the list of sets its call gave.
    fn show_set(&self, i: u32) -> String {
        match &self.p.shows[i as usize] {
            ShowKey::Local(l) if let Some(n) = self.own_shows.get(l) => n.clone(),
            ShowKey::Given(l) => self.again_names[l].1.clone(),
            ShowKey::Clock if self.always => "rivet_always".into(),
            _ => format!("rivet_shows[{}]", i + 1),
        }
    }

    /// The list of sets `shows` names, as a call gives them beside a value:
    /// `{ a, b }`, with the lists the parameters it reads were given.
    fn given_sets(&self, shows: &[u32]) -> String {
        let (given, own): (Vec<u32>, Vec<u32>) = shows
            .iter()
            .partition(|&&i| matches!(self.p.shows[i as usize], ShowKey::Given(_)));
        let own: Vec<String> = own.iter().map(|&i| self.show_set(i)).collect();
        let own = format!("{{ {} }}", own.join(", ")).replace("{  }", "{}");
        if given.is_empty() {
            return own;
        }
        // The clock among them may be a call's, for one that never waits.
        let all = |sets: String| match self.always {
            true => format!("rivet_always_in({sets})"),
            false => sets,
        };
        // What one parameter was given, as it was given: `nil` when nothing.
        if own == "{}" && given.len() == 1 {
            return all(self.show_set(given[0]));
        }
        let mut lists = vec![own];
        lists.extend(given.iter().map(|&i| self.show_set(i)));
        all(format!("rivet_given({})", lists.join(", ")))
    }

    /// The sets of `shows` as a call's last values: each by name, and those
    /// a parameter was given unpacked after them.
    fn show_args(&self, shows: &[u32]) -> Vec<String> {
        if !shows
            .iter()
            .any(|&i| matches!(self.p.shows[i as usize], ShowKey::Given(_)))
        {
            return shows.iter().map(|&i| self.show_set(i)).collect();
        }
        let sets = self.given_sets(shows);
        if sets.starts_with("rivet_given(") {
            vec![format!("table.unpack({sets})")]
        } else {
            vec![format!("table.unpack({sets} or {{}})")]
        }
    }

    /// At the start of a function value that runs again, each parameter and
    /// `let` it reads worked out again: a parameter by the function its call
    /// gave, when it gave one.
    fn rebind(&mut self, f: TExprId) {
        let Some(names) = self.p.rebinds.get(&f).cloned() else {
            return;
        };
        for l in names {
            let (get, sets) = self.again_names[&l].clone();
            let name = self.names[l as usize].clone();
            if self.spilled.contains(&l) {
                self.line(&format!("{name} = {get}()"));
            } else if sets.is_empty() {
                let typed = self.typed_name(l);
                self.line(&format!("local {typed} = {get}()"));
            } else {
                let typed = self.typed_name(l);
                self.line(&format!(
                    "local {typed} = if {get} then {get}() else {name}"
                ));
            }
        }
    }

    /// `let_`, declaring the local as `typed`: its name with a Luau type.
    fn let_as(&mut self, local: LocalId, value: TExprId, typed: String) {
        let name = self.names[local as usize].clone();
        // A `let` a screen reads and works out again: its function first.
        if let TExprKind::Again(f) = self.p.expr(value).kind
            && let Some((get, _)) = self.again_names.get(&local).cloned()
        {
            self.getter(&get, f);
            if self.spilled.contains(&local) {
                self.line(&format!("{name} = {get}()"));
            } else if !self.again_unread.contains(&local) {
                self.line(&format!("local {typed} = {get}()"));
            }
            return;
        }
        if let Some(&s) = self.storage.columns.get(&local) {
            // A list kept by field: a table of columns, one per field.
            let cols: Vec<String> = self
                .storage
                .keys(self.p, s)
                .iter()
                .map(|k| {
                    if is_luau_name(k) {
                        format!("{k} = {{}}")
                    } else {
                        format!("[\"{k}\"] = {{}}")
                    }
                })
                .collect();
            let local_ = if self.spilled.contains(&local) {
                ""
            } else {
                "local "
            };
            self.line(&format!("{local_}{name} = {{{}}}", cols.join(", ")));
            return;
        }
        if self.spilled.contains(&local) {
            self.bind(&name, value, None);
        } else if self.let_checked(local, &typed, value) {
        } else if self.mentions(value, &name, local) {
            // The value reads an outer local of the same Luau name, which the
            // new local would hide while its value is worked out.
            let v = self.value(value);
            self.line(&format!("local {typed} = {}", v.text));
        } else {
            self.bind(&name, value, Some(&typed));
        }
    }

    /// `let body = player.Character ?? return`, where `Character` is a type
    /// with children: its check gives the children it found too, each kept
    /// in a local that a read of the child is while nothing has run since
    /// (`quiet_stmt`), so a body is looked at once. False, writing nothing,
    /// for any other `let`.
    fn let_checked(&mut self, local: LocalId, typed: &str, value: TExprId) -> bool {
        let TExprKind::Coalesce(a, b) = self.p.expr(value).kind else {
            return false;
        };
        let TExprKind::AsKids(v, s) = self.p.expr(a).kind else {
            return false;
        };
        let wanted = std::mem::take(&mut self.kid_reads);
        if self.p.expr(b).ty != NEVER
            || !self.checks.contains(&s)
            || self.p.locals[local as usize].mutable
            || wanted.is_empty()
        {
            return false;
        }
        let name = self.names[local as usize].clone();
        if self.mentions(v, &name, local) {
            return false;
        }
        let from = self.p.types.strip_optional(self.p.expr(v).ty);
        let class = self.p.structs[s as usize].children.unwrap();
        let known = self
            .p
            .types
            .class_of(from)
            .is_some_and(|c| crate::roblox::api().is_a(c as usize, class as usize));
        // The children up to the last one read: the function gives them in
        // order, and Luau drops the rest. A type whose children read are all
        // marked `?` gives none, and is checked as any other `let`.
        let mut kids = self.sure_kids(s);
        let Some(last) = kids.iter().rposition(|k| wanted.contains(k)) else {
            return false;
        };
        kids.truncate(last + 1);
        let vv = self.value(v);
        let found: Vec<String> = kids.iter().map(|_| self.temp()).collect();
        let check = self.check_name(s);
        let class_arg = if known { ", false" } else { "" };
        self.line(&format!(
            "local {typed}, {} = {check}({}{class_arg})",
            found.join(", "),
            vv.text
        ));
        self.line(&format!("if {name} == nil then"));
        self.indent += 1;
        self.tail(b, &Tail::Assign(name.clone()));
        self.indent -= 1;
        self.line("end");
        self.kept.insert(
            local,
            kids.into_iter()
                .zip(found)
                .filter(|(k, _)| wanted.contains(k))
                .collect(),
        );
        true
    }

    /// The local and type of `let body = player.Character ?? return`, a
    /// type with children checked by a `let` that never changes.
    fn checked(&self, st: &TStmt) -> Option<(LocalId, StructId)> {
        let TStmt::Let { local, value, .. } = st else {
            return None;
        };
        let TExprKind::Coalesce(a, b) = self.p.expr(*value).kind else {
            return None;
        };
        let TExprKind::AsKids(_, s) = self.p.expr(a).kind else {
            return None;
        };
        (self.p.expr(b).ty == NEVER
            && !self.p.locals[*local as usize].mutable
            && !self.sure_kids(s).is_empty())
        .then_some((*local, s))
    }

    /// The children of `local` that `stmts`, then `tail`, read while each is
    /// quiet (`quiet_stmt`), by their fields' places.
    fn kid_reads(&self, stmts: &[TStmt], tail: Option<TExprId>, local: LocalId) -> Vec<u32> {
        let mut out = Vec::new();
        let mut note = |x: TExprId| {
            if let TExprKind::Child(o, _, i) = self.p.expr(x).kind
                && matches!(self.p.expr(o).kind, TExprKind::Local(l) if l == local)
                && !out.contains(&i)
            {
                out.push(i);
            }
        };
        for st in stmts {
            if !self.quiet_stmt(st) {
                return out;
            }
            self.p.each_expr_in_stmt(st, &mut note);
        }
        if let Some(t) = tail
            && self.quiet(t)
        {
            self.p.each_expr(t, &mut note);
        }
        out
    }

    /// Whether running a statement leaves every Instance's children where
    /// they were, so a child a check found is still the one a read would
    /// find: it reads and works out values, and calls nothing, sets no
    /// property, waits for nothing, starts no handler and makes no function,
    /// which might run later.
    fn quiet_stmt(&self, s: &TStmt) -> bool {
        match s {
            TStmt::Let { value, .. } => self.quiet(*value),
            TStmt::Expr { expr, .. } => self.quiet(*expr),
            TStmt::Assign { place, value, .. } => {
                let place = match place {
                    Place::Local(_) => true,
                    // A property's or a struct's field: setting one may run
                    // code, a property's handlers or a saved struct's.
                    Place::Field(..) => false,
                    Place::Index(o, k) | Place::ListIndex(o, k) => self.quiet(*o) && self.quiet(*k),
                };
                place && self.quiet(*value)
            }
            TStmt::While { cond, body, .. } => self.quiet(*cond) && self.quiet_block(body),
            TStmt::Range { from, to, body, .. } => {
                self.quiet(*from) && self.quiet(*to) && self.quiet_block(body)
            }
            TStmt::Each { list, body, .. } => {
                matches!(
                    self.p.types.get(self.p.expr(*list).ty),
                    Ty::List(_) | Ty::Map(..) | Ty::Set(_)
                ) && self.quiet(*list)
                    && self.quiet_block(body)
            }
            _ => false,
        }
    }

    fn quiet_block(&self, b: &Block) -> bool {
        b.stmts.iter().all(|s| self.quiet_stmt(s)) && b.tail.is_none_or(|t| self.quiet(t))
    }

    /// `quiet_stmt` for an expression. An operator on a struct of the game's
    /// own is its function, and a string of a value may call one.
    fn quiet(&self, e: TExprId) -> bool {
        use TExprKind as K;
        let plain = |x: TExprId| {
            !matches!(
                self.p
                    .types
                    .get(self.p.types.strip_optional(self.p.expr(x).ty)),
                Ty::Struct(..) | Ty::OwnEnum(..) | Ty::Tuple(_) | Ty::Any | Ty::Error
            )
        };
        let ok = match &self.p.expr(e).kind {
            K::Number(_)
            | K::String(_)
            | K::Bool(_)
            | K::Nil
            | K::Local(_)
            | K::Fn(_)
            | K::Global(_)
            | K::Service(_)
            | K::EnumItem(..)
            | K::Field(..)
            | K::Index(..)
            | K::NewStruct(..)
            | K::NewMap(_)
            | K::NewList(_)
            | K::ListIndex(..)
            | K::ListLen(_)
            | K::Push(..)
            | K::MapLen(_)
            | K::MapEmpty(..)
            | K::NewCase(..)
            | K::IsCase(..)
            | K::Coalesce(..)
            | K::If { .. }
            | K::Return(_)
            | K::Break(_)
            | K::Continue
            | K::AsClass(..)
            | K::AsTag(..)
            | K::AsKids(..)
            | K::AsKidsSure(..)
            | K::Child(..)
            | K::Tuple(_)
            | K::TupleGet(..)
            | K::MakeOk(_)
            | K::MakeErr(_)
            | K::OrElse(..) => true,
            K::Binary(_, a, b) => plain(*a) && plain(*b),
            K::Neg(a) | K::Not(a) => plain(*a),
            K::Contains(_, x) => plain(*x),
            K::Match { scrutinee, arms } => {
                return self.quiet(*scrutinee)
                    && arms.iter().all(|arm| {
                        arm.pats.iter().all(|p| match p {
                            Pattern::Value(v) => self.quiet(*v),
                            _ => true,
                        }) && arm.guard.is_none_or(|g| self.quiet(g))
                            && self.quiet_block(&arm.body)
                    });
            }
            _ => false,
        };
        ok && self.p.children(e).iter().all(|&c| self.quiet(c))
            && self.p.inner_blocks(e).all(|b| self.quiet_block(b))
    }

    /// Whether `e` reads or sets a local other than `own` whose Luau name is
    /// `name`.
    fn mentions(&self, e: TExprId, name: &str, own: LocalId) -> bool {
        let mut found = false;
        self.p.walk_expr(e, &mut |at| {
            found |= hides::local_at(self.p, at)
                .is_some_and(|l| l != own && self.names[l as usize] == name);
            !found
        });
        found
    }

    /// `local_function`, before the line that uses it: its lines do nothing
    /// there, so nothing written earlier needs a local for them.
    fn made_function(&mut self, name: &str, e: TExprId) {
        let lines = self.lines;
        self.local_function(name, e);
        self.lines = lines;
    }

    /// The function that works out again what a screen reads. It gives one
    /// value, a tuple as its table: that is what the name it is for holds.
    fn getter(&mut self, name: &str, e: TExprId) {
        self.function_giving(name, e, crate::types::ANY);
    }

    /// `local function name(...) ... end`, for the function value `e`; a
    /// block given after a call goes through `rivet_thread`, as an `on`
    /// block does, named for the function it is given to.
    fn local_function(&mut self, name: &str, e: TExprId) {
        let gives = match self.p.types.get(self.p.expr(e).ty) {
            Ty::Fn(_, r) => *r,
            _ => crate::types::UNIT,
        };
        self.function_giving(name, e, gives);
    }

    fn function_giving(&mut self, name: &str, e: TExprId, gives: crate::types::TypeId) {
        let x = self.p.expr(e);
        let TExprKind::Closure { params, body } = &x.kind else {
            unreachable!("a function value")
        };
        if matches!(self.p.types.get(x.ty), Ty::Block(_)) {
            let word = self.p.blocks.get(&e).map_or("block", String::as_str);
            let word = format!("`{word}`");
            let ps: Vec<String> = params.iter().map(|&l| self.typed_name(l)).collect();
            let started = self.started(&word);
            let native = self.native_head(body, false);
            let close = self.thread_close(body);
            self.name_thread(&word);
            self.line(&format!(
                "local {name} = rivet_thread({started}, {native}function({})",
                ps.join(", ")
            ));
            self.indent += 1;
            self.fn_block(body, &Tail::Discard);
            self.indent -= 1;
            self.line(&close[..close.len() - 1]);
            return;
        }
        let ps: Vec<String> = params.iter().map(|&l| self.typed_name(l)).collect();
        let native = self.native_word(Code::Value(e));
        self.line(&format!("{native}local function {name}({})", ps.join(", ")));
        self.indent += 1;
        self.rebind(e);
        let x = self.p.expr(e);
        let TExprKind::Closure { body, .. } = &x.kind else {
            unreachable!("a function value")
        };
        let outer = std::mem::replace(&mut self.gives, gives);
        let tail = if gives == crate::types::UNIT {
            Tail::Discard
        } else {
            Tail::Return
        };
        self.fn_block(body, &tail);
        self.gives = outer;
        self.indent -= 1;
        self.line("end");
    }

    /// Puts `value` in the local `name`, declaring it first as `declare`,
    /// the name with its Luau type, when given. Values that take statements
    /// are written straight into the local.
    fn bind(&mut self, name: &str, value: TExprId, declare: Option<&str>) {
        let lhs = match declare {
            Some(typed) => format!("local {typed}"),
            None => name.to_string(),
        };
        let x = self.p.expr(value);
        match &x.kind {
            TExprKind::Closure { .. }
                if declare.is_some() && !matches!(self.p.types.get(x.ty), Ty::Block(_)) =>
            {
                self.local_function(name, value)
            }
            TExprKind::NewInstance(class, props) => self.new_instance(&lhs, name, class, props),
            TExprKind::TryCall(c) => {
                let c = *c;
                self.try_call(c, &lhs, name);
            }
            TExprKind::Catch(c) => {
                let c = *c;
                self.catch_call(c, &lhs, name);
            }
            TExprKind::OrElse(a, b) => {
                let (a, b) = (*a, *b);
                self.or_else(&lhs, name, a, b);
            }
            TExprKind::Try(v) => {
                let v = *v;
                let rty = self.p.expr(v).ty;
                self.bind(name, v, declare);
                let test = self.is_err(name, rty);
                self.give_back_if(&test, name);
            }
            TExprKind::Coalesce(a, b) if !self.or_form(value) => {
                let b = *b;
                self.bind(name, *a, declare);
                self.line(&format!("if {name} == nil then"));
                self.indent += 1;
                self.tail(b, &Tail::Assign(name.to_string()));
                self.indent -= 1;
                self.line("end");
            }
            TExprKind::AsClass(v, class) => {
                let optional = self.p.types.is_optional(self.p.expr(*v).ty);
                let class = class.clone();
                self.bind(name, *v, declare);
                let test = class_test_fails(name, &class, optional);
                self.line(&format!("if {test} then"));
                self.indent += 1;
                self.line(&format!("{name} = nil"));
                self.indent -= 1;
                self.line("end");
            }
            TExprKind::If {
                cond,
                bind,
                then,
                els,
            } if self.needs_stmts(value) && self.test_inside(value).is_none() => {
                if declare.is_some() {
                    self.line(&lhs);
                }
                self.if_stmt(
                    *cond,
                    *bind,
                    then,
                    els.as_ref(),
                    &Tail::Assign(name.to_string()),
                );
            }
            TExprKind::Match { scrutinee, arms } => {
                if declare.is_some() {
                    self.line(&lhs);
                }
                self.match_stmt(*scrutinee, arms, &Tail::Assign(name.to_string()));
            }
            _ => {
                let v = self.value(value);
                self.line(&format!("{lhs} = {}", v.text));
            }
        }
    }

    /// `Instance.new`, then each property in the order written, `Parent` last.
    fn new_instance(&mut self, decl: &str, name: &str, class: &str, props: &[(Name, TExprId)]) {
        self.line(&format!("{decl} = Instance.new(\"{class}\")"));
        let saved = self.at;
        let mut parent = None;
        for (i, (prop, v)) in props.iter().enumerate() {
            if prop == "Parent" {
                // Set last, but worked out in its turn where that shows.
                let later = &props[i + 1..];
                let changes = |v: TExprId| crate::effects::may_change(self.p, v);
                let turn = !later.is_empty() && changes(*v)
                    || later.iter().any(|(_, x)| changes(*x)) && !self.stable(*v);
                let held = turn.then(|| {
                    self.at = self.rivet_line(*v);
                    let val = self.value(*v);
                    self.hold(val)
                });
                parent = Some((*v, held));
                continue;
            }
            self.at = self.rivet_line(*v);
            let target = format!("{name}{}", field_access(prop));
            if let TExprKind::Follow(shows, f) = &self.p.expr(*v).kind {
                let (shows, f) = (shows.clone(), *f);
                if let Some(tick) = self.ticks.get(v).cloned()
                    && tick.list <= self.ticks_written
                    && self.ent.is_empty()
                    && self.fuse.is_none()
                {
                    self.tick_row(name, &target, &tick, &shows, *v, f);
                    continue;
                }
                // One that follows the clock runs every frame, and mostly
                // works out what it set last: it tells Roblox only a change.
                let clock = shows
                    .iter()
                    .any(|&i| matches!(self.p.shows[i as usize], ShowKey::Clock));
                let last = clock.then(|| {
                    let last = self.temp();
                    self.line(&format!("local {last}"));
                    last
                });
                let set = self.temp();
                self.setter(&set, f, &target, last.as_deref(), clock);
                let set = self.stays(set, *v, name, prop);
                self.always = self.hidden.any() && !self.hidden.waits(*v);
                // What a parameter was given follows only what its call
                // gave: a value that follows nothing is set once.
                if shows
                    .iter()
                    .any(|&i| matches!(self.p.shows[i as usize], ShowKey::Given(_)))
                {
                    let sets = self.given_sets(&shows);
                    self.line(&format!("rivet_follow_given({name}, {set}, {sets})"));
                    self.always = false;
                    continue;
                }
                let mut args = vec![name.to_string(), set];
                args.extend(shows.iter().map(|&i| self.show_set(i)));
                self.line(&format!("rivet_follow({})", args.join(", ")));
                self.always = false;
                continue;
            }
            if let TExprKind::RowField(fields, f) = &self.p.expr(*v).kind {
                let TExprKind::Closure { params, .. } = &self.p.expr(*f).kind else {
                    unreachable!("a row's field property is a function value")
                };
                let item = self.names[params[0] as usize].clone();
                let of = self.p.locals[params[0] as usize].ty;
                let (fields, f) = (fields.clone(), *f);
                let set = self.temp();
                self.setter(&set, f, &target, None, false);
                let set = match self.gone.reads(self.p, f) {
                    true => {
                        let kept = self.temp();
                        let set = self.stays(set, *v, name, prop);
                        self.line(&format!("local {kept} = {set}"));
                        kept
                    }
                    false => set,
                };
                self.line(&format!("{set}({item})"));
                let row = match &self.row {
                    Some((r, _)) => r.clone(),
                    None => unreachable!("a row's field property is made in its row"),
                };
                for field in fields {
                    let key = self.item_key(of, &field);
                    self.line(&format!("rivet_field({row}, {set}, {key})"));
                }
                continue;
            }
            let val = self.value(*v);
            let val = self.to_roblox(*v, val);
            self.line(&format!("{target} = {}", val.text));
        }
        if let Some((v, held)) = parent {
            self.at = self.rivet_line(v);
            let val = held.unwrap_or_else(|| self.value(v));
            let val = self.to_roblox(v, val);
            self.line(&format!("{name}.Parent = {}", val.text));
            if let Some(made) = self.made_in_owner(v) {
                self.line(&format!("rivet_made({made}, {name})"));
            }
        }
        self.at = saved;
    }

    /// What a property's `set` is given as to what it follows: `set` itself,
    /// or one that leaves the property as it is where the value `v` reads an
    /// entity that is gone.
    fn stays(&self, set: String, v: TExprId, name: &str, prop: &str) -> String {
        if !self.gone.reads(self.p, v) {
            set
        } else if prop == "Text" {
            format!("rivet_stay({set}, {name})")
        } else {
            format!("rivet_stay({set})")
        }
    }

    /// A row's table, when `parent` is the owner of the row being written
    /// and the row names what it makes there.
    fn made_in_owner(&self, parent: TExprId) -> Option<String> {
        match (&self.row, &self.p.expr(parent).kind) {
            (Some((r, Some(owner))), TExprKind::Local(l)) if l == owner => Some(r.clone()),
            _ => None,
        }
    }

    /// What follows the sets of a change runs: one set's by `rivet_show`,
    /// several by `rivet_show_sets`, which runs each function once. With an
    /// item and a field's key, one item's field changed, so kept rows that read it
    /// only in their properties set those again.
    fn show(&mut self, sets: &[String], item: Option<(&str, &str)>) {
        let line = match (sets, item) {
            ([], _) => return,
            ([one], None) => format!("rivet_show({one})"),
            ([one], Some((item, key))) => format!("rivet_show({one}, {item}, {key})"),
            (_, None) => format!("rivet_show_sets(nil, nil, {})", sets.join(", ")),
            (_, Some((item, key))) => {
                format!("rivet_show_sets({item}, {key}, {})", sets.join(", "))
            }
        };
        self.line(&line);
    }

    /// `local function name(...) target = <value> end`, for a property that
    /// follows what it reads: the function value `f` gives the value, and the
    /// function written sets it, so a change runs one function, not two.
    /// With `last`, a local that holds the value set last, the value is
    /// set only when it differs.
    fn setter(
        &mut self,
        name: &str,
        f: TExprId,
        target: &str,
        last: Option<&str>,
        every_frame: bool,
    ) {
        let x = self.p.expr(f);
        let TExprKind::Closure { params, body } = &x.kind else {
            unreachable!("a following property's value is a function value")
        };
        let ps: Vec<String> = params.iter().map(|&l| self.typed_name(l)).collect();
        let native = if every_frame || has_loop(self.p, body) {
            "@native "
        } else {
            ""
        };
        self.line(&format!("{native}local function {name}({})", ps.join(", ")));
        self.indent += 1;
        self.rebind(f);
        let x = self.p.expr(f);
        let TExprKind::Closure { body, .. } = &x.kind else {
            unreachable!("a following property's value is a function value")
        };
        let given = body.tail.map(|t| self.p.expr(t).ty);
        // In a test on Roblox a test player is a table, and Roblox gets the
        // Instance that stands in for it.
        let player = self.play
            && given.is_some_and(|t| {
                let t = self.p.types.strip_optional(t);
                matches!(self.p.types.get(t), Ty::Class(c) if crate::roblox::api().classes[*c as usize].name == "Player")
            });
        if player {
            let t = self.temp();
            self.line(&format!("local {t}"));
            self.fn_block(body, &Tail::Assign(t.clone()));
            self.line(&format!("{target} = rivet_play.real({t})"));
        } else if let Some(last) = last {
            let t = self.temp();
            self.line(&format!("local {t}"));
            self.fn_block(body, &Tail::Assign(t.clone()));
            self.line(&format!("if {t} ~= {last} then"));
            self.indent += 1;
            self.line(&format!("{last} = {t}"));
            self.line(&format!("{target} = {t}"));
            self.indent -= 1;
            self.line("end");
        } else {
            self.fn_block(body, &Tail::Assign(target.to_string()));
        }
        self.indent -= 1;
        self.line("end");
    }

    /// The properties that follow the clock and can be worked out in their
    /// line's loop: each reads, from around it, only the top level's names
    /// declared before its top-level statement, and names that never change
    /// once it is made, which its row keeps. One that reads a `var` of a
    /// function, leaves with `return`, `break` or `continue`, or makes an
    /// Instance stays a function of its own in the clock's set.
    fn plan_ticks(&mut self, body: &Block) {
        let p = self.p;
        let Some(clock) = p.shows.iter().position(|k| matches!(k, ShowKey::Clock)) else {
            return;
        };
        if !self.followed.contains(&(clock as u32)) {
            return;
        }
        let early = named_early(p, body);
        let mut top_locals: HashMap<LocalId, usize> = HashMap::default();
        let mut top_fns: HashMap<FnId, usize> = HashMap::default();
        for (i, s) in body.stmts.iter().enumerate() {
            match s {
                TStmt::Let { local, .. } => {
                    top_locals.insert(*local, i);
                }
                TStmt::Fn { f, .. } => {
                    top_fns.insert(*f, i);
                }
                _ => {}
            }
        }
        let mut sites: Vec<(usize, TExprId, String)> = Vec::new();
        for (i, s) in body.stmts.iter().enumerate() {
            p.each_expr_in_stmt(s, &mut |e| {
                if let TExprKind::NewInstance(_, props) = &p.expr(e).kind {
                    for (prop, v) in props {
                        if let TExprKind::Follow(shows, _) = &p.expr(*v).kind
                            && shows.contains(&(clock as u32))
                        {
                            sites.push((i, *v, prop.to_string()));
                        }
                    }
                }
            });
        }
        for (stmt, v, prop) in sites {
            if self.ticks.contains_key(&v) {
                continue;
            }
            let TExprKind::Follow(shows, f) = &p.expr(v).kind else {
                continue;
            };
            // One that works a name out again, or follows what a parameter
            // was given, stays a function of its own.
            if p.rebinds.contains_key(f)
                || shows
                    .iter()
                    .any(|&i| matches!(p.shows[i as usize], ShowKey::Given(_)))
            {
                continue;
            }
            let f = *f;
            let inner = crate::share::declared_in_expr(p, f);
            let mut caps: Vec<LocalId> = Vec::new();
            let mut fits = true;
            p.each_expr(f, &mut |e| match &p.expr(e).kind {
                TExprKind::Local(l) if inner.contains(l) => {}
                TExprKind::Local(l) => match top_locals.get(l) {
                    Some(&j) => fits &= j < stmt,
                    None => {
                        let local = &p.locals[*l as usize];
                        if local.mutable
                            || self.storage.columns.contains_key(l)
                            || self.storage.items.contains_key(l)
                        {
                            fits = false;
                        } else if !caps.contains(l) {
                            caps.push(*l);
                        }
                    }
                },
                TExprKind::Fn(g) => {
                    fits &= early.contains(g)
                        || self.fn_names[*g as usize].contains('.')
                        || top_fns.get(g).is_some_and(|&j| j < stmt);
                }
                TExprKind::Return(_)
                | TExprKind::Break(_)
                | TExprKind::Continue
                | TExprKind::NewInstance(..) => fits = false,
                _ => {}
            });
            let given = p.expr(v).ty;
            let player = self.play
                && {
                    let t = p.types.strip_optional(given);
                    matches!(p.types.get(t), Ty::Class(c) if crate::roblox::api().classes[*c as usize].name == "Player")
                };
            if !fits || player {
                continue;
            }
            let TExprKind::Follow(follows, _) = &p.expr(v).kind else {
                continue;
            };
            let fields = field_columns(p, f, follows, &mut caps);
            let mut inner: Vec<LocalId> = inner.into_iter().collect();
            inner.sort();
            self.tick_order.push(v);
            self.ticks.insert(
                v,
                Tick {
                    list: self.tick_order.len(),
                    stmt,
                    prop,
                    caps,
                    fields,
                    inner,
                },
            );
        }
    }

    /// Before the top-level statement `stmt`, the loop of each line of it
    /// whose properties follow the clock: each frame, before the clock's set
    /// (`rivet_tick_all`), it works out every row's value and sets it when
    /// it changed.
    fn tick_loops(&mut self, stmt: usize) {
        while let Some(&v) = self.tick_order.get(self.ticks_written) {
            let tick = self.ticks[&v].clone();
            if tick.stmt > stmt {
                return;
            }
            self.ticks_written += 1;
            let TExprKind::Follow(_, f) = &self.p.expr(v).kind else {
                unreachable!("a tick is a following property")
            };
            let TExprKind::Closure { body, .. } = &self.p.expr(*f).kind else {
                unreachable!("a following property's value is a function value")
            };
            let value = body.tail.expect("a following property gives a value");
            let saved = self.at;
            self.at = self.rivet_line(v);
            // One that reads entities goes on after the row of one that is
            // gone.
            let gone = self.gone.reads(self.p, v);
            let list = self.temp();
            self.line(&match gone {
                true => format!(
                    "table.insert(rivet_tick_runs, rivet_tick_over(@native function({list}: {{ {{ any }} }}, from: number)"
                ),
                false => format!(
                    "table.insert(rivet_tick_runs, @native function({list}: {{ {{ any }} }})"
                ),
            });
            self.indent += 1;
            let (insts, lasts, i) = (self.temp(), self.temp(), self.temp());
            let columns: Vec<String> = tick.caps.iter().map(|_| self.temp()).collect();
            let field_columns: Vec<String> = tick.fields.iter().map(|_| self.temp()).collect();
            let mut names = vec![insts.clone(), lasts.clone()];
            let mut reads = vec![format!("{list}[1]"), format!("{list}[2]")];
            for (k, c) in columns.iter().chain(&field_columns).enumerate() {
                names.push(c.clone());
                reads.push(format!("{list}[{}]", k + 4));
            }
            self.line(&format!(
                "local {} = {}",
                names.join(", "),
                reads.join(", ")
            ));
            let from = if gone {
                "from".into()
            } else {
                format!("#{insts}")
            };
            self.line(&format!("for {i} = {from}, 1, -1 do"));
            self.indent += 1;
            if gone {
                self.line(&format!("rivet_tick_at = {i}"));
            }
            // The names it reads and declares get names of their own here:
            // around it they may live in a table of their function's.
            let mut outer: Vec<(LocalId, String, bool)> = Vec::new();
            for &l in tick.caps.iter().chain(&tick.inner) {
                let own = self.temp();
                let name = std::mem::replace(&mut self.names[l as usize], own);
                let spilled = self.spilled.remove(&l);
                outer.push((l, name, spilled));
            }
            for (&l, c) in tick.caps.iter().zip(&columns) {
                let typed = self.typed_name(l);
                self.line(&format!("local {typed} = {c}[{i}]"));
            }
            for ((l, field, read), c) in tick.fields.iter().zip(&field_columns) {
                let own = self.temp();
                match self.luau_type(self.p.expr(*read).ty) {
                    Some(t) => self.line(&format!("local {own}: {t} = {c}[{i}]")),
                    None => self.line(&format!("local {own} = {c}[{i}]")),
                }
                self.tick_fields.insert((*l, field.clone()), own);
            }
            let ent = std::mem::take(&mut self.ent);
            let row = self.row.take();
            let fuse = self.fuse.take();
            self.frames.push(Frame::Function);
            self.tested.push(HashSet::default());
            let t = self.temp();
            self.bind(&t, value, Some(&t));
            self.tested.pop();
            self.frames.pop();
            self.ent = ent;
            self.row = row;
            self.fuse = fuse;
            self.tick_fields.clear();
            for (l, name, spilled) in outer {
                self.names[l as usize] = name;
                if spilled {
                    self.spilled.insert(l);
                }
            }
            self.line(&format!("if {t} ~= {lasts}[{i}] then"));
            self.indent += 1;
            self.line(&format!("{lasts}[{i}] = {t}"));
            self.line(&format!("{insts}[{i}]{} = {t}", field_access(&tick.prop)));
            self.indent -= 1;
            self.line("end");
            self.indent -= 1;
            self.line("end");
            self.indent -= 1;
            self.line(if gone { "end))" } else { "end)" });
            self.at = saved;
        }
    }

    /// A property that follows the clock, made as a row of its line's
    /// columns (`tick_loops`): its value now, set at once; or, with what else
    /// it follows, a function that sets it now and on those changes, and finds
    /// the value it set last through the row's handle.
    fn tick_row(
        &mut self,
        name: &str,
        target: &str,
        tick: &Tick,
        shows: &[u32],
        v: TExprId,
        f: TExprId,
    ) {
        let TExprKind::Closure { body, .. } = &self.p.expr(f).kind else {
            unreachable!("a following property's value is a function value")
        };
        let mut caps: Vec<String> = tick
            .caps
            .iter()
            .map(|&l| self.names[l as usize].clone())
            .collect();
        for &(_, _, read) in &tick.fields {
            caps.push(self.value(read).text);
        }
        let others: Vec<String> = shows
            .iter()
            .filter(|&&i| !matches!(self.p.shows[i as usize], ShowKey::Clock))
            .map(|&i| self.show_set(i))
            .collect();
        if others.is_empty() {
            let value = body.tail.expect("a following property gives a value");
            let t = self.temp();
            if self.gone.reads(self.p, v) {
                self.line(&format!("local {t}"));
                let set = self.temp();
                self.line(&format!("local function {set}()"));
                self.indent += 1;
                self.fn_block(body, &Tail::Assign(t.clone()));
                self.line(&format!("{target} = {t}"));
                self.indent -= 1;
                self.line("end");
                let set = self.stays(set, v, name, &tick.prop);
                self.line(&format!("{set}()"));
            } else {
                self.bind(&t, value, Some(&t));
                self.line(&format!("{target} = {t}"));
            }
            let mut args = vec![format!("rivet_ticks[{}]", tick.list), name.to_string(), t];
            args.extend(caps);
            let row = format!("rivet_tick({})", args.join(", "));
            self.line(&match self.hidden.waits(v) {
                true => format!("rivet_wait_row({row}, {})", tick.list),
                false => row,
            });
            return;
        }
        // What else it follows sets it too, through its row's last value,
        // while the row is there; `rivet_follow` sets it first.
        let mut args = vec![
            format!("rivet_ticks[{}]", tick.list),
            name.to_string(),
            "nil".into(),
        ];
        args.extend(caps);
        let handle = self.temp();
        self.line(&format!("local {handle} = rivet_tick({})", args.join(", ")));
        if self.hidden.waits(v) {
            self.line(&format!("rivet_wait_row({handle}, {})", tick.list));
        }
        let set = self.temp();
        self.line(&format!("local function {set}()"));
        self.indent += 1;
        let (t, at) = (self.temp(), self.temp());
        self.line(&format!("local {t}"));
        self.fn_block(body, &Tail::Assign(t.clone()));
        let last = match self.hidden.any() {
            true => format!("{handle}.list[2][{at}]"),
            false => format!("rivet_ticks[{}][2][{at}]", tick.list),
        };
        self.line(&format!("local {at} = {handle}[1]"));
        self.line(&format!("if {at} ~= nil and {t} ~= {last} then"));
        self.indent += 1;
        self.line(&format!("{last} = {t}"));
        self.line(&format!("{target} = {t}"));
        self.indent -= 1;
        self.line("end");
        self.indent -= 1;
        self.line("end");
        let set = self.stays(set, v, name, &tick.prop);
        self.line(&format!(
            "rivet_follow({name}, {set}, {})",
            others.join(", ")
        ));
    }

    /// A kept row's function, written before its `for`: given the item, the
    /// row's table and, over `enumerate()`, the item's place, it makes the
    /// row. Its name.
    fn row_maker(
        &mut self,
        item: &str,
        place: Option<&str>,
        owner: Option<LocalId>,
        body: &Block,
    ) -> String {
        let make = self.temp();
        let r = self.temp();
        match place {
            Some(at) => self.line(&format!("local function {make}({item}, {r}, {at})")),
            None => self.line(&format!("local function {make}({item}, {r})")),
        }
        self.indent += 1;
        let outer = self.row.replace((r, owner));
        self.fn_block(body, &Tail::Discard);
        self.row = outer;
        self.indent -= 1;
        self.line("end");
        make
    }

    /// `for (key, value) in string.gmatch(line, "(%w+)=(%w*)")`: Luau's own
    /// loop over the matches, each capture straight in its local, with no
    /// list and no table for a match, unless the loop names the match whole.
    fn each_match(&mut self, var: Option<LocalId>, list: TExprId, body: &Block) {
        let row = self.row_each.take();
        let mut over = self.value(list).text;
        let n = match self.p.types.get(self.p.expr(list).ty) {
            Ty::List(t) => match self.p.types.get(*t) {
                Ty::Tuple(ts) => ts.len(),
                _ => 1,
            },
            _ => 1,
        };
        let whole = var.map_or("_".to_string(), |v| self.typed_name(v));
        // A match of several captures as one value, where one is needed.
        let mut held = None;
        let mut rest = None;
        let names = match var {
            Some(v) if n > 1 => match self.parts_taken(v, n, body, 0) {
                Some((parts, k)) if row.is_none() => {
                    rest = Some(Block {
                        stmts: body.stmts[k..].to_vec(),
                        tail: body.tail,
                    });
                    let name = |l: Option<LocalId>| l.map_or("_".into(), |l| self.typed_name(l));
                    parts.into_iter().map(name).collect::<Vec<_>>().join(", ")
                }
                _ => {
                    let names = (0..n).map(|_| self.temp()).collect::<Vec<_>>().join(", ");
                    held = Some(format!("local {whole} = {{ {names} }}"));
                    names
                }
            },
            _ => whole.clone(),
        };
        let body = rest.as_ref().unwrap_or(body);
        // A row kept while its match stays the same.
        if let Some(owner) = row {
            let item = var.map_or("_".to_string(), |v| self.names[v as usize].clone());
            let make = self.row_maker(&whole, None, owner, body);
            self.line(&format!("for {names} in {over} do"));
            self.indent += 1;
            if let Some(held) = held {
                self.line(&held);
            }
            self.line(&format!("rivet_row({item}, {make})"));
            self.indent -= 1;
            self.line("end");
            return;
        }
        let promoted = self.promote(body, &mut [(list, &mut over)]);
        self.line(&format!("for {names} in {over} do"));
        self.indent += 1;
        if let Some(held) = held {
            self.line(&held);
        }
        self.enter_loop(body);
        self.loop_block(body, &Tail::Discard);
        self.leave_loop();
        self.indent -= 1;
        self.line("end");
        self.unpromote(promoted);
    }

    /// Whether a kept row names each Instance it puts in its owner itself
    /// (`rivet_made`), so the owner's children are never read: in the row
    /// the owner is only a `Parent` its own lines set as they run, and every
    /// other `Parent` the row or a function it calls sets is an Instance
    /// made there, or nil; it calls no function value. An Instance Roblox
    /// moves into the owner by itself, as `EquipTool` does, is not the row's.
    fn rows_listed(&self, owner: LocalId, row: &Block) -> bool {
        let p = self.p;
        let mut uses = 0;
        p.each_expr_in_block(row, &mut |e| {
            uses += usize::from(p.expr(e).kind == TExprKind::Local(owner));
        });
        let mut fns: Vec<FnId> = Vec::new();
        if uses != own_parents(p, row, owner) || !parents_made_here(p, row, Some(owner), &mut fns) {
            return false;
        }
        let mut seen: HashSet<FnId> = HashSet::default();
        while let Some(f) = fns.pop() {
            if seen.insert(f) && !parents_made_here(p, &p.fns[f as usize].body, None, &mut fns) {
                return false;
            }
        }
        true
    }

    /// Whether the head of a block made again only when it gives another
    /// answer gives names besides the number of the part, and then whether
    /// one is a table, compared by what it holds.
    fn head_gives(&self, e: TExprId) -> Option<bool> {
        let TExprKind::Remake {
            part: Some(again), ..
        } = self.p.expr(e).kind
        else {
            return None;
        };
        let TExprKind::Again(head) = self.p.expr(again).kind else {
            return None;
        };
        let Ty::Fn(_, gives) = self.p.types.get(self.p.expr(head).ty) else {
            return None;
        };
        match self.p.types.get(*gives) {
            Ty::Tuple(parts) => Some(!parts.iter().all(|&t| self.holds_no_table(t))),
            _ => None,
        }
    }

    /// Whether a kept row's item holds no tables, so one `table.clone`
    /// copies it (`"flat"`); else each table in it is copied (`"deep"`).
    fn flat_row_item(&self, item: TypeId) -> bool {
        let Ty::Struct(s, args) = self.p.types.get(item) else {
            return false;
        };
        args.is_empty()
            && self.p.structs[*s as usize]
                .fields
                .iter()
                .all(|(_, t, _)| self.holds_no_table(*t))
    }

    /// Whether a value of this type is never a table in Luau.
    fn holds_no_table(&self, t: TypeId) -> bool {
        match self.p.types.get(t) {
            Ty::Bool
            | Ty::Int
            | Ty::Number
            | Ty::Moment
            | Ty::String
            | Ty::Rich
            | Ty::Nil
            | Ty::Unit
            | Ty::Buffer
            | Ty::Fn(..)
            | Ty::Class(_)
            | Ty::Tag(_)
            | Ty::Kids(_)
            | Ty::Entity(_)
            | Ty::Data(..)
            | Ty::Enum(_) => true,
            Ty::Optional(t) => self.holds_no_table(*t),
            Ty::OwnEnum(e, args) => args.is_empty() && !self.p.enums[*e as usize].has_data(),
            _ => false,
        }
    }

    /// The type of a list's items.
    fn list_item(&self, list: TExprId) -> Option<crate::types::TypeId> {
        match self.p.types.get(self.p.expr(list).ty) {
            Ty::List(item) => Some(*item),
            _ => None,
        }
    }

    /// Whether a field of a list's items is kept in several slots.
    fn flat_item_field(&self, list: TExprId, field: &str) -> bool {
        let Some(item) = self.list_item(list) else {
            return true;
        };
        match self.p.types.get(item) {
            Ty::Struct(s, _) => self.storage.flat.contains_key(&(*s, field.into())),
            _ => true,
        }
    }

    /// The key a list's item of this type keeps a field under, as a value of
    /// Luau's: `"name"`, or `2` where it is an array.
    fn item_key(&self, item: crate::types::TypeId, field: &str) -> String {
        let place = match self.p.types.get(item) {
            Ty::Struct(s, _) => self.storage.place(*s, field),
            _ => None,
        };
        place.map_or_else(|| format!("\"{field}\""), |i| i.to_string())
    }

    /// Whether a type is `Player` or `Player?`.
    fn is_player(&self, ty: crate::types::TypeId) -> bool {
        let t = self.p.types.strip_optional(ty);
        matches!(self.p.types.get(t), Ty::Class(c) if crate::roblox::api().classes[*c as usize].name == "Player")
    }

    /// A value given to Roblox: in a test on Roblox, a test player is a
    /// table, and Roblox gets the Instance that stands in for it.
    fn to_roblox(&self, e: TExprId, v: Val) -> Val {
        if !self.play {
            return v;
        }
        let t = self.p.types.strip_optional(self.p.expr(e).ty);
        match self.p.types.get(t) {
            Ty::Class(c) if crate::roblox::api().classes[*c as usize].name == "Player" => {
                Val::atom(format!("rivet_play.real({})", v.text))
            }
            _ => v,
        }
    }

    /// An expression on its own line, run for what it does.
    fn expr_stmt(&mut self, e: TExprId, last: bool) {
        let x = self.p.expr(e);
        match &x.kind {
            TExprKind::Return(_) | TExprKind::Break(_) | TExprKind::Continue => {
                self.jump_or_value(e, last);
            }
            TExprKind::If {
                cond,
                bind,
                then,
                els,
            } => self.if_stmt(*cond, *bind, then, els.as_ref(), &Tail::Discard),
            TExprKind::Match { scrutinee, arms } => {
                self.match_stmt(*scrutinee, arms, &Tail::Discard)
            }
            TExprKind::Push(l, v) if let Some(c) = self.columnar(*l) => self.push_columns(c, *v),
            TExprKind::Clear(l) if let Some(c) = self.columnar(*l) => {
                let s = self.storage.columns[&c];
                let list = self.names[c as usize].clone();
                for k in self.storage.keys(self.p, s) {
                    self.line(&format!("table.clear({list}{})", field_access(&k)));
                }
            }
            TExprKind::Retain(l, keep) if let Some(c) = self.columnar(*l) => {
                self.retain_columns(c, *keep)
            }
            TExprKind::Push(l, v) => {
                let vs = self.values(&[*l, *v]);
                self.line(&format!("table.insert({}, {})", vs[0].text, vs[1].text));
            }
            TExprKind::Clear(l) => {
                let v = self.value(*l);
                self.line(&format!("table.clear({})", v.text));
            }
            TExprKind::PlayerReset(sid) => {
                let name = self.struct_names[*sid as usize].clone();
                self.line(&format!("rivet_reset({name})"));
            }
            TExprKind::PlayerLifeReset(sid, record) => {
                let name = self.struct_names[*sid as usize].clone();
                let v = self.value(*record);
                self.line(&format!("{name}.life_reset({})", v.text));
            }
            // A state machine's change, checked where `crate::goes` couldn't
            // prove it goes.
            TExprKind::Builtin(Builtin::Go, args) => {
                if self.p.goes_proven.contains(&e) {
                    return;
                }
                let TExprKind::Number(n) = self.p.expr(args[0]).kind else {
                    unreachable!()
                };
                let table = format!("rivet_goes_{}", self.p.enums[n as usize].name);
                let vs = self.values(&args[1..]);
                let vs: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                self.line(&format!("rivet_go({table}, {})", vs.join(", ")));
            }
            TExprKind::Builtin(Builtin::Went, args) => {
                let TExprKind::Number(n) = self.p.expr(args[0]).kind else {
                    unreachable!()
                };
                if !self.p.lived.contains(&(n as EnumId)) {
                    return;
                }
                let vs = self.values(&args[1..]);
                let vs: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                self.line(&format!("rivet_went({})", vs.join(", ")));
            }
            TExprKind::Retain(l, keep) => self.retain(*l, *keep),
            TExprKind::Pop(l) => {
                let v = self.value(*l);
                self.line(&format!("table.remove({})", v.text));
            }
            TExprKind::Sort(l, before) => {
                if self.may_resize(*l, *before) {
                    self.sort_checked(*l, *before);
                    return;
                }
                let vs = self.values(&[*l, *before]);
                self.line(&format!("rivet_sort({}, {})", vs[0].text, vs[1].text));
            }
            TExprKind::Show(shows) => {
                let here: Vec<String> = shows
                    .iter()
                    .filter(|i| self.followed.contains(i))
                    .map(|&i| self.show_set(i))
                    .collect();
                self.show(&here, None);
            }
            // The item was just set through, so it is there.
            TExprKind::ShowItem(shows, list, index, field) => {
                let here: Vec<String> = shows
                    .iter()
                    .filter(|i| self.followed.contains(i))
                    .map(|&i| self.show_set(i))
                    .collect();
                if !here.is_empty()
                    && self.patch_rows
                    && self.columnar(*list).is_none()
                    && !self.flat_item_field(*list, field)
                {
                    let (field, list, index) = (*field, *list, *index);
                    let l = self.value(list);
                    let i = self.value(index);
                    let item = format!("{}[{}]", l.at_atom(), i.text);
                    let key = match self.list_item(list) {
                        Some(of) => self.item_key(of, &field),
                        None => format!("\"{field}\""),
                    };
                    self.show(&here, Some((&item, &key)));
                } else {
                    self.show(&here, None);
                }
            }
            TExprKind::Dirty(s, record) => {
                // Only the server sends; a client's copy is the server's.
                // Off Roblox, in tests, there is no player to send to.
                if self.side != Side::Client && !self.testing {
                    let name = self.struct_names[*s as usize].clone();
                    match record {
                        Some(r) => {
                            let v = self.value(*r);
                            self.line(&format!("rivet_dirty({name}, {})", v.text));
                        }
                        None => self.line(&format!("rivet_dirty({name})")),
                    }
                }
            }
            TExprKind::Synced(l) => {
                // Only the server sends; a client's copy is the server's.
                // Off Roblox, in tests, there is no client to send to.
                if self.side != Side::Client && !self.testing {
                    let i = self.p.synced.iter().position(|(s, _)| s == l).unwrap() + 1;
                    self.line(&format!("rivet_synced({i})"));
                }
            }
            TExprKind::Remake {
                owner,
                shows,
                body,
                part,
                keyed,
                itself,
                anew,
                fields,
                order,
            } => {
                let (owner, body) = (*owner, *body);
                let TExprKind::Closure { body: b, .. } = &self.p.expr(body).kind else {
                    return;
                };
                // Rows kept by item, unless the list is kept one list per
                // field, whose items are not tables.
                let rows = *keyed
                    && match b.stmts.as_slice() {
                        [
                            TStmt::Each {
                                list,
                                key,
                                var: Some(_),
                                ..
                            },
                        ] if key.is_none() || self.p.walks_list(*list) => {
                            self.columnar(*list).is_none()
                        }
                        [TStmt::Range { var: Some(_), .. }] => true,
                        _ => false,
                    };
                if shows.is_empty() {
                    // Made once: the lines, in a scope of their own.
                    self.line("do");
                    self.indent += 1;
                    self.fn_block(b, &Tail::Discard);
                    self.indent -= 1;
                    self.line("end");
                } else {
                    self.always = self.hidden.any() && !self.hidden.waits(e);
                    let sets: Vec<String> = self.show_args(shows);
                    self.always = false;
                    // A loop that runs every frame has its place told.
                    let clocked = shows.iter().any(|&i| {
                        matches!(self.p.shows[i as usize], ShowKey::Clock | ShowKey::Given(_))
                    });
                    let loops = matches!(
                        b.stmts.as_slice(),
                        [TStmt::Each { .. } | TStmt::Range { .. } | TStmt::While { .. }]
                    );
                    let place = match () {
                        _ if !self.costs => String::new(),
                        _ if clocked && loops => format!("{}, ", self.named_at("`for`", x.span)),
                        _ => "nil, ".to_string(),
                    };
                    let o = self.value(owner);
                    // Each row's own lines name what it puts in the owner,
                    // or the owner's children are read after it is made.
                    let (listed, flat) = match b.stmts.as_slice() {
                        [
                            TStmt::Each {
                                var: Some(v),
                                body: row,
                                ..
                            },
                        ]
                        | [
                            TStmt::Range {
                                var: Some(v),
                                body: row,
                                ..
                            },
                        ] if rows => {
                            let listed = match self.p.expr(owner).kind {
                                TExprKind::Local(l) => self.rows_listed(l, row).then_some(l),
                                _ => None,
                            };
                            (listed, self.flat_row_item(self.p.locals[*v as usize].ty))
                        }
                        _ => (None, false),
                    };
                    self.row_each = rows.then_some(listed);
                    let f = self.value(body);
                    self.row_each = None;
                    if rows {
                        let order = match order {
                            _ if !self.order_rows => String::new(),
                            Some(n) => format!("{}, ", self.value(*n).text),
                            None => "nil, ".to_string(),
                        };
                        // The fields a row sets again by itself; a field kept
                        // in several slots is not one key of the item.
                        let fields: Vec<String> = match b.stmts.as_slice() {
                            [TStmt::Each { list, .. }] => fields
                                .iter()
                                .filter(|f| !self.flat_item_field(*list, f))
                                .map(|f| {
                                    let of = self.list_item(*list);
                                    match of.map(|of| self.item_key(of, f)) {
                                        Some(k) if !k.starts_with('"') => format!("[{k}]"),
                                        _ => field_key(f),
                                    }
                                })
                                .collect(),
                            _ => Vec::new(),
                        };
                        let fields = if !self.patch_rows {
                            String::new()
                        } else if fields.is_empty() {
                            "nil, ".to_string()
                        } else {
                            let named: Vec<String> =
                                fields.iter().map(|f| format!("{f} = true")).collect();
                            format!("{{ {} }}, ", named.join(", "))
                        };
                        let own = match self.own_rows {
                            true => format!("{itself}, "),
                            false => String::new(),
                        };
                        self.line(&format!(
                            "rivet_rows({}, {}, {}, \"{}\", {order}{own}{fields}{place}{})",
                            o.text,
                            f.text,
                            listed.is_some(),
                            match flat {
                                _ if *anew => "anew",
                                true => "flat",
                                false => "deep",
                            },
                            sets.join(", ")
                        ));
                    } else if let Some(again) = part
                        && let TExprKind::Again(head) = self.p.expr(*again).kind
                    {
                        let head = self.value(head);
                        let (part, how) = match self.head_gives(e) {
                            Some(true) if *itself => ("rivet_part_named", "\"both\", "),
                            Some(true) => ("rivet_part_named", "\"holds\", "),
                            Some(false) => ("rivet_part_named", "\"is\", "),
                            None => ("rivet_part", ""),
                        };
                        self.line(&format!(
                            "{part}({}, {}, {}, {how}{})",
                            o.text,
                            head.text,
                            f.text,
                            sets.join(", ")
                        ));
                    } else {
                        // Where a screen reads an entity, whether this does.
                        let keeps = match self.stays_here {
                            true => format!("{}, ", self.gone.reads(self.p, body)),
                            false => String::new(),
                        };
                        self.line(&format!(
                            "rivet_remake({}, {}, {keeps}{place}{})",
                            o.text,
                            f.text,
                            sets.join(", ")
                        ));
                    }
                }
            }
            TExprKind::NewInstance(class, props) => {
                self.line("do");
                self.indent += 1;
                let t = self.temp();
                self.new_instance(&format!("local {t}"), &t, class, props);
                self.indent -= 1;
                self.line("end");
            }
            TExprKind::Coalesce(a, b) => {
                let a = *a;
                let b = *b;
                let v = if self.stable(a) {
                    self.value(a)
                } else {
                    let t = self.temp();
                    let v = self.value(a);
                    self.line(&format!("local {t} = {}", v.text));
                    Val::atom(t)
                };
                self.line(&format!("if {} == nil then", v.at(P_CMP + 1)));
                self.indent += 1;
                self.tail(b, &Tail::Discard);
                self.indent -= 1;
                self.line("end");
            }
            TExprKind::Try(_)
            | TExprKind::TryCall(_)
            | TExprKind::Catch(_)
            | TExprKind::OrElse(..) => {
                self.value(e);
            }
            TExprKind::Remove(m, k) => {
                let vs = self.values(&[*m, *k]);
                self.line(&format!("{}[{}] = nil", vs[0].at_atom(), vs[1].text));
            }
            TExprKind::SetAdd(m, k) => {
                let vs = self.values(&[*m, *k]);
                self.line(&format!("{}[{}] = true", vs[0].at_atom(), vs[1].text));
            }
            TExprKind::Builtin(Builtin::ExpectAll, args) => {
                for each in args.clone() {
                    self.expr_stmt(each, false);
                }
            }
            TExprKind::Builtin(Builtin::Expect, args) => {
                let at = self.place_of(x.span);
                let what = self.expected(x.span);
                let v = self.value(args[0]);
                if self.marked.contains(&e) {
                    self.line("rivet_checked[1] = true");
                }
                match args.get(1) {
                    None => self.line(&format!(
                        "if not {} then rivet_expect({at}, {what}) end",
                        v.at(P_UNARY)
                    )),
                    Some(&was) => {
                        self.line(&format!("if not {} then", v.at(P_UNARY)));
                        self.indent += 1;
                        let was = self.value(was);
                        self.line(&format!(
                            "rivet_expect({at}, {what} .. \"\\n  it was: \" .. {})",
                            was.at(P_CONCAT + 1)
                        ));
                        self.indent -= 1;
                        self.line("end");
                    }
                }
            }
            TExprKind::Builtin(Builtin::ExpectCmp(op), args) => {
                let (op, args) = (*op, args.clone());
                let at = self.place_of(x.span);
                let what = self.expected(x.span);
                let shows: Vec<String> = args
                    .iter()
                    .map(|&a| self.shows_as(self.p.expr(a).ty))
                    .collect();
                let (a, b) = (&shows[0], &shows[1]);
                let results = self.is_result(args[0]) || self.is_result(args[1]);
                let vs = self.values(&args);
                let (l, r) = (self.temp(), self.temp());
                self.line(&format!("local {l}, {r} = {}, {}", vs[0].text, vs[1].text));
                let test = if results {
                    let eq = format!("rivet_result_eq({l}, {r})");
                    if op == BinOp::Eq {
                        eq
                    } else {
                        format!("not {eq}")
                    }
                } else {
                    let (sym, _) = op_info(op);
                    format!("{l} {sym} {r}")
                };
                if self.marked.contains(&e) {
                    self.line("rivet_checked[1] = true");
                }
                self.line(&format!(
                    "if not ({test}) then rivet_expect({at}, {what}, {l}, {r}, \"{a}\", \"{b}\") end"
                ));
            }
            TExprKind::Call(..)
            | TExprKind::Method(..)
            | TExprKind::Static(..)
            | TExprKind::Builtin(..)
            | TExprKind::FireAll(..)
            | TExprKind::SetAttr(..)
            | TExprKind::TagAdd(..)
            | TExprKind::TagRemove(..)
            | TExprKind::EntityAdd(..)
            | TExprKind::EntityRemove(..)
            | TExprKind::ListRemove(..)
            | TExprKind::AssetOf(..)
            | TExprKind::Animate(..)
            | TExprKind::EventWait(..)
            | TExprKind::Play(..) => match &x.kind {
                TExprKind::EntityAdd(s, values) if self.p.grouped.contains(s) => {
                    let values = values.clone();
                    self.ent_add(*s, &values);
                }
                TExprKind::EntityRemove(s, o) if self.p.grouped.contains(s) => {
                    self.ent_remove(e, *o)
                }
                // Its sum is tested even when nothing reads it.
                TExprKind::Call(..)
                    if !self.covered.contains(&e)
                        && whole_fn_call(self.p, &self.facts.whole_fns, e).is_some() =>
                {
                    self.value(e);
                }
                _ => {
                    let v = self.value_raw(e);
                    self.line(&v.text);
                }
            },
            _ => {
                // A value nothing reads: only its effects are kept.
                let mut parts = Vec::new();
                for c in self.p.children(e) {
                    if self.p.has_effects(c) {
                        parts.push(c);
                    }
                }
                for c in parts {
                    self.expr_stmt(c, false);
                }
            }
        }
    }

    /// What runs every frame and where, as Luau text: `` "`for` at map.rivet:170" ``.
    fn named_at(&self, what: &str, span: crate::source::Span) -> String {
        let part = &self.file.parts[self.file.part_at(span.start)];
        let mut out = String::new();
        let line = self.file.line(span.start);
        string(&mut out, &format!("{what} at {}:{line}", part.name));
        out
    }

    /// `"file.rivet:12"`, as Luau text: where an `expect` is.
    fn place_of(&self, span: crate::source::Span) -> String {
        let part = &self.file.parts[self.file.part_at(span.start)];
        let mut out = String::new();
        string(
            &mut out,
            &format!("{}:{}", part.name, self.file.line(span.start)),
        );
        out
    }

    /// An Instance whose property or method `name` is next: where it may be
    /// on a screen that is off, that is worked out first (`hidden`).
    fn looked(&self, object: TExprId, text: String, name: &str) -> String {
        match self.hidden.looks(self.p, object, name) {
            true => format!("rivet_look({text})"),
            false => text,
        }
    }

    /// The Rivet an `expect` is written as, as Luau text, on one line.
    fn source_of(&self, span: crate::source::Span) -> String {
        let text = &self.file.text[span.start as usize..span.end as usize];
        let one: Vec<&str> = text.split_whitespace().collect();
        let mut out = String::new();
        string(&mut out, &one.join(" "));
        out
    }

    /// What a failure names: the `expect` as it is written, or of one side of
    /// `expect(a and b)`, that side, as `expect(b)`.
    fn expected(&self, span: crate::source::Span) -> String {
        let text = &self.file.text[span.start as usize..span.end as usize];
        if text.starts_with("expect(") {
            return self.source_of(span);
        }
        let one: Vec<&str> = text.split_whitespace().collect();
        let mut side = one.join(" ");
        if !around(&side) {
            side = format!("({side})");
        }
        let mut out = String::new();
        string(&mut out, &format!("expect{side}"));
        out
    }

    /// How a failed `expect` shows a value of this type: `e` for a case,
    /// `.Blue`; `s` for a string, in quotes; `v` for a Vector3; else as Luau
    /// prints it.
    /// A Result is `R`, then how its `Ok` and its `Err` show, apart by `|`;
    /// `u` is the nothing an `Ok()` holds.
    fn shows_as(&self, ty: crate::types::TypeId) -> String {
        match self.p.types.get(ty) {
            // A case shows by its name: `e` and the names, apart by `,`.
            Ty::OwnEnum(e, _) => {
                let names: Vec<&str> = self.p.enums[*e as usize]
                    .cases
                    .iter()
                    .map(|c| c.name.as_str())
                    .collect();
                format!("e{}", names.join(","))
            }
            Ty::String | Ty::Rich => "s".into(),
            Ty::Data(..) => "v".into(),
            Ty::Unit => "u".into(),
            Ty::Optional(t) => self.shows_as(*t),
            Ty::Result(t, e) => format!("R{}|{}", self.shows_as(*t), self.shows_as(*e)),
            _ => String::new(),
        }
    }

    fn is_result(&self, e: TExprId) -> bool {
        matches!(self.p.types.get(self.p.expr(e).ty), Ty::Result(..))
    }

    /// The Luau type written on a local of this Rivet type. Luau's compiler
    /// keeps it beside the bytecode, and native code reads it: a local it
    /// knows holds a number, a vector or a table needs no test of its type at
    /// each use, which makes a loop over columns about four times faster
    /// native (decisions.md, 2026-12-14). The interpreter ignores it, and a
    /// wrong one is only slower, never different. None where no Luau type
    /// helps: functions, Instances, Roblox enums, Results.
    fn luau_type(&self, ty: crate::types::TypeId) -> Option<String> {
        Some(match self.p.types.get(ty) {
            Ty::Int | Ty::Number | Ty::Moment => "number".into(),
            Ty::Bool => "boolean".into(),
            Ty::String | Ty::Rich => "string".into(),
            Ty::Buffer => "buffer".into(),
            Ty::Data(d, _) => {
                let data = &crate::roblox::api().datatypes[*d as usize];
                let name = &data.name;
                // Roblox's Vector3 is Luau's vector, the one name both sides know.
                if data.package {
                    // A package's table: its name is a value in the Luau, not a type.
                    "{any}".into()
                } else if name == "Vector3" {
                    "vector".into()
                } else {
                    name.clone()
                }
            }
            Ty::List(_) | Ty::Map(..) | Ty::Set(_) => "{any}".into(),
            Ty::Struct(s, _) if self.p.structs[*s as usize].tag.is_none() => "{any}".into(),
            Ty::OwnEnum(e, _) => {
                if self.p.enums[*e as usize].has_data() {
                    "{any}".into()
                } else {
                    "number".into()
                }
            }
            Ty::Optional(t) => format!("{}?", self.luau_type(*t)?),
            _ => return None,
        })
    }

    /// The Luau type of a column of a struct's field: `{number}`,
    /// `{vector}`, or `{any}` where a column may hold `false` for `nil`, a
    /// flat field's slot, or a value Luau has no name for.
    fn column_type(&self, s: StructId, key: &str) -> String {
        let def = &self.p.structs[s as usize];
        match def.fields.iter().find(|(n, _, _)| n == key) {
            Some((_, ty, _)) => match self.luau_type(*ty) {
                Some(t) if !t.ends_with('?') && !t.starts_with('{') => format!("{{{t}}}"),
                _ => "{any}".into(),
            },
            None => "{any}".into(),
        }
    }

    /// The function of Luau's vector library that does what a Vector3's
    /// method does, with the same result for every value tried on Roblox
    /// (bench/vector-twins), if it has one.
    fn vector_twin(&self, o: TExprId, method: &str) -> Option<&'static str> {
        if !self.p.types.is_vector3(self.p.expr(o).ty) {
            return None;
        }
        VECTOR_TWINS
            .iter()
            .find(|(m, _)| *m == method)
            .map(|(_, f)| *f)
    }

    /// `@native ` before a function that `Native` keeps, else nothing. The
    /// next line written begins with it.
    fn native_word(&mut self, code: Code) -> &'static str {
        if !self.native.keeps(code) {
            return "";
        }
        let line = self.map.lines.len() as u32 + 1;
        self.natives.push((line, Kept::Code(code)));
        NATIVE
    }

    /// `@native ` before a handler's, timer's or thread's function that has a
    /// loop of its own or runs every frame, else nothing (`crate::native`).
    fn native_head(&self, body: &Block, every_frame: bool) -> &'static str {
        if every_frame || has_loop(self.p, body) {
            "@native "
        } else {
            ""
        }
    }

    /// A local's name as it is declared: with its Luau type, where one
    /// helps native code. A place in a list kept one list per field is a
    /// number.
    fn typed_name(&self, l: LocalId) -> String {
        let name = &self.names[l as usize];
        if self.storage.items.contains_key(&l) {
            return format!("{name}: number");
        }
        match self.luau_type(self.p.locals[l as usize].ty) {
            Some(t) if !name.contains('.') => format!("{name}: {t}"),
            _ => name.clone(),
        }
    }

    /// Whether a value of this type can be a Luau table, so that an `Err`
    /// is told from it by its mark and not by its type alone.
    fn table_like(&self, ty: crate::types::TypeId) -> bool {
        match self.p.types.get(ty) {
            Ty::Optional(t) => self.table_like(*t),
            Ty::OwnEnum(e, _) => self.p.enums[*e as usize].has_data(),
            Ty::Struct(..)
            | Ty::List(_)
            | Ty::Map(..)
            | Ty::Set(_)
            | Ty::Tuple(_)
            | Ty::Any
            | Ty::Error
            | Ty::Param(_) => true,
            Ty::Result(t, _) => self.table_like(*t),
            _ => false,
        }
    }

    /// The test that a held Result is an `Err`, as Luau text that an `and`
    /// can hold.
    fn is_err(&self, v: &str, rty: crate::types::TypeId) -> String {
        let ok = match self.p.types.get(rty) {
            Ty::Result(t, _) => *t,
            _ => rty,
        };
        if self.table_like(ok) {
            format!("type({v}) == \"table\" and {v}[1] == rivet_err")
        } else {
            format!("type({v}) == \"table\"")
        }
    }

    /// `try` before a Roblox call: the call in `pcall`, its value into
    /// `name` (declared by `lhs`), its values in a tuple's table, and back
    /// with `Err(message)` when Roblox stops it.
    fn try_call(&mut self, c: TExprId, lhs: &str, name: &str) {
        let call = self.pcall_of(c);
        let ok = self.temp();
        if let Ty::Tuple(ts) = self.p.types.get(self.p.expr(c).ty) {
            let count = ts.len();
            let parts: Vec<String> = (0..count).map(|_| self.temp()).collect();
            self.line(&format!("local {ok}, {} = pcall({call})", parts.join(", ")));
            self.give_back_if(
                &format!("not {ok}"),
                &format!("{{rivet_err, tostring({})}}", parts[0]),
            );
            self.line(&format!("{lhs} = {{{}}}", parts.join(", ")));
            return;
        }
        let names = if lhs.starts_with("local ") {
            format!("local {ok}, {name}")
        } else {
            self.line(&format!("local {ok}"));
            format!("{ok}, {name}")
        };
        self.line(&format!("{names} = pcall({call})"));
        self.give_back_if(
            &format!("not {ok}"),
            &format!("{{rivet_err, tostring({name})}}"),
        );
    }

    /// `catch call` into `name`, declared by `lhs`: the call's value, its
    /// values in a tuple's table, or `{rivet_err, message}`.
    fn catch_call(&mut self, c: TExprId, lhs: &str, name: &str) {
        let call = self.pcall_of(c);
        let ok = self.temp();
        let count = match self.p.types.get(self.p.expr(c).ty) {
            Ty::Tuple(ts) => ts.len(),
            _ => 1,
        };
        if count == 1 {
            let names = if lhs.starts_with("local ") {
                format!("local {ok}, {name}")
            } else {
                self.line(&format!("local {ok}"));
                format!("{ok}, {name}")
            };
            self.line(&format!("{names} = pcall({call})"));
            self.line(&format!(
                "if not {ok} then {name} = {{rivet_err, tostring({name})}} end"
            ));
        } else {
            let parts: Vec<String> = (0..count).map(|_| self.temp()).collect();
            self.line(&format!("local {ok}, {} = pcall({call})", parts.join(", ")));
            self.line(&format!(
                "{lhs} = if {ok} then {{{}}} else {{rivet_err, tostring({})}}",
                parts.join(", "),
                parts[0]
            ));
        }
    }

    /// A Roblox call, `try`'s or `catch`'s, as the values of a `pcall`: the
    /// function, then what it is given.
    fn pcall_of(&mut self, mut c: TExprId) -> String {
        while let TExprKind::Await(i) = self.p.expr(c).kind {
            c = i;
        }
        let (f, args) = match &self.p.expr(c).kind {
            TExprKind::Method(o, m, args) => {
                let (o, m, args) = (*o, m.clone(), args.clone());
                let ov = self.value(o);
                let ov = if args.iter().any(|&a| self.needs_stmts(a)) || !self.stable(o) {
                    let t = self.temp();
                    self.line(&format!("local {t} = {}", ov.text));
                    t
                } else {
                    ov.at_atom()
                };
                let vs = self.values(&args);
                let mut all = vec![ov.clone()];
                all.extend(vs.into_iter().map(|v| v.text));
                (format!("{ov}.{m}"), all)
            }
            TExprKind::Static(path, args) => {
                let (path, args) = (path.clone(), args.clone());
                let vs = self.values(&args);
                (path, vs.into_iter().map(|v| v.text).collect())
            }
            _ => unreachable!("the checker lets `try` and `catch` before a Roblox call only"),
        };
        let mut call = vec![f];
        call.extend(args);
        call.join(", ")
    }

    /// `result ?? b` into `name`, declared by `lhs`: the `Ok`'s value, or `b`.
    fn or_else(&mut self, lhs: &str, name: &str, a: TExprId, b: TExprId) {
        let rty = self.p.expr(a).ty;
        let v = self.value(a);
        self.line(&format!("{lhs} = {}", v.text));
        let test = self.is_err(name, rty);
        self.line(&format!("if {test} then"));
        self.indent += 1;
        self.tail(b, &Tail::Assign(name.to_string()));
        self.indent -= 1;
        self.line("end");
    }

    /// `return`, `break` or `continue`. Luau wants each last in its block,
    /// so one that is not gets a `do ... end` of its own.
    fn jump_or_value(&mut self, e: TExprId, last: bool) {
        // A `return` of a list's function, written into the loop over the
        // list: what it says of this item, then the next one.
        if self.walk.is_some()
            && let TExprKind::Return(Some(v)) = self.p.expr(e).kind
        {
            if !last {
                self.line("do");
                self.indent += 1;
            }
            let left = self.item_said(v);
            let end = self.walk.as_ref().is_some_and(|w| w.end == Some(e));
            if !left && !end {
                self.line("continue");
            }
            if !last {
                self.indent -= 1;
                self.line("end");
            }
            return;
        }
        let kind = self.p.expr(e).kind.clone();
        let to_loop = matches!(kind, TExprKind::Break(_) | TExprKind::Continue);
        let done = self.leaving(to_loop);
        // The turns of the things in groups it leaves end first.
        let ends = self.ent_jump_lines(&kind);
        let mut before = Vec::new();
        let text = match &kind {
            TExprKind::Return(None) => "return".to_string(),
            // A value given back is worked out before what is deferred runs
            // and before the things' turns end.
            TExprKind::Return(Some(v))
                if (done.is_some() || !ends.is_empty()) && !self.constant(*v) =>
            {
                let v = *v;
                let x = self.value(v);
                let r = self.temp();
                before.push(format!("local {r} = {}", x.text));
                self.returned_held(&r, v)
            }
            TExprKind::Return(Some(v))
                if self.gives_parts(*v)
                    && matches!(
                        self.p.expr(*v).kind,
                        TExprKind::If { .. } | TExprKind::Match { .. }
                    ) =>
            {
                self.tail(*v, &Tail::Return);
                return;
            }
            TExprKind::Return(Some(v)) => {
                let v = self.returned(*v);
                format!("return {v}")
            }
            TExprKind::Break(None) => "break".to_string(),
            TExprKind::Break(Some(flag)) => {
                before.push(format!("{} = true", self.names[*flag as usize]));
                "break".to_string()
            }
            TExprKind::Continue => "continue".to_string(),
            _ => {
                // Something that never gives a value, such as `x ?? return`.
                self.expr_stmt(e, last);
                return;
            }
        };
        if let Some(d) = done {
            before.push(format!("rivet_done({d})"));
        }
        before.extend(ends);
        if before.is_empty() {
            if last {
                self.line(&text);
            } else {
                self.line(&format!("do {text} end"));
            }
            return;
        }
        if !last {
            self.line("do");
            self.indent += 1;
        }
        for l in &before {
            self.line(l);
        }
        self.line(&text);
        if !last {
            self.indent -= 1;
            self.line("end");
        }
    }

    /// `if test then return value end`, for `try`: what is deferred runs
    /// first, with `value` held so it can't change.
    fn give_back_if(&mut self, test: &str, value: &str) {
        match self.leaving(false) {
            None => self.line(&format!("if {test} then return {value} end")),
            Some(d) => {
                self.line(&format!("if {test} then"));
                self.indent += 1;
                // A Rivet name could be changed by what is deferred; a
                // local of the writer's own, or a new table, cannot.
                let own = value.starts_with('{')
                    || value
                        .strip_prefix('_')
                        .is_some_and(|n| !n.is_empty() && n.bytes().all(|b| b.is_ascii_digit()));
                if own {
                    self.line(&format!("rivet_done({d})"));
                    self.line(&format!("return {value}"));
                } else {
                    let r = self.temp();
                    self.line(&format!("local {r} = {value}"));
                    self.line(&format!("rivet_done({d})"));
                    self.line(&format!("return {r}"));
                }
                self.indent -= 1;
                self.line("end");
            }
        }
    }

    /// Whether `e` is a value written out, which nothing can change.
    fn constant(&self, e: TExprId) -> bool {
        matches!(
            self.p.expr(e).kind,
            TExprKind::Number(_) | TExprKind::String(_) | TExprKind::Bool(_) | TExprKind::Nil
        )
    }

    fn if_stmt(
        &mut self,
        cond: TExprId,
        bind: Option<LocalId>,
        then: &Block,
        els: Option<&Block>,
        tail: &Tail,
    ) {
        if self.known_if(cond, bind, then, els, tail) {
            return;
        }
        if let Some(l) = bind
            && !self.hides.contains(&l)
            && let Some(skip) = self.parts_if(l, cond, then)
        {
            let rest = Block {
                stmts: then.stmts[skip..].to_vec(),
                tail: then.tail,
            };
            self.if_rest(&rest, els, tail);
            return;
        }
        match bind {
            Some(l) => {
                // The name holds the value before it is tested for nil. One
                // that would hide another there is made inside: the value
                // waits in a temporary.
                let name = self.names[l as usize].clone();
                let inside = self.hides.contains(&l);
                let held = if inside { self.temp() } else { name.clone() };
                let typed = |n: &str| match self.luau_type(self.p.expr(cond).ty) {
                    Some(t) if !n.contains('.') => format!("{n}: {t}"),
                    _ => n.to_string(),
                };
                let (typed_name, typed_held) = (typed(&name), typed(&held));
                // A column that holds `false` for `nil` is tested as it is.
                if let TExprKind::Field(o, f) = &self.p.expr(cond).kind
                    && self.false_column(*o, f)
                {
                    let ov = self.value(*o).at_atom();
                    let read = self.field_at(*o, &ov, f);
                    self.line(&format!("local {typed_held} = {read}"));
                    self.line(&format!("if {held} then"));
                } else {
                    if inside {
                        let v = self.value(cond);
                        self.line(&format!("local {typed_held} = {}", v.text));
                    } else {
                        self.let_as(l, cond, typed_name.clone());
                    }
                    self.line(&format!("if {held} ~= nil then"));
                }
                if inside {
                    self.indent += 1;
                    self.line(&format!("local {typed_name} = {held}"));
                    self.indent -= 1;
                }
            }
            None => {
                if let (Tail::Item, Some(other)) = (tail, els)
                    && self.counts_none(then)
                {
                    let test = match self.p.expr(cond).kind {
                        TExprKind::Not(inner) => self.value(inner).text,
                        _ => format!("not {}", self.value(cond).at(P_UNARY + 1)),
                    };
                    self.line(&format!("if {test} then"));
                    self.if_rest(other, None, tail);
                    return;
                }
                let c = match self.abs_test(cond) {
                    Some(c) => c,
                    None => self.value(cond).text,
                };
                self.line(&format!("if {c} then"));
            }
        }
        let els = els.filter(|b| !(matches!(tail, Tail::Item) && self.counts_none(b)));
        self.if_rest(then, els, tail);
    }

    /// Whether a list's place was tested already where this runs: a list
    /// that never gets shorter, or one of a group that grows together, at
    /// an index that never changes ([`crate::lists`]).
    fn tested_place(&self, l: TExprId, i: TExprId) -> bool {
        crate::lists::place(self.p, &self.facts.lengths.steady, l, i)
            .is_some_and(|k| self.tested.iter().any(|f| f.contains(&k)))
            || self.within(l, i)
    }

    /// Whether `list[i]` is a place a list of constant length always has:
    /// `ROUNDS[t]` in `for t in 1..64`, with `ROUNDS` 64 long.
    fn within(&self, l: TExprId, i: TExprId) -> bool {
        let TExprKind::Local(l) = self.p.expr(l).kind else {
            return false;
        };
        let Some(&n) = self.facts.lengths.fixed.get(&l) else {
            return false;
        };
        self.facts
            .ranges
            .bounds(i)
            .is_some_and(|b| b.lo >= 1.0 && b.hi <= n as f64)
    }

    /// `math.abs(x) > 500` as `-500 > x or x > 500`, with `x` held in a
    /// local first: two compares cost less than the call, interpreted (the
    /// swarm's step 1.27 to 1.14 ms), and a little more native (0.24 to
    /// 0.26). Only a compare with a number written
    /// out, and only as an `if`'s whole test, where a line may go before it.
    /// The same for NaN, which every compare calls false.
    fn abs_test(&mut self, cond: TExprId) -> Option<String> {
        let TExprKind::Binary(op, a, b) = &self.p.expr(cond).kind else {
            return None;
        };
        let abs_of = |e: TExprId| match &self.p.expr(e).kind {
            TExprKind::Static(path, args) if path == "math.abs" && args.len() == 1 => Some(args[0]),
            _ => None,
        };
        let limit = |e: TExprId| match self.p.expr(e).kind {
            TExprKind::Number(n) if n.is_finite() => Some(n),
            _ => None,
        };
        // As `abs(x) op c`.
        let (x, op, c) = match (abs_of(*a), limit(*b), abs_of(*b), limit(*a)) {
            (Some(x), Some(c), _, _) => (x, *op, c),
            (_, _, Some(x), Some(c)) => (
                x,
                match op {
                    BinOp::Lt => BinOp::Gt,
                    BinOp::Le => BinOp::Ge,
                    BinOp::Gt => BinOp::Lt,
                    BinOp::Ge => BinOp::Le,
                    other => *other,
                },
                c,
            ),
            _ => return None,
        };
        // The low side first: native code runs it faster that way (the
        // swarm's step 0.268 to 0.256 ms), interpreted the same.
        let (cmp, join) = match op {
            BinOp::Gt => (">", "or"),
            BinOp::Ge => (">=", "or"),
            BinOp::Lt => ("<", "and"),
            BinOp::Le => ("<=", "and"),
            _ => return None,
        };
        let v = self.value(x);
        let t = if is_plain_text(&v.text) {
            v.text
        } else {
            let t = self.temp();
            self.line(&format!("local {t}: number = {}", v.text));
            t
        };
        Some(format!(
            "{} {cmp} {t} {join} {t} {cmp} {}",
            number(-c),
            number(c)
        ))
    }

    fn if_rest(&mut self, then: &Block, els: Option<&Block>, tail: &Tail) {
        self.indent += 1;
        self.block(then, tail);
        self.indent -= 1;
        match els {
            None => self.line("end"),
            Some(b) => {
                // `else if` becomes `elseif` when the condition needs nothing first.
                if b.stmts.is_empty()
                    && let Some(t) = b.tail
                    && let TExprKind::If {
                        cond,
                        bind: None,
                        then: then2,
                        els: els2,
                    } = &self.p.expr(t).kind
                    && !self.needs_stmts(*cond)
                    && self.known(*cond).is_none()
                {
                    let c = self.value(*cond);
                    self.line(&format!("elseif {} then", c.text));
                    self.if_rest(then2, els2.as_ref(), tail);
                    return;
                }
                self.line("else");
                self.indent += 1;
                self.block(b, tail);
                self.indent -= 1;
                self.line("end");
            }
        }
    }

    // ---- match, and lists ----

    /// `match`: an `if` chain on the case. A case's values are read from its
    /// table when the arm runs; a guard reads them in place. A guard that
    /// needs lines of its own is worked out only once the pattern fits.
    fn match_stmt(&mut self, scrutinee: TExprId, arms: &[Arm], tail: &Tail) {
        let sty = self.p.expr(scrutinee).ty;
        // `if let Down(until) = doing` asks a value that may be missing, which
        // is no case.
        let maybe = self.p.types.is_optional(sty);
        let en = match self.p.types.get(self.p.types.strip_optional(sty)) {
            Ty::OwnEnum(e, _) => Some(*e),
            _ => None,
        };
        let data = en.is_some_and(|e| self.p.enums[e as usize].has_data());
        let cases = arms
            .iter()
            .any(|a| a.pats.iter().any(|p| matches!(p, Pattern::Case(..))));
        // A field that keeps its case in the struct's own fields is read in
        // place: the case, then each value an arm uses when it runs, unless
        // a guard could change the field.
        let flat = match &self.p.expr(scrutinee).kind {
            TExprKind::Field(o, f) if crate::storage::matched_in_parts(self.p, arms) => {
                self.flat(*o, *f).map(|slots| (*o, *f, slots))
            }
            _ => None,
        };
        // One case asked for, and the rest: its name is read where it is
        // asked, not held for arms that don't come.
        let once = matches!(arms, [one, rest]
            if matches!(one.pats.as_slice(), [Pattern::Case(..)])
                && one.guard.is_none_or(|g| !self.needs_stmts(g))
                && matches!(rest.pats.as_slice(), [Pattern::Any])
                && rest.guard.is_none());
        let result = matches!(self.p.types.get(sty), Ty::Result(..)).then_some(sty);
        let (sv, tag, reads) = if result.is_some() {
            let v = self.value(scrutinee);
            let sv = self.held(scrutinee, v);
            (sv.clone(), sv, Vec::new())
        } else if let Some((o, f, slots)) = flat {
            let v = self.value(o);
            let ov = self.held(o, v);
            let mut tag = self.field_at(o, &ov, &f);
            if !once {
                let t = self.temp();
                self.line(&format!("local {t} = {tag}"));
                tag = t;
            }
            let reads: Vec<String> = slots.iter().map(|k| self.field_at(o, &ov, k)).collect();
            (tag.clone(), tag, reads)
        } else {
            let v = self.value(scrutinee);
            let sv = self.held(scrutinee, v);
            let most = en.map_or(0, |e| {
                self.p.enums[e as usize]
                    .cases
                    .iter()
                    .map(|c| c.fields.len())
                    .max()
                    .unwrap_or(0)
            });
            let reads: Vec<String> = (0..most).map(|k| format!("{sv}[{}]", k + 2)).collect();
            let tag = if data && cases {
                let read = match (maybe, once) {
                    (false, _) => format!("{sv}[1]"),
                    (true, true) => format!("{sv} ~= nil and {sv}[1]"),
                    (true, false) => format!("{sv} and {sv}[1]"),
                };
                if once {
                    read
                } else {
                    let t = self.temp();
                    self.line(&format!("local {t} = {read}"));
                    t
                }
            } else {
                sv.clone()
            };
            (sv, tag, reads)
        };
        // An unguarded last arm takes what is left, since the checker found
        // every case handled.
        let total = matches!(
            self.p.types.get(sty),
            Ty::OwnEnum(..) | Ty::Bool | Ty::Result(..)
        );
        // Each `if` chain still open, and whether it sits in an `else` of the
        // one before.
        let mut levels: Vec<bool> = Vec::new();
        let mut chain = false;
        let n = arms.len();
        // Past `ARMS` arms, the chain goes on in another after it, which runs
        // when none of the arms before fit: Luau reads no deeper.
        let rest = (n > ARMS).then(|| {
            let t = self.temp();
            self.line(&format!("local {t} = false"));
            t
        });
        let mut run = 0;
        let mut in_rest = false;
        for (i, arm) in arms.iter().enumerate() {
            // A Result's `Ok` is the value itself, and its `Err` holds the
            // error second.
            let reads = match (result, arm.pats.as_slice()) {
                (Some(_), [Pattern::Case(0, _)]) => vec![sv.clone()],
                (Some(_), [Pattern::Case(_, _)]) => vec![format!("{sv}[2]")],
                _ => reads.clone(),
            };
            let reads = &reads;
            let any = arm.pats.iter().any(|p| matches!(p, Pattern::Any));
            // A guard that tests only cases named among the case's values
            // holds for the last arm, as the checker found them covered.
            let covers = arm.guard.is_none() || arm.within.as_ref().is_some_and(|w| !w.guarded);
            if (arm.guard.is_none() && any) || (covers && i + 1 == n && total) {
                let nothing = arm.body.stmts.is_empty() && arm.body.tail.is_none();
                if chain && nothing && !matches!(tail, Tail::Return) {
                    break;
                }
                if chain {
                    self.line("else");
                } else {
                    self.line("do");
                    levels.push(false);
                }
                self.indent += 1;
                self.arm_body(arm, reads, tail);
                self.indent -= 1;
                break;
            }
            if let Some(r) = &rest
                && chain
                && run >= ARMS
            {
                self.line("else");
                self.indent += 1;
                self.line(&format!("{r} = true"));
                self.indent -= 1;
                while let Some(nested) = levels.pop() {
                    self.line("end");
                    if nested {
                        self.indent -= 1;
                    }
                }
                if in_rest {
                    self.indent -= 1;
                    self.line("end");
                }
                self.line(&format!("if {r} then"));
                self.indent += 1;
                self.line(&format!("{r} = false"));
                in_rest = true;
                chain = false;
                run = 0;
            }
            run += 1;
            let pat = (!any).then(|| self.pat_cond(&arm.pats, &sv, &tag, en, result));
            let simple = arm.guard.is_none_or(|g| !self.needs_stmts(g));
            if simple {
                let g = arm.guard.map(|g| self.guard_text(arm, g, reads));
                let cond = match (pat, g) {
                    (Some(p), Some(g)) => format!("{} and {}", p.at(P_AND), g.at(P_AND + 1)),
                    (Some(p), None) => p.text,
                    (None, Some(g)) => g.text,
                    (None, None) => "true".into(),
                };
                if chain {
                    self.line(&format!("elseif {cond} then"));
                } else {
                    self.line(&format!("if {cond} then"));
                    levels.push(false);
                    chain = true;
                }
                self.indent += 1;
                self.arm_body(arm, reads, tail);
                self.indent -= 1;
            } else {
                let nested = chain;
                if chain {
                    self.line("else");
                    self.indent += 1;
                }
                let g = self.temp();
                self.line(&format!("local {g} = false"));
                if let Some(p) = &pat {
                    self.line(&format!("if {} then", p.text));
                    self.indent += 1;
                }
                self.declare_binds(arm, reads, None);
                let gv = self.value(arm.guard.unwrap());
                self.line(&format!("{g} = {}", gv.text));
                if pat.is_some() {
                    self.indent -= 1;
                    self.line("end");
                }
                self.line(&format!("if {g} then"));
                levels.push(nested);
                chain = true;
                self.indent += 1;
                self.arm_body(arm, reads, tail);
                self.indent -= 1;
            }
        }
        while let Some(nested) = levels.pop() {
            self.line("end");
            if nested {
                self.indent -= 1;
            }
        }
        if in_rest {
            self.indent -= 1;
            self.line("end");
        }
    }

    /// The test that an arm's patterns fit.
    fn pat_cond(
        &mut self,
        pats: &[Pattern],
        sv: &str,
        tag: &str,
        en: Option<EnumId>,
        result: Option<crate::types::TypeId>,
    ) -> Val {
        let mut parts = Vec::new();
        for p in pats {
            match p {
                Pattern::Case(c, _) if let Some(rty) = result => {
                    let err = self.is_err(sv, rty);
                    parts.push(match (*c, err.contains(" and ")) {
                        (0, true) => format!("not ({err})"),
                        (0, false) => format!("type({sv}) ~= \"table\""),
                        _ => err,
                    });
                }
                Pattern::Case(c, _) => {
                    let def = &self.p.enums[en.unwrap() as usize];
                    if def.has_data() {
                        let name = &def.cases[*c as usize].name;
                        parts.push(format!("{tag} == \"{name}\""));
                    } else {
                        parts.push(format!("{tag} == {c}"));
                    }
                }
                Pattern::Value(v) => {
                    let val = self.value(*v);
                    parts.push(format!("{sv} == {}", val.at(P_CMP + 1)));
                }
                Pattern::Any => {}
            }
        }
        Val {
            prec: if parts.len() > 1 { P_OR } else { P_CMP },
            text: parts.join(" or "),
        }
    }

    /// The names an arm's pattern gives a case's values, as reads of its
    /// table. With a block, only the ones the block reads.
    fn arm_names(
        &self,
        arm: &Arm,
        slots: &[String],
        reads: Option<&Block>,
    ) -> Vec<(LocalId, String)> {
        let mut out = Vec::new();
        if let [Pattern::Case(_, binds)] = arm.pats.as_slice() {
            for (k, b) in binds.iter().enumerate() {
                if let Some(l) = b {
                    let used = match reads {
                        None => true,
                        Some(block) => {
                            let mut found = false;
                            self.p.each_expr_in_block(block, &mut |e| {
                                if self.p.expr(e).kind == TExprKind::Local(*l) {
                                    found = true;
                                }
                            });
                            found
                        }
                    };
                    if used {
                        out.push((*l, slots[k].clone()));
                    }
                }
            }
        }
        out
    }

    fn declare_binds(&mut self, arm: &Arm, slots: &[String], reads: Option<&Block>) {
        let binds = self.arm_names(arm, slots, reads);
        if binds.is_empty() {
            return;
        }
        let names: Vec<String> = binds
            .iter()
            .map(|(l, _)| self.names[*l as usize].clone())
            .collect();
        let values: Vec<String> = binds.into_iter().map(|(_, v)| v).collect();
        self.line(&format!(
            "local {} = {}",
            names.join(", "),
            values.join(", ")
        ));
    }

    fn arm_body(&mut self, arm: &Arm, slots: &[String], tail: &Tail) {
        self.declare_binds(arm, slots, Some(&arm.body));
        self.block(&arm.body, tail);
    }

    /// A guard with no lines of its own, reading the case's values in place.
    fn guard_text(&mut self, arm: &Arm, g: TExprId, slots: &[String]) -> Val {
        let binds = self.arm_names(arm, slots, None);
        let saved: Vec<(LocalId, String)> = binds
            .iter()
            .map(|(l, read)| {
                (
                    *l,
                    std::mem::replace(&mut self.names[*l as usize], read.clone()),
                )
            })
            .collect();
        let v = self.value(g);
        for (l, name) in saved {
            self.names[l as usize] = name;
        }
        v
    }

    /// What a function written in place gives, in the line `text` makes
    /// with it: a line of the function's, which a stop in it names.
    fn written_there(&mut self, body: TExprId, text: impl FnOnce(&str) -> String) {
        let outer = self.at;
        self.at = self.rivet_line(body);
        let v = self.value(body);
        self.line(&text(&v.text));
        self.at = outer;
    }

    /// `list.retain(keep)`: the kept values move down in order, and the
    /// places left over are cleared. A function written in place is written
    /// into the loop (`walked`).
    fn retain(&mut self, list: TExprId, keep: TExprId) {
        // What its function pushes into the list stays, after those kept;
        // one that takes items out of it stops.
        let pushes = self.may_resize(list, keep);
        let inline = self
            .walked(keep)
            .map(|(param, body)| (param, body.clone()))
            .filter(|(_, body)| {
                let short = |t| !self.needs_stmts(t);
                !pushes || body.stmts.is_empty() && body.tail.is_some_and(short)
            });
        self.line("do");
        self.indent += 1;
        let lv = self.value(list);
        let mut l = self.held(list, lv);
        // `names.retain(|names| ...)`: the loop reads the list by its name,
        // which the item would hide, or a name of the function's.
        if let Some((param, body)) = &inline
            && (self.names[*param as usize] == l || self.hides(body, &l))
        {
            let whole = self.temp();
            self.line(&format!("local {whole} = {l}"));
            l = whole;
        }
        let f = match inline {
            Some(_) => String::new(),
            None => {
                let kv = self.value(keep);
                self.held(keep, kv)
            }
        };
        let n = self.temp();
        let i = self.temp();
        self.line(&format!("local {n} = 0"));
        let mut last = format!("#{l}");
        if pushes {
            last = self.temp();
            self.line(&format!("local {last} = #{l}"));
        }
        let whole = format!("if #{l} < {last} then rivet_taken(\"retain\") end");
        self.line(&format!("for {i} = 1, {last} do"));
        self.indent += 1;
        match inline {
            Some((param, body)) => {
                let item = self.own_item(param, &body);
                self.line(&format!("local {item} = {l}[{i}]"));
                if pushes {
                    let slot = self.handle_slot(param, &[], body.tail, false);
                    let k = self.temp();
                    self.written_there(body.tail.unwrap(), |c| format!("local {k} = {c}"));
                    self.line(&whole);
                    self.line(&format!("if {k} then"));
                    self.indent += 1;
                    self.line(&format!("{n} += 1"));
                    self.line(&format!("{l}[{n}] = {item}"));
                    self.indent -= 1;
                    self.line("end");
                    if slot {
                        self.drop_handle(param);
                    }
                } else {
                    let walk = ListWalk {
                        which: ListFn::Filter,
                        out: l.clone(),
                        end: last_said(&body),
                        put: vec![format!("{l}[{n}] = {item}")],
                        item,
                        more: n.clone(),
                        numbers: false,
                        place: i.clone(),
                    };
                    self.walk_item(param, &body, walk);
                }
            }
            None => {
                let v = self.temp();
                self.line(&format!("local {v} = {l}[{i}]"));
                if pushes {
                    let k = self.temp();
                    self.line(&format!("local {k} = {f}({v})"));
                    self.line(&whole);
                    self.line(&format!("if {k} then"));
                } else {
                    self.line(&format!("if {f}({v}) then"));
                }
                self.indent += 1;
                self.line(&format!("{n} += 1"));
                self.line(&format!("{l}[{n}] = {v}"));
                self.indent -= 1;
                self.line("end");
            }
        }
        self.indent -= 1;
        self.line("end");
        if pushes {
            self.line(&format!("for {i} = {last} + 1, #{l} do"));
            self.indent += 1;
            self.line(&format!("{n} += 1"));
            self.line(&format!("{l}[{n}] = {l}[{i}]"));
            self.indent -= 1;
            self.line("end");
        }
        self.line(&format!("for {i} = #{l}, {n} + 1, -1 do"));
        self.indent += 1;
        self.line(&format!("{l}[{i}] = nil"));
        self.indent -= 1;
        self.line("end");
        self.indent -= 1;
        self.line("end");
    }

    /// Whether a name declared in a function's body, written into a loop,
    /// hides `name` of the Luau around it.
    fn hides(&self, body: &Block, name: &str) -> bool {
        let mut own = HashSet::default();
        crate::share::declared_in_block(self.p, body, &mut own);
        own.iter().any(|&l| self.names[l as usize] == name)
    }

    /// The Luau name of the item in a loop that a list's function is written
    /// into: its parameter's, unless a name in the body hides that one,
    /// `|man| { let man = man.next ... }`.
    fn own_item(&mut self, param: LocalId, body: &Block) -> String {
        let name = self.names[param as usize].clone();
        if name != "_" && self.hides(body, &name) {
            self.temp()
        } else {
            name
        }
    }

    /// The body of a list's function, written into the loop over the list.
    fn walk_item(&mut self, param: LocalId, body: &Block, walk: ListWalk) {
        let name = self.names[param as usize].clone();
        if walk.item != name {
            let typed = self.typed_name(param);
            self.line(&format!("local {typed} = {}", walk.item));
        }
        let slot = self.handle_slot(param, &body.stmts, body.tail, false);
        let long = !body.stmts.is_empty() || body.tail.is_some_and(|t| self.needs_stmts(t));
        if long {
            // What was worked out before the loop may change in it.
            self.kept.clear();
        }
        let outer = self.walk.replace(walk);
        match body.tail {
            Some(t) if !long => {
                self.item_said(t);
            }
            _ => self.loop_block(body, &Tail::Item),
        }
        self.walk = outer;
        if slot {
            self.drop_handle(param);
        }
        if long {
            self.kept.clear();
        }
    }

    /// Whether the function a list's `retain` or `sort` is given may push
    /// into that list, or take items out of it.
    fn may_resize(&self, list: TExprId, f: TExprId) -> bool {
        let ty = self.p.types.strip_optional(self.p.expr(list).ty);
        // Most ask one thing of the item, which needs no look at what the
        // whole program changes.
        let asks = matches!(self.p.expr(f).kind, TExprKind::Closure { .. })
            && !crate::effects::may_change(self.p, f);
        !asks && self.analysis().given(self.p, f).resizes(ty)
    }

    /// `list.sort(before)` whose function may take items out of the list,
    /// which stops.
    fn sort_checked(&mut self, list: TExprId, before: TExprId) {
        let vs = self.values(&[list, before]);
        let mut it = vs.into_iter();
        let (lv, fv) = (it.next().unwrap(), it.next().unwrap());
        let l = self.held(list, lv);
        let f = self.held(before, fv);
        let n = self.temp();
        self.line(&format!("local {n} = #{l}"));
        self.line(&format!(
            "rivet_sort({l}, function(a: any, b: any): boolean"
        ));
        self.indent += 1;
        self.line(&format!("local first = {f}(a, b)"));
        self.line(&format!("if #{l} < {n} then rivet_taken(\"sort\") end"));
        self.line("return first");
        self.indent -= 1;
        self.line("end)");
    }

    /// The parameter and the body of a list's function that is written into
    /// the loop over the list, where a `return` goes on to the next item: one
    /// written in place, with no `return` inside a loop of its own and
    /// nothing else that leaves a function.
    fn walked(&self, f: TExprId) -> Option<(LocalId, &'_ Block)> {
        let TExprKind::Closure { params, body } = &self.p.expr(f).kind else {
            return None;
        };
        let &[param] = params.as_slice() else {
            return None;
        };
        if body.stmts.is_empty() && body.tail.is_some_and(|t| !self.needs_stmts(t)) {
            return Some((param, body));
        }
        if self.debug.is_some() || self.p.rebinds.contains_key(&f) {
            return None;
        }
        let mut fits = true;
        let leaves = |b: &Block| {
            let mut found = false;
            self.p.each_expr_in_block(b, &mut |e| {
                found |= matches!(self.p.expr(e).kind, TExprKind::Return(_));
            });
            found
        };
        walk_own(self.p, body, &mut |s| match s {
            TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
                fits &= !leaves(body);
            }
            TStmt::Defer { .. } => fits = false,
            _ => {}
        });
        self.p.each_expr_in_block(body, &mut |e| {
            fits &= !matches!(
                self.p.expr(e).kind,
                TExprKind::Try(_)
                    | TExprKind::TryCall(_)
                    | TExprKind::Catch(_)
                    | TExprKind::Return(None)
            );
        });
        fits.then_some((param, body))
    }

    /// Whether a branch of `least`'s function only says that an item doesn't
    /// count: `if man.down { nil } else { man.far }`.
    fn counts_none(&self, b: &Block) -> bool {
        let least = |w: &ListWalk| w.which == ListFn::Least;
        self.walk.as_ref().is_some_and(least)
            && b.stmts.is_empty()
            && b.tail
                .is_some_and(|t| matches!(self.p.expr(t).kind, TExprKind::Nil))
    }

    /// What `v`, which a list's function gives for an item, does in the loop
    /// over the list, and whether it left the loop for good.
    fn item_said(&mut self, v: TExprId) -> bool {
        // `|man| if man.down { nil } else { man.far }`: the loop's own `if`.
        if let TExprKind::If {
            cond,
            bind: None,
            then,
            els: Some(els),
        } = &self.p.expr(v).kind
            && (self.counts_none(then) || self.counts_none(els))
        {
            self.if_stmt(*cond, None, then, Some(els), &Tail::Item);
            return false;
        }
        let Some(w) = self.walk.clone() else {
            unreachable!("a list's function is being written into its loop")
        };
        let ty = self.p.expr(v).ty;
        let said = match self.p.expr(v).kind {
            TExprKind::Bool(b) => Some(b),
            _ => None,
        };
        // `least` leaves out an item that gives nil.
        let skipped = w.which == ListFn::Least && matches!(self.p.expr(v).kind, TExprKind::Nil);
        let mut left = false;
        if !skipped {
            // A stop in it names its own line, not the call's. A `return` in
            // the middle of it, `x.tag ?? return false`, is this item's too.
            let outer = self.at;
            self.at = self.rivet_line(v);
            let c = self.value(v);
            left = self.item_lines(&w, c, said, self.p.types.is_optional(ty));
            self.at = outer;
        }
        left
    }

    fn item_lines(&mut self, w: &ListWalk, c: Val, said: Option<bool>, maybe: bool) -> bool {
        let (out, item) = (&w.out, &w.item);
        // What a test that holds does, and whether the loop is over then.
        let (lines, stops): (Vec<String>, bool) = match w.which {
            ListFn::Find => (vec![format!("{out} = {item}")], true),
            ListFn::Any => (vec![format!("{out} = true")], true),
            ListFn::All => (vec![format!("{out} = false")], true),
            ListFn::Count => (vec![format!("{out} += 1")], false),
            ListFn::Filter => {
                let mut lines = vec![format!("{} += 1", w.more)];
                lines.extend(w.put.iter().cloned());
                (lines, false)
            }
            ListFn::Map => {
                self.line(&format!("{out}[{}] = {}", w.place, c.text));
                return false;
            }
            ListFn::Last => return false,
            ListFn::Least => {
                let v = if is_plain_text(&c.text) {
                    c.text
                } else {
                    self.hold(c).text
                };
                let at = &w.more;
                let there = match (w.numbers, maybe) {
                    (true, true) => format!("{v} ~= nil and {v} < {at}"),
                    (true, false) => format!("{v} < {at}"),
                    (false, true) => format!("{v} ~= nil and ({at} == nil or {v} < {at})"),
                    (false, false) => format!("{at} == nil or {v} < {at}"),
                };
                self.line(&format!("if {there} then"));
                self.indent += 1;
                self.line(&format!("{out}, {at} = {item}, {v}"));
                self.indent -= 1;
                self.line("end");
                return false;
            }
        };
        let when = w.which != ListFn::All;
        if said.is_some_and(|b| b != when) {
            return false;
        }
        if said.is_none() {
            let test = if when {
                c.text
            } else {
                format!("not {}", c.at(P_UNARY + 1))
            };
            self.line(&format!("if {test} then"));
            self.indent += 1;
        }
        for l in &lines {
            self.line(l);
        }
        if stops {
            self.line("break");
        }
        if said.is_none() {
            self.indent -= 1;
            self.line("end");
        }
        stops && said.is_some()
    }

    /// `list.find(test)`, `list.any(test)`, `list.least(f)` and the others: a
    /// loop over the list into a local, which is the value. A function
    /// written in place is written into the loop (`walked`).
    fn list_fn(&mut self, which: ListFn, list: TExprId, f: TExprId) -> Val {
        let walked = self.walked(f).map(|(param, body)| (param, body.clone()));
        let lv = self.value(list);
        let l = self.held(list, lv);
        // `list.first()` and `list.last()`, whose test always holds.
        if let Some((_, body)) = &walked
            && body.stmts.is_empty()
            && body
                .tail
                .is_some_and(|t| matches!(self.p.expr(t).kind, TExprKind::Bool(true)))
        {
            match which {
                ListFn::Find => return Val::atom(format!("{l}[1]")),
                ListFn::Last => return Val::atom(format!("{l}[#{l}]")),
                _ => {}
            }
        }
        let call = match walked {
            Some(_) => String::new(),
            None => {
                let fv = self.value(f);
                self.held(f, fv)
            }
        };
        // What the function gives: whether it may be nil, and is a number.
        let (maybe, numbers) = match self.p.types.get(self.p.expr(f).ty) {
            Ty::Fn(_, r) => {
                let t = &self.p.types;
                let of = t.base(t.strip_optional(*r));
                (t.is_optional(*r), !matches!(t.get(of), Ty::String))
            }
            _ => (true, false),
        };
        let out = self.temp();
        let start = match which {
            ListFn::Find | ListFn::Last | ListFn::Least => "nil".to_string(),
            ListFn::Filter => "{}".to_string(),
            ListFn::Map => format!("table.create(#{l})"),
            ListFn::Any => "false".to_string(),
            ListFn::All => "true".to_string(),
            ListFn::Count => "0".to_string(),
        };
        self.line(&format!("local {out} = {start}"));
        let more = match which {
            ListFn::Filter | ListFn::Least => {
                let n = self.temp();
                let from = match which {
                    ListFn::Filter => "0",
                    _ if numbers => "math.huge",
                    _ => "nil",
                };
                self.line(&format!("local {n} = {from}"));
                n
            }
            _ => String::new(),
        };
        let place = match which {
            ListFn::Map => self.temp(),
            _ => "_".to_string(),
        };
        let (head, item) = match &walked {
            Some((param, body)) => {
                let item = self.own_item(*param, body);
                if item == self.names[*param as usize] {
                    (self.typed_name(*param), item)
                } else {
                    (item.clone(), item)
                }
            }
            None => {
                let t = self.temp();
                (t.clone(), t)
            }
        };
        self.line(&format!("for {place}, {head} in {l} do"));
        self.indent += 1;
        let walk = ListWalk {
            which,
            out: out.clone(),
            put: vec![format!("{out}[{more}] = {item}")],
            item: item.clone(),
            more,
            numbers,
            place,
            end: walked.as_ref().and_then(|(_, b)| last_said(b)),
        };
        match walked {
            Some((param, body)) => {
                self.walk_item(param, &body, walk);
            }
            None => {
                self.item_lines(&walk, Val::atom(format!("{call}({item})")), None, maybe);
            }
        }
        self.indent -= 1;
        self.line("end");
        Val::atom(out)
    }

    // ---- Expressions ----

    /// Writes `e` as a Luau expression, writing first any statements it needs.
    /// `let (a, b) = f()`, which the checker makes a `let` of the tuple and
    /// one `let` for each part, written `local a, b = f()` when nothing else
    /// reads the tuple. Gives how many `let`s after the first it wrote.
    /// `if let (a, b) = f()` where `f` gives Luau's several values or one
    /// `nil`, and the first part is never `nil`: the parts straight into
    /// locals, `local a, b = f()`, then `if a ~= nil then`, with no table
    /// made. Writes both lines and gives how many of the block's first
    /// lines took the parts, or writes nothing.
    fn parts_if(&mut self, whole: LocalId, cond: TExprId, then: &Block) -> Option<usize> {
        if self.p.locals[whole as usize].made != Made::Parts || !is_call(self.p, cond) {
            return None;
        }
        let ts = match self.p.types.get(self.p.expr(unawaited(self.p, cond)).ty) {
            Ty::Optional(t) => match self.p.types.get(*t) {
                Ty::Tuple(ts) => ts.clone(),
                _ => return None,
            },
            _ => return None,
        };
        if self.p.types.is_optional(ts[0]) {
            return None;
        }
        let (parts, k) = self.parts_taken(whole, ts.len(), then, 0)?;
        let first = match parts[0] {
            Some(l) => self.names[l as usize].clone(),
            None => self.temp(),
        };
        let names: Vec<String> = parts
            .iter()
            .enumerate()
            .map(|(i, l)| match l {
                // Each part is `nil` when the tuple isn't there, so each is typed optional.
                Some(l) => match self.typed_name(*l).split_once(": ") {
                    Some((name, ty)) if ty.ends_with('?') => format!("{name}: {ty}"),
                    Some((name, ty)) if ty.chars().all(|c| c.is_alphanumeric() || c == '_') => {
                        format!("{name}: {ty}?")
                    }
                    Some((name, ty)) => format!("{name}: ({ty})?"),
                    None => self.names[*l as usize].clone(),
                },
                None if i == 0 => first.clone(),
                None => "_".to_string(),
            })
            .collect();
        let v = self.value_raw(cond).text;
        self.line(&format!("local {} = {v}", names.join(", ")));
        self.line(&format!("if {first} ~= nil then"));
        Some(k)
    }

    /// Whether a name is a Luau local of its own.
    fn plain_local(&self, l: LocalId) -> bool {
        !self.spilled.contains(&l) && !self.storage.columns.contains_key(&l)
    }

    /// The names that the `let`s of `b` from its statement `from` on give the
    /// `n` parts of the tuple in `whole`, and how many `let`s those are, when
    /// nothing else in `b` reads the tuple: it needs no table then.
    fn parts_taken(
        &self,
        whole: LocalId,
        n: usize,
        b: &Block,
        from: usize,
    ) -> Option<(Vec<Option<LocalId>>, usize)> {
        let is_whole =
            |e: TExprId| matches!(self.p.expr(e).kind, TExprKind::Local(l) if l == whole);
        let mut parts: Vec<Option<LocalId>> = vec![None; n];
        let mut k = 0;
        for s in &b.stmts[from..] {
            let TStmt::Let { local, value, .. } = s else {
                break;
            };
            let TExprKind::TupleGet(t, at) = self.p.expr(*value).kind else {
                break;
            };
            if !is_whole(t) {
                break;
            }
            parts[at as usize] = Some(*local);
            k += 1;
        }
        let mut reads = 0;
        self.p
            .each_expr_in_block(b, &mut |e| reads += usize::from(is_whole(e)));
        let plain = parts.iter().flatten().all(|&l| self.plain_local(l));
        (reads == k && plain).then_some((parts, k))
    }

    fn parts_let(&mut self, b: &Block, i: usize) -> Option<usize> {
        let TStmt::Let {
            local: whole,
            value,
            span,
        } = &b.stmts[i]
        else {
            return None;
        };
        if self.p.locals[*whole as usize].made != Made::Parts {
            return None;
        }
        let arity = match self.p.types.get(self.p.locals[*whole as usize].ty) {
            Ty::Tuple(ts) => ts.len(),
            _ => return None,
        };
        if !self.plain_local(*whole) {
            return None;
        }
        let (parts, k) = self.parts_taken(*whole, arity, b, i + 1)?;
        self.at = self.file.text_line(span.start);
        let mut names: Vec<String> = parts
            .iter()
            .map(|l| l.map_or("_".to_string(), |l| self.typed_name(l)))
            .collect();
        // `let (a, b) = f() ?? return`, and `f()!`: the first part says whether
        // there are any.
        if let TExprKind::Coalesce(from, other) = self.p.expr(*value).kind
            && (self.p.expr(other).ty == NEVER || self.stops(other))
            && self.first_tells(from)
        {
            let first = match parts[0] {
                Some(l) => self.names[l as usize].clone(),
                None => {
                    names[0] = self.temp();
                    names[0].clone()
                }
            };
            let v = self.value_raw(from).text;
            self.line(&format!("local {} = {v}", names.join(", ")));
            self.line(&format!("if {first} == nil then"));
            self.indent += 1;
            self.tail(other, &Tail::Discard);
            self.indent -= 1;
            self.line("end");
            return Some(k);
        }
        let v = self.spread(*value, arity);
        self.line(&format!("local {} = {v}", names.join(", ")));
        Some(k)
    }

    /// A value, as one Luau value: a call that gives a tuple gives several,
    /// so they go into a table; one that gives an optional tuple gives
    /// several or one `nil`, and `rivet_tuple` tells them apart.
    fn value(&mut self, e: TExprId) -> Val {
        if let Some(name) = self.given.get(&e) {
            return Val::atom(name.clone());
        }
        let before = self.lines;
        // A block inside it writes lines of its own; what follows is the
        // statement's again.
        let line = self.at;
        let v = self.value_as_it_comes(e);
        self.at = line;
        if self.lines != before && !self.needs_stmts(e) {
            self.surprises.insert(e);
        }
        v
    }

    fn value_as_it_comes(&mut self, e: TExprId) -> Val {
        if self.is_many(e) {
            let v = self.value_raw(e);
            return Val::atom(format!("{{{}}}", v.text));
        }
        if let Some(k) = self.optional_tuple(self.p.expr(unawaited(self.p, e)).ty)
            && is_call(self.p, e)
        {
            let v = self.value_raw(e);
            return Val::atom(format!("rivet_tuple({k}, {})", v.text));
        }
        self.value_raw(e)
    }

    /// Whether `e` is a call whose tuple comes as several Luau values. A
    /// type parameter never stands for a tuple, so its type says.
    fn is_many(&self, e: TExprId) -> bool {
        let ty = self.p.expr(unawaited(self.p, e)).ty;
        matches!(self.p.types.get(ty), Ty::Tuple(_)) && is_call(self.p, e)
    }

    /// How many values `(A, B)?` holds, for an optional tuple's type.
    fn optional_tuple(&self, ty: crate::types::TypeId) -> Option<usize> {
        optional_tuple(self.p, ty)
    }

    /// A tuple's `n` values, as a list Luau gives back or puts in several
    /// locals: `a, b`, or a call's own. An `any` that holds a tuple holds
    /// its table.
    fn spread(&mut self, e: TExprId, n: usize) -> String {
        if self.is_many(e) {
            return self.value_raw(e).text;
        }
        if let TExprKind::Tuple(items) = &self.p.expr(e).kind {
            let items = items.clone();
            let vs = self.values(&items);
            return vs
                .into_iter()
                .map(|v| v.text)
                .collect::<Vec<_>>()
                .join(", ");
        }
        let v = self.value(e);
        let t = if v.prec == P_ATOM && !v.text.contains('(') {
            v.text
        } else {
            let t = self.temp();
            self.line(&format!("local {t} = {}", v.text));
            t
        };
        (1..=n)
            .map(|i| format!("{t}[{i}]"))
            .collect::<Vec<_>>()
            .join(", ")
    }

    /// The type a value given back is written by: its own, where the function
    /// gives Luau's several values, and the function's for an `any`. Where it
    /// gives one value, never a tuple.
    fn given_back(&self, e: TExprId) -> crate::types::TypeId {
        let own = self.p.expr(e).ty;
        if !gives_many(self.p, self.gives) {
            crate::types::ANY
        } else if own == crate::types::ANY {
            self.gives
        } else {
            own
        }
    }

    /// Whether a value given back goes as Luau's several values, so that an `if`
    /// is better as two `return`s: as one value it would make a table.
    fn gives_parts(&self, e: TExprId) -> bool {
        gives_many(self.p, self.given_back(e))
    }

    /// Whether the first of Luau's several values says if a call gave them or
    /// one `nil`: a call that gives `(A, B)?`, where an `A` is never `nil`.
    fn first_tells(&self, e: TExprId) -> bool {
        let ty = self
            .p
            .types
            .strip_optional(self.p.expr(unawaited(self.p, e)).ty);
        is_call(self.p, e)
            && self
                .optional_tuple(self.p.expr(unawaited(self.p, e)).ty)
                .is_some()
            && matches!(self.p.types.get(ty), Ty::Tuple(ts) if crate::storage::never_nil(self.p, ts[0]))
    }

    /// What a function gives back, after `return`: a tuple as its values,
    /// and an optional one as its values or one `nil`.
    fn returned(&mut self, e: TExprId) -> String {
        let own = self.p.expr(e).ty;
        let ty = self.given_back(e);
        if let Ty::Tuple(ts) = self.p.types.get(ty) {
            return self.spread(e, ts.len());
        }
        if let Some(k) = self.optional_tuple(ty) {
            // A call's values, or its one nil, go through as they come; one
            // that gives an `any` gives a table.
            if is_call(self.p, e) && own != crate::types::ANY {
                return self.value_raw(e).text;
            }
            let v = self.value(e);
            if v.text == "nil" {
                return v.text;
            }
            let t = if v.prec == P_ATOM && !v.text.contains('(') {
                v.text
            } else {
                let t = self.temp();
                self.line(&format!("local {t} = {}", v.text));
                t
            };
            self.line(&format!("if {t} == nil then return nil end"));
            return parts_of(&t, k);
        }
        self.value(e).text
    }

    /// A held value given back after what is deferred runs, `return` and
    /// all: a tuple's from the table it is held in.
    fn returned_held(&self, r: &str, e: TExprId) -> String {
        let ty = self.given_back(e);
        match self.p.types.get(ty) {
            Ty::Tuple(ts) => format!("return {}", parts_of(r, ts.len())),
            _ if self.optional_tuple(ty).is_some() => format!(
                "if {r} == nil then return nil end return {}",
                parts_of(r, self.optional_tuple(ty).unwrap())
            ),
            _ => format!("return {r}"),
        }
    }

    /// `a op b`, from the values of `a` and `b`; `e` is the operation.
    fn binary_val(&mut self, e: TExprId, op: BinOp, b: TExprId, va: Val, mut vb: Val) -> Val {
        let (sym, prec) = op_info(op);
        if checked_division(self.p, e) {
            // An int is whole: `//` or `%` by 0 stops, naming the line.
            // A divisor read twice for free is tested in place.
            vb = if self.stable(b) {
                let b = vb.at(P_CMP + 1);
                Val::atom(format!(
                    "(if {b} == 0 then rivet_nonzero(0, \"{sym}\") else {b})"
                ))
            } else {
                Val::atom(format!("rivet_nonzero({}, \"{sym}\")", vb.text))
            };
        }
        // Left-associative, but for `..` and `^`, which Luau reads from
        // the right: then the left side needs the parentheses.
        let (la, lb) = match op {
            BinOp::Pow => (prec + 1, prec),
            // Joining strings gives the same text either way round.
            BinOp::Join => (prec, prec),
            _ => (prec, prec + 1),
        };
        Val {
            text: format!("{} {sym} {}", va.at(la), vb.at(lb)),
            prec,
        }
    }

    /// A chain of more than `PIECE` terms (`chain_family`): its first term,
    /// then each step's operation, operator and term, in order.
    fn long_chain(&self, e: TExprId) -> Option<Chain> {
        let TExprKind::Binary(op, _, _) = self.p.expr(e).kind else {
            return None;
        };
        let family = chain_family(op)?;
        let mut steps = Vec::new();
        let mut at = e;
        while let TExprKind::Binary(op, a, b) = self.p.expr(at).kind
            && chain_family(op) == Some(family)
        {
            steps.push((at, op, b));
            at = a;
        }
        if steps.len() < PIECE {
            return None;
        }
        steps.reverse();
        Some((at, steps))
    }

    /// A long chain built in a local, `PIECE` terms at a time, so Luau never
    /// holds more than that many at once:
    ///
    /// ```text
    /// local _1 = v0 + v1 + ... + v31
    /// _1 = _1 + v32 + ... + v63
    /// ```
    fn chain_in_pieces(&mut self, first: TExprId, steps: Vec<(TExprId, BinOp, TExprId)>) -> Val {
        let mut terms = vec![first];
        terms.extend(steps.iter().map(|&(_, _, t)| t));
        let acc = self.temp();
        let mut at = 0;
        loop {
            let end = (at + PIECE).min(terms.len());
            let mut vs = self.values(&terms[at..end]).into_iter();
            let mut v = if at == 0 {
                vs.next().unwrap()
            } else {
                Val::atom(acc.clone())
            };
            let from = if at == 0 { 1 } else { at };
            for (k, vb) in (from..end).zip(vs) {
                let (node, op, b) = steps[k - 1];
                v = self.binary_val(node, op, b, v, vb);
            }
            if end == terms.len() {
                return v;
            }
            let local_ = if at == 0 { "local " } else { "" };
            self.line(&format!("{local_}{acc} = {}", v.text));
            at = end;
        }
    }

    /// A string with more than `PIECE` values in it, joined in a local from
    /// strings of `PIECE` values each.
    /// `print` or `warn` of a string with values, on Roblox: a structured
    /// line, `rivet_logs:Warn(template, values)` (`runtime::LOGS`). The
    /// template is the string with each value's text as written between its
    /// braces, and a brace of the string's own doubled; a string or a number
    /// goes in as it is, which Roblox writes as Luau does, and anything else
    /// as its text. A key written twice is one value when it reads the
    /// same and has no effect; otherwise the second is numbered.
    fn log_line(&mut self, e: TExprId) -> Val {
        let (warn, pieces, keys) = logged(self.p, e).unwrap();
        let es: Vec<TExprId> = pieces
            .iter()
            .filter_map(|x| match x {
                Piece::Value(v) => Some(*v),
                Piece::Text(_) => None,
            })
            .collect();
        // Between two readings of one name, another value may change it.
        let quiet = !es.iter().any(|&v| crate::effects::may_change(self.p, v));
        let mut template = String::new();
        let mut taken: Vec<(String, String)> = Vec::new();
        let mut values = Vec::new();
        let mut vs = self.values(&es).into_iter();
        let mut at = 0;
        for x in pieces {
            match x {
                Piece::Text(t) => {
                    template.push_str(&t.replace('{', "{{").replace('}', "}}"));
                }
                Piece::Value(v) => {
                    let text = vs.next().unwrap();
                    let value = match self.p.types.get(self.p.expr(*v).ty) {
                        Ty::String | Ty::Rich | Ty::Int | Ty::Number | Ty::Moment => text.text,
                        _ => format!("tostring({})", text.text),
                    };
                    let mut key = keys[at].clone();
                    at += 1;
                    let mut n = 1;
                    while let Some((_, was)) = taken.iter().find(|(k, _)| *k == key) {
                        if *was == value && quiet && self.rereadable(*v) {
                            break;
                        }
                        n += 1;
                        key = format!("{} #{n}", keys[at - 1]);
                    }
                    template.push('{');
                    template.push_str(&key);
                    template.push('}');
                    if taken.iter().any(|(k, _)| *k == key) {
                        continue;
                    }
                    taken.push((key.clone(), value.clone()));
                    let mut name = String::new();
                    if is_luau_name(&key) {
                        name.push_str(&key);
                    } else {
                        name.push('[');
                        string(&mut name, &key);
                        name.push(']');
                    }
                    values.push(format!("{name} = {value}"));
                }
            }
        }
        let mut quoted = String::new();
        string(&mut quoted, &template);
        Val::atom(format!(
            "rivet_logs:{}({quoted}, {{ {} }})",
            if warn { "Warn" } else { "Output" },
            values.join(", ")
        ))
    }

    fn interp_in_pieces(&mut self, pieces: &[Piece]) -> Val {
        let mut groups: Vec<Vec<&Piece>> = vec![Vec::new()];
        let mut count = 0;
        for p in pieces {
            if matches!(p, Piece::Value(_)) {
                if count == PIECE {
                    groups.push(Vec::new());
                    count = 0;
                }
                count += 1;
            }
            groups.last_mut().unwrap().push(p);
        }
        let acc = self.temp();
        let n = groups.len();
        for (i, group) in groups.into_iter().enumerate() {
            let es: Vec<TExprId> = group
                .iter()
                .filter_map(|p| match p {
                    Piece::Value(v) => Some(*v),
                    Piece::Text(_) => None,
                })
                .collect();
            let mut vs = self.values(&es).into_iter();
            let mut text = String::from("`");
            for p in group {
                match p {
                    Piece::Text(t) => interp_text(&mut text, t),
                    Piece::Value(_) => {
                        text.push('{');
                        text.push_str(&vs.next().unwrap().text);
                        text.push('}');
                    }
                }
            }
            text.push('`');
            if i == 0 {
                self.line(&format!("local {acc} = {text}"));
            } else if i + 1 < n {
                self.line(&format!("{acc} ..= {text}"));
            } else {
                return Val {
                    text: format!("{acc} .. {text}"),
                    prec: P_CONCAT,
                };
            }
        }
        Val::atom(acc)
    }

    fn value_raw(&mut self, e: TExprId) -> Val {
        let x = self.p.expr(e);
        if matches!(
            x.kind,
            TExprKind::Binary(..) | TExprKind::Neg(_) | TExprKind::Static(..) | TExprKind::Call(..)
        ) && !self.covered.contains(&e)
        {
            let mut chain = Vec::new();
            whole_chain(self.p, &self.facts.whole_fns, e, &mut chain);
            if !chain.is_empty() {
                return self.whole_sum(e, chain);
            }
        }
        match &x.kind {
            // Only a mark, taken off after checking.
            TExprKind::Await(a) => self.value_raw(*a),
            // A value given to a parameter a screen follows: the function
            // that works it out, called now, and given beside it with the
            // sets it follows (`passed_given`). Its lines do nothing here, so
            // nothing written earlier needs a local for them.
            TExprKind::Given(shows, f) => {
                let (shows, f) = (shows.clone(), *f);
                let t = self.temp();
                let lines = self.lines;
                self.getter(&t, f);
                self.lines = lines;
                let sets = self.given_sets(&shows);
                self.given_fns.insert(e, (t.clone(), sets));
                Val::atom(format!("{t}()"))
            }
            // A `let`'s value worked out again where a screen reads it:
            // `let_as` names its function; anywhere else it is worked out
            // once.
            TExprKind::Again(f) => {
                let f = *f;
                let t = self.temp();
                self.getter(&t, f);
                Val::atom(format!("{t}()"))
            }
            TExprKind::Tuple(items) => {
                let items = items.clone();
                let vs = self.values(&items);
                let parts: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("{{{}}}", parts.join(", ")))
            }
            TExprKind::TupleGet(t, i) => {
                let (t, i) = (*t, *i);
                let v = self.value(t);
                Val::atom(format!("{}[{}]", v.at_atom(), i + 1))
            }
            TExprKind::Number(n) => {
                let s = number(*n);
                if s.starts_with('-') {
                    Val {
                        text: s,
                        prec: P_UNARY,
                    }
                } else {
                    Val::atom(s)
                }
            }
            TExprKind::Tuned(n, was) => {
                Val::atom(format!("{}[{n}]", if *was { "rivet_was" } else { "rivet_n" }))
            }
            TExprKind::String(s) => {
                let mut out = String::new();
                string(&mut out, s);
                Val::atom(out)
            }
            TExprKind::Bool(b) => Val::atom(b.to_string()),
            TExprKind::Nil => Val::atom("nil".into()),
            TExprKind::Local(l) => Val::atom(self.names[*l as usize].clone()),
            TExprKind::Fn(f) => Val::atom(self.fn_names[*f as usize].clone()),
            TExprKind::Global(g) | TExprKind::Service(g) => Val::atom(g.clone()),
            TExprKind::EnumItem(en, item) => Val::atom(format!("Enum.{en}.{item}")),
            TExprKind::NewMap(entries) => {
                let es: Vec<TExprId> = entries.iter().flat_map(|(k, v)| [*k, *v]).collect();
                let vs = self.values(&es);
                let parts: Vec<String> = vs
                    .chunks(2)
                    .map(|kv| format!("[{}] = {}", kv[0].text, kv[1].text))
                    .collect();
                Val::atom(format!("{{{}}}", parts.join(", ")))
            }
            TExprKind::Binary(op @ (BinOp::And | BinOp::Or), a, b) if self.needs_stmts(*b) => {
                // `b` runs only when `a` lets it.
                let (op, a, b) = (*op, *a, *b);
                let t = self.temp();
                let av = self.value(a);
                self.line(&format!("local {t} = {}", av.text));
                let test = if op == BinOp::And {
                    t.clone()
                } else {
                    format!("not {t}")
                };
                self.line(&format!("if {test} then"));
                self.indent += 1;
                self.tail(b, &Tail::Assign(t.clone()));
                self.indent -= 1;
                self.line("end");
                Val::atom(t)
            }
            TExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b)
                if self.is_result(*a) || self.is_result(*b) =>
            {
                let vs = self.values(&[*a, *b]);
                let call = format!("rivet_result_eq({}, {})", vs[0].text, vs[1].text);
                if *op == BinOp::Eq {
                    Val::atom(call)
                } else {
                    Val {
                        text: format!("not {call}"),
                        prec: P_UNARY,
                    }
                }
            }
            TExprKind::MakeOk(None) => Val::atom("nil".into()),
            TExprKind::MakeOk(Some(v)) => self.value(*v),
            TExprKind::MakeErr(v) => {
                let v = self.value(*v);
                Val::atom(format!("{{rivet_err, {}}}", v.text))
            }
            TExprKind::Try(v) => {
                let v = *v;
                let rty = self.p.expr(v).ty;
                let val = self.value(v);
                let t = self.held(v, val);
                let test = self.is_err(&t, rty);
                self.give_back_if(&test, &t);
                Val::atom(t)
            }
            TExprKind::TryCall(c) => {
                let t = self.temp();
                self.try_call(*c, &format!("local {t}"), &t);
                Val::atom(t)
            }
            TExprKind::Catch(c) => {
                let t = self.temp();
                self.catch_call(*c, &format!("local {t}"), &t);
                Val::atom(t)
            }
            TExprKind::OrElse(a, b) => {
                let (a, b) = (*a, *b);
                let t = self.temp();
                self.or_else(&format!("local {t}"), &t, a, b);
                Val::atom(t)
            }
            TExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b)
                if matches!(self.p.expr(*b).kind, TExprKind::Nil) && self.first_tells(*a) =>
            {
                let sym = if *op == BinOp::Eq { "==" } else { "~=" };
                let first = self.value_raw(*a).at(P_CMP + 1);
                Val {
                    text: format!("{first} {sym} nil"),
                    prec: P_CMP,
                }
            }
            TExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b)
                if let Some((o, f, name)) = self.flat_compare(*a, *b) =>
            {
                let sym = if *op == BinOp::Eq { "==" } else { "~=" };
                let ov = self.value(o).at_atom();
                Val {
                    text: format!("{} {sym} \"{name}\"", self.field_at(o, &ov, &f)),
                    prec: P_CMP,
                }
            }
            TExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b)
                if let Some(f) = [*a, *b].into_iter().find(|&x| {
                    matches!(&self.p.expr(x).kind, TExprKind::Field(o, f) if self.false_column(*o, f))
                }) && [*a, *b]
                    .iter()
                    .any(|&x| matches!(self.p.expr(x).kind, TExprKind::Nil)) =>
            {
                // A column that holds `false` for `nil` is compared with `false`.
                let TExprKind::Field(o, name) = &self.p.expr(f).kind else {
                    unreachable!()
                };
                let ov = self.value(*o).at_atom();
                let read = self.field_at(*o, &ov, name);
                let sym = if *op == BinOp::Eq { "==" } else { "~=" };
                Val {
                    text: format!("{read} {sym} false"),
                    prec: P_CMP,
                }
            }
            TExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b)
                if matches!(self.p.expr(*b).kind, TExprKind::Nil)
                    && let TExprKind::AsClass(v, class) = &self.p.expr(*a).kind
                    && !self.needs_stmts(*a) =>
            {
                // `x is Part`: the class tested in place.
                let (v, class) = (*v, class.clone());
                let optional = self.p.types.is_optional(self.p.expr(v).ty);
                let v = self.value(v).text;
                let is = match class_test(&v, &class, optional) {
                    (text, true) => Val { text, prec: P_AND },
                    (text, false) => Val::atom(text),
                };
                if *op == BinOp::Ne {
                    is
                } else {
                    Val {
                        text: format!("not {}", is.at(P_UNARY + 1)),
                        prec: P_UNARY,
                    }
                }
            }
            TExprKind::Binary(..) if let Some((first, steps)) = self.long_chain(e) => {
                self.chain_in_pieces(first, steps)
            }
            TExprKind::Binary(op, a, b) => {
                let vs = self.values(&[*a, *b]);
                let mut vs = vs.into_iter();
                let (va, vb) = (vs.next().unwrap(), vs.next().unwrap());
                self.binary_val(e, *op, *b, va, vb)
            }
            TExprKind::IsCase(x, c, holds) => self.is_case(*x, *c, holds, false),
            TExprKind::Not(a) if let TExprKind::IsCase(x, c, holds) = &self.p.expr(*a).kind => {
                self.is_case(*x, *c, holds, true)
            }
            TExprKind::Not(a) => {
                let v = self.value(*a);
                Val {
                    text: format!("not {}", v.at(P_UNARY)),
                    prec: P_UNARY,
                }
            }
            TExprKind::Neg(a) if self.facts.one_zero.contains(&e) => Val {
                text: format!("0 - {}", self.value(*a).at(P_MUL)),
                prec: P_ADD,
            },
            TExprKind::Neg(a) => {
                let inner = self.value(*a).at(P_UNARY);
                // `--` starts a comment in Luau.
                let text = if inner.starts_with('-') {
                    format!("- {inner}")
                } else {
                    format!("-{inner}")
                };
                Val {
                    text,
                    prec: P_UNARY,
                }
            }
            TExprKind::Call(f, _)
                if let TExprKind::Fn(fid) = self.p.expr(*f).kind
                    && let Some(product) = &self.p.fns[fid as usize].product =>
            {
                match product.id {
                    Some(id) => Val::atom(format!(
                        "game:GetService(\"MarketplaceService\"):PromptProductPurchase(game:GetService(\"Players\").LocalPlayer, {id})"
                    )),
                    None => {
                        let mut text = String::new();
                        string(
                            &mut text,
                            &format!(
                                "the product \"{}\" isn't on Roblox yet: `rivet products <game> <place>` makes it",
                                product.name
                            ),
                        );
                        Val::atom(format!("warn({text})"))
                    }
                }
            }
            TExprKind::Call(f, args)
                if let TExprKind::Fn(fid) = self.p.expr(*f).kind
                    && self.p.fns[fid as usize].remote != Remote::No =>
            {
                let r = self.remote_names[fid as usize].clone().unwrap();
                let to_server = self.p.fns[fid as usize].remote == Remote::Server;
                if let Some(sent) = self.pack_in_place(fid, args, usize::from(!to_server)) {
                    let how = if to_server { "FireServer" } else { "FireClient" };
                    return Val::atom(format!("{r}:{how}({sent})"));
                }
                let vs = self.values(args);
                let mut args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                let how = if to_server {
                    "FireServer"
                } else {
                    "FireClient"
                };
                // A client remote called on the server names its player first.
                let first = usize::from(!to_server);
                if !to_server {
                    self.sent_client(fid, &mut args, first);
                } else if self.packs(fid) {
                    let packed = format!(
                        "rivet_pack.{}({})",
                        self.p.fns[fid as usize].name,
                        args.join(", ")
                    );
                    args = vec![packed];
                }
                if self.asks(fid) {
                    // The client waits for the value the server gives back.
                    let name = &self.p.fns[fid as usize].name;
                    args.insert(0, format!("{r}, \"{name}\""));
                    let asked = format!("rivet_ask({})", args.join(", "));
                    // Several values come as one list, given out as Luau's
                    // several values.
                    if let Ty::Tuple(ts) = self.p.types.get(self.p.fns[fid as usize].ret) {
                        return Val::atom(format!("table.unpack({asked}, 1, {})", ts.len()));
                    }
                    return Val::atom(asked);
                }
                if self.p.fns[fid as usize].latest {
                    return Val::atom(format!("{r}_latest({})", args.join(", ")));
                }
                Val::atom(format!("{r}:{how}({})", args.join(", ")))
            }
            TExprKind::Call(f, args)
                if let TExprKind::Fn(fid) = self.p.expr(*f).kind
                    && self.p.fns[fid as usize].event =>
            {
                let mut all = vec![*f];
                all.extend(args);
                let vs = self.values(&all);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("rivet_fire({})", args.join(", ")))
            }
            // A block, run to its end: a stop in it is shown, and ends it
            // alone (`runtime::RUN`).
            TExprKind::Call(f, args) if matches!(self.p.types.get(self.p.expr(*f).ty), Ty::Block(_)) => {
                let mut all = vec![*f];
                all.extend(args);
                let vs = self.values(&all);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("rivet_run({})", args.join(", ")))
            }
            TExprKind::Call(f, args) => {
                let fid = match self.p.expr(*f).kind {
                    TExprKind::Fn(fid) => Some(fid),
                    _ => None,
                };
                let slots = match fid {
                    Some(fid) => self.passed_slots(fid, args),
                    None => Vec::new(),
                };
                let mut all = vec![*f];
                all.extend(args);
                let vs = self.values(&all);
                let given = match fid {
                    Some(fid) => self.passed_given(fid, args),
                    None => Vec::new(),
                };
                let mut it = vs.into_iter();
                let f = it.next().unwrap().at_atom();
                let mut args: Vec<String> = it.map(|v| v.text).collect();
                let mut extra = slots;
                extra.extend(given);
                while extra.last().is_some_and(|a| a == "nil") {
                    extra.pop();
                }
                args.extend(extra);
                Val::atom(format!("{f}({})", args.join(", ")))
            }
            TExprKind::Method(o, name, args) => {
                let mut all = vec![*o];
                all.extend(args);
                let vs = self.values(&all);
                let mut it = vs.into_iter();
                if let Some(twin) = self.vector_twin(*o, name) {
                    let all: Vec<String> = it.map(|v| v.text).collect();
                    return Val::atom(format!("vector.{twin}({})", all.join(", ")));
                }
                if self.testing
                    && VECTORS_OFF_ROBLOX.contains(&name.as_str())
                    && self.p.types.is_vector3(self.p.expr(*o).ty)
                {
                    let all: Vec<String> = it.map(|v| v.text).collect();
                    return Val::atom(format!("Vector3.{name}({})", all.join(", ")));
                }
                if self.voices
                    && args.is_empty()
                    && (name == "Play" || name == "Stop")
                    && self.p.types.class_of(self.p.expr(*o).ty)
                        == crate::roblox::api().class("Sound").map(|c| c as u32)
                {
                    let s = it.next().unwrap().text;
                    let f = if name == "Play" {
                        "rivet_sound_play"
                    } else {
                        "rivet_sound_stop"
                    };
                    return Val::atom(format!("{f}({s})"));
                }
                let stand_in =
                    matches!(&self.p.expr(*o).kind, TExprKind::Service(s) if s == "Players");
                let object = *o;
                let o = it.next().unwrap().at_atom();
                let o = self.looked(object, o, name);
                let args: Vec<String> = it
                    .zip(args.iter())
                    .map(|(v, &a)| {
                        if stand_in {
                            v.text
                        } else {
                            self.to_roblox(a, v).text
                        }
                    })
                    .collect();
                Val::atom(format!("{o}:{name}({})", args.join(", ")))
            }
            TExprKind::Static(path, _) if path == crate::tests::FULL => Val::atom(path.clone()),
            TExprKind::Static(path, args)
                if path == "math.floor"
                    && args.len() == 1
                    && let TExprKind::Binary(BinOp::Div, a, b) = self.p.expr(args[0]).kind =>
            {
                // Luau's `//` is `floor(a / b)` bit for bit (lnumutils.h,
                // luai_numidiv): one instruction instead of a division and a call.
                let vs = self.values(&[a, b]);
                let mut vs = vs.into_iter();
                let (va, vb) = (vs.next().unwrap(), vs.next().unwrap());
                Val {
                    text: format!("{} // {}", va.at(P_MUL), vb.at(P_MUL + 1)),
                    prec: P_MUL,
                }
            }
            // `Moment.now()`: Roblox's server time, the same on every side.
            // Off Roblox, the tests' own clock.
            // While what follows the clock is worked out, every read is the
            // frame's one moment, read once.
            TExprKind::Static(path, _) if path == "rivet_now" && !self.testing => {
                Val::atom(if self.clock_follows {
                    "(rivet_clock or workspace:GetServerTimeNow())".into()
                } else {
                    "workspace:GetServerTimeNow()".into()
                })
            }
            // A function both sides call, on the side where no screen listens.
            TExprKind::Static(path, args) if path == "rivet_see" && !self.listens => {
                self.value(args[0])
            }
            TExprKind::Static(path, args) if path == "rivet_life" && args.is_empty() => {
                Val::atom(crate::runtime::NEW_LIFE.into())
            }
            // `let glow = Highlight(...) until round`: what `rivet_tie` or
            // `rivet_until` holds, as it holds a connection, so neither asks
            // what it holds. A table and a function a part, and no name at
            // the top of the module.
            TExprKind::Static(path, args) if path == "rivet_made" => {
                let item = self.value(args[0]).at_atom();
                Val::atom(format!("{{ Disconnect = function() {item}:Destroy() end }}"))
            }
            TExprKind::Static(path, args) => {
                let vs = self.values(args);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                let own = crate::runtime::LERPS.iter().find(|(p, ..)| p == path);
                let name = own.map_or(path.as_str(), |(_, name, _)| name);
                let text = format!("{name}({})", args.join(", "));
                if self.facts.one_zero.contains(&e) {
                    Val {
                        text: format!("{text} + 0"),
                        prec: P_ADD,
                    }
                } else {
                    Val::atom(text)
                }
            }
            TExprKind::Builtin(..) if self.logs && logged(self.p, e).is_some() => self.log_line(e),
            TExprKind::Builtin(b, args) => {
                let vs = self.values(args);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("{}({})", b.name(), args.join(", ")))
            }
            TExprKind::Field(o, f)
                if let Some(h) = &self.hear
                    && let Some(part) = h.part(self.p, *o, f) =>
            {
                // A part of a value a client sent, read straight from the
                // buffer (`wire::Hear`).
                Val::atom(part.to_string())
            }
            TExprKind::Field(o, f)
                if let Some(z) = &self.fuse
                    && let Some(part) = z.part(self.p, *o, f) =>
            {
                // A part of an item's field read straight from the buffer.
                Val::atom(part.to_string())
            }
            TExprKind::Field(o, f)
                if let TExprKind::Local(l) = self.p.expr(*o).kind
                    && let Some(z) = &self.fuse
                    && z.item == l =>
            {
                // An item of a list read straight from the buffer: its
                // field's local (`wire::Fuse`).
                Val::atom(z.fields[f.as_str()].clone())
            }
            TExprKind::Field(o, f) => {
                if let TExprKind::Local(l) = self.p.expr(*o).kind
                    && let Some(own) = self.tick_fields.get(&(l, f.to_string()))
                {
                    return Val::atom(own.clone());
                }
                // A Vector3 is Luau's vector on Roblox: the vector library gives the same
                // results, and fast calls make it two to three times faster (decisions.md).
                if let Ty::Data(d, _) = self.p.types.get(self.p.expr(*o).ty)
                    && crate::roblox::api().datatypes[*d as usize].name == "Vector3"
                    && (f == "Magnitude" || f == "Unit")
                {
                    let call = if f == "Magnitude" {
                        "magnitude"
                    } else {
                        "normalize"
                    };
                    let o = self.value(*o).text;
                    return Val::atom(format!("vector.{call}({o})"));
                }
                if let Some(v) = self.ent_key_read(*o, f) {
                    return v;
                }
                if let Some(slots) = self.flat(*o, *f) {
                    return self.whole_case(*o, f, &slots);
                }
                let o2 = *o;
                let ov = self.value(o2).at_atom();
                let ov = self.looked(o2, ov, f);
                let read = self.field_at(o2, &ov, f);
                if self.false_column(o2, f) {
                    return Val {
                        text: format!("{read} or nil"),
                        prec: P_OR,
                    };
                }
                Val::atom(read)
            }
            TExprKind::Index(o, k) => {
                let vs = self.values(&[*o, *k]);
                Val::atom(format!("{}[{}]", vs[0].at_atom(), vs[1].text))
            }
            TExprKind::Remove(..)
            | TExprKind::SetAdd(..)
            | TExprKind::Push(..)
            | TExprKind::Clear(_)
            | TExprKind::Retain(..)
            | TExprKind::Sort(..) => {
                self.expr_stmt(e, false);
                Val::atom("nil".into())
            }
            TExprKind::ListFn(which, l, f) => self.list_fn(*which, *l, *f),
            TExprKind::Contains(l, v) => {
                let vs = self.values(&[*l, *v]);
                Val {
                    text: format!("table.find({}, {}) ~= nil", vs[0].text, vs[1].text),
                    prec: P_CMP,
                }
            }
            TExprKind::Pop(l) => {
                let v = self.value(*l);
                Val::atom(format!("table.remove({})", v.text))
            }
            TExprKind::NewSet(l) => match &self.p.expr(*l).kind {
                TExprKind::NewList(items) => {
                    let items = items.clone();
                    let vs = self.values(&items);
                    let parts: Vec<String> =
                        vs.iter().map(|v| format!("[{}] = true", v.text)).collect();
                    Val::atom(format!("{{{}}}", parts.join(", ")))
                }
                _ => {
                    let v = self.value(*l);
                    Val::atom(format!("rivet_set_of({})", v.text))
                }
            },
            TExprKind::ListRemove(l, i) => {
                let vs = self.values(&[*l, *i]);
                Val::atom(format!("rivet_list_remove({}, {})", vs[0].text, vs[1].text))
            }
            TExprKind::Join(l, sep) => {
                let vs = self.values(&[*l, *sep]);
                Val::atom(format!("table.concat({}, {})", vs[0].text, vs[1].text))
            }
            TExprKind::MapLen(m) => {
                let v = self.value(*m);
                Val::atom(format!("rivet_map_len({})", v.text))
            }
            TExprKind::MapEmpty(m, is) => {
                let v = self.value(*m);
                let sym = if *is { "==" } else { "~=" };
                Val {
                    text: format!("next({}) {sym} nil", v.text),
                    prec: P_CMP,
                }
            }
            TExprKind::NewList(items) => {
                let vs = self.values(items);
                let parts: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("{{{}}}", parts.join(", ")))
            }
            TExprKind::ListIndex(l, i) => {
                let elem = x.ty;
                // Proven one of the list's places: no test.
                let sure = self.p.proven.in_range.contains(&e);
                // An infinity or NaN in a sum used as the index is no place
                // in the list: the index test stops on it, so the sum needs
                // no test of its own.
                let mut chain = Vec::new();
                if !sure && !self.covered.contains(i) {
                    whole_chain(self.p, &self.facts.whole_fns, *i, &mut chain);
                }
                self.covered.extend(chain.iter().copied());
                let vs = self.values(&[*l, *i]);
                for c in &chain {
                    self.covered.remove(c);
                }
                let mut it = vs.into_iter();
                let (lv, iv) = (it.next().unwrap(), it.next().unwrap());
                let (l, i) = (*l, *i);
                if sure || self.tested_place(l, i) {
                    return Val::atom(format!("{}[{}]", lv.at_atom(), iv.text));
                }
                if self.rereadable(l) && self.rereadable(i) && !self.may_be_false(elem) {
                    let (lt, it) = (lv.at_atom(), iv.text);
                    Val {
                        text: format!("{lt}[{it}] or rivet_past_end({lt}, {it})"),
                        prec: P_OR,
                    }
                } else {
                    let lt = self.held(l, lv);
                    let it = self.held(i, iv);
                    if self.may_be_false(elem) {
                        let t = self.temp();
                        self.line(&format!("local {t} = {lt}[{it}]"));
                        self.line(&format!(
                            "if {t} == nil then rivet_past_end({lt}, {it}) end"
                        ));
                        Val::atom(t)
                    } else {
                        Val {
                            text: format!("{lt}[{it}] or rivet_past_end({lt}, {it})"),
                            prec: P_OR,
                        }
                    }
                }
            }
            TExprKind::ListLen(l) if let Some(c) = self.columnar(*l) => Val {
                text: self.column_len(c, &[]),
                prec: P_UNARY,
            },
            // `Ore.cases.len()`, known as the program is written.
            TExprKind::ListLen(l) if let Some(n) = every_case(self.p, *l) => Val::atom(n.to_string()),
            TExprKind::ListLen(l) => {
                let v = self.value(*l);
                Val {
                    text: format!("#{}", v.at(P_ATOM)),
                    prec: P_UNARY,
                }
            }
            TExprKind::Interp(pieces)
                if pieces.iter().filter(|p| matches!(p, Piece::Value(_))).count() > PIECE =>
            {
                let pieces = pieces.clone();
                self.interp_in_pieces(&pieces)
            }
            TExprKind::Interp(pieces) => {
                let es: Vec<TExprId> = pieces
                    .iter()
                    .filter_map(|p| match p {
                        Piece::Value(v) => Some(*v),
                        Piece::Text(_) => None,
                    })
                    .collect();
                let mut vs = self.values(&es).into_iter();
                // Strings alone are joined with `..`, one CONCAT, where an
                // interpolation calls `string.format`.
                if es.iter().all(|&v| self.p.expr(v).ty == crate::types::STRING) {
                    let mut parts: Vec<Result<String, Val>> = Vec::new();
                    for p in pieces {
                        match (p, parts.last_mut()) {
                            (Piece::Text(t), _) if t.is_empty() => {}
                            (Piece::Text(t), Some(Ok(text))) => text.push_str(t),
                            (Piece::Text(t), _) => parts.push(Ok(t.clone())),
                            (Piece::Value(_), _) => parts.push(Err(vs.next().unwrap())),
                        }
                    }
                    if let [Err(_)] = parts[..] {
                        return parts.pop().unwrap().unwrap_err();
                    }
                    let single = parts.len() == 1;
                    let joined: Vec<String> = parts
                        .into_iter()
                        .map(|part| match part {
                            Ok(t) => {
                                let mut s = String::new();
                                string(&mut s, &t);
                                s
                            }
                            Err(v) => v.at(P_CONCAT),
                        })
                        .collect();
                    return match joined.len() {
                        0 => Val::atom("\"\"".into()),
                        _ if single => Val::atom(joined.concat()),
                        _ => Val {
                            text: joined.join(" .. "),
                            prec: P_CONCAT,
                        },
                    };
                }
                let mut out = String::from("`");
                for p in pieces {
                    match p {
                        Piece::Text(t) => interp_text(&mut out, t),
                        Piece::Value(_) => {
                            out.push('{');
                            out.push_str(&vs.next().unwrap().text);
                            out.push('}');
                        }
                    }
                }
                out.push('`');
                Val::atom(out)
            }
            TExprKind::NewCase(en, c, values) => {
                let def = &self.p.enums[*en as usize];
                let name = def.cases[*c as usize].name.clone();
                if !def.has_data() {
                    // An enum without values is its case's place, from 0.
                    Val::atom(c.to_string())
                } else if values.is_empty() {
                    Val::atom(self.case_consts[&(*en, *c)].clone())
                } else {
                    let vs = self.values(values);
                    let parts: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                    Val::atom(format!("{{\"{name}\", {}}}", parts.join(", ")))
                }
            }
            TExprKind::Match { scrutinee, arms } => {
                let t = self.temp();
                self.line(&format!("local {t}"));
                self.match_stmt(*scrutinee, arms, &Tail::Assign(t.clone()));
                Val::atom(t)
            }
            TExprKind::Closure { .. } => {
                let t = self.temp();
                self.made_function(&t, e);
                Val::atom(t)
            }
            TExprKind::FireAll(f, args) => {
                let vs = self.values(args);
                let mut args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                let r = self.remote_names[*f as usize].clone().unwrap();
                self.sent_client(*f, &mut args, 0);
                let sent = args.join(", ");
                Val::atom(if self.p.fns[*f as usize].latest {
                    format!("{r}_latest(false, {sent})")
                } else {
                    format!("{r}:FireAllClients({sent})")
                })
            }
            // What a test on Roblox does as its players, through the stand-in
            // server it runs on (`runtime::PLAY`).
            TExprKind::Play(what, args) => {
                let vs = self.values(args);
                let mut args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(match what {
                    Play::Join => {
                        if args.len() == 1 {
                            args.push("nil".into());
                        }
                        format!("rivet_play.join({})", args.join(", "))
                    }
                    Play::Leave => format!("rivet_play.leave({})", args[0]),
                    Play::Crash => format!(
                        "rivet_play.crash({})",
                        args.first().cloned().unwrap_or_else(|| "0".into())
                    ),
                    Play::Outage => format!("rivet_play.outage({})", args[0]),
                    Play::Screen => format!("rivet_play.screen({})", args.join(", ")),
                    // Each action the key is bound to gets what that
                    // player's client would send for it. One the server
                    // hears nothing of goes to that client by its name.
                    Play::Input(verb, k) => {
                        let moves: Vec<String> = self.p.input_plays[*k as usize]
                            .iter()
                            .map(|&(sid, i, part)| {
                                let name = &self.p.structs[sid as usize].name;
                                let a = self.action_def(sid, i);
                                if a.hears == Hears::Nothing {
                                    format!(
                                        "{{\"{name}.{}\", \"{}\", \"{part}\"}}",
                                        a.name,
                                        a.kind.name()
                                    )
                                } else {
                                    format!("{{input_{name}, {}, \"{part}\"}}", i + 1)
                                }
                            })
                            .collect();
                        let verb = match verb {
                            InputVerb::Press => "press",
                            InputVerb::Hold => "hold",
                            InputVerb::Release => "release",
                            InputVerb::Tilt => "tilt",
                            InputVerb::Pose => "pose",
                        };
                        let value = args.get(1).cloned().unwrap_or_else(|| "nil".into());
                        format!(
                            "rivet_play.input({}, \"{verb}\", {{{}}}, {value})",
                            args[0],
                            moves.join(", ")
                        )
                    }
                    Play::Call(f) => {
                        let r = self.remote_names[*f as usize].clone().unwrap();
                        let player = args.remove(0);
                        let sent = if self.packs(*f) {
                            format!("rivet_pack.{}({})", self.p.fns[*f as usize].name, args.join(", "))
                        } else {
                            args.join(", ")
                        };
                        if self.asks(*f) {
                            let name = &self.p.fns[*f as usize].name;
                            let sent = if sent.is_empty() { sent } else { format!(", {sent}") };
                            let asked = format!(
                                "rivet_play.ask({player}, {r}, rivet_reply, \"{name}\"{sent})"
                            );
                            // Several values come as one list.
                            match self.p.types.get(self.p.fns[*f as usize].ret) {
                                Ty::Tuple(ts) => {
                                    format!("table.unpack({asked}, 1, {})", ts.len())
                                }
                                _ => asked,
                            }
                        } else {
                            format!("rivet_play.from({player}, {r}):FireServer({sent})")
                        }
                    }
                    Play::Ask(f) => {
                        let func = &self.p.fns[*f as usize];
                        let r = self.remote_names[*f as usize].clone().unwrap();
                        let sure = matches!(self.p.types.get(func.ret), Ty::Class(_) | Ty::Tag(_));
                        self.sent_client(*f, &mut args, 1);
                        let asked = format!(
                            "rivet_play.tell({r}, rivet_told, \"{}\", {sure}, {})",
                            func.name,
                            args.join(", ")
                        );
                        match self.p.types.get(func.ret) {
                            Ty::Tuple(ts) => format!("table.unpack({asked}, 1, {})", ts.len()),
                            _ => asked,
                        }
                    }
                    Play::Last(f) => {
                        let r = self.remote_names[*f as usize].clone().unwrap();
                        // What the player's client reads of the last call,
                        // with each Instance in its handle's place.
                        let mut read = String::new();
                        if self.packs(*f) {
                            read = format!("rivet_unpack.{}", self.p.fns[*f as usize].name);
                        }
                        if self.sends_instances(*f) {
                            read = if read.is_empty() {
                                "rivet_play.there".into()
                            } else {
                                format!("function(...) return {read}(rivet_play.there(...)) end")
                            };
                        }
                        if !read.is_empty() {
                            read.insert_str(0, ", ");
                        }
                        if self.p.fns[*f as usize].latest {
                            // The newer of the last call each way.
                            format!("rivet_play.last({r}, {}{read}, {r}_sure)", args[0])
                        } else {
                            format!("rivet_play.last({r}, {}{read})", args[0])
                        }
                    }
                })
            }
            TExprKind::SavedOf(sid, player) => {
                let v = self.value(*player);
                let name = &self.struct_names[*sid as usize];
                Val::atom(format!("{name}.saves[{}]", v.text))
            }
            // The protocol is the runtime's (`runtime::SAVED`, `trade`).
            TExprKind::SavedTrade(sid, a, b, f) => {
                let vs = self.values(&[*a, *b, *f]);
                let name = &self.struct_names[*sid as usize];
                Val::atom(format!(
                    "{name}:trade({}, {}, {})",
                    vs[0].text, vs[1].text, vs[2].text
                ))
            }
            TExprKind::PlayerOf(sid, player) => {
                let v = self.value(*player);
                let name = &self.struct_names[*sid as usize];
                Val::atom(format!("{name}.of[{}]", v.text))
            }
            TExprKind::PlayerAdded(sid) => {
                Val::atom(format!("{}.added", self.struct_names[*sid as usize]))
            }
            TExprKind::PlayerReset(_) | TExprKind::PlayerLifeReset(..) => {
                self.expr_stmt(e, false);
                Val::atom("nil".into())
            }
            TExprKind::PlayerLife(sid) => {
                Val::atom(format!("{}.life", self.struct_names[*sid as usize]))
            }
            TExprKind::SavedLoaded(sid) => {
                Val::atom(format!("{}.loaded", self.struct_names[*sid as usize]))
            }
            TExprKind::SavedNotLoaded(sid) => {
                Val::atom(format!("{}.not_loaded", self.struct_names[*sid as usize]))
            }
            TExprKind::SavedSave(sid, player) => {
                let v = self.value(*player);
                let name = &self.struct_names[*sid as usize];
                Val::atom(format!("{name}:save({})", v.text))
            }
            // What it lasts until, as the event of its end: a `Lifetime` is one.
            TExprKind::SavedHold(sid, user, owner) => {
                let life = self.p.expr(*owner).ty == crate::types::LIFETIME;
                let vs = self.values(&[*user, *owner]);
                let name = &self.struct_names[*sid as usize];
                let ends = if life {
                    vs[1].text.clone()
                } else {
                    format!("{}.Destroying", vs[1].at_atom())
                };
                Val::atom(format!("{name}:hold({}, {ends})", vs[0].text))
            }
            TExprKind::SavedAsk(f, user, values) => {
                let of = self.p.fns[*f as usize].ruling.unwrap().of;
                let all: Vec<TExprId> = std::iter::once(*user).chain(values.iter().copied()).collect();
                let vs = self.values(&all);
                let mut given = vec![vs[0].text.clone(), String::new()];
                string(&mut given[1], &self.p.fns[*f as usize].name);
                given.extend(vs[1..].iter().map(|v| v.text.clone()));
                Val::atom(format!(
                    "{}:ask({})",
                    self.struct_names[of as usize],
                    given.join(", ")
                ))
            }
            TExprKind::SavedMine(sid) => {
                Val::atom(format!("{}.record", self.struct_names[*sid as usize]))
            }
            TExprKind::InputContext(sid) => {
                Val::atom(format!("input_{}", self.p.structs[*sid as usize].name))
            }
            TExprKind::InputAction(sid, i) => {
                let def = &self.p.structs[*sid as usize];
                Val::atom(format!("input_{}_actions.{}", def.name, def.fields[*i as usize].0))
            }
            TExprKind::InputState(sid, i) => {
                let def = &self.p.structs[*sid as usize];
                Val::atom(format!(
                    "input_{}_actions.{}:GetState()",
                    def.name, def.fields[*i as usize].0
                ))
            }
            TExprKind::AssetTemplate(sid, i)
                if matches!(self.p.types.get(self.p.expr(e).ty), Ty::String) =>
            {
                let name = &self.p.structs[*sid as usize].fields[*i as usize].0;
                let id = self
                    .p
                    .assets
                    .iter()
                    .find(|d| d.sid == *sid)
                    .and_then(|d| d.items.iter().find(|item| item.name == *name))
                    .map(|item| item.id.clone())
                    .unwrap_or_default();
                let mut text = String::new();
                string(&mut text, &id);
                Val::atom(text)
            }
            TExprKind::AssetTemplate(sid, i) => {
                let def = &self.p.structs[*sid as usize];
                Val::atom(format!(
                    "rivet_template(asset_{}.{})",
                    def.name, def.fields[*i as usize].0
                ))
            }
            TExprKind::AssetOf(sid, i, x) => {
                let v = self.value(*x);
                let def = &self.p.structs[*sid as usize];
                Val::atom(format!(
                    "rivet_asset(asset_{}.{}, {})",
                    def.name, def.fields[*i as usize].0, v.text
                ))
            }
            TExprKind::Animate(sid, x, until) => {
                let (sid, x, until) = (*sid, *x, *until);
                let name = self.p.structs[sid as usize].name.clone();
                match until {
                    Some(u) => {
                        let tie = self.tie(u);
                        let vs = self.values(&[x, u]);
                        Val::atom(format!(
                            "{tie}(rivet_animate(asset_{name}, {}), {})",
                            vs[0].text, vs[1].text
                        ))
                    }
                    None => {
                        let v = self.value(x);
                        Val::atom(format!("rivet_animate(asset_{name}, {})", v.text))
                    }
                }
            }
            TExprKind::Animates(sid, x) => {
                let v = self.value(*x);
                let def = &self.p.structs[*sid as usize];
                Val::atom(format!("rivet_animates(asset_{}, {})", def.name, v.text))
            }
            TExprKind::InputOf(sid, i, player) => {
                let v = self.value(*player);
                let def = &self.p.structs[*sid as usize];
                Val::atom(format!(
                    "input_{}.of({}).{}",
                    def.name, v.text, def.fields[*i as usize].0
                ))
            }
            // On a client, an `Aim`'s press is Rivet's, with where it aims.
            TExprKind::InputSignal(sid, i, 0)
                if self.side == Side::Client && self.aims(*sid, *i) =>
            {
                let def = &self.p.structs[*sid as usize];
                Val::atom(format!("input_{}_aims.{}", def.name, def.fields[*i as usize].0))
            }
            TExprKind::InputSignal(sid, i, which) => {
                let def = &self.p.structs[*sid as usize];
                let event = ["Pressed", "Released", "StateChanged"][*which as usize];
                let actions = if self.side == Side::Client { "_actions" } else { "" };
                Val::atom(format!(
                    "input_{}{actions}.{}.{event}",
                    def.name, def.fields[*i as usize].0
                ))
            }
            // A following property is written where its Instance is made; as
            // a value it is its value now.
            TExprKind::Follow(_, f) => {
                let f = self.value(*f);
                Val::atom(format!("{}()", f.text))
            }
            TExprKind::RowField(_, f) => {
                let TExprKind::Closure { params, .. } = &self.p.expr(*f).kind else {
                    unreachable!("a row's field property is a function value")
                };
                let item = self.names[params[0] as usize].clone();
                let f = self.value(*f);
                Val::atom(format!("{}({item})", f.text))
            }
            TExprKind::Show(_)
            | TExprKind::ShowItem(..)
            | TExprKind::Remake { .. }
            | TExprKind::Dirty(..)
            | TExprKind::Synced(_) => {
                self.expr_stmt(e, false);
                Val::atom("nil".into())
            }
            TExprKind::NewStruct(..) if self.once_values.contains_key(&e) => {
                Val::atom(self.once_values[&e].clone())
            }
            TExprKind::NewStruct(s, fields) if self.p.structs[*s as usize].value => {
                // A value struct is made by its pool, which gives the one
                // table for its values: its fields go in the order declared,
                // worked out in the order written.
                let (s, fields) = (*s, fields.clone());
                let parts = self.struct_parts(s, &fields);
                let order: Vec<String> = self.p.structs[s as usize]
                    .fields
                    .iter()
                    .map(|(n, _, _)| n.to_string())
                    .collect();
                let args = self.in_places(parts, &order);
                let name = &self.p.structs[s as usize].name;
                Val::atom(format!("rivet_make_{name}({})", args.join(", ")))
            }
            TExprKind::NewStruct(s, fields) if let Some(keys) = self.storage.arrays.get(s) => {
                let (s, fields, keys) = (*s, fields.clone(), keys.clone());
                self.placed.borrow_mut().insert(s);
                let parts = self.struct_parts(s, &fields);
                let mut values = self.in_places(parts, &keys);
                // A call at the end of a table gives all its values.
                if let Some(last) = values.last_mut()
                    && last.ends_with(')')
                {
                    *last = format!("({last})");
                }
                Val::atom(format!("{{{}}}", values.join(", ")))
            }
            TExprKind::NewStruct(s, fields) => {
                let (s, fields) = (*s, fields.clone());
                let parts: Vec<String> = self
                    .struct_parts(s, &fields)
                    .into_iter()
                    .map(|(n, v)| {
                        if is_luau_name(&n) {
                            format!("{n} = {v}")
                        } else {
                            format!("[\"{n}\"] = {v}")
                        }
                    })
                    .collect();
                Val::atom(format!("{{{}}}", parts.join(", ")))
            }
            TExprKind::NewInstance(class, props) => {
                let t = self.temp();
                self.new_instance(&format!("local {t}"), &t, class, props);
                Val::atom(t)
            }
            TExprKind::If {
                cond,
                bind,
                then,
                els,
            } => {
                if let Some((t, missing)) = self.test_inside(e) {
                    let l = bind.unwrap();
                    let v = self.value(*cond);
                    let c = if self.held_local(*cond) {
                        v.at_atom()
                    } else {
                        self.hold(v).text
                    };
                    let saved = std::mem::replace(&mut self.names[l as usize], c.clone());
                    let a = self.value(t);
                    self.names[l as usize] = saved;
                    match missing {
                        false => Val {
                            text: format!("{c} ~= nil and {}", a.at(P_AND)),
                            prec: P_AND,
                        },
                        true => Val {
                            text: format!("{c} == nil or {}", a.at(P_OR)),
                            prec: P_OR,
                        },
                    }
                } else if self.needs_stmts(e) {
                    let t = self.temp();
                    self.line(&format!("local {t}"));
                    self.if_stmt(*cond, *bind, then, els.as_ref(), &Tail::Assign(t.clone()));
                    Val::atom(t)
                } else if let Some(l) = bind {
                    // `if let` on a local that never changes: the local is
                    // the name, as in `x?.field`.
                    let (l, then, els) =
                        (*l, then.tail.unwrap(), els.as_ref().unwrap().tail.unwrap());
                    let c = self.value(*cond).at_atom();
                    let saved = std::mem::replace(&mut self.names[l as usize], c.clone());
                    let a = self.value(then);
                    let b = self.value(els);
                    self.names[l as usize] = saved;
                    Val {
                        text: format!("if {c} ~= nil then {} else {}", a.text, b.text),
                        prec: 0,
                    }
                } else {
                    let c = self.value(*cond);
                    let a = self.value(then.tail.unwrap());
                    let b = self.value(els.as_ref().unwrap().tail.unwrap());
                    Val {
                        text: format!("if {} then {} else {}", c.text, a.text, b.text),
                        prec: 0,
                    }
                }
            }
            TExprKind::Coalesce(a, b) if self.or_form(e) => {
                let (a, b) = (*a, *b);
                let a = self.value(a).at(P_OR);
                let b = self.value(b).at(P_OR + 1);
                Val {
                    text: format!("{a} or {b}"),
                    prec: P_OR,
                }
            }
            TExprKind::Coalesce(a, b) => {
                if self.needs_stmts(e) {
                    let (a, b) = (*a, *b);
                    let t = self.temp();
                    let av = self.value(a);
                    self.line(&format!("local {t} = {}", av.text));
                    self.line(&format!("if {t} == nil then"));
                    self.indent += 1;
                    self.tail(b, &Tail::Assign(t.clone()));
                    self.indent -= 1;
                    self.line("end");
                    Val::atom(t)
                } else {
                    let a = self.value(*a).text;
                    let b = self.value(*b).text;
                    Val {
                        text: format!("if {a} ~= nil then {a} else {b}"),
                        prec: 0,
                    }
                }
            }
            TExprKind::AsTag(v, s) => {
                let v = self.value(*v);
                let (tag, class) = self.tag_names(*s);
                Val::atom(format!("rivet_as_tag({}, \"{tag}\", \"{class}\")", v.text))
            }
            TExprKind::AsKids(v, s) => {
                // `player.Character as? Body`: a Model already, so only its
                // children are looked at.
                let from = self.p.types.strip_optional(self.p.expr(*v).ty);
                let class = self.p.structs[*s as usize].children.unwrap();
                let known = self
                    .p
                    .types
                    .class_of(from)
                    .is_some_and(|c| crate::roblox::api().is_a(c as usize, class as usize));
                let from = *v;
                let v = self.value(from).text;
                let v = self.looked(from, v, "FindFirstChild");
                let kids = self.kids_name(*s);
                if known {
                    Val::atom(format!("rivet_as_kids({v}, {kids}, false)"))
                } else {
                    Val::atom(format!("rivet_as_kids({v}, {kids})"))
                }
            }
            TExprKind::AsKidsSure(v, s, what, name) => {
                // `(found as? Chest)!`: the same look, and a stop that says
                // which child it missed.
                let from = self.p.types.strip_optional(self.p.expr(*v).ty);
                let class = self.p.structs[*s as usize].children.unwrap();
                let known = self
                    .p
                    .types
                    .class_of(from)
                    .is_some_and(|c| crate::roblox::api().is_a(c as usize, class as usize));
                let from = *v;
                let v = self.value(from).text;
                let v = self.looked(from, v, "FindFirstChild");
                let kids = self.kids_name(*s);
                let (mut w, mut n) = (String::new(), String::new());
                string(&mut w, what);
                string(&mut n, name);
                let known = if known { ", false" } else { "" };
                Val::atom(format!("rivet_as_kids_sure({v}, {kids}, {w}, {n}{known})"))
            }
            TExprKind::AsKidsWait(v, s) => {
                let v = self.value(*v);
                let kids = self.kids_name(*s);
                let at = self.place_of(x.span);
                Val::atom(format!("rivet_wait_kids({}, nil, {kids}, {at})", v.text))
            }
            TExprKind::EventWait(e) => {
                let e = self.value(*e);
                Val::atom(format!("rivet_wait_event({})", e.text))
            }
            TExprKind::ChildWait(o, s, i) => {
                let o = self.value(*o);
                let (name, ty, _) = &self.p.structs[*s as usize].fields[*i as usize];
                let kind = self.kid_kind(*ty);
                let mut n = String::new();
                string(&mut n, name);
                let at = self.place_of(x.span);
                Val::atom(format!("rivet_wait_kids({}, {n}, {kind}, {at})", o.text))
            }
            TExprKind::Child(o, s, i) => {
                if let TExprKind::Local(l) = self.p.expr(*o).kind
                    && let Some(found) = self.kept.get(&l)
                    && let Some((_, n)) = found.iter().find(|(k, _)| k == i)
                {
                    return Val::atom(n.clone());
                }
                let from = *o;
                let o = self.value(from).text;
                let o = self.looked(from, o, "FindFirstChild");
                let (name, ty, _) = &self.p.structs[*s as usize].fields[*i as usize];
                if !self.p.types.is_optional(*ty) {
                    // `as?` looked at its class: a read finds it by name.
                    return Val::atom(format!("rivet_child_sure({o}, \"{name}\")"));
                }
                // Only the class: a child's own children are looked at when
                // they are read.
                let class = self
                    .p
                    .types
                    .class_of(self.p.types.strip_optional(*ty))
                    .unwrap();
                let class = &crate::roblox::api().classes[class as usize].name;
                Val::atom(format!("rivet_child({o}, \"{name}\", \"{class}\")"))
            }
            TExprKind::Attr(o, s, i) => {
                let o = self.value(*o);
                let def = &self.p.structs[*s as usize];
                let name = &def.fields[*i as usize].0;
                Val::atom(format!("rivet_{}_{name}({})", def.name, o.text))
            }
            TExprKind::AttrWait(o, s, i) => {
                let o = self.value(*o);
                let def = &self.p.structs[*s as usize];
                let name = &def.fields[*i as usize].0;
                Val::atom(format!("rivet_await_{}_{name}({})", def.name, o.text))
            }
            TExprKind::SetAttr(o, s, i, v) => {
                let (s, i) = (*s, *i);
                let mut vs = self.values(&[*o, *v]);
                let value = vs.pop().unwrap();
                let value = self.attr_value(self.p.structs[s as usize].fields[i as usize].1, value);
                let target = vs.pop().unwrap().at_atom();
                let name = &self.p.structs[s as usize].fields[i as usize].0;
                if crate::attributes::may_pass(self.p, s) {
                    Val::atom(format!("rivet_set_attribute({target}, \"{name}\", {value})"))
                } else {
                    Val::atom(format!("{target}:SetAttribute(\"{name}\", {value})"))
                }
            }
            TExprKind::TagAdd(s, o, values) => {
                let s = *s;
                let ids: Vec<TExprId> = std::iter::once(*o)
                    .chain(values.iter().map(|(_, v)| *v))
                    .collect();
                let names: Vec<String> = values
                    .iter()
                    .map(|(i, _)| self.p.structs[s as usize].fields[*i as usize].0.to_string())
                    .collect();
                let vs = self.values(&ids);
                let (tag, _) = self.tag_names(s);
                let mut args = vec![vs[0].text.clone(), format!("\"{tag}\"")];
                for ((n, v), (i, _)) in names.iter().zip(&vs[1..]).zip(values) {
                    args.push(format!("\"{n}\""));
                    let ty = self.p.structs[s as usize].fields[*i as usize].1;
                    args.push(self.attr_value(ty, Val { text: v.text.clone(), prec: v.prec }));
                }
                Val::atom(format!("rivet_tag({})", args.join(", ")))
            }
            TExprKind::EntityAdd(s, _) | TExprKind::EntityRemove(s, _)
                if self.p.grouped.contains(s) =>
            {
                self.expr_stmt(e, false);
                Val::atom("nil".into())
            }
            TExprKind::EntityLen(s) if self.p.grouped.contains(s) => self.ent_len(*s),
            TExprKind::EntityAdd(s, values) => self.entity_add(*s, values),
            TExprKind::EntityRemove(s, o) => {
                let o = self.value(*o);
                let e = &self.struct_names[*s as usize];
                Val::atom(format!("rivet_remove({e}, {})", o.text))
            }
            TExprKind::EntityHas(s, o) => {
                let o = self.value(*o);
                let e = &self.struct_names[*s as usize];
                Val::atom(format!("rivet_has({e}, {})", o.text))
            }
            TExprKind::EntityLen(s) => {
                Val::atom(format!("{}[2]", self.struct_names[*s as usize]))
            }
            TExprKind::Entities(_) => unreachable!("only a `for` goes over an entity struct"),
            TExprKind::TagRemove(s, o) => {
                let o = self.value(*o);
                let (tag, _) = self.tag_names(*s);
                Val::atom(format!("{}:RemoveTag(\"{tag}\")", o.at_atom()))
            }
            TExprKind::TagSignal(s, added) => {
                let (tag, class) = self.tag_names(*s);
                Val::atom(format!("rivet_tag_signal(\"{tag}\", \"{class}\", {added})"))
            }
            TExprKind::Tagged(s) => {
                let (tag, class) = self.tag_names(*s);
                Val::atom(format!("rivet_tagged(\"{tag}\", \"{class}\")"))
            }
            TExprKind::AsClass(v, class) => {
                let operand_optional = self.p.types.is_optional(self.p.expr(*v).ty);
                if self.needs_stmts(e) {
                    let t = self.temp();
                    let vv = self.value(*v);
                    self.line(&format!("local {t} = {}", vv.text));
                    let test = class_test_fails(&t, class, operand_optional);
                    self.line(&format!("if {test} then {t} = nil end"));
                    Val::atom(t)
                } else {
                    let v = self.value(*v).text;
                    let (test, _) = class_test(&v, class, operand_optional);
                    Val {
                        text: format!("if {test} then {v} else nil"),
                        prec: 0,
                    }
                }
            }
            TExprKind::Return(_) | TExprKind::Break(_) | TExprKind::Continue => {
                self.jump_or_value(e, false);
                Val::atom("nil".into())
            }
            TExprKind::Error => unreachable!("the checker lets no mistake through"),
        }
    }
}

/// The test `as?` makes of `v`: a Roblox class, or with `type:`, what Luau
/// value an `any` holds, with `any:` an Instance of a class, and with
/// `data:` a Roblox data type. The second value says it is more than one
/// term.
fn class_test(v: &str, class: &str, optional: bool) -> (String, bool) {
    if let Some(c) = class.strip_prefix("any:") {
        return (
            format!("typeof({v}) == \"Instance\" and {v}:IsA(\"{c}\")"),
            true,
        );
    }
    if let Some(d) = class.strip_prefix("data:") {
        return (format!("typeof({v}) == \"{d}\""), true);
    }
    match class.strip_prefix("type:") {
        Some("int") => (format!("type({v}) == \"number\" and {v} % 1 == 0"), true),
        Some(luau) => match luau.strip_prefix("enum:") {
            Some(e) => (
                format!("typeof({v}) == \"EnumItem\" and {v}.EnumType == Enum.{e}"),
                true,
            ),
            None => (format!("type({v}) == \"{luau}\""), true),
        },
        None if optional => (format!("{v} ~= nil and {v}:IsA(\"{class}\")"), true),
        None => (format!("{v}:IsA(\"{class}\")"), false),
    }
}

/// The test that `v` is not what `as?` asks for, with the `nil` it leaves
/// alone: `class_test`'s other side.
fn class_test_fails(v: &str, class: &str, optional: bool) -> String {
    if let Some(c) = class.strip_prefix("any:") {
        return format!("not (typeof({v}) == \"Instance\" and {v}:IsA(\"{c}\"))");
    }
    if let Some(d) = class.strip_prefix("data:") {
        return format!("typeof({v}) ~= \"{d}\"");
    }
    match class.strip_prefix("type:") {
        Some("int") => format!("not (type({v}) == \"number\" and {v} % 1 == 0)"),
        Some(luau) => match luau.strip_prefix("enum:") {
            Some(e) => format!("not (typeof({v}) == \"EnumItem\" and {v}.EnumType == Enum.{e})"),
            None => format!("type({v}) ~= \"{luau}\""),
        },
        None if optional => format!("{v} ~= nil and not {v}:IsA(\"{class}\")"),
        None => format!("not {v}:IsA(\"{class}\")"),
    }
}

/// `.name`, or `["name"]` where the name is a Luau keyword.
fn field_access(name: &str) -> String {
    if is_luau_name(name) {
        format!(".{name}")
    } else {
        format!("[\"{name}\"]")
    }
}

/// `name` as a key in a table constructor: `name`, or `["name"]`.
fn field_key(name: &str) -> String {
    if is_luau_name(name) {
        name.to_string()
    } else {
        format!("[\"{name}\"]")
    }
}

/// Whether `name` can be written bare in Luau: a name that is no keyword.
/// An operator method's name, `+`, can't.
fn is_luau_name(name: &str) -> bool {
    let mut chars = name.chars();
    chars
        .next()
        .is_some_and(|c| c.is_ascii_alphabetic() || c == '_')
        && chars.all(|c| c.is_ascii_alphanumeric() || c == '_')
        && !LUAU_KEYWORDS.contains(&name)
}

/// Whether `name` is one of Luau's reserved words.
pub fn is_keyword(name: &str) -> bool {
    LUAU_KEYWORDS.contains(&name)
}

/// A `print` or `warn` written as a structured line on Roblox: its string's
/// pieces and each value's key, the value as written between its braces
/// (`Program::logged`). None for a line of plain text: a string without
/// values, one with more values than a string is built of at once, or a key
/// with a brace in it, which Roblox would take for the key's end.
fn logged(p: &Program, e: TExprId) -> Option<(bool, &[Piece], &[String])> {
    let TExprKind::Builtin(b @ (Builtin::Print | Builtin::Warn), args) = &p.expr(e).kind else {
        return None;
    };
    let keys = p.logged.get(&args[0])?;
    let TExprKind::Interp(pieces) = &p.expr(args[0]).kind else {
        return None;
    };
    let values = pieces
        .iter()
        .filter(|x| matches!(x, Piece::Value(_)))
        .count();
    (values == keys.len() && values <= PIECE && keys.iter().all(|k| !k.contains(['{', '}'])))
        .then_some((*b == Builtin::Warn, pieces.as_slice(), keys.as_slice()))
}

/// A number as Luau source that reads back to the same bits. Only finite
/// numbers reach here: the parser reads none other, and the optimizer folds
/// to none other.
pub fn number(n: f64) -> String {
    debug_assert!(n.is_finite());
    if n == n.trunc() && n.abs() < 1e21 {
        // Whole: all its digits, and `-0` keeps its sign.
        if n == 0.0 && n.is_sign_negative() {
            return "-0".into();
        }
        return format!("{n:.0}");
    }
    let s = format!("{n:?}");
    match s.strip_suffix(".0") {
        Some(whole) => whole.to_string(),
        None => s,
    }
}

/// Text inside a Luau string with values, between backticks.
fn interp_text(out: &mut String, s: &str) {
    for c in s.chars() {
        match c {
            '`' => out.push_str("\\`"),
            '{' => out.push_str("\\{"),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 || c as u32 == 0x7f => {
                let _ = write!(out, "\\{:03}", c as u32);
            }
            c => out.push(c),
        }
    }
}

/// A string as Luau writes it, in double quotes.
pub fn write_string(out: &mut String, s: &str) {
    string(out, s)
}

/// A string as Luau source, as the writer writes one.
pub fn quoted(s: &str) -> String {
    let mut out = String::new();
    string(&mut out, s);
    out
}

fn string(out: &mut String, s: &str) {
    out.push('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 || c as u32 == 0x7f => {
                let _ = write!(out, "\\{:03}", c as u32);
            }
            c => out.push(c),
        }
    }
    out.push('"');
}

/// A value struct's pool and the function that makes one: each value is
/// made once, kept while anything holds it, so two made with the same
/// values are the same table, and `==`, a map's keys and a set's values go
/// by value with no work of their own. The pool is keyed field by field, a
/// row a field (`runtime::VALUE_POOL`): a value made already is found by a
/// read a field, with no string and no table made.
fn value_pool(p: &Program, s: StructId, native: bool) -> String {
    let def = &p.structs[s as usize];
    let name = &def.name;
    let params: Vec<String> = (1..=def.fields.len()).map(|i| format!("v{i}")).collect();
    // A field that can be `nil` finds by a key of its own for it; every
    // other value is its own key, and a NaN, which no read finds, is found
    // by `rivet_value_find`.
    let mut keys: Vec<String> = def
        .fields
        .iter()
        .zip(&params)
        .map(|((_, ty, _), v)| match p.types.get(*ty) {
            Ty::Optional(_) => format!("if {v} == nil then rivet_value_none else {v}"),
            _ => v.clone(),
        })
        .collect();
    let mut found = params.clone();
    if keys.is_empty() {
        keys.push("true".into());
        found.push("true".into());
    }
    let fields: Vec<String> = def
        .fields
        .iter()
        .zip(&params)
        .map(|((n, _, _), v)| {
            if is_luau_name(n) {
                format!("{n} = {v}")
            } else {
                format!("[\"{n}\"] = {v}")
            }
        })
        .collect();
    let typed: Vec<String> = params.iter().map(|v| format!("{v}: any")).collect();
    let mut reads = String::new();
    let last = keys.len() - 1;
    for (i, k) in keys.iter().enumerate() {
        let from = if i == 0 {
            format!("rivet_pool_{name}[{k}]")
        } else {
            format!("row and row[{k}]")
        };
        let to = match (i == last, i == 0) {
            (true, _) => "local made",
            (false, true) => "local row",
            (false, false) => "row",
        };
        let _ = writeln!(reads, "\t{to} = {from}");
    }
    format!(
        "local rivet_pool_{name} = setmetatable({{}}, rivet_value_weak)\n\
         {}local function rivet_make_{name}({}): any\n\
         {reads}\
         \tif made == nil then\n\
         \t\tmade = rivet_value_find(rivet_pool_{name}, {{{}}}, {})\n\
         \tend\n\
         \treturn made\n\
         end",
        if native { NATIVE } else { "" },
        typed.join(", "),
        fields.join(", "),
        found.join(", ")
    )
}

/// The expressions that run often: those of a function written `@native`,
/// and those inside a loop, a loop's test or a list's function anywhere.
fn hot_exprs(p: &Program, native: &Native) -> HashSet<TExprId> {
    let mut out = HashSet::default();
    for f in native.fns() {
        p.each_expr_in_block(&p.fns[f as usize].body, &mut |e| {
            out.insert(e);
        });
    }
    for b in crate::effects::all_blocks(p) {
        for s in &b.stmts {
            if matches!(
                s,
                TStmt::While { .. } | TStmt::Range { .. } | TStmt::Each { .. }
            ) {
                p.each_expr_in_stmt(s, &mut |e| {
                    out.insert(e);
                });
            }
        }
    }
    for (e, _) in p.exprs.iter().enumerate() {
        if let Some(body) = p.in_place_fn(e as TExprId) {
            p.each_expr_in_block(body, &mut |x| {
                out.insert(x);
            });
        }
    }
    out
}

/// How many cases a list holds when it is every case of an enum whose cases
/// hold nothing, in order, as `Ore.cases` gives: each its case's number,
/// from 0.
pub(crate) fn every_case(p: &Program, list: TExprId) -> Option<usize> {
    let TExprKind::NewList(items) = &p.expr(list).kind else {
        return None;
    };
    let mut of = None;
    for (i, &x) in items.iter().enumerate() {
        let TExprKind::NewCase(e, c, vs) = &p.expr(x).kind else {
            return None;
        };
        if !vs.is_empty() || *c as usize != i || of.is_some_and(|o| o != *e) {
            return None;
        }
        of = Some(*e);
    }
    let e = of?;
    let def = &p.enums[e as usize];
    (!def.has_data() && def.cases.len() == items.len()).then_some(items.len())
}

/// At most this many value structs of constants are made once at the top of
/// a module, so they never take the locals a big game's own names need.
const MADE_ONCE: usize = 32;

/// The value structs made of constants alone that are made once at the top
/// of a module (`Storage::made_once`): each value's local and every place
/// it is written, one inside another first. One written straight at the
/// top level runs once anyway, and stays where it is.
fn made_once(p: &Program, reserved: &mut HashSet<String>) -> Vec<(String, Vec<TExprId>)> {
    // What the top level's own statements work out, outside any loop,
    // handler or function.
    let mut straight = HashSet::default();
    for s in &p.body.stmts {
        let mut todo = match s {
            TStmt::Let { value, .. } => vec![*value],
            TStmt::Expr { expr, .. } => vec![*expr],
            TStmt::Assign { place, value, .. } => match place {
                Place::Local(_) => vec![*value],
                Place::Field(o, _) => vec![*o, *value],
                Place::Index(o, k) | Place::ListIndex(o, k) => vec![*o, *k, *value],
            },
            _ => continue,
        };
        while let Some(e) = todo.pop() {
            straight.insert(e);
            todo.extend(p.children(e));
        }
    }
    let mut order = Vec::new();
    let mut seen = HashSet::default();
    let mut visit = |e: TExprId| {
        if seen.insert(e) {
            order.push(e);
        }
    };
    p.each_expr_in_block(&p.body, &mut visit);
    for f in &p.fns {
        p.each_expr_in_block(&f.body, &mut visit);
    }
    let mut out: Vec<(String, Vec<TExprId>)> = Vec::new();
    let mut by_key: HashMap<String, usize> = HashMap::default();
    for e in order {
        if !straight.contains(&e) {
            once_value(p, e, reserved, &mut out, &mut by_key);
        }
    }
    out
}

/// `e`'s place in `out` when it is a value struct of constants, after the
/// value structs inside it, or `None`.
fn once_value(
    p: &Program,
    e: TExprId,
    reserved: &mut HashSet<String>,
    out: &mut Vec<(String, Vec<TExprId>)>,
    by_key: &mut HashMap<String, usize>,
) -> Option<usize> {
    let TExprKind::NewStruct(s, fields) = &p.expr(e).kind else {
        return None;
    };
    let def = &p.structs[*s as usize];
    if !def.value {
        return None;
    }
    let mut key = format!("{s}(");
    // Whole numbers and bools name the local by its values, `Cell_2_m1`
    // for `Cell(x: 2, y: -1)`; anything else by its place.
    let mut named = Some(def.name.clone());
    for (n, _, _) in &def.fields {
        let v = fields.iter().find(|(f, _)| f == n)?.1;
        match &p.expr(v).kind {
            // `-0` and `0` are one key in a pool, which keeps the first
            // made: made at the top, the first could change.
            TExprKind::Number(x) if *x == 0.0 && x.is_sign_negative() => return None,
            TExprKind::Number(x) => {
                let _ = write!(key, "n{},", x.to_bits());
                if x.fract() == 0.0 && x.abs() < 1e9 {
                    let sign = if *x < 0.0 { "m" } else { "" };
                    named = named.map(|t| format!("{t}_{sign}{}", x.abs() as i64));
                } else {
                    named = None;
                }
            }
            TExprKind::Bool(b) => {
                let _ = write!(key, "b{b},");
                named = named.map(|t| format!("{t}_{b}"));
            }
            TExprKind::String(t) => {
                let _ = write!(key, "s{t:?},");
                named = None;
            }
            TExprKind::Nil => {
                key.push_str("nil,");
                named = None;
            }
            TExprKind::NewCase(en, c, vs) if vs.is_empty() && !p.enums[*en as usize].has_data() => {
                let _ = write!(key, "c{c},");
                named = None;
            }
            TExprKind::NewStruct(..) => {
                let at = once_value(p, v, reserved, out, by_key)?;
                let _ = write!(key, "v{at},");
                named = None;
            }
            _ => return None,
        }
    }
    if let Some(&at) = by_key.get(&key) {
        if !out[at].1.contains(&e) {
            out[at].1.push(e);
        }
        return Some(at);
    }
    if out.len() == MADE_ONCE {
        return None;
    }
    let base = named.unwrap_or_else(|| format!("{}_{}", def.name, out.len() + 1));
    let mut name = base.clone();
    let mut more = 1;
    while reserved.contains(&name) {
        more += 1;
        name = format!("{base}_{more}");
    }
    reserved.insert(name.clone());
    by_key.insert(key, out.len());
    out.push((name, vec![e]));
    Some(out.len() - 1)
}

/// Whether a value's text gives the same wherever in a line it stands: a
/// number, a string, `nil`, a new empty table.
fn is_constant_text(text: &str) -> bool {
    matches!(text, "nil" | "true" | "false" | "{}")
        || (is_plain_text(text) && !text.starts_with(|c: char| c.is_ascii_alphabetic() || c == '_'))
}

/// Luau text that reads nothing that can change: a number, a string, a
/// name, `true`, `false` or `nil`.
fn is_plain_text(text: &str) -> bool {
    let t = text.trim();
    t.parse::<f64>().is_ok()
        || (t.starts_with('"') && t.ends_with('"') && !t[1..t.len() - 1].contains('"'))
        || (!t.is_empty()
            && t.chars().all(|c| c.is_ascii_alphanumeric() || c == '_')
            && !t.starts_with(|c: char| c.is_ascii_digit()))
}

/// Calls `f` on every block a statement holds, however deep: a loop's body,
/// an `if`'s branches, a function's body, a handler's.
fn each_block_in_stmt(p: &Program, st: &TStmt, f: &mut dyn FnMut(&Block)) {
    fn block(p: &Program, b: &Block, f: &mut dyn FnMut(&Block)) {
        f(b);
        for st in &b.stmts {
            each_block_in_stmt(p, st, f);
        }
        if let Some(t) = b.tail {
            expr(p, t, f);
        }
    }
    fn expr(p: &Program, e: TExprId, f: &mut dyn FnMut(&Block)) {
        for c in p.children(e) {
            expr(p, c, f);
        }
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for arm in arms {
                if let Some(g) = arm.guard {
                    expr(p, g, f);
                }
            }
        }
        for b in p.inner_blocks(e) {
            block(p, b, f);
        }
    }
    let (exprs, blocks): (Vec<TExprId>, Vec<&Block>) = match st {
        TStmt::Let { value, .. } => (vec![*value], vec![]),
        TStmt::Expr { expr, .. } => (vec![*expr], vec![]),
        TStmt::Assign { place, value, .. } => {
            let mut v = match place {
                Place::Local(_) => vec![],
                Place::Field(o, _) => vec![*o],
                Place::Index(o, k) | Place::ListIndex(o, k) => vec![*o, *k],
            };
            v.push(*value);
            (v, vec![])
        }
        TStmt::While { cond, body, .. } => (vec![*cond], vec![body]),
        TStmt::Range { from, to, body, .. } => (vec![*from, *to], vec![body]),
        TStmt::Each { list, body, .. } => (vec![*list], vec![body]),
        TStmt::On {
            signal,
            until,
            body,
            ..
        } => (std::iter::once(*signal).chain(*until).collect(), vec![body]),
        TStmt::After {
            delay, until, body, ..
        } => (std::iter::once(*delay).chain(*until).collect(), vec![body]),
        TStmt::Spawn { until, body, .. } => (until.iter().copied().collect(), vec![body]),
        TStmt::Client { body, .. } | TStmt::Defer { body, .. } => (vec![], vec![body]),
        TStmt::Fn { f: id, .. } => (vec![], vec![&p.fns[*id as usize].body]),
    };
    for e in exprs {
        expr(p, e, f);
    }
    for b in blocks {
        block(p, b, f);
    }
}

/// One binding of an action's, as the Luau table `rivet_input` sets on an
/// `InputBinding`.
/// A `vr:` button's binding, or `false` for `vr: nil`, none in a headset.
fn vr_table(k: &Option<Keys>) -> String {
    match k {
        Some(k) => key_table(k),
        None => "false".into(),
    }
}

fn key_table(k: &Keys) -> String {
    match k {
        Keys::One(k) => format!("{{ KeyCode = Enum.KeyCode.{k} }}"),
        Keys::Two(m, p) => format!("{{ Down = Enum.KeyCode.{m}, Up = Enum.KeyCode.{p} }}"),
        Keys::Four(u, l, dn, r) => format!(
            "{{ Up = Enum.KeyCode.{u}, Left = Enum.KeyCode.{l}, Down = Enum.KeyCode.{dn}, Right = Enum.KeyCode.{r} }}"
        ),
    }
}

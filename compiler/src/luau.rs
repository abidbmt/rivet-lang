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

use std::collections::{HashMap, HashSet};
use std::fmt::Write as _;

use crate::linemap::LineMap;
use crate::source::SourceFile;
use crate::typed::*;
use crate::types::{NEVER, Ty};

pub use crate::typed::Side;

pub struct Luau {
    pub text: String,
    pub map: LineMap,
    /// It uses Roblox, so it runs only there, not on Luau's command line.
    pub roblox: bool,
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
    "typeof",
    "type",
    "vector",
    "os",
    "pcall",
    "tostring",
    "warn",
];

pub fn write(program: &Program, file: &SourceFile, header: &str) -> Luau {
    write_side(program, file, header, Side::Server)
}

/// Whether any of the program runs on each player's client.
pub fn has_client(program: &Program) -> bool {
    program
        .body
        .stmts
        .iter()
        .any(|s| belongs(program, s, Side::Client))
}

/// Whether a top-level statement is written into this side's module.
fn belongs(p: &Program, s: &TStmt, side: Side) -> bool {
    match s {
        TStmt::Client { .. } => side == Side::Client,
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
pub fn write_side(program: &Program, file: &SourceFile, header: &str, side: Side) -> Luau {
    let mut reserved = reserved_names(program);
    // Names the written Luau makes for itself.
    let remotes: Vec<FnId> = (0..program.fns.len() as FnId)
        .filter(|&f| program.fns[f as usize].remote != Remote::No)
        .collect();
    let mut remote_names = vec![None; program.fns.len()];
    for &f in &remotes {
        let n = format!("remote_{}", program.fns[f as usize].name);
        reserved.insert(n.clone());
        remote_names[f as usize] = Some(n);
    }
    let mut case_consts = HashMap::new();
    for e in &program.exprs {
        if let TExprKind::NewCase(en, c, vs) = &e.kind
            && vs.is_empty()
            && program.enums[*en as usize].has_data()
        {
            let def = &program.enums[*en as usize];
            let n = format!("{}_{}", def.name, def.cases[*c as usize].name);
            reserved.insert(n.clone());
            case_consts.insert((*en, *c), n);
        }
    }
    let saved_names: Vec<String> = program
        .structs
        .iter()
        .map(|s| {
            if s.saved {
                reserved.insert(s.name.clone());
            }
            s.name.clone()
        })
        .collect();
    for n in [
        "rivet_past_end",
        "rivet_saved",
        "rivet_saved_start",
        "rivet_remotes",
    ] {
        reserved.insert(n.to_string());
    }
    let fn_names: Vec<String> = program
        .fns
        .iter()
        .map(|f| free_name(&f.name, &reserved, &HashSet::new()))
        .collect();
    // A local never takes a function's name: the functions are named at the
    // top, and a local of the same name would hide one.
    let mut for_locals = reserved.clone();
    for_locals.extend(fn_names.iter().cloned());
    let names = local_names(program, &for_locals);
    let body = Block {
        stmts: program
            .body
            .stmts
            .iter()
            .filter(|s| belongs(program, s, side))
            .cloned()
            .collect(),
        tail: None,
    };
    let mut w = Writer {
        p: program,
        names,
        fn_names,
        early: HashSet::new(),
        file,
        text: String::new(),
        map: LineMap::new(&file.name),
        indent: 0,
        temps: 0,
        at: 0,
        side,
        remote_names,
        case_consts,
        saved_names,
    };
    // Luau's level 2 inlines local functions. Live games run at 2 already, and
    // Studio's tests at 1 unless a script asks (decisions.md).
    w.line("--!optimize 2");
    w.line(header);
    let mut used = Vec::new();
    for s in &body.stmts {
        program.each_expr_in_stmt(s, &mut |e| used.push(e));
    }
    for s in services(program, &used) {
        w.line(&format!("local {s} = game:GetService(\"{s}\")"));
    }
    let past_end = used
        .iter()
        .any(|&e| matches!(program.expr(e).kind, TExprKind::ListIndex(..)))
        || has_list_write(program, &body);
    if past_end {
        w.lines(crate::runtime::PAST_END);
    }
    // The cases this side writes, and the defaults of the structs it makes.
    let mut wanted = HashSet::new();
    let mut note = |e: TExprId| {
        if let TExprKind::NewCase(en, c, vs) = &program.expr(e).kind
            && vs.is_empty()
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
    for st in &program.structs {
        if side == Side::Server
            && let Some(f) = st.fresh
        {
            program.each_expr(f, &mut note);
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
    if !remotes.is_empty() {
        w.remotes(&remotes);
    }
    let saved: Vec<StructId> = (0..program.structs.len() as StructId)
        .filter(|&s| program.structs[s as usize].saved)
        .collect();
    if side == Side::Server && !saved.is_empty() {
        w.lines(crate::runtime::SAVED);
        for &s in &saved {
            w.saved(s);
        }
    }
    // A function that nothing above it names is written `local function`,
    // which Luau can inline and calls faster. The rest are named first, so the
    // file's functions can call each other in any order.
    w.early = named_early(program, &body);
    let top_fns: Vec<String> = body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Fn { f, .. } if w.early.contains(f) => Some(w.fn_names[*f as usize].clone()),
            _ => None,
        })
        .collect();
    if !top_fns.is_empty() {
        w.line(&format!("local {}", top_fns.join(", ")));
    }
    w.block(&body, &Tail::Discard);
    w.at = 0;
    if side == Side::Server && !saved.is_empty() {
        // Players load only once the top level has run, so every `on
        // Progress.loaded` hears each of them.
        let kinds: Vec<&str> = saved
            .iter()
            .map(|&s| w.saved_names[s as usize].as_str())
            .collect();
        w.line(&format!("rivet_saved_start({{{}}})", kinds.join(", ")));
    }
    // A ModuleScript must give exactly one value.
    w.line("return nil");
    Luau {
        text: w.text,
        map: w.map,
        roblox: uses_roblox(program) || side == Side::Client,
    }
}

/// Whether a block writes a list's place, `list[i] = v`.
fn has_list_write(p: &Program, b: &Block) -> bool {
    let mut found = false;
    fn walk(p: &Program, b: &Block, found: &mut bool) {
        for s in &b.stmts {
            match s {
                TStmt::Assign {
                    place: Place::ListIndex(..),
                    ..
                } => *found = true,
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. }
                | TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Client { body, .. } => walk(p, body, found),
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

/// Whether the program needs Roblox to run: an Instance, a service, an
/// event, a Roblox global, data type or enum.
/// The top-level functions that some code above their own declaration names.
fn named_early(p: &Program, body: &Block) -> HashSet<FnId> {
    let mut declared = HashSet::new();
    let mut early = HashSet::new();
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
    p.exprs.iter().any(|e| match &e.kind {
        TExprKind::Service(_)
        | TExprKind::NewInstance(..)
        | TExprKind::EnumItem(..)
        | TExprKind::Method(..)
        | TExprKind::AsClass(..)
        | TExprKind::FireAll(..)
        | TExprKind::SavedOf(..)
        | TExprKind::SavedLoaded(_) => true,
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
        TStmt::On { .. } | TStmt::After { .. } | TStmt::Client { .. } => true,
        TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
            has_roblox_stmt(body)
        }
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
            _ => {}
        }
    }
    r
}

/// `name`, or `name_`, `name__`... until it is neither reserved nor another
/// Rivet name, nor the shape of a temporary.
fn free_name(name: &str, reserved: &HashSet<String>, rivet: &HashSet<&str>) -> String {
    let is_temp =
        |n: &str| n.len() > 1 && n.starts_with('_') && n[1..].bytes().all(|b| b.is_ascii_digit());
    if !reserved.contains(name) && !is_temp(name) {
        return name.to_string();
    }
    let mut n = format!("{name}_");
    while reserved.contains(&n) || rivet.contains(n.as_str()) {
        n.push('_');
    }
    n
}

fn local_names(p: &Program, reserved: &HashSet<String>) -> Vec<String> {
    let rivet: HashSet<&str> = p
        .locals
        .iter()
        .map(|l| l.name.as_str())
        .chain(p.fns.iter().map(|f| f.name.as_str()))
        .collect();
    p.locals
        .iter()
        .map(|l| {
            if l.name == "_" {
                "_".to_string()
            } else {
                free_name(&l.name, reserved, &rivet)
            }
        })
        .collect()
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

/// What a block's last value is for.
enum Tail {
    /// Nothing: it runs for its effects.
    Discard,
    /// `return` it.
    Return,
    /// Put it in this local.
    Assign(String),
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

/// A Luau expression and how tightly it binds.
struct Val {
    text: String,
    prec: u8,
}

impl Val {
    fn atom(text: String) -> Val {
        Val { text, prec: P_ATOM }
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
    names: Vec<String>,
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
    /// Each saved struct's Luau name, by struct.
    saved_names: Vec<String>,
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
                self.line(&format!("local {n} = Instance.new(\"RemoteEvent\")"));
                self.line(&format!("{n}.Name = \"{name}\""));
                self.line(&format!("{n}.Parent = rivet_remotes"));
            }
            self.line("rivet_remotes.Parent = game:GetService(\"ReplicatedStorage\")");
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
            }
        }
    }

    /// A saved struct's registration: its name, a fresh one, and the type of
    /// each field, which a load checks.
    fn saved(&mut self, s: StructId) {
        let def = &self.p.structs[s as usize];
        let name = self.saved_names[s as usize].clone();
        let shape: Vec<String> = def
            .fields
            .iter()
            .map(|(n, t, _)| {
                let kind = match self.p.types.get(*t) {
                    Ty::Int => "int",
                    Ty::Number => "number",
                    Ty::String => "string",
                    _ => "bool",
                };
                if is_luau_name(n) {
                    format!("{n} = \"{kind}\"")
                } else {
                    format!("[\"{n}\"] = \"{kind}\"")
                }
            })
            .collect();
        let fresh = def.fresh.unwrap();
        self.line(&format!(
            "local {name} = rivet_saved(\"{}\", function()",
            def.name
        ));
        self.indent += 1;
        let v = self.value(fresh);
        self.line(&format!("return {}", v.text));
        self.indent -= 1;
        self.line(&format!("end, {{{}}})", shape.join(", ")));
    }

    /// The test a server runs on a value a client sent, which must hold for
    /// the remote to run.
    fn check(&self, ty: crate::types::TypeId, v: &str) -> String {
        let api = crate::roblox::api();
        match self.p.types.get(ty) {
            Ty::Int => format!("type({v}) == \"number\" and {v} // 1 == {v} and {v} * 0 == 0"),
            Ty::Number => format!("type({v}) == \"number\" and {v} * 0 == 0"),
            Ty::String => format!("type({v}) == \"string\""),
            Ty::Bool => format!("type({v}) == \"boolean\""),
            Ty::Data(d) => {
                let name = &api.datatypes[*d as usize].name;
                match name.as_str() {
                    "Vector3" => {
                        format!("typeof({v}) == \"Vector3\" and ({v}.X + {v}.Y + {v}.Z) * 0 == 0")
                    }
                    "Vector2" => format!("typeof({v}) == \"Vector2\" and ({v}.X + {v}.Y) * 0 == 0"),
                    _ => format!("typeof({v}) == \"{name}\""),
                }
            }
            Ty::Enum(e) => {
                let name = &api.enums[*e as usize].name;
                format!("typeof({v}) == \"EnumItem\" and {v}.EnumType == Enum.{name}")
            }
            Ty::Class(c) => {
                let name = &api.classes[*c as usize].name;
                format!("typeof({v}) == \"Instance\" and {v}:IsA(\"{name}\")")
            }
            Ty::OwnEnum(e) => {
                let cases: Vec<String> = self.p.enums[*e as usize]
                    .cases
                    .iter()
                    .map(|c| format!("{v} == \"{}\"", c.name))
                    .collect();
                cases.join(" or ")
            }
            Ty::Optional(t) => format!("{v} == nil or {}", self.check(*t, v)),
            _ => "true".into(),
        }
    }

    fn line(&mut self, text: &str) {
        for _ in 0..self.indent {
            self.text.push('\t');
        }
        self.text.push_str(text);
        self.text.push('\n');
        self.map.push(self.at);
    }

    fn rivet_line(&self, e: TExprId) -> u32 {
        self.file.line(self.p.expr(e).span.start)
    }

    fn temp(&mut self) -> String {
        self.temps += 1;
        format!("_{}", self.temps)
    }

    // ---- What needs statements ----

    /// Whether writing `e` takes statements before the line that uses it.
    fn needs_stmts(&self, e: TExprId) -> bool {
        let x = self.p.expr(e);
        match &x.kind {
            TExprKind::NewInstance(..)
            | TExprKind::Return(_)
            | TExprKind::Break
            | TExprKind::Continue
            | TExprKind::Match { .. }
            | TExprKind::Push(..)
            | TExprKind::Clear(_)
            | TExprKind::Retain(..) => true,
            TExprKind::Closure { .. } => false,
            TExprKind::If {
                cond,
                bind,
                then,
                els,
            } => {
                bind.is_some()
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
            TExprKind::Coalesce(..) if self.or_form(e) => false,
            TExprKind::Coalesce(a, b) => {
                !self.stable(*a)
                    || self.needs_stmts(*b)
                    || self.p.expr(*b).ty == NEVER
                    || self.needs_stmts(*a)
            }
            TExprKind::AsClass(v, _) => !self.stable(*v),
            TExprKind::Binary(BinOp::And | BinOp::Or, a, b) => {
                self.needs_stmts(*a) || self.needs_stmts(*b)
            }
            _ => self.p.children(e).into_iter().any(|c| self.needs_stmts(c)),
        }
    }

    /// A branch that is one value and nothing else, which a Luau
    /// `if ... then ... else` expression can hold.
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
        let same = match (place, &self.p.expr(*current).kind) {
            (Place::Local(l), TExprKind::Local(m)) => l == m && !self.p.has_effects(*rhs),
            (Place::Field(o, f), TExprKind::Field(p, g)) => o == p && f == g,
            _ => false,
        };
        same.then_some((op, *rhs))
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
            && self.p.expr(*b).ty != NEVER
    }

    /// An expression whose value statements written before it cannot change,
    /// and which is cheap to read twice.
    fn stable(&self, e: TExprId) -> bool {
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
            _ => false,
        }
    }

    /// An expression that may be worked out a second time, on the way to an
    /// error, and gives the same value: it has no effects and nothing runs
    /// between the two.
    fn rereadable(&self, e: TExprId) -> bool {
        match &self.p.expr(e).kind {
            TExprKind::Number(_) | TExprKind::Local(_) => true,
            TExprKind::Field(o, _) => {
                matches!(self.p.types.get(self.p.expr(*o).ty), Ty::Struct(_)) && self.rereadable(*o)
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

    /// Writes several values that run in order. If a later one needs
    /// statements, the earlier ones go into locals first.
    fn values(&mut self, es: &[TExprId]) -> Vec<Val> {
        let last = es.iter().rposition(|&e| self.needs_stmts(e));
        let mut out = Vec::new();
        for (i, &e) in es.iter().enumerate() {
            let v = self.value(e);
            if last.is_some_and(|l| i < l) && !self.stable(e) {
                let t = self.temp();
                self.line(&format!("local {t} = {}", v.text));
                out.push(Val::atom(t));
            } else {
                out.push(v);
            }
        }
        out
    }

    // ---- Blocks and statements ----

    fn block(&mut self, b: &Block, tail: &Tail) {
        let n = b.stmts.len();
        for (i, s) in b.stmts.iter().enumerate() {
            let last = i + 1 == n && b.tail.is_none();
            self.stmt(s, last);
        }
        if let Some(t) = b.tail {
            self.tail(t, tail);
        }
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
            && (self.needs_stmts(e) || !matches!(tail, Tail::Return))
        {
            self.if_stmt(*cond, *bind, then, els.as_ref(), tail);
        } else if let TExprKind::Match { scrutinee, arms } = &x.kind {
            self.match_stmt(*scrutinee, arms, tail);
        } else {
            match tail {
                Tail::Discard => self.expr_stmt(e, true),
                Tail::Return => {
                    let v = self.value(e);
                    self.line(&format!("return {}", v.text));
                }
                Tail::Assign(name) => {
                    let v = self.value(e);
                    self.line(&format!("{name} = {}", v.text));
                }
            }
        }
        self.at = saved;
    }

    fn stmt(&mut self, s: &TStmt, last: bool) {
        self.at = self.file.line(s.span().start);
        match s {
            TStmt::Let { local, value, .. } => self.let_(*local, *value),
            TStmt::Expr { expr, .. } => self.expr_stmt(*expr, last),
            TStmt::Assign { place, value, .. } => {
                if let Some((op, rhs)) = self.compound(place, *value) {
                    let target = match place {
                        Place::Field(o, f) => {
                            format!("{}{}", self.value(*o).at(P_ATOM), field_access(f))
                        }
                        _ => self.place_name(place),
                    };
                    let v = self.value(rhs);
                    self.line(&format!("{target} {op}= {}", v.text));
                    return;
                }
                let (target, v) = match place {
                    Place::Local(l) => (self.names[*l as usize].clone(), self.value(*value)),
                    Place::Field(o, f) => {
                        let mut vs = self.values(&[*o, *value]);
                        let v = vs.pop().unwrap();
                        let o = vs.pop().unwrap();
                        (format!("{}{}", o.at(P_ATOM), field_access(f)), v)
                    }
                    Place::Index(o, k) => {
                        let mut vs = self.values(&[*o, *k, *value]);
                        let v = vs.pop().unwrap();
                        let k = vs.pop().unwrap();
                        let o = vs.pop().unwrap();
                        (format!("{}[{}]", o.at(P_ATOM), k.text), v)
                    }
                    Place::ListIndex(o, k) => {
                        // The place must hold a value already: a list has no
                        // holes. The value is worked out before the test.
                        let vs = self.values(&[*o, *k, *value]);
                        let mut it = vs.into_iter();
                        let (ov, kv, vv) =
                            (it.next().unwrap(), it.next().unwrap(), it.next().unwrap());
                        let o = self.held(*o, ov);
                        let k = self.held(*k, kv);
                        let v = if self.p.has_effects(*value) && !self.stable(*value) {
                            let t = self.temp();
                            self.line(&format!("local {t} = {}", vv.text));
                            Val::atom(t)
                        } else {
                            vv
                        };
                        self.line(&format!(
                            "if {o}[{k}] == nil then rivet_past_end({o}, {k}) end"
                        ));
                        (format!("{o}[{k}]"), v)
                    }
                };
                self.line(&format!("{target} = {}", v.text));
            }
            TStmt::While { cond, body, .. } => {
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
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end");
            }
            TStmt::Range {
                var,
                from,
                to,
                body,
                ..
            } => {
                let vs = self.values(&[*from, *to]);
                let name = var.map_or("_".to_string(), |l| self.names[l as usize].clone());
                self.line(&format!("for {name} = {}, {} do", vs[0].text, vs[1].text));
                self.indent += 1;
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end");
            }
            TStmt::Each {
                var, list, body, ..
            } => {
                let l = self.value(*list);
                let name = var.map_or("_".to_string(), |v| self.names[v as usize].clone());
                self.line(&format!("for _, {name} in {} do", l.text));
                self.indent += 1;
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end");
            }
            TStmt::Fn { f, .. } => {
                let func = &self.p.fns[*f as usize];
                let params: Vec<&str> = func
                    .params
                    .iter()
                    .map(|&l| self.names[l as usize].as_str())
                    .collect();
                let head = format!(
                    "{}function {}({})",
                    if self.early.contains(f) { "" } else { "local " },
                    self.fn_names[*f as usize],
                    params.join(", ")
                );
                self.line(&head);
                self.indent += 1;
                let tail = if func.ret == crate::types::UNIT {
                    Tail::Discard
                } else {
                    Tail::Return
                };
                self.block(&func.body, &tail);
                self.indent -= 1;
                self.line("end");
                self.connect_remote(*f);
            }
            TStmt::Client { body, .. } => {
                // `return` leaves the block, so a block that has one is a
                // function, called at once.
                let mut leaves = false;
                self.p.each_expr_in_block(body, &mut |e| {
                    if matches!(self.p.expr(e).kind, TExprKind::Return(_)) {
                        leaves = true;
                    }
                });
                self.line("do");
                self.indent += 1;
                if leaves {
                    let t = self.temp();
                    self.line(&format!("local function {t}()"));
                    self.indent += 1;
                    self.block(body, &Tail::Discard);
                    self.indent -= 1;
                    self.line("end");
                    self.line(&format!("{t}()"));
                } else {
                    self.block(body, &Tail::Discard);
                }
                self.indent -= 1;
                self.line("end");
            }
            TStmt::On {
                signal,
                params,
                body,
                ..
            } => {
                let s = self.value(*signal);
                let params: Vec<&str> = params
                    .iter()
                    .map(|&l| self.names[l as usize].as_str())
                    .collect();
                let head = format!("{}:Connect(function({})", s.at(P_ATOM), params.join(", "));
                self.line(&head);
                self.indent += 1;
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end)");
            }
            TStmt::After { delay, body, .. } => {
                let d = self.value(*delay);
                self.line(&format!("task.delay({}, function()", d.text));
                self.indent += 1;
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end)");
            }
        }
    }

    /// A value that is read twice: as it is when it is stable, else in a
    /// local first.
    fn held(&mut self, e: TExprId, v: Val) -> String {
        if self.stable(e) {
            v.at(P_ATOM)
        } else {
            let t = self.temp();
            self.line(&format!("local {t} = {}", v.text));
            t
        }
    }

    /// The side that runs a remote hears it: a server checks each value a
    /// client sends, and drops the call if one does not fit.
    fn connect_remote(&mut self, f: FnId) {
        let func = &self.p.fns[f as usize];
        let Some(remote) = self.remote_names[f as usize].clone() else {
            return;
        };
        let name = self.fn_names[f as usize].clone();
        match (func.remote, self.side) {
            (Remote::Server, Side::Server) => {
                let params: Vec<String> = func
                    .params
                    .iter()
                    .map(|&l| self.names[l as usize].clone())
                    .collect();
                self.line(&format!(
                    "{remote}.OnServerEvent:Connect(function({})",
                    params.join(", ")
                ));
                self.indent += 1;
                for (&l, n) in func.params.iter().zip(&params).skip(1) {
                    let test = self.check(self.p.locals[l as usize].ty, n);
                    self.line(&format!("if not ({test}) then"));
                    self.indent += 1;
                    self.line("return");
                    self.indent -= 1;
                    self.line("end");
                }
                self.line(&format!("{name}({})", params.join(", ")));
                self.indent -= 1;
                self.line("end)");
            }
            (Remote::Client, Side::Client) => {
                self.line(&format!("{remote}.OnClientEvent:Connect({name})"));
            }
            _ => {}
        }
    }

    fn let_(&mut self, local: LocalId, value: TExprId) {
        let name = self.names[local as usize].clone();
        if self.mentions(value, &name, local) {
            // The value reads an outer local of the same Luau name, which the
            // new local would hide while its value is worked out.
            let v = self.value(value);
            self.line(&format!("local {name} = {}", v.text));
        } else {
            self.bind(&name, value, true);
        }
    }

    /// Whether `e` reads a local other than `own` whose Luau name is `name`.
    fn mentions(&self, e: TExprId, name: &str, own: LocalId) -> bool {
        let mut found = false;
        self.p.each_expr(e, &mut |x| {
            if let TExprKind::Local(l) = self.p.expr(x).kind
                && l != own
                && self.names[l as usize] == name
            {
                found = true;
            }
        });
        found
    }

    /// Puts `value` in the local `name`, declaring it first if `declare`.
    /// Values that take statements are written straight into the local.
    fn bind(&mut self, name: &str, value: TExprId, declare: bool) {
        let lhs = if declare {
            format!("local {name}")
        } else {
            name.to_string()
        };
        let x = self.p.expr(value);
        match &x.kind {
            TExprKind::NewInstance(class, props) => self.new_instance(&lhs, name, class, props),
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
                let test = if optional {
                    format!("if {name} ~= nil and not {name}:IsA(\"{class}\") then")
                } else {
                    format!("if not {name}:IsA(\"{class}\") then")
                };
                self.line(&test);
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
            } if self.needs_stmts(value) => {
                if declare {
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
                if declare {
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
    fn new_instance(&mut self, decl: &str, name: &str, class: &str, props: &[(String, TExprId)]) {
        self.line(&format!("{decl} = Instance.new(\"{class}\")"));
        let saved = self.at;
        let mut parent = None;
        for (prop, v) in props {
            if prop == "Parent" {
                parent = Some(*v);
                continue;
            }
            self.at = self.rivet_line(*v);
            let val = self.value(*v);
            self.line(&format!("{name}{} = {}", field_access(prop), val.text));
        }
        if let Some(v) = parent {
            self.at = self.rivet_line(v);
            let val = self.value(v);
            self.line(&format!("{name}.Parent = {}", val.text));
        }
        self.at = saved;
    }

    /// An expression on its own line, run for what it does.
    fn expr_stmt(&mut self, e: TExprId, last: bool) {
        let x = self.p.expr(e);
        match &x.kind {
            TExprKind::Return(_) | TExprKind::Break | TExprKind::Continue => {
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
            TExprKind::Push(l, v) => {
                let vs = self.values(&[*l, *v]);
                self.line(&format!("table.insert({}, {})", vs[0].text, vs[1].text));
            }
            TExprKind::Clear(l) => {
                let v = self.value(*l);
                self.line(&format!("table.clear({})", v.text));
            }
            TExprKind::Retain(l, keep) => self.retain(*l, *keep),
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
            TExprKind::Remove(m, k) => {
                let vs = self.values(&[*m, *k]);
                self.line(&format!("{}[{}] = nil", vs[0].text, vs[1].text));
            }
            TExprKind::Call(..)
            | TExprKind::Method(..)
            | TExprKind::Static(..)
            | TExprKind::Builtin(..)
            | TExprKind::FireAll(..) => {
                let v = self.value(e);
                self.line(&v.text);
            }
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

    /// `return`, `break` or `continue`. Luau wants each last in its block,
    /// so one that is not gets a `do ... end` of its own.
    fn jump_or_value(&mut self, e: TExprId, last: bool) {
        let text = match &self.p.expr(e).kind {
            TExprKind::Return(None) => "return".to_string(),
            TExprKind::Return(Some(v)) => {
                let v = self.value(*v);
                format!("return {}", v.text)
            }
            TExprKind::Break => "break".to_string(),
            TExprKind::Continue => "continue".to_string(),
            _ => {
                // Something that never gives a value, such as `x ?? return`.
                self.expr_stmt(e, last);
                return;
            }
        };
        if last {
            self.line(&text);
        } else {
            self.line(&format!("do {text} end"));
        }
    }

    fn if_stmt(
        &mut self,
        cond: TExprId,
        bind: Option<LocalId>,
        then: &Block,
        els: Option<&Block>,
        tail: &Tail,
    ) {
        match bind {
            Some(l) => {
                self.let_(l, cond);
                let name = self.names[l as usize].clone();
                self.line(&format!("if {name} ~= nil then"));
            }
            None => {
                let c = self.value(cond);
                self.line(&format!("if {} then", c.text));
            }
        }
        self.if_rest(then, els, tail);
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
        let v = self.value(scrutinee);
        let sv = self.held(scrutinee, v);
        let en = match self.p.types.get(sty) {
            Ty::OwnEnum(e) => Some(*e),
            _ => None,
        };
        let data = en.is_some_and(|e| self.p.enums[e as usize].has_data());
        let tag = if data
            && arms
                .iter()
                .any(|a| a.pats.iter().any(|p| matches!(p, Pattern::Case(..))))
        {
            let t = self.temp();
            self.line(&format!("local {t} = {sv}[1]"));
            t
        } else {
            sv.clone()
        };
        // An unguarded last arm takes what is left, since the checker found
        // every case handled.
        let total = matches!(self.p.types.get(sty), Ty::OwnEnum(_) | Ty::Bool);
        // Each `if` chain still open, and whether it sits in an `else` of the
        // one before.
        let mut levels: Vec<bool> = Vec::new();
        let mut chain = false;
        let n = arms.len();
        for (i, arm) in arms.iter().enumerate() {
            let any = arm.pats.iter().any(|p| matches!(p, Pattern::Any));
            if arm.guard.is_none() && (any || (i + 1 == n && total)) {
                if chain {
                    self.line("else");
                } else {
                    self.line("do");
                    levels.push(false);
                }
                self.indent += 1;
                self.arm_body(arm, &sv, tail);
                self.indent -= 1;
                break;
            }
            let pat = (!any).then(|| self.pat_cond(&arm.pats, &sv, &tag, en));
            let simple = arm.guard.is_none_or(|g| !self.needs_stmts(g));
            if simple {
                let g = arm.guard.map(|g| self.guard_text(arm, g, &sv));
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
                self.arm_body(arm, &sv, tail);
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
                self.declare_binds(arm, &sv, None);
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
                self.arm_body(arm, &sv, tail);
                self.indent -= 1;
            }
        }
        while let Some(nested) = levels.pop() {
            self.line("end");
            if nested {
                self.indent -= 1;
            }
        }
    }

    /// The test that an arm's patterns fit.
    fn pat_cond(&mut self, pats: &[Pattern], sv: &str, tag: &str, en: Option<EnumId>) -> Val {
        let mut parts = Vec::new();
        for p in pats {
            match p {
                Pattern::Case(c, _) => {
                    let name = &self.p.enums[en.unwrap() as usize].cases[*c as usize].name;
                    parts.push(format!("{tag} == \"{name}\""));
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
    fn arm_names(&self, arm: &Arm, sv: &str, reads: Option<&Block>) -> Vec<(LocalId, String)> {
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
                        out.push((*l, format!("{sv}[{}]", k + 2)));
                    }
                }
            }
        }
        out
    }

    fn declare_binds(&mut self, arm: &Arm, sv: &str, reads: Option<&Block>) {
        let binds = self.arm_names(arm, sv, reads);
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

    fn arm_body(&mut self, arm: &Arm, sv: &str, tail: &Tail) {
        self.declare_binds(arm, sv, Some(&arm.body));
        self.block(&arm.body, tail);
    }

    /// A guard with no lines of its own, reading the case's values in place.
    fn guard_text(&mut self, arm: &Arm, g: TExprId, sv: &str) -> Val {
        let binds = self.arm_names(arm, sv, None);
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

    /// `list.retain(keep)`: the kept values move down in order, and the
    /// places left over are cleared. A function value written in place is
    /// written into the loop.
    fn retain(&mut self, list: TExprId, keep: TExprId) {
        let inline = match &self.p.expr(keep).kind {
            TExprKind::Closure { params, body }
                if params.len() == 1
                    && body.stmts.is_empty()
                    && body.tail.is_some_and(|t| !self.needs_stmts(t)) =>
            {
                Some((params[0], body.tail.unwrap()))
            }
            _ => None,
        };
        self.line("do");
        self.indent += 1;
        let lv = self.value(list);
        let l = self.held(list, lv);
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
        self.line(&format!("for {i} = 1, #{l} do"));
        self.indent += 1;
        let item = match inline {
            Some((param, body)) => {
                let pn = self.names[param as usize].clone();
                self.line(&format!("local {pn} = {l}[{i}]"));
                let c = self.value(body);
                self.line(&format!("if {} then", c.text));
                pn
            }
            None => {
                let v = self.temp();
                self.line(&format!("local {v} = {l}[{i}]"));
                self.line(&format!("if {f}({v}) then"));
                v
            }
        };
        self.indent += 1;
        self.line(&format!("{n} += 1"));
        self.line(&format!("{l}[{n}] = {item}"));
        self.indent -= 1;
        self.line("end");
        self.indent -= 1;
        self.line("end");
        self.line(&format!("for {i} = #{l}, {n} + 1, -1 do"));
        self.indent += 1;
        self.line(&format!("{l}[{i}] = nil"));
        self.indent -= 1;
        self.line("end");
        self.indent -= 1;
        self.line("end");
    }

    // ---- Expressions ----

    /// Writes `e` as a Luau expression, writing first any statements it needs.
    fn value(&mut self, e: TExprId) -> Val {
        let x = self.p.expr(e);
        match &x.kind {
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
            TExprKind::Binary(op, a, b) => {
                let (sym, prec) = op_info(*op);
                let vs = self.values(&[*a, *b]);
                let mut vs = vs.into_iter();
                let (va, vb) = (vs.next().unwrap(), vs.next().unwrap());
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
            TExprKind::Not(a) => {
                let v = self.value(*a);
                Val {
                    text: format!("not {}", v.at(P_UNARY)),
                    prec: P_UNARY,
                }
            }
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
            TExprKind::Call(f, args)
                if let TExprKind::Fn(fid) = self.p.expr(*f).kind
                    && self.p.fns[fid as usize].remote != Remote::No =>
            {
                let vs = self.values(args);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                let r = self.remote_names[fid as usize].clone().unwrap();
                let how = if self.p.fns[fid as usize].remote == Remote::Server {
                    "FireServer"
                } else {
                    "FireClient"
                };
                Val::atom(format!("{r}:{how}({})", args.join(", ")))
            }
            TExprKind::Call(f, args) => {
                let mut all = vec![*f];
                all.extend(args);
                let vs = self.values(&all);
                let mut it = vs.into_iter();
                let f = it.next().unwrap().at(P_ATOM);
                let args: Vec<String> = it.map(|v| v.text).collect();
                Val::atom(format!("{f}({})", args.join(", ")))
            }
            TExprKind::Method(o, name, args) => {
                let mut all = vec![*o];
                all.extend(args);
                let vs = self.values(&all);
                let mut it = vs.into_iter();
                let o = it.next().unwrap().at(P_ATOM);
                let args: Vec<String> = it.map(|v| v.text).collect();
                Val::atom(format!("{o}:{name}({})", args.join(", ")))
            }
            TExprKind::Static(path, args) => {
                let vs = self.values(args);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("{path}({})", args.join(", ")))
            }
            TExprKind::Builtin(b, args) => {
                let vs = self.values(args);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("{}({})", b.name(), args.join(", ")))
            }
            TExprKind::Field(o, f) => {
                // A Vector3 is Luau's vector on Roblox: the vector library gives the same
                // results, and fast calls make it two to three times faster (decisions.md).
                if let Ty::Data(d) = self.p.types.get(self.p.expr(*o).ty)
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
                let o = self.value(*o).at(P_ATOM);
                Val::atom(format!("{o}{}", field_access(f)))
            }
            TExprKind::Index(o, k) => {
                let vs = self.values(&[*o, *k]);
                Val::atom(format!("{}[{}]", vs[0].text.clone(), vs[1].text))
            }
            TExprKind::Remove(..)
            | TExprKind::Push(..)
            | TExprKind::Clear(_)
            | TExprKind::Retain(..) => {
                self.expr_stmt(e, false);
                Val::atom("nil".into())
            }
            TExprKind::NewList(items) => {
                let vs = self.values(items);
                let parts: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("{{{}}}", parts.join(", ")))
            }
            TExprKind::ListIndex(l, i) => {
                let elem = x.ty;
                let vs = self.values(&[*l, *i]);
                let mut it = vs.into_iter();
                let (lv, iv) = (it.next().unwrap(), it.next().unwrap());
                let (l, i) = (*l, *i);
                if self.rereadable(l) && self.rereadable(i) && !self.may_be_false(elem) {
                    let (lt, it) = (lv.at(P_ATOM), iv.text);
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
            TExprKind::ListLen(l) => {
                let v = self.value(*l);
                Val {
                    text: format!("#{}", v.at(P_ATOM)),
                    prec: P_UNARY,
                }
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
                    Val::atom(format!("\"{name}\""))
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
            TExprKind::Closure { params, body } => {
                let t = self.temp();
                let ps: Vec<String> = params
                    .iter()
                    .map(|&l| self.names[l as usize].clone())
                    .collect();
                self.line(&format!("local function {t}({})", ps.join(", ")));
                self.indent += 1;
                let gives = match self.p.types.get(x.ty) {
                    Ty::Fn(_, r) => *r != crate::types::UNIT,
                    _ => false,
                };
                self.block(body, if gives { &Tail::Return } else { &Tail::Discard });
                self.indent -= 1;
                self.line("end");
                Val::atom(t)
            }
            TExprKind::FireAll(f, args) => {
                let vs = self.values(args);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                let r = self.remote_names[*f as usize].clone().unwrap();
                Val::atom(format!("{r}:FireAllClients({})", args.join(", ")))
            }
            TExprKind::SavedOf(sid, player) => {
                let v = self.value(*player);
                let name = &self.saved_names[*sid as usize];
                Val::atom(format!("{name}.saves[{}]", v.text))
            }
            TExprKind::SavedLoaded(sid) => {
                Val::atom(format!("{}.loaded", self.saved_names[*sid as usize]))
            }
            TExprKind::NewStruct(_, fields) => {
                let es: Vec<TExprId> = fields.iter().map(|(_, v)| *v).collect();
                let vs = self.values(&es);
                let parts: Vec<String> = fields
                    .iter()
                    .zip(vs)
                    .map(|((n, _), v)| {
                        if is_luau_name(n) {
                            format!("{n} = {}", v.text)
                        } else {
                            format!("[\"{n}\"] = {}", v.text)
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
                if self.needs_stmts(e) {
                    let t = self.temp();
                    self.line(&format!("local {t}"));
                    self.if_stmt(*cond, *bind, then, els.as_ref(), &Tail::Assign(t.clone()));
                    Val::atom(t)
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
            TExprKind::AsClass(v, class) => {
                let operand_optional = self.p.types.is_optional(self.p.expr(*v).ty);
                if self.needs_stmts(e) {
                    let t = self.temp();
                    let vv = self.value(*v);
                    self.line(&format!("local {t} = {}", vv.text));
                    let test = if operand_optional {
                        format!("if {t} ~= nil and not {t}:IsA(\"{class}\") then {t} = nil end")
                    } else {
                        format!("if not {t}:IsA(\"{class}\") then {t} = nil end")
                    };
                    self.line(&test);
                    Val::atom(t)
                } else {
                    let v = self.value(*v).text;
                    let test = if operand_optional {
                        format!("{v} ~= nil and {v}:IsA(\"{class}\")")
                    } else {
                        format!("{v}:IsA(\"{class}\")")
                    };
                    Val {
                        text: format!("if {test} then {v} else nil"),
                        prec: 0,
                    }
                }
            }
            TExprKind::Return(_) | TExprKind::Break | TExprKind::Continue => {
                self.jump_or_value(e, false);
                Val::atom("nil".into())
            }
            TExprKind::Error => unreachable!("the checker lets no mistake through"),
        }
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

fn is_luau_name(name: &str) -> bool {
    !LUAU_KEYWORDS.contains(&name)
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

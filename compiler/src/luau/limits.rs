//! Luau's limits, counted on the Luau Rivet writes (pain 9).
//!
//! Luau 0.750 refuses a script that keeps more than 200 locals alive in one
//! function, whose function reads more than 200 locals of the functions
//! around it, that needs more than 255 registers at once, or that nests more
//! than 1,000 deep (`BytecodeBuilder.h`, `Parser.cpp`). Rivet code never
//! names a register, so the writer writes around them, and this module tells
//! it where: it reads the Luau again and counts as Luau's compiler counts at
//! `--!optimize 2`, the level every module Rivet writes asks for. A local
//! stops counting after its last use and a local that holds a constant never
//! counts (Luau 0.743), so a function of 250 locals, each read once right
//! after it is made, compiles, as on Roblox.
//!
//! The count follows `Compiler.cpp` statement by statement: which locals hold
//! a register, which are freed before each statement, which take a freed
//! register back, and what each expression takes above them. Where it is not
//! sure it counts more, never less; `tests/limits.rs` holds it to
//! `luau-compile` on every case and at each limit, the most Luau takes and
//! one more.
//! Inlining is left out: Luau inlines a call only below 128 registers, and a
//! function of at most 32 ("regTop > 128 || fi->stackSize > 32"), so it
//! never takes a function past 160.
//!
//! ```text
//! local function big(n: number)      -- 250 locals, each read at the end:
//!     local v0: number = n + 0        -- Locals, at v199's line, live: v0 to v198
//!     ...
//! ```

use std::collections::HashMap;

/// Luau's limits, or lower ones, so the writer keeps some room.
#[derive(Clone, Copy, Debug)]
pub struct Limits {
    pub locals: u32,
    pub registers: u32,
    pub upvalues: u32,
}

/// Luau 0.750's own: `kMaxLocalCount`, `kMaxRegisterCount`,
/// `kMaxUpvalueCount`.
pub const LUAU: Limits = Limits {
    locals: 200,
    registers: 255,
    upvalues: 200,
};

/// Luau's parser stops past this depth (`LuauRecursionLimit`).
const DEPTH: u32 = 1000;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Limit {
    /// More locals alive at once than one function keeps.
    Locals,
    /// More registers at once than one function has.
    Registers,
    /// A function that reads more locals of the functions around it than it
    /// may.
    Upvalues,
    /// Nested deeper than Luau's parser reads.
    Depth,
}

/// A local of the Luau, as read.
#[derive(Clone, Debug)]
pub struct Local {
    pub name: String,
    /// The line it is declared on, from 1.
    pub line: u32,
    /// The function it belongs to: an index into `Report::functions`.
    pub function: usize,
    /// Read or written by a function inside its own.
    pub captured: bool,
    /// Declared inside a loop of its function, so it is a new local each time
    /// round.
    pub in_loop: bool,
    /// A parameter or a loop's name, which can't move into a table.
    pub fixed: bool,
}

/// Where the Luau passes a limit, or the one given.
#[derive(Clone, Debug)]
pub struct Past {
    pub limit: Limit,
    /// The Luau line, from 1.
    pub line: u32,
    /// The function, an index into `Report::functions`.
    pub function: usize,
    /// How many it needed there.
    pub count: u32,
    /// For `Locals` and `Registers`, the locals holding a register there; for
    /// `Upvalues`, the locals of other functions the function reads. Indices
    /// into `Report::locals`.
    pub holding: Vec<usize>,
}

#[derive(Clone, Debug)]
pub struct Function {
    /// The line of its `function`, from 1; 0 for the module's own chunk.
    pub line: u32,
    /// The line of its `end`; the last line for the module's own chunk.
    pub end: u32,
    /// Its name, for `local function f` and `function t.f`.
    pub name: Option<String>,
}

#[derive(Debug, Default)]
pub struct Report {
    pub functions: Vec<Function>,
    pub locals: Vec<Local>,
    /// The first place each function passes each limit, then any depth.
    pub past: Vec<Past>,
}

/// Reads `text` and gives where it passes `limits`, or Luau's depth.
pub fn check(text: &str, limits: Limits) -> Report {
    Read::new(text).report(limits)
}

/// A module's Luau, read once, to be counted as it is or with some of its own
/// names kept in the table `rivet_top` (`super::top`).
pub struct Read {
    pub(super) tokens: Vec<Tok>,
    pub(super) ast: Ast,
    /// Of `ast.locals`, those that go into `rivet_top`.
    pub(super) moved: Vec<bool>,
    too_deep: Option<u32>,
}

impl Read {
    pub fn new(text: &str) -> Read {
        let mut p = Parser::new(lex(text));
        p.chunk();
        Read {
            moved: vec![false; p.locals.len()],
            ast: Ast {
                exprs: p.exprs,
                blocks: p.blocks,
                funcs: p.funcs,
                locals: p.locals,
                written_globals: p.written_globals,
                uses: p.uses,
                calls: p.calls,
            },
            tokens: p.t,
            too_deep: p.too_deep,
        }
    }

    /// The outer locals function `f` reads that hold no constant, `rivet_top`
    /// not among them, and whether it reads that too.
    pub(super) fn upvalues(&self, f: usize) -> (Vec<usize>, bool) {
        let all = &self.ast.funcs[f].upvals;
        let table = all.iter().any(|&l| self.moved[l]);
        let ups = all
            .iter()
            .copied()
            .filter(|&l| !self.moved[l] && !self.ast.const_local(l))
            .collect();
        (ups, table)
    }

    /// Where function `f` passes `limits` in locals and registers.
    pub(super) fn count(&self, f: usize, limits: Limits) -> Vec<Past> {
        let mut sim = Sim::new(&self.ast, &self.moved, f, limits);
        sim.function();
        sim.past
    }

    /// Whether the module nests deeper than Luau reads.
    pub(super) fn too_deep(&self) -> bool {
        self.too_deep.is_some()
    }

    /// Where the module passes `limits`, or Luau's depth.
    pub fn report(&self, limits: Limits) -> Report {
        let mut report = Report {
            functions: self
                .ast
                .funcs
                .iter()
                .map(|f| Function {
                    line: f.line,
                    end: f.end,
                    name: f.name.clone(),
                })
                .collect(),
            locals: self
                .ast
                .locals
                .iter()
                .map(|l| Local {
                    name: l.name.clone(),
                    line: l.line,
                    function: l.func,
                    captured: l.captured,
                    in_loop: l.in_loop,
                    fixed: l.block.is_none(),
                })
                .collect(),
            past: Vec::new(),
        };
        if let Some(line) = self.too_deep {
            // Luau stops reading there, and compiles nothing.
            report.past.push(Past {
                limit: Limit::Depth,
                line,
                function: 0,
                count: DEPTH + 1,
                holding: Vec::new(),
            });
            return report;
        }
        for f in 0..self.ast.funcs.len() {
            let (ups, table) = self.upvalues(f);
            let count = ups.len() as u32 + table as u32;
            if count > limits.upvalues {
                report.past.push(Past {
                    limit: Limit::Upvalues,
                    line: self.ast.funcs[f].line.max(1),
                    function: f,
                    count,
                    holding: ups,
                });
            }
            report.past.extend(self.count(f, limits));
        }
        report
    }
}

// ---------------------------------------------------------------- lexing

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum K {
    Name,
    Num,
    Str,
    /// `` `text{ `` and the like: the text of an interpolated string up to a
    /// `{`, or all of it.
    InterpBegin,
    InterpMid,
    InterpEnd,
    InterpWhole,
    Op,
    Eof,
}

#[derive(Clone, Debug)]
pub(super) struct Tok {
    k: K,
    pub(super) s: String,
    line: u32,
    num: f64,
    /// Its first byte in the text, and the one past its last.
    pub(super) at: u32,
    pub(super) end: u32,
}

fn lex(text: &str) -> Vec<Tok> {
    let b = text.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    let mut line = 1u32;
    // For each `{` still open: whether it opened an interpolated string's
    // value.
    let mut braces: Vec<bool> = Vec::new();
    let push = |out: &mut Vec<Tok>, k: K, s: &str, line: u32| {
        out.push(Tok {
            k,
            s: s.to_string(),
            line,
            num: 0.0,
            at: 0,
            end: 0,
        })
    };
    // The text of an interpolated string from `i` to its next `{` or its
    // closing `` ` ``: where it stopped, and whether at a `{`.
    let interp = |i: &mut usize, line: &mut u32| -> bool {
        while *i < b.len() {
            match b[*i] {
                b'\\' => {
                    if b.get(*i + 1) == Some(&b'\n') {
                        *line += 1;
                    }
                    *i += 2;
                }
                b'\n' => {
                    *line += 1;
                    *i += 1;
                }
                b'{' => {
                    *i += 1;
                    return true;
                }
                b'`' => {
                    *i += 1;
                    return false;
                }
                _ => *i += 1,
            }
        }
        false
    };
    // A long bracket `[==[` at `i`: its level.
    let long_open = |i: usize| -> Option<usize> {
        if b.get(i) != Some(&b'[') {
            return None;
        }
        let mut j = i + 1;
        while b.get(j) == Some(&b'=') {
            j += 1;
        }
        (b.get(j) == Some(&b'[')).then_some(j - i - 1)
    };
    let long_close = |i: &mut usize, line: &mut u32, level: usize| {
        while *i < b.len() {
            if b[*i] == b'\n' {
                *line += 1;
            }
            if b[*i] == b']' {
                let mut j = *i + 1;
                while b.get(j) == Some(&b'=') {
                    j += 1;
                }
                if j - *i - 1 == level && b.get(j) == Some(&b']') {
                    *i = j + 1;
                    return;
                }
            }
            *i += 1;
        }
    };
    while i < b.len() {
        let c = b[i];
        let (from, before) = (i, out.len());
        match c {
            b'\n' => {
                line += 1;
                i += 1;
            }
            b' ' | b'\t' | b'\r' => i += 1,
            b'-' if b.get(i + 1) == Some(&b'-') => {
                i += 2;
                if let Some(level) = long_open(i) {
                    i += level + 2;
                    long_close(&mut i, &mut line, level);
                } else {
                    while i < b.len() && b[i] != b'\n' {
                        i += 1;
                    }
                }
            }
            b'[' if long_open(i).is_some() => {
                let level = long_open(i).unwrap();
                let start = line;
                i += level + 2;
                long_close(&mut i, &mut line, level);
                push(&mut out, K::Str, "", start);
            }
            b'"' | b'\'' => {
                let start = line;
                i += 1;
                while i < b.len() && b[i] != c {
                    if b[i] == b'\\' {
                        // `\z` skips the white space after it, new lines too.
                        if b.get(i + 1) == Some(&b'z') {
                            i += 2;
                            while i < b.len() && b[i].is_ascii_whitespace() {
                                if b[i] == b'\n' {
                                    line += 1;
                                }
                                i += 1;
                            }
                            continue;
                        }
                        if b.get(i + 1) == Some(&b'\n') {
                            line += 1;
                        }
                        i += 2;
                        continue;
                    }
                    if b[i] == b'\n' {
                        line += 1;
                    }
                    i += 1;
                }
                i += 1;
                push(&mut out, K::Str, "", start);
            }
            b'`' => {
                let start = line;
                i += 1;
                if interp(&mut i, &mut line) {
                    braces.push(true);
                    push(&mut out, K::InterpBegin, "", start);
                } else {
                    push(&mut out, K::InterpWhole, "", start);
                }
            }
            b'{' => {
                braces.push(false);
                push(&mut out, K::Op, "{", line);
                i += 1;
            }
            b'}' => {
                i += 1;
                if braces.pop() == Some(true) {
                    let start = line;
                    if interp(&mut i, &mut line) {
                        braces.push(true);
                        push(&mut out, K::InterpMid, "", start);
                    } else {
                        push(&mut out, K::InterpEnd, "", start);
                    }
                } else {
                    push(&mut out, K::Op, "}", line);
                }
            }
            b'0'..=b'9' => {
                let start = i;
                i = number_end(b, i);
                let s = &text[start..i];
                out.push(Tok {
                    k: K::Num,
                    s: s.to_string(),
                    line,
                    num: parse_number(s),
                    at: 0,
                    end: 0,
                });
            }
            b'.' if b.get(i + 1).is_some_and(u8::is_ascii_digit) => {
                let start = i;
                i = number_end(b, i);
                let s = &text[start..i];
                out.push(Tok {
                    k: K::Num,
                    s: s.to_string(),
                    line,
                    num: parse_number(s),
                    at: 0,
                    end: 0,
                });
            }
            c if c == b'_' || c.is_ascii_alphabetic() => {
                let start = i;
                while i < b.len() && (b[i] == b'_' || b[i].is_ascii_alphanumeric()) {
                    i += 1;
                }
                push(&mut out, K::Name, &text[start..i], line);
            }
            _ => {
                const OPS: &[&str] = &[
                    "...", "..=", "//=", "..", "//", "==", "~=", "<=", ">=", "->", "::", "+=",
                    "-=", "*=", "/=", "%=", "^=",
                ];
                let rest = &text[i..];
                let op = OPS.iter().find(|o| rest.starts_with(**o)).copied();
                match op {
                    Some(o) => {
                        push(&mut out, K::Op, o, line);
                        i += o.len();
                    }
                    None => {
                        // One character; a byte past ASCII is never one Rivet
                        // writes outside a string or comment.
                        let len = rest.chars().next().map_or(1, char::len_utf8);
                        push(&mut out, K::Op, &rest[..len], line);
                        i += len;
                    }
                }
            }
        }
        // Each step reads one token at most.
        if let Some(t) = out.get_mut(before) {
            t.at = from as u32;
            t.end = i as u32;
        }
    }
    push(&mut out, K::Eof, "", line);
    out
}

fn number_end(b: &[u8], mut i: usize) -> usize {
    let hex = b[i] == b'0' && matches!(b.get(i + 1), Some(b'x' | b'X' | b'b' | b'B'));
    if hex {
        i += 2;
    }
    while i < b.len() {
        let c = b[i];
        let exp = if hex { false } else { c == b'e' || c == b'E' };
        if exp && matches!(b.get(i + 1), Some(b'+' | b'-')) {
            i += 2;
        } else if c.is_ascii_alphanumeric() || c == b'_' || c == b'.' {
            i += 1;
        } else {
            break;
        }
    }
    i
}

fn parse_number(s: &str) -> f64 {
    let s: String = s.chars().filter(|&c| c != '_').collect();
    if let Some(h) = s.strip_prefix("0x").or_else(|| s.strip_prefix("0X")) {
        return u64::from_str_radix(h, 16).map_or(f64::NAN, |n| n as f64);
    }
    if let Some(h) = s.strip_prefix("0b").or_else(|| s.strip_prefix("0B")) {
        return u64::from_str_radix(h, 2).map_or(f64::NAN, |n| n as f64);
    }
    s.parse().unwrap_or(f64::NAN)
}

// ---------------------------------------------------------------- the tree

pub(super) type E = usize;
type B = usize;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum Bin {
    Arith,
    /// `-` and `/`, which have forms for a constant on the left.
    ArithLeft,
    Concat,
    Eq,
    Cmp,
    And,
    Or,
}

#[derive(Clone, Debug)]
pub(super) enum Ex {
    Nil,
    Bool(bool),
    Num(f64),
    Str,
    Vararg,
    /// A local: its index, whether it belongs to a function around this one,
    /// and the token it is read at.
    Local(usize, bool),
    Global(String),
    Field(E, bool),
    Index(E, E),
    /// A call: the function, whether it is `o:m(...)`, the values.
    Call(E, bool, Vec<E>),
    Func,
    /// Each item, with its key: `None` for a list item.
    Table(Vec<(Option<E>, E)>),
    Not(E),
    Unary(E),
    Binary(Bin, E, E),
    IfElse(E, E, E),
    Interp(Vec<E>),
    Group(E),
}

#[derive(Clone, Debug)]
pub(super) enum St {
    /// The names, their values, and the token after the names.
    Local(Vec<usize>, Vec<E>, u32),
    LocalFn(usize),
    Fn(E),
    Assign(Vec<E>, Vec<E>),
    Compound(Bin, E, E),
    Expr(E),
    Do(B),
    While(E, B),
    Repeat(B, E),
    /// The test, its block, and what follows: an `elseif`, which is an `If`,
    /// or an `else` block.
    If(E, B, Option<Box<Stmt>>),
    Else(B),
    NumFor(usize, E, E, Option<E>, B),
    GenFor(Vec<usize>, Vec<E>, B),
    Return(Vec<E>),
    Jump,
    Nothing,
}

#[derive(Clone, Debug)]
pub(super) struct Stmt {
    pub(super) st: St,
    /// Its first token.
    pub(super) pos: u32,
    line: u32,
}

#[derive(Clone, Debug, Default)]
pub(super) struct Block {
    pub(super) stmts: Vec<Stmt>,
}

#[derive(Clone, Debug)]
pub(super) struct FuncDef {
    line: u32,
    end: u32,
    name: Option<String>,
    params: Vec<usize>,
    pub(super) body: B,
    /// The function it is written in, the loops open there around it, and
    /// whether it is given to an event that comes every frame.
    pub(super) parent: usize,
    pub(super) loops: u32,
    pub(super) every_frame: bool,
    /// The local it is the value of: `local function f`, or `function f` for
    /// a local named before.
    pub(super) named: Option<usize>,
    /// It has a `return`, not counting those of functions inside it.
    pub(super) returns: bool,
    /// The locals of functions around it that it reads, or that a function
    /// inside it reads from further out, in order.
    upvals: Vec<usize>,
    /// It has more than 255 constants, so a constant may not fit in an
    /// instruction and takes a register.
    many_constants: bool,
}

#[derive(Clone, Debug)]
pub(super) struct LocalDef {
    pub(super) name: String,
    line: u32,
    /// The token that names it where it is declared.
    pub(super) tok: u32,
    func: usize,
    /// The block it is declared in; `None` for a parameter or a loop's name,
    /// which is never freed before its block ends.
    block: Option<B>,
    /// The last token that reads or writes it.
    last_use: u32,
    /// Read or written by an inner function.
    captured: bool,
    /// Assigned after it is declared.
    written: bool,
    /// Its value when declared, for a `local` with as many values as names.
    init: Option<E>,
    in_loop: bool,
}

/// A place that reads or writes a local.
#[derive(Clone, Copy, Debug)]
pub(super) struct Use {
    pub(super) local: usize,
    pub(super) tok: u32,
    /// The function it is in, and the loops open around it there.
    pub(super) func: usize,
    pub(super) loops: u32,
}

pub(super) struct Ast {
    exprs: Vec<(Ex, u32, u32)>,
    pub(super) blocks: Vec<Block>,
    pub(super) funcs: Vec<FuncDef>,
    pub(super) locals: Vec<LocalDef>,
    written_globals: std::collections::HashSet<String>,
    /// Every use of a local, in the order written.
    pub(super) uses: Vec<Use>,
    /// Of `uses`, those that call the local.
    pub(super) calls: Vec<Use>,
}

impl Ast {
    pub(super) fn ex(&self, e: E) -> &Ex {
        &self.exprs[e].0
    }

    /// Whether `e` is a value Luau's compiler works out before the program
    /// runs, as far as this reads; it may miss some, never claim one.
    fn constant(&self, e: E) -> Option<Const> {
        match self.ex(e) {
            Ex::Nil => Some(Const::Nil),
            Ex::Bool(b) => Some(Const::Bool(*b)),
            Ex::Num(n) => Some(Const::Num(*n)),
            Ex::Str => Some(Const::Str),
            Ex::Group(x) => self.constant(*x),
            Ex::Local(l, _) => self
                .const_local(*l)
                .then(|| self.constant(self.locals[*l].init.unwrap()))?,
            Ex::Not(x) => self.constant(*x).map(|c| Const::Bool(!c.truthy())),
            Ex::Unary(x) => match self.constant(*x)? {
                Const::Num(n) => Some(Const::Num(-n)),
                _ => None,
            },
            Ex::Binary(op, a, b) => {
                let (a, b) = (self.constant(*a)?, self.constant(*b)?);
                match op {
                    Bin::Arith | Bin::ArithLeft => match (a, b) {
                        (Const::Num(_), Const::Num(_)) => Some(Const::Num(f64::NAN)),
                        _ => None,
                    },
                    Bin::And => Some(if a.truthy() { b } else { a }),
                    Bin::Or => Some(if a.truthy() { a } else { b }),
                    _ => None,
                }
            }
            _ => None,
        }
    }

    fn is_const(&self, e: E) -> bool {
        self.constant(e).is_some()
    }

    /// A local Luau never puts in a register: it holds a constant and is
    /// never assigned.
    pub(super) fn const_local(&self, l: usize) -> bool {
        let d = &self.locals[l];
        !d.written && d.init.is_some_and(|i| self.is_const(i))
    }

    /// The local `e` reads in this function, past parentheses and `::`.
    fn local_of(&self, e: E) -> Option<usize> {
        match self.ex(e) {
            Ex::Local(l, false) => Some(*l),
            Ex::Group(x) => self.local_of(*x),
            _ => None,
        }
    }
}

#[derive(Clone, Copy, Debug)]
enum Const {
    Nil,
    Bool(bool),
    Num(f64),
    Str,
}

impl Const {
    fn truthy(self) -> bool {
        !matches!(self, Const::Nil | Const::Bool(false))
    }
}

// ---------------------------------------------------------------- parsing

struct FuncState {
    /// The blocks open in it, each with the names declared there.
    scopes: Vec<Vec<(String, usize)>>,
    /// Loops open in it.
    loops: u32,
    constants: std::collections::HashSet<String>,
}

struct Parser {
    t: Vec<Tok>,
    i: usize,
    depth: u32,
    too_deep: Option<u32>,
    exprs: Vec<(Ex, u32, u32)>,
    blocks: Vec<Block>,
    funcs: Vec<FuncDef>,
    locals: Vec<LocalDef>,
    /// The functions being read, innermost last: their index and state.
    open: Vec<(usize, FuncState)>,
    written_globals: std::collections::HashSet<String>,
    uses: Vec<Use>,
    calls: Vec<Use>,
    /// The statement being read names an event that comes every frame.
    every_frame: bool,
}

/// Roblox's events that come every frame, or every step of its simulation.
pub(crate) const FRAME_EVENTS: &[&str] = &[
    "Heartbeat",
    "Stepped",
    "RenderStepped",
    "PreRender",
    "PreAnimation",
    "PreSimulation",
    "PostSimulation",
];

const BLOCK_END: &[&str] = &["end", "else", "elseif", "until"];

impl Parser {
    fn new(t: Vec<Tok>) -> Parser {
        Parser {
            t,
            i: 0,
            depth: 0,
            too_deep: None,
            exprs: Vec::new(),
            blocks: Vec::new(),
            funcs: Vec::new(),
            locals: Vec::new(),
            open: Vec::new(),
            written_globals: Default::default(),
            uses: Vec::new(),
            calls: Vec::new(),
            every_frame: false,
        }
    }

    fn tok(&self) -> &Tok {
        &self.t[self.i.min(self.t.len() - 1)]
    }

    fn peek(&self, n: usize) -> &Tok {
        &self.t[(self.i + n).min(self.t.len() - 1)]
    }

    fn is(&self, s: &str) -> bool {
        let t = self.tok();
        matches!(t.k, K::Op | K::Name) && t.s == s
    }

    fn eat(&mut self, s: &str) -> bool {
        if self.is(s) {
            self.i += 1;
            true
        } else {
            false
        }
    }

    fn line(&self) -> u32 {
        self.tok().line
    }

    fn pos(&self) -> u32 {
        self.i as u32
    }

    fn deeper(&mut self) {
        self.depth += 1;
        if self.depth > DEPTH && self.too_deep.is_none() {
            self.too_deep = Some(self.line());
        }
    }

    fn at_end(&self) -> bool {
        self.tok().k == K::Eof || self.too_deep.is_some()
    }

    fn ex(&mut self, e: Ex, pos: u32, line: u32) -> E {
        self.exprs.push((e, pos, line));
        self.exprs.len() - 1
    }

    fn func(&self) -> usize {
        self.open.last().unwrap().0
    }

    fn declare(&mut self, name: String, line: u32, tok: u32, block: Option<B>) -> usize {
        let func = self.func();
        let in_loop = self.open.last().unwrap().1.loops > 0;
        self.locals.push(LocalDef {
            name: name.clone(),
            line,
            tok,
            func,
            block,
            last_use: 0,
            captured: false,
            written: false,
            init: None,
            in_loop,
        });
        let l = self.locals.len() - 1;
        self.open
            .last_mut()
            .unwrap()
            .1
            .scopes
            .last_mut()
            .unwrap()
            .push((name, l));
        l
    }

    /// The local a name means here, and whether it belongs to a function
    /// around this one, which then reads it as an upvalue.
    fn resolve(&mut self, name: &str, pos: u32, write: bool) -> Option<(usize, bool)> {
        let n = self.open.len();
        for k in (0..n).rev() {
            let found = self.open[k]
                .1
                .scopes
                .iter()
                .rev()
                .flat_map(|s| s.iter().rev())
                .find(|(s, _)| s == name)
                .map(|&(_, l)| l);
            if let Some(l) = found {
                let outer = k + 1 < n;
                let d = &mut self.locals[l];
                d.last_use = d.last_use.max(pos);
                if write {
                    d.written = true;
                }
                if outer {
                    d.captured = true;
                    // Every function between reads it from the one around.
                    for j in k + 1..n {
                        let f = self.open[j].0;
                        if !self.funcs[f].upvals.contains(&l) {
                            self.funcs[f].upvals.push(l);
                        }
                    }
                }
                self.uses.push(Use {
                    local: l,
                    tok: pos,
                    func: self.open[n - 1].0,
                    loops: self.open[n - 1].1.loops,
                });
                return Some((l, outer));
            }
        }
        None
    }

    fn constant_seen(&mut self, s: String) {
        let st = &mut self.open.last_mut().unwrap().1;
        st.constants.insert(s);
    }

    fn chunk(&mut self) -> usize {
        self.funcs.push(FuncDef {
            line: 0,
            end: 0,
            name: None,
            params: Vec::new(),
            body: 0,
            parent: 0,
            loops: 0,
            every_frame: false,
            named: None,
            returns: false,
            upvals: Vec::new(),
            many_constants: false,
        });
        self.open.push((
            0,
            FuncState {
                scopes: Vec::new(),
                loops: 0,
                constants: Default::default(),
            },
        ));
        let body = self.block(&[]);
        self.funcs[0].body = body;
        self.funcs[0].end = self.line();
        let (_, st) = self.open.pop().unwrap();
        self.funcs[0].many_constants = st.constants.len() > 255;
        0
    }

    /// A block, with names declared before it (a function's parameters or a
    /// loop's names) in its scope.
    fn block(&mut self, names: &[usize]) -> B {
        let b = self.blocks.len();
        self.blocks.push(Block::default());
        let mut scope = Vec::new();
        for &l in names {
            scope.push((self.locals[l].name.clone(), l));
        }
        self.open.last_mut().unwrap().1.scopes.push(scope);
        let mut stmts = Vec::new();
        while !self.at_end() && !BLOCK_END.iter().any(|w| self.is_word(w)) {
            let old = self.depth;
            self.deeper();
            let s = self.stat(b);
            self.depth = old;
            let done = matches!(s.st, St::Return(_) | St::Jump);
            stmts.push(s);
            self.eat(";");
            if done {
                break;
            }
        }
        self.open.last_mut().unwrap().1.scopes.pop();
        self.blocks[b].stmts = stmts;
        b
    }

    fn is_word(&self, w: &str) -> bool {
        let t = self.tok();
        t.k == K::Name && t.s == w
    }

    fn name(&mut self) -> String {
        let t = self.tok().clone();
        self.i += 1;
        t.s
    }

    /// Skips a type, after a `:` or `::` or in a `type` statement.
    fn skip_type(&mut self) {
        let mut depth = 0i32;
        loop {
            let t = self.tok().clone();
            if t.k == K::Eof {
                return;
            }
            match t.s.as_str() {
                "(" | "{" | "[" | "<" if t.k == K::Op => depth += 1,
                ")" | "}" | "]" | ">" if t.k == K::Op => {
                    if depth == 0 {
                        return;
                    }
                    depth -= 1;
                }
                "," | "=" | ";" if t.k == K::Op && depth == 0 => return,
                _ => {}
            }
            self.i += 1;
            // A type ends where the next token can't continue it.
            if depth == 0 {
                let n = self.tok();
                let goes_on = match n.k {
                    K::Op => matches!(
                        n.s.as_str(),
                        "?" | "|" | "&" | "->" | "." | "(" | "{" | "[" | "<" | "..."
                    ),
                    K::Name => {
                        matches!(t.s.as_str(), "." | "|" | "&" | "->" | "typeof")
                            || (t.k == K::Op && t.s == "...")
                    }
                    K::Str => matches!(t.s.as_str(), "|" | "&" | "->"),
                    _ => false,
                };
                // `typeof(x)` and a generic's `<...>` go on with a bracket.
                if !goes_on {
                    return;
                }
            }
        }
    }

    fn stat(&mut self, b: B) -> Stmt {
        // Attributes, `@native`, belong to the function after them.
        while self.is("@") {
            self.i += 2;
        }
        let pos = self.pos();
        let line = self.line();
        self.every_frame = false;
        let st = self.stat_kind(b);
        Stmt { st, pos, line }
    }

    fn stat_kind(&mut self, b: B) -> St {
        let t = self.tok().clone();
        if t.k == K::Name {
            match t.s.as_str() {
                "local" => {
                    self.i += 1;
                    while self.is("@") {
                        self.i += 2;
                    }
                    if self.eat("function") {
                        let line = self.line();
                        let tok = self.pos();
                        let n = self.name();
                        let l = self.declare(n.clone(), line, tok, Some(b));
                        let f = self.function_body(line, false, Some(n));
                        self.funcs[f].named = Some(l);
                        return St::LocalFn(l);
                    }
                    let mut names = Vec::new();
                    loop {
                        let line = self.line();
                        let tok = self.pos();
                        let n = self.name();
                        if self.is("<") {
                            // `local x <const>`
                            while !self.eat(">") && !self.at_end() {
                                self.i += 1;
                            }
                        }
                        if self.eat(":") {
                            self.skip_type();
                        }
                        names.push((n, line, tok));
                        if !self.eat(",") {
                            break;
                        }
                    }
                    let after = self.pos();
                    let values = if self.eat("=") {
                        self.expr_list()
                    } else {
                        Vec::new()
                    };
                    let mut ls = Vec::new();
                    for (n, line, tok) in names {
                        ls.push(self.declare(n, line, tok, Some(b)));
                    }
                    if values.len() == ls.len() {
                        for (&l, &v) in ls.iter().zip(&values) {
                            self.locals[l].init = Some(v);
                        }
                    }
                    return St::Local(ls, values, after);
                }
                "function" => {
                    let line = self.line();
                    self.i += 1;
                    let pos = self.pos();
                    let n = self.name();
                    let mut last = n.clone();
                    let mut target = match self.resolve(&n, pos, true) {
                        Some((l, up)) => self.ex(Ex::Local(l, up), pos, line),
                        None => {
                            self.written_globals.insert(n.clone());
                            self.ex(Ex::Global(n), pos, line)
                        }
                    };
                    let mut method = false;
                    while self.is(".") || self.is(":") {
                        method = self.is(":");
                        self.i += 1;
                        let old = self.depth;
                        self.deeper();
                        self.depth = old;
                        let key = self.name();
                        last = key.clone();
                        self.constant_seen(key);
                        target = self.ex(Ex::Field(target, false), pos, line);
                    }
                    let f = self.function_body(line, method, Some(last));
                    if let Ex::Local(l, _) = self.exprs[target].0 {
                        self.funcs[f].named = Some(l);
                    }
                    return St::Fn(target);
                }
                "do" => {
                    self.i += 1;
                    let blk = self.block(&[]);
                    self.eat("end");
                    return St::Do(blk);
                }
                "while" => {
                    self.i += 1;
                    let c = self.expr(0);
                    self.eat("do");
                    let blk = self.loop_block(&[]);
                    self.eat("end");
                    return St::While(c, blk);
                }
                "repeat" => {
                    self.i += 1;
                    // The test reads the block's names, so its scope stays
                    // open over the `until`.
                    let blk = self.blocks.len();
                    self.blocks.push(Block::default());
                    self.open.last_mut().unwrap().1.loops += 1;
                    self.open.last_mut().unwrap().1.scopes.push(Vec::new());
                    let mut stmts = Vec::new();
                    while !self.at_end() && !self.is_word("until") {
                        let old = self.depth;
                        self.deeper();
                        let s = self.stat(blk);
                        self.depth = old;
                        stmts.push(s);
                        self.eat(";");
                    }
                    self.blocks[blk].stmts = stmts;
                    self.eat("until");
                    let c = self.expr(0);
                    self.open.last_mut().unwrap().1.scopes.pop();
                    self.open.last_mut().unwrap().1.loops -= 1;
                    return St::Repeat(blk, c);
                }
                "if" => {
                    self.i += 1;
                    return self.if_rest();
                }
                "for" => {
                    self.i += 1;
                    let line = self.line();
                    let first = self.name();
                    if self.eat(":") {
                        self.skip_type();
                    }
                    if self.eat("=") {
                        let from = self.expr(0);
                        self.eat(",");
                        let to = self.expr(0);
                        let step = self.eat(",").then(|| self.expr(0));
                        self.eat("do");
                        let l = self.declare_loose(first, line);
                        let blk = self.loop_block(&[l]);
                        self.eat("end");
                        return St::NumFor(l, from, to, step, blk);
                    }
                    let mut names = vec![(first, line)];
                    while self.eat(",") {
                        let line = self.line();
                        let n = self.name();
                        if self.eat(":") {
                            self.skip_type();
                        }
                        names.push((n, line));
                    }
                    self.eat("in");
                    let values = self.expr_list();
                    self.eat("do");
                    let ls: Vec<usize> = names
                        .into_iter()
                        .map(|(n, line)| self.declare_loose(n, line))
                        .collect();
                    let blk = self.loop_block(&ls);
                    self.eat("end");
                    return St::GenFor(ls, values, blk);
                }
                "return" => {
                    self.i += 1;
                    let f = self.func();
                    self.funcs[f].returns = true;
                    let values = if self.at_end()
                        || BLOCK_END.iter().any(|w| self.is_word(w))
                        || self.is(";")
                    {
                        Vec::new()
                    } else {
                        self.expr_list()
                    };
                    return St::Return(values);
                }
                "break" | "continue"
                    if !matches!(self.peek(1).s.as_str(), "=" | "(" | "." | "[" | ":" | ",") =>
                {
                    self.i += 1;
                    return St::Jump;
                }
                "type" | "export" if self.peek(1).k == K::Name || self.peek(1).s == "function" => {
                    // A type alias: nothing that runs.
                    if t.s == "export" {
                        self.i += 1;
                    }
                    self.i += 1;
                    if self.eat("function") {
                        // A type function: skip its body as a function.
                        let line = self.line();
                        let _ = self.name();
                        let _ = self.function_body(line, false, None);
                        return St::Nothing;
                    }
                    let _ = self.name();
                    if self.is("<") {
                        let mut d = 0;
                        loop {
                            if self.eat("<") {
                                d += 1;
                            } else if self.eat(">") {
                                d -= 1;
                                if d == 0 {
                                    break;
                                }
                            } else if self.at_end() {
                                break;
                            } else {
                                self.i += 1;
                            }
                        }
                    }
                    self.eat("=");
                    self.skip_type();
                    return St::Nothing;
                }
                _ => {}
            }
        }
        // An assignment or a call.
        let first = self.suffixed();
        if self.is("=") || self.is(",") {
            let mut targets = vec![first];
            while self.eat(",") {
                targets.push(self.suffixed());
            }
            self.eat("=");
            for &x in &targets {
                self.written(x);
            }
            let values = self.expr_list();
            return St::Assign(targets, values);
        }
        let compound = match self.tok().s.as_str() {
            "+=" | "*=" | "%=" | "^=" => Some(Bin::Arith),
            "-=" | "/=" | "//=" => Some(Bin::Arith),
            "..=" => Some(Bin::Concat),
            _ => None,
        };
        if let Some(op) = compound
            && self.tok().k == K::Op
        {
            self.i += 1;
            self.written(first);
            let v = self.expr(0);
            return St::Compound(op, first, v);
        }
        St::Expr(first)
    }

    fn written(&mut self, x: E) {
        match self.exprs[x].0.clone() {
            Ex::Local(l, _) => self.locals[l].written = true,
            Ex::Global(n) => {
                self.written_globals.insert(n);
            }
            _ => {}
        }
    }

    fn declare_loose(&mut self, name: String, line: u32) -> usize {
        let func = self.func();
        let in_loop = self.open.last().unwrap().1.loops > 0;
        self.locals.push(LocalDef {
            name,
            line,
            tok: 0,
            func,
            block: None,
            last_use: 0,
            captured: false,
            written: false,
            init: None,
            in_loop,
        });
        self.locals.len() - 1
    }

    fn loop_block(&mut self, names: &[usize]) -> B {
        self.open.last_mut().unwrap().1.loops += 1;
        let b = self.block(names);
        self.open.last_mut().unwrap().1.loops -= 1;
        b
    }

    /// After `if`: the test, the block, and any `elseif` or `else`.
    fn if_rest(&mut self) -> St {
        let c = self.expr(0);
        self.eat("then");
        let then = self.block(&[]);
        let pos = self.pos();
        let line = self.line();
        if self.eat("elseif") {
            let old = self.depth;
            self.deeper();
            let rest = self.if_rest();
            self.depth = old;
            return St::If(
                c,
                then,
                Some(Box::new(Stmt {
                    st: rest,
                    pos,
                    line,
                })),
            );
        }
        let els = if self.eat("else") {
            let b = self.block(&[]);
            Some(Box::new(Stmt {
                st: St::Else(b),
                pos,
                line,
            }))
        } else {
            None
        };
        self.eat("end");
        St::If(c, then, els)
    }

    fn function_body(&mut self, line: u32, method: bool, name: Option<String>) -> usize {
        // Generic parameters, `function f<T>(...)`.
        if self.is("<") {
            while !self.eat(">") && !self.at_end() {
                self.i += 1;
            }
        }
        let f = self.funcs.len();
        let (parent, ref st) = *self.open.last().unwrap();
        let loops = st.loops;
        self.funcs.push(FuncDef {
            line,
            end: line,
            name,
            params: Vec::new(),
            body: 0,
            parent,
            loops,
            every_frame: std::mem::take(&mut self.every_frame),
            named: None,
            returns: false,
            upvals: Vec::new(),
            many_constants: false,
        });
        self.open.push((
            f,
            FuncState {
                scopes: vec![Vec::new()],
                loops: 0,
                constants: Default::default(),
            },
        ));
        let mut params = Vec::new();
        if method {
            params.push(self.declare_loose("self".into(), line));
        }
        self.eat("(");
        while !self.is(")") && !self.at_end() {
            if self.eat("...") {
                if self.eat(":") {
                    self.skip_type();
                }
                continue;
            }
            let pline = self.line();
            let n = self.name();
            if self.eat(":") {
                self.skip_type();
            }
            params.push(self.declare_loose(n, pline));
            self.eat(",");
        }
        self.eat(")");
        if self.eat(":") {
            self.skip_type();
        }
        let body = self.block(&params);
        self.funcs[f].end = self.line();
        self.eat("end");
        let (_, st) = self.open.pop().unwrap();
        self.funcs[f].params = params;
        self.funcs[f].body = body;
        self.funcs[f].many_constants = st.constants.len() > 255;
        f
    }

    fn expr_list(&mut self) -> Vec<E> {
        let mut v = vec![self.expr(0)];
        while self.eat(",") {
            v.push(self.expr(0));
        }
        v
    }

    fn binary_op(&self) -> Option<(Bin, u8, u8)> {
        let t = self.tok();
        if !matches!(t.k, K::Op | K::Name) {
            return None;
        }
        Some(match t.s.as_str() {
            "+" => (Bin::Arith, 6, 6),
            "-" => (Bin::ArithLeft, 6, 6),
            "*" | "%" | "//" => (Bin::Arith, 7, 7),
            "/" => (Bin::ArithLeft, 7, 7),
            "^" => (Bin::Arith, 10, 9),
            ".." => (Bin::Concat, 5, 4),
            "==" | "~=" => (Bin::Eq, 3, 3),
            "<" | "<=" | ">" | ">=" => (Bin::Cmp, 3, 3),
            "and" if t.k == K::Name => (Bin::And, 2, 2),
            "or" if t.k == K::Name => (Bin::Or, 1, 1),
            _ => return None,
        })
    }

    /// An expression whose operators bind tighter than `limit`, as Luau's
    /// `parseExpr`, which counts depth the same way.
    fn expr(&mut self, limit: u8) -> E {
        let old = self.depth;
        self.deeper();
        let pos = self.pos();
        let line = self.line();
        let mut e = if self.is("not") || self.is("-") || self.is("#") {
            let not = self.is("not");
            self.i += 1;
            let x = self.expr(8);
            if not {
                self.ex(Ex::Not(x), pos, line)
            } else {
                self.ex(Ex::Unary(x), pos, line)
            }
        } else {
            self.simple()
        };
        while let Some((op, left, right)) = self.binary_op() {
            if left <= limit {
                break;
            }
            self.i += 1;
            let r = self.expr(right);
            e = self.ex(Ex::Binary(op, e, r), pos, line);
            self.deeper();
            if self.too_deep.is_some() {
                break;
            }
        }
        self.depth = old;
        e
    }

    fn simple(&mut self) -> E {
        let pos = self.pos();
        let line = self.line();
        let t = self.tok().clone();
        let e = match t.k {
            K::Num => {
                self.i += 1;
                self.constant_seen(format!("n{}", t.s));
                self.ex(Ex::Num(t.num), pos, line)
            }
            K::Str => {
                self.i += 1;
                self.constant_seen(format!("s{pos}"));
                self.ex(Ex::Str, pos, line)
            }
            K::InterpWhole => {
                self.i += 1;
                self.ex(Ex::Str, pos, line)
            }
            K::InterpBegin => {
                self.i += 1;
                let mut parts = Vec::new();
                loop {
                    parts.push(self.expr(0));
                    let k = self.tok().k;
                    self.i += 1;
                    if k != K::InterpMid {
                        break;
                    }
                }
                self.ex(Ex::Interp(parts), pos, line)
            }
            K::Name if t.s == "nil" => {
                self.i += 1;
                self.ex(Ex::Nil, pos, line)
            }
            K::Name if t.s == "true" || t.s == "false" => {
                self.i += 1;
                self.ex(Ex::Bool(t.s == "true"), pos, line)
            }
            K::Name if t.s == "function" => {
                self.i += 1;
                self.function_body(line, false, None);
                self.ex(Ex::Func, pos, line)
            }
            K::Name if t.s == "if" => {
                self.i += 1;
                self.if_expr(pos, line)
            }
            K::Op if t.s == "..." => {
                self.i += 1;
                self.ex(Ex::Vararg, pos, line)
            }
            K::Op if t.s == "{" => self.table(),
            K::Op if t.s == "@" => {
                // `@native function(...)`
                self.i += 2;
                return self.simple();
            }
            _ => self.suffixed(),
        };
        // `x :: T`
        if self.is("::") {
            self.i += 1;
            self.skip_type();
        }
        e
    }

    fn if_expr(&mut self, pos: u32, line: u32) -> E {
        let c = self.expr(0);
        self.eat("then");
        let a = self.expr(0);
        let b = if self.eat("elseif") {
            let old = self.depth;
            self.deeper();
            let p = self.pos();
            let l = self.line();
            let x = self.if_expr(p, l);
            self.depth = old;
            x
        } else {
            self.eat("else");
            self.expr(0)
        };
        self.ex(Ex::IfElse(c, a, b), pos, line)
    }

    fn table(&mut self) -> E {
        let pos = self.pos();
        let line = self.line();
        self.eat("{");
        let mut items = Vec::new();
        while !self.is("}") && !self.at_end() {
            if self.eat("[") {
                let k = self.expr(0);
                self.eat("]");
                self.eat("=");
                let v = self.expr(0);
                items.push((Some(k), v));
            } else if self.tok().k == K::Name && self.peek(1).s == "=" && self.peek(1).k == K::Op {
                let kp = self.pos();
                let kl = self.line();
                let n = self.name();
                self.constant_seen(format!("s:{n}"));
                let k = self.ex(Ex::Str, kp, kl);
                self.eat("=");
                let v = self.expr(0);
                items.push((Some(k), v));
            } else {
                let v = self.expr(0);
                items.push((None, v));
            }
            if !self.eat(",") && !self.eat(";") {
                break;
            }
        }
        self.eat("}");
        self.ex(Ex::Table(items), pos, line)
    }

    fn suffixed(&mut self) -> E {
        let old = self.depth;
        let pos = self.pos();
        let line = self.line();
        let mut e = if self.eat("(") {
            let x = self.expr(0);
            self.eat(")");
            self.ex(Ex::Group(x), pos, line)
        } else {
            let t = self.tok().clone();
            self.i += 1;
            if t.k != K::Name {
                // Something this does not read: count it as nothing.
                return self.ex(Ex::Nil, pos, line);
            }
            match self.resolve(&t.s, pos, false) {
                Some((l, up)) => self.ex(Ex::Local(l, up), pos, line),
                None => self.ex(Ex::Global(t.s), pos, line),
            }
        };
        loop {
            let pos = self.pos();
            let line = self.line();
            if self.is(".") {
                self.i += 1;
                let n = self.name();
                self.every_frame |= FRAME_EVENTS.contains(&n.as_str());
                self.constant_seen(format!("s:{n}"));
                e = self.ex(Ex::Field(e, false), pos, line);
            } else if self.is("[") {
                self.i += 1;
                let k = self.expr(0);
                self.eat("]");
                e = self.ex(Ex::Index(e, k), pos, line);
            } else if self.is(":") && self.peek(1).k == K::Name {
                self.i += 1;
                let n = self.name();
                self.constant_seen(format!("s:{n}"));
                let f = self.ex(Ex::Field(e, true), pos, line);
                let args = self.args();
                e = self.ex(Ex::Call(f, true, args), pos, line);
            } else if self.is("(")
                || self.is("{")
                || matches!(self.tok().k, K::Str | K::InterpWhole)
            {
                if let Ex::Local(l, _) = self.exprs[e].0 {
                    let open = self.open.last().unwrap();
                    self.calls.push(Use {
                        local: l,
                        tok: self.exprs[e].1,
                        func: open.0,
                        loops: open.1.loops,
                    });
                }
                let args = self.args();
                e = self.ex(Ex::Call(e, false, args), pos, line);
            } else if self.is("<") && self.peek(1).s == "<" {
                // `f<<T>>(...)`
                while !self.eat(">") && !self.at_end() {
                    self.i += 1;
                }
                self.eat(">");
            } else {
                break;
            }
            self.deeper();
            if self.too_deep.is_some() {
                break;
            }
        }
        self.depth = old;
        e
    }

    fn args(&mut self) -> Vec<E> {
        if self.is("{") {
            return vec![self.table()];
        }
        if matches!(self.tok().k, K::Str | K::InterpWhole) {
            let pos = self.pos();
            let line = self.line();
            self.i += 1;
            return vec![self.ex(Ex::Str, pos, line)];
        }
        self.eat("(");
        let args = if self.is(")") {
            Vec::new()
        } else {
            self.expr_list()
        };
        self.eat(")");
        args
    }
}

// ---------------------------------------------------------------- counting

/// One function compiled as Luau compiles it, counting registers and locals.
struct Sim<'a> {
    a: &'a Ast,
    /// The locals that go into `rivet_top`, which take no register.
    moved: &'a [bool],
    f: usize,
    limits: Limits,
    top: u32,
    active: u32,
    stack: Vec<usize>,
    reg: HashMap<usize, u32>,
    allocated: Vec<bool>,
    reused: Vec<bool>,
    uses: Vec<u32>,
    /// Registers of locals freed after their last use, low to high, with the
    /// local that held each.
    free: Vec<(u32, usize)>,
    line: u32,
    past: Vec<Past>,
    passed_locals: bool,
    passed_registers: bool,
}

impl<'a> Sim<'a> {
    fn new(a: &'a Ast, moved: &'a [bool], f: usize, limits: Limits) -> Sim<'a> {
        Sim {
            a,
            moved,
            f,
            limits,
            top: 0,
            active: 0,
            stack: Vec::new(),
            reg: HashMap::new(),
            allocated: vec![false; a.locals.len()],
            reused: vec![false; a.locals.len()],
            uses: Vec::new(),
            free: Vec::new(),
            line: a.funcs[f].line.max(1),
            past: Vec::new(),
            passed_locals: false,
            passed_registers: false,
        }
    }

    fn holding(&self) -> Vec<usize> {
        self.stack
            .iter()
            .copied()
            .filter(|&l| self.allocated[l])
            .collect()
    }

    fn alloc(&mut self, n: u32) -> u32 {
        let at = self.top;
        if at + n > self.limits.registers && !self.passed_registers {
            self.passed_registers = true;
            self.past.push(Past {
                limit: Limit::Registers,
                line: self.line,
                function: self.f,
                count: at + n,
                holding: self.holding(),
            });
        }
        self.top += n;
        at
    }

    fn push_local(&mut self, l: usize, reg: u32) {
        if self.active >= self.limits.locals && !self.passed_locals {
            self.passed_locals = true;
            self.past.push(Past {
                limit: Limit::Locals,
                line: self.a.locals[l].line,
                function: self.f,
                count: self.active + 1,
                holding: self.holding(),
            });
        }
        self.stack.push(l);
        self.active += 1;
        self.reg.insert(l, reg);
        self.allocated[l] = true;
        if self.uses.len() <= reg as usize {
            self.uses.resize(reg as usize + 1, 0);
        }
        self.uses[reg as usize] += 1;
    }

    fn release(&mut self, l: usize) -> bool {
        self.allocated[l] = false;
        self.active -= 1;
        let r = self.reg[&l] as usize;
        self.uses[r] -= 1;
        self.uses[r] == 0
    }

    /// Frees the locals of block `b` whose last use is before `pos`
    /// (`popStatLocals`).
    fn free_before(&mut self, b: B, pos: u32) {
        for k in 0..self.stack.len() {
            let l = self.stack[k];
            let d = &self.a.locals[l];
            if !self.allocated[l] || self.reused[l] || d.captured || d.block != Some(b) {
                continue;
            }
            if (d.last_use == 0 || d.last_use < pos) && self.release(l) {
                let r = self.reg[&l];
                let at = self.free.partition_point(|&(x, _)| x < r);
                self.free.insert(at, (r, l));
                self.reused[l] = true;
            }
        }
    }

    /// Ends the locals declared since `start` (`popLocals`).
    fn pop_locals(&mut self, start: usize) {
        for k in start..self.stack.len() {
            let l = self.stack[k];
            if self.reused[l] {
                let r = self.reg[&l];
                if let Some(at) = self.free.iter().position(|&(x, _)| x == r) {
                    self.free.remove(at);
                }
                self.reused[l] = false;
                self.allocated[l] = false;
            } else if self.allocated[l] {
                self.release(l);
            }
        }
        self.stack.truncate(start);
    }

    fn try_reuse(&mut self, l: usize) -> Option<u32> {
        let d = &self.a.locals[l];
        if self.free.is_empty() || (d.captured && d.written) {
            return None;
        }
        self.free.pop().map(|(r, _)| r)
    }

    fn local_reg(&self, e: E) -> Option<u32> {
        let l = self.a.local_of(e)?;
        self.allocated[l].then(|| self.reg[&l])
    }

    /// Whether a number constant fits in an instruction, as `rc <= 255`.
    fn k_number(&self, e: E) -> bool {
        !self.a.funcs[self.f].many_constants && matches!(self.a.constant(e), Some(Const::Num(_)))
    }

    fn k_any(&self, e: E) -> bool {
        !self.a.funcs[self.f].many_constants && self.a.is_const(e)
    }

    // ---- statements

    fn function(&mut self) {
        let def = &self.a.funcs[self.f];
        let params = def.params.clone();
        let base = self.alloc(params.len() as u32);
        for (i, &l) in params.iter().enumerate() {
            self.push_local(l, base + i as u32);
        }
        let body = def.body;
        for s in &self.a.blocks[body].stmts {
            self.free_before(body, s.pos);
            self.stat(s);
            if terminates(self.a, s) {
                break;
            }
        }
    }

    fn block(&mut self, b: B) {
        let top = self.top;
        let old = self.stack.len();
        for s in &self.a.blocks[b].stmts {
            self.free_before(b, s.pos);
            self.stat(s);
            if terminates(self.a, s) {
                break;
            }
        }
        self.pop_locals(old);
        self.top = top;
    }

    fn stat(&mut self, s: &Stmt) {
        self.line = s.line;
        let top = self.top;
        match &s.st {
            St::Local(vars, values, _) if vars.iter().any(|&l| self.moved[l]) => {
                self.local_moved(vars, values);
                return;
            }
            St::Local(vars, values, _) => {
                self.local(vars, values);
                // The locals' registers stay.
                return;
            }
            St::LocalFn(l) if self.moved[*l] => {
                self.alloc(1);
            }
            St::LocalFn(l) => {
                let r = match self.try_reuse(*l) {
                    Some(r) => r,
                    None => self.alloc(1),
                };
                self.push_local(*l, r);
                return;
            }
            St::Fn(target) => {
                if self.local_reg(*target).is_none() {
                    let r = self.alloc(1);
                    let _ = r;
                    self.lvalue(*target);
                }
            }
            St::Assign(targets, values) => self.assign(targets, values),
            St::Compound(op, target, value) => {
                let kind = self.lvalue(*target);
                if kind.is_none() {
                    self.alloc(1);
                }
                match op {
                    Bin::Concat => {
                        let parts = unroll(self.a, vec![*value]);
                        let regs = self.alloc(1 + parts.len() as u32);
                        for (i, &p) in parts.iter().enumerate() {
                            self.temp_top(p, regs + 1 + i as u32);
                        }
                    }
                    _ => {
                        if !self.k_number(*value) {
                            self.auto(*value);
                        }
                    }
                }
            }
            St::Expr(e) => match self.a.ex(*e) {
                Ex::Call(..) => {
                    let t = self.top;
                    self.call(*e, t, 0, false, false);
                }
                _ => {
                    self.auto(*e);
                }
            },
            St::Do(b) => self.block(*b),
            St::While(c, b) => {
                self.condition(*c, None);
                self.top = top;
                self.block(*b);
            }
            St::Repeat(b, c) => {
                let old = self.stack.len();
                for x in &self.a.blocks[*b].stmts {
                    self.free_before(*b, x.pos);
                    self.stat(x);
                }
                self.condition(*c, None);
                self.pop_locals(old);
            }
            St::If(c, then, els) => {
                let falls = matches!(self.a.constant(*c), Some(k) if !k.truthy());
                if !falls {
                    self.condition(*c, None);
                    self.top = top;
                    self.block(*then);
                }
                if let Some(e) = els {
                    self.top = top;
                    self.stat(e);
                }
            }
            St::Else(b) => self.block(*b),
            St::NumFor(var, from, to, step, b) => {
                let old = self.stack.len();
                let regs = self.alloc(3);
                let mut var_reg = regs + 2;
                if self.a.locals[*var].written {
                    var_reg = self.alloc(1);
                }
                self.expr(*from, regs + 2, true);
                self.expr(*to, regs, true);
                if let Some(st) = step {
                    self.expr(*st, regs + 1, true);
                }
                self.push_local(*var, var_reg);
                self.block(*b);
                self.pop_locals(old);
            }
            St::GenFor(vars, values, b) => {
                let old = self.stack.len();
                let regs = self.alloc(3);
                self.expr_list(values, regs, 3);
                let n = (vars.len() as u32).max(2);
                let v = self.alloc(n);
                for (i, &l) in vars.iter().enumerate() {
                    self.push_local(l, v + i as u32);
                }
                self.block(*b);
                self.pop_locals(old);
            }
            St::Return(values) => self.ret(values),
            St::Jump | St::Nothing => {}
        }
        self.top = top;
    }

    /// `local a, b = x, y` as `rivet_top.a, rivet_top.b = x, y`, where all of
    /// it moves; and `local a, b`, where only those that stay are locals.
    fn local_moved(&mut self, vars: &[usize], values: &[E]) {
        let top = self.top;
        if values.is_empty() {
            for &l in vars.iter().filter(|&&l| !self.moved[l]) {
                let r = self.alloc(1);
                self.push_local(l, r);
            }
            return;
        }
        if vars.len() == 1 && values.len() == 1 {
            self.auto(values[0]);
        } else {
            let regs = self.alloc(vars.len() as u32);
            self.expr_list(values, regs, vars.len() as u32);
        }
        self.top = top;
    }

    fn local(&mut self, vars: &[usize], values: &[E]) {
        if values.len() <= vars.len() && vars.iter().all(|&l| self.a.const_local(l)) {
            return;
        }
        if vars.len() == 1 && values.len() == 1 {
            let l = vars[0];
            if let Some(src) = self.a.local_of(values[0])
                && let Some(r) = self.local_reg(values[0])
                && !self.a.locals[l].written
                && !self.a.locals[src].written
            {
                self.push_local(l, r);
                return;
            }
            if let Some(r) = self.try_reuse(l) {
                let top = self.top;
                self.expr(values[0], r, true);
                self.top = top;
                self.push_local(l, r);
                return;
            }
        }
        let regs = self.alloc(vars.len() as u32);
        let top = self.top;
        self.expr_list(values, regs, vars.len() as u32);
        self.top = top;
        for (i, &l) in vars.iter().enumerate() {
            self.push_local(l, regs + i as u32);
        }
    }

    fn assign(&mut self, targets: &[E], values: &[E]) {
        if targets.len() == 1 && values.len() == 1 {
            match self.lvalue(targets[0]) {
                Some(r) => self.expr(values[0], r, false),
                None => {
                    self.auto(values[0]);
                }
            }
            return;
        }
        let mut kinds = Vec::new();
        for &t in targets {
            kinds.push(self.lvalue(t));
        }
        // A local assigned and also read in the values takes a register for
        // the time between.
        for (k, &t) in targets.iter().enumerate() {
            if kinds[k].is_some()
                && let Some(l) = self.a.local_of(t)
                && values.iter().any(|&v| reads(self.a, v, l))
            {
                self.alloc(1);
            }
        }
        for (i, &v) in values.iter().enumerate() {
            if i >= targets.len() {
                self.side(v);
                continue;
            }
            if i + 1 == values.len() && targets.len() > values.len() {
                let rest = (targets.len() - values.len() + 1) as u32;
                let t = self.alloc(rest);
                self.expr_n(v, t, rest);
            } else {
                match kinds[i] {
                    Some(r) => self.expr(v, r, false),
                    None => {
                        self.auto(v);
                    }
                }
            }
        }
    }

    fn ret(&mut self, values: &[E]) {
        if values.is_empty() {
            return;
        }
        // Locals given back in a row, from their own registers.
        if let Some(r0) = self.local_reg(values[0])
            && values
                .iter()
                .enumerate()
                .all(|(i, &v)| self.local_reg(v) == Some(r0 + i as u32))
        {
            return;
        }
        if values.len() > 1 && values.iter().all(|&v| self.local_reg(v).is_some()) {
            let base = self.local_reg(values[0]).unwrap();
            let mut prefix = 1;
            while prefix < values.len()
                && self.local_reg(values[prefix]) == Some(base + prefix as u32)
            {
                prefix += 1;
            }
            if base + prefix as u32 == self.top {
                self.alloc((values.len() - prefix) as u32);
                return;
            }
        }
        if values.len() == 1 && !multi(self.a, values[0]) {
            let t = self.alloc(1);
            self.expr(values[0], t, true);
            return;
        }
        let t = self.alloc(values.len() as u32);
        for (i, &v) in values.iter().enumerate() {
            if i + 1 == values.len() {
                self.temp_mult(v, t + i as u32);
            } else {
                self.temp_top(v, t + i as u32);
            }
        }
    }

    /// The place an assignment writes: a local's register, or `None` for
    /// anything else, after working out its table and key.
    fn lvalue(&mut self, e: E) -> Option<u32> {
        match self.a.ex(e) {
            Ex::Local(..) => self.local_reg(e),
            Ex::Field(o, _) => {
                self.auto(*o);
                None
            }
            Ex::Index(o, k) => {
                self.auto(*o);
                if !self.k_index(*k) {
                    self.auto(*k);
                }
                None
            }
            _ => None,
        }
    }

    /// A key Luau writes into the instruction: a whole number from 1 to 256,
    /// or a string.
    fn k_index(&self, k: E) -> bool {
        match self.a.constant(k) {
            Some(Const::Num(n)) => n.fract() == 0.0 && (1.0..=256.0).contains(&n),
            Some(Const::Str) => true,
            _ => false,
        }
    }

    fn side(&mut self, e: E) {
        match self.a.ex(e) {
            Ex::Local(..) | Ex::Global(_) | Ex::Vararg | Ex::Func => {}
            _ if self.a.is_const(e) => {}
            _ => {
                let top = self.top;
                self.auto(e);
                self.top = top;
            }
        }
    }

    // ---- expressions

    /// `compileExprAuto`: the local's own register, or a new one.
    fn auto(&mut self, e: E) -> u32 {
        if let Some(r) = self.local_reg(e) {
            return r;
        }
        let r = self.alloc(1);
        self.expr(e, r, true);
        r
    }

    /// `compileExprTempTop`: into `t`, with every register past it free.
    fn temp_top(&mut self, e: E, t: u32) {
        let top = self.top;
        self.top = t + 1;
        self.expr(e, t, true);
        self.top = top;
    }

    fn temp_mult(&mut self, e: E, t: u32) {
        if matches!(self.a.ex(e), Ex::Call(..)) {
            let top = self.top;
            self.top = t;
            self.call(e, t, 0, true, true);
            self.top = top;
        } else {
            let top = self.top;
            self.top = t + 1;
            self.expr(e, t, true);
            self.top = top;
        }
    }

    fn expr_n(&mut self, e: E, t: u32, n: u32) {
        let top = self.top;
        match self.a.ex(e) {
            Ex::Call(..) => self.call(e, t, n, true, false),
            _ => self.expr(e, t, true),
        }
        self.top = top;
    }

    fn expr_list(&mut self, list: &[E], t: u32, n: u32) {
        let n = n as usize;
        for (i, &e) in list.iter().enumerate() {
            if i < n {
                if i + 1 == list.len() && list.len() < n {
                    self.expr_n(e, t + i as u32, (n - i) as u32);
                } else {
                    let top = self.top;
                    self.expr(e, t + i as u32, true);
                    self.top = top;
                }
            } else {
                self.side(e);
            }
        }
    }

    fn expr(&mut self, e: E, target: u32, temp: bool) {
        if self.a.is_const(e) {
            return;
        }
        let top = self.top;
        match self.a.ex(e).clone() {
            Ex::Group(x) => self.expr(x, target, temp),
            Ex::Nil | Ex::Bool(_) | Ex::Num(_) | Ex::Str | Ex::Vararg => {}
            Ex::Local(..) | Ex::Global(_) | Ex::Func => {}
            Ex::Call(..) => {
                if temp && target + 1 == self.top {
                    self.call(e, target, 1, true, false);
                } else {
                    self.call(e, target, 1, false, false);
                }
            }
            Ex::Field(o, _) => {
                let import = match self.a.ex(o) {
                    Ex::Global(g) => !self.a.written_globals.contains(g),
                    Ex::Field(r, false) => {
                        matches!(self.a.ex(*r), Ex::Global(g) if !self.a.written_globals.contains(g))
                    }
                    _ => false,
                };
                if !import && self.local_reg(o).is_none() {
                    if temp {
                        self.expr(o, target, true);
                    } else {
                        self.auto(o);
                    }
                }
            }
            Ex::Index(o, k) => {
                self.auto(o);
                if !self.k_index(k) {
                    self.auto(k);
                }
            }
            Ex::Table(items) => self.table(&items, target, temp),
            Ex::Not(x) | Ex::Unary(x) => {
                self.auto(x);
            }
            Ex::Binary(op, l, r) => match op {
                Bin::Arith | Bin::ArithLeft => {
                    if self.k_number(r) {
                        self.auto(l);
                    } else if op == Bin::ArithLeft && self.k_number(l) {
                        self.auto(r);
                    } else {
                        self.auto(l);
                        self.auto(r);
                    }
                }
                Bin::Concat => {
                    let parts = unroll(self.a, vec![l, r]);
                    let regs = self.alloc(parts.len() as u32);
                    for (i, &p) in parts.iter().enumerate() {
                        self.temp_top(p, regs + i as u32);
                    }
                }
                Bin::Eq | Bin::Cmp => self.compare(op, l, r),
                Bin::And | Bin::Or => self.and_or(op, l, r, target, temp),
            },
            Ex::IfElse(c, a, b) => match self.a.constant(c) {
                Some(k) => self.expr(if k.truthy() { a } else { b }, target, temp),
                None => {
                    let creg = self.local_reg(c);
                    let side = |s: &Self, x: E| s.local_reg(x).is_some() || s.a.is_const(x);
                    if creg.is_some() && creg == self.local_reg(a) && side(self, b) {
                        if !self.k_any(b) {
                            self.auto(b);
                        }
                    } else if creg.is_some() && creg == self.local_reg(b) && side(self, a) {
                        if !self.k_any(a) {
                            self.auto(a);
                        }
                    } else {
                        self.condition(c, None);
                        self.top = top;
                        self.expr(a, target, temp);
                        self.top = top;
                        self.expr(b, target, temp);
                    }
                }
            },
            Ex::Interp(parts) => {
                let n = parts
                    .iter()
                    .filter(|&&p| !matches!(self.a.constant(p), Some(Const::Str)))
                    .count() as u32;
                let count = 2 + n;
                let base = if temp && target + 1 == self.top {
                    self.alloc(count - 1).saturating_sub(1)
                } else {
                    self.alloc(count)
                };
                let mut k = 0;
                for &p in &parts {
                    if !matches!(self.a.constant(p), Some(Const::Str)) {
                        self.temp_top(p, base + 2 + k);
                        k += 1;
                    }
                }
            }
        }
        self.top = top;
    }

    fn compare(&mut self, op: Bin, l: E, r: E) {
        let top = self.top;
        let eq = op == Bin::Eq;
        let (mut left, mut right) = (l, r);
        let mut constant = self.a.is_const(right);
        if eq && !constant && self.a.is_const(left) {
            std::mem::swap(&mut left, &mut right);
            constant = true;
        }
        self.auto(left);
        if !(eq && constant) {
            self.auto(right);
        }
        self.top = top;
    }

    /// `compileConditionValue`: a test that jumps, its value in `target`
    /// when given.
    fn condition(&mut self, e: E, target: Option<u32>) {
        if self.a.is_const(e) {
            return;
        }
        let top = self.top;
        match self.a.ex(e).clone() {
            Ex::Binary(Bin::And | Bin::Or, l, r) => {
                self.condition(l, target);
                self.condition(r, target);
            }
            Ex::Binary(op @ (Bin::Eq | Bin::Cmp), l, r) => self.compare(op, l, r),
            Ex::Not(x) if target.is_none() => self.condition(x, None),
            Ex::Group(x) => self.condition(x, target),
            _ => match target {
                Some(t) => self.expr(e, t, true),
                None => {
                    self.auto(e);
                }
            },
        }
        self.top = top;
    }

    fn fast_condition(&self, e: E) -> bool {
        if self.a.is_const(e) {
            return true;
        }
        match self.a.ex(e) {
            Ex::Binary(Bin::And | Bin::Or | Bin::Eq | Bin::Cmp, ..) => true,
            Ex::Group(x) => self.fast_condition(*x),
            _ => false,
        }
    }

    fn and_or(&mut self, op: Bin, l: E, r: E, target: u32, temp: bool) {
        if let Some(k) = self.a.constant(l) {
            let and = op == Bin::And;
            self.expr(if and == k.truthy() { r } else { l }, target, temp);
            return;
        }
        if !self.fast_condition(l) && (self.local_reg(r).is_some() || self.k_any(r)) {
            self.auto(l);
            return;
        }
        let reg = if temp { target } else { self.alloc(1) };
        self.condition(l, Some(reg));
        self.expr(r, reg, true);
    }

    fn table(&mut self, items: &[(Option<E>, E)], target: u32, temp: bool) {
        if items.is_empty() {
            return;
        }
        let reg = if temp { target } else { self.alloc(1) };
        let _ = reg;
        let array = items.iter().filter(|(k, _)| k.is_none()).count() as u32;
        let chunk = array.min(16);
        let base = self.alloc(chunk);
        let mut current = 0;
        for (i, &(k, v)) in items.iter().enumerate() {
            if current > 0 && (k.is_some() || current == chunk) {
                current = 0;
            }
            match k {
                Some(k) => {
                    let top = self.top;
                    if !self.k_index(k) {
                        self.auto(k);
                    }
                    self.auto(v);
                    self.top = top;
                }
                None => {
                    let slot = base + current;
                    if i + 1 == items.len() {
                        self.temp_mult(v, slot);
                    } else {
                        self.temp_top(v, slot);
                    }
                    current += 1;
                }
            }
        }
    }

    /// `compileExprCall`, into `target` and the `count` after it.
    fn call(&mut self, e: E, _target: u32, count: u32, target_top: bool, _mult: bool) {
        let Ex::Call(f, method, args) = self.a.ex(e).clone() else {
            return;
        };
        let top = self.top;
        let n = 1 + method as u32 + args.len() as u32;
        let regs = n.max(count);
        let base = if target_top {
            self.alloc(regs - count).saturating_sub(count)
        } else {
            self.alloc(regs)
        };
        if method {
            if let Ex::Field(o, _) = self.a.ex(f).clone()
                && self.local_reg(o).is_none()
            {
                self.temp_top(o, base);
            }
        } else if !builtin(self.a, f) {
            self.temp_top(f, base);
        }
        let first = base + 1 + method as u32;
        for (i, &x) in args.iter().enumerate() {
            if i + 1 == args.len() {
                self.temp_mult(x, first + i as u32);
            } else {
                self.temp_top(x, first + i as u32);
            }
        }
        self.top = top;
    }
}

/// A global function or a field of a global library, which Luau calls
/// without loading it into the call's first register.
fn builtin(a: &Ast, f: E) -> bool {
    match a.ex(f) {
        Ex::Global(g) => !a.written_globals.contains(g),
        Ex::Field(o, false) => matches!(a.ex(*o), Ex::Global(g) if !a.written_globals.contains(g)),
        _ => false,
    }
}

/// `a .. (b .. c)` as the list of its parts, as `unrollConcats`.
fn unroll(a: &Ast, mut parts: Vec<E>) -> Vec<E> {
    while let Some(&last) = parts.last() {
        match a.ex(last) {
            Ex::Binary(Bin::Concat, l, r) => {
                let (l, r) = (*l, *r);
                *parts.last_mut().unwrap() = l;
                parts.push(r);
            }
            _ => break,
        }
    }
    parts
}

/// A call or `...`, which may give any number of values.
fn multi(a: &Ast, e: E) -> bool {
    matches!(a.ex(e), Ex::Call(..) | Ex::Vararg)
}

/// Whether `e` reads the local `l`.
fn reads(a: &Ast, e: E, l: usize) -> bool {
    match a.ex(e) {
        Ex::Local(x, _) => *x == l,
        Ex::Field(o, _) | Ex::Not(o) | Ex::Unary(o) | Ex::Group(o) => reads(a, *o, l),
        Ex::Index(o, k) => reads(a, *o, l) || reads(a, *k, l),
        Ex::Call(f, _, args) => reads(a, *f, l) || args.iter().any(|&x| reads(a, x, l)),
        Ex::Table(items) => items
            .iter()
            .any(|(k, v)| k.is_some_and(|k| reads(a, k, l)) || reads(a, *v, l)),
        Ex::Binary(_, x, y) => reads(a, *x, l) || reads(a, *y, l),
        Ex::IfElse(c, x, y) => reads(a, *c, l) || reads(a, *x, l) || reads(a, *y, l),
        Ex::Interp(parts) => parts.iter().any(|&x| reads(a, x, l)),
        _ => false,
    }
}

/// Whether control never goes on past `s` (`alwaysTerminates`).
fn terminates(a: &Ast, s: &Stmt) -> bool {
    match &s.st {
        St::Return(_) | St::Jump => true,
        St::Do(b) | St::Else(b) => a.blocks[*b].stmts.last().is_some_and(|x| terminates(a, x)),
        St::If(_, then, Some(els)) => {
            a.blocks[*then]
                .stmts
                .last()
                .is_some_and(|x| terminates(a, x))
                && terminates(a, els)
        }
        _ => false,
    }
}

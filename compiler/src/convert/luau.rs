//! Luau read whole, for `anvil convert`: its tokens, its syntax tree and its
//! comments, as Luau 0.750 reads them (Luau's `Parser.cpp` and its grammar,
//! luau.org/grammar, read 2026-12-15).
//!
//! Every statement and expression keeps its line, and every comment its line
//! and whether code came before it on that line, so the Anvil written from it
//! keeps the comments where they were.

use std::fmt;

/// A Luau string's bytes. Luau strings are bytes, not text.
pub type Bytes = Vec<u8>;

#[derive(Debug, Clone, PartialEq)]
pub enum Tok {
    Name(String),
    /// A number and how it was written.
    Number(f64, String),
    Str(Bytes),
    /// An interpolated string: its text pieces, and the tokens of each
    /// expression between them.
    Interp(Vec<Bytes>, Vec<Vec<Token>>),
    Sym(&'static str),
    Eof,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Token {
    pub tok: Tok,
    pub line: u32,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Comment {
    pub line: u32,
    /// The lines it ends on: a block comment can run over several.
    pub end_line: u32,
    /// Its text without `--`, or each line of a block comment.
    pub text: Vec<String>,
    /// Code came before it on its line.
    pub trailing: bool,
}

#[derive(Debug, Clone)]
pub struct Error {
    pub line: u32,
    pub message: String,
}

impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(f, "line {}: {}", self.line, self.message)
    }
}

fn err<T>(line: u32, message: impl Into<String>) -> Result<T, Error> {
    Err(Error {
        line,
        message: message.into(),
    })
}

const KEYWORDS: &[&str] = &[
    "and", "break", "do", "else", "elseif", "end", "false", "for", "function", "if", "in", "local",
    "nil", "not", "or", "repeat", "return", "then", "true", "until", "while",
];

const SYMBOLS: &[&str] = &[
    "...", "..=", "//=", "::", "//", "..", "==", "~=", "<=", ">=", "+=", "-=", "*=", "/=", "%=",
    "^=", "->", "+", "-", "*", "/", "%", "^", "#", "<", ">", "=", "(", ")", "{", "}", "[", "]",
    ";", ":", ",", ".", "?", "|", "&", "@",
];

/// Luau text to tokens and comments.
pub fn lex(src: &str) -> Result<(Vec<Token>, Vec<Comment>), Error> {
    let mut l = Lexer {
        b: src.as_bytes(),
        i: 0,
        line: 1,
        toks: Vec::new(),
        comments: Vec::new(),
        code_on_line: 0,
    };
    l.run(false)?;
    Ok((l.toks, l.comments))
}

struct Lexer<'a> {
    b: &'a [u8],
    i: usize,
    line: u32,
    toks: Vec<Token>,
    comments: Vec<Comment>,
    /// The last line a token was on.
    code_on_line: u32,
}

impl Lexer<'_> {
    fn peek(&self, k: usize) -> u8 {
        *self.b.get(self.i + k).unwrap_or(&0)
    }

    fn push(&mut self, tok: Tok, line: u32) {
        self.code_on_line = self.line;
        self.toks.push(Token { tok, line });
    }

    /// Lexes to the end, or, inside an interpolated string's `{ }`, to its
    /// closing `}`.
    fn run(&mut self, in_braces: bool) -> Result<(), Error> {
        let mut depth = 0usize;
        loop {
            let c = self.peek(0);
            match c {
                0 if self.i >= self.b.len() => {
                    if in_braces {
                        return err(self.line, "an interpolated string's `{` is never closed");
                    }
                    let line = self.line;
                    self.push(Tok::Eof, line);
                    return Ok(());
                }
                b'\n' => {
                    self.line += 1;
                    self.i += 1;
                }
                b' ' | b'\t' | b'\r' | 0x0b | 0x0c => self.i += 1,
                b'-' if self.peek(1) == b'-' => self.comment()?,
                b'"' | b'\'' => {
                    let line = self.line;
                    let s = self.quoted(c)?;
                    self.push(Tok::Str(s), line);
                }
                b'`' => self.interp()?,
                b'[' if self.peek(1) == b'[' || self.peek(1) == b'=' => {
                    let line = self.line;
                    match self.long_bracket()? {
                        Some(s) => self.push(Tok::Str(s.into_bytes()), line),
                        None => {
                            self.i += 1;
                            self.push(Tok::Sym("["), line);
                        }
                    }
                }
                b'0'..=b'9' => self.number()?,
                b'.' if self.peek(1).is_ascii_digit() => self.number()?,
                c if c == b'_' || c.is_ascii_alphabetic() => {
                    let start = self.i;
                    while {
                        let c = self.peek(0);
                        c == b'_' || c.is_ascii_alphanumeric()
                    } {
                        self.i += 1;
                    }
                    let w = std::str::from_utf8(&self.b[start..self.i])
                        .unwrap()
                        .to_string();
                    let line = self.line;
                    self.push(Tok::Name(w), line);
                }
                _ => {
                    let rest = &self.b[self.i..];
                    let Some(sym) = SYMBOLS.iter().find(|s| rest.starts_with(s.as_bytes())) else {
                        return err(self.line, format!("`{}` is not Luau", c as char));
                    };
                    if in_braces {
                        if *sym == "{" {
                            depth += 1;
                        } else if *sym == "}" {
                            if depth == 0 {
                                self.i += 1;
                                return Ok(());
                            }
                            depth -= 1;
                        }
                    }
                    self.i += sym.len();
                    let line = self.line;
                    self.push(Tok::Sym(sym), line);
                }
            }
        }
    }

    fn comment(&mut self) -> Result<(), Error> {
        let line = self.line;
        let trailing = self.code_on_line == line && !self.toks.is_empty();
        self.i += 2;
        if self.peek(0) == b'[' {
            let save = self.i;
            if let Some(text) = self.long_bracket()? {
                let mut lines: Vec<String> =
                    text.lines().map(|l| l.trim_end().to_string()).collect();
                while lines.last().is_some_and(|l| l.trim().is_empty()) {
                    lines.pop();
                }
                while lines.first().is_some_and(|l| l.trim().is_empty()) {
                    lines.remove(0);
                }
                self.comments.push(Comment {
                    line,
                    end_line: self.line,
                    text: lines,
                    trailing,
                });
                return Ok(());
            }
            self.i = save;
        }
        let start = self.i;
        while self.i < self.b.len() && self.peek(0) != b'\n' {
            self.i += 1;
        }
        let text = String::from_utf8_lossy(&self.b[start..self.i])
            .trim_end()
            .to_string();
        self.comments.push(Comment {
            line,
            end_line: line,
            text: vec![text],
            trailing,
        });
        Ok(())
    }

    /// `[[...]]` or `[==[...]==]` at `i`; `None` if `[` starts no long
    /// bracket. A newline right after the opening is left out, as Luau does.
    fn long_bracket(&mut self) -> Result<Option<String>, Error> {
        let mut k = 1;
        while self.peek(k) == b'=' {
            k += 1;
        }
        if self.peek(k) != b'[' {
            return Ok(None);
        }
        let level = k - 1;
        self.i += k + 1;
        if self.peek(0) == b'\r' {
            self.i += 1;
        }
        if self.peek(0) == b'\n' {
            self.i += 1;
            self.line += 1;
        }
        let start = self.i;
        loop {
            if self.i >= self.b.len() {
                return err(self.line, "a long string or comment is never closed");
            }
            if self.peek(0) == b']' {
                let mut j = 1;
                while self.peek(j) == b'=' {
                    j += 1;
                }
                if j - 1 == level && self.peek(j) == b']' {
                    let text = String::from_utf8_lossy(&self.b[start..self.i]).into_owned();
                    self.i += j + 1;
                    return Ok(Some(text));
                }
            }
            if self.peek(0) == b'\n' {
                self.line += 1;
            }
            self.i += 1;
        }
    }

    fn number(&mut self) -> Result<(), Error> {
        let start = self.i;
        let line = self.line;
        let value = if self.peek(0) == b'0' && matches!(self.peek(1), b'x' | b'X' | b'b' | b'B') {
            let radix = if matches!(self.peek(1), b'x' | b'X') {
                16
            } else {
                2
            };
            self.i += 2;
            let ds = self.i;
            while self.peek(0).is_ascii_alphanumeric() || self.peek(0) == b'_' {
                self.i += 1;
            }
            let digits: String = std::str::from_utf8(&self.b[ds..self.i])
                .unwrap()
                .chars()
                .filter(|c| *c != '_')
                .collect();
            match u64::from_str_radix(&digits, radix) {
                Ok(v) => v as f64,
                Err(_) => return err(line, "a malformed number"),
            }
        } else {
            while {
                let c = self.peek(0);
                c.is_ascii_digit()
                    || c == b'.'
                    || c == b'_'
                    || ((c == b'e' || c == b'E') && {
                        if matches!(self.peek(1), b'+' | b'-') {
                            self.i += 1;
                        }
                        true
                    })
            } {
                self.i += 1;
            }
            let text: String = std::str::from_utf8(&self.b[start..self.i])
                .unwrap()
                .chars()
                .filter(|c| *c != '_')
                .collect();
            match text.parse::<f64>() {
                Ok(v) => v,
                Err(_) => return err(line, format!("`{text}` is a malformed number")),
            }
        };
        let raw = std::str::from_utf8(&self.b[start..self.i])
            .unwrap()
            .to_string();
        self.push(Tok::Number(value, raw), line);
        Ok(())
    }

    /// One escape after `\`, its bytes pushed onto `out`.
    fn escape(&mut self, out: &mut Bytes) -> Result<(), Error> {
        let c = self.peek(0);
        self.i += 1;
        match c {
            b'n' => out.push(b'\n'),
            b't' => out.push(b'\t'),
            b'r' => out.push(b'\r'),
            b'a' => out.push(7),
            b'b' => out.push(8),
            b'f' => out.push(12),
            b'v' => out.push(11),
            b'\\' | b'"' | b'\'' | b'`' | b'{' | b'}' => out.push(c),
            b'\n' => {
                self.line += 1;
                out.push(b'\n');
            }
            b'\r' => {
                if self.peek(0) == b'\n' {
                    self.i += 1;
                }
                self.line += 1;
                out.push(b'\n');
            }
            b'z' => {
                while self.peek(0).is_ascii_whitespace() {
                    if self.peek(0) == b'\n' {
                        self.line += 1;
                    }
                    self.i += 1;
                }
            }
            b'x' => {
                let h = std::str::from_utf8(&self.b[self.i..(self.i + 2).min(self.b.len())])
                    .unwrap_or("");
                let v = u8::from_str_radix(h, 16)
                    .or_else(|_| err(self.line, "a malformed \\x escape"))?;
                self.i += 2;
                out.push(v);
            }
            b'u' => {
                if self.peek(0) != b'{' {
                    return err(self.line, "a malformed \\u escape");
                }
                let s = self.i + 1;
                while self.peek(0) != b'}' && self.i < self.b.len() {
                    self.i += 1;
                }
                let h = std::str::from_utf8(&self.b[s..self.i]).unwrap_or("");
                self.i += 1;
                let v = u32::from_str_radix(h, 16)
                    .or_else(|_| err(self.line, "a malformed \\u escape"))?;
                let ch = char::from_u32(v).ok_or_else(|| Error {
                    line: self.line,
                    message: "a \\u escape past Unicode".into(),
                })?;
                let mut buf = [0u8; 4];
                out.extend_from_slice(ch.encode_utf8(&mut buf).as_bytes());
            }
            b'0'..=b'9' => {
                let mut v = (c - b'0') as u32;
                for _ in 0..2 {
                    if self.peek(0).is_ascii_digit() {
                        v = v * 10 + (self.peek(0) - b'0') as u32;
                        self.i += 1;
                    }
                }
                if v > 255 {
                    return err(self.line, "a decimal escape past 255");
                }
                out.push(v as u8);
            }
            // Luau 0.750 keeps the character of an escape it doesn't
            // know, as Lua 5.1 did: `"\%"` is `"%"`.
            _ => out.push(c),
        }
        Ok(())
    }

    fn quoted(&mut self, q: u8) -> Result<Bytes, Error> {
        self.i += 1;
        let mut s = Vec::new();
        loop {
            let c = self.peek(0);
            if self.i >= self.b.len() || c == b'\n' {
                return err(self.line, "a string is never closed");
            }
            self.i += 1;
            if c == q {
                return Ok(s);
            }
            if c == b'\\' {
                self.escape(&mut s)?;
            } else {
                s.push(c);
            }
        }
    }

    fn interp(&mut self) -> Result<(), Error> {
        let line = self.line;
        self.i += 1;
        let mut parts = vec![Vec::new()];
        let mut exprs = Vec::new();
        loop {
            let c = self.peek(0);
            if self.i >= self.b.len() {
                return err(line, "an interpolated string is never closed");
            }
            self.i += 1;
            match c {
                b'`' => break,
                b'\\' => self.escape(parts.last_mut().unwrap())?,
                b'{' => {
                    let mut inner = Lexer {
                        b: self.b,
                        i: self.i,
                        line: self.line,
                        toks: Vec::new(),
                        comments: Vec::new(),
                        code_on_line: self.line,
                    };
                    inner.run(true)?;
                    self.i = inner.i;
                    self.line = inner.line;
                    let l = self.line;
                    inner.toks.push(Token {
                        tok: Tok::Eof,
                        line: l,
                    });
                    exprs.push(inner.toks);
                    parts.push(Vec::new());
                }
                b'\n' => {
                    self.line += 1;
                    parts.last_mut().unwrap().push(c);
                }
                _ => parts.last_mut().unwrap().push(c),
            }
        }
        self.push(Tok::Interp(parts, exprs), line);
        Ok(())
    }
}

// ---- The syntax tree.

#[derive(Debug, Clone, PartialEq)]
pub struct Block {
    pub stmts: Vec<Stmt>,
    /// The line of the `end` (or the file's end) that closes it.
    pub end_line: u32,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Stmt {
    pub kind: StmtKind,
    pub line: u32,
    pub end_line: u32,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Binding {
    pub name: String,
    pub ty: Option<Type>,
    pub line: u32,
    pub id: u32,
}

#[derive(Debug, Clone, PartialEq)]
pub enum StmtKind {
    /// `local`, or `const` for a name that is never set again.
    Local {
        names: Vec<Binding>,
        values: Vec<Expr>,
        is_const: bool,
    },
    LocalFunction {
        name: String,
        func: Func,
    },
    /// `function a.b.c:d() end`: the path, and the method name after `:`.
    Function {
        path: Vec<String>,
        method: Option<String>,
        func: Func,
    },
    Assign {
        targets: Vec<Expr>,
        values: Vec<Expr>,
    },
    Compound {
        target: Expr,
        op: BinOp,
        value: Expr,
    },
    Call(Expr),
    Do(Block),
    While {
        cond: Expr,
        body: Block,
    },
    Repeat {
        body: Block,
        cond: Expr,
    },
    If {
        arms: Vec<(Expr, Block)>,
        otherwise: Option<Block>,
    },
    NumFor {
        var: Binding,
        start: Expr,
        end: Expr,
        step: Option<Expr>,
        body: Block,
    },
    GenFor {
        vars: Vec<Binding>,
        exprs: Vec<Expr>,
        body: Block,
    },
    Return(Vec<Expr>),
    Break,
    Continue,
    TypeAlias {
        export: bool,
        name: String,
        generics: Vec<String>,
        ty: Type,
    },
    /// `type function`: read past, never converted.
    TypeFunction {
        name: String,
    },
}

#[derive(Debug, Clone, PartialEq)]
pub struct Func {
    pub generics: Vec<String>,
    pub params: Vec<Binding>,
    /// `...`, and its type if written.
    pub vararg: Option<Option<Type>>,
    pub ret: Option<Vec<Type>>,
    pub body: Block,
    pub line: u32,
    /// `@native` and the like.
    pub attributes: Vec<String>,
    pub id: u32,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum BinOp {
    Add,
    Sub,
    Mul,
    Div,
    IDiv,
    Mod,
    Pow,
    Concat,
    Eq,
    Ne,
    Lt,
    Le,
    Gt,
    Ge,
    And,
    Or,
}

impl BinOp {
    /// Luau's left and right priorities (`Parser.cpp`, `binaryPriority`).
    fn priority(self) -> (u8, u8) {
        use BinOp::*;
        match self {
            Add | Sub => (6, 6),
            Mul | Div | IDiv | Mod => (7, 7),
            Pow => (10, 9),
            Concat => (5, 4),
            Eq | Ne | Lt | Le | Gt | Ge => (3, 3),
            And => (2, 2),
            Or => (1, 1),
        }
    }

    pub fn luau(self) -> &'static str {
        use BinOp::*;
        match self {
            Add => "+",
            Sub => "-",
            Mul => "*",
            Div => "/",
            IDiv => "//",
            Mod => "%",
            Pow => "^",
            Concat => "..",
            Eq => "==",
            Ne => "~=",
            Lt => "<",
            Le => "<=",
            Gt => ">",
            Ge => ">=",
            And => "and",
            Or => "or",
        }
    }
}

const UNARY_PRIORITY: u8 = 8;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum UnOp {
    Neg,
    Not,
    Len,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Expr {
    pub kind: ExprKind,
    pub line: u32,
    /// Unique among every file read with the same counter.
    pub id: u32,
}

#[derive(Debug, Clone, PartialEq)]
pub enum ExprKind {
    Nil,
    True,
    False,
    Number(f64, String),
    Str(Bytes),
    Interp(Vec<Bytes>, Vec<Expr>),
    Vararg,
    Function(Box<Func>),
    Table(Vec<Field>),
    Name(String),
    Paren(Box<Expr>),
    Index(Box<Expr>, Box<Expr>),
    Field(Box<Expr>, String),
    Call(Box<Expr>, Vec<Expr>),
    Method(Box<Expr>, String, Vec<Expr>),
    Unary(UnOp, Box<Expr>),
    Binary(BinOp, Box<Expr>, Box<Expr>),
    /// `if a then b elseif c then d else e`.
    IfElse(Vec<(Expr, Expr)>, Box<Expr>),
    Cast(Box<Expr>, Type),
}

#[derive(Debug, Clone, PartialEq)]
pub enum Field {
    Item(Expr),
    Named(String, Expr),
    Keyed(Expr, Expr),
}

#[derive(Debug, Clone, PartialEq)]
pub enum Type {
    /// `T`, `Enum.Material`, `Foo<number>`: prefix, name and arguments.
    Name(Option<String>, String, Vec<Type>),
    Typeof(Box<Expr>),
    Table {
        props: Vec<(String, Type)>,
        indexer: Option<(Box<Type>, Box<Type>)>,
    },
    /// `{T}`.
    Array(Box<Type>),
    Func {
        params: Vec<(Option<String>, Type)>,
        vararg: Option<Box<Type>>,
        ret: Vec<Type>,
    },
    Union(Vec<Type>),
    Intersection(Vec<Type>),
    Optional(Box<Type>),
    Nil,
    StrLit(Bytes),
    BoolLit(bool),
    /// `...T` or `T...` in a pack.
    Pack(Box<Type>),
}

/// A whole Luau file.
#[derive(Debug, Clone)]
pub struct Chunk {
    pub body: Block,
    pub comments: Vec<Comment>,
    /// `--!strict` and the like, from the file's first lines.
    pub mode: Option<String>,
}

pub fn parse(src: &str) -> Result<Chunk, Error> {
    parse_with(src, &mut 0)
}

/// Reads `src`, numbering its expressions, bindings and functions on from
/// `next`.
pub fn parse_with(src: &str, next: &mut u32) -> Result<Chunk, Error> {
    let (toks, comments) = lex(src)?;
    let mode = comments
        .iter()
        .filter(|c| !c.trailing)
        .find_map(|c| c.text[0].strip_prefix('!').map(|m| m.trim().to_string()));
    let mut p = Parser { toks, i: 0, next };
    let body = p.block()?;
    if p.tok() != &Tok::Eof {
        return err(
            p.line(),
            format!("`{}` where a statement should start", p.shown()),
        );
    }
    let comments = comments
        .into_iter()
        .filter(|c| !c.text.first().is_some_and(|t| t.starts_with('!')))
        .collect();
    Ok(Chunk {
        body,
        comments,
        mode,
    })
}

struct Parser<'n> {
    toks: Vec<Token>,
    i: usize,
    next: &'n mut u32,
}

impl Parser<'_> {
    fn id(&mut self) -> u32 {
        *self.next += 1;
        *self.next
    }

    fn tok(&self) -> &Tok {
        &self.toks[self.i].tok
    }

    fn tok_at(&self, k: usize) -> &Tok {
        &self.toks[(self.i + k).min(self.toks.len() - 1)].tok
    }

    fn line(&self) -> u32 {
        self.toks[self.i].line
    }

    fn prev_line(&self) -> u32 {
        self.toks[self.i.saturating_sub(1)].line
    }

    fn shown(&self) -> String {
        match self.tok() {
            Tok::Name(n) => n.clone(),
            Tok::Number(_, r) => r.clone(),
            Tok::Str(_) | Tok::Interp(..) => "a string".into(),
            Tok::Sym(s) => s.to_string(),
            Tok::Eof => "the end of the file".into(),
        }
    }

    fn is(&self, s: &str) -> bool {
        matches!(self.tok(), Tok::Sym(x) if *x == s)
    }

    fn is_word(&self, w: &str) -> bool {
        matches!(self.tok(), Tok::Name(x) if x == w)
    }

    fn eat(&mut self, s: &str) -> bool {
        if self.is(s) || self.is_word(s) {
            self.i += 1;
            true
        } else {
            false
        }
    }

    fn expect(&mut self, s: &str) -> Result<(), Error> {
        if self.eat(s) {
            Ok(())
        } else {
            err(
                self.line(),
                format!("`{s}` expected, `{}` found", self.shown()),
            )
        }
    }

    fn name(&mut self) -> Result<String, Error> {
        match self.tok().clone() {
            Tok::Name(n) if !KEYWORDS.contains(&n.as_str()) => {
                self.i += 1;
                Ok(n)
            }
            _ => err(
                self.line(),
                format!("a name expected, `{}` found", self.shown()),
            ),
        }
    }

    /// A name after `.` or `:`, where keywords are names too.
    fn any_name(&mut self) -> Result<String, Error> {
        match self.tok().clone() {
            Tok::Name(n) => {
                self.i += 1;
                Ok(n)
            }
            _ => err(
                self.line(),
                format!("a name expected, `{}` found", self.shown()),
            ),
        }
    }

    fn block_ends(&self) -> bool {
        matches!(self.tok(), Tok::Eof)
            || ["end", "else", "elseif", "until"]
                .iter()
                .any(|w| self.is_word(w))
    }

    fn block(&mut self) -> Result<Block, Error> {
        let mut stmts = Vec::new();
        while !self.block_ends() {
            if self.eat(";") {
                continue;
            }
            let is_return = self.is_word("return");
            stmts.push(self.statement()?);
            self.eat(";");
            if is_return {
                break;
            }
        }
        Ok(Block {
            stmts,
            end_line: self.line(),
        })
    }

    fn statement(&mut self) -> Result<Stmt, Error> {
        let line = self.line();
        let kind = self.statement_kind()?;
        Ok(Stmt {
            kind,
            line,
            end_line: self.prev_line(),
        })
    }

    fn attributes(&mut self) -> Result<Vec<String>, Error> {
        let mut attrs = Vec::new();
        while self.eat("@") {
            if self.eat("[") {
                let mut depth = 1;
                while depth > 0 {
                    if self.is("[") {
                        depth += 1;
                    } else if self.is("]") {
                        depth -= 1;
                    } else if self.tok() == &Tok::Eof {
                        return err(self.line(), "an attribute list is never closed");
                    }
                    self.i += 1;
                }
                attrs.push("[...]".into());
            } else {
                attrs.push(self.any_name()?);
            }
        }
        Ok(attrs)
    }

    fn statement_kind(&mut self) -> Result<StmtKind, Error> {
        let attrs = if self.is("@") {
            self.attributes()?
        } else {
            Vec::new()
        };
        if let Tok::Name(w) = self.tok().clone() {
            let is_const = w == "const"
                && matches!(self.tok_at(1), Tok::Name(n) if n == "function" || !KEYWORDS.contains(&n.as_str()));
            match w.as_str() {
                "local" | "const" if w == "local" || is_const => {
                    self.i += 1;
                    if self.eat("function") {
                        let name = self.name()?;
                        let mut func = self.func_body()?;
                        func.attributes = attrs;
                        return Ok(StmtKind::LocalFunction { name, func });
                    }
                    let mut names = Vec::new();
                    loop {
                        let bline = self.line();
                        let name = self.name()?;
                        let ty = if self.eat(":") {
                            Some(self.ty()?)
                        } else {
                            None
                        };
                        names.push(Binding {
                            name,
                            ty,
                            line: bline,
                            id: self.id(),
                        });
                        if !self.eat(",") {
                            break;
                        }
                    }
                    let values = if self.eat("=") {
                        self.expr_list()?
                    } else {
                        Vec::new()
                    };
                    return Ok(StmtKind::Local {
                        names,
                        values,
                        is_const,
                    });
                }
                "function" => {
                    self.i += 1;
                    let mut path = vec![self.name()?];
                    while self.eat(".") {
                        path.push(self.any_name()?);
                    }
                    let method = if self.eat(":") {
                        Some(self.any_name()?)
                    } else {
                        None
                    };
                    let mut func = self.func_body()?;
                    func.attributes = attrs;
                    return Ok(StmtKind::Function { path, method, func });
                }
                "if" => {
                    self.i += 1;
                    let mut arms = Vec::new();
                    let cond = self.expr()?;
                    self.expect("then")?;
                    let body = self.block()?;
                    arms.push((cond, body));
                    let mut otherwise = None;
                    loop {
                        if self.eat("elseif") {
                            let cond = self.expr()?;
                            self.expect("then")?;
                            arms.push((cond, self.block()?));
                        } else if self.eat("else") {
                            otherwise = Some(self.block()?);
                            self.expect("end")?;
                            break;
                        } else {
                            self.expect("end")?;
                            break;
                        }
                    }
                    return Ok(StmtKind::If { arms, otherwise });
                }
                "while" => {
                    self.i += 1;
                    let cond = self.expr()?;
                    self.expect("do")?;
                    let body = self.block()?;
                    self.expect("end")?;
                    return Ok(StmtKind::While { cond, body });
                }
                "repeat" => {
                    self.i += 1;
                    let body = self.block()?;
                    self.expect("until")?;
                    let cond = self.expr()?;
                    return Ok(StmtKind::Repeat { body, cond });
                }
                "do" => {
                    self.i += 1;
                    let body = self.block()?;
                    self.expect("end")?;
                    return Ok(StmtKind::Do(body));
                }
                "for" => {
                    self.i += 1;
                    let bline = self.line();
                    let first = self.name()?;
                    let first_ty = if self.eat(":") {
                        Some(self.ty()?)
                    } else {
                        None
                    };
                    let first = Binding {
                        name: first,
                        ty: first_ty,
                        line: bline,
                        id: self.id(),
                    };
                    if self.eat("=") {
                        let start = self.expr()?;
                        self.expect(",")?;
                        let end = self.expr()?;
                        let step = if self.eat(",") {
                            Some(self.expr()?)
                        } else {
                            None
                        };
                        self.expect("do")?;
                        let body = self.block()?;
                        self.expect("end")?;
                        return Ok(StmtKind::NumFor {
                            var: first,
                            start,
                            end,
                            step,
                            body,
                        });
                    }
                    let mut vars = vec![first];
                    while self.eat(",") {
                        let bline = self.line();
                        let name = self.name()?;
                        let ty = if self.eat(":") {
                            Some(self.ty()?)
                        } else {
                            None
                        };
                        vars.push(Binding {
                            name,
                            ty,
                            line: bline,
                            id: self.id(),
                        });
                    }
                    self.expect("in")?;
                    let exprs = self.expr_list()?;
                    self.expect("do")?;
                    let body = self.block()?;
                    self.expect("end")?;
                    return Ok(StmtKind::GenFor { vars, exprs, body });
                }
                "return" => {
                    self.i += 1;
                    let values = if self.block_ends() || self.is(";") {
                        Vec::new()
                    } else {
                        self.expr_list()?
                    };
                    return Ok(StmtKind::Return(values));
                }
                "break" => {
                    self.i += 1;
                    return Ok(StmtKind::Break);
                }
                "continue" if self.statement_word_ends() => {
                    self.i += 1;
                    return Ok(StmtKind::Continue);
                }
                "export" if matches!(self.tok_at(1), Tok::Name(n) if n == "type") => {
                    self.i += 1;
                    return self.type_statement(true);
                }
                "type" if matches!(self.tok_at(1), Tok::Name(_)) => {
                    return self.type_statement(false);
                }
                _ => {}
            }
        }
        // An assignment or a call.
        let first = self.suffixed()?;
        if self.is(",") || self.is("=") {
            let mut targets = vec![first];
            while self.eat(",") {
                targets.push(self.suffixed()?);
            }
            self.expect("=")?;
            let values = self.expr_list()?;
            for t in &targets {
                if !matches!(
                    t.kind,
                    ExprKind::Name(_) | ExprKind::Index(..) | ExprKind::Field(..)
                ) {
                    return err(t.line, "only a name, a field or an index can be assigned");
                }
            }
            return Ok(StmtKind::Assign { targets, values });
        }
        let compound = [
            ("+=", BinOp::Add),
            ("-=", BinOp::Sub),
            ("*=", BinOp::Mul),
            ("/=", BinOp::Div),
            ("//=", BinOp::IDiv),
            ("%=", BinOp::Mod),
            ("^=", BinOp::Pow),
            ("..=", BinOp::Concat),
        ];
        for (sym, op) in compound {
            if self.eat(sym) {
                let value = self.expr()?;
                return Ok(StmtKind::Compound {
                    target: first,
                    op,
                    value,
                });
            }
        }
        match first.kind {
            ExprKind::Call(..) | ExprKind::Method(..) => Ok(StmtKind::Call(first)),
            _ => err(
                first.line,
                "a statement here is neither a call nor an assignment",
            ),
        }
    }

    /// `continue` is a statement when no expression goes on from it.
    fn statement_word_ends(&self) -> bool {
        !matches!(
            self.tok_at(1),
            Tok::Sym("(" | "." | "=" | "[" | ":" | "," | "{" | "+=" | "-=")
                | Tok::Str(_)
                | Tok::Interp(..)
        )
    }

    fn type_statement(&mut self, export: bool) -> Result<StmtKind, Error> {
        self.expect("type")?;
        if self.is_word("function") {
            self.i += 1;
            let name = self.name()?;
            self.func_body()?;
            return Ok(StmtKind::TypeFunction { name });
        }
        let name = self.name()?;
        let generics = self.generic_names(true)?;
        self.expect("=")?;
        let ty = self.ty()?;
        Ok(StmtKind::TypeAlias {
            export,
            name,
            generics,
            ty,
        })
    }

    /// `<T, U...>`, with defaults read past when allowed.
    fn generic_names(&mut self, defaults: bool) -> Result<Vec<String>, Error> {
        let mut names = Vec::new();
        if !self.eat("<") {
            return Ok(names);
        }
        loop {
            let n = self.name()?;
            self.eat("...");
            names.push(n);
            if defaults && self.eat("=") {
                self.ty_or_pack()?;
            }
            if !self.eat(",") {
                break;
            }
        }
        self.expect(">")?;
        Ok(names)
    }

    fn func_body(&mut self) -> Result<Func, Error> {
        let line = self.line();
        let generics = self.generic_names(false)?;
        self.expect("(")?;
        let mut params = Vec::new();
        let mut vararg = None;
        if !self.is(")") {
            loop {
                if self.eat("...") {
                    let ty = if self.eat(":") {
                        Some(self.ty_or_pack()?)
                    } else {
                        None
                    };
                    vararg = Some(ty);
                    break;
                }
                let bline = self.line();
                let name = self.name()?;
                let ty = if self.eat(":") {
                    Some(self.ty()?)
                } else {
                    None
                };
                params.push(Binding {
                    name,
                    ty,
                    line: bline,
                    id: self.id(),
                });
                if !self.eat(",") {
                    break;
                }
            }
        }
        self.expect(")")?;
        let ret = if self.eat(":") {
            Some(self.return_type()?)
        } else {
            None
        };
        let body = self.block()?;
        self.expect("end")?;
        Ok(Func {
            generics,
            params,
            vararg,
            ret,
            body,
            line,
            attributes: Vec::new(),
            id: self.id(),
        })
    }

    fn expr_list(&mut self) -> Result<Vec<Expr>, Error> {
        let mut v = vec![self.expr()?];
        while self.eat(",") {
            v.push(self.expr()?);
        }
        Ok(v)
    }

    pub fn expr(&mut self) -> Result<Expr, Error> {
        self.sub_expr(0)
    }

    fn binop(&self) -> Option<BinOp> {
        use BinOp::*;
        Some(match self.tok() {
            Tok::Sym("+") => Add,
            Tok::Sym("-") => Sub,
            Tok::Sym("*") => Mul,
            Tok::Sym("/") => Div,
            Tok::Sym("//") => IDiv,
            Tok::Sym("%") => Mod,
            Tok::Sym("^") => Pow,
            Tok::Sym("..") => Concat,
            Tok::Sym("==") => Eq,
            Tok::Sym("~=") => Ne,
            Tok::Sym("<") => Lt,
            Tok::Sym("<=") => Le,
            Tok::Sym(">") => Gt,
            Tok::Sym(">=") => Ge,
            Tok::Name(n) if n == "and" => And,
            Tok::Name(n) if n == "or" => Or,
            _ => return None,
        })
    }

    fn sub_expr(&mut self, limit: u8) -> Result<Expr, Error> {
        let line = self.line();
        let unary = match self.tok() {
            Tok::Name(n) if n == "not" => Some(UnOp::Not),
            Tok::Sym("-") => Some(UnOp::Neg),
            Tok::Sym("#") => Some(UnOp::Len),
            _ => None,
        };
        let mut left = if let Some(op) = unary {
            self.i += 1;
            let operand = self.sub_expr(UNARY_PRIORITY)?;
            Expr {
                kind: ExprKind::Unary(op, Box::new(operand)),
                line,
                id: self.id(),
            }
        } else {
            self.as_expr()?
        };
        while let Some(op) = self.binop() {
            let (l, r) = op.priority();
            if l <= limit {
                break;
            }
            self.i += 1;
            let right = self.sub_expr(r)?;
            let line = left.line;
            left = Expr {
                kind: ExprKind::Binary(op, Box::new(left), Box::new(right)),
                line,
                id: self.id(),
            };
        }
        Ok(left)
    }

    fn as_expr(&mut self) -> Result<Expr, Error> {
        let mut e = self.simple_expr()?;
        while self.eat("::") {
            let ty = self.ty()?;
            let line = e.line;
            e = Expr {
                kind: ExprKind::Cast(Box::new(e), ty),
                line,
                id: self.id(),
            };
        }
        Ok(e)
    }

    fn simple_expr(&mut self) -> Result<Expr, Error> {
        let line = self.line();
        let kind = match self.tok().clone() {
            Tok::Number(v, raw) => {
                self.i += 1;
                ExprKind::Number(v, raw)
            }
            Tok::Str(s) => {
                self.i += 1;
                ExprKind::Str(s)
            }
            Tok::Interp(parts, exprs) => {
                self.i += 1;
                let mut es = Vec::new();
                for toks in exprs {
                    let mut p = Parser {
                        toks,
                        i: 0,
                        next: &mut *self.next,
                    };
                    let e = p.expr()?;
                    if p.tok() != &Tok::Eof {
                        return err(
                            p.line(),
                            "an interpolated string's `{ }` holds more than one value",
                        );
                    }
                    es.push(e);
                }
                ExprKind::Interp(parts, es)
            }
            Tok::Sym("...") => {
                self.i += 1;
                ExprKind::Vararg
            }
            Tok::Sym("{") => return self.table(),
            Tok::Sym("@") => {
                let attrs = self.attributes()?;
                self.expect("function")?;
                let mut f = self.func_body()?;
                f.attributes = attrs;
                ExprKind::Function(Box::new(f))
            }
            Tok::Name(w) => match w.as_str() {
                "nil" => {
                    self.i += 1;
                    ExprKind::Nil
                }
                "true" => {
                    self.i += 1;
                    ExprKind::True
                }
                "false" => {
                    self.i += 1;
                    ExprKind::False
                }
                "function" => {
                    self.i += 1;
                    ExprKind::Function(Box::new(self.func_body()?))
                }
                "if" => {
                    self.i += 1;
                    let mut arms = Vec::new();
                    let c = self.expr()?;
                    self.expect("then")?;
                    let v = self.expr()?;
                    arms.push((c, v));
                    loop {
                        if self.eat("elseif") {
                            let c = self.expr()?;
                            self.expect("then")?;
                            let v = self.expr()?;
                            arms.push((c, v));
                        } else {
                            self.expect("else")?;
                            let e = self.expr()?;
                            return Ok(Expr {
                                kind: ExprKind::IfElse(arms, Box::new(e)),
                                line,
                                id: self.id(),
                            });
                        }
                    }
                }
                _ => return self.suffixed(),
            },
            _ => return self.suffixed(),
        };
        Ok(Expr {
            kind,
            line,
            id: self.id(),
        })
    }

    fn primary(&mut self) -> Result<Expr, Error> {
        let line = self.line();
        if self.eat("(") {
            let e = self.expr()?;
            self.expect(")")?;
            return Ok(Expr {
                kind: ExprKind::Paren(Box::new(e)),
                line,
                id: self.id(),
            });
        }
        let n = self.name()?;
        Ok(Expr {
            kind: ExprKind::Name(n),
            line,
            id: self.id(),
        })
    }

    fn suffixed(&mut self) -> Result<Expr, Error> {
        let mut e = self.primary()?;
        loop {
            let line = self.line();
            match self.tok().clone() {
                Tok::Sym(".") => {
                    self.i += 1;
                    let n = self.any_name()?;
                    e = Expr {
                        kind: ExprKind::Field(Box::new(e), n),
                        line,
                        id: self.id(),
                    };
                }
                Tok::Sym("[") => {
                    self.i += 1;
                    let k = self.expr()?;
                    self.expect("]")?;
                    e = Expr {
                        kind: ExprKind::Index(Box::new(e), Box::new(k)),
                        line,
                        id: self.id(),
                    };
                }
                Tok::Sym(":") => {
                    self.i += 1;
                    let n = self.any_name()?;
                    self.type_instantiation()?;
                    let args = self.call_args()?;
                    e = Expr {
                        kind: ExprKind::Method(Box::new(e), n, args),
                        line,
                        id: self.id(),
                    };
                }
                Tok::Sym("<") if matches!(self.tok_at(1), Tok::Sym("<")) => {
                    self.type_instantiation()?;
                }
                Tok::Sym("(") | Tok::Sym("{") | Tok::Str(_) | Tok::Interp(..) => {
                    // A `(` on a new line still calls, as Luau reads it.
                    let args = self.call_args()?;
                    e = Expr {
                        kind: ExprKind::Call(Box::new(e), args),
                        line,
                        id: self.id(),
                    };
                }
                _ => return Ok(e),
            }
        }
    }

    /// `<<T, U>>` before a call's values, the types a generic function is
    /// called with (Luau 0.689 on): read past, since Anvil learns them.
    fn type_instantiation(&mut self) -> Result<(), Error> {
        if !(self.is("<") && matches!(self.tok_at(1), Tok::Sym("<"))) {
            return Ok(());
        }
        self.i += 2;
        loop {
            self.ty_or_pack()?;
            if !self.eat(",") {
                break;
            }
        }
        self.expect(">")?;
        self.expect(">")
    }

    fn call_args(&mut self) -> Result<Vec<Expr>, Error> {
        match self.tok().clone() {
            Tok::Str(s) => {
                let line = self.line();
                self.i += 1;
                Ok(vec![Expr {
                    kind: ExprKind::Str(s),
                    line,
                    id: self.id(),
                }])
            }
            Tok::Interp(..) => Ok(vec![self.simple_expr()?]),
            Tok::Sym("{") => Ok(vec![self.table()?]),
            Tok::Sym("(") => {
                self.i += 1;
                let args = if self.is(")") {
                    Vec::new()
                } else {
                    self.expr_list()?
                };
                self.expect(")")?;
                Ok(args)
            }
            _ => err(self.line(), "a call's values expected"),
        }
    }

    fn table(&mut self) -> Result<Expr, Error> {
        let line = self.line();
        self.expect("{")?;
        let mut fields = Vec::new();
        while !self.is("}") {
            if self.eat("[") {
                let k = self.expr()?;
                self.expect("]")?;
                self.expect("=")?;
                let v = self.expr()?;
                fields.push(Field::Keyed(k, v));
            } else if matches!(self.tok(), Tok::Name(_)) && self.tok_at(1) == &Tok::Sym("=") {
                let n = self.any_name()?;
                self.expect("=")?;
                let v = self.expr()?;
                fields.push(Field::Named(n, v));
            } else {
                fields.push(Field::Item(self.expr()?));
            }
            if !self.eat(",") && !self.eat(";") {
                break;
            }
        }
        self.expect("}")?;
        Ok(Expr {
            kind: ExprKind::Table(fields),
            line,
            id: self.id(),
        })
    }

    // ---- Types.

    fn return_type(&mut self) -> Result<Vec<Type>, Error> {
        if self.is("(") {
            // `(A, B)` is several values, unless `->` follows (a function type).
            let save = self.i;
            let (t, pack) = self.paren_or_func_ty()?;
            if self.is("|") || self.is("&") || self.is("?") {
                self.i = save;
                return Ok(vec![self.ty()?]);
            }
            if let (Type::Func { params, vararg, .. }, true) = (&t, pack) {
                let mut list: Vec<Type> = params.iter().map(|(_, t)| t.clone()).collect();
                if let Some(v) = vararg {
                    list.push(Type::Pack(v.clone()));
                }
                return Ok(list);
            }
            return Ok(vec![t]);
        }
        Ok(vec![self.ty_or_pack()?])
    }

    fn ty_or_pack(&mut self) -> Result<Type, Error> {
        if self.eat("...") {
            return Ok(Type::Pack(Box::new(self.ty()?)));
        }
        if matches!(self.tok(), Tok::Name(_)) && self.tok_at(1) == &Tok::Sym("...") {
            let n = self.name()?;
            self.i += 1;
            return Ok(Type::Pack(Box::new(Type::Name(None, n, Vec::new()))));
        }
        self.ty()
    }

    pub fn ty(&mut self) -> Result<Type, Error> {
        // A leading `|` or `&` is allowed.
        if self.is("|") || self.is("&") {
            self.i += 1;
        }
        let first = self.ty_postfix()?;
        if self.is("|") {
            let mut v = vec![first];
            while self.eat("|") {
                v.push(self.ty_postfix()?);
            }
            return Ok(Type::Union(v));
        }
        if self.is("&") {
            let mut v = vec![first];
            while self.eat("&") {
                v.push(self.ty_postfix()?);
            }
            return Ok(Type::Intersection(v));
        }
        Ok(first)
    }

    fn ty_postfix(&mut self) -> Result<Type, Error> {
        let mut t = self.simple_ty()?;
        while self.eat("?") {
            t = Type::Optional(Box::new(t));
        }
        Ok(t)
    }

    fn simple_ty(&mut self) -> Result<Type, Error> {
        match self.tok().clone() {
            Tok::Str(s) => {
                self.i += 1;
                Ok(Type::StrLit(s))
            }
            Tok::Name(n) if n == "nil" => {
                self.i += 1;
                Ok(Type::Nil)
            }
            Tok::Name(n) if n == "true" || n == "false" => {
                self.i += 1;
                Ok(Type::BoolLit(n == "true"))
            }
            Tok::Name(n) if n == "typeof" && self.tok_at(1) == &Tok::Sym("(") => {
                self.i += 2;
                let e = self.expr()?;
                self.expect(")")?;
                Ok(Type::Typeof(Box::new(e)))
            }
            Tok::Name(_) => {
                let first = self.any_name()?;
                let (prefix, name) = if self.eat(".") {
                    (Some(first), self.any_name()?)
                } else {
                    (None, first)
                };
                let mut args = Vec::new();
                if self.eat("<") {
                    if !self.is(">") {
                        loop {
                            if self.is("(") {
                                // A type pack `(A, B)` as an argument.
                                args.push(self.paren_or_func_ty()?.0);
                            } else {
                                args.push(self.ty_or_pack()?);
                            }
                            if !self.eat(",") {
                                break;
                            }
                        }
                    }
                    self.expect(">")?;
                }
                Ok(Type::Name(prefix, name, args))
            }
            Tok::Sym("{") => self.table_ty(),
            Tok::Sym("(") | Tok::Sym("<") => Ok(self.paren_or_func_ty()?.0),
            _ => err(
                self.line(),
                format!("a type expected, `{}` found", self.shown()),
            ),
        }
    }

    /// A function type, a type in parentheses, or a pack `(A, B)`, which
    /// comes back as a function type with no values given back, and `true`.
    fn paren_or_func_ty(&mut self) -> Result<(Type, bool), Error> {
        let _generics = self.generic_names(false)?;
        self.expect("(")?;
        let mut params = Vec::new();
        let mut vararg = None;
        if !self.is(")") {
            loop {
                if self.eat("...") {
                    vararg = Some(Box::new(self.ty()?));
                    break;
                }
                if matches!(self.tok(), Tok::Name(_)) && self.tok_at(1) == &Tok::Sym("...") {
                    let n = self.name()?;
                    self.i += 1;
                    vararg = Some(Box::new(Type::Name(None, n, Vec::new())));
                    break;
                }
                let named = matches!(self.tok(), Tok::Name(_)) && self.tok_at(1) == &Tok::Sym(":");
                let pname = if named {
                    let n = self.any_name()?;
                    self.i += 1;
                    Some(n)
                } else {
                    None
                };
                params.push((pname, self.ty()?));
                if !self.eat(",") {
                    break;
                }
            }
        }
        self.expect(")")?;
        if self.eat("->") {
            let ret = self.return_type()?;
            return Ok((
                Type::Func {
                    params,
                    vararg,
                    ret,
                },
                false,
            ));
        }
        if params.len() == 1 && params[0].0.is_none() && vararg.is_none() {
            return Ok((params.pop().unwrap().1, false));
        }
        // A type pack written as `(A, B)`, kept as a function's values.
        Ok((
            Type::Func {
                params,
                vararg,
                ret: Vec::new(),
            },
            true,
        ))
    }

    fn table_ty(&mut self) -> Result<Type, Error> {
        self.expect("{")?;
        let mut props = Vec::new();
        let mut indexer = None;
        // `{T}` is an array.
        let save = self.i;
        if !self.is("}")
            && !(matches!(self.tok(), Tok::Name(_)) && self.tok_at(1) == &Tok::Sym(":"))
            && !self.is("[")
        {
            let access = matches!(self.tok(), Tok::Name(n) if n == "read" || n == "write")
                && matches!(self.tok_at(1), Tok::Name(_) | Tok::Sym("["));
            if !access {
                let t = self.ty()?;
                if self.eat("}") {
                    return Ok(Type::Array(Box::new(t)));
                }
                self.i = save;
            }
        }
        while !self.is("}") {
            if matches!(self.tok(), Tok::Name(n) if n == "read" || n == "write")
                && matches!(self.tok_at(1), Tok::Name(_) | Tok::Sym("["))
            {
                self.i += 1;
            }
            if self.eat("[") {
                let k = self.ty()?;
                self.expect("]")?;
                self.expect(":")?;
                let v = self.ty()?;
                indexer = Some((Box::new(k), Box::new(v)));
            } else {
                let n = match self.tok().clone() {
                    Tok::Str(s) => {
                        self.i += 1;
                        String::from_utf8_lossy(&s).into_owned()
                    }
                    _ => self.any_name()?,
                };
                self.expect(":")?;
                props.push((n, self.ty()?));
            }
            if !self.eat(",") && !self.eat(";") {
                break;
            }
        }
        self.expect("}")?;
        Ok(Type::Table { props, indexer })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_luau() {
        let src = r#"--!strict
local M = {} -- the module
export type Stats = { value: number, color: BrickColor?, [string]: any }
type Fn<T> = (x: T, ...number) -> (boolean, string)
function M.go(a: number, b: {string}?): number
    local s = `a {a + 1} b {b and #b or 0}`
    for i = 1, 10, 2 do continue end
    for _, v in ipairs(b or {}) do print(v) end
    local x = if a > 1 then "big" elseif a < 0 then "neg" else "small"
    x ..= "!"
    repeat a -= 1 until a < 0
    return -a ^ 2 // 3 :: number
end
--[[ a block
comment ]]
return M
"#;
        let c = parse(src).unwrap();
        assert_eq!(c.mode.as_deref(), Some("strict"));
        assert_eq!(c.body.stmts.len(), 5);
        assert_eq!(c.comments.len(), 2);
        assert!(c.comments[0].trailing);
        assert_eq!(c.comments[1].text, vec![" a block", "comment"]);
    }

    #[test]
    fn reads_the_types_a_call_is_given() {
        // Luau 0.689 on, as Traitor writes it (`Shared/Util/KickOnVR.luau`).
        let c = parse(
            "Signal.Listen<<boolean>>(VRService, \"VREnabled\"):Connect(f)\nlocal p = o:Get<<{string}, number?>>(1)",
        )
        .unwrap();
        assert_eq!(c.body.stmts.len(), 2);
        let StmtKind::Local { values, .. } = &c.body.stmts[1].kind else {
            panic!()
        };
        assert!(matches!(&values[0].kind, ExprKind::Method(_, n, a) if n == "Get" && a.len() == 1));
    }

    #[test]
    fn priorities() {
        let c = parse("local x = 1 + 2 * 3 .. 'a' .. 'b' == 'c' or not y and -z ^ 2").unwrap();
        let StmtKind::Local { values, .. } = &c.body.stmts[0].kind else {
            panic!()
        };
        let ExprKind::Binary(BinOp::Or, l, r) = &values[0].kind else {
            panic!("{:?}", values[0])
        };
        assert!(matches!(l.kind, ExprKind::Binary(BinOp::Eq, ..)));
        let ExprKind::Binary(BinOp::And, nl, nr) = &r.kind else {
            panic!()
        };
        assert!(matches!(nl.kind, ExprKind::Unary(UnOp::Not, _)));
        let ExprKind::Unary(UnOp::Neg, p) = &nr.kind else {
            panic!()
        };
        assert!(matches!(p.kind, ExprKind::Binary(BinOp::Pow, ..)));
    }
}

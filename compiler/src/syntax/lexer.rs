//! Text to tokens, in one pass over the bytes.
//!
//! The lexer decides where lines end (language.md, "Lines"). A newline gives a
//! `Newline` token only when all of these hold:
//!
//! - it is not inside `( )`, `[ ]` or a string's `{ }`; inside `{ }` blocks
//!   lines count again;
//! - the token before it can end a statement: a name, a literal, a closing
//!   bracket, `?`, `!`, `self`, `return`, `break` or `continue`;
//! - the next line does not start with `.`, `?.`, `??`, `and`, `or` or `else`.
//!
//! Blank lines and comments give at most one `Newline`. A word right after `.`
//! or `?.` is a name even when it is a keyword, so `config.type` reads.

use crate::diag::{Diagnostic, Fix};
use crate::source::Span;

#[derive(Debug, Clone, PartialEq)]
pub enum Tok {
    Name(String),
    /// A number, and whether it was written whole: no `.` and no exponent.
    Number(f64, bool),
    /// A string with no `{ }` in it.
    String(String),
    /// The text before a string's first `{`.
    StrStart(String),
    /// The text between a `}` and the next `{` in a string.
    StrMid(String),
    /// The text after a string's last `}`.
    StrEnd(String),
    Newline,
    // Keywords.
    Let,
    Var,
    Fn,
    Struct,
    Enum,
    Trait,
    Impl,
    Type,
    Use,
    If,
    Else,
    Match,
    While,
    Loop,
    For,
    In,
    Break,
    Continue,
    Return,
    On,
    Until,
    And,
    Or,
    Not,
    True,
    False,
    Nil,
    As,
    AsOpt,
    Is,
    SelfKw,
    Await,
    Try,
    Catch,
    // Brackets.
    LParen,
    RParen,
    LBracket,
    RBracket,
    LBrace,
    RBrace,
    // Punctuation.
    Comma,
    Dot,
    QDot,
    Question,
    QQ,
    Bang,
    Colon,
    Pipe,
    At,
    Arrow,
    FatArrow,
    DotDot,
    /// `...`: any number of values, `prices: int...`, or a list's
    /// values given as them, `total(prices...)`.
    DotDotDot,
    // Assignment.
    Eq,
    PlusEq,
    MinusEq,
    StarEq,
    SlashEq,
    SlashSlashEq,
    PercentEq,
    CaretEq,
    // Operators.
    EqEq,
    Ne,
    Lt,
    Le,
    Gt,
    Ge,
    Plus,
    Minus,
    Star,
    Slash,
    SlashSlash,
    Percent,
    Caret,
    Eof,
}

pub(super) const KEYWORDS: &[(&str, Tok)] = &[
    ("let", Tok::Let),
    ("var", Tok::Var),
    ("fn", Tok::Fn),
    ("struct", Tok::Struct),
    ("enum", Tok::Enum),
    ("trait", Tok::Trait),
    ("impl", Tok::Impl),
    ("type", Tok::Type),
    ("use", Tok::Use),
    ("if", Tok::If),
    ("else", Tok::Else),
    ("match", Tok::Match),
    ("while", Tok::While),
    ("loop", Tok::Loop),
    ("for", Tok::For),
    ("in", Tok::In),
    ("break", Tok::Break),
    ("continue", Tok::Continue),
    ("return", Tok::Return),
    ("on", Tok::On),
    ("until", Tok::Until),
    ("and", Tok::And),
    ("or", Tok::Or),
    ("not", Tok::Not),
    ("true", Tok::True),
    ("false", Tok::False),
    ("nil", Tok::Nil),
    ("as", Tok::As),
    ("is", Tok::Is),
    ("self", Tok::SelfKw),
    ("await", Tok::Await),
    ("try", Tok::Try),
    ("catch", Tok::Catch),
];

/// What `editor::repair` writes over a byte of a text that doesn't parse, so
/// that it reads as it was meant and every other byte stays where it was. No
/// text of a person's reads as these: only `lex_mended` knows them.
///
/// A word of Rivet's own used as a name is this byte, one that says which
/// word, and `MEND_FILL` to its end.
const MEND_NAME: u8 = 0x0e;
const MEND_FILL: u8 = 0x0f;

/// Each stands for its tokens and the end of the line, in place of the `\n`.
const MEND_ENDS: &[(u8, &[u8])] = &[
    (0x10, b")"),
    (0x11, b"]"),
    (0x12, b"}"),
    (0x13, b"{"),
    (0x14, b","),
    (0x1a, b"}}"),
    (0x1b, b"}}}"),
    (0x1c, b"}}}}"),
];

/// Each stands for a closer left out and the byte after it: `max(1, 2` before
/// a `,`.
const MEND_PAIRS: &[(u8, u8, u8)] = &[
    (0x01, b')', b','),
    (0x02, b')', b')'),
    (0x03, b')', b']'),
    (0x04, b')', b'}'),
    (0x05, b']', b','),
    (0x06, b']', b')'),
    (0x07, b']', b']'),
    (0x08, b']', b'}'),
    (0x15, b'}', b','),
    (0x16, b'}', b')'),
    (0x17, b'}', b']'),
    (0x18, b'}', b'}'),
];

/// What another language writes for a token of Rivet's with fewer bytes: this
/// byte and one that says which, then `MEND_FILL` to the end of what was
/// written.
const MEND_WORD: u8 = 0x19;
const MEND_WORDS: &[(&str, &[Tok])] = &[
    ("&&", &[Tok::And]),
    ("elif", &[Tok::Else, Tok::If]),
    ("elseif", &[Tok::Else, Tok::If]),
    ("class", &[Tok::Struct]),
    ("unless", &[Tok::If, Tok::Not]),
];

/// `word`, which another language writes, as the token of Rivet's it is.
pub fn mend_word(word: &str) -> Option<String> {
    let i = MEND_WORDS.iter().position(|(w, _)| *w == word)?;
    let mut out = String::from(MEND_WORD as char);
    out.push((b' ' + i as u8) as char);
    out.extend((2..word.len()).map(|_| MEND_FILL as char));
    Some(out)
}

/// The byte that is `with` and `then`.
pub fn mend_pair(with: u8, then: u8) -> Option<char> {
    let (b, ..) = MEND_PAIRS.iter().find(|m| m.1 == with && m.2 == then)?;
    Some(*b as char)
}

/// Whether a byte ends a line, mended or not.
pub fn ends_line(b: u8) -> bool {
    b == b'\n' || MEND_ENDS.iter().any(|m| m.0 == b)
}

/// The byte that is `with` and the end of its line.
pub fn mend_end(with: u8) -> Option<char> {
    mend_ends(b'\n', with)
}

/// The byte that is `with` and what `b`, the end of a line, is already.
pub fn mend_ends(b: u8, with: u8) -> Option<char> {
    let there = MEND_ENDS.iter().find(|m| m.0 == b).map_or(&[][..], |m| m.1);
    let (b, _) = (MEND_ENDS.iter()).find(|m| m.1.split_last() == Some((&with, there)))?;
    Some(*b as char)
}

/// `word`, one of Rivet's own, as the name it was meant to be.
pub fn mend_name(word: &str) -> Option<String> {
    let i = KEYWORDS.iter().position(|(w, _)| *w == word)?;
    let mut out = String::from(MEND_NAME as char);
    out.push((b' ' + i as u8) as char);
    out.extend((2..word.len()).map(|_| MEND_FILL as char));
    Some(out)
}

/// Rivet's reserved words, which no name may be.
pub fn keywords() -> impl Iterator<Item = &'static str> {
    KEYWORDS.iter().map(|(w, _)| *w)
}

impl Tok {
    /// The token's name in compiler/grammar/rivet.y.
    pub fn grammar_name(&self) -> &'static str {
        match self {
            Tok::Name(_) => "NAME",
            Tok::Number(..) => "NUMBER",
            Tok::String(_) => "STRING",
            Tok::StrStart(_) => "STR_START",
            Tok::StrMid(_) => "STR_MID",
            Tok::StrEnd(_) => "STR_END",
            Tok::Newline => "NEWLINE",
            Tok::Let => "LET",
            Tok::Var => "VAR",
            Tok::Fn => "FN",
            Tok::Struct => "STRUCT",
            Tok::Enum => "ENUM",
            Tok::Trait => "TRAIT",
            Tok::Impl => "IMPL",
            Tok::Type => "TYPE",
            Tok::Use => "USE",
            Tok::If => "IF",
            Tok::Else => "ELSE",
            Tok::Match => "MATCH",
            Tok::While => "WHILE",
            Tok::Loop => "LOOP",
            Tok::For => "FOR",
            Tok::In => "IN",
            Tok::Break => "BREAK",
            Tok::Continue => "CONTINUE",
            Tok::Return => "RETURN",
            Tok::On => "ON",
            Tok::Until => "UNTIL",
            Tok::And => "AND",
            Tok::Or => "OR",
            Tok::Not => "NOT",
            Tok::True => "TRUE",
            Tok::False => "FALSE",
            Tok::Nil => "NIL",
            Tok::As => "AS",
            Tok::AsOpt => "AS_OPT",
            Tok::Is => "IS",
            Tok::SelfKw => "SELF",
            Tok::Await => "AWAIT",
            Tok::Try => "TRY",
            Tok::Catch => "CATCH",
            Tok::LParen => "LPAREN",
            Tok::RParen => "RPAREN",
            Tok::LBracket => "LBRACKET",
            Tok::RBracket => "RBRACKET",
            Tok::LBrace => "LBRACE",
            Tok::RBrace => "RBRACE",
            Tok::Comma => "COMMA",
            Tok::Dot => "DOT",
            Tok::QDot => "QDOT",
            Tok::Question => "QUESTION",
            Tok::QQ => "QQ",
            Tok::Bang => "BANG",
            Tok::Colon => "COLON",
            Tok::Pipe => "PIPE",
            Tok::At => "AT",
            Tok::Arrow => "ARROW",
            Tok::FatArrow => "FATARROW",
            Tok::DotDot => "DOTDOT",
            Tok::DotDotDot => "DOTDOTDOT",
            Tok::Eq => "EQ",
            Tok::PlusEq => "PLUSEQ",
            Tok::MinusEq => "MINUSEQ",
            Tok::StarEq => "STAREQ",
            Tok::SlashEq => "SLASHEQ",
            Tok::SlashSlashEq => "SLASHSLASHEQ",
            Tok::PercentEq => "PERCENTEQ",
            Tok::CaretEq => "CARETEQ",
            Tok::EqEq => "EQEQ",
            Tok::Ne => "NE",
            Tok::Lt => "LT",
            Tok::Le => "LE",
            Tok::Gt => "GT",
            Tok::Ge => "GE",
            Tok::Plus => "PLUS",
            Tok::Minus => "MINUS",
            Tok::Star => "STAR",
            Tok::Slash => "SLASH",
            Tok::SlashSlash => "SLASHSLASH",
            Tok::Percent => "PERCENT",
            Tok::Caret => "CARET",
            Tok::Eof => "EOF",
        }
    }

    /// How an error message names the token.
    pub fn describe(&self) -> String {
        match self {
            Tok::Name(n) => format!("the name `{n}`"),
            Tok::Number(..) => "a number".into(),
            Tok::String(_) | Tok::StrStart(_) => "a string".into(),
            Tok::StrMid(_) | Tok::StrEnd(_) => "the rest of a string".into(),
            Tok::Newline => "the end of the line".into(),
            Tok::Eof => "the end of the file".into(),
            Tok::AsOpt => "`as?`".into(),
            Tok::SelfKw => "`self`".into(),
            t => match KEYWORDS.iter().find(|(_, k)| k == t) {
                Some((w, _)) => format!("`{w}`"),
                None => format!("`{}`", t.symbol()),
            },
        }
    }

    /// The text of a punctuation token.
    pub fn symbol(&self) -> &'static str {
        match self {
            Tok::LParen => "(",
            Tok::RParen => ")",
            Tok::LBracket => "[",
            Tok::RBracket => "]",
            Tok::LBrace => "{",
            Tok::RBrace => "}",
            Tok::Comma => ",",
            Tok::Dot => ".",
            Tok::QDot => "?.",
            Tok::Question => "?",
            Tok::QQ => "??",
            Tok::Bang => "!",
            Tok::Colon => ":",
            Tok::Pipe => "|",
            Tok::At => "@",
            Tok::Arrow => "->",
            Tok::FatArrow => "=>",
            Tok::DotDot => "..",
            Tok::DotDotDot => "...",
            Tok::Eq => "=",
            Tok::PlusEq => "+=",
            Tok::MinusEq => "-=",
            Tok::StarEq => "*=",
            Tok::SlashEq => "/=",
            Tok::SlashSlashEq => "//=",
            Tok::PercentEq => "%=",
            Tok::CaretEq => "^=",
            Tok::EqEq => "==",
            Tok::Ne => "!=",
            Tok::Lt => "<",
            Tok::Le => "<=",
            Tok::Gt => ">",
            Tok::Ge => ">=",
            Tok::Plus => "+",
            Tok::Minus => "-",
            Tok::Star => "*",
            Tok::Slash => "/",
            Tok::SlashSlash => "//",
            Tok::Percent => "%",
            Tok::Caret => "^",
            _ => "",
        }
    }

    pub fn can_end_statement(&self) -> bool {
        matches!(
            self,
            Tok::Name(_)
                | Tok::Number(..)
                | Tok::String(_)
                | Tok::StrEnd(_)
                | Tok::RParen
                | Tok::RBracket
                | Tok::RBrace
                | Tok::Question
                | Tok::Bang
                | Tok::True
                | Tok::False
                | Tok::Nil
                | Tok::SelfKw
                | Tok::Return
                | Tok::Break
                | Tok::Continue
        )
    }
}

/// A character no form of Rivet has: where other languages use it for
/// something Rivet writes another way, the message says how.
fn foreign(text: &str, start: usize, ch: char) -> Diagnostic {
    let rest = &text[start..];
    let line = rest.lines().next().unwrap_or(rest);
    let made = |len: usize, says: &str, text: String, sure: bool| {
        let span = Span::new(start, start + len);
        let fix = Fix::Replace {
            title: format!("Write `{}`", text.trim()),
            span,
            text,
        };
        let d = Diagnostic::new(span, says).coded("syntax");
        if sure { d.old_form(fix) } else { d.fix(fix) }
    };
    if rest.starts_with("~=") {
        return made(2, "`~=` is `!=` in Rivet", "!=".to_string(), true);
    }
    if rest.starts_with("&&") {
        return made(2, "`&&` is `and` in Rivet", "and".to_string(), true);
    }
    if ch == ';' {
        return semicolon(text, start);
    }
    if ch == '&' {
        let of_self = line[1..].starts_with("self") || line[1..].starts_with("mut self");
        let long = if line[1..].starts_with("mut ") { 5 } else { 1 };
        let before = text[..start].trim_end_matches(' ');
        let takes = before.ends_with(['(', ',', '=', '[', ':', '<']);
        if of_self || takes {
            let says = if of_self {
                "`self` is written alone in Rivet, with no `&`"
            } else {
                "a value is given as it is in Rivet, with no `&`"
            };
            return made(long, says, String::new(), true);
        }
        return Diagnostic::new(
            Span::new(start, start + 1),
            "Rivet has no `&`: Luau's function does it",
        )
        .coded("syntax")
        .help("`bit32.band(a, b)`; `and` is between two conditions");
    }
    if ch == '#' && (line[1..].starts_with(' ') || line[1..].is_empty()) {
        let says = "a comment starts with `--` in Rivet";
        return made(1, says, "--".to_string(), true);
    }
    if ch == '#' {
        let long = line[1..]
            .find(|c: char| !(c.is_alphanumeric() || c == '_' || c == '.'))
            .unwrap_or(line.len() - 1);
        let of = &line[1..1 + long];
        if of.starts_with(|c: char| c.is_alphabetic() || c == '_') {
            // `#bag.items[1]` goes on: only the name is known here.
            let whole = !line[1 + long..].starts_with(['[', '(', '?', '!']);
            return made(
                1 + long,
                "how many a list holds is `list.len()` in Rivet",
                format!("{of}.len()"),
                whole,
            );
        }
    }
    if (ch == '\'' || ch == '`')
        && let Some(end) = line[1..].find(ch)
    {
        let inner = &line[1..1 + end];
        let says = "a string is in `\"` in Rivet, and shows a value in `{ }`";
        if !inner.contains(['"', '\\', '{']) || (ch == '`' && !inner.contains(['"', '\\'])) {
            return made(end + 2, says, format!("\"{inner}\""), true);
        }
        return Diagnostic::new(Span::new(start, start + 1), says).coded("syntax");
    }
    Diagnostic::new(
        Span::new(start, start + ch.len_utf8()),
        format!("`{ch}` is not part of Rivet"),
    )
}

/// `let a = 1;`, and the head of `for (let i = 0; i < 3; i++) {`.
fn semicolon(text: &str, start: usize) -> Diagnostic {
    let fix = |span: Span, title: &str, new: String| Fix::Replace {
        title: title.to_string(),
        span,
        text: new,
    };
    let from = text[..start].rfind('\n').map_or(0, |n| n + 1);
    let line = text[from..].lines().next().unwrap_or("");
    let indent = line.len() - line.trim_start().len();
    let one = Span::new(start, start + 1);
    if let Some(d) = counting(text, from + indent, line.trim_start()) {
        return d;
    }
    let after = &line[start - from + 1..];
    if after.trim().is_empty() || after.trim_start().starts_with("--") {
        return Diagnostic::new(one, "a line ends without a `;` in Rivet")
            .coded("syntax")
            .old_form(fix(one, "Take the `;` away", String::new()));
    }
    let gap = after.len() - after.trim_start().len();
    let d = Diagnostic::new(
        one,
        "each statement has a line of its own in Rivet, with no `;`",
    )
    .coded("syntax");
    if line.contains('{') {
        return d;
    }
    let span = Span::new(start, start + 1 + gap);
    let new = format!("\n{}", " ".repeat(indent));
    d.old_form(fix(span, "Put it on the next line", new))
}

/// `for (let i = 0; i < 3; i++)`, a `for` over the numbers it counts.
fn counting(text: &str, at: usize, line: &str) -> Option<Diagnostic> {
    let head = line.strip_prefix("for")?.trim_start().strip_prefix('(')?;
    let mut parts = head.splitn(3, ';');
    let (first, test, step) = (parts.next()?, parts.next()?.trim(), parts.next()?);
    let step = step[..step.find(')')?].trim();
    let whole = Span::new(at, at + line.find(')')? + 1);
    let d =
        Diagnostic::new(whole, "a `for` that counts is written `for i in 1..3`").coded("syntax");
    let (name, from) = first.split_once('=')?;
    let (name, from) = (name.split_whitespace().last()?, from.trim());
    let up = step == format!("{name}++") || step == format!("++{name}") || {
        let gap = |s: &str| s.replace(' ', "");
        gap(step) == format!("{name}+=1")
    };
    let to = test.strip_prefix(name)?.trim_start();
    let to = match (to.strip_prefix("<="), to.strip_prefix('<')) {
        (Some(to), _) => to.trim().to_string(),
        (_, Some(to)) => match to.trim().parse::<i64>() {
            Ok(n) => (n - 1).to_string(),
            Err(_) => format!("{} - 1", to.trim()),
        },
        _ => return Some(d),
    };
    if !up || text[at..].is_empty() {
        return Some(d);
    }
    let new = format!("for {name} in {from}..{to}");
    Some(
        d.help(format!("`{new} {{`: a range takes its last value too"))
            .old_form(Fix::Replace {
                title: format!("Write `{new}`"),
                span: whole,
                text: new,
            }),
    )
}

#[derive(Debug, Clone)]
pub struct Token {
    pub tok: Tok,
    pub span: Span,
}

/// An open bracket, and where it opened.
#[derive(Clone, Copy)]
enum Open {
    Paren(usize),
    Bracket(usize),
    Brace(usize),
    /// A `{ }` inside a string. `triple` holds where a `"""` string's text
    /// ends, where its closing `"""` ends, and its indent.
    Interp {
        at: usize,
        triple: Option<Triple>,
    },
}

#[derive(Clone, Copy)]
struct Triple {
    content_end: usize,
    close_end: usize,
    indent_start: usize,
    indent_len: usize,
}

struct Lexer<'a> {
    text: &'a str,
    bytes: &'a [u8],
    i: usize,
    out: Vec<Token>,
    open: Vec<Open>,
    /// Whether the text was mended (`MEND_NAME`).
    mended: bool,
}

impl Lexer<'_> {
    fn new(text: &str, mended: bool) -> Lexer<'_> {
        Lexer {
            text,
            bytes: text.as_bytes(),
            i: 0,
            out: Vec::with_capacity(text.len() / 3 + 1),
            open: Vec::new(),
            mended,
        }
    }
}

pub fn lex(text: &str) -> Result<Vec<Token>, Diagnostic> {
    let mut l = Lexer::new(text, false);
    l.run()?;
    Ok(l.out)
}

/// `lex`, for a text `editor::repair` mended.
pub fn lex_mended(text: &str) -> Result<Vec<Token>, Diagnostic> {
    let mut l = Lexer::new(text, true);
    l.run()?;
    Ok(l.out)
}

/// The tokens of a text cut anywhere, as before the cursor: as far as it
/// lexes, with brackets left open.
pub fn lex_partial(text: &str) -> Vec<Token> {
    let mut l = Lexer::new(text, true);
    let _ = l.run();
    l.out
}

fn is_word(b: u8) -> bool {
    b.is_ascii_alphanumeric() || b == b'_'
}

impl Lexer<'_> {
    fn peek(&self, ahead: usize) -> u8 {
        self.bytes.get(self.i + ahead).copied().unwrap_or(0)
    }

    fn push(&mut self, tok: Tok, start: usize) {
        self.out.push(Token {
            tok,
            span: Span::new(start, self.i),
        });
    }

    fn lines_count(&self) -> bool {
        matches!(self.open.last(), None | Some(Open::Brace(_)))
    }

    fn run(&mut self) -> Result<(), Diagnostic> {
        loop {
            match self.peek(0) {
                b' ' | b'\t' | b'\r' => self.i += 1,
                b'\n' => self.newline(),
                b'-' if self.peek(1) == b'-' => self.newline(),
                0 if self.i >= self.bytes.len() => break,
                b if self.mended && b != b'\n' && ends_line(b) => self.mended_end(b)?,
                MEND_NAME if self.mended => self.mended_name(),
                MEND_WORD if self.mended => self.mended_word(),
                b if self.mended && MEND_PAIRS.iter().any(|m| m.0 == b) => self.mended_pair(b)?,
                _ => self.token()?,
            }
        }
        if let Some(open) = self.open.last() {
            let (at, what) = match *open {
                Open::Paren(at) => (at, "this `(` is never closed"),
                Open::Bracket(at) => (at, "this `[` is never closed"),
                Open::Brace(at) => (at, "this `{` is never closed"),
                Open::Interp { at, .. } => (at, "this `{` in a string is never closed"),
            };
            return Err(Diagnostic::new(Span::new(at, at + 1), what));
        }
        let end = self.bytes.len();
        self.out.push(Token {
            tok: Tok::Eof,
            span: Span::new(end, end),
        });
        Ok(())
    }

    /// A line's end that is the token left out there too.
    fn mended_end(&mut self, b: u8) -> Result<(), Diagnostic> {
        let start = self.i;
        let with = MEND_ENDS.iter().find(|m| m.0 == b).map(|m| m.1);
        for &ch in with.unwrap_or_default() {
            self.i = start;
            match ch {
                b'{' => {
                    self.open.push(Open::Brace(start));
                    self.push(Tok::LBrace, start);
                }
                b',' => self.push(Tok::Comma, start),
                _ => self.close(ch)?,
            }
        }
        self.i = start;
        self.newline();
        Ok(())
    }

    /// A closer left out, and the byte that is there.
    fn mended_pair(&mut self, b: u8) -> Result<(), Diagnostic> {
        let start = self.i;
        let pair = MEND_PAIRS.iter().find(|m| m.0 == b);
        for ch in pair.map(|m| [m.1, m.2]).into_iter().flatten() {
            self.i = start;
            if ch == b',' {
                self.i += 1;
                self.push(Tok::Comma, start);
            } else {
                self.close(ch)?;
            }
        }
        Ok(())
    }

    fn mended_word(&mut self) {
        let start = self.i;
        let (word, toks) = MEND_WORDS[(self.peek(1) - b' ') as usize % MEND_WORDS.len()];
        self.i += word.len();
        for t in toks {
            self.push(t.clone(), start);
        }
    }

    fn mended_name(&mut self) {
        let start = self.i;
        let (word, _) = KEYWORDS[(self.peek(1) - b' ') as usize % KEYWORDS.len()];
        self.i += word.len();
        self.push(Tok::Name(word.to_string()), start);
    }

    /// Skips a run of newlines, blanks and comments, then emits one `Newline`
    /// if the line really ends a statement.
    fn newline(&mut self) {
        let start = self.i;
        let mut saw_newline = false;
        loop {
            match self.peek(0) {
                b' ' | b'\t' | b'\r' => self.i += 1,
                b'\n' => {
                    saw_newline = true;
                    self.i += 1;
                }
                b'-' if self.peek(1) == b'-' => {
                    let ends = |b| b == b'\n' || (self.mended && ends_line(b));
                    while self.i < self.bytes.len() && !ends(self.bytes[self.i]) {
                        self.i += 1;
                    }
                }
                b if self.mended && self.i == start && ends_line(b) => {
                    saw_newline = true;
                    self.i += 1;
                }
                _ => break,
            }
        }
        if !saw_newline && self.i < self.bytes.len() {
            // A comment that ends the file without a newline lands here too.
            return;
        }
        let ends = self.out.last().is_some_and(|t| t.tok.can_end_statement());
        if ends && self.lines_count() && !self.continues() {
            let at = self.text[start..].find('\n').map_or(start, |n| start + n);
            self.out.push(Token {
                tok: Tok::Newline,
                span: Span::new(at, at + 1),
            });
        }
    }

    /// Whether the text at `self.i` starts a line that continues the last.
    fn continues(&self) -> bool {
        let rest = &self.bytes[self.i..];
        let word =
            |w: &[u8]| rest.starts_with(w) && !rest.get(w.len()).is_some_and(|&b| is_word(b));
        rest.starts_with(b".")
            || rest.starts_with(b"?.")
            || rest.starts_with(b"??")
            || word(b"and")
            || word(b"or")
            || word(b"else")
            || self.mended
                && rest.first() == Some(&MEND_WORD)
                && rest.get(1).is_some_and(|&b| {
                    MEND_WORDS[(b - b' ') as usize % MEND_WORDS.len()].1[0] == Tok::Else
                })
    }

    fn token(&mut self) -> Result<(), Diagnostic> {
        let start = self.i;
        let b = self.peek(0);
        let two = |a: u8, c: u8| b == a && self.peek(1) == c;
        let (tok, len) = match b {
            b'(' => {
                self.open.push(Open::Paren(start));
                (Tok::LParen, 1)
            }
            b'[' => {
                self.open.push(Open::Bracket(start));
                (Tok::LBracket, 1)
            }
            b'{' => {
                self.open.push(Open::Brace(start));
                (Tok::LBrace, 1)
            }
            b')' | b']' | b'}' => return self.close(b),
            b'"' => return self.string_open(),
            b'0'..=b'9' => return self.number(),
            b'a'..=b'z' | b'A'..=b'Z' | b'_' => return self.word(),
            // `int?...` is `int?` and `...`, not `?.`.
            _ if two(b'?', b'.') && self.peek(2) != b'.' => (Tok::QDot, 2),
            _ if two(b'?', b'?') => (Tok::QQ, 2),
            b'?' => (Tok::Question, 1),
            _ if two(b'.', b'.') && self.peek(2) == b'.' => (Tok::DotDotDot, 3),
            _ if two(b'.', b'.') => (Tok::DotDot, 2),
            b'.' => (Tok::Dot, 1),
            b',' => (Tok::Comma, 1),
            b':' => (Tok::Colon, 1),
            b'|' => (Tok::Pipe, 1),
            b'@' => (Tok::At, 1),
            _ if two(b'/', b'*') => {
                let close = self.text[start..].find("*/").map(|n| start + n + 2);
                let close = close.unwrap_or(self.bytes.len());
                return Err(super::habits::comment_lines(
                    self.text, start, close, "/*", "*/",
                ));
            }
            _ if two(b'-', b'>') => (Tok::Arrow, 2),
            _ if two(b'=', b'>') => (Tok::FatArrow, 2),
            _ if two(b'=', b'=') => (Tok::EqEq, 2),
            b'=' => (Tok::Eq, 1),
            _ if two(b'!', b'=') => (Tok::Ne, 2),
            b'!' => (Tok::Bang, 1),
            _ if two(b'<', b'=') => (Tok::Le, 2),
            b'<' => (Tok::Lt, 1),
            _ if two(b'>', b'=') => (Tok::Ge, 2),
            b'>' => (Tok::Gt, 1),
            _ if two(b'+', b'=') => (Tok::PlusEq, 2),
            b'+' => (Tok::Plus, 1),
            _ if two(b'-', b'=') => (Tok::MinusEq, 2),
            b'-' => (Tok::Minus, 1),
            _ if two(b'*', b'=') => (Tok::StarEq, 2),
            b'*' => (Tok::Star, 1),
            _ if two(b'/', b'/') && self.peek(2) == b'=' => (Tok::SlashSlashEq, 3),
            _ if two(b'/', b'/') => (Tok::SlashSlash, 2),
            _ if two(b'/', b'=') => (Tok::SlashEq, 2),
            b'/' => (Tok::Slash, 1),
            _ if two(b'%', b'=') => (Tok::PercentEq, 2),
            b'%' => (Tok::Percent, 1),
            _ if two(b'^', b'=') => (Tok::CaretEq, 2),
            b'^' => (Tok::Caret, 1),
            _ => {
                let ch = self.text[start..].chars().next().unwrap();
                return Err(foreign(self.text, start, ch));
            }
        };
        self.i += len;
        self.push(tok, start);
        Ok(())
    }

    fn close(&mut self, b: u8) -> Result<(), Diagnostic> {
        let start = self.i;
        let open = self.open.pop();
        let tok = match (b, open) {
            (b')', Some(Open::Paren(_))) => Tok::RParen,
            (b']', Some(Open::Bracket(_))) => Tok::RBracket,
            (b'}', Some(Open::Brace(_))) => Tok::RBrace,
            (b'}', Some(Open::Interp { triple, .. })) => {
                self.i += 1;
                return self.string_rest(start, false, triple);
            }
            (_, None) => {
                return Err(Diagnostic::new(
                    Span::new(start, start + 1),
                    format!("this `{}` closes nothing", b as char),
                ));
            }
            (_, Some(o)) => {
                let (at, opener) = match o {
                    Open::Paren(at) => (at, '('),
                    Open::Bracket(at) => (at, '['),
                    Open::Brace(at) | Open::Interp { at, .. } => (at, '{'),
                };
                return Err(Diagnostic::new(
                    Span::new(start, start + 1),
                    format!(
                        "this `{}` comes where the `{opener}` at byte {at} needs its closer",
                        b as char
                    ),
                )
                .help(format!("close the `{opener}` first")));
            }
        };
        self.i += 1;
        self.push(tok, start);
        Ok(())
    }

    fn word(&mut self) -> Result<(), Diagnostic> {
        let start = self.i;
        while is_word(self.peek(0)) {
            self.i += 1;
        }
        let w = &self.text[start..self.i];
        let after_dot = matches!(self.out.last().map(|t| &t.tok), Some(Tok::Dot | Tok::QDot));
        let tok = match KEYWORDS.iter().find(|(k, _)| *k == w) {
            Some(_) if after_dot => Tok::Name(w.to_string()),
            Some((_, Tok::As)) if self.peek(0) == b'?' => {
                self.i += 1;
                Tok::AsOpt
            }
            Some((_, t)) => t.clone(),
            None => Tok::Name(w.to_string()),
        };
        self.push(tok, start);
        Ok(())
    }

    fn number(&mut self) -> Result<(), Diagnostic> {
        let start = self.i;
        let bad = |end: usize| Diagnostic::new(Span::new(start, end), "this number cannot be read");
        let digits_while = |l: &mut Self, ok: fn(u8) -> bool| {
            while ok(l.peek(0)) || l.peek(0) == b'_' {
                l.i += 1;
            }
        };
        let mut whole = true;
        let value = if self.peek(0) == b'0' && matches!(self.peek(1), b'x' | b'X' | b'b' | b'B') {
            let radix = if matches!(self.peek(1), b'x' | b'X') {
                16
            } else {
                2
            };
            self.i += 2;
            let from = self.i;
            if radix == 16 {
                digits_while(self, |b| b.is_ascii_hexdigit());
            } else {
                digits_while(self, |b| b == b'0' || b == b'1');
            }
            let digits: String = self.text[from..self.i]
                .chars()
                .filter(|&c| c != '_')
                .collect();
            u64::from_str_radix(&digits, radix)
                .map(|n| n as f64)
                .map_err(|_| bad(self.i))?
        } else {
            digits_while(self, |b| b.is_ascii_digit());
            if self.peek(0) == b'.' && self.peek(1).is_ascii_digit() {
                whole = false;
                self.i += 1;
                digits_while(self, |b| b.is_ascii_digit());
            }
            if matches!(self.peek(0), b'e' | b'E')
                && (self.peek(1).is_ascii_digit()
                    || (matches!(self.peek(1), b'+' | b'-') && self.peek(2).is_ascii_digit()))
            {
                whole = false;
                self.i += 2;
                digits_while(self, |b| b.is_ascii_digit());
            }
            let digits: String = self.text[start..self.i]
                .chars()
                .filter(|&c| c != '_')
                .collect();
            digits.parse::<f64>().map_err(|_| bad(self.i))?
        };
        if is_word(self.peek(0)) {
            while is_word(self.peek(0)) {
                self.i += 1;
            }
            return Err(bad(self.i));
        }
        if !value.is_finite() {
            return Err(Diagnostic::new(
                Span::new(start, self.i),
                "this number is too large for a Luau number",
            ));
        }
        self.push(Tok::Number(value, whole), start);
        Ok(())
    }

    fn string_open(&mut self) -> Result<(), Diagnostic> {
        let start = self.i;
        if self.bytes[self.i..].starts_with(b"\"\"\"") {
            self.i += 3;
            while matches!(self.peek(0), b' ' | b'\t' | b'\r') {
                self.i += 1;
            }
            if self.peek(0) != b'\n' {
                return Err(Diagnostic::new(
                    Span::new(start, self.i + 1),
                    "a `\"\"\"` string starts on the next line",
                )
                .help("put a line break right after the opening `\"\"\"`"));
            }
            self.i += 1;
            let triple = self.find_triple_close(start)?;
            return self.string_rest(start, true, Some(triple));
        }
        self.i += 1;
        self.string_rest(start, true, None)
    }

    /// Finds the line whose first text is the closing `"""`: its indent is
    /// taken off every line of the string.
    fn find_triple_close(&self, start: usize) -> Result<Triple, Diagnostic> {
        let mut line = self.i;
        while line < self.bytes.len() {
            let mut j = line;
            while matches!(self.bytes.get(j), Some(b' ' | b'\t')) {
                j += 1;
            }
            if self.bytes[j..].starts_with(b"\"\"\"") {
                let mut end = line.saturating_sub(1).max(self.i);
                if end > self.i && self.bytes[end - 1] == b'\r' {
                    end -= 1;
                }
                return Ok(Triple {
                    content_end: end,
                    close_end: j + 3,
                    indent_start: line,
                    indent_len: j - line,
                });
            }
            match self.text[line..].find('\n') {
                Some(n) => line += n + 1,
                None => break,
            }
        }
        Err(Diagnostic::new(
            Span::new(start, start + 3),
            "this string has no closing `\"\"\"` on a line of its own",
        ))
    }

    /// Reads a string's text from `self.i` up to its next `{` or its end, and
    /// emits the piece.
    fn string_rest(
        &mut self,
        start: usize,
        first: bool,
        triple: Option<Triple>,
    ) -> Result<(), Diagnostic> {
        let mut s = String::new();
        loop {
            if let Some(t) = triple {
                if self.i >= t.content_end {
                    self.i = t.close_end;
                    let tok = if first {
                        Tok::String(s)
                    } else {
                        Tok::StrEnd(s)
                    };
                    self.push(tok, start);
                    return Ok(());
                }
                if self.i == 0 || self.bytes[self.i - 1] == b'\n' {
                    self.strip_indent(t)?;
                    if self.i >= t.content_end {
                        continue;
                    }
                }
            }
            let Some(&c) = self.bytes.get(self.i) else {
                return Err(Diagnostic::new(
                    Span::new(start, self.i),
                    "this string has no closing `\"`",
                ));
            };
            match c {
                b'"' if triple.is_none() => {
                    self.i += 1;
                    let tok = if first {
                        Tok::String(s)
                    } else {
                        Tok::StrEnd(s)
                    };
                    self.push(tok, start);
                    return Ok(());
                }
                // A line ends the same in a file that Windows wrote.
                b'\r' if triple.is_some() && self.peek(1) == b'\n' => self.i += 1,
                b'\n' if triple.is_none() => {
                    return Err(Diagnostic::new(
                        Span::new(start, self.i),
                        "this string has no closing `\"` on its line",
                    )
                    .help("a string over several lines starts and ends with `\"\"\"`"));
                }
                b'{' => {
                    self.open.push(Open::Interp { at: self.i, triple });
                    self.i += 1;
                    let tok = if first {
                        Tok::StrStart(s)
                    } else {
                        Tok::StrMid(s)
                    };
                    self.push(tok, start);
                    return Ok(());
                }
                b'\\' => {
                    let ch = match self.peek(1) {
                        b'n' => '\n',
                        b't' => '\t',
                        b'r' => '\r',
                        b'\\' => '\\',
                        b'"' => '"',
                        b'{' => '{',
                        b'}' => '}',
                        _ => {
                            return Err(Diagnostic::new(
                                Span::new(self.i, self.i + 2),
                                "unknown escape in a string",
                            )
                            .help("the escapes are \\n, \\t, \\r, \\\\, \\\", \\{ and \\}"));
                        }
                    };
                    s.push(ch);
                    self.i += 2;
                }
                _ => {
                    let ch = self.text[self.i..].chars().next().unwrap();
                    s.push(ch);
                    self.i += ch.len_utf8();
                }
            }
        }
    }

    fn strip_indent(&mut self, t: Triple) -> Result<(), Diagnostic> {
        let indent = &self.bytes[t.indent_start..t.indent_start + t.indent_len];
        let rest = &self.bytes[self.i..];
        if rest.starts_with(indent) {
            self.i += t.indent_len;
            return Ok(());
        }
        let blank = rest
            .iter()
            .take_while(|&&b| b != b'\n')
            .all(|&b| b == b' ' || b == b'\t' || b == b'\r');
        if blank {
            while self.i < t.content_end && self.bytes[self.i] != b'\n' {
                self.i += 1;
            }
            return Ok(());
        }
        Err(Diagnostic::new(
            Span::new(self.i, self.i + 1),
            "this line of a `\"\"\"` string starts left of its closing `\"\"\"`",
        ))
    }
}

//! What a person types by habit from Luau, TypeScript, Python or Rust, where
//! Rivet has a form of its own for the job. The parser says only where it
//! stopped and what it wanted there; this reads the tokens round that place
//! and says what to write, with the code itself where that is known.
//!
//! What a single character tells, `&&` or `;`, is in `lexer.rs` (`foreign`),
//! what the parser knows as it reads, `!ready`, in `parser.rs`, and what
//! needs a name's meaning, `len(xs)`, in `check/habits.rs`.

use super::lexer::{Tok, Token, ends_line};
use crate::diag::{Diagnostic, Fix};
use crate::source::Span;

/// The mistake the parser stopped at, or what another language's habit says
/// of it.
pub(super) fn meant(tokens: &[Token], text: &str, d: Diagnostic) -> Diagnostic {
    if text.is_empty() {
        return d;
    }
    if let Some(comment) = long_comment(text, d.span.start as usize) {
        return comment;
    }
    let joins = d.message == "ranges do not chain";
    let Some(want) = d.message.strip_prefix("expected ").or(joins.then_some("")) else {
        return d;
    };
    let want = want.split(", found ").next().unwrap_or(want);
    let Some(i) = tokens.iter().position(|t| t.span == d.span) else {
        return d;
    };
    let here = Here {
        tokens,
        i,
        text,
        want,
    };
    if joins {
        return here.joins();
    }
    here.habit().unwrap_or(d)
}

/// Luau's `--[[ ... ]]` over several lines, which is a comment only on its
/// first in Rivet, when the text stops being read inside it.
pub(super) fn long_comment(text: &str, at: usize) -> Option<Diagnostic> {
    let before = text.get(..at)?;
    let open = before.rfind("--[[")?;
    let close = open + text[open..].find("]]").map_or(text.len() - open, |n| n + 2);
    let lines = text[open..close].contains('\n');
    (lines && at < close).then(|| comment_lines(text, open, close, "--[[", "]]"))
}

/// Every comment over several lines that a text holds, from its first byte to
/// its last: `/* ... */`, and `--[[ ... ]]`.
pub fn long_comments(text: &str) -> Vec<(Span, Diagnostic)> {
    let mut out = Vec::new();
    let mut i = 0;
    let line_end = |i: usize| text[i..].find('\n').map_or(text.len(), |n| i + n);
    while let Some(rest) = text.get(i..).filter(|r| !r.is_empty()) {
        let kind = [("/*", "*/"), ("--[[", "]]")]
            .into_iter()
            .find(|(open, _)| rest.starts_with(open));
        if let Some((open, close)) = kind {
            let end = rest.find(close).map_or(text.len(), |n| i + n + close.len());
            if text[i..end].contains('\n') {
                let told = comment_lines(text, i, end, open, close);
                out.push((Span::new(i, end), told));
            }
            i = end;
        } else if rest.starts_with("--") {
            i = line_end(i);
        } else if rest.starts_with('"') {
            // To where the string ends on its line.
            let line = &text[i + 1..line_end(i)];
            let mut escaped = false;
            let end = line.find(|c| {
                let ends = c == '"' && !escaped;
                escaped = c == '\\' && !escaped;
                ends
            });
            i += 1 + end.map_or(line.len(), |n| n + 1);
        } else {
            i += rest.chars().next().map_or(1, char::len_utf8);
        }
    }
    out
}

/// A comment over several lines, each with its own `--`.
pub(super) fn comment_lines(
    text: &str,
    open: usize,
    close: usize,
    from: &str,
    to: &str,
) -> Diagnostic {
    let inner = text[open..close].strip_prefix(from).unwrap_or_default();
    let inner = inner.strip_suffix(to).unwrap_or(inner);
    let start = text[..open].rfind('\n').map_or(0, |n| n + 1);
    let indent: String = text[start..open]
        .chars()
        .take_while(|c| *c == ' ')
        .collect();
    let lines: Vec<String> = inner
        .lines()
        .map(|l| l.trim().trim_start_matches('*').trim())
        .filter(|l| !l.is_empty())
        .map(|l| format!("-- {l}"))
        .collect();
    let d = Diagnostic::new(
        Span::new(open, open + from.len()),
        "a comment is `--` to the end of its line in Rivet, on each of its lines",
    )
    .coded("syntax");
    // A comment with code after it on its last line would take that too.
    let after = text[close..].lines().next().unwrap_or("");
    if lines.is_empty() || !after.trim().is_empty() {
        return d;
    }
    d.old_form(Fix::Replace {
        title: "Write `--` on each line".to_string(),
        span: Span::new(open, close),
        text: lines.join(&format!("\n{indent}")),
    })
}

/// A type as another language writes it, in Rivet's words: `int[]`,
/// `Option<int>`, `Map<string, int>`, `{number}`, `boolean`. `None` for what
/// has none, as `string | int`.
pub fn as_type(written: &str) -> Option<String> {
    let s = written.trim();
    let of = |s: &str| as_type(s);
    let parts = split(s, '|');
    if parts.len() > 1 {
        let none = |p: &&str| {
            matches!(
                p.trim(),
                "nil" | "null" | "undefined" | "None" | "NULL" | "false"
            )
        };
        let kept: Vec<&str> = parts.iter().copied().filter(|p| !none(p)).collect();
        return match kept.as_slice() {
            [one] => Some(format!("{}?", of(one)?.trim_end_matches('?'))),
            _ => None,
        };
    }
    if let Some(inner) = s.strip_suffix("[]") {
        return Some(format!("[{}]", of(inner)?));
    }
    if let Some(inner) = s.strip_suffix('?') {
        return Some(format!("{}?", of(inner)?));
    }
    if let Some(inner) = s.strip_prefix('{').and_then(|s| s.strip_suffix('}')) {
        return match split(inner, ':').as_slice() {
            [item] => Some(format!("[{}]", of(item)?)),
            [key, value] => {
                let key = key.trim().strip_prefix('[')?.strip_suffix(']')?;
                Some(format!("[{}: {}]", of(key)?, of(value)?))
            }
            _ => None,
        };
    }
    if let Some(inner) = s.strip_prefix('[').and_then(|s| s.strip_suffix(']')) {
        let parts: Option<Vec<String>> = split(inner, ':').into_iter().map(of).collect();
        return Some(format!("[{}]", parts?.join(": ")));
    }
    let open = s.find(['<', '[']);
    if let Some(at) = open
        && (s.ends_with('>') || s.ends_with(']'))
    {
        let base = s[..at].trim();
        let args: Option<Vec<String>> = split(&s[at + 1..s.len() - 1], ',')
            .into_iter()
            .map(of)
            .collect();
        let args = args?;
        return match (base, args.as_slice()) {
            (
                "Array" | "ReadonlyArray" | "List" | "list" | "Vec" | "Sequence" | "Iterable"
                | "vector" | "tuple",
                [item],
            ) => Some(format!("[{item}]")),
            (
                "Map" | "Record" | "Dictionary" | "Dict" | "dict" | "HashMap" | "BTreeMap" | "map",
                [key, value],
            ) => Some(format!("[{key}: {value}]")),
            ("HashSet" | "set", [item]) => Some(format!("Set[{item}]")),
            ("Option" | "Optional" | "Maybe", [item]) => {
                Some(format!("{}?", item.trim_end_matches('?')))
            }
            ("Promise" | "Future" | "Box" | "Rc" | "Arc", [item]) => Some(item.clone()),
            (_, args) if is_path(base) => Some(format!("{base}[{}]", args.join(", "))),
            _ => None,
        };
    }
    Some(match s {
        "boolean" | "Boolean" | "Bool" => "bool".to_string(),
        "String" | "str" | "Str" | "char" | "text" => "string".to_string(),
        "float" | "double" | "Float" | "Double" | "f32" | "f64" | "Number" | "real" | "decimal" => {
            "number".to_string()
        }
        "integer" | "Integer" | "Int" | "long" | "short" | "uint" | "i8" | "i16" | "i32"
        | "i64" | "u8" | "u16" | "u32" | "u64" | "usize" | "isize" => "int".to_string(),
        _ if is_path(s) => s.to_string(),
        _ => return None,
    })
}

fn is_word(c: char) -> bool {
    c.is_ascii_alphanumeric() || c == '_'
}

fn is_path(s: &str) -> bool {
    s.starts_with(|c: char| c.is_ascii_alphabetic() || c == '_')
        && s.chars().all(|c| is_word(c) || c == '.')
}

/// `text` at each `by` that is in no bracket of it.
fn split(text: &str, by: char) -> Vec<&str> {
    let (mut parts, mut from, mut deep) = (Vec::new(), 0, 0i32);
    for (i, c) in text.char_indices() {
        match c {
            '(' | '[' | '{' | '<' => deep += 1,
            ')' | ']' | '}' | '>' => deep -= 1,
            c if c == by && deep == 0 => {
                parts.push(&text[from..i]);
                from = i + c.len_utf8();
            }
            _ => {}
        }
    }
    parts.push(&text[from..]);
    parts
}

/// The words of a text from `at` on, each with where it starts, without what
/// is in strings and comments. Code of another language may not lex.
fn words(text: &str, at: usize) -> Vec<(usize, &str)> {
    let bytes = text.as_bytes();
    let mut out = Vec::new();
    let mut i = at;
    while i < bytes.len() {
        match bytes[i] {
            b'-' if text[i..].starts_with("--") => {
                i += text[i..].find('\n').unwrap_or(text.len() - i);
            }
            q @ (b'"' | b'\'' | b'`') => {
                i += 1;
                while i < bytes.len() && bytes[i] != q && bytes[i] != b'\n' {
                    i += if bytes[i] == b'\\' { 2 } else { 1 };
                }
                i += 1;
            }
            b if is_word(b as char) => {
                let from = i;
                while i < bytes.len() && is_word(bytes[i] as char) {
                    i += 1;
                }
                out.push((from, &text[from..i]));
            }
            _ => i += 1,
        }
    }
    out
}

/// A word of a Luau block, and what Rivet has there.
#[derive(Clone, Copy, PartialEq, Debug)]
pub(crate) enum Word {
    /// A `then` or a `do`: `{`.
    Open,
    /// `} else {`
    Else,
    /// `} else if`
    ElseIf,
    /// An `end`: `}`.
    Close,
}

/// The words of the Luau block from `at` to its own `end`, not those of the
/// blocks in it. From a `then` or a `do`, or with `head` from the end of a
/// `function`'s head.
pub(crate) fn luau_words(text: &str, at: usize, head: bool) -> Option<Vec<(Span, Word)>> {
    let mut out = Vec::new();
    let mut deep = i32::from(head);
    let mut chained = false;
    for (from, word) in words(text, at) {
        let mut put = |w: Word| out.push((Span::new(from, from + word.len()), w));
        match word {
            // The `then` of an `elseif` opens no block of its own.
            "then" if chained => {
                chained = false;
                if deep == 1 {
                    put(Word::Open);
                }
            }
            "then" | "do" => {
                deep += 1;
                if deep == 1 {
                    put(Word::Open);
                }
            }
            "function" | "repeat" => deep += 1,
            "elseif" => {
                chained = true;
                if deep == 1 {
                    put(Word::ElseIf);
                }
            }
            "else" if deep == 1 => put(Word::Else),
            "end" | "until" => {
                deep -= 1;
                if deep == 0 {
                    put(Word::Close);
                    return (word == "end").then_some(out);
                }
            }
            _ => {}
        }
    }
    None
}

/// The code of that block with `{ }` for its words, and where it ends.
pub(super) fn luau_block(text: &str, at: usize, head: bool) -> Option<(String, usize)> {
    let mut out = String::from(if head { " {" } else { "" });
    let mut copied = at;
    for (span, word) in luau_words(text, at, head)? {
        out.push_str(&text[copied..span.start as usize]);
        out.push_str(match word {
            Word::Open => "{",
            Word::Else => "} else {",
            Word::ElseIf => "} else if",
            Word::Close => "}",
        });
        copied = span.end as usize;
    }
    Some((out, copied))
}

/// What the message of a Luau block says, before and after its word, and that
/// of a `function`. `editor::mend` knows them by these.
pub(crate) const BLOCK: &str = "a block goes in `{ }` in Rivet, ";
pub(crate) const FUNCTION: &str = "function` is `fn` in Rivet";

/// `repeat ... until done`, from `at`, as a `loop`.
pub(super) fn repeat(text: &str, at: Span) -> Diagnostic {
    let d = Diagnostic::new(
        at,
        "`repeat ... until done` is a `loop` in Rivet, and a `break`",
    )
    .coded("syntax")
    .help("`loop { ... }`, with `if done { break }` as its last line");
    let mut deep = 0;
    let until = words(text, at.start as usize).into_iter().find(|(_, w)| {
        match *w {
            "then" | "do" | "function" | "repeat" => deep += 1,
            // An `elseif`'s own `then` ends nothing.
            "elseif" | "end" => deep -= 1,
            "until" => {
                deep -= 1;
                return deep == 0;
            }
            _ => {}
        }
        false
    });
    let Some((until, _)) = until else {
        return d;
    };
    let line = |i: usize| text[..i].rfind('\n').map_or(0, |n| n + 1);
    let end = until + text[until..].find('\n').unwrap_or(text.len() - until);
    let done = text[until + "until".len()..end].trim();
    let own = &text[line(until)..until];
    if done.is_empty() || done.contains("--") || !own.trim().is_empty() {
        return d;
    }
    let body = &text[at.end as usize..line(until)];
    let new = format!("loop {{{body}{own}    if {done} {{ break }}\n{own}}}");
    d.old_form(Fix::Replace {
        title: "Write it as a `loop`".to_string(),
        span: Span::new(at.start as usize, end),
        text: new,
    })
}

/// The lines under the one the `:` at `colon` ends, further in than it, how
/// far in it is, and where the last of them ends.
fn under(text: &str, colon: usize) -> Option<(&str, usize, usize)> {
    // A line `editor::mend` read as it was meant may end in another byte.
    let ends = |c: char| ends_line(c as u8) && c.is_ascii();
    let bare = |l: &str| l.trim_matches(|c: char| c == ' ' || ends(c)).is_empty();
    let mut lines = text[colon..].split_inclusive(ends);
    let head = lines.next()?;
    if !bare(&head[1..]) {
        return None;
    }
    let deep = |l: &str| l.len() - l.trim_start_matches(' ').len();
    let start = text[..colon].rfind(ends).map_or(0, |n| n + 1);
    let own = deep(&text[start..]);
    let from = colon + head.len();
    let (mut end, mut far) = (from, from);
    for l in lines {
        far += l.len();
        if bare(l) {
            continue;
        }
        if deep(l) <= own {
            break;
        }
        end = far;
    }
    let inner = text[from..end].trim_end_matches(|c: char| c == ' ' || ends(c));
    (!inner.is_empty()).then(|| (inner, own, from + inner.len()))
}

/// What the message of a `try` block says: `editor::repair` knows it.
pub(crate) const TRY_BLOCK: &str = "`try` goes before one call in Rivet, not before a block";

/// What the message of a `function` value says: `editor::mend` knows it.
pub(crate) const FUNCTION_VALUE: &str =
    "a function value has its names between `| |` in Rivet, and its lines in `{ }`";

/// A place the parser stopped at.
struct Here<'a> {
    tokens: &'a [Token],
    /// The token it stopped at.
    i: usize,
    text: &'a str,
    /// What it wanted there, in its own words.
    want: &'a str,
}

impl<'a> Here<'a> {
    /// The token `n` on from the one the parser stopped at.
    fn tok(&self, n: isize) -> &'a Tok {
        self.at(self.i as isize + n)
    }

    fn at(&self, i: isize) -> &'a Tok {
        match usize::try_from(i).ok().and_then(|i| self.tokens.get(i)) {
            Some(t) => &t.tok,
            None => &Tok::Eof,
        }
    }

    fn span(&self, n: isize) -> Span {
        let i = (self.i as isize + n).max(0) as usize;
        self.tokens[i.min(self.tokens.len() - 1)].span
    }

    fn name(&self, n: isize) -> Option<&'a str> {
        match self.tok(n) {
            Tok::Name(w) => Some(w),
            _ => None,
        }
    }

    /// Whether the token `n` on starts where the one before it ends.
    fn touches(&self, n: isize) -> bool {
        self.span(n - 1).end == self.span(n).start
    }

    fn src(&self, from: u32, to: u32) -> &'a str {
        self.text
            .get(from as usize..to as usize)
            .unwrap_or_default()
            .trim()
    }

    /// The code of the tokens from `a` to before `b`.
    fn code(&self, a: usize, b: usize) -> &'a str {
        if a >= b {
            return "";
        }
        self.src(self.tokens[a].span.start, self.tokens[b - 1].span.end)
    }

    fn says(&self, span: Span, says: impl Into<String>) -> Diagnostic {
        Diagnostic::new(span, says).coded("syntax")
    }

    /// `d`, with `text` in place of the code at `span`, which `rivet fix`
    /// writes.
    fn old(&self, d: Diagnostic, span: Span, text: impl Into<String>) -> Diagnostic {
        d.old_form(self.replace(span, text.into()))
    }

    /// The same where what was meant is a guess: only the editor offers it.
    fn maybe(&self, d: Diagnostic, span: Span, text: impl Into<String>) -> Diagnostic {
        d.fix(self.replace(span, text.into()))
    }

    fn replace(&self, span: Span, text: String) -> Fix {
        let shown = text.trim();
        let was = self.src(span.start, span.end);
        Fix::Replace {
            title: if shown.is_empty() && was.len() <= 48 {
                format!("Take `{was}` away")
            } else if shown.len() <= 48 && !shown.contains('\n') {
                format!("Write `{shown}`")
            } else {
                "Write it as Rivet does".to_string()
            },
            span,
            text,
        }
    }

    /// `{was}` is `{now}` in Rivet, and `rivet fix` writes it.
    fn is(&self, span: Span, now: &str) -> Diagnostic {
        let was = self.src(span.start, span.end);
        let d = self.says(span, format!("`{was}` is `{now}` in Rivet"));
        self.old(d, span, now)
    }

    /// The bracket that pairs with the one at `i`, on its own side of it.
    fn pair(&self, i: usize) -> Option<usize> {
        let step: isize = match self.tokens[i].tok {
            Tok::LParen | Tok::LBracket | Tok::LBrace => 1,
            Tok::RParen | Tok::RBracket | Tok::RBrace => -1,
            _ => return None,
        };
        let (mut j, mut deep) = (i as isize, 0);
        while j >= 0 && (j as usize) < self.tokens.len() {
            match self.at(j) {
                Tok::LParen | Tok::LBracket | Tok::LBrace => deep += 1,
                Tok::RParen | Tok::RBracket | Tok::RBrace => deep -= 1,
                _ => {}
            }
            if deep == 0 {
                return Some(j as usize);
            }
            j += step;
        }
        None
    }

    /// The bracket the token at `i` is directly in, when it is still open.
    fn inside(&self, i: usize) -> Option<usize> {
        let mut deep = 0;
        for j in (0..i).rev() {
            match self.tokens[j].tok {
                Tok::RParen | Tok::RBracket | Tok::RBrace => deep += 1,
                Tok::LParen | Tok::LBracket | Tok::LBrace if deep == 0 => return Some(j),
                Tok::LParen | Tok::LBracket | Tok::LBrace => deep -= 1,
                _ => {}
            }
        }
        None
    }

    /// The first token of the line the parser stopped on.
    fn line(&self) -> usize {
        let start = self.text[..self.span(0).start as usize]
            .rfind('\n')
            .map_or(0, |n| n + 1) as u32;
        self.tokens
            .iter()
            .position(|t| t.span.start >= start && t.tok != Tok::Newline)
            .unwrap_or(self.i)
    }

    /// Where the statement the parser stopped in starts.
    fn statement(&self) -> usize {
        (0..self.i)
            .rev()
            .find(|&j| {
                matches!(
                    self.tokens[j].tok,
                    Tok::Newline | Tok::LBrace | Tok::RBrace | Tok::FatArrow
                )
            })
            .map_or(0, |j| j + 1)
    }

    /// Where the line the parser stopped on ends, without a comment.
    fn line_end(&self) -> u32 {
        let on = |t: &&Token| {
            t.span.start >= self.span(0).start && !matches!(t.tok, Tok::Newline | Tok::Eof)
        };
        let from = self.span(0).start as usize;
        let end = from
            + self.text[from..]
                .find('\n')
                .unwrap_or(self.text.len() - from);
        self.tokens
            .iter()
            .filter(on)
            .take_while(|t| (t.span.start as usize) < end)
            .last()
            .map_or(self.span(-1).end, |t| t.span.end)
    }

    /// Where the value that ends before the token `i` starts: after an `=`, a
    /// bracket, a comma, or a word that takes a value.
    fn value_from(&self, i: usize, whole: bool) -> usize {
        let mut j = i;
        while j > 0 {
            match &self.tokens[j - 1].tok {
                Tok::RParen | Tok::RBracket | Tok::RBrace => match self.pair(j - 1) {
                    Some(open) => j = open,
                    None => return j,
                },
                Tok::LParen | Tok::LBracket | Tok::LBrace | Tok::Comma | Tok::Newline => return j,
                Tok::Eq
                | Tok::PlusEq
                | Tok::MinusEq
                | Tok::StarEq
                | Tok::SlashEq
                | Tok::Return
                | Tok::Colon
                | Tok::FatArrow
                | Tok::StrStart(_)
                | Tok::StrMid(_)
                | Tok::If
                | Tok::While
                | Tok::In
                | Tok::Match => return j,
                Tok::And | Tok::Or | Tok::Not | Tok::QQ if !whole => return j,
                _ => j -= 1,
            }
        }
        0
    }

    /// The token after the value that starts at `i`.
    fn value_to(&self, i: usize, whole: bool) -> usize {
        let mut j = i;
        while j < self.tokens.len() {
            match &self.tokens[j].tok {
                Tok::LParen | Tok::LBracket => match self.pair(j) {
                    Some(close) => j = close + 1,
                    None => return j,
                },
                Tok::RParen
                | Tok::RBracket
                | Tok::RBrace
                | Tok::LBrace
                | Tok::Comma
                | Tok::Newline
                | Tok::Colon
                | Tok::Question
                | Tok::Else
                | Tok::StrMid(_)
                | Tok::StrEnd(_)
                | Tok::Eof => return j,
                Tok::And | Tok::Or | Tok::QQ if !whole => return j,
                _ => j += 1,
            }
        }
        j
    }

    fn habit(&self) -> Option<Diagnostic> {
        if let Some(d) = self.for_in_brackets().or_else(|| self.function_value()) {
            return Some(d);
        }
        if self.want.starts_with("a loop after its name") {
            return self.after_colon();
        }
        if (self.want.starts_with("a declaration") || self.want == "`fn`")
            && let Some(d) = self.declared()
        {
            return Some(d);
        }
        match self.tok(0) {
            Tok::Eq => self.equals(),
            Tok::Star if self.tok(-1) == &Tok::Star && self.touches(0) => {
                Some(self.is(self.span(-1).to(self.span(0)), "^"))
            }
            Tok::Plus if self.tok(-1) == &Tok::Plus && self.touches(0) => self.plus_plus(),
            Tok::Question => self.question(),
            Tok::FatArrow => self.arrow(self.i),
            Tok::Colon => self.colon(),
            Tok::Comma => self.comma(),
            Tok::Lt | Tok::Gt => self.angle(),
            Tok::Pipe => self.pipe(),
            Tok::In => self.contains(self.i, false),
            Tok::Not if self.tok(1) == &Tok::In => self.contains(self.i, true),
            Tok::If => self.if_after(),
            Tok::For => self.comprehension(),
            Tok::DotDotDot => self.spread(),
            Tok::LBrace | Tok::LBracket | Tok::RBracket if self.want == "a type" => {
                self.type_alias().or_else(|| self.a_type())
            }
            Tok::LBrace | Tok::LBracket if self.want.starts_with("a name after") => self.taken(),
            Tok::Else if self.tok(1) == &Tok::FatArrow => {
                let at = self.span(0);
                let d = self.says(
                    at,
                    "what is left has the arm `_ => ...` in Rivet, not `else`",
                );
                Some(self.old(d, at, "_"))
            }
            Tok::StrMid(_) | Tok::StrEnd(_) if self.want == "a value" => self.empty_place(),
            Tok::While if self.tok(-1) == &Tok::RBrace => Some(
                self.says(self.span(0), "a block has no `while` after it in Rivet")
                    .help("`loop { ... }` runs until a `break`: `if done { break }` at its end"),
            ),
            Tok::String(_) if self.want == "a type" => self.words_type(),
            _ => self.two_words(),
        }
    }

    /// `print("n: {}", n)`, whose value goes in the `{ }` itself.
    fn empty_place(&self) -> Option<Diagnostic> {
        let first = (0..self.i)
            .rev()
            .find(|&j| matches!(self.tokens[j].tok, Tok::StrStart(_)))?;
        let last =
            (self.i..self.tokens.len()).find(|&j| matches!(self.tokens[j].tok, Tok::StrEnd(_)))?;
        let d = self.says(
            self.tokens[first].span.to(self.tokens[last].span),
            "a string's `{ }` holds the value itself in Rivet",
        );
        // Each value after the string, up to the `)`.
        let mut values = Vec::new();
        let mut from = last + 1;
        while self.tokens.get(from).is_some_and(|t| t.tok == Tok::Comma) {
            let to = self.value_to(from + 1, true);
            values.push(self.code(from + 1, to));
            from = to;
        }
        let called = self.tokens.get(from).is_some_and(|t| t.tok == Tok::RParen);
        let text = self.src(self.tokens[first].span.start, self.tokens[last].span.end);
        let mut parts = Vec::new();
        for (i, piece) in text.split('{').enumerate() {
            parts.push(match piece.split_once('}') {
                Some((_, rest)) if i > 0 => rest,
                _ if i > 0 => return Some(d),
                _ => piece,
            });
        }
        if !called || values.is_empty() || parts.len() != values.len() + 1 {
            return Some(d.help("`\"n is {n}\"`"));
        }
        let mut new = parts[0].to_string();
        for (value, rest) in values.iter().zip(&parts[1..]) {
            if value.contains('"') {
                return Some(d.help("`\"n is {n}\"`"));
            }
            new += &format!("{{{value}}}{rest}");
        }
        let whole = self.tokens[first].span.to(self.tokens[from - 1].span);
        Some(self.old(d.help(format!("`{new}`")), whole, new))
    }

    /// `===`, `..=`, `if a = 2`, `f(a = 4)` and `enum Side { East = 1 }`.
    fn equals(&self) -> Option<Diagnostic> {
        let both = self.span(-1).to(self.span(0));
        if self.touches(0) {
            match self.tok(-1) {
                Tok::EqEq => return Some(self.is(both, "==")),
                Tok::Ne => return Some(self.is(both, "!=")),
                Tok::DotDot => {
                    let d = self.is(both, "..");
                    return Some(d.help("a range takes its last value too: `1..3` is 1, 2 and 3"));
                }
                _ => {}
            }
        }
        let first = self.at(self.statement() as isize);
        if self.want == "`{`" && matches!(first, Tok::If | Tok::While | Tok::Else) {
            let d = self.says(self.span(0), "`=` sets a name, and `==` asks in Rivet");
            return Some(self.old(d, self.span(0), "=="));
        }
        let named = self.name(-1)?;
        if self.want == "`)` or `,`" && matches!(self.tok(-2), Tok::LParen | Tok::Comma) {
            let value = self.code(self.i + 1, self.value_to(self.i + 1, true));
            let d = self.says(
                self.span(0),
                "a value's name has `:` after it in Rivet, not `=`",
            );
            let d = if value.is_empty() || value.len() > 40 {
                d
            } else {
                d.help(format!("`{named}: {value}`"))
            };
            let gap = Span {
                start: self.span(-1).end,
                end: self.span(1).start,
            };
            return Some(self.old(d, gap, ": "));
        }
        if self.want.starts_with("the end of the line, `,` or `}`") {
            return Some(
                self.says(self.span(0), "an enum's case is no number in Rivet")
                    .help(format!(
                        "write `{named}` alone; a number for each comes from a function in the enum: `fn worth(self) -> int {{ match self {{ {named} => 1, ... }} }}`"
                    )),
            );
        }
        None
    }

    /// `function(child) ... end` and `fn(child) { ... }` where a value goes.
    fn function_value(&self) -> Option<Diagnostic> {
        if self.tok(0) == &Tok::Fn && self.want == "a value" && self.tok(1) == &Tok::LParen {
            let close = self.pair(self.i + 1)?;
            return self.closure(self.i, close, false);
        }
        // The parser goes on past `function(child)`, a call to it.
        let close = self.i.checked_sub(1)?;
        if self.tokens[close].tok != Tok::RParen {
            return None;
        }
        let word = self.pair(close)?.checked_sub(1)?;
        let named = matches!(&self.tokens[word].tok, Tok::Name(w) if w == "function");
        let value = word > 0
            && matches!(
                self.tokens[word - 1].tok,
                Tok::LParen | Tok::Comma | Tok::Eq | Tok::Return | Tok::Colon | Tok::LBracket
            );
        (named && value).then(|| self.closure(word, close, true))?
    }

    fn closure(&self, word: usize, close: usize, luau: bool) -> Option<Diagnostic> {
        let head = self.tokens[word].span.to(self.tokens[close].span);
        let params = self.code(word + 2, close);
        let d = self
            .says(head, FUNCTION_VALUE)
            .help(format!("`|{params}| {{ ... }}`"));
        if !luau {
            return Some(self.old(d, head, format!("|{params}|")));
        }
        let Some((block, end)) = luau_block(self.text, head.end as usize, true) else {
            return Some(d);
        };
        let whole = Span::new(head.start as usize, end);
        Some(self.old(d, whole, format!("|{params}|{block}")))
    }

    /// `case 1:` and the lines under it, an arm of a `match`.
    fn case_arm(&self, at: Span, colon: u32) -> Diagnostic {
        let d = self
            .says(at, "a `match`'s arm is `1 => ...` in Rivet, with no `case` and no `:`")
            .help("`match score { 1 => ..., 2 => ..., _ => ... }`: an arm of several lines has them in `{ }`");
        let case = self.src(at.end, colon);
        let colon = colon as usize;
        match under(self.text, colon) {
            Some((inner, own, end)) => {
                let lines: Vec<&str> = inner
                    .lines()
                    .filter(|l| !matches!(l.trim(), "break" | "break;"))
                    .collect();
                let text = format!("{case} => {{\n{}\n{}}}", lines.join("\n"), " ".repeat(own));
                self.old(d, Span::new(at.start as usize, end), text)
            }
            None => d,
        }
    }

    /// `"Hi " .. name .. "!"`, a chain only strings are joined in.
    fn joins(&self) -> Diagnostic {
        let (from, to) = (self.value_from(self.i, false), self.value_to(self.i, false));
        let whole = self.tokens[from].span.to(self.tokens[to - 1].span);
        let d = self.says(
            whole,
            "`..` joins no strings in Rivet: a string shows a value in its `{ }`",
        );
        let mut one = String::new();
        let mut j = from;
        while j < to {
            let start = j;
            while j < to && self.tokens[j].tok != Tok::DotDot {
                j = match self.tokens[j].tok {
                    Tok::LParen | Tok::LBracket => self.pair(j).unwrap_or(j),
                    _ => j,
                } + 1;
            }
            let mut code = self.code(start, j);
            j += 1;
            // `tostring(x)` is `x` inside a string.
            if let Some(shown) = code.strip_prefix("tostring(")
                && code.find(')') == Some(code.len() - 1)
            {
                code = &shown[..shown.len() - 1];
            }
            match code.strip_prefix('"').and_then(|c| c.strip_suffix('"')) {
                Some(text) => one.push_str(text),
                None if code.is_empty() || code.contains(['"', '\n']) => {
                    return d.help("`\"{name} has {coins} coins\"`");
                }
                None => one.push_str(&format!("{{{code}}}")),
            }
        }
        let one = format!("\"{one}\"");
        self.old(d.help(format!("`{one}`")), whole, one)
    }

    /// `i++`
    fn plus_plus(&self) -> Option<Diagnostic> {
        let from = self.value_from(self.i - 1, false);
        let name = self.code(from, self.i - 1);
        let whole = self.tokens[from].span.to(self.span(0));
        if name.is_empty() {
            return None;
        }
        let after = self.text[self.span(0).end as usize..].lines().next();
        let alone = after.is_none_or(|l| l.trim().is_empty() || l.trim_start().starts_with('}'));
        if alone && from == self.statement() {
            return Some(self.is(whole, &format!("{name} += 1")));
        }
        Some(
            self.says(whole, "`++` is a line of its own in Rivet")
                .help(format!("`{name} += 1`")),
        )
    }

    /// `ready ? 1 : 2`
    fn question(&self) -> Option<Diagnostic> {
        let from = self.value_from(self.i, true);
        let cond = self.code(from, self.i);
        let mid = self.value_to(self.i + 1, true);
        let (yes, colon) = (self.code(self.i + 1, mid), self.tokens.get(mid)?);
        if cond.is_empty() || yes.is_empty() || colon.tok != Tok::Colon {
            return None;
        }
        let to = self.value_to(mid + 1, true);
        let no = self.code(mid + 1, to);
        let d = self.says(
            self.span(0),
            "one value or another is an `if` in Rivet, and no `? :`",
        );
        if no.is_empty() || self.at(to as isize) == &Tok::Question {
            return Some(d.help("`let size = if big { 2 } else { 1 }`"));
        }
        let text = format!("if {cond} {{ {yes} }} else {{ {no} }}");
        let whole = self.tokens[from].span.to(self.tokens[to - 1].span);
        Some(self.old(d.help(format!("`{text}`")), whole, text))
    }

    /// `(a, b) => a + b` and `x => x * 2`, whose `=>` is at `i`.
    fn arrow(&self, i: usize) -> Option<Diagnostic> {
        let (from, params) = match self.tokens.get(i.checked_sub(1)?)?.tok {
            Tok::Name(_) => (i - 1, self.code(i - 1, i)),
            Tok::RParen => {
                let open = self.pair(i - 1)?;
                (open, self.code(open + 1, i - 1))
            }
            _ => return None,
        };
        let whole = self.tokens[from].span.to(self.tokens[i].span);
        let d = self.says(
            whole,
            "a function value has its names between `| |` in Rivet",
        );
        let body = self.code(i + 1, self.value_to(i + 1, true));
        let d = match self.at(i as isize + 1) {
            Tok::LBrace => d.help(format!("`|{params}| {{ ... }}`")),
            _ if body.is_empty() || body.len() > 48 => d,
            _ => d.help(format!("`|{params}| {body}`")),
        };
        Some(self.old(d, whole, format!("|{params}|")))
    }

    /// `if ready:`, `fn f(): int`, `Side::East`, `xs[1:2]`, `(a: int) => a`.
    fn colon(&self) -> Option<Diagnostic> {
        let span = self.span(0);
        if self.tok(1) == &Tok::Colon && self.touches(1) {
            return Some(self.is(span.to(self.span(1)), "."));
        }
        if self.want == "`=>`" && self.name(-1) == Some("default") {
            let at = self.span(-1);
            let d = self.says(
                at,
                "what is left has the arm `_ => ...` in Rivet, not `default`",
            );
            return Some(match under(self.text, span.start as usize) {
                Some((inner, own, end)) => {
                    let text = format!("_ => {{\n{inner}\n{}}}", " ".repeat(own));
                    self.old(d, Span::new(at.start as usize, end), text)
                }
                None => self.old(d, at.to(span), "_ =>"),
            });
        }
        // `"n: {:?}"`, how Rust shows a value.
        if matches!(self.tok(-1), Tok::StrStart(_) | Tok::StrMid(_)) {
            return self.empty_place();
        }
        if self.want == "`=>`" {
            let d = self.says(span, "a `match`'s arm has `=>` after its case, not `:`");
            return Some(self.old(d, span, " =>"));
        }
        if let Some(open) = self.inside(self.i) {
            if self.tokens[open].tok == Tok::LParen
                && let Some(close) = self.pair(open)
                && self.at(close as isize + 1) == &Tok::FatArrow
            {
                return self.arrow(close + 1);
            }
            let of_value =
                open > 0 && self.tokens[open - 1].span.end == self.tokens[open].span.start;
            if self.tokens[open].tok == Tok::LBracket && of_value {
                let d = self.says(span, "some of a list is `list[a..b]` in Rivet");
                let list = self.code(self.value_from(open, false), open);
                return Some(match (self.tok(-1), self.tok(1)) {
                    (Tok::LBracket, _) => d.help(format!("from the first: `{list}[1..n]`")),
                    (_, Tok::RBracket) => d.help(format!(
                        "to the last: `{list}[{}..{list}.len()]`",
                        self.code(open + 1, self.i)
                    )),
                    _ => self.old(d, span, ".."),
                });
            }
            if self.tokens[open].tok != Tok::LBrace {
                return None;
            }
        }
        // `fn f(a: int): int {`
        if self.tok(-1) == &Tok::RParen
            && let Some(open) = self.pair(self.i - 1)
            && open >= 2
            && self.tokens[open - 2].tok == Tok::Fn
            && self.span(1).start as usize
                <= self.text[span.start as usize..]
                    .find('\n')
                    .map_or(self.text.len(), |n| span.start as usize + n)
        {
            let d = self.says(
                span,
                "what a function gives back is after `->` in Rivet, not `:`",
            );
            return Some(self.old(d, span, " ->"));
        }
        self.python_block()
    }

    /// `if ready:` and the lines under it, further in.
    fn python_block(&self) -> Option<Diagnostic> {
        let span = self.span(0);
        let first = self.line();
        let heads = matches!(
            self.at(first as isize),
            Tok::If | Tok::Else | Tok::For | Tok::While | Tok::Fn | Tok::Loop | Tok::Match
        ) || matches!(self.at(first as isize), Tok::Name(w) if matches!(w.as_str(), "elif" | "def" | "try" | "class"));
        // `test("it opens"):`, a call whose lines are under it.
        let called =
            self.tok(-1) == &Tok::RParen && under(self.text, span.start as usize).is_some();
        if !heads && !called {
            return None;
        }
        let d = self
            .says(span, format!("{BLOCK}not after a `:`"))
            .help("the lines go inside: `if ready { start() }`");
        let at = span.start as usize;
        let head = self.text[at..].split_inclusive('\n').next()?;
        if !head[1..].trim().is_empty() {
            let end = at + head.trim_end().len();
            let line = head[1..].trim();
            if line.contains("--") {
                return Some(d);
            }
            return Some(self.old(d, Span::new(at, end), format!(" {{ {line} }}")));
        }
        let Some((inner, own, end)) = under(self.text, at) else {
            return Some(d);
        };
        let text = format!(" {{\n{inner}\n{}}}", " ".repeat(own));
        Some(self.old(d, Span::new(at, end), text))
    }

    /// `Dog { name: "Rex" }`, read as a loop's name, and `speed: int = 3`.
    fn after_colon(&self) -> Option<Diagnostic> {
        let (name, colon) = (self.i.checked_sub(2)?, self.i - 1);
        let mut open = name.checked_sub(1);
        if open.is_some_and(|o| self.tokens[o].tok == Tok::Newline) {
            open = open.and_then(|o| o.checked_sub(1));
        }
        if let Some(open) = open
            && self.tokens[open].tok == Tok::LBrace
            && open > 0
            && let Tok::Name(made) = &self.tokens[open - 1].tok
            && made.starts_with(|c: char| c.is_ascii_uppercase())
        {
            let head = self.tokens[open - 1].span;
            let d = self.says(
                self.tokens[open].span,
                format!("a struct is made with `( )` in Rivet: `{made}(...)`"),
            );
            let Some(close) = self.pair(open) else {
                return Some(d);
            };
            let inner = self.code(open + 1, close);
            let inner = inner.trim().trim_end_matches(',');
            let oneline = !inner.contains('\n');
            let whole = head.to(self.tokens[close].span);
            let text = if oneline {
                format!("{made}({inner})")
            } else {
                format!(
                    "{made}({})",
                    self.src(self.tokens[open].span.end, self.tokens[close].span.start)
                )
            };
            let d = if oneline && text.len() <= 60 {
                d.help(format!("`{text}`"))
            } else {
                d
            };
            return Some(self.old(d, whole, text));
        }
        // `speed: int = 3`, as Python writes it.
        let named = self.code(name, colon);
        let to = self.value_to(self.i, true);
        let has = self.tokens[self.i..to].iter().any(|t| t.tok == Tok::Eq);
        if !has || name != self.statement() {
            return None;
        }
        let d = self
            .says(
                self.tokens[name].span,
                format!("a name is made with `let` in Rivet, or `var` when it changes: `{named}`"),
            )
            .help(format!("`let {}`", self.code(name, to)));
        let at = Span {
            end: self.tokens[name].span.start,
            ..self.tokens[name].span
        };
        Some(self.maybe(d, at, "let "))
    }

    /// `let a, b = 1, 2`, `return a, b` and `a, b = b, a`.
    fn comma(&self) -> Option<Diagnostic> {
        let first = self.statement();
        let end = self.line_end();
        if self.want == "`=`" && matches!(self.at(first as isize), Tok::Let | Tok::Var) {
            let eq = (self.i..self.tokens.len()).find(|&j| self.tokens[j].tok == Tok::Eq)?;
            let plain = self.tokens[first + 1..eq]
                .iter()
                .all(|t| matches!(t.tok, Tok::Name(_) | Tok::Comma));
            let names = self.code(first + 1, eq);
            if !plain || names.contains('\n') {
                return None;
            }
            let value = self.src(self.tokens[eq].span.end, end);
            let value = if split(value, ',').len() > 1 {
                format!("({value})")
            } else {
                value.to_string()
            };
            let text = format!("({names}) = {value}");
            let d = self.says(
                self.tokens[first + 1].span.to(self.tokens[eq - 1].span),
                "names that are made together go in `( )` in Rivet",
            );
            let word = self.code(first, first + 1);
            let d = d.help(format!("`{word} {text}`"));
            let whole = Span {
                start: self.tokens[first + 1].span.start,
                end,
            };
            return Some(self.old(d, whole, text));
        }
        if self.want != "the end of the line" {
            return None;
        }
        let back = (first..self.i)
            .rev()
            .find(|&j| self.tokens[j].tok == Tok::Return);
        if let Some(back) = back {
            // A `}` on the same line closes what the `return` is in.
            let to = {
                let mut j = self.i;
                while matches!(self.at(j as isize), Tok::Comma) {
                    j = self.value_to(j + 1, true);
                }
                j
            };
            let values = self.code(back + 1, to);
            let whole = self.tokens[back + 1].span.to(self.tokens[to - 1].span);
            let d = self
                .says(whole, "values given back together go in `( )` in Rivet")
                .help(format!("`return ({values})`"));
            return Some(self.old(d, whole, format!("({values})")));
        }
        let eq = (self.i..self.tokens.len())
            .take_while(|&j| self.tokens[j].tok != Tok::Newline)
            .find(|&j| self.tokens[j].tok == Tok::Eq)?;
        let sets = self.tokens[first..self.i].iter().any(|t| t.tok == Tok::Eq);
        if sets || self.tokens[eq].span.end >= end {
            return None;
        }
        let left = split(self.code(first, eq), ',');
        let right = split(self.src(self.tokens[eq].span.end, end), ',');
        let d = self.says(
            self.tokens[first].span.to(self.tokens[eq - 1].span),
            "one line sets one name in Rivet",
        );
        let (l, r): (Vec<&str>, Vec<&str>) = (
            left.iter().map(|s| s.trim()).collect(),
            right.iter().map(|s| s.trim()).collect(),
        );
        Some(match (l.as_slice(), r.as_slice()) {
            ([a, b], [c, d2]) if a == d2 && b == c => d.help(format!(
                "to swap them, keep one first: `let was = {a}`, then `{a} = {b}` and `{b} = was`"
            )),
            (l, [one]) if l.len() > 1 => d.help(format!(
                "take them apart first: `let ({}) = {one}`, and then set each",
                l.iter()
                    .map(|n| format!("new_{}", n.rsplit('.').next().unwrap_or(n)))
                    .collect::<Vec<_>>()
                    .join(", ")
            )),
            _ => d.help("`a = 1`, and `b = 2` on the next line"),
        })
    }

    /// `Option<int>`, `fn first<T>`, `1 << 3` and `0..<10`.
    fn angle(&self) -> Option<Diagnostic> {
        let span = self.span(0);
        let twice = self.tok(-1) == self.tok(0) && self.touches(0);
        if twice {
            let (word, op) = match self.tok(0) {
                Tok::Lt => ("lshift", "<<"),
                _ => ("rshift", ">>"),
            };
            let from = self.value_from(self.i - 1, false);
            let to = self.value_to(self.i + 1, false);
            let (a, b) = (self.code(from, self.i - 1), self.code(self.i + 1, to));
            return self.bits(op, word, from, to, a, b);
        }
        if self.tok(-1) == &Tok::DotDot && self.touches(0) {
            let both = self.span(-1).to(span);
            let d = self.says(both, "a range takes its last value too in Rivet");
            return Some(match self.tok(1) {
                Tok::Number(n, true) => {
                    let whole = both.to(self.span(1));
                    let text = format!("..{}", *n as i64 - 1);
                    self.old(d.help(format!("`{text}` stops before {n}")), whole, text)
                }
                _ => d.help("`0..count - 1` stops before `count`"),
            });
        }
        if self.tok(0) != &Tok::Lt || !self.touches(0) {
            return None;
        }
        self.name(-1)?;
        // `fn first<T>(...)` and `struct Box<T> {`: the names go in `[ ]`.
        if matches!(self.tok(-2), Tok::Fn | Tok::Struct | Tok::Enum | Tok::Trait) {
            let close = (self.i..self.tokens.len()).find(|&j| self.tokens[j].tok == Tok::Gt)?;
            let whole = span.to(self.tokens[close].span);
            let inner = self.code(self.i + 1, close);
            return Some(self.is(whole, &format!("[{inner}]")));
        }
        self.a_type()
    }

    /// Luau's functions for what other languages have an operator for.
    fn bits(
        &self,
        op: &str,
        word: &str,
        from: usize,
        to: usize,
        a: &str,
        b: &str,
    ) -> Option<Diagnostic> {
        if a.is_empty() || b.is_empty() || to <= from {
            return None;
        }
        let whole = self.tokens[from].span.to(self.tokens[to - 1].span);
        let text = format!("bit32.{word}({a}, {b})");
        let d = self
            .says(
                whole,
                format!("Rivet has no `{op}`: Luau's function does it"),
            )
            .help(format!("`{text}`"));
        Some(self.old(d, whole, text))
    }

    /// `int | nil` where a type is, and `5 | 3` where a value is.
    fn pipe(&self) -> Option<Diagnostic> {
        let kind = (0..self.i).rev().find(|&j| {
            !matches!(
                self.tokens[j].tok,
                Tok::Name(_)
                    | Tok::Dot
                    | Tok::Question
                    | Tok::LBracket
                    | Tok::RBracket
                    | Tok::Nil
                    | Tok::Pipe
                    | Tok::String(_)
            )
        })?;
        if self.want == "`=`" || self.tokens[kind].tok == Tok::Arrow {
            return self.a_type();
        }
        if self.want != "`)` or `,`" && self.want != "the end of the line" {
            return None;
        }
        if self.tokens[kind].tok == Tok::Colon
            && let Some(d) = self.a_type()
        {
            return Some(d);
        }
        let from = self.value_from(self.i, false);
        let to = self.value_to(self.i + 1, false);
        let (a, b) = (self.code(from, self.i), self.code(self.i + 1, to));
        self.bits("|", "bor", from, to, a, b)
    }

    /// The whole of a type written as another language writes it.
    fn a_type(&self) -> Option<Diagnostic> {
        let start = (0..self.i).rev().find(|&j| {
            matches!(
                self.tokens[j].tok,
                Tok::Colon | Tok::Arrow | Tok::Eq | Tok::Newline | Tok::Fn
            )
        })?;
        if matches!(self.tokens[start].tok, Tok::Newline | Tok::Fn) {
            return None;
        }
        let from = self.tokens[start + 1].span.start as usize;
        let mut deep = 0;
        let mut end = self.text.len();
        for (i, c) in self.text[from..].char_indices() {
            match c {
                '{' if deep == 0 && i > 0 => {}
                '(' | '[' | '{' | '<' => {
                    deep += 1;
                    continue;
                }
                ')' | ']' | '}' | '>' if deep > 0 => {
                    deep -= 1;
                    continue;
                }
                '=' | ',' | ')' | ']' | '}' | '\n' if deep == 0 => {}
                _ => continue,
            }
            end = from + i;
            break;
        }
        let was = self.text[from..end].trim();
        let span = Span::new(from, from + was.len());
        if was.contains('\n') {
            return None;
        }
        match as_type(was) {
            Some(now) if now != was => Some(self.is(span, &now)),
            None if split(was, '|').len() > 1 => Some(
                self.says(span, "a name holds one type in Rivet")
                    .help("an enum holds one or another, each by its case's name: `enum Key { Word(string), Place(int) }`"),
            ),
            _ => None,
        }
    }

    /// `type Item = { name: string }`, a struct in Rivet.
    fn type_alias(&self) -> Option<Diagnostic> {
        let first = self.i.checked_sub(3)?;
        let named = matches!(self.tokens[first].tok, Tok::Type) && self.tok(-1) == &Tok::Eq;
        if self.tok(0) != &Tok::LBrace || !named {
            return None;
        }
        // `{number}` and `{[string]: int}` are types of their own.
        let mut j = self.i as isize + 1;
        if self.at(j) == &Tok::Newline {
            j += 1;
        }
        if !matches!(self.at(j), Tok::Name(_)) || self.at(j + 1) != &Tok::Colon {
            return None;
        }
        let name = self.name(-2)?;
        let whole = self.tokens[first].span.to(self.span(0));
        let d = self.says(
            whole,
            format!("a type with fields is a struct in Rivet: `struct {name} {{ ... }}`"),
        );
        Some(self.old(d, whole, format!("struct {name} {{")))
    }

    /// `type Mode = "easy" | "hard"`, an enum in Rivet.
    fn words_type(&self) -> Option<Diagnostic> {
        let end = self.line_end();
        let mut cases = Vec::new();
        for part in split(self.src(self.span(0).start, end), '|') {
            let word = part.trim().strip_prefix('"')?.strip_suffix('"')?;
            let mut case = String::new();
            for w in word.split([' ', '-', '_']) {
                let mut cs = w.chars();
                case.extend(cs.next().map(|c| c.to_ascii_uppercase()));
                case.push_str(cs.as_str());
            }
            if !is_path(&case) || case.contains('.') {
                return None;
            }
            cases.push(case);
        }
        let d = self.says(
            self.span(0),
            "one of a few words is an enum's case in Rivet, not a string",
        );
        let made = self
            .i
            .checked_sub(3)
            .filter(|&j| matches!(self.tokens[j].tok, Tok::Type) && self.tok(-1) == &Tok::Eq);
        let Some(first) = made else {
            return Some(d.help(format!("`enum Mode {{ {} }}`", cases.join(", "))));
        };
        let text = format!("enum {} {{ {} }}", self.name(-2)?, cases.join(", "));
        let whole = Span {
            start: self.tokens[first].span.start,
            end,
        };
        Some(self.old(d.help(format!("`{text}`")), whole, text))
    }

    /// `"a" in names` and `"a" not in names`.
    fn contains(&self, i: usize, not: bool) -> Option<Diagnostic> {
        let from = self.value_from(i, false);
        let of = if not { i + 2 } else { i + 1 };
        let to = self.value_to(of, false);
        let (item, list) = (self.code(from, i), self.code(of, to));
        if item.is_empty() || list.is_empty() || item.contains('\n') {
            return None;
        }
        let text = if not {
            format!("not {list}.contains({item})")
        } else {
            format!("{list}.contains({item})")
        };
        let words = if not { "`not in`" } else { "`in`" };
        let d = self
            .says(
                self.tokens[i].span.to(self.tokens[of - 1].span),
                format!("{words} is only for a `for` in Rivet"),
            )
            .help(format!(
                "a list or a set: `{text}`; a map: `{list}[{item}] {} nil`",
                if not { "==" } else { "!=" }
            ));
        let whole = self.tokens[from].span.to(self.tokens[to - 1].span);
        Some(self.maybe(d, whole, text))
    }

    /// `1 if big else 2`
    fn if_after(&self) -> Option<Diagnostic> {
        let from = self.value_from(self.i, true);
        let mid = self.value_to(self.i + 1, true);
        if self.at(mid as isize) != &Tok::Else || from >= self.i {
            return None;
        }
        let to = self.value_to(mid + 1, true);
        let (yes, cond, no) = (
            self.code(from, self.i),
            self.code(self.i + 1, mid),
            self.code(mid + 1, to),
        );
        if no.is_empty() {
            return None;
        }
        let text = format!("if {cond} {{ {yes} }} else {{ {no} }}");
        let whole = self.tokens[from].span.to(self.tokens[to - 1].span);
        let d = self
            .says(
                self.span(0),
                "an `if` that gives a value starts with its question in Rivet",
            )
            .help(format!("`{text}`"));
        Some(self.old(d, whole, text))
    }

    /// `[x * 2 for x in xs if x > 1]`
    fn comprehension(&self) -> Option<Diagnostic> {
        let open = self.inside(self.i)?;
        let value = self.code(open + 1, self.i);
        let name = self.name(1)?;
        if self.tok(2) != &Tok::In {
            return None;
        }
        let of = self.i + 3;
        let close = self.pair(open)?;
        let asks = (of..close).find(|&j| self.tokens[j].tok == Tok::If);
        let list = self.code(of, asks.unwrap_or(close));
        let kept = asks.map_or(String::new(), |j| {
            format!(".filter(|{name}| {})", self.code(j + 1, close))
        });
        let made = if value == name {
            String::new()
        } else {
            format!(".map(|{name}| {value})")
        };
        let text = format!("{list}{kept}{made}");
        let whole = self.tokens[open].span.to(self.tokens[close].span);
        let d = self
            .says(
                self.span(0),
                "a list is made from another with `map` and `filter` in Rivet",
            )
            .help(format!("`{text}`"));
        Some(self.maybe(d, whole, text))
    }

    /// `[...xs, 2]`
    fn spread(&self) -> Option<Diagnostic> {
        let to = self.value_to(self.i + 1, true);
        let list = self.code(self.i + 1, to);
        let d = self.says(self.span(0), "a list has no `...` in it in Rivet");
        Some(d.help(if list.is_empty() || list.len() > 40 {
            "copy it, and put each item in with `push`".to_string()
        } else {
            format!("copy it and add to that: `let more = {list}.copy()`, then `more.push(item)`")
        }))
    }

    /// `for (const x of xs) {` and `for (x in xs) {`
    fn for_in_brackets(&self) -> Option<Diagnostic> {
        let first = self.line();
        let word = (first..=self.i).find(|&j| self.tokens[j].tok == Tok::For)?;
        if self.at(word as isize + 1) != &Tok::LParen {
            return None;
        }
        let mut j = word + 2;
        if matches!(self.at(j as isize), Tok::Let | Tok::Var)
            || matches!(self.at(j as isize), Tok::Name(w) if w == "const" || w == "local")
                && matches!(self.at(j as isize + 1), Tok::Name(_) | Tok::LBracket)
        {
            j += 1;
        }
        let Tok::Name(name) = self.at(j as isize) else {
            return None;
        };
        let goes = match self.at(j as isize + 1) {
            Tok::In => true,
            Tok::Name(w) => w == "of",
            _ => false,
        };
        let close = self.pair(word + 1)?;
        if !goes || self.i > close {
            return None;
        }
        let list = self.code(j + 2, close);
        let whole = self.tokens[word].span.to(self.tokens[close].span);
        Some(self.is(whole, &format!("for {name} in {list}")))
    }

    /// `let { name } = dog` and `let [a, b] = pair`
    fn taken(&self) -> Option<Diagnostic> {
        let close = self.pair(self.i)?;
        let names = self.code(self.i + 1, close);
        let to = self.value_to(close + 2, true);
        let value = self.code(close + 2, to);
        if self.at(close as isize + 1) != &Tok::Eq || value.is_empty() || names.contains('\n') {
            return None;
        }
        let whole = self.span(0).to(self.tokens[close].span);
        if self.tok(0) == &Tok::LBracket {
            let d = self
                .says(whole, "a tuple is taken apart with `( )` in Rivet")
                .help(format!(
                    "`let ({names}) = {value}`; a list's items are read by their place, `{value}[1]`"
                ));
            return Some(self.maybe(d, whole, format!("({names})")));
        }
        let one = names.split(',').next().unwrap_or(names).trim();
        let one = one.split(':').next().unwrap_or(one).trim();
        Some(
            self.says(whole, "a struct's fields are read by their names in Rivet")
                .help(format!("`let {one} = {value}.{one}`, a line for each")),
        )
    }

    /// Words before a name that Rivet writes another way: `class Dog {`,
    /// `async function go()`, `int score = 3`, `import math`.
    fn declared(&self) -> Option<Diagnostic> {
        let first = self.statement();
        let words: Vec<&str> = (first..self.i)
            .map_while(|j| match &self.tokens[j].tok {
                Tok::Name(w) => Some(w.as_str()),
                _ => None,
            })
            .collect();
        let &word = words.first()?;
        let head = self.tokens[first].span;
        if matches!(word, "elif" | "elseif") {
            return Some(self.is(head, "else if"));
        }
        match self.tok(0) {
            Tok::LBrace | Tok::Colon if matches!(word, "class" | "interface" | "record") => {
                let d = self.says(head, format!("`{word}` is `struct` in Rivet"));
                let d = if words.contains(&"extends") || words.contains(&"implements") {
                    d.help("a struct has no parent: a `trait` says what several share, `struct Dog: Animal`")
                } else {
                    d.help("its fields and its functions go inside: `struct Dog { name: string }`, and one is made with `Dog(name: \"Rex\")`")
                };
                Some(self.old(d, head, "struct"))
            }
            // `test it_adds {`, a name of words for a text.
            Tok::LBrace if word == "test" && words.len() > 1 => {
                let text = format!("test(\"{}\")", words[1..].join(" ").replace('_', " "));
                let whole = head.to(self.span(-1));
                let d = self
                    .says(whole, "a test's name is a text in Rivet")
                    .help(format!("`{text} {{ ... }}`"));
                Some(self.old(d, whole, text))
            }
            Tok::LBrace if word == "switch" => {
                let d = self
                    .says(head, "`switch` is `match` in Rivet")
                    .help("each arm is `1 => ...`, and `_ => ...` is for the rest");
                Some(self.old(d, head, "match"))
            }
            Tok::LParen if word == "class" && words.len() == 2 => {
                let d = self
                    .says(head, "`class` is `struct` in Rivet")
                    .help("a struct has no parent: a `trait` says what several share, `struct Dog: Animal`");
                Some(self.old(d, head, "struct"))
            }
            Tok::LParen => self.function_words(first, &words),
            Tok::Eq => {
                let name = *words.last()?;
                let whole = head.to(self.span(-1));
                if words.len() != 2 {
                    return None;
                }
                let types = matches!(word, "int" | "number" | "string" | "bool" | "any")
                    || word.starts_with(|c: char| c.is_ascii_uppercase());
                match as_type(word) {
                    Some(ty) if types || ty != word => {
                        let d = self
                            .says(whole, "a name comes before its type in Rivet")
                            .help(format!(
                                "`let {name}: {ty} {}`, or `var` when it changes",
                                self.src(self.span(0).start, self.line_end())
                            ));
                        Some(self.maybe(d, whole, format!("let {name}: {ty}")))
                    }
                    _ => {
                        let d = self.says(
                            head,
                            format!("`{word}` is `let` in Rivet, or `var` for a name that changes"),
                        );
                        Some(self.maybe(d, head, "let"))
                    }
                }
            }
            Tok::LBracket if matches!(word, "del" | "delete") => {
                let end = self.line_end();
                let map = self.name(-1)?;
                let d = self.says(head, format!("`{word}` takes nothing out in Rivet"));
                let key = self
                    .pair(self.i)
                    .filter(|&close| self.tokens[close].span.end == end)
                    .map(|close| self.code(self.i + 1, close));
                Some(match key {
                    // Theirs counts from 0.
                    Some(key) if !key.starts_with(|c: char| c.is_ascii_digit()) => {
                        let new = format!("{map}.remove({key})");
                        let d = d.help(format!("`{new}`"));
                        self.maybe(d, Span { start: head.start, end }, new)
                    }
                    _ => d.help(format!(
                        "`{map}.remove(1)` takes out a list's first item, and a map's key goes in the same way"
                    )),
                })
            }
            Tok::Newline | Tok::RBrace | Tok::Eof => self.words_alone(first, &words),
            _ => None,
        }
    }

    /// `fun go(`, `async function go(`, `int add(`, `constructor(`.
    fn function_words(&self, first: usize, words: &[&str]) -> Option<Diagnostic> {
        let head = self.tokens[first].span;
        let name = *words.last()?;
        if words.len() == 1 {
            // In a struct: `constructor(name: string) { ... }`.
            return Some(
                if matches!(name, "constructor" | "new" | "init" | "__init__") {
                    self.says(head, "a struct is made by its name in Rivet, with each field: `Dog(name: \"Rex\")`")
                    .help("a field may have a default, `age: int = 1`; a function without `self` makes one another way: `fn stray() -> Dog { ... }`")
                } else {
                    let d = self.says(
                        head,
                        format!("a method starts with `fn` in Rivet: `fn {name}(self)`"),
                    );
                    let at = Span {
                        end: head.start,
                        ..head
                    };
                    self.old(d, at, "fn ")
                },
            );
        }
        let before = &words[..words.len() - 1];
        let whole = head.to(self.span(-2));
        let shared = before
            .iter()
            .any(|w| matches!(*w, "export" | "public" | "pub"));
        let text = if shared { "pub fn" } else { "fn" };
        let last = *before.last()?;
        let a_word = matches!(
            last,
            "function" | "func" | "fun" | "def" | "proc" | "sub" | "method" | "async"
        );
        if a_word {
            return Some(self.is(whole, text));
        }
        let ty = as_type(last).unwrap_or_default();
        let d = self
            .says(
                whole,
                "a function starts with `fn` in Rivet, and its type is at its end",
            )
            .help(if last == "void" {
                format!("`fn {name}(...) {{ ... }}`")
            } else {
                format!("`fn {name}(...) -> {ty} {{ ... }}`")
            });
        Some(self.maybe(d, whole, text))
    }

    /// `import math`, `global score`, `local x`, `goto done`.
    fn words_alone(&self, first: usize, words: &[&str]) -> Option<Diagnostic> {
        let whole = self.tokens[first].span.to(self.span(-1));
        let line = |d: Diagnostic| {
            d.fix(Fix::RemoveLine {
                title: "Take the line away".to_string(),
                span: whole,
            })
        };
        Some(match words {
            ["import" | "include" | "using", name, ..] => {
                let d = self.says(whole, "`import` is `use` in Rivet");
                if crate::roblox::api().libraries.iter().any(|l| l.name == *name) {
                    line(d.help(format!("`{name}` is there without a `use`")))
                } else {
                    d.help(format!(
                        "`use {name}.{{one, two}}` takes names from {name}.rivet"
                    ))
                }
            }
            ["from", file, "import", names @ ..] => {
                let d = self.says(whole, "`import` is `use` in Rivet");
                if crate::roblox::api().libraries.iter().any(|l| l.name == *file) {
                    line(d.help(format!("`{file}` is there without a `use`: `{file}.{}`", names.first()?)))
                } else {
                    let text = format!("use {file}.{{{}}}", names.join(", "));
                    self.old(d.help(format!("`{text}`")), whole, text)
                }
            }
            ["global" | "nonlocal", name] => line(
                self.says(
                    whole,
                    format!("a function changes a top-level `var` as it is in Rivet, so `{}` isn't written", words[0]),
                )
                .help(format!("take the line away, and make it with `var {name} = ...` at the top level")),
            ),
            ["local", name] => self
                .says(whole, "`local` is `var` in Rivet for a name whose value comes later")
                .help(format!(
                    "`var {name}: int? = nil`, or make it where its value is known: `let {name} = ...`"
                )),
            ["goto", ..] => self
                .says(whole, "Rivet has no `goto`")
                .help("`continue` goes on with a loop's next round, `break` ends it, and either may name an outer one: `continue outer`"),
            _ => return None,
        })
    }

    /// One word after another where only one can be: `new Dog()`, `throw "no"`.
    fn two_words(&self) -> Option<Diagnostic> {
        if let Some(d) = self.slashes() {
            return Some(d);
        }
        if self.name(-1) == Some("mut") && self.tok(-2) == &Tok::Let {
            return Some(self.is(self.span(-2).to(self.span(-1)), "var"));
        }
        let (word, at) = match self.tok(-1) {
            Tok::Name(w) => (w.as_str(), self.span(-1)),
            // `if a == 1 print(a)`
            _ => return self.no_braces(),
        };
        let string = matches!(self.tok(0), Tok::String(_) | Tok::StrStart(_));
        if string && self.touches(0) && matches!(word, "f" | "r" | "b" | "u" | "rf" | "fr") {
            let d = self
                .says(at, format!("a string has no `{word}` before it in Rivet"))
                .help("every string shows what is in its `{ }`: `\"n is {n}\"`");
            return Some(self.old(d, at, ""));
        }
        let end = self.line_end();
        let rest = self.src(self.span(0).start, end);
        let line = Span {
            start: at.start,
            end,
        };
        Some(match word {
            "new" => {
                let made = self.name(0)?;
                let gap = Span {
                    start: at.start,
                    end: self.span(0).start,
                };
                let d = self.says(at, "nothing has `new` before it in Rivet");
                match made {
                    "Map" | "Array" | "Object" | "Set" | "WeakMap" => d.help(
                        "an empty list is `[]`, a map `[:]` and a set `Set()`, each with its type: `let seen: [string: int] = [:]`",
                    ),
                    _ => self.old(d.help(format!("`{made}(...)`")), gap, ""),
                }
            }
            "throw" | "raise" | "panic" => {
                let d = self.says(
                    at,
                    format!("`{word}` is `error(...)` in Rivet, which stops with its text"),
                );
                match self.tok(0) {
                    Tok::String(_) if self.tok(1) != &Tok::Dot => {
                        let text = format!("error({})", self.code(self.i, self.i + 1));
                        let whole = at.to(self.span(0));
                        self.old(d.help(format!("`{text}`")), whole, text)
                    }
                    _ => d.help("`error(\"no more room\")`; what may go wrong and be mended is given back as a `Result`: `Err(...)`"),
                }
            }
            "unless" => self.is(at, "if not"),
            "typeof" | "type" => self
                .says(at, format!("`{word} x == \"...\"` is `x is T` in Rivet"))
                .help("`found is BasePart`; `found as? BasePart` gives it as one, or `nil`"),
            "lambda" => {
                let colon =
                    (self.i..self.tokens.len()).find(|&j| self.tokens[j].tok == Tok::Colon)?;
                let whole = at.to(self.tokens[colon].span);
                let params = self.code(self.i, colon);
                let d = self.says(
                    whole,
                    "a function value has its names between `| |` in Rivet",
                );
                let body = self.code(colon + 1, self.value_to(colon + 1, true));
                self.old(
                    d.help(format!("`|{params}| {body}`")),
                    whole,
                    format!("|{params}|"),
                )
            }
            "case" if matches!(self.want, "the end of the line" | "`=>`") => {
                let colon =
                    (self.i..self.tokens.len()).find(|&j| self.tokens[j].tok == Tok::Colon)?;
                self.case_arm(at, self.tokens[colon].span.start)
            }
            "from" => return None,
            _ if self.name(0) == Some("from") => return None,
            _ if self.want == "`{`" => return self.no_braces(),
            _ if string && self.want == "the end of the line" => {
                let d = self.says(at, "a call has its values in `( )` in Rivet");
                // `test "it opens" {`, whose block goes after the `( )`.
                if self.tok(1) == &Tok::LBrace {
                    let text = format!("{word}({})", self.code(self.i, self.i + 1));
                    let d = d.help(format!("`{text} {{ ... }}`"));
                    return Some(self.old(d, at.to(self.span(0)), text));
                }
                let text = format!("{word}({rest})");
                self.old(d.help(format!("`{text}`")), line, text)
            }
            _ => return None,
        })
    }

    /// `import { add } from "./math"`, and a comment after `//`.
    fn slashes(&self) -> Option<Diagnostic> {
        let first = self.line();
        if self.name(0) == Some("from")
            && matches!(self.at(first as isize), Tok::Name(w) if w == "import")
        {
            let whole = Span {
                start: self.tokens[first].span.start,
                end: self.line_end(),
            };
            let d = self.says(whole, "`import` is `use` in Rivet");
            let names = self.code(first + 1, self.i);
            let file = match self.tok(1) {
                Tok::String(f) => f.trim_start_matches("./").trim_start_matches("../"),
                _ => return Some(d.help("`use math.{add}` takes `add` from math.rivet")),
            };
            let file = file.replace('/', ".");
            if !names.starts_with('{') || !is_path(&file) {
                return Some(d.help("`use math.{add}` takes `add` from math.rivet"));
            }
            let names = names.trim_matches(['{', '}']).trim();
            let text = format!("use {file}.{{{names}}}");
            return Some(self.old(d.help(format!("`{text}`")), whole, text));
        }
        let slashes = (first..self.i).find(|&j| self.tokens[j].tok == Tok::SlashSlash)?;
        let prose = matches!(self.tok(0), Tok::Name(_)) && matches!(self.tok(-1), Tok::Name(_));
        if !prose || slashes + 1 != self.i - 1 {
            return None;
        }
        let at = self.tokens[slashes].span;
        let d = self.says(at, "a comment starts with `--` in Rivet");
        Some(self.old(d, at, "--"))
    }

    /// `if ready start()`, without its `{ }`.
    fn no_braces(&self) -> Option<Diagnostic> {
        let first = self.statement();
        let word = match self.at(first as isize) {
            Tok::If => "if",
            Tok::While => "while",
            Tok::For => "for",
            _ => return None,
        };
        let value = matches!(
            self.tok(0),
            Tok::Name(_) | Tok::Return | Tok::Break | Tok::Continue
        );
        if self.want != "`{`" || !value {
            return None;
        }
        let end = self.line_end();
        let rest = self.src(self.span(0).start, end);
        let d = self.says(
            self.span(0),
            format!("what `{word}` runs goes in `{{ }}` in Rivet"),
        );
        let text = format!("{{ {rest} }}");
        if rest.contains('{') || rest.contains(" else") || rest.len() > 60 {
            return Some(d.help(format!("`{word} ready {{ start() }}`")));
        }
        let d = d.help(format!("`{} {text}`", self.code(first, self.i)));
        let whole = Span {
            start: self.span(0).start,
            end,
        };
        Some(self.old(d, whole, text))
    }
}

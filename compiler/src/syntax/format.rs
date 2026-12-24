//! `rivet fmt`: Rivet text in its one layout.
//!
//! The line breaks stay where they were written, as gofmt keeps them; the
//! rest is the layout's. Each line is indented four spaces for each bracket
//! open around it, counted from the line where the innermost one opened, and
//! one more for a line that carries on the line above. Spaces between tokens
//! follow fixed rules, runs of blank lines become one, and none is kept at
//! the top of a block or the end of the file. A comment keeps its line; one
//! after code keeps its column while the code still fits before it.
//!
//! Parts stand apart: among the statements of a block or the file, and the
//! members of a struct, an enum or an `impl`, one that takes more than one
//! line has a blank line before and after it, and so does a comment on its
//! own line that follows code. One-line statements stay together as written.
//! A `match`'s arms are left as written.
//!
//! The text is read again afterwards: its tokens must be the same, in the same
//! order, with the same line ends, or nothing is written.

use std::collections::HashSet;

use super::lexer::{Tok, Token, lex};
use super::tree::ExprKind;
use crate::diag::Diagnostic;
use crate::source::Span;

/// The file in its layout, or why it can't be read.
pub fn format(text: &str) -> Result<String, Diagnostic> {
    let tokens = lex(text)?;
    let tree = super::parse(text)?;
    // The `{` of each `match`: its arms are not parts.
    let arms = tree
        .exprs
        .iter()
        .filter_map(|e| match e.kind {
            ExprKind::Match { scrutinee, .. } => {
                let after = tree.exprs[scrutinee as usize].span.end;
                tokens
                    .iter()
                    .position(|t| t.span.start >= after && matches!(t.tok, Tok::LBrace))
            }
            _ => None,
        })
        .collect();
    let out = Layout::new(text, &tokens).run(&arms);
    let again = lex(&out).map_err(|_| broke())?;
    let same =
        tokens.len() == again.len() && tokens.iter().zip(&again).all(|(a, b)| a.tok == b.tok);
    if !same {
        return Err(broke());
    }
    Ok(out)
}

fn broke() -> Diagnostic {
    Diagnostic::new(
        Span::new(0, 0),
        "rivet fmt would change what this file means, so it left it as it was: this is a bug in rivet fmt",
    )
}

/// One open bracket: its token, and the indent of the line it opened on.
#[derive(Clone, Copy)]
struct Open {
    tok: usize,
    indent: usize,
    /// `{` right after `.`, as in `use hero.{Hero, price}`: no spaces inside.
    tight: bool,
}

struct Layout<'a> {
    text: &'a str,
    toks: &'a [Token],
    /// Where each line starts, by byte.
    starts: Vec<usize>,
    out: String,
}

fn is_open(t: &Tok) -> bool {
    matches!(t, Tok::LParen | Tok::LBracket | Tok::LBrace)
}

fn is_close(t: &Tok) -> bool {
    matches!(t, Tok::RParen | Tok::RBracket | Tok::RBrace)
}

/// A token after which `-` subtracts and `.` reads a field: the end of a
/// value.
fn ends_value(t: &Tok) -> bool {
    matches!(
        t,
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
    )
}

/// A token a `(` or `[` right after calls or indexes.
fn callable(t: &Tok) -> bool {
    matches!(
        t,
        Tok::Name(_) | Tok::RParen | Tok::RBracket | Tok::Question | Tok::Bang | Tok::Fn
    )
}

impl<'a> Layout<'a> {
    fn new(text: &'a str, toks: &'a [Token]) -> Layout<'a> {
        let mut starts = vec![0];
        for (i, b) in text.bytes().enumerate() {
            if b == b'\n' {
                starts.push(i + 1);
            }
        }
        Layout {
            text,
            toks,
            starts,
            out: String::new(),
        }
    }

    fn line_of(&self, at: usize) -> usize {
        match self.starts.binary_search(&at) {
            Ok(l) => l,
            Err(l) => l - 1,
        }
    }

    fn src(&self, i: usize) -> &'a str {
        let s = self.toks[i].span;
        &self.text[s.start as usize..s.end as usize]
    }

    /// Whether the source had any space between tokens `i` and `i + 1`.
    fn had_space(&self, i: usize) -> bool {
        self.toks[i].span.end < self.toks[i + 1].span.start
    }

    /// Whether one space goes between tokens `i` and `i + 1` on a line.
    fn space(&self, i: usize, open: &[Open]) -> bool {
        let (a, b) = (&self.toks[i].tok, &self.toks[i + 1].tok);
        if matches!(a, Tok::StrStart(_) | Tok::StrMid(_))
            || matches!(b, Tok::StrMid(_) | Tok::StrEnd(_))
        {
            return false;
        }
        if matches!(a, Tok::Pipe) || matches!(b, Tok::Pipe) {
            return self.had_space(i);
        }
        if matches!(a, Tok::LParen | Tok::LBracket) {
            return false;
        }
        if matches!(a, Tok::LBrace) {
            let tight = open.last().is_some_and(|o| o.tok == i && o.tight);
            return !tight && !matches!(b, Tok::RBrace);
        }
        if matches!(b, Tok::RBrace) {
            let tight = open.last().is_some_and(|o| o.tight);
            return !tight;
        }
        match b {
            Tok::Comma | Tok::RParen | Tok::RBracket | Tok::QDot | Tok::Question => return false,
            Tok::Bang | Tok::Colon | Tok::DotDot | Tok::DotDotDot => return false,
            Tok::Dot => return !ends_value(a),
            // `-(a + b)`: a sign, not a subtraction; `fn +(self, ...)`: an
            // operator's method, named by it.
            Tok::LParen | Tok::LBracket => {
                let op_name = i > 0 && matches!(self.toks[i - 1].tok, Tok::Fn);
                return !callable(a) && !(matches!(a, Tok::Minus) && self.unary(i)) && !op_name;
            }
            _ => {}
        }
        match a {
            Tok::Dot | Tok::QDot | Tok::At | Tok::DotDot => false,
            // `- -a` with no space would start a comment.
            Tok::Minus => !self.unary(i) || matches!(b, Tok::Minus | Tok::MinusEq),
            _ => true,
        }
    }

    /// Whether the `-` at `i` is a sign rather than a subtraction.
    fn unary(&self, i: usize) -> bool {
        i == 0 || !ends_value(&self.toks[i - 1].tok)
    }

    fn run(mut self, arms: &HashSet<usize>) -> String {
        let toks = self.toks;
        let n = toks.len();
        let apart = self.apart(arms);
        let mut open: Vec<Open> = Vec::new();
        // The last token of code written, and the indent of its line.
        let mut prev: Option<usize> = None;
        let mut blank = 0usize;
        let mut i = 0;
        let mut line_end = 0usize; // byte after the last line handled
        // Bytes inside a `"""` string, whose lines are kept as written.
        let raw = self.raw_spans();
        // Each token's line: where it starts, or where the `"""` string it
        // is in or after starts.
        let tline: Vec<usize> = toks
            .iter()
            .map(|t| {
                let at = t.span.start as usize;
                let own = self.line_of(at);
                raw.iter()
                    .find(|r| (r.0 <= at && at < r.1) || (at >= r.1 && self.line_of(r.1) == own))
                    .map_or(own, |r| self.line_of(r.0))
            })
            .collect();
        while i < n && !matches!(toks[i].tok, Tok::Eof) {
            if matches!(toks[i].tok, Tok::Newline) {
                i += 1;
                continue;
            }
            let line = tline[i];
            // A part that stands apart: a blank line before it, or before the
            // comments above it.
            if apart.contains(&i) {
                blank = blank.max(1);
            }
            // Comments and blank lines between the last line and this one.
            for l in self.line_of(line_end.min(self.text.len()))..line {
                if self.starts[l] < line_end {
                    continue;
                }
                let body = self.line_text(l).trim();
                if body.is_empty() {
                    blank += 1;
                } else {
                    // A comment on its own line.
                    let indent = match open.last() {
                        Some(o) => o.indent + 1,
                        None => 0,
                    };
                    self.blank_line(blank, prev, open.last().copied());
                    blank = 0;
                    self.push_indent(indent);
                    self.out.push_str(body);
                    self.out.push('\n');
                    prev = prev.or(Some(usize::MAX));
                }
            }
            // The tokens of this line, with what a `"""` string carries on to.
            let mut j = i;
            while j + 1 < n
                && !matches!(toks[j + 1].tok, Tok::Eof)
                && (matches!(toks[j + 1].tok, Tok::Newline) || tline[j + 1] == line)
            {
                j += 1;
            }
            while matches!(toks[j].tok, Tok::Newline) {
                j -= 1;
            }
            let first = &toks[i].tok;
            if is_close(first) {
                blank = 0;
            }
            // How far in: from the innermost open bracket, or one less for a
            // line that closes it.
            let closes = is_close(first);
            let indent = match (closes, open.last()) {
                (true, Some(o)) => o.indent,
                (false, Some(o)) => o.indent + 1,
                _ => 0,
            } + usize::from(!closes && self.carries_on(i, prev, open.last().copied()));
            self.blank_line(
                if prev.is_none() { 0 } else { blank },
                prev,
                open.last().copied(),
            );
            blank = 0;
            self.push_indent(indent);
            let mut k = i;
            let spans_raw = raw
                .iter()
                .any(|r| r.0 >= toks[i].span.start as usize && r.0 < toks[j].span.end as usize);
            if spans_raw {
                // A line with a `"""` string: kept as written after its indent.
                let from = toks[i].span.start as usize;
                let to = toks[j].span.end as usize;
                self.out.push_str(&self.text[from..to]);
                while k <= j {
                    self.track(k, &mut open, indent);
                    k += 1;
                }
            } else {
                while k <= j {
                    if matches!(toks[k].tok, Tok::Newline) {
                        k += 1;
                        continue;
                    }
                    self.out.push_str(self.src(k));
                    self.track(k, &mut open, indent);
                    let mut next = k + 1;
                    while next <= j && matches!(toks[next].tok, Tok::Newline) {
                        next += 1;
                    }
                    if next <= j && self.space_between(k, next, &open) {
                        self.out.push(' ');
                    }
                    k = next;
                }
            }
            // A comment after the code.
            let end = toks[j].span.end as usize;
            let last_line = self.line_of(end.saturating_sub(1).max(toks[j].span.start as usize));
            let rest_end = self.line_end_byte(last_line);
            let rest = &self.text[end..rest_end];
            if let Some(c) = rest.find("--") {
                let comment = rest[c..].trim_end();
                let col_was = end + c - self.starts[last_line];
                let indent_was =
                    self.line_text(line).len() - self.line_text(line).trim_start().len();
                let here = self.out.len() - self.out.rfind('\n').map_or(0, |p| p + 1);
                let want = (col_was + indent * 4).saturating_sub(indent_was);
                let pad = if want > here { want - here } else { 1 };
                for _ in 0..pad {
                    self.out.push(' ');
                }
                self.out.push_str(comment);
            }
            self.out.push('\n');
            line_end = rest_end;
            prev = Some(j);
            i = j + 1;
        }
        // Comments after the last code.
        let from = self.line_of(line_end.min(self.text.len()));
        for l in from..self.starts.len() {
            if self.starts[l] < line_end {
                continue;
            }
            let body = self.line_text(l).trim();
            if body.is_empty() {
                blank += 1;
            } else {
                self.blank_line(blank, prev, None);
                blank = 0;
                self.out.push_str(body);
                self.out.push('\n');
                prev = Some(usize::MAX);
            }
        }
        self.out
    }

    /// The first token of each part that has a blank line before it: a
    /// statement or member that takes more than one line, or follows one, or
    /// has a comment of its own above it, and is not the first in its block.
    fn apart(&self, arms: &HashSet<usize>) -> HashSet<usize> {
        struct Frame {
            /// A block of parts: the file, or a `{ }` other than a `match`'s
            /// or a `use`'s.
            parts: bool,
            /// The last line of the part before, and whether it took more than one.
            last: Option<(usize, bool)>,
            /// The last token of the part being read.
            until: Option<usize>,
        }
        let toks = self.toks;
        let line = |k: usize| self.line_of(toks[k].span.start as usize);
        let end_line = |k: usize| {
            let s = toks[k].span;
            self.line_of((s.end as usize).saturating_sub(1).max(s.start as usize))
        };
        let mut out = HashSet::new();
        let mut frames = vec![Frame {
            parts: true,
            last: None,
            until: None,
        }];
        let mut at_start = true;
        for k in 0..toks.len() {
            let t = &toks[k].tok;
            if matches!(t, Tok::Eof) {
                break;
            }
            if matches!(t, Tok::Newline) {
                at_start = true;
                continue;
            }
            let frame = frames.last_mut().unwrap();
            if at_start
                && frame.parts
                && frame.until.is_none_or(|u| k > u)
                && !is_close(t)
                && !matches!(t, Tok::Else)
            {
                let last = self.part_end(k);
                let multi = end_line(last) > line(k);
                if let Some((before, was_multi)) = frame.last {
                    let commented = (before + 1..line(k))
                        .any(|l| self.line_text(l).trim_start().starts_with("--"));
                    if was_multi || multi || commented {
                        out.insert(k);
                    }
                }
                frame.last = Some((end_line(last), multi));
                frame.until = Some(last);
            }
            at_start = false;
            if is_open(t) {
                let tight =
                    matches!(t, Tok::LBrace) && k > 0 && matches!(toks[k - 1].tok, Tok::Dot);
                frames.push(Frame {
                    parts: matches!(t, Tok::LBrace) && !tight && !arms.contains(&k),
                    last: None,
                    until: None,
                });
                at_start = true;
            } else if is_close(t) && frames.len() > 1 {
                frames.pop();
            }
        }
        out
    }

    /// The last token of the part that starts at token `k`: up to the end of
    /// its statement, through the blocks it opens, and past the attributes
    /// above a declaration.
    fn part_end(&self, k: usize) -> usize {
        let toks = self.toks;
        let mut depth = 0usize;
        let mut last = k;
        let mut attrs = matches!(toks[k].tok, Tok::At);
        let mut j = k;
        while j < toks.len() {
            let t = &toks[j].tok;
            match t {
                Tok::Eof => break,
                Tok::Newline if depth == 0 => {
                    let next = toks.get(j + 1).map(|t| &t.tok);
                    if attrs && matches!(next, Some(Tok::At)) {
                        // another attribute
                    } else if attrs {
                        attrs = false;
                    } else {
                        break;
                    }
                }
                Tok::Newline => {}
                _ if is_open(t) => depth += 1,
                _ if is_close(t) => {
                    if depth == 0 {
                        break;
                    }
                    depth -= 1;
                }
                _ => {}
            }
            if !matches!(t, Tok::Newline) {
                last = j;
            }
            j += 1;
        }
        last
    }

    /// Whether a space goes between tokens `a` and `b`, with only line ends
    /// between them.
    fn space_between(&self, a: usize, b: usize, open: &[Open]) -> bool {
        if b == a + 1 {
            self.space(a, open)
        } else {
            // A line end the lexer kept inside a line can't happen; keep one.
            true
        }
    }

    /// Opens and closes brackets as token `k` goes by.
    fn track(&self, k: usize, open: &mut Vec<Open>, indent: usize) {
        let t = &self.toks[k].tok;
        if is_open(t) {
            let tight =
                matches!(t, Tok::LBrace) && k > 0 && matches!(self.toks[k - 1].tok, Tok::Dot);
            open.push(Open {
                tok: k,
                indent,
                tight,
            });
        } else if is_close(t) {
            open.pop();
        }
    }

    /// Whether the line starting at token `i` carries on the line before.
    fn carries_on(&self, i: usize, prev: Option<usize>, open: Option<Open>) -> bool {
        let Some(p) = prev.filter(|&p| p != usize::MAX) else {
            return false;
        };
        let first = &self.toks[i].tok;
        let last = &self.toks[p].tok;
        if matches!(first, Tok::Else) {
            return false;
        }
        match open.map(|o| &self.toks[o.tok].tok) {
            None | Some(Tok::LBrace) => {
                // Lines count here: the line carries on when the lexer saw no
                // end of a statement between them.
                let ended = (p + 1..i).any(|k| matches!(self.toks[k].tok, Tok::Newline));
                // Fields, cases or names with a comma after each are a list.
                let listed = open.is_some() && matches!(last, Tok::Comma);
                !ended && !listed && !matches!(last, Tok::LBrace)
            }
            Some(_) => {
                let opened_here = open.is_some_and(|o| o.tok == p);
                !opened_here && !matches!(last, Tok::Comma)
            }
        }
    }

    /// One blank line where the text had any, but none at the top of a
    /// block or before its end.
    fn blank_line(&mut self, blank: usize, prev: Option<usize>, _open: Option<Open>) {
        if blank == 0 || prev.is_none() {
            return;
        }
        if let Some(p) = prev
            && p != usize::MAX
            && is_open(&self.toks[p].tok)
        {
            return;
        }
        self.out.push('\n');
    }

    fn push_indent(&mut self, indent: usize) {
        for _ in 0..indent {
            self.out.push_str("    ");
        }
    }

    fn line_end_byte(&self, l: usize) -> usize {
        match self.starts.get(l + 1) {
            Some(&s) => s - 1,
            None => self.text.len(),
        }
    }

    fn line_text(&self, l: usize) -> &'a str {
        let end = self.line_end_byte(l);
        self.text[self.starts[l]..end].trim_end_matches('\r')
    }

    /// The bytes of each `"""` string, from its first piece to its last.
    fn raw_spans(&self) -> Vec<(usize, usize)> {
        let mut out = Vec::new();
        let mut depth: Vec<usize> = Vec::new();
        for (k, t) in self.toks.iter().enumerate() {
            let triple = self.src(k).starts_with("\"\"\"");
            match &t.tok {
                Tok::String(_) if triple => {
                    out.push((t.span.start as usize, t.span.end as usize));
                }
                Tok::StrStart(_) => depth.push(if triple {
                    t.span.start as usize
                } else {
                    usize::MAX
                }),
                Tok::StrEnd(_) => {
                    if let Some(s) = depth.pop()
                        && s != usize::MAX
                    {
                        out.push((s, t.span.end as usize));
                    }
                }
                _ => {}
            }
        }
        out
    }
}

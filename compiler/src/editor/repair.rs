//! Half-written code, read as far as it goes. The parser stops at its first
//! mistake; the editor has to go on, since code is broken most of the time it
//! is being typed. A broken file is taken a declaration at a time, and in one
//! that doesn't parse, the fewest lines that make it parse are blanked: each
//! byte a space, so every other byte stays where it was. The checker then
//! reads the rest as it always does.

use std::collections::HashSet;

use crate::diag::Diagnostic;
use crate::source::Span;
use crate::syntax::lexer::{Tok, lex_partial};

/// A file's text with what doesn't parse blanked.
#[derive(Default, Clone)]
pub struct Repaired {
    pub text: String,
    /// Each mistake, one for each stretch blanked.
    pub diags: Vec<Diagnostic>,
    /// What was blanked.
    pub blanked: Vec<Span>,
    /// Each declaration something was blanked in, whole.
    pub decls: Vec<Span>,
    /// Those whose `{` and `}` didn't match, where nothing says which lines
    /// were in which block.
    pub shaky: Vec<Span>,
    /// Those where a line that names something went.
    pub unnamed: Vec<Span>,
    /// Every name in what was blanked: the checker can't know them.
    pub names: HashSet<String>,
}

/// How one part (file) of a program was repaired: the part, its text as it
/// was written, and the repair.
pub type InPart = (usize, String, Repaired);

impl Repaired {
    /// This and what `other`, a repair of its text, blanked besides.
    pub fn add(&mut self, other: Repaired) {
        self.text = other.text;
        self.diags.extend(other.diags);
        self.blanked.extend(other.blanked);
        self.decls.extend(other.decls);
        self.shaky.extend(other.shaky);
        self.unnamed.extend(other.unnamed);
        self.names.extend(other.names);
    }
}

/// The most mistakes looked for in one declaration.
const MOST: usize = 6;

/// Reads a file that doesn't parse. `None` when it does, or when nothing
/// helps.
pub fn repair(text: &str) -> Option<Repaired> {
    let whole = crate::syntax::parse(text).err()?;
    let mut out = Repaired {
        text: text.to_string(),
        ..Repaired::default()
    };
    for (from, to) in declarations(text) {
        let Err(first) = crate::syntax::parse(&text[from..to]) else {
            continue;
        };
        out.decls.push(Span::new(from, to));
        let part = &text[from..to];
        let (new, diags, blanked) = declaration(part, first);
        out.text.replace_range(from..to, &new);
        let astray = |d: &Diagnostic| d.message == "this `}` closes nothing";
        let mut diags = diags;
        if diags
            .iter()
            .any(|d| astray(d) || d.message == "this `{` is never closed")
        {
            out.shaky.push(Span::new(from, to));
        }
        // The line that should have opened its block says so itself.
        if !diags.iter().all(astray) {
            diags.retain(|d| !astray(d));
        }
        out.diags.extend(
            diags
                .into_iter()
                .map(|d| moved(at_opener(part, d), from as u32)),
        );
        for b in blanked {
            let b = Span::new(from + b.start as usize, from + b.end as usize);
            for t in lex_partial(&text[b.start as usize..b.end as usize]) {
                match t.tok {
                    Tok::Name(n) => {
                        out.names.insert(n);
                    }
                    Tok::Let | Tok::Var | Tok::For | Tok::Pipe | Tok::FatArrow => {
                        out.unnamed.push(Span::new(from, to));
                    }
                    _ => {}
                }
            }
            out.blanked.push(b);
        }
    }
    if out.blanked.is_empty() || crate::syntax::parse(&out.text).is_err() {
        return None;
    }
    only_the_name(text, &mut out.diags);
    // Mistakes are told as the parser tells them, from the whole file.
    if out.diags.is_empty() {
        out.diags.push(whole);
    }
    Some(out)
}

/// `var on = 0` names a value with a word of Rivet's own, and each line that
/// reads it then is a mistake too, `on += 1`, `{on}`: only the names are
/// told. A mistake with a message of its own about the word is still told.
fn only_the_name(text: &str, diags: &mut Vec<Diagnostic>) {
    let names = |d: &Diagnostic| d.message.contains("` is a word of Rivet's own, so nothing");
    let at = |s: Span| text.get(s.start as usize..s.end as usize).unwrap_or("");
    let words: HashSet<&str> = diags
        .iter()
        .filter(|d| names(d))
        .map(|d| at(d.span))
        .collect();
    let reads = |d: &Diagnostic| {
        d.message.starts_with("expected ") || d.message.contains("` starts a line of its own")
    };
    diags.retain(|d| {
        if !reads(d) {
            return true;
        }
        let before = text[..d.span.start as usize].trim_end();
        let last = before
            .rfind(|c: char| !c.is_ascii_alphanumeric() && c != '_')
            .map_or(before, |i| &before[i + 1..]);
        !(words.contains(at(d.span)) || words.contains(last))
    });
}

/// A file with one stretch blanked, as for a `use` of a file that isn't there.
pub fn without(text: &str, span: Span, d: Diagnostic) -> Repaired {
    let (from, to) = lines_of(text, span.start as usize, span.end as usize);
    let names = lex_partial(&text[from..to])
        .into_iter()
        .filter_map(|t| match t.tok {
            Tok::Name(n) => Some(n),
            _ => None,
        })
        .collect();
    let blanked = Span::new(from, to);
    Repaired {
        text: blank(text, from, to),
        diags: vec![d],
        blanked: vec![blanked],
        decls: vec![blanked],
        shaky: Vec::new(),
        unnamed: Vec::new(),
        names,
    }
}

/// A bracket left open is told where it opens, which is where the person is
/// or was, not at the bracket that came in its place. For a `{`, that is the
/// block whose `}` isn't under the line that opened it.
fn at_opener(text: &str, d: Diagnostic) -> Diagnostic {
    let at = |at: usize, open: &str| {
        Diagnostic::new(
            Span::new(at, at + open.len()),
            format!("this `{open}` is never closed"),
        )
    };
    if d.message == "this `{` is never closed" {
        return unmatched(text).map_or(d, |i| at(i, "{"));
    }
    let found = (|| {
        let (before, after) = d.message.split_once(" at byte ")?;
        let open = before.rsplit('`').nth(1)?;
        let i: usize = after.split(' ').next()?.parse().ok()?;
        Some((open.to_string(), i))
    })();
    found.map_or(d, |(open, i)| at(i, &open))
}

/// The first `{` whose `}` starts a line that isn't as far in as the line the
/// `{` is on.
fn unmatched(text: &str) -> Option<usize> {
    let deep = |at: usize| {
        let line = &text[text[..at].rfind('\n').map_or(0, |i| i + 1)..];
        line.len() - line.trim_start_matches(' ').len()
    };
    let mut open: Vec<usize> = Vec::new();
    for t in lex_partial(text) {
        let i = t.span.start as usize;
        match t.tok {
            Tok::LBrace => open.push(i),
            Tok::RBrace => {
                let from = open.pop()?;
                let first = text[..i].rfind('\n').map_or(0, |i| i + 1) + deep(i) == i;
                if first && deep(from) != deep(i) {
                    return Some(from);
                }
            }
            _ => {}
        }
    }
    open.pop()
}

/// A mistake of a piece of text, where the piece is in the whole.
pub fn moved(d: Diagnostic, by: u32) -> Diagnostic {
    let to = |s: Span| Span {
        start: s.start + by,
        end: s.end + by,
    };
    d.moved(to)
}

/// Each declaration of a file, from its first byte to the next one's. One
/// starts at a line with no space before it, as `rivet fmt` lays files out,
/// that isn't the end of the one before.
fn declarations(text: &str) -> Vec<(usize, usize)> {
    let mut starts = vec![0];
    // Whether the last start is still only comments and `@` words.
    let mut waiting = true;
    let mut at = 0;
    for line in text.split_inclusive('\n') {
        let head = line.as_bytes().first().copied().unwrap_or(b' ');
        let opens = head.is_ascii_alphabetic() || head == b'_' || head == b'@';
        if opens {
            if !waiting {
                starts.push(at);
            }
            waiting = head == b'@';
        }
        at += line.len();
    }
    starts.push(text.len());
    starts.windows(2).map(|w| (w[0], w[1])).collect()
}

/// Where the declaration a byte is in starts.
pub fn declared_at(text: &str, at: usize) -> usize {
    declarations(text)
        .iter()
        .rev()
        .find(|d| d.0 <= at)
        .map_or(0, |d| d.0)
}

/// Where the declaration after the one a byte is in starts.
pub fn next_after(text: &str, at: usize) -> usize {
    declarations(text)
        .iter()
        .find(|d| d.0 > at)
        .map_or(text.len(), |d| d.0)
}

/// A stretch blanked, from and to; whether every bracket then closes, with
/// how far the declaration then reads; and the mistake it stops at.
type Try = (usize, usize, (bool, usize), Option<Diagnostic>);

/// One declaration that doesn't parse: its text with the fewest lines blanked
/// that make it parse, each mistake found on the way, and what was blanked.
fn declaration(text: &str, first: Diagnostic) -> (String, Vec<Diagnostic>, Vec<Span>) {
    let mut now = text.to_string();
    let mut error = first.clone();
    let mut diags = vec![first.clone()];
    let mut blanked: Vec<Span> = Vec::new();
    for _ in 0..MOST {
        let at = (error.span.start as usize).min(text.len());
        let opener = at_opener(&now, error.clone()).span.start as usize;
        let lexed = crate::syntax::lexer::lex(&now).is_ok();
        // A `match` arm keeps its block when only its cases can't be read:
        // blanked, the lines of the block would each seem an arm. An `on`
        // among values goes with its block, for the same reason.
        if let Some((tried, gone)) = any_arm(&now, at).or_else(|| on_block(&now, &error)) {
            let next = crate::syntax::parse(&tried).err();
            if next.as_ref().is_none_or(|d| d.span.start > gone.end) {
                now = tried;
                blanked.push(gone);
                match next {
                    None => return (now, diags, blanked),
                    Some(d) => {
                        diags.push(d.clone());
                        error = d;
                        continue;
                    }
                }
            }
        }
        // The stretch after which the declaration parses, else one that
        // leaves every bracket closed, else the one that gets furthest.
        let mut best: Option<Try> = None;
        let mut tries = stretches(&now, opener.min(text.len()));
        if opener != at {
            tries.extend(stretches(&now, at));
            tries.sort_by_key(|s| now[s.0..s.1].lines().count());
        }
        for (from, to) in tries {
            let tried = blank(&now, from, to);
            match crate::syntax::parse(&tried) {
                Ok(_) => {
                    // Two lines gone, each for its own mistake, are better
                    // than a block that holds both.
                    let long = |a: usize, b: usize| now[a..b].lines().count();
                    if best
                        .as_ref()
                        .is_none_or(|b| long(from, to) <= long(b.0, b.1).max(2))
                    {
                        best = Some((from, to, (true, usize::MAX), None));
                    }
                    break;
                }
                Err(d) => {
                    let far = d.span.start as usize;
                    let closed = crate::syntax::lexer::lex(&tried).is_ok();
                    let better = far > to.max(at) || (closed && !lexed);
                    if better && best.as_ref().is_none_or(|b| (closed, far) > b.2) {
                        best = Some((from, to, (closed, far), Some(d)));
                    }
                }
            }
        }
        let Some((from, to, _, next)) = best else {
            break;
        };
        now = blank(&now, from, to);
        blanked.push(Span::new(from, to));
        match next {
            None => return (now, diags, blanked),
            Some(d) => {
                diags.push(d.clone());
                error = d;
            }
        }
    }
    // Only its head, when that much reads, so its name is still known.
    if let Some((from, to)) = body(text) {
        let tried = blank(text, from, to);
        if crate::syntax::parse(&tried).is_ok() {
            return (tried, vec![first], vec![Span::new(from, to)]);
        }
    }
    (
        blank(text, 0, text.len()),
        vec![first],
        vec![Span::new(0, text.len())],
    )
}

/// The `match` arm a byte is in, `Red, Blue => {`, with `_` for its cases,
/// and where they were.
fn any_arm(text: &str, at: usize) -> Option<(String, Span)> {
    let from = text[..at].rfind('\n').map_or(0, |i| i + 1);
    let line = text[from..].lines().next()?;
    let arrow = line.trim_end().strip_suffix('{')?.trim_end();
    let to = from + arrow.strip_suffix("=>")?.trim_end().len();
    let from = from + line.len() - line.trim_start().len();
    if at > to || from >= to {
        return None;
    }
    let mut out = blank(text, from, to);
    out.replace_range(from..from + 1, "_");
    Some((out, Span::new(from, to)))
}

/// The text without an `on Activated { ... }` written among a call's values,
/// and where it was.
fn on_block(text: &str, error: &Diagnostic) -> Option<(String, Span)> {
    if !error.message.starts_with("`on` starts a line of its own") {
        return None;
    }
    let from = error.span.start as usize;
    let mut open = 0;
    for t in lex_partial(&text[from..]) {
        match t.tok {
            Tok::LBrace => open += 1,
            Tok::RBrace => {
                open -= 1;
                if open == 0 {
                    let to = from + t.span.end as usize;
                    return Some((blank(text, from, to), Span::new(from, to)));
                }
            }
            _ => {}
        }
    }
    None
}

/// Between a declaration's first `{` that ends a line and its last `}`.
fn body(text: &str) -> Option<(usize, usize)> {
    let mut at = 0;
    for line in text.split_inclusive('\n') {
        at += line.len();
        if line.trim_end().ends_with('{') {
            let close = text.rfind("\n}")? + 1;
            return (at <= close).then_some((at, close));
        }
    }
    None
}

/// The stretches of lines to try without, smallest first: the line the
/// mistake is on, the one before it, both, and then each block round them.
fn stretches(text: &str, at: usize) -> Vec<(usize, usize)> {
    let mut lines: Vec<(usize, usize)> = Vec::new();
    let mut from = 0;
    for line in text.split_inclusive('\n') {
        lines.push((from, from + line.trim_end_matches(['\n', '\r']).len()));
        from += line.len();
    }
    if lines.is_empty() {
        return Vec::new();
    }
    let bare = |i: usize| text[lines[i].0..lines[i].1].trim().is_empty();
    let deep = |i: usize| {
        let l = &text[lines[i].0..lines[i].1];
        l.len() - l.trim_start().len()
    };
    let closes = |i: usize| {
        text[lines[i].0..lines[i].1]
            .trim_start()
            .starts_with(['}', ')', ']'])
    };
    let here = lines
        .iter()
        .rposition(|l| l.0 <= at)
        .unwrap_or(0)
        .min(lines.len() - 1);
    let mut out: Vec<(usize, usize)> = Vec::new();
    let mut add = |a: usize, b: usize| {
        let s = (lines[a].0, lines[b].1);
        if s.0 < s.1 && !out.contains(&s) && !text[s.0..s.1].trim().is_empty() {
            out.push(s);
        }
    };
    let before = (0..here).rev().find(|&i| !bare(i));
    // The mistake is told where the parser stopped, which is often the line
    // after the one half written.
    let starts = text[lines[here].0..at.min(lines[here].1).max(lines[here].0)]
        .trim()
        .is_empty();
    match before {
        Some(b) if starts => {
            add(b, b);
            add(here, here);
        }
        _ => {
            add(here, here);
            if let Some(b) = before {
                add(b, b);
            }
        }
    }
    if let Some(b) = before {
        add(b, here);
    }
    // What a line opens, to where it closes: from the line, or one above it,
    // to the next line no deeper.
    let mut top = here;
    let mut least = usize::MAX;
    loop {
        if !bare(top) && deep(top) < least {
            least = deep(top);
            let end = (top + 1..lines.len())
                .find(|&i| !bare(i) && deep(i) <= least)
                .map_or(lines.len() - 1, |i| if closes(i) { i } else { i - 1 });
            if end >= here {
                add(top, end);
                // Its inside alone, with the lines that hold it kept.
                if closes(end) && end > top + 1 && end > here {
                    add(top + 1, end - 1);
                }
            }
        }
        if top == 0 || least == 0 {
            break;
        }
        top -= 1;
    }
    out
}

/// The whole lines a stretch is on.
fn lines_of(text: &str, from: usize, to: usize) -> (usize, usize) {
    let start = text[..from].rfind('\n').map_or(0, |i| i + 1);
    let end = text[to..].find('\n').map_or(text.len(), |i| to + i);
    (start, end)
}

/// The text with a stretch as spaces, its line ends kept.
fn blank(text: &str, from: usize, to: usize) -> String {
    let mut out = String::with_capacity(text.len());
    out.push_str(&text[..from]);
    out.extend(text.as_bytes()[from..to].iter().map(|&b| {
        if b == b'\n' || b == b'\r' {
            b as char
        } else {
            ' '
        }
    }));
    out.push_str(&text[to..]);
    out
}

/// Whether the checker's mistake may only come from what was blanked: it
/// names something that was in there, or it says a function whose lines were
/// blanked gives no value.
pub fn doubtful(d: &Diagnostic, names: &HashSet<String>, in_broken: bool) -> bool {
    // Every `name` the message or its help quotes.
    let quoted = |s: &str| {
        s.split('`').skip(1).step_by(2).any(|q| {
            q.split(|c: char| !c.is_alphanumeric() && c != '_')
                .any(|w| {
                    // A name may be half typed.
                    names.contains(w) || names.iter().any(|n| n.len() > 1 && w.starts_with(n))
                })
        })
    };
    // What a block gives, once its last line is gone.
    let gives = [
        "gives no value",
        "is not used",
        "needs an `else`",
        "branches give",
        "the top level",
    ];
    // The line that waits may be the one that is gone.
    let waits = d.message.contains("this one never does");
    waits || quoted(&d.message) || (in_broken && gives.iter().any(|g| d.message.contains(g)))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn reads(text: &str) -> Repaired {
        let r = repair(text).expect("it is repaired");
        assert_eq!(r.text.len(), text.len());
        crate::syntax::parse(&r.text).unwrap();
        r
    }

    #[test]
    fn a_broken_line_goes_alone() {
        let r = reads("fn f() {\n    let a = 1\n    let b = (a +\n    print(a)\n}\n\nfn g() {}\n");
        assert_eq!(r.diags.len(), 1);
        assert!(r.text.contains("let a = 1") && r.text.contains("print(a)"));
        assert!(!r.text.contains("let b"));
        assert!(r.names.contains("b"));
    }

    #[test]
    fn two_mistakes_are_both_told() {
        let r = reads(
            "fn f() {\n    let a = = 1\n    print(2)\n}\n\nfn g() {\n    print(3))\n    print(4)\n}\n",
        );
        assert_eq!(r.diags.len(), 2);
        assert!(r.text.contains("print(2)") && r.text.contains("print(4)"));
        let r = reads("fn f() {\n    let a = = 1\n    print(2)\n    print(3))\n    print(4)\n}\n");
        assert_eq!(r.diags.len(), 2);
        assert!(r.text.contains("print(2)") && r.text.contains("print(4)"));
    }

    #[test]
    fn an_open_bracket_is_told_where_it_opens() {
        let t = "fn f() {\n    if a {\n        print(1)\n}\n";
        let d = &reads(t).diags[0];
        assert_eq!(d.message, "this `{` is never closed");
        assert_eq!(d.span.start as usize, t.find("a {").unwrap() + 2);
        let t = "fn f() {\n    print(max(1, 2)\n}\n";
        let d = &reads(t).diags[0];
        assert_eq!(d.message, "this `(` is never closed");
        assert_eq!(d.span.start as usize, t.find("(max").unwrap());
    }

    #[test]
    fn a_block_left_open_keeps_the_next_declaration() {
        let r = reads("fn f() {\n    if a {\n        print(1)\n}\n\nfn g() {\n    print(2)\n}\n");
        assert!(r.text.contains("fn g() {\n    print(2)\n}"));
        assert!(r.text.contains("fn f()"));
    }
}

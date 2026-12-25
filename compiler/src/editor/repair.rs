//! Half-written code, read as far as it goes. The parser stops at its first
//! mistake; the editor has to go on, since code is broken most of the time it
//! is being typed. A broken file is taken a declaration at a time, and in one
//! that doesn't parse, the fewest lines that make it parse are blanked: each
//! byte a space, so every other byte stays where it was. The checker then
//! reads the rest as it always does. Where what was meant is plain, a bracket
//! or a comma left out, or a word of Rivet's own as a name, the lines are read
//! so instead (`mend.rs`), and nothing goes.

use std::collections::HashSet;

use crate::diag::{Diagnostic, Fix};
use crate::source::Span;
use crate::syntax::habits::{BLOCK, TRY_BLOCK, long_comments};
use crate::syntax::lexer::{Tok, ends_line, lex_mended, lex_partial};
use crate::syntax::parse_mended;
use crate::syntax::parser::{OWN_WORD, OWN_WORD_READ, own_word};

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
    /// The lines read as they were meant, where that is a guess.
    pub guesses: Vec<Span>,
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
        self.guesses.extend(other.guesses);
    }
}

/// The most mistakes looked for in one declaration.
const MOST: usize = 6;

/// Reads a file that doesn't parse. `None` when it does, or when nothing
/// helps. The text it gives reads with `parse_mended`, and ends with a line's
/// end, also where the file's own text doesn't.
pub fn repair(text: &str) -> Option<Repaired> {
    let whole = crate::syntax::parse(text).err()?;
    let ended = format!("{}\n", text.strip_suffix('\n').unwrap_or(text));
    // A comment of several lines would be told once for each of them.
    let comments = long_comments(&ended);
    let read = comments.iter().fold(ended, |text, (at, _)| {
        blank(&text, at.start as usize, at.end as usize)
    });
    let text = read.as_str();
    let mut mended = !comments.is_empty();
    let mut out = Repaired {
        text: text.to_string(),
        diags: comments.into_iter().map(|c| c.1).collect(),
        ..Repaired::default()
    };
    // The words of Rivet's own this file uses as names.
    let mut words = given_words(text);
    for (from, to) in declarations(text) {
        let Err(first) = crate::syntax::parse(&text[from..to]) else {
            continue;
        };
        out.decls.push(Span::new(from, to));
        let part = &text[from..to];
        let d = declaration(part, first, &mut words);
        mended |= d.mended;
        out.text.replace_range(from..to, &d.text);
        let astray = |d: &Diagnostic| d.message == "this `}` closes nothing";
        let mut diags = d.diags;
        if !d.blanked.is_empty()
            && diags
                .iter()
                .any(|d| astray(d) || d.message == "this `{` is never closed")
        {
            out.shaky.push(Span::new(from, to));
        }
        // The line that should have opened its block says so itself.
        if !diags.iter().all(astray) {
            diags.retain(|d| !astray(d));
        }
        out.diags
            .extend(diags.into_iter().map(|d| moved(d, from as u32)));
        for g in d.guesses {
            out.guesses
                .push(Span::new(from + g.start as usize, from + g.end as usize));
        }
        for b in d.blanked {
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
    if (out.blanked.is_empty() && !mended) || parse_mended(&out.text).is_err() {
        return None;
    }
    only_the_name(&mut out.diags);
    let mut told = HashSet::new();
    out.diags
        .retain(|d| told.insert((d.span.start, d.message.clone())));
    // Mistakes are told as the parser tells them, from the whole file.
    if out.diags.is_empty() {
        out.diags.push(whole);
    }
    Some(out)
}

/// The words of Rivet's own a file names a function or a value with, which a
/// line above may read.
fn given_words(text: &str) -> HashSet<&'static str> {
    let toks = lex_partial(text);
    let names = |t: &[crate::syntax::lexer::Token]| {
        let gives = matches!(t[0].tok, Tok::Let | Tok::Var | Tok::Fn);
        let named = matches!(t[2].tok, Tok::Eq | Tok::Colon | Tok::LParen);
        (gives && named).then(|| own_word(&t[1].tok)).flatten()
    };
    toks.windows(3).filter_map(names).collect()
}

/// `var on = 0` names a value with a word of Rivet's own, and a place that
/// reads it says so too, `Lamp(on: true)`: only the names given are told, and
/// of a word nothing in the game names, the first place that reads it.
pub fn only_the_name(diags: &mut Vec<Diagnostic>) {
    let word = |d: &Diagnostic, says: &str| {
        let word = d.message.strip_suffix(says)?.trim_end();
        Some(word.to_string())
    };
    let mut told: HashSet<String> = diags.iter().filter_map(|d| word(d, OWN_WORD)).collect();
    diags.retain(|d| word(d, OWN_WORD_READ).is_none_or(|w| told.insert(w)));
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
        guesses: Vec::new(),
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
pub fn unmatched(text: &str) -> Option<usize> {
    let start = |at: usize| {
        let ends = text.as_bytes()[..at].iter().rposition(|&b| ends_line(b));
        ends.map_or(0, |i| i + 1)
    };
    let deep = |at: usize| {
        let line = &text[start(at)..];
        line.len() - line.trim_start_matches(' ').len()
    };
    let mut open: Vec<usize> = Vec::new();
    for t in lex_partial(text) {
        let i = t.span.start as usize;
        match t.tok {
            Tok::LBrace => open.push(i),
            Tok::RBrace => {
                let from = open.pop()?;
                let first = start(i) + deep(i) == i;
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
        // The words that go on with a block of another language.
        let word = line.split(|c: char| !c.is_ascii_alphanumeric()).next();
        let goes_on = matches!(
            word,
            Some("end" | "else" | "elseif" | "elif" | "until" | "except" | "finally")
        );
        let opens = (head.is_ascii_alphabetic() || head == b'_' || head == b'@') && !goes_on;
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

/// One declaration that doesn't parse, made to.
struct Read {
    text: String,
    /// Each mistake found on the way.
    diags: Vec<Diagnostic>,
    blanked: Vec<Span>,
    guesses: Vec<Span>,
    /// Whether anything was read as it was meant.
    mended: bool,
}

/// One declaration that doesn't parse: read as it was meant where that is
/// plain, and else with the fewest lines blanked that make it parse.
fn declaration(text: &str, first: Diagnostic, words: &mut HashSet<&'static str>) -> Read {
    let mut out = Read {
        text: text.to_string(),
        diags: Vec::new(),
        blanked: Vec::new(),
        guesses: Vec::new(),
        mended: false,
    };
    let mut error = first.clone();
    let mut left = MOST;
    // Each round reads one place more; a name may be read in many.
    for _ in 0..400 {
        if let Some(m) = super::mend::mend(&out.text, &error, words) {
            out.text = m.text;
            out.diags.extend(m.told);
            out.guesses.extend(m.guess);
            out.mended = true;
            match m.next {
                None => return out,
                Some(d) => error = d,
            }
            continue;
        }
        out.diags.push(at_opener(&out.text, error.clone()));
        left -= 1;
        let Some((text, gone, next)) = blanked(&out.text, &error) else {
            break;
        };
        out.text = text;
        out.blanked.push(gone);
        match next {
            None => return out,
            Some(d) if left == 0 => {
                out.diags.push(at_opener(&out.text, d));
                break;
            }
            Some(d) => error = d,
        }
    }
    // Only its head, when that much reads, so its name is still known.
    let stretch = body(text)
        .filter(|&(from, to)| crate::syntax::parse(&blank(text, from, to)).is_ok())
        .unwrap_or((0, text.len()));
    Read {
        text: blank(text, stretch.0, stretch.1),
        diags: vec![out.diags.into_iter().next().unwrap_or(first)],
        blanked: vec![Span::new(stretch.0, stretch.1)],
        guesses: Vec::new(),
        mended: false,
    }
}

/// The text without the lines of the mistake it stops at, where they were,
/// and the mistake it stops at then.
fn blanked(now: &str, error: &Diagnostic) -> Option<(String, Span, Option<Diagnostic>)> {
    let at = (error.span.start as usize).min(now.len());
    // A form of another language over several lines goes whole.
    if let Some(Fix::Replace { span, .. }) = error.fixes().first()
        && now[span.start as usize..span.end as usize].contains('\n')
        && !error.message.starts_with(BLOCK)
    {
        let (from, to) = lines_of(now, span.start as usize, span.end as usize);
        let tried = blank(now, from, to);
        let next = parse_mended(&tried).err();
        if next.as_ref().is_none_or(|d| d.span.start as usize > to) {
            return Some((tried, Span::new(from, to), next));
        }
    }
    // `try { ... } catch { ... }` goes with every block it has.
    if error.message.starts_with(TRY_BLOCK) {
        let (from, to) = tried_block(now, at);
        let tried = blank(now, from, to);
        let next = parse_mended(&tried).err();
        if next.as_ref().is_none_or(|d| d.span.start as usize > to) {
            return Some((tried, Span::new(from, to), next));
        }
    }
    let opener = at_opener(now, error.clone()).span.start as usize;
    let lexed = lex_mended(now).is_ok();
    // A `match` arm keeps its block when only its cases can't be read:
    // blanked, the lines of the block would each seem an arm. An `on`
    // among values goes with its block, for the same reason.
    if let Some((tried, gone)) = any_arm(now, at).or_else(|| on_block(now, error)) {
        let next = parse_mended(&tried).err();
        if next.as_ref().is_none_or(|d| d.span.start > gone.end) {
            return Some((tried, gone, next));
        }
    }
    // The stretch after which the declaration parses, else one that
    // leaves every bracket closed, else the one that gets furthest.
    let mut best: Option<Try> = None;
    let mut tries = stretches(now, opener.min(now.len()));
    if opener != at {
        tries.extend(stretches(now, at));
        tries.sort_by_key(|s| now[s.0..s.1].lines().count());
    }
    for (from, to) in tries {
        let tried = blank(now, from, to);
        match parse_mended(&tried) {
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
                let closed = lex_mended(&tried).is_ok();
                let better = far > to.max(at) || (closed && !lexed);
                if better && best.as_ref().is_none_or(|b| (closed, far) > b.2) {
                    best = Some((from, to, (closed, far), Some(d)));
                }
            }
        }
    }
    let (from, to, _, next) = best?;
    Some((blank(now, from, to), Span::new(from, to), next))
}

/// The lines of a `try` block, from the line a byte is on to the end of the
/// last of the blocks that go on from it.
fn tried_block(text: &str, at: usize) -> (usize, usize) {
    let from = text[..at].rfind('\n').map_or(0, |i| i + 1);
    let deep = |l: &str| l.len() - l.trim_start().len();
    let own = deep(&text[from..]);
    let mut to = from;
    for (i, line) in text[from..].split_inclusive('\n').enumerate() {
        let end = to + line.trim_end().len();
        to += line.len();
        let same = i > 0 && !line.trim().is_empty() && deep(line) <= own;
        if same && !line.trim_end().ends_with('{') {
            return (from, end);
        }
    }
    (from, text.trim_end().len().max(from))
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
    out.extend(text.as_bytes()[from..to].iter().map(|&b| match b {
        b'\r' => '\r',
        _ if ends_line(b) => '\n',
        _ => ' ',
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
        parse_mended(&r.text).unwrap();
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

//! One mistake, one error. Before `repair.rs` leaves out the lines of a
//! mistake, this reads them as they were meant: with the bracket or the comma
//! that is missing, without the one too many, and with a word of Rivet's own
//! as the name it was to be. What the mistake alone brought on is then never
//! told, and the checker reads the lines too.
//!
//! No byte moves: what is put in goes over a space, or over the end of its
//! line as a byte only `lexer::lex_mended` knows.

use std::collections::HashSet;

use crate::diag::{Diagnostic, Fix};
use crate::source::Span;
use crate::syntax::habits::{BLOCK, FUNCTION, FUNCTION_VALUE, Word, luau_words};
use crate::syntax::lexer::{
    Tok, Token, ends_line, lex_mended, lex_partial, mend_end, mend_ends, mend_name, mend_pair,
    mend_word,
};
use crate::syntax::parse_mended;
use crate::syntax::parser::TWO_NAMES;
use crate::syntax::parser::{OWN_WORD, OWN_WORD_READ, own_word, parse_tokens};

/// A text read as it was meant.
pub struct Mended {
    pub text: String,
    /// What to tell of it; `None` when it only follows from what was told.
    pub told: Option<Diagnostic>,
    /// The lines whose meaning is a guess, about which the checker is quiet.
    pub guess: Option<Span>,
    /// The mistake the text stops at now.
    pub next: Option<Diagnostic>,
}

/// The text without the mistake `d` it stops at, when what was meant is
/// plain: the text then reads whole, or as far as another mistake. `words`
/// are those of Rivet's own that this file uses as names.
pub fn mend(text: &str, d: &Diagnostic, words: &mut HashSet<&'static str>) -> Option<Mended> {
    if let Some(m) = a_word(text, d, words) {
        return Some(m);
    }
    if let Some(m) = another_form(text, d) {
        return Some(m);
    }
    // One mend after which all of it reads is surely the one: only when none
    // is, one that leads to another mistake.
    [true, false].into_iter().find_map(|whole| {
        never_opened(text, d, whole)
            .or_else(|| one_too_many(text, d, whole))
            .or_else(|| never_closed(text, d, whole))
            .or_else(|| no_comma(text, d, whole))
    })
}

/// How the parser reads a text now: the mistake it stops at.
fn read(text: &str) -> Option<Diagnostic> {
    parse_mended(text).err()
}

/// Whether a text that stops at `next` is mended where `lines` are: it reads
/// whole, or stops at another mistake somewhere else.
/// With `whole`, only the first will do.
fn past(out: &str, next: &Option<Diagnostic>, was: &Diagnostic, lines: Span, whole: bool) -> bool {
    let Some(n) = next else { return true };
    if whole {
        return false;
    }
    let there = |d: &Diagnostic| lines.start <= d.span.start && d.span.start <= lines.end;
    if there(n) || (n.span.start <= was.span.start && n.message == was.message) {
        return false;
    }
    // A bracket's mistake is told before what the parser says of the lines
    // above it.
    if n.message.starts_with("this `") {
        let mut toks = lex_partial(out);
        let end = toks.last().map_or(0, |t| t.span.end as usize);
        toks.push(Token {
            tok: Tok::Eof,
            span: Span::new(end, end),
        });
        return !parse_tokens(toks).is_err_and(|d| there(&d));
    }
    true
}

/// Where the line a byte is in starts and ends.
fn line_of(text: &str, at: usize) -> (usize, usize) {
    let b = text.as_bytes();
    let from = b[..at].iter().rposition(|&b| ends_line(b));
    let to = b[at..].iter().position(|&b| ends_line(b));
    (from.map_or(0, |i| i + 1), to.map_or(b.len(), |i| at + i))
}

/// Whether nothing follows the bracket at `at` on its line. One a guess put
/// in stands where the line's end was, so it has no line after it.
fn ends_with(text: &str, at: usize) -> bool {
    let (_, to) = line_of(text, at);
    text.get(at + 1..to)
        .is_none_or(|rest| rest.trim().is_empty())
}

/// The lines of a text, each from its first byte to its end's.
fn lines(text: &str) -> Vec<(usize, usize)> {
    let mut out = Vec::new();
    let mut from = 0;
    for (i, &b) in text.as_bytes().iter().enumerate() {
        if ends_line(b) {
            out.push((from, i));
            from = i + 1;
        }
    }
    if from < text.len() {
        out.push((from, text.len()));
    }
    out
}

fn bare(text: &str, line: (usize, usize)) -> bool {
    text[line.0..line.1].trim().is_empty()
}

/// How far in a line's first word is.
fn deep(text: &str, line: (usize, usize)) -> usize {
    let l = &text[line.0..line.1];
    l.len() - l.trim_start().len()
}

/// How far in the line after the one `at` is on is, when `at` ends its line.
fn deep_after(text: &str, at: usize) -> Option<usize> {
    let (_, to) = line_of(text, at);
    if !text[at..to].trim().is_empty() || to >= text.len() {
        return None;
    }
    let next = line_of(text, to + 1);
    (!bare(text, next)).then(|| deep(text, next))
}

/// `text` with `ch` put in at `at`, where a token ends.
fn put(text: &str, at: usize, ch: u8) -> Option<String> {
    let mut out = text.to_string();
    let with = match text.as_bytes().get(at)? {
        b'\n' => mend_end(ch)?,
        b' ' => ch as char,
        &then => mend_pair(ch, then)?,
    };
    out.replace_range(at..at + 1, with.encode_utf8(&mut [0; 4]));
    Some(out)
}

fn without(text: &str, at: usize) -> String {
    let mut out = text.to_string();
    out.replace_range(at..at + 1, " ");
    out
}

/// A line of the text as a help shows it, with `ch` put in at `at`.
fn shown(text: &str, at: usize, ch: &str) -> Option<String> {
    let (from, to) = line_of(text, at);
    let line = format!("{}{ch}{}", &text[from..at], &text[at..to]);
    let line = line.trim();
    let plain = line.len() <= 80 && !line.contains(|c: char| c.is_control());
    plain.then(|| line.to_string())
}

// ---- A word of Rivet's own as a name ----

/// `on` where a name goes, and each line that then reads it.
fn a_word(text: &str, d: &Diagnostic, words: &mut HashSet<&'static str>) -> Option<Mended> {
    let toks = lex_mended(text).ok()?;
    let given = d.message.ends_with(OWN_WORD);
    let named = toks
        .iter()
        .find(|t| t.span == d.span && (given || d.message.ends_with(OWN_WORD_READ)));
    let word = named.and_then(|t| own_word(&t.tok));
    if !given && word.is_none_or(|w| !words.contains(w)) {
        let read = read_before(text, d, &toks, words);
        if read.is_some() {
            return read;
        }
    }
    let (t, word) = (named?, word?);
    let out = as_names(text, &[t])?;
    let next = read(&out);
    if next.as_ref().is_some_and(|n| n.span.start <= d.span.start) {
        return None;
    }
    let known = !words.insert(word);
    Some(Mended {
        text: out,
        told: (given || !known).then(|| d.clone()),
        guess: None,
        next,
    })
}

/// The text with these words of Rivet's own as names.
fn as_names(text: &str, toks: &[&Token]) -> Option<String> {
    let mut out = text.to_string();
    for t in toks {
        out.replace_range(
            t.span.start as usize..t.span.end as usize,
            &mend_name(own_word(&t.tok)?)?,
        );
    }
    Some(out)
}

/// `match(raw) == match(more)` once `match` is a name: the mistake is told
/// past the word, so the nearest ones before it are names, one or several.
fn read_before(
    text: &str,
    d: &Diagnostic,
    toks: &[Token],
    words: &HashSet<&'static str>,
) -> Option<Mended> {
    let near: Vec<&Token> = toks
        .iter()
        .filter(|t| t.span.start <= d.span.start)
        .rev()
        .take(200)
        .filter(|t| own_word(&t.tok).is_some_and(|w| words.contains(w)))
        .take(8)
        .collect();
    let far = |n: &Option<Diagnostic>| n.as_ref().map_or(u32::MAX, |n| n.span.start);
    let mut best: Option<Mended> = None;
    let one = (0..near.len()).map(|i| &near[i..=i]);
    let several = (2..=near.len()).map(|n| &near[..n]);
    for t in one.chain(several) {
        let out = as_names(text, t)?;
        let next = read(&out);
        if far(&next) > best.as_ref().map_or(d.span.start, |b| far(&b.next)) {
            let whole = next.is_none();
            best = Some(Mended {
                text: out,
                told: None,
                guess: None,
                next,
            });
            if whole {
                break;
            }
        }
    }
    best
}

// ---- What another language writes ----

/// The text with Rivet's form in place of the one `d` tells of, when it fits
/// where that was.
fn another_form(text: &str, d: &Diagnostic) -> Option<Mended> {
    let out = if d.message == FUNCTION_VALUE {
        closure_there(text, d)
    } else if d.message.starts_with(BLOCK) || d.message.ends_with(FUNCTION) {
        luau_there(text, d).or_else(|| lines_under(text, d))
    } else if d.message.starts_with("a `for` that counts") {
        counts_there(text, d)
    } else if d.message.starts_with("a `match`'s arm") {
        arm_there(text, d)
    } else {
        None
    };
    let out = out.or_else(|| match d.rewrite()? {
        Fix::Replace {
            span, text: new, ..
        } => fits(text, *span, new),
        _ => None,
    });
    let out = out.or_else(|| two_names(text, d))?;
    let next = read(&out);
    // The lexer reads the whole of it first, then the parser from its start.
    let stops = |t: &str| lex_mended(t).err().map(|d| d.span.start);
    let gone_on = match (stops(text), stops(&out)) {
        (Some(was), now) => now.is_none_or(|now| now > was),
        (None, Some(_)) => false,
        (None, None) => next.as_ref().is_none_or(|n| n.span.start > d.span.start),
    };
    if !gone_on {
        return None;
    }
    Some(Mended {
        text: out,
        told: Some(d.clone()),
        guess: None,
        next,
    })
}

/// `new` over `span`, and over a space beside it when it is longer.
fn fits(text: &str, span: Span, new: &str) -> Option<String> {
    let (mut from, mut to) = (span.start as usize, span.end as usize);
    let was = text.get(from..to)?;
    if was.contains(|c: char| ends_line(c as u8)) || !new.is_ascii() || new.contains('\n') {
        return None;
    }
    let word = |c: Option<char>| c.is_some_and(|c| c.is_ascii_alphanumeric() || c == '_');
    let same = mend_word(was).filter(|_| matches!(new, "and" | "else if" | "struct" | "if not"));
    let new = same.as_deref().unwrap_or(new);
    while new.len() > to - from {
        let (before, after) = (&text[..from], &text[to..]);
        if after.starts_with(' ') && !(word(new.chars().last()) && word(after.chars().nth(1))) {
            to += 1;
        } else if before.ends_with(' ')
            && !(word(new.chars().next()) && word(before.chars().rev().nth(1)))
        {
            from -= 1;
        } else {
            return None;
        }
    }
    let mut out = text.to_string();
    let pad = " ".repeat(to - from - new.len());
    out.replace_range(from..to, &format!("{new}{pad}"));
    Some(out)
}

/// `function(child) ... end` as `|child| { ... }`.
fn closure_there(text: &str, d: &Diagnostic) -> Option<String> {
    let (from, to) = (d.span.start as usize, d.span.end as usize);
    let open = from + text[from..to].find('(')?;
    let close = to - 1;
    let mut out = text.to_string();
    out.replace_range(from..open, &" ".repeat(open - from));
    out.replace_range(open..open + 1, "|");
    out.replace_range(close..close + 1, "|");
    if text[from..].starts_with("function") {
        put_brace(&mut out, to, b'{')?;
        let parts = luau_words(text, to, true)?;
        blocked(text, &mut out, parts)?;
    }
    Some(out)
}

/// `for i = 1, 10 do ... end` as `for i in 1..10{ ... }`.
fn counts_there(text: &str, d: &Diagnostic) -> Option<String> {
    let Some(Fix::Replace { text: new, .. }) = d.rewrite() else {
        return None;
    };
    let from = d.span.start as usize;
    let word = d.span.end as usize + text[d.span.end as usize..].find(|c: char| c != ' ')?;
    if !text[word..].starts_with("do") {
        return None;
    }
    let mut parts = luau_words(text, word, false)?;
    parts.remove(0);
    let line = new.lines().next()?;
    let head = line[..line.find('{')?].trim_end();
    let mut out = text.to_string();
    let room = word + "do".len() - from;
    if head.len() + 1 > room {
        return None;
    }
    out.replace_range(
        from..from + room,
        &format!("{:<room$}", format!("{head}{{")),
    );
    blocked(text, &mut out, parts)?;
    Some(out)
}

/// `for name, coins in saved {` as `for(name, coins)in saved {`, where its fix
/// is longer than what is written.
fn two_names(text: &str, d: &Diagnostic) -> Option<String> {
    if d.message != TWO_NAMES {
        return None;
    }
    let from = d.span.start as usize;
    let to = from + text[from..].find(" in ")?;
    let mut out = text[..from].strip_suffix(' ')?.to_string();
    out.push('(');
    out.push_str(&text[from..to]);
    out.push(')');
    out.push_str(&text[to + 1..]);
    Some(out)
}

/// `case 1:` and the lines under it as `1 => { ... }`.
fn arm_there(text: &str, d: &Diagnostic) -> Option<String> {
    let Some(Fix::Replace { span, .. }) = d.rewrite() else {
        return None;
    };
    let (from, end) = (span.start as usize, span.end as usize);
    let line = from + text[from..].find('\n')?;
    let colon = from + text[from..line].rfind(':')?;
    if text.as_bytes().get(end) != Some(&b'\n') || !text[from..].starts_with("case ") {
        return None;
    }
    let case = text[from + 4..colon].trim();
    let mut out = text.to_string();
    out.replace_range(from..=colon, &format!("{case:<w$}=>", w = colon - from - 1));
    put_brace(&mut out, line, b'{')?;
    put_brace(&mut out, end, b'}')?;
    Some(out)
}

/// A bracket over a line's end or a space.
fn put_brace(out: &mut String, i: usize, ch: u8) -> Option<()> {
    let with = match *out.as_bytes().get(i)? {
        b' ' => ch as char,
        end if ends_line(end) => mend_ends(end, ch)?,
        _ => return None,
    };
    out.replace_range(i..i + 1, with.encode_utf8(&mut [0; 4]));
    Some(())
}

/// Luau's `then ... end`, `do ... end` and `function ... end` with `{ }`.
fn luau_there(text: &str, d: &Diagnostic) -> Option<String> {
    let function = d.message.ends_with(FUNCTION);
    let mut at = d.span.start as usize;
    if function {
        // To the end of its head's line, where its `{` goes.
        at = text[at..].find(|c: char| ends_line(c as u8))? + at;
    }
    let parts = luau_words(text, at, function)?;
    let mut out = text.to_string();
    if function {
        let from = d.span.start as usize;
        let name = if text[from..].starts_with("local") {
            "local function".len()
        } else {
            "function".len()
        };
        out.replace_range(from..from + name, &format!("fn{}", " ".repeat(name - 2)));
        put_brace(&mut out, at, b'{')?;
        // `(n: number): number`, whose type goes after a `->`.
        let head = &text[from..at];
        if let Some(i) = head.rfind("): ").or_else(|| head.rfind("):"))
            && let Some(i) = Some(from + i + 1)
            && text[i..at].starts_with(": ")
        {
            out.replace_range(i..i + 2, "->");
        }
    }
    blocked(text, &mut out, parts)?;
    Some(out)
}

/// `{ }` over the words of a Luau block.
fn blocked(text: &str, out: &mut String, parts: Vec<(Span, Word)>) -> Option<()> {
    // The last byte before a word that isn't a space: its line's end, or the
    // space before the word.
    let before = |i: usize| {
        let bare = text[..i].trim_end_matches(' ').len();
        match text.as_bytes().get(bare.wrapping_sub(1)) {
            Some(b'\n') => Some(bare - 1),
            _ if bare < i => Some(bare),
            _ => None,
        }
    };
    for (span, word) in parts {
        let (from, to) = (span.start as usize, span.end as usize);
        let long = to - from;
        match word {
            Word::Open => out.replace_range(from..to, &format!("{{{}", " ".repeat(long - 1))),
            Word::Close => out.replace_range(from..to, &format!("}}{}", " ".repeat(long - 1))),
            Word::Else => {
                put_brace(out, before(from)?, b'}')?;
                put_brace(out, to, b'{')?;
            }
            Word::ElseIf => {
                put_brace(out, before(from)?, b'}')?;
                out.replace_range(from..to, &mend_word("elseif")?);
            }
        }
    }
    Some(())
}

/// `if ready:` and the lines under it, further in, or after it.
fn lines_under(text: &str, d: &Diagnostic) -> Option<String> {
    let Some(Fix::Replace { span, .. }) = d.rewrite() else {
        return None;
    };
    let (at, end) = (span.start as usize, span.end as usize);
    if text.as_bytes().get(at) != Some(&b':') {
        return None;
    }
    let mut out = text.to_string();
    put_brace(&mut out, end, b'}')?;
    let head = at + 1 + text[at + 1..].find(|c: char| c != ' ')?;
    if text.as_bytes()[head] == b'\n' {
        out.replace_range(at..at + 1, " ");
        put_brace(&mut out, head, b'{')?;
    } else {
        out.replace_range(at..at + 1, "{");
    }
    Some(out)
}

// ---- Brackets ----

/// Where the bracket the lexer names opens, and which it is.
fn opener(d: &Diagnostic) -> Option<(char, usize)> {
    if d.message.ends_with("is never closed") && d.message.starts_with("this `") {
        return Some((d.message.chars().nth(6)?, d.span.start as usize));
    }
    let (before, after) = d.message.split_once(" at byte ")?;
    let open = before.rsplit('`').nth(1)?.chars().next()?;
    Some((open, after.split(' ').next()?.parse().ok()?))
}

fn not_closed(open: char, at: usize) -> Diagnostic {
    Diagnostic::new(
        Span::new(at, at + 1),
        format!("this `{open}` is never closed"),
    )
}

/// The bracket the mistake is at, when it closes nothing of its kind.
fn stray(text: &str, d: &Diagnostic) -> Option<char> {
    let closes = d.message.ends_with("closes nothing") || d.message.contains(" at byte ");
    let ch = text[d.span.start as usize..].chars().next()?;
    (closes && matches!(ch, ')' | ']' | '}')).then_some(ch)
}

/// `print(3))`: the bracket goes.
fn one_too_many(text: &str, d: &Diagnostic, whole: bool) -> Option<Mended> {
    let ch = stray(text, d)?;
    let at = d.span.start as usize;
    if ch != '}'
        && whole
        && let Some(m) = opened_by_a_space(text, d, ch)
    {
        return Some(m);
    }
    // The one that has a neighbour, or that isn't under what it closes; or
    // that closes a call of several lines on one of them.
    let mut tries = if ch == '}' {
        doubled(text)
    } else {
        early(text)
    };
    // `(a + b]`, or `foo(bar[1)`: which of the two is wrong isn't sure.
    let either = ch != '}' && matches!(opener(d), Some(('(' | '[', _)));
    if (whole || d.message.ends_with("closes nothing")) && !either {
        tries.push(at);
    }
    for at in tries {
        let out = without(text, at);
        let next = read(&out);
        let (from, to) = line_of(text, at);
        if past(&out, &next, d, Span::new(from, to), whole) {
            let span = Span::new(at, at + 1);
            let title = "Take it away".to_string();
            let open = if ch == ')' { '(' } else { '[' };
            return Some(Mended {
                text: out,
                told: Some(
                    Diagnostic::new(span, format!("this `{ch}` closes nothing"))
                        .help(if ch == '}' {
                            "take it away".to_string()
                        } else {
                            format!("take it away, or write the `{open}` it was to close")
                        })
                        .fix(Fix::Replace {
                            title,
                            span,
                            text: String::new(),
                        }),
                ),
                guess: (ch != '}').then(|| Span::new(from, to)),
                next,
            });
        }
    }
    None
}

/// `print open())`: the space is where the `(` was to be, on this line or, in
/// a call of several lines, above it.
fn opened_by_a_space(text: &str, d: &Diagnostic, ch: char) -> Option<Mended> {
    let all = lines(text);
    let here = (all.iter()).rposition(|l| l.0 <= d.span.start as usize)?;
    let open = if ch == ')' { b'(' } else { b'[' };
    for &(from, to) in all[here.saturating_sub(30)..=here].iter().rev() {
        let toks = lex_partial(&text[from..to]);
        for two in toks.windows(2).rev() {
            let [a, b] = two else { continue };
            let (end, start) = (a.span.end as usize, b.span.start as usize);
            let value = matches!(
                b.tok,
                Tok::Name(_)
                    | Tok::Number(..)
                    | Tok::String(_)
                    | Tok::StrStart(_)
                    | Tok::Minus
                    | Tok::Dot
                    | Tok::SelfKw
                    | Tok::True
                    | Tok::False
                    | Tok::Nil
                    | Tok::LBracket
                    | Tok::Pipe
            );
            if !matches!(a.tok, Tok::Name(_)) || !value || start != end + 1 {
                continue;
            }
            let Some(out) = put(text, from + end, open) else {
                continue;
            };
            if read(&out).is_some() {
                continue;
            }
            let (open, span) = (open as char, Span::new(from + end, from + start));
            let told = Diagnostic::new(span, format!("a `{open}` is missing here"))
                .help(match shown(&out, from + start, "") {
                    Some(line) => format!("`{line}`"),
                    None => format!("write its `{open}`"),
                })
                .fix(Fix::Replace {
                    title: format!("Write its `{open}`"),
                    span,
                    text: open.to_string(),
                });
            return Some(Mended {
                text: out,
                told: Some(told),
                guess: Some(Span::new(from, to)),
                next: None,
            });
        }
    }
    None
}

/// Each `)` or `]` that closes, in the middle of a line, a bracket whose line
/// it ends: `Part(` and its values, closed by one of their `))`.
fn early(text: &str) -> Vec<usize> {
    let toks = lex_partial(text);
    let mut open: Vec<(usize, bool)> = Vec::new();
    let mut out = Vec::new();
    for (i, t) in toks.iter().enumerate() {
        let at = t.span.start as usize;
        match t.tok {
            Tok::LParen | Tok::LBracket | Tok::LBrace => {
                open.push((at, ends_with(text, at)));
            }
            Tok::RParen | Tok::RBracket | Tok::RBrace => {
                let (from, _) = line_of(text, at);
                let first = i == 0 || (toks[i - 1].span.start as usize) < from;
                let ended = open.pop().is_some_and(|(o, ends)| ends && o < from);
                if ended && !first && t.tok != Tok::RBrace {
                    out.push(at);
                }
            }
            _ => {}
        }
    }
    out
}

/// Each `}` a block has twice: right after another, or at the start of a line
/// where the block it closes began further out or in.
fn doubled(text: &str) -> Vec<usize> {
    let mut open: Vec<(usize, usize)> = Vec::new();
    let mut out = Vec::new();
    let mut last = usize::MAX;
    for t in lex_partial(text) {
        let i = t.span.start as usize;
        let line = line_of(text, i);
        let d = deep(text, line);
        match t.tok {
            Tok::LBrace => open.push((i, d)),
            Tok::RBrace => {
                let from = open.pop();
                let first = line.0 + d == i;
                if last == i.wrapping_sub(1) || (first && from.is_some_and(|f| f.1 != d)) {
                    out.push(i);
                }
                last = i;
            }
            _ => {}
        }
    }
    out
}

/// A `(`, `[` or `{` with no closer: it goes where the line, or the block by
/// how far in its lines are, ends.
fn never_closed(text: &str, d: &Diagnostic, whole: bool) -> Option<Mended> {
    let (open, at) = opener(d)?;
    if open == '{' {
        return block_open(text, d, whole);
    }
    let close = if open == '(' { b')' } else { b']' };
    let all = lines(text);
    let first = all.iter().position(|l| l.0 <= at && at <= l.1)?;
    let base = deep(text, all[first]);
    // The ends of the tokens after it on its line, the last first, then the
    // ends of the lines further in than it.
    let toks = lex_partial(text);
    let mut tries: Vec<usize> = toks
        .iter()
        .filter(|t| t.span.start as usize > at && t.span.end as usize <= all[first].1)
        .filter(|t| !matches!(t.tok, Tok::Newline))
        .map(|t| t.span.end as usize)
        .collect();
    tries.reverse();
    // `seeds[seed ?? 0` is `seeds[seed] ?? 0`.
    if open == '['
        && let Some(i) = toks.iter().position(|t| {
            t.tok == Tok::QQ && at < t.span.start as usize && t.span.end as usize <= all[first].1
        })
    {
        tries.insert(0, toks[i - 1].span.end as usize);
    }
    // `(a +` is half written: what it was to be isn't known.
    let half = toks
        .iter()
        .rfind(|t| t.span.end as usize <= all[first].1 && t.tok != Tok::Newline)
        .is_some_and(|t| {
            !t.tok.can_end_statement()
                && !matches!(
                    t.tok,
                    Tok::LBrace | Tok::LParen | Tok::LBracket | Tok::Comma | Tok::Pipe
                )
        });
    if half {
        return None;
    }
    // `Part(` at its line's end is closed on a line of its own, no further in
    // than it is, and after the one closer that is there.
    let bare_call = toks
        .iter()
        .rfind(|t| t.span.end as usize <= all[first].1 && t.tok != Tok::Newline)
        .is_some_and(|t| matches!(t.tok, Tok::LParen | Tok::LBracket | Tok::LBrace));
    let mut inner = Vec::new();
    for &l in all[first + 1..].iter().filter(|&&l| !bare(text, l)) {
        let line = text[l.0..l.1].trim_end();
        if deep(text, l) <= base {
            if bare_call && line.trim_start().starts_with([')', ']', '}']) {
                inner.push(l.0 + deep(text, l) + 1);
            }
            break;
        }
        inner.push(l.0 + line.len());
    }
    if bare_call {
        inner.reverse();
        tries = inner;
    } else {
        tries.extend(inner);
    }
    for end in tries.into_iter().take(60) {
        // `Move(damage: 22,`: the `,` is the next one's, after the `)`.
        let comma = text[..end].ends_with(',') && deep_after(text, end) == Some(base);
        let end = if comma { end - 1 } else { end };
        let put = if comma {
            let mut before = text.to_string();
            before.replace_range(end..end + 1, " ");
            put(&before, end + 1, b',').and_then(|t| put(&t, end, close))
        } else {
            put(text, end, close)
        };
        let Some(out) = put else {
            continue;
        };
        let next = read(&out);
        let lines = Span::new(all[first].0, line_of(text, end).1);
        if past(&out, &next, d, lines, whole) {
            let mut told = not_closed(open, at);
            let close = close as char;
            if let Some(line) = shown(text, end, &close.to_string()) {
                told = told.help(format!("`{line}`")).fix(Fix::Replace {
                    title: format!("Write its `{close}`"),
                    span: Span::new(end, end),
                    text: close.to_string(),
                });
            }
            return Some(Mended {
                text: out,
                told: Some(told),
                guess: Some(lines),
                next,
            });
        }
    }
    None
}

/// `else {` with no `}` before it: where the block it follows opened, and
/// where that ends.
fn before_else(text: &str, all: &[(usize, usize)]) -> Option<(usize, usize)> {
    let full: Vec<(usize, usize)> = (all.iter().copied()).filter(|&l| !bare(text, l)).collect();
    let i = (1..full.len()).find(|&i| {
        let line = |i: usize| text[full[i].0..full[i].1].trim();
        let ended = line(i - 1).ends_with('}') && deep(text, full[i - 1]) <= deep(text, full[i]);
        line(i).starts_with("else") && !ended
    })?;
    // The nearest line above that opens a block and is no further in.
    let out = deep(text, full[i]);
    let head = (0..i).rev().find(|&h| {
        deep(text, full[h]) <= out && text[full[h].0..full[h].1].trim_end().ends_with('{')
    })?;
    let line = &text[full[head].0..full[head].1];
    Some((full[head].0 + line.rfind('{')?, full[i - 1].1))
}

/// `if low { 5 else { 20 }`: the same on one line.
fn before_else_there(text: &str) -> Option<(usize, usize)> {
    let toks = lex_partial(text);
    let i = (1..toks.len()).find(|&i| {
        toks[i].tok == Tok::Else && !matches!(toks[i - 1].tok, Tok::RBrace | Tok::Newline)
    })?;
    let end = toks[i - 1].span.end as usize;
    let from = line_of(text, end).0;
    let open = toks[..i].iter().rfind(|t| t.tok == Tok::LBrace)?.span.start as usize;
    (open >= from).then_some((open, end))
}

/// `else { note,`: a block on one line, which its line ends.
fn value_open(text: &str, d: &Diagnostic, whole: bool) -> Option<Mended> {
    let (_, at) = opener(d)?;
    let (_, to) = line_of(text, at);
    if ends_with(text, at) {
        return None;
    }
    let toks = lex_partial(text);
    let ends = toks
        .iter()
        .filter(|t| t.span.start as usize > at && t.span.end as usize <= to)
        .filter(|t| t.tok.can_end_statement())
        .map(|t| t.span.end as usize)
        .rev();
    for end in ends {
        let Some(out) = put(text, end, b'}') else {
            continue;
        };
        let next = read(&out);
        if past(&out, &next, d, Span::new(line_of(text, at).0, to), whole) {
            let told = not_closed('{', at);
            let told = match shown(text, end, " }") {
                Some(line) => told.help(format!("`{line}`")),
                None => told.help("write its `}`"),
            };
            return Some(Mended {
                text: out,
                told: Some(told),
                guess: None,
                next,
            });
        }
    }
    None
}

/// A block with no `}`, by how far in its lines are.
fn block_open(text: &str, d: &Diagnostic, whole: bool) -> Option<Mended> {
    let all = lines(text);
    if let Some((at, end)) = before_else(text, &all).or_else(|| before_else_there(text))
        && let Some(out) = put(text, end, b'}')
    {
        let next = read(&out);
        if past(&out, &next, d, Span::new(end, end), whole) {
            let told = not_closed('{', at).help("write its `}` before the `else`: `} else {`");
            return Some(Mended {
                text: out,
                told: Some(told),
                guess: None,
                next,
            });
        }
    }
    if let Some(m) = value_open(text, d, whole) {
        return Some(m);
    }
    let at = super::repair::unmatched(text)?;
    let first = all.iter().position(|l| l.0 <= at && at <= l.1)?;
    let base = deep(text, all[first]);
    let mut last = first;
    for (i, &l) in all.iter().enumerate().skip(first + 1) {
        if bare(text, l) {
            continue;
        }
        if deep(text, l) <= base {
            break;
        }
        last = i;
    }
    let end = all[last].1;
    let out = put(text, end, b'}')?;
    let next = read(&out);
    if !past(&out, &next, d, Span::new(end, end), whole) {
        return None;
    }
    let line = text[all[last].0..end].trim();
    let help = if last == first {
        "write its `}`".to_string()
    } else if line.len() <= 48 && !line.contains(|c: char| c.is_control()) {
        format!("write its `}}` on a line of its own after `{line}`")
    } else {
        "write its `}` on a line of its own, after the last line of the block".to_string()
    };
    let fix = Fix::Replace {
        title: "Write its `}`".to_string(),
        span: Span::new(end, end),
        text: format!("\n{}}}", " ".repeat(base)),
    };
    Some(Mended {
        text: out,
        told: Some(not_closed('{', at).help(help).fix(fix)),
        guess: None,
        next,
    })
}

/// `struct Miner` or `if ready` with no `{` at its end, and its lines further
/// in after it.
fn never_opened(text: &str, d: &Diagnostic, whole: bool) -> Option<Mended> {
    let wants = d.message.starts_with("expected `{`");
    if !wants && stray(text, d) != Some('}') {
        return None;
    }
    let all = lines(text);
    let upto = d.span.start as usize;
    let heads = |l: (usize, usize)| {
        let toks = lex_partial(&text[l.0..l.1]);
        let last = toks
            .iter()
            .rfind(|t| !matches!(t.tok, Tok::Eof | Tok::Newline));
        let open = last.is_none_or(|t| matches!(t.tok, Tok::LBrace | Tok::LParen | Tok::LBracket));
        (!open).then(|| l.0 + last.map_or(0, |t| t.span.end as usize))
    };
    if whole && let Some(m) = else_value(text) {
        return Some(m);
    }
    let mut tries = Vec::new();
    for (i, &l) in all.iter().enumerate() {
        if l.0 > upto || bare(text, l) {
            continue;
        }
        let Some(after) = all[i + 1..].iter().find(|&&n| !bare(text, n)) else {
            continue;
        };
        if deep(text, *after) > deep(text, l)
            && let Some(end) = heads(l)
        {
            tries.push((l, end));
        }
    }
    for (l, end) in tries.into_iter().rev() {
        let Some(out) = put(text, end, b'{') else {
            continue;
        };
        let next = read(&out);
        if past(&out, &next, d, Span::new(l.0, l.1), whole) {
            let open = '{';
            let mut told = Diagnostic::new(
                Span::new(end, end + 1),
                format!("expected `{open}`, found the end of the line"),
            )
            .fix(Fix::Replace {
                title: "Write its `{`".to_string(),
                span: Span::new(end, end),
                text: " {".to_string(),
            });
            if let Some(line) = shown(text, end, " {") {
                told = told.help(format!("`{line}`"));
            }
            return Some(Mended {
                text: out,
                told: Some(told),
                guess: None,
                next,
            });
        }
    }
    None
}

/// `if low { 5 } else 20 }`: the `{` after an `else` left out.
fn else_value(text: &str) -> Option<Mended> {
    let toks = lex_partial(text);
    for two in toks.windows(2) {
        let end = two[0].span.end as usize;
        if two[0].tok != Tok::Else || matches!(two[1].tok, Tok::LBrace | Tok::If) {
            continue;
        }
        if let Some(out) = put(text, end, b'{')
            && read(&out).is_none()
        {
            let open = '{';
            let at = two[1].span;
            let told = Diagnostic::new(
                at,
                format!("expected `{open}`, found {}", two[1].tok.describe()),
            );
            return Some(Mended {
                told: Some(match shown(text, end, " {") {
                    Some(line) => told.help(format!("`{line}`")),
                    None => told,
                }),
                text: out,
                guess: None,
                next: None,
            });
        }
    }
    None
}

/// `f(a b)`, and a call's lines with no `,` at the end of one.
fn no_comma(text: &str, d: &Diagnostic, whole: bool) -> Option<Mended> {
    let list = ["expected `)` or `,`", "expected `]` or `,`"]
        .iter()
        .any(|m| d.message.starts_with(m));
    if !list {
        return None;
    }
    let toks = lex_mended(text).ok()?;
    let before = toks.iter().rfind(|t| t.span.end <= d.span.start)?;
    let end = before.span.end as usize;
    let out = put(text, end, b',')?;
    let next = read(&out);
    let (from, to) = line_of(text, d.span.start as usize);
    if !past(
        &out,
        &next,
        d,
        Span::new(from.min(line_of(text, end).0), to),
        whole,
    ) {
        return None;
    }
    let span = Span::new(end, end);
    let told = d.clone().fix(Fix::Replace {
        title: "Write the `,`".to_string(),
        span,
        text: ",".to_string(),
    });
    let told = match shown(text, end, ",") {
        Some(line) => told.help(format!("a `,` goes between two values: `{line}`")),
        None => told.help("a `,` goes between two values"),
    };
    Some(Mended {
        text: out,
        told: Some(told),
        guess: None,
        next,
    })
}

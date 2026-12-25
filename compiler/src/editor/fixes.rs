//! A diagnostic's fixes as edits to its file's text: what the editor applies
//! when the person picks a quick fix. Spans here are bytes of one file.

use crate::diag::Fix;
use crate::source::{SourceFile, Span};

/// The edits that make `fix` in `text`, for a diagnostic at `at`; `None`
/// when the text around it isn't as the fix expects, so no fix is offered
/// rather than a wrong one.
pub fn edits(text: &str, at: Span, fix: &Fix) -> Option<Vec<(Span, String)>> {
    match fix {
        Fix::Replace {
            span, text: new, ..
        } => {
            let old = text.get(span.start as usize..span.end as usize)?;
            // A name is put in place of a name, never of more.
            // `&&` becomes a word, `and`, which stands apart from the rest.
            let word = crate::syntax::lexer::keywords().any(|w| w == new);
            if word {
                let named = |c: Option<char>| c.is_some_and(|c| c.is_alphanumeric() || c == '_');
                let before = named(text[..span.start as usize].chars().next_back());
                let after = named(text[span.end as usize..].chars().next());
                let gap = |yes: bool| if yes { " " } else { "" };
                return Some(vec![(*span, format!("{}{new}{}", gap(before), gap(after)))]);
            }
            if is_name(new) && !is_name(old) {
                return None;
            }
            // A value in brackets keeps them: `rides != (car.kind == .Truck)`.
            if bracketed(old) && in_words(new) {
                return Some(vec![(*span, format!("({new})"))]);
            }
            Some(vec![(*span, new.clone())])
        }
        Fix::Several { edits, .. } => Some(edits.clone()),
        Fix::Arms(pats) => arms(text, at, pats),
        Fix::RemoveLine { span, .. } => remove_line(text, span.start),
        Fix::RemoveLines { span, .. } => remove_lines(text, *span),
        Fix::Unname(span) => unname(text, *span),
        Fix::Use(name) => Some(vec![add_use(text, name)]),
        Fix::Is { name, what, .. } => is(text, *name, what),
    }
}

/// Whether the whole of `text` is one value in brackets: `(a == b)`, not
/// `(a) == (b)`.
fn bracketed(text: &str) -> bool {
    use crate::syntax::lexer::{Tok, lex};
    let Ok(toks) = lex(text) else {
        return false;
    };
    let mut depth = 0;
    let mut closed = None;
    for (i, t) in toks.iter().enumerate() {
        match t.tok {
            Tok::LParen => depth += 1,
            Tok::RParen => {
                depth -= 1;
                if depth == 0 && closed.is_none() {
                    closed = Some(i);
                }
            }
            _ => {}
        }
    }
    let end = toks.iter().rposition(|t| t.span.end > t.span.start);
    text.starts_with('(') && closed.is_some() && closed == end
}

/// Whether a value is written in several words, `x is .Truck`, not as one,
/// such as `f(a, b)`.
fn in_words(text: &str) -> bool {
    use crate::syntax::lexer::{Tok, lex};
    let mut depth = 0;
    let mut end = 0;
    lex(text).unwrap_or_default().iter().any(|t| {
        let apart = depth == 0 && end > 0 && t.span.start > end && t.span.end > t.span.start;
        match t.tok {
            Tok::LParen | Tok::LBracket | Tok::LBrace => depth += 1,
            Tok::RParen | Tok::RBracket | Tok::RBrace => depth -= 1,
            _ => {}
        }
        end = t.span.end;
        apart
    })
}

/// The edits that make `fix` in a program of several files joined, for a
/// diagnostic at `at`, each with the part (file) it changes and its span
/// in that file's bytes. A fix changes its diagnostic's file, but for
/// `Fix::Is`, which changes the file that declares the struct.
pub fn in_parts(file: &SourceFile, at: Span, fix: &Fix) -> Option<Vec<(usize, Span, String)>> {
    let anchor = match fix {
        Fix::Replace { span, .. }
        | Fix::RemoveLine { span, .. }
        | Fix::RemoveLines { span, .. }
        | Fix::Unname(span)
        | Fix::Is { name: span, .. } => *span,
        Fix::Several { edits, .. } => edits.first().map_or(at, |e| e.0),
        Fix::Arms(_) | Fix::Use(_) => at,
    };
    let part = file.part_at(anchor.start);
    let base = file.parts[part].start;
    let end = file
        .parts
        .get(part + 1)
        .map_or(file.text.len(), |p| p.start as usize);
    let text = &file.text[base as usize..end];
    let local = Span {
        start: at.start.saturating_sub(base),
        end: at.end.max(at.start).saturating_sub(base),
    };
    let edits = edits(text, local, &shift(fix, base))?;
    Some(edits.into_iter().map(|(s, t)| (part, s, t)).collect())
}

/// A fix with its spans moved from the joined text into its own file's.
fn shift(fix: &Fix, base: u32) -> Fix {
    moved(fix, |s: Span| Span {
        start: s.start.saturating_sub(base),
        end: s.end.saturating_sub(base),
    })
}

/// A fix with each of its spans put through `by`.
pub fn moved(fix: &Fix, by: impl Fn(Span) -> Span) -> Fix {
    match fix.clone() {
        Fix::Replace { title, span, text } => Fix::Replace {
            title,
            span: by(span),
            text,
        },
        Fix::RemoveLine { title, span } => Fix::RemoveLine {
            title,
            span: by(span),
        },
        Fix::RemoveLines { title, span } => Fix::RemoveLines {
            title,
            span: by(span),
        },
        Fix::Several { title, edits } => Fix::Several {
            title,
            edits: edits.into_iter().map(|(s, t)| (by(s), t)).collect(),
        },
        Fix::Unname(span) => Fix::Unname(by(span)),
        Fix::Is { title, name, what } => Fix::Is {
            title,
            name: by(name),
            what,
        },
        other => other,
    }
}

/// `struct Countdown {` becomes `struct Countdown: Iterator {`, and
/// `struct Ware: Priced {`, `struct Ware: Priced + Iterator {`; the head
/// must be on one line, and not say it already.
fn is(text: &str, name: Span, what: &str) -> Option<Vec<(Span, String)>> {
    let from = name.end as usize;
    let rest = text.get(from..)?;
    let mut depth = 0;
    let mut said = false;
    let mut brace = None;
    for (i, c) in rest.char_indices() {
        match c {
            '[' | '(' => depth += 1,
            ']' | ')' => depth -= 1,
            ':' if depth == 0 => said = true,
            '{' if depth == 0 => {
                brace = Some(i);
                break;
            }
            '\n' => return None,
            _ => {}
        }
    }
    let head = rest[..brace?].trim_end();
    if head
        .split(|c: char| !c.is_ascii_alphanumeric() && c != '_')
        .any(|w| w == what)
    {
        return None;
    }
    let at = (from + head.len()) as u32;
    let new = if said {
        format!(" + {what}")
    } else {
        format!(": {what}")
    };
    Some(vec![(Span { start: at, end: at }, new)])
}

fn is_name(s: &str) -> bool {
    let mut c = s.chars();
    c.next()
        .is_some_and(|f| f.is_ascii_alphabetic() || f == '_')
        && c.all(|c| c.is_ascii_alphanumeric() || c == '_')
}

/// The start of the line holding `at`, and the start of the next.
fn line_of(text: &str, at: usize) -> (usize, usize) {
    let start = text[..at].rfind('\n').map_or(0, |i| i + 1);
    let end = text[at..].find('\n').map_or(text.len(), |i| at + i + 1);
    (start, end)
}

fn indent_of(line: &str) -> &str {
    &line[..line.len() - line.trim_start_matches([' ', '\t']).len()]
}

/// The new arms go on lines of their own before the `match`'s `}`, one step
/// in from it.
fn arms(text: &str, at: Span, pats: &[String]) -> Option<Vec<(Span, String)>> {
    let body = text.get(at.start as usize..at.end as usize)?;
    let close = at.start as usize + body.rfind('}')?;
    let (start, _) = line_of(text, close);
    let before = &text[start..close];
    // A `match` on one line has no line to put them on.
    if !before.trim().is_empty() {
        return None;
    }
    let inner = format!("{before}    ");
    let lines: String = pats
        .iter()
        .map(|p| format!("{inner}{p} => error(\"not written yet\")\n"))
        .collect();
    Some(vec![(
        Span {
            start: start as u32,
            end: start as u32,
        },
        lines,
    )])
}

/// How far a line opens brackets, leaving out strings and comments.
fn opens(line: &str) -> i32 {
    let mut depth = 0;
    let mut in_string = false;
    let mut chars = line.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            '"' => in_string = !in_string,
            '\\' if in_string => {
                chars.next();
            }
            '-' if !in_string && chars.peek() == Some(&'-') => break,
            '(' | '[' | '{' if !in_string => depth += 1,
            ')' | ']' | '}' if !in_string => depth -= 1,
            _ => {}
        }
    }
    depth
}

/// Whether a line goes on from the one before it.
fn continues(line: &str) -> bool {
    let t = line.trim_start();
    [
        ".", "?.", "+", "-", "*", "/", "%", "and ", "or ", "??", "==",
    ]
    .iter()
    .any(|p| t.starts_with(p) && !t.starts_with("--"))
}

/// Takes out the line holding `at`, when its statement is that line alone,
/// and a blank line with it when it stood between two.
fn remove_line(text: &str, at: u32) -> Option<Vec<(Span, String)>> {
    let (start, end) = line_of(text, at as usize);
    let line = &text[start..end];
    if opens(line) != 0 {
        return None;
    }
    let next = &text[end..line_of(text, end.min(text.len())).1.max(end)];
    if continues(next) {
        return None;
    }
    let prev_blank = start >= 1 && {
        let (ps, pe) = line_of(text, start - 1);
        text[ps..pe].trim().is_empty()
    };
    let end = if prev_blank && !next.is_empty() && next.trim().is_empty() {
        end + next.len()
    } else {
        end
    };
    Some(vec![(
        Span {
            start: start as u32,
            end: end as u32,
        },
        String::new(),
    )])
}

/// The lines from `span`'s first to its last taken out, with the comment
/// lines just above them, and the blank line before them when a blank line
/// or the block's `}` follows, else the blank line after: what is left is
/// laid out as `rivet fmt` lays it out.
fn remove_lines(text: &str, span: Span) -> Option<Vec<(Span, String)>> {
    let (mut start, _) = line_of(text, span.start as usize);
    let (_, mut end) = line_of(text, span.end.saturating_sub(1) as usize);
    while start >= 1 {
        let (ps, pe) = line_of(text, start - 1);
        if !text[ps..pe].trim_start().starts_with("--") {
            break;
        }
        start = ps;
    }
    let next = &text[end..line_of(text, end.min(text.len())).1.max(end)];
    let prev_blank = start >= 1 && {
        let (ps, pe) = line_of(text, start - 1);
        text[ps..pe].trim().is_empty()
    };
    if prev_blank && (next.trim().is_empty() || next.trim_start().starts_with('}')) {
        start = line_of(text, start - 1).0;
    } else if !next.is_empty() && next.trim().is_empty() {
        end += next.len();
    }
    Some(vec![(
        Span {
            start: start as u32,
            end: end as u32,
        },
        String::new(),
    )])
}

/// `let x = f()` becomes `f()`.
fn unname(text: &str, name: Span) -> Option<Vec<(Span, String)>> {
    let (start, end) = line_of(text, name.start as usize);
    let head = &text[start..name.start as usize];
    let word = head.trim_end();
    if !(word.ends_with("let") || word.ends_with("var")) {
        return None;
    }
    let from = start + indent_of(head).len();
    if from != start + word.len() - 3 {
        return None;
    }
    let after = &text[name.end as usize..end];
    let eq = after.find('=')?;
    if after[eq + 1..].starts_with('=') {
        return None;
    }
    let rest = &after[eq + 1..];
    let gap = rest.len() - rest.trim_start_matches([' ', '\t']).len();
    let to = name.end as usize + eq + 1 + gap;
    Some(vec![(
        Span {
            start: from as u32,
            end: to as u32,
        },
        String::new(),
    )])
}

/// The edit that has a file `use module.{name}`: the name in the braces it
/// has for that file, in order, or a line of its own. `Way as MoveWay` takes
/// the place of a `Way` already in the braces.
pub fn use_name(text: &str, module: &str, name: &str) -> (Span, String) {
    let head = format!("use {module}.{{");
    let mut at = 0;
    for line in text.split_inclusive('\n') {
        if let Some(rest) = line.strip_prefix(&head)
            && let Some(close) = rest.find('}')
        {
            let braces = at + head.len();
            let place = (braces + close) as u32;
            if let Some((bare, _)) = name.split_once(" as ") {
                let mut from = braces;
                for one in rest[..close].split(',') {
                    if one.trim() == bare {
                        let start = from + one.find(bare).unwrap();
                        return (
                            Span {
                                start: start as u32,
                                end: (start + bare.len()) as u32,
                            },
                            name.to_string(),
                        );
                    }
                    from += one.len() + 1;
                }
            }
            let first = rest[..close].trim().is_empty();
            let new = if first {
                name.to_string()
            } else {
                format!(", {name}")
            };
            let span = Span {
                start: place,
                end: place,
            };
            return (span, new);
        }
        at += line.len();
    }
    add_use(text, &format!("{module}.{{{name}}}"))
}

/// `use name` after the file's last top-level `use`, or above its first
/// line of code, with a blank line after it when code follows.
fn add_use(text: &str, name: &str) -> (Span, String) {
    let mut last_use = None;
    let mut first_code = None;
    let mut at = 0;
    for line in text.split_inclusive('\n') {
        let t = line.trim_end();
        if t.starts_with("use ") {
            last_use = Some(at + line.len());
        } else if first_code.is_none() && !t.is_empty() && !t.starts_with("--") {
            first_code = Some(at);
        }
        if first_code.is_some() && !t.starts_with("use ") && last_use.is_some() {
            break;
        }
        at += line.len();
    }
    let (place, line) = match (last_use, first_code) {
        (Some(end), _) => (end, format!("use {name}\n")),
        (None, Some(code)) => (code, format!("use {name}\n\n")),
        (None, None) => (text.len(), format!("use {name}\n")),
    };
    let place = place as u32;
    (
        Span {
            start: place,
            end: place,
        },
        line,
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    fn apply(text: &str, edits: Vec<(Span, String)>) -> String {
        let mut out = text.to_string();
        let mut edits = edits;
        edits.sort_by_key(|e| std::cmp::Reverse(e.0.start));
        for (s, t) in edits {
            out.replace_range(s.start as usize..s.end as usize, &t);
        }
        out
    }

    fn span_of(text: &str, what: &str) -> Span {
        let i = text.find(what).unwrap() as u32;
        Span {
            start: i,
            end: i + what.len() as u32,
        }
    }

    #[test]
    fn arms_go_before_the_close() {
        let t = "fn f(s: Side) -> int {\n    match s {\n        Red => 1\n    }\n}\n";
        let m = span_of(t, "match s {\n        Red => 1\n    }");
        let e = edits(t, m, &Fix::Arms(vec!["Blue".into()])).unwrap();
        assert_eq!(
            apply(t, e),
            "fn f(s: Side) -> int {\n    match s {\n        Red => 1\n        Blue => error(\"not written yet\")\n    }\n}\n"
        );
    }

    #[test]
    fn a_value_in_brackets_keeps_them() {
        let is = |t: &str, old: &str| {
            let span = span_of(t, old);
            let fix = Fix::Replace {
                title: String::new(),
                span,
                text: "k is .Truck".into(),
            };
            apply(t, edits(t, span, &fix).unwrap())
        };
        assert_eq!(
            is("a != (k == .Truck)", "(k == .Truck)"),
            "a != (k is .Truck)"
        );
        assert_eq!(is("a and (k) == (b)", "(k) == (b)"), "a and k is .Truck");
        assert!(in_words("not men.any(|man| man.down)"));
        assert!(!in_words("men.any(|man| man.down)"));
    }

    #[test]
    fn a_line_goes_with_a_blank_between_two() {
        let t = "fn f() {\n    print(1)\n\n    let x = 2\n\n    print(3)\n}\n";
        let x = span_of(t, "x");
        let fix = Fix::RemoveLine {
            title: String::new(),
            span: x,
        };
        assert_eq!(
            apply(t, edits(t, x, &fix).unwrap()),
            "fn f() {\n    print(1)\n\n    print(3)\n}\n"
        );
        // A statement over several lines is left alone.
        let t = "fn f() {\n    let x = g(\n        1,\n    )\n}\n";
        let x = span_of(t, "x");
        let fix = Fix::RemoveLine {
            title: String::new(),
            span: x,
        };
        assert_eq!(edits(t, x, &fix), None);
    }

    #[test]
    fn a_value_kept_without_its_name() {
        let t = "fn f() {\n    let spent = shop.buy(2)\n}\n";
        let x = span_of(t, "spent");
        assert_eq!(
            apply(t, edits(t, x, &Fix::Unname(x)).unwrap()),
            "fn f() {\n    shop.buy(2)\n}\n"
        );
    }

    #[test]
    fn a_use_goes_after_the_others() {
        let t = "-- A game.\n\nuse rules.{Side}\n\nfn f() {}\n";
        let e = edits(t, Span::default(), &Fix::Use("signal".into())).unwrap();
        assert_eq!(
            apply(t, e),
            "-- A game.\n\nuse rules.{Side}\nuse signal\n\nfn f() {}\n"
        );
        let t = "-- A game.\n\nfn f() {}\n";
        let e = edits(t, Span::default(), &Fix::Use("signal".into())).unwrap();
        assert_eq!(apply(t, e), "-- A game.\n\nuse signal\n\nfn f() {}\n");
    }

    #[test]
    fn a_struct_says_what_it_is() {
        let is = |t: &str, name: &str| {
            let fix = Fix::Is {
                title: String::new(),
                name: span_of(t, name),
                what: "Iterator".into(),
            };
            edits(t, Span::default(), &fix).map(|e| apply(t, e))
        };
        assert_eq!(
            is("struct Countdown {\n    left: int\n}\n", "Countdown").as_deref(),
            Some("struct Countdown: Iterator {\n    left: int\n}\n")
        );
        assert_eq!(
            is("pub struct Query2[A, B: Priced] {}\n", "Query2").as_deref(),
            Some("pub struct Query2[A, B: Priced]: Iterator {}\n")
        );
        assert_eq!(
            is("struct Ware: Priced {}\n", "Ware").as_deref(),
            Some("struct Ware: Priced + Iterator {}\n")
        );
        // Said already, or a head over several lines: no fix.
        assert_eq!(is("struct Ware: Iterator {}\n", "Ware"), None);
        assert_eq!(is("struct Ware\n{}\n", "Ware"), None);
    }

    #[test]
    fn a_name_replaces_only_a_name() {
        let t = "let a = pkg.Thing";
        let fix = Fix::Replace {
            title: String::new(),
            span: span_of(t, "pkg.Thing"),
            text: "Thong".into(),
        };
        assert_eq!(edits(t, Span::default(), &fix), None);
    }
}

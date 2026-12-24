//! Follows the help of every error in `tests/cases`, as somebody who trusts
//! it would, and checks the program again: the error is to be gone, with none
//! in its place. `HELPS=nil-helps cargo test --test helps -- --nocapture`
//! shows what it did in one case.
//!
//! It follows the fixes the editor offers, and the helps whose words say one
//! edit: a line in place of another, a value in place of what is marked.

use std::path::Path;

use rivet::diag::Diagnostic;
use rivet::editor::fixes::edits;
use rivet::project::{Mistakes, load_files_or_mistakes};
use rivet::source::Span;

/// The program's errors, or why it can't be read.
fn errors(text: &str) -> Vec<Diagnostic> {
    let files = vec![("main.rivet".to_string(), text.to_string())];
    let file = match load_files_or_mistakes(files) {
        Ok(f) => f,
        Err(Mistakes::In(_, diags)) => return diags,
        Err(Mistakes::Io(e)) => panic!("{e}"),
    };
    // The framework's files come first; the case's own is the last read.
    let main = file
        .parts
        .iter()
        .position(|p| p.name == "main.rivet")
        .unwrap();
    let base = file.parts[main].start;
    let diags = rivet::warnings(&file).err().unwrap_or_default();
    diags
        .into_iter()
        .filter(|d| file.part_at(d.span.start) == main)
        .map(|d| {
            d.moved(move |s| Span {
                start: s.start.saturating_sub(base),
                end: s.end.saturating_sub(base),
            })
        })
        .collect()
}

/// The code after the last `: ` of a help, `let n = u.n ?? 0`.
fn code<'a>(help: &'a str, before: &str) -> Option<&'a str> {
    let (_, rest) = help.split_once(before)?;
    let (code, _) = rest.split_once('`')?;
    Some(code)
}

fn replaced(text: &str, at: Span, with: &str) -> String {
    let mut t = text.to_string();
    t.replace_range(at.start as usize..at.end as usize, with);
    t
}

/// The line `at` is on, from its first letter to its end.
fn line_at(text: &str, at: usize) -> (usize, usize) {
    let start = text[..at].rfind('\n').map_or(0, |i| i + 1);
    let end = text[at..].find('\n').map_or(text.len(), |i| at + i);
    let indent = text[start..end].len() - text[start..end].trim_start().len();
    (start + indent, end)
}

/// `line` in place of the line at `at`; one that opens a block takes in the
/// lines after it, to the end of the block they are in.
fn line_put(text: &str, at: (usize, usize), line: &str) -> String {
    let Some(head) = line.strip_suffix("{ ... }") else {
        return format!("{}{line}{}", &text[..at.0], &text[at.1..]);
    };
    let start = text[..at.0].rfind('\n').map_or(0, |i| i + 1);
    let indent = at.0 - start;
    let mut end = text.len();
    let mut from = at.1;
    while let Some(next) = text[from..].strip_prefix('\n') {
        let l = next.split('\n').next().unwrap();
        // What declares at the top of a file goes on after the block.
        let declares = indent == 0
            && ["test(", "struct ", "enum ", "fn ", "on ", "client ", "pub "]
                .iter()
                .any(|w| l.starts_with(w));
        if declares || !l.trim().is_empty() && l.len() - l.trim_start().len() < indent {
            end = from;
            break;
        }
        from += 1 + l.len();
    }
    let rest = &text[at.1..end];
    format!("{}{head}{{{rest}\n}}{}", &text[..at.0], &text[end..])
}

/// The program with a help's words followed, when they say one edit.
fn followed(text: &str, d: &Diagnostic) -> Option<String> {
    let help = d.help.as_deref()?;
    let marked = &text[d.span.start as usize..d.span.end as usize];
    let here = line_at(text, d.span.start as usize);
    if let Some(line) = code(help, "is made: `") {
        // Where the name is made, the last such line above.
        let name = line
            .split(['=', ':'])
            .next()?
            .trim()
            .trim_start_matches("if ");
        let made = text[..here.0].rfind(&format!("{name} ="))?;
        return Some(line_put(text, line_at(text, made), line));
    }
    if let Some(line) = code(help, "handle the nil first: `") {
        let (name, value) = line
            .trim_start_matches("if ")
            .strip_prefix("let ")?
            .split_once(" = ")?;
        let value = value.trim_end_matches(" { ... }");
        let value = value.split(" ?? ").next()?.trim_end_matches('!');
        let read = &text[here.0..here.1];
        let i = (d.span.start as usize - here.0) + marked.find(value)?;
        let read = format!("{}{name}{}", &read[..i], &read[i + value.len()..]);
        let indent = " ".repeat(here.0 - text[..here.0].rfind('\n').map_or(0, |i| i + 1));
        // Only where the line is a whole statement of its own.
        if read.matches(['{', '(']).count() != read.matches(['}', ')']).count() {
            return None;
        }
        let new = match line.strip_suffix("{ ... }") {
            Some(head) => format!("{head}{{\n{indent}    {read}\n{indent}}}"),
            None => format!("{line}\n{indent}{read}"),
        };
        return Some(format!("{}{new}{}", &text[..here.0], &text[here.1..]));
    }
    for (words, bang) in [
        ("a test stops on a nil with `!`: `", '!'),
        ("read through the nil with `?.`: `", '?'),
    ] {
        if let Some(new) = code(help, words) {
            let was = new.replacen(&format!("{bang}."), ".", 1);
            let new = new.trim_end_matches("(...)");
            let was = was.trim_end_matches("(...)");
            let i = here.0 + text[here.0..here.1].find(was)?;
            let at = Span {
                start: i as u32,
                end: (i + was.len()) as u32,
            };
            return Some(replaced(text, at, new));
        }
    }
    for words in [
        "say what it is for a nil: `",
        "needs a number in its place first: `",
        "ask whether it is there: `",
        "nil counts as true: `",
    ] {
        if let Some(new) = code(help, words).filter(|c| !c.ends_with("other")) {
            return Some(replaced(text, d.span, new));
        }
    }
    if let Some(new) = code(help, "ask whether there is none: `") {
        let i = text[..d.span.start as usize].rfind("not ")?;
        return Some(replaced(
            text,
            Span {
                start: i as u32,
                end: d.span.end,
            },
            new,
        ));
    }
    if let Some(line) = code(help, "sure: write `") {
        // In place of the `let`, and the `expect` that asked for it goes.
        let name = line.strip_prefix("let ")?.split(' ').next()?;
        let made = line_at(text, text[..here.0].rfind(&format!("let {name} ="))?);
        let asked = text[made.1..].find(&format!("expect({name} != nil)"))? + made.1;
        let asked = line_at(text, asked);
        let t = format!("{}{}", &text[..asked.0], &text[asked.1..]);
        return Some(line_put(&t, made, line));
    }
    if let Some(new) = code(help, "say what to show for a nil: `") {
        return Some(replaced(text, d.span, new.trim_matches(['{', '}'])));
    }
    if d.message.contains("` lives on the ") && !help.contains("Make it whole") {
        let name = d.message.split('`').nth(1)?;
        let i = [help.rfind(": `"), help.rfind(", `")]
            .into_iter()
            .flatten()
            .max()?;
        let line = code(&help[i + 2..], "`")?;
        let made = [" = ", ": "]
            .iter()
            .flat_map(|e| ["let", "var"].map(|w| format!("{w} {name}{e}")))
            .find_map(|m| text.find(&m))?;
        let at = line_at(text, made);
        // A name of its own beside it, or in its place.
        if line.contains("own_") {
            let t = replaced(text, d.span, &format!("own_{name}"));
            return Some(format!("{}{line}\n{}", &t[..at.0], &t[at.0..]));
        }
        let t = match line.find(" fn ").or(line.starts_with("fn ").then_some(0)) {
            Some(_) => {
                let call = format!("{}()", name.to_lowercase());
                let (before, after) = (&text[..at.1], &text[at.1..]);
                format!("{before}{}", after.replace(name, &call))
            }
            None => text.to_string(),
        };
        return Some(line_put(&t, at, line));
    }
    None
}

/// Two mistakes in one line of the case, of which a help mends the first: the
/// case, its line, and what is told then.
const TWICE: &[(&str, usize, &str)] = &[
    (
        "asset-errors",
        50,
        "`Swing` is `Moves`, and `chop` isn't one of a character's moves",
    ),
    ("asset-errors", 56, "a `Part` can't play an animation"),
    (
        "first-slips",
        45,
        "`??` is for a value that may be nil, and this Vector3 never is",
    ),
    ("method-errors", 49, "expected Set[int], and this is int"),
    // The nil is asked for again below.
    ("test-slips", 30, "string and nil are never equal"),
    // `x == nil and x.up()`: `and` for `or`.
    ("sure-errors", 34, "Man and nil are never equal"),
    ("sure-errors", 38, "Man and nil are never equal"),
];

/// Whether following a help told another mistake: what it says, for each
/// error there wasn't before.
fn worse(before: &[Diagnostic], after: &[Diagnostic], d: &Diagnostic) -> Vec<String> {
    let mut were: Vec<&str> = before.iter().map(|d| d.message.as_str()).collect();
    let i = were.iter().position(|m| *m == d.message).unwrap();
    were.remove(i);
    let mut new = Vec::new();
    for a in after {
        match were.iter().position(|m| *m == a.message) {
            Some(i) => {
                were.remove(i);
            }
            None => new.push(a.message.clone()),
        }
    }
    new
}

#[test]
fn a_help_followed_mends_its_error() {
    let only = std::env::var("HELPS").ok();
    let mut cases: Vec<_> = std::fs::read_dir("../tests/cases")
        .unwrap()
        .flatten()
        .map(|e| e.path())
        .filter(|p| p.extension().is_some_and(|x| x == "err"))
        .map(|p| p.with_extension("rivet"))
        .filter(|p| p.is_file())
        .filter(|p| only.as_ref().is_none_or(|o| stem(p).contains(o.as_str())))
        .collect();
    cases.sort();
    let mut said = String::new();
    let (mut followed_, mut wrong) = (0, 0);
    for path in &cases {
        let text = std::fs::read_to_string(path).unwrap();
        let before = errors(&text);
        for d in &before {
            let fix = d
                .fixes()
                .first()
                .and_then(|f| edits(&text, d.span, f))
                .map(|mut e| {
                    e.sort_by_key(|(s, _)| std::cmp::Reverse(s.start));
                    e.iter()
                        .fold(text.clone(), |t, (s, new)| replaced(&t, *s, new))
                });
            let Some(new) = fix.or_else(|| followed(&text, d)) else {
                continue;
            };
            followed_ += 1;
            let line = text[..d.span.start as usize].matches('\n').count() + 1;
            let mut more = worse(&before, &errors(&new), d);
            // A help that is a line of code alone is what the fix writes.
            let help = d.help.as_deref().unwrap_or_default();
            let line_of_code = help.strip_prefix('`').and_then(|h| h.strip_suffix('`'));
            if let Some(code) = line_of_code
                && !code.contains(['`'])
                && !code.contains("...")
                && !new.contains(code)
            {
                more.push(format!("`{code}` isn't what the fix wrote"));
            }
            more.retain(|m| !TWICE.contains(&(stem(path).as_str(), line, m.as_str())));
            if only.is_some() || !more.is_empty() {
                said.push_str(&format!(
                    "{}:{line}: {}\n  help: {}\n",
                    stem(path),
                    d.message,
                    d.help.as_deref().unwrap_or("none")
                ));
            }
            if only.is_some() {
                let after = std::env::temp_dir().join(format!("{}-{line}.rivet", stem(path)));
                said.push_str(&format!("  followed in {}\n", after.display()));
                std::fs::write(after, &new).unwrap();
            }
            if !more.is_empty() {
                wrong += 1;
                said.push_str(&format!("  then: {}\n", more.join("\n        ")));
            }
        }
    }
    println!("{said}{followed_} helps followed, {wrong} of them to another error");
    assert!(wrong == 0, "{said}{wrong} helps lead to another error");
    assert!(
        only.is_some() || followed_ >= 170,
        "only {followed_} helps were followed"
    );
}

fn stem(p: &Path) -> String {
    p.file_stem().unwrap().to_string_lossy().into_owned()
}

//! The patterns and replacements Luau's `string` functions take, written in
//! the code: each fault is one Luau stops on (`VM/src/lstrlib.cpp`), and only
//! once a text gets that far, so a game can run for weeks before it shows.

use super::*;

/// What is wrong with a pattern, and what to write; `None` when Luau reads it.
fn pattern_fault(p: &str) -> Option<(&'static str, &'static str)> {
    let b = p.as_bytes();
    let mut i = usize::from(b.first() == Some(&b'^'));
    let mut open = 0;
    while i < b.len() {
        match b[i] {
            b'%' => match b.get(i + 1) {
                None => return Some(ENDS),
                Some(b'b') if i + 3 >= b.len() => {
                    return Some((
                        "`%b` takes two characters after it",
                        "`%b()` is from a `(` to the `)` that closes it",
                    ));
                }
                Some(b'b') => i += 4,
                Some(b'f') if b.get(i + 2) != Some(&b'[') => {
                    return Some((
                        "`%f` takes a set after it",
                        "`%f[%w]` is where a word begins",
                    ));
                }
                Some(_) => i += 2,
            },
            b'[' => {
                // The first character of a set is in it, a `]` too.
                i += if b.get(i + 1) == Some(&b'^') { 2 } else { 1 };
                loop {
                    i += match b.get(i) {
                        None => return Some(UNCLOSED),
                        Some(b'%') => 2,
                        Some(_) => 1,
                    };
                    if b.get(i) == Some(&b']') {
                        break;
                    }
                }
                i += 1;
            }
            b'(' => {
                open += 1;
                i += 1;
            }
            b')' if open == 0 => {
                return Some((
                    "this pattern closes a `(` it never opened",
                    "`%)` is a `)` in the text",
                ));
            }
            b')' => {
                open -= 1;
                i += 1;
            }
            _ => i += 1,
        }
    }
    (open > 0).then_some((
        "this pattern opens a `(` and never closes it",
        "`%(` is a `(` in the text",
    ))
}

const ENDS: (&str, &str) = (
    "a `%` in a pattern says what the next character means, and nothing follows this one",
    "`%%` is a percent sign",
);
const UNCLOSED: (&str, &str) = (
    "this pattern opens a set with `[` and never closes it",
    "`%[` is a `[` in the text",
);

/// Where a replacement of `string.gsub` has a `%` that goes with nothing.
fn loose_percents(text: &str) -> Vec<usize> {
    let b = text.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < b.len() {
        if b[i] == b'%' {
            match b.get(i + 1) {
                Some(b'%' | b'0'..=b'9') => i += 1,
                _ => out.push(i),
            }
        }
        i += 1;
    }
    out
}

impl Checker<'_> {
    /// A `string` function's pattern and `gsub`'s replacement, when they are
    /// written out in the call.
    pub(super) fn luau_texts(&mut self, path: &str, args: &[Arg]) {
        let written = |c: &Self, i: usize| match &c.tree.expr(args.get(i)?.value).kind {
            ExprKind::String(text) => Some((text.clone(), args[i].value)),
            _ => None,
        };
        let plain = path == "string.find" && args.len() >= 4;
        let takes = [
            "string.match",
            "string.find",
            "string.gmatch",
            "string.gsub",
        ];
        if !takes.contains(&path) || plain {
            return;
        }
        if let Some((text, at)) = written(self, 1)
            && let Some((what, help)) = pattern_fault(&text)
        {
            self.luau_text(
                at,
                what,
                help,
                if help == ENDS.1 { &[usize::MAX] } else { &[] },
            );
        }
        if path == "string.gsub"
            && let Some((text, at)) = written(self, 2)
        {
            let loose = loose_percents(&text);
            if !loose.is_empty() {
                self.luau_text(
                    at,
                    "a `%` in what `string.gsub` puts in goes before a digit, as in `%1`, or another `%`",
                    ENDS.1,
                    &loose,
                );
            }
        }
    }

    /// Tells a fault of the text at `at`; the fix doubles each `%` that
    /// `loose` counts, `usize::MAX` for the last character.
    fn luau_text(&mut self, at: ExprId, what: &str, help: &str, loose: &[usize]) {
        let span = self.tree.expr(at).span;
        let mut d = Diagnostic::new(span, what);
        let source = self.text_of(at);
        let inside = source
            .strip_prefix('"')
            .and_then(|s| s.strip_suffix('"'))
            .filter(|s| !s.contains('\\') && !s.contains('"'));
        d = match inside {
            Some(text) if !loose.is_empty() => {
                let mut now = String::from("\"");
                for (i, c) in text.char_indices() {
                    now.push(c);
                    if loose.contains(&i) || (loose == [usize::MAX] && i + 1 == text.len()) {
                        now.push('%');
                    }
                }
                now.push('"');
                d.help(format!("{help}: `{now}`")).fix(Fix::Several {
                    title: format!("Write `{now}`"),
                    edits: vec![(span, now)],
                })
            }
            _ => d.help(help),
        };
        self.diags.push(d);
    }
}

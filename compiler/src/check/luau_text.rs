//! The patterns and replacements Luau's `string` functions take, written in
//! the code: each fault is one Luau stops on (`VM/src/lstrlib.cpp`), and only
//! once a text gets that far, so a game can run for weeks before it shows.

use super::*;
use crate::syntax::tree::PatId;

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
            b'[' => match set_end(b, i) {
                Some(end) => i = end,
                None => return Some(UNCLOSED),
            },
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

/// Where the set that opens at `i` is over, past its `]`.
pub(super) fn set_end(b: &[u8], mut i: usize) -> Option<usize> {
    // The first character of a set is in it, a `]` too.
    i += if b.get(i + 1) == Some(&b'^') { 2 } else { 1 };
    loop {
        i += if *b.get(i)? == b'%' { 2 } else { 1 };
        if b.get(i) == Some(&b']') {
            return Some(i + 1);
        }
    }
}

/// Each capture of a pattern, in order: `true` for a place in the text,
/// `()`, and `false` for a piece of it.
pub(crate) fn captures(p: &str) -> Vec<bool> {
    let b = p.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < b.len() {
        match b[i] {
            b'%' if b.get(i + 1) == Some(&b'b') => i += 4,
            b'%' => i += 2,
            b'[' => i = set_end(b, i).unwrap_or(b.len()),
            b'(' => {
                out.push(b.get(i + 1) == Some(&b')'));
                i += 1;
            }
            _ => i += 1,
        }
    }
    out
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

/// The type of a capture.
pub(super) fn capture(at: bool) -> TypeId {
    if at { INT } else { STRING }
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
        } else if path == "string.gmatch"
            && let Some((text, at)) = written(self, 1)
            && text.starts_with('^')
        {
            self.luau_text(
                at,
                "`string.gmatch` looks through the whole text, so a `^` first in its pattern is the character itself",
                "`string.match` looks at the start alone, and `%^` is a `^` in the text",
                &[],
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

    /// `for word in string.gmatch(text, "%a+")`: what each match gives, as
    /// `string.match` does (`pattern_result`), when `list` is that call.
    pub(super) fn each_match(&mut self, list: TExprId) -> Option<TypeId> {
        let TExprKind::Static(path, args) = &self.p.expr(list).kind else {
            return None;
        };
        if path != "string.gmatch" {
            return None;
        }
        let caps = self.written_captures(args);
        Some(match caps.as_deref() {
            None | Some([]) => STRING,
            Some([at]) => capture(*at),
            Some(many) => {
                let parts = many.iter().map(|&at| capture(at)).collect();
                self.p.types.add(Ty::Tuple(parts))
            }
        })
    }

    /// `let words = string.gmatch(text, "%a+")`: only a `for` goes over the
    /// matches, and only where the call is written.
    pub(super) fn unwalked_matches(&mut self, args: &[Arg], given: &[TExprId], call: Span) {
        let names = match self.written_captures(given).map(|c| c.len()) {
            Some(2) => "(key, value)",
            Some(3..) => "(first, second, ...)",
            _ => "found",
        };
        let texts: Vec<String> = args.iter().map(|a| self.text_of(a.value)).collect();
        let text = format!("string.gmatch({})", texts.join(", "));
        self.diags.push(
            Diagnostic::new(
                call,
                "the matches of `string.gmatch` are gone over by a `for`, and aren't a value to keep",
            )
            .help(format!("`for {names} in {text} {{ ... }}`")),
        );
    }

    /// The captures of the pattern in a call's values, when it is written there.
    fn written_captures(&self, args: &[TExprId]) -> Option<Vec<bool>> {
        match &self.p.expr(*args.get(1)?).kind {
            TExprKind::String(pattern) => Some(captures(pattern)),
            _ => None,
        }
    }

    /// Whether `for (a, b) in string.gmatch(...)` names each capture of the
    /// pattern; tells it when not.
    pub(super) fn names_captures(&mut self, pat: PatId, list: TExprId) -> bool {
        let p = self.tree.pat(pat);
        let (PatKind::Tuple(names), TExprKind::Static(_, args)) =
            (&p.kind, &self.p.expr(list).kind)
        else {
            return true;
        };
        let (names, caps) = (names.len(), self.written_captures(args));
        let (what, help) = match caps.map(|c| c.len()) {
            Some(n) if n == names => return true,
            Some(0) => (
                "this pattern captures nothing, so each match is one text".to_string(),
                "`( )` around a piece of the pattern captures it: `\"(%w+)=(%w*)\"` gives `(key, value)`",
            ),
            Some(n) => (
                format!(
                    "this pattern has {n} capture{}, and `for` names {names}",
                    if n == 1 { "" } else { "s" }
                ),
                if n < names {
                    "put `( )` around each piece of the pattern that a name is for: `\"(%w+)=(%w*)\"`"
                } else {
                    "each `( )` in the pattern is a capture, and `_` leaves one out: `for (key, _) in ...`"
                },
            ),
            None => (
                "this pattern isn't written in the call, so each match gives its first capture alone"
                    .to_string(),
                "write the pattern in the call itself: `string.gmatch(line, \"(%w+)=(%w*)\")`",
            ),
        };
        self.diags.push(Diagnostic::new(p.span, what).help(help));
        false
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

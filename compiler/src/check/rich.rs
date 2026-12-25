//! `Rich`: text with Roblox's rich text tags, read as Rivet compiles it.
//!
//! A string written where a `Rich` is wanted is read as rich text: each tag
//! is one Roblox knows, with the attributes it takes, each closed in turn,
//! and each `&` an escape. Roblox (0.751, asked 2026-12-15) shows every tag of
//! a text as written when one is left open, closed out of turn or has a value
//! out of quotes, and leaves out a tag it doesn't know with nothing said, so
//! each of those is an error here. A value put in with `{ }` is shown as
//! itself: a string's `&`, `<`, `>`, `"` and `'` are written as escapes as
//! the game runs (`Builtin::Escape`), so a player's name can't open a tag. A
//! `Rich` put in another goes in as it is, and a `Color3` in an attribute is
//! written `"#ffd700"` (`Builtin::Hex`).

use super::*;

/// One character of a rich string's text, or a `{value}` in it.
#[derive(Clone, Copy)]
enum Item {
    Ch(char),
    Val(ExprId),
}

/// Each tag of Roblox's rich text, with the attributes it takes (creator-docs
/// `ui/rich-text.md`, 2026-12-15).
const TAGS: &[(&str, &[&str])] = &[
    ("b", &[]),
    ("i", &[]),
    ("u", &[]),
    ("s", &[]),
    ("br", &[]),
    ("uppercase", &[]),
    ("uc", &[]),
    ("smallcaps", &[]),
    ("sc", &[]),
    (
        "font",
        &["color", "size", "face", "family", "weight", "transparency"],
    ),
    (
        "stroke",
        &[
            "color",
            "thickness",
            "th",
            "transparency",
            "tr",
            "joins",
            "sizing",
        ],
    ),
    ("mark", &["color", "transparency"]),
];

/// The escapes rich text reads after `&`.
const ESCAPES: &[&str] = &["lt;", "gt;", "amp;", "quot;", "apos;"];

/// What an attribute's value is, written as a `{value}`.
enum AttrKind {
    Colour,
    Number,
    Text,
}

fn attr_kind(attr: &str) -> AttrKind {
    match attr {
        "color" => AttrKind::Colour,
        "size" | "transparency" | "tr" | "thickness" | "th" => AttrKind::Number,
        _ => AttrKind::Text,
    }
}

/// Why an attribute's value written out is one Roblox doesn't read, if it is.
fn bad_value(attr: &str, value: &str) -> Option<String> {
    let number = |v: &str| v.trim().parse::<f64>().ok().filter(|n| n.is_finite());
    let ok = match attr {
        "color" => {
            let hex = value
                .strip_prefix('#')
                .is_some_and(|h| h.len() == 6 && h.chars().all(|c| c.is_ascii_hexdigit()));
            let rgb = value
                .strip_prefix("rgb(")
                .and_then(|r| r.strip_suffix(')'))
                .is_some_and(|r| {
                    let parts: Vec<&str> = r.split(',').collect();
                    parts.len() == 3
                        && parts
                            .iter()
                            .all(|p| p.trim().parse::<u32>().is_ok_and(|n| n <= 255))
                });
            if hex || rgb {
                return None;
            }
            return Some(
                "a colour in rich text is `#` and six hex digits, `'#ffd700'`, `rgb(255, 215, 0)`, or a `Color3` as a value, `color={GOLD}`".into(),
            );
        }
        "size" => value.trim().parse::<u32>().is_ok(),
        "transparency" | "tr" => number(value).is_some_and(|n| (0.0..=1.0).contains(&n)),
        "thickness" | "th" => number(value).is_some_and(|n| n >= 0.0),
        "weight" => {
            let names = [
                "thin",
                "extralight",
                "light",
                "regular",
                "medium",
                "semibold",
                "bold",
                "extrabold",
                "heavy",
            ];
            names.contains(&value.to_ascii_lowercase().as_str())
                || value
                    .parse::<u32>()
                    .is_ok_and(|n| n % 100 == 0 && (100..=900).contains(&n))
        }
        "joins" => matches!(value, "round" | "bevel" | "miter"),
        "sizing" => matches!(value, "fixed" | "scaled"),
        _ => true,
    };
    if ok {
        return None;
    }
    Some(match attr {
        "size" => "a size in rich text is a whole number of pixels: `size='24'`".into(),
        "transparency" | "tr" => {
            "a transparency in rich text is from 0 to 1: `transparency='0.5'`".into()
        }
        "thickness" | "th" => "a thickness in rich text is a number of pixels: `thickness='2'`".into(),
        "weight" => "a weight in rich text is `thin`, `light`, `regular`, `medium`, `semibold`, `bold`, `extrabold` or `heavy`, or 100 to 900 by hundreds".into(),
        "joins" => "a stroke's joins in rich text are `round`, `bevel` or `miter`".into(),
        _ => "a stroke's sizing in rich text is `fixed` or `scaled`".into(),
    })
}

/// The typed pieces of a rich string as they are made.
#[derive(Default)]
struct Out {
    pieces: Vec<Piece>,
    text: String,
}

impl Out {
    fn text(&mut self, s: &str) {
        self.text.push_str(s);
    }

    fn value(&mut self, v: TExprId) {
        if !self.text.is_empty() {
            self.pieces
                .push(Piece::Text(std::mem::take(&mut self.text)));
        }
        self.pieces.push(Piece::Value(v));
    }

    fn done(mut self) -> Vec<Piece> {
        if !self.text.is_empty() {
            self.pieces
                .push(Piece::Text(std::mem::take(&mut self.text)));
        }
        self.pieces
    }
}

impl Checker<'_> {
    /// Whether the place a value goes wants a `Rich`.
    pub(super) fn wants_rich(&self, hint: Option<TypeId>) -> bool {
        hint.is_some_and(|h| self.p.types.strip_optional(h) == RICH)
    }

    /// A value shown in rich text as itself: a string's tags as text,
    /// escaped here when the string is written out.
    /// A block's last value, escaped when it is a string where a `Rich`
    /// is given back.
    pub(super) fn rich_tail(&mut self, v: TExprId, want: TypeId) -> TExprId {
        if self.wants_rich(Some(want)) && self.p.expr(v).ty == STRING {
            self.escaped(v)
        } else if self.wants_rich(Some(want))
            && let Some(shown) = self.shown_line(v)
        {
            shown
        } else {
            v
        }
    }

    pub(super) fn escaped(&mut self, v: TExprId) -> TExprId {
        let span = self.p.expr(v).span;
        if let TExprKind::String(s) = &self.p.expr(v).kind {
            let mut text = String::new();
            for c in s.chars() {
                match c {
                    '&' => text.push_str("&amp;"),
                    '<' => text.push_str("&lt;"),
                    '>' => text.push_str("&gt;"),
                    '"' => text.push_str("&quot;"),
                    '\'' => text.push_str("&apos;"),
                    c => text.push(c),
                }
            }
            return self.p.add(TExprKind::String(text), RICH, span);
        }
        self.p
            .add(TExprKind::Builtin(Builtin::Escape, vec![v]), RICH, span)
    }

    /// A string written where a `Rich` is wanted: its tags read and checked,
    /// its values shown as themselves.
    pub(super) fn rich_text(&mut self, pieces: &[tree::Piece], span: Span) -> TExprId {
        let mut items = Vec::new();
        for piece in pieces {
            match piece {
                tree::Piece::Text(t) => items.extend(t.chars().map(Item::Ch)),
                tree::Piece::Expr(e) => items.push(Item::Val(*e)),
            }
        }
        let mut out = Out::default();
        let mut open: Vec<String> = Vec::new();
        // One message for a text: past the first mistake, what follows may be
        // read wrong.
        let mut wrong = false;
        let mut i = 0;
        while i < items.len() {
            match items[i] {
                Item::Val(e) => {
                    let v = self.rich_value(e);
                    out.value(v);
                    i += 1;
                }
                Item::Ch('&') => {
                    let rest: String = items[i + 1..]
                        .iter()
                        .take(8)
                        .map_while(|x| match x {
                            Item::Ch(c) => Some(*c),
                            Item::Val(_) => None,
                        })
                        .collect();
                    let len = ESCAPES
                        .iter()
                        .find(|e| rest.starts_with(*e))
                        .map(|e| e.len())
                        .or_else(|| numeric_escape(&rest));
                    match len {
                        Some(n) => {
                            out.text("&");
                            out.text(&rest[..n]);
                            i += 1 + n;
                        }
                        None => {
                            if !wrong {
                                self.diags.push(unknown_escape(span, &rest));
                                wrong = true;
                            }
                            out.text("&amp;");
                            i += 1;
                        }
                    }
                }
                Item::Ch('<') => {
                    match self.rich_tag(&items, i, &mut out, &mut open, span, wrong) {
                        Some(next) => i = next,
                        None => {
                            wrong = true;
                            // Past a tag that can't be read, the rest is text.
                            i = items.len();
                        }
                    }
                }
                Item::Ch(c) => {
                    out.text.push(c);
                    i += 1;
                }
            }
        }
        if let Some(tag) = open.last()
            && !wrong
        {
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("`<{tag}>` is never closed, and Roblox shows every tag of a rich text that leaves one open as written"),
                )
                .help(format!("close it where it ends: `</{tag}>`")),
            );
        }
        self.p.add(TExprKind::Interp(out.done()), RICH, span)
    }

    /// A `{value}` in rich text's words: a `Rich` as it is, a number or a
    /// bool as Luau writes it, anything else as its text, escaped.
    fn rich_value(&mut self, e: ExprId) -> TExprId {
        let v = self.interp_value(e, true);
        if let Some(shown) = self.shown_line(v) {
            return shown;
        }
        let ty = self.p.expr(v).ty;
        match self.p.types.get(ty) {
            Ty::Rich | Ty::Int | Ty::Number | Ty::Bool | Ty::Error => v,
            _ => {
                let text = self.shown_text(v);
                self.escaped(text)
            }
        }
    }

    /// The tag that starts at `items[at]`, a `<`, written to `out`; the place
    /// after it, or `None` when it can't be read.
    fn rich_tag(
        &mut self,
        items: &[Item],
        at: usize,
        out: &mut Out,
        open: &mut Vec<String>,
        span: Span,
        told: bool,
    ) -> Option<usize> {
        let ch = |i: usize| match items.get(i) {
            Some(Item::Ch(c)) => Some(*c),
            _ => None,
        };
        let mut i = at + 1;
        // A comment: `<!-- ... -->`, left as written.
        if (0..3).all(|k| ch(i + k) == Some(['!', '-', '-'][k])) {
            let mut j = i + 3;
            while j < items.len() {
                if ch(j) == Some('-') && ch(j + 1) == Some('-') && ch(j + 2) == Some('>') {
                    for item in &items[at..j + 3] {
                        if let Item::Ch(c) = item {
                            out.text.push(*c);
                        }
                    }
                    return Some(j + 3);
                }
                if let Item::Val(e) = items[j] {
                    let s = self.tree.expr(e).span;
                    self.error(s, "a comment in rich text is written out, without values");
                    return None;
                }
                j += 1;
            }
            if !told {
                self.diags.push(
                    Diagnostic::new(span, "a comment in rich text ends with `-->`")
                        .help("`<!-- a note -->`"),
                );
            }
            return None;
        }
        let closing = ch(i) == Some('/');
        if closing {
            i += 1;
        }
        let mut name = String::new();
        while let Some(c) = ch(i)
            && c.is_ascii_alphabetic()
        {
            name.push(c);
            i += 1;
        }
        if name.is_empty() {
            if let Some(Item::Val(e)) = items.get(i) {
                let s = self.tree.expr(*e).span;
                self.error(
                    s,
                    "a tag's name in rich text is written out, `<b>`, not a value",
                );
                return None;
            }
            if !told {
                self.diags.push(
                    Diagnostic::new(span, "`<` starts a tag in rich text")
                        .help("`&lt;` writes `<`: `\"10 &lt; 100\"`"),
                );
            }
            return None;
        }
        let lower = name.to_ascii_lowercase();
        let Some((tag, attrs)) = TAGS.iter().find(|(t, _)| *t == lower) else {
            if !told {
                let mut d = Diagnostic::new(
                    span,
                    format!(
                        "rich text has no tag `<{name}>`, and Roblox leaves out a tag it doesn't know with nothing said"
                    ),
                );
                if let Some(near) = Self::nearest(&lower, TAGS.iter().map(|(t, _)| *t)) {
                    d = d.did_you_mean(format!("<{near}>"));
                } else {
                    d = d.help("its tags are `b`, `i`, `u`, `s`, `br`, `font`, `stroke`, `mark`, `uppercase` (`uc`) and `smallcaps` (`sc`)");
                }
                self.diags.push(d);
            }
            return None;
        };
        if name != lower {
            if !told {
                self.diags.push(
                    Diagnostic::new(
                        span,
                        format!("rich text's tags are written in lower case: `<{lower}>`"),
                    )
                    .help(format!("`<{}{lower}>`", if closing { "/" } else { "" })),
                );
            }
            return None;
        }
        if closing {
            if ch(i) != Some('>') {
                if !told {
                    self.diags.push(
                        Diagnostic::new(
                            span,
                            format!("`</{tag}>` closes a tag in rich text, and holds nothing else"),
                        )
                        .help(format!("`</{tag}>`")),
                    );
                }
                return None;
            }
            match open.last() {
                Some(top) if top == tag => {
                    open.pop();
                }
                Some(top) => {
                    if !told {
                        self.diags.push(
                            Diagnostic::new(
                                span,
                                format!("`</{tag}>` closes `<{tag}>` while `<{top}>` is open inside it, and Roblox shows every tag of this rich text as written"),
                            )
                            .help(format!("close the last opened first: `</{top}></{tag}>`")),
                        );
                    }
                    return None;
                }
                None => {
                    if !told {
                        self.diags.push(
                            Diagnostic::new(
                                span,
                                format!(
                                    "`</{tag}>` closes a tag that isn't open in this rich text"
                                ),
                            )
                            .help(format!("open it first: `<{tag}>...</{tag}>`")),
                        );
                    }
                    return None;
                }
            }
            out.text(&format!("</{tag}>"));
            return Some(i + 1);
        }
        out.text(&format!("<{tag}"));
        let mut seen: Vec<String> = Vec::new();
        loop {
            let mut spaced = false;
            while ch(i).is_some_and(|c| c == ' ') {
                i += 1;
                spaced = true;
            }
            match ch(i) {
                Some('>') if *tag == "br" => {
                    if !told {
                        self.diags.push(
                            Diagnostic::new(
                                span,
                                "`<br>` stands alone in rich text, and closes itself",
                            )
                            .help("`<br/>`"),
                        );
                    }
                    return None;
                }
                Some('>') => {
                    out.text(">");
                    open.push(tag.to_string());
                    return Some(i + 1);
                }
                Some('/') if ch(i + 1) == Some('>') => {
                    if *tag != "br" {
                        if !told {
                            self.diags.push(
                                Diagnostic::new(span, format!("`<{tag}/>` closes itself in rich text, and only `<br/>` does"))
                                    .help(format!("`<{tag}>...</{tag}>`")),
                            );
                        }
                        return None;
                    }
                    out.text("/>");
                    return Some(i + 2);
                }
                Some(c) if c.is_ascii_alphabetic() && spaced => {
                    let mut attr = String::new();
                    while let Some(c) = ch(i)
                        && c.is_ascii_alphabetic()
                    {
                        attr.push(c);
                        i += 1;
                    }
                    if !attrs.contains(&attr.as_str()) {
                        if !told {
                            let takes = if attrs.is_empty() {
                                format!("`<{tag}>` takes none")
                            } else {
                                let names: Vec<String> =
                                    attrs.iter().map(|a| format!("`{a}`")).collect();
                                format!("`<{tag}>` takes {}", names.join(", "))
                            };
                            self.diags.push(
                                Diagnostic::new(
                                    span,
                                    format!("`<{tag}>` takes no `{attr}` in rich text"),
                                )
                                .help(takes),
                            );
                        }
                        return None;
                    }
                    if seen.contains(&attr) {
                        if !told {
                            self.error(span, format!("`{attr}` is given twice in `<{tag}>`"));
                        }
                        return None;
                    }
                    seen.push(attr.clone());
                    if ch(i) != Some('=') {
                        if !told {
                            self.diags.push(
                                Diagnostic::new(
                                    span,
                                    format!(
                                        "`{attr}` in rich text is given a value: `{attr}='...'`"
                                    ),
                                )
                                .help(format!("`<{tag} {attr}='...'>`")),
                            );
                        }
                        return None;
                    }
                    i += 1;
                    out.text(&format!(" {attr}=\""));
                    match items.get(i) {
                        Some(Item::Val(e)) => {
                            let v = self.rich_attr(*e, &attr);
                            out.value(v);
                            i += 1;
                        }
                        Some(Item::Ch(q)) if *q == '"' || *q == '\'' => {
                            let q = *q;
                            i += 1;
                            let mut written = String::new();
                            let mut plain = true;
                            loop {
                                match items.get(i) {
                                    Some(Item::Ch(c)) if *c == q => break,
                                    Some(Item::Ch('"')) => {
                                        out.text("&quot;");
                                        written.push('"');
                                    }
                                    Some(Item::Ch(c)) => {
                                        out.text.push(*c);
                                        written.push(*c);
                                    }
                                    Some(Item::Val(e)) => {
                                        plain = false;
                                        let alone = written.is_empty()
                                            && matches!(items.get(i + 1), Some(Item::Ch(c)) if *c == q);
                                        let v = self.rich_quoted(*e, &attr, alone, told);
                                        out.value(v);
                                    }
                                    None => {
                                        if !told {
                                            self.diags.push(
                                                Diagnostic::new(span, format!("`{attr}`'s value in rich text has no closing `{q}`"))
                                                    .help(format!("`{attr}={q}...{q}`")),
                                            );
                                        }
                                        return None;
                                    }
                                }
                                i += 1;
                            }
                            i += 1;
                            if plain && let Some(why) = bad_value(&attr, &written) {
                                if !told {
                                    self.diags.push(Diagnostic::new(span, why));
                                }
                                return None;
                            }
                        }
                        _ => {
                            if !told {
                                self.diags.push(
                                    Diagnostic::new(
                                        span,
                                        format!("`{attr}`'s value in rich text is in quotes or a `{{value}}`, and Roblox shows every tag of the text as written otherwise"),
                                    )
                                    .help(format!("`{attr}='...'`, or `{attr}={{value}}`")),
                                );
                            }
                            return None;
                        }
                    }
                    out.text("\"");
                }
                _ => {
                    if !told {
                        self.diags.push(
                            Diagnostic::new(span, format!("`<{tag}` in rich text ends with `>`, and holds attributes after a space"))
                                .help(format!("`<{tag}>`, or `<{tag} color='#ffd700'>` where it takes one")),
                        );
                    }
                    return None;
                }
            }
        }
    }

    /// A `{value}` inside an attribute's quotes: as one inside a string,
    /// but a `Color3` in a `color` is `#ffd700` as it is out of quotes, the
    /// way Luau writes it, `color='{JOINED}'`, would otherwise write
    /// `tostring`'s `0.39, 0.81, 0.39`, which Roblox leaves out with nothing
    /// said. With other text in the quotes, `'#{JOINED}'`, it is an error.
    fn rich_quoted(&mut self, e: ExprId, attr: &str, alone: bool, told: bool) -> TExprId {
        let v = self.interp_value(e, true);
        let colour = api().datatype_index["Color3"] as u32;
        if attr != "color"
            || !matches!(self.p.types.get(self.p.expr(v).ty), Ty::Data(d, _) if *d == colour)
        {
            return self.attr_text(v);
        }
        let span = self.p.expr(v).span;
        if !alone {
            if !told {
                self.diags.push(
                    Diagnostic::new(span, "a `Color3` in rich text's `color` is written `#ffd700` by itself, so its quotes hold nothing else")
                        .help("`color={colour}`"),
                );
            }
            return v;
        }
        self.p
            .add(TExprKind::Builtin(Builtin::Hex, vec![v]), STRING, span)
    }

    /// An attribute's `{value}`: a colour as `#ffd700`, a number as it is,
    /// anything else as its escaped text. `attr` is empty inside quotes.
    fn rich_attr(&mut self, e: ExprId, attr: &str) -> TExprId {
        match attr_kind(attr) {
            AttrKind::Colour if !attr.is_empty() => {
                let colour = self
                    .p
                    .types
                    .add(Ty::Data(api().datatype_index["Color3"] as u32, Vec::new()));
                let v = self.expr_to(e, colour);
                let span = self.p.expr(v).span;
                self.p
                    .add(TExprKind::Builtin(Builtin::Hex, vec![v]), STRING, span)
            }
            AttrKind::Number if !attr.is_empty() => self.expr_to(e, NUMBER),
            _ => {
                let v = self.interp_value(e, true);
                self.attr_text(v)
            }
        }
    }

    /// A value in an attribute shown as text: a number as it is, anything
    /// else as its escaped text.
    fn attr_text(&mut self, v: TExprId) -> TExprId {
        match self.p.types.get(self.p.expr(v).ty) {
            Ty::Int | Ty::Number | Ty::Bool | Ty::Error => v,
            _ => {
                let text = self.shown_text(v);
                self.escaped(text)
            }
        }
    }
}

/// The length of a numeric escape at the start of `rest`, `#65;` or `#x41;`.
fn numeric_escape(rest: &str) -> Option<usize> {
    let body = rest.strip_prefix('#')?;
    let (digits, hex) = match body.strip_prefix('x') {
        Some(h) => (h, true),
        None => (body, false),
    };
    let n = digits
        .chars()
        .take_while(|c| {
            if hex {
                c.is_ascii_hexdigit()
            } else {
                c.is_ascii_digit()
            }
        })
        .count();
    (n > 0 && digits[n..].starts_with(';')).then_some(1 + usize::from(hex) + n + 1)
}

impl Checker<'_> {
    /// A `{value}` in a string, checked: never `nil`, never a moment's own
    /// number, of a type known here. In a plain string a `Rich` is an error,
    /// since its tags would show as written.
    pub(super) fn interp_value(&mut self, e: ExprId, rich: bool) -> TExprId {
        let v = self.expr(e, None);
        let ty = self.p.expr(v).ty;
        let at = self.p.expr(v).span;
        if self.p.types.get(ty) == &Ty::Nil {
            self.error(at, "a `{value}` in a string is a value, and this is nil");
        } else if matches!(self.p.types.get(ty), Ty::Optional(_)) {
            // A string is often shown to players: a value that may be nil
            // says what to show instead.
            let msg = format!(
                "a `{{value}}` in a string is never nil, and this is {}",
                self.name_of(ty)
            );
            let text = self.text_of(e);
            let inner = self.p.types.strip_optional(ty);
            let other = match self.p.types.get(self.p.types.base(inner)) {
                Ty::Int | Ty::Number => Some("0"),
                Ty::Bool => Some("false"),
                Ty::String => Some("\"none\""),
                _ => None,
            };
            if let Some((_, mut help)) = self.nil_note(v, Some(e), None, false) {
                // In a test `!` would stop it just when there is nothing to
                // show, which is often what the line looks for.
                if matches!(self.leave_here(), Leave::Stop) {
                    help = format!("`print({text})` by itself shows it, nil too");
                } else if let Some(other) = other.filter(|_| text.len() <= 40) {
                    help = format!("say what to show for a nil: `{{{text} ?? {other}}}`");
                }
                self.diags.push(Diagnostic::new(at, msg).help(help));
            }
        } else if ty == MOMENT {
            self.diags.push(
                Diagnostic::new(at, "a `{value}` in a string is never a moment's own number")
                    .help("a moment is shown as the time to it or since it: `{clock_to(ends)}`, from `use rivet.time.{clock_to}`"),
            );
        } else if ty == RICH && !rich {
            self.diags.push(
                Diagnostic::new(at, "a `Rich` in a plain string would show its tags as written")
                    .help("make the string a `Rich` too, where it is given to one: `let line: Rich = \"...\"`"),
            );
        } else if !self.showable(ty) {
            let msg = format!(
                "a `{{value}}` in a string has a known type, and {} is a type parameter here",
                self.name_of(ty)
            );
            self.diags.push(
                Diagnostic::new(at, msg)
                    .help("make it text where the function is called, where its type is known"),
            );
        }
        v
    }
}

/// The error for an `&` that starts no escape rich text has: a name it
/// doesn't know, `&nbsp;`, or an `&` alone.
fn unknown_escape(span: Span, rest: &str) -> Diagnostic {
    let name: String = rest
        .chars()
        .take_while(|c| c.is_ascii_alphanumeric() || *c == '#')
        .collect();
    if !name.is_empty() && rest[name.len()..].starts_with(';') {
        return Diagnostic::new(span, format!("rich text has no escape `&{name};`")).help(
            "its escapes are `&lt;`, `&gt;`, `&amp;`, `&quot;`, `&apos;` and a character's number, `&#65;`",
        );
    }
    Diagnostic::new(span, "`&` starts an escape in rich text")
        .help("`&amp;` writes `&`; `&lt;` and `&gt;` write `<` and `>`")
}

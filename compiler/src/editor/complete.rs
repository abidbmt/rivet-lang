//! What fits at the cursor, the likeliest first. The spot (`spot.rs`) says
//! what kind of word goes there; the checker, given the line with a name in
//! the cursor's place, says which names are in scope there, what a dot
//! follows and which type is wanted; and how often this game, and Rivet's
//! games before it (`usual.txt`), wrote each word in such a spot says which
//! comes first.

use std::collections::{HashMap, HashSet};

use super::analysis::{Analysis, Kind, Meaning, class_member};
use super::repair;
use super::signature;
use super::spot::{Block, Spot, Walk};
use crate::names::{Recv, Sym};
use crate::roblox::api;
use crate::source::Span;
use crate::syntax::lexer::{Tok, Token, lex_partial};
use crate::types::{Ty, TypeId};

/// The name put at the cursor for the checker to find.
const HERE: &str = "rivet_completing";

/// Under this, a word was never written in such a spot.
const UNUSED: f64 = 1e-7;

/// One thing that can be typed.
#[derive(Clone, Debug)]
pub struct Item {
    pub label: String,
    pub kind: Kind,
    /// What it is, on one line.
    pub detail: String,
    /// What is written, when it isn't the label: `size: `.
    pub insert: Option<String>,
    /// Its doc comment.
    pub doc: Option<String>,
    /// Where the name comes from, for a `use` to add.
    pub module: Option<String>,
    /// Something goes right after it, so the editor asks again.
    pub again: bool,
    score: f64,
}

impl Item {
    fn new(label: impl Into<String>, kind: Kind, detail: impl Into<String>) -> Item {
        Item {
            label: label.into(),
            kind,
            detail: detail.into(),
            insert: None,
            doc: None,
            module: None,
            again: false,
            score: 0.0,
        }
    }
}

/// What a program reads as with other text for the asked file: the check, and
/// the file's part.
pub type Check<'a> = dyn Fn(&str, u32) -> Option<(Analysis, usize)> + 'a;

/// What fits at `cursor` in `text`, one file of a program, the likeliest
/// first. `check` checks the program with other text for this file, noting
/// what is at a byte of it; `known` is the last check of the program.
pub fn complete(text: &str, cursor: usize, check: &Check, known: Option<&Analysis>) -> Vec<Item> {
    let bytes = text.as_bytes();
    let word = |b: u8| b.is_ascii_alphanumeric() || b == b'_';
    let mut start = cursor;
    while start > 0 && word(bytes[start - 1]) {
        start -= 1;
    }
    let head = &text[..start];
    let toks = lex_partial(head);
    // In a comment or a string: nothing.
    let read = toks.last().map_or(0, |t| t.span.end as usize);
    let left = head.get(read..).unwrap_or("");
    if left
        .rsplit('\n')
        .next()
        .is_some_and(|l| !l.trim().is_empty())
        || bytes[start..cursor].first().is_some_and(u8::is_ascii_digit)
    {
        return Vec::new();
    }
    let toks: Vec<Token> = toks.into_iter().filter(|t| t.tok != Tok::Eof).collect();
    let mut walk = Walk::new(&toks);
    while walk.at < toks.len() {
        walk.step();
    }
    let spot = walk.spot();
    let mut c = Completer {
        text,
        start,
        toks: &toks,
        walk: &walk,
        spot,
        use_of: Uses::default(),
        items: Vec::new(),
        want: None,
        param: None,
    };
    c.fill(cursor, check, known);
    c.sorted(&text[start..cursor])
}

/// The program checked with the line at `cursor` finished, and how far the
/// file is into the joined text: for a question about a line half written.
pub fn finished(text: &str, cursor: usize, check: &Check) -> Option<(Analysis, u32)> {
    let toks: Vec<Token> = lex_partial(&text[..cursor])
        .into_iter()
        .filter(|t| t.tok != Tok::Eof)
        .collect();
    let mut walk = Walk::new(&toks);
    while walk.at < toks.len() {
        walk.step();
    }
    let c = Completer {
        text,
        start: cursor,
        toks: &toks,
        walk: &walk,
        spot: walk.spot(),
        use_of: Uses::default(),
        items: Vec::new(),
        want: None,
        param: None,
    };
    let (a, part, _) = c.checked(cursor, check)?;
    let base = a.file.parts[part].start;
    Some((a, base))
}

struct Completer<'a> {
    text: &'a str,
    /// Where the word being typed starts.
    start: usize,
    toks: &'a [Token],
    walk: &'a Walk<'a>,
    spot: Spot,
    use_of: Uses,
    items: Vec<Item>,
    /// The name of the type wanted here.
    want: Option<String>,
    /// The name of the value the call takes here.
    param: Option<String>,
}

/// Keywords by where they fit.
const TOP: &[&str] = &[
    "pub", "fn", "let", "var", "struct", "enum", "client", "server", "use", "test", "on", "type",
    "trait", "impl", "entity", "saved", "player", "synced", "remote", "input", "asset", "event",
    "tag", "bench", "story", "spawn", "for", "if", "text",
];
const LINE: &[&str] = &[
    "let", "if", "for", "match", "return", "var", "while", "loop", "break", "continue", "on",
    "spawn", "await", "try", "client", "nil", "true", "false", "self", "not",
];
const VALUE: &[&str] = &[
    "not", "if", "match", "true", "false", "nil", "self", "await", "try", "catch",
];
const NEXT: &[&str] = &["and", "or", "is", "until", "else", "as", "in"];
const MODS: &[&str] = &[
    "fn", "let", "var", "struct", "enum", "type", "trait", "client", "server", "remote", "entity",
    "saved", "synced", "event", "tag", "input", "asset", "player", "test",
];

/// Each `@` word, and what it does.
const AT: &[(&str, &str)] = &[
    (
        "limit",
        "@limit(per_second: 5): how often each player may call a server remote",
    ),
    (
        "latest",
        "@latest: only the newest call of a client remote matters",
    ),
    (
        "sent",
        "@sent(nearest: 1 / 256): how fine a remote sends a field, or @sent(never)",
    ),
    (
        "was",
        "@was(old): the name a save, an attribute or a tag still has",
    ),
    (
        "leaderboard",
        "@leaderboard: a field shown on Roblox's leaderboard",
    ),
    (
        "product",
        "@product(\"250 coins\", robux: 25): a developer product",
    ),
    (
        "private",
        "@private: a field only this file reads and sets",
    ),
    ("native", "@native: compiled to machine code"),
    (
        "keys",
        "@keys(...): the keys and buttons of an input's action",
    ),
    ("track", "@track(.RightHand): where a head or hand is"),
    ("reach", "@reach(4): how far a hand may be from the body"),
    ("rbxassetid", "an asset's id"),
    (
        "file",
        "@file(\"sounds/chime.wav\"): an asset uploaded from a file of the game",
    ),
];

impl Completer<'_> {
    fn fill(&mut self, cursor: usize, check: &Check, known: Option<&Analysis>) {
        match self.spot {
            Spot::New | Spot::At | Spot::Next | Spot::In | Spot::Mods | Spot::Member => {
                if let Some(a) = known {
                    self.use_of.read_all(a, self.text, self.start);
                } else {
                    self.use_of.read(self.text, self.start);
                }
                match self.spot {
                    Spot::At => {
                        for (n, d) in AT {
                            self.items.push(Item::new(*n, Kind::Decorator, *d));
                        }
                    }
                    Spot::Next => self.words(NEXT),
                    Spot::In => self.words(&["in"]),
                    Spot::Mods => self.words(MODS),
                    Spot::Member => self.words(&["fn", "pub"]),
                    Spot::New => {
                        if let Some(a) = known {
                            self.taken(a);
                        }
                    }
                    _ => {}
                }
            }
            Spot::UsePath | Spot::UseName => {
                if let Some(a) = known {
                    self.use_of.read_all(a, self.text, self.start);
                    self.uses(a);
                }
            }
            _ => {
                let found = self.checked(cursor, check);
                let a = match (&found, known) {
                    (Some((a, _, _)), _) => a,
                    (None, Some(a)) => a,
                    _ => return,
                };
                self.use_of.read_all(a, self.text, self.start);
                let at = found.as_ref().map(|f| f.2);
                // A call short of values stops the checker before it reads
                // them: the names are those a line of its own would see.
                let alone = (found.is_some()
                    && a.names.scope.is_none()
                    && matches!(self.spot, Spot::Arg | Spot::Value))
                .then(|| self.alone(check))
                .flatten();
                self.names(a, at, alone.as_ref());
            }
        }
    }

    /// In a pattern's brackets, `Shot(of, number)`: the name the case gives
    /// the value there.
    fn taken(&mut self, a: &Analysis) {
        let f = self.walk.top();
        let around = self.walk.frames.iter().rev().nth(1).map(|f| f.block);
        if f.block == Block::Params
            && f.given.is_empty()
            && matches!(around, Some(Block::Struct | Block::Enum | Block::Methods))
        {
            self.words(&["self"]);
        }
        if f.block != Block::Taken || f.open == 0 {
            return;
        }
        let Tok::Name(case) = &self.toks[f.open - 1].tok else {
            return;
        };
        for e in &a.program.enums {
            for c in e.cases.iter().filter(|c| c.name == *case) {
                if let Some((n, t)) = c.fields.get(f.given.len()).filter(|f| !f.0.is_empty()) {
                    let line = format!("{n}: {}", a.program.types.name(*t));
                    self.items.push(Item::new(n.clone(), Kind::Variable, line));
                }
            }
        }
        self.words(&["_"]);
    }

    /// The program checked with a name in place of the line the cursor is on.
    fn alone(&self, check: &Check) -> Option<Analysis> {
        let start = self.toks.get(self.walk.line)?.span.start as usize;
        let next = self.text[self.start..]
            .find('\n')
            .map_or(self.text.len(), |i| self.start + i);
        let text = format!("{}{}", &self.text[..start], &self.text[next..]);
        let toks = &self.toks[..self.walk.line];
        let mut walk = Walk::new(toks);
        while walk.at < toks.len() {
            walk.step();
        }
        let c = Completer {
            text: &text,
            start,
            toks,
            walk: &walk,
            spot: Spot::Line,
            use_of: Uses::default(),
            items: Vec::new(),
            want: None,
            param: None,
        };
        let (a, _, _) = c.checked(start, check)?;
        a.names.scope.is_some().then_some(a)
    }

    /// The program checked with a name at the cursor, its part, and the name's
    /// byte in the joined text.
    fn checked(&self, cursor: usize, check: &Check) -> Option<(Analysis, usize, u32)> {
        let (new, at) = self.whole(cursor)?;
        let (a, part) = check(&new, at)?;
        if !a.parsed {
            return None;
        }
        let at = a.file.parts[part].start + at;
        Some((a, part, at))
    }

    /// The file's text with a name at the cursor, made to parse there.
    fn whole(&self, cursor: usize) -> Option<(String, u32)> {
        let text = self.text;
        let word = |b: &u8| b.is_ascii_alphanumeric() || *b == b'_';
        let end = cursor
            + text.as_bytes()[cursor..]
                .iter()
                .take_while(|b| word(b))
                .count();
        let line = text[..self.start].rfind('\n').map_or(0, |i| i + 1);
        let next = text[end..].find('\n').map_or(text.len(), |i| end + i);
        let head = format!("{}{HERE}", &text[..self.start]);
        // What closes the brackets still open, innermost first.
        let close = |from: usize, blocks: bool| -> String {
            let mut out = String::new();
            for f in self.walk.frames[1..].iter().rev() {
                let c = match text.as_bytes()[f.span.start as usize] {
                    b'(' => ')',
                    b'[' => ']',
                    b'{' => '}',
                    _ => break,
                };
                if (f.span.start as usize) < from || (c == '}' && !blocks) {
                    break;
                }
                out.push(c);
            }
            out
        };
        let after_all = repair::next_after(text, self.start).max(next);
        let tails = [
            text[end..].to_string(),
            format!("{}{}", close(line, true), &text[next..]),
            format!("{}{}", close(0, false), &text[next..]),
            format!("{}\n{}", close(0, true), &text[after_all..]),
        ];
        let after: &[&str] = match self.spot {
            Spot::Pattern => &[" => nil", ""],
            Spot::Arg => &["", ": nil"],
            _ => &[""],
        };
        // What the line still needs, after the brackets that close in it:
        // `if near.d` and a block.
        let round = self.walk.frames[1..]
            .iter()
            .rev()
            .take_while(|f| text.as_bytes()[f.span.start as usize] != b'{')
            .count();
        let with = |tail: &str, more: &str, block: &str| {
            let closed = tail
                .bytes()
                .take(round)
                .take_while(|b| matches!(b, b')' | b']'))
                .count();
            let (now, rest) = tail.split_at(closed);
            format!("{head}{more}{now}{block}{rest}")
        };
        // The declaration the cursor is in, to try each on alone.
        let from = repair::declared_at(text, self.start);
        let at = self.start as u32 + 1;
        let mut blocks = ["", ",", " {}", " = nil", " => nil", "| nil"];
        if self.spot == Spot::Type {
            // `var all: [Hit]` alone isn't looked into.
            blocks.swap(0, 3);
        }
        for tail in &tails {
            for more in after {
                for block in blocks {
                    let new = with(tail, more, block);
                    let to = repair::next_after(&new, self.start);
                    if crate::syntax::parse(&new[from..to]).is_ok() {
                        return Some((new, at));
                    }
                }
            }
        }
        // Other lines are broken too: they go, and this one stays.
        for tail in &tails[1..3] {
            for block in &blocks[..4] {
                let new = with(tail, after[0], block);
                if repair::repair(&new).is_none_or(|r| {
                    r.text
                        .get(self.start..)
                        .is_some_and(|t| t.starts_with(HERE))
                }) {
                    return Some((new, at));
                }
            }
        }
        Some((with(&tails[1], after[0], ""), at))
    }

    fn words(&mut self, words: &[&str]) {
        for w in words {
            self.items.push(Item::new(*w, Kind::Keyword, ""));
        }
    }

    /// The files a `use` can name, or the names one can take from a file.
    fn uses(&mut self, a: &Analysis) {
        let here = self.walk.frames.last().map_or(0, |f| f.open);
        let upto = if self.spot == Spot::UseName {
            here
        } else {
            self.toks.len()
        };
        let from = self.toks[..upto]
            .iter()
            .rposition(|t| t.tok == Tok::Use)
            .map_or(0, |i| i + 1);
        let mut path: Vec<&str> = Vec::new();
        for t in &self.toks[from..upto] {
            if let Tok::Name(n) = &t.tok {
                path.push(n);
            }
        }
        if self.spot == Spot::UseName {
            let module = path.join(".");
            let taken: HashSet<&str> = self.toks[here..]
                .iter()
                .filter_map(|t| match &t.tok {
                    Tok::Name(n) => Some(n.as_str()),
                    _ => None,
                })
                .collect();
            // Names this file says and nothing gives it.
            let missing = self.unknown(a);
            for (name, kind, line, doc) in public(a, &module) {
                if taken.contains(name.as_str()) {
                    continue;
                }
                let mut it = Item::new(name.clone(), kind, line);
                it.doc = doc;
                it.score = if missing.contains(&name) { 4.0 } else { 0.0 };
                self.items.push(it);
            }
            return;
        }
        let mut seen = HashSet::new();
        let files = a.file.parts.iter().map(|p| p.module.clone()).chain(
            crate::framework::FILES
                .iter()
                .map(|(f, _)| crate::source::module_of(f)),
        );
        for m in files {
            let steps: Vec<&str> = m.split('.').collect();
            if m == "main"
                || steps.len() <= path.len()
                || steps[..path.len()] != path[..]
                || crate::framework::GIVEN
                    .iter()
                    .any(|g| crate::source::module_of(g) == m)
            {
                continue;
            }
            let step = steps[path.len()];
            let last = steps.len() == path.len() + 1;
            if seen.insert(step.to_string()) {
                let what = if last {
                    format!("{}.rivet", m.replace('.', "/"))
                } else {
                    format!("the folder {step}/")
                };
                self.items.push(Item::new(step, Kind::Namespace, what));
            }
        }
        if !path.is_empty() {
            let module = path.join(".");
            for (name, kind, line, doc) in public(a, &module) {
                if seen.insert(name.clone()) {
                    let mut it = Item::new(name, kind, line);
                    it.doc = doc;
                    self.items.push(it);
                }
            }
        }
    }

    /// The names of this file that nothing in it, and none of its `use`s,
    /// gives it.
    fn unknown(&self, a: &Analysis) -> HashSet<String> {
        let mut out = HashSet::new();
        for d in &a.diags {
            let text = &a.file.text;
            if let Some(n) = text.get(d.span.start as usize..d.span.end as usize)
                && n.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_')
            {
                out.insert(n.to_string());
            }
        }
        out
    }

    /// What fits where a value, a type, a member or a pattern goes.
    fn names(&mut self, a: &Analysis, at: Option<u32>, alone: Option<&Analysis>) {
        let p = &a.program;
        let want = at.and(a.names.want).and_then(|(_, t)| t);
        if let Some(t) = want.filter(|&t| !p.types.has_param(t)) {
            let t = p.types.strip_optional(t);
            if !matches!(p.types.get(t), Ty::Error | Ty::Any | Ty::Nil | Ty::Unit) {
                self.want = Some(p.types.name(t));
            }
        }
        let recv = at.and_then(|at| {
            a.names
                .members
                .iter()
                .rev()
                .find(|(sp, _)| sp.start <= at && at <= sp.end)
                .map(|&(_, r)| r)
        });
        match self.spot {
            Spot::Dot | Spot::Case => {
                match recv {
                    Some(r) => {
                        self.members(a, r);
                        self.open(a, r, at);
                    }
                    // `@keys(.W)`
                    None if self.callee() == Some("keys") => {
                        if let Some(&e) = api().enum_index.get("KeyCode") {
                            self.members(a, Recv::RobloxEnum(e));
                        }
                    }
                    // `.X` where nothing says its enum: every enum's cases.
                    None if self.spot == Spot::Case => {
                        for e in 0..p.enums.len() as u32 {
                            self.cases(a, e, "");
                        }
                    }
                    None => {}
                }
                if self.items.is_empty() && self.before() == Some("Moment") {
                    let line = "Moment.now() -> Moment".to_string();
                    self.items.push(Item::new("now", Kind::Function, line));
                }
                // An input struct's action, or a struct's own function, half
                // written: `Keys.fire` with no `.GetState()`.
                if self.items.is_empty()
                    && let Some(s) = self.struct_named(a, at)
                {
                    self.members(a, Recv::Struct(s));
                    for (i, f) in p.structs[s as usize].fields.iter().enumerate() {
                        let sym = Sym::Field(s, i as u32);
                        if a.member_sym(Recv::Struct(s), &f.0) == Some(sym) {
                            let line = a.describe(&Meaning::Own(sym));
                            let mut it = Item::new(f.0.clone(), Kind::Property, line);
                            it.doc = a.doc(sym);
                            self.items.push(it);
                        }
                    }
                }
                return;
            }
            Spot::Pattern => {
                match recv {
                    Some(r) => self.members(a, r),
                    None => {
                        if let Some(Ty::OwnEnum(e, _)) = self.matched(a, at) {
                            self.cases(a, e, "");
                        }
                    }
                }
                self.uncovered();
                if self.items.is_empty() {
                    self.words(&["true", "false", "nil"]);
                }
                self.words(&["_"]);
                return;
            }
            Spot::Type => {
                self.scope(a);
                self.words(&["fn"]);
                return;
            }
            _ => {}
        }
        let mut names_only = false;
        if self.spot == Spot::Arg {
            names_only = self.call(a, at);
        }
        if let Some(Spot::Arg | Spot::Value) = Some(self.spot)
            && let Some(t) = want
        {
            match p.types.get(p.types.strip_optional(t)) {
                Ty::OwnEnum(e, _) => self.cases(a, *e, "."),
                Ty::Enum(e) => {
                    let e = &api().enums[*e as usize];
                    for (n, _) in &e.items {
                        let mut it = Item::new(
                            format!(".{n}"),
                            Kind::EnumMember,
                            format!("Enum.{}.{n}", e.name),
                        );
                        it.score = 0.02;
                        self.items.push(it);
                    }
                }
                _ => {}
            }
        }
        if names_only {
            return;
        }
        if at.is_some() && a.names.scope.is_some() {
            self.scope(a);
        } else if let Some(a) = alone {
            self.scope(a);
        } else {
            for (n, k, d) in super::server::top_names(a) {
                if k != Kind::Keyword {
                    self.items.push(Item::new(n, k, d));
                }
            }
        }
        match self.spot {
            Spot::Top => {
                self.words(TOP);
            }
            Spot::Line => self.words(LINE),
            _ => self.words(VALUE),
        }
        match self.toks.last().map(|t| &t.tok) {
            Some(Tok::QQ) => self.words(&["return", "break", "continue"]),
            Some(Tok::If | Tok::While) => self.words(&["let"]),
            _ => {}
        }
        self.elsewhere(a);
    }

    /// The type of what the `match` round the cursor looks at.
    fn matched(&self, a: &Analysis, at: Option<u32>) -> Option<Ty> {
        let at = at?;
        let f = self.walk.top();
        let open = f.open;
        let from = self.toks[..open]
            .iter()
            .rposition(|t| t.tok == Tok::Match)?
            + 1;
        let base = at - (self.start as u32 + 1);
        let span = Span {
            start: self.toks.get(from)?.span.start + base,
            end: self.toks[open - 1].span.end + base,
        };
        let e = a.program.exprs.iter().rev().find(|e| e.span == span)?;
        let types = &a.program.types;
        Some(types.get(types.strip_optional(e.ty)).clone())
    }

    /// Takes out the cases the `match` has an arm for.
    fn uncovered(&mut self) {
        let mut covered = HashSet::new();
        let open = self.walk.top().open;
        let mut depth = 0;
        let mut starts = true;
        for t in &self.toks[open + 1..] {
            match &t.tok {
                Tok::LBrace | Tok::LParen | Tok::LBracket => depth += 1,
                Tok::RBrace | Tok::RParen | Tok::RBracket => depth -= 1,
                Tok::Newline if depth == 0 => starts = true,
                Tok::FatArrow if depth == 0 => starts = false,
                Tok::Name(n) if depth == 0 && starts => {
                    covered.insert(n.clone());
                }
                _ => {}
            }
        }
        self.items.retain(|i| !covered.contains(&i.label));
    }

    fn cases(&mut self, a: &Analysis, e: u32, dot: &str) {
        for (n, k, d) in a.members_of(Recv::OwnEnum(e)) {
            if k == Kind::EnumMember {
                let mut it = Item::new(format!("{dot}{n}"), k, d);
                it.score = 0.1;
                self.items.push(it);
            }
        }
    }

    fn members(&mut self, a: &Analysis, r: Recv) {
        for (n, k, d) in a.members_of(r) {
            let doc = a.member_sym(r, &n).and_then(|s| a.doc(s));
            let mut it = Item::new(n, k, d);
            it.doc = doc;
            self.items.push(it);
        }
    }

    /// Leaves out the fields only another file may name.
    fn open(&mut self, a: &Analysis, r: Recv, at: Option<u32>) {
        self.items.retain(|it| match a.member_sym(r, &it.label) {
            Some(Sym::Field(s, i)) => a.open_field(s, i, at),
            _ => true,
        });
    }

    /// The names of the values the open call takes, those still to be given
    /// first. Whether nothing but a name goes here.
    fn call(&mut self, a: &Analysis, at: Option<u32>) -> bool {
        let f = self.walk.top();
        let Some(call) = signature::call_at(&self.text[..self.start], self.start as u32) else {
            return false;
        };
        let given: HashSet<&str> = f.given.iter().flatten().map(String::as_str).collect();
        let placed = f.given.iter().take_while(|g| g.is_none()).count();
        let callee = at.map(|at| at - (self.start as u32 + 1) + call.callee.start);
        let add = |c: &mut Self, name: &str, detail: String, score: f64, doc| {
            let mut it = Item::new(name, Kind::Property, detail);
            it.insert = Some(format!("{name}: "));
            it.again = true;
            it.score = score;
            it.doc = doc;
            c.items.push(it);
        };
        let meaning = callee.and_then(|c| a.meaning_at(c)).map(|(_, m)| m);
        // An Instance: what can be set on it.
        if !matches!(meaning, Some(Meaning::Own(_)))
            && call.receiver.is_none()
            && let Some(c) = api().class(&call.name)
            && api().classes[c].creatable
        {
            for n in api().member_names(c) {
                if given.contains(n) {
                    continue;
                }
                if let Some((Kind::Property, d)) = class_member(c, n) {
                    add(self, n, d, 0.0, None);
                }
            }
            return true;
        }
        let mut only = f.given.iter().any(Option::is_some);
        match meaning {
            Some(Meaning::Own(Sym::Struct(s))) => {
                let d = &a.program.structs[s as usize];
                for (i, (n, t, default)) in d.fields.iter().enumerate() {
                    if given.contains(n.as_str()) || !a.open_field(s, i as u32, at) {
                        continue;
                    }
                    let ty = a.program.types.name(*t);
                    let (needed, tail) = match default {
                        None => (3.0 - i as f64 * 0.01, ""),
                        Some(_) => (0.0, " = ..."),
                    };
                    let doc = a.doc(Sym::Field(s, i as u32));
                    add(self, n, format!("{n}: {ty}{tail}"), needed, doc);
                }
                only = true;
            }
            Some(Meaning::Own(sym)) => {
                for sig in signature::of(a, sym, &call) {
                    if !only && let Some(p) = sig.params.get(placed) {
                        self.param = Some(p.name.clone());
                        if self.want.is_none() {
                            let t = utf16_part(&sig.label, p.from, p.to);
                            self.want = t.split_once(": ").map(|(_, t)| {
                                t.trim_end_matches(" = ...").trim_end_matches('?').into()
                            });
                        }
                    }
                    for (i, p) in sig.params.iter().enumerate().skip(placed) {
                        if p.name.is_empty() || given.contains(p.name.as_str()) {
                            continue;
                        }
                        let text = utf16_part(&sig.label, p.from, p.to);
                        // A value with a default is often named, the others
                        // are given by their place.
                        let score = match (text.contains(" = ..."), only) {
                            (true, _) => 0.05,
                            (false, true) => 1.0 - i as f64 * 0.01,
                            (false, false) => continue,
                        };
                        add(self, &p.name, text, score, None);
                    }
                }
            }
            Some(Meaning::Roblox(_, d)) => {
                if let Some(p) = signature::from_text(d.lines().next().unwrap_or(""))
                    .and_then(|s| s.params.into_iter().nth(placed))
                {
                    self.param = Some(p.name);
                }
            }
            // An `@` word's, or a function's nothing says more of: the names
            // others gave it.
            None => {
                let names = self.use_of.given_to(&call.name);
                for n in names {
                    if !given.contains(n.as_str()) {
                        add(self, &n, n.clone(), 0.0, None);
                    }
                }
            }
        }
        only
    }

    /// The struct whose name is before the dot.
    fn struct_named(&self, a: &Analysis, at: Option<u32>) -> Option<u32> {
        a.structs_named(self.before()?, at).first().copied()
    }

    /// The name before the `.` the cursor is after.
    fn before(&self) -> Option<&str> {
        match &self.toks[self.toks.len().checked_sub(2)?].tok {
            Tok::Name(n) => Some(n),
            _ => None,
        }
    }

    /// The name before the open `(`.
    fn callee(&self) -> Option<&str> {
        let f = self.walk.top();
        match self.toks.get(f.open.checked_sub(1)?).map(|t| &t.tok) {
            Some(Tok::Name(n)) => Some(n),
            _ => None,
        }
    }

    /// The names in scope at the cursor.
    fn scope(&mut self, a: &Analysis) {
        let p = &a.program;
        for (n, k, d) in a.scope_names() {
            if k == Kind::Keyword {
                continue;
            }
            self.items.push(Item::new(n, k, d));
        }
        // What each gives, so those that fit come first.
        let Some(want) = &self.want else {
            return;
        };
        let Some((_, scope)) = &a.names.scope else {
            return;
        };
        let gives: HashMap<&str, TypeId> = scope
            .iter()
            .rev()
            .filter_map(|(n, s)| {
                let t = match *s {
                    Sym::Local(l) => p.locals[l as usize].ty,
                    Sym::Fn(f) => p.fns[f as usize].ret,
                    _ => return None,
                };
                Some((n.as_str(), t))
            })
            .collect();
        for it in &mut self.items {
            let given = match gives.get(it.label.as_str()) {
                Some(&t) => p.types.name(p.types.strip_optional(t)),
                None if matches!(it.kind, Kind::Class | Kind::Struct | Kind::Enum) => {
                    it.label.clone()
                }
                None => continue,
            };
            let made = !gives.contains_key(it.label.as_str());
            it.score = match fit(want, &given) {
                // A type's name makes that type, or leads to its constants.
                f if made && f < 4.0 => f.min(0.3),
                f => f,
            };
        }
    }

    /// The names other files of the game give, each with the `use` it needs.
    fn elsewhere(&mut self, a: &Analysis) {
        let have: HashSet<String> = self.items.iter().map(|i| i.label.clone()).collect();
        // The framework's names that need no `use`, `every` among them: their
        // file is part of the program only once the game says one.
        for f in crate::framework::GIVEN {
            for (name, kind, line, doc) in public(a, &crate::source::module_of(f)) {
                if !have.contains(&name) {
                    let mut it = Item::new(name, kind, line);
                    it.doc = doc;
                    self.items.push(it);
                }
            }
        }
        for part in &a.file.parts {
            if part.module == "main"
                || crate::framework::owns(&part.name)
                || crate::source::package_of(&part.name).is_some()
            {
                continue;
            }
            for (name, kind, line, doc) in public(a, &part.module) {
                if have.contains(&name) {
                    continue;
                }
                let mut it = Item::new(name, kind, line);
                it.doc = doc;
                it.module = Some(part.module.clone());
                self.items.push(it);
            }
        }
    }

    /// The items, the likeliest first, each once, and a name two files give
    /// once for each. Roblox's names that no
    /// game used here, and other files' names, wait for a letter of theirs.
    fn sorted(mut self, typed: &str) -> Vec<Item> {
        let typed = typed.to_lowercase();
        let class = class_of(self.spot);
        let ctx = self.use_of.context(self.toks, self.walk);
        for it in &mut self.items {
            let bare = it.label.trim_start_matches('.');
            let base = it.score;
            let named = it.insert.is_some();
            let mut s = self.use_of.score(bare, class, &ctx, named);
            if it.label.starts_with('.') {
                // Its dot goes first, so it is told by the case's own uses.
                s = 0.3 * self.use_of.score(bare, "case", &ctx, false) + base;
            } else if named {
                s = s * 0.5 + base;
            } else if class == "usename" {
                s += base;
            } else if let Some(want) = &self.want {
                let f = match self.spot {
                    // What a line gives matters little: most lines give nothing.
                    Spot::Line | Spot::Top => 1.0,
                    Spot::Dot => 0.4 + 0.6 * fit(want, given_by(&it.detail)),
                    _ if base > 0.0 => base,
                    _ => 1.0,
                };
                s *= f;
            }
            if self.param.as_deref() == Some(bare) && !named {
                s = s * 3.0 + 0.2;
            }
            if it.module.is_some() {
                s *= 0.02;
            } else if !it.detail.starts_with("Roblox ") {
                // The game's own before what no game has used.
                s += 1e-5;
            }
            let far = it.module.is_some()
                || (s < UNUSED
                    && matches!(it.kind, Kind::Class | Kind::Variable | Kind::Namespace)
                    && matches!(
                        self.spot,
                        Spot::Top | Spot::Line | Spot::Value | Spot::Arg | Spot::Type
                    )
                    && it.detail.starts_with("Roblox "));
            if far && (typed.is_empty() || !bare.to_lowercase().starts_with(&typed)) {
                s = -1.0;
            }
            it.score = s;
        }
        self.items.retain(|i| i.score >= 0.0);
        self.items
            .sort_by(|a, b| b.score.total_cmp(&a.score).then(a.label.cmp(&b.label)));
        let mut seen = HashSet::new();
        self.items.retain(|i| {
            i.label != HERE && seen.insert((i.label.clone(), i.insert.is_some(), i.module.clone()))
        });
        self.items
    }
}

/// How well what gives `has` fits where `want` is wanted: over 1 when it does.
fn fit(want: &str, has: &str) -> f64 {
    let has = has.trim_end_matches('?');
    let numeric = |t: &str| t == "int" || t == "number";
    if has == want {
        4.0
    } else if numeric(want) && numeric(has) {
        3.0
    } else if matches!(has, "int" | "number" | "string" | "bool" | "()" | "") {
        // A plain value holds nothing else that could fit.
        0.15
    } else {
        1.0
    }
}

/// The type a member's line says it gives: after `->`, or its `:`.
fn given_by(detail: &str) -> &str {
    let line = detail.lines().next().unwrap_or("");
    let line = line.split(", ").next().unwrap_or(line);
    if let Some((_, t)) = detail.lines().next().unwrap_or("").rsplit_once("-> ") {
        return t.trim();
    }
    if line.contains('(') {
        return "";
    }
    line.split_once(": ").map_or("", |(_, t)| t.trim())
}

fn utf16_part(s: &str, from: u32, to: u32) -> String {
    let u: Vec<u16> = s.encode_utf16().collect();
    String::from_utf16_lossy(&u[from as usize..to as usize])
}

/// Each name a file gives others with `pub`: its kind, its line and its doc
/// comment.
fn public(a: &Analysis, module: &str) -> Vec<(String, Kind, String, Option<String>)> {
    let mut out = Vec::new();
    let module_file = &format!("{}.rivet", module.replace('.', "/"));
    let text = match a.file.parts.iter().position(|p| p.module == module) {
        Some(i) => a.part_text(i),
        // A file of the framework nothing uses yet.
        None => match crate::framework::FILES
            .iter()
            .find(|(f, _)| crate::source::module_of(f) == module)
        {
            Some((_, t)) => t,
            None => return out,
        },
    };
    let mut at = 0;
    for line in text.split_inclusive('\n') {
        if line.starts_with("pub ") {
            let toks = lex_partial(line);
            for w in toks.windows(2) {
                let kind = match w[0].tok {
                    Tok::Fn => Kind::Function,
                    Tok::Let | Tok::Var => Kind::Variable,
                    Tok::Struct => Kind::Struct,
                    Tok::Enum => Kind::Enum,
                    Tok::Type | Tok::Trait => Kind::Type,
                    _ => continue,
                };
                // What the framework's files share only among themselves.
                if let Tok::Name(n) = &w[1].tok
                    && !(n.starts_with("Rivet") && crate::framework::owns(module_file))
                {
                    let line = line.trim_end().trim_end_matches('{').trim_end();
                    let line = line.strip_prefix("pub ").unwrap_or(line);
                    let doc = crate::doc::comment_at(text, at + w[1].span.start as usize);
                    out.push((n.clone(), kind, line.to_string(), doc));
                }
                break;
            }
        }
        at += line.len();
    }
    out
}

/// The kinds of spot what is written is counted by.
fn class_of(s: Spot) -> &'static str {
    match s {
        Spot::Top => "top",
        Spot::Line => "line",
        Spot::Mods => "mods",
        Spot::Member => "member",
        Spot::New => "new",
        Spot::UsePath => "use",
        Spot::UseName => "usename",
        Spot::At => "@",
        Spot::Type => "type",
        Spot::Dot => "dot",
        Spot::Case | Spot::Pattern => "case",
        Spot::Arg | Spot::Value => "value",
        Spot::Next | Spot::In => "next",
    }
}

/// How a program's words are used, counted by where they are.
#[derive(Default)]
struct Uses {
    /// How often a word is in a kind of spot.
    by_class: HashMap<(&'static str, String), f64>,
    /// How many words are in it.
    of_class: HashMap<&'static str, f64>,
    /// After the token before it; and the two before it.
    by_one: HashMap<(String, String), f64>,
    by_two: HashMap<(String, String, String), f64>,
    of_one: HashMap<String, f64>,
    of_two: HashMap<(String, String), f64>,
    /// As the name of a call's value: the callee, and the name.
    by_call: HashMap<(String, String), f64>,
    /// In this file, each use weighed by how near the cursor it is.
    near: HashMap<(&'static str, String), f64>,
    near_all: HashMap<&'static str, f64>,
}

/// What stands before the cursor, as `Uses` counts it.
struct Context {
    one: String,
    two: String,
    callee: String,
}

impl Uses {
    /// Counts a program's files, `text` in place of the one it is.
    fn read_all(&mut self, a: &Analysis, text: &str, at: usize) {
        let here = |t: &str| {
            // The file being written, a word or a line apart from the check's.
            let n = at.min(t.len()).min(200);
            t.as_bytes()[..n] == text.as_bytes()[..n.min(text.len())]
        };
        let mut found = false;
        for i in 0..a.file.parts.len() {
            if crate::framework::owns(&a.file.parts[i].name) {
                continue;
            }
            let t = a.part_text(i);
            if !found && here(t) {
                found = true;
                continue;
            }
            self.count(t, None);
        }
        self.read(text, at);
    }

    /// Counts the file being written.
    fn read(&mut self, text: &str, at: usize) {
        self.count(text, Some(at));
    }

    fn count(&mut self, text: &str, cursor: Option<usize>) {
        let toks = lex_partial(text);
        let mut walk = Walk::new(&toks);
        let here = cursor.map(|c| toks.partition_point(|t| (t.span.end as usize) < c));
        while walk.at < toks.len() {
            let i = walk.at;
            let t = &toks[i];
            let w = &text[t.span.start as usize..t.span.end as usize];
            let is_word = w.starts_with(|c: char| c.is_ascii_alphabetic() || c == '_');
            if is_word && here != Some(i) {
                let class = class_of(walk.spot());
                let ctx = self.context(&toks[..i], &walk);
                if toks.get(i + 1).is_some_and(|t| t.tok == Tok::Colon) && !ctx.callee.is_empty() {
                    *self.by_call.entry((ctx.callee, w.into())).or_default() += 1.0;
                } else {
                    *self.by_class.entry((class, w.into())).or_default() += 1.0;
                    *self.of_class.entry(class).or_default() += 1.0;
                    if let Some(h) = here {
                        let far = i.abs_diff(h) as f64;
                        // A name made up here is one about to be used.
                        let classes: &[&'static str] = match class {
                            "new" => &["value", "line"],
                            "line" => &["line", "value"],
                            "value" => &["value", "line"],
                            _ => &[class],
                        };
                        for &c in classes {
                            let near = 1.0 / (1.0 + far / 12.0)
                                * if i > h { 0.6 } else { 1.0 }
                                * if c == class || class == "new" {
                                    1.0
                                } else {
                                    0.4
                                };
                            *self.near.entry((c, w.into())).or_default() += near;
                            *self.near_all.entry(c).or_default() += near;
                        }
                    }
                }
                *self.by_one.entry((ctx.one.clone(), w.into())).or_default() += 1.0;
                *self.of_one.entry(ctx.one.clone()).or_default() += 1.0;
                *self
                    .by_two
                    .entry((ctx.two.clone(), ctx.one.clone(), w.into()))
                    .or_default() += 1.0;
                *self.of_two.entry((ctx.two, ctx.one)).or_default() += 1.0;
            }
            walk.step();
        }
    }

    /// The names of values this callee was given, here and in other games.
    fn given_to(&self, callee: &str) -> Vec<String> {
        let own = self.by_call.keys().filter(|k| k.0 == callee);
        let mut out: Vec<String> = own.map(|k| k.1.clone()).collect();
        for (class, before, w) in table().counts.keys() {
            if *class == "(" && *before == callee && !out.iter().any(|o| o == w) {
                out.push(w.to_string());
            }
        }
        out
    }

    fn context(&self, toks: &[Token], walk: &Walk) -> Context {
        let say = |i: usize| -> String {
            match toks.len().checked_sub(i).map(|j| &toks[j].tok) {
                None => "\n".into(),
                Some(Tok::Name(n)) => n.clone(),
                Some(Tok::Number(..)) => "0".into(),
                Some(Tok::String(_) | Tok::StrEnd(_)) => "\"".into(),
                Some(Tok::Newline) => "\n".into(),
                Some(t) => format!("{t:?}"),
            }
        };
        let f = walk.top();
        let callee = if f.block == Block::Call && f.open > 0 {
            match &toks[f.open - 1].tok {
                Tok::Name(n) => n.clone(),
                _ => String::new(),
            }
        } else {
            String::new()
        };
        Context {
            one: say(1),
            two: say(2),
            callee,
        }
    }

    /// How likely a word is in this spot.
    fn score(&self, w: &str, class: &'static str, ctx: &Context, named: bool) -> f64 {
        let part = |n: f64, of: f64, least: f64| n / (of + least);
        let w = w.to_string();
        if named {
            let key = (ctx.callee.clone(), w);
            let own = self.by_call.get(&key).copied().unwrap_or(0.0);
            return own + 0.2 * usual("(", &ctx.callee, &key.1) + 0.01 * usual("(", "", &key.1);
        }
        let get = |m: &HashMap<(&'static str, String), f64>| {
            m.get(&(class, w.clone())).copied().unwrap_or(0.0)
        };
        let one = (ctx.one.clone(), w.clone());
        let two = (ctx.two.clone(), ctx.one.clone(), w.clone());
        let of_one = self.of_one.get(&ctx.one).copied().unwrap_or(0.0);
        let pair = (ctx.two.clone(), ctx.one.clone());
        let of_two = self.of_two.get(&pair).copied().unwrap_or(0.0);
        0.8 * part(self.by_two.get(&two).copied().unwrap_or(0.0), of_two, 1.0)
            + 0.25 * part(self.by_one.get(&one).copied().unwrap_or(0.0), of_one, 4.0)
            + 0.5
                * part(
                    get(&self.near),
                    self.near_all.get(class).copied().unwrap_or(0.0),
                    1.0,
                )
            + 0.1
                * part(
                    get(&self.by_class),
                    self.of_class.get(class).copied().unwrap_or(0.0),
                    20.0,
                )
            + 0.25 * usual_share(class, &ctx.one, &w)
            + if ctx.one == "Dot" {
                0.4 * usual_share(".", &ctx.two, &w)
            } else {
                0.0
            }
            + 1e-9
    }
}

/// How often Rivet's games wrote each of Rivet's and Roblox's words in each
/// kind of spot, but for the farm, on which the editor is measured
/// (`editors/first-five.py`). `cargo run --example usual` writes it.
const USUAL: &str = include_str!("usual.txt");

struct Table {
    /// By the kind of spot, what is before it, and the word.
    counts: HashMap<(&'static str, &'static str, &'static str), f64>,
    all: HashMap<(&'static str, &'static str), f64>,
}

fn table() -> &'static Table {
    static T: std::sync::OnceLock<Table> = std::sync::OnceLock::new();
    T.get_or_init(|| {
        let mut t = Table {
            counts: HashMap::new(),
            all: HashMap::new(),
        };
        let (mut class, mut before) = ("", "");
        for line in USUAL.lines() {
            if let Some(rest) = line.strip_prefix("  ") {
                let mut words = rest.split(' ');
                while let (Some(w), Some(n)) = (words.next(), words.next()) {
                    let n: f64 = n.parse().unwrap_or(0.0);
                    t.counts.insert((class, before, w), n);
                    *t.all.entry((class, before)).or_default() += n;
                }
            } else {
                let mut words = line.split(' ');
                class = words.next().unwrap_or("");
                before = words.next().unwrap_or("");
            }
        }
        t
    })
}

fn usual(class: &'static str, before: &str, w: &str) -> f64 {
    table()
        .counts
        .get(&(class, before, w))
        .copied()
        .unwrap_or(0.0)
}

fn usual_share(class: &'static str, before: &str, w: &str) -> f64 {
    let t = table();
    let share = |b: &str| {
        let all = t.all.get(&(class, b)).copied().unwrap_or(0.0);
        t.counts.get(&(class, b, w)).copied().unwrap_or(0.0) / (all + 5.0)
    };
    if class == "." {
        share(before)
    } else {
        0.6 * share(before) + 0.4 * share("")
    }
}

/// The text of `usual.txt`, counted from games' files: the words that are
/// Rivet's, Luau's or Roblox's own, by the kind of spot and the token before,
/// each spot's most used first.
pub fn count_usual(texts: &[String]) -> String {
    let api = api();
    let mut ours: HashSet<&str> = crate::syntax::lexer::keywords().collect();
    for list in [TOP, LINE, VALUE, NEXT, MODS] {
        ours.extend(list);
    }
    ours.extend(AT.iter().map(|a| a.0));
    ours.extend(["per_second", "touch", "vr", "robux", "until"]);
    ours.extend(super::analysis::BUILTINS);
    ours.extend([
        "int", "number", "string", "bool", "any", "buffer", "Set", "Result", "every",
    ]);
    ours.extend([
        "workspace",
        "game",
        "Enum",
        "Character",
        "Aim",
        "Iterator",
        "Image",
        "block",
    ]);
    ours.extend(["_"]);
    for c in &api.classes {
        ours.insert(&c.name);
        ours.extend(c.members.keys().map(String::as_str));
    }
    for d in &api.datatypes {
        ours.insert(&d.name);
        ours.extend(d.fields.keys().map(String::as_str));
        ours.extend(d.methods.keys().map(String::as_str));
        ours.extend(d.consts.keys().map(String::as_str));
        ours.extend(
            d.constructors
                .iter()
                .chain(&d.statics)
                .map(|c| c.0.as_str()),
        );
    }
    for l in &api.libraries {
        ours.insert(&l.name);
        ours.extend(l.functions.iter().map(|f| f.0.as_str()));
        ours.extend(l.consts.keys().map(String::as_str));
    }
    for e in &api.enums {
        ours.insert(&e.name);
        ours.extend(e.items.iter().map(|i| i.0.as_str()));
    }
    let lists = [
        "len",
        "push",
        "pop",
        "clear",
        "retain",
        "sort",
        "remove",
        "join",
        "copy",
        "first",
        "contains",
        "any",
        "count",
        "find",
        "least",
        "filter",
        "map",
        "enumerate",
        "add",
        "has",
        "mine",
        "of",
        "added",
        "removed",
        "all",
        "last",
        "now",
        "per_second",
        "text",
        "end",
        "ended",
        "cases",
        "at",
        "robux",
    ];
    ours.extend(lists);
    let mut counts: HashMap<(&'static str, String, String), u32> = HashMap::new();
    for text in texts {
        let toks = lex_partial(text);
        let mut walk = Walk::new(&toks);
        let uses = Uses::default();
        while walk.at < toks.len() {
            let i = walk.at;
            let t = &toks[i];
            let w = &text[t.span.start as usize..t.span.end as usize];
            if ours.contains(w) {
                let class = class_of(walk.spot());
                let ctx = uses.context(&toks[..i], &walk);
                let mut add = |c: &'static str, b: &str| {
                    *counts.entry((c, b.into(), w.into())).or_default() += 1;
                };
                if toks.get(i + 1).is_some_and(|t| t.tok == Tok::Colon) && !ctx.callee.is_empty() {
                    if ours.contains(ctx.callee.as_str()) {
                        add("(", &ctx.callee);
                    }
                    add("(", "");
                } else if class != "new" {
                    add(class, "");
                    let word = ctx.one.starts_with(|c: char| c.is_ascii_alphabetic());
                    if class == "dot" || ctx.one == "Dot" {
                        if ours.contains(ctx.two.as_str()) {
                            add(".", &ctx.two);
                        }
                    } else if !word
                        || ours.contains(ctx.one.as_str())
                        || ctx.one.starts_with(char::is_uppercase)
                            && format!("{:?}", toks[i - 1].tok) == ctx.one
                    {
                        add(class, if ctx.one == "\n" { "line" } else { &ctx.one });
                    }
                }
            }
            walk.step();
        }
    }
    let mut by: std::collections::BTreeMap<(&str, &str), Vec<(&str, u32)>> = Default::default();
    for ((c, b, w), n) in &counts {
        if *n >= 3 {
            by.entry((c, b)).or_default().push((w, *n));
        }
    }
    let mut out = String::new();
    for ((c, b), mut words) in by {
        words.sort_by(|a, b| b.1.cmp(&a.1).then(a.0.cmp(b.0)));
        out.push_str(format!("{c} {b}").trim_end());
        out.push('\n');
        for line in words.chunks(8) {
            let line: Vec<String> = line.iter().map(|(w, n)| format!("{w} {n}")).collect();
            out.push_str(&format!("  {}\n", line.join(" ")));
        }
    }
    out
}

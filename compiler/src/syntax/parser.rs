//! Tokens to a syntax tree, by recursive descent. Stops at the first error.
//!
//! It reads exactly the language of compiler/grammar/rivet.y, rule for rule;
//! `cargo test` runs both on the same files and they must agree. Where the
//! grammar's LR(1) parser looks one token ahead, this looks one or two.
//!
//! Expressions use precedence climbing over the grammar's levels, loosest
//! first: `??`, `or`, `and`, `not`, comparisons and `is`, `..`, `+ -`,
//! `* / // %`, `as`, unary `- await try`, `^`, then postfix.

use super::habits;
use super::lexer::{Tok, Token, lex, lex_mended};
use super::tree::*;
use crate::diag::{Diagnostic, Fix};
use crate::source::Span;

pub fn parse(text: &str) -> Result<Tree, Diagnostic> {
    parse_with(lex(text).map_err(|d| lexed(text, d))?, text)
}

/// `parse`, for a text `editor::repair` mended.
pub fn parse_mended(text: &str) -> Result<Tree, Diagnostic> {
    parse_with(lex_mended(text).map_err(|d| lexed(text, d))?, text)
}

/// A mistake the lexer stopped at: in a comment over several lines, that.
fn lexed(text: &str, d: Diagnostic) -> Diagnostic {
    habits::long_comment(text, d.span.start as usize).unwrap_or(d)
}

/// Parses tokens as `lex` gives them, ending with `Tok::Eof`. The grammar
/// test changes tokens one at a time and hands them here.
pub fn parse_tokens(tokens: Vec<Token>) -> Result<Tree, Diagnostic> {
    parse_with(tokens, "")
}

/// `text` is what the tokens were read from, which only messages quote.
fn parse_with(tokens: Vec<Token>, text: &str) -> Result<Tree, Diagnostic> {
    assert!(
        matches!(tokens.last(), Some(Token { tok: Tok::Eof, .. })),
        "the tokens end with Eof"
    );
    let mut p = Parser {
        tokens,
        pos: 0,
        tree: Tree::default(),
        text,
    };
    let top = match p.body(&Tok::Eof) {
        Ok(top) => top,
        Err(d) => return Err(habits::meant(&p.tokens, text, d)),
    };
    p.tree.top = top;
    Ok(p.tree)
}

const L_COALESCE: u8 = 1;
const L_OR: u8 = 2;
const L_AND: u8 = 3;
const L_NOT: u8 = 4;
const L_CMP: u8 = 5;
const L_RANGE: u8 = 6;
const L_ADD: u8 = 7;
const L_MUL: u8 = 8;
const L_CAST: u8 = 9;
const L_UNARY: u8 = 10;
const L_POW: u8 = 11;
const L_POSTFIX: u8 = 12;

struct Parser<'a> {
    tokens: Vec<Token>,
    pos: usize,
    tree: Tree,
    text: &'a str,
}

type R<T> = Result<T, Diagnostic>;

/// What another language writes, or a word where it can't be. Its words may
/// come from the program, so its code is given.
fn slip(span: Span, says: impl Into<String>) -> Diagnostic {
    Diagnostic::new(span, says).coded("syntax")
}

/// What an error says of a word of Rivet's own where a name is given, after
/// the word, and where one is read. `editor::repair` knows them by these.
pub const OWN_WORD: &str = "is a word of Rivet's own, so nothing else can be named it";
pub const OWN_WORD_READ: &str = "is a word of Rivet's own, so no name here can be it";

/// Which of Rivet's own words a token is.
pub fn own_word(t: &Tok) -> Option<&'static str> {
    let found = super::lexer::KEYWORDS.iter().find(|(_, k)| k == t);
    found.map(|(w, _)| *w)
}

fn own_word_named(name: &str) -> Option<&'static str> {
    super::lexer::keywords().find(|w| *w == name)
}

fn starts_expr(t: &Tok) -> bool {
    starts_postfix(t)
        || matches!(
            t,
            Tok::Pipe
                | Tok::Return
                | Tok::Break
                | Tok::Continue
                | Tok::Not
                | Tok::Minus
                | Tok::Await
                | Tok::Try
                | Tok::Catch
        )
}

fn starts_postfix(t: &Tok) -> bool {
    matches!(
        t,
        Tok::Name(_)
            | Tok::Number(..)
            | Tok::String(_)
            | Tok::StrStart(_)
            | Tok::True
            | Tok::False
            | Tok::Nil
            | Tok::SelfKw
            | Tok::LParen
            | Tok::LBracket
            | Tok::Dot
            | Tok::If
            | Tok::Match
    )
}

fn decl_keyword(t: &Tok) -> bool {
    matches!(
        t,
        Tok::Let
            | Tok::Var
            | Tok::Fn
            | Tok::Struct
            | Tok::Enum
            | Tok::Trait
            | Tok::Impl
            | Tok::Type
            | Tok::Use
    )
}

fn assign_op(t: &Tok) -> Option<AssignOp> {
    Some(match t {
        Tok::Eq => AssignOp::Set,
        Tok::PlusEq => AssignOp::Add,
        Tok::MinusEq => AssignOp::Sub,
        Tok::StarEq => AssignOp::Mul,
        Tok::SlashEq => AssignOp::Div,
        Tok::SlashSlashEq => AssignOp::FloorDiv,
        Tok::PercentEq => AssignOp::Mod,
        Tok::CaretEq => AssignOp::Pow,
        _ => return None,
    })
}

/// `for name, coins in saved`.
pub(crate) const TWO_NAMES: &str = "two names in a `for` go in `( )` in Rivet";

/// Whether the second of a `for`'s two names is its place and the first isn't,
/// as TypeScript's `forEach((item, i) => ...)` has them. Rivet's places come first.
pub(crate) fn place_last(first: &str, second: &str) -> bool {
    let place = |n: &str| {
        matches!(
            n,
            "i" | "j" | "k" | "n" | "idx" | "index" | "place" | "position"
        )
    };
    place(second) && !place(first)
}

impl Parser<'_> {
    // ---- Tokens ----

    fn peek(&self) -> &Tok {
        &self.tokens[self.pos].tok
    }

    fn peek2(&self) -> &Tok {
        &self.tokens[(self.pos + 1).min(self.tokens.len() - 1)].tok
    }

    fn span(&self) -> Span {
        self.tokens[self.pos].span
    }

    /// Where the last token taken ends.
    fn prev_end(&self) -> Span {
        let s = self.tokens[self.pos.saturating_sub(1)].span;
        Span {
            start: s.end,
            end: s.end,
        }
    }

    fn bump(&mut self) -> Token {
        let t = self.tokens[self.pos].clone();
        if self.pos + 1 < self.tokens.len() {
            self.pos += 1;
        }
        t
    }

    fn at(&self, t: &Tok) -> bool {
        self.peek() == t
    }

    fn eat(&mut self, t: &Tok) -> bool {
        if self.at(t) {
            self.bump();
            true
        } else {
            false
        }
    }

    fn expected(&self, what: &str) -> Diagnostic {
        Diagnostic::new(
            self.span(),
            format!("expected {what}, found {}", self.peek().describe()),
        )
    }

    /// `Frame(...) { ... } until round`: `until` goes before the block, as
    /// it does in `after(5) until arena { ... }`.
    fn until_after_block(&mut self, head: Span) -> Diagnostic {
        let at = self.bump().span;
        let head = self.quote(head).to_string();
        let owner = match self.postfix() {
            Ok(owner) => self.quote(self.tree.expr(owner).span),
            Err(_) => "...",
        };
        Diagnostic::new(at, "`until` goes before the block, not after it").help(format!(
            "write `{head} until {owner} {{ ... }}`, as `after(5) until arena {{ ... }}` is written"
        ))
    }

    fn expect(&mut self, t: &Tok, what: &str) -> R<Span> {
        if self.at(t) {
            Ok(self.bump().span)
        } else {
            Err(self.habit().unwrap_or_else(|| self.expected(what)))
        }
    }

    // ---- What other languages write ----

    fn tok(&self, n: usize) -> &Tok {
        &self.tokens[(self.pos + n).min(self.tokens.len() - 1)].tok
    }

    /// The code at `span`, to quote in a message: `...` when it is long, or
    /// when nothing is known of the text.
    fn quote(&self, span: Span) -> &str {
        match self.text.get(span.start as usize..span.end as usize) {
            Some(t) if !t.is_empty() && t.len() <= 48 && !t.contains('\n') => t,
            _ => "...",
        }
    }

    /// `text` in place of the code at `span`, when the code is known.
    fn write(&self, d: Diagnostic, span: Span, text: String, sure: bool) -> Diagnostic {
        if self.text.is_empty() {
            return d;
        }
        let shown = text.trim();
        let fix = Fix::Replace {
            title: if shown.len() <= 48 && !shown.contains('\n') {
                format!("Write `{shown}`")
            } else {
                "Write it as Rivet does".to_string()
            },
            span,
            text,
        };
        if sure { d.old_form(fix) } else { d.fix(fix) }
    }

    /// What a message marks: `whole`, the code it is about, from before the
    /// token the parser stops at. The grammar test gives tokens alone and
    /// asks where the parser stops, so there it is `stop`.
    fn mark(&self, whole: Span, stop: Span) -> Span {
        if self.text.is_empty() { stop } else { whole }
    }

    /// The token here as another language uses it, where Rivet has a form of
    /// its own for the job.
    fn habit(&self) -> Option<Diagnostic> {
        let span = self.span();
        let says = |m: String| slip(span, m);
        Some(match self.peek() {
            Tok::Name(w) if w == "then" || w == "do" => {
                let d = says(format!("{}with no `{w}` and no `end`", habits::BLOCK)).help(
                    if w == "then" {
                        "the lines go inside: `if ready { start() }`"
                    } else {
                        "`while waiting { ... }`, `for item in list { ... }`"
                    },
                );
                self.luau_block(d, span.start)
            }
            Tok::Name(w) if matches!(w.as_str(), "elseif" | "elif") => self.write(
                says(format!("`{w}` is `else if` in Rivet")),
                span,
                "else if".to_string(),
                true,
            ),
            Tok::Name(w) if w == "end" => {
                says("a block ends with `}` in Rivet, not with `end`".to_string())
            }
            // `a || b`: a closure with no values where none can be.
            Tok::Pipe if *self.peek2() == Tok::Pipe && self.tok_touches(1) => self.write(
                says("`||` is `or` in Rivet".to_string()),
                span.to(self.tokens[self.pos + 1].span),
                "or".to_string(),
                true,
            ),
            // `part:Destroy()`
            Tok::Colon
                if matches!(self.peek2(), Tok::Name(_))
                    && *self.tok(2) == Tok::LParen
                    && self.tok_touches(1)
                    && self.tok_touches(0) =>
            {
                let Tok::Name(m) = self.peek2() else {
                    return None;
                };
                self.write(
                    says(format!("a method is called with `.` in Rivet: `.{m}(...)`")),
                    span,
                    ".".to_string(),
                    true,
                )
            }
            _ => return None,
        })
    }

    /// `d`, with the block from `at` to its `end` in `{ }`.
    fn luau_block(&self, d: Diagnostic, at: u32) -> Diagnostic {
        match habits::luau_block(self.text, at as usize, false) {
            Some((block, end)) => self.write(d, Span::new(at as usize, end), block, true),
            None => d,
        }
    }

    /// `function add(a: int): int ... end`, whose word is at `word` and whose
    /// `( )` ends at `head`, with the type it `gives` after that.
    fn luau_function(
        &self,
        d: Diagnostic,
        word: Span,
        head: u32,
        gives: Option<&str>,
    ) -> Diagnostic {
        let line = self.text[head as usize..]
            .find('\n')
            .map_or(self.text.len(), |n| head as usize + n);
        let Some((block, end)) = habits::luau_block(self.text, line, true) else {
            return self.write(d, word, "fn".to_string(), true);
        };
        let params = &self.text[word.end as usize..head as usize];
        let gives = gives.map_or(String::new(), |g| {
            format!(" -> {}", habits::as_type(g).unwrap_or(g.to_string()))
        });
        let text = format!("fn{params}{gives}{block}");
        self.write(d, Span::new(word.start as usize, end), text, true)
    }

    /// Whether the token `n` on starts where the one before it ends.
    fn tok_touches(&self, n: usize) -> bool {
        self.pos + n > 0
            && self
                .tokens
                .get(self.pos + n)
                .is_some_and(|t| t.span.start == self.tokens[self.pos + n - 1].span.end)
    }

    /// `local x = 1`, `const x = 1` and `function f()`.
    fn other_decl(&self, mods: &[Name]) -> Option<Diagnostic> {
        let mods = match mods.first() {
            Some(m) if m.text == "pub" => &mods[1..],
            _ => mods,
        };
        let first = mods.first()?;
        let at = |i: usize| mods.get(i).map(|m| m.text.as_str());
        let d = match (first.text.as_str(), at(1)) {
            ("local", Some("function")) => (first.span.to(mods[1].span), "fn", true),
            ("function" | "func" | "def", _) => (first.span, "fn", true),
            ("const", Some(_)) if self.at(&Tok::Eq) => (first.span, "let", true),
            ("local", Some(_)) if matches!(self.peek(), Tok::Eq | Tok::Colon) => {
                let d = slip(
                    first.span,
                    "`local` is `let` in Rivet, or `var` for a name that changes",
                );
                return Some(self.write(d, first.span, "let".to_string(), false));
            }
            _ => return None,
        };
        let (span, word, sure) = d;
        let was = self.quote(span);
        let d = slip(span, format!("`{was}` is `{word}` in Rivet"));
        // Luau's has its lines up to an `end`.
        if was.ends_with("function")
            && let Some(head) = self.head_end()
        {
            let rest = &self.text[head as usize..];
            let rest = &rest[..rest.find('\n').unwrap_or(rest.len())];
            let gives = rest.trim().strip_prefix(':').map(str::trim);
            if rest.trim().is_empty()
                || gives.is_some_and(|g| !g.contains('{') || g.starts_with('{'))
            {
                return Some(self.luau_function(d, span, head, gives));
            }
        }
        Some(self.write(d, span, word.to_string(), sure))
    }

    /// Where the `( )` the parser is at ends.
    fn head_end(&self) -> Option<u32> {
        let mut deep = 0;
        for t in &self.tokens[self.pos..] {
            match t.tok {
                Tok::LParen => deep += 1,
                Tok::RParen => deep -= 1,
                Tok::Newline => return None,
                _ => {}
            }
            if deep == 0 {
                return (t.tok == Tok::RParen).then_some(t.span.end);
            }
        }
        None
    }

    /// `Red, Blue => ...`: cases of one arm go with `|` between them.
    fn comma_cases(&mut self, head: Span) -> Option<Diagnostic> {
        let (at, stop) = (self.pos, self.span());
        let mut commas = Vec::new();
        while self.at(&Tok::Comma) {
            commas.push(self.bump().span);
            if self.or_pattern().is_err() {
                break;
            }
        }
        if !matches!(self.peek(), Tok::FatArrow | Tok::If) {
            self.pos = at;
            return None;
        }
        let whole = self.from(head);
        let d = slip(
            self.mark(whole, stop),
            "cases that do the same go with `|` between them in Rivet",
        );
        let mut text = self
            .text
            .get(whole.start as usize..whole.end as usize)
            .unwrap_or("")
            .to_string();
        for c in commas.iter().rev() {
            let i = (c.start - whole.start) as usize;
            if i < text.len() {
                text.replace_range(i..i + 1, " |");
            }
        }
        let d = if text.len() <= 60 && !text.contains('\n') {
            d.help(format!("`{text} => ...`"))
        } else {
            d
        };
        Some(self.write(d, whole, text, true))
    }

    /// `.Fine` on a line of its own, after a line it goes on with.
    fn case_alone(&self) -> Option<Diagnostic> {
        let Tok::Name(case) = self.peek2() else {
            return None;
        };
        let is_case = case.starts_with(|c: char| c.is_ascii_uppercase());
        if !self.at(&Tok::Dot) || self.tok_touches(0) || !is_case {
            return None;
        }
        Some(
            slip(
                self.span(),
                "a line that begins with `.` goes on with the line above it",
            )
            .help(format!("write the enum's name first, as in `Goal.{case}`")),
        )
    }

    /// `!ready`, which is `not ready`.
    fn bang(&mut self) -> Diagnostic {
        let bang = self.bump().span;
        let d = |v: &str| {
            slip(bang, "`!` before a value is `not` in Rivet").help(format!("write `not {v}`"))
        };
        let Ok(value) = self.postfix() else {
            return d("ready");
        };
        let d = d(self.quote(self.tree.expr(value).span));
        // `not` takes a whole comparison, where `!` took the value alone.
        let alone = !matches!(
            self.peek(),
            Tok::EqEq | Tok::Ne | Tok::Lt | Tok::Le | Tok::Gt | Tok::Ge | Tok::Is
        );
        self.write(d, bang, "not ".to_string(), alone)
    }

    /// `for i, item in list` and `for i = 1, 3`, as Luau writes them.
    fn luau_for(&mut self, first: PatId) -> Option<Diagnostic> {
        let first = self.tree.pat(first).span;
        let at = self.pos;
        let stop = self.span();
        let d = match (self.peek().clone(), self.peek2().clone()) {
            (Tok::Comma, Tok::Name(_)) if *self.tok(2) == Tok::In => {
                let names = first.to(self.tokens[self.pos + 1].span);
                self.pos += 3;
                // A list's walk is told by `ipairs`, or by nothing; a map's
                // by `pairs`. The type isn't known here, so both are shown.
                let over = self.expr().ok()?;
                let (mut over, mut kind) = (over, "");
                if let ExprKind::Call(f, args) = &self.tree.expr(over).kind
                    && let ExprKind::Name(n) = &self.tree.expr(*f).kind
                    && let [arg] = args.as_slice()
                {
                    if n == "ipairs" {
                        (over, kind) = (arg.value, "list");
                    } else if n == "pairs" {
                        (over, kind) = (arg.value, "map");
                    }
                }
                // `string.gmatch(line, "(%w+)=(%w*)")` and `line:gmatch(...)`
                // give the captures of each match, not a place and an item.
                let called = match &self.tree.expr(over).kind {
                    ExprKind::Call(f, _) => match &self.tree.expr(*f).kind {
                        ExprKind::Field(_, m) => m.text == "gmatch",
                        _ => false,
                    },
                    _ => false,
                };
                let method =
                    self.at(&Tok::Colon) && matches!(self.peek2(), Tok::Name(n) if n == "gmatch");
                if called || method {
                    kind = "matches";
                }
                let from = names;
                let to = self.from(names);
                let pair = self.quote(from).to_string();
                let of = self.quote(self.tree.expr(over).span).to_string();
                // The place comes first, whichever way round they were.
                let turned = match pair.split_once(',').map(|(a, b)| (a.trim(), b.trim())) {
                    Some((item, place)) if place_last(item, place) => {
                        format!("{place}, {item}")
                    }
                    _ => pair.clone(),
                };
                let list = format!("for ({turned}) in {of}.enumerate()");
                let map = format!("for ({pair}) in {of}");
                let d = slip(self.mark(names, stop), TWO_NAMES);
                let (d, text) = match kind {
                    "map" => (d.help(format!("`{map} {{`")), map),
                    "list" => (d.help(format!("`{list} {{`")), list),
                    "matches" => {
                        let call = match method {
                            true => format!("for ({pair}) in string.gmatch({of}, ...)"),
                            false => map.clone(),
                        };
                        (d.help(format!("`{call} {{`")), map)
                    }
                    _ => (
                        d.help(format!(
                            "a list's items, each after its place: `{list} {{`; a map's keys and values: `{map} {{`"
                        )),
                        list,
                    ),
                };
                self.write(d, to, text["for ".len()..].to_string(), false)
            }
            (Tok::Eq, _) => {
                self.bump();
                let from = self.expr().ok()?;
                if !self.eat(&Tok::Comma) {
                    self.pos = at;
                    return None;
                }
                let to = self.expr().ok()?;
                let span = first.to(self.tree.expr(to).span);
                let name = self.quote(first);
                let a = self.quote(self.tree.expr(from).span);
                let b = self.quote(self.tree.expr(to).span);
                let line = format!("{name} in {a}..{b}");
                let steps = self.at(&Tok::Comma);
                let d = slip(
                    self.mark(span, stop),
                    "a `for` that counts is written `for i in 1..3`",
                );
                if steps {
                    d.help("a range counts up by 1; for other steps count with a `var` and `while`")
                } else {
                    let d = d.help(format!("`for {line} {{`"));
                    // Luau's has its lines up to an `end`.
                    let after = self.span();
                    let luau = matches!(self.peek(), Tok::Name(w) if w == "do")
                        .then(|| habits::luau_block(self.text, after.start as usize, false))
                        .flatten();
                    match luau {
                        Some((block, end)) => {
                            let whole = Span::new(span.start as usize, end);
                            self.write(d, whole, format!("{line} {block}"), true)
                        }
                        None => self.write(d, span, line, true),
                    }
                }
            }
            _ => return None,
        };
        Some(d)
    }

    /// `|s| left = s`: a change is a line, so it goes in a block.
    fn closure_sets(&mut self, params: Span, left: ExprId) -> Diagnostic {
        let at = self.span();
        self.bump();
        let start = self.tree.expr(left).span;
        let d = slip(at, "a function that sets a name has its line in `{ }`");
        if self.expr().is_err() {
            return d.help("`|value| { left = value }`");
        }
        let whole = self.from(start);
        let line = self.quote(whole);
        let text = format!("{{ {line} }}");
        let d = d.help(format!("`{} {text}`", self.quote(params)));
        if line == "..." {
            d
        } else {
            self.write(d, whole, text, true)
        }
    }

    /// A `{` where a value goes: a table as Luau writes one, or a block
    /// after `??`.
    fn brace_value(&mut self) -> Diagnostic {
        let start = self.span();
        let after_or = self.pos > 0 && self.tokens[self.pos - 1].tok == Tok::QQ;
        if after_or {
            return slip(
                start,
                "`??` is followed by a value, or by `return`, `continue` or `break`, not by a block",
            )
            .help("do the lines first: `if found == nil { ... }`, and then `let it = found ?? return`");
        }
        let before = self.pos.checked_sub(1).map(|i| &self.tokens[i].tok);
        if matches!(before, Some(Tok::Try | Tok::Catch)) {
            return slip(
                start,
                super::habits::TRY_BLOCK,
            )
            .help("`catch await store.GetAsync(key)` gives a `Result`: `match` it for its `Ok(value)` and its `Err(error)`");
        }
        self.bump();
        self.eat(&Tok::Newline);
        if self.at(&Tok::RBrace) {
            return slip(start, "`{}` is no value in Rivet: `{ }` holds lines of code")
                .help("an empty list is `[]`, and an empty map `[:]`, each with its type: `let names: [string] = []`");
        }
        let none = slip(start, "`{ }` holds lines of code in Rivet, not values")
            .help("a list is `[1, 2]`, a map `[\"wood\": 5]`, and a struct is made by its name: `Gun(rounds: 5)`");
        let mut entries = Vec::new();
        let keyed = matches!(self.peek2(), Tok::Colon | Tok::Eq);
        while !self.at(&Tok::RBrace) {
            let key = match self.peek().clone() {
                Tok::Name(n) if keyed => format!("\"{n}\""),
                Tok::String(_) if keyed => self.quote(self.span()).to_string(),
                _ if keyed => return none,
                _ => String::new(),
            };
            if keyed {
                self.bump();
                if !matches!(self.peek(), Tok::Colon | Tok::Eq) {
                    return none;
                }
                self.bump();
            }
            let Ok(value) = self.expr() else {
                return none;
            };
            let value = self.quote(self.tree.expr(value).span).to_string();
            entries.push(if keyed {
                format!("{key}: {value}")
            } else {
                value
            });
            self.eat(&Tok::Newline);
            if !self.eat(&Tok::Comma) {
                break;
            }
            self.eat(&Tok::Newline);
        }
        if !self.eat(&Tok::RBrace) {
            return none;
        }
        let whole = self.from(start);
        let text = format!("[{}]", entries.join(", "));
        let d = slip(
            start,
            if keyed {
                "`{ }` holds lines of code in Rivet: a map is in `[ ]`"
            } else {
                "`{ }` holds lines of code in Rivet: a list is in `[ ]`"
            },
        );
        if text.contains("...") {
            return d.help(if keyed {
                "`[\"Size\": size, \"Position\": at]`"
            } else {
                "`[1, 2, 3]`"
            });
        }
        let d = d.help(format!("write `{text}`"));
        self.write(d, whole, text, false)
    }

    /// A word of Rivet's own where a name is given.
    fn own_word(&self) -> Option<Diagnostic> {
        let word = own_word(self.peek())?;
        let d = slip(self.span(), format!("`{word}` {OWN_WORD}"));
        Some(match self.other_name(word) {
            Some(other) => d.help(format!("choose another name, such as `{other}`")),
            None if word == "on" => {
                d.help("choose another name, such as `is_on`, or `how_many` for a count")
            }
            None => d.help("choose another name"),
        })
    }

    /// The same where a name is read: it had to be given somewhere else.
    fn own_word_read(&self) -> Option<Diagnostic> {
        let word = own_word(self.peek())?;
        Some(
            slip(self.span(), format!("`{word}` {OWN_WORD_READ}"))
                .help("give it another name where it is made, and write that here"),
        )
    }

    /// A name for what `word` was to name, by the type written after it:
    /// `ground` for `on: Ground`, `is_on` for `on: bool`.
    fn other_name(&self, word: &str) -> Option<String> {
        if *self.peek2() == Tok::Colon {
            let many = *self.tok(2) == Tok::LBracket;
            match self.tok(if many { 3 } else { 2 }) {
                Tok::Name(t) if t == "bool" && !many => return Some(format!("is_{word}")),
                Tok::Name(t) if t.starts_with(|c: char| c.is_ascii_uppercase()) => {
                    let mut name = String::new();
                    for c in t.chars() {
                        if c.is_ascii_uppercase() && !name.is_empty() {
                            name.push('_');
                        }
                        name.extend(c.to_lowercase());
                    }
                    if many {
                        name.push('s');
                    }
                    if own_word_named(&name).is_none() {
                        return Some(name);
                    }
                }
                _ => {}
            }
        }
        let a_function = self.pos > 0 && self.tokens[self.pos - 1].tok == Tok::Fn;
        let other = match word {
            "type" => "kind",
            "match" if a_function => "matches",
            "match" => "game",
            "until" => "ends",
            "loop" => "round",
            "in" => "inside",
            "use" => "used",
            "nil" => "none",
            "try" => "tries",
            "for" => "whose",
            _ => return None,
        };
        Some(other.to_string())
    }

    fn name(&mut self, what: &str) -> R<Name> {
        match self.peek().clone() {
            Tok::Name(text) => {
                let span = self.bump().span;
                Ok(Name { text, span })
            }
            _ => Err(self.own_word().unwrap_or_else(|| self.expected(what))),
        }
    }

    /// A name in a `use`'s braces, and what this file calls it.
    fn used(&mut self) -> R<Used> {
        let name = self.name("a name")?;
        let called = if self.eat(&Tok::As) {
            Some(self.name("a name after `as`")?)
        } else {
            None
        };
        Ok(Used { name, called })
    }

    fn from(&self, start: Span) -> Span {
        start.to(self.prev_end())
    }

    // ---- Statements ----

    /// `await Person.hold(player) until body`: there it is one of the call's
    /// values.
    fn until_a_value(&self) -> Option<Diagnostic> {
        self.at(&Tok::Until).then(|| {
            self.expected("the end of the line")
                .help("a call that keeps something for a while takes it as a value: `Person.hold(player, until: body)`")
        })
    }

    /// Statements up to `end`, one a line. `end` itself is not taken.
    fn body(&mut self, end: &Tok) -> R<Vec<StmtId>> {
        let mut stmts = Vec::new();
        if self.at(end) {
            return Ok(stmts);
        }
        loop {
            stmts.push(self.stmt()?);
            if self.at(end) {
                return Ok(stmts);
            }
            if !self.eat(&Tok::Newline) {
                return Err(self
                    .habit()
                    .or_else(|| self.case_alone())
                    .or_else(|| self.until_a_value())
                    .unwrap_or_else(|| self.expected("the end of the line")));
            }
            if self.at(end) {
                return Ok(stmts);
            }
        }
    }

    fn block(&mut self) -> R<Block> {
        let start = self.expect(&Tok::LBrace, "`{`")?;
        let stmts = self.body(&Tok::RBrace)?;
        self.expect(&Tok::RBrace, "`}`")?;
        Ok(Block {
            stmts,
            span: self.from(start),
        })
    }

    fn stmt(&mut self) -> R<StmtId> {
        let start = self.span();
        if self.at(&Tok::At) {
            let attrs = self.attrs()?;
            return self.decl(start, attrs);
        }
        if *self.peek2() == Tok::Newline
            && !self.text.is_empty()
            && let Tok::Name(w) = self.peek()
        {
            match w.as_str() {
                "repeat" => return Err(habits::repeat(self.text, start)),
                "do" => {
                    let says = "a block of its own has no `do` and no `end` in Rivet";
                    return Err(slip(start, says).help(
                        "write its lines alone: a name is known to the end of the block it is in",
                    ));
                }
                _ => {}
            }
        }
        if decl_keyword(self.peek())
            || (matches!(self.peek(), Tok::Name(_))
                && (matches!(self.peek2(), Tok::Name(_)) || decl_keyword(self.peek2())))
        {
            return self.decl(start, Vec::new());
        }
        self.simple()
    }

    fn attrs(&mut self) -> R<Vec<Attr>> {
        let mut attrs = Vec::new();
        while self.at(&Tok::At) {
            let start = self.bump().span;
            let name = self.name("an attribute's name after `@`")?;
            let args = if self.eat(&Tok::LParen) {
                let args = self.args(&Tok::RParen, true)?;
                self.expect(&Tok::RParen, "`)` or `,`")?;
                Some(args)
            } else {
                None
            };
            attrs.push(Attr {
                name,
                args,
                span: self.from(start),
            });
            self.eat(&Tok::Newline);
        }
        Ok(attrs)
    }

    fn mods(&mut self) -> Vec<Name> {
        let mut mods = Vec::new();
        while let Tok::Name(text) = self.peek().clone() {
            let span = self.bump().span;
            mods.push(Name { text, span });
        }
        mods
    }

    fn decl(&mut self, start: Span, attrs: Vec<Attr>) -> R<StmtId> {
        let mut mods = self.mods();
        // `text Say in Spanish { ... }`: the last word is the lines' name.
        if self.at(&Tok::In) && mods.len() >= 2 {
            let name = mods.pop().expect("two words");
            let decl = self.text_decl(name)?;
            let span = self.from(start);
            return Ok(self
                .tree
                .add_stmt(StmtKind::Decl { attrs, mods, decl }, span));
        }
        if !decl_keyword(self.peek()) {
            if let Some(d) = self.other_decl(&mods) {
                return Err(d);
            }
            let what = if mods.is_empty() {
                "a declaration after the attributes: `fn`, `struct`, `let` or the like"
            } else {
                "a declaration after these words: `fn`, `struct`, `let` or the like"
            };
            return Err(self.expected(what));
        }
        let decl = self.core_decl()?;
        let span = self.from(start);
        Ok(self
            .tree
            .add_stmt(StmtKind::Decl { attrs, mods, decl }, span))
    }

    /// `in Spanish { Rare(who) => "...", ... }`, after the lines' name.
    fn text_decl(&mut self, name: Name) -> R<DeclKind> {
        self.expect(&Tok::In, "`in`")?;
        let language = self.name("the language, as in `in Spanish`")?;
        self.expect(&Tok::LBrace, "`{`")?;
        let mut lines = Vec::new();
        while !self.at(&Tok::RBrace) {
            let line = self.name("a line's name")?;
            let values = if self.eat(&Tok::LParen) {
                let mut values = Vec::new();
                loop {
                    let value = self.name("a value's name")?;
                    let ty = if self.eat(&Tok::Colon) {
                        Some(self.ty()?)
                    } else {
                        None
                    };
                    values.push((value, ty));
                    if !self.eat(&Tok::Comma) {
                        break;
                    }
                }
                self.expect(&Tok::RParen, "`)` or `,`")?;
                Some(values)
            } else {
                None
            };
            self.expect(&Tok::FatArrow, "`=>`")?;
            let body = self.simple()?;
            lines.push(TextLine {
                name: line,
                values,
                body,
            });
            if !self.sep()? {
                break;
            }
        }
        self.expect(&Tok::RBrace, "`}`")?;
        Ok(DeclKind::Text {
            name,
            language,
            lines,
            made: None,
        })
    }

    fn core_decl(&mut self) -> R<DeclKind> {
        match self.peek() {
            Tok::Let => {
                self.bump();
                let pat = self.pattern_after("let")?;
                let ty = if self.eat(&Tok::Colon) {
                    Some(self.ty()?)
                } else {
                    None
                };
                self.expect(&Tok::Eq, "`=`")?;
                // `let panel = Frame(...) { ... }`: an Instance with its
                // children, the one block a `let` may be passed; `until
                // round` before it says what the Instance lasts until.
                if starts_postfix(self.peek()) {
                    let left = self.postfix()?;
                    let until = self.until()?;
                    if until.is_some() || self.at(&Tok::LBrace) {
                        let children = if self.at(&Tok::LBrace) {
                            Some(self.block()?)
                        } else {
                            None
                        };
                        if children.is_some() && until.is_none() && self.at(&Tok::Until) {
                            return Err(self.until_after_block(self.tree.expr(left).span));
                        }
                        return Ok(DeclKind::Let {
                            pat,
                            ty,
                            value: left,
                            children,
                            until,
                            mutable: false,
                        });
                    }
                    let (value, _) = self.climb(left, L_POSTFIX, L_COALESCE)?;
                    return Ok(DeclKind::Let {
                        pat,
                        ty,
                        value,
                        children: None,
                        until: None,
                        mutable: false,
                    });
                }
                let value = self.expr()?;
                Ok(DeclKind::Let {
                    pat,
                    ty,
                    value,
                    children: None,
                    until: None,
                    mutable: false,
                })
            }
            // `var (a, b) = f()`: each part a name that changes.
            Tok::Var if *self.peek2() == Tok::LParen => {
                self.bump();
                let pat = self.pattern()?;
                let ty = if self.eat(&Tok::Colon) {
                    Some(self.ty()?)
                } else {
                    None
                };
                self.expect(&Tok::Eq, "`=`")?;
                let value = self.expr()?;
                Ok(DeclKind::Let {
                    pat,
                    ty,
                    value,
                    children: None,
                    until: None,
                    mutable: true,
                })
            }
            Tok::Var => {
                self.bump();
                let name = self.name("a name after `var`")?;
                let ty = if self.eat(&Tok::Colon) {
                    Some(self.ty()?)
                } else {
                    None
                };
                let value = if ty.is_none() || self.at(&Tok::Eq) {
                    self.expect(&Tok::Eq, if ty.is_none() { "`=` or `:`" } else { "`=`" })?;
                    Some(self.expr()?)
                } else {
                    None
                };
                Ok(DeclKind::Var { name, ty, value })
            }
            Tok::Fn => Ok(DeclKind::Fn(self.fn_decl()?)),
            Tok::Struct => {
                self.bump();
                let name = self.name("the struct's name")?;
                let generics = self.generics()?;
                let supers = if self.eat(&Tok::Colon) {
                    self.bounds()?
                } else {
                    Vec::new()
                };
                self.expect(&Tok::LBrace, "`{`")?;
                let mut members = Vec::new();
                while !self.at(&Tok::RBrace) {
                    let attrs = self.attrs()?;
                    let member =
                        if matches!(self.peek(), Tok::Name(_)) && *self.peek2() == Tok::Colon {
                            let name = self.name("a field's name")?;
                            self.bump();
                            let ty = self.ty()?;
                            let default = if self.eat(&Tok::Eq) {
                                Some(self.expr()?)
                            } else {
                                None
                            };
                            let until = if default.is_some() {
                                self.until()?
                            } else {
                                None
                            };
                            Member::Field {
                                attrs,
                                name,
                                ty,
                                default,
                                until,
                            }
                        } else if matches!(self.peek(), Tok::Fn | Tok::Name(_)) {
                            let mut m = self.method()?;
                            m.attrs = attrs;
                            Member::Method(m)
                        } else {
                            let named = *self.peek2() == Tok::Colon;
                            return Err(self
                                .own_word()
                                .filter(|_| named)
                                .unwrap_or_else(|| self.expected("a field, a method or `}`")));
                        };
                    members.push(member);
                    if !self.sep()? {
                        break;
                    }
                }
                self.expect(&Tok::RBrace, "`}`")?;
                Ok(DeclKind::Struct {
                    name,
                    generics,
                    supers,
                    members,
                })
            }
            Tok::Enum => {
                self.bump();
                let name = self.name("the enum's name")?;
                let generics = self.generics()?;
                let supers = if self.eat(&Tok::Colon) {
                    self.bounds()?
                } else {
                    Vec::new()
                };
                self.expect(&Tok::LBrace, "`{`")?;
                let mut members = Vec::new();
                while !self.at(&Tok::RBrace) {
                    let is_case = matches!(self.peek(), Tok::Name(_))
                        && !matches!(self.peek2(), Tok::Name(_) | Tok::Fn);
                    let member = if is_case {
                        let name = self.name("a case's name")?;
                        let fields = if self.eat(&Tok::LParen) {
                            let mut fields = vec![self.case_field()?];
                            while self.eat(&Tok::Comma) {
                                fields.push(self.case_field()?);
                            }
                            self.expect(&Tok::RParen, "`)` or `,`")?;
                            Some(fields)
                        } else {
                            None
                        };
                        let goes = if self.eat(&Tok::Arrow) {
                            let mut goes = vec![self.name("a case it goes to")?];
                            while self.eat(&Tok::Pipe) {
                                goes.push(self.name("a case it goes to")?);
                            }
                            Some(goes)
                        } else {
                            None
                        };
                        CaseMember::Case { name, fields, goes }
                    } else if matches!(self.peek(), Tok::At | Tok::Fn | Tok::Name(_)) {
                        CaseMember::Method(self.method()?)
                    } else {
                        return Err(self.expected("a case, a method or `}`"));
                    };
                    members.push(member);
                    if !self.sep()? {
                        break;
                    }
                }
                self.expect(&Tok::RBrace, "`}`")?;
                Ok(DeclKind::Enum {
                    name,
                    generics,
                    supers,
                    members,
                })
            }
            Tok::Trait => {
                self.bump();
                let name = self.name("the trait's name")?;
                let generics = self.generics()?;
                let methods = self.methods()?;
                Ok(DeclKind::Trait {
                    name,
                    generics,
                    methods,
                })
            }
            Tok::Impl => {
                self.bump();
                let first = self.ty()?;
                let (trait_, ty) = if self.eat(&Tok::For) {
                    (Some(first), self.ty()?)
                } else {
                    (None, first)
                };
                let methods = self.methods()?;
                Ok(DeclKind::Impl {
                    trait_,
                    ty,
                    methods,
                })
            }
            Tok::Type => {
                self.bump();
                let name = self.name("the type's name")?;
                let generics = self.generics()?;
                // `type Coins: int` is a type of its own; `type Tally = ...`
                // another name for one.
                let distinct = generics.is_empty() && self.eat(&Tok::Colon);
                if !distinct {
                    self.expect(&Tok::Eq, "`=`, or `:` for a type of its own")?;
                }
                let ty = self.ty()?;
                let children = if distinct { None } else { self.children()? };
                Ok(DeclKind::TypeAlias {
                    name,
                    generics,
                    ty,
                    children,
                    distinct,
                })
            }
            Tok::Use => {
                self.bump();
                if let Tok::String(path) = self.peek().clone() {
                    self.bump();
                    if !self.at(&Tok::As) {
                        return Ok(DeclKind::RunLuau { path });
                    }
                    self.expect(&Tok::As, "`as` and a name for the Luau module")?;
                    let name = self.name("a name for the Luau module")?;
                    let mut items = Vec::new();
                    if self.eat(&Tok::LBrace) {
                        while !self.at(&Tok::RBrace) {
                            if self.eat(&Tok::Let) {
                                let n = self.name("the value's name")?;
                                self.expect(&Tok::Colon, "`:` and the value's type")?;
                                items.push(LuauItem::Let(n, self.ty()?));
                            } else if self.at(&Tok::Fn) {
                                items.push(LuauItem::Fn(self.fn_decl()?));
                            } else {
                                return Err(self.expected("`fn` or `let`"));
                            }
                            if !self.eat(&Tok::Newline) {
                                break;
                            }
                        }
                        self.expect(&Tok::RBrace, "`}`")?;
                    }
                    return Ok(DeclKind::UseLuau { path, name, items });
                }
                let mut path = vec![self.name("a module's name after `use`")?];
                loop {
                    if *self.peek() != Tok::Dot {
                        break;
                    }
                    if *self.peek2() == Tok::LBrace {
                        self.bump();
                        self.bump();
                        let mut names = vec![self.used()?];
                        while self.eat(&Tok::Comma) {
                            if self.at(&Tok::RBrace) {
                                break;
                            }
                            names.push(self.used()?);
                        }
                        self.expect(&Tok::RBrace, "`}` or `,`")?;
                        return Ok(DeclKind::Use {
                            path,
                            kind: UseKind::Names(names),
                        });
                    }
                    self.bump();
                    path.push(self.name("a name after `.`")?);
                }
                let kind = if self.eat(&Tok::As) {
                    UseKind::As(self.name("a name after `as`")?)
                } else {
                    UseKind::Plain
                };
                Ok(DeclKind::Use { path, kind })
            }
            _ => Err(self.expected("a declaration")),
        }
    }

    /// A separator between members: a line's end or a comma. Gives false
    /// when there is none, which must be the end of the list.
    /// The children after a type in a `type` declaration, if a `{` follows:
    /// `{ Glow: BasePart?  Controller: AnimationController { ... } }`.
    fn children(&mut self) -> R<Option<Vec<Child>>> {
        if !self.eat(&Tok::LBrace) {
            return Ok(None);
        }
        let mut children = Vec::new();
        while !self.at(&Tok::RBrace) {
            let name = self.name("a child's name")?;
            self.expect(&Tok::Colon, "`:` and the child's type")?;
            let ty = self.ty()?;
            let kids = self.children()?;
            children.push(Child {
                name,
                ty,
                children: kids,
            });
            if !self.sep()? {
                break;
            }
        }
        self.expect(&Tok::RBrace, "`}`")?;
        Ok(Some(children))
    }

    fn sep(&mut self) -> R<bool> {
        if self.eat(&Tok::Newline) || self.eat(&Tok::Comma) {
            return Ok(true);
        }
        if self.at(&Tok::RBrace) {
            return Ok(false);
        }
        Err(self.expected("the end of the line, `,` or `}`"))
    }

    fn case_field(&mut self) -> R<CaseField> {
        if matches!(self.peek(), Tok::Name(_)) && *self.peek2() == Tok::Colon {
            let name = self.name("a field's name")?;
            self.bump();
            Ok(CaseField {
                name: Some(name),
                ty: self.ty()?,
            })
        } else {
            Ok(CaseField {
                name: None,
                ty: self.ty()?,
            })
        }
    }

    fn method(&mut self) -> R<Method> {
        let attrs = self.attrs()?;
        let mods = self.mods();
        if !self.at(&Tok::Fn) {
            return Err(self.expected("`fn`"));
        }
        Ok(Method {
            attrs,
            mods,
            f: self.fn_decl()?,
        })
    }

    /// `{ fn ... }`, one method a line, for traits and `impl`.
    fn methods(&mut self) -> R<Vec<Method>> {
        self.expect(&Tok::LBrace, "`{`")?;
        let mut methods = Vec::new();
        while !self.at(&Tok::RBrace) {
            methods.push(self.method()?);
            if !self.eat(&Tok::Newline) {
                break;
            }
        }
        self.expect(&Tok::RBrace, "`}`")?;
        Ok(methods)
    }

    fn fn_decl(&mut self) -> R<FnDecl> {
        self.expect(&Tok::Fn, "`fn`")?;
        // `fn +(self, other: Money)`: a struct's operator, named by it.
        let op = match self.peek() {
            Tok::Plus => Some("+"),
            Tok::Minus => Some("-"),
            Tok::Star => Some("*"),
            Tok::Slash => Some("/"),
            Tok::SlashSlash => Some("//"),
            Tok::Percent => Some("%"),
            Tok::Caret => Some("^"),
            Tok::Lt => Some("<"),
            _ => None,
        };
        let name = match op {
            Some(op) => {
                let span = self.bump().span;
                Name {
                    text: op.to_string(),
                    span,
                }
            }
            None => self.name("the function's name")?,
        };
        let generics = self.generics()?;
        self.expect(&Tok::LParen, "`(`")?;
        let mut params = Vec::new();
        while !self.at(&Tok::RParen) {
            params.push(self.param()?);
            if !self.eat(&Tok::Comma) {
                break;
            }
        }
        self.expect(&Tok::RParen, "`)` or `,`")?;
        let ret = if self.eat(&Tok::Arrow) {
            Some(self.ty()?)
        } else {
            None
        };
        let until = if self.eat(&Tok::Until) {
            Some(self.name("a name for what it lasts until: `until life`")?)
        } else {
            None
        };
        let body = if self.at(&Tok::LBrace) {
            Some(self.block()?)
        } else {
            None
        };
        Ok(FnDecl {
            name,
            generics,
            params,
            ret,
            until,
            body,
        })
    }

    fn param(&mut self) -> R<Param> {
        if self.at(&Tok::SelfKw) {
            let span = self.bump().span;
            return Ok(Param {
                name: Name {
                    text: "self".into(),
                    span,
                },
                is_self: true,
                ty: None,
                default: None,
                many: false,
            });
        }
        let name = self.name("a parameter's name")?;
        let mut ty = None;
        let mut default = None;
        let mut many = false;
        if self.eat(&Tok::Colon) {
            ty = Some(self.ty()?);
            if self.eat(&Tok::DotDotDot) {
                many = true;
            } else if self.eat(&Tok::Eq) {
                default = Some(self.expr()?);
            }
        }
        Ok(Param {
            name,
            is_self: false,
            ty,
            default,
            many,
        })
    }

    /// A closure's or a passed block's parameters, between `|`s.
    fn cparams(&mut self) -> R<Vec<Param>> {
        self.expect(&Tok::Pipe, "`|`")?;
        let mut params = Vec::new();
        while !self.at(&Tok::Pipe) {
            let name = self.name("a parameter's name or `|`")?;
            let ty = if self.eat(&Tok::Colon) {
                Some(self.ty()?)
            } else {
                None
            };
            params.push(Param {
                name,
                is_self: false,
                ty,
                default: None,
                many: false,
            });
            if !self.eat(&Tok::Comma) {
                break;
            }
        }
        self.expect(&Tok::Pipe, "`|` or `,`")?;
        Ok(params)
    }

    fn generics(&mut self) -> R<Vec<Generic>> {
        let mut gs = Vec::new();
        if !self.eat(&Tok::LBracket) {
            return Ok(gs);
        }
        loop {
            let name = self.name("a type parameter's name")?;
            let bounds = if self.eat(&Tok::Colon) {
                self.bounds()?
            } else {
                Vec::new()
            };
            gs.push(Generic { name, bounds });
            if !self.eat(&Tok::Comma) {
                break;
            }
        }
        self.expect(&Tok::RBracket, "`]` or `,`")?;
        Ok(gs)
    }

    fn bounds(&mut self) -> R<Vec<TypeId>> {
        let mut bs = vec![self.ty()?];
        while self.eat(&Tok::Plus) {
            bs.push(self.ty()?);
        }
        Ok(bs)
    }

    /// `i--`, whose `--` starts a comment.
    fn one_less(&self, e: ExprId) -> Option<Diagnostic> {
        let span = self.tree.expr(e).span;
        let line = self.text.get(span.end as usize..)?.lines().next()?;
        if line.trim_end() != "--" {
            return None;
        }
        let name = &self.text[span.start as usize..span.end as usize];
        let whole = Span::new(span.start as usize, span.end as usize + 2);
        let new = format!("{name} -= 1");
        let d = Diagnostic::new(whole, format!("`{name}--` is `{new}` in Rivet"))
            .help("`--` starts a comment");
        Some(self.write(d, whole, new, true))
    }

    /// `on hit { |damage| ... }`, whose names go before the `{`. Where they
    /// read as a function's, the checker says it.
    fn names_inside(&self, signal: ExprId, open: Span, stop: Span) -> Diagnostic {
        let d = Diagnostic::new(
            self.mark(open, stop),
            "what an event gives is named before its block in Rivet",
        )
        .coded("event");
        let names = self.text.get(open.end as usize..).unwrap_or_default();
        let from = names.len() - names.trim_start().len();
        let last = |rest: &str| rest.find('|').map(|n| n + 2);
        let Some(len) = names.get(from + 1..).and_then(last) else {
            return d;
        };
        let names = &names[from..from + len];
        let end = open.end as usize + from + len;
        let event = self.quote(self.tree.expr(signal).span);
        let d = d.help(format!("`on {event} {names} {{ ... }}`"));
        self.write(
            d,
            Span::new(open.start as usize, end),
            format!("{names} {{"),
            true,
        )
    }

    /// A statement that is not a declaration.
    fn simple(&mut self) -> R<StmtId> {
        let start = self.span();
        let kind = match self.peek() {
            Tok::LBrace => StmtKind::Block(self.block()?),
            Tok::On => {
                self.bump();
                let signal = self.postfix()?;
                let until = self.until()?;
                let open = self.span();
                let inside = self.at(&Tok::LBrace) && *self.peek2() == Tok::Pipe;
                let (params, block) = match self.passed() {
                    Err(d) if inside => return Err(self.names_inside(signal, open, d.span)),
                    passed => passed?,
                };
                StmtKind::On {
                    signal,
                    until,
                    params,
                    block,
                }
            }
            Tok::While => {
                self.bump();
                let cond = self.cond()?;
                StmtKind::While(cond, self.block()?)
            }
            Tok::For => {
                self.bump();
                let pat = self.pattern_after("for")?;
                if !self.at(&Tok::In) {
                    let at = self.pos;
                    if let Some(d) = self.luau_for(pat) {
                        return Err(d);
                    }
                    self.pos = at;
                }
                self.expect(&Tok::In, "`in`")?;
                let iter = self.expr()?;
                StmtKind::For(pat, iter, self.block()?)
            }
            Tok::Loop => {
                self.bump();
                StmtKind::Loop(self.block()?)
            }
            Tok::Name(_) if matches!(self.peek2(), Tok::Colon) => {
                // `part:Destroy()`, with no space: `outer: go()` is a name.
                let called = matches!(self.tok(2), Tok::Name(_)) && *self.tok(3) == Tok::LParen;
                if called && self.tok_touches(2) && !self.text.is_empty() {
                    self.bump();
                    return Err(self.habit().unwrap_or_else(|| self.expected("`.`")));
                }
                let name = self.name("a loop's name")?;
                self.bump();
                if !matches!(self.peek(), Tok::For | Tok::While | Tok::Loop) {
                    return Err(self.expected("a loop after its name: `outer: for ...`"));
                }
                StmtKind::Label(name, self.simple()?)
            }
            t if starts_postfix(t) => {
                let left = self.postfix()?;
                if let Some(op) = assign_op(self.peek()) {
                    self.bump();
                    let value = self.expr()?;
                    StmtKind::Assign(op, left, value)
                } else if matches!(self.peek(), Tok::LBrace | Tok::Pipe | Tok::Until) {
                    let until = self.until()?;
                    if let Some(u) = &until
                        && !matches!(self.peek(), Tok::LBrace | Tok::Pipe)
                    {
                        let span = self.from(start);
                        return Ok(self.tree.add_stmt(StmtKind::Lasts(left, u.clone()), span));
                    }
                    let (params, block) = self.passed()?;
                    if until.is_none() && self.at(&Tok::Until) {
                        return Err(self.until_after_block(self.tree.expr(left).span));
                    }
                    StmtKind::Passed {
                        callee: left,
                        until,
                        params,
                        block,
                    }
                } else {
                    let (e, _) = self.climb(left, L_POSTFIX, L_COALESCE)?;
                    if let Some(d) = self.one_less(e) {
                        return Err(d);
                    }
                    StmtKind::Expr(e)
                }
            }
            // `await twice() |n| { }`: a call given a block, which waits.
            Tok::Await if starts_postfix(self.peek2()) => {
                self.bump();
                let call = self.postfix()?;
                if matches!(self.peek(), Tok::LBrace | Tok::Pipe | Tok::Until) {
                    let callee = self
                        .tree
                        .add(ExprKind::Prefix(PrefixOp::Await, call), self.from(start));
                    let until = self.until()?;
                    if let Some(u) = &until
                        && !matches!(self.peek(), Tok::LBrace | Tok::Pipe)
                    {
                        let span = self.from(start);
                        return Ok(self.tree.add_stmt(StmtKind::Lasts(callee, u.clone()), span));
                    }
                    let (params, block) = self.passed()?;
                    StmtKind::Passed {
                        callee,
                        until,
                        params,
                        block,
                    }
                } else {
                    // `await a ^ 2` waits for `a ^ 2`, as anywhere else.
                    let (inner, _) = self.climb(call, L_POSTFIX, L_UNARY)?;
                    let awaited = self
                        .tree
                        .add(ExprKind::Prefix(PrefixOp::Await, inner), self.from(start));
                    let (e, _) = self.climb(awaited, L_UNARY, L_COALESCE)?;
                    StmtKind::Expr(e)
                }
            }
            t if starts_expr(t) => StmtKind::Expr(self.expr()?),
            Tok::Bang => return Err(self.bang()),
            Tok::SlashSlash => {
                let d = slip(self.span(), "a comment starts with `--` in Rivet");
                return Err(self.write(d, self.span(), "--".to_string(), true));
            }
            _ => return Err(self.expected("a statement")),
        };
        let span = self.from(start);
        Ok(self.tree.add_stmt(kind, span))
    }

    /// `until owner`, before a passed block.
    fn until(&mut self) -> R<Option<Until>> {
        if self.at(&Tok::Until) {
            let word = Name {
                text: "until".into(),
                span: self.span(),
            };
            self.bump();
            let owner = self.postfix()?;
            Ok(Some(Until { word, owner }))
        } else {
            Ok(None)
        }
    }

    fn passed(&mut self) -> R<(Option<Vec<Param>>, Block)> {
        let params = if self.at(&Tok::Pipe) {
            Some(self.cparams()?)
        } else {
            None
        };
        if !self.at(&Tok::LBrace) {
            // `a || b`, read as a block's names between bars.
            if params.as_ref().is_some_and(Vec::is_empty) {
                let bars = self.tokens[self.pos - 2].span.to(self.prev_end());
                let d = slip(self.mark(bars, self.span()), "`||` is `or` in Rivet");
                return Err(self.write(d, bars, "or".to_string(), true));
            }
            return Err(self.expected("`{` and the block"));
        }
        Ok((params, self.block()?))
    }

    fn cond(&mut self) -> R<Cond> {
        let word = self.span();
        if self.eat(&Tok::Let) {
            let pat = self.pattern_after("let")?;
            self.tree.lets.insert(pat, word);
            self.expect(&Tok::Eq, "`=`")?;
            Ok(Cond::Let(pat, self.expr()?))
        } else {
            Ok(Cond::Expr(self.expr()?))
        }
    }

    // ---- Types ----

    fn ty(&mut self) -> R<TypeId> {
        let start = self.span();
        if self.eat(&Tok::Fn) {
            self.expect(&Tok::LParen, "`(`")?;
            let mut params = Vec::new();
            if !self.at(&Tok::RParen) {
                params = self.types()?;
            }
            self.expect(&Tok::RParen, "`)` or `,`")?;
            let ret = if self.eat(&Tok::Arrow) {
                Some(self.ty()?)
            } else {
                None
            };
            let span = self.from(start);
            return Ok(self.tree.add_type(TypeKind::Fn(params, ret), span));
        }
        let mut t = self.type_atom()?;
        while self.eat(&Tok::Question) {
            let span = self.from(start);
            t = self.tree.add_type(TypeKind::Optional(t), span);
        }
        Ok(t)
    }

    fn types(&mut self) -> R<Vec<TypeId>> {
        let mut ts = vec![self.ty()?];
        while self.eat(&Tok::Comma) {
            ts.push(self.ty()?);
        }
        Ok(ts)
    }

    fn type_atom(&mut self) -> R<TypeId> {
        let start = self.span();
        let kind = match self.peek() {
            // `block(Player, Lifetime)`.
            Tok::Name(_) if *self.peek2() == Tok::LParen => {
                let name = self.name("a type")?;
                self.bump();
                let mut params = Vec::new();
                if !self.at(&Tok::RParen) {
                    params = self.types()?;
                }
                self.expect(&Tok::RParen, "`)` or `,`")?;
                TypeKind::Call(name, params)
            }
            Tok::Name(_) => {
                let mut path = vec![self.name("a type")?];
                while self.eat(&Tok::Dot) {
                    path.push(self.name("a name after `.`")?);
                }
                let args = if self.eat(&Tok::LBracket) {
                    let args = self.types()?;
                    self.expect(&Tok::RBracket, "`]` or `,`")?;
                    args
                } else {
                    Vec::new()
                };
                TypeKind::Path(path, args)
            }
            Tok::LBracket => {
                self.bump();
                let a = self.ty()?;
                let kind = if self.eat(&Tok::Colon) {
                    TypeKind::Map(a, self.ty()?)
                } else {
                    TypeKind::List(a)
                };
                self.expect(&Tok::RBracket, "`]`")?;
                kind
            }
            Tok::LParen => {
                self.bump();
                if self.eat(&Tok::RParen) {
                    TypeKind::Unit
                } else {
                    let first = self.ty()?;
                    if self.eat(&Tok::RParen) {
                        return Ok(first);
                    }
                    self.expect(&Tok::Comma, "`,` or `)`")?;
                    let mut items = vec![first];
                    items.extend(self.types()?);
                    self.expect(&Tok::RParen, "`)` or `,`")?;
                    TypeKind::Tuple(items)
                }
            }
            // `Lying(until: Moment)`: a value's name, not a type.
            _ => {
                return Err(self
                    .own_word()
                    .filter(|_| *self.peek2() == Tok::Colon)
                    .unwrap_or_else(|| self.expected("a type")));
            }
        };
        let span = self.from(start);
        Ok(self.tree.add_type(kind, span))
    }

    // ---- Patterns ----

    /// A pattern after a word that needs one, with a message that names the
    /// word when none comes: `let = 5`.
    fn pattern_after(&mut self, word: &str) -> R<PatId> {
        match self.peek() {
            Tok::Name(_)
            | Tok::Number(..)
            | Tok::Minus
            | Tok::String(_)
            | Tok::True
            | Tok::False
            | Tok::Nil
            | Tok::LParen => self.pattern(),
            _ => Err(self
                .own_word()
                .unwrap_or_else(|| self.expected(&format!("a name after `{word}`")))),
        }
    }

    fn pattern(&mut self) -> R<PatId> {
        let start = self.span();
        let kind = match self.peek().clone() {
            Tok::Name(text) => {
                let first = self.name("a pattern")?;
                if self.at(&Tok::LParen) {
                    PatKind::Case {
                        path: vec![first],
                        args: Some(self.pat_args()?),
                    }
                } else if self.at(&Tok::Dot) {
                    let mut path = vec![first];
                    while self.eat(&Tok::Dot) {
                        path.push(self.name("a case's name after `.`")?);
                    }
                    let args = if self.at(&Tok::LParen) {
                        Some(self.pat_args()?)
                    } else {
                        None
                    };
                    PatKind::Case { path, args }
                } else if self.eat(&Tok::Is) {
                    PatKind::Is(first, self.ty()?)
                } else {
                    PatKind::Name(text)
                }
            }
            Tok::LParen => {
                self.bump();
                let mut items = vec![self.pattern()?];
                self.expect(&Tok::Comma, "`,`: a pattern in parentheses is a tuple")?;
                items.push(self.pattern()?);
                while self.eat(&Tok::Comma) {
                    items.push(self.pattern()?);
                }
                self.expect(&Tok::RParen, "`)` or `,`")?;
                PatKind::Tuple(items)
            }
            _ => {
                let a = self.lit_pat()?;
                if self.eat(&Tok::DotDot) {
                    PatKind::Range(a, self.lit_pat()?)
                } else {
                    PatKind::Lit(a)
                }
            }
        };
        let span = self.from(start);
        Ok(self.tree.add_pat(kind, span))
    }

    fn pat_args(&mut self) -> R<Vec<PatId>> {
        self.expect(&Tok::LParen, "`(`")?;
        let mut args = vec![self.pat_arg()?];
        while self.eat(&Tok::Comma) {
            args.push(self.pat_arg()?);
        }
        self.expect(&Tok::RParen, "`)` or `,`")?;
        Ok(args)
    }

    /// One of a struct's or a case's values in a pattern: a pattern, or
    /// `name: pattern` for the value of that name.
    fn pat_arg(&mut self) -> R<PatId> {
        if matches!(self.peek(), Tok::Name(_)) && *self.peek2() == Tok::Colon {
            let start = self.span();
            let name = self.name("a value's name")?;
            self.bump();
            let pat = self.pattern()?;
            let span = self.from(start);
            return Ok(self.tree.add_pat(PatKind::Named(name, pat), span));
        }
        self.pattern()
    }

    fn lit_pat(&mut self) -> R<Lit> {
        let lit = match self.peek().clone() {
            Tok::Number(n, whole) => Lit::Number(n, whole),
            Tok::Minus => {
                self.bump();
                match self.peek().clone() {
                    Tok::Number(n, whole) => Lit::Number(-n, whole),
                    _ => return Err(self.expected("a number after `-`")),
                }
            }
            Tok::String(s) => Lit::String(s),
            Tok::True => Lit::Bool(true),
            Tok::False => Lit::Bool(false),
            Tok::Nil => Lit::Nil,
            Tok::Dot => {
                let d = self.expected("a pattern");
                return Err(match self.peek2() {
                    Tok::Name(n) => d.help(format!("a pattern names a case alone: `{n}`")),
                    _ => d,
                });
            }
            _ => {
                let named = matches!(
                    self.peek2(),
                    Tok::Comma | Tok::RParen | Tok::Colon | Tok::FatArrow
                );
                return Err(self
                    .own_word()
                    .filter(|_| named)
                    .unwrap_or_else(|| self.expected("a pattern")));
            }
        };
        self.bump();
        Ok(lit)
    }

    fn or_pattern(&mut self) -> R<Vec<PatId>> {
        let mut pats = vec![self.pattern()?];
        while self.eat(&Tok::Pipe) {
            pats.push(self.pattern()?);
        }
        Ok(pats)
    }

    // ---- Expressions ----

    fn expr(&mut self) -> R<ExprId> {
        let start = self.span();
        match self.peek() {
            Tok::Pipe => {
                let params = self.cparams()?;
                let (ret, body) = if self.eat(&Tok::Arrow) {
                    let ret = self.ty()?;
                    (Some(ret), ClosureBody::Block(self.block()?))
                } else if self.at(&Tok::LBrace) {
                    (None, ClosureBody::Block(self.block()?))
                } else {
                    let head = self.from(start);
                    let body = self.expr()?;
                    if assign_op(self.peek()).is_some() {
                        return Err(self.closure_sets(head, body));
                    }
                    (None, ClosureBody::Expr(body))
                };
                let span = self.from(start);
                Ok(self.tree.add(ExprKind::Closure { params, ret, body }, span))
            }
            Tok::Return | Tok::Break | Tok::Continue => self.jump(),
            _ => Ok(self.binary(L_COALESCE)?.0),
        }
    }

    /// The loop a `break` or `continue` names, as in `break outer`.
    fn label(&mut self) -> Option<Name> {
        let Tok::Name(text) = self.peek().clone() else {
            return None;
        };
        let span = self.bump().span;
        Some(Name { text, span })
    }

    fn jump(&mut self) -> R<ExprId> {
        let t = self.bump();
        let kind = match t.tok {
            Tok::Return => {
                if starts_expr(self.peek()) {
                    ExprKind::Return(Some(self.expr()?))
                } else {
                    ExprKind::Return(None)
                }
            }
            Tok::Break => ExprKind::Break(self.label()),
            _ => ExprKind::Continue(self.label()),
        };
        let span = self.from(t.span);
        Ok(self.tree.add(kind, span))
    }

    /// An expression whose loosest operator binds at least as tight as `min`,
    /// with the level of that operator.
    fn binary(&mut self, min: u8) -> R<(ExprId, u8)> {
        let start = self.span();
        let prefix = match self.peek() {
            Tok::Not => Some((PrefixOp::Not, L_NOT)),
            Tok::Minus => Some((PrefixOp::Neg, L_UNARY)),
            Tok::Await => Some((PrefixOp::Await, L_UNARY)),
            Tok::Try => Some((PrefixOp::Try, L_UNARY)),
            Tok::Catch => Some((PrefixOp::Catch, L_UNARY)),
            _ => None,
        };
        let (left, level) = match prefix {
            Some((op, level)) => {
                if min > level {
                    return Err(Diagnostic::new(
                        self.span(),
                        format!(
                            "`{}` binds looser than what comes before it; put this in parentheses",
                            op.symbol()
                        ),
                    ));
                }
                self.bump();
                let (inner, within) = self.binary(level)?;
                self.loose(inner, within);
                let span = self.from(start);
                (self.tree.add(ExprKind::Prefix(op, inner), span), level)
            }
            None => (self.postfix()?, L_POSTFIX),
        };
        self.climb(left, level, min)
    }

    /// Takes binary operators after `left` while they bind at least as tight
    /// as `min`.
    fn climb(&mut self, mut left: ExprId, mut level: u8, min: u8) -> R<(ExprId, u8)> {
        loop {
            let tok = self.peek().clone();
            let (op_level, need_left) = match tok {
                Tok::QQ => (L_COALESCE, L_OR),
                Tok::Or => (L_OR, L_OR),
                Tok::And => (L_AND, L_AND),
                Tok::EqEq | Tok::Ne | Tok::Lt | Tok::Le | Tok::Gt | Tok::Ge | Tok::Is => {
                    (L_CMP, L_RANGE)
                }
                Tok::DotDot => (L_RANGE, L_ADD),
                Tok::Plus | Tok::Minus => (L_ADD, L_ADD),
                Tok::Star | Tok::Slash | Tok::SlashSlash | Tok::Percent => (L_MUL, L_MUL),
                Tok::As | Tok::AsOpt => (L_CAST, L_CAST),
                Tok::Caret => (L_POW, L_POSTFIX),
                _ => return Ok((left, level)),
            };
            if op_level < min {
                return Ok((left, level));
            }
            if level < need_left {
                let why = match op_level {
                    L_CMP => "comparisons do not chain; join them with `and`",
                    L_RANGE => "ranges do not chain",
                    L_POW => "put the left side of `^` in parentheses",
                    _ => "put the left side in parentheses",
                };
                return Err(Diagnostic::new(self.span(), why));
            }
            let start = self.tree.expr(left).span;
            self.loose(left, level);
            self.bump();
            let kind = match tok {
                Tok::QQ => {
                    let right = if matches!(self.peek(), Tok::Return | Tok::Break | Tok::Continue) {
                        self.jump()?
                    } else {
                        let (right, within) = self.binary(L_COALESCE)?;
                        self.loose(right, within);
                        right
                    };
                    ExprKind::Binary(BinOp::Coalesce, left, right)
                }
                Tok::Is => self.is_what(left)?,
                Tok::As => ExprKind::As(left, self.ty()?),
                Tok::AsOpt => ExprKind::AsOpt(left, self.ty()?),
                _ => {
                    let (op, right_min) = match tok {
                        Tok::Or => (BinOp::Or, L_AND),
                        Tok::And => (BinOp::And, L_NOT),
                        Tok::EqEq => (BinOp::Eq, L_RANGE),
                        Tok::Ne => (BinOp::Ne, L_RANGE),
                        Tok::Lt => (BinOp::Lt, L_RANGE),
                        Tok::Le => (BinOp::Le, L_RANGE),
                        Tok::Gt => (BinOp::Gt, L_RANGE),
                        Tok::Ge => (BinOp::Ge, L_RANGE),
                        Tok::DotDot => (BinOp::Range, L_ADD),
                        Tok::Plus => (BinOp::Add, L_MUL),
                        Tok::Minus => (BinOp::Sub, L_MUL),
                        Tok::Star => (BinOp::Mul, L_CAST),
                        Tok::Slash => (BinOp::Div, L_CAST),
                        Tok::SlashSlash => (BinOp::FloorDiv, L_CAST),
                        Tok::Percent => (BinOp::Mod, L_CAST),
                        _ => (BinOp::Pow, L_UNARY),
                    };
                    let (right, within) = self.binary(right_min)?;
                    self.loose(right, within);
                    ExprKind::Binary(op, left, right)
                }
            };
            let span = self.from(start);
            left = self.tree.add(kind, span);
            level = op_level;
        }
    }

    /// Notes a value with an operator in it and no brackets round it, by the
    /// level of its loosest.
    fn loose(&mut self, e: ExprId, level: u8) {
        if level < L_POSTFIX {
            self.tree.unbracketed.insert(e);
        }
    }

    fn postfix(&mut self) -> R<ExprId> {
        let mut e = self.primary()?;
        loop {
            let start = self.tree.expr(e).span;
            let kind = match self.peek() {
                Tok::LParen => {
                    self.bump();
                    let args = self.args(&Tok::RParen, true)?;
                    self.expect(&Tok::RParen, "`)` or `,`")?;
                    ExprKind::Call(e, args)
                }
                Tok::LBracket => {
                    self.bump();
                    let mut items = vec![self.expr()?];
                    while self.eat(&Tok::Comma) {
                        items.push(self.expr()?);
                    }
                    self.expect(&Tok::RBracket, "`]` or `,`")?;
                    ExprKind::Index(e, items)
                }
                Tok::Dot => {
                    self.bump();
                    self.by_number(e)?;
                    ExprKind::Field(e, self.name("a name after `.`")?)
                }
                Tok::QDot => {
                    self.bump();
                    self.by_number(e)?;
                    ExprKind::OptField(e, self.name("a name after `?.`")?)
                }
                Tok::Bang => {
                    self.bump();
                    ExprKind::Unwrap(e)
                }
                _ => return Ok(e),
            };
            let span = self.from(start);
            e = self.tree.add(kind, span);
        }
    }

    /// `bags.1`, where other languages read a tuple's second value.
    fn by_number(&self, of: ExprId) -> R<()> {
        let Tok::Number(..) = self.peek() else {
            return Ok(());
        };
        let of = super::print::print_expr(&self.tree, of);
        let (value, list) = if of.len() <= 40 && !of.contains('\n') {
            (of.as_str(), of.as_str())
        } else {
            ("...", "list")
        };
        Err(
            Diagnostic::new(self.span(), "nothing is read by a number after a `.`").help(format!(
                "name the values of a `(a, b)`, `let (a, b) = {value}`; an item of a list is `{list}[1]`"
            )),
        )
    }

    /// What follows `is`: a type, or `.` and a case's name, each after a `not`
    /// or alone.
    fn is_what(&mut self, left: ExprId) -> R<ExprKind> {
        let word = self.tokens[self.pos.saturating_sub(1)].span;
        let not = self.eat(&Tok::Not);
        let word = word.to(self.prev_end());
        let none = matches!(self.peek(), Tok::Nil)
            || matches!(self.peek(), Tok::Name(w) if matches!(w.as_str(), "None" | "null" | "undefined"));
        if none && !self.text.is_empty() {
            let op = if not { "!=" } else { "==" };
            let whole = word.to(self.span());
            let value = self.quote(self.tree.expr(left).span);
            let d = slip(whole, "`is` asks for a type or a case, and nil is neither")
                .help(format!("`{value} {op} nil`"));
            return Err(self.write(d, whole, format!("{op} nil"), true));
        }
        if !self.eat(&Tok::Dot) {
            return Ok(ExprKind::Is(left, not, self.ty()?));
        }
        let case = self.name("a case's name after `.`")?;
        // `is` asks only which case it is, whatever that case holds.
        if self.at(&Tok::LParen) {
            let op = if not { "!=" } else { "==" };
            return Err(Diagnostic::new(
                self.span(),
                format!(
                    "`is` asks only which case it is, and `.{}(` says what it holds too",
                    case.text
                ),
            )
            .help(format!(
                "ask for the whole value with `{op}`: `{op} .{}(...)`",
                case.text
            ))
            .old_form(Fix::Replace {
                title: format!("Write `{op}`"),
                span: word,
                text: op.to_string(),
            }));
        }
        Ok(ExprKind::IsCase(left, not, case))
    }

    /// Arguments up to `end`, each a value or `name: value`.
    fn args(&mut self, end: &Tok, trailing_comma: bool) -> R<Vec<Arg>> {
        let mut args = Vec::new();
        while !self.at(end) {
            let name = if matches!(self.peek(), Tok::Name(_)) && *self.peek2() == Tok::Colon {
                let n = self.name("a name")?;
                self.bump();
                Some(n)
            } else if self.at(&Tok::Until) {
                // `Person.hold(player, until: body)`.
                let span = self.bump().span;
                self.expect(&Tok::Colon, "`:`, as in `until: body`")?;
                Some(Name {
                    text: "until".into(),
                    span,
                })
            } else {
                None
            };
            let value = self.expr()?;
            let spread = self.eat(&Tok::DotDotDot);
            args.push(Arg {
                name,
                value,
                spread,
            });
            if !self.eat(&Tok::Comma) {
                break;
            }
            if !trailing_comma && self.at(end) {
                return Err(self.expected("a value after `,`"));
            }
        }
        Ok(args)
    }

    fn primary(&mut self) -> R<ExprId> {
        let start = self.span();
        let kind = match self.peek().clone() {
            Tok::Number(n, whole) => {
                self.bump();
                ExprKind::Number(n, whole)
            }
            Tok::String(s) => {
                self.bump();
                ExprKind::String(s)
            }
            Tok::StrStart(s) => {
                self.bump();
                let mut pieces = Vec::new();
                if !s.is_empty() {
                    pieces.push(Piece::Text(s));
                }
                loop {
                    pieces.push(Piece::Expr(self.expr()?));
                    match self.peek().clone() {
                        Tok::StrMid(s) => {
                            self.bump();
                            if !s.is_empty() {
                                pieces.push(Piece::Text(s));
                            }
                        }
                        Tok::StrEnd(s) => {
                            self.bump();
                            if !s.is_empty() {
                                pieces.push(Piece::Text(s));
                            }
                            break;
                        }
                        Tok::Colon => {
                            let value = match pieces.last() {
                                Some(Piece::Expr(e)) => self.tree.expr(*e).span,
                                _ => start,
                            };
                            let value = self.quote(value);
                            return Err(slip(
                                self.span(),
                                "a value in a string has no format after it",
                            )
                            .help(format!(
                                "one decimal is `{{string.format(\"%.1f\", {value})}}`"
                            )));
                        }
                        _ => return Err(self.expected("`}` to end the value in the string")),
                    }
                }
                ExprKind::Interp(pieces)
            }
            Tok::True => {
                self.bump();
                ExprKind::Bool(true)
            }
            Tok::False => {
                self.bump();
                ExprKind::Bool(false)
            }
            Tok::Nil => {
                self.bump();
                ExprKind::Nil
            }
            Tok::SelfKw => {
                self.bump();
                ExprKind::SelfValue
            }
            Tok::Name(n) => {
                self.bump();
                ExprKind::Name(n)
            }
            Tok::Dot => {
                self.bump();
                ExprKind::Case(self.name("a case's name after `.`")?)
            }
            Tok::LParen => {
                self.bump();
                if self.eat(&Tok::RParen) {
                    ExprKind::Unit
                } else {
                    let first = self.expr()?;
                    if self.eat(&Tok::RParen) {
                        // Keep the inner node, widened to cover the parentheses.
                        let span = self.from(start);
                        self.tree.exprs[first as usize].span = span;
                        return Ok(first);
                    }
                    self.expect(&Tok::Comma, "`)` or `,`")?;
                    let mut items = vec![first, self.expr()?];
                    while self.eat(&Tok::Comma) {
                        if self.at(&Tok::RParen) {
                            break;
                        }
                        items.push(self.expr()?);
                    }
                    self.expect(&Tok::RParen, "`)` or `,`")?;
                    ExprKind::Tuple(items)
                }
            }
            Tok::LBracket => {
                self.bump();
                if self.eat(&Tok::RBracket) {
                    ExprKind::List(Vec::new())
                } else if self.eat(&Tok::Colon) {
                    self.expect(&Tok::RBracket, "`]`: an empty map is `[:]`")?;
                    ExprKind::Map(Vec::new())
                } else {
                    let first = self.expr()?;
                    if self.eat(&Tok::Colon) {
                        let mut entries = vec![(first, self.expr()?)];
                        while self.eat(&Tok::Comma) {
                            if self.at(&Tok::RBracket) {
                                break;
                            }
                            let k = self.expr()?;
                            self.expect(&Tok::Colon, "`:` and the value")?;
                            entries.push((k, self.expr()?));
                        }
                        self.expect(&Tok::RBracket, "`]` or `,`")?;
                        ExprKind::Map(entries)
                    } else {
                        let mut items = vec![first];
                        while self.eat(&Tok::Comma) {
                            if self.at(&Tok::RBracket) {
                                break;
                            }
                            items.push(self.expr()?);
                        }
                        self.expect(&Tok::RBracket, "`]` or `,`")?;
                        ExprKind::List(items)
                    }
                }
            }
            Tok::If => return self.if_expr(),
            Tok::Match => {
                self.bump();
                let scrutinee = self.expr()?;
                self.expect(&Tok::LBrace, "`{`")?;
                let mut arms = Vec::new();
                while !self.at(&Tok::RBrace) {
                    let head = self.span();
                    let pats = self.or_pattern()?;
                    if self.at(&Tok::Comma)
                        && let Some(d) = self.comma_cases(head)
                    {
                        return Err(d);
                    }
                    let guard = if self.eat(&Tok::If) {
                        Some(self.expr()?)
                    } else {
                        None
                    };
                    self.expect(&Tok::FatArrow, "`=>`")?;
                    let body = self.simple()?;
                    arms.push(Arm { pats, guard, body });
                    if !self.sep()? {
                        break;
                    }
                }
                self.expect(&Tok::RBrace, "`}`")?;
                ExprKind::Match { scrutinee, arms }
            }
            Tok::Bang => return Err(self.bang()),
            Tok::LBrace => return Err(self.brace_value()),
            Tok::On if *self.peek2() != Tok::Colon => {
                return Err(slip(
                    self.span(),
                    "`on` starts a line of its own, not a value among others",
                )
                .help(
                    "name what it hears first, `let button = TextButton(...)`, and on a line after that one `on button.Activated { ... }`",
                ));
            }
            _ => {
                let named = *self.peek() == Tok::Until || *self.peek2() == Tok::Colon;
                return Err(self
                    .own_word_read()
                    .filter(|_| named)
                    .unwrap_or_else(|| self.expected("a value")));
            }
        };
        let span = self.from(start);
        Ok(self.tree.add(kind, span))
    }

    fn if_expr(&mut self) -> R<ExprId> {
        let start = self.expect(&Tok::If, "`if`")?;
        let cond = self.cond()?;
        let then = self.block()?;
        let els = if self.eat(&Tok::Else) {
            if self.at(&Tok::If) {
                Some(Else::If(self.if_expr()?))
            } else {
                Some(Else::Block(self.block()?))
            }
        } else {
            None
        };
        let span = self.from(start);
        Ok(self.tree.add(ExprKind::If { cond, then, els }, span))
    }
}

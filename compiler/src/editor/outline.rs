//! A file's outline: what it declares, as the editor lists it beside the
//! code and in its breadcrumbs. Read from the lexer's tokens alone, so a
//! file that doesn't parse yet still has one.

use crate::source::Span;
use crate::syntax::lexer::{Tok, Token};

/// The kinds the Language Server Protocol numbers (`SymbolKind`).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    Namespace = 3,
    Class = 5,
    Method = 6,
    Field = 8,
    Enum = 10,
    Interface = 11,
    Function = 12,
    Variable = 13,
    Constant = 14,
    EnumMember = 22,
    Struct = 23,
    Event = 24,
}

#[derive(Debug, PartialEq)]
pub struct Item {
    pub name: String,
    /// What follows the name: a function's values and what it gives, a
    /// field's type.
    pub detail: String,
    pub kind: Kind,
    /// From its first word to its last.
    pub span: Span,
    /// Its name.
    pub name_span: Span,
    pub children: Vec<Item>,
}

use super::grammar::MODIFIERS;

/// What a body holds.
#[derive(Clone, Copy, PartialEq)]
enum Body {
    File,
    Struct,
    Enum,
}

pub fn outline(text: &str, tokens: &[Token]) -> Vec<Item> {
    let mut r = Reader {
        text,
        toks: tokens,
        at: 0,
    };
    r.items(Body::File)
}

struct Reader<'a> {
    text: &'a str,
    toks: &'a [Token],
    at: usize,
}

impl Reader<'_> {
    fn tok(&self, i: usize) -> Option<&Tok> {
        self.toks.get(i).map(|t| &t.tok)
    }

    fn name_at(&self, i: usize) -> Option<&str> {
        match self.tok(i)? {
            Tok::Name(n) => Some(n),
            _ => None,
        }
    }

    fn slice(&self, from: u32, to: u32) -> &str {
        self.text.get(from as usize..to as usize).unwrap_or("")
    }

    /// The items of a body, up to its `}` (which is left) or the end.
    fn items(&mut self, body: Body) -> Vec<Item> {
        let mut out = Vec::new();
        loop {
            while matches!(self.tok(self.at), Some(Tok::Newline)) {
                self.at += 1;
            }
            match self.tok(self.at) {
                None | Some(Tok::Eof) | Some(Tok::RBrace) => return out,
                _ => {}
            }
            let start = self.at;
            if let Some(item) = self.item(body) {
                out.push(item);
            }
            if self.at == start {
                self.skip_statement();
            }
        }
    }

    /// One statement, if it declares something; `self.at` moves past what
    /// it read.
    fn item(&mut self, body: Body) -> Option<Item> {
        let first = self.toks[self.at].span.start;
        // `@id(...)` and other marks before a declaration.
        while matches!(self.tok(self.at), Some(Tok::At)) {
            self.at += 1;
            if self.name_at(self.at).is_some() {
                self.at += 1;
            }
            if matches!(self.tok(self.at), Some(Tok::LParen)) {
                self.skip_group();
            }
            while matches!(self.tok(self.at), Some(Tok::Newline)) {
                self.at += 1;
            }
        }
        let mut words = Vec::new();
        while let Some(n) = self.name_at(self.at) {
            // A word is a modifier only before a declaration, a block or
            // another word: `value: int` is a field named `value`.
            let declares = matches!(
                self.tok(self.at + 1),
                Some(
                    Tok::Fn
                        | Tok::Struct
                        | Tok::Enum
                        | Tok::Let
                        | Tok::Var
                        | Tok::Type
                        | Tok::Trait
                        | Tok::On
                        | Tok::LBrace
                        | Tok::Name(_)
                )
            );
            if !MODIFIERS.contains(&n) || !declares {
                break;
            }
            words.push(n.to_string());
            self.at += 1;
        }
        let i = self.at;
        match self.tok(i)? {
            Tok::Fn => {
                let name = self.name_at(i + 1)?.to_string();
                let name_span = self.toks[i + 1].span;
                self.at = i + 2;
                let head_end = self.until_body();
                let detail = self.slice(name_span.end, head_end).trim().to_string();
                let end = self.past_body();
                let kind = if body == Body::File {
                    Kind::Function
                } else {
                    Kind::Method
                };
                Some(self.made(name, detail, kind, first, end, name_span, Vec::new()))
            }
            Tok::Struct | Tok::Enum | Tok::Type | Tok::Trait => {
                let is_enum = matches!(self.tok(i), Some(Tok::Enum));
                let is_type = matches!(self.tok(i), Some(Tok::Type));
                let is_trait = matches!(self.tok(i), Some(Tok::Trait));
                let name = self.name_at(i + 1)?.to_string();
                let name_span = self.toks[i + 1].span;
                self.at = i + 2;
                let head_end = self.until_body();
                let mut detail = words.join(" ");
                let rest = self.slice(name_span.end, head_end).trim();
                if !rest.is_empty() {
                    if !detail.is_empty() {
                        detail.push(' ');
                    }
                    detail.push_str(rest);
                }
                let mut children = Vec::new();
                let end = if matches!(self.tok(self.at), Some(Tok::LBrace)) {
                    self.at += 1;
                    children = self.items(if is_enum { Body::Enum } else { Body::Struct });
                    let end = self.toks.get(self.at).map_or(name_span.end, |t| t.span.end);
                    if matches!(self.tok(self.at), Some(Tok::RBrace)) {
                        self.at += 1;
                    }
                    end
                } else {
                    name_span.end
                };
                let kind = if is_enum {
                    Kind::Enum
                } else if is_trait {
                    Kind::Interface
                } else if is_type {
                    Kind::Class
                } else {
                    Kind::Struct
                };
                Some(self.made(name, detail, kind, first, end, name_span, children))
            }
            // `impl BasePart { ... }` holds methods it adds.
            Tok::Impl if body == Body::File => {
                let from = self.toks.get(i + 1)?.span.start;
                self.at = i + 1;
                let to = self.until_body();
                let name_span = Span {
                    start: from,
                    end: to,
                };
                let name = self.slice(from, to).to_string();
                self.at += 1;
                let children = self.items(Body::Struct);
                let end = self.toks.get(self.at).map_or(to, |t| t.span.end);
                if matches!(self.tok(self.at), Some(Tok::RBrace)) {
                    self.at += 1;
                }
                Some(self.made(
                    name,
                    "impl".into(),
                    Kind::Namespace,
                    first,
                    end,
                    name_span,
                    children,
                ))
            }
            Tok::Let | Tok::Var if body == Body::File => {
                let is_let = matches!(self.tok(i), Some(Tok::Let));
                let name = self.name_at(i + 1)?.to_string();
                let name_span = self.toks[i + 1].span;
                self.at = i + 2;
                let detail = if matches!(self.tok(self.at), Some(Tok::Colon)) {
                    let from = self.toks[self.at].span.end;
                    let mut j = self.at + 1;
                    while !matches!(self.tok(j), None | Some(Tok::Eq | Tok::Newline | Tok::Eof)) {
                        j += 1;
                    }
                    self.slice(from, self.toks[j - 1].span.end)
                        .trim()
                        .to_string()
                } else {
                    String::new()
                };
                let end = self.skip_statement();
                let kind = if is_let && name.chars().all(|c| !c.is_lowercase()) {
                    Kind::Constant
                } else {
                    Kind::Variable
                };
                Some(self.made(name, detail, kind, first, end, name_span, Vec::new()))
            }
            Tok::On if body == Body::File => {
                let from = self.toks.get(i + 1)?.span.start;
                let mut j = i + 1;
                while !matches!(
                    self.tok(j),
                    None | Some(Tok::LBrace | Tok::Pipe | Tok::Until | Tok::Newline | Tok::Eof)
                ) {
                    j += 1;
                }
                let to = self.toks[j - 1].span.end;
                let name = format!("on {}", self.slice(from, to));
                let name_span = Span {
                    start: self.toks[i].span.start,
                    end: to,
                };
                let end = self.skip_statement();
                Some(self.made(
                    name,
                    String::new(),
                    Kind::Event,
                    first,
                    end,
                    name_span,
                    Vec::new(),
                ))
            }
            Tok::Name(n) if body == Body::File && n == "test" && words.is_empty() => {
                let Some(Tok::LParen) = self.tok(i + 1) else {
                    return None;
                };
                let title = match self.tok(i + 2) {
                    Some(Tok::String(s)) => s.clone(),
                    _ => return None,
                };
                let name_span = Span {
                    start: self.toks[i].span.start,
                    end: self.toks[i + 2].span.end,
                };
                let end = self.skip_statement();
                Some(self.made(
                    format!("test \"{title}\""),
                    String::new(),
                    Kind::Function,
                    first,
                    end,
                    name_span,
                    Vec::new(),
                ))
            }
            // `client { ... }` holds the client's declarations.
            Tok::LBrace if body == Body::File && words.len() == 1 && words[0] == "client" => {
                let name_span = self.toks[i - 1].span;
                self.at = i + 1;
                let children = self.items(Body::File);
                let end = self.toks.get(self.at).map_or(name_span.end, |t| t.span.end);
                if matches!(self.tok(self.at), Some(Tok::RBrace)) {
                    self.at += 1;
                }
                Some(self.made(
                    "client".into(),
                    String::new(),
                    Kind::Namespace,
                    first,
                    end,
                    name_span,
                    children,
                ))
            }
            Tok::Name(n) if body == Body::Struct && matches!(self.tok(i + 1), Some(Tok::Colon)) => {
                let name = n.clone();
                let name_span = self.toks[i].span;
                let from = self.toks[i + 1].span.end;
                self.at = i + 1;
                let end = self.skip_statement();
                let detail = self.slice(from, end);
                let detail = detail.split(" = ").next().unwrap_or("").trim().to_string();
                Some(self.made(name, detail, Kind::Field, first, end, name_span, Vec::new()))
            }
            Tok::Name(n) if body == Body::Enum => {
                let name = n.clone();
                let name_span = self.toks[i].span;
                self.at = i + 1;
                let end = self.skip_statement();
                let detail = self.slice(name_span.end, end).trim().to_string();
                Some(self.made(
                    name,
                    detail,
                    Kind::EnumMember,
                    first,
                    end,
                    name_span,
                    Vec::new(),
                ))
            }
            _ => None,
        }
    }

    #[allow(clippy::too_many_arguments)]
    fn made(
        &self,
        name: String,
        detail: String,
        kind: Kind,
        start: u32,
        end: u32,
        name_span: Span,
        children: Vec<Item>,
    ) -> Item {
        Item {
            name,
            detail,
            kind,
            span: Span {
                start,
                end: end.max(name_span.end),
            },
            name_span,
            children,
        }
    }

    /// Moves to the `{` that opens a declaration's body, or the line's end,
    /// past any brackets; gives where the text before it ends.
    fn until_body(&mut self) -> u32 {
        let mut last = self.toks[self.at.saturating_sub(1)].span.end;
        loop {
            match self.tok(self.at) {
                None | Some(Tok::Eof | Tok::Newline | Tok::LBrace | Tok::RBrace) => return last,
                Some(Tok::LParen | Tok::LBracket) => {
                    self.skip_group();
                    last = self.toks[self.at - 1].span.end;
                }
                _ => {
                    last = self.toks[self.at].span.end;
                    self.at += 1;
                }
            }
        }
    }

    /// Past a `{ ... }` body at `self.at`, if there is one; gives where it
    /// ends.
    fn past_body(&mut self) -> u32 {
        if matches!(self.tok(self.at), Some(Tok::LBrace)) {
            self.skip_group();
        }
        self.toks[self.at.saturating_sub(1)].span.end
    }

    /// Past a bracketed group that opens at `self.at`.
    fn skip_group(&mut self) {
        let mut depth = 0i32;
        while let Some(t) = self.tok(self.at) {
            match t {
                Tok::LParen | Tok::LBracket | Tok::LBrace => depth += 1,
                Tok::RParen | Tok::RBracket | Tok::RBrace => depth -= 1,
                Tok::Eof => return,
                _ => {}
            }
            self.at += 1;
            if depth <= 0 {
                return;
            }
        }
    }

    /// Past the rest of a statement: to its line's end, past any brackets
    /// it opens, and past lines that go on from it. Gives where it ends.
    fn skip_statement(&mut self) -> u32 {
        let mut end = self.toks.get(self.at).map_or(0, |t| t.span.start);
        loop {
            match self.tok(self.at) {
                None | Some(Tok::Eof | Tok::RBrace) => return end,
                Some(Tok::Newline) => {
                    // A line that starts with `.` or `else` goes on.
                    let mut j = self.at;
                    while matches!(self.tok(j), Some(Tok::Newline)) {
                        j += 1;
                    }
                    if matches!(self.tok(j), Some(Tok::Dot | Tok::QDot | Tok::Else)) {
                        self.at = j;
                        continue;
                    }
                    return end;
                }
                Some(Tok::LParen | Tok::LBracket | Tok::LBrace) => {
                    self.skip_group();
                    end = self.toks[self.at - 1].span.end;
                }
                _ => {
                    end = self.toks[self.at].span.end;
                    self.at += 1;
                }
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn names(items: &[Item]) -> Vec<String> {
        items
            .iter()
            .map(|i| {
                if i.children.is_empty() {
                    format!("{:?} {} {}", i.kind, i.name, i.detail)
                } else {
                    format!(
                        "{:?} {} {} [{}]",
                        i.kind,
                        i.name,
                        i.detail,
                        names(&i.children).join("; ")
                    )
                }
            })
            .collect()
    }

    #[test]
    fn a_file_outlined() {
        let text = r#"use rules.{Side}

pub enum Goal {
    Walking
    Hitting(target: string, next_swing: number)
}

pub let ORB_REACH = 160
var round: int = 0

struct Token {
    value: int
    spent: bool = false

    fn worth(self, bonus: int) -> int {
        if self.spent { 0 } else { self.value + bonus }
    }
}

impl Vector3 {
    fn flat(self) -> Vector3 { vec(self.X, 0, self.Z) }
}

trait Priced {
    fn price(self) -> int

    fn label(self) -> string {
        "{self.price()} coins"
    }
}

pub fn price(level: int) -> int {
    let p = "{level} and {1 + 2}"
    30
}

on Players.PlayerAdded |player| {
    print(player.Name)
}

client {
    fn show() {}
}

test("prices grow") {
    expect(price(2) == 30)
}
"#;
        let toks = crate::editor::analysis::lex_lenient(text);
        assert_eq!(
            names(&outline(text, &toks)),
            vec![
                "Enum Goal pub [EnumMember Walking ; EnumMember Hitting (target: string, next_swing: number)]",
                "Constant ORB_REACH ",
                "Variable round int",
                "Struct Token  [Field value int; Field spent bool; Method worth (self, bonus: int) -> int]",
                "Namespace Vector3 impl [Method flat (self) -> Vector3]",
                "Interface Priced  [Method price (self) -> int; Method label (self) -> string]",
                "Function price (level: int) -> int",
                "Event on Players.PlayerAdded ",
                "Namespace client  [Function show ()]",
                "Function test \"prices grow\" ",
            ]
        );
    }

    /// Two brackets left open at the end take nothing from what is above.
    #[test]
    fn a_file_still_being_typed() {
        let text = "fn price() -> int {\n    30\n}\n\nfn worth( {\n";
        let toks = crate::editor::analysis::lex_lenient(text);
        let all = names(&outline(text, &toks));
        assert_eq!(all[0], "Function price () -> int");
    }
}

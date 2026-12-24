//! What the editor shows while a call is written, and beside a name with no
//! type written: the function's values, with the one being written marked,
//! and the type the checker gave the name.

use super::analysis::{Analysis, Meaning};
use crate::names::Sym;
use crate::source::Span;
use crate::syntax::lexer::{Tok, lex_partial};
use crate::typed::Made;
use crate::types::{ERROR, Ty};

/// The call the cursor is in.
#[derive(Debug, PartialEq)]
pub struct Call {
    /// The called name, in the file's own text.
    pub callee: Span,
    pub name: String,
    /// The name before the `.`, as in `Token.gold(` or `shop.buy(`.
    pub receiver: Option<String>,
    /// How many values come before the one being written.
    pub comma: u32,
    /// The value being written, when it is named: `size` in `Kind(size: 4`.
    pub named: Option<String>,
}

/// The call whose `(` is the nearest still open before `at`.
pub fn call_at(text: &str, at: u32) -> Option<Call> {
    let at = (at as usize).min(text.len());
    let toks = lex_partial(&text[..at]);
    let mut depth = 0i32;
    let mut comma = 0u32;
    let mut last_comma = None;
    let mut open = None;
    for i in (0..toks.len()).rev() {
        match toks[i].tok {
            Tok::RParen | Tok::RBracket | Tok::RBrace => depth += 1,
            Tok::LParen if depth == 0 => {
                open = Some(i);
                break;
            }
            // A `{` or `[` still open: the cursor is in a block or a list,
            // not in a call's values.
            Tok::LBracket | Tok::LBrace if depth == 0 => return None,
            Tok::LParen | Tok::LBracket | Tok::LBrace => depth -= 1,
            Tok::Comma if depth == 0 => {
                comma += 1;
                last_comma.get_or_insert(i);
            }
            _ => {}
        }
    }
    let open = open?;
    let start = last_comma.unwrap_or(open) + 1;
    let named = match (
        toks.get(start).map(|t| &t.tok),
        toks.get(start + 1).map(|t| &t.tok),
    ) {
        (Some(Tok::Name(n)), Some(Tok::Colon)) => Some(n.clone()),
        _ => None,
    };
    // `first[int](`: the name is before the type's brackets.
    let mut c = open.checked_sub(1)?;
    if let Tok::RBracket = toks[c].tok {
        let mut d = 0;
        loop {
            match toks[c].tok {
                Tok::RBracket => d += 1,
                Tok::LBracket => d -= 1,
                _ => {}
            }
            if d == 0 {
                break;
            }
            c = c.checked_sub(1)?;
        }
        c = c.checked_sub(1)?;
    }
    let Tok::Name(name) = &toks[c].tok else {
        return None;
    };
    let receiver = match (
        c.checked_sub(1).map(|i| &toks[i].tok),
        c.checked_sub(2).map(|i| &toks[i].tok),
    ) {
        (Some(Tok::Dot | Tok::QDot), Some(Tok::Name(r))) => Some(r.clone()),
        (Some(Tok::Dot | Tok::QDot), Some(Tok::SelfKw)) => Some("self".to_string()),
        (Some(Tok::Dot | Tok::QDot), _) => Some(String::new()),
        _ => None,
    };
    Some(Call {
        callee: toks[c].span,
        name: name.clone(),
        receiver,
        comma,
        named,
    })
}

/// One way to call it.
#[derive(Debug, PartialEq)]
pub struct Sig {
    pub label: String,
    pub params: Vec<Param>,
    /// It takes any number of values at the end.
    pub rest: bool,
}

/// A value it takes: its name, and where it is in the label, in UTF-16
/// units, as the editor counts.
#[derive(Debug, PartialEq)]
pub struct Param {
    pub name: String,
    pub from: u32,
    pub to: u32,
}

fn utf16(s: &str) -> u32 {
    s.chars().map(|c| c.len_utf16() as u32).sum()
}

/// A label built a value at a time.
struct Label {
    text: String,
    params: Vec<Param>,
}

impl Label {
    fn new(head: &str) -> Label {
        Label {
            text: format!("{head}("),
            params: Vec::new(),
        }
    }

    fn param(&mut self, name: &str, text: &str) {
        if !self.params.is_empty() {
            self.text.push_str(", ");
        }
        let from = utf16(&self.text);
        self.text.push_str(text);
        self.params.push(Param {
            name: name.to_string(),
            from,
            to: utf16(&self.text),
        });
    }

    fn done(mut self, tail: &str) -> Sig {
        self.text.push(')');
        self.text.push_str(tail);
        Sig {
            label: self.text,
            params: self.params,
            rest: false,
        }
    }
}

/// The signatures of the call: by what the checker says the name at
/// `callee` (a byte of the joined text) is, or, with no `callee`, as the
/// last check that parsed knew the name.
pub fn signatures(a: &Analysis, callee: Option<u32>, call: &Call) -> Vec<Sig> {
    if let Some(at) = callee {
        return match a.meaning_at(at) {
            Some((_, Meaning::Own(sym))) => own(a, sym, call).into_iter().collect(),
            Some((_, Meaning::Roblox(_, desc))) => desc.lines().filter_map(from_text).collect(),
            None => Vec::new(),
        };
    }
    let p = &a.program;
    let mut out = Vec::new();
    let dones: Vec<_> = p.dones().collect();
    for (i, f) in p.fns.iter().enumerate() {
        if f.test.is_some() || dones.contains(&(i as u32)) {
            continue;
        }
        let fits = match (&call.receiver, f.name.rsplit_once('.')) {
            (None, None) => f.name == call.name,
            (Some(r), Some((owner, short))) => {
                short == call.name && (owner == r || !r.starts_with(char::is_uppercase))
            }
            _ => false,
        };
        if fits && let Some(s) = own(a, Sym::Fn(i as u32), call) {
            out.push(s);
        }
    }
    if call.receiver.is_none() {
        let named = a.structs_named(&call.name, None);
        out.extend(
            named
                .into_iter()
                .filter_map(|s| own(a, Sym::Struct(s), call)),
        );
    }
    out
}

/// The signatures of something the program declares.
pub fn of(a: &Analysis, sym: Sym, call: &Call) -> Vec<Sig> {
    own(a, sym, call).into_iter().collect()
}

/// The signature of something the program declares.
fn own(a: &Analysis, sym: Sym, call: &Call) -> Option<Sig> {
    let p = &a.program;
    let ty = |t| p.types.name(t);
    match sym {
        Sym::Fn(f) => {
            let f = &p.fns[f as usize];
            let short = f.name.rsplit('.').next().unwrap_or(&f.name);
            let mut l = Label::new(short);
            for (i, &id) in f.params.iter().enumerate() {
                let local = &p.locals[id as usize];
                // A method is called on its value: `self` isn't written.
                if i == 0 && local.name == "self" && call.receiver.is_some() {
                    continue;
                }
                let default = if f.defaults.get(i).is_some_and(Option::is_some) {
                    " = ..."
                } else {
                    ""
                };
                let shown = match p.types.get(local.ty) {
                    // Called with whose save it is.
                    _ if i == 0 && f.ruling.is_some() => "Player".to_string(),
                    // `prices: int...`: any number of values, a list inside.
                    crate::types::Ty::List(e) if f.many && i + 1 == f.params.len() => {
                        format!("{}...", ty(*e))
                    }
                    _ => ty(local.ty),
                };
                l.param(&local.name, &format!("{}: {shown}{default}", local.name));
            }
            let tail = match (f.ruling, f.ret) {
                // Whether it was done, or what it gave where it was.
                (Some(_), crate::types::UNIT) => " -> bool".to_string(),
                (Some(_), ret) => format!(" -> {}?", ty(ret)),
                (None, crate::types::UNIT) => String::new(),
                (None, ret) => format!(" -> {}", ty(ret)),
            };
            let mut sig = l.done(&tail);
            sig.rest = f.many;
            Some(sig)
        }
        Sym::Struct(s) => {
            let d = &p.structs[s as usize];
            let mut l = Label::new(&d.name);
            for (n, t, default) in &d.fields {
                // What only the struct's own file gives.
                if d.private.iter().any(|(p, _)| p == n) {
                    continue;
                }
                let default = if default.is_some() { " = ..." } else { "" };
                l.param(n, &format!("{n}: {}{default}", ty(*t)));
            }
            Some(l.done(""))
        }
        Sym::Case(e, c) => {
            let case = &p.enums[e as usize].cases[c as usize];
            if case.fields.is_empty() {
                return None;
            }
            let mut l = Label::new(&case.name);
            for (n, t) in &case.fields {
                if n.is_empty() {
                    l.param("", &ty(*t));
                } else {
                    l.param(n, &format!("{n}: {}", ty(*t)));
                }
            }
            Some(l.done(""))
        }
        _ => None,
    }
}

/// A signature from the description hover shows for Roblox's and Luau's
/// functions, such as `math.clamp(x: number, min: number, max: number) -> number`.
pub fn from_text(desc: &str) -> Option<Sig> {
    let open = desc.find('(')?;
    let mut depth = 0;
    let mut close = None;
    let mut cuts = vec![open];
    for (i, c) in desc[open..].char_indices() {
        let i = open + i;
        match c {
            '(' | '[' | '{' => depth += 1,
            ')' | ']' | '}' => {
                depth -= 1;
                if depth == 0 {
                    close = Some(i);
                    break;
                }
            }
            ',' if depth == 1 => cuts.push(i),
            _ => {}
        }
    }
    let close = close?;
    cuts.push(close);
    let mut params = Vec::new();
    let mut rest = false;
    for w in cuts.windows(2) {
        let raw = &desc[w[0] + 1..w[1]];
        let trimmed = raw.trim();
        if trimmed.is_empty() {
            continue;
        }
        let from = w[0] + 1 + (raw.len() - raw.trim_start().len());
        let to = from + trimmed.len();
        rest |= trimmed.starts_with("...");
        let name = trimmed
            .split([':', '?'])
            .next()
            .unwrap_or("")
            .trim()
            .to_string();
        params.push(Param {
            name,
            from: utf16(&desc[..from]),
            to: utf16(&desc[..to]),
        });
    }
    Some(Sig {
        label: desc.to_string(),
        params,
        rest,
    })
}

/// For each name in a part declared without a type, the byte of the joined
/// text where its name ends, and `: T`. A name whose value says its type, as
/// `let shop = Shop(...)` does, gets none.
pub fn type_hints(a: &Analysis, part: usize) -> Vec<(u32, String)> {
    let p = &a.program;
    let text = &a.file.text;
    let mut out = Vec::new();
    for l in &p.locals {
        if l.made != Made::No
            || l.name.starts_with('_')
            || l.name == "self"
            || l.ty == ERROR
            || a.part_of(l.span.start) != part
            || text.get(l.span.start as usize..l.span.end as usize) != Some(l.name.as_str())
        {
            continue;
        }
        if matches!(p.types.get(l.ty), Ty::Error | Ty::Fn(..)) {
            continue;
        }
        let after = text[l.span.end as usize..].trim_start_matches([' ', '\t']);
        if after.starts_with(':') {
            continue;
        }
        let name = p.types.name(l.ty);
        if name.contains("error") || name.is_empty() {
            continue;
        }
        if let Some(value) = after.strip_prefix('=') {
            let value = value.trim_start();
            if let Some(rest) = value.strip_prefix(name.as_str())
                && rest.starts_with(['(', '.', '{', '['])
            {
                continue;
            }
        }
        out.push((l.span.end, format!(": {name}")));
    }
    out.sort();
    out.dedup();
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_open_call() {
        let t = "let k = Kind(value: 1, size: ";
        let c = call_at(t, t.len() as u32).unwrap();
        assert_eq!(c.name, "Kind");
        assert_eq!(c.comma, 1);
        assert_eq!(c.named.as_deref(), Some("size"));
        assert_eq!(c.receiver, None);
        let t = "print(token.worth(2, math.max(1, 2)), ";
        let c = call_at(t, t.len() as u32).unwrap();
        assert_eq!((c.name.as_str(), c.comma), ("print", 1));
        let t = "token.worth(";
        let c = call_at(t, t.len() as u32).unwrap();
        assert_eq!(c.receiver.as_deref(), Some("token"));
        assert_eq!(call_at("if x { y", 8), None);
    }

    #[test]
    fn a_roblox_signature_read() {
        let s = from_text("math.clamp(x: number, min: number, max: number) -> number").unwrap();
        let names: Vec<&str> = s.params.iter().map(|p| p.name.as_str()).collect();
        assert_eq!(names, ["x", "min", "max"]);
        let p = &s.params[1];
        assert_eq!(&s.label[p.from as usize..p.to as usize], "min: number");
    }
}

//! Tokens to a syntax tree, by recursive descent. Stops at the first error.
//!
//! It reads exactly the language of compiler/grammar/rivet.y, rule for rule;
//! `cargo test` runs both on the same files and they must agree. Where the
//! grammar's LR(1) parser looks one token ahead, this looks one or two.
//!
//! Expressions use precedence climbing over the grammar's levels, loosest
//! first: `??`, `or`, `and`, `not`, comparisons and `is`, `..`, `+ -`,
//! `* / // %`, `as`, unary `- await try`, `^`, then postfix.

use super::lexer::{Tok, Token, lex};
use super::tree::*;
use crate::diag::Diagnostic;
use crate::source::Span;

pub fn parse(text: &str) -> Result<Tree, Diagnostic> {
    parse_tokens(lex(text)?)
}

/// Parses tokens as `lex` gives them, ending with `Tok::Eof`. The grammar
/// test changes tokens one at a time and hands them here.
pub fn parse_tokens(tokens: Vec<Token>) -> Result<Tree, Diagnostic> {
    assert!(
        matches!(tokens.last(), Some(Token { tok: Tok::Eof, .. })),
        "the tokens end with Eof"
    );
    let mut p = Parser {
        tokens,
        pos: 0,
        tree: Tree::default(),
    };
    let top = p.body(&Tok::Eof)?;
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

struct Parser {
    tokens: Vec<Token>,
    pos: usize,
    tree: Tree,
}

type R<T> = Result<T, Diagnostic>;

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

impl Parser {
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
    fn until_after_block(&self) -> Diagnostic {
        Diagnostic::new(self.span(), "`until` goes before the block, not after it").help(
            "write `Frame(...) until round { ... }`, as `after(5) until arena { ... }` is written",
        )
    }

    fn expect(&mut self, t: &Tok, what: &str) -> R<Span> {
        if self.at(t) {
            Ok(self.bump().span)
        } else {
            Err(self.expected(what))
        }
    }

    fn name(&mut self, what: &str) -> R<Name> {
        match self.peek().clone() {
            Tok::Name(text) => {
                let span = self.bump().span;
                Ok(Name { text, span })
            }
            _ => Err(self.expected(what)),
        }
    }

    fn from(&self, start: Span) -> Span {
        start.to(self.prev_end())
    }

    // ---- Statements ----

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
                return Err(self.expected("the end of the line"));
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
                            return Err(self.until_after_block());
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
                            return Err(self.expected("a field, a method or `}`"));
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
                        let mut names = vec![self.name("a name")?];
                        while self.eat(&Tok::Comma) {
                            if self.at(&Tok::RBrace) {
                                break;
                            }
                            names.push(self.name("a name")?);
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

    /// A statement that is not a declaration.
    fn simple(&mut self) -> R<StmtId> {
        let start = self.span();
        let kind = match self.peek() {
            Tok::LBrace => StmtKind::Block(self.block()?),
            Tok::On => {
                self.bump();
                let signal = self.postfix()?;
                let until = self.until()?;
                let (params, block) = self.passed()?;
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
                self.expect(&Tok::In, "`in`")?;
                let iter = self.expr()?;
                StmtKind::For(pat, iter, self.block()?)
            }
            Tok::Loop => {
                self.bump();
                StmtKind::Loop(self.block()?)
            }
            Tok::Name(_) if matches!(self.peek2(), Tok::Colon) => {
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
                        return Err(self.until_after_block());
                    }
                    StmtKind::Passed {
                        callee: left,
                        until,
                        params,
                        block,
                    }
                } else {
                    let (e, _) = self.climb(left, L_POSTFIX, L_COALESCE)?;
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
            return Err(self.expected("`{` and the block"));
        }
        Ok((params, self.block()?))
    }

    fn cond(&mut self) -> R<Cond> {
        if self.eat(&Tok::Let) {
            let pat = self.pattern_after("let")?;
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
            _ => return Err(self.expected("a type")),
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
            _ => Err(self.expected(&format!("a name after `{word}`"))),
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
            _ => return Err(self.expected("a pattern")),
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
                    (None, ClosureBody::Expr(self.expr()?))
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
                let (inner, _) = self.binary(level)?;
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
            self.bump();
            let kind = match tok {
                Tok::QQ => {
                    let right = if matches!(self.peek(), Tok::Return | Tok::Break | Tok::Continue) {
                        self.jump()?
                    } else {
                        self.binary(L_COALESCE)?.0
                    };
                    ExprKind::Binary(BinOp::Coalesce, left, right)
                }
                Tok::Is => ExprKind::Is(left, self.ty()?),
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
                    let (right, _) = self.binary(right_min)?;
                    ExprKind::Binary(op, left, right)
                }
            };
            let span = self.from(start);
            left = self.tree.add(kind, span);
            level = op_level;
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
                    ExprKind::Field(e, self.name("a name after `.`")?)
                }
                Tok::QDot => {
                    self.bump();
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

    /// Arguments up to `end`, each a value or `name: value`.
    fn args(&mut self, end: &Tok, trailing_comma: bool) -> R<Vec<Arg>> {
        let mut args = Vec::new();
        while !self.at(end) {
            let name = if matches!(self.peek(), Tok::Name(_)) && *self.peek2() == Tok::Colon {
                let n = self.name("a name")?;
                self.bump();
                Some(n)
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
                    let pats = self.or_pattern()?;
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
            _ => return Err(self.expected("a value")),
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

//! Tokens to a syntax tree, by recursive descent. Stops at the first error.
//!
//! The stand-in grammar:
//!
//! ```text
//! program = { [ stmt ] NEWLINE }
//! stmt    = "let" NAME "=" expr | expr
//! expr    = term { ("+" | "-") term }
//! term    = unary { ("*" | "/") unary }
//! unary   = "-" unary | call
//! call    = primary { "(" [ expr { "," expr } ] ")" }
//! primary = NUMBER | STRING | NAME | "(" expr ")"
//! ```

use super::lexer::{Tok, Token, lex};
use super::tree::*;
use crate::diag::Diagnostic;
use crate::source::Span;

pub fn parse(text: &str) -> Result<Tree, Diagnostic> {
    let tokens = lex(text)?;
    let mut p = Parser {
        tokens,
        pos: 0,
        tree: Tree::default(),
    };
    p.program()?;
    Ok(p.tree)
}

struct Parser {
    tokens: Vec<Token>,
    pos: usize,
    tree: Tree,
}

impl Parser {
    fn peek(&self) -> &Tok {
        &self.tokens[self.pos].tok
    }

    fn span(&self) -> Span {
        self.tokens[self.pos].span
    }

    fn bump(&mut self) -> Token {
        let t = self.tokens[self.pos].clone();
        if self.pos + 1 < self.tokens.len() {
            self.pos += 1;
        }
        t
    }

    fn expected(&self, what: &str) -> Diagnostic {
        Diagnostic::new(
            self.span(),
            format!("expected {what}, found {}", self.peek().describe()),
        )
    }

    fn program(&mut self) -> Result<(), Diagnostic> {
        loop {
            match self.peek() {
                Tok::Eof => return Ok(()),
                Tok::Newline => {
                    self.bump();
                }
                _ => {
                    let stmt = self.stmt()?;
                    self.tree.stmts.push(stmt);
                    match self.peek() {
                        Tok::Newline | Tok::Eof => {}
                        _ => return Err(self.expected("the end of the line")),
                    }
                }
            }
        }
    }

    fn stmt(&mut self) -> Result<Stmt, Diagnostic> {
        if *self.peek() == Tok::Let {
            let start = self.bump().span;
            let (name, name_span) = match self.peek().clone() {
                Tok::Name(n) => (n, self.bump().span),
                _ => return Err(self.expected("a name after `let`")),
            };
            if *self.peek() != Tok::Equal {
                return Err(self.expected("`=`"));
            }
            self.bump();
            let value = self.expr()?;
            let span = start.to(self.tree.expr(value).span);
            Ok(Stmt {
                kind: StmtKind::Let {
                    name,
                    name_span,
                    value,
                },
                span,
            })
        } else {
            let e = self.expr()?;
            Ok(Stmt {
                kind: StmtKind::Expr(e),
                span: self.tree.expr(e).span,
            })
        }
    }

    fn expr(&mut self) -> Result<ExprId, Diagnostic> {
        let mut left = self.term()?;
        loop {
            let op = match self.peek() {
                Tok::Plus => BinOp::Add,
                Tok::Minus => BinOp::Sub,
                _ => return Ok(left),
            };
            self.bump();
            let right = self.term()?;
            let span = self.tree.expr(left).span.to(self.tree.expr(right).span);
            left = self.tree.add(ExprKind::Binary(op, left, right), span);
        }
    }

    fn term(&mut self) -> Result<ExprId, Diagnostic> {
        let mut left = self.unary()?;
        loop {
            let op = match self.peek() {
                Tok::Star => BinOp::Mul,
                Tok::Slash => BinOp::Div,
                _ => return Ok(left),
            };
            self.bump();
            let right = self.unary()?;
            let span = self.tree.expr(left).span.to(self.tree.expr(right).span);
            left = self.tree.add(ExprKind::Binary(op, left, right), span);
        }
    }

    fn unary(&mut self) -> Result<ExprId, Diagnostic> {
        if *self.peek() == Tok::Minus {
            let start = self.bump().span;
            let inner = self.unary()?;
            let span = start.to(self.tree.expr(inner).span);
            return Ok(self.tree.add(ExprKind::Neg(inner), span));
        }
        self.call()
    }

    fn call(&mut self) -> Result<ExprId, Diagnostic> {
        let mut callee = self.primary()?;
        while *self.peek() == Tok::LParen {
            self.bump();
            let mut args = Vec::new();
            if *self.peek() != Tok::RParen {
                loop {
                    args.push(self.expr()?);
                    if *self.peek() == Tok::Comma {
                        self.bump();
                    } else {
                        break;
                    }
                }
            }
            if *self.peek() != Tok::RParen {
                return Err(self.expected("`)` or `,`"));
            }
            let end = self.bump().span;
            let span = self.tree.expr(callee).span.to(end);
            callee = self.tree.add(ExprKind::Call(callee, args), span);
        }
        Ok(callee)
    }

    fn primary(&mut self) -> Result<ExprId, Diagnostic> {
        let span = self.span();
        let kind = match self.peek().clone() {
            Tok::Number(n) => ExprKind::Number(n),
            Tok::String(s) => ExprKind::String(s),
            Tok::Name(n) => ExprKind::Name(n),
            Tok::LParen => {
                self.bump();
                let inner = self.expr()?;
                if *self.peek() != Tok::RParen {
                    return Err(self.expected("`)`"));
                }
                let end = self.bump().span;
                // Keep the inner node, widened to cover the parentheses.
                let e = &mut self.tree.exprs[inner as usize];
                e.span = span.to(end);
                return Ok(inner);
            }
            _ => return Err(self.expected("a value")),
        };
        self.bump();
        Ok(self.tree.add(kind, span))
    }
}

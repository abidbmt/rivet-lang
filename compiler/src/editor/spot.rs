//! Where in the code a word is: at a line's start, naming a call's value,
//! after a dot. Read from the tokens before it alone, so it is known while
//! the line is half written. The completion asks it of the cursor, and counts
//! what a game writes in each spot.

use crate::source::Span;
use crate::syntax::lexer::{Tok, Token};

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Spot {
    /// The start of a line outside every block.
    Top,
    /// The start of a line in a block, or after `=>`.
    Line,
    /// After `pub`, `client` and the like, at a line's start.
    Mods,
    /// In a struct's or an `impl`'s block, at a line's start.
    Member,
    /// A name being made up: after `let`, a parameter, a field, a case.
    New,
    /// The path of a `use`.
    UsePath,
    /// The names in a `use`'s braces.
    UseName,
    /// After `@`.
    At,
    Type,
    /// After the `.` of a value: `enemy.`.
    Dot,
    /// After a `.` with no value before it: `.Walking`.
    Case,
    /// A value a call is given, or its name.
    Arg,
    /// Any other value.
    Value,
    /// At the start of a `match`'s arm.
    Pattern,
    /// After a whole value: `and`, `is`, `else`.
    Next,
    /// After `for x`.
    In,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Block {
    /// The file itself, or a block of lines.
    Lines,
    Struct,
    Enum,
    Methods,
    Match,
    Use,
    /// A call's values, and the token its `(` is.
    Call,
    /// Parameters being declared.
    Params,
    /// Names being taken out of a value.
    Taken,
    /// Types in brackets.
    Types,
    /// A list, an index, a value in brackets.
    Group,
}

/// A bracket still open.
#[derive(Clone, Debug)]
pub struct Frame {
    pub block: Block,
    /// Its token's place among the tokens, and in the text; none for the file.
    pub open: usize,
    pub span: Span,
    /// The last word that says what a `{` opens: `match`, `struct`.
    head: Option<Tok>,
    /// Where the line it was opened on starts, among the tokens.
    line: usize,
    /// Inside a type being written.
    ty: bool,
    /// After the `=` of a parameter's or a field's own value.
    given_value: bool,
    /// Between a closure's `|` and `|`.
    bars: bool,
    /// At the pattern of a `match`'s arm.
    arm: bool,
    /// The names of the call's values given before, in order; `None` for one
    /// given by its place.
    pub given: Vec<Option<String>>,
    /// The name of the value being written: `size` in `Kind(size: 4`.
    pub named: Option<String>,
}

impl Frame {
    fn new(block: Block, open: usize, span: Span, line: usize) -> Frame {
        Frame {
            block,
            open,
            span,
            line,
            head: None,
            ty: false,
            given_value: false,
            bars: false,
            arm: block == Block::Match,
            given: Vec::new(),
            named: None,
        }
    }
}

/// Tokens read one after another, and where the next one is.
pub struct Walk<'t> {
    toks: &'t [Token],
    pub at: usize,
    pub frames: Vec<Frame>,
    /// Where the line, or the arm's value, being read starts.
    pub line: usize,
}

/// The words before a declaration that are names to the lexer.
pub const MODIFIERS: &[&str] = &[
    "pub", "saved", "tag", "entity", "server", "client", "remote", "synced", "input", "asset",
    "event", "player", "value", "test",
];

/// Whether a token ends a value.
fn ends_value(t: &Tok) -> bool {
    matches!(
        t,
        Tok::Name(_)
            | Tok::Number(..)
            | Tok::String(_)
            | Tok::StrEnd(_)
            | Tok::True
            | Tok::False
            | Tok::Nil
            | Tok::SelfKw
            | Tok::RParen
            | Tok::RBracket
            | Tok::RBrace
            | Tok::Bang
    )
}

impl<'t> Walk<'t> {
    pub fn new(toks: &'t [Token]) -> Walk<'t> {
        Walk {
            toks,
            at: 0,
            frames: vec![Frame::new(Block::Lines, 0, Span::default(), 0)],
            line: 0,
        }
    }

    pub fn top(&self) -> &Frame {
        self.frames.last().unwrap()
    }

    fn before(&self, back: usize) -> Option<&'t Tok> {
        self.at.checked_sub(back).map(|i| &self.toks[i].tok)
    }

    /// Where the word that comes next is.
    pub fn spot(&self) -> Spot {
        let f = self.top();
        let starts = self.at == self.line;
        match self.before(1) {
            Some(Tok::At) => return Spot::At,
            Some(Tok::Dot | Tok::QDot) => {
                if self.head() == Some(&Tok::Use) {
                    return Spot::UsePath;
                }
                return match self.before(2) {
                    Some(t) if ends_value(t) && self.at - 1 > self.line => Spot::Dot,
                    _ => Spot::Case,
                };
            }
            _ => {}
        }
        if f.block == Block::Use {
            return Spot::UseName;
        }
        if f.ty || f.block == Block::Types {
            return match self.before(1) {
                Some(t) if ends_value(t) || *t == Tok::Question => Spot::Next,
                _ => Spot::Type,
            };
        }
        if f.bars || (matches!(f.block, Block::Params | Block::Taken) && !f.given_value) {
            return Spot::New;
        }
        if starts {
            return match f.block {
                Block::Struct | Block::Methods => Spot::Member,
                Block::Enum => Spot::New,
                Block::Match if f.arm => Spot::Pattern,
                Block::Lines if self.frames.len() == 1 => Spot::Top,
                _ => Spot::Line,
            };
        }
        match self.before(1) {
            Some(
                Tok::Let
                | Tok::Var
                | Tok::Fn
                | Tok::Struct
                | Tok::Enum
                | Tok::Trait
                | Tok::For
                | Tok::Type,
            ) => Spot::New,
            Some(Tok::Impl) => Spot::Type,
            Some(Tok::Use) => Spot::UsePath,
            Some(Tok::Pipe) if f.block == Block::Match && f.arm => Spot::Pattern,
            Some(Tok::Name(m))
                if MODIFIERS.contains(&m.as_str())
                    && self.toks[self.line..self.at].iter().all(
                        |t| matches!(&t.tok, Tok::Name(n) if MODIFIERS.contains(&n.as_str())),
                    ) =>
            {
                Spot::Mods
            }
            Some(t) if ends_value(t) => {
                if f.head == Some(Tok::For) {
                    Spot::In
                } else {
                    Spot::Next
                }
            }
            Some(Tok::LParen | Tok::Comma) if f.block == Block::Call => Spot::Arg,
            _ => Spot::Value,
        }
    }

    /// The word that began the line, or the block's part of it.
    fn head(&self) -> Option<&Tok> {
        self.toks[self.line..self.at]
            .iter()
            .map(|t| &t.tok)
            .find(|t| !matches!(t, Tok::Name(_)))
            .filter(|t| **t == Tok::Use)
    }

    /// Reads the next token.
    pub fn step(&mut self) {
        let i = self.at;
        let (tok, span) = (&self.toks[i].tok, self.toks[i].span);
        let before = self.before(1).cloned();
        let arm_line = self.line == i;
        let using = self.head().is_some();
        self.at += 1;
        let f = self.frames.last_mut().unwrap();
        match tok {
            Tok::Newline => {
                f.given_value = false;
                f.head = None;
                f.ty = false;
                f.arm = f.block == Block::Match;
                self.line = self.at;
            }
            Tok::LBrace => {
                let block = match f.head.take() {
                    _ if using => Block::Use,
                    Some(Tok::Struct) => Block::Struct,
                    Some(Tok::Enum) => Block::Enum,
                    Some(Tok::Impl | Tok::Trait) => Block::Methods,
                    Some(Tok::Type) => Block::Struct,
                    Some(Tok::Match) => Block::Match,
                    _ => Block::Lines,
                };
                f.ty = false;
                self.frames.push(Frame::new(block, i, span, self.line));
                self.line = self.at;
            }
            Tok::LParen | Tok::LBracket => {
                let round = *tok == Tok::LParen;
                let block = if f.ty || f.block == Block::Types || (round && before == Some(Tok::Fn))
                {
                    Block::Types
                } else if (round && f.head == Some(Tok::Fn)) || f.block == Block::Enum {
                    Block::Params
                } else if !round
                    && matches!(
                        f.head,
                        Some(Tok::Fn | Tok::Struct | Tok::Enum | Tok::Trait | Tok::Type)
                    )
                {
                    // `fn first[T](`
                    Block::Params
                } else if f.arm && f.block == Block::Match
                    || f.block == Block::Taken
                    || matches!(before, Some(Tok::Let | Tok::Var | Tok::For))
                {
                    Block::Taken
                } else if round && before.as_ref().is_some_and(ends_value) && !arm_line {
                    Block::Call
                } else {
                    Block::Group
                };
                if block == Block::Params && round {
                    f.head = None;
                }
                self.frames.push(Frame::new(block, i, span, self.line));
            }
            Tok::RParen | Tok::RBracket | Tok::RBrace => {
                // A block's end is part of the line that opened it.
                if self.frames.len() > 1
                    && let Some(f) = self.frames.pop()
                {
                    self.line = f.line;
                }
            }
            Tok::Colon => match f.block {
                Block::Call if !f.bars => {
                    if let Some(Tok::Name(n)) = &before {
                        f.named = Some(n.clone());
                    }
                }
                Block::Group | Block::Types | Block::Match | Block::Use => {
                    if f.bars {
                        f.ty = true;
                    }
                }
                _ => f.ty = true,
            },
            Tok::Arrow | Tok::Is | Tok::As | Tok::AsOpt => f.ty = f.block != Block::Enum,
            Tok::Comma => {
                if matches!(f.block, Block::Call | Block::Taken) && !f.bars {
                    let n = f.named.take();
                    f.given.push(n);
                }
                if f.block != Block::Types {
                    f.ty = false;
                }
                f.given_value = false;
                if matches!(f.block, Block::Struct | Block::Enum | Block::Match) {
                    self.line = self.at;
                    f.arm = f.block == Block::Match;
                }
            }
            Tok::Pipe => {
                f.ty = false;
                if f.bars {
                    f.bars = false;
                } else if !(f.block == Block::Match && f.arm)
                    && f.block != Block::Enum
                    && (!before.as_ref().is_some_and(ends_value)
                        || self.toks[self.line..i].iter().any(|t| t.tok == Tok::On)
                        || matches!(before, Some(Tok::RParen | Tok::Name(_))))
                {
                    f.bars = true;
                }
            }
            Tok::FatArrow => {
                f.arm = false;
                f.head = None;
                f.ty = false;
                self.line = self.at;
            }
            Tok::Eq => {
                f.ty = f.head == Some(Tok::Type);
                f.given_value = true;
                if f.head != Some(Tok::Type) {
                    f.head = None;
                }
            }
            Tok::In => f.head = None,
            Tok::If if f.arm => f.arm = false,
            Tok::Struct
            | Tok::Enum
            | Tok::Trait
            | Tok::Impl
            | Tok::Type
            | Tok::Match
            | Tok::Fn
            | Tok::For => {
                if f.head == Some(Tok::Impl) {
                    f.ty = true;
                } else if !f.ty {
                    f.head = Some(tok.clone());
                }
            }
            Tok::Name(_) => {}
            Tok::Dot | Tok::QDot | Tok::Question => {}
            _ => {
                if f.block != Block::Types && !matches!(tok, Tok::DotDotDot) {
                    f.ty = false;
                }
            }
        }
    }
}

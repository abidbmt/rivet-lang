//! The Luau writer: typed program to Luau text, and the line map beside it.
//!
//! The Luau is laid out for speed, not to look like the Rivet: an optimization
//! may move, merge or drop lines. The line map is what keeps errors pointing at
//! the Rivet line (hard limit 1 in plan.md).

use std::collections::HashSet;
use std::fmt::Write as _;

use crate::linemap::LineMap;
use crate::source::SourceFile;
use crate::typed::*;

pub struct Luau {
    pub text: String,
    pub map: LineMap,
}

/// Luau's reserved words, which no Luau local may be named.
const LUAU_KEYWORDS: &[&str] = &[
    "and", "break", "continue", "do", "else", "elseif", "end", "false", "for", "function", "if",
    "in", "local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while",
];

/// Globals the written Luau may call. A Rivet name that matches one is renamed
/// in the Luau, so the global is never hidden.
const LUAU_GLOBALS_USED: &[&str] = &[
    "print", "error", "require", "game", "script", "math", "string", "table",
];

pub fn write(program: &Program, file: &SourceFile, header: &str) -> Luau {
    let names = local_names(program);
    let mut w = Writer {
        program,
        names,
        text: String::new(),
        map: LineMap::new(&file.name),
    };
    w.line(0, header);
    for stmt in &program.stmts {
        let rivet_line = file.line(stmt.span().start);
        let mut s = String::new();
        match stmt {
            TStmt::Let { local, value, .. } => {
                let _ = write!(s, "local {} = ", w.names[*local as usize]);
                w.expr(&mut s, *value, 0);
            }
            TStmt::Expr { expr, .. } => w.expr(&mut s, *expr, 0),
        }
        w.line(rivet_line, &s);
    }
    // A ModuleScript must give exactly one value.
    w.line(0, "return nil");
    Luau {
        text: w.text,
        map: w.map,
    }
}

/// The Luau name of each local: its Rivet name, unless that is a Luau keyword
/// or a global the Luau needs, in which case `_` is added until it is free.
fn local_names(program: &Program) -> Vec<String> {
    let rivet: HashSet<&str> = program.locals.iter().map(|l| l.name.as_str()).collect();
    program
        .locals
        .iter()
        .map(|l| {
            let mut name = l.name.clone();
            if LUAU_KEYWORDS.contains(&name.as_str()) || LUAU_GLOBALS_USED.contains(&name.as_str())
            {
                name.push('_');
                while rivet.contains(name.as_str())
                    || LUAU_KEYWORDS.contains(&name.as_str())
                    || LUAU_GLOBALS_USED.contains(&name.as_str())
                {
                    name.push('_');
                }
            }
            name
        })
        .collect()
}

struct Writer<'a> {
    program: &'a Program,
    names: Vec<String>,
    text: String,
    map: LineMap,
}

/// How tightly an operator binds in Luau. Rivet's stand-in forms bind the same.
fn precedence(op: BinOp) -> u8 {
    match op {
        BinOp::Add | BinOp::Sub => 6,
        BinOp::Mul | BinOp::Div => 7,
    }
}
const UNARY: u8 = 8;

impl Writer<'_> {
    fn line(&mut self, rivet_line: u32, text: &str) {
        self.text.push_str(text);
        self.text.push('\n');
        self.map.push(rivet_line);
    }

    /// Writes `e`, in parentheses if it binds looser than `min`.
    fn expr(&self, out: &mut String, e: TExprId, min: u8) {
        match &self.program.expr(e).kind {
            TExprKind::Number(n) => out.push_str(&number(*n)),
            TExprKind::String(s) => string(out, s),
            TExprKind::Local(l) => out.push_str(&self.names[*l as usize]),
            TExprKind::Binary(op, a, b) => {
                let p = precedence(*op);
                if p < min {
                    out.push('(');
                }
                self.expr(out, *a, p);
                let _ = write!(out, " {} ", op.symbol());
                // Both are left-associative: `a - (b - c)` keeps its parentheses.
                self.expr(out, *b, p + 1);
                if p < min {
                    out.push(')');
                }
            }
            TExprKind::Neg(a) => {
                if UNARY < min {
                    out.push('(');
                }
                out.push('-');
                let mut inner = String::new();
                self.expr(&mut inner, *a, UNARY);
                // `--` starts a comment in Luau.
                if inner.starts_with('-') {
                    out.push(' ');
                }
                out.push_str(&inner);
                if UNARY < min {
                    out.push(')');
                }
            }
            TExprKind::Call(b, args) => {
                out.push_str(b.name());
                out.push('(');
                for (i, a) in args.iter().enumerate() {
                    if i > 0 {
                        out.push_str(", ");
                    }
                    self.expr(out, *a, 0);
                }
                out.push(')');
            }
            TExprKind::Builtin(_) | TExprKind::Error => {
                unreachable!("the checker lets no unresolved expression through")
            }
        }
    }
}

/// A number as Luau source that reads back to the same bits. Only finite
/// numbers reach here: the parser reads none other, and the optimizer folds
/// to none other.
fn number(n: f64) -> String {
    debug_assert!(n.is_finite());
    let s = format!("{n:?}");
    match s.strip_suffix(".0") {
        Some(whole) => whole.to_string(),
        None => s,
    }
}

fn string(out: &mut String, s: &str) {
    out.push('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 || c as u32 == 0x7f => {
                let _ = write!(out, "\\{:03}", c as u32);
            }
            c => out.push(c),
        }
    }
    out.push('"');
}

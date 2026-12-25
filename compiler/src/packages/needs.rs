//! What a Luau package asks of Roblox: the first of Roblox's globals that a
//! file of it reads, so a test that calls it runs where they are
//! (`tests::reach`). A name in a comment, a string or a type is none, and so
//! is a local or a field of that name.

use std::collections::HashSet;

use crate::convert::luau::{Block, Expr, ExprKind, Field, Func, StmtKind, parse};

/// The first global `is_robloxs` says yes to in the package the game calls
/// `alias`, or in a module that one requires. `files` is
/// `packages::Layout::test_files`. A file that can't be read asks for nothing.
pub fn first(
    files: &[(String, String)],
    alias: &str,
    is_robloxs: &dyn Fn(&str) -> bool,
) -> Option<String> {
    let mut seen = HashSet::new();
    let mut left = vec![format!("Packages/{alias}")];
    while let Some(path) = left.pop() {
        if !seen.insert(path.clone()) {
            continue;
        }
        let Some((_, text)) = files
            .iter()
            .find(|(rel, _)| module_path(rel) == Some(&path))
        else {
            continue;
        };
        // What Rivet put before its first line names Roblox's own.
        let text = text.strip_prefix(super::STAND_INS).unwrap_or(text);
        let Ok(chunk) = parse(text) else { continue };
        let mut w = Walk {
            is_robloxs,
            locals: vec!["require".into()],
            requires: Vec::new(),
            found: None,
        };
        w.block(&chunk.body);
        if w.found.is_some() {
            return w.found;
        }
        left.extend(w.requires.iter().map(|r| beside(&path, r)));
    }
    None
}

/// A file's path as `require` names it: a folder's own module goes by the
/// folder's name.
pub fn module_path(rel: &str) -> Option<&str> {
    let path = rel.strip_suffix(".luau").or(rel.strip_suffix(".lua"))?;
    Some(path.strip_suffix("/init").unwrap_or(path))
}

/// The path of what the module at `at` requires as `name`: `./` beside it,
/// `../` above, `@self/` in it.
fn beside(at: &str, name: &str) -> String {
    let mut parts: Vec<&str> = at.split('/').collect();
    let name = match name.strip_prefix("@self/") {
        Some(rest) => rest,
        None => {
            parts.pop();
            name
        }
    };
    for part in name.split('/') {
        match part {
            ".." => {
                parts.pop();
            }
            "." | "" => {}
            _ => parts.push(part),
        }
    }
    parts.join("/")
}

struct Walk<'a> {
    is_robloxs: &'a dyn Fn(&str) -> bool,
    /// The names in scope, the innermost last.
    locals: Vec<String>,
    requires: Vec<String>,
    found: Option<String>,
}

impl Walk<'_> {
    fn name(&mut self, n: &str) {
        if self.found.is_none() && (self.is_robloxs)(n) && !self.locals.iter().any(|l| l == n) {
            self.found = Some(n.to_string());
        }
    }

    fn block(&mut self, b: &Block) {
        let open = self.locals.len();
        self.stmts(b);
        self.locals.truncate(open);
    }

    fn stmts(&mut self, b: &Block) {
        for s in &b.stmts {
            self.stmt(&s.kind);
        }
    }

    fn func(&mut self, f: &Func, method: bool) {
        let open = self.locals.len();
        if method {
            self.locals.push("self".into());
        }
        self.locals.extend(f.params.iter().map(|p| p.name.clone()));
        self.stmts(&f.body);
        self.locals.truncate(open);
    }

    fn stmt(&mut self, s: &StmtKind) {
        match s {
            StmtKind::Local { names, values, .. } => {
                self.exprs(values);
                self.locals.extend(names.iter().map(|n| n.name.clone()));
            }
            StmtKind::LocalFunction { name, func } => {
                self.locals.push(name.clone());
                self.func(func, false);
            }
            StmtKind::Function { path, method, func } => {
                self.name(&path[0]);
                self.func(func, method.is_some());
            }
            StmtKind::Assign { targets, values } => {
                self.exprs(values);
                self.exprs(targets);
            }
            StmtKind::Compound { target, value, .. } => {
                self.expr(target);
                self.expr(value);
            }
            StmtKind::Call(e) => self.expr(e),
            StmtKind::Do(b) => self.block(b),
            StmtKind::While { cond, body } => {
                self.expr(cond);
                self.block(body);
            }
            // The test sees the names of the block.
            StmtKind::Repeat { body, cond } => {
                let open = self.locals.len();
                self.stmts(body);
                self.expr(cond);
                self.locals.truncate(open);
            }
            StmtKind::If { arms, otherwise } => {
                for (cond, body) in arms {
                    self.expr(cond);
                    self.block(body);
                }
                if let Some(b) = otherwise {
                    self.block(b);
                }
            }
            StmtKind::NumFor {
                var,
                start,
                end,
                step,
                body,
            } => {
                self.expr(start);
                self.expr(end);
                if let Some(e) = step {
                    self.expr(e);
                }
                let open = self.locals.len();
                self.locals.push(var.name.clone());
                self.stmts(body);
                self.locals.truncate(open);
            }
            StmtKind::GenFor { vars, exprs, body } => {
                self.exprs(exprs);
                let open = self.locals.len();
                self.locals.extend(vars.iter().map(|v| v.name.clone()));
                self.stmts(body);
                self.locals.truncate(open);
            }
            StmtKind::Return(values) => self.exprs(values),
            StmtKind::Break
            | StmtKind::Continue
            | StmtKind::TypeAlias { .. }
            | StmtKind::TypeFunction { .. } => {}
        }
    }

    fn exprs(&mut self, all: &[Expr]) {
        for e in all {
            self.expr(e);
        }
    }

    fn expr(&mut self, e: &Expr) {
        match &e.kind {
            ExprKind::Nil
            | ExprKind::True
            | ExprKind::False
            | ExprKind::Number(..)
            | ExprKind::Str(_)
            | ExprKind::Vararg => {}
            ExprKind::Interp(_, parts) => self.exprs(parts),
            ExprKind::Function(f) => self.func(f, false),
            ExprKind::Table(fields) => {
                for f in fields {
                    match f {
                        Field::Item(v) | Field::Named(_, v) => self.expr(v),
                        Field::Keyed(k, v) => {
                            self.expr(k);
                            self.expr(v);
                        }
                    }
                }
            }
            ExprKind::Name(n) => self.name(n),
            ExprKind::Paren(o)
            | ExprKind::Field(o, _)
            | ExprKind::Unary(_, o)
            | ExprKind::Cast(o, _) => self.expr(o),
            ExprKind::Index(a, b) | ExprKind::Binary(_, a, b) => {
                self.expr(a);
                self.expr(b);
            }
            ExprKind::Call(f, args) => {
                if let (ExprKind::Name(n), [arg]) = (&f.kind, args.as_slice())
                    && n == "require"
                    && let ExprKind::Str(path) = &arg.kind
                {
                    self.requires
                        .push(String::from_utf8_lossy(path).into_owned());
                }
                self.expr(f);
                self.exprs(args);
            }
            ExprKind::Method(o, _, args) => {
                self.expr(o);
                self.exprs(args);
            }
            ExprKind::IfElse(arms, otherwise) => {
                for (cond, value) in arms {
                    self.expr(cond);
                    self.expr(value);
                }
                self.expr(otherwise);
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn asks(files: &[(&str, &str)]) -> Option<String> {
        let files: Vec<(String, String)> = files
            .iter()
            .map(|(a, b)| (a.to_string(), b.to_string()))
            .collect();
        first(&files, "kit", &|n| {
            ["game", "Instance", "Enum", "script", "time"].contains(&n)
        })
    }

    #[test]
    fn only_a_global_that_is_read_counts() {
        for (text, wanted) in [
            ("local x: Instance = nil :: any return x", None),
            ("-- game\nreturn { a = \"game\", game = 1 }", None),
            ("return function(time: number) return time + 1 end", None),
            ("local kit = {} return kit.game", None),
            ("local time = 1 return time", None),
            ("do local time = 1 end return time", Some("time")),
            (
                "return { up = function() return `{game.Name}` end }",
                Some("game"),
            ),
            ("return require(script.Parts)", Some("script")),
            ("local x = if Enum then 1 else 2 return x", Some("Enum")),
        ] {
            assert_eq!(
                asks(&[("Packages/kit.luau", text)]).as_deref(),
                wanted,
                "{text}"
            );
        }
    }

    #[test]
    fn what_it_requires_counts_too() {
        let link = ("Packages/kit.luau", "return require(\"./_Index/a@1/kit\")");
        let own = (
            "Packages/_Index/a@1/kit/init.luau",
            "return { a = require(\"@self/a\"), dep = require(\"./dep\") }",
        );
        let part = (
            "Packages/_Index/a@1/kit/a.luau",
            "return require(\"../kit\")",
        );
        let plain = ("Packages/_Index/a@1/dep.luau", "return 1");
        let makes = (
            "Packages/_Index/a@1/dep.luau",
            "return Instance.new(\"Part\")",
        );
        assert_eq!(asks(&[link, own, part, plain]), None);
        assert_eq!(asks(&[link, own, part, makes]).as_deref(), Some("Instance"));
    }
}

//! The game's own top lines that a test off Roblox runs first.
//!
//! A test starts once the game's top lines have run, on a server and off
//! Roblox alike. Off Roblox only those that may change what the test reads
//! are run: no other could show, and most of them reach Roblox. A test with
//! one that reaches Roblox runs on a server.
//!
//! What may change is told apart by type, as `crate::effects` does: a line
//! that pushes to one `[Bot]` counts for every `[Bot]`.

use std::collections::HashSet;

use crate::effects::{Effects, direct_block, handed, only_listens, stmt_roots};
use crate::roblox::api;
use crate::typed::*;
use crate::types::{Ty, TypeId};

/// One of the game's top lines, with what it may change once started: at
/// once, in the functions it calls, and in the timers and `spawn` blocks it
/// begins.
pub struct Line<'a> {
    pub stmt: &'a TStmt,
    changes: Effects,
    adds: HashSet<StructId>,
}

/// Each top line that may change something, in the order written. A `client`
/// block runs on another machine, and a function only when called.
pub fn lines(p: &Program) -> Vec<Line<'_>> {
    p.body
        .stmts
        .iter()
        .filter(|s| !matches!(s, TStmt::Fn { .. } | TStmt::Client { .. }))
        .map(|stmt| line(p, stmt))
        .collect()
}

fn line<'a>(p: &'a Program, stmt: &'a TStmt) -> Line<'a> {
    let mut out = Line {
        stmt,
        changes: Effects::default(),
        adds: HashSet::new(),
    };
    let own = Block {
        stmts: vec![stmt.clone()],
        tail: None,
    };
    let mut fns = Vec::new();
    started(p, &own, &mut out, &mut fns);
    let mut seen = HashSet::new();
    while let Some(f) = fns.pop() {
        if seen.insert(f) {
            started(p, &p.fns[f as usize].body, &mut out, &mut fns);
        }
    }
    out
}

/// Adds what a block changes as it runs, and later: in the timers it begins,
/// in the handlers that hear something with no one playing, and in the
/// functions it gives Luau. One it only keeps, as in a struct's field, waits
/// for a call. The functions it calls go to `fns`.
fn started(p: &Program, b: &Block, out: &mut Line, fns: &mut Vec<FnId>) {
    let d = direct_block(p, b);
    fns.extend(d.calls.iter().copied());
    out.changes.add(&d);
    for s in &b.stmts {
        match s {
            TStmt::While { body, .. }
            | TStmt::Range { body, .. }
            | TStmt::Each { body, .. }
            | TStmt::Defer { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. } => started(p, body, out, fns),
            // Off Roblox nothing fires a Roblox event but the frame's, and a
            // test that calls the game's own event runs on a server already.
            TStmt::On { signal, body, .. }
                if !only_listens(p, *signal) || each_frame(p, *signal) =>
            {
                started(p, body, out, fns);
            }
            _ => {}
        }
        for e in stmt_roots(s) {
            begun(p, e, out, fns);
        }
    }
    if let Some(t) = b.tail {
        begun(p, t, out, fns);
    }
}

/// `started`, for a value.
fn begun(p: &Program, e: TExprId, out: &mut Line, fns: &mut Vec<FnId>) {
    let x = p.expr(e);
    match &x.kind {
        TExprKind::EntityAdd(s, _) => {
            out.adds.insert(*s);
        }
        TExprKind::Closure { body, .. } if p.blocks.contains_key(&e) => {
            started(p, body, out, fns);
        }
        TExprKind::Closure { .. } => {}
        _ => {
            for b in p.inner_blocks(e) {
                started(p, b, out, fns);
            }
        }
    }
    for f in handed(p, x) {
        if let TExprKind::Closure { body, .. } = &p.expr(f).kind {
            started(p, body, out, fns);
        }
    }
    for c in p.children(e) {
        begun(p, c, out, fns);
    }
    if let TExprKind::Match { arms, .. } = &x.kind {
        for g in arms.iter().filter_map(|a| a.guard) {
            begun(p, g, out, fns);
        }
    }
}

/// Whether an event fires each frame, with no one doing anything.
fn each_frame(p: &Program, signal: TExprId) -> bool {
    let TExprKind::Field(o, _) = &p.expr(signal).kind else {
        return false;
    };
    let run = api().class("RunService");
    run.is_some() && p.types.class_of(p.expr(*o).ty).map(|c| c as usize) == run
}

/// What a test reads of the game's: top-level names, what they hold, and the
/// things of entity structs.
#[derive(Default)]
pub struct Reads {
    locals: HashSet<LocalId>,
    types: HashSet<TypeId>,
    structs: HashSet<StructId>,
    entities: HashSet<StructId>,
}

impl Reads {
    pub fn local(&mut self, p: &Program, l: LocalId) {
        if self.locals.insert(l) && p.locals[l as usize].side != Side::Both {
            // One on both sides is a plain value no code changes.
            self.holds(p, p.locals[l as usize].ty);
        }
    }

    pub fn entities(&mut self, p: &Program, s: StructId) {
        if self.entities.insert(s) {
            self.fields(p, s);
        }
    }

    fn fields(&mut self, p: &Program, s: StructId) {
        if self.structs.insert(s) {
            for (_, ty, _) in &p.structs[s as usize].fields {
                self.holds(p, *ty);
            }
        }
    }

    fn holds(&mut self, p: &Program, ty: TypeId) {
        if !self.types.insert(ty) {
            return;
        }
        let base = p.types.base(ty);
        if base != ty {
            return self.holds(p, base);
        }
        match p.types.get(ty).clone() {
            Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => self.holds(p, t),
            Ty::Map(a, b) | Ty::Result(a, b) => {
                self.holds(p, a);
                self.holds(p, b);
            }
            Ty::Tuple(ts) => ts.into_iter().for_each(|t| self.holds(p, t)),
            Ty::Struct(s, args) => {
                args.into_iter().for_each(|t| self.holds(p, t));
                self.fields(p, s);
            }
            Ty::OwnEnum(e, args) => {
                args.into_iter().for_each(|t| self.holds(p, t));
                for c in &p.enums[e as usize].cases {
                    c.fields.iter().for_each(|(_, t)| self.holds(p, *t));
                }
            }
            Ty::Entity(s) => self.entities(p, s),
            _ => {}
        }
    }
}

impl Line<'_> {
    /// Whether the line may change something the test reads.
    pub fn shows(&self, r: &Reads) -> bool {
        let c = &self.changes;
        let types = c.resized.iter().chain(&c.items).chain(&c.maps);
        let removes = c.key_removes.iter().map(|(t, _)| t);
        c.all && !(r.locals.is_empty() && r.entities.is_empty())
            || c.locals.iter().any(|l| r.locals.contains(l))
            || types.chain(removes).any(|t| r.types.contains(t))
            || c.fields.iter().any(|(s, _)| r.structs.contains(s))
            || self.adds.iter().any(|s| r.entities.contains(s))
            || c.removed.iter().any(|s| r.entities.contains(s))
    }
}

/// The module of a game's tests with each loop at its top that never ends in
/// a thread of its own, so what comes after it, its tests, starts once the
/// loop first waits. Every line stays the one it was.
pub fn loops_apart(luau: &str) -> String {
    let lines: Vec<&str> = luau.split_inclusive('\n').collect();
    let mut out = String::with_capacity(luau.len() + 64);
    let mut i = 0;
    while i < lines.len() {
        let end = (lines[i].trim_end() == "while true do")
            .then(|| (i + 1..lines.len()).find(|&k| lines[k].trim_end() == "end"))
            .flatten();
        match end {
            Some(end) if !breaks(&lines[i + 1..end]) => {
                out.push_str("task.spawn(function() while true do\n");
                for line in &lines[i + 1..end] {
                    out.push_str(line);
                }
                out.push_str("end end)\n");
                i = end + 1;
            }
            _ => {
                out.push_str(lines[i]);
                i += 1;
            }
        }
    }
    out
}

/// Whether a loop's body has a `break` of its own, not one of a loop in it.
fn breaks(body: &[&str]) -> bool {
    let mut inner: Vec<usize> = Vec::new();
    for line in body {
        let text = line.trim();
        let depth = line.len() - line.trim_start().len();
        if inner.last() == Some(&depth) && (text.starts_with("end") || text.starts_with("until ")) {
            inner.pop();
        }
        let head =
            (text.starts_with("for ") || text.starts_with("while ")) && text.ends_with(" do");
        if head || text == "repeat" {
            inner.push(depth);
        } else if inner.is_empty()
            && text
                .split(|c: char| !c.is_alphanumeric() && c != '_')
                .any(|w| w == "break")
        {
            return true;
        }
    }
    false
}

#[cfg(test)]
mod tests {
    use super::loops_apart;

    #[test]
    fn a_loop_that_never_ends_is_apart() {
        let apart =
            "while true do\n\tfor _ in 1, 2 do\n\t\tbreak\n\tend\n\ttask.wait(1)\nend\nreturn 1\n";
        assert_eq!(
            loops_apart(apart),
            "task.spawn(function() while true do\n\tfor _ in 1, 2 do\n\t\tbreak\n\tend\n\ttask.wait(1)\nend end)\nreturn 1\n"
        );
        let ends = "while true do\n\tif x then\n\t\tbreak\n\tend\nend\n";
        assert_eq!(loops_apart(ends), ends);
        let inside = "if x then\n\twhile true do\n\t\ttask.wait(1)\n\tend\nend\n";
        assert_eq!(loops_apart(inside), inside);
    }
}

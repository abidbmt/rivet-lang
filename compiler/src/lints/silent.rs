//! Lints of slips that said nothing: lines that check and run, and do
//! something else than they say. Each was made by somebody, in a game that
//! passed its tests.

use std::collections::{BTreeMap, BTreeSet};

use super::{Lint, Linter};
use crate::diag::Fix;
use crate::source::Span;
use crate::typed::*;
use crate::waits::{Waits, call_waits, waiting_fns};

/// A value that follows a `var`: an Instance's property, a value given to a
/// function that makes one, or the head of a block among its children.
#[derive(Clone)]
struct Follower {
    /// What follows, as the warning says it: "each `Part` made here".
    made: String,
    /// The property or the parameter, for the name of the `let` that keeps
    /// its value; empty for a block's head.
    prop: String,
    /// Whether a `let` on the line before keeps the value: not in a
    /// function that gives an Instance, nor among an Instance's children,
    /// where a `let` follows what it was worked out from too.
    kept: bool,
}

/// What a run of code has made since it last waited: for each `var`, the
/// values that follow it, each with where the `var` was set since.
type Made = BTreeMap<LocalId, BTreeMap<TExprId, Option<(u32, u32)>>>;

/// `None` past a line that leaves the code it is in.
type State = Option<Made>;

fn join(a: State, b: State) -> State {
    let (mut a, b) = match (a, b) {
        (None, x) | (x, None) => return x,
        (Some(a), Some(b)) => (a, b),
    };
    for (l, made) in b {
        let into = a.entry(l).or_default();
        for (e, set) in made {
            let have = into.entry(e).or_default();
            *have = match (*have, set) {
                (Some(x), Some(y)) => Some(x.min(y)),
                (x, y) => x.or(y),
            };
        }
    }
    Some(a)
}

/// A loop the walk is in, or a function a list runs in place on each item.
struct Loop {
    each: bool,
    broke: Vec<State>,
    went_on: Vec<State>,
}

/// One run of code, walked in the order it runs.
struct Run<'a> {
    p: &'a Program,
    waits: &'a Waits,
    /// Whether a `let` keeps a value: in the run's own lines, and here.
    keeps: bool,
    kept: bool,
    loops: Vec<Loop>,
    followers: BTreeMap<TExprId, Follower>,
    /// Each value that follows a `var` which was set again, and another made
    /// with it, before the code waited: with each `var`, and where it was
    /// set.
    found: BTreeMap<TExprId, BTreeMap<LocalId, (u32, u32)>>,
}

impl Run<'_> {
    fn vars(&self, shows: &[u32]) -> Vec<LocalId> {
        let all = shows.iter().filter_map(|&i| self.p.shows.get(i as usize));
        all.filter_map(|k| match k {
            ShowKey::Local(l) => Some(*l),
            _ => None,
        })
        .collect()
    }

    /// `at`, a value that follows `shows`, is made.
    fn make(&mut self, at: TExprId, shows: &[u32], made: String, prop: String, s: &mut State) {
        let vars = self.vars(shows);
        let Some(s) = s else { return };
        if vars.is_empty() {
            return;
        }
        // What a block's head reads is kept outside the Instance.
        let kept = if prop.is_empty() {
            self.keeps
        } else {
            self.kept
        };
        self.followers
            .entry(at)
            .or_insert(Follower { made, prop, kept });
        for l in vars {
            let all = s.entry(l).or_default();
            for (&e, set) in all.iter() {
                if let Some(set) = set {
                    let sets = self.found.entry(e).or_default();
                    sets.entry(l).or_insert(*set);
                }
            }
            all.insert(at, None);
        }
    }

    fn set(&mut self, l: LocalId, at: Span, s: &mut State) {
        if let Some(made) = s.as_mut().and_then(|s| s.get_mut(&l)) {
            for set in made.values_mut() {
                set.get_or_insert((at.start, at.end));
            }
        }
    }

    fn block(&mut self, b: &Block, mut s: State) -> State {
        for st in &b.stmts {
            s = self.stmt(st, s);
        }
        match b.tail {
            Some(t) => self.expr(t, s),
            None => s,
        }
    }

    /// A loop's turns, until one more finds nothing more.
    fn turns(
        &mut self,
        each: bool,
        s: State,
        turn: &mut dyn FnMut(&mut Self, State) -> State,
    ) -> State {
        let mut out = s.clone();
        let mut enter = s;
        for _ in 0..4 {
            self.loops.push(Loop {
                each,
                broke: Vec::new(),
                went_on: Vec::new(),
            });
            let mut end = turn(self, enter.clone());
            let l = self.loops.pop().expect("pushed above");
            end = l.went_on.into_iter().fold(end, join);
            out = l.broke.into_iter().fold(join(out, end.clone()), join);
            let next = join(enter.clone(), end);
            if next == enter {
                break;
            }
            enter = next;
        }
        out
    }

    fn stmt(&mut self, st: &TStmt, mut s: State) -> State {
        match st {
            TStmt::Let { local, value, .. } => {
                s = self.expr(*value, s);
                // A `var` of the loop's own is a new one on each turn.
                if let Some(s) = &mut s {
                    s.remove(local);
                }
                s
            }
            TStmt::Assign { place, value, span } => {
                for e in crate::effects::stmt_roots(st) {
                    if e != *value {
                        s = self.expr(e, s);
                    }
                }
                s = self.expr(*value, s);
                if let Place::Local(l) = place {
                    self.set(*l, *span, &mut s);
                }
                s
            }
            TStmt::While { cond, body, .. } => self.turns(false, s, &mut |r, s| {
                let s = r.expr(*cond, s);
                r.block(body, s)
            }),
            TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
                for e in crate::effects::stmt_roots(st) {
                    s = self.expr(e, s);
                }
                self.turns(false, s, &mut |r, s| r.block(body, s))
            }
            // What a handler, a timer, a `spawn` or a client's block runs is
            // a run of its own.
            _ => {
                for e in crate::effects::stmt_roots(st) {
                    s = self.expr(e, s);
                }
                s
            }
        }
    }

    fn expr(&mut self, e: TExprId, mut s: State) -> State {
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::If {
                cond, then, els, ..
            } => {
                s = self.expr(*cond, s);
                let then = self.block(then, s.clone());
                let els = match els {
                    Some(b) => self.block(b, s),
                    None => s,
                };
                return join(then, els);
            }
            TExprKind::Match { scrutinee, arms } => {
                s = self.expr(*scrutinee, s);
                let mut out = None;
                for a in arms {
                    let mut arm = s.clone();
                    if let Some(g) = a.guard {
                        arm = self.expr(g, arm);
                    }
                    out = join(out, self.block(&a.body, arm));
                }
                return out;
            }
            TExprKind::Return(value) => {
                if let Some(v) = value {
                    s = self.expr(*v, s);
                }
                if let Some(l) = self.loops.iter_mut().rev().find(|l| l.each) {
                    l.went_on.push(s);
                }
                return None;
            }
            TExprKind::Break(_) | TExprKind::Continue => {
                if let Some(l) = self.loops.last_mut() {
                    match p.expr(e).kind {
                        TExprKind::Continue => l.went_on.push(s),
                        _ => l.broke.push(s),
                    }
                }
                return None;
            }
            TExprKind::Coalesce(a, b)
            | TExprKind::OrElse(a, b)
            | TExprKind::Binary(BinOp::And | BinOp::Or, a, b) => {
                s = self.expr(*a, s);
                let after = self.expr(*b, s.clone());
                return join(s, after);
            }
            TExprKind::Closure { .. } => return s,
            TExprKind::NewInstance(class, props) => {
                for (name, v) in props {
                    match &p.expr(*v).kind {
                        TExprKind::Follow(shows, _) => self.make(
                            *v,
                            shows,
                            format!("each `{class}` made here"),
                            name.to_string(),
                            &mut s,
                        ),
                        _ => s = self.expr(*v, s),
                    }
                }
                return s;
            }
            TExprKind::Remake {
                owner, shows, body, ..
            } => {
                s = self.expr(*owner, s);
                let block = "this block, in each Instance made here,".to_string();
                self.make(e, shows, block, String::new(), &mut s);
                if let TExprKind::Closure { body, .. } = &p.expr(*body).kind {
                    let kept = std::mem::replace(&mut self.kept, false);
                    s = self.block(body, s);
                    self.kept = kept;
                }
                return s;
            }
            TExprKind::Call(f, args) if let TExprKind::Fn(g) = p.expr(*f).kind => {
                let g = &p.fns[g as usize];
                for (i, a) in args.iter().enumerate() {
                    match &p.expr(*a).kind {
                        TExprKind::Given(shows, _) => {
                            let param = p.locals[g.params[i] as usize].name.clone();
                            self.make(
                                *a,
                                shows,
                                format!("what each `{}(...)` here makes", g.name),
                                param,
                                &mut s,
                            );
                        }
                        _ => s = self.expr(*a, s),
                    }
                }
            }
            _ => {
                for c in p.children(e) {
                    s = self.expr(c, s);
                }
            }
        }
        if let Some(b) = p.in_place_fn(e) {
            s = self.turns(true, s, &mut |r, s| r.block(b, s));
        }
        // `spots.push(at)`, `at.x += 4`: a change through the name.
        if let TExprKind::Show(shows) | TExprKind::ShowItem(shows, ..) = &p.expr(e).kind {
            for l in self.vars(shows) {
                self.set(l, p.expr(e).span, &mut s);
            }
        }
        if call_waits(p, self.waits, e)
            && let Some(s) = &mut s
        {
            s.clear();
        }
        s
    }
}

impl<'a> Linter<'a> {
    /// `Part(Position: Vector3(x, 0, 0))` in a loop that sets `x` again: a
    /// property follows a `var`, so when nothing waits between, every Part
    /// ends where the last one is.
    pub(super) fn last_value(&mut self) {
        let p = self.p;
        if !p.shows.iter().any(|k| matches!(k, ShowKey::Local(_))) {
            return;
        }
        let waits = waiting_fns(p);
        let mut runs: Vec<(&Block, bool)> = vec![(&p.body, true)];
        for f in &p.fns {
            runs.push((&f.body, !crate::follow::holds_instance(p, f.ret)));
        }
        for &b in self.blocks().iter() {
            for s in &b.stmts {
                if let TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } = s
                {
                    runs.push((body, true));
                }
            }
        }
        let mut parts: BTreeSet<TExprId> = BTreeSet::new();
        for x in &p.exprs {
            if let TExprKind::Remake { body, .. } = x.kind {
                parts.insert(body);
            }
            if let TExprKind::Follow(_, f)
            | TExprKind::Given(_, f)
            | TExprKind::Again(f)
            | TExprKind::RowField(_, f)
            | TExprKind::Retain(_, f)
            | TExprKind::Sort(_, f)
            | TExprKind::ListFn(_, _, f) = x.kind
            {
                parts.insert(f);
            }
        }
        for (i, x) in p.exprs.iter().enumerate() {
            if let TExprKind::Closure { body, .. } = &x.kind
                && !parts.contains(&(i as TExprId))
            {
                runs.push((body, true));
            }
        }
        for (b, kept) in runs {
            let mut r = Run {
                p,
                waits: &waits,
                keeps: kept,
                kept,
                loops: Vec::new(),
                followers: BTreeMap::new(),
                found: BTreeMap::new(),
            };
            r.block(b, Some(Made::new()));
            for (e, sets) in &r.found {
                self.says_last(*e, &r.followers[e], sets);
            }
        }
    }

    fn says_last(&mut self, e: TExprId, f: &Follower, sets: &BTreeMap<LocalId, (u32, u32)>) {
        let span = self.p.expr(e).span;
        let names: Vec<String> = sets
            .keys()
            .map(|&l| format!("`{}`", self.p.locals[l as usize].name))
            .collect();
        let mut lines: Vec<u32> = sets
            .values()
            .map(|&(start, end)| self.line(Span { start, end }))
            .collect();
        lines.sort();
        lines.dedup();
        let lines: Vec<String> = lines.iter().map(u32::to_string).collect();
        let message = format!(
            "{} follows {}, which {} {} {} again before anything waits, so all of them end with the last value",
            f.made,
            names.join(" and "),
            if lines.len() == 1 { "line" } else { "lines" },
            lines.join(" and "),
            if lines.len() == 1 { "sets" } else { "set" },
        );
        if !f.kept {
            let help = "a `let` here follows it too: work the value out from what each turn has of its own, such as `i` in `for (i, x) in list.enumerate()`";
            return self.warn(Lint::LastValue, span, message, help);
        }
        if f.prop.is_empty() {
            let l = &self.p.locals[*sets.keys().next().expect("one at least") as usize].name;
            let help = format!(
                "keep what `{l}` is now on a line before the Instance, `let {l}_now = {l}`, and read that here"
            );
            return self.warn(Lint::LastValue, span, message, &help);
        }
        let text = self.text(span);
        let one_line: Vec<&str> = text.lines().map(str::trim).collect();
        let one_line = one_line.join(" ").replace("( ", "(").replace(", )", ")");
        let line = self.line_of(span);
        let mut name = f.prop.to_lowercase();
        if line.is_none_or(|(_, all)| self.names_it(all, &name)) {
            name.push_str("_now");
        }
        let help =
            format!("keep the value as it is now, on the line before: `let {name} = {one_line}`");
        let Some((at, _)) = line else {
            return self.warn(Lint::LastValue, span, message, &help);
        };
        let before = &self.file.text[..at.start as usize];
        let indent = &before[before.rfind('\n').map_or(0, |i| i + 1)..];
        if !indent.trim().is_empty() {
            return self.warn(Lint::LastValue, span, message, &help);
        }
        let from = Span {
            start: at.start,
            end: span.start,
        };
        let fix = Fix::Replace {
            title: format!("Keep the value as `{name}`"),
            span: Span {
                start: at.start,
                end: span.end,
            },
            text: format!("let {name} = {text}\n{indent}{}{name}", self.text(from)),
        };
        self.warn_fix(Lint::LastValue, span, message, &help, fix);
    }

    /// The statement that holds `span`, the smallest, and the top level's
    /// that holds it.
    fn line_of(&self, span: Span) -> Option<(Span, Span)> {
        let holds = |s: &Span| s.start <= span.start && span.end <= s.end;
        let all = self.tree.stmts.iter().map(|s| s.span).filter(holds);
        let top = self.tree.top.iter().map(|&s| self.tree.stmt(s).span);
        Some((
            all.min_by_key(|s| s.end - s.start)?,
            top.into_iter().find(holds)?,
        ))
    }

    /// Whether the code of `all` names something `name`, besides a field.
    fn names_it(&self, all: Span, name: &str) -> bool {
        let text = self.text(all);
        let word = |c: Option<char>| c.is_some_and(|c| c.is_alphanumeric() || c == '_');
        text.match_indices(name).any(|(i, _)| {
            let before = text[..i].chars().next_back();
            let after = &text[i + name.len()..];
            !word(before)
                && before != Some('.')
                && !word(after.chars().next())
                && !after.starts_with(':')
        })
    }
}

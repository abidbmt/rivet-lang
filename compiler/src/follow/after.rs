//! A property set on a line of its own, after the Instance is made.
//!
//! `TextLabel(TextColor3: tint)` follows `tint`, and so does
//! `let shade = tint` in a screen. `text.TextColor3 = tint` is a line like
//! any other: it runs once, as the screen is made. Next to the two others it
//! reads as if it followed too, so it warns, unless other code sets that
//! property as well.

use crate::fast::{HashMap, HashSet};
use std::collections::BTreeSet;

use super::lets::{Named, runs_later};
use super::{Facts, built, closure_body, holds_instance, names, remake_heads, stmt_block};
use crate::diag::Diagnostic;
use crate::typed::*;
use crate::types::Ty;

/// What a value of a screen reads.
pub(super) struct Reads<'a> {
    /// What it follows, through each `let` and function.
    pub keys: &'a mut dyn FnMut(TExprId) -> BTreeSet<ShowKey>,
    /// The parameters it reads, through each `let`.
    pub params: &'a dyn Fn(TExprId) -> Vec<LocalId>,
}

/// `text.TextColor3 = tint`, where a screen is made.
struct Line {
    of: LocalId,
    prop: String,
    value: TExprId,
    /// What makes the block around it again, and this line with it.
    again: BTreeSet<ShowKey>,
}

struct Walk<'a, 'b> {
    p: &'a Program,
    built: &'a built::Built<'a>,
    named: Named<'a>,
    reads: Reads<'b>,
    lines: Vec<Line>,
    /// Every line that sets a property of a name, wherever it is.
    set: HashMap<(LocalId, String), usize>,
    /// Each call of a function of the file, with what makes it again.
    calls: Vec<(FnId, Vec<TExprId>, BTreeSet<ShowKey>)>,
}

pub(super) fn warnings(
    p: &Program,
    facts: &Facts,
    built: &built::Built,
    lets: &HashMap<LocalId, TExprId>,
    reads: Reads,
) -> Vec<Diagnostic> {
    let mut w = Walk {
        p,
        built,
        named: Named::new(p, facts),
        reads,
        lines: Vec::new(),
        set: HashMap::default(),
        calls: Vec::new(),
    };
    for f in &p.fns {
        let shown = holds_instance(p, f.ret);
        w.block(&f.body, shown, &BTreeSet::new());
    }
    w.block(&p.body, false, &BTreeSet::new());

    let mut out = Vec::new();
    // Each parameter such a line reads, with the property it sets.
    let mut given: Vec<(LocalId, String)> = Vec::new();
    for line in std::mem::take(&mut w.lines) {
        let Some(&made) = lets.get(&line.of) else {
            continue;
        };
        if w.set[&(line.of, line.prop.clone())] > 1 {
            continue;
        }
        given.extend(
            (w.reads.params)(line.value)
                .into_iter()
                .map(|l| (l, line.prop.clone())),
        );
        let keys = w.own(line.value, &line.again);
        if keys.is_empty() {
            continue;
        }
        let prop = &line.prop;
        let help = match &p.expr(made).kind {
            TExprKind::NewInstance(class, _) => {
                format!(
                    "give it as the Instance is made, `{class}({prop}: ...)`: that follows what it reads"
                )
            }
            TExprKind::Call(f, _) if let TExprKind::Fn(g) = p.expr(*f).kind => format!(
                "give it to `{}` as a value of its own, which sets it as it makes the Instance, `{prop}: ...`: that follows what it is given",
                p.fns[g as usize].name
            ),
            _ => format!(
                "give it as the Instance is made, `{prop}: ...`: that follows what it reads"
            ),
        };
        out.push(
            Diagnostic::warning(
                crate::lints::Lint::SetOnce,
                p.expr(line.value).span,
                format!(
                    "this line sets `{prop}` once, as the screen is made, so it won't follow {}",
                    names(p, &keys)
                ),
            )
            .help(help),
        );
    }
    let calls = std::mem::take(&mut w.calls);
    let mut seen: HashSet<LocalId> = HashSet::default();
    while let Some((param, prop)) = given.pop() {
        if !seen.insert(param) {
            continue;
        }
        for (g, args, again) in &calls {
            let func = &p.fns[*g as usize];
            for (_, &a) in func.params.iter().zip(args).filter(|(y, _)| **y == param) {
                given.extend((w.reads.params)(a).into_iter().map(|l| (l, prop.clone())));
                let keys = w.own(a, again);
                if keys.is_empty() {
                    continue;
                }
                out.push(
                    Diagnostic::warning(
                        crate::lints::Lint::SetOnce,
                        p.expr(a).span,
                        format!(
                            "`{}` sets `{prop}` from `{}` once, on a line of its own, so it won't follow {}",
                            func.name,
                            p.locals[param as usize].name,
                            names(p, &keys)
                        ),
                    )
                    .help(format!("give `{prop}: ...` there as the Instance is made: that follows what the function is given")),
                );
            }
        }
    }
    out
}

impl Walk<'_, '_> {
    /// What of the game's own a value follows, but for what makes the block
    /// around it again. A size or a place read from another Instance, as one
    /// measures a text, is meant as it is then.
    fn own(&mut self, e: TExprId, again: &BTreeSet<ShowKey>) -> BTreeSet<ShowKey> {
        let mut keys = (self.reads.keys)(e);
        keys.retain(|k| {
            let own = !matches!(
                k,
                ShowKey::Prop(..)
                    | ShowKey::Of(..)
                    | ShowKey::Heard
                    | ShowKey::Clock
                    | ShowKey::Often(_)
                    | ShowKey::Given(_)
            );
            own && !again.contains(k)
        });
        keys
    }

    /// `making` where the lines run as a screen is made, `again` what makes
    /// them again.
    fn block(&mut self, b: &Block, making: bool, again: &BTreeSet<ShowKey>) {
        for s in &b.stmts {
            if let TStmt::Assign {
                place: Place::Field(o, prop),
                value,
                span,
            } = s
                && let TExprKind::Local(l) = self.p.expr(*o).kind
                && let Ty::Class(c) = self.p.types.get(self.p.expr(*o).ty)
                && built::shows(*c as usize)
            {
                *self.set.entry((l, prop.to_string())).or_default() += 1;
                if making || self.named.makes(*span) {
                    self.lines.push(Line {
                        of: l,
                        prop: prop.to_string(),
                        value: *value,
                        again: again.clone(),
                    });
                }
            }
            for e in crate::effects::stmt_roots(s) {
                self.expr(e, making, again);
            }
            if let Some(inner) = stmt_block(s) {
                match runs_later(s) {
                    true => self.block(inner, false, &BTreeSet::new()),
                    false => self.block(inner, making, again),
                }
            }
        }
        if let Some(e) = b.tail {
            self.expr(e, making, again);
        }
    }

    fn expr(&mut self, e: TExprId, making: bool, again: &BTreeSet<ShowKey>) {
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::Closure { body, .. } => return self.block(body, false, &BTreeSet::new()),
            TExprKind::Remake { owner, body, .. } => {
                self.expr(*owner, making, again);
                let mut again = again.clone();
                for h in remake_heads(p, *body) {
                    again.extend(match self.built.has(e) {
                        true => self.built.reads(h),
                        false => (self.reads.keys)(h),
                    });
                }
                if let Some(b) = closure_body(p, *body) {
                    self.block(b, true, &again);
                }
                return;
            }
            TExprKind::Call(f, args) => {
                if let TExprKind::Fn(g) = p.expr(*f).kind {
                    self.calls.push((g, args.clone(), again.clone()));
                }
            }
            _ => {}
        }
        for c in p.children(e) {
            self.expr(c, making, again);
        }
        for b in p.inner_blocks(e) {
            self.block(b, making, again);
        }
    }
}

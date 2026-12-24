//! A top-level `let` of a list or struct that each side has a copy of, and
//! that the code of one side alone changes through a function or a method:
//! `field.box(6)`, a line of the server's. The other side's copy stays as it
//! was made, so the `let` is that side's, as one changed by name is the
//! server's.
//!
//! What code on both sides changes, each in its own, is each side's to keep:
//! a shell that works out how it flies the first time it is asked.

use std::collections::{BTreeMap, BTreeSet};

use super::*;
use crate::effects::runs_on;

/// The field of what a name holds that is changed, or none for all it holds.
type Part = Option<String>;

/// The name a chain of fields and items starts at, and its first field.
fn place(p: &Program, mut e: TExprId) -> Option<(LocalId, Part)> {
    let mut part = None;
    loop {
        match &p.expr(e).kind {
            TExprKind::Field(o, f) => (e, part) = (*o, Some(f.clone())),
            TExprKind::ListIndex(o, _) | TExprKind::Index(o, _) => e = *o,
            TExprKind::Local(l) => return Some((*l, part)),
            _ => return None,
        }
    }
}

/// What one function's names, and what holds what they hold, are changed in.
#[derive(Default)]
struct Changes {
    /// Each change by a name: where, the name, and what of it.
    own: Vec<(TExprId, LocalId, Part)>,
    /// Each other name for what is at a place: where, and the name. A
    /// function's parameter, for what it is given, has the function too.
    hands: Vec<(TExprId, LocalId, Option<FnId>)>,
}

impl Changes {
    fn new(p: &Program) -> Changes {
        let mut out = Changes::default();
        let table = |l: LocalId| {
            let ty = p.types.strip_optional(p.locals[l as usize].ty);
            matches!(
                p.types.get(p.types.base(ty)),
                Ty::List(_) | Ty::Map(..) | Ty::Set(_) | Ty::Struct(..)
            )
        };
        let mut hand = |e: TExprId, l: LocalId, f: Option<FnId>| {
            if table(l) {
                out.hands.push((e, l, f));
            }
        };
        for x in &p.exprs {
            if let TExprKind::Call(f, args) = &x.kind
                && let TExprKind::Fn(g) = p.expr(*f).kind
            {
                for (&l, &a) in p.fns[g as usize].params.iter().zip(args) {
                    hand(a, l, Some(g));
                }
            }
        }
        for b in crate::follow::blocks(p) {
            for s in &b.stmts {
                match s {
                    TStmt::Let { local, value, .. } => hand(*value, *local, None),
                    TStmt::Each {
                        var: Some(v), list, ..
                    } => hand(*list, *v, None),
                    TStmt::Assign { place: at, .. } => {
                        let (o, field) = match at {
                            Place::Field(o, f) => (*o, Some(f.clone())),
                            Place::Index(o, _) | Place::ListIndex(o, _) => (*o, None),
                            _ => continue,
                        };
                        if let Some((l, part)) = place(p, o) {
                            out.own.push((o, l, part.or(field)));
                        }
                    }
                    _ => {}
                }
            }
        }
        for e in 0..p.exprs.len() as TExprId {
            let o = match &p.expr(e).kind {
                TExprKind::Push(o, _)
                | TExprKind::Clear(o)
                | TExprKind::Retain(o, _)
                | TExprKind::Sort(o, _)
                | TExprKind::ListRemove(o, _)
                | TExprKind::Pop(o)
                | TExprKind::Remove(o, _)
                | TExprKind::SetAdd(o, _) => Some(*o),
                _ => crate::effects::changes_given(p, e),
            };
            if let Some(o) = o
                && let Some((l, part)) = place(p, o)
            {
                out.own.push((o, l, part));
            }
        }
        out
    }

    /// What each name's things are changed in, through any other name.
    fn all(&self, p: &Program) -> HashMap<LocalId, BTreeSet<Part>> {
        let mut all: HashMap<LocalId, BTreeSet<Part>> = HashMap::new();
        for (_, l, part) in &self.own {
            all.entry(*l).or_default().insert(part.clone());
        }
        loop {
            let mut more = false;
            for (e, to, _) in &self.hands {
                let Some((l, parts)) = through(p, *e, all.get(to)) else {
                    continue;
                };
                let was = all.entry(l).or_default();
                let before = was.len();
                was.extend(parts);
                more |= was.len() != before;
            }
            if !more {
                return all;
            }
        }
    }
}

/// What a change to these parts of what is at a place changes of the name the
/// place starts at.
fn through(
    p: &Program,
    e: TExprId,
    parts: Option<&BTreeSet<Part>>,
) -> Option<(LocalId, BTreeSet<Part>)> {
    let parts = parts.filter(|parts| !parts.is_empty())?;
    let (l, first) = place(p, e)?;
    let parts = match first {
        Some(_) => BTreeSet::from([first]),
        None => parts.clone(),
    };
    Some((l, parts))
}

impl Checker<'_> {
    /// Gives a side each `let` its own code alone changes through a function,
    /// with how, for the message where the other side reads it.
    pub(super) fn changed_on_one(&mut self) {
        let p = &self.p;
        let shared: HashSet<LocalId> = p
            .body
            .stmts
            .iter()
            .filter_map(|s| match s {
                TStmt::Let { local, .. } => Some(*local),
                _ => None,
            })
            .filter(|&l| {
                let local = &p.locals[l as usize];
                let ty = p.types.get(p.types.base(local.ty));
                let table = matches!(ty, Ty::List(_) | Ty::Struct(..));
                !local.mutable && local.side == Side::Both && table
            })
            .collect();
        if shared.is_empty() {
            return;
        }
        let changes = Changes::new(p);
        let all = changes.all(p);
        // What the code of a side changes of each, and where first. What
        // stands under `if at.server` is none of a client's.
        let less = crate::on_client::left_out(p);
        let on = |side: Side| {
            let runs = match &less {
                Some(less) if side == Side::Client => runs_on(less, side),
                _ => runs_on(p, side),
            };
            let mut out: HashMap<LocalId, BTreeMap<Part, String>> = HashMap::new();
            for (e, to, f) in &changes.hands {
                if !runs.contains(e) {
                    continue;
                }
                if let Some((l, parts)) = through(p, *e, all.get(to))
                    && shared.contains(&l)
                {
                    let name = &p.locals[l as usize].name;
                    let how = match f.map(|f| p.fns[f as usize].name.as_str()) {
                        Some(f) => match f.split_once('.') {
                            Some((_, method)) => format!("{name}.{method}(...)"),
                            None => format!("{f}({name})"),
                        },
                        None => name.clone(),
                    };
                    for part in parts {
                        out.entry(l).or_default().entry(part).or_insert(how.clone());
                    }
                }
            }
            out
        };
        let (server, client) = (on(Side::Server), on(Side::Client));
        let mut one: Vec<(LocalId, Side, String)> = Vec::new();
        for (side, here, there) in [
            (Side::Server, &server, &client),
            (Side::Client, &client, &server),
        ] {
            for (&l, parts) in here {
                // Where each side changes something else, the server's counts.
                if one.iter().any(|(given, ..)| *given == l) {
                    continue;
                }
                let theirs = there.get(&l);
                let mut alone = parts
                    .iter()
                    .filter(|(part, _)| theirs.is_none_or(|t| !t.contains_key(*part)));
                if let Some((_, how)) = alone.next() {
                    one.push((l, side, how.clone()));
                }
            }
        }
        for (l, side, how) in one {
            self.p.locals[l as usize].side = side;
            self.one_side.insert(l, how);
        }
    }
}

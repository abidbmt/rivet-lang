//! A top-level `let` of a list or struct that each side has a copy of, and
//! that the code of one side alone changes through a function or a method:
//! `field.box(6)`, a line of the server's. The other side's copy stays as it
//! was made, so the `let` is that side's, as one changed by name is the
//! server's.
//!
//! Only where the other side reads what is changed. What code on both sides
//! changes, each in its own, is each side's to keep: a shell that works out
//! how it flies the first time it is asked. So is what something else holds
//! too, a list or a field: it can be changed there by a name not seen here.

use std::collections::{BTreeMap, BTreeSet};

use super::*;
use crate::effects::runs_on;

/// The field of what a name holds that is changed, or none for all it holds.
type Part = Option<Name>;

/// The name a chain of fields and items starts at, and its first field.
fn place(p: &Program, mut e: TExprId) -> Option<(LocalId, Part)> {
    let mut part = None;
    loop {
        match &p.expr(e).kind {
            TExprKind::Field(o, f) => (e, part) = (*o, Some(*f)),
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
    /// Each read by a name.
    reads: Vec<(TExprId, LocalId, Part)>,
    /// Each name for what something else holds too: put into a list or a
    /// field, given back, or handed to what isn't followed.
    held: BTreeSet<LocalId>,
}

impl Changes {
    fn new(p: &Program) -> Changes {
        let mut out = Changes::default();
        let table = |ty: TypeId| {
            matches!(
                p.types.get(p.types.base(p.types.strip_optional(ty))),
                Ty::List(_) | Ty::Map(..) | Ty::Set(_) | Ty::Struct(..)
            )
        };
        // What is only read or changed where it stands, or is followed by its
        // other name.
        let mut seen: HashSet<TExprId> = HashSet::default();
        let mut hand = |e: TExprId, l: LocalId, f: Option<FnId>| {
            if table(p.locals[l as usize].ty) {
                out.hands.push((e, l, f));
            }
            seen.insert(e);
        };
        for x in &p.exprs {
            if let TExprKind::Call(f, args) = &x.kind
                && let TExprKind::Fn(g) = p.expr(*f).kind
            {
                for (&l, &a) in p.fns[g as usize].params.iter().zip(args) {
                    hand(a, l, Some(g));
                }
            }
            if let TExprKind::ListFn(_, list, f)
            | TExprKind::Retain(list, f)
            | TExprKind::Sort(list, f) = &x.kind
                && let TExprKind::Closure { params, .. } = &p.expr(*f).kind
            {
                for &l in params {
                    hand(*list, l, None);
                }
            }
        }
        let mut stands: Vec<TExprId> = Vec::new();
        for b in crate::follow::blocks(p) {
            for s in &b.stmts {
                match s {
                    TStmt::Let { local, value, .. } => hand(*value, *local, None),
                    TStmt::Each {
                        var: Some(v), list, ..
                    } => {
                        hand(*list, *v, None);
                        stands.push(*list);
                    }
                    TStmt::Assign { place: at, .. } => {
                        let (o, field) = match at {
                            Place::Field(o, f) => (*o, Some(*f)),
                            Place::Index(o, _) | Place::ListIndex(o, _) => (*o, None),
                            _ => continue,
                        };
                        stands.push(o);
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
            stands.extend(o);
            match &p.expr(e).kind {
                TExprKind::Field(o, _)
                | TExprKind::Index(o, _)
                | TExprKind::ListIndex(o, _)
                | TExprKind::ListLen(o)
                | TExprKind::MapLen(o)
                | TExprKind::MapEmpty(o, _)
                | TExprKind::Contains(o, _)
                | TExprKind::Join(o, _)
                | TExprKind::ListFn(_, o, _) => stands.push(*o),
                _ => {}
            }
        }
        seen.extend(&stands);
        for &e in &stands {
            if let Some((l, part)) = place(p, e) {
                out.reads.push((e, l, part));
            }
        }
        for e in 0..p.exprs.len() as TExprId {
            let Some((l, part)) = place(p, e) else {
                continue;
            };
            if part.is_some() {
                out.reads.push((e, l, part));
            }
            if table(p.expr(e).ty) && !seen.contains(&e) {
                out.held.insert(l);
            }
        }
        out
    }

    /// Each name whose things something else holds too, by any other name.
    fn held(&self, p: &Program) -> BTreeSet<LocalId> {
        let mut held = self.held.clone();
        loop {
            let before = held.len();
            for (e, to, _) in &self.hands {
                if let Some((l, _)) = place(p, *e)
                    && held.contains(to)
                {
                    held.insert(l);
                }
            }
            if held.len() == before {
                return held;
            }
        }
    }

    /// What each name's things are changed or read in, through any other name.
    fn all(
        &self,
        p: &Program,
        by_name: &[(TExprId, LocalId, Part)],
    ) -> HashMap<LocalId, BTreeSet<Part>> {
        let mut all: HashMap<LocalId, BTreeSet<Part>> = HashMap::default();
        for (_, l, part) in by_name {
            all.entry(*l).or_default().insert(*part);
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
                // Another name for what one before it holds is no copy.
                TStmt::Let { local, value, .. } if place(p, *value).is_none() => Some(*local),
                _ => None,
            })
            .filter(|&l| {
                let local = &p.locals[l as usize];
                let ty = p.types.get(p.types.base(local.ty));
                let table = matches!(ty, Ty::List(_) | Ty::Map(..) | Ty::Set(_) | Ty::Struct(..));
                !local.mutable && local.side == Side::Both && table
            })
            .collect();
        if shared.is_empty() {
            return;
        }
        let changes = || {
            let changes = Changes::new(p);
            let held = changes.held(p);
            let all = changes.all(p, &changes.own);
            let read = changes.all(p, &changes.reads);
            (changes, held, all, read)
        };
        // What stands under `if at.server` is none of a client's.
        let ((changes, held, all, read), less) = both(changes, || crate::on_client::left_out(p));
        let runs = |side: Side| match &less {
            Some(less) if side == Side::Client => runs_on(less, side),
            _ => runs_on(p, side),
        };
        // What the code of a side reads of each.
        let reads = |runs: &HashSet<TExprId>| {
            let mut out: HashMap<LocalId, BTreeSet<Part>> = HashMap::default();
            for (e, l, part) in &changes.reads {
                if runs.contains(e) {
                    out.entry(*l).or_default().insert(*part);
                }
            }
            for (e, to, _) in &changes.hands {
                if runs.contains(e)
                    && let Some((l, parts)) = through(p, *e, read.get(to))
                {
                    out.entry(l).or_default().extend(parts);
                }
            }
            out
        };
        // What the code of a side changes of each, and where first.
        let on = |runs: &HashSet<TExprId>| {
            let mut out: HashMap<LocalId, BTreeMap<Part, String>> = HashMap::default();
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
        let of = |side: Side| {
            let runs = runs(side);
            (on(&runs), reads(&runs))
        };
        let ((server, server_reads), (client, client_reads)) =
            both(|| of(Side::Server), || of(Side::Client));
        let mut one: Vec<(LocalId, Side, String)> = Vec::new();
        for (side, here, there, their_reads) in [
            (Side::Server, &server, &client, &client_reads),
            (Side::Client, &client, &server, &server_reads),
        ] {
            for (&l, parts) in here {
                // Where each side changes something else, the server's counts.
                if held.contains(&l) || one.iter().any(|(given, ..)| *given == l) {
                    continue;
                }
                // All of it changed is each part of it changed.
                let reads = |part: &Part| match (part, their_reads.get(&l)) {
                    (_, None) => false,
                    (None, Some(_)) => true,
                    (part, Some(read)) => read.contains(part),
                };
                let theirs = there.get(&l);
                let mut alone = parts
                    .iter()
                    .filter(|(part, _)| theirs.is_none_or(|t| !t.contains_key(*part)))
                    .filter(|(part, _)| reads(part));
                if let Some((_, how)) = alone.next() {
                    one.push((l, side, how.clone()));
                }
            }
        }
        self.less = Some(less);
        for (l, side, how) in one {
            self.p.locals[l as usize].side = side;
            self.one_side.insert(l, how);
        }
    }
}

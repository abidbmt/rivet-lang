//! A write through a copy that changes what it was copied from too: `copy()`
//! copies one level, so a struct, list, map or set in a field is still the
//! one both hold. A drawing that changed its copy of a soldier changed the
//! soldier so.

use std::collections::BTreeSet;

use super::{Lint, Linter};
use crate::diag::Fix;
use crate::source::Span;
use crate::typed::*;
use crate::types::{Ty, TypeId};

/// `next.body.arm`: the name it starts from and the fields after it.
type Path = Vec<String>;

/// A write to a part that the copy and what it was copied from share.
struct Shared {
    at: Span,
    copy: String,
    from: String,
    part: Path,
    /// Whether the part may be nil, so `copy()` isn't all it takes.
    maybe: bool,
}

/// The parts of one copy that are its own.
struct Own {
    copy: LocalId,
    /// Each part given to the copy since it was made: only that part where it
    /// is a `copy()` itself, or with all in it where it is another value.
    parts: Vec<(Path, bool)>,
}

impl Own {
    /// The first part on the way to `path` that is shared, as its length.
    fn shared(&self, path: &Path) -> Option<usize> {
        let own = |n: usize| {
            let part = &path[..n];
            let (is, inside) = (
                |(p, _): &&(Path, bool)| p == part,
                |(p, all): &(Path, bool)| *all && part.starts_with(p),
            );
            self.parts.iter().any(|p| is(&p) || inside(p))
        };
        (1..=path.len()).find(|&n| !own(n))
    }
}

impl Linter<'_> {
    /// `let next = near.copy()` then `next.body.lean = 2`: the body is still
    /// `near`'s, which leans too.
    pub(super) fn copies(&mut self) {
        let p = self.p;
        let mut sets = None;
        let mut found: Vec<Shared> = Vec::new();
        for &b in self.blocks().iter() {
            for (i, s) in b.stmts.iter().enumerate() {
                if let TStmt::Let { local, value, .. } = s
                    && !p.locals[*local as usize].mutable
                    && let Some(from) = self.copied(*value)
                    && self.has_a_name(from)
                    && matches!(p.types.get(p.expr(from).ty), Ty::Struct(..))
                {
                    let sets = sets.get_or_insert_with(|| self.sets_given());
                    let mut own = Own {
                        copy: *local,
                        parts: Vec::new(),
                    };
                    for s in &b.stmts[i + 1..] {
                        self.writes(s, from, sets, &mut own, &mut found);
                    }
                }
            }
        }
        for shared in found {
            self.say_shared(shared);
        }
    }

    fn say_shared(&mut self, shared: Shared) {
        let Shared { at, copy, from, .. } = shared;
        let inner = shared.part.join(".");
        let part = format!("{copy}.{inner}");
        // `let near = near.copy()`: the one it was copied from has no name left.
        let whose = if copy == from {
            format!("the first `{from}`")
        } else {
            format!("`{from}`")
        };
        let message = format!(
            "`{part}` is still the one {whose} holds, since `copy()` copies one level, so this changes both"
        );
        let both = if copy == from {
            String::new()
        } else {
            format!("; where both are meant to change, write to `{from}.{inner}`")
        };
        if shared.maybe {
            let help = format!("give `{part}` one of its own first{both}");
            return self.warn(Lint::CopyShares, at, message, &help);
        }
        let line = format!("{part} = {part}.copy()");
        let help = format!("`{line}` on a line before{both}");
        let before = &self.file.text[..at.start as usize];
        let indent = &before[before.rfind('\n').map_or(0, |i| i + 1)..];
        if !indent.trim().is_empty() {
            return self.warn(Lint::CopyShares, at, message, &help);
        }
        let fix = Fix::Replace {
            title: format!("Give `{copy}` its own `{inner}`"),
            span: Span {
                start: at.start,
                end: at.start,
            },
            text: format!("{line}\n{indent}"),
        };
        self.warn_fix(Lint::CopyShares, at, message, &help, fix);
    }

    /// What `value` is a copy of, when it is one: `near` of `near.copy()`.
    fn copied(&self, value: TExprId) -> Option<TExprId> {
        match &self.p.expr(value).kind {
            TExprKind::Static(f, args) if f == "table.clone" => args.first().copied(),
            _ => None,
        }
    }

    /// Whether a struct is read where something keeps it, `near` or
    /// `stances[1].near`: one a call gives may be nobody else's.
    fn has_a_name(&self, e: TExprId) -> bool {
        matches!(
            self.p.expr(self.unforced(e)).kind,
            TExprKind::Local(_)
                | TExprKind::Field(..)
                | TExprKind::Index(..)
                | TExprKind::ListIndex(..)
        )
    }

    /// Each write in `s` to a part that `own`'s copy shares with `from`. Said
    /// once for each part.
    fn writes(
        &self,
        s: &TStmt,
        from: TExprId,
        sets: &[BTreeSet<usize>],
        own: &mut Own,
        found: &mut Vec<Shared>,
    ) {
        let p = self.p;
        let mut write = |o: TExprId, own: &mut Own| {
            let Some((l, path)) = self.parts(o) else {
                return;
            };
            if l != own.copy {
                return;
            }
            let Some(n) = own.shared(&path) else {
                return;
            };
            let (ty, maybe) = self.part(o, path.len() - n);
            if self.is_table(ty) {
                found.push(Shared {
                    at: p.expr(o).span,
                    copy: p.locals[l as usize].name.clone(),
                    from: self.text(p.expr(from).span).to_string(),
                    part: path[..n].to_vec(),
                    maybe,
                });
                own.parts.push((path[..n].to_vec(), true));
            }
        };
        p.walk_stmt(s, &mut |at| {
            match at {
                At::Stmt(TStmt::Assign { place, value, .. }) => {
                    if let Some(o) = holder(place) {
                        write(o, own);
                    }
                    if let Place::Field(o, f) = place
                        && let Some((l, mut path)) = self.parts(*o)
                        && l == own.copy
                    {
                        path.push(f.to_string());
                        own.parts.push((path, self.copied(*value).is_none()));
                    }
                }
                At::Stmt(_) => {}
                At::Expr(e) => {
                    if let Some(o) = changed(p, e) {
                        write(o, own);
                    }
                    if let TExprKind::Call(f, args) = &p.expr(e).kind
                        && let TExprKind::Fn(f) = p.expr(*f).kind
                    {
                        for &i in &sets[f as usize] {
                            if let Some(&a) = args.get(i) {
                                write(a, own);
                            }
                        }
                    }
                }
            }
            true
        });
    }

    /// The values each function writes to of those it is given, by place:
    /// `fn rest(self) { self.lean = 0 }` writes to its first.
    fn sets_given(&self) -> Vec<BTreeSet<usize>> {
        let p = self.p;
        let one = |f: &Function| {
            let mut sets = BTreeSet::new();
            p.walk_block(&f.body, &mut |at| {
                let o = match at {
                    At::Stmt(TStmt::Assign { place, .. }) => holder(place),
                    At::Stmt(_) => None,
                    At::Expr(e) => changed(p, e),
                };
                if let Some(o) = o
                    && let TExprKind::Local(l) = p.expr(o).kind
                {
                    sets.extend(f.params.iter().position(|q| *q == l));
                }
                true
            });
            sets
        };
        p.fns.iter().map(one).collect()
    }

    /// `next.climb!` as `next.climb`.
    fn unforced(&self, e: TExprId) -> TExprId {
        match &self.p.expr(e).kind {
            TExprKind::Coalesce(o, stop)
                if matches!(
                    self.p.expr(*stop).kind,
                    TExprKind::Builtin(Builtin::Error, _)
                ) =>
            {
                *o
            }
            _ => e,
        }
    }

    fn parts(&self, e: TExprId) -> Option<(LocalId, Path)> {
        match &self.p.expr(self.unforced(e)).kind {
            TExprKind::Local(l) => Some((*l, Vec::new())),
            TExprKind::Field(o, f) => {
                let (l, mut path) = self.parts(*o)?;
                path.push(f.to_string());
                Some((l, path))
            }
            _ => None,
        }
    }

    /// The type of the part `up` fields before the end of `e`, and whether
    /// it may be nil.
    fn part(&self, e: TExprId, up: usize) -> (TypeId, bool) {
        let p = self.p;
        let mut e = self.unforced(e);
        for _ in 0..up {
            if let TExprKind::Field(o, _) = p.expr(e).kind {
                e = self.unforced(o);
            }
        }
        let mut maybe = false;
        if let TExprKind::Field(o, f) = &p.expr(e).kind
            && let Ty::Struct(sid, _) = p.types.get(p.types.strip_optional(p.expr(*o).ty))
        {
            let fields = &p.structs[*sid as usize].fields;
            maybe = fields
                .iter()
                .any(|(n, ty, _)| n == f && p.types.is_optional(*ty));
        }
        (p.types.strip_optional(p.expr(e).ty), maybe)
    }

    /// Whether a value of this type is one table that code can write to, so
    /// two that hold it both see the change.
    fn is_table(&self, ty: TypeId) -> bool {
        match self.p.types.get(ty) {
            Ty::List(_) | Ty::Map(..) | Ty::Set(_) => true,
            Ty::Struct(sid, _) => {
                let s = &self.p.structs[*sid as usize];
                !(s.value || s.saved || s.per_player || s.entity.is_some())
            }
            _ => false,
        }
    }
}

/// The struct, list or map a write to `place` changes.
fn holder(place: &Place) -> Option<TExprId> {
    match place {
        Place::Field(o, _) | Place::Index(o, _) | Place::ListIndex(o, _) => Some(*o),
        Place::Local(_) => None,
    }
}

/// The list, map or set `e` itself changes.
fn changed(p: &Program, e: TExprId) -> Option<TExprId> {
    match &p.expr(e).kind {
        TExprKind::Push(o, _)
        | TExprKind::Clear(o)
        | TExprKind::Retain(o, _)
        | TExprKind::Sort(o, _)
        | TExprKind::ListRemove(o, _)
        | TExprKind::Pop(o)
        | TExprKind::SetAdd(o, _)
        | TExprKind::Remove(o, _) => Some(*o),
        _ => None,
    }
}

//! Where a state machine's place goes, checked before the game runs.
//!
//! An enum whose cases say where they go, `Patrol(stop: int) -> Listen |
//! Chase`, is a state machine, and every change of a place that holds one is
//! checked (`check.rs` `machine_assign`, `Builtin::Go`). This pass walks each
//! body in the order it runs and keeps what it knows of the case each place
//! holds: in a `match` arm on it, after a change to it, in a block tied to it
//! with `until`. Where it knows the case a place holds and the case it is
//! given, a change its cases don't name is an error here, and one they do
//! needs no check when the game runs (`Program::goes_proven`). Anywhere
//! else, the check runs.
//!
//! What it knows ends where something could change the place: an `await`, a
//! call whose effects (`crate::effects`) set a field of that name in a struct
//! of that type, or a loop, which may come round again. Changes are told
//! apart by type, as effects are: a change of one guard's `watch` ends what
//! is known of every guard's but the one changed.

use crate::fast::{HashMap, HashSet};

use crate::diag::Diagnostic;
use crate::effects::{Analysis, Effects};
use crate::typed::*;
use crate::types::Ty;

/// A place read through names and fields: `guard.watch`.
#[derive(Clone, PartialEq, Eq, Hash, Debug)]
struct Path {
    base: LocalId,
    steps: Vec<(StructId, Name)>,
}

/// The cases a place may hold, one bit each.
#[derive(Clone, Copy, PartialEq, Debug)]
struct Fact {
    eid: EnumId,
    cases: u64,
}

type Know = HashMap<Path, Fact>;

/// The mistakes, and the changes of case that are proven (`Program::goes_proven`).
pub fn check(p: &Program) -> (Vec<Diagnostic>, HashSet<TExprId>) {
    if !p.enums.iter().any(|e| e.machine && e.cases.len() <= 64) {
        return Default::default();
    }
    let mut g = Goes {
        p,
        an: Analysis::new(p),
        diags: Vec::new(),
        proven: HashSet::default(),
        failed: HashSet::default(),
    };
    g.block(&p.body, Know::default());
    for f in &p.fns {
        g.block(&f.body, Know::default());
    }
    (g.diags, g.proven)
}

struct Goes<'a> {
    p: &'a Program,
    an: Analysis,
    diags: Vec<Diagnostic>,
    proven: HashSet<TExprId>,
    failed: HashSet<TExprId>,
}

impl Goes<'_> {
    /// The state machine a type is, if it is one this pass can follow.
    fn machine(&self, ty: crate::types::TypeId) -> Option<EnumId> {
        match self.p.types.get(ty) {
            Ty::OwnEnum(eid, _)
                if self.p.enums[*eid as usize].machine
                    && self.p.enums[*eid as usize].cases.len() <= 64 =>
            {
                Some(*eid)
            }
            _ => None,
        }
    }

    fn all(&self, eid: EnumId) -> u64 {
        let n = self.p.enums[eid as usize].cases.len();
        if n == 64 { u64::MAX } else { (1u64 << n) - 1 }
    }

    fn path_of(&self, e: TExprId) -> Option<Path> {
        match &self.p.expr(e).kind {
            TExprKind::Local(l) => Some(Path {
                base: *l,
                steps: Vec::new(),
            }),
            TExprKind::Field(o, f) => {
                let sid = match self.p.types.get(self.p.expr(*o).ty) {
                    Ty::Struct(s, _) | Ty::Entity(s) => *s,
                    _ => return None,
                };
                let mut path = self.path_of(*o)?;
                path.steps.push((sid, *f));
                Some(path)
            }
            _ => None,
        }
    }

    fn place_path(&self, place: &Place) -> Option<Path> {
        match place {
            Place::Local(l) => Some(Path {
                base: *l,
                steps: Vec::new(),
            }),
            Place::Field(o, f) => {
                let sid = match self.p.types.get(self.p.expr(*o).ty) {
                    Ty::Struct(s, _) | Ty::Entity(s) => *s,
                    _ => return None,
                };
                let mut path = self.path_of(*o)?;
                path.steps.push((sid, *f));
                Some(path)
            }
            _ => None,
        }
    }

    /// The cases a value may be, when this pass can tell.
    fn cases_of(&self, e: TExprId, k: &Know) -> Option<u64> {
        match &self.p.expr(e).kind {
            TExprKind::NewCase(_, ci, _) if *ci < 64 => Some(1u64 << ci),
            TExprKind::If {
                then,
                els: Some(els),
                ..
            } => {
                let a = self.tail_cases(then, k)?;
                let b = self.tail_cases(els, k)?;
                Some(a | b)
            }
            TExprKind::Match { arms, .. } => {
                let mut all = 0;
                for arm in arms {
                    all |= self.tail_cases(&arm.body, k)?;
                }
                Some(all)
            }
            _ => {
                let path = self.path_of(e)?;
                k.get(&path).map(|f| f.cases)
            }
        }
    }

    fn tail_cases(&self, b: &Block, k: &Know) -> Option<u64> {
        if !b.stmts.is_empty() {
            return None;
        }
        self.cases_of(b.tail?, k)
    }

    /// What a block knows at its end, or `None` when it never gets there.
    fn block(&mut self, b: &Block, k: Know) -> Option<Know> {
        let mut k = Some(k);
        for s in &b.stmts {
            match k.as_mut() {
                Some(cur) => {
                    if self.stmt(s, cur) {
                        k = None;
                    }
                }
                // Lines past a `return`: walked for their own checks.
                None => {
                    let mut lost = Know::default();
                    self.stmt(s, &mut lost);
                }
            }
        }
        if let Some(t) = b.tail {
            match k.as_mut() {
                Some(cur) => {
                    if self.expr(t, cur) {
                        k = None;
                    }
                }
                None => {
                    self.expr(t, &mut Know::default());
                }
            }
        }
        k
    }

    /// Walks a statement; whether it never ends here (a `return`).
    fn stmt(&mut self, s: &TStmt, k: &mut Know) -> bool {
        match s {
            TStmt::Let { local, value, .. } => {
                if self.expr(*value, k) {
                    return true;
                }
                let ty = self.p.locals[*local as usize].ty;
                if let Some(eid) = self.machine(ty)
                    && let Some(cases) = self.cases_of(*value, k)
                {
                    k.insert(
                        Path {
                            base: *local,
                            steps: Vec::new(),
                        },
                        Fact { eid, cases },
                    );
                }
                false
            }
            TStmt::Expr { expr, .. } => self.expr(*expr, k),
            TStmt::Assign { place, value, .. } => {
                for e in crate::effects::stmt_roots(s) {
                    if self.expr(e, k) {
                        return true;
                    }
                }
                let cases = self.cases_of(*value, k);
                let w = self.an.write(self.p, place);
                kill(k, &w);
                let eid = self.machine(self.p.expr(*value).ty);
                if let Some(path) = self.place_path(place) {
                    // A change through one name ends what is known through
                    // any other that may be the same place.
                    let last = path.steps.last().cloned();
                    k.retain(|q, _| {
                        if *q == path {
                            return false;
                        }
                        match &last {
                            Some(step) => !q.steps.contains(step),
                            None => q.base != path.base,
                        }
                    });
                    if let (Some(eid), Some(cases)) = (eid, cases) {
                        k.insert(path, Fact { eid, cases });
                    }
                }
                false
            }
            TStmt::While { cond, body, .. } => {
                let mut eff = self.an.block(self.p, body);
                eff.add(&self.an.expr(self.p, *cond));
                kill(k, &eff);
                let mut inside = k.clone();
                if !self.expr(*cond, &mut inside) {
                    self.block(body, inside);
                }
                false
            }
            TStmt::Range { from, to, body, .. } => {
                if self.expr(*from, k) || self.expr(*to, k) {
                    return true;
                }
                let eff = self.an.block(self.p, body);
                kill(k, &eff);
                self.block(body, k.clone());
                false
            }
            TStmt::Each { list, body, .. } => {
                if self.expr(*list, k) {
                    return true;
                }
                let eff = self.an.block(self.p, body);
                kill(k, &eff);
                self.block(body, k.clone());
                false
            }
            TStmt::Fn { .. } => false,
            TStmt::On {
                signal,
                until,
                body,
                ..
            } => {
                if self.expr(*signal, k) {
                    return true;
                }
                let tied = self.tied(*until, k);
                self.block(body, tied);
                // It may run at once, for what is there already.
                kill(k, &self.an.stmt(self.p, s));
                false
            }
            TStmt::After {
                delay, until, body, ..
            } => {
                if self.expr(*delay, k) {
                    return true;
                }
                let tied = self.tied(*until, k);
                self.block(body, tied);
                false
            }
            TStmt::Spawn { until, body, .. } => {
                let tied = self.tied(*until, k);
                self.block(body, tied);
                // It runs at once, up to its first wait.
                kill(k, &self.an.stmt(self.p, s));
                false
            }
            TStmt::Client { body, .. } | TStmt::Defer { body, .. } => {
                self.block(body, Know::default());
                false
            }
        }
    }

    /// What a block tied with `until` knows as it starts: a block tied to a
    /// state's case runs only while the place holds it.
    fn tied(&mut self, until: Option<TExprId>, k: &mut Know) -> Know {
        let Some(u) = until else {
            return Know::default();
        };
        if self.expr(u, k) {
            return Know::default();
        }
        let TExprKind::Builtin(Builtin::StateLife, args) = &self.p.expr(u).kind else {
            return Know::default();
        };
        let path = match (&self.p.expr(args[0]).kind, args.get(1)) {
            (TExprKind::Nil, Some(&n)) => match self.p.expr(n).kind {
                TExprKind::Number(l) => Some(Path {
                    base: l as LocalId,
                    steps: Vec::new(),
                }),
                _ => None,
            },
            (_, Some(&f)) => match (
                &self.p.expr(f).kind,
                self.p.types.get(self.p.expr(args[0]).ty),
            ) {
                (TExprKind::String(f), Ty::Struct(sid, _)) => {
                    let sid = *sid;
                    let f = Name::of(f);
                    self.path_of(args[0]).map(|mut p| {
                        p.steps.push((sid, f));
                        p
                    })
                }
                _ => None,
            },
            _ => None,
        };
        let mut out = Know::default();
        if let Some(path) = path
            && let Some(fact) = k.get(&path)
        {
            out.insert(path, *fact);
        }
        out
    }

    /// Walks an expression; whether it never ends here.
    fn expr(&mut self, e: TExprId, k: &mut Know) -> bool {
        let x = self.p.expr(e);
        match &x.kind {
            TExprKind::Return(v) => {
                if let Some(v) = v {
                    self.expr(*v, k);
                }
                true
            }
            TExprKind::Break(_) | TExprKind::Continue => true,
            TExprKind::Builtin(Builtin::Error, args) => {
                for a in args {
                    self.expr(*a, k);
                }
                true
            }
            TExprKind::Builtin(Builtin::Go, args) => {
                self.go(e, args, k);
                false
            }
            TExprKind::If {
                cond, then, els, ..
            } => {
                if self.expr(*cond, k) {
                    return true;
                }
                let (yes, no) = self.narrow(*cond, k);
                let a = self.block(then, yes);
                let b = match els {
                    Some(b) => self.block(b, no),
                    None => Some(no),
                };
                match join(a, b) {
                    Some(j) => {
                        *k = j;
                        false
                    }
                    None => true,
                }
            }
            TExprKind::Match { scrutinee, arms } => {
                if self.expr(*scrutinee, k) {
                    return true;
                }
                let on = self
                    .machine(self.p.expr(*scrutinee).ty)
                    .and_then(|eid| self.path_of(*scrutinee).map(|p| (p, eid)));
                let mut covered = 0u64;
                let mut out: Option<Option<Know>> = None;
                for arm in arms {
                    let mut ka = k.clone();
                    if let Some((path, eid)) = &on {
                        let all = self.all(*eid);
                        let mut mask = 0u64;
                        for pat in &arm.pats {
                            mask |= match pat {
                                Pattern::Case(ci, _) if *ci < 64 => 1u64 << ci,
                                Pattern::Any => all & !covered,
                                _ => all,
                            };
                        }
                        let now = ka.get(path).map_or(all, |f| f.cases);
                        ka.insert(
                            path.clone(),
                            Fact {
                                eid: *eid,
                                cases: mask & now,
                            },
                        );
                        if arm.guard.is_none() {
                            covered |= mask;
                        }
                    }
                    let end = match arm.guard {
                        Some(g) if self.expr(g, &mut ka) => None,
                        _ => self.block(&arm.body, ka),
                    };
                    out = Some(match out {
                        None => end,
                        Some(prev) => join(prev, end),
                    });
                }
                match out.flatten() {
                    Some(j) => {
                        *k = j;
                        false
                    }
                    None => arms.is_empty(),
                }
            }
            TExprKind::Closure { body, .. } => {
                self.block(body, Know::default());
                false
            }
            TExprKind::Await(a) => {
                let ends = self.expr(*a, k);
                k.clear();
                ends
            }
            TExprKind::Coalesce(a, b) | TExprKind::OrElse(a, b) => {
                if self.expr(*a, k) {
                    return true;
                }
                let mut kb = k.clone();
                let b_ends = self.expr(*b, &mut kb);
                if let Some(j) = join(Some(k.clone()), (!b_ends).then_some(kb)) {
                    *k = j;
                }
                false
            }
            TExprKind::Binary(BinOp::And | BinOp::Or, a, b) => {
                if self.expr(*a, k) {
                    return true;
                }
                let mut kb = k.clone();
                let b_ends = self.expr(*b, &mut kb);
                if let Some(j) = join(Some(k.clone()), (!b_ends).then_some(kb)) {
                    *k = j;
                }
                false
            }
            _ => {
                for c in self.p.children(e) {
                    if self.expr(c, k) {
                        return true;
                    }
                }
                if let Some(body) = self.p.in_place_fn(e) {
                    self.block(body, Know::default());
                }
                let eff = self.an.node(self.p, e);
                kill(k, &eff);
                false
            }
        }
    }

    /// `if guard.watch == .Patrol`: what each branch knows.
    fn narrow(&self, cond: TExprId, k: &Know) -> (Know, Know) {
        let (mut yes, mut no) = (k.clone(), k.clone());
        if let TExprKind::Not(c) = self.p.expr(cond).kind {
            let (yes, no) = self.narrow(c, k);
            return (no, yes);
        }
        // `tool == .Put(which)` that fails may still be a `Put`.
        let mut whole = true;
        let asked = match self.p.expr(cond).kind {
            TExprKind::IsCase(place, case, ref values) => {
                whole = values.is_empty();
                Some((BinOp::Eq, place, case))
            }
            TExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b) => {
                match (&self.p.expr(a).kind, &self.p.expr(b).kind) {
                    (_, TExprKind::NewCase(_, ci, _)) => Some((op, a, *ci)),
                    (TExprKind::NewCase(_, ci, _), _) => Some((op, b, *ci)),
                    _ => None,
                }
            }
            _ => None,
        };
        if let Some((op, place, case)) = asked
            && let Some(eid) = self.machine(self.p.expr(place).ty)
            && let Some(path) = self.path_of(place)
            && case < 64
        {
            let now = k.get(&path).map_or(self.all(eid), |f| f.cases);
            let is = Fact {
                eid,
                cases: now & (1u64 << case),
            };
            let isnt = Fact {
                eid,
                cases: if whole { now & !(1u64 << case) } else { now },
            };
            let (t, f) = if op == BinOp::Eq {
                (is, isnt)
            } else {
                (isnt, is)
            };
            yes.insert(path.clone(), t);
            no.insert(path, f);
        }
        (yes, no)
    }

    /// `Builtin::Go`: proven where every case the place may hold goes to
    /// every case it may be given; an error where none does.
    fn go(&mut self, e: TExprId, args: &[TExprId], k: &Know) {
        let TExprKind::Number(n) = self.p.expr(args[0]).kind else {
            return;
        };
        let eid = n as EnumId;
        let def = &self.p.enums[eid as usize];
        if def.cases.len() > 64 {
            return;
        }
        // Where nothing is known of the place, it may hold any case.
        let known = match &self.p.expr(args[1]).kind {
            TExprKind::Match { scrutinee, .. } => self
                .path_of(*scrutinee)
                .and_then(|p| k.get(&p))
                .map(|f| f.cases),
            _ => None,
        };
        let from = Some(known.unwrap_or_else(|| self.all(eid)));
        let to = match &self.p.expr(args[2]).kind {
            TExprKind::Number(c) => Some(1u64 << (*c as u32 - 1)),
            TExprKind::Match { scrutinee, .. } => self.cases_of(*scrutinee, k),
            _ => None,
        };
        let (Some(from), Some(to)) = (from, to) else {
            return;
        };
        if from == 0 || to == 0 {
            return;
        }
        let cases = |m: u64| (0..def.cases.len() as u32).filter(move |c| m & (1u64 << c) != 0);
        let mut any_ok = false;
        let mut all_ok = true;
        for f in cases(from) {
            for t in cases(to) {
                if def.goes(f, t) {
                    any_ok = true;
                } else {
                    all_ok = false;
                }
            }
        }
        if all_ok {
            self.proven.insert(e);
        } else if !any_ok && self.failed.insert(e) {
            let names = |m: u64| {
                let v: Vec<&str> = cases(m)
                    .map(|c| def.cases[c as usize].name.as_str())
                    .collect();
                v.join(" or ")
            };
            let place = match &self.p.expr(args[3]).kind {
                TExprKind::String(s) => s.clone(),
                _ => String::new(),
            };
            let span = self.p.expr(e).span;
            if known.is_none() {
                let msg = format!(
                    "`{place}` can't go to {}: no case of `{}` goes there",
                    names(to),
                    def.name
                );
                let help = "a place may start in any case, but goes only where a case's `->` says: name it after each case that may go there";
                self.diags.push(Diagnostic::new(span, msg).help(help));
                return;
            }
            let first = cases(from).next().unwrap();
            let goes = def.goes_text(first);
            let clause = if cases(from).count() == 1 {
                let name = &def.cases[first as usize].name;
                if def.cases[first as usize].goes.is_empty() {
                    format!("{name} is an end: it goes nowhere")
                } else {
                    format!("{name} goes to {goes}")
                }
            } else {
                "neither goes there".to_string()
            };
            let msg = format!(
                "`{place}` can't go from {} to {}: {clause}",
                names(from),
                names(to)
            );
            let from_case = &def.cases[first as usize];
            let help = if from_case.goes.is_empty() {
                format!(
                    "if it may, give it a way in `enum {}`: `{} -> {}`",
                    def.name,
                    from_case.name,
                    cases(to)
                        .map(|c| def.cases[c as usize].name.as_str())
                        .collect::<Vec<_>>()
                        .join(" | ")
                )
            } else {
                format!(
                    "if it may, name it after `{} ->` in `enum {}`",
                    from_case.name, def.name
                )
            };
            self.diags.push(Diagnostic::new(span, msg).help(help));
        }
    }
}

/// What two ways into the same line both know: a place known on one way
/// only is not known.
fn join(a: Option<Know>, b: Option<Know>) -> Option<Know> {
    match (a, b) {
        (None, x) | (x, None) => x,
        (Some(a), Some(b)) => Some(
            a.into_iter()
                .filter_map(|(p, f)| {
                    let g = b.get(&p)?;
                    Some((
                        p,
                        Fact {
                            eid: f.eid,
                            cases: f.cases | g.cases,
                        },
                    ))
                })
                .collect(),
        ),
    }
}

/// Forgets what code with these effects may change.
fn kill(k: &mut Know, eff: &Effects) {
    if eff.all || eff.yields {
        k.clear();
        return;
    }
    k.retain(|path, _| {
        !eff.sets_local(path.base) && !path.steps.iter().any(|(s, f)| eff.sets_field(*s, *f))
    });
}

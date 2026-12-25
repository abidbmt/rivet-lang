//! Whether a row or block that stays while what it shows is the same holds
//! on to the very struct, list or map it was made from.
//!
//! `things = [Thing(name: "Hat")]` once more puts an equal `Hat` in the
//! list. A row that reads its name may stay. One whose button does
//! `thing.count += 1`, or `things.retain(|one| one != thing)`, would go on
//! changing the `Hat` that is gone, so it stays only while its item is the
//! very same too.

use crate::fast::{HashMap, HashSet};
use std::cell::RefCell;

use super::{Through, closure_body, parts, stmt_block};
use crate::effects::stmt_roots;
use crate::typed::*;
use crate::types::{Ty, TypeId};

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum Hold {
    /// Only what it held as it was read.
    Nothing,
    /// The very struct, list or map a name gives: read, and what is in it
    /// from there.
    Itself,
    /// One inside it, read as the row or block was made: nothing compares
    /// whether that is still the one inside.
    Inside,
}

/// What each block that follows something holds on to of what its head
/// names: a `for`'s item, or the names of an `if let` or `match`.
pub fn holds(p: &Program, found: &Through) -> HashMap<TExprId, Hold> {
    let known = Known {
        p,
        follow: found.remakes.iter().map(|(e, _)| *e).collect(),
        params: RefCell::new(HashMap::default()),
    };
    let mut out = HashMap::default();
    for (e, _) in &found.remakes {
        let TExprKind::Remake { body, .. } = p.expr(*e).kind else {
            continue;
        };
        let Some(b) = closure_body(p, body) else {
            continue;
        };
        let names = match b.stmts.as_slice() {
            [TStmt::Each { var, .. }] => var.iter().copied().collect(),
            _ => parts::names_read(p, *e),
        };
        let hold = known.of(b, &names);
        out.insert(*e, hold);
    }
    out
}

/// Whether two that hold the same can be told apart: a struct, list or map
/// can, by `==` and by a change to one of them.
fn told_apart(p: &Program, ty: TypeId) -> bool {
    match p.types.get(p.types.strip_optional(ty)) {
        Ty::Struct(s, _) => !p.structs[*s as usize].value,
        Ty::OwnEnum(e, _) => p.enums[*e as usize]
            .cases
            .iter()
            .any(|c| !c.fields.is_empty()),
        Ty::Bool
        | Ty::Int
        | Ty::Number
        | Ty::Moment
        | Ty::String
        | Ty::Rich
        | Ty::Nil
        | Ty::Class(_)
        | Ty::Tag(_)
        | Ty::Kids(_)
        | Ty::Data(..)
        | Ty::Enum(_)
        | Ty::Entity(_)
        | Ty::Unit
        | Ty::Never => false,
        _ => true,
    }
}

struct Known<'a> {
    p: &'a Program,
    /// The blocks that follow something: their heads are read again.
    follow: HashSet<TExprId>,
    /// What each function holds on to of each value it is given.
    params: RefCell<HashMap<(FnId, usize), Hold>>,
}

impl Known<'_> {
    fn of(&self, b: &Block, names: &[LocalId]) -> Hold {
        let mut declared: HashSet<LocalId> = names.iter().copied().collect();
        crate::share::declared_in_block(self.p, b, &mut declared);
        let mut w = Walk {
            known: self,
            named: HashMap::default(),
            declared,
            later: false,
            again: false,
            hold: Hold::Nothing,
        };
        for &l in names {
            w.name(l, Some(Hold::Itself));
        }
        // A name set at the end of a loop is read at its start.
        loop {
            let before = (w.named.clone(), w.hold);
            w.block(b);
            if before == (w.named.clone(), w.hold) {
                return w.hold;
            }
        }
    }

    fn param(&self, g: FnId, i: usize) -> Hold {
        let f = &self.p.fns[g as usize];
        // What a remote is given is sent: the other side has its own.
        if f.remote != Remote::No {
            return Hold::Nothing;
        }
        let Some(&l) = f.params.get(i).filter(|_| !f.event && !f.many) else {
            return Hold::Itself;
        };
        if let Some(&hold) = self.params.borrow().get(&(g, i)) {
            return hold;
        }
        // Of one that calls itself, the most.
        self.params.borrow_mut().insert((g, i), Hold::Inside);
        let hold = self.of(&f.body, &[l]);
        self.params.borrow_mut().insert((g, i), hold);
        hold
    }
}

struct Walk<'a> {
    known: &'a Known<'a>,
    /// The names that have it, or one inside it.
    named: HashMap<LocalId, Hold>,
    declared: HashSet<LocalId>,
    /// In what runs later, which reads what is inside it then.
    later: bool,
    /// Before the head of a block that follows what it reads: that is read
    /// then too.
    again: bool,
    hold: Hold,
}

type Has = Option<Hold>;

impl Walk<'_> {
    fn name(&mut self, l: LocalId, has: Has) {
        if let Some(has) = has
            && told_apart(self.known.p, self.known.p.locals[l as usize].ty)
        {
            let was = self.named.entry(l).or_insert(has);
            *was = has.max(*was);
        }
    }

    fn keep(&mut self, has: Has) {
        self.hold = has.map_or(self.hold, |has| has.max(self.hold));
    }

    fn inside(&self, has: Has) -> Has {
        has.map(|has| if self.later { has } else { Hold::Inside })
    }

    /// Whether a value is the very one, or one inside it, or holds it.
    fn value(&mut self, e: TExprId) -> Has {
        let has = self.read(e);
        has.filter(|_| told_apart(self.known.p, self.known.p.expr(e).ty))
    }

    /// What a block's head gives the names in it: the value, or one in it.
    fn head(&mut self, e: TExprId, inside: bool) -> Has {
        let again = std::mem::take(&mut self.again);
        let was = self.later;
        self.later |= again;
        let mut has = self.value(e);
        if inside {
            has = self.inside(has);
        }
        self.later = was;
        has
    }

    fn most(&mut self, list: &[TExprId]) -> Has {
        list.iter().filter_map(|&e| self.value(e)).max()
    }

    fn keep_all(&mut self, list: &[TExprId]) {
        for &e in list {
            let has = self.value(e);
            self.keep(has);
        }
    }

    fn read(&mut self, e: TExprId) -> Has {
        let p = self.known.p;
        match &p.expr(e).kind {
            TExprKind::Local(l) => self.named.get(l).copied(),
            TExprKind::Field(o, _) => {
                let has = self.value(*o);
                self.inside(has)
            }
            TExprKind::Index(o, i) | TExprKind::ListIndex(o, i) => {
                let has = self.value(*o);
                let by = self.value(*i);
                self.keep(by);
                self.inside(has)
            }
            TExprKind::Coalesce(..)
            | TExprKind::OrElse(..)
            | TExprKind::MakeOk(_)
            | TExprKind::MakeErr(_)
            | TExprKind::Try(_)
            | TExprKind::TryCall(_)
            | TExprKind::Catch(_)
            | TExprKind::Await(_)
            | TExprKind::Tuple(_)
            | TExprKind::TupleGet(..)
            | TExprKind::NewStruct(..)
            | TExprKind::NewCase(..)
            | TExprKind::NewList(_)
            | TExprKind::NewMap(_)
            | TExprKind::NewSet(_)
            | TExprKind::Again(_) => self.most(&p.children(e)),
            // As what a function value ends with: whoever calls it has it.
            TExprKind::Return(_) => {
                let has = self.most(&p.children(e));
                self.keep(has.filter(|_| self.later).map(|_| Hold::Inside));
                has
            }
            // What only looks: a length, a text, a test of its case.
            TExprKind::ListLen(_)
            | TExprKind::MapLen(_)
            | TExprKind::MapEmpty(..)
            | TExprKind::Join(..)
            | TExprKind::Interp(_)
            | TExprKind::IsCase(..)
            | TExprKind::Not(_)
            | TExprKind::NewInstance(..)
            | TExprKind::FireAll(..) => {
                self.most(&p.children(e));
                None
            }
            TExprKind::Binary(op, a, b) => {
                let all = [*a, *b].map(|e| self.value(e));
                let nil = [*a, *b].iter().any(|&e| p.expr(e).kind == TExprKind::Nil);
                if matches!(op, BinOp::Eq | BinOp::Ne) && !nil {
                    all.into_iter().for_each(|has| self.keep(has));
                }
                None
            }
            TExprKind::Contains(list, x) => {
                self.value(*list);
                self.keep_all(&[*x]);
                None
            }
            TExprKind::ListFn(_, list, f) => {
                let has = self.value(*list);
                let has = self.inside(has);
                let gives = self.given(*f, has);
                has.max(gives)
            }
            TExprKind::Retain(list, f) | TExprKind::Sort(list, f) => {
                let has = self.value(*list);
                self.keep(has);
                let has = self.inside(has);
                self.given(*f, has);
                None
            }
            TExprKind::Builtin(_, args) => {
                let has = self.most(args);
                self.inside(has)
            }
            TExprKind::Call(f, args) => {
                let TExprKind::Fn(g) = p.expr(*f).kind else {
                    self.value(*f);
                    self.keep_all(args);
                    return None;
                };
                let mut most = None;
                for (i, &a) in args.iter().enumerate() {
                    let has = self.value(a);
                    match self.known.param(g, i) {
                        _ if has.is_none() => {}
                        Hold::Nothing => {}
                        Hold::Itself => self.keep(has),
                        Hold::Inside => {
                            let has = self.inside(has);
                            self.keep(has);
                        }
                    }
                    most = most.max(has);
                }
                self.inside(most)
            }
            TExprKind::Closure { body, .. } => {
                // It may be called at any time, and gives then what it reads.
                let was = std::mem::replace(&mut self.later, true);
                if self.block(body).is_some() {
                    self.keep(Some(Hold::Inside));
                }
                self.later = was;
                None
            }
            TExprKind::Remake { owner, body, .. } => {
                self.value(*owner);
                if let Some(b) = closure_body(p, *body) {
                    self.again = self.known.follow.contains(&e);
                    self.block(b);
                }
                None
            }
            TExprKind::If {
                cond,
                bind,
                then,
                els,
            } => {
                let has = self.head(*cond, false);
                if let Some(l) = bind {
                    self.name(*l, has);
                }
                let gives = self.block(then);
                gives.max(els.as_ref().and_then(|b| self.block(b)))
            }
            TExprKind::Match { scrutinee, arms } => {
                let has = self.head(*scrutinee, true);
                let mut gives = None;
                for a in arms {
                    for pat in &a.pats {
                        match pat {
                            Pattern::Case(_, names) => {
                                for &l in names.iter().flatten() {
                                    self.name(l, has);
                                }
                            }
                            Pattern::Value(v) => self.keep_all(&[*v]),
                            Pattern::Any => {}
                        }
                    }
                    if let Some(g) = a.guard {
                        self.value(g);
                    }
                    gives = gives.max(self.block(&a.body));
                }
                gives
            }
            _ => {
                self.keep_all(&p.children(e));
                for b in p.inner_blocks(e) {
                    self.block(b);
                }
                None
            }
        }
    }

    /// A function value that a list's own function runs on each of its items.
    fn given(&mut self, f: TExprId, item: Has) -> Has {
        let p = self.known.p;
        match &p.expr(f).kind {
            TExprKind::Closure { params, body } => {
                for &l in params {
                    self.name(l, item);
                }
                self.block(body)
            }
            TExprKind::Fn(g) => {
                let hold = self.known.param(*g, 0);
                self.keep(item.filter(|_| hold != Hold::Nothing));
                item
            }
            _ => {
                self.value(f);
                self.keep(item);
                None
            }
        }
    }

    /// The lines of a block, and what its last gives.
    fn block(&mut self, b: &Block) -> Has {
        for s in &b.stmts {
            self.stmt(s);
        }
        b.tail.and_then(|e| self.value(e))
    }

    fn stmt(&mut self, s: &TStmt) {
        let p = self.known.p;
        match s {
            TStmt::Let { local, value, .. } => {
                let has = self.value(*value);
                self.name(*local, has);
            }
            TStmt::Expr { expr, .. } => {
                self.value(*expr);
            }
            TStmt::Assign { place, value, .. } => {
                let has = self.value(*value);
                match place {
                    Place::Local(l) if self.declared.contains(l) => self.name(*l, has),
                    Place::Local(_) => self.keep(has),
                    Place::Field(o, _) => {
                        self.keep_all(&[*o]);
                        self.keep(has);
                    }
                    Place::Index(o, i) | Place::ListIndex(o, i) => {
                        self.keep_all(&[*o, *i]);
                        self.keep(has);
                    }
                }
            }
            TStmt::Each {
                key,
                var,
                list,
                body,
                ..
            } => {
                let has = self.head(*list, true);
                for &l in key.iter().chain(var) {
                    self.name(l, has);
                }
                self.block(body);
            }
            TStmt::Fn { f, .. } => {
                let was = std::mem::replace(&mut self.later, true);
                if self.block(&p.fns[*f as usize].body).is_some() {
                    self.keep(Some(Hold::Inside));
                }
                self.later = was;
            }
            _ => {
                for e in stmt_roots(s) {
                    self.value(e);
                }
                let later = super::lets::runs_later(s);
                let was = self.later;
                self.later |= later;
                if let Some(b) = stmt_block(s) {
                    self.block(b);
                }
                self.later = was;
            }
        }
    }
}

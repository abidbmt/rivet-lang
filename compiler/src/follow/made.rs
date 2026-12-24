//! Which lists, maps and sets a name, a field or a value may be: each is
//! known by the expression that made it, and goes where the code gives it,
//! into names, fields, parameters and results. Two names with one of them in
//! common may be two names for one list.

use std::collections::{BTreeSet, HashMap};

use super::changed;
use crate::typed::{Block, FnId, ListFn, LocalId, Pattern, Place, Program};
use crate::typed::{StructId, TExprId, TExprKind, TStmt};
use crate::types::{Ty, TypeId};

#[derive(Clone, PartialEq, Eq, Hash)]
enum Node {
    Local(LocalId),
    Field(StructId, String),
    /// What a function gives.
    Gives(FnId),
    /// What function values are given and give, and what enums' cases hold.
    Loose,
    /// The list or map a change is made in.
    Changed(TExprId),
}

#[derive(Default)]
pub struct Made {
    nodes: HashMap<Node, usize>,
    /// The expressions that made what each may be.
    may: Vec<BTreeSet<TExprId>>,
    /// Where what each may be goes.
    to: Vec<Vec<usize>>,
    tabled: HashMap<TypeId, bool>,
}

impl Made {
    pub fn new(p: &Program) -> Made {
        let mut m = Made::default();
        for (s, def) in p.structs.iter().enumerate() {
            for (name, _, default) in &def.fields {
                if let Some(d) = default {
                    let to = m.node(Node::Field(s as StructId, name.clone()));
                    m.goes(p, *d, to);
                    m.expr(p, *d, None);
                }
            }
        }
        for (f, func) in p.fns.iter().enumerate() {
            let gives = m.node(Node::Gives(f as FnId));
            m.block(p, &func.body, Some(gives));
            if let Some(t) = func.body.tail {
                m.goes(p, t, gives);
            }
        }
        m.block(p, &p.body, None);
        let mut todo: Vec<usize> = (0..m.may.len()).collect();
        while let Some(n) = todo.pop() {
            for t in m.to[n].clone() {
                if t == n {
                    continue;
                }
                let new: Vec<TExprId> = m.may[n].difference(&m.may[t]).copied().collect();
                if !new.is_empty() {
                    m.may[t].extend(new);
                    todo.push(t);
                }
            }
        }
        m
    }

    pub fn local(&self, l: LocalId) -> impl Iterator<Item = TExprId> + '_ {
        self.of(Node::Local(l))
    }

    pub fn field(&self, s: StructId, f: &str) -> impl Iterator<Item = TExprId> + '_ {
        self.of(Node::Field(s, f.to_string()))
    }

    /// What a change in `target`, the list or map written before it, changes.
    pub fn changed(&self, target: TExprId) -> impl Iterator<Item = TExprId> + '_ {
        self.of(Node::Changed(target))
    }

    fn of(&self, n: Node) -> impl Iterator<Item = TExprId> + '_ {
        let n = self.nodes.get(&n);
        n.into_iter().flat_map(|&n| self.may[n].iter().copied())
    }

    fn node(&mut self, n: Node) -> usize {
        let next = self.may.len();
        let at = *self.nodes.entry(n).or_insert(next);
        if at == next {
            self.may.push(BTreeSet::new());
            self.to.push(Vec::new());
        }
        at
    }

    /// Whether a value of this type is a list, map or set, or may hold one
    /// with no struct between: a struct's are its fields'.
    fn tabled(&mut self, p: &Program, ty: TypeId) -> bool {
        if let Some(&t) = self.tabled.get(&ty) {
            return t;
        }
        let out = match p.types.get(ty) {
            Ty::List(_) | Ty::Map(..) | Ty::Set(_) => true,
            Ty::Optional(t) => self.tabled(p, *t),
            Ty::Tuple(items) => items.clone().iter().any(|&t| self.tabled(p, t)),
            _ => false,
        };
        self.tabled.insert(ty, out);
        out
    }

    /// Whether a list's items, or a map's values, are lists or maps.
    fn nested(&mut self, p: &Program, ty: TypeId) -> bool {
        match p.types.get(ty) {
            Ty::List(t) | Ty::Set(t) | Ty::Map(_, t) => self.tabled(p, *t),
            Ty::Optional(t) => self.nested(p, *t),
            _ => true,
        }
    }

    fn local_goes(&mut self, l: LocalId, to: usize) {
        let from = self.node(Node::Local(l));
        self.to[from].push(to);
    }

    /// What `e` gives may be what `to` is.
    fn goes(&mut self, p: &Program, e: TExprId, to: usize) {
        let x = p.expr(e);
        if !self.tabled(p, x.ty) {
            return;
        }
        match &x.kind {
            TExprKind::Local(l) => self.local_goes(*l, to),
            TExprKind::Field(o, f) => {
                if let Ty::Struct(s, _) | Ty::Entity(s) = p.types.get(p.expr(*o).ty) {
                    let from = self.node(Node::Field(*s, f.clone()));
                    self.to[from].push(to);
                } else {
                    self.may[to].insert(e);
                }
            }
            // A list in a list counts as the list that holds it.
            TExprKind::Index(o, _)
            | TExprKind::ListIndex(o, _)
            | TExprKind::ListRemove(o, _)
            | TExprKind::ListFn(ListFn::Find | ListFn::Last | ListFn::Least, o, _)
            | TExprKind::Pop(o)
            | TExprKind::TupleGet(o, _)
            | TExprKind::Await(o) => self.goes(p, *o, to),
            TExprKind::Coalesce(a, b) => {
                self.goes(p, *a, to);
                self.goes(p, *b, to);
            }
            TExprKind::Call(f, _) => {
                let from = match p.expr(*f).kind {
                    TExprKind::Fn(g) => self.node(Node::Gives(g)),
                    _ => self.node(Node::Loose),
                };
                self.to[from].push(to);
            }
            TExprKind::If { .. } | TExprKind::Match { .. } => {
                for b in p.inner_blocks(e) {
                    if let Some(t) = b.tail {
                        self.goes(p, t, to);
                    }
                }
            }
            TExprKind::Nil => {}
            TExprKind::ListFn(ListFn::Map, _, f) => {
                self.may[to].insert(e);
                if let TExprKind::Closure { body, .. } = &p.expr(*f).kind
                    && let Some(t) = body.tail
                {
                    self.goes(p, t, to);
                }
            }
            _ => {
                self.may[to].insert(e);
                if self.nested(p, x.ty) {
                    for c in p.children(e) {
                        self.goes(p, c, to);
                    }
                }
            }
        }
    }

    /// The names and fields a value put into the list or map `e` goes to.
    fn holders(&mut self, p: &Program, e: TExprId, out: &mut Vec<usize>) {
        match &p.expr(e).kind {
            TExprKind::Local(l) => out.push(self.node(Node::Local(*l))),
            TExprKind::Field(o, f) => {
                if let Ty::Struct(s, _) | Ty::Entity(s) = p.types.get(p.expr(*o).ty) {
                    out.push(self.node(Node::Field(*s, f.clone())));
                }
            }
            TExprKind::Index(o, _) | TExprKind::ListIndex(o, _) => self.holders(p, *o, out),
            _ => {}
        }
    }

    fn put(&mut self, p: &Program, value: TExprId, into: TExprId) {
        if self.tabled(p, p.expr(value).ty) {
            let mut to = Vec::new();
            self.holders(p, into, &mut to);
            for t in to {
                self.goes(p, value, t);
            }
        }
    }

    fn change(&mut self, p: &Program, target: TExprId) {
        let at = self.node(Node::Changed(target));
        self.goes(p, target, at);
    }

    /// What only function values and enums' cases give a name.
    fn loose(&mut self, p: &Program, l: LocalId) {
        if self.tabled(p, p.locals[l as usize].ty) {
            let (from, to) = (self.node(Node::Loose), self.node(Node::Local(l)));
            self.to[from].push(to);
        }
    }

    fn block(&mut self, p: &Program, b: &Block, gives: Option<usize>) {
        for s in &b.stmts {
            for e in crate::effects::stmt_roots(s) {
                self.expr(p, e, gives);
            }
            match s {
                TStmt::Let { local, value, .. } => {
                    let to = self.node(Node::Local(*local));
                    self.goes(p, *value, to);
                }
                TStmt::Assign { place, value, .. } => match place {
                    Place::Local(l) => {
                        let to = self.node(Node::Local(*l));
                        self.goes(p, *value, to);
                    }
                    Place::Field(o, f) => {
                        if let Ty::Struct(s, _) | Ty::Entity(s) = p.types.get(p.expr(*o).ty) {
                            let to = self.node(Node::Field(*s, f.clone()));
                            self.goes(p, *value, to);
                        }
                    }
                    Place::Index(o, _) | Place::ListIndex(o, _) => {
                        self.put(p, *value, *o);
                        self.change(p, *o);
                    }
                },
                TStmt::Each {
                    var, list, body, ..
                } => {
                    if let Some(v) = var
                        && self.tabled(p, p.locals[*v as usize].ty)
                    {
                        let to = self.node(Node::Local(*v));
                        self.goes(p, *list, to);
                    }
                    self.block(p, body, gives);
                }
                TStmt::While { body, .. } | TStmt::Range { body, .. } => self.block(p, body, gives),
                TStmt::On { params, body, .. } => {
                    for &l in params {
                        self.loose(p, l);
                    }
                    self.block(p, body, None);
                }
                TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } => self.block(p, body, None),
                TStmt::Expr { .. } | TStmt::Fn { .. } => {}
            }
        }
        if let Some(t) = b.tail {
            self.expr(p, t, gives);
        }
    }

    fn expr(&mut self, p: &Program, e: TExprId, gives: Option<usize>) {
        if let Some((_, target)) = changed(p, e) {
            self.change(p, target);
        }
        let mut skip = None;
        match &p.expr(e).kind {
            TExprKind::Return(Some(v)) => {
                if let Some(to) = gives {
                    self.goes(p, *v, to);
                }
            }
            TExprKind::Push(l, v) | TExprKind::SetAdd(l, v) => self.put(p, *v, *l),
            TExprKind::NewStruct(s, fields) => {
                for (f, v) in fields {
                    let to = self.node(Node::Field(*s, f.clone()));
                    self.goes(p, *v, to);
                }
            }
            TExprKind::NewCase(_, _, items) => {
                let to = self.node(Node::Loose);
                for &v in items {
                    self.goes(p, v, to);
                }
            }
            TExprKind::Call(f, args) => match p.expr(*f).kind {
                TExprKind::Fn(g) => {
                    skip = Some(*f);
                    for (&l, &a) in p.fns[g as usize].params.iter().zip(args) {
                        let to = self.node(Node::Local(l));
                        self.goes(p, a, to);
                    }
                }
                _ => {
                    let to = self.node(Node::Loose);
                    for &a in args {
                        self.goes(p, a, to);
                    }
                }
            },
            // A named function given as a value.
            TExprKind::Fn(g) => {
                for &l in &p.fns[*g as usize].params {
                    self.loose(p, l);
                }
                let (from, to) = (self.node(Node::Gives(*g)), self.node(Node::Loose));
                self.to[from].push(to);
            }
            TExprKind::ListFn(_, l, f) => {
                if let TExprKind::Closure { params, .. } = &p.expr(*f).kind
                    && let Some(&x) = params.first()
                    && self.tabled(p, p.locals[x as usize].ty)
                {
                    let to = self.node(Node::Local(x));
                    self.goes(p, *l, to);
                }
            }
            TExprKind::Closure { params, body } => {
                for &l in params {
                    self.loose(p, l);
                }
                let to = self.node(Node::Loose);
                self.block(p, body, Some(to));
                if let Some(t) = body.tail {
                    self.goes(p, t, to);
                }
                return;
            }
            TExprKind::If {
                cond,
                bind: Some(l),
                ..
            } => {
                let to = self.node(Node::Local(*l));
                self.goes(p, *cond, to);
            }
            TExprKind::Match { arms, .. } => {
                for a in arms {
                    for pat in &a.pats {
                        if let Pattern::Case(_, names) = pat {
                            for &l in names.iter().flatten() {
                                self.loose(p, l);
                            }
                        }
                    }
                    if let Some(g) = a.guard {
                        self.expr(p, g, gives);
                    }
                }
            }
            _ => {}
        }
        for c in p.children(e) {
            if Some(c) != skip {
                self.expr(p, c, gives);
            }
        }
        for b in p.inner_blocks(e) {
            self.block(p, b, gives);
        }
    }
}

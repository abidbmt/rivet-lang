//! What the lines of a block of a screen read as they run, besides what
//! follows by itself: a property's value, what a function that follows it is
//! given, and the head of a block in it.
//!
//! `if picked.len() > 0 { TextLabel(Text: "{picked.len()}") }` need not be
//! made again when `picked` changes, since its label is set by itself.
//! `label.Text = "{picked.len()}"` in it is a line like any other: only
//! making the block again runs it again.

use std::collections::{BTreeSet, HashMap, HashSet};

use super::lets::runs_later;
use super::{Sent, Through, closure_body, each_keys, making, parts, read_keys, stmt_blocks};
use crate::typed::*;

type Keys = BTreeSet<ShowKey>;

/// What the own lines of each block that follows something read: a `for`'s
/// row but through its item, and the parts of an `if` or `match` but through
/// the names its head gives, where those are compared by what they hold.
pub fn own_lines(
    p: &Program,
    mk: &Sent,
    holds: &HashMap<LocalId, Keys>,
    found: &Through,
) -> HashMap<TExprId, Keys> {
    if found.remakes.is_empty() {
        return HashMap::new();
    }
    let all = Sent {
        keys: mk
            .keys
            .iter()
            .chain(holds.values().flatten())
            .cloned()
            .collect(),
        others: HashSet::new(),
        lets: mk.lets.clone(),
    };
    let plain = Plain::new(p, &all, found);
    let of = |e: &TExprId| (*e, plain.of(*e, parts::compared(p, *e)));
    found.remakes.iter().map(|(e, _)| of(e)).collect()
}

/// What some lines read: of what is not theirs, and through each parameter
/// of the function they are in.
#[derive(Default, Clone, PartialEq)]
struct Own {
    keys: Keys,
    through: HashMap<LocalId, Keys>,
}

/// The names whose reads are told apart, each with the parameter it comes
/// from, or none for a compared one: `for item in haul.items` reads through
/// `haul`.
type Roots = HashMap<LocalId, Option<LocalId>>;

struct Plain<'a> {
    p: &'a Program,
    mk: &'a Sent,
    /// The values of properties that follow.
    props: HashSet<TExprId>,
    /// The values given to a parameter that a screen follows.
    given: HashSet<TExprId>,
    /// Each `let` worked out again where a screen reads it, with its value.
    again: &'a HashMap<LocalId, TExprId>,
    lazy: HashSet<LocalId>,
    /// The blocks that follow something, with what.
    blocks: HashMap<TExprId, &'a Keys>,
    /// The function values that only run later, in a handler.
    later: HashSet<TExprId>,
    /// What each function's own lines read, through what it calls; of those
    /// a block reaches.
    by_fn: HashMap<FnId, Own>,
}

impl<'a> Plain<'a> {
    fn new(p: &'a Program, mk: &'a Sent, found: &'a Through) -> Plain<'a> {
        let props = found.props.iter().filter_map(|(e, j, _)| {
            let TExprKind::NewInstance(_, list) = &p.expr(*e).kind else {
                return None;
            };
            Some(list[*j].1)
        });
        let mut plain = Plain {
            p,
            mk,
            props: props.collect(),
            given: found.given.iter().map(|(a, _)| *a).collect(),
            again: &found.again,
            lazy: found.lazy.values().flatten().copied().collect(),
            blocks: found.remakes.iter().map(|(e, k)| (*e, k)).collect(),
            later: making::later(p),
            by_fn: HashMap::new(),
        };
        let mut todo: Vec<FnId> = Vec::new();
        let note = |x: TExprId, todo: &mut Vec<FnId>| {
            if let TExprKind::Fn(g) = p.expr(x).kind {
                todo.push(g);
            }
        };
        for (e, _) in &found.remakes {
            p.each_expr(*e, &mut |x| note(x, &mut todo));
        }
        while let Some(f) = todo.pop() {
            if plain.by_fn.insert(f, Own::default()).is_none() {
                p.each_expr_in_block(&p.fns[f as usize].body, &mut |x| note(x, &mut todo));
            }
        }
        let mut fns: Vec<FnId> = plain.by_fn.keys().copied().collect();
        fns.sort();
        loop {
            let mut more = false;
            for &f in &fns {
                let func = &p.fns[f as usize];
                let mut roots: Roots = func.params.iter().map(|&l| (l, Some(l))).collect();
                let mut out = Own::default();
                plain.block(&func.body, &mut roots, &mut out);
                if out != plain.by_fn[&f] {
                    plain.by_fn.insert(f, out);
                    more = true;
                }
            }
            if !more {
                return plain;
            }
        }
    }

    /// What the lines of this block read, but through these names.
    fn of(&self, e: TExprId, compared: Vec<LocalId>) -> Keys {
        let mut out = Own::default();
        if let TExprKind::Remake { body, .. } = &self.p.expr(e).kind
            && let Some(b) = closure_body(self.p, *body)
        {
            let mut roots = compared.into_iter().map(|l| (l, None)).collect();
            self.parts(b, &mut roots, &mut out);
        }
        out.keys
    }

    /// A block's lines without its head, as `remake_heads` finds it.
    fn parts(&self, b: &Block, roots: &mut Roots, out: &mut Own) {
        match (b.stmts.as_slice(), b.tail) {
            ([TStmt::Each { var, body, .. } | TStmt::Range { var, body, .. }], None) => {
                // An entity is only which one it is: what is in it changes.
                let compared = var.iter().filter(|&&l| !parts::is_entity(self.p, l));
                roots.extend(compared.map(|&l| (l, None)));
                self.block(body, roots, out);
            }
            ([TStmt::Expr { expr, .. }], None) => self.branches(*expr, roots, out),
            _ => self.block(b, roots, out),
        }
    }

    fn branches(&self, e: TExprId, roots: &mut Roots, out: &mut Own) {
        match &self.p.expr(e).kind {
            TExprKind::If { then, els, .. } => {
                self.block(then, roots, out);
                let Some(b) = els else { return };
                for s in &b.stmts {
                    match s {
                        TStmt::Expr { expr, .. } => self.branches(*expr, roots, out),
                        _ => self.stmt(s, roots, out),
                    }
                }
                if let Some(t) = b.tail {
                    self.branches(t, roots, out);
                }
            }
            TExprKind::Match { arms, .. } => {
                for a in arms {
                    self.block(&a.body, roots, out);
                }
            }
            _ => self.expr(e, roots, out),
        }
    }

    /// The name a chain of fields and items starts at, when its reads are
    /// told apart.
    fn root(&self, mut e: TExprId, roots: &Roots) -> Option<Option<LocalId>> {
        loop {
            match &self.p.expr(e).kind {
                TExprKind::Local(l) => return roots.get(l).copied(),
                TExprKind::Field(o, _)
                | TExprKind::Index(o, _)
                | TExprKind::ListIndex(o, _)
                | TExprKind::ListLen(o) => e = *o,
                _ => return None,
            }
        }
    }

    /// What is read through a value goes where the value comes from.
    fn read(&self, from: Option<Option<LocalId>>, keys: Vec<ShowKey>, out: &mut Own) {
        match from {
            Some(None) => {}
            Some(Some(l)) if !keys.is_empty() => out.through.entry(l).or_default().extend(keys),
            _ => out.keys.extend(keys),
        }
    }

    /// What reading a name gives now that another run would give anew: that
    /// of a `let` worked out again, and what a function was given.
    fn name(&self, l: LocalId, roots: &mut Roots, out: &mut Own) {
        if let Some(&v) = self.again.get(&l) {
            self.expr(v, roots, out);
        } else if self.lazy.contains(&l) {
            out.keys.insert(ShowKey::Given(l));
        }
    }

    fn expr(&self, e: TExprId, roots: &mut Roots, out: &mut Own) {
        let p = self.p;
        if self.props.contains(&e) {
            return;
        }
        self.read(self.root(e, roots), read_keys(p, self.mk, e), out);
        match &p.expr(e).kind {
            TExprKind::Local(l) => self.name(*l, roots, out),
            // As a value it may be given anything.
            TExprKind::Fn(g) => {
                if let Some(theirs) = self.by_fn.get(g) {
                    let all = theirs.keys.iter().chain(theirs.through.values().flatten());
                    out.keys.extend(all.cloned());
                }
            }
            TExprKind::Closure { body, .. } if self.later.contains(&e) => {
                return self.kept(body, &[], roots, &mut HashSet::new(), out);
            }
            TExprKind::Remake { owner, body, .. } if let Some(keys) = self.blocks.get(&e) => {
                self.expr(*owner, roots, out);
                if let Some(b) = closure_body(p, *body) {
                    let mut own = Own::default();
                    self.parts(b, roots, &mut own);
                    out.keys.extend(own.keys.difference(keys).cloned());
                    for (l, own) in own.through {
                        self.read(Some(Some(l)), own.difference(keys).cloned().collect(), out);
                    }
                }
                return;
            }
            TExprKind::Call(f, args) if let TExprKind::Fn(g) = p.expr(*f).kind => {
                return self.call(g, args, roots, out);
            }
            _ => {}
        }
        for c in p.children(e) {
            self.expr(c, roots, out);
        }
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for a in arms {
                for pat in &a.pats {
                    if let Pattern::Value(v) = pat {
                        self.expr(*v, roots, out);
                    }
                }
                if let Some(g) = a.guard {
                    self.expr(g, roots, out);
                }
            }
        }
        for b in p.inner_blocks(e) {
            self.block(b, roots, out);
        }
    }

    fn call(&self, g: FnId, args: &[TExprId], roots: &mut Roots, out: &mut Own) {
        let none = Own::default();
        let theirs = self.by_fn.get(&g).unwrap_or(&none);
        out.keys.extend(theirs.keys.iter().cloned());
        let params = &self.p.fns[g as usize].params;
        for (i, &a) in args.iter().enumerate() {
            let param = params.get(i);
            let read = |l: &LocalId| theirs.keys.contains(&ShowKey::Given(*l));
            if self.given.contains(&a) && !param.is_none_or(read) {
                continue;
            }
            self.expr(a, roots, out);
            if let Some(keys) = param.and_then(|l| theirs.through.get(l)) {
                self.read(self.root(a, roots), keys.iter().cloned().collect(), out);
            }
        }
    }

    fn block(&self, b: &Block, roots: &mut Roots, out: &mut Own) {
        for s in &b.stmts {
            self.stmt(s, roots, out);
        }
        if let Some(e) = b.tail {
            self.expr(e, roots, out);
        }
    }

    fn stmt(&self, s: &TStmt, roots: &mut Roots, out: &mut Own) {
        if let TStmt::Let { local, value, .. } = s {
            if let Some(from) = self.root(*value, roots)
                && !self.p.locals[*local as usize].mutable
            {
                roots.insert(*local, from);
            }
            // Worked out where it is read.
            if self.again.contains_key(local) {
                return;
            }
        }
        for e in crate::effects::stmt_roots(s) {
            self.expr(e, roots, out);
        }
        if let TStmt::Each { list, var, .. } = s {
            let from = self.root(*list, roots);
            self.read(from, each_keys(self.p, self.mk, *list), out);
            if let (Some(from), Some(v)) = (from, var) {
                roots.insert(*v, from);
            }
        }
        for inner in stmt_blocks(s) {
            match runs_later(s) && !matches!(s, TStmt::Client { .. } | TStmt::Defer { .. }) {
                true => self.kept(inner, &[], roots, &mut HashSet::new(), out),
                false => self.block(inner, roots, out),
            }
        }
    }

    /// What runs later reads then, but for the names around it, which keep
    /// what they were as the block was made.
    fn kept(
        &self,
        b: &Block,
        params: &[LocalId],
        roots: &mut Roots,
        seen: &mut HashSet<FnId>,
        out: &mut Own,
    ) {
        let p = self.p;
        let mut own: HashSet<LocalId> = params.iter().copied().collect();
        crate::share::declared_in_block(p, b, &mut own);
        let mut names: Vec<LocalId> = Vec::new();
        let mut fns: Vec<FnId> = Vec::new();
        p.each_expr_in_block(b, &mut |x| match p.expr(x).kind {
            TExprKind::Local(l) if !own.contains(&l) => names.push(l),
            TExprKind::Fn(g) => fns.push(g),
            _ => {}
        });
        for l in names {
            self.name(l, roots, out);
        }
        for g in fns {
            if seen.insert(g) {
                let f = &p.fns[g as usize];
                self.kept(&f.body, &f.params, roots, seen, out);
            }
        }
    }
}

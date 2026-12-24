//! What making a block's Instances changes: what its lines change as they
//! run, and not what a handler in it does later, `on button.Activated`, nor a
//! function that only such handlers call, `button("Sell", || sell(item))`.

use std::collections::{BTreeSet, HashSet};

use super::{Sent, Touch, place_keys, stmt_blocks, writes_here};
use crate::effects::{only_listens, stmt_roots};
use crate::roblox::api;
use crate::typed::*;

struct Making<'a> {
    p: &'a Program,
    mk: &'a Sent,
    /// The names of functions that are read while the block is made: each may
    /// be called then.
    read: HashSet<LocalId>,
    /// The named functions it calls, or gives to who may.
    calls: HashSet<FnId>,
    touch: Touch,
}

pub fn changes(p: &Program, mk: &Sent, b: &Block) -> BTreeSet<ShowKey> {
    let mut m = Making {
        p,
        mk,
        read: HashSet::new(),
        calls: HashSet::new(),
        touch: Touch::default(),
    };
    // Each round may find that a function given a name earlier is called.
    loop {
        let found = m.read.len() + m.calls.len();
        m.block(b);
        for f in m.calls.clone() {
            m.block(&p.fns[f as usize].body);
        }
        if m.read.len() + m.calls.len() == found {
            return m.touch.keys;
        }
    }
}

impl Making<'_> {
    fn block(&mut self, b: &Block) {
        for s in &b.stmts {
            for e in stmt_roots(s) {
                match s {
                    TStmt::Let { local, .. } => self.named(*local, e),
                    _ => self.expr(e),
                }
            }
            match s {
                TStmt::On { signal, .. } if self.later(*signal) => {}
                TStmt::Assign { place, .. } => {
                    self.touch.keys.extend(place_keys(self.p, self.mk, place).0);
                }
                _ => {
                    for inner in stmt_blocks(s) {
                        self.block(inner);
                    }
                }
            }
        }
        if let Some(e) = b.tail {
            self.expr(e);
        }
    }

    /// Whether a handler of this event runs only once the block is made. One
    /// that every Instance has, such as `ChildAdded` and `Destroying`, comes
    /// of making the block, or of making it again.
    fn later(&self, signal: TExprId) -> bool {
        let p = self.p;
        match &p.expr(signal).kind {
            TExprKind::Fn(_) => false,
            TExprKind::Field(o, event) => {
                let class = p.types.class_of(p.expr(*o).ty);
                let of = class.and_then(|c| api().member(c as usize, event));
                of.is_some_and(|(c, _)| !api().is_a(api().class("Instance").unwrap(), c))
            }
            _ => only_listens(p, signal),
        }
    }

    /// `value` gets the name `l`: a function runs only if the name is read.
    fn named(&mut self, l: LocalId, value: TExprId) {
        let function = matches!(
            self.p.expr(value).kind,
            TExprKind::Closure { .. } | TExprKind::Fn(_) | TExprKind::Local(_)
        );
        if !function || self.read.contains(&l) {
            self.expr(value);
        }
    }

    fn expr(&mut self, e: TExprId) {
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::Local(l) => {
                self.read.insert(*l);
            }
            TExprKind::Fn(f) => {
                self.calls.insert(*f);
            }
            TExprKind::Call(f, args) => {
                writes_here(p, self.mk, e, &mut self.touch);
                self.expr(*f);
                let params = match p.expr(*f).kind {
                    TExprKind::Fn(g) => p.fns[g as usize].params.as_slice(),
                    _ => &[],
                };
                for (i, &a) in args.iter().enumerate() {
                    match params.get(i) {
                        Some(&l) => self.named(l, a),
                        None => self.expr(a),
                    }
                }
                return;
            }
            _ => {}
        }
        writes_here(p, self.mk, e, &mut self.touch);
        for c in p.children(e) {
            self.expr(c);
        }
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for g in arms.iter().filter_map(|a| a.guard) {
                self.expr(g);
            }
        }
        for b in p.inner_blocks(e) {
            self.block(b);
        }
    }
}

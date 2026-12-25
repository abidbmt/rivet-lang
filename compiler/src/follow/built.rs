//! What is built in the world stays as it was built.
//!
//! `block(Vector3(from * 4, 0, z))` builds a wall there, and `from` goes on
//! to the next one. So a thing in the world keeps what it was given, a `let`,
//! a loop's own `var` and a field of a struct it was handed:
//! `Part(CFrame: soldier.at)` stays where the soldier stood. It follows what
//! is there to change it later: a `var` at the top of a file, or one a
//! handler sets, `on prompt.Triggered { is_open = not is_open }`; a synced
//! name, a client's own save, a tag's field, a service's property and the
//! clock. What shows on a screen follows all it reads.

use std::collections::{BTreeSet, HashMap, HashSet};

use super::{Sent, Touch, merge, reads_in, reads_of, resolve, writes_block};
use crate::roblox::api;
use crate::typed::*;
use crate::types::Ty;

/// The classes that show on a screen: Guis and what shapes them, a prompt,
/// and the values Roblox's leaderboard shows.
const SHOWN: [&str; 4] = ["GuiBase2d", "UIBase", "ProximityPrompt", "ValueBase"];

pub(super) fn shows(class: usize) -> bool {
    let ancestors = SHOWN.iter().filter_map(|c| api().class(c));
    ancestors.into_iter().any(|a| api().is_a(class, a))
}

/// The Instances built in the world, and the blocks among their children,
/// with what each function reads that may change them later.
pub(super) struct Built<'a> {
    p: &'a Program,
    mk: &'a Sent,
    top: &'a HashSet<LocalId>,
    spots: HashSet<TExprId>,
    /// Each value, `NumberValue(Value: ore.worth)`: a number kept, though
    /// the ore's may change.
    kept: HashSet<TExprId>,
    /// Each `var` a handler sets.
    handled: HashSet<LocalId>,
    fn_reads: Vec<Touch>,
}

impl<'a> Built<'a> {
    pub fn new(p: &'a Program, mk: &'a Sent, top: &'a HashSet<LocalId>) -> Built<'a> {
        let mut built = Built {
            p,
            mk,
            top,
            spots: HashSet::new(),
            kept: HashSet::new(),
            handled: HashSet::new(),
            fn_reads: Vec::new(),
        };
        built.find();
        if built.spots.is_empty() {
            return built;
        }
        let mut reads: Vec<Touch> = Vec::new();
        for f in &p.fns {
            let mut t = Touch::default();
            reads_in(p, mk, &|k, at| built.seen(k, at), &f.body, &mut t);
            reads.push(t);
        }
        loop {
            let mut more = false;
            for f in 0..reads.len() {
                for g in reads[f].calls.clone() {
                    let t = reads[g as usize].clone();
                    more |= merge(&mut reads[f], &t);
                }
            }
            if !more {
                break;
            }
        }
        built.fn_reads = reads;
        built
    }

    /// Whether this Instance, or this block among one's children, is built in
    /// the world.
    pub fn has(&self, e: TExprId) -> bool {
        self.spots.contains(&e)
    }

    /// Whether this Instance keeps the value it was made with, whatever
    /// changes in what this name of a function holds.
    pub fn keeps(&self, e: TExprId, l: LocalId) -> bool {
        self.kept.contains(&e) && !self.top.contains(&l)
    }

    /// What a value reads that may change it later.
    pub fn reads(&self, e: TExprId) -> BTreeSet<ShowKey> {
        let mut t = Touch::default();
        reads_of(self.p, self.mk, &|k, at| self.seen(k, at), e, &mut t);
        resolve(&t, &self.fn_reads).keys
    }

    /// Whether what this read names may change it later.
    fn seen(&self, k: &ShowKey, at: TExprId) -> bool {
        match k {
            ShowKey::Local(l) => self.top.contains(l) || self.handled.contains(l),
            ShowKey::Attr(..)
            | ShowKey::Tagged(_)
            | ShowKey::Prop(..)
            | ShowKey::Input(..)
            | ShowKey::Clock => true,
            ShowKey::Of(..) | ShowKey::Heard | ShowKey::Often(_) | ShowKey::Given(_) => false,
            ShowKey::Field(..) | ShowKey::List(_) | ShowKey::Map(_) => self.rooted(at),
        }
    }

    /// Whether a chain of fields and items starts at a name at the top of a
    /// file, a `var` a handler sets, or a client's own save.
    fn rooted(&self, mut e: TExprId) -> bool {
        loop {
            e = match &self.p.expr(e).kind {
                TExprKind::Local(l) => {
                    return self.top.contains(l) || self.handled.contains(l);
                }
                TExprKind::SavedMine(_) => return true,
                TExprKind::Field(o, _)
                | TExprKind::Index(o, _)
                | TExprKind::ListIndex(o, _)
                | TExprKind::ListLen(o)
                | TExprKind::Join(o, _)
                | TExprKind::MapLen(o)
                | TExprKind::MapEmpty(o, _)
                | TExprKind::ListFn(_, o, _)
                | TExprKind::Contains(o, _)
                | TExprKind::NewSet(o) => *o,
                TExprKind::Static(_, args)
                | TExprKind::Method(_, _, args)
                | TExprKind::Builtin(_, args) => return args.iter().any(|&a| self.rooted(a)),
                _ => return false,
            }
        }
    }

    fn find(&mut self) {
        let p = self.p;
        // The Instance each name was given as it was made, and what a line
        // puts it in.
        let mut made: HashMap<LocalId, TExprId> = HashMap::new();
        let mut put: HashMap<LocalId, TExprId> = HashMap::new();
        let mut all: Vec<TExprId> = Vec::new();
        for body in p.fns.iter().map(|f| &f.body).chain([&p.body]) {
            p.each_expr_in_block(body, &mut |e| {
                if matches!(
                    p.expr(e).kind,
                    TExprKind::NewInstance(..) | TExprKind::Remake { .. }
                ) {
                    all.push(e);
                }
            });
            for b in crate::effects::blocks_within(p, body) {
                for s in &b.stmts {
                    match s {
                        TStmt::Let { local, value, .. } => {
                            made.insert(*local, *value);
                        }
                        TStmt::Assign {
                            place: Place::Field(o, f),
                            value,
                            ..
                        } if f == "Parent" => {
                            if let TExprKind::Local(l) = p.expr(*o).kind {
                                put.entry(l).or_insert(*value);
                            }
                        }
                        TStmt::On { body, .. } => {
                            let set = writes_block(p, self.mk, body).keys;
                            self.handled.extend(set.iter().filter_map(|k| match k {
                                ShowKey::Local(l) => Some(*l),
                                _ => None,
                            }));
                        }
                        _ => {}
                    }
                }
            }
        }
        // Whether an Instance shows on a screen, itself or as part of one,
        // such as a Model in a ViewportFrame.
        let on_screen = |mut e: TExprId| {
            for _ in 0..64 {
                if let Ty::Class(c) = p.types.get(p.expr(e).ty)
                    && shows(*c as usize)
                {
                    return true;
                }
                let value = match &p.expr(e).kind {
                    TExprKind::Local(l) => put.get(l).or(made.get(l)).copied(),
                    TExprKind::NewInstance(_, list) => {
                        list.iter().find(|(n, _)| n == "Parent").map(|(_, v)| *v)
                    }
                    _ => None,
                };
                let Some(next) = value else { return false };
                e = next;
            }
            false
        };
        let value = |e: TExprId| match p.types.get(p.expr(e).ty) {
            Ty::Class(c) => api()
                .class("ValueBase")
                .is_some_and(|v| api().is_a(*c as usize, v)),
            _ => false,
        };
        self.kept = all.iter().copied().filter(|&e| value(e)).collect();
        self.spots = all
            .into_iter()
            .filter(|&e| match &p.expr(e).kind {
                TExprKind::Remake { owner, .. } => !on_screen(*owner),
                _ => !on_screen(e),
            })
            .collect();
    }
}

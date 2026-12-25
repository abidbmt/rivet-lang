//! Entity structs in the Luau: `entity struct Mob { ... }`.
//!
//! The game keeps every entity of an entity struct in one table named as
//! the struct, `Mob`, of groups: one group for each mix of its key fields
//! (`StructDef::keys`), a `bool` true or false, an optional holding a value
//! or not. A group is a table of columns, one list per field, with its
//! count, `n`: `Mob.burning.health[i]`. A key field has no column where the
//! group knows it: a `bool` key has none, and an optional key a column only
//! in the groups where it holds a value.
//!
//! `for mob in Mob` goes over each group in turn, from its last entity to
//! its first, with the counts taken as the loop starts: an entity added
//! meanwhile goes to the end of its group and is not visited. Each group's
//! body is written with what the group knows, so `if not mob.frozen` is no
//! test at all, and a group whose body comes out empty is not visited.
//!
//! An entity leaves, or moves group when a key field is set, at the end of
//! its turn of the loop (and before a `continue`, `break` or `return` from
//! it): until then its fields read as set. It is swapped with its group's
//! last, which the loop has already visited or which came in meanwhile.

use crate::fast::{HashMap, HashSet};

use super::{Tail, Val, Writer};
use crate::typed::*;
use crate::types::Ty;

/// Where a key field set in a loop's body is kept until its turn ends.
#[derive(Clone)]
pub(super) enum Pending {
    /// A `bool` key: the local holds its value.
    Bool(String),
    /// An optional key that holds a value in this group, which the body only
    /// ever sets to `nil`: the local says whether it was.
    Cleared(String),
    /// An optional key set to values: the local holds its value.
    Value(String),
}

/// What a key holds at the end of a turn.
enum Now<'a> {
    Unchanged,
    /// Set in tail position to a value known as it is written: a `bool`'s,
    /// or whether an optional holds one.
    Const(bool),
    Pending(&'a Pending),
}

/// What the lines of a turn in tail position did to its entity, known as
/// they are written: nothing runs after them in the turn, so the entity
/// leaves or moves right there, with no local to say so.
#[derive(Clone, Default)]
pub(super) struct Direct {
    gone: bool,
    keys: HashMap<u32, bool>,
    /// Something was done at this block's own level.
    own: bool,
}

/// The group an entity goes to, by what its keys hold now: `Mob.burning`, or
/// an `if` on the keys set to values not known.
fn pick_group<'a>(
    e: &'a EntLoop,
    keys: &[u32],
    gs: &[(u32, String)],
    now: &dyn Fn(u32) -> Now<'a>,
    j: usize,
    bits: u32,
) -> String {
    if j == keys.len() {
        return gs.iter().find(|(b, _)| *b == bits).unwrap().1.clone();
    }
    let k = keys[j];
    let cond = match now(k) {
        Now::Const(b) => {
            return pick_group(
                e,
                keys,
                gs,
                now,
                j + 1,
                if b { bits | (1 << j) } else { bits },
            );
        }
        Now::Unchanged => {
            let has = e.has(k).unwrap();
            return pick_group(
                e,
                keys,
                gs,
                now,
                j + 1,
                if has { bits | (1 << j) } else { bits },
            );
        }
        Now::Pending(Pending::Bool(t)) => t.clone(),
        Now::Pending(Pending::Cleared(t)) => format!("not {t}"),
        Now::Pending(Pending::Value(t)) => format!("{t} ~= nil"),
    };
    let yes = pick_group(e, keys, gs, now, j + 1, bits | (1 << j));
    let no = pick_group(e, keys, gs, now, j + 1, bits);
    format!("if {cond} then {yes} else {no}")
}

/// A loop over an entity struct's group, being written.
pub(super) struct EntLoop {
    pub var: LocalId,
    s: StructId,
    /// Each key field's index, and whether this group has it true (a
    /// `bool`) or holding a value (an optional).
    known: Vec<(u32, bool)>,
    /// The local each column is read through, by Luau key.
    cols: HashMap<String, String>,
    /// The local of the group's table.
    table: String,
    /// The key fields the body sets, by index.
    pending: HashMap<u32, Pending>,
    /// The key fields set so far, in the order the lines are written: a
    /// read after one reads its local.
    pub dirty: HashSet<u32>,
    /// Set when `Mob.remove(mob)` ran.
    gone: Option<String>,
    /// Set by a `break`, which leaves the loop over every group.
    stop: Option<String>,
    /// Loops of other kinds open inside the body: a `continue` or `break`
    /// there is theirs.
    pub inner: u32,
    /// The removes and key writes done in tail position (`Direct`): a
    /// remove's expression, a write's value.
    direct_ops: HashSet<TExprId>,
    /// The blocks in tail position of a turn, the body aside.
    tails: HashSet<*const Block>,
    /// What each tail block being written did, the body's first.
    states: Vec<Direct>,
}

impl EntLoop {
    fn has(&self, key: u32) -> Option<bool> {
        self.known.iter().find(|(k, _)| *k == key).map(|(_, v)| *v)
    }
}

/// The groups of an entity struct: each one's bits (key `i` true or holding
/// a value when bit `i` is set) and its name, the names of the keys it has,
/// or `rest`.
pub(super) fn groups(p: &Program, s: StructId) -> Vec<(u32, String)> {
    let def = &p.structs[s as usize];
    let keys = def.keys(&p.types);
    let mut taken = HashSet::default();
    let mut out = Vec::new();
    for bits in 0..(1u32 << keys.len()) {
        let names: Vec<&str> = keys
            .iter()
            .enumerate()
            .filter(|(i, _)| bits & (1 << i) != 0)
            .map(|(_, &k)| def.fields[k as usize].0.as_str())
            .collect();
        let mut name = if names.is_empty() {
            "rest".to_string()
        } else {
            names.join("_")
        };
        while taken.contains(&name) {
            name.push('_');
        }
        taken.insert(name.clone());
        out.push((bits, name));
    }
    out
}

/// Whether a block has a `break` of the loop it is the body of: not one
/// inside a loop of its own, or a function value.
fn breaks(p: &Program, b: &Block) -> bool {
    fn expr(p: &Program, e: TExprId) -> bool {
        match &p.expr(e).kind {
            TExprKind::Break(_) => true,
            TExprKind::Closure { .. } => false,
            _ => {
                p.children(e).into_iter().any(|c| expr(p, c))
                    || p.inner_blocks(e).into_iter().any(|b| block(p, b))
            }
        }
    }
    fn block(p: &Program, b: &Block) -> bool {
        b.stmts.iter().any(|s| match s {
            TStmt::While { .. }
            | TStmt::Range { .. }
            | TStmt::Each { .. }
            | TStmt::Fn { .. }
            | TStmt::On { .. }
            | TStmt::After { .. }
            | TStmt::Spawn { .. }
            | TStmt::Client { .. } => false,
            _ => crate::effects::stmt_roots(s)
                .into_iter()
                .any(|e| expr(p, e)),
        }) || b.tail.is_some_and(|t| expr(p, t))
    }
    block(p, b)
}

/// The key fields of `var` a block sets anywhere inside it, with the values
/// they are set to.
pub(super) fn key_writes(p: &Program, var: LocalId, b: &Block) -> Vec<(u32, TExprId)> {
    let mut out = Vec::new();
    for inner in crate::effects::blocks_within(p, b) {
        for st in &inner.stmts {
            if let TStmt::Assign {
                place: Place::Field(o, f),
                value,
                ..
            } = st
                && p.expr(*o).kind == TExprKind::Local(var)
                && let Ty::Entity(s) = p.types.get(p.expr(*o).ty)
                && p.is_entity_key(*s, f)
            {
                out.push((p.structs[*s as usize].field_index(f).unwrap(), *value));
            }
        }
    }
    out
}

impl Writer<'_> {
    /// What a group keeps its count under, beside its columns: `n`, or `n_`
    /// where a field is named `n`.
    fn count_key(&self, s: StructId) -> String {
        let mut key = "n".to_string();
        while self.p.structs[s as usize].field_index(&key).is_some() {
            key.push('_');
        }
        key
    }

    /// The struct's Luau keys, a flat field's slots after it.
    fn entity_keys(&self, s: StructId) -> Vec<String> {
        self.storage.keys(self.p, s)
    }

    /// The columns of a group: every key but a `bool` key, and an optional
    /// key only where the group has it.
    fn entity_columns(&self, s: StructId, bits: u32) -> Vec<String> {
        let def = &self.p.structs[s as usize];
        let keys = def.keys(&self.p.types);
        self.entity_keys(s)
            .into_iter()
            .filter(|k| match def.field_index(k) {
                Some(i) => match keys.iter().position(|&x| x == i) {
                    Some(j) => {
                        !matches!(self.p.types.get(def.fields[i as usize].1), Ty::Bool)
                            && bits & (1 << j) != 0
                    }
                    None => true,
                },
                None => true,
            })
            .collect()
    }

    /// A group's column's Luau type: an optional key's holds only values.
    fn group_column_type(&self, s: StructId, k: &str) -> String {
        let def = &self.p.structs[s as usize];
        if self.p.is_entity_key(s, k)
            && let Some(i) = def.field_index(k)
        {
            let inner = self.p.types.strip_optional(def.fields[i as usize].1);
            if let Some(t) = self.luau_type(inner)
                && !t.ends_with('?')
                && !t.starts_with('{')
            {
                return format!("{{{t}}}");
            }
        }
        self.column_type(s, k)
    }

    /// `local Mob = {rest = {n = 0, position = {}, ...}, ...}`: an entity
    /// struct kept in groups.
    pub(super) fn group_table(&mut self, s: StructId) {
        let name = self.struct_names[s as usize].clone();
        let mut parts = Vec::new();
        let n = self.count_key(s);
        for (bits, g) in groups(self.p, s) {
            let mut inner = vec![format!("{n} = 0")];
            inner.extend(
                self.entity_columns(s, bits)
                    .iter()
                    .map(|k| format!("{} = {{}}", super::field_key(k))),
            );
            parts.push(format!(
                "{} = {{{}}}",
                super::field_key(&g),
                inner.join(", ")
            ));
        }
        self.line(&format!("local {name} = {{{}}}", parts.join(", ")));
    }

    /// The loop over an entity struct and the field index of `f`, when `o`
    /// names an entity a loop being written is on.
    pub(super) fn ent_at(&self, o: TExprId) -> Option<usize> {
        let TExprKind::Local(l) = self.p.expr(o).kind else {
            return None;
        };
        self.ent.iter().rposition(|e| e.var == l)
    }

    /// `o.key`, a field of an entity a loop is on: its column.
    pub(super) fn ent_field(&self, o: TExprId, ov: &str, key: &str) -> Option<String> {
        let at = self.ent_at(o)?;
        let e = &self.ent[at];
        Some(match e.cols.get(key) {
            Some(c) => format!("{c}[{ov}]"),
            None => format!("{}{}[{ov}]", e.table, super::field_access(key)),
        })
    }

    /// Whether `o.field` is an entity's field kept with `false` for `nil`:
    /// an optional that is not a key.
    pub(super) fn ent_false_column(&self, o: TExprId, field: &str) -> Option<bool> {
        let at = self.ent_at(o)?;
        let s = self.ent[at].s;
        Some(!self.p.is_entity_key(s, field) && self.storage.nil_as_false(self.p, s, field))
    }

    /// A read of an entity's key field: what the group knows, or the local
    /// it is kept in once set.
    pub(super) fn ent_key_read(&self, o: TExprId, f: &str) -> Option<Val> {
        let at = self.ent_at(o)?;
        let e = &self.ent[at];
        if !self.p.is_entity_key(e.s, f) {
            return None;
        }
        let k = self.p.structs[e.s as usize].field_index(f).unwrap();
        let has = e.has(k).unwrap();
        let col = || {
            let ov = &self.names[e.var as usize];
            match e.cols.get(f) {
                Some(c) => format!("{c}[{ov}]"),
                None => format!("{}{}[{ov}]", e.table, super::field_access(f)),
            }
        };
        let is_bool = matches!(
            self.p
                .types
                .get(self.p.structs[e.s as usize].fields[k as usize].1),
            Ty::Bool
        );
        if e.dirty.contains(&k) {
            if let Some(b) = e.states.last().and_then(|d| d.keys.get(&k)) {
                return Some(Val::atom(if is_bool {
                    b.to_string()
                } else {
                    "nil".into()
                }));
            }
            return Some(match e.pending.get(&k) {
                Some(Pending::Bool(t) | Pending::Value(t)) => Val::atom(t.clone()),
                Some(Pending::Cleared(t)) => Val {
                    text: format!("if {t} then nil else {}", col()),
                    prec: 0,
                },
                None => Val::atom("nil".into()),
            });
        }
        Some(Val::atom(if is_bool {
            has.to_string()
        } else if has {
            col()
        } else {
            "nil".into()
        }))
    }

    /// What a condition is in the group being written, when the group
    /// knows it.
    pub(super) fn known(&self, e: TExprId) -> Option<bool> {
        if self.ent.is_empty() {
            return None;
        }
        match &self.p.expr(e).kind {
            TExprKind::Bool(b) => Some(*b),
            TExprKind::Not(x) => self.known(*x).map(|b| !b),
            TExprKind::Binary(BinOp::And, a, b) => match self.known(*a)? {
                false => Some(false),
                true => self.known(*b),
            },
            TExprKind::Binary(BinOp::Or, a, b) => match self.known(*a)? {
                true => Some(true),
                false => self.known(*b),
            },
            TExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b) => {
                let (x, other) = if matches!(self.p.expr(*b).kind, TExprKind::Nil) {
                    (*a, *b)
                } else {
                    (*b, *a)
                };
                if !matches!(self.p.expr(other).kind, TExprKind::Nil) {
                    return None;
                }
                let has = self.known_has(x)?;
                Some(if *op == BinOp::Eq { !has } else { has })
            }
            TExprKind::Field(..) => {
                let ty = self.p.expr(e).ty;
                if !matches!(self.p.types.get(ty), Ty::Bool) {
                    return None;
                }
                self.known_has(e)
            }
            _ => None,
        }
    }

    /// `mob.key` that the group knows: a `bool` key's value, or whether an
    /// optional key holds one.
    pub(super) fn known_has(&self, e: TExprId) -> Option<bool> {
        let TExprKind::Field(o, f) = &self.p.expr(e).kind else {
            return None;
        };
        let at = self.ent_at(*o)?;
        let l = &self.ent[at];
        if !self.p.is_entity_key(l.s, f) {
            return None;
        }
        let k = self.p.structs[l.s as usize].field_index(f).unwrap();
        if l.dirty.contains(&k) {
            return l.states.last().and_then(|d| d.keys.get(&k)).copied();
        }
        l.has(k)
    }

    /// `mob.key = value`: kept in the key's local until the turn ends.
    /// Whether it was such a write.
    pub(super) fn ent_key_write(&mut self, o: TExprId, f: &str, value: TExprId) -> bool {
        let Some(at) = self.ent_at(o) else {
            return false;
        };
        let s = self.ent[at].s;
        if !self.p.is_entity_key(s, f) {
            return false;
        }
        let k = self.p.structs[s as usize].field_index(f).unwrap();
        if self.ent[at].direct_ops.contains(&value) {
            let b = !matches!(
                self.p.expr(value).kind,
                TExprKind::Nil | TExprKind::Bool(false)
            );
            let e = &mut self.ent[at];
            let d = e.states.last_mut().unwrap();
            d.keys.insert(k, b);
            d.own = true;
            e.dirty.insert(k);
            return true;
        }
        match self.ent[at].pending.get(&k).cloned() {
            Some(Pending::Bool(t) | Pending::Value(t)) => {
                let v = self.value(value);
                self.line(&format!("{t} = {}", v.text));
            }
            Some(Pending::Cleared(t)) => {
                // Only `nil` is ever written: worked out for its effects only.
                if self.p.has_effects(value) {
                    self.expr_stmt(value, false);
                }
                self.line(&format!("{t} = true"));
            }
            // `nil` to a group without the key: nothing changes.
            None => {
                if self.p.has_effects(value) {
                    self.expr_stmt(value, false);
                }
            }
        }
        self.ent[at].dirty.insert(k);
        true
    }

    /// `Mob.remove(mob)`: the entity leaves when its turn ends.
    pub(super) fn ent_remove(&mut self, x: TExprId, o: TExprId) {
        let at = self
            .ent_at(o)
            .expect("only a loop's own thing is removed from a struct kept in groups");
        let e = &mut self.ent[at];
        if e.direct_ops.contains(&x) {
            let d = e.states.last_mut().unwrap();
            d.gone = true;
            d.own = true;
            return;
        }
        let gone = e.gone.clone().unwrap();
        self.line(&format!("{gone} = true"));
    }

    /// The start of a block in tail position of an entity's turn.
    pub(super) fn tail_start(&mut self, b: &Block) -> Option<HashSet<u32>> {
        let e = self.ent.last_mut()?;
        if e.inner != 0 || !e.tails.contains(&(b as *const Block)) {
            return None;
        }
        let mut d = e.states.last().cloned().unwrap_or_default();
        d.own = false;
        e.states.push(d);
        Some(e.dirty.clone())
    }

    /// Its end: what it did is done here, and the turn ends.
    pub(super) fn tail_end(&mut self, dirty: HashSet<u32>, jumped: bool) {
        let at = self.ent.len() - 1;
        let d = self.ent[at].states.pop().unwrap();
        self.ent[at].dirty = dirty;
        if !d.own || jumped {
            return;
        }
        let lines = self.ent_epilogue(at, &d);
        for l in &lines {
            self.line(l);
        }
        let e = &self.ent[at];
        if e.gone.is_some() || !e.pending.is_empty() || e.states.iter().any(|s| s.own) {
            self.line("continue");
        }
    }

    /// Before a loop of another kind inside an entity loop's body: its
    /// `continue` and `break` are its own, and a key it sets may be read
    /// again on its next turn.
    pub(super) fn enter_loop(&mut self, body: &Block) {
        for i in 0..self.ent.len() {
            let var = self.ent[i].var;
            for (k, _) in key_writes(self.p, var, body) {
                self.ent[i].dirty.insert(k);
            }
        }
        if let Some(e) = self.ent.last_mut() {
            e.inner += 1;
        }
    }

    pub(super) fn leave_loop(&mut self) {
        if let Some(e) = self.ent.last_mut() {
            e.inner -= 1;
        }
    }

    /// The lines that end an entity's turn: it leaves, or moves to the group
    /// its keys now say, or a key set to a new value is written back. `d`
    /// holds what lines in tail position did, known where they ran.
    pub(super) fn ent_epilogue(&self, at: usize, d: &Direct) -> Vec<String> {
        let e = &self.ent[at];
        if e.pending.is_empty() && e.gone.is_none() && !d.gone && d.keys.is_empty() {
            return Vec::new();
        }
        let def = &self.p.structs[e.s as usize];
        let keys = def.keys(&self.p.types);
        let i = self.names[e.var as usize].clone();
        let cols: Vec<String> = self.entity_columns_of(e);
        let col_local = |k: &str| e.cols.get(k).cloned().unwrap();
        let now = |k: u32| match d.keys.get(&k) {
            Some(b) => Now::Const(*b),
            None => match e.pending.get(&k) {
                Some(p) => Now::Pending(p),
                None => Now::Unchanged,
            },
        };
        let last = "rivet_last";
        let n = self.count_key(e.s);
        let swap = || {
            let mut out = vec![format!("local {last} = {}.{n}", e.table)];
            if !cols.is_empty() {
                let lhs: Vec<String> = cols
                    .iter()
                    .map(|k| format!("{}[{i}]", col_local(k)))
                    .collect();
                let rhs: Vec<String> = cols
                    .iter()
                    .map(|k| format!("{}[{last}]", col_local(k)))
                    .collect();
                out.push(format!("{} = {}", lhs.join(", "), rhs.join(", ")));
                let nils: Vec<&str> = cols.iter().map(|_| "nil").collect();
                out.push(format!("{} = {}", rhs.join(", "), nils.join(", ")));
            }
            out.push(format!("{}.{n} = {last} - 1", e.table));
            out
        };
        if d.gone {
            return swap();
        }
        // Whether the entity leaves its group: surely, or on a test.
        let mut surely = false;
        let mut moved = Vec::new();
        let mut writeback = Vec::new();
        for &k in &keys {
            let has = e.has(k).unwrap();
            match now(k) {
                Now::Const(b) => surely |= b != has,
                Now::Pending(Pending::Bool(t)) => {
                    moved.push(if has { format!("not {t}") } else { t.clone() })
                }
                Now::Pending(Pending::Cleared(t)) => moved.push(t.clone()),
                Now::Pending(Pending::Value(t)) => {
                    if has {
                        moved.push(format!("{t} == nil"));
                        let f = &def.fields[k as usize].0;
                        writeback.push(format!("{}[{i}] = {t}", col_local(f)));
                    } else {
                        moved.push(format!("{t} ~= nil"));
                    }
                }
                Now::Unchanged => {}
            }
        }
        let append = || {
            let mut out = Vec::new();
            // The group it goes to, by what its keys hold now.
            let gs = self.group_tables(e.s);
            let to = pick_group(e, &keys, &gs, &now, 0, 0);
            out.push(format!("local rivet_to = {to}"));
            out.push(format!("local rivet_at = rivet_to.{n} + 1"));
            out.push(format!("rivet_to.{n} = rivet_at"));
            let mut lhs = Vec::new();
            let mut rhs = Vec::new();
            for k in &cols {
                if def.field_index(k).is_some_and(|x| keys.contains(&x)) {
                    continue;
                }
                lhs.push(format!("rivet_to{}[rivet_at]", super::field_access(k)));
                rhs.push(format!("{}[{i}]", col_local(k)));
            }
            if !lhs.is_empty() {
                out.push(format!("{} = {}", lhs.join(", "), rhs.join(", ")));
            }
            for &k in &keys {
                let (f, ty, _) = &def.fields[k as usize];
                if matches!(self.p.types.get(*ty), Ty::Bool) {
                    continue;
                }
                let to = format!("rivet_to{}[rivet_at]", super::field_access(f));
                match now(k) {
                    Now::Pending(Pending::Value(t)) => {
                        out.push(format!("if {t} ~= nil then {to} = {t} end"));
                    }
                    Now::Pending(Pending::Cleared(t)) => {
                        out.push(format!("if not {t} then {to} = {}[{i}] end", col_local(f)));
                    }
                    Now::Unchanged | Now::Pending(Pending::Bool(_)) if e.has(k).unwrap() => {
                        out.push(format!("{to} = {}[{i}]", col_local(f)))
                    }
                    _ => {}
                }
            }
            out.extend(swap());
            out
        };
        let indent =
            |ls: Vec<String>| -> Vec<String> { ls.into_iter().map(|l| format!("\t{l}")).collect() };
        let inner = if surely {
            append()
        } else if !moved.is_empty() {
            let mut out = vec![format!("if {} then", moved.join(" or "))];
            out.extend(indent(append()));
            if !writeback.is_empty() {
                out.push("else".into());
                out.extend(indent(writeback));
            }
            out.push("end".into());
            out
        } else {
            writeback
        };
        match &e.gone {
            Some(g) => {
                let mut out = vec![format!("if {g} then")];
                out.extend(indent(swap()));
                if !inner.is_empty() {
                    out.push("else".into());
                    out.extend(indent(inner));
                }
                out.push("end".into());
                out
            }
            None => inner,
        }
    }

    /// The columns of the group a loop is on.
    fn entity_columns_of(&self, e: &EntLoop) -> Vec<String> {
        let keys = self.p.structs[e.s as usize].keys(&self.p.types);
        let mut bits = 0;
        for (j, k) in keys.iter().enumerate() {
            if e.has(*k).unwrap() {
                bits |= 1 << j;
            }
        }
        self.entity_columns(e.s, bits)
    }

    /// The lines that end every entity loop's turn a `return` leaves, or the
    /// innermost one's for a `continue` or `break` of it, with the `break`'s
    /// flag set.
    pub(super) fn ent_jump_lines(&self, jump: &TExprKind) -> Vec<String> {
        let mut out = Vec::new();
        match jump {
            TExprKind::Return(_) => {
                for at in (0..self.ent.len()).rev() {
                    let d = self.ent[at].states.last().cloned().unwrap_or_default();
                    out.extend(self.ent_epilogue(at, &d));
                }
            }
            TExprKind::Continue | TExprKind::Break(_) => {
                if let Some(e) = self.ent.last()
                    && e.inner == 0
                {
                    let d = e.states.last().cloned().unwrap_or_default();
                    out.extend(self.ent_epilogue(self.ent.len() - 1, &d));
                    if matches!(jump, TExprKind::Break(_)) {
                        out.push(format!("{} = true", e.stop.clone().unwrap()));
                    }
                }
            }
            _ => {}
        }
        out
    }

    /// `for mob in Mob`.
    pub(super) fn each_entities(&mut self, s: StructId, var: Option<LocalId>, body: &Block) {
        let def = &self.p.structs[s as usize];
        let sname = self.struct_names[s as usize].clone();
        let keys = def.keys(&self.p.types);
        let all_writes = var.map_or_else(Vec::new, |v| key_writes(self.p, v, body));
        let mut removes_at = Vec::new();
        if let Some(v) = var {
            self.p.each_expr_in_block(body, &mut |x| {
                if let TExprKind::EntityRemove(_, o) = &self.p.expr(x).kind
                    && self.p.expr(*o).kind == TExprKind::Local(v)
                {
                    removes_at.push(x);
                }
            });
        }
        // Removes and writes in tail position are done where they run; the
        // rest are kept in locals until the turn ends.
        let mut tails: Vec<&Block> = Vec::new();
        crate::entities::tail_blocks(self.p, body, &mut tails);
        let mut direct_ops: HashSet<TExprId> = HashSet::default();
        if let Some(v) = var {
            for b in std::iter::once(body).chain(tails.iter().copied()) {
                crate::entities::direct_in(self.p, s, v, b, &mut direct_ops);
            }
        }
        // A key written anywhere not in tail position is kept in a local
        // everywhere.
        for &(k, val) in &all_writes {
            if !direct_ops.contains(&val) {
                for &(k2, v2) in &all_writes {
                    if k2 == k {
                        direct_ops.remove(&v2);
                    }
                }
            }
        }
        let writes: Vec<(u32, TExprId)> = all_writes
            .iter()
            .copied()
            .filter(|(_, v)| !direct_ops.contains(v))
            .collect();
        let removes = removes_at.iter().any(|x| !direct_ops.contains(x));
        let changes = !all_writes.is_empty() || !removes_at.is_empty();
        let tails: HashSet<*const Block> = tails.iter().map(|b| *b as *const Block).collect();
        // The columns the body reads or sets, a flat field's slots with it.
        let mut used: HashSet<String> = HashSet::default();
        if let Some(v) = var {
            let is_var = |o: TExprId| self.p.expr(o).kind == TExprKind::Local(v);
            self.p.each_expr_in_block(body, &mut |x| {
                if let TExprKind::Field(o, f) = &self.p.expr(x).kind
                    && is_var(*o)
                {
                    used.insert(f.to_string());
                }
            });
            for inner in crate::effects::blocks_within(self.p, body) {
                for st in &inner.stmts {
                    if let TStmt::Assign {
                        place: Place::Field(o, f),
                        ..
                    } = st
                        && is_var(*o)
                    {
                        used.insert(f.to_string());
                    }
                }
            }
            for f in used.clone() {
                if let Some(slots) = self.storage.flat.get(&(s, f.into())) {
                    used.extend(slots.iter().cloned());
                }
            }
        }
        let stop = breaks(self.p, body).then(|| self.temp());
        let gs = self.group_tables(s);
        self.line("do");
        self.indent += 1;
        let tables: Vec<String> = gs.iter().map(|_| self.temp()).collect();
        let counts: Vec<String> = gs.iter().map(|_| self.temp()).collect();
        let typed: Vec<String> = tables.iter().map(|t| format!("{t}: {{any}}")).collect();
        let reads: Vec<String> = gs.iter().map(|(_, g)| g.clone()).collect();
        self.line(&format!(
            "local {} = {}",
            typed.join(", "),
            reads.join(", ")
        ));
        let typed: Vec<String> = counts.iter().map(|t| format!("{t}: number")).collect();
        let n = self.count_key(s);
        let reads: Vec<String> = tables.iter().map(|t| format!("{t}.{n}")).collect();
        self.line(&format!(
            "local {} = {}",
            typed.join(", "),
            reads.join(", ")
        ));
        if let Some(stop) = &stop {
            self.line(&format!("local {stop} = false"));
            self.line("repeat");
            self.indent += 1;
        }
        let name = var.map_or("_".to_string(), |v| self.names[v as usize].clone());
        for (gi, (bits, _)) in gs.iter().enumerate() {
            let mark = (self.text.len(), self.map.lines.len());
            let columns = self.entity_columns(s, *bits);
            let cached: Vec<String> = columns
                .iter()
                .filter(|k| changes || used.contains(*k))
                .cloned()
                .collect();
            self.line("do");
            self.indent += 1;
            let mut cols = HashMap::default();
            if !cached.is_empty() {
                let names: Vec<String> = cached
                    .iter()
                    .map(|k| {
                        let col = super::free_name(
                            &format!("{sname}_{k}"),
                            &self.taken,
                            &HashSet::default(),
                        );
                        self.taken.insert(col.clone());
                        col
                    })
                    .collect();
                let typed: Vec<String> = names
                    .iter()
                    .zip(&cached)
                    .map(|(n, k)| format!("{n}: {}", self.group_column_type(s, k)))
                    .collect();
                let reads: Vec<String> = cached
                    .iter()
                    .map(|k| format!("{}{}", tables[gi], super::field_access(k)))
                    .collect();
                self.line(&format!(
                    "local {} = {}",
                    typed.join(", "),
                    reads.join(", ")
                ));
                for (k, n) in cached.iter().zip(names) {
                    cols.insert(k.clone(), n);
                }
            }
            self.line(&format!("for {name} = {}, 1, -1 do", counts[gi]));
            self.indent += 1;
            let known: Vec<(u32, bool)> = keys
                .iter()
                .enumerate()
                .map(|(j, &k)| (k, bits & (1 << j) != 0))
                .collect();
            // The locals that keep set keys until the turn ends.
            let mut pending = HashMap::default();
            let mut decls = Vec::new();
            for (j, &k) in keys.iter().enumerate() {
                let vals: Vec<TExprId> = writes
                    .iter()
                    .filter(|(x, _)| *x == k)
                    .map(|(_, v)| *v)
                    .collect();
                if vals.is_empty() {
                    continue;
                }
                let has = bits & (1 << j) != 0;
                let (f, ty, _) = &self.p.structs[s as usize].fields[k as usize];
                let f = *f;
                let is_bool = matches!(self.p.types.get(*ty), Ty::Bool);
                let only_nil = vals
                    .iter()
                    .all(|v| matches!(self.p.expr(*v).kind, TExprKind::Nil));
                let t = self.temp();
                if is_bool {
                    decls.push(format!("local {t}: boolean = {has}"));
                    pending.insert(k, Pending::Bool(t));
                } else if only_nil {
                    if has {
                        decls.push(format!("local {t}: boolean = false"));
                        pending.insert(k, Pending::Cleared(t));
                    }
                } else {
                    let init = if has {
                        format!("{}[{name}]", cols[f.as_str()])
                    } else {
                        "nil".into()
                    };
                    decls.push(format!("local {t} = {init}"));
                    pending.insert(k, Pending::Value(t));
                }
            }
            let gone = removes.then(|| self.temp());
            if let Some(g) = &gone {
                decls.push(format!("local {g} = false"));
            }
            for d in decls {
                self.line(&d);
            }
            let start = self.text.len();
            self.ent.push(EntLoop {
                var: var.unwrap_or(u32::MAX),
                s,
                known,
                cols,
                table: tables[gi].clone(),
                pending,
                dirty: HashSet::default(),
                gone,
                stop: stop.clone(),
                inner: 0,
                direct_ops: direct_ops.clone(),
                tails: tails.clone(),
                states: vec![Direct::default()],
            });
            self.loop_block(body, &Tail::Discard);
            let d = self.ent.last_mut().unwrap().states.pop().unwrap();
            let epilogue = self.ent_epilogue(self.ent.len() - 1, &d);
            for l in epilogue {
                self.line(&l);
            }
            let empty = self.text.len() == start;
            self.ent.pop();
            self.indent -= 1;
            self.line("end");
            self.indent -= 1;
            self.line("end");
            if empty {
                // Nothing happens to this group: no loop at all.
                self.text.truncate(mark.0);
                self.map.lines.truncate(mark.1);
            } else if let Some(stop) = &stop
                && gi + 1 < gs.len()
            {
                self.line(&format!("if {stop} then break end"));
            }
        }
        if stop.is_some() {
            self.indent -= 1;
            self.line("until true");
        }
        self.indent -= 1;
        self.line("end");
    }

    /// `Mob.add(field: value)`: the values worked out in the order written,
    /// then the entity put at the end of the group its keys say.
    pub(super) fn ent_add(&mut self, s: StructId, values: &[(u32, TExprId)]) {
        let fields: Vec<(Name, TExprId)> = values
            .iter()
            .map(|(i, v)| (self.p.structs[s as usize].fields[*i as usize].0, *v))
            .collect();
        let keys = self.p.structs[s as usize].keys(&self.p.types);
        self.line("do");
        self.indent += 1;
        let parts = self.struct_parts(s, &fields);
        let mut held: Vec<(String, String)> = Vec::new();
        for (k, text) in parts {
            if super::is_plain_text(&text) {
                held.push((k, text));
            } else {
                let t = self.temp();
                self.line(&format!("local {t} = {text}"));
                held.push((k, t));
            }
        }
        let def = &self.p.structs[s as usize];
        let value_of = |k: &str| held.iter().find(|(x, _)| x == k).unwrap().1.clone();
        // The group: chosen here when the keys are written as constants.
        let gs = self.group_tables(s);
        fn pick(
            def: &StructDef,
            types: &crate::types::Types,
            keys: &[u32],
            gs: &[(u32, String)],
            value_of: &dyn Fn(&str) -> String,
            j: usize,
            bits: u32,
        ) -> String {
            if j == keys.len() {
                return gs.iter().find(|(b, _)| *b == bits).unwrap().1.clone();
            }
            let (f, ty, _) = &def.fields[keys[j] as usize];
            let v = value_of(f);
            let is_bool = matches!(types.get(*ty), Ty::Bool);
            let known = match (is_bool, v.as_str()) {
                (true, "true") => Some(true),
                (true, "false") => Some(false),
                (false, "nil") => Some(false),
                (false, x) if is_constant(x) => Some(true),
                _ => None,
            };
            match known {
                Some(true) => pick(def, types, keys, gs, value_of, j + 1, bits | (1 << j)),
                Some(false) => pick(def, types, keys, gs, value_of, j + 1, bits),
                None => {
                    let c = if is_bool {
                        v.clone()
                    } else {
                        format!("{v} ~= nil")
                    };
                    format!(
                        "if {c} then {} else {}",
                        pick(def, types, keys, gs, value_of, j + 1, bits | (1 << j)),
                        pick(def, types, keys, gs, value_of, j + 1, bits)
                    )
                }
            }
        }
        let group = pick(def, &self.p.types, &keys, &gs, &value_of, 0, 0);
        let (g, at) = (self.temp(), self.temp());
        let n = self.count_key(s);
        self.line(&format!("local {g} = {group}"));
        self.line(&format!("local {at} = {g}.{n} + 1"));
        self.line(&format!("{g}.{n} = {at}"));
        let mut lhs = Vec::new();
        let mut rhs = Vec::new();
        let mut optional_keys = Vec::new();
        for k in self.entity_keys(s) {
            match def.field_index(&k) {
                Some(i) if keys.contains(&i) => {
                    if !matches!(self.p.types.get(def.fields[i as usize].1), Ty::Bool) {
                        optional_keys.push(k);
                    }
                }
                Some(i) => {
                    let v = value_of(&k);
                    let ty = def.fields[i as usize].1;
                    let v = if self.storage.nil_as_false(self.p, s, &k) {
                        if v == "nil" {
                            "false".to_string()
                        } else if self.p.types.is_optional(ty) {
                            format!("{v} or false")
                        } else {
                            v
                        }
                    } else {
                        v
                    };
                    lhs.push(format!("{g}{}[{at}]", super::field_access(&k)));
                    rhs.push(v);
                }
                None => {
                    lhs.push(format!("{g}{}[{at}]", super::field_access(&k)));
                    rhs.push(value_of(&k));
                }
            }
        }
        for (l, r) in lhs.iter().zip(&rhs) {
            self.line(&format!("{l} = {r}"));
        }
        for k in optional_keys {
            let v = value_of(&k);
            if v == "nil" {
                continue;
            }
            let to = format!("{g}{}[{at}]", super::field_access(&k));
            if is_constant(&v) {
                self.line(&format!("{to} = {v}"));
            } else {
                self.line(&format!("if {v} ~= nil then {to} = {v} end"));
            }
        }
        self.indent -= 1;
        self.line("end");
    }

    /// Each group of an entity struct and its table, `Mob.burning`.
    fn group_tables(&self, s: StructId) -> Vec<(u32, String)> {
        let own = &self.struct_names[s as usize];
        groups(self.p, s)
            .into_iter()
            .map(|(bits, g)| (bits, format!("{own}{}", super::field_access(&g))))
            .collect()
    }

    /// `Mob.len()`: every group's count.
    pub(super) fn ent_len(&self, s: StructId) -> Val {
        let n = self.count_key(s);
        let parts: Vec<String> = self
            .group_tables(s)
            .iter()
            .map(|(_, g)| format!("{g}.{n}"))
            .collect();
        if parts.len() == 1 {
            Val::atom(parts[0].clone())
        } else {
            Val {
                text: parts.join(" + "),
                prec: super::P_ADD,
            }
        }
    }

    /// `if` on what the group knows: only the branch that runs, in a scope
    /// of its own. Whether it was one.
    pub(super) fn known_if(
        &mut self,
        cond: TExprId,
        bind: Option<LocalId>,
        then: &Block,
        els: Option<&Block>,
        tail: &Tail,
    ) -> bool {
        if self.ent.is_empty() {
            return false;
        }
        let taken = match bind {
            None => self.known(cond),
            Some(_) => self.known_has(cond),
        };
        let Some(taken) = taken else {
            return false;
        };
        let block = if taken { Some(then) } else { els };
        let Some(block) = block else {
            return true;
        };
        self.line("do");
        self.indent += 1;
        if taken && let Some(l) = bind {
            let read = self.value(cond);
            let name = self.names[l as usize].clone();
            let ty = self.p.types.strip_optional(self.p.expr(cond).ty);
            let typed = match self.luau_type(ty) {
                Some(t) if !name.contains('.') => format!("{name}: {t}"),
                _ => name,
            };
            self.line(&format!("local {typed} = {}", read.text));
        }
        self.block(block, tail);
        self.indent -= 1;
        self.line("end");
        true
    }
}

/// A Luau constant as written: a number, a string, `true` or `false`.
fn is_constant(t: &str) -> bool {
    t == "true"
        || t == "false"
        || t.parse::<f64>().is_ok()
        || (t.starts_with('"') && t.ends_with('"') && t.len() >= 2)
}

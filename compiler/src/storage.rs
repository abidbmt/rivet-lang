//! Where values live in the Luau, at `-O1`: the layout the writer follows.
//!
//! Four choices, each invisible to the Rivet program:
//!
//! - **An enum field keeps its case in the struct's own fields.** A struct
//!   field holding an enum whose cases have values is the case's name, and
//!   each value sits in a field of its own beside it: `enemy.goal = "Hitting"`,
//!   `enemy.goal_1 = building`, `enemy.goal_2 = 3`. Making a case is then no
//!   table, and reading it no extra step. Only a read of the whole value, such
//!   as passing it to a function, builds the case's table.
//!
//! - **A list of structs is kept one list per field** when no item is ever
//!   used apart from the list: the list is a `let` at the top level, made
//!   empty, and every use of it is `for`, `push`, `retain`, `clear` or `len`;
//!   a `for`'s name and `retain`'s function value only read and set fields; a
//!   pushed struct is made in place, or is a `let` used for nothing else and
//!   not after the push; and nothing a loop over the list runs can change its
//!   length. Then no code can tell the two layouts apart, and the item is its
//!   place in the list. This is the layout fast hand-written Luau uses (pain
//!   36): `enemies.position[i]` instead of `enemies[i].position`.
//!
//! - **A plain struct is an array.** `Mob(at: spot, health: 20)` is
//!   `{spot, 20}` and `mob.health` is `mob[2]`, unless something besides the
//!   Luau written here sees the table, which then keeps its fields' names
//!   (`Program::seen`). Reading a place is as quick as reading a name, the
//!   table takes half the memory, and nothing has to be proven of where the
//!   struct goes.
//!
//! - **A value struct of constants is made once.** `Cell(x: 2, y: 0)` inside
//!   a loop or a function is a local at the top, made as the module starts,
//!   since its pool would give the same table each time anyway.
//!
//! `-O0` keeps a table per struct and per case, so every test checks the two
//! layouts give the same results (hard limit 1).

use crate::fast::{HashMap, HashSet};

use crate::effects::{Analysis, all_blocks, stmt_roots};
use crate::typed::*;
use crate::types::Ty;

/// Luau reads a place up to this one in one step (`LOP_GETTABLEN`).
const MOST_PLACES: usize = 256;

#[derive(Default)]
pub struct Storage {
    /// Struct fields whose enum keeps its case in the struct's own fields,
    /// with the Luau key of each value's slot, one per place a case can hold.
    pub flat: HashMap<(StructId, Name), Vec<String>>,
    /// Enums read whole from such a field somewhere, so the writer needs the
    /// shared table of each of their cases with no values.
    pub whole: HashSet<EnumId>,
    /// Cases made straight into such a field, or compared with one, which
    /// need no table.
    pub in_parts: HashSet<TExprId>,
    /// Top-level lists kept one list per field, with their struct.
    pub columns: HashMap<LocalId, StructId>,
    /// Names that stand for a place in such a list: a `for`'s name, the value
    /// of `retain`'s function, by the list.
    pub items: HashMap<LocalId, LocalId>,
    /// In a loop over an entity struct, or a function given one, a field
    /// read nothing could have removed since uses the slot in hand
    /// (`crate::entities`).
    pub entity_rows: bool,
    /// A value struct made of constants alone, inside a function or a loop,
    /// is made once at the top and read from its local there
    /// (`luau::made_once`).
    pub made_once: bool,
    /// The plain structs written as an array, `{at, 20}`, each with its Luau
    /// keys in the order of their places: a read is one step whatever holds
    /// the struct, and its table takes half the memory (`Program::seen`).
    pub arrays: HashMap<StructId, Vec<String>>,
    /// What the program's code changes, which finding these took.
    pub effects: Option<Analysis>,
}

impl Storage {
    /// The slots of a field kept flat, if it is.
    pub fn slots(&self, p: &Program, o: TExprId, field: Name) -> Option<&Vec<String>> {
        match p.types.get(p.expr(o).ty) {
            Ty::Struct(s, _) => self.flat.get(&(*s, field)),
            _ => None,
        }
    }

    /// The list a name holds a place of, if it does.
    pub fn item_list(&self, p: &Program, o: TExprId) -> Option<LocalId> {
        match p.expr(o).kind {
            TExprKind::Local(l) => self.items.get(&l).copied(),
            _ => None,
        }
    }

    /// Where a struct written as an array keeps a key, counted from 1.
    pub fn place(&self, s: StructId, key: &str) -> Option<usize> {
        let keys = self.arrays.get(&s)?;
        Some(1 + keys.iter().position(|k| k == key).expect("a field"))
    }

    /// The Luau keys a flat field's slots take, after its own.
    pub fn flat_slots(&self, s: StructId, field: &str) -> Vec<String> {
        self.flat
            .get(&(s, field.into()))
            .cloned()
            .unwrap_or_default()
    }

    /// The Luau keys of a struct's columns, in field order, with a flat
    /// field's slots after it.
    pub fn keys(&self, p: &Program, s: StructId) -> Vec<String> {
        let mut out = Vec::new();
        for (name, _, _) in &p.structs[s as usize].fields {
            out.push(name.to_string());
            if let Some(slots) = self.flat.get(&(s, *name)) {
                out.extend(slots.iter().cloned());
            }
        }
        out
    }

    /// Whether a column holds `false` where its optional field is `nil`. A
    /// column with `nil` in it has holes, and Luau keeps a table that is
    /// mostly holes in its hash part, not its array: the swarm's `burning`
    /// column made every read of it three times slower (decisions.md,
    /// 2026-12-14). Not for a field that can hold `false` itself.
    pub fn nil_as_false(&self, p: &Program, s: StructId, key: &str) -> bool {
        p.structs[s as usize]
            .fields
            .iter()
            .find(|(n, _, _)| n == key)
            .is_some_and(|(_, t, _)| match p.types.get(*t) {
                Ty::Optional(inner) => !matches!(
                    p.types.get(*inner),
                    Ty::Bool
                        | Ty::Any
                        | Ty::Param(_)
                        | Ty::Error
                        | Ty::Optional(_)
                        | Ty::Result(..)
                ),
                _ => false,
            })
    }

    /// The column whose length is the list's: the first field that is
    /// never nil.
    pub fn length_key(&self, p: &Program, s: StructId) -> String {
        p.structs[s as usize]
            .fields
            .iter()
            .find(|(_, t, _)| never_nil(p, *t))
            .map(|(n, _, _)| n.to_string())
            .expect("a list kept by field has a field that is never nil")
    }
}

/// Whether no value of a type is `nil`.
pub fn never_nil(p: &Program, t: crate::types::TypeId) -> bool {
    !matches!(
        p.types.get(t),
        Ty::Optional(_) | Ty::Any | Ty::Nil | Ty::Unit | Ty::Error | Ty::Never
    )
}

/// How an expression node is used, as far as the layout cares.
#[derive(Debug, Clone, Copy, PartialEq)]
enum Parent {
    /// A child of this expression.
    Expr(TExprId),
    /// The list of a `for`.
    Each,
    /// The object of an assignment to a field: `x.f = v`.
    PlaceField,
    /// The value of an assignment to a flat field: `x.f = v`.
    AssignedTo,
    /// Anything else a statement holds.
    Stmt,
}

/// Every reference to an expression node, by node; a node shared by two
/// places is listed twice.
struct Parents {
    all: Vec<Parent>,
    /// Where those of each node end in `all`; they start where the ones of the
    /// node before end.
    ends: Vec<u32>,
}

impl Parents {
    /// Of each reference, in the order found, those of each node together.
    fn new(p: &Program, found: &[(TExprId, Parent)]) -> Parents {
        let mut ends = vec![0; p.exprs.len()];
        for (e, _) in found {
            ends[*e as usize] += 1;
        }
        let mut before = 0;
        for end in &mut ends {
            before += std::mem::replace(end, before);
        }
        let mut all = vec![Parent::Stmt; found.len()];
        for (e, parent) in found {
            let at = &mut ends[*e as usize];
            all[*at as usize] = *parent;
            *at += 1;
        }
        Parents { all, ends }
    }

    fn of(&self, e: TExprId) -> &[Parent] {
        let e = e as usize;
        let from = if e == 0 { 0 } else { self.ends[e - 1] };
        &self.all[from as usize..self.ends[e] as usize]
    }

    /// Each node something refers to, with where from.
    fn each(&self) -> impl Iterator<Item = (TExprId, &[Parent])> {
        let all = (0..self.ends.len() as TExprId).map(|e| (e, self.of(e)));
        all.filter(|(_, of)| !of.is_empty())
    }
}

fn parents(p: &Program, blocks: &[&Block], storage: &Storage) -> Parents {
    let mut out: Vec<(TExprId, Parent)> = Vec::with_capacity(p.exprs.len());
    fn visit(p: &Program, e: TExprId, parent: Parent, out: &mut Vec<(TExprId, Parent)>) {
        out.push((e, parent));
        for c in p.children(e) {
            visit(p, c, Parent::Expr(e), out);
        }
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for arm in arms {
                for pat in &arm.pats {
                    if let Pattern::Value(v) = pat {
                        visit(p, *v, Parent::Expr(e), out);
                    }
                }
                if let Some(g) = arm.guard {
                    visit(p, g, Parent::Expr(e), out);
                }
            }
        }
    }
    for b in blocks {
        for s in &b.stmts {
            match s {
                TStmt::Each { list, .. } => visit(p, *list, Parent::Each, &mut out),
                TStmt::Assign {
                    place: Place::Field(o, f),
                    value,
                    ..
                } => {
                    visit(p, *o, Parent::PlaceField, &mut out);
                    // A field kept whole, a saved or sent struct's, takes a
                    // case's table.
                    let flat = storage.slots(p, *o, *f).is_some();
                    let parent = if flat {
                        Parent::AssignedTo
                    } else {
                        Parent::Stmt
                    };
                    visit(p, *value, parent, &mut out);
                }
                _ => {
                    for e in stmt_roots(s) {
                        visit(p, e, Parent::Stmt, &mut out);
                    }
                }
            }
        }
        if let Some(t) = b.tail {
            visit(p, t, Parent::Stmt, &mut out);
        }
    }
    Parents::new(p, &out)
}

/// Calls `f` on every reference to an expression node in a block, with
/// whether it sits in code that runs later or elsewhere: a function value,
/// a handler, a timer, a declared function.
fn each_ref(p: &Program, b: &Block, later: bool, f: &mut dyn FnMut(TExprId, bool)) {
    fn expr(p: &Program, e: TExprId, later: bool, f: &mut dyn FnMut(TExprId, bool)) {
        f(e, later);
        for c in p.children(e) {
            expr(p, c, later, f);
        }
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for arm in arms {
                for pat in &arm.pats {
                    if let Pattern::Value(v) = pat {
                        expr(p, *v, later, f);
                    }
                }
                if let Some(g) = arm.guard {
                    expr(p, g, later, f);
                }
            }
        }
        let inner_later = later || matches!(p.expr(e).kind, TExprKind::Closure { .. });
        for b in p.inner_blocks(e) {
            each_ref(p, b, inner_later, f);
        }
    }
    for s in &b.stmts {
        for e in stmt_roots(s) {
            expr(p, e, later, f);
        }
        match s {
            TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
                each_ref(p, body, later, f)
            }
            // A `defer` runs at its block's end, not where it is written.
            TStmt::On { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. }
            | TStmt::Client { body, .. }
            | TStmt::Defer { body, .. } => each_ref(p, body, true, f),
            TStmt::Fn { f: id, .. } => each_ref(p, &p.fns[*id as usize].body, true, f),
            TStmt::Let { .. } | TStmt::Expr { .. } | TStmt::Assign { .. } => {}
        }
    }
    if let Some(t) = b.tail {
        expr(p, t, later, f);
    }
}

/// Where the program's values live, `effects` being what its code changes.
pub fn storage(p: &Program, effects: Analysis) -> Storage {
    let mut out = Storage::default();
    flat_fields(p, &mut out);
    let blocks = all_blocks(p);
    let parents = parents(p, &blocks, &out);
    whole_reads(p, &parents, &mut out);
    cases_in_parts(p, &parents, &mut out);
    columns(p, &blocks, &effects, &parents, &mut out);
    for (s, seen) in p.seen().into_iter().enumerate() {
        let s = s as StructId;
        let keys = out.keys(p, s);
        if !seen && !keys.is_empty() && keys.len() <= MOST_PLACES {
            out.arrays.insert(s, keys);
        }
    }
    out.entity_rows = true;
    out.made_once = true;
    out.effects = Some(effects);
    out
}

/// The top-level lists that [`storage`] keeps one list per field.
pub fn kept_by_field(p: &Program, effects: &Analysis) -> HashMap<LocalId, StructId> {
    let mut out = Storage::default();
    flat_fields(p, &mut out);
    let blocks = all_blocks(p);
    let parents = parents(p, &blocks, &out);
    columns(p, &blocks, effects, &parents, &mut out);
    out.columns
}

/// Every struct field holding an enum whose cases have values keeps them in
/// the struct's own fields.
fn flat_fields(p: &Program, out: &mut Storage) {
    let kept = p.kept();
    let sent = p.sent();
    for (s, def) in p.structs.iter().enumerate() {
        // An entity's fields are columns already, a value each; a remote
        // reads and writes a struct it carries as a table, its cases too.
        if kept[s] || sent[s] || def.entity.is_some() {
            continue;
        }
        let mut taken: HashSet<String> = def.fields.iter().map(|(n, _, _)| n.to_string()).collect();
        for (name, ty, _) in &def.fields {
            let Ty::OwnEnum(e, _) = p.types.get(*ty) else {
                continue;
            };
            let en = &p.enums[*e as usize];
            // A client's `.mine` is sent what the field holds, as it is.
            let mirrored = p
                .mine_fields
                .iter()
                .any(|(t, names)| *t == s as StructId && names.contains(name));
            if !en.has_data() || mirrored {
                continue;
            }
            let most = en.cases.iter().map(|c| c.fields.len()).max().unwrap_or(0);
            let mut slots = Vec::new();
            for k in 1..=most {
                let mut key = format!("{name}_{k}");
                while taken.contains(&key) {
                    key.push('_');
                }
                taken.insert(key.clone());
                slots.push(key);
            }
            out.flat.insert((s as StructId, *name), slots);
        }
    }
}

/// The enums whose value is read whole out of a flat field somewhere: not as
/// a `match`'s value, an `==` with a case, or a value put straight into
/// another flat field.
fn whole_reads(p: &Program, parents: &Parents, out: &mut Storage) {
    for (e, ps) in parents.each() {
        let TExprKind::Field(o, f) = &p.expr(e).kind else {
            continue;
        };
        if out.slots(p, *o, *f).is_none() {
            continue;
        }
        let Ty::OwnEnum(en, _) = p.types.get(p.expr(e).ty) else {
            continue;
        };
        for parent in ps {
            if !read_in_parts(p, out, e, *parent) {
                out.whole.insert(*en);
            }
        }
    }
}

/// The cases made straight into a flat field, or compared with one.
fn cases_in_parts(p: &Program, parents: &Parents, out: &mut Storage) {
    for (e, ps) in parents.each() {
        let TExprKind::NewCase(en, _, _) = &p.expr(e).kind else {
            continue;
        };
        if !p.enums[*en as usize].has_data() {
            continue;
        }
        let fits = ps.iter().all(|parent| match parent {
            Parent::AssignedTo => true,
            Parent::Expr(x) => match &p.expr(*x).kind {
                TExprKind::NewStruct(s, fields) => fields
                    .iter()
                    .any(|(n, v)| *v == e && out.flat.contains_key(&(*s, *n))),
                TExprKind::Binary(BinOp::Eq | BinOp::Ne, a, b) => {
                    let other = if *a == e { *b } else { *a };
                    matches!(&p.expr(other).kind, TExprKind::Field(o, f) if out.slots(p, *o, *f).is_some())
                }
                _ => false,
            },
            _ => false,
        });
        if fits {
            out.in_parts.insert(e);
        }
    }
}

/// Whether a `match` on a flat field reads its parts in place, each as an arm
/// uses it. A guard that could change the field needs the whole case first.
pub fn matched_in_parts(p: &Program, arms: &[Arm]) -> bool {
    !arms
        .iter()
        .any(|a| a.guard.is_some_and(|g| crate::effects::may_change(p, g)))
}

/// Whether a flat field's read is used where its parts do: the case and its
/// values, without a table.
pub fn read_in_parts_kind(p: &Program, storage: &Storage, e: TExprId, parent: TExprId) -> bool {
    match &p.expr(parent).kind {
        TExprKind::Match { scrutinee, arms } => *scrutinee == e && matched_in_parts(p, arms),
        TExprKind::IsCase(x, ..) => *x == e,
        TExprKind::Binary(BinOp::Eq | BinOp::Ne, a, b) => {
            let other = if *a == e { *b } else { *a };
            matches!(&p.expr(other).kind, TExprKind::NewCase(_, _, vs) if vs.is_empty())
        }
        TExprKind::NewStruct(s, fields) => fields
            .iter()
            .any(|(n, v)| *v == e && storage.flat.contains_key(&(*s, *n))),
        _ => false,
    }
}

fn read_in_parts(p: &Program, storage: &Storage, e: TExprId, parent: Parent) -> bool {
    match parent {
        Parent::Expr(x) => read_in_parts_kind(p, storage, e, x),
        // Set into a field of the same enum's type, which is a struct's
        // field and so flat too: Roblox's fields hold no Rivet enum.
        Parent::AssignedTo => true,
        _ => false,
    }
}

/// Which top-level lists of structs can be kept one list per field.
fn columns(
    p: &Program,
    blocks: &[&Block],
    effects: &Analysis,
    parents: &Parents,
    out: &mut Storage,
) {
    let kept = p.kept();
    // Every reference to each local, by local.
    let mut refs: HashMap<LocalId, Vec<TExprId>> = HashMap::default();
    for (e, ps) in parents.each() {
        if let TExprKind::Local(l) = p.expr(e).kind {
            for _ in ps {
                refs.entry(l).or_default().push(e);
            }
        }
    }
    let count = |l: LocalId| refs.get(&l).map_or(0, Vec::len);
    // A reference that only reads or sets one of the struct's fields.
    let field_base = |e: TExprId| -> bool {
        parents.of(e).iter().all(|parent| match parent {
            Parent::PlaceField => true,
            Parent::Expr(x) => matches!(&p.expr(*x).kind, TExprKind::Field(o, _) if *o == e),
            _ => false,
        })
    };
    // References to `l` in a block, all of them field reads or sets in code
    // that runs there and then.
    let only_fields_in = |b: &Block, l: LocalId| -> Option<usize> {
        let mut n = 0;
        let mut ok = true;
        each_ref(p, b, false, &mut |e, later| {
            if p.expr(e).kind == TExprKind::Local(l) {
                n += 1;
                ok &= !later && field_base(e);
            }
        });
        ok.then_some(n)
    };
    for s in &p.body.stmts {
        let TStmt::Let { local, value, .. } = s else {
            continue;
        };
        let l = *local;
        let list_ty = p.locals[l as usize].ty;
        let Ty::List(item) = p.types.get(list_ty) else {
            continue;
        };
        let Ty::Struct(sid, _) = p.types.get(*item) else {
            continue;
        };
        let sid = *sid;
        let def = &p.structs[sid as usize];
        if p.locals[l as usize].mutable
            || kept[sid as usize]
            || !def.fields.iter().any(|(_, t, _)| never_nil(p, *t))
            || !matches!(&p.expr(*value).kind, TExprKind::NewList(items) if items.is_empty())
        {
            continue;
        }
        let mut ok = true;
        let mut allowed = 0;
        let mut items = Vec::new();
        'uses: for &e in refs.get(&l).map_or(&[][..], |v| &v[..]) {
            for parent in parents.of(e) {
                let fits = match parent {
                    Parent::Each => {
                        // Its `for`: the name only reads and sets fields, and
                        // nothing in the loop changes the list's length.
                        let mut found = false;
                        for b in blocks {
                            for st in &b.stmts {
                                if let TStmt::Each {
                                    var, list, body, ..
                                } = st
                                    && *list == e
                                {
                                    found = true;
                                    let var_ok = match var {
                                        None => true,
                                        Some(v) => {
                                            only_fields_in(body, *v).is_some_and(|n| n == count(*v))
                                        }
                                    };
                                    let steady = !effects.block(p, body).resizes(list_ty);
                                    if var_ok && steady {
                                        if let Some(v) = var {
                                            items.push(*v);
                                        }
                                    } else {
                                        ok = false;
                                    }
                                }
                            }
                        }
                        found
                    }
                    Parent::Expr(x) => match &p.expr(*x).kind {
                        TExprKind::ListLen(_) | TExprKind::Clear(_) => true,
                        TExprKind::Push(list, v) if *list == e => match &p.expr(*v).kind {
                            TExprKind::NewStruct(..) => true,
                            TExprKind::Local(fresh) => {
                                pushed_fresh(p, blocks, &only_fields_in, *x, *fresh, &count)
                            }
                            _ => false,
                        },
                        TExprKind::Retain(list, keep) if *list == e => match &p.expr(*keep).kind {
                            TExprKind::Closure { params, body } if params.len() == 1 => {
                                let x = params[0];
                                let uses_ok =
                                    only_fields_in(body, x).is_some_and(|n| n == count(x));
                                let steady = !effects.block(p, body).resizes(list_ty);
                                if uses_ok && steady {
                                    items.push(x);
                                    true
                                } else {
                                    false
                                }
                            }
                            _ => false,
                        },
                        _ => false,
                    },
                    _ => false,
                };
                if !fits || !ok {
                    ok = false;
                    break 'uses;
                }
                allowed += 1;
            }
        }
        if ok && allowed == count(l) {
            out.columns.insert(l, sid);
            for x in items {
                out.items.insert(x, l);
            }
        }
    }
}

/// Whether `list.push(fresh)` copies a struct no other code can see: `fresh`
/// is a `let` of a struct made in place, in the same block as the push,
/// above it, and used between the two only to read and set its fields.
fn pushed_fresh(
    p: &Program,
    blocks: &[&Block],
    only_fields_in: &dyn Fn(&Block, LocalId) -> Option<usize>,
    push: TExprId,
    fresh: LocalId,
    count: &dyn Fn(LocalId) -> usize,
) -> bool {
    if p.locals[fresh as usize].mutable {
        return false;
    }
    for b in blocks {
        let Some(at) = b.stmts.iter().position(|s| {
            matches!(s, TStmt::Let { local, value, .. } if *local == fresh
                && matches!(p.expr(*value).kind, TExprKind::NewStruct(..)))
        }) else {
            continue;
        };
        let Some(end) = b
            .stmts
            .iter()
            .position(|s| matches!(s, TStmt::Expr { expr, .. } if *expr == push))
        else {
            return false;
        };
        if end <= at {
            return false;
        }
        let between = Block {
            stmts: b.stmts[at + 1..end].to_vec(),
            tail: None,
        };
        return only_fields_in(&between, fresh).is_some_and(|n| n + 1 == count(fresh));
    }
    false
}

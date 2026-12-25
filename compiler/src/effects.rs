//! What running a piece of code can change, for the optimizer's passes.
//!
//! A value read once can be used again only if nothing between the two reads
//! can change it, and a list can be kept one list per field only if nothing
//! changes its length while a loop goes over it. Both questions need to know
//! what code changes: directly, through the Rivet functions it calls, and
//! through Rivet code Roblox may run before a call returns.
//!
//! Changes are told apart by type, not by value: a write to one Enemy's
//! `health` counts as a write to every Enemy's `health`. That is never wrong,
//! only careful.
//!
//! Roblox runs Rivet code inside a call in two ways. Under Immediate signals,
//! Roblox's default, an event a script's own change causes, such as a
//! property's `Changed` or a child added, runs its handlers before the call
//! returns. And a call that yields, such as `WaitForChild` or any `...Async`
//! (the API marks them), lets every other handler run. Events of the frame,
//! input, touches, players joining, remotes and timers never run inside a
//! call that does not yield.
//!
//! The Instances themselves, their children, names, attributes and tags, are
//! the engine's, and any script in the place may change them: a handler of
//! another script runs inside a change that fires a signal, as a Rivet one
//! does. So anything that changes the engine or fires one of its signals (a
//! property set, a Roblox method, a new Instance, an attribute set, a print)
//! may change them, and is marked `engine`. Reading a child, an attribute or
//! a tag fires nothing, and runs no handler.

use std::sync::Arc;

use crate::fast::{HashMap, HashSet};
use crate::roblox::{Member, api};
use crate::typed::*;
use crate::types::{Ty, TypeId};

/// Roblox's methods of an Instance that only look: they change nothing and
/// fire nothing, so no handler runs inside them.
const LOOKS: &[&str] = &[
    "FindFirstAncestor",
    "FindFirstAncestorOfClass",
    "FindFirstAncestorWhichIsA",
    "FindFirstChild",
    "FindFirstChildOfClass",
    "FindFirstChildWhichIsA",
    "FindFirstDescendant",
    "GetAttribute",
    "GetAttributes",
    "GetChildren",
    "GetDescendants",
    "GetFullName",
    "GetPlayers",
    "GetServerTimeNow",
    "GetTags",
    "HasTag",
    "IsA",
    "IsAncestorOf",
    "IsDescendantOf",
];

/// Whether one of Roblox's methods of an Instance only looks.
pub fn only_looks(method: &str) -> bool {
    LOOKS.contains(&method)
}

#[derive(Debug, Clone, Default, PartialEq)]
pub struct Effects {
    /// Struct fields set: `enemy.health = 0` sets (Enemy, health).
    pub fields: HashSet<(StructId, Name)>,
    /// Lists whose length or order may change (push, clear, retain,
    /// remove), by the list's type.
    pub resized: HashSet<TypeId>,
    /// Lists whose places are set, `list[i] = v`, by the list's type.
    pub items: HashSet<TypeId>,
    /// Maps whose entries are set or removed, by the map's type.
    pub maps: HashSet<TypeId>,
    /// Maps a key is removed from that is a name, by the map's type and the
    /// name: `m.remove(k)` in `for (k, v) in m` takes out the key the loop
    /// is on, which needs no copy of the map (`sets_map_besides`).
    pub key_removes: HashSet<(TypeId, LocalId)>,
    /// Names set: `x = 1`.
    pub locals: HashSet<LocalId>,
    /// Rivet functions called.
    pub calls: HashSet<FnId>,
    /// A call into Roblox, which may run the handlers of events it causes.
    pub roblox: bool,
    /// A call that may yield, which lets any handler run.
    pub yields: bool,
    /// A change to the engine, or a signal it fires: any script's handler may
    /// then move a child, rename it, or set an attribute or a tag.
    pub engine: bool,
    /// Entity structs some of whose things are removed.
    pub removed: HashSet<StructId>,
    /// Entity structs a loop goes over: `for mote in Mote`.
    pub looped: HashSet<StructId>,
    /// A call of a function value nobody can name: anything may change.
    pub all: bool,
    /// A run of a block given after a call, `await turn()`: what one of
    /// those blocks changes may change.
    pub given: bool,
    /// Function values called, by their type: what any of the program's that
    /// may be one of that type (`Types::may_run`) changes may change. And
    /// [`FOLLOWS`], for what follows a change.
    pub values: HashSet<TypeId>,
}

/// In `Effects::values`, in a type's place: the function values that run
/// again after a change they follow, a property's value among them, or a
/// screen's lines.
const FOLLOWS: TypeId = TypeId::MAX;

impl Effects {
    /// Adds `other`'s changes.
    pub fn add(&mut self, other: &Effects) {
        self.fields.extend(other.fields.iter().cloned());
        self.resized.extend(other.resized.iter().copied());
        self.items.extend(other.items.iter().copied());
        self.maps.extend(other.maps.iter().copied());
        self.key_removes.extend(other.key_removes.iter().copied());
        self.locals.extend(other.locals.iter().copied());
        self.calls.extend(other.calls.iter().copied());
        self.roblox |= other.roblox;
        self.yields |= other.yields;
        self.engine |= other.engine;
        self.removed.extend(other.removed.iter().copied());
        self.looped.extend(other.looped.iter().copied());
        self.all |= other.all;
        self.given |= other.given;
        self.values.extend(other.values.iter().copied());
    }

    /// Adds what a call changes. Where anything may change, the lists of
    /// what does say nothing more, and stay as they are.
    fn take(&mut self, called: &Effects) {
        if self.all || called.all {
            self.roblox |= called.roblox;
            self.yields |= called.yields;
            self.engine |= called.engine;
            self.given |= called.given;
            self.all = true;
        } else {
            self.add(called);
        }
    }

    /// Whether the code runs any but its own lines: a function, a handler,
    /// or whatever Roblox does.
    pub fn runs_others(&self) -> bool {
        self.roblox
            || self.yields
            || self.all
            || self.given
            || !self.values.is_empty()
            || !self.calls.is_empty()
    }

    /// Whether nothing at all changes: what it calls was asked too
    /// ([`Analysis::node`]).
    pub fn nothing(&self) -> bool {
        self.fields.is_empty()
            && self.resized.is_empty()
            && self.items.is_empty()
            && self.maps.is_empty()
            && self.key_removes.is_empty()
            && self.locals.is_empty()
            && self.removed.is_empty()
            && !(self.roblox || self.yields || self.engine || self.all || self.given)
    }

    /// Whether some thing of this entity struct may be removed.
    pub fn removes(&self, s: StructId) -> bool {
        self.all || self.removed.contains(&s)
    }

    pub fn sets_field(&self, s: StructId, f: Name) -> bool {
        self.all || self.fields.contains(&(s, f))
    }

    pub fn resizes(&self, list_ty: TypeId) -> bool {
        self.all || self.resized.contains(&list_ty)
    }

    pub fn sets_items(&self, list_ty: TypeId) -> bool {
        self.all || self.items.contains(&list_ty)
    }

    pub fn sets_map(&self, map_ty: TypeId) -> bool {
        self.all
            || self.maps.contains(&map_ty)
            || self.key_removes.iter().any(|&(t, _)| t == map_ty)
    }

    /// Whether a map of this type may change, besides `key` taken out of
    /// one: a loop over a map that only takes out the key it is on goes on
    /// over the rest as they were, since Luau's `next` passes a key set to
    /// nil, and needs no copy.
    pub fn sets_map_besides(&self, map_ty: TypeId, key: LocalId) -> bool {
        self.all
            || self.maps.contains(&map_ty)
            || self
                .key_removes
                .iter()
                .any(|&(t, k)| t == map_ty && k != key)
    }

    pub fn sets_local(&self, l: LocalId) -> bool {
        self.all || self.locals.contains(&l)
    }

    /// Whether an Instance's children, names, attributes or tags may change.
    pub fn moves_instances(&self) -> bool {
        self.all || self.engine || self.yields
    }
}

/// What one node does itself, its values aside, whatever it changes: the one
/// table for every pass that asks whether a value can move, be left out, or be
/// read again after it. [`Effects`] says which things change.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Does {
    /// Changes something, or runs or lets run code that may: a call, a push,
    /// a new Instance, a wait.
    pub changes: bool,
    /// Can stop with an error.
    pub stops: bool,
    /// Leaves the lines it is in: a `return`, a `break`, a `try`.
    pub leaves: bool,
    /// Asks Roblox or the runtime for something, and changes nothing.
    pub asks: bool,
}

impl Does {
    pub const NOTHING: Does = Does {
        changes: false,
        stops: false,
        leaves: false,
        asks: false,
    };
    const CHANGES: Does = Does {
        changes: true,
        ..Does::NOTHING
    };
    const STOPS: Does = Does {
        stops: true,
        ..Does::NOTHING
    };
    const LEAVES: Does = Does {
        leaves: true,
        ..Does::NOTHING
    };
    const ASKS: Does = Does {
        asks: true,
        ..Does::NOTHING
    };

    /// Whether its place among the lines around it counts: what can stop
    /// must not move over it, nor it over what can stop.
    pub fn in_order(self) -> bool {
        self.changes || self.stops || self.leaves
    }
}

/// What the node does itself. Every kind is named, with no `_`: a kind this
/// left out would count as doing nothing, and run in another order.
pub fn does(p: &Program, e: TExprId) -> Does {
    let stops_if = |stops: bool| if stops { Does::STOPS } else { Does::NOTHING };
    // Luau stops at a key that is NaN.
    let nan = |key: TypeId| matches!(p.types.get(key), Ty::Number | Ty::Any);
    match &p.expr(e).kind {
        gives_kinds!() => Does::NOTHING,
        asks_kinds!() => Does::ASKS,
        TExprKind::NewMap(_) | TExprKind::NewSet(_) => match p.types.get(p.expr(e).ty) {
            Ty::Map(k, _) | Ty::Set(k) => stops_if(nan(*k)),
            _ => Does::NOTHING,
        },
        // Reading a property can run engine code and stop; a struct's field
        // is only read, but an entity's stops when it is gone.
        TExprKind::Field(o, _) => match p.types.get(p.expr(*o).ty) {
            Ty::Struct(..) | Ty::Data(..) => Does::ASKS,
            Ty::Entity(s) if p.grouped.contains(s) => Does::ASKS,
            _ => Does::STOPS,
        },
        // An int's division by 0 stops, unless it is known never to be.
        TExprKind::Binary(BinOp::FloorDiv | BinOp::Mod, _, b)
            if p.expr(e).ty == crate::types::INT =>
        {
            let sure = matches!(p.expr(*b).kind, TExprKind::Number(n) if n != 0.0)
                || p.proven.nonzero.contains(&e);
            stops_if(!sure)
        }
        // Arithmetic on numbers only gives its value; on Roblox data types it
        // calls the engine, and a mistake stops.
        TExprKind::Binary(..) | TExprKind::Neg(_) => stops_if(!matches!(
            p.types.get(p.expr(e).ty),
            Ty::Int | Ty::Number | Ty::Moment | Ty::Bool | Ty::String | Ty::Rich
        )),
        TExprKind::ListIndex(..) => Does::STOPS,
        TExprKind::Child(_, s, i) => {
            let ty = p.structs[*s as usize].fields[*i as usize].1;
            if p.types.is_optional(ty) {
                Does::ASKS
            } else {
                Does::STOPS
            }
        }
        TExprKind::AsKidsSure(..) => Does::STOPS,
        TExprKind::Return(_)
        | TExprKind::Try(_)
        | TExprKind::TryCall(_)
        | TExprKind::Break(_)
        | TExprKind::Continue => Does::LEAVES,
        // Any call may change something, `math.floor` included: which ones
        // don't is for `Effects`.
        TExprKind::Call(..)
        | TExprKind::Method(..)
        | TExprKind::Static(..)
        | TExprKind::Builtin(..)
        | TExprKind::FireAll(..)
        | TExprKind::Catch(_)
        | TExprKind::ListFn(..) => Does::CHANGES,
        TExprKind::Remove(..)
        | TExprKind::Push(..)
        | TExprKind::Clear(_)
        | TExprKind::Retain(..)
        | TExprKind::Sort(..)
        | TExprKind::ListRemove(..)
        | TExprKind::Pop(_)
        | TExprKind::SetAdd(..) => Does::CHANGES,
        TExprKind::NewInstance(..)
        | TExprKind::SetAttr(..)
        | TExprKind::TagAdd(..)
        | TExprKind::TagRemove(..)
        | TExprKind::EntityAdd(..)
        | TExprKind::EntityRemove(..)
        | TExprKind::AssetOf(..)
        | TExprKind::Animate(..)
        | TExprKind::SavedTrade(..)
        | TExprKind::SavedSave(..)
        | TExprKind::SavedHold(..)
        | TExprKind::SavedAsk(..)
        | TExprKind::PlayerReset(_)
        | TExprKind::PlayerLifeReset(..)
        | TExprKind::Dirty(..)
        | TExprKind::Synced(_) => Does::CHANGES,
        // Any handler may run while they wait.
        TExprKind::AsKidsWait(..)
        | TExprKind::ChildWait(..)
        | TExprKind::AttrWait(..)
        | TExprKind::EventWait(_)
        | TExprKind::Play(..) => Does::CHANGES,
        // They run a function value now.
        TExprKind::Follow(..)
        | TExprKind::RowField(..)
        | TExprKind::Given(..)
        | TExprKind::Again(_)
        | TExprKind::Show(_)
        | TExprKind::ShowItem(..)
        | TExprKind::Remake { .. } => Does::CHANGES,
        // Only the head of a `for`, which walks what is there as it starts.
        TExprKind::Entities(_) => Does::NOTHING,
        TExprKind::Error => Does::CHANGES,
    }
}

/// Whether working out `e` could change anything: it calls something, changes
/// a list or a map, or has lines of its own.
pub fn may_change(p: &Program, e: TExprId) -> bool {
    let mut found = false;
    p.each_expr(e, &mut |x| {
        found |= does(p, x).changes || p.inner_blocks(x).any(|b| !b.stmts.is_empty());
    });
    found
}

/// Whether where `e` is worked out counts, among what else can change
/// something or stop: it may change something itself, stop, or leave.
pub fn acts(p: &Program, e: TExprId) -> bool {
    let mut found = false;
    p.each_expr(e, &mut |x| {
        found |= does(p, x).in_order() || p.inner_blocks(x).any(|b| !b.stmts.is_empty());
    });
    found
}

/// Names set in a function, a handler or a function value other than the one
/// that declares them: a call may set one while the line that reads it is
/// being worked out. Every other name is set only by its own function's
/// lines.
pub fn set_from_inside(p: &Program) -> HashSet<LocalId> {
    /// Each name's body, where a `let` declares it, and the bodies that set
    /// it: a body is counted as it is reached.
    #[derive(Default)]
    struct Bodies {
        count: usize,
        declared: HashMap<LocalId, usize>,
        set: Vec<(LocalId, usize)>,
    }
    fn own(p: &Program, b: &Block, out: &mut Bodies) {
        out.count += 1;
        block(p, b, out.count, out);
    }
    fn block(p: &Program, b: &Block, body: usize, out: &mut Bodies) {
        for s in &b.stmts {
            match s {
                TStmt::Let { local, .. } => {
                    out.declared.insert(*local, body);
                }
                TStmt::Assign {
                    place: Place::Local(l),
                    ..
                } => out.set.push((*l, body)),
                TStmt::While { body: b, .. }
                | TStmt::Range { body: b, .. }
                | TStmt::Each { body: b, .. } => block(p, b, body, out),
                TStmt::On { body: b, .. }
                | TStmt::After { body: b, .. }
                | TStmt::Spawn { body: b, .. }
                | TStmt::Client { body: b, .. }
                | TStmt::Defer { body: b, .. } => own(p, b, out),
                TStmt::Fn { .. } | TStmt::Expr { .. } | TStmt::Assign { .. } => {}
            }
            for e in stmt_roots(s) {
                expr(p, e, body, out);
            }
        }
        if let Some(t) = b.tail {
            expr(p, t, body, out);
        }
    }
    fn expr(p: &Program, e: TExprId, body: usize, out: &mut Bodies) {
        for c in p.children(e) {
            expr(p, c, body, out);
        }
        match &p.expr(e).kind {
            TExprKind::Closure { body: b, .. } => return own(p, b, out),
            TExprKind::Match { arms, .. } => {
                for g in arms.iter().filter_map(|a| a.guard) {
                    expr(p, g, body, out);
                }
            }
            _ => {}
        }
        for b in p.inner_blocks(e) {
            block(p, b, body, out);
        }
    }
    let mut found = Bodies::default();
    own(p, &p.body, &mut found);
    for f in &p.fns {
        own(p, &f.body, &mut found);
    }
    found
        .set
        .iter()
        .filter(|(l, body)| found.declared.get(l) != Some(body))
        .map(|(l, _)| *l)
        .collect()
}

/// Every function's and every handler's changes, with what they call and
/// what Roblox may run inside them.
pub struct Analysis {
    /// Changes, everything called included, as a caller sees them: without
    /// names of the code's own, and without what it calls. Code that reaches
    /// one another has the same.
    seen: Vec<Effects>,
    /// Each function's in `seen`.
    fns: Vec<usize>,
    /// What handlers that may run inside any call into Roblox can change.
    inside_calls: usize,
    /// What any handler at all can change, inside a call that yields.
    any_handler: usize,
    /// What the blocks given after calls change, any of which a block's run
    /// may be.
    given: usize,
    /// What a call of a function value of each type changes.
    values: HashMap<TypeId, usize>,
}

/// A block of code an event runs: a handler, a timer, a remote.
struct Entry<'a> {
    body: &'a Block,
    /// The game's own event it hears, whose calls run it.
    event: Option<FnId>,
    /// It runs only between steps, or inside a call that yields.
    between_steps: bool,
}

/// Which group each node is in, where nodes that reach one another by the
/// edges are one group, and the groups' number: each group's edges out of it
/// lead to groups before it (Tarjan's).
fn groups(edges: &[Vec<usize>]) -> (Vec<usize>, usize) {
    const NONE: usize = usize::MAX;
    let mut group = vec![NONE; edges.len()];
    let mut met = vec![NONE; edges.len()];
    // The first met of those a node reaches that are in no group yet.
    let mut low = vec![NONE; edges.len()];
    let mut open = Vec::new();
    let (mut order, mut made) = (0, 0);
    for start in 0..edges.len() {
        if met[start] != NONE {
            continue;
        }
        let mut path = vec![(start, 0)];
        while let Some((n, next)) = path.last_mut() {
            let n = *n;
            if *next == 0 {
                met[n] = order;
                low[n] = order;
                order += 1;
                open.push(n);
            }
            if let Some(&to) = edges[n].get(*next) {
                *next += 1;
                if met[to] == NONE {
                    path.push((to, 0));
                } else if group[to] == NONE {
                    low[n] = low[n].min(met[to]);
                }
                continue;
            }
            path.pop();
            if let Some(&(from, _)) = path.last() {
                low[from] = low[from].min(low[n]);
            }
            if low[n] == met[n] {
                while let Some(m) = open.pop() {
                    group[m] = made;
                    if m == n {
                        break;
                    }
                }
                made += 1;
            }
        }
    }
    (group, made)
}

/// What each node has once it has what those it reaches by the edges have
/// too, which `add` puts together: each group is done once, after those it
/// leads to.
pub fn with_reached<T: Default>(
    own: Vec<T>,
    edges: &[Vec<usize>],
    add: impl Fn(&mut T, &T),
) -> Vec<Arc<T>> {
    let (group, made) = groups(edges);
    let mut inside: Vec<Vec<usize>> = vec![Vec::new(); made];
    for (n, &g) in group.iter().enumerate() {
        inside[g].push(n);
    }
    let mut own: Vec<Option<T>> = own.into_iter().map(Some).collect();
    let mut done: Vec<Arc<T>> = Vec::with_capacity(made);
    for (g, inside) in inside.iter().enumerate() {
        let mut out = T::default();
        let mut to: Vec<usize> = Vec::new();
        for (i, &n) in inside.iter().enumerate() {
            let its = own[n].take().expect("each node is in one group");
            if i == 0 {
                out = its;
            } else {
                add(&mut out, &its);
            }
            to.extend(edges[n].iter().map(|&m| group[m]).filter(|&m| m != g));
        }
        to.sort_unstable();
        to.dedup();
        for m in to {
            add(&mut out, &done[m]);
        }
        done.push(Arc::new(out));
    }
    group.iter().map(|&g| done[g].clone()).collect()
}

/// Which nodes reach one that `is` says by the edges, or are one.
pub fn reaching(edges: &[Vec<usize>], is: impl Fn(usize) -> bool) -> Vec<bool> {
    let mut back: Vec<Vec<usize>> = vec![Vec::new(); edges.len()];
    for (n, to) in edges.iter().enumerate() {
        for &m in to {
            back[m].push(n);
        }
    }
    let mut todo: Vec<usize> = (0..edges.len()).filter(|&n| is(n)).collect();
    let mut found = vec![false; edges.len()];
    while let Some(n) = todo.pop() {
        if !std::mem::replace(&mut found[n], true) {
            todo.extend(back[n].iter().copied());
        }
    }
    found
}

impl Analysis {
    pub fn new(p: &Program) -> Analysis {
        let direct: Vec<Effects> = p.fns.iter().map(|f| direct_block(p, &f.body)).collect();
        let mut entries = Vec::new();
        let blocks = all_blocks(p);
        for b in &blocks {
            for s in &b.stmts {
                match s {
                    TStmt::On { signal, body, .. } => entries.push(Entry {
                        body,
                        event: match p.expr(*signal).kind {
                            TExprKind::Fn(f) if p.fns[f as usize].event => Some(f),
                            _ => None,
                        },
                        between_steps: between_steps(p, *signal),
                    }),
                    TStmt::After { body, .. } => entries.push(Entry {
                        body,
                        event: None,
                        between_steps: true,
                    }),
                    // After its first wait, a `spawn` block goes on whenever
                    // what it waits for comes: between steps, when that is
                    // only the clock (`task.wait`) and the blocks it runs,
                    // which are entries of their own.
                    TStmt::Spawn { body, .. } => entries.push(Entry {
                        body,
                        event: None,
                        between_steps: on_the_clock(p, body),
                    }),
                    _ => {}
                }
            }
        }
        // What ends a thread, `life.end()`, runs its `defer`s before it is
        // done: they run inside a call, wherever the lines around them do.
        for b in &blocks {
            for s in &b.stmts {
                if let TStmt::Defer { body, .. } = s {
                    entries.push(Entry {
                        body,
                        event: None,
                        between_steps: false,
                    });
                }
            }
        }
        // The lines given after a call, `every(5) { ... }`, run as a timer's
        // do: between steps, or inside a call that yields.
        let first_given = entries.len();
        let mut given: Vec<TExprId> = p.blocks.keys().copied().collect();
        given.sort();
        for e in given {
            if let TExprKind::Closure { body, .. } = &p.expr(e).kind {
                entries.push(Entry {
                    body,
                    event: None,
                    between_steps: true,
                });
            }
        }
        // A function given to Roblox runs whenever Roblox says, `task.delay`'s
        // between steps, and a coroutine's inside `coroutine.resume`.
        for x in &p.exprs {
            let between_steps =
                matches!(&x.kind, TExprKind::Static(path, _) if !path.starts_with("coroutine."));
            for f in handed(p, x) {
                let body = match &p.expr(f).kind {
                    TExprKind::Closure { body, .. } => body,
                    TExprKind::Fn(g) => &p.fns[*g as usize].body,
                    _ => continue,
                };
                entries.push(Entry {
                    body,
                    event: None,
                    between_steps,
                });
            }
        }
        // The top level, a `client` block and a test go on after a wait of
        // their own as a `spawn` block does: `await task.wait(1)`, then
        // `foes.push(foe)`, while another thread's loop waits too.
        let first_line = entries.len();
        let heard = p.exprs.iter().any(|x| match &x.kind {
            TExprKind::EventWait(signal) => !between_steps(p, *signal),
            TExprKind::Static(path, _) => path == "coroutine.yield",
            _ => false,
        });
        let clients = blocks.iter().flat_map(|b| &b.stmts);
        let clients = clients.filter_map(|s| match s {
            TStmt::Client { body, .. } => Some(body),
            _ => None,
        });
        let tests = p.fns.iter().filter(|f| f.test.is_some()).map(|f| &f.body);
        for body in std::iter::once(&p.body).chain(clients).chain(tests) {
            entries.push(Entry {
                body,
                event: None,
                between_steps: !heard,
            });
        }
        let entry_direct: Vec<Effects> = entries.iter().map(|e| direct_block(p, e.body)).collect();
        // Remote functions run when a message arrives, between steps; they are
        // in `fns` already, and named here as entries too.
        // So does a `pub` function that Luau code in the place calls.
        let mut outside: Vec<FnId> = (0..p.fns.len() as FnId)
            .filter(|&f| {
                let f = &p.fns[f as usize];
                f.remote != Remote::No || f.ruling.is_some()
            })
            .collect();
        for x in &p.exports {
            let methods = x.methods.iter().flat_map(|(_, m)| m);
            outside.extend(x.fns.iter().chain(methods).map(|(_, f)| *f));
        }
        // Whoever calls a function needs neither its own names nor which
        // functions it calls: only what else it changes.
        let from_inside = set_from_inside(p);
        let seen_from_outside = |direct: &Effects| Effects {
            calls: HashSet::default(),
            values: HashSet::default(),
            locals: (direct.locals.iter().copied())
                .filter(|l| from_inside.contains(l))
                .collect(),
            ..direct.clone()
        };
        let (closures, named) = function_values(p);
        let (closure_types, closure_direct): (Vec<TypeId>, Vec<Effects>) =
            closures.into_iter().unzip();
        // Each type a function value is called by.
        let codes = || direct.iter().chain(&entry_direct).chain(&closure_direct);
        let mut called: Vec<TypeId> = codes().flat_map(|d| d.values.iter().copied()).collect();
        called.sort_unstable();
        called.dedup();
        // What runs what: each function, handler and function value written
        // in place, then each type called, and what Roblox and `given` run.
        let entry_at = p.fns.len();
        let closure_at = entry_at + entries.len();
        let type_at = closure_at + closure_types.len();
        let inside_calls = type_at + called.len();
        let any_handler = inside_calls + 1;
        let given = inside_calls + 2;
        let mut nodes: Vec<Effects> = codes().map(seen_from_outside).collect();
        nodes.resize(given + 1, Effects::default());
        // A function nobody can name may run whenever Roblox runs one.
        let unknown = p.exprs.iter().any(|x| hands_unknown(p, x));
        nodes[inside_calls].all = unknown;
        nodes[any_handler].all = unknown;
        let type_node = |t: &TypeId| type_at + called.binary_search(t).unwrap();
        let mut runs: Vec<Vec<usize>> = codes()
            .map(|d| {
                let mut to: Vec<usize> = d.calls.iter().map(|&f| f as usize).collect();
                to.extend(d.values.iter().map(type_node));
                to.extend(d.roblox.then_some(inside_calls));
                to.extend(d.yields.then_some(any_handler));
                to.extend(d.given.then_some(given));
                to
            })
            .collect();
        runs.resize(given + 1, Vec::new());
        // A call of a function value runs those of the program that may be
        // of its type, or another's that can change anything.
        let put = put_in(p);
        let others = unknown_values(p, &put);
        let closure_types = closure_types.iter().enumerate();
        let named = named.iter().map(|(t, f)| (*f as usize, t));
        let values: Vec<(usize, &TypeId)> = (closure_types.map(|(i, t)| (closure_at + i, t)))
            .chain(named)
            .collect();
        for t in &called {
            let at = type_node(t);
            nodes[at].all = others.may_be(p, &put, *t);
            let may = |ty: &TypeId| {
                ty == t || *ty != FOLLOWS && *t != FOLLOWS && p.types.may_run(*ty, *t, &put)
            };
            runs[at].extend(values.iter().filter(|(_, ty)| may(ty)).map(|(v, _)| *v));
        }
        runs[any_handler].extend(outside.iter().map(|&f| f as usize));
        for (i, e) in entries.iter().enumerate().take(first_line) {
            let at = entry_at + i;
            runs[any_handler].push(at);
            if !e.between_steps {
                runs[inside_calls].push(at);
            }
            // A call of the event runs every handler that hears it.
            if let Some(f) = e.event {
                runs[f as usize].push(at);
            }
            if i >= first_given {
                runs[given].push(at);
            }
        }
        // The top level and the like go on after a wait only if they wait.
        let mut lines: Vec<usize> = (first_line..entries.len()).collect();
        while !lines.is_empty() {
            let yields = reaching(&runs, |n| nodes[n].yields);
            let (wait, rest): (Vec<usize>, Vec<usize>) =
                lines.iter().partition(|&&i| yields[entry_at + i]);
            if wait.is_empty() {
                break;
            }
            for i in wait {
                runs[any_handler].push(entry_at + i);
                if !entries[i].between_steps {
                    runs[inside_calls].push(entry_at + i);
                }
            }
            lines = rest;
        }
        let (group, made) = groups(&runs);
        let mut inside: Vec<Vec<usize>> = vec![Vec::new(); made];
        for (n, &g) in group.iter().enumerate() {
            inside[g].push(n);
        }
        let mut seen: Vec<Effects> = Vec::with_capacity(made);
        for (g, inside) in inside.iter().enumerate() {
            let mut out = Effects::default();
            let mut to: Vec<usize> = Vec::new();
            for &n in inside {
                out.take(&nodes[n]);
                to.extend(runs[n].iter().map(|&m| group[m]).filter(|&m| m != g));
            }
            to.sort_unstable();
            to.dedup();
            for m in to {
                out.take(&seen[m]);
            }
            seen.push(out);
        }
        Analysis {
            seen,
            fns: group[..entry_at].to_vec(),
            inside_calls: group[inside_calls],
            any_handler: group[any_handler],
            given: group[given],
            values: called.iter().map(|t| (*t, group[type_node(t)])).collect(),
        }
    }

    /// Direct changes, with what the calls among them change.
    fn resolve(&self, direct: &Effects) -> Effects {
        let mut out = direct.clone();
        for &f in &direct.calls {
            out.take(&self.seen[self.fns[f as usize]]);
        }
        if direct.roblox {
            out.take(&self.seen[self.inside_calls]);
        }
        if direct.yields {
            out.take(&self.seen[self.any_handler]);
        }
        if direct.given {
            out.take(&self.seen[self.given]);
        }
        for t in &direct.values {
            match self.values.get(t) {
                Some(&v) => out.take(&self.seen[v]),
                // A call the passes wrote since.
                None => out.all = true,
            }
        }
        out
    }

    /// Whether what `direct` changes, or what the calls among it change, is
    /// something `ends` says: as asking it of [`Analysis::resolve`]'s answer,
    /// and nothing is put together for it. `ends` must say yes where anything
    /// may change, and to a sum of changes when it does to one of them.
    fn any(&self, direct: &Effects, ends: &impl Fn(&Effects) -> bool) -> bool {
        let seen = |i: usize| ends(&self.seen[i]);
        ends(direct)
            || direct.calls.iter().any(|&f| seen(self.fns[f as usize]))
            || direct.roblox && seen(self.inside_calls)
            || direct.yields && seen(self.any_handler)
            || direct.given && seen(self.given)
            // A type it doesn't know is of a call the passes wrote since.
            || (direct.values.iter()).any(|t| self.values.get(t).is_none_or(|&v| seen(v)))
    }

    /// What running a block can change.
    pub fn block(&self, p: &Program, b: &Block) -> Effects {
        self.resolve(&direct_block(p, b))
    }

    /// What running a statement can change.
    pub fn stmt(&self, p: &Program, s: &TStmt) -> Effects {
        let mut d = Effects::default();
        direct_stmt(p, s, &mut d);
        self.resolve(&d)
    }

    /// What working out an expression can change, the blocks inside it
    /// included.
    pub fn expr(&self, p: &Program, e: TExprId) -> Effects {
        let mut d = Effects::default();
        direct_expr(p, e, &mut d);
        self.resolve(&d)
    }

    /// What a function given as a value, `names.retain(f)`'s, can change each
    /// time it runs.
    pub fn given(&self, p: &Program, f: TExprId) -> Effects {
        let mut d = Effects::default();
        match &p.expr(f).kind {
            TExprKind::Closure { body, .. } => return self.block(p, body),
            TExprKind::Fn(g) => {
                d.calls.insert(*g);
            }
            _ => runs_value(p, f, &mut d),
        }
        self.resolve(&d)
    }

    /// What one expression node does itself, without its children: the call
    /// or the change it makes.
    pub fn node(&self, p: &Program, e: TExprId) -> Effects {
        let mut d = Effects::default();
        node(p, e, &mut d);
        self.resolve(&d)
    }

    /// What the write of an assignment does itself, its values aside.
    pub fn write(&self, p: &Program, place: &Place) -> Effects {
        let mut d = Effects::default();
        write(p, place, &mut d);
        self.resolve(&d)
    }

    /// Whether one expression node does itself, without its children, what
    /// `ends` says ([`Analysis::any`]): the call or the change it makes.
    pub fn node_does(&self, p: &Program, e: TExprId, ends: impl Fn(&Effects) -> bool) -> bool {
        let mut d = Effects::default();
        node(p, e, &mut d);
        self.any(&d, &ends)
    }

    /// The same of the write of an assignment, its values aside.
    pub fn write_does(&self, p: &Program, place: &Place, ends: impl Fn(&Effects) -> bool) -> bool {
        let mut d = Effects::default();
        write(p, place, &mut d);
        self.any(&d, &ends)
    }
}

/// What the program's code changes anywhere, each block by itself, calls
/// aside: every function, handler and function value is a block of its own,
/// so a list, name or field this doesn't hold is never changed once made.
pub fn anywhere(p: &Program) -> Effects {
    let mut out = Effects::default();
    for b in all_blocks(p) {
        out.add(&direct_block(p, b));
    }
    if !out.values.is_empty() {
        let put = put_in(p);
        let others = unknown_values(p, &put);
        out.all |= out.values.iter().any(|&t| others.may_be(p, &put, t));
    }
    out
}

/// A function value written in place: its type, and what it changes.
type Written = (TypeId, Effects);

/// The program's function values: those written in place, and its functions
/// given by name, with their types. Those a list's `retain` and the like run
/// where they are written are no values, and one that runs again after a
/// change has [`FOLLOWS`] for a type.
fn function_values(p: &Program) -> (Vec<Written>, Vec<(TypeId, FnId)>) {
    let mut ran: HashSet<TExprId> = HashSet::default();
    let mut follow: HashSet<TExprId> = HashSet::default();
    for x in &p.exprs {
        match &x.kind {
            TExprKind::Follow(_, f)
            | TExprKind::RowField(_, f)
            | TExprKind::Given(_, f)
            | TExprKind::Again(f) => {
                follow.insert(*f);
            }
            TExprKind::Remake { body, part, .. } => {
                follow.insert(*body);
                follow.extend(part);
            }
            TExprKind::Call(f, _) => {
                ran.insert(*f);
            }
            TExprKind::Retain(_, f) | TExprKind::Sort(_, f) | TExprKind::ListFn(_, _, f) => {
                ran.insert(*f);
            }
            _ => {}
        }
    }
    let mut closures = Vec::new();
    let mut named = Vec::new();
    for (e, x) in p.exprs.iter().enumerate() {
        if ran.contains(&(e as TExprId)) {
            continue;
        }
        let ty = if follow.contains(&(e as TExprId)) {
            FOLLOWS
        } else {
            x.ty
        };
        match &x.kind {
            // What runs a block given after a call is told by `given`.
            TExprKind::Closure { .. } if matches!(p.types.get(x.ty), Ty::Block(_)) => {}
            TExprKind::Closure { body, .. } => closures.push((ty, direct_block(p, body))),
            // It sends a message; the other side runs it later.
            TExprKind::Fn(f) if p.fns[*f as usize].remote != Remote::No => {
                let sends = Effects {
                    roblox: true,
                    engine: true,
                    ..Effects::default()
                };
                closures.push((ty, sends));
            }
            TExprKind::Fn(f) => named.push((ty, *f)),
            _ => {}
        }
    }
    (closures, named)
}

/// Function values that may be another's than the program's own
/// ([`function_values`]) and can change anything, by their types.
#[derive(Default)]
struct Others {
    /// Any may be.
    any: bool,
    types: HashSet<TypeId>,
}

impl Others {
    /// Whether a call of a function value of this type may run one.
    fn may_be(&self, p: &Program, put: &HashSet<TypeId>, called: TypeId) -> bool {
        self.any || called != FOLLOWS && self.types.iter().any(|&t| p.types.may_run(t, called, put))
    }
}

/// Those that come from a Luau package, from Luau code that calls a `pub`
/// function of the game's, from Roblox, or out of an `any`. All others are
/// the program's own.
fn unknown_values(p: &Program, put: &HashSet<TypeId>) -> Others {
    let mut out = Others::default();
    let api = api();
    out.any = api.libraries.iter().any(|l| l.package) || api.datatypes.iter().any(|d| d.package);
    if out.any {
        return out;
    }
    for x in &p.exports {
        let methods = x.methods.iter().flat_map(|(_, m)| m);
        for (_, f) in x.fns.iter().chain(methods) {
            let f = &p.fns[*f as usize];
            let takes = f.params.iter().map(|&l| p.locals[l as usize].ty);
            // What it gives back, Luau can put one in.
            for ty in takes.chain([f.ret]) {
                Holds::new(p, true, &mut out.types).of(ty);
            }
        }
    }
    let mut hidden = false;
    for ty in p.types.any_as() {
        Holds::new(p, false, &mut out.types).of(ty);
        hidden |= p.types.has_param(ty);
    }
    // An `any` used as a `T` comes out as what was put in the `T`'s place.
    if hidden {
        for &ty in put {
            Holds::new(p, false, &mut out.types).of(ty);
        }
    }
    for x in &p.exprs {
        let own = match &x.kind {
            // Luau's `table` gives back what it was given.
            TExprKind::Static(path, _) => path.starts_with("table.") || path.starts_with("rivet_"),
            TExprKind::Method(..) => false,
            TExprKind::Field(o, _) => {
                let o = p.types.strip_optional(p.expr(*o).ty);
                matches!(p.types.get(o), Ty::Struct(..) | Ty::Entity(_))
            }
            _ => true,
        };
        if !own {
            Holds::new(p, false, &mut out.types).of(x.ty);
        }
    }
    out
}

/// The types put in the place of a type parameter anywhere: `int` in
/// `Signal[int]`, and in a call of a generic function with an int. Another
/// type parameter there has its own.
fn put_in(p: &Program) -> HashSet<TypeId> {
    fn learn(p: &Program, want: TypeId, have: TypeId, out: &mut HashSet<TypeId>) {
        let mut all = |a: &[TypeId], b: &[TypeId]| {
            for (&a, &b) in a.iter().zip(b) {
                learn(p, a, b, out);
            }
        };
        match (p.types.get(want), p.types.get(have)) {
            (Ty::Param(_), _) => {
                out.insert(have);
            }
            (Ty::Optional(a), Ty::Optional(b))
            | (Ty::List(a), Ty::List(b))
            | (Ty::Set(a), Ty::Set(b)) => all(&[*a], &[*b]),
            // `T?` with a `T` that can be nil is that `T`.
            (Ty::Optional(a), _) => all(&[*a], &[have]),
            (Ty::Map(a, c), Ty::Map(b, d)) | (Ty::Result(a, c), Ty::Result(b, d)) => {
                all(&[*a, *c], &[*b, *d]);
            }
            (Ty::Tuple(a), Ty::Tuple(b))
            | (Ty::Block(a), Ty::Block(b))
            | (Ty::Signal(a, _), Ty::Signal(b, _)) => all(a, b),
            (Ty::Fn(a, r), Ty::Fn(b, q)) => {
                all(a, b);
                all(&[*r], &[*q]);
            }
            _ => {}
        }
    }
    let mut out: HashSet<TypeId> = p.types.given_to_params().collect();
    for x in &p.exprs {
        if let TExprKind::Call(f, _) = &x.kind
            && let TExprKind::Fn(g) = p.expr(*f).kind
            && let Ty::Fn(ps, r) = p.types.get(p.expr(*f).ty)
        {
            let g = &p.fns[g as usize];
            for (&l, &have) in g.params.iter().zip(ps) {
                learn(p, p.locals[l as usize].ty, have, &mut out);
            }
            learn(p, g.ret, *r, &mut out);
        }
    }
    out.retain(|&t| !matches!(p.types.get(p.types.strip_optional(t)), Ty::Param(_)));
    out
}

/// Finds the types of the function values a value of a type may hold.
struct Holds<'a> {
    p: &'a Program,
    found: &'a mut HashSet<TypeId>,
    /// Only what Luau code can make from what the game's files give it:
    /// functions, and the structs and enums that are `pub`.
    luau: bool,
    seen: HashSet<TypeId>,
}

impl<'a> Holds<'a> {
    fn new(p: &'a Program, luau: bool, found: &'a mut HashSet<TypeId>) -> Holds<'a> {
        let seen = HashSet::default();
        Holds {
            p,
            found,
            luau,
            seen,
        }
    }

    fn of(&mut self, ty: TypeId) {
        if !self.seen.insert(ty) {
            return;
        }
        let p = self.p;
        match p.types.get(ty) {
            Ty::Fn(_, r) => {
                self.found.insert(ty);
                self.of(*r);
            }
            Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => self.of(*t),
            Ty::Map(k, v) | Ty::Result(k, v) => self.all(&[*k, *v]),
            Ty::Tuple(ts) => self.all(ts),
            Ty::Struct(s, ts) => {
                self.all(ts);
                if !self.luau || p.exports.iter().any(|x| x.structs.contains(s)) {
                    for (_, t, _) in &p.structs[*s as usize].fields {
                        self.of(*t);
                    }
                }
            }
            Ty::OwnEnum(e, ts) => {
                self.all(ts);
                if !self.luau || p.exports.iter().any(|x| x.enums.contains(e)) {
                    for (_, t) in p.enums[*e as usize].cases.iter().flat_map(|c| &c.fields) {
                        self.of(*t);
                    }
                }
            }
            _ => {}
        }
    }

    fn all(&mut self, ts: &[TypeId]) {
        for &t in ts {
            self.of(t);
        }
    }
}

/// A call of a function value: one of the program's own, or anything when
/// its type doesn't say it is a function.
fn runs_value(p: &Program, f: TExprId, d: &mut Effects) {
    let ty = p.types.strip_optional(p.expr(f).ty);
    match p.types.get(ty) {
        Ty::Fn(..) => {
            d.values.insert(ty);
        }
        _ => d.all = true,
    }
}

/// Every block of the program, function bodies, handlers and the blocks
/// inside expressions included.
pub fn all_blocks(p: &Program) -> Vec<&Block> {
    let mut out = blocks_within(p, &p.body);
    for f in &p.fns {
        out.extend(blocks_within(p, &f.body));
    }
    out
}

/// A block and every block inside it, those inside expressions included,
/// but not the bodies of functions it declares.
pub fn blocks_within<'a>(p: &'a Program, b: &'a Block) -> Vec<&'a Block> {
    fn walk<'a>(p: &'a Program, b: &'a Block, out: &mut Vec<&'a Block>) {
        out.push(b);
        for s in &b.stmts {
            match s {
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. }
                | TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } => walk(p, body, out),
                TStmt::Fn { .. }
                | TStmt::Let { .. }
                | TStmt::Expr { .. }
                | TStmt::Assign { .. } => {}
            }
            for e in stmt_roots(s) {
                expr_blocks(p, e, out);
            }
        }
        if let Some(t) = b.tail {
            expr_blocks(p, t, out);
        }
    }
    fn expr_blocks<'a>(p: &'a Program, e: TExprId, out: &mut Vec<&'a Block>) {
        for c in p.children(e) {
            expr_blocks(p, c, out);
        }
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for arm in arms {
                if let Some(g) = arm.guard {
                    expr_blocks(p, g, out);
                }
            }
        }
        for b in p.inner_blocks(e) {
            walk(p, b, out);
        }
    }
    let mut out = Vec::new();
    walk(p, b, &mut out);
    out
}

/// The expressions a statement holds directly, in the order they run.
pub fn stmt_roots(s: &TStmt) -> Kids {
    match s {
        TStmt::Let { value, .. } => Kids::of([*value]),
        TStmt::Expr { expr, .. } => Kids::of([*expr]),
        TStmt::Assign { place, value, .. } => Kids::set(place, *value),
        TStmt::While { cond, .. } => Kids::of([*cond]),
        TStmt::Range { from, to, .. } => Kids::of([*from, *to]),
        TStmt::Each { list, .. } => Kids::of([*list]),
        TStmt::On { signal, until, .. } => std::iter::once(*signal).chain(*until).collect(),
        TStmt::After { delay, until, .. } => std::iter::once(*delay).chain(*until).collect(),
        TStmt::Spawn { until, .. } => until.iter().copied().collect(),
        TStmt::Fn { .. } | TStmt::Client { .. } | TStmt::Defer { .. } => Kids::NONE,
    }
}

/// The functions a call gives to code that isn't Rivet's: `string.gsub`'s,
/// `task.delay`'s, `UpdateAsync`'s.
pub fn handed<'a>(p: &'a Program, x: &'a TExpr) -> impl Iterator<Item = TExprId> + 'a {
    let args: &[TExprId] = match &x.kind {
        TExprKind::Static(_, args) | TExprKind::Method(_, _, args) => args,
        _ => &[],
    };
    args.iter().copied().filter(|&a| {
        let ty = p.types.strip_optional(p.expr(a).ty);
        matches!(p.types.get(ty), Ty::Fn(..))
    })
}

/// Whether a call runs a Luau package's code.
pub fn in_package(p: &Program, e: TExprId) -> bool {
    let api = api();
    match &p.expr(e).kind {
        TExprKind::Method(o, _, _) => {
            matches!(p.types.get(p.expr(*o).ty), Ty::Data(d, _) if api.datatypes[*d as usize].package)
        }
        TExprKind::Static(path, _) => api
            .library_index
            .get(path.split('.').next().unwrap())
            .is_some_and(|&l| api.libraries[l].package),
        _ => false,
    }
}

/// Whether a call gives Luau's library or Roblox a value of type `any` that
/// may be a function, as `task.spawn(f)` does with `let f: any`: what it
/// changes, nobody can say.
fn hands_unknown(p: &Program, x: &TExpr) -> bool {
    let unknown = |a: &TExprId| matches!(p.types.get(p.expr(*a).ty), Ty::Any);
    match &x.kind {
        TExprKind::Static(path, args) => match path.split('.').next().unwrap() {
            "task" | "coroutine" => {
                args.first().is_some_and(unknown) || {
                    path == "task.delay" && args.get(1).is_some_and(unknown)
                }
            }
            "string" => path == "string.gsub" && args.get(2).is_some_and(unknown),
            _ => false,
        },
        TExprKind::Method(o, name, args) if args.iter().any(unknown) => {
            let sig = p.types.class_of(p.expr(*o).ty).and_then(|c| {
                match api().member(c as usize, name) {
                    Some((_, Member::Method(sig))) => Some(sig),
                    _ => None,
                }
            });
            sig.is_some_and(|sig| {
                args.iter().zip(&sig.params).any(|(a, param)| {
                    let name = param.name.to_lowercase();
                    unknown(a)
                        && ["func", "callback", "handler"]
                            .iter()
                            .any(|w| name.contains(w))
                })
            })
        }
        _ => false,
    }
}

/// Whether a `spawn` block waits only on the clock, `task.wait`, and on the
/// blocks given after calls that it runs, which are entries of their own:
/// then it goes on only between steps, as a timer does.
fn on_the_clock(p: &Program, body: &Block) -> bool {
    let mut clock = true;
    p.each_expr_in_block(body, &mut |e| {
        let mut d = Effects::default();
        node(p, e, &mut d);
        let timer = matches!(&p.expr(e).kind, TExprKind::Static(path, _) if path == "task.wait");
        if d.all || !d.values.is_empty() || (d.yields && !timer) || !d.calls.is_empty() {
            clock = false;
        }
    });
    clock
}

/// Whether an event is one Roblox fires only between steps, never inside a
/// script's call that does not yield.
fn between_steps(p: &Program, signal: TExprId) -> bool {
    let api = api();
    match &p.expr(signal).kind {
        TExprKind::SavedLoaded(_)
        | TExprKind::SavedNotLoaded(_)
        | TExprKind::PlayerAdded(_)
        | TExprKind::PlayerLife(_) => true,
        // A handler of the game's own event runs inside its call, which
        // counts it (`Analysis::new`), and after a wait as any handler does.
        TExprKind::Fn(f) if p.fns[*f as usize].event => true,
        // An input struct's action arrives through a remote, or from the
        // engine's input, between steps.
        TExprKind::InputSignal(..) => true,
        // A player's `Presence` is the engine's to set, as their connection
        // comes in, between steps: no script can (`readonly` in the API).
        TExprKind::Method(o, m, args) if m == "GetPropertyChangedSignal" => {
            p.types
                .class_of(p.expr(*o).ty)
                .is_some_and(|c| api.class("Player").is_some_and(|k| api.is_a(c as usize, k)))
                && matches!(args.as_slice(), [a] if matches!(&p.expr(*a).kind, TExprKind::String(s) if s == "Presence"))
        }
        TExprKind::Field(o, event) => {
            let Some(c) = p.types.class_of(p.expr(*o).ty) else {
                return false;
            };
            let c = c as usize;
            let class = |name: &str| api.class(name).is_some_and(|k| api.is_a(c, k));
            (class("RunService")
                && matches!(
                    event.as_str(),
                    "Heartbeat"
                        | "Stepped"
                        | "RenderStepped"
                        | "PreRender"
                        | "PreAnimation"
                        | "PreSimulation"
                        | "PostSimulation"
                ))
                || class("UserInputService")
                || (class("BasePart") && matches!(event.as_str(), "Touched" | "TouchEnded"))
                || (class("Players") && event == "PlayerAdded")
                || (class("RemoteEvent")
                    && matches!(event.as_str(), "OnServerEvent" | "OnClientEvent"))
        }
        _ => false,
    }
}

/// Whether an `on` only begins to listen: to Roblox's own event, the game's
/// own, an input struct's action, `part.entered`, which is tested each frame,
/// or a save's loading. The rest are Rivet's, and run the block at once for
/// what is there already.
pub fn only_listens(p: &Program, signal: TExprId) -> bool {
    match &p.expr(signal).kind {
        TExprKind::Field(o, _) => p.types.class_of(p.expr(*o).ty).is_some(),
        TExprKind::Fn(f) => p.fns[*f as usize].event,
        TExprKind::InputSignal(..) => true,
        TExprKind::SavedLoaded(_) | TExprKind::SavedNotLoaded(_) | TExprKind::PlayerLife(_) => true,
        TExprKind::Static(path, _) => path == "rivet_entered",
        _ => false,
    }
}

pub fn direct_block(p: &Program, b: &Block) -> Effects {
    let mut d = Effects::default();
    for s in &b.stmts {
        direct_stmt(p, s, &mut d);
    }
    if let Some(t) = b.tail {
        direct_expr(p, t, &mut d);
    }
    d
}

fn direct_stmt(p: &Program, s: &TStmt, d: &mut Effects) {
    for e in stmt_roots(s) {
        direct_expr(p, e, d);
    }
    match s {
        TStmt::Assign { place, .. } => write(p, place, d),
        // A `defer` runs before the function it is in is done.
        TStmt::While { body, .. }
        | TStmt::Range { body, .. }
        | TStmt::Each { body, .. }
        | TStmt::Defer { body, .. } => {
            d.add(&direct_block(p, body));
        }
        // A `spawn` block starts now and runs until its first wait.
        TStmt::Spawn { body, .. } => {
            d.roblox = true;
            d.add(&direct_block(p, body));
        }
        // So does a handler of what is there already: `on life.ended` of a
        // life that has ended, `on Rock.added` for each Rock there is. Each
        // runs on its own thread, so a wait in it holds up nothing here.
        TStmt::On { signal, body, .. } if !only_listens(p, *signal) => {
            let mut run = direct_block(p, body);
            run.yields = false;
            run.roblox = true;
            d.add(&run);
        }
        // Any other handler or a timer runs later, not here; a function runs
        // when called; a client block runs on another machine.
        TStmt::On { .. }
        | TStmt::After { .. }
        | TStmt::Fn { .. }
        | TStmt::Client { .. }
        | TStmt::Let { .. }
        | TStmt::Expr { .. } => {}
    }
}

fn write(p: &Program, place: &Place, d: &mut Effects) {
    match place {
        Place::Local(l) => {
            d.locals.insert(*l);
        }
        Place::Field(o, f) => match p.types.get(p.expr(*o).ty) {
            Ty::Struct(s, _) | Ty::Entity(s) => {
                d.fields.insert((*s, *f));
            }
            // Setting a property fires its `Changed`.
            _ => {
                d.roblox = true;
                d.engine = true;
            }
        },
        Place::Index(m, _) => d.maps.extend(known_by(p, *m)),
        Place::ListIndex(l, _) => d.items.extend(known_by(p, *l)),
    }
}

/// The types a list, map or set that code changes may be known by.
fn known_by(p: &Program, table: TExprId) -> impl Iterator<Item = TypeId> + '_ {
    p.types.known_by(p.types.strip_optional(p.expr(table).ty))
}

/// Every expression that may run on this side: those of its own names and of
/// both sides', and those of the functions they reach.
pub fn runs_on(p: &Program, side: Side) -> HashSet<TExprId> {
    let here = |s: Side| s == Side::Both || s == side;
    let mut todo: Vec<TExprId> = Vec::new();
    for s in &p.body.stmts {
        let own = match s {
            TStmt::Client { .. } => Side::Client,
            TStmt::Let { local, .. } => p.locals[*local as usize].side,
            TStmt::Fn { f, .. } => match p.fns[*f as usize].side {
                // Where it is called.
                Side::Both => continue,
                own => own,
            },
            _ => Side::Server,
        };
        if here(own) {
            p.each_expr_in_stmt(s, &mut |e| todo.push(e));
        }
    }
    let mut out: HashSet<TExprId> = HashSet::default();
    let mut fns: HashSet<FnId> = HashSet::default();
    while let Some(e) = todo.pop() {
        out.insert(e);
        if let TExprKind::Fn(g) = p.expr(e).kind
            && here(p.fns[g as usize].side)
            && fns.insert(g)
        {
            p.each_expr_in_block(&p.fns[g as usize].body, &mut |e| todo.push(e));
        }
    }
    out
}

/// The list, map or buffer a call into Luau or Roblox changes of what it is
/// given: `table.insert(list, item)`, and `random.Shuffle(list)`, the only
/// method of Roblox's that does.
pub fn changes_given(p: &Program, e: TExprId) -> Option<TExprId> {
    match &p.expr(e).kind {
        TExprKind::Static(path, args) => library_changes(path, args),
        TExprKind::Method(o, name, args) if name == "Shuffle" => {
            let ty = p.types.strip_optional(p.expr(*o).ty);
            let random = |d: u32| api().datatypes[d as usize].name == "Random";
            let shuffles = matches!(p.types.get(ty), Ty::Data(d, _) if random(*d));
            args.first().copied().filter(|_| shuffles)
        }
        _ => None,
    }
}

/// The list, map or buffer a call of Luau's library changes: the one it is
/// given first, but for `table.move`, which may be given another to put into.
/// A `table` function not named here counts as one that changes.
pub fn library_changes(path: &str, args: &[TExprId]) -> Option<TExprId> {
    let (lib, name) = path.split_once('.')?;
    let changes = match lib {
        "table" => !matches!(
            name,
            "clone"
                | "concat"
                | "create"
                | "find"
                | "freeze"
                | "isfrozen"
                | "maxn"
                | "pack"
                | "unpack"
        ),
        "buffer" => name.starts_with("write") || matches!(name, "copy" | "fill"),
        _ => false,
    };
    let into = args.get(4).filter(|_| path == "table.move");
    into.or(args.first()).copied().filter(|_| changes)
}

fn direct_expr(p: &Program, e: TExprId, d: &mut Effects) {
    node(p, e, d);
    for c in p.children(e) {
        direct_expr(p, c, d);
    }
    if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
        for arm in arms {
            if let Some(g) = arm.guard {
                direct_expr(p, g, d);
            }
        }
    }
    match &p.expr(e).kind {
        // A function value runs where it is called: in place, for `retain`.
        TExprKind::Closure { .. } => {}
        _ => {
            for b in p.inner_blocks(e) {
                d.add(&direct_block(p, b));
            }
        }
    }
}

/// What one node does itself, and the function value it runs there and then.
/// Every kind is named, with no `_`, as in [`does`].
fn node(p: &Program, e: TExprId, d: &mut Effects) {
    // A list's function written in place, `retain`'s; a following property's
    // value, a remade block, and a value given or kept to be worked out again.
    if let Some(body) = p.in_place_fn(e) {
        d.add(&direct_block(p, body));
    }
    if let TExprKind::Follow(_, f)
    | TExprKind::RowField(_, f)
    | TExprKind::Remake { body: f, .. }
    | TExprKind::Given(_, f)
    | TExprKind::Again(f) = &p.expr(e).kind
        && let TExprKind::Closure { body, .. } = &p.expr(*f).kind
    {
        d.add(&direct_block(p, body));
    }
    // Code that isn't Rivet's runs the function it is given: now, as
    // `string.gsub` does, or later, which `Analysis::new` counts.
    d.all |= hands_unknown(p, p.expr(e));
    if let Some(table) = changes_given(p, e) {
        match p.types.get(p.types.strip_optional(p.expr(table).ty)) {
            Ty::List(_) => {
                d.resized.extend(known_by(p, table));
                d.items.extend(known_by(p, table));
            }
            Ty::Map(..) | Ty::Set(_) => d.maps.extend(known_by(p, table)),
            // No value of the game's is read out of a buffer but by a call,
            // which stays where it is.
            Ty::Buffer => {}
            // `table.clear(x)` of an `any`, which may be anything.
            _ => d.all = true,
        }
    }
    for f in handed(p, p.expr(e)) {
        match &p.expr(f).kind {
            TExprKind::Closure { body, .. } => {
                d.add(&direct_block(p, body));
            }
            TExprKind::Fn(g) => {
                d.calls.insert(*g);
            }
            _ => runs_value(p, f, d),
        }
    }
    let api = api();
    match &p.expr(e).kind {
        // A block's run, `await turn()`, runs one of the blocks given after
        // calls, whose changes `Analysis::given` holds.
        TExprKind::Call(f, _) if matches!(p.types.get(p.expr(*f).ty), Ty::Block(_)) => {
            d.given = true;
        }
        TExprKind::Call(f, _) => match p.expr(*f).kind {
            TExprKind::Fn(g) if p.fns[g as usize].remote == Remote::No => {
                d.calls.insert(g);
            }
            // A remote sends a message; the other side runs it later.
            TExprKind::Fn(_) => {
                d.roblox = true;
                d.engine = true;
            }
            _ => runs_value(p, *f, d),
        },
        // A Luau package's code can do anything, calling back into the game's
        // own functions included.
        TExprKind::Method(..) | TExprKind::Static(..) if in_package(p, e) => d.all = true,
        // Methods that only look, as `IsDescendantOf` and `FindFirstChild`
        // do: Roblox runs no handler inside them.
        TExprKind::Method(o, name, _)
            if p.types.class_of(p.expr(*o).ty).is_some() && LOOKS.contains(&name.as_str()) => {}
        TExprKind::Method(o, name, _) => {
            if let Some(c) = p.types.class_of(p.expr(*o).ty) {
                d.roblox = true;
                d.engine = true;
                if let Some((_, Member::Method(sig))) = api.member(c as usize, name)
                    && sig.yields
                {
                    d.yields = true;
                }
            }
        }
        // A play build's numbers change here, wherever the game keeps them.
        TExprKind::Static(path, _) if path == crate::numbers::STEP => d.all = true,
        TExprKind::Static(path, _) => {
            let lib = path.split('.').next().unwrap();
            let plain = api.datatype_index.contains_key(lib)
                || matches!(
                    lib,
                    "math"
                        | "string"
                        | "table"
                        | "bit32"
                        | "utf8"
                        | "buffer"
                        | "vector"
                        | "os"
                        | "time"
                        | "rivet_now"
                        | "rivet_see"
                );
            if !plain {
                d.roblox = true;
                d.engine = true;
                d.yields |= matches!(lib, "task" | "coroutine");
            }
        }
        TExprKind::Builtin(b, args) => match b {
            // Printing fires LogService.MessageOut.
            Builtin::Print | Builtin::Warn => {
                d.roblox = true;
                d.engine = true;
            }
            // What was tied to a state's case ends, and its `defer`s run: for
            // an enum some `until` names, the only ones it is written for.
            Builtin::Went => {
                let lived = |&a: &TExprId| match p.expr(a).kind {
                    TExprKind::Number(n) => p.lived.contains(&(n as EnumId)),
                    _ => true,
                };
                if args.first().is_none_or(lived) {
                    d.roblox = true;
                    d.engine = true;
                }
            }
            Builtin::Error
            | Builtin::Expect
            | Builtin::ExpectCmp(_)
            | Builtin::ExpectAll
            | Builtin::ParseInt
            | Builtin::ParseNumber
            | Builtin::Quote
            | Builtin::Measuring
            | Builtin::SubList
            | Builtin::Go
            | Builtin::StateLife
            | Builtin::Escape
            | Builtin::Hex => {}
        },
        TExprKind::NewInstance(..) | TExprKind::FireAll(..) => {
            d.roblox = true;
            d.engine = true;
        }
        // An animation loaded makes a track, a sound goes into the body, and
        // the moves change what its Animate script holds.
        TExprKind::AssetOf(..) | TExprKind::Animate(..) => {
            d.roblox = true;
            d.engine = true;
        }
        // Attributes and tags are the engine's: setting one fires its signals.
        TExprKind::SetAttr(..) | TExprKind::TagAdd(..) | TExprKind::TagRemove(..) => {
            d.roblox = true;
            d.engine = true;
        }
        // Reading an attribute, a tag or a child fires nothing: `GetAttribute`,
        // `HasTag`, `GetTagged`, `IsA` and `FindFirstChild` only look.
        gives_kinds!()
        | asks_kinds!()
        | TExprKind::Field(..)
        | TExprKind::Child(..)
        | TExprKind::AsKidsSure(..)
        | TExprKind::NewMap(_)
        | TExprKind::NewSet(_)
        | TExprKind::Binary(..)
        | TExprKind::Neg(_)
        | TExprKind::ListIndex(..) => {}
        // They leave, or the call inside does what is done.
        TExprKind::Return(_)
        | TExprKind::Try(_)
        | TExprKind::TryCall(_)
        | TExprKind::Catch(_)
        | TExprKind::Break(_)
        | TExprKind::Continue => {}
        // The function value it runs is counted above.
        TExprKind::Given(..) | TExprKind::Again(_) => {}
        // Nothing keeps an entity struct's count, and a new thing is none
        // that is there already.
        TExprKind::EntityAdd(..) => {}
        // They note what to send once the code running now is done.
        TExprKind::Dirty(..) | TExprKind::Synced(_) => {}
        // Waits for an Instance, so any handler may run meanwhile.
        TExprKind::AttrWait(..) | TExprKind::AsKidsWait(..) | TExprKind::ChildWait(..) => {
            d.roblox = true;
            d.yields = true;
        }
        // Waits for the game's own event, so any handler may run meanwhile.
        TExprKind::EventWait(..) => d.yields = true,
        // Sets a property, or makes Instances.
        TExprKind::Follow(..) | TExprKind::RowField(..) | TExprKind::Remake { .. } => {
            d.roblox = true;
            d.engine = true;
        }
        // Runs what follows a change: it sets properties, and makes Instances.
        TExprKind::Show(_) | TExprKind::ShowItem(..) => {
            d.roblox = true;
            d.engine = true;
            d.values.insert(FOLLOWS);
        }
        TExprKind::Clear(m) if matches!(p.types.get(p.expr(*m).ty), Ty::Map(..) | Ty::Set(_)) => {
            d.maps.extend(known_by(p, *m));
        }
        TExprKind::Push(l, _)
        | TExprKind::Clear(l)
        | TExprKind::ListRemove(l, _)
        | TExprKind::Pop(l) => d.resized.extend(known_by(p, *l)),
        // Runs its function on each item: one written in place is in its
        // own blocks, above.
        TExprKind::ListFn(_, _, f) => match &p.expr(*f).kind {
            TExprKind::Closure { .. } => {}
            TExprKind::Fn(g) => {
                d.calls.insert(*g);
            }
            _ => runs_value(p, *f, d),
        },
        TExprKind::Retain(l, keep) | TExprKind::Sort(l, keep) => {
            d.resized.extend(known_by(p, *l));
            if matches!(p.expr(e).kind, TExprKind::Sort(..)) {
                d.items.extend(known_by(p, *l));
            }
            match &p.expr(*keep).kind {
                TExprKind::Closure { .. } => {}
                TExprKind::Fn(g) => {
                    d.calls.insert(*g);
                }
                _ => runs_value(p, *keep, d),
            }
        }
        TExprKind::Remove(m, k) if matches!(p.expr(*k).kind, TExprKind::Local(_)) => {
            let TExprKind::Local(k) = p.expr(*k).kind else {
                unreachable!()
            };
            d.key_removes.extend(known_by(p, *m).map(|ty| (ty, k)));
        }
        TExprKind::Remove(m, _) | TExprKind::SetAdd(m, _) => d.maps.extend(known_by(p, *m)),
        TExprKind::EntityRemove(s, _) => {
            d.removed.insert(*s);
        }
        // Every player's struct, each field set again.
        TExprKind::PlayerReset(s) => {
            for (f, _, _) in &p.structs[*s as usize].fields {
                d.fields.insert((*s, *f));
            }
        }
        // One player's `@life` fields, set back as a life ends.
        TExprKind::PlayerLifeReset(s, _) => {
            for f in &p.structs[*s as usize].life {
                d.fields.insert((*s, *f));
            }
        }
        TExprKind::Entities(s) => {
            d.looped.insert(*s);
        }
        // A player who joins, leaves or calls a remote runs the game's
        // handlers, which may change anything; joining and leaving wait.
        TExprKind::Play(what, _) => match what {
            Play::Join | Play::Leave | Play::Ask(_) => {
                d.all = true;
                d.yields = true;
            }
            Play::Call(_) | Play::Input(..) | Play::Screen | Play::Crash | Play::Outage => {
                d.all = true
            }
            Play::Last(_) => {}
        },
        // A trade changes two players' saves, and waits for them to be
        // written, as `save` does for one, and `hold` for one to load; other
        // code runs meanwhile.
        TExprKind::SavedTrade(..)
        | TExprKind::SavedSave(..)
        | TExprKind::SavedHold(..)
        | TExprKind::SavedAsk(..) => {
            d.all = true;
            d.yields = true;
        }
        TExprKind::Error => d.all = true,
    }
}

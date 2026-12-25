//! Which of a client's properties and blocks may wait while the `ScreenGui`
//! above them is switched off (`runtime`'s `hidden`), and which reads of the
//! game's own lines must have it worked out first.
//!
//! Only what follows the clock costs something in each frame, so only that
//! waits. A property waits when it is one of a thing that nothing but a
//! picture shows, a `GuiObject`, a `UIBase` or what stands in a
//! `ViewportFrame`, and its value only reads: a `Sound` goes on, and so does
//! a `ScreenGui`'s own `Enabled`. A block waits when all it does is make such
//! things inside its owner. One that sets a name around it, sends, prints,
//! starts a thread or puts something in the world goes on as if its screen
//! were on.
//!
//! What is not known to be harmless here goes on every frame, and so is
//! never wrong, only dearer.

use crate::effects::Effects;
use crate::fast::{HashMap, HashSet};
use crate::roblox::api;
use crate::typed::*;
use crate::types::Ty;

/// The classes of which nothing is seen but in a picture.
const SHOWN: &[&str] = &[
    "GuiObject",
    "UIBase",
    "PVInstance",
    "Camera",
    "Folder",
    "Decal",
    "DataModelMesh",
    "SurfaceAppearance",
];

/// What Roblox works out of a thing on the screen from what was set there.
const LAID_OUT: &[&str] = &[
    "AbsoluteCanvasSize",
    "AbsoluteCellCount",
    "AbsoluteCellSize",
    "AbsoluteContentSize",
    "AbsolutePosition",
    "AbsoluteRotation",
    "AbsoluteSize",
    "AbsoluteWindowSize",
    "ContentText",
    "TextBounds",
    "TextFits",
];

/// The events that tell of what comes into a thing. What leaves one that is
/// off is told as it is drawn: `rivet.window` hears that of each window.
const COMES: &[&str] = &["ChildAdded", "DescendantAdded"];

/// The methods that say what is in a thing.
const LISTS: &[&str] = &[
    "FindFirstChild",
    "FindFirstChildOfClass",
    "FindFirstChildWhichIsA",
    "FindFirstDescendant",
    "GetChildren",
    "GetDescendants",
    "QueryDescendants",
    "WaitForChild",
];

/// More methods of Roblox's Instances that only look, besides `effects`'s.
const READS: &[&str] = &[
    "GetBoundingBox",
    "GetConnectedGamepads",
    "GetExtentsSize",
    "GetGuiInset",
    "GetImageForKeyCode",
    "GetMouseLocation",
    "GetNetworkPing",
    "GetPartBoundsInBox",
    "GetPartBoundsInRadius",
    "GetPivot",
    "GetPlayerByUserId",
    "GetPlayerFromCharacter",
    "GetPointsObscuringTarget",
    "GetState",
    "GetStringForKeyCode",
    "IsGamepadButtonDown",
    "IsKeyDown",
    "IsLoaded",
    "IsMouseButtonPressed",
    "Raycast",
    "ScreenPointToRay",
    "ViewportPointToRay",
    "WorldToScreenPoint",
    "WorldToViewportPoint",
];

/// Luau's and Roblox's functions that only give a value, by how their names
/// begin.
const GIVES: &[&str] = &[
    "bit32.",
    "math.",
    "os.clock",
    "os.date",
    "os.time",
    "string.",
    "utf8.",
    "vector.",
    "rivet_now",
    "rivet_see",
];

/// The events of a `GuiObject` that only what a player does to it fires,
/// which nobody does to one they don't see.
const TOUCHED: &[&str] = &[
    "Activated",
    "FocusLost",
    "Focused",
    "InputBegan",
    "InputChanged",
    "InputEnded",
    "MouseButton1Click",
    "MouseButton1Down",
    "MouseButton1Up",
    "MouseButton2Click",
    "MouseButton2Down",
    "MouseButton2Up",
    "MouseEnter",
    "MouseLeave",
    "MouseMoved",
    "MouseWheelBackward",
    "MouseWheelForward",
    "SelectionGained",
    "SelectionLost",
    "TouchLongPress",
    "TouchPan",
    "TouchPinch",
    "TouchRotate",
    "TouchSwipe",
    "TouchTap",
];

fn class(name: &str) -> Option<u32> {
    api().class(name).map(|c| c as u32)
}

fn is(c: u32, name: &str) -> bool {
    let api = api();
    (api.class(name)).is_some_and(|a| api.is_a(c as usize, a))
}

/// Whether something may be of both classes.
fn meet(a: u32, b: u32) -> bool {
    let api = api();
    api.is_a(a as usize, b as usize) || api.is_a(b as usize, a as usize)
}

fn shown(c: u32) -> bool {
    SHOWN.iter().any(|s| is(c, s))
}

/// The body of a function value written in place.
fn body_of(p: &Program, f: TExprId) -> Option<&Block> {
    match &p.expr(f).kind {
        TExprKind::Closure { body, .. } => Some(body),
        _ => None,
    }
}

#[derive(Default)]
pub struct Hidden {
    /// The properties (`Follow`) and blocks (`Remake`) that may wait.
    waits: HashSet<TExprId>,
    /// Whether a block among them follows something, so that what is in a
    /// thing on the screen may be older than its last frame.
    blocks: bool,
    /// What is set late while a screen is off, by class.
    sets: HashSet<(u32, Name)>,
}

impl Hidden {
    /// What of the `used` expressions of a client may wait: nothing, where
    /// no line switches a `ScreenGui` on or off, or nothing on this side
    /// follows the clock.
    /// `changes` says what a call of a function changes, asked for only where
    /// something may wait.
    pub fn new(p: &Program, changes: &dyn Fn(TExprId) -> Effects, used: &[TExprId]) -> Hidden {
        let mut hidden = Hidden::default();
        if !switches(p, used) {
            return hidden;
        }
        let clocked = |shows: &[u32]| {
            shows.iter().any(|&i| {
                matches!(
                    p.shows[i as usize],
                    // What a call gave may be the clock.
                    ShowKey::Clock | ShowKey::Given(_)
                )
            })
        };
        let heard = Heard::new(p, used);
        let mut only = Only {
            p,
            changes,
            heard: &heard,
            fns: HashMap::default(),
        };
        for &e in used {
            match &p.expr(e).kind {
                TExprKind::NewInstance(c, props) => {
                    for (prop, v) in props {
                        if let TExprKind::Follow(shows, f) = &p.expr(*v).kind
                            && clocked(shows)
                            && let Some(c) = class(c)
                            && prop != "Parent"
                            && shown(c)
                            && !heard.hears(c, prop)
                            && only.reads(*f)
                        {
                            hidden.waits.insert(*v);
                            hidden.sets.insert((c, *prop));
                        }
                    }
                }
                TExprKind::Remake { shows, .. }
                    if clocked(shows) && !heard.lists && only.shows(e) =>
                {
                    hidden.waits.insert(e);
                    hidden.blocks = true;
                    // All that the block makes waits with it.
                    p.each_expr(e, &mut |x| {
                        if let TExprKind::NewInstance(c, props) = &p.expr(x).kind
                            && let Some(c) = class(c)
                        {
                            hidden.sets.extend(props.iter().map(|(n, _)| (c, *n)));
                        }
                    });
                }
                _ => {}
            }
        }
        hidden
    }

    /// Whether anything on this side waits.
    pub fn any(&self) -> bool {
        !self.waits.is_empty()
    }

    /// Whether this property or block may wait.
    pub fn waits(&self, e: TExprId) -> bool {
        self.waits.contains(&e)
    }

    /// Whether `object`, whose `name` is read next, a property or a method,
    /// may be on a screen that is off, and what is read older for it.
    pub fn looks(&self, p: &Program, object: TExprId, name: &str) -> bool {
        if !self.any() {
            return false;
        }
        let Some(c) = (p.types).class_of(p.types.strip_optional(p.expr(object).ty)) else {
            return false;
        };
        if LISTS.contains(&name) {
            return self.blocks
                && (["GuiBase2d", "UIBase", "BasePlayerGui"]
                    .iter()
                    .any(|n| is(c, n))
                    || class("Instance") == Some(c));
        }
        LAID_OUT.contains(&name) && (is(c, "GuiBase2d") || is(c, "UIBase"))
            || (self.sets.iter()).any(|&(of, ref prop)| prop == name && meet(of, c))
    }
}

/// Whether some line sets a `ScreenGui`'s `Enabled`.
fn switches(p: &Program, used: &[TExprId]) -> bool {
    let layer = |c: u32| class("ScreenGui").is_some_and(|s| meet(c, s));
    let made = used.iter().any(|&e| match &p.expr(e).kind {
        TExprKind::NewInstance(c, props) => {
            props.iter().any(|(n, _)| n == "Enabled") && class(c).is_some_and(layer)
        }
        _ => false,
    });
    made || crate::effects::all_blocks(p).iter().any(|b| {
        b.stmts.iter().any(|s| match s {
            TStmt::Assign {
                place: Place::Field(o, n),
                ..
            } => n == "Enabled" && p.types.class_of(p.expr(*o).ty).is_some_and(layer),
            _ => false,
        })
    })
}

/// What other things follow of what is on a screen: one that waited would
/// leave them old too.
struct Heard {
    props: HashSet<(u32, Name)>,
    /// Something hears every change of these.
    all: HashSet<u32>,
    /// Something that follows a change looks at what is in a thing.
    lists: bool,
}

impl Heard {
    fn new(p: &Program, used: &[TExprId]) -> Heard {
        let mut heard = Heard {
            props: HashSet::default(),
            all: HashSet::default(),
            lists: false,
        };
        // What works something out again, through the functions it calls.
        let mut todo: Vec<TExprId> = Vec::new();
        for &e in used {
            match &p.expr(e).kind {
                TExprKind::Follow(_, f) | TExprKind::RowField(_, f) | TExprKind::Given(_, f) => {
                    todo.push(*f)
                }
                TExprKind::Again(f) => todo.push(*f),
                TExprKind::Remake {
                    shows, body, part, ..
                } if !shows.is_empty() => {
                    todo.push(*body);
                    todo.extend(part);
                }
                TExprKind::Method(o, m, args) if m == "GetPropertyChangedSignal" => {
                    let named = args.first().map(|&a| &p.expr(a).kind);
                    if let Some(c) = p.types.class_of(p.expr(*o).ty) {
                        match named {
                            Some(TExprKind::String(n)) => {
                                heard.props.insert((c, n.as_str().into()));
                            }
                            _ => {
                                heard.all.insert(c);
                            }
                        }
                    }
                }
                TExprKind::Field(o, n) if n == "Changed" => {
                    heard.all.extend(p.types.class_of(p.expr(*o).ty));
                }
                // Who waits for a row, or is told of each, may be the only
                // one who ever opens the window.
                TExprKind::Field(o, n) if COMES.contains(&n.as_str()) => {
                    heard.lists |= p.types.class_of(p.expr(*o).ty).is_some_and(on_screen);
                }
                TExprKind::Method(o, m, _) if m == "WaitForChild" => {
                    heard.lists |= p.types.class_of(p.expr(*o).ty).is_some_and(on_screen);
                }
                TExprKind::ChildWait(o, ..) | TExprKind::AsKidsWait(o, _) => {
                    heard.lists |= p.types.class_of(p.expr(*o).ty).is_some_and(on_screen);
                }
                _ => {}
            }
        }
        let mut fns: HashSet<FnId> = HashSet::default();
        let mut calls: Vec<FnId> = Vec::new();
        let mut note = |e: TExprId, calls: &mut Vec<FnId>| match &p.expr(e).kind {
            TExprKind::Fn(f) => calls.push(*f),
            TExprKind::Field(o, n) => {
                if let Some(c) = p.types.class_of(p.expr(*o).ty) {
                    heard.props.insert((c, *n));
                }
            }
            TExprKind::Method(o, m, _) if LISTS.contains(&m.as_str()) => {
                heard.lists |= p.types.class_of(p.expr(*o).ty).is_some_and(looked_in);
            }
            TExprKind::Child(o, ..) | TExprKind::AsKids(o, _) | TExprKind::AsKidsSure(o, ..) => {
                heard.lists |= p.types.class_of(p.expr(*o).ty).is_some_and(looked_in);
            }
            _ => {}
        };
        for f in todo {
            p.each_expr(f, &mut |e| note(e, &mut calls));
        }
        while let Some(f) = calls.pop() {
            if fns.insert(f) {
                p.each_expr_in_block(&p.fns[f as usize].body, &mut |e| note(e, &mut calls));
            }
        }
        heard
    }

    fn hears(&self, c: u32, prop: &Name) -> bool {
        self.all.iter().any(|&a| meet(a, c))
            || self.props.iter().any(|(a, n)| n == prop && meet(*a, c))
    }
}

/// Whether one of this class is a screen, or on one.
fn on_screen(c: u32) -> bool {
    is(c, "GuiBase2d") || is(c, "UIBase")
}

/// Whether what is in one of this class may be on a screen: the player's
/// character, a model and a folder of the world are looked into every day.
fn looked_in(c: u32) -> bool {
    ["GuiBase2d", "UIBase", "BasePlayerGui"]
        .iter()
        .any(|n| is(c, n))
}

/// What a function does for the block that calls it, besides showing.
#[derive(Clone, Default)]
struct Fun {
    /// The parameters it changes or puts things in, which must be the
    /// caller's own.
    needs: HashSet<LocalId>,
    /// What it gives is new each time, and nobody else has it.
    new: bool,
}

/// The names of the lines looked at.
#[derive(Default)]
struct Lines {
    /// The names they declare.
    declared: HashSet<LocalId>,
    /// Those that hold something made here, which nobody else has; those of
    /// them that were changed; and those that hold another's since.
    mine: HashSet<LocalId>,
    changed: HashSet<LocalId>,
    lent: HashSet<LocalId>,
    /// Those that hold a function written here, whose lines are looked at.
    closures: HashSet<LocalId>,
    /// The parameters of the function they are in, and those of them that
    /// its caller must own.
    params: HashSet<LocalId>,
    needs: HashSet<LocalId>,
    /// What a `return` among them gives, and whether they are in a function
    /// value, whose `return` is its own.
    gives: Vec<TExprId>,
    inside: u32,
}

/// Looks through a block or a value for anything but showing: making things
/// inside the owner, and reading.
struct Only<'a> {
    p: &'a Program,
    changes: &'a dyn Fn(TExprId) -> Effects,
    heard: &'a Heard,
    /// What each function does, none where it does more than show, or is
    /// being looked at now.
    fns: HashMap<FnId, Option<Fun>>,
}

impl Only<'_> {
    /// Whether a property's value only reads.
    fn reads(&mut self, f: TExprId) -> bool {
        let mut lines = Lines::default();
        body_of(self.p, f).is_some_and(|b| self.block(b, &mut lines))
    }

    /// Whether all a block does is make things inside its owner that are
    /// only seen on a screen.
    fn shows(&mut self, e: TExprId) -> bool {
        let TExprKind::Remake { owner, .. } = &self.p.expr(e).kind else {
            return false;
        };
        let TExprKind::Local(owner) = self.p.expr(*owner).kind else {
            return false;
        };
        let mut lines = Lines::default();
        lines.mine.insert(owner);
        self.expr(e, &mut lines)
    }

    /// Whether `e`, which is changed next, is something that the lines looked
    /// at made, or that a parameter holds, which the caller must then have
    /// made. What is inside such a thing may be another's.
    fn mine(&mut self, e: TExprId, lines: &mut Lines) -> bool {
        match self.p.expr(e).kind {
            TExprKind::Local(l) if lines.params.contains(&l) => {
                lines.needs.insert(l);
                true
            }
            TExprKind::Local(l) => {
                lines.changed.insert(l);
                lines.mine.contains(&l)
            }
            _ => self.is_new(e, lines),
        }
    }

    /// The name `l` holds `e` from here on.
    fn name(&mut self, l: LocalId, e: TExprId, lines: &mut Lines) {
        if self.is_new(e, lines) {
            if !lines.lent.contains(&l) {
                lines.mine.insert(l);
            }
        } else {
            lines.mine.remove(&l);
            lines.lent.insert(l);
        }
    }

    /// Whether `e` gives something nobody else has.
    fn is_new(&mut self, e: TExprId, lines: &Lines) -> bool {
        let p = self.p;
        let tail = |b: &Block| b.tail;
        match &p.expr(e).kind {
            TExprKind::NewInstance(..)
            | TExprKind::NewStruct(..)
            | TExprKind::NewMap(_)
            | TExprKind::NewSet(_)
            | TExprKind::NewList(_)
            | TExprKind::Nil
            | TExprKind::ListFn(ListFn::Filter | ListFn::Map, ..)
            | TExprKind::Builtin(Builtin::SubList, _) => true,
            TExprKind::Static(path, _) => path == "table.create" || path == "table.clone",
            TExprKind::Local(l) => lines.mine.contains(l),
            TExprKind::Call(f, _) => match p.expr(*f).kind {
                TExprKind::Fn(g) => self.fun(g).is_some_and(|f| f.new),
                _ => false,
            },
            TExprKind::If { then, els, .. } => {
                let (then, els) = (tail(then), els.as_ref().map(tail));
                then.is_some_and(|e| self.is_new(e, lines))
                    && els.is_none_or(|e| e.is_some_and(|e| self.is_new(e, lines)))
            }
            TExprKind::Match { arms, .. } => arms
                .iter()
                .all(|a| tail(&a.body).is_some_and(|e| self.is_new(e, lines))),
            _ => false,
        }
    }

    fn fun(&mut self, f: FnId) -> Option<Fun> {
        if let Some(done) = self.fns.get(&f) {
            return done.clone();
        }
        self.fns.insert(f, None);
        let def = &self.p.fns[f as usize];
        if def.remote != Remote::No || def.event || def.ruling.is_some() {
            return None;
        }
        let mut lines = Lines {
            declared: def.params.iter().copied().collect(),
            params: def.params.iter().copied().collect(),
            ..Lines::default()
        };
        let fun = self.block(&def.body, &mut lines).then(|| {
            let gives: Vec<TExprId> = lines.gives.iter().copied().chain(def.body.tail).collect();
            Fun {
                new: !gives.is_empty() && gives.iter().all(|&e| self.is_new(e, &lines)),
                needs: std::mem::take(&mut lines.needs),
            }
        });
        self.fns.insert(f, fun.clone());
        fun
    }

    fn block(&mut self, b: &Block, lines: &mut Lines) -> bool {
        b.stmts.iter().all(|s| self.stmt(s, lines)) && b.tail.is_none_or(|e| self.expr(e, lines))
    }

    /// A function value's lines, which run here or in what is made here.
    fn closure(&mut self, params: &[LocalId], b: &Block, lines: &mut Lines) -> bool {
        lines.declared.extend(params);
        lines.inside += 1;
        let ok = self.block(b, lines);
        lines.inside -= 1;
        ok
    }

    fn stmt(&mut self, s: &TStmt, lines: &mut Lines) -> bool {
        let p = self.p;
        match s {
            TStmt::Let { local, value, .. } => {
                if !self.expr(*value, lines) {
                    return false;
                }
                lines.declared.insert(*local);
                self.name(*local, *value, lines);
                if matches!(p.expr(*value).kind, TExprKind::Closure { .. }) {
                    lines.closures.insert(*local);
                }
                true
            }
            TStmt::Expr { expr, .. } => self.expr(*expr, lines),
            TStmt::Assign { place, value, .. } => {
                if !self.expr(*value, lines) {
                    return false;
                }
                match place {
                    // One that held what is made here may hold another's now,
                    // and the lines before may run again.
                    Place::Local(l) => {
                        self.name(*l, *value, lines);
                        lines.declared.contains(l)
                            && !lines.closures.contains(l)
                            && !(lines.lent.contains(l) && lines.changed.contains(l))
                    }
                    Place::Field(o, name) => {
                        let class = p.types.class_of(p.expr(*o).ty);
                        self.expr(*o, lines)
                            && self.mine(*o, lines)
                            && class.is_none_or(shown)
                            && (class.is_none() || name != "Parent" || self.mine(*value, lines))
                    }
                    Place::Index(o, k) | Place::ListIndex(o, k) => {
                        self.expr(*o, lines) && self.expr(*k, lines) && self.mine(*o, lines)
                    }
                }
            }
            TStmt::While { cond, body, .. } => self.expr(*cond, lines) && self.block(body, lines),
            TStmt::Range {
                var,
                from,
                to,
                body,
                ..
            } => {
                lines.declared.extend(var);
                self.expr(*from, lines) && self.expr(*to, lines) && self.block(body, lines)
            }
            TStmt::Each {
                key,
                var,
                list,
                body,
                ..
            } => {
                lines.declared.extend(key.iter().chain(var));
                self.expr(*list, lines) && self.block(body, lines)
            }
            // What a player does to a thing made here, which they see then.
            TStmt::On { signal, .. } => match &p.expr(*signal).kind {
                TExprKind::Field(o, event) => {
                    TOUCHED.contains(&event.as_str())
                        && p.types
                            .class_of(p.expr(*o).ty)
                            .is_some_and(|c| is(c, "GuiObject"))
                        && self.mine(*o, lines)
                }
                _ => false,
            },
            TStmt::Fn { .. }
            | TStmt::After { .. }
            | TStmt::Spawn { .. }
            | TStmt::Client { .. }
            | TStmt::Defer { .. } => false,
        }
    }

    fn all(&mut self, es: &[TExprId], lines: &mut Lines) -> bool {
        es.iter().all(|&e| self.expr(e, lines))
    }

    fn expr(&mut self, e: TExprId, lines: &mut Lines) -> bool {
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::Number(_)
            | TExprKind::Tuned(..)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::Nil
            | TExprKind::Local(_)
            | TExprKind::Global(_)
            | TExprKind::Service(_)
            | TExprKind::EnumItem(..)
            | TExprKind::SavedMine(_)
            | TExprKind::InputState(..)
            | TExprKind::Tagged(_)
            | TExprKind::EntityLen(_)
            | TExprKind::Entities(_)
            | TExprKind::Break(_)
            | TExprKind::Continue => true,
            // One of an `entity struct` is put in the world.
            TExprKind::NewStruct(..) if matches!(p.types.get(p.expr(e).ty), Ty::Entity(_)) => false,
            TExprKind::NewStruct(..)
            | TExprKind::NewMap(_)
            | TExprKind::NewSet(_)
            | TExprKind::NewList(_)
            | TExprKind::NewCase(..)
            | TExprKind::Tuple(_)
            | TExprKind::Binary(..)
            | TExprKind::Not(_)
            | TExprKind::Neg(_)
            | TExprKind::Field(..)
            | TExprKind::Index(..)
            | TExprKind::ListIndex(..)
            | TExprKind::ListLen(_)
            | TExprKind::Join(..)
            | TExprKind::Contains(..)
            | TExprKind::MapLen(_)
            | TExprKind::MapEmpty(..)
            | TExprKind::Interp(_)
            | TExprKind::IsCase(..)
            | TExprKind::Coalesce(..)
            | TExprKind::MakeOk(_)
            | TExprKind::MakeErr(_)
            | TExprKind::Try(_)
            | TExprKind::OrElse(..)
            | TExprKind::SavedOf(..)
            | TExprKind::PlayerOf(..)
            | TExprKind::AsClass(..)
            | TExprKind::AsTag(..)
            | TExprKind::AsKids(..)
            | TExprKind::AsKidsSure(..)
            | TExprKind::Child(..)
            | TExprKind::Attr(..)
            | TExprKind::EntityHas(..)
            | TExprKind::TupleGet(..)
            | TExprKind::Animates(..) => self.kids(e, lines),
            TExprKind::Return(v) => {
                if lines.inside == 0 {
                    lines.gives.extend(v);
                }
                self.kids(e, lines)
            }
            TExprKind::If {
                cond, then, els, ..
            } => {
                self.expr(*cond, lines)
                    && self.block(then, lines)
                    && els.as_ref().is_none_or(|b| self.block(b, lines))
            }
            TExprKind::Match { scrutinee, arms } => {
                self.expr(*scrutinee, lines)
                    && arms.iter().all(|a| {
                        a.pats.iter().all(|pat| match pat {
                            Pattern::Value(v) => self.expr(*v, lines),
                            _ => true,
                        }) && a.guard.is_none_or(|g| self.expr(g, lines))
                            && self.block(&a.body, lines)
                    })
            }
            TExprKind::Closure { params, body } => self.closure(params, body, lines),
            TExprKind::Fn(f) => self.fun(*f).is_some_and(|f| f.needs.is_empty()),
            TExprKind::ListFn(_, list, f) => self.expr(*list, lines) && self.expr(*f, lines),
            // They change the list, so it must be one made here.
            TExprKind::Push(o, _)
            | TExprKind::Clear(o)
            | TExprKind::Retain(o, _)
            | TExprKind::Sort(o, _)
            | TExprKind::ListRemove(o, _)
            | TExprKind::Pop(o)
            | TExprKind::Remove(o, _)
            | TExprKind::SetAdd(o, _) => self.kids(e, lines) && self.mine(*o, lines),
            TExprKind::Call(f, args) => {
                self.all(args, lines)
                    && match p.expr(*f).kind {
                        TExprKind::Fn(g) if let Some(fun) = self.fun(g) => {
                            let params = &p.fns[g as usize].params;
                            (params.iter().zip(args))
                                .all(|(l, &a)| !fun.needs.contains(l) || self.mine(a, lines))
                        }
                        TExprKind::Local(l) if lines.closures.contains(&l) => true,
                        TExprKind::Fn(_) => (self.changes)(e).nothing(),
                        _ => self.expr(*f, lines) && (self.changes)(e).nothing(),
                    }
            }
            TExprKind::Method(o, name, _) => {
                let looks = match p.types.get(p.expr(*o).ty) {
                    Ty::Data(d, _) => !api().datatypes[*d as usize].name.starts_with("RBXScript"),
                    _ => {
                        p.types.class_of(p.expr(*o).ty).is_some()
                            && (crate::effects::only_looks(name) || READS.contains(&name.as_str()))
                    }
                };
                looks && self.kids(e, lines)
            }
            TExprKind::Static(path, args) => {
                let gives = GIVES.iter().any(|g| path.starts_with(g))
                    || path.starts_with("table.")
                    || path.starts_with("buffer.")
                    || path
                        .split_once('.')
                        .is_some_and(|(t, _)| api().datatypes.iter().any(|d| d.name == t));
                gives
                    && self.all(args, lines)
                    && crate::effects::library_changes(path, args)
                        .is_none_or(|into| self.mine(into, lines))
            }
            TExprKind::Builtin(what, _) => {
                matches!(
                    what,
                    Builtin::Error
                        | Builtin::ParseInt
                        | Builtin::ParseNumber
                        | Builtin::Quote
                        | Builtin::SubList
                        | Builtin::Escape
                        | Builtin::Hex
                ) && self.kids(e, lines)
            }
            TExprKind::NewInstance(name, props) => {
                let Some(c) = class(name).filter(|&c| shown(c)) else {
                    return false;
                };
                props.iter().all(|(prop, v)| {
                    let follows = matches!(
                        p.expr(*v).kind,
                        TExprKind::Follow(..) | TExprKind::RowField(..)
                    );
                    self.expr(*v, lines)
                        && match prop == "Parent" {
                            true => !follows && self.mine(*v, lines),
                            false => !follows || !self.heard.hears(c, prop),
                        }
                })
            }
            TExprKind::Follow(_, f)
            | TExprKind::RowField(_, f)
            | TExprKind::Given(_, f)
            | TExprKind::Again(f) => self.expr(*f, lines),
            TExprKind::Remake {
                owner,
                body,
                part,
                order,
                ..
            } => {
                self.mine(*owner, lines)
                    && self.expr(*body, lines)
                    && part.is_none_or(|e| self.expr(e, lines))
                    && order.is_none_or(|e| self.expr(e, lines))
            }
            _ => false,
        }
    }

    fn kids(&mut self, e: TExprId, lines: &mut Lines) -> bool {
        self.p
            .children(e)
            .iter()
            .all(|&c: &TExprId| self.expr(c, lines))
    }
}

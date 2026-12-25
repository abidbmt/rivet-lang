//! The typed program: every name resolved to the thing it means, every
//! expression with its type. The optimizer and the Luau writer read only this,
//! never the syntax tree, so the syntax can change without touching them.
//!
//! Expressions live in one array and point at each other by index. Locals and
//! functions are numbered; names matter only for messages and for the Luau
//! writer's choice of names.

use crate::fast::{HashMap, HashSet};

use crate::source::Span;
use crate::types::{Ty, TypeId, Types};

pub use crate::name::Name;
pub use crate::types::{EnumId, StructId};

pub type LocalId = u32;
pub type TExprId = u32;
pub type FnId = u32;

/// Operators, each with one meaning: the checker picked it from the types.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BinOp {
    Add,
    Sub,
    Mul,
    Div,
    FloorDiv,
    Mod,
    Pow,
    /// `+` on two strings.
    Join,
    Eq,
    Ne,
    Lt,
    Le,
    Gt,
    Ge,
    And,
    Or,
}

impl BinOp {
    /// The operator as Rivet writes it, for messages.
    pub fn symbol(self) -> &'static str {
        match self {
            BinOp::Add | BinOp::Join => "+",
            BinOp::Sub => "-",
            BinOp::Mul => "*",
            BinOp::Div => "/",
            BinOp::FloorDiv => "//",
            BinOp::Mod => "%",
            BinOp::Pow => "^",
            BinOp::Eq => "==",
            BinOp::Ne => "!=",
            BinOp::Lt => "<",
            BinOp::Le => "<=",
            BinOp::Gt => ">",
            BinOp::Ge => ">=",
            BinOp::And => "and",
            BinOp::Or => "or",
        }
    }
}

/// Functions every Rivet program has. Each maps to Luau's own.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Builtin {
    Print,
    /// `warn(text)`: printed as a warning, in yellow in Studio's output.
    Warn,
    Error,
    /// `expect(ok)` in a `test`: the test fails here when `ok` is false.
    Expect,
    /// `expect(a == b)`, or another comparison, on values a failure can
    /// show: its values are the two sides, and a failure shows both.
    ExpectCmp(BinOp),
    /// `expect(a and b)`: an `expect` of each, in order, so a failure names
    /// the one that isn't so. Its values are those `expect`s.
    ExpectAll,
    /// `int.parse(text)`: the whole number the text writes, as Luau's
    /// `tonumber` reads it, if it is one an int holds exactly; else nil.
    ParseInt,
    /// `number.parse(text)`: the number the text writes, if it is one and
    /// neither an infinity nor NaN; else nil.
    ParseNumber,
    /// A string as Rivet writes it, in quotes with its escapes: how a string
    /// inside a list, map or struct is shown (`check/show.rs`).
    Quote,
    /// The test of a `bench`'s `measure` loop: true while the runner wants
    /// another run (`runtime::BENCH`).
    Measuring,
    /// `list[a..b]`: a new list of the items at `a` to `b`, as `for i in
    /// a..b` counts them (`runtime::SUB_LIST`).
    SubList,
    /// Before a state machine's place is set: the enum, the case it holds
    /// and the case it is given, each counted from 1, and the place as
    /// Rivet writes it. Stops, naming the line, when the first doesn't go
    /// to the second (`runtime::GO`). Left out where `crate::goes` proves
    /// it goes (`Program::goes_proven`).
    Go,
    /// After a state machine's place is set: what was tied to its case,
    /// `until guard.watch`, ends. The enum, then the struct that holds it and
    /// the field's name, or `nil` and a top-level `var`'s number
    /// (`runtime::STATE_LIFE`). Written only for an enum in
    /// `Program::lived`.
    Went,
    /// `until guard.watch`: the `Lifetime` of the case the place holds now,
    /// which ends when it is set again. Its values are `Went`'s, after the
    /// enum.
    StateLife,
    /// A value put into a `Rich`, shown as itself: its `&`, `<`, `>`, `"`
    /// and `'` written as rich text's escapes (`runtime::RICH`).
    Escape,
    /// A `Color3` as rich text's attributes take it, `#ffd700`
    /// (`runtime::RICH`).
    Hex,
}

impl Builtin {
    pub const ALL: [Builtin; 4] = [
        Builtin::Print,
        Builtin::Warn,
        Builtin::Error,
        Builtin::Expect,
    ];

    pub fn name(self) -> &'static str {
        match self {
            Builtin::Print => "print",
            Builtin::Warn => "warn",
            Builtin::Error => "error",
            Builtin::Expect | Builtin::ExpectCmp(_) | Builtin::ExpectAll => "expect",
            Builtin::ParseInt => "rivet_int_parse",
            Builtin::ParseNumber => "rivet_number_parse",
            Builtin::Quote => "rivet_quote",
            Builtin::Measuring => "rivet_measuring",
            Builtin::SubList => "rivet_sub_list",
            Builtin::Go => "rivet_go",
            Builtin::Went => "rivet_went",
            Builtin::StateLife => "rivet_state_life",
            Builtin::Escape => "rivet_rich",
            Builtin::Hex => "rivet_hex",
        }
    }
}

/// What `TExprKind::ListFn` makes of a list.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ListFn {
    /// The first item the function says yes to, or nil.
    Find,
    /// A new list of the items the function says yes to, in order.
    Filter,
    /// A new list of what the function gives for each item, in order.
    Map,
    /// Whether one fits.
    Any,
    /// Whether each fits: yes for an empty list.
    All,
    /// How many fit.
    Count,
    /// `list.last()`: the last item, or nil. Its function is `|_| true`, as
    /// is the `Find` that `list.first()` is.
    Last,
    /// The item its function gives the least number for, the first of equals;
    /// one it gives nil for doesn't count.
    Least,
}

impl ListFn {
    pub fn name(self) -> &'static str {
        match self {
            ListFn::Find => "find",
            ListFn::Filter => "filter",
            ListFn::Map => "map",
            ListFn::Any => "any",
            ListFn::All => "all",
            ListFn::Count => "count",
            ListFn::Last => "last",
            ListFn::Least => "least",
        }
    }
}

/// Where a name or a function lives: on the server, on each player's client,
/// or on both, as a copy each.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Side {
    Both,
    Server,
    Client,
}

impl Side {
    pub fn name(self) -> &'static str {
        match self {
            Side::Both => "both sides",
            Side::Server => "the server",
            Side::Client => "the client",
        }
    }
}

/// A remote function: one side declares it and runs it, the other calls it.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Remote {
    No,
    /// `server remote fn`: runs on the server, called by a client.
    Server,
    /// `client remote fn`: runs on a client, called by the server.
    Client,
}

#[derive(Debug, Clone)]
pub struct Local {
    pub name: String,
    pub ty: TypeId,
    /// Declared with `var`.
    pub mutable: bool,
    pub span: Span,
    /// For a name at the top level, the side it lives on; `Both` inside
    /// functions, where scopes keep the sides apart.
    pub side: Side,
    /// Made by the optimizer, not written in the Rivet.
    pub made: Made,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Made {
    /// Written in the Rivet.
    No,
    /// Holds a value read once: its Luau name differs from every other, so
    /// it hides none.
    Read,
    /// Holds a top-level name's value, which never changes, for a loop to
    /// read without going outside its function: it takes that name.
    Copy(LocalId),
    /// Holds a tuple the `let`s after it take apart, `let (a, b) = f()`;
    /// written `local a, b = f()` when nothing else reads it.
    Parts,
}

/// How a remote sends a field, from the `@sent(...)` before it.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Sent {
    /// `@sent(nearest: 1 / 256)`: rounded to the nearest such step. A
    /// CFrame's turn is sent within `turn` radians when it says so, and whole
    /// when not.
    Nearest { step: f64, turn: Option<f64> },
    /// `@sent(never)`: the other side has the field's default.
    Never,
}

impl StructDef {
    /// What the `@sent(...)` before a field says.
    pub fn sent(&self, field: &str) -> Option<Sent> {
        self.sent.iter().find(|(n, _)| n == field).map(|(_, s)| *s)
    }

    /// Whether a remote leaves the field out.
    pub fn unsent(&self, field: &str) -> bool {
        self.sent(field) == Some(Sent::Never)
    }
}

#[derive(Debug, Clone)]
pub struct StructDef {
    pub name: String,
    /// Each field's name, type and default value.
    pub fields: Vec<(Name, TypeId, Option<TExprId>)>,
    /// `saved struct`: one for each player, loaded when they join.
    pub saved: bool,
    /// `player struct`: one for each player while they are in the game,
    /// made from its defaults when they join, gone once they have left.
    pub per_player: bool,
    /// For a saved struct, the value a new player starts with.
    pub fresh: Option<TExprId>,
    /// For a `tag struct`, the Roblox class it tags: its fields are the
    /// Instance's attributes, and its name is the tag.
    pub tag: Option<u32>,
    /// For a `type` with children, `type Chest = Model { Glow: BasePart? }`,
    /// the Roblox class: its fields are the children it holds by name, each
    /// an Instance's type, optional when it may be missing.
    pub children: Option<u32>,
    /// Each field's old name, from `@was(old)`, which a load reads when the
    /// field's own name is missing.
    pub was: Vec<Option<String>>,
    /// For a player struct, the fields marked `@life`: each goes back to its
    /// default when one of the player's lives ends.
    pub life: Vec<Name>,
    /// The fields marked `@again`: each holds a function that runs again
    /// after going back, so `crate::again` checks what is given to it.
    pub again: Vec<Name>,
    /// The bool fields marked `@once`: where one is true, the function an
    /// `@again` field holds never runs again.
    pub once: Vec<Name>,
    /// The fields marked `@private`, and where each is written: only that
    /// file, or that library, reads and sets them.
    pub private: Vec<(String, crate::source::Span)>,
    /// The fields with an `@sent(...)` before them, and what it says.
    pub sent: Vec<(String, Sent)>,
    /// For a saved or tag struct renamed, `@was(Garden)` before it: its old
    /// name, which stays the name of its data store or its tag, so the
    /// saves and the Instances tagged before the rename are still its own;
    /// and where the `@was` is written.
    pub kept_as: Option<(String, crate::source::Span)>,
    /// For an `entity struct`, the side its things live on: `Ty::Entity`
    /// is a handle, and the fields are columns of one table.
    pub entity: Option<Side>,
    /// A generic struct's type parameters, `T` in `struct Signal[T]`, each a
    /// `Ty::Param`: its fields' and methods' types name them, and a use,
    /// `Signal[int]`, puts a type in each one's place.
    pub params: Vec<TypeId>,
    /// Its methods, `fn fire(self, value: T)`, by name: each a function
    /// whose first value is `self`.
    pub methods: Vec<(String, FnId)>,
    /// For an `input struct`, the side that hears it: the server, which
    /// each player's client sends their actions to, or the client alone
    /// (`client input struct`). Its fields are the actions, each made on the
    /// client as one of Roblox's `InputAction`s; their keys are in
    /// `Program::inputs`.
    pub input: Option<Side>,
    /// Whether it is an `asset struct`: its fields are Roblox's assets,
    /// `Animation`s and `Sound`s, whose ids and settings are in
    /// `Program::assets`.
    pub asset: bool,
    /// `value struct`: its fields are fixed once it is made, and each value
    /// is made once, so `==`, a map's keys and a set's values go by value.
    pub value: bool,
}

/// An `asset struct`'s fields, each an animation or a sound with its id and
/// what `@id` sets: made once on each side as a template Instance, and
/// loaded once on each rig or Instance that `Axe.of(x)` names.
#[derive(Debug, Clone)]
pub struct AssetDef {
    pub sid: StructId,
    pub items: Vec<AssetItem>,
}

#[derive(Debug, Clone)]
pub struct AssetItem {
    pub name: String,
    /// `true` for a `Sound`, `false` for an `Animation` or an `Image`.
    pub sound: bool,
    /// `true` for an `Image`: its content id, a string.
    pub image: bool,
    /// `true` for a `Model` or a `MeshPart`, read from its file: it is kept
    /// in ReplicatedStorage, where `Clone` copies it.
    pub model: bool,
    /// The content id: `rbxassetid://522635514`, or a file Roblox ships,
    /// `rbxasset://sounds/swordslash.wav`.
    pub id: String,
    /// What `@id` sets on each track or sound, as Roblox's properties and
    /// their values in Luau: `Priority`, `Looped`, `Volume`,
    /// `PlaybackSpeed`, `RollOffMaxDistance`.
    pub props: Vec<(String, String)>,
    /// `@file("sounds/thunk.ogg")`: the file in the game's folder whose id
    /// on Roblox `rivet assets` keeps in `assets.lock`. `id` is that id, put
    /// in from the lock after checking, or empty when it isn't uploaded. An
    /// animation in a `.glb` has its name after a `#`, as in the lock.
    pub file: Option<String>,
    /// Where its `@id` or `@file` is.
    pub at: crate::source::Span,
}

/// A character's moves an `asset struct` can give with `animate`: each
/// field's name, then the value under Roblox's `Animate` script that holds
/// it, and the name of the `Animation` in that value.
pub const MOVES: [(&str, &str, &str); 9] = [
    ("idle", "idle", "Animation1"),
    ("walk", "walk", "WalkAnim"),
    ("run", "run", "RunAnim"),
    ("jump", "jump", "JumpAnim"),
    ("fall", "fall", "FallAnim"),
    ("climb", "climb", "ClimbAnim"),
    ("swim", "swim", "Swim"),
    ("swim_idle", "swimidle", "SwimIdle"),
    ("sit", "sit", "SitAnim"),
];

/// An `input struct`'s actions, each with its keys: made on the client as
/// an `InputContext` of `InputAction`s, each holding an `InputBinding` per
/// key, and a touch button for `touch:`.
#[derive(Debug, Clone)]
pub struct InputDef {
    pub sid: StructId,
    pub actions: Vec<ActionDef>,
}

#[derive(Debug, Clone)]
pub struct ActionDef {
    pub name: String,
    /// What its state is: `Bool`, `Direction1D` or `Direction2D`, Roblox's
    /// `InputActionType` for a `bool`, `number` or `Vector2` field; `Aim`
    /// for an `Aim`, a `bool` whose press says where.
    pub kind: ActionKind,
    pub keys: Vec<Keys>,
    /// The text of the touch button Rivet makes for it, if any. An `Aim`'s
    /// button picks which of its struct's `Aim`s a tap on the world presses.
    pub touch: Option<String>,
    /// What the game's server hears of it, and so what each client sends:
    /// worked out from the whole game but its tests.
    pub hears: Hears,
    /// `@limit(per_second: n)`: how many presses a second each player's
    /// client may send of it; one past that is dropped, with its release.
    pub limit: Option<f64>,
    /// `vr: .ButtonR1`: the button bound in place of its gamepad ones while
    /// the player wears a headset, whose controllers report as a gamepad;
    /// `vr: nil`, `Some(None)`, binds none there.
    pub vr: Option<Option<Keys>>,
    /// A `Pose`'s `@track(.RightHand)`: the `UserCFrame` it follows, and
    /// its `@reach(n)`, the studs from what the server measures it from (a
    /// hand from the head, the head from the character's root) past which
    /// the server pulls it back.
    pub track: Option<(String, f64)>,
}

impl ActionDef {
    /// The events what its client sends fires on the server, as
    /// `InputSignal` numbers them: 0 `Pressed`, 1 `Released`, 2
    /// `StateChanged`. A stop names a call of each, and a press or release
    /// goes among the last calls the server heard.
    pub fn heard_events(&self) -> &'static [u8] {
        match self.hears {
            Hears::Nothing => &[],
            Hears::Presses => &[0],
            Hears::Releases => &[1],
            Hears::Changes if self.kind.button() => &[0, 1, 2],
            Hears::Changes => &[2],
        }
    }
}

/// What a server hears of an action of an `input struct`, from what the
/// game, its tests aside, reads of it on the server.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum Hears {
    /// Nothing: its client sends nothing.
    #[default]
    Nothing,
    /// Only `Pressed`: its client sends each press, with no state.
    Presses,
    /// Only `Released`: its client sends each release, with no state.
    Releases,
    /// Its state, `StateChanged`, or both `Pressed` and `Released`: its
    /// client sends each change, with the state.
    Changes,
}

impl Hears {
    /// What a server that hears this and an `InputSignal` of `which` (0
    /// `Pressed`, 1 `Released`, 2 `StateChanged`), or the state when
    /// `which` is 3, hears in all.
    pub fn and(self, which: u8) -> Hears {
        match (self, which) {
            (Hears::Nothing | Hears::Presses, 0) => Hears::Presses,
            (Hears::Nothing | Hears::Releases, 1) => Hears::Releases,
            _ => Hears::Changes,
        }
    }

    /// Whether a server that hears this hears `which`, as `and` takes it.
    pub fn covers(self, which: u8) -> bool {
        self.and(which) == self
    }

    /// Its name in the Luau Rivet writes: `rivet_heard` and `rivet_input`
    /// read it.
    pub fn luau(self) -> &'static str {
        match self {
            Hears::Nothing => "nil",
            Hears::Presses => "\"presses\"",
            Hears::Releases => "\"releases\"",
            Hears::Changes => "\"changes\"",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ActionKind {
    Bool,
    Direction1D,
    Direction2D,
    /// An `Aim`: a button, a `Bool` on Roblox, whose press says where the
    /// player aims (`Aim`): the mouse, the middle of the screen on a
    /// gamepad, or the tap that pressed it on touch.
    Aim,
    /// A `CFrame` with `@track(.RightHand)`: where the player's head or a
    /// hand is in the world, from the headset, or without one from the
    /// camera and where the player aims. Rivet's own, not an `InputAction`.
    Pose,
}

impl ActionKind {
    /// Its name in the Luau Rivet writes: Roblox's `InputActionType`, or
    /// `Aim`, which the client makes a `Bool`.
    pub fn name(self) -> &'static str {
        match self {
            ActionKind::Bool => "Bool",
            ActionKind::Direction1D => "Direction1D",
            ActionKind::Direction2D => "Direction2D",
            ActionKind::Aim => "Aim",
            ActionKind::Pose => "Pose",
        }
    }

    /// Whether it is pressed and let go, as a button is.
    pub fn button(self) -> bool {
        matches!(self, ActionKind::Bool | ActionKind::Aim)
    }
}

/// One binding of an action, by Roblox's `KeyCode` names.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Keys {
    /// A key, a button, a trigger or a stick: the binding's `KeyCode`.
    One(String),
    /// `(.Q, .E)`: the binding's `Down` and `Up`, so a `number` goes -1 or 1.
    Two(String, String),
    /// `(.W, .A, .S, .D)`: `Up`, `Left`, `Down` and `Right`, for a `Vector2`.
    Four(String, String, String, String),
}

impl Keys {
    /// Each key with the part of the state it moves: `""` for the whole of
    /// it, or `-`, `+` for a pair and `up`, `left`, `down`, `right`.
    pub fn parts(&self) -> Vec<(&str, &'static str)> {
        match self {
            Keys::One(k) => vec![(k.as_str(), "")],
            Keys::Two(a, b) => vec![(a.as_str(), "-"), (b.as_str(), "+")],
            Keys::Four(u, l, d, r) => vec![
                (u.as_str(), "up"),
                (l.as_str(), "left"),
                (d.as_str(), "down"),
                (r.as_str(), "right"),
            ],
        }
    }
}

impl StructDef {
    /// The name Roblox keeps it by: a saved struct's data store, or a tag
    /// struct's tag. Its own name, or the old name `@was` gives.
    pub fn kept_name(&self) -> &str {
        self.kept_as.as_ref().map_or(&self.name, |(n, _)| n)
    }

    /// An entity struct's fields that sort its things into groups, when it
    /// is kept in groups (`Program::grouped`): its `bool` fields, and its
    /// optional fields, by whether they hold a value, the first three in the
    /// order written.
    pub fn keys(&self, types: &Types) -> Vec<u32> {
        self.fields
            .iter()
            .enumerate()
            .filter(|(_, (_, t, _))| matches!(types.get(*t), Ty::Bool | Ty::Optional(_)))
            .map(|(i, _)| i as u32)
            .take(3)
            .collect()
    }

    /// The index of a field.
    pub fn field_index(&self, name: &str) -> Option<u32> {
        self.fields
            .iter()
            .position(|(n, _, _)| n == name)
            .map(|i| i as u32)
    }
}

#[derive(Debug, Clone)]
pub struct CaseDef {
    pub name: String,
    /// Each value's name and type; empty for a case with none.
    pub fields: Vec<(String, TypeId)>,
    /// The cases it goes to, `-> Listen | Chase`, in a state machine: an
    /// enum one of whose cases says where it goes. Empty for a case that
    /// goes nowhere, an end.
    pub goes: Vec<u32>,
}

impl CaseDef {
    /// The names a save keeps a case's values under, in order: each one's
    /// own, or for one without a name its place, from 1.
    pub fn kept_names(&self) -> Vec<String> {
        let named = |(i, (name, _)): (usize, &(String, TypeId))| {
            if name.is_empty() {
                (i + 1).to_string()
            } else {
                name.clone()
            }
        };
        self.fields.iter().enumerate().map(named).collect()
    }
}

#[derive(Debug, Clone)]
pub struct EnumDef {
    pub name: String,
    pub cases: Vec<CaseDef>,
    /// A generic enum's type parameters, as a struct's.
    pub params: Vec<TypeId>,
    /// Its functions by name: a method, `ore.worth()`, or one called on
    /// the enum's name, `Ore.all()`.
    pub methods: Vec<(String, FnId)>,
    /// Whether a case says where it goes, `-> Listen | Chase`.
    pub machine: bool,
}

impl EnumDef {
    /// Whether any case holds values. An enum whose cases hold none is a
    /// string in Luau; one whose cases do is a table, its case first.
    pub fn has_data(&self) -> bool {
        self.cases.iter().any(|c| !c.fields.is_empty())
    }

    /// Whether it is a state machine: a place that holds it goes only from
    /// a case to one its `->` names.
    pub fn machine(&self) -> bool {
        self.machine
    }

    /// Whether case `from` goes to case `to`.
    pub fn goes(&self, from: u32, to: u32) -> bool {
        self.cases[from as usize].goes.contains(&to)
    }

    /// Where case `from` goes, as an error says it: "Search or Patrol", or
    /// "nowhere".
    pub fn goes_text(&self, from: u32) -> String {
        let names: Vec<&str> = self.cases[from as usize]
            .goes
            .iter()
            .map(|&c| self.cases[c as usize].name.as_str())
            .collect();
        match names.len() {
            0 => "nowhere".to_string(),
            1 => names[0].to_string(),
            n => format!("{} or {}", names[..n - 1].join(", "), names[n - 1]),
        }
    }
}

/// The most characters a string a client sends a server remote may hold,
/// unless the remote's `@limit` names it: past it, or not valid UTF-8, the
/// call is dropped before the remote runs.
pub const STRING_CAP: u32 = 200;

/// The most items a list or map a client sends a server remote may hold,
/// unless the remote's `@limit` names it, as `STRING_CAP` is for strings.
pub const ITEM_CAP: u32 = 200;

/// A developer product as a game declares it. `rivet products` and `rivet
/// publish` make it on Roblox through Open Cloud (`products.rs`) and write
/// its id into rivet.lock, which the build reads.
#[derive(Debug, Clone, PartialEq)]
pub struct Product {
    /// The name players see in the purchase prompt, one per game.
    pub name: String,
    pub robux: u64,
    pub description: String,
    /// Its id in the game rivet.lock names, or `None` before it is made.
    pub id: Option<u64>,
}

#[derive(Debug, Clone)]
pub struct Function {
    pub name: String,
    /// A generic function's type parameters, `T` in `fn first[T]`: each a
    /// `Ty::Param`. Luau has one function for every type put in their place.
    pub generics: Vec<TypeId>,
    pub params: Vec<LocalId>,
    /// `fn total(prices: int...)`: its last parameter takes any number of
    /// values, a list of them inside, `[int]`.
    pub many: bool,
    /// Each parameter's default, `radius: number = 10`, worked out where it
    /// is called; empty when none has one.
    pub defaults: Vec<Option<TExprId>>,
    pub ret: TypeId,
    /// `fn every(seconds: number, turn: block) until life`: it lasts until
    /// what its call's `until` says. Its last parameter is `life`, a
    /// `Lifetime` the call gives, never by position or name.
    pub until: bool,
    pub body: Block,
    pub span: Span,
    pub side: Side,
    pub remote: Remote,
    /// `@limit(per_second: n)` on a server remote: how many calls each
    /// player may make a second, the rest dropped.
    pub limit: Option<f64>,
    /// `@limit(text: n)` on a server remote: the most characters a string
    /// value may hold, or items a list or map value, by its local, in place
    /// of `STRING_CAP` or `ITEM_CAP`.
    pub caps: Vec<(LocalId, u32)>,
    /// `@product("250 coins", robux: 25)` on a server remote: a developer
    /// product. A client's call opens Roblox's purchase prompt, and once the
    /// player has paid the server runs it, exactly once for each purchase,
    /// with the player's saved struct, which is written before Roblox hears
    /// it was given.
    pub product: Option<Product>,
    /// `@latest` on a client remote: sent through an UnreliableRemoteEvent,
    /// for state where only the newest value matters. The client runs only
    /// a call newer than the last it ran, and the newest call still arrives:
    /// it goes again reliably when no newer one follows soon, and a player
    /// who joins gets the last call to every player.
    pub latest: bool,
    /// `event fn name(...)`: an event of the game's own, with no body. A
    /// call runs every `on name` block, in the order they began to listen;
    /// in Luau the name is a table of them (`runtime::EVENTS`).
    pub event: bool,
    /// `saved remote fn strike(person: Person, ...)`: it runs on the server
    /// that has the player's save, whichever server calls it.
    pub ruling: Option<Ruling>,
    /// `test("name") { ... }`: a test, run by `rivet test` off Roblox and
    /// never by the game.
    pub test: Option<String>,
    /// `test fn check(...)`: a helper that only tests call, by where its
    /// whole declaration is. It may do what a test may, and the game's
    /// modules leave it out.
    pub helper: Option<Span>,
    /// `test("name", empty: true) { ... }`: it begins with none of the
    /// game's own top lines run (`Program::top_lines`).
    pub empty: bool,
}

/// What a `saved remote fn` is besides a function.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Ruling {
    /// The saved struct it changes, its first parameter's.
    pub of: StructId,
    /// The event `on strike` hears: an `event` function of the same name,
    /// called by the runtime once the store has what it did.
    pub done: FnId,
}

impl Function {
    /// A test, or a helper only tests call: none of the game's own.
    pub fn tests(&self) -> bool {
        self.test.is_some() || self.helper.is_some()
    }
}

/// One pattern of a `match` arm.
#[derive(Debug, Clone, PartialEq)]
pub enum Pattern {
    /// `_`: anything.
    Any,
    /// A case of a Rivet enum, by its index, with a name for each of its
    /// values, or none for `_`. A case named among its values,
    /// `Err(TooPoor)`, has a name the arm's guard tests.
    Case(u32, Vec<Option<LocalId>>),
    /// A value the scrutinee must equal: a number, string or bool written
    /// out, or a Roblox enum item.
    Value(TExprId),
}

#[derive(Debug, Clone, PartialEq)]
pub struct Arm {
    /// More than one for `a | b => ...`; none of them names values then.
    /// Alternatives that name cases among one case's values,
    /// `Err(TooPoor) | Err(Locked)`, are one pattern and a guard.
    pub pats: Vec<Pattern>,
    /// The `if` written on the arm, after the tests of cases named among a
    /// case's values.
    pub guard: Option<TExprId>,
    pub body: Block,
    /// The cases of a Rivet enum named among the case's values, when the
    /// guard tests only those, all in one value: what the arm covers.
    pub within: Option<Within>,
}

/// `Err(TooPoor) | Err(Locked)`: the arm takes these cases of the enum in
/// one of its case's values, the one at `slot`.
#[derive(Debug, Clone, PartialEq)]
pub struct Within {
    pub slot: usize,
    pub of: EnumId,
    pub cases: Vec<u32>,
    /// The arm has an `if` of its own besides, so it covers nothing.
    pub guarded: bool,
}

#[derive(Debug, Clone, PartialEq)]
pub enum Piece {
    Text(String),
    Value(TExprId),
}

#[derive(Debug, Clone, Default, PartialEq)]
pub struct Block {
    pub stmts: Vec<TStmt>,
    /// The last line, when it gives the block's value.
    pub tail: Option<TExprId>,
}

/// Where an assignment writes.
#[derive(Debug, Clone, PartialEq)]
pub enum Place {
    Local(LocalId),
    /// A property, a struct's field.
    Field(TExprId, Name),
    /// A map's entry.
    Index(TExprId, TExprId),
    /// A list's place, which must already hold a value.
    ListIndex(TExprId, TExprId),
}

#[derive(Debug, Clone, PartialEq)]
pub enum TStmt {
    /// `let` and `var`.
    Let {
        local: LocalId,
        value: TExprId,
        span: Span,
    },
    Expr {
        expr: TExprId,
        span: Span,
    },
    Assign {
        place: Place,
        value: TExprId,
        span: Span,
    },
    While {
        cond: TExprId,
        body: Block,
        span: Span,
    },
    /// `for i in a..b`, both ends in.
    Range {
        var: Option<LocalId>,
        from: TExprId,
        to: TExprId,
        body: Block,
        span: Span,
    },
    /// `for x in list`.
    Each {
        /// Over a map, `for (key, value) in m`: the key's name, and `var`
        /// is the value's. Over a list, `for (i, x) in list.enumerate()`:
        /// each item's place (`Program::walks_list`). Over a set, the value.
        key: Option<LocalId>,
        var: Option<LocalId>,
        list: TExprId,
        body: Block,
        span: Span,
    },
    /// A named function declared here.
    Fn {
        f: FnId,
        span: Span,
    },
    /// `on signal |a, b| { ... }`; with `until`, the handler goes when that
    /// Instance is destroyed.
    On {
        signal: TExprId,
        until: Option<TExprId>,
        params: Vec<LocalId>,
        body: Block,
        span: Span,
    },
    /// `after(seconds) { ... }`: the block runs `seconds` from now, unless
    /// its `until` has ended.
    After {
        delay: TExprId,
        until: Option<TExprId>,
        body: Block,
        span: Span,
    },
    /// `spawn { ... }`: the block runs now, on its own thread, so a wait in it
    /// does not hold up the lines after.
    Spawn {
        until: Option<TExprId>,
        body: Block,
        span: Span,
    },
    /// `client { ... }`: lines each player's client runs when it starts.
    Client {
        body: Block,
        span: Span,
    },
    /// `defer { ... }`: `body` runs when the block this is in ends, however
    /// it ends, after everything else in it; several run last first. It
    /// cannot wait, and nothing in it leaves it.
    Defer {
        body: Block,
        span: Span,
    },
}

/// What a walk over a program meets (`Program::walk_expr`).
#[derive(Clone, Copy)]
pub enum At<'a> {
    Expr(TExprId),
    Stmt(&'a TStmt),
}

impl TStmt {
    pub fn span(&self) -> Span {
        match self {
            TStmt::Let { span, .. }
            | TStmt::Expr { span, .. }
            | TStmt::Assign { span, .. }
            | TStmt::While { span, .. }
            | TStmt::Range { span, .. }
            | TStmt::Each { span, .. }
            | TStmt::Fn { span, .. }
            | TStmt::On { span, .. }
            | TStmt::After { span, .. }
            | TStmt::Spawn { span, .. }
            | TStmt::Client { span, .. }
            | TStmt::Defer { span, .. } => *span,
        }
    }
}

/// The kinds that only give a value, their own values aside: nothing changes
/// or waits, and none stops, leaves or asks Roblox for anything. With
/// `asks_kinds!`, for a `match` that says what a node does: it names every
/// other kind and has no `_`, so a kind added to `TExprKind` doesn't compile
/// until each such `match` says what it does. A kind forgotten in one was run
/// in another order at `-O1` (`tests/cases/kinds-in-order.rivet`).
macro_rules! gives_kinds {
    () => {
        TExprKind::Number(_)
            | TExprKind::Tuned(..)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::Nil
            | TExprKind::Local(_)
            | TExprKind::Fn(_)
            | TExprKind::Global(_)
            | TExprKind::Service(_)
            | TExprKind::Not(_)
            | TExprKind::NewStruct(..)
            | TExprKind::NewList(_)
            | TExprKind::ListLen(_)
            | TExprKind::Join(..)
            | TExprKind::Contains(..)
            | TExprKind::MapLen(_)
            | TExprKind::MapEmpty(..)
            | TExprKind::Interp(_)
            | TExprKind::NewCase(..)
            | TExprKind::IsCase(..)
            | TExprKind::EnumItem(..)
            | TExprKind::Tuple(_)
            | TExprKind::TupleGet(..)
            | TExprKind::MakeOk(_)
            | TExprKind::MakeErr(_)
            // A mark: the call inside is what waits.
            | TExprKind::Await(_)
            // They choose which of their values and blocks run.
            | TExprKind::If { .. }
            | TExprKind::Match { .. }
            | TExprKind::Coalesce(..)
            | TExprKind::OrElse(..)
            // It runs where it is called.
            | TExprKind::Closure { .. }
            // Rivet's own events and tables, made before the game's lines.
            | TExprKind::SavedLoaded(_)
            | TExprKind::SavedNotLoaded(_)
            | TExprKind::SavedMine(_)
            | TExprKind::PlayerAdded(_)
            | TExprKind::PlayerLife(_)
            | TExprKind::TagSignal(..)
            | TExprKind::EntityHas(..)
            | TExprKind::EntityLen(_)
            | TExprKind::InputContext(_)
            | TExprKind::InputAction(..)
            | TExprKind::InputSignal(..)
    };
}
pub(crate) use gives_kinds;

/// The kinds that ask Roblox or Rivet's runtime for something as it is now,
/// and change nothing: where one runs among the lines around it doesn't
/// count, but it is work, so it isn't run twice or left out as a value is.
macro_rules! asks_kinds {
    () => {
        TExprKind::Index(..)
            | TExprKind::AsClass(..)
            | TExprKind::AsTag(..)
            | TExprKind::AsKids(..)
            | TExprKind::Attr(..)
            | TExprKind::Tagged(_)
            | TExprKind::SavedOf(..)
            | TExprKind::PlayerOf(..)
            | TExprKind::InputState(..)
            | TExprKind::InputOf(..)
            | TExprKind::AssetTemplate(..)
            | TExprKind::Animates(..)
    };
}
pub(crate) use asks_kinds;

#[derive(Debug, Clone, PartialEq)]
pub enum TExprKind {
    Number(f64),
    String(String),
    Bool(bool),
    Nil,
    Local(LocalId),
    /// A named function, as a value or to call.
    Fn(FnId),
    /// A Luau global the program reads, such as `workspace`.
    Global(String),
    /// A Roblox service, such as `Players`, read once at the top.
    Service(String),
    Binary(BinOp, TExprId, TExprId),
    Not(TExprId),
    Neg(TExprId),
    /// A call of a function value.
    Call(TExprId, Vec<TExprId>),
    /// `object:Name(args)`: a Roblox method.
    Method(TExprId, String, Vec<TExprId>),
    /// `Color3.fromRGB(args)`, `math.random(args)`: a dotted Luau function.
    Static(String, Vec<TExprId>),
    Builtin(Builtin, Vec<TExprId>),
    /// `object.Name`: a property, a field, a data type's field.
    Field(TExprId, Name),
    /// `map[key]`.
    Index(TExprId, TExprId),
    /// `map.remove(key)`.
    Remove(TExprId, TExprId),
    /// `Part(Name: "x", Parent: workspace)`: `Parent` is always set last.
    NewInstance(String, Vec<(Name, TExprId)>),
    /// A struct, with its fields in the order written.
    NewStruct(StructId, Vec<(Name, TExprId)>),
    /// A map, `["Ana": 9]`, or an empty one, `[:]`.
    NewMap(Vec<(TExprId, TExprId)>),
    /// `[a, b, c]`.
    NewList(Vec<TExprId>),
    /// `list[i]`, which stops with an error past either end.
    ListIndex(TExprId, TExprId),
    /// `list.len()`.
    ListLen(TExprId),
    /// `list.push(value)`.
    Push(TExprId, TExprId),
    /// `list.clear()`.
    Clear(TExprId),
    /// `list.retain(keep)`: keeps the values `keep` says yes to, in order.
    Retain(TExprId, TExprId),
    /// `list.sort(before)`: puts the list in order, `a` before `b` where
    /// `before(a, b)`; values neither is before keep their order.
    Sort(TExprId, TExprId),
    /// `list.remove(i)`: takes the value at `i` out, moving the rest down,
    /// and gives it; stops with an error past either end.
    ListRemove(TExprId, TExprId),
    /// `list.join(sep)`: a list of strings as one, `sep` between each two.
    Join(TExprId, TExprId),
    /// `list.find(|x| test)`, `list.filter(|x| keep)` or `list.map(|x|
    /// value)`: a value made by a function run on each item, in order, over
    /// the list as it is when it starts. A function written in place runs in
    /// place, as `retain`'s does.
    ListFn(ListFn, TExprId, TExprId),
    /// `list.contains(value)`: whether an item is `==` to the value.
    Contains(TExprId, TExprId),
    /// `list.pop()`: the last item, taken out; nil when there is none.
    Pop(TExprId),
    /// `map.len()`: how many keys a map holds, counted one by one; and
    /// `set.len()`, how many values a set holds.
    MapLen(TExprId),
    /// `map.len() == 0`, or with `true` as false, `map.len() > 0`: whether a
    /// map or set holds nothing, without counting its keys.
    MapEmpty(TExprId, bool),
    /// `Set(list)`: a set of a list's values.
    NewSet(TExprId),
    /// `set.add(value)`. A set's `remove`, `clear` and `len` are a map's,
    /// and `has(value)` reads it as a map's key.
    SetAdd(TExprId, TExprId),
    /// `"text {value} text"`.
    Interp(Vec<Piece>),
    /// A case of a Rivet enum, by its index, with its values.
    NewCase(EnumId, u32, Vec<TExprId>),
    /// `x is .Down`: whether an enum's value, which may be nil, is this case,
    /// whatever the case holds. `x == .Put(which)` gives the values it must
    /// hold too, every one of them. A case that holds nothing is one value,
    /// compared with `Binary`.
    IsCase(TExprId, u32, Vec<TExprId>),
    Match {
        scrutinee: TExprId,
        arms: Vec<Arm>,
    },
    /// `|a, b| ...`: a function value.
    Closure {
        params: Vec<LocalId>,
        body: Block,
    },
    /// `remote.all(values)`: a client remote, called on every client.
    FireAll(FnId, Vec<TExprId>),
    /// `Progress.of(player)`: the player's saved struct, once loaded.
    SavedOf(StructId, TExprId),
    /// `Progress.trade(a, b, |x, y| { ... })`: both players' saves changed
    /// by the function, kept whole or not at all. Waits; gives whether it was
    /// kept.
    SavedTrade(StructId, TExprId, TExprId, TExprId),
    /// `Progress.save(player)`: the player's save is written now. Waits;
    /// gives whether the store has it.
    SavedSave(StructId, TExprId),
    /// `Progress.hold(user, until: body)`: this server keeps the save, with
    /// the player here or not, until the last says. Waits while it loads;
    /// gives it, or nil where this server can't have it.
    SavedHold(StructId, TExprId, TExprId),
    /// `strike(user, why)`: a `saved remote fn`, run where that player's save
    /// is. Waits; gives what it gave, or nil (`false` where it gives nothing)
    /// when no server did it.
    SavedAsk(FnId, TExprId, Vec<TExprId>),
    /// `Progress.added`: fires when a player's saved struct has loaded.
    SavedLoaded(StructId),
    /// `Progress.not_loaded`: fires when a player's saved struct did not
    /// load at the first tries.
    SavedNotLoaded(StructId),
    /// `Ready.of(player)`: the player's `player struct`, while they are in
    /// the game.
    PlayerOf(StructId, TExprId),
    /// `Ready.added`: fires for each player's `player struct`, those there
    /// already first.
    PlayerAdded(StructId),
    /// `Ready.reset()`: every player's `player struct` set back to its
    /// defaults, in place.
    PlayerReset(StructId),
    /// Fires with a player and their `player struct` when one of their
    /// lives ends: at death, when the character is removed, or as they
    /// leave. Heard only by the handler `check` writes for its `@life`
    /// fields.
    PlayerLife(StructId),
    /// That player's struct's `@life` fields set back to their defaults, in
    /// place.
    PlayerLifeReset(StructId, TExprId),
    /// `Enum.PartType.Cylinder`.
    EnumItem(String, String),
    /// `if cond { } else { }`; with `bind`, `if let bind = cond { }`, where
    /// `cond` may be nil and `then` runs when it is not.
    If {
        cond: TExprId,
        bind: Option<LocalId>,
        then: Block,
        els: Option<Block>,
    },
    /// `a ?? b`: `b` runs only when `a` is nil.
    Coalesce(TExprId, TExprId),
    /// `Ok(value)`, or `Ok()` for a `Result[(), E]`: in Luau, the value
    /// itself.
    MakeOk(Option<TExprId>),
    /// `Err(e)`: in Luau, `{rivet_err, e}`.
    MakeErr(TExprId),
    /// `try result`: the `Ok`'s value, or the function gives back the `Err`.
    Try(TExprId),
    /// `try` before a Roblox call: the call's value, or, when Roblox stops
    /// it with an error, the function gives back `Err(message)`.
    TryCall(TExprId),
    /// `catch` before a Roblox call: `Ok` with the call's value, or `Err`
    /// with what Roblox stopped it with.
    Catch(TExprId),
    /// `result ?? b`: the `Ok`'s value, or `b` when it is an `Err`.
    OrElse(TExprId, TExprId),
    Return(Option<TExprId>),
    /// `break`; with a local, it is set true first: a `break outer` or
    /// `continue outer` leaving a loop inside `outer`, which the lines
    /// after each loop it leaves read (check.rs, `a_loop`).
    Break(Option<LocalId>),
    Continue,
    /// `value as? Class`: the value when it is a `Class`, else nil. From
    /// `any`, the class is `type:int`, `type:number`, `type:string`,
    /// `type:boolean` or `type:table`, a test of what Luau value it holds.
    AsClass(TExprId, String),
    /// `value as? Rock`, for a tag struct: the Instance when it is of the
    /// tag struct's class and carries its tag, else nil.
    AsTag(TExprId, StructId),
    /// `value as? Chest`, for a `type` with children: the Instance when it is
    /// of the class and holds each child not marked `?`, of its type, else
    /// nil.
    AsKids(TExprId, StructId),
    /// `(value as? Chest)!`: the Instance as `AsKids` gives it, or a stop
    /// that names the first child missing or of another class, and its
    /// class there. With the `as?` as written and the type's name.
    AsKidsSure(TExprId, StructId, String, String),
    /// `chest.Glow`: the child of that name, of the child's type. One not
    /// marked `?` stops, naming the line, when it is gone; one marked `?` is
    /// nil when it is missing or of another type.
    Child(TExprId, StructId, u32),
    /// `await body as? Character`: waits until the Instance holds each child
    /// not marked `?`, of its type; `nil` when it is destroyed first.
    AsKidsWait(TExprId, StructId),
    /// `await player.Backpack`: a child marked `?`, waited for until one of
    /// that name and type is there; `nil` when the parent is destroyed first.
    ChildWait(TExprId, StructId, u32),
    /// `await scored`: waits until the game's own event is next called, and
    /// gives its values; the event is `TExprKind::Fn`.
    EventWait(TExprId),
    /// `rock.hits`: a tag struct's field, read from the Instance's
    /// attribute; its default when the attribute is missing or not of the
    /// field's type.
    Attr(TExprId, StructId, u32),
    /// `await rock.target`: a tag struct's Instance field, waited for until
    /// the Instance is on this side; `nil` when the field is empty or the
    /// Instance is gone.
    AttrWait(TExprId, StructId, u32),
    /// `rock.hits = value`: sets the Instance's attribute.
    SetAttr(TExprId, StructId, u32, TExprId),
    /// `Rock.add(part, hits: 3)`: sets the attributes given, then the tag;
    /// gives the part as a `Rock`.
    TagAdd(StructId, TExprId, Vec<(u32, TExprId)>),
    /// `Rock.remove(rock)`: takes the tag off.
    TagRemove(StructId, TExprId),
    /// `Rock.added` (true) or `Rock.removed` (false): an event for each
    /// Instance that gets or loses the tag; `on Rock.added` runs for those
    /// that have it already, too.
    TagSignal(StructId, bool),
    /// Every Instance with the tag and of the class, as a list: `for rock in
    /// Rock`.
    Tagged(StructId),
    /// `Mote.add(at: p)`: a new thing of an entity struct, with the values
    /// given in the order written; gives its handle.
    EntityAdd(StructId, Vec<(u32, TExprId)>),
    /// `Mote.remove(mote)`: the thing is gone; its fields can't be read.
    EntityRemove(StructId, TExprId),
    /// `Mote.has(mote)`: whether the thing is still there.
    EntityHas(StructId, TExprId),
    /// `Mote.len()`: how many there are.
    EntityLen(StructId),
    /// `for mote in Mote`: every one there is when the loop starts. Only the
    /// head of a `for`.
    Entities(StructId),
    /// `await call`: the call may wait, and other code run meanwhile. Only a
    /// mark; the call is the value.
    Await(TExprId),
    /// `(a, b)`: a tuple. A call that gives one gives its values as Luau's
    /// several values; any other tuple is a table, `{a, b}`.
    Tuple(Vec<TExprId>),
    /// The value at this place of a tuple, counted from 0, as `let (a, b)`
    /// takes it apart.
    TupleGet(TExprId, u32),
    /// A property that follows what its value reads, among an Instance's
    /// properties: the value, a function value with no parameters, is worked
    /// out now and again after each change to what it reads, which the
    /// program's `shows` name by index. Made by `crate::follow`.
    Follow(Vec<u32>, TExprId),
    /// A value given to a parameter a screen follows (`Program::lazy`): the
    /// function value worked out now and again after each change to what it
    /// reads, which the program's `shows` name by index. The call gives the
    /// value, the function and its sets. Made by `crate::follow`.
    Given(Vec<u32>, TExprId),
    /// A `let`'s value that a screen reads, worked out again where it is
    /// read (`Program::again`): the function value that works it out.
    /// Made by `crate::follow`.
    Again(TExprId),
    /// A property of an Instance made in a kept row (`Remake`'s `fields`)
    /// whose value reads the row's item only through these fields: the value
    /// is a function of the item, worked out now and again when one item's
    /// field changes. Made by `crate::follow`.
    RowField(Vec<Name>, TExprId),
    /// After a change some property or block follows: everything that
    /// follows it runs again. Made by `crate::follow`.
    Show(Vec<u32>),
    /// After `list[i].field = v`: as `Show`, but kept rows of the list set
    /// again only what reads that field of that item.
    ShowItem(Vec<u32>, TExprId, TExprId, Name),
    /// A `for`, `if` or `match` among an Instance's children: `body`, a
    /// function value with no parameters, runs now; with `shows`, after each
    /// change to what its head reads, the children it made are destroyed and
    /// it runs again.
    Remake {
        owner: TExprId,
        shows: Vec<u32>,
        body: TExprId,
        /// Of an `if` or `match`: its head, a function value that gives the
        /// number of the part to make, and what the head names, which `body`
        /// then takes. The children are made again only when it gives
        /// another. None where the block's own lines read what the head
        /// does, so any change makes it again.
        part: Option<TExprId>,
        /// A `for x in list` whose rows depend only on `x`: a row whose item
        /// is the same as before is kept rather than made again.
        keyed: bool,
        /// Whether it stays only while the struct, list or map it is made
        /// from is the very same, as a handler in it changes that or asks
        /// for it (`crate::follow`'s `itself`).
        itself: bool,
        /// Kept rows whose own lines read fields of their entity that code
        /// changes: each is made again at each change.
        anew: bool,
        /// The fields of a kept row's item that it reads only in `RowField`s.
        fields: Vec<Name>,
        /// Kept rows a list lays out: the number before the first row's, to
        /// which each adds its place as its `LayoutOrder` (`crate::order`).
        order: Option<TExprId>,
    },
    /// `Progress.mine`: on a client, its player's saved struct or player
    /// struct, as the server last sent it; the struct's defaults until then.
    SavedMine(StructId),
    /// `Net`: on a client, an input struct's `InputContext`.
    InputContext(StructId),
    /// `Net.swing`: on a client, the action's `InputAction`.
    InputAction(StructId, u32),
    /// `Net.swing.GetState()`: on a client, the action's state, of the
    /// field's type.
    InputState(StructId, u32),
    /// `Net.of(player).swing`: on the server, the state the player's client
    /// last sent for the action; its default until then.
    InputOf(StructId, u32, TExprId),
    /// `Net.swing.Pressed`, `Released` or `StateChanged` (0, 1, 2): on the
    /// server, with the player first; on a client, Roblox's own event, with
    /// the state typed.
    InputSignal(StructId, u32, u8),
    /// `Axe.chop`: an asset struct's field, its template `Animation` or
    /// `Sound`.
    AssetTemplate(StructId, u32),
    /// `Axe.of(body).chop`: the field loaded on that Instance, once: an
    /// `AnimationTrack` on its `Animator`, or a `Sound` inside it.
    AssetOf(StructId, u32, TExprId),
    /// `Heavy.animate(body) until log`: the struct's moves become the ones
    /// Roblox's `Animate` script plays for the character, until the owner
    /// ends.
    Animate(StructId, TExprId, Option<TExprId>),
    /// `Heavy.animates(body)`: whether the struct's moves are on it.
    Animates(StructId, TExprId),
    /// After a change on the server to a saved struct a client reads with
    /// `.mine`, or to what it holds: send it to its player. The struct, or
    /// with none, every one of its kind. Made by `crate::follow`.
    Dirty(StructId, Option<TExprId>),
    /// After a change on the server to a `synced var`, or to what it holds:
    /// send it to every client, once the code running now is done. Made by
    /// `crate::follow`.
    Synced(LocalId),
    /// In a test on Roblox, what its players do (`crate::tests`): its values
    /// are the player's name and where their body stands, for `Join`; the
    /// player, then the remote's values, for the rest.
    Play(Play, Vec<TExprId>),
    /// In a play build, a number of the game's that `rivet dev` can change
    /// while a match runs, by its place in `Program::numbers`, from 1; with
    /// `true`, as it was before the change being made. Made by
    /// `crate::numbers`.
    Tuned(u32, bool),
    /// Where the checker found a mistake. Never reaches the optimizer.
    Error,
}

/// What a test on Roblox does as its players.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Play {
    /// `await join("Ana")`, or `await join("Ana", at: spot)` with a body: a
    /// test player joins, and the call waits until their saves have loaded.
    Join,
    /// `await leave(ana)`: the player leaves, and the call waits until their
    /// saves are written.
    Leave,
    /// `sell(ana, 3)`: a server remote, called from that player's client.
    Call(FnId),
    /// `await ridden(ana)`: a client remote that gives back a value, which
    /// that player's side sends the test.
    Ask(FnId),
    /// `tell.last(ana)`: the value a client remote last sent that player.
    Last(FnId),
    /// `press(ana, .ButtonR2)`, `hold`, `release` or `tilt`: what that
    /// player's client sends for each action the key or touch button is
    /// bound to (`Program::input_plays`).
    Input(InputVerb, u32),
    /// `press(ana, "Buy")`, where no action's touch button says so: the
    /// player presses what their screen shows with those words, a button or
    /// a `ProximityPrompt`.
    Screen,
    /// `crash(after_writes: 2)`: the server stops just after its next writes
    /// to a data store, as if Roblox lost it: nothing more is written and
    /// its locks stay.
    Crash,
    /// `outage(seconds: 90)`: the data stores fail every request of a saved
    /// struct for that long.
    Outage,
}

/// What a test does with a key: presses it and lets go, holds it down, lets
/// go of it, or moves a stick or trigger to a value.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum InputVerb {
    Press,
    Hold,
    Release,
    Tilt,
    /// `pose(ana, .RightHand, at)`: where the player has a head or hand.
    Pose,
}

/// Checks proven never to fire, by the expression that holds each.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Proven {
    /// An int's `a // b` or `a % b` whose `b` is never 0: no test for 0.
    pub nonzero: HashSet<TExprId>,
    /// A read `list[i]` whose `i` is always one of the list's places: no
    /// past-end test.
    pub in_range: HashSet<TExprId>,
    /// The same for a write, `list[i] = v`, by its `i`.
    pub in_range_set: HashSet<TExprId>,
}

/// What a property or block can follow: a change to it runs them again.
/// Changes are told apart by type, not by value, as in `crate::effects`: a
/// write to one Coin's `value` runs everything that reads any Coin's
/// `value`. That is never wrong, only more work.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum ShowKey {
    /// A `var`.
    Local(LocalId),
    /// A struct's field.
    Field(StructId, Name),
    /// The items of lists of this type.
    List(TypeId),
    /// The entries of maps of this type.
    Map(TypeId),
    /// A tag struct's field, on any Instance with the tag: changed by
    /// whichever side sets it, and seen through the attribute's signal.
    Attr(StructId, u32),
    /// Which Instances have a tag.
    Tagged(StructId),
    /// A property of a Roblox service, `UserInputService.PreferredInput`:
    /// Roblox changes it, and its changed signal runs what follows it.
    Prop(Name, Name),
    /// A property of any Instance, by its class: `humanoid.Health`.
    Of(Name, Name),
    /// Each Instance's property read as a value is worked out, whose changed
    /// signal works it out again (`crate::follow`).
    Heard,
    /// An action's state, on a client: its `StateChanged` runs what follows
    /// it.
    Input(StructId, u32),
    /// The clock, read by `Moment.now()`: what follows it is worked out
    /// again every frame.
    Clock,
    /// What a `let` holds that the code of each frame changes: read again
    /// every frame, as the clock is.
    Often(LocalId),
    /// What a function's parameter was given to follow: the sets its call
    /// gives beside its value, none when the value follows nothing.
    Given(LocalId),
}

#[derive(Debug, Clone)]
pub struct TExpr {
    pub kind: TExprKind,
    pub ty: TypeId,
    pub span: Span,
}

#[derive(Default, Clone)]
pub struct Program {
    /// The types of what each struct and enum a remote carries holds
    /// (`Program::held`), by its type, noted once the program is checked
    /// (`Program::carry`): a `Packet[Near]`'s and a `Packet[Car]`'s fields
    /// are packed apart.
    pub carried: HashMap<TypeId, Vec<TypeId>>,
    /// Each type a `Sending[T]` is made for, the program's index in the
    /// functions the writer makes for them (`luau/sending.rs`).
    pub sendings: Vec<TypeId>,
    /// `rivet.sending`'s `Sending[T]`, in a program that reads it.
    pub sending: Option<StructId>,
    /// The structs whose values Rivet's runtime makes: `Sending[T]`, and
    /// what an action is told, `Aim`.
    pub made: Vec<StructId>,
    /// The enums of a game's lines, each written once per language in a
    /// `text` block (`crate::text`).
    pub texts: Vec<EnumId>,
    /// The game's own words for a player sent away over a save, in each
    /// language it writes them in (`crate::text::away`).
    pub sent_away: Vec<crate::text::away::Said>,
    /// The state machines some place of which an `until` ends with: a
    /// change of one of their places ends what was tied to its case
    /// (`Builtin::Went`).
    pub lived: HashSet<EnumId>,
    /// Each block given after a call, `every(5) { ... }`, by its function
    /// value, with the word a stop in it names: "`every`" for "in the
    /// `every` at main.rivet:6".
    pub blocks: HashMap<TExprId, String>,
    /// The methods an `impl` adds to each Roblox class, by the class's
    /// index in Roblox's API: `impl BasePart { fn players(self) }`.
    pub class_methods: HashMap<u32, Vec<(String, FnId)>>,
    /// The changes of a state machine's place that `crate::goes` proves
    /// go, by their `Builtin::Go`: the writer leaves the check out, at
    /// every level, since the proof is the checker's.
    pub goes_proven: HashSet<TExprId>,
    /// Each `x += v`, by the value it sets, `x + v`, with its `v`, which is
    /// worked out before `x` is read (`crate::changes`).
    pub changes: HashMap<TExprId, TExprId>,
    /// The entity structs kept in groups by their key fields, whose handles
    /// never leave a loop over them (`crate::entities::grouped`).
    pub grouped: HashSet<StructId>,
    /// The checks the optimizer proved never fire, which the writer leaves
    /// out (`crate::proofs`); empty at `-O0`.
    pub proven: Proven,
    pub types: Types,
    /// The Luau's name for each struct and enum named as another file's:
    /// the `Body` of road.rivet is `Body_road` there, and `Body` in every
    /// message (`Program::name_apart`).
    pub struct_again: HashMap<StructId, String>,
    pub enum_again: HashMap<EnumId, String>,
    /// And for each remote of the framework's named as one of the game's.
    pub fn_again: HashMap<FnId, String>,
    /// What properties and blocks follow, each a set the writer names:
    /// what changes it, and so runs them again. Made by `crate::follow`.
    pub shows: Vec<ShowKey>,
    /// For each saved struct a client reads with `.mine`, the shows its
    /// update from the server runs.
    pub mine_shows: Vec<(StructId, Vec<u32>)>,
    /// Each function's parameters a screen in it follows, in order: a call
    /// whose value follows something gives it again, with what it follows,
    /// beside it (`TExprKind::Given`). Made by `crate::follow`.
    pub lazy: HashMap<FnId, Vec<LocalId>>,
    /// The `let`s a screen reads whose values follow something: each is
    /// worked out again where the screen reads it (`TExprKind::Again`).
    /// Made by `crate::follow`.
    pub again: HashSet<LocalId>,
    /// For each function value that runs again (a following property's, a
    /// block made again, a value given again), the parameters and `let`s it
    /// reads that it works out again first, each from `lazy` or `again`.
    pub rebinds: HashMap<TExprId, Vec<LocalId>>,
    /// The warnings of what a screen reads that it can't follow, for the
    /// lints (`crate::follow`).
    pub follow_warnings: Vec<crate::diag::Diagnostic>,
    /// The fields code changes in what a screen follows through a name that
    /// holds it, `foe.health`: a row of a frame's loop reads them again.
    pub changing: HashSet<(StructId, Name)>,
    /// For each player struct a client reads with `.mine`, the fields its
    /// code there reads, in the struct's order: only these are sent.
    pub mine_fields: Vec<(StructId, Vec<Name>)>,
    pub locals: Vec<Local>,
    /// Each `fn` written inside a block, by the local that holds it: it may
    /// wait, as a top-level `fn` may, when it is only ever called.
    pub inner_fns: HashSet<LocalId>,
    pub exprs: Vec<TExpr>,
    pub fns: Vec<Function>,
    /// Each `type X = ...` without children: its name and the type it names,
    /// for the editor. Every use is that type itself.
    pub aliases: Vec<(String, TypeId)>,
    /// Every `trait`, with each of its methods as written: `fn price(self) -> int`.
    pub traits: Vec<(String, Vec<String>)>,
    pub structs: Vec<StructDef>,
    pub enums: Vec<EnumDef>,
    /// The file's top level, in order.
    pub body: Block,
    /// Which functions and top-level names each player's client needs, by
    /// index; all false for a program with no client code.
    pub client_fns: Vec<bool>,
    pub client_locals: Vec<bool>,
    /// The functions of the framework's files a game reads without `use`
    /// that nothing on the server reaches, by index: the game's own build
    /// leaves them out of the server's module (`framework::GIVEN`).
    pub server_skips: Vec<bool>,
    /// Where each of the game's own lines at the top of a file is, those that
    /// do something, `every(1) { ... }`, `on` and a call, and not those that
    /// name something: an empty test begins with none of them run.
    pub top_lines: Vec<Span>,
    /// Each `synced var`, with the client remote the checker made for it,
    /// which sets the client's copy.
    pub synced: Vec<(LocalId, FnId)>,
    /// Each `input struct`'s actions and their keys.
    pub inputs: Vec<InputDef>,
    /// Each `asset struct`'s animations and sounds.
    pub assets: Vec<AssetDef>,
    /// What each `press`, `hold`, `release` or `tilt` in a test moves: for
    /// each action its key is bound to, the struct, the action and the part
    /// of its state (`Keys::parts`). `Play::Input` holds the index.
    pub input_plays: Vec<Vec<(StructId, u32, &'static str)>>,
    /// The `bench`es: functions with a `test` name, which `rivet bench`
    /// times and `rivet test` runs once.
    pub benches: Vec<FnId>,
    /// The `story`s: client functions with a `test` name, which `rivet
    /// story` shows and `rivet test` makes once.
    pub stories: Vec<FnId>,
    /// Each Instance's block that names what it makes, `Frame() { let title =
    /// ... }`: its lines stand among those around it, so that the names are
    /// seen after it, and it is part of a screen all the same.
    pub named_blocks: Vec<Span>,
    /// What each of the game's files gives Luau code that requires it: its
    /// `pub` functions, structs and enums (`luau::exports`).
    pub exports: Vec<Export>,
    /// The paths of the files that would be in `exports`, had the game Luau
    /// of its own (`project::own_luau`).
    pub closed: Vec<String>,
    /// Each string with values that a `print` or `warn` shows as written,
    /// by its `Interp`, with each value's text as written between its
    /// braces: on Roblox the line is structured, the template and the
    /// values apart, with these as the keys (`runtime::LOGS`).
    pub logged: HashMap<TExprId, Vec<String>>,
    /// Each Luau module of the place a `use "@game/..."` with no name runs,
    /// in the order written: the server requires each as the game starts.
    pub runs: Vec<String>,
    /// In a play build, the game's numbers that `rivet dev` can change while
    /// a match runs; empty in any other (`crate::numbers`).
    pub numbers: Vec<crate::numbers::Number>,
    /// In the program a client runs, where less stands (`crate::on_client`):
    /// the bounds of each int field in the whole game, by which both sides
    /// pack it (`crate::ranges::int_fields`).
    pub bounds: Option<HashMap<(StructId, usize), crate::ranges::Bounds>>,
    /// Built for `rivet test --coverage`, which counts the lines that ran: a
    /// small function stays a call, or its own line would count as never run.
    pub counted: bool,
}

/// A file of the game as Luau code sees it: the module Rivet writes beside
/// `main` (`ServerScriptService.Rivet.shop`), typed, which gives its `pub`
/// functions, and the types of its `pub` structs and enums.
#[derive(Debug, Clone)]
pub struct Export {
    /// Its path in the game, without `.rivet`: `shop`, `shared/money`.
    pub path: String,
    /// Each `pub fn` Luau can call, by its Rivet name.
    pub fns: Vec<(String, FnId)>,
    pub structs: Vec<StructId>,
    pub enums: Vec<EnumId>,
    /// The methods of those structs and enums, by the type's name:
    /// `shop.Bag.spend(bag, 5)` in Luau.
    pub methods: Vec<(String, Vec<(String, FnId)>)>,
}

/// The expressions a node or a statement reads directly. Nearly all read a
/// few, and every pass asks this of every node, so those few are kept in
/// place, and only a longer list is one of its own.
#[derive(Debug, Clone)]
pub enum Kids {
    Few([TExprId; 6], u8),
    Many(Vec<TExprId>),
}

impl Kids {
    pub const NONE: Kids = Kids::Few([0; 6], 0);

    pub(crate) fn of(items: impl IntoIterator<Item = TExprId>) -> Kids {
        let mut few = [0; 6];
        let mut n = 0;
        let mut items = items.into_iter();
        while let Some(e) = items.next() {
            if n == few.len() {
                let mut all = Vec::with_capacity(n + 1 + items.size_hint().0);
                all.extend(few);
                all.push(e);
                all.extend(items);
                return Kids::Many(all);
            }
            few[n] = e;
            n += 1;
        }
        Kids::Few(few, n as u8)
    }

    /// What `place = value` reads: what the place is in, then the value.
    pub(crate) fn set(place: &Place, value: TExprId) -> Kids {
        match place {
            Place::Local(_) => Kids::of([value]),
            Place::Field(o, _) => Kids::of([*o, value]),
            Place::Index(o, k) | Place::ListIndex(o, k) => Kids::of([*o, *k, value]),
        }
    }
}

impl FromIterator<TExprId> for Kids {
    fn from_iter<I: IntoIterator<Item = TExprId>>(items: I) -> Kids {
        Kids::of(items)
    }
}

impl std::ops::Deref for Kids {
    type Target = [TExprId];

    fn deref(&self) -> &[TExprId] {
        match self {
            Kids::Few(few, n) => &few[..*n as usize],
            Kids::Many(all) => all,
        }
    }
}

impl IntoIterator for Kids {
    type Item = TExprId;
    type IntoIter = KidsIter;

    fn into_iter(self) -> KidsIter {
        KidsIter { kids: self, at: 0 }
    }
}

/// [`Kids`], one after another.
#[derive(Debug, Clone)]
pub struct KidsIter {
    kids: Kids,
    at: usize,
}

impl Iterator for KidsIter {
    type Item = TExprId;

    fn next(&mut self) -> Option<TExprId> {
        let e = self.kids.get(self.at).copied();
        self.at += 1;
        e
    }

    fn size_hint(&self) -> (usize, Option<usize>) {
        let n = self.kids.len().saturating_sub(self.at);
        (n, Some(n))
    }
}

impl Program {
    /// Whether a save can hold the enum's cases: a field of a kept struct holds
    /// it, at any depth.
    pub fn saves_enum(&self, e: EnumId) -> bool {
        fn holds(p: &Program, t: TypeId, e: EnumId) -> bool {
            match p.types.get(t) {
                Ty::OwnEnum(x, _) => *x == e,
                Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => holds(p, *t, e),
                Ty::Map(k, v) => holds(p, *k, e) || holds(p, *v, e),
                _ => false,
            }
        }
        let kept = self.kept();
        self.structs
            .iter()
            .enumerate()
            .any(|(i, s)| kept[i] && s.fields.iter().any(|(_, t, _)| holds(self, *t, e)))
    }

    /// The keys of an input struct's actions.
    pub fn asset(&self, sid: StructId) -> &AssetDef {
        self.assets.iter().find(|d| d.sid == sid).unwrap()
    }

    pub fn input(&self, sid: StructId) -> &InputDef {
        self.inputs.iter().find(|d| d.sid == sid).unwrap()
    }

    /// Whether a `for` goes over a list, so its `Each::key` is each item's
    /// place, not a map's key or a set's value.
    pub fn walks_list(&self, list: TExprId) -> bool {
        matches!(self.types.get(self.expr(list).ty), Ty::List(_)) && !self.walks_matches(list)
    }

    /// Whether a `for` goes over the matches of a pattern, `for word in
    /// string.gmatch(text, "%a+")`: its type is a list of them, which Luau
    /// never makes, so nothing but the loop itself holds it, and it has no
    /// places.
    pub fn walks_matches(&self, list: TExprId) -> bool {
        matches!(&self.expr(list).kind, TExprKind::Static(path, _) if path == "string.gmatch")
    }

    /// Whether a field of an entity struct kept in groups sorts its things
    /// into them (`StructDef::keys`): a loop's group knows it, and setting
    /// it moves the thing to another group.
    pub fn is_entity_key(&self, s: StructId, field: &str) -> bool {
        let def = &self.structs[s as usize];
        self.grouped.contains(&s)
            && def
                .field_index(field)
                .is_some_and(|i| def.keys(&self.types).contains(&i))
    }

    /// The events of `saved remote fn`s, `on strike`.
    pub fn dones(&self) -> impl Iterator<Item = FnId> + '_ {
        self.fns.iter().filter_map(|f| f.ruling).map(|r| r.done)
    }

    /// The types a `saved remote fn` is given and gives back, which go
    /// through a data store as a save's fields do.
    pub fn asked(&self) -> Vec<TypeId> {
        let mut out = Vec::new();
        for f in self.fns.iter().filter(|f| f.ruling.is_some()) {
            out.extend(f.params[1..].iter().map(|&l| self.locals[l as usize].ty));
            out.push(f.ret);
        }
        out
    }

    /// Which structs a data store keeps: the saved ones, and every struct
    /// a saved field holds, at any depth; and those a player struct's
    /// `.mine` sends, which go as a save's do.
    pub fn kept(&self) -> Vec<bool> {
        let mut kept: Vec<bool> = self.structs.iter().map(|s| s.saved).collect();
        for (s, names) in &self.mine_fields {
            for (name, ty, _) in &self.structs[*s as usize].fields {
                if names.contains(name) {
                    let mut found = Vec::new();
                    self.structs_in(*ty, &mut found, &mut Vec::new());
                    for f in found {
                        kept[f as usize] = true;
                    }
                }
            }
        }
        for ty in self.asked() {
            let mut found = Vec::new();
            self.structs_in(ty, &mut found, &mut Vec::new());
            for f in found {
                kept[f as usize] = true;
            }
        }
        self.closed(kept)
    }

    /// The enums whose cases hold values that a data store keeps, inside the
    /// structs it keeps or a player struct's `.mine`, in the order written.
    pub fn kept_enums(&self, kept: &[bool]) -> Vec<EnumId> {
        let mut found = Vec::new();
        for (s, def) in self.structs.iter().enumerate() {
            for (name, ty, _) in &def.fields {
                let mine = self
                    .mine_fields
                    .iter()
                    .any(|(t, names)| *t == s as StructId && names.contains(name));
                if kept[s] || mine {
                    self.structs_in(*ty, &mut Vec::new(), &mut found);
                }
            }
        }
        for ty in self.asked() {
            self.structs_in(ty, &mut Vec::new(), &mut found);
        }
        found.retain(|&e| self.enums[e as usize].has_data());
        found.sort_unstable();
        found.dedup();
        found
    }

    /// The fields a client's `.mine` of this struct holds: every field of a
    /// saved struct, and those client code reads of a player struct.
    pub fn mirror_fields(&self, s: StructId) -> Vec<Name> {
        let def = &self.structs[s as usize];
        if def.per_player {
            return self
                .mine_fields
                .iter()
                .find(|(t, _)| *t == s)
                .map(|(_, f)| f.clone())
                .unwrap_or_default();
        }
        def.fields.iter().map(|f| f.0).collect()
    }

    /// The structs a remote carries, read and written field by field, those
    /// a `Sending` is made for, those Luau code gives a file's function or
    /// takes from it, and those they hold.
    pub fn sent(&self) -> Vec<bool> {
        let mut sent = vec![false; self.structs.len()];
        // What Luau code gives a file's function, and takes from it, is a
        // table of each struct's fields by name too (`luau::exports`).
        let luau: crate::fast::HashSet<FnId> = self
            .exports
            .iter()
            .flat_map(|e| {
                e.fns
                    .iter()
                    .chain(e.methods.iter().flat_map(|(_, ms)| ms.iter()))
                    .map(|(_, f)| *f)
            })
            .collect();
        for (i, f) in self.fns.iter().enumerate() {
            let crosses = luau.contains(&(i as FnId));
            if f.remote != Remote::No || crosses {
                let mut found = Vec::new();
                for &l in &f.params {
                    self.structs_in(self.locals[l as usize].ty, &mut found, &mut Vec::new());
                }
                if crosses {
                    self.structs_in(f.ret, &mut found, &mut Vec::new());
                }
                for s in found {
                    sent[s as usize] = true;
                }
            }
        }
        for &ty in &self.sendings {
            let mut found = Vec::new();
            self.structs_in(ty, &mut found, &mut Vec::new());
            for s in found {
                sent[s as usize] = true;
            }
        }
        self.closed(sent)
    }

    /// The structs whose tables something besides the Luau Rivet writes for
    /// them reads or makes, so each field stays under its name: those a save
    /// keeps, those a remote or Luau code is given, those given to Roblox or
    /// taken from it as an `any`, those Rivet's runtime makes, as an `Aim`,
    /// and those any of them holds. Every other plain struct can
    /// be an array (`Storage::arrays`).
    ///
    /// A generic function's `T` that it gives as an `any` is every type a
    /// call puts there: `rivet.act` reads a game's own `Hands` so.
    pub fn seen(&self) -> Vec<bool> {
        let (kept, sent) = (self.kept(), self.sent());
        let own = |(s, def): (usize, &StructDef)| {
            kept[s]
                || sent[s]
                || self.made.contains(&(s as StructId))
                || def.per_player
                || def.tag.is_some()
                || def.children.is_some()
                || def.entity.is_some()
                || def.input.is_some()
                || def.asset
                || def.value
        };
        let mut seen: Vec<bool> = self.structs.iter().enumerate().map(own).collect();
        let mut work: Vec<TypeId> = self.types.any_as();
        work.extend(self.types.as_any());
        for (s, def) in self.structs.iter().enumerate() {
            if seen[s] {
                work.extend(def.fields.iter().map(|(_, ty, _)| *ty));
            }
        }
        // What stands in each type parameter's place, a generic struct's and
        // enum's by the types it is written with.
        let mut put: HashMap<TypeId, Vec<TypeId>> = HashMap::default();
        for (param, ty) in self.types.put() {
            put.entry(param).or_default().push(ty);
        }
        for ty in self.types.all() {
            let (params, args) = match ty {
                Ty::Struct(s, args) => (&self.structs[*s as usize].params, args),
                Ty::OwnEnum(e, args) => (&self.enums[*e as usize].params, args),
                _ => continue,
            };
            for (&param, &ty) in params.iter().zip(args) {
                put.entry(param).or_default().push(ty);
            }
        }
        let mut done: HashSet<TypeId> = HashSet::default();
        while let Some(ty) = work.pop() {
            if !done.insert(ty) {
                continue;
            }
            self.types.each_in(ty, &mut |at, ty| match ty {
                Ty::Struct(s, _) if !seen[*s as usize] => {
                    seen[*s as usize] = true;
                    let fields = &self.structs[*s as usize].fields;
                    work.extend(fields.iter().map(|(_, ty, _)| *ty));
                }
                Ty::OwnEnum(e, _) => {
                    let cases = &self.enums[*e as usize].cases;
                    work.extend(
                        cases
                            .iter()
                            .flat_map(|c| c.fields.iter().map(|(_, ty)| *ty)),
                    );
                }
                Ty::Param(_) => work.extend(put.remove(&at).unwrap_or_default()),
                _ => {}
            });
        }
        seen
    }

    /// `kept` with every struct a kept one holds.
    fn closed(&self, mut kept: Vec<bool>) -> Vec<bool> {
        let mut work: Vec<StructId> = (0..self.structs.len() as StructId)
            .filter(|&s| kept[s as usize])
            .collect();
        while let Some(s) = work.pop() {
            for (_, ty, _) in &self.structs[s as usize].fields {
                let mut found = Vec::new();
                self.structs_in(*ty, &mut found, &mut Vec::new());
                for f in found {
                    if !kept[f as usize] {
                        kept[f as usize] = true;
                        work.push(f);
                    }
                }
            }
        }
        kept
    }

    /// The structs a value of this type holds, the values of an enum's
    /// cases included, but not inside another struct.
    fn structs_in(&self, ty: TypeId, out: &mut Vec<StructId>, seen: &mut Vec<EnumId>) {
        match self.types.get(ty) {
            Ty::Struct(s, args) => {
                out.push(*s);
                // What a generic one holds: `Packet[Near]`'s items.
                for &t in args {
                    self.structs_in(t, out, seen);
                }
            }
            Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => self.structs_in(*t, out, seen),
            Ty::Map(k, v) => {
                self.structs_in(*k, out, seen);
                self.structs_in(*v, out, seen);
            }
            Ty::OwnEnum(e, args) => {
                for &t in args {
                    self.structs_in(t, out, seen);
                }
                if seen.contains(e) {
                    return;
                }
                seen.push(*e);
                for c in &self.enums[*e as usize].cases {
                    for (_, t) in &c.fields {
                        self.structs_in(*t, out, seen);
                    }
                }
            }
            _ => {}
        }
    }

    /// The types of a struct's fields, or of the values of an enum's cases,
    /// case after case, in order: a generic one's with what this use of it
    /// gives for each type parameter.
    pub fn held(&mut self, ty: TypeId) -> Vec<TypeId> {
        let (params, args, held): (_, _, Vec<TypeId>) = match self.types.get(ty) {
            Ty::Struct(s, args) => {
                let def = &self.structs[*s as usize];
                (
                    &def.params,
                    args,
                    def.fields.iter().map(|(_, t, _)| *t).collect(),
                )
            }
            Ty::OwnEnum(e, args) => {
                let def = &self.enums[*e as usize];
                let values = def.cases.iter().flat_map(|c| c.fields.iter());
                (&def.params, args, values.map(|(_, t)| *t).collect())
            }
            _ => return Vec::new(),
        };
        let found: HashMap<TypeId, TypeId> =
            params.iter().copied().zip(args.iter().copied()).collect();
        held.iter().map(|&t| self.types.subst(t, &found)).collect()
    }

    /// Whether a type found inside those `seen` goes on for ever: it is one
    /// of them, or a generic one that holds itself with another type each
    /// time, `struct Node[T] { next: Node[[T]]? }`.
    pub fn holds_itself(&self, ty: TypeId, seen: &[TypeId]) -> bool {
        let generic = |t: TypeId| match self.types.get(t) {
            Ty::Struct(_, args) | Ty::OwnEnum(_, args) => !args.is_empty(),
            _ => false,
        };
        seen.contains(&ty) || seen.iter().filter(|&&t| generic(t)).count() > 12
    }

    /// The types of what a remote sends of a struct or an enum: `held`,
    /// without the fields that are never sent.
    pub fn held_sent(&mut self, ty: TypeId) -> Vec<TypeId> {
        let held = self.held(ty);
        let Ty::Struct(s, _) = self.types.get(ty) else {
            return held;
        };
        let def = &self.structs[*s as usize];
        held.into_iter()
            .zip(&def.fields)
            .filter(|(_, (name, _, _))| !def.unsent(name))
            .map(|(t, _)| t)
            .collect()
    }

    /// Gives the types named as another file's their own names, for the
    /// writer: `types` keeps the written one, which messages show.
    pub fn name_apart(&mut self) {
        for (s, name) in std::mem::take(&mut self.struct_again) {
            self.structs[s as usize].name = name;
        }
        for (e, name) in std::mem::take(&mut self.enum_again) {
            self.enums[e as usize].name = name;
        }
        for (f, name) in std::mem::take(&mut self.fn_again) {
            self.fns[f as usize].name = name;
        }
    }

    /// Notes what each struct and enum a remote carries holds, at any
    /// depth, in `carried`.
    pub fn carry(&mut self) {
        // How deep a type is in what the remote carries: one that holds
        // itself with another type each time is a mistake the checker told.
        const DEEPEST: u32 = 64;
        let mut work: Vec<(TypeId, u32)> = self
            .fns
            .iter()
            .filter(|f| f.remote != Remote::No)
            .flat_map(|f| f.params.iter().map(|&l| (self.locals[l as usize].ty, 0)))
            .chain(self.sendings.iter().map(|&ty| (ty, 0)))
            .collect();
        while let Some((ty, deep)) = work.pop() {
            if deep > DEEPEST {
                continue;
            }
            match self.types.get(ty) {
                Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => work.push((*t, deep + 1)),
                Ty::Map(k, v) => work.extend([(*k, deep + 1), (*v, deep + 1)]),
                Ty::Struct(..) | Ty::OwnEnum(..) if !self.carried.contains_key(&ty) => {
                    let sent = self.held_sent(ty);
                    work.extend(sent.into_iter().map(|t| (t, deep + 1)));
                    let held = self.held(ty);
                    self.carried.insert(ty, held);
                }
                _ => {}
            }
        }
    }

    /// Whether a value is written out whole, with no name in it and nothing
    /// to work out: `0`, `[]`, `Vector3(0, 1, 0)`, `Spot(at: 2)`.
    pub fn written_out(&self, e: TExprId) -> bool {
        let all = |es: &[TExprId]| es.iter().all(|&e| self.written_out(e));
        match &self.expr(e).kind {
            TExprKind::Number(_)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::Nil
            | TExprKind::EnumItem(..) => true,
            // Roblox's own constants: `Vector3.zero`, `CFrame.identity`.
            TExprKind::Global(path) => path.split_once('.').is_some_and(|(of, name)| {
                matches!(of, "Vector3" | "Vector2" | "CFrame")
                    && matches!(
                        name,
                        "zero" | "one" | "identity" | "xAxis" | "yAxis" | "zAxis"
                    )
            }),
            TExprKind::Neg(a) => self.written_out(*a),
            TExprKind::Binary(_, a, b) => self.written_out(*a) && self.written_out(*b),
            TExprKind::NewList(es) | TExprKind::NewCase(_, _, es) => all(es),
            TExprKind::Static(made, es) => {
                matches!(
                    made.as_str(),
                    "Vector3.new"
                        | "Vector2.new"
                        | "CFrame.new"
                        | "Color3.new"
                        | "Color3.fromRGB"
                        | "UDim.new"
                        | "UDim2.new"
                ) && all(es)
            }
            TExprKind::NewMap(es) => es
                .iter()
                .all(|(k, v)| self.written_out(*k) && self.written_out(*v)),
            TExprKind::NewStruct(_, fields) => fields.iter().all(|(_, v)| self.written_out(*v)),
            _ => false,
        }
    }

    /// Puts each distinct type's base in its place everywhere: `Coins` is
    /// an int once the checker is done, so nothing after it knows them.
    pub fn erase_distinct(&mut self) {
        if self.types.distinct_names.is_empty() {
            return;
        }
        let t = &mut self.types;
        for l in self.locals.iter_mut() {
            l.ty = t.erase(l.ty);
        }
        for e in self.exprs.iter_mut() {
            e.ty = t.erase(e.ty);
        }
        for f in self.fns.iter_mut() {
            f.ret = t.erase(f.ret);
            for g in f.generics.iter_mut() {
                *g = t.erase(*g);
            }
        }
        for (_, ty) in self.aliases.iter_mut() {
            *ty = t.erase(*ty);
        }
        for ty in self.sendings.iter_mut() {
            *ty = t.erase(*ty);
        }
        for s in self.structs.iter_mut() {
            for (_, ty, _) in s.fields.iter_mut() {
                *ty = t.erase(*ty);
            }
            for p in s.params.iter_mut() {
                *p = t.erase(*p);
            }
        }
        for e in self.enums.iter_mut() {
            for c in e.cases.iter_mut() {
                for (_, ty) in c.fields.iter_mut() {
                    *ty = t.erase(*ty);
                }
            }
            for p in e.params.iter_mut() {
                *p = t.erase(*p);
            }
        }
        for k in self.shows.iter_mut() {
            if let ShowKey::List(ty) | ShowKey::Map(ty) = k {
                *ty = t.erase(*ty);
            }
        }
    }

    pub fn add(&mut self, kind: TExprKind, ty: TypeId, span: Span) -> TExprId {
        self.exprs.push(TExpr { kind, ty, span });
        (self.exprs.len() - 1) as TExprId
    }

    pub fn expr(&self, id: TExprId) -> &TExpr {
        &self.exprs[id as usize]
    }

    /// The expressions `id` reads directly, in the order they run.
    pub fn children(&self, id: TExprId) -> Kids {
        match &self.expr(id).kind {
            TExprKind::Number(_)
            | TExprKind::Tuned(..)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::Nil
            | TExprKind::Local(_)
            | TExprKind::Fn(_)
            | TExprKind::Global(_)
            | TExprKind::Service(_)
            | TExprKind::SavedLoaded(_)
            | TExprKind::SavedNotLoaded(_)
            | TExprKind::SavedMine(_)
            | TExprKind::PlayerAdded(_)
            | TExprKind::PlayerReset(_)
            | TExprKind::PlayerLife(_)
            | TExprKind::InputContext(_)
            | TExprKind::InputAction(..)
            | TExprKind::InputState(..)
            | TExprKind::InputSignal(..)
            | TExprKind::AssetTemplate(..)
            | TExprKind::Synced(_)
            | TExprKind::TagSignal(..)
            | TExprKind::Tagged(_)
            | TExprKind::EntityLen(_)
            | TExprKind::Entities(_)
            | TExprKind::Show(_)
            | TExprKind::Closure { .. }
            | TExprKind::EnumItem(..)
            | TExprKind::Break(_)
            | TExprKind::Continue
            | TExprKind::Error => Kids::NONE,
            TExprKind::Binary(_, a, b)
            | TExprKind::Index(a, b)
            | TExprKind::Remove(a, b)
            | TExprKind::SetAdd(a, b)
            | TExprKind::ListIndex(a, b)
            | TExprKind::Push(a, b)
            | TExprKind::Retain(a, b)
            | TExprKind::Sort(a, b)
            | TExprKind::ListRemove(a, b)
            | TExprKind::Join(a, b)
            | TExprKind::ListFn(_, a, b)
            | TExprKind::Contains(a, b) => Kids::of([*a, *b]),
            TExprKind::ListLen(a)
            | TExprKind::Pop(a)
            | TExprKind::MapLen(a)
            | TExprKind::MapEmpty(a, _)
            | TExprKind::NewSet(a)
            | TExprKind::Clear(a)
            | TExprKind::SavedOf(_, a)
            | TExprKind::SavedSave(_, a)
            | TExprKind::PlayerOf(_, a)
            | TExprKind::InputOf(_, _, a)
            | TExprKind::AssetOf(_, _, a)
            | TExprKind::Animates(_, a) => Kids::of([*a]),
            TExprKind::Animate(_, a, b) => std::iter::once(*a).chain(*b).collect(),
            TExprKind::SavedHold(_, a, b) => Kids::of([*a, *b]),
            TExprKind::SavedAsk(_, user, values) => std::iter::once(*user)
                .chain(values.iter().copied())
                .collect(),
            TExprKind::SavedTrade(_, a, b, f) => Kids::of([*a, *b, *f]),
            TExprKind::NewMap(entries) => entries.iter().flat_map(|(k, v)| [*k, *v]).collect(),
            TExprKind::NewList(items)
            | TExprKind::NewCase(_, _, items)
            | TExprKind::FireAll(_, items)
            | TExprKind::Play(_, items) => Kids::of(items.iter().copied()),
            TExprKind::Interp(pieces) => pieces
                .iter()
                .filter_map(|p| match p {
                    Piece::Value(v) => Some(*v),
                    Piece::Text(_) => None,
                })
                .collect(),
            TExprKind::IsCase(x, _, values) => {
                std::iter::once(*x).chain(values.iter().copied()).collect()
            }
            TExprKind::Match { scrutinee, .. } => Kids::of([*scrutinee]),
            TExprKind::Coalesce(a, b) | TExprKind::OrElse(a, b) => Kids::of([*a, *b]),
            TExprKind::MakeOk(a) => a.iter().copied().collect(),
            TExprKind::MakeErr(a)
            | TExprKind::Try(a)
            | TExprKind::TryCall(a)
            | TExprKind::Catch(a) => Kids::of([*a]),
            TExprKind::Not(a) | TExprKind::Neg(a) | TExprKind::Field(a, _) => Kids::of([*a]),
            TExprKind::AsClass(a, _) | TExprKind::Await(a) | TExprKind::TupleGet(a, _) => {
                Kids::of([*a])
            }
            TExprKind::Tuple(items) => Kids::of(items.iter().copied()),
            TExprKind::AsTag(a, _)
            | TExprKind::AsKids(a, _)
            | TExprKind::AsKidsSure(a, _, _, _)
            | TExprKind::Child(a, _, _)
            | TExprKind::AsKidsWait(a, _)
            | TExprKind::ChildWait(a, _, _)
            | TExprKind::EventWait(a)
            | TExprKind::Attr(a, _, _)
            | TExprKind::AttrWait(a, _, _)
            | TExprKind::TagRemove(_, a) => Kids::of([*a]),
            TExprKind::SetAttr(o, _, _, v) => Kids::of([*o, *v]),
            TExprKind::EntityRemove(_, a) | TExprKind::EntityHas(_, a) => Kids::of([*a]),
            TExprKind::EntityAdd(_, values) => values.iter().map(|(_, v)| *v).collect(),
            TExprKind::TagAdd(_, o, values) => std::iter::once(*o)
                .chain(values.iter().map(|(_, v)| *v))
                .collect(),
            TExprKind::Return(a) => a.iter().copied().collect(),
            TExprKind::Call(f, args) => std::iter::once(*f).chain(args.iter().copied()).collect(),
            TExprKind::Method(o, _, args) => {
                std::iter::once(*o).chain(args.iter().copied()).collect()
            }
            TExprKind::Static(_, args) | TExprKind::Builtin(_, args) => {
                Kids::of(args.iter().copied())
            }
            TExprKind::NewInstance(_, props) | TExprKind::NewStruct(_, props) => {
                props.iter().map(|(_, v)| *v).collect()
            }
            TExprKind::If { cond, .. } => Kids::of([*cond]),
            TExprKind::Follow(_, v)
            | TExprKind::RowField(_, v)
            | TExprKind::Given(_, v)
            | TExprKind::Again(v) => Kids::of([*v]),
            TExprKind::ShowItem(_, l, i, _) => Kids::of([*l, *i]),
            TExprKind::Remake {
                owner,
                body,
                part,
                order,
                ..
            } => {
                let more = part.iter().chain(order).copied();
                [*owner, *body].into_iter().chain(more).collect()
            }
            TExprKind::Dirty(_, r) => r.iter().copied().collect(),
            TExprKind::PlayerLifeReset(_, r) => Kids::of([*r]),
        }
    }

    /// Whether running the expression can do anything besides give its value:
    /// call something, change something, stop with an error, or leave; or
    /// asks Roblox or the runtime for something.
    pub fn has_effects(&self, id: TExprId) -> bool {
        if crate::effects::does(self, id) != crate::effects::Does::NOTHING {
            return true;
        }
        match &self.expr(id).kind {
            // A function value runs where it is called.
            TExprKind::Closure { .. } => false,
            TExprKind::Match { .. } => true,
            TExprKind::If {
                cond, then, els, ..
            } => {
                self.has_effects(*cond)
                    || self.block_has_effects(then)
                    || els.as_ref().is_some_and(|b| self.block_has_effects(b))
            }
            _ => self.children(id).iter().any(|&c| self.has_effects(c)),
        }
    }

    /// Calls `f` on `e` and every expression inside it, blocks included.
    pub fn each_expr(&self, e: TExprId, f: &mut dyn FnMut(TExprId)) {
        self.walk_expr(e, &mut |at| {
            if let At::Expr(x) = at {
                f(x);
            }
            true
        });
    }

    /// Calls `f` on `e` and every expression and statement inside it, blocks
    /// included, but for what is inside one `f` says `false` to.
    pub fn walk_expr<'a>(&'a self, e: TExprId, f: &mut dyn FnMut(At<'a>) -> bool) {
        if !f(At::Expr(e)) {
            return;
        }
        for c in self.children(e) {
            self.walk_expr(c, f);
        }
        for b in self.inner_blocks(e) {
            self.walk_block(b, f);
        }
        if let TExprKind::Match { arms, .. } = &self.expr(e).kind {
            for arm in arms {
                for p in &arm.pats {
                    if let Pattern::Value(v) = p {
                        self.walk_expr(*v, f);
                    }
                }
                if let Some(g) = arm.guard {
                    self.walk_expr(g, f);
                }
            }
        }
    }

    /// `walk_expr`, for a block's statements and its last value.
    pub fn walk_block<'a>(&'a self, b: &'a Block, f: &mut dyn FnMut(At<'a>) -> bool) {
        for s in &b.stmts {
            self.walk_stmt(s, f);
        }
        if let Some(t) = b.tail {
            self.walk_expr(t, f);
        }
    }

    /// `walk_expr`, for a statement and a declared function's body.
    pub fn walk_stmt<'a>(&'a self, s: &'a TStmt, f: &mut dyn FnMut(At<'a>) -> bool) {
        if !f(At::Stmt(s)) {
            return;
        }
        let (exprs, blocks) = self.held_by(s);
        for e in exprs {
            self.walk_expr(e, f);
        }
        if let Some(b) = blocks {
            self.walk_block(b, f);
        }
    }

    /// The function a list's `retain`, `sort`, `find`, `filter` or `map`
    /// runs on each item, when it is written in place: it runs there, not
    /// where it is made.
    pub fn in_place_fn(&self, e: TExprId) -> Option<&Block> {
        match &self.expr(e).kind {
            TExprKind::Retain(_, f) | TExprKind::Sort(_, f) | TExprKind::ListFn(_, _, f) => {
                match &self.expr(*f).kind {
                    TExprKind::Closure { body, .. } => Some(body),
                    _ => None,
                }
            }
            _ => None,
        }
    }

    /// The blocks an expression holds: an `if`'s branches, a `match`'s arms,
    /// a function value's body.
    pub fn inner_blocks(&self, e: TExprId) -> impl Iterator<Item = &Block> + Clone {
        let (one, two, arms): (_, _, &[Arm]) = match &self.expr(e).kind {
            TExprKind::If { then, els, .. } => (Some(then), els.as_ref(), &[]),
            TExprKind::Match { arms, .. } => (None, None, arms),
            TExprKind::Closure { body, .. } => (Some(body), None, &[]),
            _ => (None, None, &[]),
        };
        one.into_iter()
            .chain(two)
            .chain(arms.iter().map(|a| &a.body))
    }

    pub fn each_expr_in_block(&self, b: &Block, f: &mut dyn FnMut(TExprId)) {
        self.walk_block(b, &mut |at| {
            if let At::Expr(x) = at {
                f(x);
            }
            true
        });
    }

    /// Calls `f` on every expression that some code reaches, but for the
    /// values of structs' fields.
    pub fn each_expr_of_code(&self, f: &mut dyn FnMut(TExprId)) {
        for func in &self.fns {
            self.each_expr_in_block(&func.body, f);
        }
        self.walk_block(&self.body, &mut |at| {
            if let At::Expr(x) = at {
                f(x);
            }
            !matches!(at, At::Stmt(TStmt::Fn { .. }))
        });
    }

    /// Calls `f` on every expression of a statement, blocks included, and a
    /// declared function's body.
    pub fn each_expr_in_stmt(&self, s: &TStmt, f: &mut dyn FnMut(TExprId)) {
        self.walk_stmt(s, &mut |at| {
            if let At::Expr(x) = at {
                f(x);
            }
            true
        });
    }

    /// A statement's own expressions, and its blocks: for a declared
    /// function, its body.
    pub fn held_by<'a>(&'a self, s: &'a TStmt) -> (Kids, Option<&'a Block>) {
        match s {
            TStmt::Let { value, .. } => (Kids::of([*value]), None),
            TStmt::Expr { expr, .. } => (Kids::of([*expr]), None),
            TStmt::Assign { place, value, .. } => (Kids::set(place, *value), None),
            TStmt::While { cond, body, .. } => (Kids::of([*cond]), Some(body)),
            TStmt::Range { from, to, body, .. } => (Kids::of([*from, *to]), Some(body)),
            TStmt::Each { list, body, .. } => (Kids::of([*list]), Some(body)),
            TStmt::On {
                signal,
                until,
                body,
                ..
            } => (std::iter::once(*signal).chain(*until).collect(), Some(body)),
            TStmt::After {
                delay, until, body, ..
            } => (std::iter::once(*delay).chain(*until).collect(), Some(body)),
            TStmt::Spawn { until, body, .. } => (until.iter().copied().collect(), Some(body)),
            TStmt::Client { body, .. } | TStmt::Defer { body, .. } => (Kids::NONE, Some(body)),
            TStmt::Fn { f: id, .. } => (Kids::NONE, Some(&self.fns[*id as usize].body)),
        }
    }

    pub fn block_has_effects(&self, b: &Block) -> bool {
        !b.stmts.is_empty() || b.tail.is_some_and(|t| self.has_effects(t))
    }
}

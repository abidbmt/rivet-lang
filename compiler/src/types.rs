//! Rivet's types. Each is stored once and named by a `TypeId`, so comparing
//! two types is comparing two numbers.

use std::collections::HashMap;

use crate::roblox::{Api, ApiType, api};

pub type TypeId = u32;
pub type StructId = u32;
pub type EnumId = u32;

/// Types of their own built into Rivet, for values Roblox's API gives and
/// takes (`compiler/roblox/api.txt` names them): its name, its base, and
/// whether a plain value of the base fits where one is wanted. Each is
/// `Ty::Distinct` at its place in this list, before a game's own. Another
/// kind never fits where one is wanted.
pub const BUILT_IN_KINDS: &[(&str, TypeId, bool)] = &[
    // The ids Roblox hands out. A plain int is no id, so where one is
    // wanted only that id, or a number written out, fits: a product's id
    // never passes for a place's.
    ("PlaceId", INT, false),
    ("UniverseId", INT, false),
    ("UserId", INT, false),
    ("ProductId", INT, false),
    ("GamePassId", INT, false),
    ("BadgeId", INT, false),
    // Roblox's angles: `CFrame.Angles` and `math.cos` take radians, a
    // hinge's `TargetAngle` and a frame's `Rotation` are degrees. A plain
    // number fits either, since Luau's own math gives radians as plain
    // numbers (`math.pi`); degrees never pass for radians, nor radians for
    // degrees: `math.rad` and `math.deg` turn one into the other.
    ("Radians", NUMBER, true),
    ("Degrees", NUMBER, true),
];

/// The base of a kind built into Rivet, by its name: `int` for `PlaceId`.
pub fn built_in_base(name: &str) -> Option<TypeId> {
    BUILT_IN_KINDS.iter().find(|k| k.0 == name).map(|k| k.1)
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub enum Ty {
    /// The type of an expression that already has an error, so one mistake
    /// gives one message. It fits everywhere.
    Error,
    /// What `return`, `break` and `continue` give: no value, ever. It fits
    /// everywhere, so `x ?? return` has `x`'s type.
    Never,
    /// What a call that gives nothing gives, such as `print(x)`.
    Unit,
    Bool,
    /// A whole number. It fits where a `number` is wanted.
    Int,
    Number,
    String,
    /// The type of `nil` before it meets an optional type.
    Nil,
    /// A Roblox value Rivet cannot type yet.
    Any,
    /// Luau's `buffer`: bytes read and written at offsets, made by
    /// `buffer.create` and `buffer.fromstring`.
    Buffer,
    /// A lifetime that code ends, `Lifetime()`: what is tied to it with
    /// `until` ends when it does. In Luau a table of what it holds.
    Lifetime,
    /// `Moment`: a point on the game's clock, the same on the server and
    /// every client (Roblox's server time), in seconds since 1970. In Luau a
    /// number; `Moment.now()` reads `workspace:GetServerTimeNow()`.
    Moment,
    /// `Rich`: text with Roblox's rich text tags, checked as Rivet compiles.
    /// In Luau a string; a label given one shows its tags (`RichText`).
    Rich,
    Optional(TypeId),
    List(TypeId),
    Map(TypeId, TypeId),
    /// `Set[T]`: each value at most once, kept as Luau's `{[T]: true}`.
    Set(TypeId),
    Tuple(Vec<TypeId>),
    Fn(Vec<TypeId>, TypeId),
    /// `block(Player, Lifetime)`: lines a call is given after it, `f() |a, b|
    /// { ... }`, which run as an `on` block does: they can wait, a stop in
    /// them ends that run alone, and they give back nothing. In Luau a
    /// function through `rivet_thread`.
    Block(Vec<TypeId>),
    /// A struct, with the types in its type parameters' places: none for a
    /// struct that takes none, `[int]` for `Signal[int]`, and its own
    /// parameters inside it, `Signal[T]`.
    Struct(StructId, Vec<TypeId>),
    /// A Rivet enum: one of its cases, each with its own values; with type
    /// arguments as a struct has.
    OwnEnum(EnumId, Vec<TypeId>),
    /// A Roblox class, by its index in the API.
    Class(u32),
    /// A `tag struct`: an Instance of its base class that carries its tag,
    /// with its fields kept as the Instance's attributes. It fits wherever
    /// its base class does.
    Tag(StructId),
    /// A `type` with children: an Instance of its class that holds the
    /// children it names. It fits wherever its class does.
    Kids(StructId),
    /// An `entity struct`: a handle to one of its things, whose fields live
    /// in one column each. In Luau it is a whole number, never reused.
    Entity(StructId),
    /// A Roblox data type such as `Vector3`, by its index in the API.
    Data(u32, Vec<TypeId>),
    /// A Roblox enum such as `Enum.PartType`, by its index in the API.
    Enum(u32),
    /// A Roblox event, with the types its handlers are given, and whether
    /// any count of `any` values follows them (`BindableEvent.Event`).
    Signal(Vec<TypeId>, bool),
    /// `Result[T, E]`: a value, or what went wrong. In Luau an `Ok` is its
    /// value itself and an `Err` a table `{rivet_err, e}`.
    Result(TypeId, TypeId),
    /// A generic function's type parameter, `T` in `fn first[T](...)`, by
    /// its index in `Types::param_names`. Inside the function it is a type
    /// of its own; each call puts a type in its place.
    Param(u32),
    /// `type Coins: int`: a type of its own made of an int, a number or a
    /// string, by its index in `Types::distinct_names`. It fits where its
    /// base does; nothing else fits where it is wanted but a number or
    /// string written out. The checker alone sees it: the program it gives
    /// on has each one's base in its place (`erase_distinct`).
    Distinct(u32),
}

pub struct Types {
    list: Vec<Ty>,
    ids: HashMap<Ty, TypeId>,
    /// Struct names, for messages.
    pub struct_names: Vec<String>,
    /// Rivet enum names, for messages.
    pub enum_names: Vec<String>,
    /// Type parameters' names, for messages.
    pub param_names: Vec<String>,
    /// Each `tag struct`'s base class, and each `type` with children's
    /// class, by struct.
    pub tag_bases: HashMap<StructId, u32>,
    /// Each distinct type's name and base, `int`, `number` or `string`.
    pub distinct_names: Vec<String>,
    pub distinct_bases: Vec<TypeId>,
}

pub const ERROR: TypeId = 0;
pub const NEVER: TypeId = 1;
pub const UNIT: TypeId = 2;
pub const BOOL: TypeId = 3;
pub const INT: TypeId = 4;
pub const NUMBER: TypeId = 5;
pub const STRING: TypeId = 6;
pub const NIL: TypeId = 7;
pub const ANY: TypeId = 8;
pub const BUFFER: TypeId = 9;
pub const LIFETIME: TypeId = 10;
pub const MOMENT: TypeId = 11;
pub const RICH: TypeId = 12;

impl Default for Types {
    fn default() -> Types {
        let mut t = Types {
            list: Vec::new(),
            ids: HashMap::new(),
            struct_names: Vec::new(),
            enum_names: Vec::new(),
            param_names: Vec::new(),
            tag_bases: HashMap::new(),
            distinct_names: BUILT_IN_KINDS.iter().map(|k| k.0.to_string()).collect(),
            distinct_bases: BUILT_IN_KINDS.iter().map(|k| k.1).collect(),
        };
        for ty in [
            Ty::Error,
            Ty::Never,
            Ty::Unit,
            Ty::Bool,
            Ty::Int,
            Ty::Number,
            Ty::String,
            Ty::Nil,
            Ty::Any,
            Ty::Buffer,
            Ty::Lifetime,
            Ty::Moment,
            Ty::Rich,
        ] {
            t.add(ty);
        }
        t
    }
}

impl Types {
    pub fn add(&mut self, ty: Ty) -> TypeId {
        if let Some(&id) = self.ids.get(&ty) {
            return id;
        }
        let id = self.list.len() as TypeId;
        self.list.push(ty.clone());
        self.ids.insert(ty, id);
        id
    }

    /// The id of a type already made, if it has been.
    pub fn find(&self, ty: &Ty) -> Option<TypeId> {
        self.ids.get(ty).copied()
    }

    pub fn get(&self, id: TypeId) -> &Ty {
        &self.list[id as usize]
    }

    pub fn optional(&mut self, inner: TypeId) -> TypeId {
        match self.get(inner) {
            Ty::Optional(_) | Ty::Error | Ty::Any | Ty::Nil => inner,
            _ => self.add(Ty::Optional(inner)),
        }
    }

    /// The Roblox class of an Instance's type: a class, or a tag struct's
    /// base.
    pub fn class_of(&self, id: TypeId) -> Option<u32> {
        match self.get(id) {
            Ty::Class(c) => Some(*c),
            Ty::Tag(s) | Ty::Kids(s) => self.tag_bases.get(s).copied(),
            _ => None,
        }
    }

    /// `T` for `T?`, else the type itself.
    pub fn strip_optional(&self, id: TypeId) -> TypeId {
        match self.get(id) {
            Ty::Optional(inner) => *inner,
            _ => id,
        }
    }

    pub fn is_optional(&self, id: TypeId) -> bool {
        matches!(self.get(id), Ty::Optional(_) | Ty::Nil | Ty::Any)
    }

    /// Whether a value of type `from` can be used where `to` is wanted.
    pub fn fits(&self, from: TypeId, to: TypeId) -> bool {
        if from == to {
            return true;
        }
        match (self.get(from), self.get(to)) {
            (Ty::Error | Ty::Never, _) | (_, Ty::Error) => true,
            (Ty::Any, _) | (_, Ty::Any) => true,
            (Ty::Int, Ty::Number) => true,
            // `Coins` is an int, so it fits where any int does; an int is
            // not Coins, and no other kind is, unless it is made of Coins.
            (Ty::Distinct(d), _) => match self.get(self.strip_optional(to)) {
                Ty::Distinct(w) => self.made_of(*d, *w),
                _ => self.fits(self.distinct_bases[*d as usize], to),
            },
            // A plain value where a kind built into Rivet that takes one is
            // wanted.
            (Ty::Int | Ty::Number | Ty::String, Ty::Distinct(w)) if self.plain_fits(*w) => {
                self.fits(from, self.distinct_bases[*w as usize])
            }
            (Ty::Nil, Ty::Optional(_)) => true,
            (Ty::Optional(a), Ty::Optional(b)) => self.fits(*a, *b),
            (_, Ty::Optional(b)) => self.fits(from, *b),
            (Ty::Class(a), Ty::Class(b)) => api().is_a(*a as usize, *b as usize),
            (Ty::Tag(s) | Ty::Kids(s), Ty::Class(b)) => {
                api().is_a(self.tag_bases[s] as usize, *b as usize)
            }
            (Ty::List(a), Ty::List(b)) | (Ty::Set(a), Ty::Set(b)) => a == b,
            // A function fits where one is wanted that it can stand for: it
            // takes at least what is given and gives back what is wanted.
            (Ty::Fn(ap, ar), Ty::Fn(bp, br)) => {
                ap.len() == bp.len()
                    && (*br == UNIT || self.fits(*ar, *br))
                    && ap.iter().zip(bp).all(|(a, b)| self.fits(*b, *a))
            }
            (Ty::Block(ap), Ty::Block(bp)) => {
                ap.len() == bp.len() && ap.iter().zip(bp).all(|(a, b)| self.fits(*b, *a))
            }
            (Ty::Result(a, e), Ty::Result(b, f)) => self.fits(*a, *b) && self.fits(*e, *f),
            // A tuple can't change, so each part fits as a value does.
            (Ty::Tuple(a), Ty::Tuple(b)) => {
                a.len() == b.len() && a.iter().zip(b).all(|(x, y)| self.fits(*x, *y))
            }
            _ => false,
        }
    }

    /// The type both branches of an `if` or a `??` fit, if there is one.
    pub fn join(&mut self, a: TypeId, b: TypeId) -> Option<TypeId> {
        if let (Ty::Result(t, e), Ty::Result(u, f)) = (self.get(a).clone(), self.get(b).clone())
            && !(self.fits(a, b) || self.fits(b, a))
        {
            let ok = self.join(t, u)?;
            let err = self.join(e, f)?;
            return Some(self.add(Ty::Result(ok, err)));
        }
        if self.fits(a, b) && !matches!(self.get(b), Ty::Error | Ty::Never) {
            Some(b)
        } else if self.fits(b, a) {
            Some(a)
        } else if let (Some(x), Some(y)) = (
            self.class_of(self.strip_optional(a)),
            self.class_of(self.strip_optional(b)),
        ) {
            // Two Instances meet at the nearest class both are: a Model and
            // a BasePart are PVInstances.
            let api = api();
            let mut c = x as usize;
            while !api.is_a(y as usize, c) {
                c = api.classes[c].superclass?;
            }
            let met = self.add(Ty::Class(c as u32));
            Some(if self.is_optional(a) || self.is_optional(b) {
                self.optional(met)
            } else {
                met
            })
        } else if matches!(self.get(a), Ty::Nil) {
            Some(self.optional(b))
        } else if matches!(self.get(b), Ty::Nil) {
            Some(self.optional(a))
        } else {
            None
        }
    }

    /// The type as Rivet writes it, for messages.
    pub fn name(&self, id: TypeId) -> String {
        let api = api();
        match self.get(id) {
            Ty::Error => "an error".into(),
            Ty::Never => "no value".into(),
            Ty::Unit => "()".into(),
            Ty::Bool => "bool".into(),
            Ty::Int => "int".into(),
            Ty::Number => "number".into(),
            Ty::String => "string".into(),
            Ty::Nil => "nil".into(),
            Ty::Any => "any".into(),
            Ty::Buffer => "buffer".into(),
            Ty::Lifetime => "Lifetime".into(),
            Ty::Moment => "Moment".into(),
            Ty::Rich => "Rich".into(),
            Ty::Optional(t) => match self.get(*t) {
                Ty::Fn(..) | Ty::Block(_) => format!("({})?", self.name(*t)),
                _ => format!("{}?", self.name(*t)),
            },
            Ty::List(t) => format!("[{}]", self.name(*t)),
            Ty::Set(t) => format!("Set[{}]", self.name(*t)),
            Ty::Map(k, v) => format!("[{}: {}]", self.name(*k), self.name(*v)),
            Ty::Tuple(ts) => format!(
                "({})",
                ts.iter()
                    .map(|t| self.name(*t))
                    .collect::<Vec<_>>()
                    .join(", ")
            ),
            Ty::Fn(ps, r) => {
                let ps: Vec<String> = ps.iter().map(|t| self.name(*t)).collect();
                if *r == UNIT {
                    format!("fn({})", ps.join(", "))
                } else {
                    format!("fn({}) -> {}", ps.join(", "), self.name(*r))
                }
            }
            Ty::Block(ps) if ps.is_empty() => "block".into(),
            Ty::Block(ps) => {
                let ps: Vec<String> = ps.iter().map(|t| self.name(*t)).collect();
                format!("block({})", ps.join(", "))
            }
            Ty::Struct(s, args) => self.with_args(&self.struct_names[*s as usize], args),
            Ty::OwnEnum(e, args) => self.with_args(&self.enum_names[*e as usize], args),
            Ty::Class(c) => api.classes[*c as usize].name.clone(),
            Ty::Tag(s) | Ty::Kids(s) | Ty::Entity(s) => self.struct_names[*s as usize].clone(),
            Ty::Data(d, args) => self.with_args(&api.datatypes[*d as usize].name, args),
            Ty::Enum(e) => format!("Enum.{}", api.enums[*e as usize].name),
            Ty::Result(t, e) => format!("Result[{}, {}]", self.name(*t), self.name(*e)),
            Ty::Param(i) => self.param_names[*i as usize].clone(),
            Ty::Distinct(d) => self.distinct_names[*d as usize].clone(),
            Ty::Signal(ps, many) => format!(
                "an event giving ({})",
                ps.iter()
                    .map(|t| self.name(*t))
                    .chain(many.then(|| "...".to_string()))
                    .collect::<Vec<_>>()
                    .join(", ")
            ),
        }
    }

    /// `Signal[int]`: a name with the types in its parameters' places.
    fn with_args(&self, name: &str, args: &[TypeId]) -> String {
        if args.is_empty() {
            return name.to_string();
        }
        let args: Vec<String> = args.iter().map(|&t| self.name(t)).collect();
        format!("{name}[{}]", args.join(", "))
    }

    /// A distinct type's base, `int` for `Coins`, and for a kind made of
    /// another kind, that one's; any other type itself.
    pub fn base(&self, id: TypeId) -> TypeId {
        let mut id = id;
        while let Ty::Distinct(d) = self.get(id) {
            id = self.distinct_bases[*d as usize];
        }
        id
    }

    /// Whether the distinct type `d` is `want`, or is made of it: `type
    /// Vip: GamePassId` is a `GamePassId`.
    fn made_of(&self, d: u32, want: u32) -> bool {
        let mut d = d;
        loop {
            if d == want {
                return true;
            }
            match self.get(self.distinct_bases[d as usize]) {
                Ty::Distinct(next) => d = *next,
                _ => return false,
            }
        }
    }

    /// A kind built into Rivet, by its name: `PlaceId`.
    pub fn built_in_kind(&mut self, name: &str) -> Option<TypeId> {
        let i = BUILT_IN_KINDS.iter().position(|k| k.0 == name)?;
        Some(self.add(Ty::Distinct(i as u32)))
    }

    /// Whether a plain value of the distinct type `d`'s base fits where it
    /// is wanted: true only for some kinds built into Rivet.
    pub fn plain_fits(&self, d: u32) -> bool {
        BUILT_IN_KINDS.get(d as usize).is_some_and(|k| k.2)
    }

    /// Whether any program type is a distinct type.
    pub fn any_distinct(&self) -> bool {
        (0..self.distinct_names.len() as u32).any(|d| self.ids.contains_key(&Ty::Distinct(d)))
    }

    /// Whether a type names a distinct type anywhere in it.
    pub fn has_distinct(&self, id: TypeId) -> bool {
        match self.get(id) {
            Ty::Distinct(_) => true,
            Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => self.has_distinct(*t),
            Ty::Map(k, v) | Ty::Result(k, v) => self.has_distinct(*k) || self.has_distinct(*v),
            Ty::Tuple(ts)
            | Ty::Signal(ts, _)
            | Ty::Struct(_, ts)
            | Ty::OwnEnum(_, ts)
            | Ty::Data(_, ts) => ts.iter().any(|t| self.has_distinct(*t)),
            Ty::Fn(ps, r) => self.has_distinct(*r) || ps.iter().any(|t| self.has_distinct(*t)),
            Ty::Block(ps) => ps.iter().any(|t| self.has_distinct(*t)),
            _ => false,
        }
    }

    /// The type with each distinct type's base in its place: what the
    /// optimizer and the Luau writer see, since a `Coins` is an int there.
    pub fn erase(&mut self, id: TypeId) -> TypeId {
        if !self.has_distinct(id) {
            return id;
        }
        match self.get(id).clone() {
            Ty::Distinct(_) => self.base(id),
            Ty::Optional(t) => {
                let t = self.erase(t);
                self.optional(t)
            }
            Ty::List(t) => {
                let t = self.erase(t);
                self.add(Ty::List(t))
            }
            Ty::Set(t) => {
                let t = self.erase(t);
                self.add(Ty::Set(t))
            }
            Ty::Map(k, v) => {
                let (k, v) = (self.erase(k), self.erase(v));
                self.add(Ty::Map(k, v))
            }
            Ty::Result(t, e) => {
                let (t, e) = (self.erase(t), self.erase(e));
                self.add(Ty::Result(t, e))
            }
            Ty::Tuple(ts) => {
                let ts = ts.iter().map(|&t| self.erase(t)).collect();
                self.add(Ty::Tuple(ts))
            }
            Ty::Signal(ts, many) => {
                let ts = ts.iter().map(|&t| self.erase(t)).collect();
                self.add(Ty::Signal(ts, many))
            }
            Ty::Struct(s, ts) => {
                let ts = ts.iter().map(|&t| self.erase(t)).collect();
                self.add(Ty::Struct(s, ts))
            }
            Ty::OwnEnum(e, ts) => {
                let ts = ts.iter().map(|&t| self.erase(t)).collect();
                self.add(Ty::OwnEnum(e, ts))
            }
            Ty::Data(d, ts) => {
                let ts = ts.iter().map(|&t| self.erase(t)).collect();
                self.add(Ty::Data(d, ts))
            }
            Ty::Fn(ps, r) => {
                let ps = ps.iter().map(|&t| self.erase(t)).collect();
                let r = self.erase(r);
                self.add(Ty::Fn(ps, r))
            }
            Ty::Block(ps) => {
                let ps = ps.iter().map(|&t| self.erase(t)).collect();
                self.add(Ty::Block(ps))
            }
            _ => id,
        }
    }

    /// A new type parameter, named `name`.
    pub fn param(&mut self, name: &str) -> TypeId {
        let i = self.param_names.len() as u32;
        self.param_names.push(name.to_string());
        self.add(Ty::Param(i))
    }

    /// Whether a type names a type parameter anywhere in it.
    pub fn has_param(&self, id: TypeId) -> bool {
        match self.get(id) {
            Ty::Param(_) => true,
            Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => self.has_param(*t),
            Ty::Map(k, v) | Ty::Result(k, v) => self.has_param(*k) || self.has_param(*v),
            Ty::Tuple(ts)
            | Ty::Signal(ts, _)
            | Ty::Struct(_, ts)
            | Ty::OwnEnum(_, ts)
            | Ty::Data(_, ts) => ts.iter().any(|t| self.has_param(*t)),
            Ty::Fn(ps, r) => self.has_param(*r) || ps.iter().any(|t| self.has_param(*t)),
            Ty::Block(ps) => ps.iter().any(|t| self.has_param(*t)),
            _ => false,
        }
    }

    /// The type with each type parameter `found` names put in its place;
    /// the others stay as they are.
    pub fn subst(&mut self, id: TypeId, found: &HashMap<TypeId, TypeId>) -> TypeId {
        if found.is_empty() || !self.has_param(id) {
            return id;
        }
        match self.get(id).clone() {
            Ty::Param(_) => found.get(&id).copied().unwrap_or(id),
            Ty::Optional(t) => {
                let t = self.subst(t, found);
                self.optional(t)
            }
            Ty::List(t) => {
                let t = self.subst(t, found);
                self.add(Ty::List(t))
            }
            Ty::Set(t) => {
                let t = self.subst(t, found);
                self.add(Ty::Set(t))
            }
            Ty::Map(k, v) => {
                let (k, v) = (self.subst(k, found), self.subst(v, found));
                self.add(Ty::Map(k, v))
            }
            Ty::Result(t, e) => {
                let (t, e) = (self.subst(t, found), self.subst(e, found));
                self.add(Ty::Result(t, e))
            }
            Ty::Tuple(ts) => {
                let ts = ts.iter().map(|&t| self.subst(t, found)).collect();
                self.add(Ty::Tuple(ts))
            }
            Ty::Signal(ts, many) => {
                let ts = ts.iter().map(|&t| self.subst(t, found)).collect();
                self.add(Ty::Signal(ts, many))
            }
            Ty::Struct(s, ts) => {
                let ts = ts.iter().map(|&t| self.subst(t, found)).collect();
                self.add(Ty::Struct(s, ts))
            }
            Ty::OwnEnum(e, ts) => {
                let ts = ts.iter().map(|&t| self.subst(t, found)).collect();
                self.add(Ty::OwnEnum(e, ts))
            }
            Ty::Data(d, ts) => {
                let ts = ts.iter().map(|&t| self.subst(t, found)).collect();
                self.add(Ty::Data(d, ts))
            }
            Ty::Fn(ps, r) => {
                let ps = ps.iter().map(|&t| self.subst(t, found)).collect();
                let r = self.subst(r, found);
                self.add(Ty::Fn(ps, r))
            }
            Ty::Block(ps) => {
                let ps = ps.iter().map(|&t| self.subst(t, found)).collect();
                self.add(Ty::Block(ps))
            }
            _ => id,
        }
    }

    /// Learns the type parameters in `want` from a value of type `have`
    /// given for it: `[T]` and `[int]` give `T = int`. A parameter met twice
    /// takes the type both fit, so `T` from `1` and `2.5` is `number`. Gives
    /// back the parameter and its two types when they fit no one type.
    pub fn learn(
        &mut self,
        want: TypeId,
        have: TypeId,
        found: &mut HashMap<TypeId, TypeId>,
    ) -> Result<(), (TypeId, TypeId, TypeId)> {
        if !self.has_param(want) {
            return Ok(());
        }
        match (self.get(want).clone(), self.get(have).clone()) {
            (_, Ty::Error | Ty::Never | Ty::Any) => Ok(()),
            (Ty::Param(_), Ty::Nil) => Ok(()),
            (Ty::Param(_), _) => match found.get(&want).copied() {
                None => {
                    found.insert(want, have);
                    Ok(())
                }
                Some(before) => match self.join(before, have) {
                    Some(both)
                        if !matches!(self.get(both), Ty::Optional(_))
                            || self.is_optional(before) =>
                    {
                        found.insert(want, both);
                        Ok(())
                    }
                    _ => Err((want, before, have)),
                },
            },
            (Ty::Optional(w), Ty::Optional(h)) => self.learn(w, h, found),
            (Ty::Optional(w), Ty::Nil) => {
                let _ = w;
                Ok(())
            }
            (Ty::Optional(w), _) => self.learn(w, have, found),
            (Ty::List(w), Ty::List(h)) | (Ty::Set(w), Ty::Set(h)) => self.learn(w, h, found),
            (Ty::Map(wk, wv), Ty::Map(hk, hv)) | (Ty::Result(wk, wv), Ty::Result(hk, hv)) => {
                self.learn(wk, hk, found)?;
                self.learn(wv, hv, found)
            }
            (Ty::Fn(wp, wr), Ty::Fn(hp, hr)) if wp.len() == hp.len() => {
                for (w, h) in wp.iter().zip(&hp) {
                    self.learn(*w, *h, found)?;
                }
                self.learn(wr, hr, found)
            }
            (Ty::Tuple(ws), Ty::Tuple(hs)) if ws.len() == hs.len() => {
                for (w, h) in ws.iter().zip(&hs) {
                    self.learn(*w, *h, found)?;
                }
                Ok(())
            }
            (Ty::Struct(a, ws), Ty::Struct(b, hs))
            | (Ty::OwnEnum(a, ws), Ty::OwnEnum(b, hs))
            | (Ty::Data(a, ws), Ty::Data(b, hs))
                if a == b && ws.len() == hs.len() =>
            {
                for (w, h) in ws.iter().zip(&hs) {
                    self.learn(*w, *h, found)?;
                }
                Ok(())
            }
            _ => Ok(()),
        }
    }

    /// A type from Roblox's API.
    pub fn from_api(&mut self, t: &ApiType) -> TypeId {
        self.from_api_in(t, &HashMap::new())
    }

    /// A type from a package's API, with its type parameters' types in
    /// `env`, by name: `T` in `Signal[T]` of a `Signal[number]` is `number`.
    pub fn from_api_in(&mut self, t: &ApiType, env: &HashMap<String, TypeId>) -> TypeId {
        let api: &Api = api();
        match t {
            ApiType::Int => INT,
            ApiType::Number => NUMBER,
            ApiType::String => STRING,
            ApiType::Bool => BOOL,
            ApiType::Unit => UNIT,
            ApiType::Any => ANY,
            ApiType::Buffer => BUFFER,
            ApiType::Named(n) => {
                if let Some(c) = api.class(n) {
                    self.add(Ty::Class(c as u32))
                } else if let Some(&d) = api.datatype_index.get(n) {
                    self.add(Ty::Data(d as u32, Vec::new()))
                } else {
                    self.built_in_kind(n).unwrap_or(ANY)
                }
            }
            ApiType::Enum(e) => match api.enum_index.get(e) {
                Some(&i) => self.add(Ty::Enum(i as u32)),
                None => ANY,
            },
            ApiType::Optional(inner) => {
                let inner = self.from_api_in(inner, env);
                self.optional(inner)
            }
            ApiType::List(inner) => {
                let inner = self.from_api_in(inner, env);
                self.add(Ty::List(inner))
            }
            ApiType::Tuple(ts) => {
                let ts = ts.iter().map(|t| self.from_api_in(t, env)).collect();
                self.add(Ty::Tuple(ts))
            }
            ApiType::Map(k, v) => {
                let k = self.from_api_in(k, env);
                let v = self.from_api_in(v, env);
                self.add(Ty::Map(k, v))
            }
            ApiType::Fn(ps, r) => {
                let ps = ps.iter().map(|t| self.from_api_in(t, env)).collect();
                let r = self.from_api_in(r, env);
                self.add(Ty::Fn(ps, r))
            }
            ApiType::Event(ps) => {
                let ps = ps.iter().map(|t| self.from_api_in(t, env)).collect();
                self.add(Ty::Signal(ps, false))
            }
            // Only a method gives it, and the checker puts the class there.
            ApiType::Same => ANY,
            ApiType::Param(n) => env.get(n).copied().unwrap_or(ANY),
            ApiType::Generic(n, args) => match api.datatype_index.get(n) {
                Some(&d) => {
                    let args = args.iter().map(|t| self.from_api_in(t, env)).collect();
                    self.add(Ty::Data(d as u32, args))
                }
                None => ANY,
            },
        }
    }
}

impl Types {
    /// The name of a kind built into Rivet, `Radians`, for its type; `None`
    /// for any other type, a game's own kind of the same name too.
    pub fn built_in_name(&self, id: TypeId) -> Option<&'static str> {
        match self.get(id) {
            Ty::Distinct(d) => BUILT_IN_KINDS.get(*d as usize).map(|k| k.0),
            _ => None,
        }
    }
}

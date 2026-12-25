//! Rivet's types. Each is stored once and named by a `TypeId`, so comparing
//! two types is comparing two numbers.

use crate::fast::{HashMap, HashSet};
use std::collections::BTreeSet;
use std::sync::Mutex;

use crate::roblox::{Api, ApiType, api};

pub type TypeId = u32;
pub type StructId = u32;
pub type EnumId = u32;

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

#[derive(Clone)]
pub struct Types {
    list: Vec<Ty>,
    ids: HashMap<Ty, TypeId>,
    /// The types of lists, maps and sets.
    tables: Vec<TypeId>,
    /// Those that name a type parameter or `any`: `[T]`.
    open_tables: Vec<TypeId>,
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
    /// For each of the game's files, what its messages call a type whose
    /// name alone would not say which is meant there (`check/whose.rs`).
    pub called: Vec<HashMap<Named, String>>,
    /// The types an `any` was taken for: a function may be hidden in one
    /// (`effects::unknown_values`).
    any_as: Noted,
    /// The types given where an `any` is wanted: Roblox, or Luau code, may
    /// read what is inside one (`Program::seen`).
    as_any: Noted,
    /// The types put in each type parameter's place, by the parameter.
    put: HashSet<(TypeId, TypeId)>,
}

/// Types noted while others only read `Types`.
#[derive(Default)]
struct Noted(Mutex<BTreeSet<TypeId>>);

impl Clone for Noted {
    fn clone(&self) -> Self {
        Noted(Mutex::new(self.0.lock().unwrap().clone()))
    }
}

/// A type by what it is, for `Types::called`.
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub enum Named {
    Struct(StructId),
    Enum(u32),
    Distinct(u32),
    /// One of Roblox's or of Rivet's own, by its name.
    Theirs(String),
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
            ids: HashMap::default(),
            tables: Vec::new(),
            open_tables: Vec::new(),
            struct_names: Vec::new(),
            enum_names: Vec::new(),
            param_names: Vec::new(),
            tag_bases: HashMap::default(),
            distinct_names: Vec::new(),
            distinct_bases: Vec::new(),
            called: Vec::new(),
            any_as: Noted::default(),
            as_any: Noted::default(),
            put: HashSet::default(),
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
        if matches!(ty, Ty::List(_) | Ty::Map(..) | Ty::Set(_)) {
            self.tables.push(id);
            if self.has(id, &|t| matches!(self.get(t), Ty::Param(_) | Ty::Any)) {
                self.open_tables.push(id);
            }
        }
        self.ids.insert(ty, id);
        id
    }

    /// The types one list, map or set may be known by: a list of ints is a
    /// `[T]` in the generic function it is given to, and a `[T]` there may be
    /// any list. What changes through one name has changed for the others.
    pub fn known_by(&self, id: TypeId) -> impl Iterator<Item = TypeId> + '_ {
        let others = if self.open_tables.contains(&id) {
            &self.tables
        } else {
            &self.open_tables
        };
        let others = others.iter().copied();
        std::iter::once(id).chain(others.filter(move |&t| t != id && self.may_be(t, id)))
    }

    /// Whether two types can name one value, each type parameter being any.
    fn may_be(&self, a: TypeId, b: TypeId) -> bool {
        let all = |a: &[TypeId], b: &[TypeId]| {
            a.len() == b.len() && a.iter().zip(b).all(|(&a, &b)| self.may_be(a, b))
        };
        if a == b {
            return true;
        }
        match (self.get(a), self.get(b)) {
            (Ty::Param(_) | Ty::Any | Ty::Error, _) | (_, Ty::Param(_) | Ty::Any | Ty::Error) => {
                true
            }
            (Ty::Optional(a), Ty::Optional(b))
            | (Ty::List(a), Ty::List(b))
            | (Ty::Set(a), Ty::Set(b)) => self.may_be(*a, *b),
            (Ty::Map(k, v), Ty::Map(l, w)) | (Ty::Result(k, v), Ty::Result(l, w)) => {
                self.may_be(*k, *l) && self.may_be(*v, *w)
            }
            (Ty::Tuple(a), Ty::Tuple(b))
            | (Ty::Block(a), Ty::Block(b))
            | (Ty::Signal(a, _), Ty::Signal(b, _)) => all(a, b),
            (Ty::Struct(s, a), Ty::Struct(t, b)) => s == t && all(a, b),
            (Ty::OwnEnum(s, a), Ty::OwnEnum(t, b)) => s == t && all(a, b),
            (Ty::Data(s, a), Ty::Data(t, b)) => s == t && all(a, b),
            (Ty::Fn(a, r), Ty::Fn(b, q)) => all(a, b) && self.may_be(*r, *q),
            _ => false,
        }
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

    /// Whether a type is Roblox's Vector3.
    pub fn is_vector3(&self, t: TypeId) -> bool {
        matches!(self.get(t), Ty::Data(d, _) if crate::roblox::api()
            .datatypes
            .get(*d as usize)
            .is_some_and(|d| d.name == "Vector3"))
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
            (Ty::Any, _) => {
                self.any_as.0.lock().unwrap().insert(to);
                true
            }
            (_, Ty::Any) => {
                self.as_any.0.lock().unwrap().insert(from);
                true
            }
            (Ty::Int, Ty::Number) => true,
            (Ty::Distinct(_), Ty::Optional(b)) => self.fits(from, *b),
            // `Coins` is an int, so it fits where any int does; an int is
            // not Coins.
            (Ty::Distinct(d), _) => self.fits(self.distinct_bases[*d as usize], to),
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

    /// Whether a call of a function value of type `called` may run one made
    /// with type `made`: `fits` one step after another, so only what every
    /// step keeps is asked: how many values it takes, and roughly which it
    /// takes and gives.
    /// `put` are the types put in the place of a type parameter anywhere.
    pub fn may_run(&self, made: TypeId, called: TypeId, put: &HashSet<TypeId>) -> bool {
        let (Ty::Fn(a, gives), Ty::Fn(b, wants)) = (self.get(made), self.get(called)) else {
            return true;
        };
        let param = |t| matches!(self.get(self.strip_optional(t)), Ty::Param(_));
        let stands = |(&a, &b): (&TypeId, &TypeId)| match (param(a), param(b)) {
            (true, false) => put.iter().any(|&t| self.alike(t, b)),
            (false, true) => put.iter().any(|&t| self.alike(a, t)),
            _ => self.alike(a, b),
        };
        // One that gives a value back may be called for none.
        a.len() == b.len()
            && (*wants == UNIT || stands((gives, wants)))
            && a.iter().zip(b).all(stands)
    }

    /// Whether a value of one type may be used as another after any number
    /// of steps of `fits`, the one way or the other, by the outermost of
    /// what each is made of.
    fn alike(&self, a: TypeId, b: TypeId) -> bool {
        let (a, b) = (self.strip_optional(a), self.strip_optional(b));
        let open = |t| {
            matches!(
                self.get(t),
                Ty::Param(_) | Ty::Any | Ty::Error | Ty::Never | Ty::Nil | Ty::Distinct(_)
            )
        };
        if a == b || open(a) || open(b) {
            return true;
        }
        match (self.get(a), self.get(b)) {
            (Ty::Int, Ty::Number) | (Ty::Number, Ty::Int) => true,
            (Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_), Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_)) => {
                true
            }
            (Ty::Struct(s, _), Ty::Struct(t, _)) => s == t,
            (Ty::OwnEnum(s, _), Ty::OwnEnum(t, _)) => s == t,
            (Ty::Data(s, _), Ty::Data(t, _)) => s == t,
            (Ty::Entity(s), Ty::Entity(t)) => s == t,
            (Ty::Enum(s), Ty::Enum(t)) => s == t,
            (Ty::Fn(a, _), Ty::Fn(b, _)) => a.len() == b.len(),
            (a, b) => std::mem::discriminant(a) == std::mem::discriminant(b),
        }
    }

    /// Each type a generic struct, enum or data type was given for a type
    /// parameter of its own: `int` for `Signal[int]`.
    pub fn given_to_params(&self) -> impl Iterator<Item = TypeId> + '_ {
        let given = self.list.iter().filter_map(|t| match t {
            Ty::Struct(_, ts) | Ty::OwnEnum(_, ts) | Ty::Data(_, ts) => Some(ts),
            _ => None,
        });
        given.flatten().copied()
    }

    /// Each type an `any` was used as so far.
    pub fn any_as(&self) -> Vec<TypeId> {
        self.any_as.0.lock().unwrap().iter().copied().collect()
    }

    /// The types given where an `any` is wanted.
    pub fn as_any(&self) -> Vec<TypeId> {
        self.as_any.0.lock().unwrap().iter().copied().collect()
    }

    /// The types put in the place of a type parameter: by a call of a
    /// generic function, and as a generic struct's or enum's arguments.
    pub fn put(&self) -> impl Iterator<Item = (TypeId, TypeId)> + '_ {
        self.put.iter().copied()
    }

    /// Every type there is.
    pub fn all(&self) -> impl Iterator<Item = &Ty> + '_ {
        self.list.iter()
    }

    /// Calls `f` with a type and each it is made of.
    pub fn each_in(&self, id: TypeId, f: &mut dyn FnMut(TypeId, &Ty)) {
        let f = std::cell::RefCell::new(f);
        self.has(id, &|t| {
            f.borrow_mut()(t, self.get(t));
            false
        });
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

    /// The type as Rivet writes it.
    pub fn name(&self, id: TypeId) -> String {
        self.written(id, &HashMap::default())
    }

    /// The type as the code of one of the game's files calls it, for a
    /// message there: another file's `Way` is `rivet.moves.Way` in a file
    /// that has a `Way` of its own.
    pub fn name_in(&self, id: TypeId, part: usize) -> String {
        match self.called.get(part) {
            Some(called) => self.written(id, called),
            None => self.name(id),
        }
    }

    fn written(&self, id: TypeId, called: &HashMap<Named, String>) -> String {
        let api = api();
        let of = |named: Named, name: &str| match called.get(&named) {
            Some(called) => called.clone(),
            None => name.to_string(),
        };
        let theirs = |name: &str| match called.get(&Named::Theirs(name.to_string())) {
            Some(called) if !called.is_empty() => called.clone(),
            _ => name.to_string(),
        };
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
            Ty::Lifetime => theirs("Lifetime"),
            Ty::Moment => theirs("Moment"),
            Ty::Rich => theirs("Rich"),
            Ty::Optional(t) => match self.get(*t) {
                Ty::Fn(..) | Ty::Block(_) => format!("({})?", self.written(*t, called)),
                _ => format!("{}?", self.written(*t, called)),
            },
            Ty::List(t) => format!("[{}]", self.written(*t, called)),
            Ty::Set(t) => format!("Set[{}]", self.written(*t, called)),
            Ty::Map(k, v) => format!(
                "[{}: {}]",
                self.written(*k, called),
                self.written(*v, called)
            ),
            Ty::Tuple(ts) => format!(
                "({})",
                ts.iter()
                    .map(|t| self.written(*t, called))
                    .collect::<Vec<_>>()
                    .join(", ")
            ),
            Ty::Fn(ps, r) => {
                let ps: Vec<String> = ps.iter().map(|t| self.written(*t, called)).collect();
                if *r == UNIT {
                    format!("fn({})", ps.join(", "))
                } else {
                    format!("fn({}) -> {}", ps.join(", "), self.written(*r, called))
                }
            }
            Ty::Block(ps) if ps.is_empty() => "block".into(),
            Ty::Block(ps) => {
                let ps: Vec<String> = ps.iter().map(|t| self.written(*t, called)).collect();
                format!("block({})", ps.join(", "))
            }
            Ty::Struct(s, args) => self.with_args(
                &of(Named::Struct(*s), &self.struct_names[*s as usize]),
                args,
                called,
            ),
            Ty::OwnEnum(e, args) => self.with_args(
                &of(Named::Enum(*e), &self.enum_names[*e as usize]),
                args,
                called,
            ),
            Ty::Class(c) => theirs(&api.classes[*c as usize].name),
            Ty::Tag(s) | Ty::Kids(s) | Ty::Entity(s) => {
                of(Named::Struct(*s), &self.struct_names[*s as usize])
            }
            Ty::Data(d, args) => {
                self.with_args(&theirs(&api.datatypes[*d as usize].name), args, called)
            }
            Ty::Enum(e) => format!("Enum.{}", api.enums[*e as usize].name),
            Ty::Result(t, e) => format!(
                "Result[{}, {}]",
                self.written(*t, called),
                self.written(*e, called)
            ),
            Ty::Param(i) => self.param_names[*i as usize].clone(),
            Ty::Distinct(d) => of(Named::Distinct(*d), &self.distinct_names[*d as usize]),
            Ty::Signal(ps, many) => format!(
                "an event giving ({})",
                ps.iter()
                    .map(|t| self.written(*t, called))
                    .chain(many.then(|| "...".to_string()))
                    .collect::<Vec<_>>()
                    .join(", ")
            ),
        }
    }

    /// `Signal[int]`: a name with the types in its parameters' places.
    fn with_args(&self, name: &str, args: &[TypeId], called: &HashMap<Named, String>) -> String {
        if args.is_empty() {
            return name.to_string();
        }
        let args: Vec<String> = args.iter().map(|&t| self.written(t, called)).collect();
        format!("{name}[{}]", args.join(", "))
    }

    /// A distinct type's base, `int` for `Coins`; any other type itself.
    pub fn base(&self, id: TypeId) -> TypeId {
        match self.get(id) {
            Ty::Distinct(d) => self.distinct_bases[*d as usize],
            _ => id,
        }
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
            Ty::Distinct(d) => self.distinct_bases[d as usize],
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
        self.has_param_of(id, &|_| true)
    }

    /// Whether it names one of those that `is` says.
    pub fn has_param_of(&self, id: TypeId, is: &dyn Fn(TypeId) -> bool) -> bool {
        self.has(id, &|t| matches!(self.get(t), Ty::Param(_)) && is(t))
    }

    /// Whether `is` is so for a type or for one it is made of.
    fn has(&self, id: TypeId, is: &dyn Fn(TypeId) -> bool) -> bool {
        let any = |ts: &[TypeId]| ts.iter().any(|&t| self.has(t, is));
        if is(id) {
            return true;
        }
        match self.get(id) {
            Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => any(&[*t]),
            Ty::Map(k, v) | Ty::Result(k, v) => any(&[*k, *v]),
            Ty::Tuple(ts)
            | Ty::Signal(ts, _)
            | Ty::Struct(_, ts)
            | Ty::OwnEnum(_, ts)
            | Ty::Data(_, ts)
            | Ty::Block(ts) => any(ts),
            Ty::Fn(ps, r) => any(&[*r]) || any(ps),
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
            Ty::Param(_) => {
                let to = found.get(&id).copied().unwrap_or(id);
                self.put.insert((id, to));
                to
            }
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
                    self.put.insert((want, have));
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
        self.from_api_in(t, &HashMap::default())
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
            // A text Roblox reads as rich text: `DisplaySystemMessage`'s
            // message, a chat message's `Text`.
            ApiType::Named(n) if n == "Rich" => RICH,
            ApiType::Named(n) => {
                if let Some(c) = api.class(n) {
                    self.add(Ty::Class(c as u32))
                } else if let Some(&d) = api.datatype_index.get(n) {
                    self.add(Ty::Data(d as u32, Vec::new()))
                } else {
                    ANY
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

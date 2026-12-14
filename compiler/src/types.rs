//! Rivet's types. Each is stored once and named by a `TypeId`, so comparing
//! two types is comparing two numbers.

use std::collections::HashMap;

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
    Optional(TypeId),
    List(TypeId),
    Map(TypeId, TypeId),
    Tuple(Vec<TypeId>),
    Fn(Vec<TypeId>, TypeId),
    Struct(StructId),
    /// A Rivet enum: one of its cases, each with its own values.
    OwnEnum(EnumId),
    /// A Roblox class, by its index in the API.
    Class(u32),
    /// A Roblox data type such as `Vector3`, by its index in the API.
    Data(u32),
    /// A Roblox enum such as `Enum.PartType`, by its index in the API.
    Enum(u32),
    /// A Roblox event, with the types its handlers are given.
    Signal(Vec<TypeId>),
    /// `Result[T, E]`: a value, or what went wrong. In Luau an `Ok` is its
    /// value itself and an `Err` a table `{rivet_err, e}`.
    Result(TypeId, TypeId),
}

pub struct Types {
    list: Vec<Ty>,
    ids: HashMap<Ty, TypeId>,
    /// Struct names, for messages.
    pub struct_names: Vec<String>,
    /// Rivet enum names, for messages.
    pub enum_names: Vec<String>,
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

impl Default for Types {
    fn default() -> Types {
        let mut t = Types {
            list: Vec::new(),
            ids: HashMap::new(),
            struct_names: Vec::new(),
            enum_names: Vec::new(),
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
            (Ty::Nil, Ty::Optional(_)) => true,
            (Ty::Optional(a), Ty::Optional(b)) => self.fits(*a, *b),
            (_, Ty::Optional(b)) => self.fits(from, *b),
            (Ty::Class(a), Ty::Class(b)) => api().is_a(*a as usize, *b as usize),
            (Ty::List(a), Ty::List(b)) => a == b,
            (Ty::Result(a, e), Ty::Result(b, f)) => self.fits(*a, *b) && self.fits(*e, *f),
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
            Ty::Optional(t) => match self.get(*t) {
                Ty::Fn(..) => format!("({})?", self.name(*t)),
                _ => format!("{}?", self.name(*t)),
            },
            Ty::List(t) => format!("[{}]", self.name(*t)),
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
            Ty::Struct(s) => self.struct_names[*s as usize].clone(),
            Ty::OwnEnum(e) => self.enum_names[*e as usize].clone(),
            Ty::Class(c) => api.classes[*c as usize].name.clone(),
            Ty::Data(d) => api.datatypes[*d as usize].name.clone(),
            Ty::Enum(e) => format!("Enum.{}", api.enums[*e as usize].name),
            Ty::Result(t, e) => format!("Result[{}, {}]", self.name(*t), self.name(*e)),
            Ty::Signal(ps) => format!(
                "an event giving ({})",
                ps.iter()
                    .map(|t| self.name(*t))
                    .collect::<Vec<_>>()
                    .join(", ")
            ),
        }
    }

    /// A type from Roblox's API.
    pub fn from_api(&mut self, t: &ApiType) -> TypeId {
        let api: &Api = api();
        match t {
            ApiType::Int => INT,
            ApiType::Number => NUMBER,
            ApiType::String => STRING,
            ApiType::Bool => BOOL,
            ApiType::Unit => UNIT,
            ApiType::Any => ANY,
            ApiType::Named(n) => {
                if let Some(c) = api.class(n) {
                    self.add(Ty::Class(c as u32))
                } else if let Some(&d) = api.datatype_index.get(n) {
                    self.add(Ty::Data(d as u32))
                } else {
                    ANY
                }
            }
            ApiType::Enum(e) => match api.enum_index.get(e) {
                Some(&i) => self.add(Ty::Enum(i as u32)),
                None => ANY,
            },
            ApiType::Optional(inner) => {
                let inner = self.from_api(inner);
                self.optional(inner)
            }
            ApiType::List(inner) => {
                let inner = self.from_api(inner);
                self.add(Ty::List(inner))
            }
            ApiType::Tuple(ts) => {
                let ts = ts.iter().map(|t| self.from_api(t)).collect();
                self.add(Ty::Tuple(ts))
            }
        }
    }
}

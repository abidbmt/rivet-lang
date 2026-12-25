//! Keys no map finds again.
//!
//! A map finds an entry, and a set a value, by the very thing it was put in
//! by. A string, a number, a Vector3, an enum's case, an Instance and a value
//! struct are the same thing whenever they are the same value. A tuple, a
//! Vector2, a Color3 and Roblox's other kinds of values are not: each one made
//! is a new one, so `visits[(1, 2)] += 1` twice leaves two entries of 1. On a
//! real server (Roblox 0.751.0.7511604, 2026-12-24) a table found only Vector3
//! again, of all the kinds of values a game can make.

use crate::fast::HashSet;

use super::{Lint, Linter};
use crate::typed::*;
use crate::types::{Ty, TypeId};

/// Roblox's kinds of values that `==` compares by value and a table doesn't
/// find again.
const LOST: [&str; 25] = [
    "Axes",
    "BrickColor",
    "CFrame",
    "Color3",
    "ColorSequence",
    "ColorSequenceKeypoint",
    "Content",
    "DateTime",
    "Faces",
    "Font",
    "NumberRange",
    "NumberSequence",
    "NumberSequenceKeypoint",
    "PathWaypoint",
    "PhysicalProperties",
    "Ray",
    "Rect",
    "Region3",
    "Region3int16",
    "TweenInfo",
    "UDim",
    "UDim2",
    "Vector2",
    "Vector2int16",
    "Vector3int16",
];

/// Which map or set a key is for: a name, or a struct's field.
#[derive(PartialEq, Eq, Hash, Clone)]
enum Of {
    Local(LocalId),
    Field(TypeId, String),
    Other(u32),
}

impl Linter<'_> {
    /// Whether a map never finds a value of this type again by one made like
    /// it.
    fn lost(&self, ty: TypeId) -> bool {
        match self.p.types.get(ty) {
            Ty::Tuple(_) => true,
            Ty::Data(d, _) => {
                let name = &crate::roblox::api().datatypes[*d as usize].name;
                LOST.contains(&name.as_str())
            }
            _ => false,
        }
    }

    pub(super) fn lost_keys(&mut self) {
        let mut told: HashSet<Of> = HashSet::default();
        for &b in self.blocks().iter() {
            for s in &b.stmts {
                match s {
                    TStmt::Assign {
                        place: Place::Index(m, k),
                        ..
                    } => self.lost_key(*m, *k, &mut told),
                    TStmt::Let { local, value, .. } if self.lost_entry(*value, &mut told) => {
                        told.insert(Of::Local(*local));
                    }
                    _ => {}
                }
                for e in super::stmt_exprs(s) {
                    self.lost_in(e, &mut told);
                }
            }
            if let Some(t) = b.tail {
                self.lost_in(t, &mut told);
            }
        }
    }

    fn lost_in(&mut self, e: TExprId, told: &mut HashSet<Of>) {
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::Index(m, k) | TExprKind::Remove(m, k) => {
                self.lost_key(*m, *k, told);
                self.new_key(*m, *k);
            }
            TExprKind::SetAdd(s, v) => self.lost_key(*s, *v, told),
            TExprKind::Contains(list, v) => {
                let set = matches!(p.types.get(p.expr(*list).ty), Ty::Set(_));
                if set {
                    self.lost_key(*list, *v, told);
                } else if matches!(p.types.get(p.expr(*v).ty), Ty::Tuple(_)) {
                    self.lost_item(*v);
                }
            }
            _ => {
                self.lost_entry(e, told);
            }
        }
        for c in p.children(e) {
            self.lost_in(c, told);
        }
    }

    /// `[(1, 2): "Ana"]` and `Set([(1, 2)])`: the first entry a map or a set
    /// is made with, and whether it is one no map finds again.
    fn lost_entry(&mut self, e: TExprId, told: &mut HashSet<Of>) -> bool {
        let p = self.p;
        let first = match &p.expr(e).kind {
            TExprKind::NewMap(entries) => entries.first().map(|(k, _)| *k),
            TExprKind::NewSet(list) => match &p.expr(*list).kind {
                TExprKind::NewList(items) => items.first().copied(),
                _ => None,
            },
            _ => None,
        };
        let Some(k) = first else { return false };
        self.lost_key(e, k, told);
        self.lost(p.expr(k).ty)
    }

    /// The first key of each map or set whose keys are never found again.
    fn lost_key(&mut self, m: TExprId, k: TExprId, told: &mut HashSet<Of>) {
        let p = self.p;
        let (key, set) = match p.types.get(p.expr(m).ty) {
            Ty::Map(key, _) => (*key, false),
            Ty::Set(key) => (*key, true),
            _ => return,
        };
        if !self.lost(key) {
            return;
        }
        let of = match &p.expr(m).kind {
            TExprKind::Local(l) => Of::Local(*l),
            TExprKind::Field(o, f) => Of::Field(p.expr(*o).ty, f.to_string()),
            _ => Of::Other(p.expr(m).span.start),
        };
        if !told.insert(of) {
            return;
        }
        let name = p.types.name(key);
        let (what, ty) = if set {
            ("a set finds a value", "Set[Cell]".to_string())
        } else {
            ("a map finds a key", "[Cell: ...]".to_string())
        };
        let fields = match p.types.get(key) {
            Ty::Tuple(ts) if ts.len() == 2 => {
                format!("x: {}, y: {}", p.types.name(ts[0]), p.types.name(ts[1]))
            }
            _ => "x: int, y: int".to_string(),
        };
        self.warn(
            Lint::LostKey,
            p.expr(k).span,
            format!("{what} only by the very one that was put in, and each `{name}` is a new one, so this is not found again"),
            &format!("a `value struct` is found by its values: `value struct Cell {{ {fields} }}`, and `{ty}`"),
        );
    }

    /// `spots[Spot(x: 1, y: 2)]`: a plain struct or a list made here, which
    /// no entry was put in by.
    fn new_key(&mut self, m: TExprId, k: TExprId) {
        let p = self.p;
        let Ty::Map(..) = p.types.get(p.expr(m).ty) else {
            return;
        };
        let (what, help) = match &p.expr(k).kind {
            TExprKind::NewStruct(s, _) if !p.structs[*s as usize].value => {
                let name = &p.structs[*s as usize].name;
                (
                    format!("`{name}`"),
                    format!("make `{name}` a `value struct`, which a map finds by its values"),
                )
            }
            TExprKind::NewCase(_, _, held) if !held.is_empty() => (
                "case".to_string(),
                "a case that holds values is found only as the one it is: make the key what tells them apart, such as a number or a `value struct`".to_string(),
            ),
            TExprKind::NewList(_) => (
                "list".to_string(),
                "a `value struct` is found by its values: `value struct Cell { x: int, y: int }`"
                    .to_string(),
            ),
            _ => return,
        };
        self.warn(
            Lint::LostKey,
            p.expr(k).span,
            format!("this is a new {what}, and a map finds a key only by the very one that was put in, so there is never an entry"),
            &help,
        );
    }

    fn lost_item(&mut self, v: TExprId) {
        self.warn(
            Lint::LostKey,
            self.p.expr(v).span,
            "a list finds a tuple only by the very one that was put in, so this is not found".to_string(),
            "ask for what it holds: `list.any(|(x, y)| x == 1 and y == 2)`, or make it a `value struct`",
        );
    }
}

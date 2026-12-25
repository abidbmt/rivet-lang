//! What a tag struct's fields take as attributes of one Instance.
//!
//! Roblox holds 1,024 bytes of attributes for each Instance, and setting one
//! more stops the server's code there: "Attribute total payload exceeds 1024
//! bytes". What each takes was asked of a real server, 0.751.0.7511605 on
//! 2026-12-25, with `Workspace.NextGenerationReplication` on: its name, its
//! value, and COST more.

use crate::typed::{Program, StructId};
use crate::types::{Ty, TypeId};

/// What Roblox holds of one Instance's attributes, in bytes.
pub const MOST: usize = 1024;
/// What an attribute takes beside its name and its value.
pub const COST: usize = 6;
/// How many attributes an Instance has at most.
pub const FIELDS: usize = 64;
/// How long a string or a name is at most. Roblox speaks of characters and
/// counts bytes: 26 of `é` are refused.
pub const LETTERS: usize = 50;

/// The least and the most bytes an attribute's value takes: how long a
/// string is shows only as the game runs.
fn value(p: &Program, ty: TypeId) -> (usize, usize) {
    let same = |n| (n, n);
    match p.types.get(p.types.base(ty)) {
        Ty::Optional(t) => value(p, *t),
        Ty::Bool | Ty::Error => same(1),
        Ty::Int | Ty::Number | Ty::Moment => same(8),
        Ty::String => (4, 4 + LETTERS),
        // Kept by its case's name.
        Ty::OwnEnum(e, _) => {
            let names = p.enums[*e as usize].cases.iter().map(|c| c.name.len());
            (
                4 + names.clone().min().unwrap_or(0),
                4 + names.max().unwrap_or(0),
            )
        }
        Ty::Data(d, _) => same(
            match crate::roblox::api().datatypes[*d as usize].name.as_str() {
                "Vector2" | "UDim" => 8,
                "Vector3" | "Color3" => 12,
                "UDim2" => 16,
                "CFrame" => 49,
                // No attribute holds it, which is an error of its own.
                _ => 0,
            },
        ),
        // An Instance, as the handle Roblox keeps of it.
        _ => same(5),
    }
}

/// The least and the most bytes an Instance's attributes take once every
/// field of this tag struct up to `upto` is set.
pub fn bytes(p: &Program, s: StructId, upto: usize) -> (usize, usize) {
    p.structs[s as usize].fields[..upto]
        .iter()
        .fold((0, 0), |(least, most), (name, ty, _)| {
            let (a, b) = value(p, *ty);
            let own = name.len() + COST;
            (least + own + a, most + own + b)
        })
}

/// Whether this tag struct's strings may be so long that they don't fit.
pub fn may_pass(p: &Program, s: StructId) -> bool {
    bytes(p, s, p.structs[s as usize].fields.len()).1 > MOST
}

//! What the place asks of a screen: the most triangles any one view of it
//! holds, for `[limits] view_triangles`, worked out from what `place/` keeps
//! of the Workspace.
//!
//! A player stands on the ground at each point of a grid and looks eight
//! ways, through a phone's screen, the widest there is. A part behind a wall
//! counts too, since Roblox promises to leave out none, and so does one far
//! away that Roblox may draw plainer: it is the most a view can hold, not
//! what it draws. What the game makes while it runs isn't in it.

use std::collections::HashMap;

use super::model::mesh_of;
use crate::place::{Dom, Value};

/// Roblox's usual way to see: 70 degrees from top to bottom
/// (`Camera.FieldOfView`), on a screen 19.5 by 9.
const UP: f64 = 0.700_207_538_209_709_7;
const WIDE: f64 = 19.5 / 9.0;
/// A character's eyes, in studs above the ground.
const EYES: f64 = 4.5;
/// Points along each side of the grid.
const GRID: usize = 16;

/// One thing in the place: the middle of its box, half its sides, and what
/// it costs.
pub struct Thing {
    at: [f64; 3],
    half: [f64; 3],
    /// `None` when nobody counted its mesh.
    triangles: Option<u64>,
    name: String,
}

/// The fullest view.
#[derive(Clone, Debug, PartialEq)]
pub struct Fullest {
    pub triangles: u64,
    /// Where from and which way; `None` is a thing seen whole.
    pub seen: Option<([f64; 3], &'static str)>,
    /// What costs most in it: a name, how many, and their triangles.
    pub most: Vec<(String, u64, u64)>,
    /// Parts whose mesh nobody counted, left out.
    pub unknown: usize,
}

/// What `dom` holds that is seen. `known` is a model's triangles, part by
/// part, where its file says them.
pub fn things(dom: &Dom, known: Option<&[u64]>, meshes: &HashMap<u64, u64>) -> Vec<Thing> {
    let mut out = Vec::new();
    let mut part = 0;
    for inst in &dom.instances {
        let mut told = None;
        if inst.class == "MeshPart" {
            told = known.and_then(|k| k.get(part).copied());
            part += 1;
        }
        let (Some(Value::CFrame { rot, pos, .. }), Some(Value::Vector3(size))) =
            (inst.get("CFrame"), inst.get("size").or(inst.get("Size")))
        else {
            continue;
        };
        if matches!(inst.get("Transparency"), Some(Value::Float32(t)) if *t >= 1.0) {
            continue;
        }
        let triangles = match inst.class.as_str() {
            "MeshPart" => told.or_else(|| meshes.get(&mesh_of(inst)?).copied()),
            _ => Some(12),
        };
        let half = [0, 1, 2].map(|r| {
            (0..3)
                .map(|c| (rot[r * 3 + c] * size[c]).abs() as f64 / 2.0)
                .sum::<f64>()
        });
        out.push(Thing {
            at: pos.map(f64::from),
            half,
            triangles,
            name: inst.name(),
        });
    }
    out
}

/// How far the things reach, along X or Z, whichever is more.
pub fn wide(things: &[Thing]) -> f64 {
    let along = |k: usize| {
        let ends = |sign: f64| things.iter().map(move |t| sign * t.at[k] + t.half[k]);
        ends(1.0).fold(f64::MIN, f64::max) + ends(-1.0).fold(f64::MIN, f64::max)
    };
    along(0).max(along(2))
}

/// The fullest view of these; `None` when there is nothing to see.
pub fn fullest(things: &[Thing]) -> Option<Fullest> {
    if things.is_empty() {
        return None;
    }
    // Players stand where the things are, not at the far end of a baseplate:
    // the box round the middles.
    let mut low = [f64::MAX; 3];
    let mut high = [f64::MIN; 3];
    for t in things {
        for k in 0..3 {
            low[k] = low[k].min(t.at[k]);
            high[k] = high[k].max(t.at[k]);
        }
    }
    let mut best: Option<(u64, [f64; 3], usize)> = None;
    for i in 0..GRID * GRID {
        let along =
            |k: usize, n: usize| low[k] + (high[k] - low[k]) * (n as f64 + 0.5) / GRID as f64;
        let (x, z) = (along(0, i % GRID), along(2, i / GRID));
        // The ground is the lowest wide thing under the point.
        let ground = things
            .iter()
            .filter(|t| {
                t.half[0] >= 4.0
                    && t.half[2] >= 4.0
                    && (t.at[0] - x).abs() <= t.half[0]
                    && (t.at[2] - z).abs() <= t.half[2]
            })
            .map(|t| t.at[1] + t.half[1])
            .fold(f64::MAX, f64::min);
        let ground = if ground == f64::MAX { low[1] } else { ground };
        let eye = [x, ground + EYES, z];
        for way in 0..WAYS.len() {
            let sum = seen(things, eye, way).filter_map(|t| t.triangles).sum();
            if best.is_none_or(|b| sum > b.0) {
                best = Some((sum, eye, way));
            }
        }
    }
    let (_, eye, way) = best?;
    let mut view = whole(&seen(things, eye, way).collect::<Vec<_>>());
    view.seen = Some((eye, WAYS[way]));
    view.unknown = things.iter().filter(|t| t.triangles.is_none()).count();
    Some(view)
}

/// All of these in one view, as a thing somebody holds is seen.
pub fn whole(things: &[&Thing]) -> Fullest {
    let mut by: HashMap<&str, (u64, u64)> = HashMap::new();
    for t in things {
        let e = by.entry(plain(&t.name)).or_default();
        *e = (e.0 + 1, e.1 + t.triangles.unwrap_or(0));
    }
    let mut most: Vec<(String, u64, u64)> = by
        .into_iter()
        .map(|(n, (count, sum))| (n.to_string(), count, sum))
        .collect();
    most.sort_by(|a, b| b.2.cmp(&a.2).then_with(|| a.0.cmp(&b.0)));
    most.truncate(3);
    Fullest {
        triangles: things.iter().filter_map(|t| t.triangles).sum(),
        seen: None,
        most,
        unknown: things.iter().filter(|t| t.triangles.is_none()).count(),
    }
}

const WAYS: [&str; 8] = ["-Z", "-Z +X", "+X", "+X +Z", "+Z", "+Z -X", "-X", "-X -Z"];

/// What a view holds a piece of.
fn seen(things: &[Thing], eye: [f64; 3], way: usize) -> impl Iterator<Item = &Thing> {
    let (sin, cos) = (way as f64 * std::f64::consts::FRAC_PI_4).sin_cos();
    let front = [sin, 0.0, -cos];
    let right = [cos, 0.0, sin];
    let wide = UP * WIDE;
    // Five flat sides: in front, and within each edge of the screen.
    let sides = [
        front,
        [0, 1, 2].map(|k| front[k] * wide + right[k]),
        [0, 1, 2].map(|k| front[k] * wide - right[k]),
        [front[0] * UP, 1.0, front[2] * UP],
        [front[0] * UP, -1.0, front[2] * UP],
    ];
    things.iter().filter(move |t| {
        sides.iter().all(|s| {
            (0..3)
                .map(|k| (t.at[k] - eye[k]) * s[k] + t.half[k] * s[k].abs())
                .sum::<f64>()
                > 0.0
        })
    })
}

/// A name without the number Blender gives a copy: `Fern.001` is a `Fern`.
fn plain(name: &str) -> &str {
    match name.rsplit_once('.') {
        Some((n, end)) if end.len() == 3 && end.bytes().all(|b| b.is_ascii_digit()) => n,
        _ => name,
    }
}

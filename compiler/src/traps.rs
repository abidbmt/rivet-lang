//! What a build can see of what goes wrong on Roblox without a word there:
//! two faces in one place, which flicker, a shape that is inside out, leaves
//! that are lit from behind, and what is larger than Roblox lets it be. `docs/guides/traps.md` tells the rest.
//!
//! The files are looked at as they are (`in_files`). Blocks made in code are
//! looked at where they stand once the game has begun on the stand-in server
//! (`in_place`). Only what a player can see is said, so that a warning is
//! worth reading: of our 38 games four were told something, on 2026-12-25,
//! and each was a mistake.

pub mod faces;

use std::collections::{BTreeMap, HashMap};
use std::path::Path;
use std::time::{Duration, Instant};

use crate::assets::found::{Found, Holds};
use crate::assets::glb::{Drawn, Glb};
use faces::{Clash, Face, Sight, area, clashes, eyes, is_seen};

/// The longest a part or a mesh is on Roblox, in studs: a part asked for more
/// is 2,048, and a mesh over it is refused.
/// <https://create.roblox.com/docs/reference/engine/classes/BasePart#Size>,
/// and measured on a server, 2026-12-25.
const LONGEST: f64 = 2048.0;

/// How near two faces are when they flicker, in studs.
const GAP: f64 = 0.0005;

/// The least that is worth a line, in square studs.
const LEAST: f64 = 0.02;

/// How long `rivet place` looks at a game's blocks before it goes on without,
/// and how long a game may build to be looked at at all: a large one takes
/// several times that to begin. `rivet assets` waits for it.
const SOON: Duration = Duration::from_secs(4);
const SMALL: Duration = Duration::from_millis(1500);
const LONG: Duration = Duration::from_secs(120);

type Point = [f64; 3];

fn spot(p: Point) -> String {
    let [x, y, z] = p.map(|v| (v * 10.0).round() / 10.0 + 0.0);
    format!("({x}, {y}, {z})")
}

/// What the shapes of the game's own files have wrong, a warning each.
pub fn in_files(found: &Found) -> Vec<String> {
    let mut files: Vec<_> = found.files.iter().collect();
    files.sort_by_key(|(path, _)| path.as_str());
    let mut out = Vec::new();
    for (path, file) in files {
        if let Some(file) = file
            && let Holds::Glb(glb, _) = &file.holds
        {
            out.extend(in_glb(path, glb));
        }
    }
    out
}

/// The names of some shapes, the first few of them.
fn named(names: &[&str]) -> String {
    let first: Vec<String> = names.iter().take(4).map(|n| format!("`{n}`")).collect();
    match names.len() {
        0..=4 => first.join(", "),
        n => format!("{} and {} more", first.join(", "), n - 4),
    }
}

pub fn in_glb(path: &str, glb: &Glb) -> Vec<String> {
    let mut out = Vec::new();
    let (mut turned, mut wide) = (Vec::new(), Vec::new());
    let (mut twice, mut behind) = (Vec::new(), Vec::new());
    let mut known = std::collections::HashSet::new();
    let drawn = glb.drawn();
    for d in drawn.iter().filter(|d| known.insert(d.shape)) {
        let look = d.material.map(|m| &glb.materials[m]);
        let both_sides = look.is_some_and(|m| m.both_sides);
        // A picture with holes shows from both sides on Roblox, asked or not.
        let holes = look.is_some_and(|m| m.holes);
        if (both_sides || holes) && back_to_back(d) > MANY {
            twice.push(d.name.as_str());
        }
        if holes && lit_from_behind(d) > MANY {
            behind.push(d.name.as_str());
        }
        let long = |k: usize| {
            let all = || d.faces.iter().flatten().map(|p| p[k]);
            all().fold(f64::MIN, f64::max) - all().fold(f64::MAX, f64::min)
        };
        if (0..3).any(|k| long(k) > LONGEST) {
            wide.push(d.name.as_str());
        }
        if !both_sides && inside_out(&d.faces) {
            turned.push(d.name.as_str());
        }
    }
    if !turned.is_empty() {
        out.push(format!(
            "{path}: warning: {} {} pieces that are inside out: Roblox draws a face from its front alone, so one looks through them to their far side\n  help: turn their faces outwards where the file is made (in Blender: Mesh, Normals, Recalculate Outside), or give their material both sides\n",
            named(&turned),
            if turned.len() == 1 { "has" } else { "have" },
        ));
    }
    if !twice.is_empty() {
        out.push(format!(
            "{path}: warning: {} {} two faces in one place, back to back, which flicker: Roblox draws each from both sides there, and they are lit differently\n  help: move the two 0.02 studs apart where the file is made, or leave one of them out\n",
            named(&twice),
            if twice.len() == 1 { "has" } else { "have" },
        ));
    }
    if !behind.is_empty() {
        out.push(format!(
            "{path}: warning: {} {} faces that are lit from behind: against the sun they are as bright as their sunny side\n  help: turn their normals to the side they look to where the file is made, as `kits/valley/art/src/heap.py` does with leaves\n",
            named(&behind),
            if behind.len() == 1 { "has" } else { "have" },
        ));
    }
    if !wide.is_empty() {
        out.push(format!(
            "{path}: warning: {} {} over 2,048 studs long, and Roblox makes no mesh longer\n  help: cut it into shapes of 2,048 studs or less, or make it smaller\n",
            named(&wide),
            if wide.len() == 1 { "is" } else { "are" },
        ));
    }
    out
}

/// The share of a shape's faces, by their area, before it is told of them. It
/// tells the files of the games that flickered or had white leaves (#708,
/// #715, #722, #759, #764) from the same files once they were mended.
const MANY: f64 = 0.1;

/// Two faces no further apart than this, in studs, are in one place.
const APART: f64 = 0.002;

fn along(a: Point, b: Point) -> f64 {
    let dot = |a: Point, b: Point| a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    dot(a, b) / (dot(a, a) * dot(b, b)).sqrt().max(1e-300)
}

/// How much of a shape has its back in the place of its front, each lit in its
/// own way.
fn back_to_back(d: &Drawn) -> f64 {
    let faces: Vec<Face> = (0u32..)
        .zip(&d.faces)
        .map(|(of, at)| Face {
            at: *at,
            of,
            both_sides: true,
        })
        .collect();
    let all: f64 = d.faces.iter().map(area).sum();
    // One material: nobody can tell two apart that look one way.
    let found = clashes(&faces, APART, |_, _| true);
    let lit = |i: u32| d.lit.get(i as usize);
    let differ = |c: &&Clash| {
        lit(c.a)
            .zip(lit(c.b))
            .is_some_and(|(a, b)| along(*a, *b) < 0.9)
    };
    2.0 * found.iter().filter(differ).map(|c| c.area).sum::<f64>() / all.max(1e-300)
}

/// How much of a shape is lit as its other side should be.
fn lit_from_behind(d: &Drawn) -> f64 {
    let way = |t: &[Point; 3]| {
        let [a, b] = [1, 2].map(|k| [0, 1, 2].map(|c| t[k][c] - t[0][c]));
        [
            a[1] * b[2] - a[2] * b[1],
            a[2] * b[0] - a[0] * b[2],
            a[0] * b[1] - a[1] * b[0],
        ]
    };
    let all: f64 = d.faces.iter().map(area).sum();
    let wrong = d.faces.iter().zip(&d.lit);
    let wrong = wrong.filter(|(t, lit)| along(way(t), **lit) < -0.1);
    wrong.map(|(t, _)| area(t)).sum::<f64>() / all.max(1e-300)
}

/// The most a lone closed piece measures before it is taken for a sky or a
/// room, which are looked at from within.
const ROOM: f64 = 64.0;

/// The least a piece holds, as a share of its area to the power of 1.5, before
/// it has an inside: a cube has 0.068. In the games' files whatever was inside
/// out had 0.034 and more, and a sheet folded onto itself 0.007 and less.
const THICK: f64 = 0.01;

/// Whether a shape has a piece, closed all round, whose faces look inwards.
/// A hollow inside a larger piece isn't one.
fn inside_out(faces: &[[Point; 3]]) -> bool {
    struct Piece {
        /// Below nothing when its faces look inwards.
        volume: f64,
        area: f64,
        closed: bool,
        low: Point,
        high: Point,
    }
    fn top(up: &mut [usize], mut i: usize) -> usize {
        while up[i] != i {
            up[i] = up[up[i]];
            i = up[i];
        }
        i
    }
    // Corners in one place are one.
    let mut ids: HashMap<[i64; 3], usize> = HashMap::new();
    let corners: Vec<[usize; 3]> = faces
        .iter()
        .map(|t| {
            t.map(|p| {
                let next = ids.len();
                *ids.entry(p.map(|v| (v * 2000.0).round() as i64))
                    .or_insert(next)
            })
        })
        .collect();
    let mut up: Vec<usize> = (0..ids.len()).collect();
    let mut edges: HashMap<(usize, usize), u32> = HashMap::new();
    for t in &corners {
        for k in 0..3 {
            let next = t[(k + 1) % 3];
            let (a, b) = (top(&mut up, t[k]), top(&mut up, next));
            up[a] = b;
            *edges.entry((t[k], next)).or_default() += 1;
        }
    }
    let mut pieces: BTreeMap<usize, Piece> = BTreeMap::new();
    for (t, at) in corners.iter().zip(faces) {
        let p = pieces.entry(top(&mut up, t[0])).or_insert(Piece {
            volume: 0.0,
            area: 0.0,
            closed: true,
            low: [f64::MAX; 3],
            high: [f64::MIN; 3],
        });
        // From a corner of the shape, so that one far away stays exact.
        let [a, b, c] = at.map(|q| [0, 1, 2].map(|k| q[k] - faces[0][0][k]));
        p.volume += (a[0] * (b[1] * c[2] - b[2] * c[1])
            + a[1] * (b[2] * c[0] - b[0] * c[2])
            + a[2] * (b[0] * c[1] - b[1] * c[0]))
            / 6.0;
        p.area += area(at);
        p.closed &= (0..3).all(|k| {
            let (a, b) = (t[k], t[(k + 1) % 3]);
            edges.get(&(a, b)) == edges.get(&(b, a))
        });
        for q in at {
            for k in 0..3 {
                p.low[k] = p.low[k].min(q[k]);
                p.high[k] = p.high[k].max(q[k]);
            }
        }
    }
    let alone = pieces.len() == 1;
    pieces.values().any(|p| {
        let long = (0..3).map(|k| p.high[k] - p.low[k]).fold(0.0, f64::max);
        let hollow = || {
            pieces.values().any(|o| {
                o.volume > 0.0 && (0..3).all(|k| o.low[k] <= p.low[k] && p.high[k] <= o.high[k])
            })
        };
        p.closed && p.volume < -THICK * p.area.powf(1.5) && !(alone && long > ROOM) && !hollow()
    })
}

/// A block as the game puts it down.
#[derive(Clone, PartialEq)]
struct Block {
    /// Its middle, its three ways and its size.
    at: Vec<f64>,
    /// Its material and color.
    look: String,
    name: String,
}

/// The file `rivet place` adds to a game to look at it.
const LOOK: &str = include_str!("traps/look.rivet");

/// What the blocks of a game have wrong once it has begun, a warning each:
/// played on the stand-in server with one player. `None` when the game didn't
/// get that far in `patience`, from writing its Luau on, when it needs what
/// the stand-in lacks, or when Luau isn't here: a build doesn't stop for that.
pub fn in_place(dir: &Path, luau: &Path, patience: Duration) -> Option<Vec<String>> {
    let until = Instant::now() + patience;
    let left = || until.checked_duration_since(Instant::now());
    let given = HashMap::from([("rivet_looks.rivet".to_string(), LOOK.to_string())]);
    let file = crate::project::load_with(dir, &given).ok()?;
    let level = crate::Level::O1;
    let only = Some("what rivet place looks at");
    left()?;
    let mut plan = crate::plan_tests_of(&file, level, false, only).ok()??;
    plan.keep(dir).ok()?;
    let (module, names) = plan.roblox.as_ref()?;
    left()?;
    let client = crate::compile_test_sides(&file, level).ok()?.client;
    let sides = crate::standin::Sides {
        client: client.as_ref(),
        patience: Some(left()?),
        ..Default::default()
    };
    let (outcomes, _) = crate::standin::run_with(module, Some(&sides), names, luau).ok()?;
    let said = &outcomes.first()?.detail;
    said.contains("RIVET-DONE").then(|| of_blocks(said))
}

/// What is wrong with the blocks a look printed: on the player's side, whose
/// lines begin with their name, or, when that didn't get far, on the server.
fn of_blocks(said: &str) -> Vec<String> {
    let of = |theirs: bool| -> Vec<&str> {
        let lines = said.lines().filter_map(|l| {
            let at = l.find("RIVET-")?;
            (l[..at].contains(PLAYER) == theirs).then_some(&l[at..])
        });
        lines.collect()
    };
    // Too long is what it was asked to be on the side that made it.
    let mut all = of_long(said);
    let player = of(true);
    all.extend(if player.contains(&"RIVET-DONE") {
        of_look(&player)
    } else {
        of_look(&of(false))
    });
    all
}

/// The blocks that Roblox makes shorter than they were asked to be.
fn of_long(said: &str) -> Vec<String> {
    let mut told = std::collections::HashSet::new();
    let lines = said.lines().filter_map(|l| {
        let (long, name) = l[l.find("RIVET-LONG\t")? + 11..].split_once('\t')?;
        let long: f64 = long.parse().ok()?;
        told.insert(name).then(|| {
            format!(
                "warning: `{name}` is asked to be {} studs long, and Roblox makes it 2,048 without a word\n  help: put blocks of 2,048 studs or less side by side\n",
                crate::tests::thousands(long.round() as u64)
            )
        })
    });
    lines.collect()
}

/// The player who joins to look.
const PLAYER: &str = "Rivet: ";

fn of_look(lines: &[&str]) -> Vec<String> {
    let mut looks: Vec<Vec<Block>> = Vec::new();
    let mut eye = Vec::new();
    for line in lines {
        let mut words = line.split('\t');
        let numbers = |w: Option<&str>| -> Vec<f64> {
            let of = w.unwrap_or("").split(' ');
            of.filter_map(|n| n.parse().ok()).collect()
        };
        match words.next() {
            Some("RIVET-LOOK") => {
                looks.push(Vec::new());
                eye.clear();
            }
            Some("RIVET-EYE") => {
                if let [x, y, z] = numbers(words.next())[..] {
                    eye.push([x, y, z]);
                }
            }
            Some("RIVET-BLOCK") => {
                let at = numbers(words.next());
                let look = words.next().unwrap_or("").to_string();
                let name = words.next().unwrap_or("").to_string();
                if let Some(l) = looks.last_mut()
                    && at.len() == 15
                    && at.iter().all(|v| v.is_finite())
                {
                    l.push(Block { at, look, name });
                }
            }
            _ => {}
        }
    }
    let Some(last) = looks.pop() else {
        return Vec::new();
    };
    let mut out = Vec::new();
    // One that moves is somewhere else in the next frame.
    let before = looks.pop().unwrap_or_default();
    let places: std::collections::HashSet<Vec<u64>> = before.iter().map(place_of).collect();
    let still: Vec<&Block> = last
        .iter()
        .filter(|b| places.contains(&place_of(b)))
        .collect();
    let faces: Vec<Face> = still
        .iter()
        .enumerate()
        .flat_map(|(i, b)| sides_of(b, i as u32))
        .collect();
    let alike = |i: usize, j: usize| {
        let (a, b) = (faces[i].of, faces[j].of);
        a == b || still[a as usize].look == still[b as usize].look
    };
    let found = clashes(&faces, GAP, alike);
    if found.is_empty() {
        return out;
    }
    let sight = Sight::new(&faces);
    let from: Vec<Point> = eye.iter().flat_map(|e| eyes(&sight, *e)).collect();
    // Blocks made in a loop have one name: a line for all of them.
    let mut lines: Vec<((&str, &str), Clash, usize)> = Vec::new();
    for c in found {
        if c.piece < LEAST || !is_seen(&sight, &from, c.at, c.way, 150.0) {
            continue;
        }
        let (a, b) = (&still[c.a as usize].name, &still[c.b as usize].name);
        let names = (a.min(b).as_str(), a.max(b).as_str());
        match lines.iter_mut().find(|(n, ..)| *n == names) {
            Some(l) => l.2 += 1,
            None => lines.push((names, c, 1)),
        }
    }
    for ((a, b), c, n) in lines {
        let whose = if a == b {
            format!("two blocks named `{a}`")
        } else {
            format!("`{a}` and `{b}`")
        };
        let more = match n {
            1 => String::new(),
            2 => ", and in one more place".into(),
            n => format!(", and in {} more places", n - 1),
        };
        out.push(format!(
            "warning: {whose} have a face in one place, which flickers: near {}{more}\n  help: move one 0.05 studs out, or make it end where the other begins\n",
            spot(c.at)
        ));
    }
    out
}

fn place_of(b: &Block) -> Vec<u64> {
    b.at.iter().map(|v| v.to_bits()).collect()
}

/// A block's six sides, two faces each.
fn sides_of(b: &Block, of: u32) -> Vec<Face> {
    let part = |k: usize| [b.at[k], b.at[k + 1], b.at[k + 2]];
    let middle = part(0);
    let half = [0, 1, 2].map(|k| part(3 + 3 * k).map(|v| v * b.at[12 + k] / 2.0));
    let corner = |s: Point| {
        [0, 1, 2].map(|k| middle[k] + half[0][k] * s[0] + half[1][k] * s[1] + half[2][k] * s[2])
    };
    let mut out = Vec::with_capacity(12);
    for k in 0..3 {
        let (u, v) = ((k + 1) % 3, (k + 2) % 3);
        for side in [1.0, -1.0] {
            let at = |a: f64, b: f64| {
                let mut s = [0.0; 3];
                s[k] = side;
                s[u] = a * side;
                s[v] = b;
                corner(s)
            };
            let square = [at(-1.0, -1.0), at(1.0, -1.0), at(1.0, 1.0), at(-1.0, 1.0)];
            for t in [[0, 1, 2], [0, 2, 3]] {
                out.push(Face {
                    at: t.map(|i| square[i]),
                    of,
                    both_sides: false,
                });
            }
        }
    }
    out
}

/// What `rivet place` says of a game it built, besides the build's own
/// warnings; the build took `took`.
pub fn told(dir: &Path, luau: &Path, took: Duration) -> String {
    let mut all = match crate::project::load(dir) {
        Ok(file) => file.found.as_deref().map(in_files).unwrap_or_default(),
        Err(_) => Vec::new(),
    };
    if took < SMALL {
        all.extend(in_place(dir, luau, SOON).unwrap_or_default());
    }
    all.concat()
}

/// What `rivet assets` says of the blocks, however long the game takes to
/// begin.
pub fn told_of_blocks(dir: &Path, luau: &Path) -> String {
    match in_place(dir, luau, LONG) {
        Some(all) => all.concat(),
        None => String::new(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn block(at: Point, size: Point, look: &str, name: &str) -> String {
        let [x, y, z] = at;
        let [a, b, c] = size;
        format!("  RIVET-BLOCK\t{x} {y} {z} 1 0 0 0 1 0 0 0 1 {a} {b} {c}\t{look}\t{name}\n")
    }

    /// One look twice, as a game that stands still gives it.
    fn told_of(blocks: &str) -> Vec<String> {
        let look = format!("RIVET-LOOK\n{blocks}  RIVET-EYE\t0 20 20\n");
        of_blocks(&format!("{look}{look}"))
    }

    #[test]
    fn a_path_in_the_floor() {
        let floor = block([0.0, 1.0, 0.0], [40.0, 1.0, 40.0], "Wood", "Floor");
        let path = block([0.0, 1.0, 0.0], [4.0, 1.0, 60.0], "Slate", "Path");
        let said = told_of(&(floor.clone() + &path));
        assert_eq!(said.len(), 1, "{said:?}");
        assert!(said[0].contains("`Floor` and `Path` have a face in one place"));
        // The player's side is what counts, once it has said all.
        let far = block([0.0, 9.0, 0.0], [4.0, 1.0, 60.0], "Slate", "Path");
        let look = format!("RIVET-LOOK\n{floor}{far}").replace("RIVET", "Rivet: RIVET");
        let both = format!("RIVET-LOOK\n{floor}{path}{look}{look}");
        assert_eq!(of_blocks(&both).len(), 0);
        assert!(of_blocks(&format!("{both}Rivet: RIVET-DONE\n")).is_empty());
        // A hair higher, of the same look, or under a block, it isn't seen.
        let higher = block([0.0, 1.05, 0.0], [4.0, 1.0, 60.0], "Slate", "Path");
        assert!(told_of(&(floor.clone() + &higher)).is_empty());
        let alike = block([0.0, 1.0, 0.0], [4.0, 1.0, 60.0], "Wood", "Path");
        assert!(told_of(&(floor.clone() + &alike)).is_empty());
        let over = block([0.0, 3.5, 0.0], [80.0, 4.0, 80.0], "Wood", "Hill");
        assert!(told_of(&(floor + &path + &over)).is_empty());
    }

    /// A box, its faces outwards.
    fn cube(at: Point, half: f64) -> Vec<[Point; 3]> {
        let mut b = vec![
            at[0], at[1], at[2], 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0,
        ];
        b.extend([half * 2.0; 3]);
        let b = Block {
            at: b,
            look: String::new(),
            name: String::new(),
        };
        sides_of(&b, 0).into_iter().map(|f| f.at).collect()
    }

    fn turned(faces: Vec<[Point; 3]>) -> Vec<[Point; 3]> {
        faces.into_iter().map(|[a, b, c]| [a, c, b]).collect()
    }

    #[test]
    fn a_shape_inside_out() {
        let right = cube([0.0; 3], 2.0);
        assert!(!inside_out(&right));
        assert!(inside_out(&turned(right.clone())));
        // Beside a right one, and as a hollow in it.
        let beside = [right.clone(), turned(cube([9.0, 0.0, 0.0], 2.0))].concat();
        assert!(inside_out(&beside));
        let hollow = [right, turned(cube([0.0; 3], 1.0))].concat();
        assert!(!inside_out(&hollow));
        // A sky, and a sheet with no inside.
        assert!(!inside_out(&turned(cube([0.0; 3], 500.0))));
        assert!(!inside_out(&cube([0.0; 3], 2.0)[..2]));
    }
}

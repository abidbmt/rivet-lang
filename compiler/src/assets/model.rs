//! What a `.glb` becomes on Roblox: a Model whose parts, points and bones
//! have the names the file gives them.
//!
//! Roblox's own import (Open Cloud, tried 2026-12-24) leaves out every empty
//! node, so a gun has no muzzle, and every plain colour; it makes one shape
//! of its own for each node, so a wall shown ten times is ten shapes that
//! aren't drawn together; and it bakes a part's turn into its shape. So Rivet
//! uploads each shape once, alone (`Glb::kit`), and puts the model together
//! itself, from the file. Before the upload the parts are grey boxes of the
//! right size, so the names and places are there from the first build.

use super::glb::{Alone, Glb, Mat, Move, SAME, times};
use crate::place::{Content, Dom, Instance, Value};
use std::collections::HashMap;

/// One Instance of the model.
#[derive(Clone, Debug)]
pub struct Piece {
    pub name: String,
    pub class: &'static str,
    /// Where it is in the model, as Roblox has it: no size in it.
    pub at: Mat,
    /// A shape's: which of `Model::shapes` it shows, how big, and the middle
    /// of its box from where its node is.
    pub shown: Option<Shown>,
    pub children: Vec<Piece>,
}

#[derive(Clone, Debug)]
pub struct Shown {
    pub shape: usize,
    pub size: [f64; 3],
    pub middle: [f64; 3],
    /// How much bigger than uploaded.
    pub grown: [f64; 3],
    /// Its colour, which tints its picture where it has one.
    pub color: Option<[f64; 3]>,
    /// How much is seen through it, 0 to 1.
    pub clear: f64,
    /// Whether its picture has holes.
    pub holes: bool,
    /// Whether the file wants its faces drawn from behind too.
    pub both_sides: bool,
    /// Its material's name in the file.
    pub material: String,
    pub triangles: u64,
    pub skinned: bool,
}

pub struct Model {
    pub root: Piece,
    /// Each different shape, uploaded once.
    pub shapes: Vec<Alone>,
}

/// Roblox looks along -Z where a `.glb` looks along +Z, so its import turns
/// everything half way round, and so does Rivet.
const HALF: Mat = [
    [-1.0, 0.0, 0.0, 0.0],
    [0.0, 1.0, 0.0, 0.0],
    [0.0, 0.0, -1.0, 0.0],
    [0.0, 0.0, 0.0, 1.0],
];

fn column(m: &Mat, c: usize) -> [f64; 3] {
    [m[0][c], m[1][c], m[2][c]]
}

fn dot(a: [f64; 3], b: [f64; 3]) -> f64 {
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

fn cross(a: [f64; 3], b: [f64; 3]) -> [f64; 3] {
    [
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    ]
}

fn unit(a: [f64; 3], usual: [f64; 3]) -> [f64; 3] {
    let long = dot(a, a).sqrt();
    if long < 1e-12 {
        usual
    } else {
        a.map(|v| v / long)
    }
}

/// The same place without its size: a turn and a position.
fn rigid(m: &Mat) -> Mat {
    let x = unit(column(m, 0), [1.0, 0.0, 0.0]);
    let y = column(m, 1);
    let y = unit([0, 1, 2].map(|i| y[i] - x[i] * dot(x, y)), [0.0, 1.0, 0.0]);
    let z = cross(x, y);
    let mut out = SAME;
    for i in 0..3 {
        out[i] = [x[i], y[i], z[i], m[i][3]];
    }
    out
}

/// What takes a turn and a position back.
fn back(m: &Mat) -> Mat {
    let mut out = SAME;
    for i in 0..3 {
        for k in 0..3 {
            out[i][k] = m[k][i];
        }
        out[i][3] = -(0..3).map(|k| m[k][i] * m[k][3]).sum::<f64>();
    }
    out
}

fn moved(m: &Mat, p: [f64; 3]) -> Mat {
    let mut to = SAME;
    for i in 0..3 {
        to[i][3] = p[i];
    }
    times(m, &to)
}

struct Maker<'a> {
    glb: &'a Glb,
    worlds: Vec<Mat>,
    /// Whether a node, or one under it, shows a shape.
    shows: Vec<bool>,
    joints: Vec<bool>,
    shapes: Vec<Alone>,
}

/// The nodes' places in the file, `locals` in place of those a move sets.
fn worlds(glb: &Glb, set: &[(usize, Mat)]) -> Vec<Mat> {
    let mut out = vec![SAME; glb.nodes.len()];
    let mut stack: Vec<(usize, Mat)> = glb.top.iter().map(|n| (*n, SAME)).collect();
    while let Some((i, under)) = stack.pop() {
        let own = set
            .iter()
            .find(|(n, _)| *n == i)
            .map_or(&glb.nodes[i].local, |(_, m)| m);
        out[i] = times(&under, own);
        stack.extend(glb.nodes[i].children.iter().map(|c| (*c, out[i])));
    }
    out
}

impl Model {
    pub fn of(glb: &Glb) -> Result<Model, String> {
        let mut shows = vec![false; glb.nodes.len()];
        fn look(glb: &Glb, i: usize, shows: &mut [bool]) -> bool {
            let mut any = glb.nodes[i].mesh.is_some();
            for c in &glb.nodes[i].children {
                any |= look(glb, *c, shows);
            }
            shows[i] = any;
            any
        }
        for t in &glb.top {
            look(glb, *t, &mut shows);
        }
        let mut joints = vec![false; glb.nodes.len()];
        for j in glb.skins.iter().flatten() {
            joints[*j] = true;
        }
        let mut m = Maker {
            glb,
            worlds: worlds(glb, &[]),
            shows,
            joints,
            shapes: Vec::new(),
        };
        // A file often wraps its model in empty nodes of the tool's own.
        let mut top = glb.top.clone();
        while let [one] = top.as_slice() {
            let n = &glb.nodes[*one];
            if n.mesh.is_some() || m.joints[*one] || !m.shows[*one] || n.children.is_empty() {
                break;
            }
            top = n.children.clone();
        }
        let mut root = Piece {
            name: String::new(),
            class: "Model",
            at: SAME,
            shown: None,
            children: Vec::new(),
        };
        if m.joints.contains(&true) {
            m.rigged(&mut root);
        } else {
            for t in top {
                m.piece(t, &mut root);
            }
            settle(&mut root);
        }
        if m.shapes.is_empty() {
            return Err("it has no shapes to show".into());
        }
        Ok(Model {
            root,
            shapes: m.shapes,
        })
    }
}

impl Maker<'_> {
    /// Where a node is in Roblox's axes.
    fn at(&self, i: usize) -> Mat {
        times(&times(&HALF, &self.worlds[i]), &HALF)
    }

    fn piece(&mut self, i: usize, into: &mut Piece) {
        let n = &self.glb.nodes[i];
        if n.other && n.children.is_empty() {
            return;
        }
        let mut made = Piece {
            name: n.name.clone(),
            class: if n.mesh.is_some() || self.shows[i] {
                "Model"
            } else {
                "Attachment"
            },
            at: rigid(&self.at(i)),
            shown: None,
            children: Vec::new(),
        };
        if let Some(mesh) = n.mesh {
            let count = self.glb.meshes[mesh].shapes.len();
            for shape in 0..count {
                let shown = self.shown(i, mesh, shape);
                if count == 1 {
                    made.class = "MeshPart";
                    made.shown = Some(shown);
                } else {
                    // One part for each material, named after it.
                    let material = self.glb.meshes[mesh].shapes[shape].material;
                    made.children.push(Piece {
                        name: material.map_or_else(
                            || format!("Part{}", shape + 1),
                            |m| self.glb.materials[m].name.clone(),
                        ),
                        class: "MeshPart",
                        at: made.at,
                        shown: Some(shown),
                        children: Vec::new(),
                    });
                }
            }
        }
        for c in self.glb.nodes[i].children.clone() {
            self.piece(c, &mut made);
        }
        into.children.push(made);
    }

    fn shown(&mut self, i: usize, mesh: usize, shape: usize) -> Shown {
        let s = &self.glb.meshes[mesh].shapes[shape];
        let skin = self.glb.nodes[i].skin.filter(|s| *s < self.glb.skins.len());
        let world = &self.worlds[i];
        let axes = [0, 1, 2].map(|c| column(world, c));
        let mut grown = axes.map(|a| dot(a, a).sqrt());
        // A part can be turned and sized along its own sides, and no more:
        // one mirrored or slanted is uploaded as it stands.
        let square = (0..3).all(|k| {
            let (a, b) = (k, (k + 1) % 3);
            dot(axes[a], axes[b]).abs() <= 1e-3 * grown[a] * grown[b]
        });
        let plain = square && dot(cross(axes[0], axes[1]), axes[2]) > 0.0;
        let mut turned = SAME;
        if skin.is_some() {
            // It is drawn where its bones are: how they moved it at rest.
            if let Some(k) = skin
                && let (Some(j), Some(m)) = (self.glb.skins[k].first(), self.glb.bound(k).first())
            {
                turned = times(&self.worlds[*j], m);
            }
            grown = [1.0; 3];
        } else if !plain {
            let own = back(&rigid(world));
            turned = times(&own, world);
            grown = [1.0; 3];
        }
        let (low, high) = self.glb.bounds(s, &turned);
        let alone = Alone {
            mesh,
            shape,
            turned: if skin.is_some() { SAME } else { turned },
            skin,
        };
        let at = self
            .shapes
            .iter()
            .position(|o| *o == alone)
            .unwrap_or_else(|| {
                self.shapes.push(alone);
                self.shapes.len() - 1
            });
        let middle = [0, 1, 2].map(|k| (low[k] + high[k]) / 2.0 * grown[k]);
        Shown {
            shape: at,
            // No side of a part is thinner than a thousandth of a stud.
            size: [0, 1, 2].map(|k| ((high[k] - low[k]) * grown[k]).max(0.001)),
            middle: [-middle[0], middle[1], -middle[2]],
            grown,
            color: s.material.and_then(|m| self.glb.materials[m].color),
            clear: s.material.map_or(0.0, |m| self.glb.materials[m].clear),
            holes: s.material.is_some_and(|m| self.glb.materials[m].holes),
            both_sides: s.material.is_none_or(|m| self.glb.materials[m].both_sides),
            material: s
                .material
                .map_or(String::new(), |m| self.glb.materials[m].name.clone()),
            triangles: s.triangles,
            skinned: skin.is_some(),
        }
    }

    /// A model with a skeleton, laid out as Roblox lays one out: a RootPart
    /// that holds the bones, and each shape beside it.
    fn rigged(&mut self, root: &mut Piece) {
        let mut holder = Piece {
            name: "RootPart".into(),
            class: "Part",
            at: SAME,
            shown: None,
            children: Vec::new(),
        };
        let mut stack: Vec<usize> = self.glb.top.iter().rev().copied().collect();
        while let Some(i) = stack.pop() {
            if self.joints[i] {
                let bone = self.bone(i, root);
                holder.children.push(bone);
                continue;
            }
            self.beside(i, root);
            stack.extend(self.glb.nodes[i].children.iter().rev());
        }
        root.children.push(holder);
        root.children.push(Piece {
            name: "AnimationController".into(),
            class: "AnimationController",
            at: SAME,
            shown: None,
            children: vec![Piece {
                name: "Animator".into(),
                class: "Animator",
                at: SAME,
                shown: None,
                children: Vec::new(),
            }],
        });
    }

    /// A node's shapes, straight in the model.
    fn beside(&mut self, i: usize, root: &mut Piece) {
        let Some(mesh) = self.glb.nodes[i].mesh else {
            return;
        };
        let count = self.glb.meshes[mesh].shapes.len();
        for shape in 0..count {
            let shown = self.shown(i, mesh, shape);
            let name = self.glb.nodes[i].name.clone();
            let material = self.glb.meshes[mesh].shapes[shape].material;
            root.children.push(Piece {
                name: match material {
                    Some(m) if count > 1 => format!("{name} {}", self.glb.materials[m].name),
                    _ => name,
                },
                class: "MeshPart",
                at: if shown.skinned {
                    SAME
                } else {
                    rigid(&self.at(i))
                },
                shown: Some(shown),
                children: Vec::new(),
            });
        }
    }

    fn bone(&mut self, i: usize, root: &mut Piece) -> Piece {
        self.beside(i, root);
        let mut made = Piece {
            name: self.glb.nodes[i].name.clone(),
            class: if self.joints[i] { "Bone" } else { "Attachment" },
            // Roblox turns a skeleton as a whole, not each bone.
            at: rigid(&times(&HALF, &self.worlds[i])),
            shown: None,
            children: Vec::new(),
        };
        if !self.joints[i] {
            made.at = times(&made.at, &HALF);
        }
        for c in self.glb.nodes[i].children.clone() {
            if self.glb.nodes[c].mesh.is_some() && !self.joints[c] {
                self.beside(c, root);
            } else {
                made.children.push(self.bone(c, root));
            }
        }
        made
    }
}

/// A point needs a part to be in: one that lies in a Model goes into the
/// Model's first part.
fn settle(at: &mut Piece) {
    if at.class != "Model" {
        return;
    }
    at.children.iter_mut().for_each(settle);
    let points: Vec<Piece> = at
        .children
        .extract_if(.., |c| c.class == "Attachment")
        .collect();
    fn first(at: &mut Piece) -> Option<&mut Piece> {
        if at.class == "MeshPart" {
            return Some(at);
        }
        at.children.iter_mut().find_map(first)
    }
    if let Some(part) = first(at) {
        part.children.extend(points);
    }
}

fn frame(m: &Mat) -> Value {
    let mut rot = [0f32; 9];
    for r in 0..3 {
        for c in 0..3 {
            rot[r * 3 + c] = m[r][c] as f32 + 0.0;
        }
    }
    Value::CFrame {
        rot,
        id: 0,
        pos: [m[0][3] as f32, m[1][3] as f32, m[2][3] as f32],
    }
}

/// What Roblox made of one uploaded shape: its part, in the file the upload
/// gave back.
fn imported(from: &Dom, shape: usize) -> Option<usize> {
    let name = format!("s{}", shape + 1);
    let is =
        |i: &usize| from.instances[*i].class == "MeshPart" && from.instances[*i].name() == name;
    (0..from.instances.len()).find(is)
}

impl Model {
    /// The model as a file holds it, `from` the upload's own parts where the
    /// file is on Roblox. `variants` are the MaterialVariants the place keeps
    /// and the material each is one of: a part whose material in the file has
    /// the name of one is made of it.
    pub fn dom(&self, name: &str, from: Option<&Dom>, variants: &HashMap<String, u32>) -> Dom {
        let mut out = Dom::default();
        let mut root = self.root.clone();
        root.name = name.to_string();
        self.put(&root, None, &SAME, from, variants, &mut out);
        let model = out.roots[0];
        // Animations and a skeleton's shapes go by its RootPart.
        if let Some(holder) = out.child(Some(model), "RootPart")
            && root
                .children
                .iter()
                .any(|c| c.class == "AnimationController")
        {
            out.instances[model].set("PrimaryPart", Value::Ref(Some(holder)));
            for i in 0..out.instances.len() {
                let inst = &out.instances[i];
                if inst.class != "MeshPart" {
                    continue;
                }
                let mut motor = Instance::new("Motor6D", &format!("{}Motor6D", inst.name()));
                motor.set("Part0", Value::Ref(Some(holder)));
                motor.set("Part1", Value::Ref(Some(i)));
                if let Some(at) = inst.get("CFrame") {
                    motor.set("C0", at.clone());
                }
                out.add(motor, Some(i));
            }
        }
        out
    }

    /// The triangles of each of its parts, in the order `dom` has them.
    pub fn triangles(&self) -> Vec<u64> {
        fn walk(p: &Piece, out: &mut Vec<u64>) {
            out.extend(p.shown.as_ref().map(|s| s.triangles));
            p.children.iter().for_each(|c| walk(c, out));
        }
        let mut out = Vec::new();
        walk(&self.root, &mut out);
        out
    }

    fn put(
        &self,
        p: &Piece,
        parent: Option<usize>,
        under: &Mat,
        from: Option<&Dom>,
        variants: &HashMap<String, u32>,
        out: &mut Dom,
    ) {
        let mut inst = Instance::new(p.class, &p.name);
        let mut at = p.at;
        let mut look = Vec::new();
        match p.class {
            "Model" => {
                let Value::CFrame { rot, id, pos } = frame(&p.at) else {
                    unreachable!()
                };
                inst.set(
                    "WorldPivotData",
                    Value::OptionalCFrame(Some((rot, id, pos))),
                );
            }
            "Part" => {
                inst.set("size", Value::Vector3([2.0, 2.0, 1.0]));
                inst.set("CFrame", frame(&p.at));
                inst.set("Transparency", Value::Float32(1.0));
                inst.set("CanCollide", Value::Bool(false));
                inst.set("CanQuery", Value::Bool(false));
                inst.set("CanTouch", Value::Bool(false));
                inst.set("Anchored", Value::Bool(true));
            }
            "Bone" | "Attachment" => inst.set("CFrame", frame(&times(&back(under), &p.at))),
            _ => {}
        }
        if let Some(shown) = &p.shown {
            let mut size = shown.size;
            let mut middle = shown.middle;
            if let Some(from) = from
                && let Some(made) = imported(from, shown.shape)
            {
                let made = &from.instances[made];
                inst.props = made.props.clone();
                inst.set("Name", Value::String(p.name.clone().into_bytes()));
                look = made.children.clone();
                // As big as Roblox made it, and a skinned one where it put it.
                if let Some(Value::Vector3(s)) = made.get("size") {
                    size = [0, 1, 2].map(|k| s[k] as f64 * shown.grown[k]);
                }
                if let Some(Value::CFrame { pos, .. }) = made.get("CFrame") {
                    middle = [0, 1, 2].map(|k| pos[k] as f64 * shown.grown[k]);
                }
            } else {
                inst.set("Color3uint8", Value::Color3uint8([163, 162, 165]));
            }
            inst.props
                .retain(|(_, v)| !matches!(v, Value::SharedString(_) | Value::Ref(_)));
            at = moved(&p.at, middle);
            inst.set("size", Value::Vector3(size.map(|v| v as f32)));
            inst.set("CFrame", frame(&at));
            // Smooth plastic, unless the place has a material of the name.
            let base = variants.get(&shown.material);
            inst.set("Material", Value::Enum(base.copied().unwrap_or(272)));
            if base.is_some() {
                inst.set(
                    "MaterialVariantSerialized",
                    Value::String(shown.material.clone().into_bytes()),
                );
            }
            if shown.clear > 0.0 {
                inst.set("Transparency", Value::Float32(shown.clear as f32));
            }
            // Its middle on Roblox, its own origin in the file.
            inst.set("PivotOffset", frame(&moved(&SAME, middle.map(|v| -v))));
            // As it was made, always. Else Roblox draws a thinner copy of its own
            // whenever it sees fit, half the leaves of a plant and the stones of
            // a wall gone, and swaps the two while the player looks.
            inst.set("RenderFidelity", Value::Enum(1));
            // Roblox's import shows a picture with holes from both sides, asked
            // or not: a leaf with a face for each side is then drawn twice in one
            // place, and flickers.
            if !shown.both_sides {
                inst.set("DoubleSided", Value::Bool(false));
            }
            // One of several parts, so it stays where the model has it.
            inst.set("Anchored", Value::Bool(!shown.skinned));
            if let Some(c) = shown.color {
                inst.set(
                    "Color3uint8",
                    Value::Color3uint8(c.map(|v| (v.clamp(0.0, 1.0) * 255.0).round() as u8)),
                );
            }
        }
        let i = out.add(inst, parent);
        let mut skin = None;
        for c in look {
            if from.is_some_and(|f| f.instances[c].class == "SurfaceAppearance") {
                skin = Some(out.graft(from.unwrap(), c, Some(i)));
            }
        }
        // Roblox's import gives a part one picture as its texture, which has
        // no holes and no tint: a SurfaceAppearance shows both.
        let picture = match out.instances[i].get("TextureContent") {
            Some(Value::Content(Content::Uri(u))) => Some(u.clone()),
            _ => None,
        };
        if let Some(shown) = &p.shown
            && (shown.holes || shown.color.is_some())
        {
            if let (None, Some(picture)) = (skin, picture) {
                let mut inst = Instance::new("SurfaceAppearance", "SurfaceAppearance");
                inst.set("ColorMapContent", Value::Content(Content::Uri(picture)));
                skin = Some(out.add(inst, Some(i)));
                out.instances[i].set("TextureContent", Value::Content(Content::None));
            }
            if let Some(skin) = skin {
                if shown.holes {
                    out.instances[skin].set("AlphaMode", Value::Enum(1));
                }
                if let Some(tint) = shown.color {
                    out.instances[skin].set("Color", Value::Color3(tint.map(|v| v as f32)));
                }
            }
        }
        for c in &p.children {
            self.put(c, Some(i), &at, from, variants, out);
        }
    }
}

/// An animation as Roblox plays one, a `KeyframeSequence`: each bone's turn
/// from its rest at each key, and a marker at each moment.
pub fn sequence(glb: &Glb, m: &Move) -> Result<Dom, String> {
    let joints: Vec<usize> = glb.skins.iter().flatten().copied().collect();
    if joints.is_empty() {
        return Err(format!(
            "its animation `{}` moves no skeleton, and Roblox plays only what moves bones: give the model an armature in Blender",
            m.name
        ));
    }
    let places = |set: &[(usize, Mat)]| -> Vec<Mat> {
        worlds(glb, set)
            .iter()
            .map(|w| rigid(&times(&HALF, w)))
            .collect()
    };
    let rest = places(&[]);
    let mut keys = glb.keys(m);
    keys.extend(m.moments.iter().map(|(_, t)| *t));
    keys.sort_by(f64::total_cmp);
    keys.dedup_by(|a, b| (*a - *b).abs() < 1e-4);
    let mut out = Dom::default();
    let mut top = Instance::new("KeyframeSequence", &m.name);
    top.set("Loop", Value::Bool(false));
    top.set("Priority", Value::Enum(2));
    let top = out.add(top, None);
    for time in keys {
        let mut key = Instance::new("Keyframe", "Keyframe");
        key.set("Time", Value::Float32(time as f32));
        let key = out.add(key, Some(top));
        for (name, _) in m.moments.iter().filter(|(_, t)| (t - time).abs() < 1e-4) {
            let mut mark = Instance::new("KeyframeMarker", name);
            mark.set("Value", Value::String(Vec::new()));
            out.add(mark, Some(key));
        }
        let now = places(&glb.at(m, time));
        let holder = pose(&mut out, "RootPart", &SAME, key);
        let mut stack: Vec<(usize, usize, Option<usize>)> =
            glb.top.iter().map(|n| (*n, holder, None)).collect();
        while let Some((i, under, bone)) = stack.pop() {
            let (mut under, mut bone) = (under, bone);
            if joints.contains(&i) {
                let local = |w: &[Mat]| match bone {
                    Some(b) => times(&back(&w[b]), &w[i]),
                    None => w[i],
                };
                let turn = times(&back(&local(&rest)), &local(&now));
                under = pose(&mut out, &glb.nodes[i].name, &turn, under);
                bone = Some(i);
            }
            stack.extend(glb.nodes[i].children.iter().map(|c| (*c, under, bone)));
        }
    }
    Ok(out)
}

fn pose(out: &mut Dom, name: &str, at: &Mat, under: usize) -> usize {
    let mut p = Instance::new("Pose", name);
    p.set("CFrame", frame(at));
    p.set("Weight", Value::Float32(1.0));
    p.set("EasingStyle", Value::Enum(0));
    p.set("EasingDirection", Value::Enum(0));
    out.add(p, Some(under))
}

/// The tree of an Instance kept in Roblox's own format, as a model made in
/// Studio is, for its names; and each shape it shows, by its mesh.
pub fn kept(dom: &Dom, i: usize) -> Piece {
    let inst = &dom.instances[i];
    let api = crate::roblox::base_for(true);
    Piece {
        name: inst.name(),
        class: api
            .class(&inst.class)
            .map_or("Instance", |c| api.classes[c].name.as_str()),
        at: SAME,
        shown: None,
        children: inst.children.iter().map(|c| kept(dom, *c)).collect(),
    }
}

/// The mesh a part shows, by its number on Roblox.
pub fn mesh_of(inst: &Instance) -> Option<u64> {
    let of = |v: &Value| {
        let text = match v {
            Value::String(s) | Value::Content(Content::Uri(s)) => s,
            _ => return None,
        };
        let text = String::from_utf8_lossy(text).into_owned();
        text.rsplit(|c: char| !c.is_ascii_digit())
            .next()?
            .parse()
            .ok()
    };
    ["MeshContent", "MeshId"]
        .iter()
        .find_map(|p| inst.get(p).and_then(of))
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A shape is drawn as it was made: never Roblox's thinner copy, and from
    /// behind only where the file asks for it.
    #[test]
    fn drawn_as_made() {
        let file = concat!(env!("CARGO_MANIFEST_DIR"), "/../tests/art/art/wave.glb");
        let mut glb = Glb::read(&std::fs::read(file).unwrap()).unwrap();
        for (both_sides, wanted) in [(false, Some(Value::Bool(false))), (true, None)] {
            glb.materials[0].both_sides = both_sides;
            let made = Model::of(&glb).unwrap().dom("Wave", None, &HashMap::new());
            let mut parts = made.instances.iter().filter(|i| i.class == "MeshPart");
            let part = parts.next().unwrap();
            assert_eq!(part.get("RenderFidelity"), Some(&Value::Enum(1)));
            assert_eq!(part.get("DoubleSided").cloned(), wanted);
        }
    }
}

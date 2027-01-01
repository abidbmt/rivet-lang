//! The shapes that parts are drawn with: Roblox's simple ones, and every mesh of the game's `.glb` files.

use crate::scene::linear;
use bytemuck::{Pod, Zeroable};
use glam::{Mat3, Mat4, Vec2, Vec3, Vec4};
use std::collections::HashMap;
use std::f32::consts::{PI, TAU};

#[repr(C)]
#[derive(Clone, Copy, Debug, Pod, Zeroable)]
pub struct Corner {
    pub at: [f32; 3],
    pub up: [f32; 3],
    pub uv: [f32; 2],
    pub color: [f32; 4],
}

/// As thin as Roblox lets a shape be, in studs: a far tree is one flat leaf.
const FLAT: f32 = 0.001;

/// Which way a corner faces, in a shape of the size 1. What is flat faces straight out everywhere on Roblox, whatever its file says: read
/// off the road's far oaks, one flat picture each whose corners face away to both sides in the file, as a round tree's would.
/// Roblox lights them evenly from edge to edge, and the far hedges beside them, two pictures a little askew, as their file says.
fn faced(up: Vec3, size: Vec3) -> Vec3 {
    let flat = [Vec3::X, Vec3::Y, Vec3::Z]
        .into_iter()
        .find(|way| size.dot(*way) < FLAT);
    match flat {
        Some(way) if up.dot(way) != 0. => way * up.dot(way).signum(),
        _ => (up * size.max(Vec3::splat(FLAT))).normalize_or(Vec3::Y),
    }
}

pub fn corner(at: Vec3, up: Vec3) -> Corner {
    Corner {
        at: at.into(),
        up: up.into(),
        uv: [0.; 2],
        color: [1.; 4],
    }
}

/// Which bones move a corner, and how much each does.
#[derive(Clone, Copy, Debug)]
pub struct Held {
    pub by: [u16; 4],
    pub share: [f32; 4],
}

#[derive(Clone)]
pub struct Shape {
    /// Three for each triangle, in a box one wide, high and deep. The way a corner faces is told in that box as well, so that it
    /// is right in a part of any size: `vs` in `scene.wgsl`.
    pub corners: Vec<Corner>,
    /// The picture in its file that it wears, and the one that says how rough and how much of a metal it is, both counted
    /// through all files.
    pub picture: Option<usize>,
    pub rough: Option<usize>,
    /// The one that says where it has bumps.
    pub bumps: Option<usize>,
    /// How much of a metal it is where that picture is white.
    pub metal: f32,
    /// Its picture is see-through at places, as a leaf's or a stain's.
    pub holed: bool,
    /// The name of its material in its file.
    pub look: String,
    /// Which bone moves which corner, where it has bones, and their names.
    pub held: Vec<Held>,
    pub bones: Vec<String>,
}

pub type Shapes = HashMap<String, Shape>;

impl Shape {
    /// The same with each triangle a second time, turned round.
    pub fn on_both_sides(&self) -> Shape {
        let mut both = self.clone();
        for &[a, b, c] in self.corners.as_chunks::<3>().0 {
            both.corners.extend([a, c, b].map(|c| Corner {
                up: c.up.map(|n| -n),
                ..c
            }));
        }
        // A skin's bones are told for each corner.
        for &[a, b, c] in self.held.as_chunks::<3>().0 {
            both.held.extend([a, c, b]);
        }
        both
    }
}

/// A simple shape. Each triangle is turned so that its outside is the side that its corners face.
fn plain(mut corners: Vec<Corner>) -> Shape {
    for three in corners.as_chunks_mut::<3>().0 {
        let [a, b, c] = three.map(|c| Vec3::from(c.at));
        if (b - a).cross(c - a).dot(three[0].up.into()) < 0. {
            three.swap(1, 2);
        }
    }
    Shape {
        corners,
        picture: None,
        rough: None,
        bumps: None,
        metal: 0.,
        holed: false,
        look: String::new(),
        held: vec![],
        bones: vec![],
    }
}

fn flat(out: &mut Vec<Corner>, points: &[Vec3], up: Vec3) {
    for i in 2..points.len() {
        for at in [points[0], points[i - 1], points[i]] {
            out.push(corner(at, up));
        }
    }
}

/// What lies flat on a side of a block, a mark or a screen: one wide and high, seen from where `z` grows.
fn sheet() -> Shape {
    let at = |x: f32, y: f32| Corner {
        uv: [x + 0.5, 0.5 - y],
        ..corner(Vec3::new(x, y, 0.), Vec3::Z)
    };
    let (a, b, c, d) = (at(-0.5, -0.5), at(0.5, -0.5), at(0.5, 0.5), at(-0.5, 0.5));
    let mut flat = plain(vec![a, b, c, a, c, d]);
    flat.holed = true;
    flat
}

fn block() -> Vec<Corner> {
    let mut out = vec![];
    for axis in 0..3 {
        for side in [-0.5_f32, 0.5] {
            let (mut up, mut one, mut other) = (Vec3::ZERO, Vec3::ZERO, Vec3::ZERO);
            up[axis] = side * 2.;
            one[(axis + 1) % 3] = 0.5;
            other[(axis + 2) % 3] = side;
            let at = up * 0.5;
            flat(
                &mut out,
                &[
                    at - one - other,
                    at + one - other,
                    at + one + other,
                    at - one + other,
                ],
                up,
            );
        }
    }
    out
}

fn ball() -> Vec<Corner> {
    let on = |i: usize, j: usize| {
        let (round, down) = (i as f32 / 24. * TAU, j as f32 / 12. * PI);
        Vec3::new(
            down.sin() * round.cos(),
            down.cos(),
            down.sin() * round.sin(),
        )
    };
    let mut out = vec![];
    for j in 0..12 {
        for i in 0..24 {
            for (i, j) in [
                (i, j),
                (i + 1, j),
                (i + 1, j + 1),
                (i, j),
                (i + 1, j + 1),
                (i, j + 1),
            ] {
                out.push(corner(on(i, j) * 0.5, on(i, j)));
            }
        }
    }
    out
}

fn cylinder() -> Vec<Corner> {
    let on = |i: usize, x: f32| {
        let round = i as f32 / 24. * TAU;
        Vec3::new(x, round.cos() * 0.5, round.sin() * 0.5)
    };
    let mut out = vec![];
    for i in 0..24 {
        for (k, x) in [
            (i, -0.5),
            (i + 1, -0.5),
            (i + 1, 0.5),
            (i, -0.5),
            (i + 1, 0.5),
            (i, 0.5),
        ] {
            let at = on(k, x);
            out.push(corner(at, Vec3::new(0., at.y * 2., at.z * 2.)));
        }
        for x in [-0.5_f32, 0.5] {
            flat(
                &mut out,
                &[Vec3::new(x, 0., 0.), on(i, x), on(i + 1, x)],
                Vec3::X * x * 2.,
            );
        }
    }
    out
}

fn wedge() -> Vec<Corner> {
    let at = |x: f32, y: f32, z: f32| Vec3::new(x, y, z) * 0.5;
    let (a, b) = (at(-1., -1., -1.), at(1., -1., -1.));
    let (c, d) = (at(-1., -1., 1.), at(1., -1., 1.));
    let (e, f) = (at(-1., 1., 1.), at(1., 1., 1.));
    let mut out = vec![];
    flat(&mut out, &[a, b, d, c], -Vec3::Y);
    flat(&mut out, &[c, d, f, e], Vec3::Z);
    flat(&mut out, &[a, b, f, e], Vec3::new(0., 1., -1.).normalize());
    flat(&mut out, &[a, c, e], -Vec3::X);
    flat(&mut out, &[b, d, f], Vec3::X);
    out
}

fn corner_wedge() -> Vec<Corner> {
    let at = |x: f32, y: f32, z: f32| Vec3::new(x, y, z) * 0.5;
    let top = at(1., 1., -1.);
    let (a, b) = (at(-1., -1., -1.), at(1., -1., -1.));
    let (c, d) = (at(-1., -1., 1.), at(1., -1., 1.));
    let mut out = vec![];
    flat(&mut out, &[a, b, d, c], -Vec3::Y);
    flat(&mut out, &[a, b, top], -Vec3::Z);
    flat(&mut out, &[b, d, top], Vec3::X);
    flat(&mut out, &[a, c, top], Vec3::new(-1., 1., 0.).normalize());
    flat(&mut out, &[c, d, top], Vec3::new(0., 1., 1.).normalize());
    out
}

/// Roblox's simple shapes, by the names that a part gives them.
pub fn simple() -> Shapes {
    HashMap::from([
        ("Block".into(), plain(block())),
        ("Sheet".into(), sheet()),
        ("Ball".into(), plain(ball())),
        ("Sphere".into(), plain(ball())),
        ("Cylinder".into(), plain(cylinder())),
        ("Wedge".into(), plain(wedge())),
        ("WedgePart".into(), plain(wedge())),
        ("CornerWedge".into(), plain(corner_wedge())),
        ("CornerWedgePart".into(), plain(corner_wedge())),
    ])
}

pub struct Model {
    pub shapes: Shapes,
    pub pictures: Vec<image::RgbaImage>,
}

/// Every mesh of a file as Roblox has it after our importer: turned half round, in a box one wide, high and deep.
pub fn read(model: &str, path: &str) -> Result<Model, String> {
    let (doc, buffers, _) = {
        let file = gltf::Gltf::open(path).map_err(|e| format!("{path}: {e}"))?;
        let blob = file.blob.clone();
        let buffers: Vec<Vec<u8>> = file
            .buffers()
            .map(|b| match b.source() {
                gltf::buffer::Source::Bin => blob.clone().unwrap_or_default(),
                gltf::buffer::Source::Uri(_) => vec![],
            })
            .collect();
        (file.document, buffers, ())
    };
    let pictures: Vec<image::RgbaImage> = std::thread::scope(|s| {
        let reading: Vec<_> = doc
            .images()
            .map(|i| {
                let buffers = &buffers;
                s.spawn(move || match i.source() {
                    gltf::image::Source::View { view, .. } => {
                        let from = view.offset();
                        let bytes = &buffers[view.buffer().index()][from..from + view.length()];
                        image::load_from_memory(bytes).map(|p| p.to_rgba8()).ok()
                    }
                    gltf::image::Source::Uri { .. } => None,
                })
            })
            .collect();
        reading
            .into_iter()
            .map(|r| r.join().ok().flatten())
            .map(|p| p.unwrap_or_else(|| image::RgbaImage::from_pixel(1, 1, image::Rgba([128; 4]))))
            .collect()
    });

    let mut file = File {
        model,
        buffers: &buffers,
        count: HashMap::new(),
        shapes: Shapes::new(),
    };
    let mut tops: Vec<gltf::Node> = match doc.scenes().next() {
        Some(scene) => scene.nodes().collect(),
        None => vec![],
    };
    let mut world = Mat4::IDENTITY;
    // Studio leaves out a single node that only holds the others.
    while let [only] = &tops[..] {
        if only.mesh().is_some() || only.children().len() == 0 || !shows(only) {
            break;
        }
        world *= matrix(only);
        tops = only.clone().children().collect();
    }
    for top in tops {
        file.walk(&top, "", world);
    }
    Ok(Model {
        shapes: file.shapes,
        pictures,
    })
}

fn matrix(node: &gltf::Node) -> Mat4 {
    Mat4::from_cols_array_2d(&node.transform().matrix())
}

fn shows(node: &gltf::Node) -> bool {
    node.mesh().is_some() || node.children().any(|c| shows(&c))
}

struct File<'a> {
    model: &'a str,
    buffers: &'a [Vec<u8>],
    count: HashMap<String, usize>,
    shapes: Shapes,
}

impl File<'_> {
    fn walk(&mut self, node: &gltf::Node, above: &str, up: Mat4) {
        let world = up * matrix(node);
        let name = format!("{above}{}", node.name().unwrap_or(""));
        if let Some(mesh) = node.mesh() {
            let many = mesh.primitives().len() > 1;
            let bones: Vec<String> = node.skin().map_or(vec![], |skin| {
                skin.joints()
                    .map(|j| j.name().unwrap_or("").to_string())
                    .collect()
            });
            for (k, one) in mesh.primitives().enumerate() {
                let own = match one.material().name() {
                    _ if !many => name.clone(),
                    Some(material) => format!("{name}/{material}"),
                    None => format!("{name}/Part{}", k + 1),
                };
                // A skin lies where its bones are, wherever its node stands.
                let world = if bones.is_empty() {
                    world
                } else {
                    Mat4::IDENTITY
                };
                self.add(own, world, &one, bones.clone());
            }
        }
        for child in node.children() {
            self.walk(&child, &format!("{name}/"), world);
        }
    }

    fn add(&mut self, name: String, world: Mat4, one: &gltf::Primitive, bones: Vec<String>) {
        let n = self.count.entry(name.clone()).or_insert(0);
        *n += 1;
        let key = format!("{}|{name}|{n}", self.model);

        let read = one.reader(|b| self.buffers.get(b.index()).map(Vec::as_slice));
        let Some(places) = read.read_positions() else {
            return;
        };
        let places: Vec<Vec3> = places.map(Vec3::from).collect();
        let ups: Vec<Vec3> = match read.read_normals() {
            Some(n) => n.map(Vec3::from).collect(),
            None => vec![Vec3::Y; places.len()],
        };
        let uvs: Vec<Vec2> = match read.read_tex_coords(0) {
            Some(t) => t.into_f32().map(Vec2::from).collect(),
            None => vec![Vec2::ZERO; places.len()],
        };
        let colors: Vec<Vec4> = match read.read_colors(0) {
            // Roblox takes the file's numbers for how a color is written, and not for how much light it is.
            Some(t) => t
                .into_rgba_f32()
                .map(|c| linear(Vec4::from(c).truncate()).extend(c[3]))
                .collect(),
            None => vec![Vec4::ONE; places.len()],
        };
        let held: Vec<Held> = match (read.read_joints(0), read.read_weights(0)) {
            (Some(by), Some(share)) => by
                .into_u16()
                .zip(share.into_f32())
                .map(|(by, share)| Held { by, share })
                .collect(),
            _ => vec![],
        };

        let half = Mat4::from_diagonal(Vec4::new(-1., 1., -1., 1.));
        let own = Mat3::from_mat4(half * world * half);
        let x = own.x_axis.normalize();
        let y = (own.y_axis - x * own.y_axis.dot(x)).normalize();
        let turned = Mat3::from_cols(x, y, x.cross(y)).transpose() * Mat3::from_mat4(half * world);
        let at: Vec<Vec3> = places.iter().map(|p| turned * *p).collect();
        let (low, high) = at
            .iter()
            .fold((Vec3::MAX, Vec3::MIN), |(l, h), p| (l.min(*p), h.max(*p)));
        let (middle, size) = ((low + high) / 2., (high - low).max(Vec3::splat(1e-6)));

        let order: Vec<usize> = match read.read_indices() {
            Some(i) => i.into_u32().map(|i| i as usize).collect(),
            None => (0..places.len()).collect(),
        };
        let corners = order
            .iter()
            .map(|&i| Corner {
                at: ((at[i] - middle) / size).into(),
                up: faced(turned * ups[i], size).into(),
                uv: uvs[i].into(),
                color: colors[i].into(),
            })
            .collect();
        self.shapes.insert(
            key,
            Shape {
                corners,
                picture: one
                    .material()
                    .pbr_metallic_roughness()
                    .base_color_texture()
                    .map(|t| t.texture().source().index()),
                rough: one
                    .material()
                    .pbr_metallic_roughness()
                    .metallic_roughness_texture()
                    .map(|t| t.texture().source().index()),
                bumps: one
                    .material()
                    .normal_texture()
                    .map(|t| t.texture().source().index()),
                // Roblox takes the picture and forgets the number beside it: a road with 0 there is all metal in it. Without
                // bumps it forgets the picture too: hills that say the same are none, seen on 14 shapes. Leaves and grass, which one
                // sees through in places, are metal like the road: read off nine pictures of the farm and the road.
                metal: f32::from(
                    one.material().normal_texture().is_some()
                        || one.material().alpha_mode() != gltf::material::AlphaMode::Opaque,
                ),
                holed: one.material().alpha_mode() != gltf::material::AlphaMode::Opaque,
                look: one.material().name().unwrap_or("").into(),
                held: if held.is_empty() {
                    held
                } else {
                    order.iter().map(|&i| held[i]).collect()
                },
                bones,
            },
        );
    }
}

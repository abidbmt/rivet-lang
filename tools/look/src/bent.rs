//! What is another shape in each picture: skins as their bones stand now, and what flies.

use crate::scene::Skin;
use crate::shapes::{Corner, Held, Shape};
use bytemuck::{Pod, Zeroable};
use glam::{Mat4, Vec3};
use std::collections::HashMap;
use std::ops::Range;

/// Studs by which a triangle of a skin may be longer than it was made. A soldier far away has few of them, and one under the
/// arm grows by one stud when he raises his gun.
const TORN: f32 = 1.5;

/// A skin's shape with each corner once, and which three of them make each triangle: most belong to several triangles, and
/// bending each once takes a fifth of the time.
#[derive(Clone, Default)]
pub struct Fold {
    corners: Vec<Corner>,
    held: Vec<Held>,
    threes: Vec<u32>,
}

impl Fold {
    pub fn of(shape: &Shape) -> Fold {
        let mut fold = Fold::default();
        // All that makes two corners the same one.
        type All = ([u32; 12], [u16; 4], [u32; 4]);
        let mut known: HashMap<All, u32> = HashMap::new();
        for (corner, held) in shape.corners.iter().zip(&shape.held) {
            let all = (
                bytemuck::cast(*corner),
                held.by,
                held.share.map(f32::to_bits),
            );
            let n = *known.entry(all).or_insert_with(|| {
                fold.corners.push(*corner);
                fold.held.push(*held);
                fold.corners.len() as u32 - 1
            });
            fold.threes.push(n);
        }
        fold
    }
}

/// Skins that the graphics card bends (`bend.wgsl`).
pub struct OnCard {
    pipe: wgpu::ComputePipeline,
    /// The corners of all folds as they were made, and where each fold's lie: the first, how many, and its triangles among
    /// those that stay.
    pub made: Vec<u32>,
    pub known: HashMap<String, (u32, u32, Range<u32>)>,
}

#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct Bending {
    lies: Mat4,
    turned: Mat4,
    first: u32,
    count: u32,
    to: u32,
    bone: u32,
}

/// What the card shall bend for a picture.
#[derive(Default)]
pub struct Later {
    skins: Vec<Bending>,
    bones: Vec<Mat4>,
    /// How many corners they have together.
    pub count: u32,
}

impl OnCard {
    pub fn new(device: &wgpu::Device) -> OnCard {
        let shader = device.create_shader_module(wgpu::include_wgsl!("bend.wgsl"));
        let pipe = device.create_compute_pipeline(&wgpu::ComputePipelineDescriptor {
            label: None,
            layout: None,
            module: &shader,
            entry_point: None,
            compilation_options: Default::default(),
            cache: None,
        });
        OnCard {
            pipe,
            made: vec![],
            known: HashMap::new(),
        }
    }

    /// Keeps a fold, and its triangles among the `threes` that stay. They count from its own first corner.
    pub fn keep(&mut self, name: &str, fold: &Fold, threes: &mut Vec<u32>) {
        let first = (self.made.len() / 18) as u32;
        for (corner, held) in fold.corners.iter().zip(&fold.held) {
            self.made.extend(bytemuck::cast::<_, [u32; 12]>(*corner));
            let [a, b, c, d] = held.by.map(u32::from);
            self.made.extend([a | b << 16, c | d << 16]);
            self.made.extend(held.share.map(f32::to_bits));
        }
        let from = threes.len() as u32;
        threes.extend(&fold.threes);
        let count = fold.corners.len() as u32;
        let lies = (first, count, from..threes.len() as u32);
        self.known.insert(name.into(), lies);
    }

    /// Bends all of them into `bent`, whose first bytes are the first corner of the first one.
    pub fn bend(
        &self,
        device: &wgpu::Device,
        todo: &mut wgpu::CommandEncoder,
        made: &wgpu::Buffer,
        later: &Later,
        bent: wgpu::BufferBinding,
    ) {
        use wgpu::util::DeviceExt;
        if later.skins.is_empty() {
            return;
        }
        let buffer = |contents: &[u8], usage| {
            device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: None,
                contents,
                usage,
            })
        };
        let bones = buffer(
            bytemuck::cast_slice(&later.bones),
            wgpu::BufferUsages::STORAGE,
        );
        let mut pass = todo.begin_compute_pass(&Default::default());
        pass.set_pipeline(&self.pipe);
        for skin in &later.skins {
            let skin_b = buffer(bytemuck::bytes_of(skin), wgpu::BufferUsages::UNIFORM);
            let all = [
                skin_b.as_entire_binding(),
                made.as_entire_binding(),
                bones.as_entire_binding(),
                wgpu::BindingResource::Buffer(bent.clone()),
            ];
            let entries: Vec<_> = (0..)
                .zip(all)
                .map(|(binding, resource)| wgpu::BindGroupEntry { binding, resource })
                .collect();
            let bound = device.create_bind_group(&wgpu::BindGroupDescriptor {
                label: None,
                layout: &self.pipe.get_bind_group_layout(0),
                entries: &entries,
            });
            pass.set_bind_group(0, &bound, &[]);
            pass.dispatch_workgroups(skin.count.div_ceil(64), 1, 1);
        }
    }
}

impl Later {
    /// One more, whose first corner is `to`, counted from the picture's own first.
    pub fn add(&mut self, skin: &Skin, shape: &Shape, (first, count): (u32, u32), to: u32) {
        let placed = skin.part.placed.matrix();
        let bone = self.bones.len() as u32;
        self.bones.extend(bones(shape, skin));
        // A bone that nobody has, for a shape that names none.
        self.bones.push(Mat4::IDENTITY);
        self.skins.push(Bending {
            lies: placed * Mat4::from_scale(skin.part.size),
            turned: placed * Mat4::from_scale(skin.part.size.max(Vec3::splat(1e-6)).recip()),
            first,
            count,
            to,
            bone,
        });
        self.count += count;
    }
}

fn bones(shape: &Shape, skin: &Skin) -> impl Iterator<Item = Mat4> {
    let of = |bone| skin.bones.get(bone).copied().unwrap_or(Mat4::IDENTITY);
    shape.bones.iter().map(of)
}

/// All of a picture's own corners, and which three make each triangle. They lie behind those that stay (`Drawer::lies`).
#[derive(Default)]
pub struct Bent {
    pub corners: Vec<Corner>,
    pub threes: Vec<u32>,
    pub later: Later,
}

impl Bent {
    /// Triangles as they are, and where among the `threes` they lie.
    pub fn flat(&mut self, corners: Vec<Corner>) -> Range<u32> {
        let from = self.threes.len() as u32;
        let first = self.corners.len() as u32;
        self.threes.extend(first..first + corners.len() as u32);
        self.corners.extend(corners);
        from..self.threes.len() as u32
    }

    /// Each skin bent by its bones as they stand now: where among the `threes` it lies, and by how many studs it is pulled
    /// apart, if it is. All cores bend together.
    pub fn skins(&mut self, skins: &[(&Skin, &Shape, &Fold)]) -> Vec<(Range<u32>, Option<f32>)> {
        let mut lie = vec![];
        let begins = self.corners.len();
        let mut next = begins;
        for (_, _, fold) in skins {
            let from = self.threes.len() as u32;
            self.threes
                .extend(fold.threes.iter().map(|n| n + next as u32));
            lie.push(from..self.threes.len() as u32);
            next += fold.corners.len();
        }
        self.corners.resize(next, bytemuck::Zeroable::zeroed());
        let mut rest = &mut self.corners[begins..];
        let mut todo = vec![];
        for one in skins {
            let (own, after) = rest.split_at_mut(one.2.corners.len());
            todo.push((one, own));
            rest = after;
        }
        let cores = std::thread::available_parallelism().map_or(1, usize::from);
        let share = todo.len().div_ceil(cores).max(1);
        let torn: Vec<Option<f32>> = std::thread::scope(|all| {
            let hands: Vec<_> = todo
                .chunks_mut(share)
                .map(|some| {
                    all.spawn(move || {
                        let bend = some.iter_mut().map(|((skin, shape, fold), to)| {
                            bend(shape, fold, skin, to);
                            torn(fold, skin, to)
                        });
                        bend.collect::<Vec<_>>()
                    })
                })
                .collect();
            hands
                .into_iter()
                .flat_map(|hand| hand.join().expect("a skin can be bent"))
                .collect()
        });
        lie.into_iter().zip(torn).collect()
    }
}

/// Bends a skin around its bones: each corner goes with the bones that hold it, as much as each does.
fn bend(shape: &Shape, fold: &Fold, skin: &Skin, out: &mut [Corner]) {
    let lies = skin.part.placed.matrix() * Mat4::from_scale(skin.part.size);
    let turned = skin.part.placed.matrix();
    let bones: Vec<Mat4> = bones(shape, skin).collect();
    for ((c, held), out) in fold.corners.iter().zip(&fold.held).zip(out) {
        let at = lies.transform_point3(c.at.into());
        let up = turned.transform_vector3(Vec3::from(c.up) / skin.part.size.max(Vec3::splat(1e-6)));
        let (mut to, mut faces, mut sum) = (Vec3::ZERO, Vec3::ZERO, 0.);
        for (by, share) in held.by.iter().zip(held.share) {
            if share > 0.
                && let Some(bone) = bones.get(*by as usize)
            {
                to += bone.transform_point3(at) * share;
                faces += bone.transform_vector3(up) * share;
                sum += share;
            }
        }
        *out = Corner {
            at: (to / sum.max(1e-6)).into(),
            up: faces.normalize_or(Vec3::Y).into(),
            uv: c.uv,
            color: c.color,
        };
    }
}

/// How many studs a side of a triangle is too long, where a skin is pulled apart: cloth and skin give a little, and an arm
/// that reaches across the picture is a fault of the record or of ours.
fn torn(fold: &Fold, skin: &Skin, bent: &[Corner]) -> Option<f32> {
    let sides = |all: &[Corner], three: &[u32], wide: Vec3| {
        let at = |i: usize| Vec3::from(all[three[i % 3] as usize].at) * wide;
        [0, 1, 2].map(|i| at(i).distance(at(i + 1)))
    };
    let mut most = 0f32;
    for three in fold.threes.as_chunks::<3>().0 {
        let made = sides(&fold.corners, three, skin.part.size);
        for (is, was) in sides(bent, three, Vec3::ONE).into_iter().zip(made) {
            if is > 2. * was {
                most = most.max(is - was);
            }
        }
    }
    (most > TORN).then_some(most)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::{Part, Placed};

    #[test]
    fn a_skin_pulled_apart_is_told_of() {
        // One triangle a stud wide, whose third corner hangs on a bone of its own.
        let corners = [[0., 0., 0.], [1., 0., 0.], [0., 1., 0.]].map(|at| Corner {
            at,
            up: [0., 0., 1.],
            uv: [0.; 2],
            color: [1.; 4],
        });
        let held = [0, 0, 1].map(|bone| crate::shapes::Held {
            by: [bone, 0, 0, 0],
            share: [1., 0., 0., 0.],
        });
        let shape = Shape {
            corners: corners.to_vec(),
            picture: None,
            rough: None,
            bumps: None,
            metal: 0.,
            holed: false,
            look: String::new(),
            held: held.to_vec(),
            bones: vec!["still".into(), "arm".into()],
        };
        let far = |studs: f32| {
            let skin = Skin {
                name: "somebody".into(),
                part: Part {
                    placed: Placed {
                        at: Vec3::new(150., 5., 80.),
                        right: Vec3::X,
                        up: Vec3::Y,
                    },
                    size: Vec3::ONE,
                    color: Vec3::ONE,
                    clear: 0.,
                    shape: String::new(),
                    material: String::new(),
                    variant: String::new(),
                    wears: String::new(),
                    casts: true,
                    mirrors: 0.,
                    paint: None,
                    shown: None,
                },
                bones: std::sync::Arc::new(HashMap::from([(
                    "arm".to_string(),
                    Mat4::from_translation(Vec3::Y * studs),
                )])),
            };
            let mut bent = Bent::default();
            let fold = Fold::of(&shape);
            bent.skins(&[(&skin, &shape, &fold)])[0].1
        };
        assert_eq!(far(0.3), None, "cloth gives a little");
        assert_eq!(far(4.).map(f32::round), Some(4.));
    }
}

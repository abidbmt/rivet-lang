//! What is another shape in each picture: skins as their bones stand now, and what flies.

use crate::scene::Skin;
use crate::shapes::{Corner, Held, Shape};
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

/// All of a picture's own corners, and which three make each triangle. They lie behind those that stay (`Drawer::lies`).
#[derive(Default)]
pub struct Bent {
    pub corners: Vec<Corner>,
    pub threes: Vec<u32>,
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
    let bones: Vec<Mat4> = shape
        .bones
        .iter()
        .map(|b| skin.bones.get(b).copied().unwrap_or(Mat4::IDENTITY))
        .collect();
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
                bones: HashMap::from([(
                    "arm".to_string(),
                    Mat4::from_translation(Vec3::Y * studs),
                )]),
            };
            let mut bent = Bent::default();
            let fold = Fold::of(&shape);
            bent.skins(&[(&skin, &shape, &fold)])[0].1
        };
        assert_eq!(far(0.3), None, "cloth gives a little");
        assert_eq!(far(4.).map(f32::round), Some(4.));
    }
}

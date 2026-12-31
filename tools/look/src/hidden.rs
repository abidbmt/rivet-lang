//! What Roblox leaves out of a picture because something plain stands before it, for the count of what a picture costs
//! (`LOOK_COUNT`). Here everything in the view is drawn, which is right and only slower. The rule was read off 42 views in Studio
//! (`tools/weigh.py`): a plain block hides others from 0.3 % of the picture on, and a mesh of at most 1,400 triangles from a
//! fifth of it on. Whoever stands behind is left out when the whole rectangle round its box is covered.
use crate::scene::Part;
use crate::shapes::Shape;
use glam::{Mat4, Vec3, Vec4};

const BLOCK: f32 = 0.003;
const MESH: f32 = 0.2;
const SIMPLE: usize = 1400 * 3;
/// How finely the picture is looked at.
const FINE: (usize, usize) = (240, 135);
/// What reaches nearer than this to the eye, or behind it, is never left out.
const NEAR: f32 = 0.1;

/// How near a box comes and the rectangle round it, from 0 to 1. `None` if it reaches behind the eye.
struct Frame {
    near: f32,
    left: f32,
    right: f32,
    top: f32,
    low: f32,
}

fn to_view(view: &Mat4, part: &Part) -> Mat4 {
    *view * part.placed.matrix() * Mat4::from_scale(part.size)
}

fn frame(to: &Mat4) -> Option<Frame> {
    let mut of = Frame {
        near: f32::MAX,
        left: 1.,
        right: 0.,
        top: 1.,
        low: 0.,
    };
    for k in 0..8 {
        let side = |n: u32| if k >> n & 1 == 0 { -0.5 } else { 0.5 };
        let at = *to * Vec4::new(side(0), side(1), side(2), 1.);
        if at.w < NEAR {
            return None;
        }
        let (x, y) = (at.x / at.w / 2. + 0.5, 0.5 - at.y / at.w / 2.);
        of.near = of.near.min(at.w);
        (of.left, of.right) = (of.left.min(x), of.right.max(x));
        (of.top, of.low) = (of.top.min(y), of.low.max(y));
    }
    for edge in [&mut of.left, &mut of.right, &mut of.top, &mut of.low] {
        *edge = edge.clamp(0., 1.);
    }
    Some(of)
}

/// Whether a box is in the view, asked of each of its four sides by itself.
fn meets(sides: &[Vec4], part: &Part) -> bool {
    let ways = [part.placed.right, part.placed.up, part.placed.back()];
    sides.iter().all(|p| {
        let out = p.truncate();
        let half: f32 = (0..3)
            .map(|k| (out.dot(ways[k]) * part.size[k]).abs())
            .sum();
        out.dot(part.placed.at) + p.w > -half / 2.
    })
}

/// How far away the first thing is in each dot of a small picture.
struct Depth(Vec<f32>);

impl Depth {
    /// A triangle, whose corners are told as the view sees them.
    fn lay(&mut self, three: [Vec4; 3]) {
        // What reaches behind the eye is cut off there.
        let mut kept: Vec<Vec4> = vec![];
        for (k, a) in three.iter().enumerate() {
            let b = three[(k + 1) % 3];
            if a.w >= NEAR {
                kept.push(*a);
            }
            if (a.w < NEAR) != (b.w < NEAR) {
                kept.push(a.lerp(b, (NEAR - a.w) / (b.w - a.w)));
            }
        }
        let (across, down) = (FINE.0 as f32, FINE.1 as f32);
        let flat: Vec<Vec3> = kept
            .iter()
            .map(|c| {
                Vec3::new(
                    (c.x / c.w / 2. + 0.5) * across,
                    (0.5 - c.y / c.w / 2.) * down,
                    1. / c.w,
                )
            })
            .collect();
        for k in 2..flat.len() {
            self.fill([flat[0], flat[k - 1], flat[k]]);
        }
    }

    fn fill(&mut self, [a, b, c]: [Vec3; 3]) {
        let turn =
            |a: Vec3, b: Vec3, x: f32, y: f32| (b.x - a.x) * (y - a.y) - (b.y - a.y) * (x - a.x);
        let whole = turn(a, b, c.x, c.y);
        if whole.abs() < 1e-9 {
            return;
        }
        let span = |of: [f32; 3], most: usize| {
            let (least, last) = (of[0].min(of[1]).min(of[2]), of[0].max(of[1]).max(of[2]));
            (least.max(0.) as usize)..(last.ceil().clamp(0., most as f32) as usize)
        };
        for row in span([a.y, b.y, c.y], FINE.1) {
            for col in span([a.x, b.x, c.x], FINE.0) {
                let (x, y) = (col as f32 + 0.5, row as f32 + 0.5);
                let of = [turn(b, c, x, y), turn(c, a, x, y), turn(a, b, x, y)].map(|t| t / whole);
                if of.iter().all(|t| *t >= 0.) {
                    let far = 1. / (of[0] * a.z + of[1] * b.z + of[2] * c.z);
                    let dot = &mut self.0[row * FINE.0 + col];
                    *dot = dot.min(far);
                }
            }
        }
    }

    fn covers(&self, of: &Frame) -> bool {
        let (across, down) = (FINE.0 as f32, FINE.1 as f32);
        let cols = (of.left * across) as usize..(of.right * across).ceil() as usize;
        let mut rows = (of.top * down) as usize..(of.low * down).ceil() as usize;
        !cols.is_empty()
            && !rows.is_empty()
            && rows.all(|row| {
                self.0[row * FINE.0 + cols.start..row * FINE.0 + cols.end]
                    .iter()
                    .all(|far| *far < of.near)
            })
    }
}

/// How many corners Roblox doesn't draw, of all these parts: what lies outside the four `sides` of the view, and what is
/// hidden.
pub fn corners(view: &Mat4, sides: &[Vec4], parts: &[(&Part, &str, &Shape)]) -> u64 {
    let mut out = 0;
    let mut depth = Depth(vec![f32::INFINITY; FINE.0 * FINE.1]);
    let mut frames = vec![];
    for (part, name, shape) in parts {
        if !meets(sides, part) {
            out += shape.corners.len() as u64;
            continue;
        }
        let to = to_view(view, part);
        let frame = frame(&to);
        let large = frame
            .as_ref()
            .map_or(1., |f| (f.right - f.left) * (f.low - f.top));
        let from = if *name == "Block" { BLOCK } else { MESH };
        if part.clear <= 0.02 && !shape.holed && shape.corners.len() <= SIMPLE && large >= from {
            for three in shape.corners.as_chunks::<3>().0 {
                depth.lay(three.map(|c| to * Vec3::from(c.at).extend(1.)));
            }
        }
        frames.push((frame, shape.corners.len() as u64));
    }
    out + frames
        .iter()
        .filter(|(f, _)| f.as_ref().is_some_and(|f| depth.covers(f)))
        .map(|(_, n)| n)
        .sum::<u64>()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::scene::Placed;

    fn part(at: Vec3, size: f32) -> Part {
        Part {
            placed: Placed {
                at,
                right: Vec3::X,
                up: Vec3::Y,
            },
            size: Vec3::splat(size),
            color: Vec3::ONE,
            clear: 0.,
            shape: "Block".into(),
            material: "Plastic".into(),
            variant: String::new(),
            wears: String::new(),
            casts: true,
            mirrors: 0.,
            paint: None,
            shown: None,
        }
    }

    #[test]
    fn what_stands_behind_a_wall_is_left_out() {
        let shapes = crate::shapes::simple();
        let block = &shapes["Block"];
        let all = block.corners.len() as u64;
        // The eye stands at nought and looks along -Z, 90 degrees high.
        let view = Mat4::perspective_rh(1.5, 16. / 9., 0.1, 1000.);
        let sides = [
            Vec4::new(9., 0., -16., 0.),
            Vec4::new(-9., 0., -16., 0.),
            Vec4::new(0., 1., -1., 0.),
            Vec4::new(0., -1., -1., 0.),
        ];
        let out = |parts: &[Part], name: &str| {
            let asked: Vec<_> = parts.iter().map(|p| (p, name, block)).collect();
            corners(&view, &sides, &asked)
        };
        let wall = part(Vec3::new(0., 0., -20.), 10.);
        let behind = part(Vec3::new(1., 1., -60.), 5.);
        assert_eq!(out(&[wall.clone(), behind.clone()], "Block"), all);
        assert_eq!(
            out(&[behind.clone(), wall.clone()], "Block"),
            all,
            "whoever comes first in the list"
        );
        // Beside it, and looking out from behind it.
        assert_eq!(
            out(&[wall.clone(), part(Vec3::new(40., 0., -60.), 5.)], "Block"),
            0
        );
        assert_eq!(
            out(&[wall.clone(), part(Vec3::new(18., 0., -60.), 5.)], "Block"),
            0
        );
        // Outside the picture, and behind the eye.
        assert_eq!(
            out(
                &[wall.clone(), part(Vec3::new(200., 0., -60.), 5.)],
                "Block"
            ),
            all
        );
        assert_eq!(
            out(&[wall.clone(), part(Vec3::new(0., 0., 60.), 5.)], "Block"),
            all
        );
        // Glass hides nothing, nor does a shape of its own that fills less than a fifth of the picture.
        assert_eq!(
            out(
                &[
                    Part {
                        clear: 0.5,
                        ..wall.clone()
                    },
                    behind.clone()
                ],
                "Block"
            ),
            0
        );
        assert_eq!(out(&[wall, behind], "House"), 0);
    }
}

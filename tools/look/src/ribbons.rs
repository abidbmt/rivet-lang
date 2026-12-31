//! Beams and trails: a strip with a picture on it, laid as Roblox's pages say.

use crate::flies::{along, keys};
use crate::scene::{Placed, id_in, linear, numbers, placed, three};
use crate::shapes::Corner;
use glam::Vec3;

/// Where a strip is cut across: its two edges, how far along its picture that is, and how far along its life.
struct Cut {
    edges: [Vec3; 2],
    studs: f32,
    life: f32,
    /// Nothing between this one and the one before.
    begins: bool,
}

#[derive(Clone)]
enum Way {
    Beam {
        ends: [Placed; 2],
        wide: [f32; 2],
        bends: [f32; 2],
        pieces: usize,
    },
    /// Its edges, how old each is, the newest last, and how wide by age.
    Trail(Vec<([Vec3; 2], f32, bool)>, Vec<(f32, f32)>),
}

#[derive(Clone)]
pub struct Ribbon {
    way: Way,
    colors: Vec<(f32, Vec3)>,
    clear: Vec<(f32, f32)>,
    pub picture: String,
    faces: bool,
    pub glows: f32,
    pub lit: f32,
    pub bright: f32,
    /// How often its picture is on it, or how many studs one is long.
    wraps: bool,
    long: f32,
    moved: f32,
    front: f32,
}

/// From how far away on a beam has a tenth of its `Segments`, between whose ends all it says of itself is laid evenly. Read off the
/// sun's road on the F-16's sea, 9,900 studs away, whose 60 are 6. The road's wires have all of theirs up to 540 studs. Where
/// between the two it changes is a guess, taken from the light, which changes there for whole things.
const FEWER: f32 = 1024.;

impl Ribbon {
    /// Of a line of the record, whose first word says which of the two it is.
    pub fn read(f: &[&str]) -> Option<Ribbon> {
        let beam = f[0] == "L";
        let how = f.get(if beam { 4 } else { 2 }..)?;
        let [colors, clear, picture, set, ..] = how else {
            return None;
        };
        let one = |v: &[f32]| v[0];
        let [faces, glows, lit, bright, wraps, long, moved, front] = numbers(set)[..] else {
            return None;
        };
        let way = if beam {
            let [a, b, c, d, pieces] = numbers(f[3])[..] else {
                return None;
            };
            Way::Beam {
                ends: [placed(f[1]), placed(f[2])],
                wide: [a, b],
                bends: [c, d],
                pieces: pieces.clamp(1., 1000.) as usize,
            }
        } else {
            let points = f[1].split(',').map(numbers).filter(|n| n.len() == 8);
            let points = points.map(|n| ([three(&n), three(&n[3..])], n[6], n[7] > 0.));
            Way::Trail(points.collect(), keys(how.get(4)?, one))
        };
        Some(Ribbon {
            way,
            colors: keys(colors, three),
            clear: keys(clear, one),
            // One without a picture shows its color alone.
            picture: Some(id_in(picture))
                .filter(|id| !id.is_empty())
                .unwrap_or("plain".into()),
            faces: faces > 0.,
            glows,
            lit,
            bright,
            wraps: wraps > 0.,
            long: long.max(0.1),
            moved,
            front,
        })
    }

    fn cuts(&self, eye: Vec3) -> Vec<Cut> {
        let mut cuts: Vec<Cut> = vec![];
        let mut studs = 0.;
        // Across the way it goes, as the eye sees it.
        let across = |at: Vec3, way: Vec3, usual: Vec3| (eye - at).cross(way).normalize_or(usual);
        match &self.way {
            Way::Beam {
                ends: [a, b],
                wide,
                bends,
                pieces,
            } => {
                let p = [
                    a.at,
                    a.at + a.right * bends[0],
                    b.at - b.right * bends[1],
                    b.at,
                ];
                let straight = (b.at - a.at).normalize_or(Vec3::X);
                let mut before = a.at;
                let on = (eye - a.at).dot(straight).clamp(0., a.at.distance(b.at));
                let pieces = if eye.distance(a.at + straight * on) > FEWER {
                    pieces.div_ceil(10)
                } else {
                    *pieces
                };
                for k in 0..=pieces {
                    let t = k as f32 / pieces as f32;
                    let s = 1. - t;
                    // One that isn't bent is laid evenly, which the curve wouldn't do: read off the same sea.
                    let at = if bends[0] == 0. && bends[1] == 0. {
                        a.at.lerp(b.at, t)
                    } else {
                        p[0] * s * s * s
                            + p[1] * 3. * s * s * t
                            + p[2] * 3. * s * t * t
                            + p[3] * t * t * t
                    };
                    let way =
                        (p[1] - p[0]) * s * s + (p[2] - p[1]) * 2. * s * t + (p[3] - p[2]) * t * t;
                    let up = a.up.lerp(b.up, t).normalize_or(a.up);
                    let side = if self.faces {
                        across(at, way.normalize_or(straight), up)
                    } else {
                        up
                    };
                    let half = side * (wide[0] + (wide[1] - wide[0]) * t) / 2.;
                    studs += at.distance(before);
                    before = at;
                    cuts.push(Cut {
                        edges: [at + half, at - half],
                        studs,
                        life: t,
                        begins: k == 0,
                    });
                }
            }
            Way::Trail(points, scale) => {
                let middle = |n: usize| (points[n].0[0] + points[n].0[1]) / 2.;
                // From the newest, where its picture begins too.
                for n in (0..points.len()).rev() {
                    let ([a, b], age, begins) = points[n];
                    let at = middle(n);
                    let new = n + 1 == points.len() || points[n + 1].2;
                    if !new {
                        studs += at.distance(middle(n + 1));
                    }
                    let wide = along(scale, age, |a, b, t| a + (b - a) * t).unwrap_or(1.);
                    let mut half = (a - b) / 2. * wide;
                    if self.faces {
                        let next = if n > 0 && !begins { middle(n - 1) } else { at };
                        let last = if new { at } else { middle(n + 1) };
                        let usual = half.normalize_or(Vec3::Y);
                        half =
                            across(at, (next - last).normalize_or(Vec3::X), usual) * half.length();
                    }
                    cuts.push(Cut {
                        edges: [at + half, at - half],
                        studs,
                        life: age,
                        begins: new,
                    });
                }
            }
        }
        cuts
    }

    /// Two triangles for each piece of it, and how far from the eye its middle is.
    pub fn corners(&self, eye: &Placed) -> (f32, Vec<Corner>) {
        let cuts = self.cuts(eye.at);
        let whole = cuts.last().map_or(0., |c| c.studs).max(1e-3);
        let middle: Vec3 = cuts.iter().map(|c| c.edges[0] + c.edges[1]).sum();
        let far = eye.at.distance(middle / (2 * cuts.len().max(1)) as f32);
        let row: Vec<[Corner; 2]> = cuts
            .iter()
            .map(|cut| {
                let on = if self.wraps {
                    cut.studs / self.long
                } else {
                    cut.studs / whole * self.long
                };
                let color = along(&self.colors, cut.life, |a, b, t| a.lerp(b, t));
                let c = linear(color.unwrap_or(Vec3::ONE));
                let clear = along(&self.clear, cut.life, |a, b, t| a + (b - a) * t);
                let shows = 1. - clear.unwrap_or(0.5).clamp(0., 1.);
                let to_eye = eye.at - (cut.edges[0] + cut.edges[1]) / 2.;
                let away = to_eye.length().max(0.01);
                [0, 1].map(|side| Corner {
                    at: (cut.edges[side] + to_eye / away * self.front.min(away * 0.95)).into(),
                    up: (to_eye / away).into(),
                    // A picture stands on the ribbon: its columns lie side by side across it. Seen in the app on the
                    // sun's road over the sea, whose strips are soft to their sides.
                    uv: [side as f32, on - self.moved],
                    color: [c.x, c.y, c.z, shows],
                })
            })
            .collect();
        let mut out = vec![];
        for n in 1..row.len() {
            if cuts[n].begins {
                continue;
            }
            let ([a, b], [c, d]) = (row[n - 1], row[n]);
            if a.color[3].max(c.color[3]) > 0.002 {
                out.extend([a, b, c, b, d, c]);
            }
        }
        (far, out)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const EYE: Placed = Placed {
        at: Vec3::new(5., 0., 10.),
        right: Vec3::X,
        up: Vec3::Y,
    };

    /// From (0, 0, 0) to (10, 0, 0), as wide as 2 and then 4.
    fn beam(how: &str) -> Ribbon {
        let ends = ["0 0 0 1 0 0 0 1 0", "10 0 0 1 0 0 0 1 0"];
        let f = [
            "L",
            ends[0],
            ends[1],
            "2 4 0 0 10",
            "0 1 1 1,1 0 0 0",
            "0 0,1 1",
            "rbxassetid://7",
            how,
        ];
        Ribbon::read(&f).expect("all eight are there")
    }

    #[test]
    fn a_beam_goes_from_one_end_to_the_other() {
        let one = beam("0 0 0 1 0 2 0 0");
        assert_eq!(one.picture, "7");
        let (far, corners) = one.corners(&EYE);
        assert_eq!(corners.len(), 60);
        assert_eq!(far, 10.);
        let first = corners[0];
        assert_eq!((first.at, first.uv), ([0., 1., 0.], [0., 0.]));
        // The last piece ends as wide as 4, with its picture twice on it, black and all clear.
        let last = corners[58];
        assert!((Vec3::from(last.at) - Vec3::new(10., -2., 0.)).length() < 1e-4);
        assert!((last.uv[1] - 2.).abs() < 1e-4);
        assert_eq!(last.color, [0., 0., 0., 0.]);
    }

    #[test]
    fn a_wrapped_picture_is_so_many_studs_long() {
        let (_, corners) = beam("0 0 0 1 1 4 0.5 0").corners(&EYE);
        assert!((corners[58].uv[1] - 2.).abs() < 1e-4);
    }

    #[test]
    fn one_that_faces_the_eye_turns_to_it() {
        let above = Placed {
            at: Vec3::new(5., 30., 0.),
            ..EYE
        };
        let (_, corners) = beam("1 0 0 1 0 1 0 0").corners(&above);
        assert!(corners.iter().all(|c| c.at[1].abs() < 1e-4));
        assert!((corners[0].at[2].abs() - 1.).abs() < 1e-3);
    }

    #[test]
    fn a_trail_that_was_cut_has_a_gap() {
        let points = "0 1 0 0 -1 0 1 0,1 1 0 1 -1 0 0.6 0,5 1 0 5 -1 0 0.4 1,6 1 0 6 -1 0 0 0";
        let f = [
            "l",
            points,
            "0 1 1 1,1 1 1 1",
            "0 0,1 0",
            "",
            "0 0 0 1 0 1 0 0",
            "0 1,1 3",
        ];
        let (_, corners) = Ribbon::read(&f).expect("all are there").corners(&EYE);
        assert_eq!(corners.len(), 12);
        assert!(corners.iter().all(|c| c.at[0] <= 1. || c.at[0] >= 5.));
        // Three times as wide at the end of its life.
        assert_eq!(corners.iter().map(|c| c.at[1]).fold(0., f32::max), 3.);
    }
}

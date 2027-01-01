//! What flies: the particles of an emitter, moved as Roblox's pages say. Which way each one goes is luck there and here, so
//! a cloud is as wide, as thick and as fast as Roblox's, and none of its particles lies where one of Roblox's does.

use crate::scene::{Placed, id_in, linear, numbers, placed, three};
use crate::shapes::Corner;
use glam::{Quat, Vec3};
use image::{Rgba, RgbaImage};
use std::sync::Arc;

/// How an emitter is set, from a line of the record. Two numbers are the least and the most.
pub struct Emitter {
    colors: Vec<(f32, Vec3)>,
    sizes: Vec<(f32, [f32; 2])>,
    clear: Vec<(f32, [f32; 2])>,
    squash: Vec<(f32, [f32; 2])>,
    lives: [f32; 2],
    speed: [f32; 2],
    turned: [f32; 2],
    turns: [f32; 2],
    spread: [f32; 2],
    falls: Vec3,
    slows: f32,
    /// How much of it is added to what is behind it, how much the place's light counts, and how bright it is without that.
    pub glows: f32,
    pub lit: f32,
    pub bright: f32,
    front: f32,
    stands: String,
    way: String,
    pub picture: String,
}

/// So many particles that left within `long` seconds of their own time, from a point or out of a box.
#[derive(Clone)]
pub struct Flight {
    pub emitter: Arc<Emitter>,
    pub id: String,
    count: u32,
    long: f32,
    /// How fast their time runs (`TimeScale`), and how much of it had gone by since the last one left, at the second `at`.
    pace: f32,
    gone: f32,
    at: f32,
    from: Placed,
    size: Vec3,
    seed: u64,
}

fn two(words: &str) -> [f32; 2] {
    match numbers(words)[..] {
        [a, b, ..] => [a, b],
        _ => [0., 0.],
    }
}

pub fn keys<T>(words: &str, value: impl Fn(&[f32]) -> T) -> Vec<(f32, T)> {
    let key = |one: &str| numbers(one).split_first().map(|(at, v)| (*at, value(v)));
    words.split(',').filter_map(key).collect()
}

/// Between the two keys around `at`, of which the first is at 0 and the last at 1.
pub fn along<T: Copy>(keys: &[(f32, T)], at: f32, mix: impl Fn(T, T, f32) -> T) -> Option<T> {
    let next = keys.iter().position(|k| k.0 >= at).unwrap_or(keys.len());
    let (a, b) = (
        keys.get(next.max(1) - 1)?,
        keys.get(next.min(keys.len() - 1))?,
    );
    let long = b.0 - a.0;
    Some(mix(
        a.1,
        b.1,
        if long > 0. {
            ((at - a.0) / long).clamp(0., 1.)
        } else {
            1.
        },
    ))
}

/// A value and how far it may be off, the same way for all of a particle's life.
fn curve(keys: &[(f32, [f32; 2])], at: f32, off: f32) -> f32 {
    let mix = |a: [f32; 2], b: [f32; 2], t: f32| [0, 1].map(|k| a[k] + (b[k] - a[k]) * t);
    along(keys, at, mix).map_or(0., |[value, wide]| value + wide * off)
}

/// Luck that is the same each time a record is drawn: numbers from 0 to 1.
struct Luck(u64);

impl Luck {
    fn next(&mut self) -> f32 {
        self.0 = self.0.wrapping_add(0x9e37_79b9_7f4a_7c15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58_476d_1ce4_e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d0_49bb_1331_11eb);
        ((z ^ (z >> 31)) >> 40) as f32 / (1u64 << 24) as f32
    }

    fn within(&mut self, [least, most]: [f32; 2]) -> f32 {
        least + (most - least) * self.next()
    }

    fn off(&mut self, most: f32) -> f32 {
        self.within([-most, most])
    }
}

impl Emitter {
    pub fn read(words: &str) -> Option<Emitter> {
        let f: Vec<&str> = words.split(';').collect();
        if f.len() < 15 {
            return None;
        }
        let pair = |v: &[f32]| [v[0], v.get(1).copied().unwrap_or(0.)];
        let more = numbers(f[10]);
        let picture = f[14];
        Some(Emitter {
            colors: keys(f[0], three),
            sizes: keys(f[1], pair),
            clear: keys(f[2], pair),
            squash: keys(f[3], pair),
            lives: two(f[4]),
            speed: two(f[5]),
            turned: two(f[6]),
            turns: two(f[7]),
            spread: two(f[8]),
            falls: three(&numbers(f[9])),
            slows: more[0],
            glows: more[1],
            lit: more[2],
            bright: more[3],
            front: more[4],
            stands: f[11].into(),
            way: f[12].into(),
            // One of Roblox's own has a name and no number.
            picture: if picture.contains("rbxasset:") {
                let name = picture.rsplit('/').next().unwrap_or("");
                name.split('.').next().unwrap_or("").into()
            } else {
                id_in(picture)
            },
        })
    }
}

impl Flight {
    pub fn read(f: &[&str], emitter: Arc<Emitter>, pace: f32, seed: u64) -> Flight {
        let [long, till] = two(f[3]);
        Flight {
            emitter,
            id: f[1].into(),
            count: f[2].parse::<f32>().unwrap_or(0.) as u32,
            long: long * pace,
            pace,
            gone: 0.,
            at: till,
            from: placed(f[4]),
            size: three(&numbers(f[5])),
            seed,
        }
    }

    /// Their own time since the last one left.
    fn since(&self, now: f32) -> f32 {
        self.gone + (now - self.at) * self.pace
    }

    /// From now on their time runs so fast.
    pub fn runs(&mut self, now: f32, pace: f32) {
        self.gone = self.since(now);
        self.at = now;
        self.pace = pace;
    }

    pub fn over(&self, now: f32) -> bool {
        self.since(now) > self.emitter.lives[1]
    }

    /// Two triangles for each particle that lives now, those farthest from the eye first, and how far their middle is.
    pub fn corners(&self, now: f32, eye: &Placed) -> (f32, Vec<Corner>) {
        let mut all: Vec<(f32, [Corner; 6])> = (0..self.count)
            .filter_map(|n| self.one(&mut Luck(self.seed << 20 | n as u64), now, eye))
            .collect();
        all.sort_by(|a, b| b.0.total_cmp(&a.0));
        let far = all.iter().map(|one| one.0).sum::<f32>() / all.len().max(1) as f32;
        (far, all.into_iter().flat_map(|one| one.1).collect())
    }

    fn one(&self, luck: &mut Luck, now: f32, eye: &Placed) -> Option<(f32, [Corner; 6])> {
        let e = &*self.emitter;
        let age = self.since(now) + self.long * luck.next();
        let lives = luck.within(e.lives);
        if age < 0. || age >= lives {
            return None;
        }
        let from = self.from;
        let (right, up, back) = (from.right, from.up, from.back());
        let (way, a, b) = match e.way.as_str() {
            "Bottom" => (-up, right, back),
            "Front" => (-back, right, up),
            "Back" => (back, right, up),
            "Right" => (right, up, back),
            "Left" => (-right, up, back),
            _ => (up, right, back),
        };
        let bend = Quat::from_axis_angle(a, luck.off(e.spread[0]).to_radians())
            * Quat::from_axis_angle(b, luck.off(e.spread[1]).to_radians());
        let goes = bend * way * luck.within(e.speed);
        let half = self.size / 2.;
        let begins =
            from.at + right * luck.off(half.x) + up * luck.off(half.y) + back * luck.off(half.z);

        // What slows it takes half of its speed in 1 / `slows` seconds, again and again.
        let k = e.slows * std::f32::consts::LN_2;
        let (at, flies) = if k > 1e-4 {
            let gone = 1. - (-k * age).exp();
            (
                begins + goes * gone / k + e.falls * (age - gone / k) / k,
                goes * (1. - gone) + e.falls * gone / k,
            )
        } else {
            (
                begins + goes * age + e.falls * age * age / 2.,
                goes + e.falls * age,
            )
        };

        let t = age / lives;
        let off = [0; 3].map(|_| luck.off(1.));
        let size = curve(&e.sizes, t, off[0]).max(0.);
        let shows = 1. - curve(&e.clear, t, off[1]).clamp(0., 1.);
        // Read off card 58: a `Squash` of 0.5 makes it 1.5 times as high and as narrow, 1 twice, and -1 the other way round.
        let squash = curve(&e.squash, t, off[2]);
        let long = (1. + squash.abs()).powf(squash.signum());
        let angle = (luck.within(e.turned) + luck.within(e.turns) * age).to_radians();
        if size <= 0. || shows <= 0.002 {
            return None;
        }
        let color = along(&e.colors, t, |a, b, t| a.lerp(b, t)).unwrap_or(Vec3::ONE);

        let to_eye = eye.at - at;
        let deep = to_eye.dot(eye.back());
        let far = to_eye.length().max(0.01);
        let to_eye = to_eye / far;
        let (x, y) = match e.stands.as_str() {
            "VelocityParallel" => {
                let x = flies.normalize_or(eye.right);
                (x, to_eye.cross(x).normalize_or(eye.up))
            }
            "VelocityPerpendicular" => {
                let x = flies.cross(Vec3::Y).normalize_or(Vec3::X);
                (x, x.cross(flies).normalize_or(Vec3::Z))
            }
            "FacingCameraWorldUp" => (Vec3::Y.cross(to_eye).normalize_or(eye.right), Vec3::Y),
            _ => (eye.right, eye.up),
        };
        let (sin, cos) = angle.sin_cos();
        // Roblox draws it twice as wide and as high as its `Size`: known cards 58 to 60, where marks stand a `Size` apart.
        // One that is drawn in front of where it is looks as large as before.
        let near = (1. - e.front / far).max(0.05);
        let (x, y) = (
            (x * cos + y * sin) * size / long * near,
            (y * cos - x * sin) * size * long * near,
        );
        let at = at + to_eye * e.front.min(far * 0.95);
        let c = linear(color);
        let corner = |u: f32, v: f32| Corner {
            at: (at + x * u + y * v).into(),
            // As long as it is large: it fades out so far before a wall.
            up: (to_eye * size).into(),
            uv: [(u + 1.) / 2., (1. - v) / 2.],
            color: [c.x, c.y, c.z, shows],
        };
        let [p, q, r, s] = [(-1., -1.), (1., -1.), (1., 1.), (-1., 1.)].map(|(u, v)| corner(u, v));
        Some((deep, [p, q, r, p, r, s]))
    }
}

/// The picture of what flies: the game's own, if there is one. Smoke stands in for what isn't here, but not for a flame: that
/// was a white ball on each torch.
pub fn picture(name: &str, read: Option<RgbaImage>) -> Option<RgbaImage> {
    let smoke = || own("smoke_main").filter(|_| name != "fire_main");
    read.or_else(|| own(name)).or_else(smoke)
}

/// Our own picture for one that every Roblox has: those aren't free. Smoke is a soft cloud, sparkles a small star.
pub fn own(name: &str) -> Option<RgbaImage> {
    const LONG: u32 = 256;
    let grid = |x: i32, y: i32, seed: u64| {
        let at = (x as u64 & 0xffff) << 16 | (y as u64 & 0xffff);
        Luck(seed << 32 ^ at.wrapping_mul(0x2545_f491_4f6c_dd1d)).next()
    };
    let cloud = |x: f32, y: f32| {
        let (mut sum, mut share, mut scale) = (0., 0.5, 4.);
        for seed in 1..=5 {
            let (px, py) = (x * scale, y * scale);
            let (ix, iy) = (px.floor(), py.floor());
            let soft = |v: f32| v * v * (3. - 2. * v);
            let (fx, fy) = (soft(px - ix), soft(py - iy));
            let g = |dx, dy| grid(ix as i32 + dx, iy as i32 + dy, seed);
            let (a, b) = (
                g(0, 0) + (g(1, 0) - g(0, 0)) * fx,
                g(0, 1) + (g(1, 1) - g(0, 1)) * fx,
            );
            sum += (a + (b - a) * fy) * share;
            share /= 2.;
            scale *= 2.;
        }
        sum
    };
    let shows: Box<dyn Fn(f32, f32) -> (f32, f32)> = match name {
        "smoke_main" => Box::new(move |x, y| {
            let far = (x * x + y * y).sqrt();
            let thick = cloud(x + 1., y + 1.);
            let edge = (1. - far + (thick - 0.5) * 0.9).clamp(0., 1.);
            (
                0.8 + thick * 0.2,
                edge * edge * (3. - 2. * edge) * (1. - far).clamp(0., 0.25) * 2.16,
            )
        }),
        "sparkles_main" => Box::new(|x, y| {
            let far = (x * x + y * y).sqrt();
            let rays =
                (1. - x.abs()) * (-y.abs() * 11.).exp() + (1. - y.abs()) * (-x.abs() * 11.).exp();
            (
                1.,
                (rays + (-far * far * 13.).exp()) * (1. - far).clamp(0., 1.),
            )
        }),
        "plain" => Box::new(|_, _| (1., 1.)),
        _ => return None,
    };
    Some(RgbaImage::from_fn(LONG, LONG, |x, y| {
        let at = |v: u32| (v as f32 + 0.5) / LONG as f32 * 2. - 1.;
        let (light, thick) = shows(at(x), at(y));
        let [light, thick] = [light, thick].map(|v| (v.clamp(0., 1.) * 255.) as u8);
        Rgba([light, light, light, thick])
    }))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ours_hide_as_much_as_roblox_s() {
        for (name, much) in [("smoke_main", 0.13), ("sparkles_main", 0.094)] {
            let own = own(name).expect("we have one");
            let mean =
                own.pixels().map(|p| p.0[3] as f32 / 255.).sum::<f32>() / own.pixels().len() as f32;
            assert!((mean - much).abs() < 0.01, "{name}: {mean}");
        }
    }

    const EYE: Placed = Placed {
        at: Vec3::new(0., 0., 10.),
        right: Vec3::X,
        up: Vec3::Y,
    };

    /// So many of a size of 2 that live two seconds, whatever else is said of them.
    fn puffs(speed: &str, falls_and_slows: [&str; 2], count: &str) -> Flight {
        let [falls, slows] = falls_and_slows;
        let how = format!(
            "0 1 1 1,1 1 1 1;0 2 0,1 2 0;0 0 0,1 0 0;0 0 0,1 0 0;2 2;{speed};0 0;0 0;0 0;{falls};{slows} 0 0 1 0;FacingCamera;Top;;rbxasset://textures/particles/smoke_main.dds"
        );
        let emitter = Arc::new(Emitter::read(&how).expect("all fifteen are there"));
        assert_eq!(emitter.picture, "smoke_main");
        Flight::read(
            &["f", "1", count, "0 1", "0 0 0 1 0 0 0 1 0", "0 0 0"],
            emitter,
            1.,
            1,
        )
    }

    fn middle(corners: &[Corner]) -> Vec3 {
        corners.iter().map(|c| Vec3::from(c.at)).sum::<Vec3>() / corners.len() as f32
    }

    #[test]
    fn one_that_stands_still_is_twice_as_large_as_it_says_until_its_life_is_over() {
        let puff = puffs("0 0", ["0 0 0", "0"], "1");
        let (far, corners) = puff.corners(2., &EYE);
        assert!((far - 10.).abs() < 1e-3);
        assert_eq!(corners.len(), 6);
        let wide = |k: usize| {
            let all = corners.iter().map(|c| c.at[k]);
            all.clone().fold(f32::MIN, f32::max) - all.fold(f32::MAX, f32::min)
        };
        assert!((wide(0) - 4.).abs() < 1e-3 && (wide(1) - 4.).abs() < 1e-3);
        assert!(puff.corners(0.9, &EYE).1.is_empty(), "not before it left");
        assert!(puff.corners(3.1, &EYE).1.is_empty());
        assert!(puff.over(3.1) && !puff.over(2.9));
    }

    #[test]
    fn it_flies_falls_and_is_slowed() {
        let at = |falls, slows| {
            let flight = puffs("8 8", [falls, slows], "1");
            middle(&flight.corners(2., &EYE).1).y
        };
        // It left at second 1 with 8 studs a second.
        assert!((at("0 0 0", "0") - 8.).abs() < 1e-3);
        assert!((at("0 -10 0", "0") - 3.).abs() < 1e-3);
        // With a drag of 1 it has half its speed after a second.
        let slowed = 8. * 0.5 / std::f32::consts::LN_2;
        assert!((at("0 0 0", "1") - slowed).abs() < 1e-3);
    }

    #[test]
    fn it_flies_as_slowly_as_its_time_runs() {
        let mut puff = puffs("8 8", ["0 0 0", "0"], "1");
        let high = |puff: &Flight, now| middle(&puff.corners(now, &EYE).1).y;
        puff.runs(1.5, 0.1);
        assert!((high(&puff, 1.5) - 4.).abs() < 1e-3);
        assert!((high(&puff, 6.5) - 8.).abs() < 1e-3);
        // Of its two seconds one and a half were left, and they take fifteen.
        assert!(!puff.over(16.4) && puff.over(16.6));
        puff.runs(6.5, 1.);
        assert!((high(&puff, 7.) - 12.).abs() < 1e-3);
    }

    #[test]
    fn the_same_record_gives_the_same_cloud_and_no_two_go_the_same_way() {
        let cloud = || puffs("2 9", ["0 0 0", "0"], "20").corners(1.5, &EYE).1;
        let (one, other) = (cloud(), cloud());
        assert_eq!(one.len(), 120);
        assert!(one.iter().zip(&other).all(|(a, b)| a.at == b.at));
        let first = middle(&one[..6]);
        assert!((first - middle(&one[6..12])).length() > 0.01);
    }
}

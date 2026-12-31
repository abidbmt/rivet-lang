//! Paints a sky as the six pictures of a cube, by what air and clouds do with the light of a sun. Nothing in it is a photo or
//! another sky's picture, so it is ours, and it looks the same on Roblox and in our own drawer.
//!
//! `cargo run --release --example sky -- <folder> <sun x> <sun y> <sun z> [cloud 0..1] [seed] [wide] [veil 0..1] [rays along a dot]`
//!
//! The sun is `Lighting:GetSunDirection()`. It isn't in the picture, only its glow: Roblox draws its own over it.

use glam::{Vec2, Vec3, vec2, vec3};
use std::f32::consts::PI;

const EARTH: f32 = 6_360_000.;
const AIR: f32 = 60_000.;
const RAYLEIGH: Vec3 = vec3(5.8e-6, 13.5e-6, 33.1e-6);
const OZONE: Vec3 = vec3(0.65e-6, 1.88e-6, 0.085e-6);
const DUST: f32 = 6.0e-6;
const LOW: f32 = 1100.;
const HIGH: f32 = 2100.;
const THICK: f32 = 0.045;
const N: usize = 128;

fn hash(x: i32, y: i32, z: i32, seed: u32) -> u32 {
    let mut h = seed ^ 0x9e37_79b9;
    for v in [x as u32, y as u32, z as u32] {
        h = (h ^ v).wrapping_mul(0x85eb_ca6b);
        h ^= h >> 13;
        h = h.wrapping_mul(0xc2b2_ae35);
        h ^= h >> 16;
    }
    h
}
fn part(h: u32) -> f32 {
    (h & 0xff_ffff) as f32 / 16_777_216.
}
fn eased(t: f32) -> f32 {
    let t = t.clamp(0., 1.);
    t * t * (3. - 2. * t)
}
fn mapped(v: f32, from: f32, to: f32) -> f32 {
    ((v - from) / (to - from)).clamp(0., 1.)
}

/// Slopes at the corners of a grid that repeats after `round` cells: soft lumps, about -0.7 to 0.7.
fn lumps(p: Vec3, round: i32, seed: u32) -> f32 {
    let c = p.floor();
    let f = p - c;
    let e = f * f * f * (f * (f * 6. - 15.) + 10.);
    let mut sum = 0.;
    for k in 0..8 {
        let o = [k & 1, k >> 1 & 1, k >> 2];
        let [x, y, z] =
            [c.x as i32 + o[0], c.y as i32 + o[1], c.z as i32 + o[2]].map(|v| v.rem_euclid(round));
        let h = hash(x, y, z, seed);
        let up = part(h) * 2. - 1.;
        let turn = part(h.rotate_left(13)) * 2. * PI;
        let flat = (1. - up * up).sqrt();
        let slope = vec3(flat * turn.cos(), up, flat * turn.sin());
        let o = vec3(o[0] as f32, o[1] as f32, o[2] as f32);
        let w = (Vec3::ONE - o) + e * (o * 2. - 1.);
        sum += w.x * w.y * w.z * slope.dot(f - o);
    }
    sum
}

/// Round heads, as a cloud has: 1 in the middle of a cell, 0 at its rim.
fn heads(p: Vec3, round: i32, seed: u32) -> f32 {
    let c = p.floor();
    let mut near = 9f32;
    for x in -1..2 {
        for y in -1..2 {
            for z in -1..2 {
                let at = c + vec3(x as f32, y as f32, z as f32);
                let [a, b, d] = [at.x, at.y, at.z].map(|v| (v as i32).rem_euclid(round));
                let h = hash(a, b, d, seed);
                let spot = vec3(part(h), part(h.rotate_left(11)), part(h.rotate_left(21)));
                near = near.min((at + spot - p).length_squared());
            }
        }
    }
    1. - near.sqrt().min(1.)
}

/// A block of numbers that repeats on all sides, read in between.
struct Block(Vec<f32>);
impl Block {
    fn new(of: impl Fn(Vec3) -> f32 + Sync) -> Self {
        let mut all = vec![0f32; N * N * N];
        std::thread::scope(|s| {
            for (z, slab) in all.chunks_mut(N * N * N.div_ceil(4)).enumerate() {
                let of = &of;
                s.spawn(move || {
                    for (i, v) in slab.iter_mut().enumerate() {
                        let k = i + z * N * N * N.div_ceil(4);
                        *v =
                            of(vec3((k % N) as f32, (k / N % N) as f32, (k / N / N) as f32)
                                / N as f32);
                    }
                });
            }
        });
        Self(all)
    }
    fn at(&self, p: Vec3) -> f32 {
        let p = (p - p.floor()) * N as f32;
        let c = p.floor();
        let f = p - c;
        let [x, y, z] = [c.x, c.y, c.z].map(|v| v as usize % N);
        let [a, b, d] = [(x + 1) % N, (y + 1) % N * N, (z + 1) % N * N * N];
        let [y, z] = [y * N, z * N * N];
        let g = |i: usize| self.0[i];
        let row = |y: usize, z: usize| g(x + y + z) + (g(a + y + z) - g(x + y + z)) * f.x;
        let near = row(y, z) + (row(b, z) - row(y, z)) * f.y;
        let far = row(y, d) + (row(b, d) - row(y, d)) * f.y;
        near + (far - near) * f.z
    }
}

struct Sky {
    sun: Vec3,
    cloud: f32,
    veil: f32,
    seed: f32,
    shape: Block,
    rim: Block,
    soft: Block,
    /// What the whole sky sends down on average, and the sun's light where the clouds are.
    around: Vec3,
    lit: Vec3,
}

/// How far to a shell so high over the ground, for somebody on it.
fn to_shell(way: Vec3, high: f32) -> f32 {
    let b = EARTH * way.y;
    -b + (b * b + 2. * EARTH * high + high * high).sqrt()
}
fn height(at: Vec3) -> f32 {
    (at + Vec3::Y * EARTH).length() - EARTH
}
/// What air of such a height takes away, for each metre: by blue air, dust and ozone.
fn air(h: f32) -> (Vec3, f32, Vec3) {
    let h = h.max(0.);
    let ozone = (1. - (h - 25_000.).abs() / 15_000.).max(0.);
    (
        RAYLEIGH * (-h / 8000.).exp(),
        DUST * (-h / 1200.).exp(),
        OZONE * ozone,
    )
}
fn left(deep: Vec3) -> Vec3 {
    (-deep).exp()
}
/// How much of the sun's light reaches a place.
fn sun_at(at: Vec3, sun: Vec3) -> Vec3 {
    let up = at + Vec3::Y * EARTH;
    let b = up.dot(sun);
    let inside = b * b - up.length_squared() + (EARTH + AIR).powi(2);
    let far = -b + inside.max(0.).sqrt();
    // The ground hides it.
    if b < 0. && b * b - up.length_squared() + (EARTH - 200.).powi(2) > 0. {
        return Vec3::ZERO;
    }
    let mut deep = Vec3::ZERO;
    for k in 0..12 {
        let a = (k as f32 / 12.).powi(2);
        let b = ((k + 1) as f32 / 12.).powi(2);
        let (r, m, o) = air(height(at + sun * far * (a + b) * 0.5));
        deep += (r + Vec3::splat(m * 1.1) + o) * far * (b - a);
    }
    left(deep)
}
fn forward(cos: f32, g: f32) -> f32 {
    (1. - g * g) / (4. * PI * (1. + g * g - 2. * g * cos).powf(1.5))
}

impl Sky {
    fn new(sun: Vec3, cloud: f32, seed: u32, veil: f32) -> Self {
        let shape = Block::new(|p| {
            let round = heads(p * 4., 4, seed) * 0.6
                + heads(p * 9., 9, seed + 1) * 0.28
                + heads(p * 18., 18, seed + 2) * 0.12;
            let mut soft = 0.;
            for k in 0..4 {
                let n = 4 << k;
                soft += lumps(p * n as f32, n, seed + 5 + k) * 0.5f32.powi(k as i32);
            }
            // Lumps that swell by round heads.
            mapped((soft * 0.9 + 0.5).clamp(0., 1.), round - 1., 1.) * 0.55 + round * 0.45
        });
        let rim = Block::new(|p| {
            heads(p * 6., 6, seed + 11) * 0.55
                + heads(p * 13., 13, seed + 12) * 0.3
                + heads(p * 27., 27, seed + 13) * 0.15
        });
        let soft = Block::new(|p| {
            (0..5)
                .map(|k| lumps(p * (4 << k) as f32, 4 << k, seed + 21 + k) * 0.55f32.powi(k as i32))
                .sum::<f32>()
                * 0.8
                + 0.5
        });
        let mut new = Self {
            sun,
            cloud,
            veil,
            seed: part(hash(1, 2, 3, seed)),
            shape,
            rim,
            soft,
            around: Vec3::ZERO,
            lit: Vec3::ZERO,
        };
        new.lit = sun_at(Vec3::Y * 1700., sun);
        // The light that air has scattered once lights the air again, and the ground throws a fifth back.
        let (mut sum, mut all) = (Vec3::ZERO, 0.);
        for k in 0..64 {
            let up = (k as f32 + 0.5) / 64.;
            let turn = k as f32 * 2.399_963;
            let flat = (1. - up * up).sqrt();
            let way = vec3(flat * turn.cos(), up, flat * turn.sin());
            // Not the glow round the sun and over the horizon: that goes past, forward.
            let counts = up.sqrt() * (1.2 - way.dot(sun));
            sum += new.air(way, 1e9).0 * counts;
            all += counts;
        }
        let sum = sum / all;
        let ground = (new.lit * sun.y / PI + sum) * 0.2;
        new.around = (sum + ground) * 0.5 * 1.5;
        new
    }

    /// The light of the air on a way so long, and how much gets through it.
    fn air(&self, way: Vec3, long: f32) -> (Vec3, Vec3) {
        let mut far = to_shell(way, AIR).min(long);
        if way.y < 0. {
            let b = EARTH * way.y;
            let hit = b * b - 2. * EARTH * 2.;
            if hit > 0. {
                far = far.min(-b - hit.sqrt());
            }
        }
        let cos = way.dot(self.sun);
        let blue = 3. / (16. * PI) * (1. + cos * cos);
        let dust = forward(cos, 0.76) * 0.82 + forward(cos, 0.94) * 0.08 + forward(cos, -0.1) * 0.1;
        let (mut deep, mut light) = (Vec3::ZERO, Vec3::ZERO);
        const STEPS: usize = 24;
        for k in 0..STEPS {
            let a = (k as f32 / STEPS as f32).powi(2);
            let b = ((k + 1) as f32 / STEPS as f32).powi(2);
            let at = way * far * (a + b) * 0.5 + Vec3::Y * 2.;
            let step = far * (b - a);
            let (r, m, o) = air(height(at));
            let here = (r + Vec3::splat(m * 1.1) + o) * step;
            let sun = sun_at(at, self.sun);
            light += left(deep + here * 0.5)
                * step
                * (sun * (r * blue + Vec3::splat(m * dust)) + self.around * (r + Vec3::splat(m)));
            deep += here;
        }
        (light, left(deep))
    }

    /// How high a heap stands over a place, seen from above: 0 to 1. They stand in loose groups, with blue between.
    fn grows(&self, at: Vec2) -> f32 {
        let p = vec3(at.x, 0., at.y);
        let group = self.soft.at(p / 52_000. + vec3(self.seed, 0.31, 0.7));
        let heap = self.soft.at(p / 8000. + vec3(0.4, self.seed, 0.1));
        let head = self.shape.at(p / 5200. + vec3(0.9, self.seed, 0.6));
        let many = 0.70 - 0.3 * self.cloud;
        ((group * 0.35 + heap * 0.4 + head * 0.35 - many) / 0.26).clamp(0., 1.)
    }

    /// How thick the cloud is at a place, 0 to 1. `fine` adds the rim's small heads.
    fn thick(&self, at: Vec3, fine: bool) -> f32 {
        // The underside lies level, at the height where the air's water turns to drops, and hangs in shallow lumps.
        let h = (height(at) - LOW) / (HIGH - LOW);
        if !(0. ..=1.).contains(&h) {
            return 0.;
        }
        let h = h - 0.05
            * self
                .soft
                .at(vec3(at.x, 0., at.z) / 2600. + Vec3::splat(self.seed))
            * (1. - h);
        // Its heads bulge out over its foot.
        let bulge = vec2(
            self.soft.at(at / 2400. + Vec3::splat(0.2)),
            self.soft.at(at / 2400. + Vec3::splat(0.6)),
        ) - 0.5;
        let grows = self.grows(vec2(at.x, at.z) + bulge * 900. * eased(h * 4.));
        if grows <= 0. {
            return 0.;
        }
        let top = grows.powf(0.6);
        let body = self.shape.at(at / 1900. + vec3(0., self.seed, 0.));
        let mut d = mapped(top - h * 1.05 - (1. - body) * 0.42 + 0.1, 0., 0.45) * eased(h / 0.045);
        if fine && d > 0. {
            // Turned by soft air, so that no head sits on another like a ball.
            let bent = at
                + (vec3(
                    self.soft.at(at / 900.),
                    self.soft.at(at / 900. + Vec3::splat(0.33)),
                    self.soft.at(at / 900. + Vec3::splat(0.71)),
                ) - 0.5)
                    * 130.;
            let rim = self.rim.at(bent / 560.) * 0.5
                + self.rim.at(bent / 190. + Vec3::splat(0.37)) * 0.3
                + self.rim.at(at / 61. + Vec3::splat(0.11)) * 0.2;
            d = mapped(d, (1. - rim) * 0.72, 1.);
        }
        // What is hardly there would be crumbs beside the cloud.
        (mapped(d, 0.03, 1.) * 2.6).min(1.)
    }

    /// The light of the clouds on a way, and how much of what is behind them gets through.
    fn clouds(&self, way: Vec3, dither: f32) -> (Vec3, f32) {
        let (from, to) = (to_shell(way, LOW), to_shell(way, HIGH).min(70_000.));
        if way.y < 0. || from > 60_000. {
            return (Vec3::ZERO, 1.);
        }
        let cos = way.dot(self.sun);
        let (mut light, mut through) = (Vec3::ZERO, 1f32);
        let (mut far, mut weight) = (0., 0.);
        let small = (from * 0.005).clamp(9., 90.);
        let mut t = from + small * dither;
        let mut blank = 9;
        while t < to && through > 0.01 {
            let at = way * t;
            let d = self.thick(at, true);
            if d <= 0. {
                blank += 1;
                t += if blank > 5 { small * 2.5 } else { small };
                continue;
            }
            if blank > 5 {
                // A step back: the rim may lie in what the wide step went over.
                blank = 0;
                t -= small * 1.5;
                continue;
            }
            blank = 0;
            let mut deep = 0.;
            let mut s = 0.;
            for k in 0..7 {
                let step = 22. * 1.75f32.powi(k);
                deep += self.thick(at + self.sun * (s + step * 0.5), k < 3) * step * THICK;
                s += step;
            }
            // Light that is thrown about many times comes deeper, and from everywhere alike.
            let mut sun = 0.;
            for k in 0..5 {
                let less = 0.55f32.powi(k);
                let phase = forward(cos, 0.8 * less) * 0.6 + forward(cos, -0.25 * less) * 0.4;
                sun += 0.5f32.powi(k) * phase * (-deep * 0.45f32.powi(k)).exp();
            }
            let h = mapped(height(at), LOW, HIGH);
            let edge = 1. - (-d * 5.).exp() * 0.5;
            let sky =
                self.around * (0.55 + 0.9 * h) + self.lit * self.sun.y.max(0.) * 0.03 * (1. - h);
            let glow = self.lit * sun * edge * 2.5 + sky * 1.45;
            let gone = 1. - (-d * THICK * small).exp();
            light += through * gone * glow;
            far += through * gone * t;
            weight += through * gone;
            through *= 1. - gone;
            t += small;
        }
        if weight <= 0. {
            return (Vec3::ZERO, 1.);
        }
        let (air, clear) = self.air(way, far / weight);
        // What lies far off fades into the air before it, and is gone at the horizon.
        let shows = 1. - eased((far / weight - 24_000.) / 34_000.);
        (
            (light * clear + air * weight) * shows,
            1. - (1. - through) * shows,
        )
    }

    /// The thin ice clouds far above, combed by the wind.
    fn combed(&self, way: Vec3) -> (Vec3, f32) {
        if way.y < 0.02 || self.veil <= 0. {
            return (Vec3::ZERO, 1.);
        }
        let far = to_shell(way, 9000.);
        let at = way * far;
        let (c, s) = (0.83, 0.56);
        let along = vec3(at.x * c + at.z * s, 0., at.z * c - at.x * s);
        let bend = self.soft.at(along / 60_000. + vec3(0.2, 0.6, self.seed)) - 0.5;
        let along = along + vec3(0., 0., bend * 900.);
        let wide = self
            .soft
            .at(along / vec3(70_000., 1., 42_000.) + vec3(self.seed, 0.8, 0.));
        let hair = self
            .soft
            .at(along / vec3(60_000., 1., 9000.) + vec3(0., 0.45, 0.))
            * 0.45
            + self
                .soft
                .at(along / vec3(17_000., 1., 2300.) + vec3(0., 0.15, 0.))
                * 0.2
            + self
                .soft
                .at(along / vec3(21_000., 1., 13_000.) + vec3(0.7, 0.25, 0.))
                * 0.27
            + self
                .rim
                .at(along / vec3(5200., 1., 900.) + vec3(0.3, 0.55, 0.))
                * 0.08;
        let much = eased((wide - 0.42) / 0.32)
            * eased((hair - 0.34) / 0.6)
            * 0.75
            * self.veil
            * mapped(way.y, 0.02, 0.2);
        let cos = way.dot(self.sun);
        let light = sun_at(Vec3::Y * 9000., self.sun) * (forward(cos, 0.55) * 0.7 + 0.055) * 1.5
            + self.around;
        let (air, clear) = self.air(way, far);
        ((light * clear + air) * much, 1. - much)
    }

    fn color(&self, way: Vec3, dither: f32) -> Vec3 {
        // Below the horizon lies land in its haze. Hardly anybody sees it, but it lights things from below.
        let land = (self.lit * self.sun.y / PI + self.around) * vec3(0.16, 0.17, 0.12);
        if way.y < -0.23 {
            return land;
        }
        let level = vec3(way.x, way.y.max(0.0), way.z).normalize();
        let (mut light, _) = self.air(level, 1e9);
        let (high, clear) = self.combed(level);
        light = light * clear + high;
        if way.y > -0.05 {
            let (near, clear) = self.clouds(level, dither);
            light = light * clear + near;
        }
        light.lerp(land, eased((-way.y - 0.01) / 0.22))
    }
}

/// A direction for a dot of a side, as `skies.rs` lays them: Rt, Lf, Up, Dn, Bk, Ft.
fn way(side: usize, u: f32, v: f32) -> Vec3 {
    let (u, v) = match side {
        2 => (-v, u),
        3 => (v, -u),
        _ => (u, v),
    };
    let c = match side {
        0 => vec3(1., -v, -u),
        1 => vec3(-1., -v, u),
        2 => vec3(u, 1., v),
        3 => vec3(u, -1., -v),
        4 => vec3(u, -v, 1.),
        _ => vec3(-u, -v, -1.),
    };
    vec3(-c.x, c.y, c.z).normalize()
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let number = |k: usize, or: f32| args.get(k).map_or(or, |a| a.parse().expect("a number"));
    let out = args.first().expect("a folder");
    let sun = vec3(number(1, 0.), number(2, 1.), number(3, 0.)).normalize();
    let wide = number(6, 1024.) as usize;
    let rays = number(8, 1.) as u32;
    let sky = Sky::new(sun, number(4, 0.4), number(5, 1.) as u32, number(7, 0.6));
    std::fs::create_dir_all(out).expect("the folder");

    // As bright as the sky of a camera that is set for the land: the mean of what is up there lies in the middle.
    let bright = 0.36 / sky.around.dot(vec3(0.3, 0.5, 0.2)) / 1.0;
    for (side, name) in ["rt", "lf", "up", "dn", "bk", "ft"].iter().enumerate() {
        let mut dots = vec![0u8; wide * wide * 3];
        let next = std::sync::atomic::AtomicUsize::new(0);
        let rows: Vec<_> = dots
            .chunks_mut(wide * 3)
            .map(std::sync::Mutex::new)
            .collect();
        std::thread::scope(|s| {
            for _ in 0..4 {
                s.spawn(|| {
                    loop {
                        let y = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                        let Some(row) = rows.get(y) else { break };
                        let mut row = row.lock().expect("one for each row");
                        for x in 0..wide {
                            let h = hash(x as i32, y as i32, side as i32, 77);
                            let mut mean = Vec3::ZERO;
                            for ray in 0..rays * rays {
                                let at = |k: usize, part: u32| {
                                    ((k as f32 + (part as f32 + 0.5) / rays as f32) / wide as f32)
                                        * 2.
                                        - 1.
                                };
                                let dither = (part(h) + ray as f32 * 0.618).fract();
                                let light = sky
                                    .color(way(side, at(x, ray % rays), at(y, ray / rays)), dither)
                                    * bright;
                                mean += Vec3::ONE - (-light).exp();
                            }
                            // Roblox squares what a picture holds, so its root is written.
                            let shown = (mean / (rays * rays) as f32).powf(0.5) * 255.
                                + part(h.rotate_left(9));
                            for (k, v) in shown.to_array().into_iter().enumerate() {
                                row[x * 3 + k] = v.clamp(0., 255.) as u8;
                            }
                        }
                    }
                });
            }
        });
        drop(rows);
        image::RgbImage::from_raw(wide as u32, wide as u32, dots)
            .expect("as many dots")
            .save(format!("{out}/{name}.png"))
            .expect("a picture");
    }
}

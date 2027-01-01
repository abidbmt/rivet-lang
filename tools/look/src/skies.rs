//! Two skies that a place has without pictures of its own, and the light that a sky throws on things.
//!
//! Roblox's pictures aren't free, so nothing of them is here: only what color lies in which direction, read off six pictures
//! of each sky in Studio (cards 74 to 85). The template's sky has no clouds and is the same all around, so a color for each
//! height makes it within 2 of 255. The one with clouds is drawn without them, as a smear: 1.7 % off on average.

use crate::flies;
use crate::scene::{linear, wide};
use glam::{Vec3, Vec4};
use image::RgbaImage;
use std::collections::HashMap;

/// The sky of Roblox's template, by how far up one looks: the sine of it, so 0 is level and 1 straight up.
/// Read off 7 million dots of the F-16's sky, from -0.1 to 0.6. Above and below that fewer dots were read, off other pictures.
const CLEAR: [(f32, [f32; 3]); 41] = [
    (-1.00, [81.7, 81.7, 81.7]),
    (-0.95, [81.7, 81.7, 81.7]),
    (-0.90, [82.7, 82.7, 82.7]),
    (-0.85, [83.7, 83.7, 83.7]),
    (-0.80, [85.7, 85.7, 85.7]),
    (-0.75, [87.7, 87.7, 87.7]),
    (-0.70, [90.7, 90.7, 90.7]),
    (-0.65, [93.7, 94.7, 94.7]),
    (-0.60, [98.7, 98.7, 98.7]),
    (-0.55, [103.7, 104.7, 104.7]),
    (-0.50, [114.7, 115.7, 115.7]),
    (-0.45, [130.7, 131.7, 131.7]),
    (-0.40, [148.7, 150.7, 150.7]),
    (-0.35, [167.6, 170.6, 169.6]),
    (-0.30, [188.5, 191.4, 190.4]),
    (-0.25, [206.3, 210.3, 207.3]),
    (-0.20, [222.2, 226.2, 224.2]),
    (-0.15, [234.1, 239.1, 237.1]),
    (-0.10, [232.0, 242.5, 243.5]),
    (-0.05, [207.0, 233.4, 244.6]),
    (0.00, [179.9, 222.1, 242.7]),
    (0.05, [159.7, 212.4, 241.3]),
    (0.10, [144.4, 203.6, 243.1]),
    (0.15, [130.4, 194.5, 244.6]),
    (0.20, [117.5, 185.2, 241.4]),
    (0.25, [105.8, 175.1, 242.1]),
    (0.30, [95.5, 164.1, 240.1]),
    (0.35, [84.8, 152.7, 238.0]),
    (0.40, [74.9, 140.0, 234.9]),
    (0.45, [65.9, 129.4, 232.3]),
    (0.50, [56.9, 119.9, 226.3]),
    (0.55, [49.7, 112.1, 219.6]),
    (0.60, [41.6, 105.0, 211.8]),
    (0.65, [35.8, 98.7, 204.3]),
    (0.70, [32.8, 94.7, 197.4]),
    (0.75, [30.8, 90.7, 189.5]),
    (0.80, [28.8, 85.7, 179.5]),
    (0.85, [27.8, 80.7, 167.6]),
    (0.90, [25.9, 75.7, 158.6]),
    (0.95, [23.9, 71.7, 150.7]),
    (1.00, [22.9, 66.7, 139.7]),
];

/// The sky that a place has which names none, by how far up, and round from the north (-Z) over the east (+X).
const CLOUDY: [(f32, [[u8; 3]; 8]); 14] = [
    (
        -1.00,
        [
            [93, 159, 211],
            [93, 157, 209],
            [92, 155, 207],
            [92, 154, 206],
            [92, 155, 207],
            [92, 157, 209],
            [93, 159, 211],
            [93, 160, 212],
        ],
    ),
    (
        -0.80,
        [
            [123, 187, 229],
            [95, 163, 218],
            [101, 164, 215],
            [91, 161, 218],
            [89, 155, 211],
            [103, 168, 220],
            [124, 190, 230],
            [95, 170, 220],
        ],
    ),
    (
        -0.60,
        [
            [106, 185, 233],
            [111, 180, 228],
            [100, 177, 231],
            [125, 195, 237],
            [99, 174, 228],
            [110, 182, 229],
            [121, 193, 232],
            [121, 188, 226],
        ],
    ),
    (
        -0.40,
        [
            [112, 197, 243],
            [114, 193, 239],
            [113, 198, 245],
            [150, 218, 250],
            [142, 204, 240],
            [106, 189, 238],
            [133, 206, 239],
            [119, 198, 238],
        ],
    ),
    (
        -0.25,
        [
            [128, 211, 247],
            [125, 207, 246],
            [156, 218, 246],
            [190, 227, 243],
            [125, 212, 252],
            [132, 209, 246],
            [118, 207, 245],
            [127, 212, 246],
        ],
    ),
    (
        -0.10,
        [
            [155, 216, 235],
            [167, 213, 233],
            [172, 234, 253],
            [195, 228, 239],
            [182, 223, 238],
            [166, 226, 246],
            [146, 213, 235],
            [138, 217, 240],
        ],
    ),
    (
        0.00,
        [
            [156, 205, 219],
            [153, 200, 220],
            [173, 216, 236],
            [175, 219, 238],
            [167, 214, 234],
            [184, 217, 230],
            [161, 208, 221],
            [159, 207, 221],
        ],
    ),
    (
        0.05,
        [
            [139, 190, 205],
            [137, 187, 207],
            [159, 205, 226],
            [161, 207, 227],
            [152, 203, 224],
            [165, 205, 220],
            [140, 194, 208],
            [141, 195, 207],
        ],
    ),
    (
        0.12,
        [
            [132, 196, 217],
            [143, 193, 214],
            [141, 215, 246],
            [163, 208, 226],
            [156, 200, 220],
            [140, 206, 231],
            [124, 193, 217],
            [114, 195, 223],
        ],
    ),
    (
        0.25,
        [
            [110, 192, 231],
            [109, 189, 231],
            [139, 200, 231],
            [171, 209, 227],
            [107, 194, 240],
            [113, 191, 231],
            [99, 187, 228],
            [108, 194, 231],
        ],
    ),
    (
        0.40,
        [
            [97, 177, 227],
            [96, 171, 222],
            [96, 179, 232],
            [121, 197, 238],
            [120, 185, 225],
            [91, 168, 222],
            [113, 185, 224],
            [100, 177, 222],
        ],
    ),
    (
        0.60,
        [
            [91, 161, 214],
            [102, 160, 208],
            [87, 155, 212],
            [128, 186, 222],
            [88, 151, 207],
            [97, 161, 209],
            [102, 170, 212],
            [105, 167, 206],
        ],
    ),
    (
        0.80,
        [
            [105, 165, 209],
            [87, 141, 195],
            [96, 145, 194],
            [82, 137, 195],
            [86, 134, 190],
            [96, 148, 199],
            [106, 168, 210],
            [88, 150, 197],
        ],
    ),
    (
        1.00,
        [
            [88, 138, 189],
            [88, 137, 187],
            [87, 135, 185],
            [87, 134, 185],
            [87, 135, 186],
            [87, 137, 188],
            [87, 138, 189],
            [88, 139, 190],
        ],
    ),
];

/// Six sides for a place that names no pictures of a sky, or whose pictures aren't here.
pub fn without_pictures(named: &HashMap<String, String>) -> Vec<RgbaImage> {
    // Their files are called `sky512_bk.tex` and so on, of which `id_in` leaves the number.
    let cloudy = named.is_empty() || named.values().any(|id| id == "512");
    (0..6)
        .map(|side| {
            RgbaImage::from_fn(128, 128, |x, y| {
                let way = middle_of(side, x, y, 128).normalize();
                let c = if cloudy { smeared(way) } else { clear(way) };
                image::Rgba([c.x as u8, c.y as u8, c.z as u8, 255])
            })
        })
        .collect()
}

/// Whether a place shows the sky that every new place has, which is drawn here as it is.
pub fn of_the_template(named: &HashMap<String, String>) -> bool {
    named.values().any(|id| id == "6444884337")
}

/// Six pictures as they lie on the sky's sides. Roblox turns the picture over your head by a quarter. That the one under your
/// feet is turned back is a guess.
pub fn turned(mut sides: Vec<RgbaImage>) -> Vec<RgbaImage> {
    sides[2] = image::imageops::rotate270(&sides[2]);
    sides[3] = image::imageops::rotate90(&sides[3]);
    sides
}

fn mix(a: Vec3, b: Vec3, t: f32) -> Vec3 {
    a.lerp(b, t)
}

fn color(c: [u8; 3]) -> Vec3 {
    Vec3::from(c.map(f32::from))
}

fn clear(way: Vec3) -> Vec3 {
    let list = CLEAR.map(|(high, c)| (high, Vec3::from(c)));
    flies::along(&list, way.y, mix).unwrap_or_default() + 0.5
}

fn smeared(way: Vec3) -> Vec3 {
    let round = way.x.atan2(-way.z).rem_euclid(std::f32::consts::TAU) / std::f32::consts::TAU * 8.;
    let at = round as usize % 8;
    let list = CLOUDY.map(|(high, row)| {
        let (a, b) = (color(row[at]), color(row[(at + 1) % 8]));
        (high, a.lerp(b, round.fract()))
    });
    flies::along(&list, way.y, mix).unwrap_or_default() + 0.5
}

/// Where a dot of a side lies: `u` from its left edge to its right one and `v` from its upper one to its lower one, -1 to 1.
fn way_in(side: usize, u: f32, v: f32) -> Vec3 {
    match side {
        0 => Vec3::new(-1., -v, -u),
        1 => Vec3::new(1., -v, u),
        2 => Vec3::new(-u, 1., v),
        3 => Vec3::new(-u, -1., -v),
        4 => Vec3::new(-u, -v, 1.),
        _ => Vec3::new(u, -v, -1.),
    }
}

/// How many dots a side of the sky has as the air shows it, and how many smaller ones there are of it.
pub const AIRED: u32 = 64;
pub const WASHED: u32 = AIRED.ilog2() + 1;

/// What the air before a thing looks like, in each direction: the sky, and then the sky more and more washed out. Each step
/// is twice as wide as the one before, and the first is about 1.3 degrees wide; `air_light` says which one is seen. Of each
/// step all six sides follow each other.
/// `sides` are what `of_sky` made, and `seen` lays the haze before a color of theirs: it is told in which direction that lies, its light
/// and the light of all that lies to that side.
pub fn aired(sides: &[Vec<RgbaImage>], seen: impl Fn(Vec3, Vec3, Vec3) -> Vec3) -> Vec<Vec<Vec3>> {
    let light = |p: &image::Rgba<u8>| {
        let c = Vec3::from([0, 1, 2].map(|k| p[k] as f32 / 255.));
        c * c
    };
    let of = |long: u32| {
        let step = long.ilog2() as usize;
        sides.iter().map(move |s| &s[s.len() - 1 - step])
    };
    let whole: Vec<Vec3> = of(1).map(|p| light(p.get_pixel(0, 0))).collect();
    let mut steps: Vec<Vec<Vec3>> = vec![
        of(AIRED)
            .enumerate()
            .flat_map(|(side, p)| {
                p.enumerate_pixels()
                    .map(move |(x, y, dot)| (side, x, y, dot))
            })
            .map(|(side, x, y, dot)| {
                let way = middle_of(side, x, y, AIRED).normalize();
                seen(way, light(dot), between(&whole, way))
            })
            .collect(),
    ];
    for m in 1..=2 {
        let long = (AIRED >> m) as usize;
        let before = &steps[m - 1];
        let next = (0..6 * long * long).map(|i| {
            let (side, y, x) = (i / long / long, i / long % long, i % long);
            let at = (side * 2 * long + 2 * y) * 2 * long + 2 * x;
            let four = [at, at + 1, at + 2 * long, at + 2 * long + 1];
            four.iter().map(|k| before[*k]).sum::<Vec3>() / 4.
        });
        let next = next.collect();
        steps.push(next);
    }
    let from: Vec<(Vec3, Vec3, f32)> = ways(AIRED >> 2)
        .zip(&steps[2])
        .map(|(way, c)| (way.normalize(), *c, way.length().powi(-3)))
        .collect();
    for m in 2..WASHED {
        let wide = (1.3 * 2_f32.powi(m as i32)).to_radians();
        let washed = ways(AIRED >> m).map(|way| {
            let way = way.normalize();
            let (mut sum, mut all) = (Vec3::ZERO, 0.);
            for (one, c, covers) in &from {
                let counts = covers * ((way.dot(*one) - 1.) / (wide * wide)).exp();
                sum += *c * counts;
                all += counts;
            }
            sum / all
        });
        let washed = washed.collect();
        steps.truncate(m as usize);
        steps.push(washed);
    }
    steps
}

/// Where each dot of six sides lies, one side after the other.
fn ways(long: u32) -> impl Iterator<Item = Vec3> {
    (0..6 * long * long).map(move |i| {
        let side = i / long / long;
        middle_of(side as usize, i % long, i / long % long, long)
    })
}

fn middle_of(side: usize, x: u32, y: u32, long: u32) -> Vec3 {
    let on = |k: u32| (k as f32 + 0.5) / long as f32 * 2. - 1.;
    way_in(side, on(x), on(y))
}

/// One color a side, mixed as the graphics card does it: beside an edge half of it is the neighbor's.
fn between(whole: &[Vec3], way: Vec3) -> Vec3 {
    // The sides stand in the order of `way_in`.
    let of = |axis: usize| {
        whole[match (axis, way[axis] > 0.) {
            (0, up) => usize::from(up),
            (1, up) => 3 - usize::from(up),
            (_, up) => 5 - usize::from(up),
        }]
    };
    let a = way.abs();
    let own = a.max_position();
    let [j, k] = [(own + 1) % 3, (own + 2) % 3];
    let [p, q] = [j, k].map(|i| a[i] / a[own] / 2.);
    of(own) * (1. - p) * (1. - q)
        + of(j) * p * (1. - q)
        + of(k) * q * (1. - p)
        + (of(own) + of(j) + of(k)) / 3. * p * q
}

/// How much light a sky throws on a side, by the way it looks: nine numbers a color, of which `sky_on` makes the light.
/// How much each of the three kinds counts was measured on a white ball: nearly 1, 2/3 and 1/4, as the books have it.
pub fn light_around(sides: &[RgbaImage]) -> [Vec4; 9] {
    const LONG: u32 = 32;
    const COUNTS: [f32; 3] = [1.03, 0.677, 0.205];
    let mut out = [Vec3::ZERO; 9];
    for (side, picture) in sides.iter().enumerate() {
        let small =
            image::imageops::resize(picture, LONG, LONG, image::imageops::FilterType::Triangle);
        for (x, y, dot) in small.enumerate_pixels() {
            let (u, v) = (
                (x as f32 + 0.5) / LONG as f32 * 2. - 1.,
                (y as f32 + 0.5) / LONG as f32 * 2. - 1.,
            );
            let way = way_in(side, u, v);
            let covers = way.length().powi(-3) * (2. / LONG as f32).powi(2);
            let n = way.normalize();
            let light = linear(Vec3::from([0, 1, 2].map(|k| dot[k] as f32 / 255.))) * covers;
            for (k, share) in shares_of(n).iter().enumerate() {
                out[k] += light * *share;
            }
        }
    }
    // Each is weighed twice: here for how much of it there is, there for how much of it a side gets.
    let weighs = [
        0.282095,
        0.488603,
        0.488603,
        0.488603,
        1.092548,
        1.092548,
        0.315392,
        1.092548,
        0.546274_f32,
    ];
    std::array::from_fn(|k| {
        let kind = [0, 1, 1, 1, 2, 2, 2, 2, 2][k];
        wide(out[k] * weighs[k] * weighs[k] * COUNTS[kind], 0.)
    })
}

fn shares_of(n: Vec3) -> [f32; 9] {
    [
        1.,
        n.y,
        n.z,
        n.x,
        n.x * n.y,
        n.y * n.z,
        3. * n.z * n.z - 1.,
        n.x * n.z,
        n.x * n.x - n.y * n.y,
    ]
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A side with one color, whole and in all its smaller sizes.
    fn even(c: [u8; 3]) -> Vec<RgbaImage> {
        let sizes = (0..WASHED).rev().map(|step| 1 << step);
        sizes
            .map(|long| RgbaImage::from_pixel(long, long, image::Rgba([c[0], c[1], c[2], 255])))
            .collect()
    }

    #[test]
    fn a_sky_of_one_color_keeps_it_however_far_it_is_washed_out() {
        let sides = vec![even([51, 102, 153]); 6];
        let steps = aired(&sides, |_, c, _| c);
        assert_eq!(steps.len(), WASHED as usize);
        for (step, dots) in steps.iter().enumerate() {
            assert_eq!(dots.len(), 6 * (AIRED as usize >> step).pow(2));
            for c in dots {
                assert!(
                    c.distance(Vec3::new(0.04, 0.16, 0.36)) < 1e-4,
                    "{step}: {c}"
                );
            }
        }
    }

    #[test]
    fn the_middle_of_a_side_is_that_side_alone_and_an_edge_is_half_the_neighbors() {
        let whole: Vec<Vec3> = (0..6).map(|side| Vec3::splat(side as f32)).collect();
        for side in 0..6 {
            assert_eq!(between(&whole, way_in(side, 0., 0.)).x, side as f32);
        }
        // Between the side that looks along +X, which is 1, and the one that looks up, which is 2.
        assert_eq!(between(&whole, Vec3::new(1., 1., 0.)).x, 1.5);
    }

    #[test]
    fn the_sky_without_clouds_gets_bluer_the_higher_one_looks() {
        let blue = |high: f32| {
            let c = clear(Vec3::new(0., high, 1.).normalize());
            c.z / c.x
        };
        assert!(blue(0.1) < blue(1.) && blue(1.) < blue(5.));
    }
}

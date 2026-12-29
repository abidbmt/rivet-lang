//! Fits the numbers of `tune.rs` to real pictures: one after the other is moved a little, and stays where the pictures
//! come nearer.

use crate::draw::{Drawer, Ready};
use crate::scene::Scene;
use crate::tune::Tune;
use image::{RgbaImage, imageops};
use std::time::{Duration, Instant};

/// Both pictures are looked at this small, so that a blade of grass may stand a little otherwise.
const LOOK: (u32, u32) = (120, 67);

/// A real picture, small, with nothing where something hides it or moves.
pub struct Real {
    small: Vec<Option<[f32; 3]>>,
}

impl Real {
    /// `hidden` has a line for each rectangle: a picture's name or `*`, and left, top, right and bottom as shares of it.
    pub fn of(picture: &RgbaImage, name: &str, hidden: &str) -> Real {
        let small = imageops::resize(picture, LOOK.0, LOOK.1, imageops::FilterType::Triangle);
        let boxes: Vec<Vec<f32>> = hidden
            .lines()
            .filter_map(|l| l.split_once(' '))
            .filter(|(of, _)| *of == "*" || *of == name)
            .map(|(_, b)| {
                b.split_whitespace()
                    .filter_map(|v| v.parse().ok())
                    .collect()
            })
            .filter(|b: &Vec<f32>| b.len() >= 4)
            .collect();
        let small = small
            .enumerate_pixels()
            .map(|(x, y, p)| {
                let at = [
                    (x as f32 + 0.5) / LOOK.0 as f32,
                    (y as f32 + 0.5) / LOOK.1 as f32,
                ];
                let under =
                    |b: &Vec<f32>| at[0] > b[0] && at[1] > b[1] && at[0] < b[2] && at[1] < b[3];
                (!boxes.iter().any(under)).then(|| [p[0] as f32, p[1] as f32, p[2] as f32])
            })
            .collect();
        Real { small }
    }

    /// How far a picture is from it, of 255.
    pub fn far(&self, ours: &RgbaImage) -> f32 {
        let small = imageops::resize(ours, LOOK.0, LOOK.1, imageops::FilterType::Triangle);
        let (mut sum, mut n) = (0., 0.);
        for (real, p) in self.small.iter().zip(small.pixels()) {
            if let Some(real) = real {
                for k in 0..3 {
                    sum += (real[k] - p[k] as f32).abs();
                    n += 1.;
                }
            }
        }
        sum / f32::max(n, 1.)
    }
}

pub struct Try<'a> {
    pub scene: &'a Scene,
    pub ready: Ready,
    pub real: Real,
}

pub fn far(drawer: &Drawer, all: &[Try]) -> Vec<f32> {
    all.iter()
        .map(|t| t.real.far(&drawer.draw(t.scene, &t.ready).picture))
        .collect()
}

pub fn fit(drawer: &mut Drawer, all: &[Try], only: &[String], time: Duration) {
    let mean = |v: Vec<f32>| v.iter().sum::<f32>() / v.len().max(1) as f32;
    let begun = Instant::now();
    let mut best = mean(far(drawer, all));
    println!("{best:.2} before");
    let mut step = 0.3_f32;
    while step > 0.02 && begun.elapsed() < time {
        let before = best;
        for (name, low, high) in Tune::ALL {
            if !only.is_empty() && !only.iter().any(|o| o == name) {
                continue;
            }
            for way in [1. + step, 1. / (1. + step)] {
                // As long as it helps, on in the same direction.
                loop {
                    let was = drawer.tune;
                    let from = was.get(name).unwrap_or(0.).max(low.max(0.02));
                    drawer.tune.set(name, (from * way).clamp(*low, *high));
                    let now = mean(far(drawer, all));
                    if now < best - 0.002 && begun.elapsed() < time {
                        best = now;
                    } else {
                        drawer.tune = was;
                        break;
                    }
                }
            }
        }
        println!(
            "{best:.2} with steps of {step:.2}, {:.0} s",
            begun.elapsed().as_secs_f32()
        );
        if before - best < 0.03 {
            step *= 0.5;
        }
    }
    for (name, _, _) in Tune::ALL {
        println!(
            "LOOK_{}={:.4}",
            name.to_uppercase(),
            drawer.tune.get(name).unwrap_or(0.)
        );
    }
}

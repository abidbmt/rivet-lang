//! How high each spot of a material lies, worked out from its bumps. Where two kinds of ground meet, Roblox lets the higher
//! spot win: stones stand out of the grass, and grass fills the hollows of the mud. A game gives it no picture of heights, so
//! they come from the bumps. That it does so was measured on eight kinds of ground beside each other: with the heights that
//! are made here, what is left of the difference at a border falls from 28 to 12 %.

use image::RgbaImage;
use std::f32::consts::PI;

#[derive(Clone, Copy, Default)]
struct Pair(f32, f32);

impl Pair {
    fn times(self, o: Pair) -> Pair {
        Pair(self.0 * o.0 - self.1 * o.1, self.0 * o.1 + self.1 * o.0)
    }
}

/// The waves that a row is the sum of, by halves (Cooley and Tukey). `row` is as long as a power of two.
fn waves(row: &mut [Pair], turns: &[Pair]) {
    let n = row.len();
    let bits = n.trailing_zeros();
    for i in 0..n {
        let j = i.reverse_bits() >> (usize::BITS - bits);
        if i < j {
            row.swap(i, j);
        }
    }
    let mut half = 1;
    while half < n {
        let step = n / (2 * half);
        for block in row.chunks_exact_mut(2 * half) {
            let (low, high) = block.split_at_mut(half);
            for (k, (a, b)) in low.iter_mut().zip(high).enumerate() {
                let t = b.times(turns[k * step]);
                *b = Pair(a.0 - t.0, a.1 - t.1);
                *a = Pair(a.0 + t.0, a.1 + t.1);
            }
        }
        half *= 2;
    }
}

/// The same for all rows and then all columns. The rows come out as columns.
fn waves_of_all(all: &mut Vec<Pair>, n: usize, turns: &[Pair]) {
    for _ in 0..2 {
        for row in all.chunks_exact_mut(n) {
            waves(row, turns);
        }
        let mut turned = vec![Pair::default(); n * n];
        // In small squares, since a column lies all over the memory.
        for (ys, xs) in (0..n * n / 256).map(|k| (k / (n / 16) * 16, k % (n / 16) * 16)) {
            for y in ys..ys + 16 {
                for x in xs..xs + 16 {
                    turned[x * n + y] = all[y * n + x];
                }
            }
        }
        *all = turned;
    }
}

/// How often a height's usual size, 32 of 255 steps, fits into what is written.
pub const STEPS: f32 = 32.;

/// Writes into the fourth number of a picture of bumps how high each spot lies: 128 is the middle, and `STEPS` more or less
/// is the usual height or depth of this material.
pub fn into(bumps: &mut RgbaImage) {
    let n = bumps.width() as usize;
    if n != bumps.height() as usize || !n.is_power_of_two() || n < 16 {
        return;
    }
    let turns: Vec<Pair> = (0..n / 2)
        .map(|k| (-2. * PI * k as f32 / n as f32).sin_cos())
        .map(|(s, c)| Pair(c, s))
        .collect();
    // How steep it goes to the right and down, both in one.
    let mut all: Vec<Pair> = bumps
        .pixels()
        .map(|p| {
            let [x, y, z] = [0, 1, 2].map(|k| p[k] as f32 / 127.5 - 1.);
            Pair(-x / z.max(0.05), y / z.max(0.05))
        })
        .collect();
    waves_of_all(&mut all, n, &turns);
    let often = |k: usize| match k {
        k if k < n / 2 => 2. * PI * k as f32 / n as f32,
        k if k == n / 2 => 0.,
        k => 2. * PI * (k as f32 / n as f32 - 1.),
    };
    let mut high = vec![Pair::default(); n * n];
    for y in 0..n {
        for x in 0..n {
            let (a, b) = (all[y * n + x], all[(n - y) % n * n + (n - x) % n]);
            let right = Pair((a.0 + b.0) / 2., (a.1 - b.1) / 2.);
            let down = Pair((a.1 + b.1) / 2., (b.0 - a.0) / 2.);
            let (kx, ky) = (often(x), often(y));
            let all = (kx * kx + ky * ky).max(1e-9);
            let sum = Pair(kx * right.0 + ky * down.0, kx * right.1 + ky * down.1);
            // The way back is the way there of what is mirrored: of (sum · -i), whose second number changes its sign.
            if (x, y) != (0, 0) {
                high[y * n + x] = Pair(sum.1 / all, sum.0 / all);
            }
        }
    }
    waves_of_all(&mut high, n, &turns);
    let usual = (high.iter().map(|h| h.0 * h.0).sum::<f32>() / (n * n) as f32)
        .sqrt()
        .max(1e-6);
    for (p, h) in bumps.pixels_mut().zip(&high) {
        p[3] = (128. + h.0 / usual * STEPS).clamp(0., 255.) as u8;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_hill_is_high_where_its_slopes_meet() {
        // A round hill in the middle of 64 x 64 dots, right and down of which the ground leans away.
        let n = 64;
        let hill = |x: f32, y: f32| 6. * (-((x - 40.).powi(2) + (y - 20.).powi(2)) / 50.).exp();
        let mut bumps = RgbaImage::from_fn(n, n, |x, y| {
            let (x, y) = (x as f32, y as f32);
            let (right, down) = (
                (hill(x + 1., y) - hill(x - 1., y)) / 2.,
                (hill(x, y + 1.) - hill(x, y - 1.)) / 2.,
            );
            let long = (right * right + down * down + 1.).sqrt();
            image::Rgba(
                [-right / long, down / long, 1. / long, 1.].map(|v| ((v + 1.) * 127.5) as u8),
            )
        });
        into(&mut bumps);
        // The top is cut off flat, since the hill is far higher than usual here. Its middle has to lie right.
        let most = bumps.pixels().map(|p| p[3]).max().expect("it has dots");
        let top: Vec<(f32, f32)> = bumps
            .enumerate_pixels()
            .filter(|(_, _, p)| p[3] == most)
            .map(|(x, y, _)| (x as f32, y as f32))
            .collect();
        let (x, y) = top
            .iter()
            .fold((0., 0.), |sum, at| (sum.0 + at.0, sum.1 + at.1));
        let (x, y) = (x / top.len() as f32, y / top.len() as f32);
        assert!(
            (x - 40.).abs() <= 1. && (y - 20.).abs() <= 1. && top.len() < 200,
            "{x} {y} of {}",
            top.len()
        );
        assert!(
            bumps.get_pixel(8, 52)[3] < 128,
            "the flat ground lies below the middle"
        );
    }
}

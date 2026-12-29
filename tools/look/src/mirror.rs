//! How much of what is around a thing its surface throws to the eye, by how rough it is and how flat one looks at it.
//! Nobody has to measure this: it is the sum over tiny mirrors that lean every way, some hidden behind others (Trowbridge
//! and Reitz, Smith). The short formula in use everywhere gives rough ground seen flat less than half of it.

/// So many steps from smooth to rough, and so many from flat to straight on.
pub const STEPS: usize = 32;
const TINY: usize = 1024;

/// For each roughness and each angle two numbers: what is thrown back is the first times the color seen straight on, and
/// the second on top.
pub fn thrown() -> Vec<[f32; 2]> {
    let share = |i: usize| i as f32 / (STEPS - 1) as f32;
    (0..STEPS * STEPS)
        .map(|i| of(share(i / STEPS).max(0.04), share(i % STEPS).max(0.01)))
        .collect()
}

fn of(rough: f32, facing: f32) -> [f32; 2] {
    let wide = (rough * rough).powi(2);
    let eye = [(1. - facing * facing).sqrt(), 0., facing];
    // How much of the light that comes along `c` isn't hidden, but for a part that both have.
    let hidden = |c: f32| (c * c * (1. - wide) + wide).sqrt();
    let (mut plain, mut edge) = (0., 0.);
    for i in 0..TINY {
        let u = (i as f32 + 0.5) / TINY as f32;
        let round = (i as f32 * 0.618_034).fract() * std::f32::consts::TAU;
        let up = ((1. - u) / (1. + (wide - 1.) * u)).sqrt();
        let side = (1. - up * up).max(0.).sqrt();
        let meets = side * round.cos() * eye[0] + up * eye[2];
        let from = 2. * meets * up - eye[2];
        if from <= 0. || meets <= 0. {
            continue;
        }
        let seen = 2. * from * meets / (up * (from * hidden(facing) + facing * hidden(from)));
        let rim = (1. - meets).powi(5);
        plain += (1. - rim) * seen;
        edge += rim * seen;
    }
    [plain / TINY as f32, edge / TINY as f32]
}

#[cfg(test)]
mod tests {
    use super::of;

    #[test]
    fn a_mirror_throws_all_back_and_rough_ground_more_when_it_is_seen_flat() {
        let [plain, edge] = of(0.04, 1.);
        assert!((plain + edge - 1.).abs() < 0.01, "{plain} {edge}");
        let thrown = |rough, facing| {
            let [plain, edge] = of(rough, facing);
            0.04 * plain + edge
        };
        assert!((thrown(1., 1.) - 0.0123).abs() < 0.0003);
        assert!(thrown(1., 0.1) > 4. * thrown(1., 1.));
    }
}

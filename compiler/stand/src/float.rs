//! The C library's functions of 32-bit floats, which Roblox's CFrames go
//! through (`tests/standin/math.luau`): now and then they round the last digit
//! the other way than those of 64 bits do, and another machine's library
//! another way again. Written after sinf and cosf of ARM's optimized-routines
//! (MIT) and atanf, atan2f, asinf and acosf of Sun's fdlibm (free to use), as
//! glibc has them (LICENSE-others.txt).

// Each number as those files have it.
#![allow(clippy::excessive_precision)]

use std::f32::consts::{FRAC_PI_2, PI};
use std::f64::consts::FRAC_PI_4;

fn sine(x: f64, x2: f64, cosine: bool) -> f64 {
    if cosine {
        let x4 = x2 * x2;
        let c2 = -0.001388676379437604 + x2 * 2.4390450703564542e-05;
        let c1 = 1.0 + x2 * -0.49999999725108224;
        return c1 + x4 * 0.041666623324344516 + x4 * x2 * c2;
    }
    let x3 = x * x2;
    let s1 = 0.008332178146138854 + x2 * -0.00019517298981385725;
    x + x3 * -0.16666654943701084 + x3 * x2 * s1
}

fn sin_or_cos(x: f32, cosine: bool) -> f32 {
    let mut x = f64::from(x);
    if x.is_nan() || x.abs() >= 120.0 {
        return (if cosine { x.cos() } else { x.sin() }) as f32;
    } else if x.abs() < FRAC_PI_4 {
        if !cosine && x.abs() < 2f64.powi(-12) {
            return x as f32;
        }
        return sine(x, x * x, cosine) as f32;
    }
    let mut n = (x * std::f64::consts::FRAC_2_PI + 0.5).floor();
    x -= n * std::f64::consts::FRAC_PI_2;
    if cosine {
        n += 1.0;
    }
    let v = sine(x, x * x, n.rem_euclid(2.0) == 1.0);
    (if n.rem_euclid(4.0) >= 2.0 { -v } else { v }) as f32
}

pub fn sin(x: f32) -> f32 {
    sin_or_cos(x, false)
}

pub fn cos(x: f32) -> f32 {
    sin_or_cos(x, true)
}

/// `c[0] + x * (c[1] + x * ...)`.
fn poly(x: f32, c: &[f32]) -> f32 {
    let (last, rest) = c.split_last().expect("a sum of something");
    rest.iter().rev().fold(*last, |v, c| c + x * v)
}

pub fn atan(x: f32) -> f32 {
    const PARTS: [(f32, f32); 4] = [
        (0.46364760399, 5.0121582440e-09),
        (0.78539812565, 3.7748947079e-08),
        (0.98279368877, 3.4473217170e-08),
        (1.5707962513, 7.5497894159e-08),
    ];
    const EVEN: [f32; 6] = [
        0.33333334327,
        0.14285714924,
        0.090908870101,
        0.066610731184,
        0.049768779427,
        0.016285819933,
    ];
    const ODD: [f32; 5] = [
        -0.20000000298,
        -0.11111110449,
        -0.076918758452,
        -0.058335702866,
        -0.036531571299,
    ];
    let far = x.abs();
    if x.is_nan() {
        return x;
    } else if far >= 2f32.powi(34) {
        return FRAC_PI_2.copysign(x);
    } else if far < 2f32.powi(-29) {
        return x;
    }
    let (part, v) = if far < 0.4375 {
        (None, x)
    } else if far < 0.6875 {
        (Some(PARTS[0]), (2.0 * far - 1.0) / (2.0 + far))
    } else if far < 1.1875 {
        (Some(PARTS[1]), (far - 1.0) / (far + 1.0))
    } else if far < 2.4375 {
        (Some(PARTS[2]), (far - 1.5) / (1.0 + 1.5 * far))
    } else {
        (Some(PARTS[3]), -1.0 / far)
    };
    let z = v * v;
    let w = z * z;
    let s1 = z * poly(w, &EVEN);
    let s2 = w * poly(w, &ODD);
    let Some((high, low)) = part else {
        return v - v * (s1 + s2);
    };
    let r = high - ((v * (s1 + s2) - low) - v);
    if x < 0.0 { -r } else { r }
}

pub fn atan2(y: f32, x: f32) -> f32 {
    if x.is_nan() || y.is_nan() {
        return f32::NAN;
    } else if y == 0.0 {
        return if x.is_sign_negative() {
            PI.copysign(y)
        } else {
            y
        };
    } else if x == 0.0 || (f64::from(y) / f64::from(x)).abs() > 2f64.powi(60) {
        return if y > 0.0 { FRAC_PI_2 } else { -FRAC_PI_2 };
    }
    let tiny = x < 0.0 && (f64::from(y) / f64::from(x)).abs() < 2f64.powi(-60);
    let z = if tiny { 0.0 } else { atan((y / x).abs()) };
    if x > 0.0 {
        return if y > 0.0 { z } else { -z };
    }
    // Pi's own tail, past 32 bits.
    let z = z + 8.7422776573e-08;
    if y > 0.0 { PI - z } else { z - PI }
}

/// Without its last 12 bits.
fn cut(x: f32) -> f32 {
    f32::from_bits(x.to_bits() & 0xffff_f000)
}

pub fn asin(x: f32) -> f32 {
    const PARTS: [f32; 5] = [
        0.1666675248,
        0.07495297643,
        0.04547037598,
        0.02417951451,
        0.0421663088,
    ];
    const HIGH: f32 = 1.57079637050628662109375;
    const LOW: f32 = -4.37113900018624283e-8;
    const QUARTER: f32 = 0.785398185253143310546875;
    let far = x.abs();
    if far >= 1.0 {
        return if far == 1.0 { x * FRAC_PI_2 } else { f32::NAN };
    } else if far < 0.5 {
        if far < 2f32.powi(-27) {
            return x;
        }
        let t = x * x;
        return x + x * (t * poly(t, &PARTS));
    } else if far.is_nan() {
        return x;
    }
    let mut t = (1.0 - far) * 0.5;
    let mut p = t * poly(t, &PARTS);
    let s = t.sqrt();
    if far >= 0.975 {
        t = HIGH - (2.0 * (s + s * p) - LOW);
    } else {
        let w = cut(s);
        let c = (t - w * w) / (s + w);
        let r = p;
        p = (2.0 * s) * r - (LOW - 2.0 * c);
        let q = QUARTER - 2.0 * w;
        t = QUARTER - (p - q);
    }
    if x > 0.0 { t } else { -t }
}

pub fn acos(x: f32) -> f32 {
    const TOP: [f32; 6] = [
        0.16666667163,
        -0.32556581497,
        0.20121252537,
        -0.040055535734,
        0.00079153501429,
        0.000034793309169,
    ];
    const BELOW: [f32; 5] = [
        1.0,
        -2.4033949375,
        2.0209457874,
        -0.68828397989,
        0.077038154006,
    ];
    const HIGH: f32 = 1.5707962513;
    const LOW: f32 = 7.5497894159e-08;
    let far = x.abs();
    if far.is_nan() {
        return x;
    } else if far >= 1.0 {
        return match x {
            1.0 => 0.0,
            -1.0 => PI,
            _ => f32::NAN,
        };
    } else if far < 0.5 {
        if far <= 2f32.powi(-26) {
            return HIGH + LOW;
        }
        let z = x * x;
        let r = (z * poly(z, &TOP)) / poly(z, &BELOW);
        return HIGH - (x - (LOW - x * r));
    }
    let z = (1.0 - far) * 0.5;
    let r = (z * poly(z, &TOP)) / poly(z, &BELOW);
    let s = z.sqrt();
    if x < 0.0 {
        let w = r * s - LOW;
        return 3.1415925026f32 - 2.0 * (s + w);
    }
    let d = cut(s);
    let c = (z - d * d) / (s + d);
    2.0 * (d + (r * s + c))
}

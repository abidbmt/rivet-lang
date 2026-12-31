//! Roblox's CFrame: a place and a rotation matrix in 32-bit floats, worked out
//! a step at a time as Roblox does, to the last digit (`tests/standin/
//! math.luau`, `pivots.luau`, `rigs.luau`: a real server's answers).
//! In the order of its twelve components: the place, then the matrix by rows.

use crate::float::{acos, asin, atan2, cos, sin};

pub type Vector = [f32; 3];

#[repr(C)]
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Frame(pub [f32; 12]);

const NONE: Vector = [0.0; 3];
/// How far a part and an Attachment let a frame be `bent`: 1e-5 and the last digit of it (`tests/standin/pivots.luau`).
const STRAIGHT: f64 = 1.003e-5;

pub fn zip(a: Vector, b: Vector, f: fn(f32, f32) -> f32) -> Vector {
    [f(a[0], b[0]), f(a[1], b[1]), f(a[2], b[2])]
}
pub fn add(a: Vector, b: Vector) -> Vector {
    zip(a, b, |a, b| a + b)
}
pub fn sub(a: Vector, b: Vector) -> Vector {
    zip(a, b, |a, b| a - b)
}
pub fn mul(a: Vector, b: Vector) -> Vector {
    zip(a, b, |a, b| a * b)
}
pub fn by(a: Vector, k: f32) -> Vector {
    a.map(|n| n * k)
}
pub fn dot(a: Vector, b: Vector) -> f32 {
    let p = mul(a, b);
    p[0] + p[1] + p[2]
}
pub fn cross(a: Vector, b: Vector) -> Vector {
    sub(
        mul([a[1], a[2], a[0]], [b[2], b[0], b[1]]),
        mul([a[2], a[0], a[1]], [b[1], b[2], b[0]]),
    )
}
/// One long, as Roblox makes it: times one over its length.
pub fn unit(v: Vector) -> Vector {
    by(v, 1.0 / dot(v, v).sqrt())
}

type Matrix = [f32; 9];

fn turns(axis: u8, t: f32) -> Matrix {
    let (c, s) = (cos(t), sin(t));
    match axis {
        b'X' => [1.0, 0.0, 0.0, 0.0, c, -s, 0.0, s, c],
        b'Y' => [c, 0.0, s, 0.0, 1.0, 0.0, -s, 0.0, c],
        _ => [c, -s, 0.0, s, c, 0.0, 0.0, 0.0, 1.0],
    }
}
/// A row of one matrix times another.
fn row(a: &[f32], b: &[f32]) -> Vector {
    let of = |i: usize| [b[i], b[i + 1], b[i + 2]];
    add(add(by(of(0), a[0]), by(of(3), a[1])), by(of(6), a[2]))
}
fn product(a: &[f32], b: &[f32]) -> Matrix {
    let mut out = [0.0; 9];
    for k in 0..3 {
        out[k * 3..k * 3 + 3].copy_from_slice(&row(&a[k * 3..], b));
    }
    out
}

impl Frame {
    pub fn at(p: Vector) -> Frame {
        Frame::new(p, [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0])
    }
    pub fn new(p: Vector, m: Matrix) -> Frame {
        let mut c = [0.0; 12];
        c[..3].copy_from_slice(&p);
        c[3..].copy_from_slice(&m);
        Frame(c)
    }
    pub fn place(&self) -> Vector {
        [self.0[0], self.0[1], self.0[2]]
    }
    pub fn matrix(&self) -> &[f32] {
        &self.0[3..]
    }
    /// The x, y or z axis: a column of the matrix.
    pub fn axis(&self, k: usize) -> Vector {
        [self.0[3 + k], self.0[6 + k], self.0[9 + k]]
    }
    /// At a place, by its three axes.
    pub fn by_axes(at: Vector, x: Vector, y: Vector, z: Vector) -> Frame {
        Frame::new(at, [x[0], y[0], z[0], x[1], y[1], z[1], x[2], y[2], z[2]])
    }
    /// The same rotation at another place.
    pub fn moved_to(&self, p: Vector) -> Frame {
        let mut out = *self;
        out.0[..3].copy_from_slice(&p);
        out
    }
    pub fn turn(&self, v: Vector) -> Vector {
        add(
            add(by(self.axis(0), v[0]), by(self.axis(1), v[1])),
            by(self.axis(2), v[2]),
        )
    }
    pub fn apply(&self, v: Vector) -> Vector {
        add(self.turn(v), self.place())
    }
    pub fn times(&self, o: &Frame) -> Frame {
        Frame::new(self.apply(o.place()), product(self.matrix(), o.matrix()))
    }
    /// Of a rotation that stretches nothing: its matrix on its side.
    pub fn inverse(&self) -> Frame {
        let (p, x, y, z) = (self.place(), self.axis(0), self.axis(1), self.axis(2));
        Frame::new(
            // From 0, so that none of them is -0.
            [0.0 - dot(x, p), 0.0 - dot(y, p), 0.0 - dot(z, p)],
            [x[0], x[1], x[2], y[0], y[1], y[2], z[0], z[1], z[2]],
        )
    }
    /// Whatever the rotation, by the matrix's cofactors: exact where
    /// `inverse` is exact only for a pure rotation.
    pub fn exact_inverse(&self) -> Frame {
        let n = self.0.map(f64::from);
        let [px, py, pz, a, b, d, e, f, g, h, k, l] = n;
        let det = a * (f * l - g * k) - b * (e * l - g * h) + d * (e * k - f * h);
        if det == 0.0 {
            return self.inverse();
        }
        let r = [
            (f * l - g * k) / det,
            (d * k - b * l) / det,
            (b * g - d * f) / det,
            (g * h - e * l) / det,
            (a * l - d * h) / det,
            (d * e - a * g) / det,
            (e * k - f * h) / det,
            (b * h - a * k) / det,
            (a * f - b * e) / det,
        ];
        let away = |k: usize| -(r[k] * px + r[k + 1] * py + r[k + 2] * pz) as f32;
        Frame::new([away(0), away(3), away(6)], r.map(|n| n as f32))
    }
    pub fn reach(&self, half: Vector) -> Vector {
        std::array::from_fn(|k| {
            let of = |n: usize| f64::from(self.0[3 + k * 3 + n]).abs() * f64::from(half[n]);
            (of(0) + of(1) + of(2)) as f32
        })
    }
    pub fn look_along(at: Vector, way: Vector, up: Option<Vector>) -> Frame {
        let z = unit(way).map(|n| -n);
        let short = |v: Vector| dot(v, v).sqrt() < 2f32.powi(-21);
        let mut right = cross(up.map_or([0.0, 1.0, 0.0], unit), z);
        // Looking along `up` itself: from the x axis, or along it, the y axis.
        if short(right) {
            right = cross([1.0, 0.0, 0.0], z);
            if short(right) {
                right = cross([0.0, 1.0, 0.0], z);
            }
        }
        let x = unit(right);
        Frame::by_axes(at, x, cross(z, x), z)
    }
    /// `CFrame.new(at, target)`, whose steps are others.
    pub fn look_at(at: Vector, target: Vector) -> Frame {
        let z = unit(sub(target, at)).map(|n| -n);
        let up = if z[1].abs() > 0.99 {
            [1.0, 0.0, 0.0]
        } else {
            [0.0, 1.0, 0.0]
        };
        let x = unit(cross(unit(sub(up, by(z, dot(up, z)))), z));
        Frame::by_axes(at, x, cross(z, x), z)
    }
    /// The turns about x, y and z, one after another in the order named.
    pub fn by_angles(order: &[u8], rx: f32, ry: f32, rz: f32) -> Frame {
        // The two that games use, each sum as Roblox works it out, so that
        // also a 0 has its sign.
        if order == b"YXZ" || order == b"XYZ" {
            let (sx, cx, sy, cy, sz, cz) = (sin(rx), cos(rx), sin(ry), cos(ry), sin(rz), cos(rz));
            let m = if order == b"YXZ" {
                let (down, along) = (sy * sx, cy * sx);
                [
                    cy * cz + down * sz,
                    down * cz + -(cy * sz),
                    cx * sy,
                    cx * sz,
                    cx * cz,
                    -sx,
                    along * sz + -(sy * cz),
                    sy * sz + along * cz,
                    cy * cx,
                ]
            } else {
                [
                    cy * cz,
                    -(cy * sz),
                    sy,
                    (sx * sy) * cz + cx * sz,
                    cx * cz + -((sx * sy) * sz),
                    -(cy * sx),
                    sx * sz + -((cx * sy) * cz),
                    cz * sx + (cx * sy) * sz,
                    cx * cy,
                ]
            };
            return Frame::new(NONE, m);
        }
        let of = |axis: u8| {
            let t = match axis {
                b'X' => rx,
                b'Y' => ry,
                _ => rz,
            };
            turns(axis, t)
        };
        let first = product(&of(order[0]), &of(order[1]));
        Frame::new(NONE, product(&first, &of(order[2])))
    }
    /// The angles about x, y and z that make this rotation in that order.
    /// Turned a quarter about the middle axis, the first says it all.
    pub fn angles(&self, order: &[u8]) -> Vector {
        let place = |k: usize| usize::from(order[k] - b'X');
        let (i, j, k) = (place(0), place(1), place(2));
        let s = if (j + 3 - i) % 3 == 1 { 1.0 } else { -1.0 };
        let at = |row: usize, column: usize| self.matrix()[row * 3 + column];
        let mut out = NONE;
        // One that is no number counts as a quarter turn too.
        let middle = Some(s * at(i, k)).filter(|m| !m.is_nan()).unwrap_or(s);
        // Within seven float steps of 1 Roblox takes it for a quarter turn (Studio 0.751).
        if middle.abs() > 1.0 - 8.0 / 16_777_216.0 {
            let high = middle > 0.0;
            out[j] = std::f32::consts::FRAC_PI_2.copysign(middle);
            out[i] = atan2(if high { at(j, i) } else { -at(j, i) }, at(j, j));
        } else {
            out[j] = asin(middle);
            out[i] = atan2(-s * at(j, k), at(k, k));
            out[k] = atan2(-s * at(i, j), at(i, i));
        }
        out
    }
    /// Its rotation as a quaternion: x, y, z, w.
    fn quat(&self) -> [f32; 4] {
        let m = self.matrix();
        let (a, b, c) = (m[0], m[4], m[8]);
        let trace = a + b + c;
        if trace > 0.0 {
            let r = (trace + 1.0).sqrt();
            let k = 0.5 / r;
            return [
                (m[7] - m[5]) * k,
                (m[2] - m[6]) * k,
                (m[3] - m[1]) * k,
                r / 2.0,
            ];
        }
        let i = if a > b && a > c {
            0
        } else if b > c {
            1
        } else {
            2
        };
        let (j, k) = ((i + 1) % 3, (i + 2) % 3);
        let at = |row: usize, column: usize| m[row * 3 + column];
        let n = match i {
            0 => 1.0 + a - b - c,
            1 => 1.0 + b - a - c,
            _ => 1.0 + c - a - b,
        };
        let r = n.sqrt();
        let mut q = [0.0; 4];
        // Of the two that say the same turn it is this one. Nobody sees which, but where two turns lie half a turn apart:
        // there it says which way `lerp` goes (`tests/standin/learned.luau`).
        q[i] = -r / 2.0;
        let r = -0.5 / r;
        q[3] = (at(k, j) - at(j, k)) * r;
        q[j] = (at(j, i) + at(i, j)) * r;
        q[k] = (at(k, i) + at(i, k)) * r;
        q
    }
    pub fn by_quat(p: Vector, q: [f32; 4]) -> Frame {
        let [x, y, z, w] = quat_unit(q);
        let (xx, yy, zz) = (x * x, y * y, z * z);
        let (xy, xz, yz) = (x * y, x * z, y * z);
        let (wx, wy, wz) = (x * w, y * w, z * w);
        let off = |a: f32, b: f32| 2.0 * (a + b);
        Frame::new(
            p,
            [
                1.0 - off(yy, zz),
                off(xy, -wz),
                off(xz, wy),
                off(xy, wz),
                1.0 - off(xx, zz),
                off(yz, -wx),
                off(xz, -wy),
                off(yz, wx),
                1.0 - off(xx, yy),
            ],
        )
    }
    /// Part of the way to another: the place straight, and the turn at one
    /// speed the short way about, or straight too where the two are 2 degrees
    /// apart.
    pub fn lerp(&self, o: &Frame, t: f32) -> Frame {
        if t == 0.0 || t == 1.0 {
            return if t == 0.0 { *self } else { *o };
        }
        let p = self.place();
        let p = add(p, by(sub(o.place(), p), t));
        let (from, to) = (self.quat(), o.quat());
        let mut c = (from[0] * to[0] + from[1] * to[1]) + (from[2] * to[2] + from[3] * to[3]);
        // A zero with a minus is below zero too: so it is between two turns whose numbers are all exact.
        let side = if c < 0.0 || c.to_bits() == (-0.0_f32).to_bits() {
            -1.0
        } else {
            1.0
        };
        c *= side;
        let (mut a, mut b) = (1.0 - t, t);
        let far = f64::from(c) < 0.9998104;
        if far {
            let angle = acos(c);
            let k = 1.0 / (1.0 - c * c).sqrt();
            a = sin(a * angle) * k;
            b = sin(t * angle) * k;
        }
        b *= side;
        let q: [f32; 4] = std::array::from_fn(|i| from[i] * a + to[i] * b);
        Frame::by_quat(p, if far { q } else { quat_unit(q) })
    }
    /// Its axes made one long and square to each other, x first.
    pub fn orthonormal(&self) -> Frame {
        let x = unit(self.axis(0));
        let (y, z) = (self.axis(1), self.axis(2));
        let y = unit(sub(y, by(x, dot(x, y))));
        let z = unit(sub(z, add(by(x, dot(x, z)), by(y, dot(y, z)))));
        Frame::by_axes(self.place(), x, y, z)
    }
    /// What a part keeps of it: one that is stretched or bent straightened, and none that can't be.
    pub fn for_part(&self) -> Frame {
        if self.bent() <= STRAIGHT {
            return *self;
        }
        let f = self.orthonormal();
        if f.0[3..].iter().any(|n| n.is_nan()) {
            Frame::at(self.place())
        } else {
            f
        }
    }
    /// What a joint keeps: it is stricter, and takes nothing that is no number or without end.
    pub fn for_joint(&self) -> Frame {
        if self.0.iter().any(|n| !n.is_finite()) {
            Frame::at(NONE)
        } else if self.bent() <= 5.04e-7 {
            *self
        } else {
            self.orthonormal()
        }
    }
    /// What an Attachment keeps: its place and two axes, each for itself. An axis with next to no length stays the one it had,
    /// and so does one that is the same but for the sign of a zero. The third follows from them, so nothing in it is mirrored.
    pub fn for_attachment(&self, old: &Frame) -> Frame {
        // The same first axis leaves the second where it is, to the last digit.
        let first = if long(self.axis(0), old.axis(0)) == old.axis(0) {
            *old
        } else {
            old.with_axis(self.axis(0))
        };
        let turned = first.with_second_axis(self.axis(1));
        let same = self.place() == old.place();
        turned.moved_to(if same { old.place() } else { self.place() })
    }
    /// An Attachment whose `Axis` is set, and its second axis where that leaves it. One that the first now lies on goes a
    /// quarter turn with it, about the old z.
    pub fn with_axis(&self, x: Vector) -> Frame {
        let x = long(x, self.axis(0));
        let y = square(self.axis(1), x);
        let y = if short(y) {
            twice_unit(add(cross(self.axis(2), x), [0.0; 3]))
        } else {
            twice_unit(y)
        };
        Frame::by_axes(self.place(), x, y, cross(x, y))
    }
    /// An Attachment whose `SecondaryAxis` is set. One that lies on the first turns nothing.
    pub fn with_second_axis(&self, y: Vector) -> Frame {
        let x = self.axis(0);
        let y = square(y, x);
        if short(y) {
            return *self;
        }
        let y = long(y, self.axis(1));
        if y == self.axis(1) {
            return *self;
        }
        Frame::by_axes(self.place(), x, y, cross(x, y))
    }
    /// How far its axes are from being one long and square to each other.
    pub fn bent(&self) -> f64 {
        let m: [f64; 9] = std::array::from_fn(|k| f64::from(self.0[3 + k]));
        let pair = |a: usize, b: usize| m[a] * m[b] + m[a + 3] * m[b + 3] + m[a + 6] * m[b + 6];
        let offs = [
            pair(0, 0) - 1.0,
            pair(1, 1) - 1.0,
            pair(2, 2) - 1.0,
            pair(0, 1),
            pair(0, 2),
            pair(1, 2),
        ];
        // As `math.max` does: a first one that is no number stays.
        offs.iter()
            .map(|o| o.abs())
            .reduce(|a, b| if b > a { b } else { a })
            .unwrap_or(0.0)
    }
}

/// An Attachment's axes are made one long twice: the last digit of what comes out says so.
fn twice_unit(v: Vector) -> Vector {
    let once = unit(v);
    // Nothing is left of one too long to measure, and one without end is no number.
    if dot(once, once) > 0.0 {
        unit(once)
    } else {
        once
    }
}
/// What an Attachment makes of an axis: one long, or the one it had where it has next to no length or is the same but for the
/// sign of a zero. One that is no number has no length to measure, and stays as it is.
fn long(v: Vector, old: Vector) -> Vector {
    let length = dot(v, v).sqrt();
    let v = if length < 1e-4 {
        unit(old)
    } else if length.is_nan() {
        v
    } else {
        twice_unit(v)
    };
    if v == old { old } else { v }
}
fn square(y: Vector, x: Vector) -> Vector {
    sub(y, by(x, dot(x, y)))
}
fn short(v: Vector) -> bool {
    dot(v, v).sqrt() < 1e-4
}

fn quat_unit(q: [f32; 4]) -> [f32; 4] {
    let n = (q[0] * q[0] + q[1] * q[1]) + (q[2] * q[2] + q[3] * q[3]);
    let k = 1.0 / n.sqrt();
    q.map(|a| a * k)
}

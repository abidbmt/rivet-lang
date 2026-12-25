//! Faces in one place, which flicker, and whether anybody can see them.

use std::collections::HashMap;

type Point = [f64; 3];

/// One face to look at: its corners against the clock from its front, whose
/// it is, and whether it is drawn from behind too.
#[derive(Clone)]
pub struct Face {
    pub at: [Point; 3],
    pub of: u32,
    pub both_sides: bool,
}

/// Two things that have faces in one place, on one plane.
#[derive(Clone, Debug)]
pub struct Clash {
    pub a: u32,
    pub b: u32,
    /// How much of them, in square studs.
    pub area: f64,
    /// Where the largest piece of it is.
    pub at: Point,
    /// Of that piece: its size, and which way it looks.
    pub piece: f64,
    pub way: Point,
    /// How far apart the two are there.
    pub gap: f64,
}

fn less(a: Point, b: Point) -> Point {
    [a[0] - b[0], a[1] - b[1], a[2] - b[2]]
}

fn dot(a: Point, b: Point) -> f64 {
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

fn cross(a: Point, b: Point) -> Point {
    [
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    ]
}

/// The way a face looks, and twice its area.
fn way(t: &[Point; 3]) -> (Point, f64) {
    let n = cross(less(t[1], t[0]), less(t[2], t[0]));
    let long = dot(n, n).sqrt();
    (n.map(|v| v / long.max(1e-300)), long)
}

/// How large a face is.
pub fn area(t: &[Point; 3]) -> f64 {
    way(t).1 / 2.0
}

/// A face laid flat on its plane.
struct Flat {
    i: u32,
    low: [f64; 2],
    high: [f64; 2],
    at: [[f64; 2]; 3],
}

/// The pairs of things whose faces share a place, no further apart than
/// `gap`, and are both drawn from one side of it. `alike` says of two faces
/// that look one way, by their place in the list, that nobody can tell them
/// apart.
pub fn clashes(faces: &[Face], gap: f64, alike: impl Fn(usize, usize) -> bool) -> Vec<Clash> {
    // Planes: rounded, and near a border in both, so that two alike meet.
    const WAY: f64 = 64.0;
    let deep = (gap * 4.0).max(1.0 / 64.0);
    let mut planes: HashMap<[i64; 4], Vec<u32>> = HashMap::new();
    let mut ways = Vec::with_capacity(faces.len());
    for (i, f) in faces.iter().enumerate() {
        let (n, twice) = way(&f.at);
        ways.push(n);
        if twice < 1e-6 {
            continue;
        }
        // One side of the plane, whichever way the face looks.
        let sign = if n[0] + 0.01 * n[1] + 0.0001 * n[2] < 0.0 {
            -1.0
        } else {
            1.0
        };
        let n = n.map(|v| v * sign);
        let far = dot(n, f.at[0]);
        let mut keys = vec![[0i64; 4]];
        for k in 0..4 {
            let (v, edge) = if k < 3 {
                (n[k] * WAY, 0.1)
            } else {
                (far / deep, gap / deep)
            };
            let cell = v.floor();
            let share = v - cell;
            let before = keys.len();
            for j in 0..before {
                if share < edge {
                    let mut other = keys[j];
                    other[k] = cell as i64 - 1;
                    keys.push(other);
                } else if share > 1.0 - edge {
                    let mut other = keys[j];
                    other[k] = cell as i64 + 1;
                    keys.push(other);
                }
                keys[j][k] = cell as i64;
            }
        }
        for key in keys {
            planes.entry(key).or_default().push(i as u32);
        }
    }
    let mut found: HashMap<(u32, u32, [i64; 4]), Clash> = HashMap::new();
    let mut seen: std::collections::HashSet<(u32, u32)> = std::collections::HashSet::new();
    for list in planes.values().filter(|l| l.len() > 1) {
        let n = ways[list[0] as usize];
        // Two ways along the plane.
        let near = if n[0].abs() < 0.6 {
            [1.0, 0.0, 0.0]
        } else {
            [0.0, 1.0, 0.0]
        };
        let u = cross(n, near);
        let u = u.map(|v| v / dot(u, u).sqrt());
        let v = cross(n, u);
        let mut flat: Vec<Flat> = list
            .iter()
            .map(|i| {
                let at = faces[*i as usize].at.map(|p| [dot(p, u), dot(p, v)]);
                let ends = |k: usize, f: fn(f64, f64) -> f64| f(f(at[0][k], at[1][k]), at[2][k]);
                Flat {
                    i: *i,
                    low: [ends(0, f64::min), ends(1, f64::min)],
                    high: [ends(0, f64::max), ends(1, f64::max)],
                    at,
                }
            })
            .collect();
        flat.sort_by(|a, b| a.low[0].total_cmp(&b.low[0]));
        for (k, a) in flat.iter().enumerate() {
            for b in flat[k + 1..].iter().take_while(|b| b.low[0] < a.high[0]) {
                if b.low[1] >= a.high[1] || a.low[1] >= b.high[1] {
                    continue;
                }
                let (i, j) = (a.i.min(b.i), a.i.max(b.i));
                let (fa, fb) = (&faces[i as usize], &faces[j as usize]);
                let turn = dot(ways[i as usize], ways[j as usize]);
                // Looking opposite ways, each is seen where the other isn't,
                // unless one is drawn from behind.
                let both = turn > 0.9999 || turn < -0.9999 && (fa.both_sides || fb.both_sides);
                if !both {
                    continue;
                }
                let piece = shared(&a.at, &b.at);
                let Some((area, middle)) = piece else {
                    continue;
                };
                let n = ways[i as usize];
                let spot = [0, 1, 2].map(|c| u[c] * middle[0] + v[c] * middle[1]);
                // From the flat back to the first face's own plane.
                let lift = dot(n, less(fa.at[0], spot));
                let spot = [0, 1, 2].map(|c| spot[c] + n[c] * lift);
                let apart = dot(ways[j as usize], less(fb.at[0], spot)).abs();
                if apart > gap
                    || !seen.insert((i, j))
                    || turn > 0.0 && alike(i as usize, j as usize)
                {
                    continue;
                }
                // Two boxes may share their tops and their bottoms, and only one
                // of the two can be seen.
                let place =
                    [n[0], n[1], n[2], dot(n, spot) / 4.0].map(|v| (v * 8.0).round() as i64);
                let key = (fa.of.min(fb.of), fa.of.max(fb.of), place);
                let c = found.entry(key).or_insert(Clash {
                    a: key.0,
                    b: key.1,
                    area: 0.0,
                    at: spot,
                    piece: 0.0,
                    way: n,
                    gap: apart,
                });
                c.area += area;
                if area > c.piece {
                    (c.piece, c.at, c.way, c.gap) = (area, spot, n, apart);
                }
            }
        }
    }
    let mut out: Vec<Clash> = found.into_values().collect();
    out.sort_by(|a, b| {
        b.area
            .total_cmp(&a.area)
            .then((a.a, a.b).cmp(&(b.a, b.b)))
            .then(a.at.partial_cmp(&b.at).unwrap())
    });
    out
}

/// What two flat faces have in common: how much, and its middle.
fn shared(a: &[[f64; 2]; 3], b: &[[f64; 2]; 3]) -> Option<(f64, [f64; 2])> {
    let turn = |t: &[[f64; 2]; 3]| {
        (t[1][0] - t[0][0]) * (t[2][1] - t[0][1]) - (t[1][1] - t[0][1]) * (t[2][0] - t[0][0])
    };
    let sign = turn(b).signum();
    let mut left: Vec<[f64; 2]> = a.to_vec();
    for k in 0..3 {
        let (p, q) = (b[k], b[(k + 1) % 3]);
        let side =
            |x: &[f64; 2]| sign * ((q[0] - p[0]) * (x[1] - p[1]) - (q[1] - p[1]) * (x[0] - p[0]));
        let mut next = Vec::with_capacity(left.len() + 1);
        for i in 0..left.len() {
            let (x, y) = (left[i], left[(i + 1) % left.len()]);
            let (sx, sy) = (side(&x), side(&y));
            if sx >= 0.0 {
                next.push(x);
            }
            if (sx >= 0.0) != (sy >= 0.0) {
                let t = sx / (sx - sy);
                next.push([x[0] + (y[0] - x[0]) * t, x[1] + (y[1] - x[1]) * t]);
            }
        }
        left = next;
        if left.len() < 3 {
            return None;
        }
    }
    let twice: f64 = (0..left.len())
        .map(|i| {
            let (x, y) = (left[i], left[(i + 1) % left.len()]);
            x[0] * y[1] - x[1] * y[0]
        })
        .sum();
    let area = twice.abs() / 2.0;
    let count = left.len() as f64;
    let middle = [0, 1].map(|k| left.iter().map(|p| p[k]).sum::<f64>() / count);
    (area > 1e-6).then_some((area, middle))
}

/// Faces sorted into boxes, so that a line of sight asks only a few of them.
pub struct Sight<'a> {
    faces: &'a [Face],
    order: Vec<u32>,
    boxes: Vec<Box3>,
}

struct Box3 {
    low: Point,
    high: Point,
    /// Its faces in `order`, or, with none, its two halves: the next box and
    /// `from`.
    from: u32,
    count: u32,
}

/// What a line of sight meets first.
#[derive(Clone, Copy)]
pub struct Met {
    pub face: u32,
    pub far: f64,
    /// It is the face's back that is met, which isn't drawn.
    pub back: bool,
}

impl<'a> Sight<'a> {
    pub fn new(faces: &'a [Face]) -> Sight<'a> {
        let mut s = Sight {
            faces,
            order: (0..faces.len() as u32).collect(),
            boxes: Vec::new(),
        };
        if !faces.is_empty() {
            s.split(0, faces.len());
        }
        s
    }

    fn split(&mut self, from: usize, to: usize) {
        let (mut low, mut high) = ([f64::MAX; 3], [f64::MIN; 3]);
        for i in &self.order[from..to] {
            for p in &self.faces[*i as usize].at {
                for k in 0..3 {
                    low[k] = low[k].min(p[k]);
                    high[k] = high[k].max(p[k]);
                }
            }
        }
        let me = self.boxes.len();
        self.boxes.push(Box3 {
            low,
            high,
            from: from as u32,
            count: (to - from) as u32,
        });
        if to - from <= 4 {
            return;
        }
        let k = (0..3)
            .max_by(|a, b| (high[*a] - low[*a]).total_cmp(&(high[*b] - low[*b])))
            .unwrap();
        let faces = self.faces;
        let middle = |i: &u32| faces[*i as usize].at.iter().map(|p| p[k]).sum::<f64>();
        let half = (to - from) / 2;
        self.order[from..to].select_nth_unstable_by(half, |a, b| middle(a).total_cmp(&middle(b)));
        self.split(from, from + half);
        let second = self.boxes.len() as u32;
        self.split(from + half, to);
        self.boxes[me].from = second;
        self.boxes[me].count = 0;
    }

    /// What a line from `eye` along `way` meets first, not nearer than `least`.
    pub fn first(&self, eye: Point, way: Point, least: f64) -> Option<Met> {
        // A front as near as the nearest back is what one sees.
        const SAME: f64 = 0.004;
        let (mut front, mut back) = (None::<Met>, None::<Met>);
        let mut stack = vec![0usize];
        while let Some(b) = stack.pop() {
            let Some(bx) = self.boxes.get(b) else { break };
            let most = front.map_or(f64::MAX, |m| m.far + SAME);
            let (mut near, mut far) = (least, most);
            for k in 0..3 {
                let (a, z) = (
                    (bx.low[k] - eye[k]) / way[k],
                    (bx.high[k] - eye[k]) / way[k],
                );
                near = near.max(a.min(z));
                far = far.min(a.max(z));
            }
            if near > far + 1e-9 {
                continue;
            }
            if bx.count == 0 {
                stack.push(bx.from as usize);
                stack.push(b + 1);
                continue;
            }
            for i in &self.order[bx.from as usize..(bx.from + bx.count) as usize] {
                let f = &self.faces[*i as usize];
                let (e1, e2) = (less(f.at[1], f.at[0]), less(f.at[2], f.at[0]));
                let p = cross(way, e2);
                let d = dot(e1, p);
                if d.abs() < 1e-14 {
                    continue;
                }
                let s = less(eye, f.at[0]);
                let u = dot(s, p) / d;
                let q = cross(s, e1);
                let v = dot(way, q) / d;
                let far = dot(e2, q) / d;
                if u < 0.0 || v < 0.0 || u + v > 1.0 || far < least {
                    continue;
                }
                let is_back = d < 0.0 && !f.both_sides;
                let best = if is_back { &mut back } else { &mut front };
                if best.is_none_or(|m| far < m.far) {
                    *best = Some(Met {
                        face: *i,
                        far,
                        back: is_back,
                    });
                }
            }
        }
        match (front, back) {
            (Some(f), Some(b)) if b.far < f.far - SAME => Some(b),
            (None, b) => b,
            (f, _) => f,
        }
    }
}

/// How far apart the places are from which somebody looks, in studs, and how
/// many at most.
const STEP: f64 = 4.0;
const EYES: usize = 6000;

/// Where the eyes of somebody can be who begins at `start`: there, and over
/// every floor they get to from under it, at the height of a head, without
/// passing through a face. Nobody stands beyond the edge of the last floor.
pub fn eyes(sight: &Sight, start: Point) -> Vec<Point> {
    const DOWN: Point = [1e-9, -1.0, 1e-9];
    const HEAD: f64 = 4.5;
    let floor = |p: Point| sight.first(p, DOWN, 0.0).map(|m| m.far);
    let cell = |p: Point| [0, 1, 2].map(|k| (p[k] / STEP).round() as i64);
    let mut out = vec![start];
    let Some(down) = floor(start) else {
        return out;
    };
    let first = [start[0], start[1] - down + HEAD, start[2]];
    let mut known = std::collections::HashSet::from([cell(first)]);
    out.push(first);
    let mut next = 1;
    while next < out.len() && out.len() < EYES {
        let from = out[next];
        next += 1;
        for (x, z) in [(1.0, 0.0), (-1.0, 0.0), (0.0, 1.0), (0.0, -1.0)] {
            let mut to = [from[0] + x * STEP, from[1], from[2] + z * STEP];
            // Up a stair or down it, but off no roof.
            match floor([to[0], to[1] + 1.0, to[2]]) {
                Some(h) if h - 1.0 < HEAD + 6.0 => to[1] += HEAD - (h - 1.0),
                _ => continue,
            }
            if known.contains(&cell(to)) {
                continue;
            }
            let way = less(to, from);
            let far = dot(way, way).sqrt();
            let way = way.map(|v| if v == 0.0 { 1e-12 } else { v / far });
            if sight
                .first(from, way, 0.0)
                .is_none_or(|m| m.far > far + 0.5)
            {
                known.insert(cell(to));
                out.push(to);
            }
        }
    }
    out
}

/// Whether one of `eyes` sees a point of a face from the side `way` points
/// to, from at most `far` away.
pub fn is_seen(sight: &Sight, eyes: &[Point], at: Point, way: Point, far: f64) -> bool {
    let from = [0, 1, 2].map(|k| at[k] + way[k] * 0.01);
    eyes.iter().any(|eye| {
        let to = less(*eye, from);
        let long = dot(to, to).sqrt();
        if long > far || dot(to, way) < 0.03 * long {
            return false;
        }
        let to = to.map(|v| if v == 0.0 { 1e-12 } else { v / long });
        sight
            .first(from, to, 1e-6)
            .is_none_or(|m| m.far > long - 0.05)
    })
}

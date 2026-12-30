//! Which parts of a Workspace a cast or a query can meet, without a look at
//! each. Parts that stand still are in a tree of boxes; those that move, are
//! loose or came lately are in a list, and each is looked at. A part that was
//! still for a while goes into the tree when it is made anew. It says too many
//! at times, never too few: who asks still looks at each.
//!
//! `near.luau` tells it of each part that comes, goes or is moved.

use std::ffi::{c_int, c_void};

use crate::frame::{Frame, Vector, add, by, dot, mul, sub, zip};
use crate::lua::*;

/// Parts in a box that isn't split further.
const LEAF: usize = 6;
/// Casts that a part stands still for, before it goes into the tree.
const STILL: u32 = 128;
/// Parts in the list that nothing is made anew for.
const FEW: usize = 24;
/// Added to each part, in studs: numbers here are 32-bit, and a part is
/// looked at from a little farther than it reaches.
const ROOM: f32 = 0.25;
/// `ROOM` is enough no farther out than this.
const FAR: f32 = 1e5;
/// The number of a part that isn't one, and the box that a leaf has below it.
const NONE: u32 = u32::MAX;

/// A part by its number, where its middle is and how far it reaches from
/// there: without an end for one that may be anywhere.
#[derive(Clone, Copy)]
struct Ball {
    mid: Vector,
    far: f32,
    id: u32,
}

/// Where a part's ball is: at a place in the tree's balls, or in the list.
#[derive(Clone, Copy)]
struct Place {
    at: u32,
    still: bool,
    /// The cast after which it was moved last.
    moved: u32,
}

struct Hull {
    low: Vector,
    high: Vector,
    /// Of the balls, from one to before another.
    balls: (u32, u32),
    halves: (u32, u32),
}

#[derive(Default)]
struct World {
    places: Vec<Place>,
    free: Vec<u32>,
    list: Vec<Ball>,
    still: Vec<Ball>,
    hulls: Vec<Hull>,
    /// How many were still when the tree was made.
    count: usize,
    casts: u32,
    found: Vec<u32>,
}

impl World {
    /// Its parts have numbers from 1 on, as a list in Luau has.
    fn new() -> World {
        let nobody = Place {
            at: NONE,
            still: false,
            moved: 0,
        };
        World {
            places: vec![nobody],
            casts: STILL,
            ..World::default()
        }
    }

    fn put(&mut self, mut ball: Ball, moved: u32) -> u32 {
        let place = Place {
            at: self.list.len() as u32,
            still: false,
            moved,
        };
        if let Some(id) = self.free.pop() {
            ball.id = id;
            self.places[id as usize] = place;
        } else {
            ball.id = self.places.len() as u32;
            self.places.push(place);
        }
        self.list.push(ball);
        ball.id
    }

    /// A part's ball leaves the list or the tree; its number stays.
    fn lift(&mut self, id: u32) {
        let Place { at, still, .. } = self.places[id as usize];
        if still {
            self.still[at as usize].id = NONE;
            return;
        }
        self.list.swap_remove(at as usize);
        if let Some(last) = self.list.get(at as usize) {
            self.places[last.id as usize].at = at;
        }
    }

    fn moved(&mut self, id: u32, mut ball: Ball) {
        ball.id = id;
        let place = self.places[id as usize];
        if place.still {
            self.lift(id);
            self.places[id as usize] = Place {
                at: self.list.len() as u32,
                still: false,
                moved: self.casts,
            };
            self.list.push(ball);
        } else {
            self.list[place.at as usize] = ball;
            self.places[id as usize].moved = self.casts;
        }
    }

    fn leave(&mut self, id: u32) {
        self.lift(id);
        self.free.push(id);
    }

    fn ready(&self, ball: &Ball) -> bool {
        ball.far < FAR && self.casts - self.places[ball.id as usize].moved >= STILL
    }

    fn make_tree(&mut self) {
        let mut still = std::mem::take(&mut self.still);
        still.retain(|b| b.id != NONE);
        let list = std::mem::take(&mut self.list);
        for ball in list {
            if self.ready(&ball) {
                still.push(ball);
            } else {
                self.places[ball.id as usize].at = self.list.len() as u32;
                self.list.push(ball);
            }
        }
        self.hulls.clear();
        self.count = still.len();
        if !still.is_empty() {
            let all = still.len();
            self.split(&mut still, 0, all);
        }
        for (at, ball) in still.iter().enumerate() {
            let place = &mut self.places[ball.id as usize];
            (place.at, place.still) = (at as u32, true);
        }
        self.still = still;
    }

    /// A box round these balls, split in two at its middle, the longest way,
    /// down to a few.
    fn split(&mut self, balls: &mut [Ball], first: usize, last: usize) -> u32 {
        let some = &mut balls[first..last];
        let (mut low, mut high) = ([f32::INFINITY; 3], [f32::NEG_INFINITY; 3]);
        let (mut from, mut to) = (low, high);
        for b in some.iter() {
            let far = [b.far; 3];
            low = zip(low, sub(b.mid, far), f32::min);
            high = zip(high, add(b.mid, far), f32::max);
            from = zip(from, b.mid, f32::min);
            to = zip(to, b.mid, f32::max);
        }
        let own = self.hulls.len() as u32;
        self.hulls.push(Hull {
            low,
            high,
            balls: (first as u32, last as u32),
            halves: (NONE, NONE),
        });
        let wide = sub(to, from);
        let way = (0..3).fold(0, |most, k| if wide[k] > wide[most] { k } else { most });
        if some.len() <= LEAF || wide[way] <= 0.0 {
            return own;
        }
        let middle = (from[way] + to[way]) / 2.0;
        let mut below = 0;
        for k in 0..some.len() {
            if some[k].mid[way] < middle {
                some.swap(below, k);
                below += 1;
            }
        }
        if below > 0 && below < some.len() {
            let a = self.split(balls, first, first + below);
            let b = self.split(balls, first + below, last);
            self.hulls[own as usize].halves = (a, b);
        }
        own
    }

    /// Finds the parts whose ball may be met, looked for in the boxes that may be.
    fn find(
        &mut self,
        meets: impl Fn(Vector, Vector) -> bool,
        close: impl Fn(Vector, f32) -> bool,
    ) {
        self.casts += 1;
        if self.casts.is_multiple_of(STILL) && self.list.len() > FEW {
            let ready = self.list.iter().filter(|b| self.ready(b)).count();
            // To make it anew costs a look at every part in it.
            if ready > FEW && ready * 16 > self.count {
                self.make_tree();
            }
        }
        self.found.clear();
        for b in &self.list {
            if close(b.mid, b.far) {
                self.found.push(b.id);
            }
        }
        if self.hulls.is_empty() {
            return;
        }
        // Boxes still to look into. Should they ever be too many, a box is looked through as if it weren't split.
        let mut stack = [0u32; 256];
        let mut high = 1;
        while high > 0 {
            high -= 1;
            let hull = &self.hulls[stack[high] as usize];
            if !meets(hull.low, hull.high) {
                continue;
            }
            if hull.halves.0 != NONE && high + 2 <= stack.len() {
                (stack[high], stack[high + 1]) = hull.halves;
                high += 2;
                continue;
            }
            for b in &self.still[hull.balls.0 as usize..hull.balls.1 as usize] {
                if b.id != NONE && close(b.mid, b.far) {
                    self.found.push(b.id);
                }
            }
        }
    }

    fn along(&mut self, from: Vector, way: Vector, reach: f32) {
        if !(length(from) < FAR && length(way) < 1e9 && reach < FAR) {
            return self.find(|_, _| true, |_, _| true);
        }
        // Never quite 0, which would divide by it.
        let over = way.map(|x| 1.0 / if x.abs() < 1e-12 { 1e-12 } else { x });
        let more = [reach; 3];
        let long = dot(way, way);
        self.find(
            |low, high| {
                let one = mul(sub(sub(low, more), from), over);
                let two = mul(sub(add(high, more), from), over);
                let first = zip(one, two, f32::min).into_iter().fold(0.0, f32::max);
                let last = zip(one, two, f32::max).into_iter().fold(1.0, f32::min);
                first <= last
            },
            |mid, far| {
                let to = sub(mid, from);
                let gone = if long > 0.0 {
                    (dot(to, way) / long).clamp(0.0, 1.0)
                } else {
                    0.0
                };
                let off = sub(to, by(way, gone));
                let most = far + reach;
                dot(off, off) <= most * most
            },
        );
    }

    fn around(&mut self, at: Vector, reach: f32) {
        if !(length(at) < FAR && reach < FAR) {
            return self.find(|_, _| true, |_, _| true);
        }
        let more = [reach; 3];
        let (from, to) = (sub(at, more), add(at, more));
        self.find(
            |low, high| !(0..3).any(|k| low[k] > to[k] || high[k] < from[k]),
            |mid, far| {
                let off = sub(mid, at);
                let most = far + reach;
                dot(off, off) <= most * most
            },
        );
    }
}
fn length(v: Vector) -> f32 {
    dot(v, v).sqrt()
}

/// The world at a place on the stack.
unsafe fn world<'a>(l: State, at: c_int) -> &'a mut World {
    unsafe {
        let held = lua_touserdata(l, at).cast::<*mut World>();
        if held.is_null() {
            luaL_errorL(l, c"a world was expected".as_ptr());
        }
        &mut **held
    }
}
unsafe extern "C-unwind" fn gone(_: State, held: *mut c_void) {
    unsafe { drop(Box::from_raw(*held.cast::<*mut World>())) }
}
unsafe extern "C-unwind" fn new(l: State) -> c_int {
    unsafe {
        let held = lua_newuserdatadtor(l, size_of::<*mut World>(), gone);
        held.cast::<*mut World>()
            .write(Box::into_raw(Box::new(World::new())));
    }
    1
}
/// The ball of a part by its properties, a table on the stack: anywhere for
/// one that isn't anchored or whose place or size isn't known.
unsafe fn ball(l: State, at: c_int) -> Ball {
    let anywhere = Ball {
        mid: [0.0; 3],
        far: f32::INFINITY,
        id: NONE,
    };
    unsafe {
        lua_rawgetfield(l, at, c"CFrame".as_ptr());
        lua_rawgetfield(l, at, c"Size".as_ptr());
        lua_rawgetfield(l, at, c"Anchored".as_ptr());
        let place = crate::frame(l, -3).map(Frame::place);
        let size = crate::vector(l, -2);
        let anchored = lua_type(l, -1) == BOOLEAN && lua_toboolean(l, -1) != 0;
        lua_settop(l, -4);
        let (Some(mid), Some(size), true) = (place, size, anchored) else {
            return anywhere;
        };
        let far = length(size) * 0.5001 + ROOM;
        if far < FAR && length(mid) < FAR {
            Ball { mid, far, id: NONE }
        } else {
            anywhere
        }
    }
}
/// `put(world, props, still)`: a new part, and its number. One that stood
/// there before anybody asked goes into the tree at once (`settle`).
unsafe extern "C-unwind" fn put(l: State) -> c_int {
    unsafe {
        let ball = ball(l, 2);
        let still = lua_toboolean(l, 3) != 0;
        let world = world(l, 1);
        let moved = if still { 0 } else { world.casts };
        lua_pushnumber(l, f64::from(world.put(ball, moved)));
    }
    1
}
unsafe extern "C-unwind" fn settle(l: State) -> c_int {
    unsafe { world(l, 1).make_tree() };
    0
}
unsafe fn id(l: State, at: c_int) -> u32 {
    unsafe { number(l, at).map_or(NONE, |n| n as u32) }
}
/// `moved(world, id, props)`
unsafe extern "C-unwind" fn moved(l: State) -> c_int {
    unsafe {
        let ball = ball(l, 3);
        world(l, 1).moved(id(l, 2), ball);
    }
    0
}
unsafe extern "C-unwind" fn leave(l: State) -> c_int {
    unsafe { world(l, 1).leave(id(l, 2)) };
    0
}
/// A list of what was found, by the table of all by their numbers at `of`.
unsafe fn found(l: State, of: c_int) -> c_int {
    unsafe {
        let many = world(l, 1).found.len();
        lua_createtable(l, many as c_int, 0);
        for k in 0..many {
            lua_rawgeti(l, of, world(l, 1).found[k] as c_int);
            lua_rawseti(l, -2, k as c_int + 1);
        }
    }
    1
}
/// `along(world, all, from, way, reach)`: the parts that something let from
/// `from` along `way` may meet, when it reaches `reach` from its line.
unsafe extern "C-unwind" fn along(l: State) -> c_int {
    unsafe {
        let nan = [f32::NAN; 3];
        let (from, way) = (
            crate::vector(l, 3).unwrap_or(nan),
            crate::vector(l, 4).unwrap_or(nan),
        );
        let reach = number(l, 5).unwrap_or(f64::NAN) as f32;
        world(l, 1).along(from, way, reach);
        found(l, 2)
    }
}
/// `around(world, all, at, reach)`: those that may be within `reach` of a place.
unsafe extern "C-unwind" fn around(l: State) -> c_int {
    unsafe {
        let at = crate::vector(l, 3).unwrap_or([f32::NAN; 3]);
        let reach = number(l, 4).unwrap_or(f64::NAN) as f32;
        world(l, 1).around(at, reach);
        found(l, 2)
    }
}

pub const ALL: &[(&std::ffi::CStr, Function)] = &[
    (c"new", new),
    (c"put", put),
    (c"settle", settle),
    (c"moved", moved),
    (c"leave", leave),
    (c"along", along),
    (c"around", around),
];

#[cfg(test)]
mod tests {
    use super::*;

    /// Numbers that look like luck and are the same each time.
    struct Luck(u64);
    impl Luck {
        fn below(&mut self, most: f32) -> f32 {
            self.0 = self
                .0
                .wrapping_mul(6364136223846793005)
                .wrapping_add(1442695040888963407);
            (self.0 >> 40) as f32 / (1u64 << 24) as f32 * most
        }
        fn place(&mut self) -> Vector {
            [(); 3].map(|()| self.below(400.0) - 200.0)
        }
        fn ball(&mut self) -> Ball {
            let far = if self.below(20.0) < 1.0 {
                f32::INFINITY
            } else {
                self.below(9.0)
            };
            Ball {
                mid: self.place(),
                far,
                id: NONE,
            }
        }
    }

    /// While parts come, go and move, the tree and the list find the same as
    /// a look at every part.
    #[test]
    fn finds_what_a_look_at_each_finds() {
        let mut luck = Luck(7);
        let mut world = World::new();
        let mut all = std::collections::BTreeMap::new();
        for _ in 0..500 {
            let ball = luck.ball();
            all.insert(world.put(ball, 0), ball);
        }
        world.make_tree();
        assert!(world.hulls.len() > 50);
        let mut met = 0;
        for cast in 0..6000 {
            let (from, way, reach) = (luck.place(), luck.place(), luck.below(4.0));
            let long = dot(way, way);
            let close = |ball: &Ball| {
                let to = sub(ball.mid, from);
                let gone = if cast % 2 == 0 {
                    (dot(to, way) / long).clamp(0.0, 1.0)
                } else {
                    0.0
                };
                let off = sub(to, by(way, gone));
                dot(off, off) <= (ball.far + reach) * (ball.far + reach)
            };
            if cast % 2 == 0 {
                world.along(from, way, reach);
            } else {
                world.around(from, reach);
            }
            let mut found = world.found.clone();
            found.sort_unstable();
            let each: Vec<u32> = all
                .iter()
                .filter(|(_, b)| close(b))
                .map(|(id, _)| *id)
                .collect();
            assert_eq!(found, each, "cast {cast}");
            met += found.len();
            // One comes, goes or moves now and then, and all at once at times.
            let many = if cast % 1500 == 0 {
                200
            } else {
                usize::from(cast % 3 == 0)
            };
            for _ in 0..many {
                let ids: Vec<u32> = all.keys().copied().collect();
                let id = ids[luck.below(ids.len() as f32) as usize % ids.len()];
                let ball = luck.ball();
                match luck.below(4.0) as u32 {
                    0 => {
                        world.leave(id);
                        all.remove(&id);
                    }
                    1 => {
                        let casts = world.casts;
                        assert!(all.insert(world.put(ball, casts), ball).is_none());
                    }
                    _ => {
                        world.moved(id, ball);
                        all.insert(id, ball);
                    }
                }
            }
        }
        assert!(met > 6000 && world.places.iter().any(|p| p.still));
    }
}

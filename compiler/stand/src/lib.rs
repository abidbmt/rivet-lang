//! What of the test server (`src/standin/*.luau`) is work for a machine and
//! not a rule of Roblox's, in Rust. It is linked into the Luau program that
//! runs the tests (`tools/build-luau.sh`), and lies there in the global
//! `rivet_native`.

mod dice;
mod float;
mod frame;
mod lua;
mod made_of;
mod near;
mod overdue;

use std::ffi::{CStr, c_int, c_void};

use frame::{Frame, Vector, sub, unit};
use lua::*;

/// The tag that Luau's userdata has when it is a CFrame.
const FRAME: c_int = 1;

unsafe fn vector(l: State, at: c_int) -> Option<Vector> {
    unsafe {
        let v = lua_tovector(l, at);
        (!v.is_null()).then(|| *v.cast::<Vector>())
    }
}
unsafe fn frame<'a>(l: State, at: c_int) -> Option<&'a Frame> {
    unsafe { lua_touserdatatagged(l, at, FRAME).cast::<Frame>().as_ref() }
}
unsafe fn give(l: State, f: Frame) -> c_int {
    unsafe {
        let to = lua_newuserdatataggedwithmetatable(l, size_of::<Frame>(), FRAME);
        to.cast::<Frame>().write(f);
    }
    1
}
unsafe fn give_vector(l: State, v: Vector) -> c_int {
    unsafe { lua_pushvector(l, v[0], v[1], v[2]) };
    1
}
/// What none of these can answer the first upvalue does: a rule of Roblox's,
/// such as what it says of a wrong argument.
unsafe fn slowly(l: State) -> c_int {
    unsafe {
        let n = lua_gettop(l);
        lua_pushvalue(l, upvalue(1));
        lua_insert(l, 1);
        lua_call(l, n, ALL);
        lua_gettop(l)
    }
}
/// The numbers from a place on, each a number and no more after them.
unsafe fn numbers<const N: usize>(l: State, first: c_int) -> Option<[f64; N]> {
    unsafe {
        let mut out = [0.0; N];
        for (k, n) in out.iter_mut().enumerate() {
            *n = number(l, first + k as c_int)?;
        }
        Some(out)
    }
}

unsafe extern "C-unwind" fn new(l: State) -> c_int {
    unsafe {
        let made = match lua_gettop(l) {
            0 => Some(Frame::at([0.0; 3])),
            1 => vector(l, 1).map(Frame::at),
            2 => vector(l, 1)
                .zip(vector(l, 2))
                .map(|(a, b)| Frame::look_at(a, b)),
            3 => numbers::<3>(l, 1).map(|n| Frame::at(n.map(|n| n as f32))),
            7 => numbers::<7>(l, 1).map(|n| {
                let [x, y, z, q @ ..] = n.map(|n| n as f32);
                Frame::by_quat([x, y, z], q)
            }),
            12 => numbers::<12>(l, 1).map(|n| Frame(n.map(|n| n as f32))),
            _ => None,
        };
        match made {
            Some(f) => give(l, f),
            None => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn look_at(l: State) -> c_int {
    unsafe {
        let up = vector(l, 3);
        match (vector(l, 1), vector(l, 2)) {
            (Some(at), Some(to)) if up.is_some() || lua_type(l, 3) <= NIL => {
                give(l, Frame::look_along(at, sub(to, at), up))
            }
            _ => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn look_along(l: State) -> c_int {
    unsafe {
        let up = vector(l, 3);
        match (vector(l, 1), vector(l, 2)) {
            (Some(at), Some(way)) if up.is_some() || lua_type(l, 3) <= NIL => {
                give(l, Frame::look_along(at, way, up))
            }
            _ => slowly(l),
        }
    }
}
unsafe fn turned(l: State, order: &[u8], first: c_int) -> c_int {
    unsafe {
        match numbers::<3>(l, first) {
            Some(r) => {
                let [x, y, z] = r.map(|n| n as f32);
                give(l, Frame::by_angles(order, x, y, z))
            }
            None => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn angles(l: State) -> c_int {
    unsafe { turned(l, b"XYZ", 1) }
}
unsafe extern "C-unwind" fn orientation(l: State) -> c_int {
    unsafe { turned(l, b"YXZ", 1) }
}
/// The order first, then the three angles.
unsafe extern "C-unwind" fn in_order(l: State) -> c_int {
    unsafe {
        match text(l, 1) {
            Some(order) if order.len() == 3 => turned(l, order, 2),
            _ => slowly(l),
        }
    }
}
/// A frame, and the order: its angles about x, y and z.
unsafe extern "C-unwind" fn angles_of(l: State) -> c_int {
    unsafe {
        match (frame(l, 1), text(l, 2)) {
            (Some(f), Some(order)) if order.len() == 3 => {
                for r in f.angles(order) {
                    lua_pushnumber(l, f64::from(r));
                }
                3
            }
            _ => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn axes(l: State) -> c_int {
    unsafe {
        match (vector(l, 1), vector(l, 2), vector(l, 3), vector(l, 4)) {
            (Some(p), Some(x), Some(y), Some(z)) => give(l, Frame::by_axes(p, x, y, z)),
            _ => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn moved_to(l: State) -> c_int {
    unsafe {
        match (frame(l, 1), vector(l, 2)) {
            (Some(f), Some(p)) => give(l, f.moved_to(p)),
            _ => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn inverse(l: State) -> c_int {
    unsafe {
        match frame(l, 1) {
            Some(f) => give(l, f.inverse()),
            None => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn orthonormal(l: State) -> c_int {
    unsafe {
        match frame(l, 1) {
            Some(f) => give(l, f.orthonormal()),
            None => slowly(l),
        }
    }
}
/// An Attachment's frame, a way, and what is set to it (1 its `Axis`, 2 its `SecondaryAxis`): the frame it has then.
unsafe extern "C-unwind" fn on_axis(l: State) -> c_int {
    unsafe {
        let (Some(f), Some(v), Some([which])) = (frame(l, 1), vector(l, 2), numbers::<1>(l, 3))
        else {
            return slowly(l);
        };
        let now = if which == 1.0 {
            f.with_axis(v)
        } else {
            f.with_second_axis(v)
        };
        give(l, now)
    }
}
/// A frame, what is to keep it (1 a part, 2 a joint, 3 an Attachment) and the one it had: the frame it keeps.
unsafe extern "C-unwind" fn kept(l: State) -> c_int {
    unsafe {
        let Some(f) = frame(l, 1) else {
            return slowly(l);
        };
        let kept = match numbers::<1>(l, 2) {
            Some([1.0]) => f.for_part(),
            Some([2.0]) => f.for_joint(),
            _ => f.for_attachment(frame(l, 3).unwrap_or(&Frame::at([0.0; 3]))),
        };
        // Most are kept as they are, and need no new one. By their bits: a zero has a sign.
        if kept.0.map(f32::to_bits) == f.0.map(f32::to_bits) {
            lua_settop(l, 1);
            return 1;
        }
        give(l, kept)
    }
}
unsafe extern "C-unwind" fn bent(l: State) -> c_int {
    unsafe {
        match frame(l, 1) {
            Some(f) => {
                lua_pushnumber(l, f.bent());
                1
            }
            None => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn components(l: State) -> c_int {
    unsafe {
        let Some(f) = frame(l, 1) else {
            return slowly(l);
        };
        for n in f.0 {
            lua_pushnumber(l, f64::from(n));
        }
        12
    }
}
/// Whether one of its numbers is none, or without end.
unsafe extern "C-unwind" fn broken(l: State) -> c_int {
    unsafe {
        match frame(l, 1) {
            Some(f) => {
                lua_pushboolean(l, c_int::from(f.0.iter().any(|n| !n.is_finite())));
                1
            }
            None => slowly(l),
        }
    }
}
/// Whether a part keeps it as it is, to the sign of its last zero.
unsafe extern "C-unwind" fn sound(l: State) -> c_int {
    unsafe {
        let so = frame(l, 1).is_some_and(|f| {
            f.0.iter().all(|n| n.is_finite())
                && f.for_part().0.map(f32::to_bits) == f.0.map(f32::to_bits)
        });
        lua_pushboolean(l, c_int::from(so));
    }
    1
}
/// Whether its numbers have no sum: one is none, or two are without end and
/// against each other.
unsafe extern "C-unwind" fn unsure(l: State) -> c_int {
    unsafe {
        match frame(l, 1) {
            Some(f) => {
                let sum: f64 = f.0.iter().map(|n| f64::from(*n)).sum();
                lua_pushboolean(l, c_int::from(sum.is_nan()));
                1
            }
            None => slowly(l),
        }
    }
}
/// How far a box of that half size, turned as the frame is, goes along each of
/// the world's axes.
unsafe extern "C-unwind" fn reach(l: State) -> c_int {
    unsafe {
        match (frame(l, 1), vector(l, 2)) {
            (Some(f), Some(half)) => give_vector(l, f.reach(half)),
            _ => slowly(l),
        }
    }
}
/// Another frame like it; anything else as it is.
unsafe extern "C-unwind" fn copy(l: State) -> c_int {
    unsafe {
        match frame(l, 1) {
            Some(f) => give(l, *f),
            None => {
                lua_settop(l, 1);
                1
            }
        }
    }
}
unsafe extern "C-unwind" fn exact_inverse(l: State) -> c_int {
    unsafe {
        match frame(l, 1) {
            Some(f) => give(l, f.exact_inverse()),
            None => slowly(l),
        }
    }
}
/// A method of a frame and one more, a frame or a vector; more than one gives
/// as many, slowly.
unsafe fn with(l: State, f: fn(&Frame, &Frame) -> Frame) -> c_int {
    unsafe {
        match (lua_gettop(l), frame(l, 1), frame(l, 2)) {
            (2, Some(a), Some(b)) => give(l, f(a, b)),
            _ => slowly(l),
        }
    }
}
unsafe fn with_vector(l: State, f: fn(&Frame, Vector) -> Vector) -> c_int {
    unsafe {
        match (lua_gettop(l), frame(l, 1), vector(l, 2)) {
            (2, Some(a), Some(b)) => give_vector(l, f(a, b)),
            _ => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn to_world(l: State) -> c_int {
    unsafe { with(l, |a, b| a.times(b)) }
}
unsafe extern "C-unwind" fn to_object(l: State) -> c_int {
    unsafe { with(l, |a, b| a.inverse().times(b)) }
}
unsafe extern "C-unwind" fn point_to_world(l: State) -> c_int {
    unsafe { with_vector(l, |a, v| a.apply(v)) }
}
unsafe extern "C-unwind" fn point_to_object(l: State) -> c_int {
    unsafe { with_vector(l, |a, v| a.inverse().turn(sub(v, a.place()))) }
}
unsafe extern "C-unwind" fn vector_to_world(l: State) -> c_int {
    unsafe { with_vector(l, |a, v| a.moved_to([0.0; 3]).apply(v)) } // never -0
}
unsafe extern "C-unwind" fn vector_to_object(l: State) -> c_int {
    unsafe { with_vector(l, |a, v| a.inverse().turn(v)) }
}
unsafe extern "C-unwind" fn lerp(l: State) -> c_int {
    unsafe {
        match (frame(l, 1), frame(l, 2), number(l, 3)) {
            (Some(a), Some(b), Some(t)) => {
                let t = t as f32;
                if t == 0.0 || t == 1.0 {
                    lua_pushvalue(l, if t == 0.0 { 1 } else { 2 });
                    return 1;
                }
                give(l, a.lerp(b, t))
            }
            _ => slowly(l),
        }
    }
}

unsafe extern "C-unwind" fn product(l: State) -> c_int {
    unsafe {
        let Some(a) = frame(l, 1) else {
            return slowly(l);
        };
        if let Some(b) = frame(l, 2) {
            return give(l, a.times(b));
        }
        match vector(l, 2) {
            Some(v) => give_vector(l, a.apply(v)),
            None => slowly(l),
        }
    }
}
unsafe fn moved(l: State, side: f64) -> c_int {
    unsafe {
        match (frame(l, 1), vector(l, 2)) {
            (Some(f), Some(v)) => {
                let p = f.place();
                give(
                    l,
                    f.moved_to(std::array::from_fn(|k| {
                        (f64::from(p[k]) + side * f64::from(v[k])) as f32
                    })),
                )
            }
            _ => slowly(l),
        }
    }
}
unsafe extern "C-unwind" fn plus(l: State) -> c_int {
    unsafe { moved(l, 1.0) }
}
unsafe extern "C-unwind" fn minus(l: State) -> c_int {
    unsafe { moved(l, -1.0) }
}
unsafe extern "C-unwind" fn same(l: State) -> c_int {
    unsafe {
        match (frame(l, 1), frame(l, 2)) {
            (Some(a), Some(b)) => {
                lua_pushboolean(l, c_int::from(a == b));
                1
            }
            _ => slowly(l),
        }
    }
}

macro_rules! fields {
    ($($name:literal, $also:literal => $field:ident, $give:ident, |$f:ident| $value:expr;)*) => {
        $(unsafe extern "C-unwind" fn $field(of: *const c_void, to: *mut c_void) {
            unsafe {
                let $f = &*of.cast::<Frame>();
                $give(to, $value);
            }
        })*
        /// Each field a frame has, by Roblox's name and an older one.
        const FIELDS: &[(&CStr, &CStr, Field)] = &[$(($name, $also, $field)),*];
    };
}
unsafe fn a_number(to: *mut c_void, n: f32) {
    unsafe { lua_userdatadirectfield_setnumber(to, f64::from(n)) }
}
unsafe fn a_vector(to: *mut c_void, v: Vector) {
    unsafe { lua_userdatadirectfield_setvector(to, v[0], v[1], v[2]) }
}
fields! {
    c"X", c"x" => field_x, a_number, |f| f.0[0];
    c"Y", c"y" => field_y, a_number, |f| f.0[1];
    c"Z", c"z" => field_z, a_number, |f| f.0[2];
    c"Position", c"p" => field_place, a_vector, |f| f.place();
    c"LookVector", c"lookVector" => field_look, a_vector, |f| f.axis(2).map(|n| -n);
    c"RightVector", c"rightVector" => field_right, a_vector, |f| f.axis(0);
    c"XVector", c"XVector" => field_x_axis, a_vector, |f| f.axis(0);
    c"UpVector", c"upVector" => field_up, a_vector, |f| f.axis(1);
    c"YVector", c"YVector" => field_y_axis, a_vector, |f| f.axis(1);
    c"ZVector", c"ZVector" => field_z_axis, a_vector, |f| f.axis(2);
}

/// Hands on what it was called with to the method that lies in its upvalue.
unsafe extern "C-unwind" fn handed_on(l: State) -> c_int {
    unsafe {
        let n = lua_gettop(l);
        lua_pushvalue(l, upvalue(1));
        lua_insert(l, 1);
        lua_call(l, n, ALL);
        lua_gettop(l)
    }
}
/// Gives the method on top of the stack, as Roblox does for its own values: `v.Dot`, read without a call, is another
/// function each time, though each does the same. It is named as it was read, by the text at `key`, and keeps that text.
unsafe fn as_method(l: State, key: c_int, level: c_int) -> c_int {
    unsafe {
        if rivet_may_seek_method(l, level) == 0 {
            lua_pushvalue(l, key);
            let name = lua_tolstring(l, -1, std::ptr::null_mut());
            lua_pushcclosurek(l, handed_on, name, 2, std::ptr::null());
        }
    }
    1
}
/// `rivet_native.as_method(name, f)`: the same for an `__index` in Luau, which hands on what this gives.
unsafe extern "C-unwind" fn method(l: State) -> c_int {
    unsafe {
        lua_settop(l, 2);
        if lua_type(l, 2) == NIL {
            return 1;
        }
        as_method(l, 1, 2)
    }
}

/// `frame.Rotation`, and its methods, which lie in the second upvalue. The other fields come without a call.
unsafe extern "C-unwind" fn index(l: State) -> c_int {
    unsafe {
        let Some(f) = frame(l, 1) else {
            return slowly(l);
        };
        if number(l, 2).is_some() {
            return slowly(l);
        }
        lua_pushvalue(l, 2);
        if lua_rawget(l, upvalue(2)) != NIL {
            return as_method(l, 2, 1);
        }
        lua_settop(l, 2);
        match text(l, 2) {
            Some(b"Rotation") => give(l, f.moved_to([0.0; 3])),
            Some(key) => {
                let v = match key {
                    b"X" | b"x" => f.0[0],
                    b"Y" | b"y" => f.0[1],
                    b"Z" | b"z" => f.0[2],
                    b"Position" | b"p" => return give_vector(l, f.place()),
                    b"LookVector" | b"lookVector" => {
                        return give_vector(l, f.axis(2).map(|n| -n));
                    }
                    b"RightVector" | b"rightVector" | b"XVector" => {
                        return give_vector(l, f.axis(0));
                    }
                    b"UpVector" | b"upVector" | b"YVector" => return give_vector(l, f.axis(1)),
                    b"ZVector" => return give_vector(l, f.axis(2)),
                    _ => return slowly(l),
                };
                lua_pushnumber(l, f64::from(v));
                1
            }
            None => slowly(l),
        }
    }
}

/// `rivet_native.frames(meta, slow, methods)`: from now on a frame is a
/// userdata with this metatable. `slow` has, by name, who answers what these
/// can't. Gives the functions, and puts the metatable's own in it.
unsafe extern "C-unwind" fn frames(l: State) -> c_int {
    const META: &[(&CStr, Function)] = &[
        (c"__mul", product),
        (c"__add", plus),
        (c"__sub", minus),
        (c"__eq", same),
    ];
    const GIVEN: &[(&CStr, Function)] = &[
        (c"new", new),
        (c"lookAt", look_at),
        (c"lookAlong", look_along),
        (c"Angles", angles),
        (c"fromOrientation", orientation),
        (c"in_order", in_order),
        (c"angles_of", angles_of),
        (c"axes", axes),
        (c"moved_to", moved_to),
        (c"bent", bent),
        (c"kept", kept),
        (c"on_axis", on_axis),
        (c"broken", broken),
        (c"unsure", unsure),
        (c"sound", sound),
        (c"copy", copy),
        (c"reach", reach),
        (c"Inverse", inverse),
        (c"exact_inverse", exact_inverse),
        (c"Orthonormalize", orthonormal),
        (c"GetComponents", components),
        (c"ToWorldSpace", to_world),
        (c"ToObjectSpace", to_object),
        (c"PointToWorldSpace", point_to_world),
        (c"PointToObjectSpace", point_to_object),
        (c"VectorToWorldSpace", vector_to_world),
        (c"VectorToObjectSpace", vector_to_object),
        (c"Lerp", lerp),
    ];
    unsafe {
        lua_settop(l, 3);
        let wire = |name: &CStr, f: Function| {
            lua_rawgetfield(l, 2, name.as_ptr());
            lua_pushcclosurek(l, f, name.as_ptr(), 1, std::ptr::null());
        };
        for (name, f) in META {
            wire(name, *f);
            lua_rawsetfield(l, 1, name.as_ptr());
        }
        lua_rawgetfield(l, 2, c"__index".as_ptr());
        lua_pushvalue(l, 3);
        lua_pushcclosurek(l, index, c"__index".as_ptr(), 2, std::ptr::null());
        lua_rawsetfield(l, 1, c"__index".as_ptr());
        lua_pushvalue(l, 1);
        lua_setuserdatametatable(l, FRAME);
        for (name, also, field) in FIELDS {
            lua_registeruserdatadirectfieldget(l, FRAME, name.as_ptr(), *field);
            if name != also {
                lua_registeruserdatadirectfieldget(l, FRAME, also.as_ptr(), *field);
            }
        }
        lua_createtable(l, 0, GIVEN.len() as c_int);
        for (name, f) in GIVEN {
            wire(name, *f);
            lua_rawsetfield(l, -2, name.as_ptr());
        }
    }
    1
}

/// What a Roblox `Vector3` has and Luau's own vector hasn't: `v.Unit`, and the methods, which lie in the upvalue.
unsafe extern "C-unwind" fn of_vector(l: State) -> c_int {
    unsafe {
        let Some(v) = vector(l, 1) else {
            return 0;
        };
        if let Some(key) = text(l, 2) {
            let member = match key {
                b"X" | b"x" => Some(v[0]),
                b"Y" | b"y" => Some(v[1]),
                b"Z" | b"z" => Some(v[2]),
                b"Magnitude" | b"magnitude" => Some(frame::dot(v, v).sqrt()),
                b"Unit" | b"unit" => return give_vector(l, unit(v)),
                _ => None,
            };
            if let Some(n) = member {
                lua_pushnumber(l, f64::from(n));
                return 1;
            }
            lua_pushvalue(l, 2);
            if lua_rawget(l, upvalue(1)) != NIL {
                return as_method(l, 2, 1);
            }
        }
        // As Luau itself says it.
        let key = luaL_checklstring(l, 2, std::ptr::null_mut());
        luaL_errorL(l, c"attempt to index vector with '%s'".as_ptr(), key)
    }
}
/// `rivet_native.vectors(methods)`: from now on a vector has what a Roblox `Vector3` has.
unsafe extern "C-unwind" fn vectors(l: State) -> c_int {
    unsafe {
        lua_settop(l, 1);
        lua_pushvector(l, 0.0, 0.0, 0.0);
        lua_getmetatable(l, 2);
        lua_setreadonly(l, 3, 0);
        lua_pushvalue(l, 1);
        lua_pushcclosurek(l, of_vector, std::ptr::null(), 1, std::ptr::null());
        lua_rawsetfield(l, 3, c"__index".as_ptr());
        lua_setreadonly(l, 3, 1);
    }
    0
}

/// The C library's functions as Roblox's 32-bit floats have them.
unsafe fn one(l: State, f: fn(f32) -> f32) -> c_int {
    unsafe {
        let x = number(l, 1).unwrap_or(f64::NAN);
        lua_pushnumber(l, f64::from(f(x as f32)));
    }
    1
}
unsafe extern "C-unwind" fn sinf(l: State) -> c_int {
    unsafe { one(l, float::sin) }
}
unsafe extern "C-unwind" fn cosf(l: State) -> c_int {
    unsafe { one(l, float::cos) }
}
unsafe extern "C-unwind" fn asinf(l: State) -> c_int {
    unsafe { one(l, float::asin) }
}
unsafe extern "C-unwind" fn acosf(l: State) -> c_int {
    unsafe { one(l, float::acos) }
}
unsafe extern "C-unwind" fn atan2f(l: State) -> c_int {
    unsafe {
        let y = number(l, 1).unwrap_or(f64::NAN);
        let x = number(l, 2).unwrap_or(f64::NAN);
        lua_pushnumber(l, f64::from(float::atan2(y as f32, x as f32)));
    }
    1
}
unsafe extern "C-unwind" fn dot(l: State) -> c_int {
    unsafe {
        let (a, b) = (
            vector(l, 1).unwrap_or([f32::NAN; 3]),
            vector(l, 2).unwrap_or([f32::NAN; 3]),
        );
        lua_pushnumber(l, f64::from(frame::dot(a, b)));
    }
    1
}
unsafe extern "C-unwind" fn cross(l: State) -> c_int {
    unsafe {
        let (a, b) = (
            vector(l, 1).unwrap_or([f32::NAN; 3]),
            vector(l, 2).unwrap_or([f32::NAN; 3]),
        );
        give_vector(l, frame::cross(a, b))
    }
}
unsafe extern "C-unwind" fn unit_of(l: State) -> c_int {
    unsafe { give_vector(l, unit(vector(l, 1).unwrap_or([f32::NAN; 3]))) }
}

/// `rivet_native.by_colon()`: whether whoever called the function that calls the one that asks wrote `value:method()`.
unsafe extern "C-unwind" fn by_colon(l: State) -> c_int {
    unsafe { lua_pushboolean(l, rivet_by_colon(l, 3)) };
    1
}

/// `rivet_native.seeks_method()`: whether an `__index` that asks this was asked for the method of a `value:method()`.
unsafe extern "C-unwind" fn seeks_method(l: State) -> c_int {
    unsafe { lua_pushboolean(l, rivet_seeks_method(l, 2)) };
    1
}

/// `rivet_native.failed(thread)`: whether an error ended it, which `coroutine.status` doesn't say.
unsafe extern "C-unwind" fn failed(l: State) -> c_int {
    unsafe {
        let of = lua_tothread(l, 1);
        // 0 is a thread that ended or never began, and 1 one that waits (`lua.h`).
        lua_pushboolean(l, c_int::from(!of.is_null() && lua_status(of) > 1));
        1
    }
}

/// `rivet_native.is_used()`: whether whoever called the function that asks does something with what it gives.
unsafe extern "C-unwind" fn is_used(l: State) -> c_int {
    unsafe { lua_pushboolean(l, rivet_is_used(l, 1)) };
    1
}

/// Gives the table it was given, marked for Luau's garbage collector (`rivet_marks` in `luau.patch`).
unsafe fn marked(l: State, marks: c_int) -> c_int {
    unsafe {
        if lua_type(l, 1) == TABLE {
            rivet_marks(l, 1, marks);
        }
        lua_settop(l, 1);
    }
    1
}
/// `rivet_native.record(r)`: gives the record of an Instance, which doesn't hold the Instances that it and its `props` name.
/// One that nothing else holds is cleared away, and its name with it, as Roblox forgets a weld's `Part0` that no script
/// holds. Its `kids` are held for the world, as below.
unsafe extern "C-unwind" fn record(l: State) -> c_int {
    unsafe {
        lua_settop(l, 1);
        rivet_marks(l, 1, 2);
        lua_rawgetfield(l, 1, c"props".as_ptr());
        rivet_marks(l, 2, 2);
        lua_rawgetfield(l, 1, c"kids".as_ptr());
        rivet_marks(l, 3, 4);
        lua_settop(l, 1);
    }
    1
}
/// `rivet_native.only_names(t)`: the same for any table: it doesn't hold the Instances under its keys.
unsafe extern "C-unwind" fn only_names(l: State) -> c_int {
    unsafe { marked(l, 2) }
}
/// `rivet_native.for_the_world(t)`: `t` holds its Instances because they are in the world. A script's weak table loses such
/// an Instance once no script holds it, as on Roblox, though the Instance stays.
unsafe extern "C-unwind" fn for_the_world(l: State) -> c_int {
    unsafe { marked(l, 4) }
}
/// `rivet_native.own_weak(t)`: `t` is weak and the test server's own, so that what the world holds stays in it.
unsafe extern "C-unwind" fn own_weak(l: State) -> c_int {
    unsafe { marked(l, 8) }
}

/// `rivet_native.swap(text)`: says `text` and gives the next line that comes in, or nothing once nobody is there any more.
/// For a game that somebody plays in a window (`tools/window.py`): what is seen goes out after each frame, and what the hands
/// did comes in. It speaks where errors do, since what the game prints waits in Luau's own output until that is full.
unsafe extern "C-unwind" fn swap(l: State) -> c_int {
    unsafe {
        use std::io::{BufRead, Write};
        let mut long = 0;
        let text = lua_tolstring(l, 1, &mut long);
        let said = match text.is_null() {
            true => Ok(()),
            false => std::io::stderr().write_all(std::slice::from_raw_parts(text.cast(), long)),
        };
        let mut line = String::new();
        let got = said.and_then(|()| std::io::stdin().lock().read_line(&mut line));
        if matches!(got, Ok(n) if n > 0) {
            lua_pushlstring(l, line.as_ptr().cast(), line.trim_end().len());
        } else {
            lua_pushnil(l);
        }
    }
    1
}

/// Puts `rivet_native` into the globals. Luau's command-line program calls it
/// before a script runs (`tools/build-luau.sh`).
///
/// # Safety
///
/// `l` is a Luau state that nothing else uses meanwhile.
#[unsafe(no_mangle)]
pub unsafe extern "C-unwind" fn rivet_natives(l: State) {
    const ALL: &[(&CStr, Function)] = &[
        (c"frames", frames),
        (c"sinf", sinf),
        (c"cosf", cosf),
        (c"asinf", asinf),
        (c"acosf", acosf),
        (c"atan2f", atan2f),
        (c"dot", dot),
        (c"cross", cross),
        (c"unit", unit_of),
        (c"vectors", vectors),
        (c"by_colon", by_colon),
        (c"seeks_method", seeks_method),
        (c"as_method", method),
        (c"is_used", is_used),
        (c"failed", failed),
        (c"record", record),
        (c"only_names", only_names),
        (c"for_the_world", for_the_world),
        (c"own_weak", own_weak),
        (c"dice", dice::dice),
        (c"swap", swap),
    ];
    unsafe {
        let named = |all: &[(&CStr, Function)]| {
            lua_createtable(l, 0, all.len() as c_int);
            for (name, f) in all {
                lua_pushcclosurek(l, *f, name.as_ptr(), 0, std::ptr::null());
                lua_rawsetfield(l, -2, name.as_ptr());
            }
        };
        named(ALL);
        named(near::ALL);
        lua_rawsetfield(l, -2, c"near".as_ptr());
        let made_of = format!("{:x}\0", made_of::MADE_OF);
        lua_pushstring(l, made_of.as_ptr().cast());
        lua_rawsetfield(l, -2, c"made_of".as_ptr());
        lua_setfield(l, GLOBAL_TABLE, c"rivet_native".as_ptr());
        overdue::watch(l);
        small_is_zero();
    }
}

/// Roblox works out what is too small for a number's usual form (below 2e-308,
/// or 1e-38 in 32 bits) as 0: `1e-310 * 3 == 0`. One that is only read or
/// compared keeps its value. A processor by Intel or AMD does so by itself
/// once it is told; one by ARM would also read such a number as 0, and so does
/// Windows when it makes a number of a text. There it stays as it is.
unsafe fn small_is_zero() {
    #[cfg(all(target_arch = "x86_64", not(windows)))]
    unsafe {
        let mut mode = 0u32;
        std::arch::asm!("stmxcsr [{}]", in(reg) &mut mode, options(nostack, preserves_flags));
        mode |= 1 << 15;
        std::arch::asm!("ldmxcsr [{}]", in(reg) &mode, options(nostack, preserves_flags, readonly));
    }
}

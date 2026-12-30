//! `math.random` and `math.randomseed` once more for each player's program: a
//! client draws its own numbers, so a seed that it sets gives it what the same
//! seed gives on Roblox, whatever the server draws meanwhile. It is PCG32, by
//! Melissa O'Neill, as Luau has it, and stops with Luau's words.

use std::ffi::c_int;

use crate::lua::*;

fn next(state: &mut u64) -> u32 {
    let old = *state;
    *state = old.wrapping_mul(6364136223846793005).wrapping_add(105);
    let mixed = (((old >> 18) ^ old) >> 27) as u32;
    mixed.rotate_right((old >> 59) as u32)
}

fn seeded(seed: i32) -> u64 {
    let mut state = 0;
    next(&mut state);
    state = state.wrapping_add(i64::from(seed) as u64);
    next(&mut state);
    state
}

/// The first of its value and the second.
unsafe fn state<'a>(l: State) -> &'a mut u64 {
    unsafe { &mut *lua_touserdata(l, upvalue(1)).cast() }
}

unsafe extern "C-unwind" fn random(l: State) -> c_int {
    unsafe {
        let given = lua_gettop(l);
        // What stops is asked first: it draws nothing.
        let (from, to) = match given {
            0 => (0, 0),
            1 => (1, luaL_checkinteger(l, 1)),
            2 => (luaL_checkinteger(l, 1), luaL_checkinteger(l, 2)),
            _ => luaL_errorL(l, c"wrong number of arguments".as_ptr()),
        };
        let state = state(l);
        if given == 0 {
            let low = next(state);
            let whole = u64::from(low) | u64::from(next(state)) << 32;
            lua_pushnumber(l, whole as f64 / 18446744073709551616.0);
            return 1;
        }
        if from > to {
            luaL_argerrorL(l, given, c"interval is empty".as_ptr());
        }
        let many = (to as u32).wrapping_sub(from as u32);
        if many == u32::MAX {
            luaL_argerrorL(l, given, c"interval is too large".as_ptr());
        }
        let far = (u64::from(many + 1) * u64::from(next(state))) >> 32;
        lua_pushnumber(l, f64::from((i64::from(from) + far as i64) as i32));
        1
    }
}

unsafe extern "C-unwind" fn randomseed(l: State) -> c_int {
    unsafe {
        let seed = luaL_checkinteger(l, 1);
        *state(l) = seeded(seed);
    }
    0
}

unsafe extern "C-unwind" fn nothing_to_do(_: State, _: *mut std::ffi::c_void) {}

/// `rivet_native.dice(seed)`: a `random` and a `randomseed` that share a state of their own.
pub unsafe extern "C-unwind" fn dice(l: State) -> c_int {
    unsafe {
        let seed = luaL_checkinteger(l, 1);
        let at: *mut u64 = lua_newuserdatadtor(l, 8, nothing_to_do).cast();
        at.write(seeded(seed));
        let state = lua_gettop(l);
        lua_pushvalue(l, state);
        lua_pushcclosurek(l, random, c"random".as_ptr(), 1, std::ptr::null());
        lua_pushvalue(l, state);
        lua_pushcclosurek(l, randomseed, c"randomseed".as_ptr(), 1, std::ptr::null());
        2
    }
}

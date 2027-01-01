//! What of Luau's C API is used here (`VM/include/lua.h`, built with
//! `LUAU_EXTERN_C`). A function that stops with an error jumps over Rust's
//! frames, so nothing that must be dropped may live when one is called.

use std::ffi::{c_char, c_double, c_float, c_int, c_void};

pub type State = *mut c_void;
pub type Function = unsafe extern "C-unwind" fn(State) -> c_int;
/// Gives a field of a userdata without a call: the bytes, and where the value goes.
pub type Field = unsafe extern "C-unwind" fn(*const c_void, *mut c_void);

/// What Luau calls by itself: its `lua_Callbacks`, as far as it is used here.
#[repr(C)]
pub struct Callbacks {
    pub userdata: *mut c_void,
    pub interrupt: *mut c_void,
    pub between: [*mut c_void; 9],
    pub preresume: *mut c_void,
}

pub const NIL: c_int = 0;
pub const BOOLEAN: c_int = 1;
pub const NUMBER: c_int = 3;
pub const STRING: c_int = 5;
pub const TABLE: c_int = 6;
pub const ALL: c_int = -1;

/// The globals, as a place on the stack.
pub const GLOBAL_TABLE: c_int = -8000 - 2002;
pub const fn upvalue(n: c_int) -> c_int {
    GLOBAL_TABLE - n
}

unsafe extern "C-unwind" {
    pub fn lua_gettop(l: State) -> c_int;
    /// Ours, in `luau.patch`.
    pub fn rivet_by_colon(l: State, level: c_int) -> c_int;
    pub fn rivet_seeks_method(l: State, level: c_int) -> c_int;
    pub fn rivet_may_seek_method(l: State, level: c_int) -> c_int;
    pub fn rivet_is_used(l: State, level: c_int) -> c_int;
    pub fn rivet_marks(l: State, arg: c_int, marks: c_int);
    pub fn rivet_world_rest(l: State, rest: c_int);
    pub fn rivet_rests(l: State, seconds: c_double) -> c_int;
    pub fn lua_settop(l: State, idx: c_int);
    pub fn lua_pushvalue(l: State, idx: c_int);
    pub fn lua_insert(l: State, idx: c_int);
    pub fn lua_type(l: State, idx: c_int) -> c_int;
    pub fn lua_tonumberx(l: State, idx: c_int, is: *mut c_int) -> c_double;
    pub fn lua_tovector(l: State, idx: c_int) -> *const c_float;
    pub fn lua_tolstring(l: State, idx: c_int, len: *mut usize) -> *const c_char;
    pub fn lua_touserdatatagged(l: State, idx: c_int, tag: c_int) -> *mut c_void;
    pub fn lua_touserdata(l: State, idx: c_int) -> *mut c_void;
    pub fn lua_tothread(l: State, idx: c_int) -> State;
    pub fn lua_status(l: State) -> c_int;
    pub fn lua_toboolean(l: State, idx: c_int) -> c_int;
    pub fn lua_pushnumber(l: State, n: c_double);
    pub fn lua_pushstring(l: State, s: *const c_char);
    pub fn lua_pushlstring(l: State, s: *const c_char, len: usize);
    pub fn lua_pushnil(l: State);
    pub fn lua_pushboolean(l: State, b: c_int);
    pub fn lua_pushvector(l: State, x: c_float, y: c_float, z: c_float);
    pub fn lua_pushcclosurek(
        l: State,
        f: Function,
        name: *const c_char,
        ups: c_int,
        then: *const c_void,
    );
    pub fn lua_newuserdatataggedwithmetatable(l: State, size: usize, tag: c_int) -> *mut c_void;
    pub fn lua_newuserdatadtor(
        l: State,
        size: usize,
        gone: unsafe extern "C-unwind" fn(State, *mut c_void),
    ) -> *mut c_void;
    pub fn lua_setuserdatametatable(l: State, tag: c_int);
    pub fn lua_registeruserdatadirectfieldget(l: State, tag: c_int, field: *const c_char, f: Field);
    pub fn lua_userdatadirectfield_setnumber(result: *mut c_void, n: c_double);
    pub fn lua_userdatadirectfield_setvector(
        result: *mut c_void,
        x: c_float,
        y: c_float,
        z: c_float,
    );
    pub fn lua_createtable(l: State, list: c_int, named: c_int);
    pub fn lua_rawget(l: State, idx: c_int) -> c_int;
    pub fn lua_rawgeti(l: State, idx: c_int, n: c_int) -> c_int;
    pub fn lua_rawseti(l: State, idx: c_int, n: c_int);
    pub fn lua_rawgetfield(l: State, idx: c_int, k: *const c_char) -> c_int;
    pub fn lua_rawsetfield(l: State, idx: c_int, k: *const c_char);
    pub fn lua_setfield(l: State, idx: c_int, k: *const c_char);
    pub fn lua_call(l: State, args: c_int, results: c_int);
    pub fn lua_getmetatable(l: State, idx: c_int) -> c_int;
    pub fn lua_setreadonly(l: State, idx: c_int, so: c_int);
    pub fn luaL_checklstring(l: State, arg: c_int, len: *mut usize) -> *const c_char;
    pub fn luaL_checkinteger(l: State, arg: c_int) -> c_int;
    pub fn luaL_argerrorL(l: State, arg: c_int, said: *const c_char) -> !;
    pub fn lua_callbacks(l: State) -> *mut Callbacks;
    pub fn luaL_errorL(l: State, said: *const c_char, ...) -> !;
}

/// The number at a place, if it is one and no text.
pub unsafe fn number(l: State, at: c_int) -> Option<f64> {
    unsafe { (lua_type(l, at) == NUMBER).then(|| lua_tonumberx(l, at, std::ptr::null_mut())) }
}

/// The text at a place, which lives as long as the value stays there.
pub unsafe fn text<'a>(l: State, at: c_int) -> Option<&'a [u8]> {
    unsafe {
        if lua_type(l, at) != STRING {
            return None;
        }
        let mut len = 0;
        let from = lua_tolstring(l, at, &mut len);
        Some(std::slice::from_raw_parts(from.cast(), len))
    }
}

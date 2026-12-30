//! A loop that never ends: Roblox stops one after some seconds with "exhausted
//! allowed execution time", and here the tests would hang without a word.
//!
//! Luau tells of each thread that it goes on with. A watch beside it sees when
//! that stops for too long, and only then asks Luau to look in at the next turn
//! of a loop, so it costs a running game nothing.

use std::ffi::{c_int, c_void};
use std::sync::atomic::{AtomicPtr, AtomicU64, Ordering::Relaxed};
use std::time::Duration;

use crate::lua::*;

/// Longer than anything that ends has ever taken: a whole war in one test does
/// 40 seconds of sums without a wait, on a machine half as fast twice that.
const SECONDS: u64 = 180;

static GOES_ON: AtomicU64 = AtomicU64::new(0);

unsafe extern "C-unwind" fn goes_on(_: State) {
    GOES_ON.fetch_add(1, Relaxed);
}

unsafe extern "C-unwind" fn stops(l: State, gc: c_int) {
    if gc >= 0 {
        return;
    }
    GOES_ON.fetch_add(1, Relaxed);
    unsafe {
        interrupt(lua_callbacks(l)).store(std::ptr::null_mut(), Relaxed);
        luaL_errorL(
            l,
            c"exhausted allowed execution time: this ran for minutes without a wait".as_ptr(),
        )
    }
}

/// Where Luau looks at each turn of a loop. The watch writes it while Luau runs.
unsafe fn interrupt<'a>(calls: *mut Callbacks) -> &'a AtomicPtr<c_void> {
    unsafe { AtomicPtr::from_ptr(&raw mut (*calls).interrupt) }
}

pub unsafe fn watch(l: State) {
    let calls = unsafe {
        let calls = lua_callbacks(l);
        (*calls).preresume = goes_on as *mut c_void;
        calls as usize
    };
    let patience = std::env::var("RIVET_PATIENCE")
        .ok()
        .and_then(|n| n.parse().ok())
        .unwrap_or(SECONDS);
    std::thread::spawn(move || {
        let (mut last, mut still) = (0, 0);
        loop {
            std::thread::sleep(Duration::from_secs(1));
            let now = GOES_ON.load(Relaxed);
            still = if now == last { still + 1 } else { 0 };
            last = now;
            if still >= patience {
                still = 0;
                let calls = calls as *mut Callbacks;
                unsafe { interrupt(calls) }.store(stops as *mut c_void, Relaxed);
            }
        }
    });
}

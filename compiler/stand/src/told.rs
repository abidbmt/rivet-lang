//! What a player sees, written down for whoever draws it (`tools/watch/seen.luau`): places with so many digits after the
//! point, as C writes them, and how far the bones of a figure have moved. In Luau that was a third of each step of a played
//! farm. A game in a window (`tools/window.py`) gathers it here, past Luau's own texts, until `swap` sends it.

use std::cell::RefCell;
use std::ffi::{CStr, c_int};
use std::io::{BufRead, Write};
use std::time::{Duration, Instant};

use crate::frame::Frame;
use crate::lua::*;

pub const ALL: &[(&CStr, Function)] = &[
    (c"placed", placed),
    (c"posed", posed),
    (c"tell", tell),
    (c"tell_posed", tell_posed),
    (c"swap", swap),
];

thread_local! {
    static TOLD: RefCell<Vec<u8>> = const { RefCell::new(Vec::new()) };
}

/// A number as C's `%.<digits>f` writes it. Most are worked out as whole numbers; where that could round another way, and for
/// what is very large, Rust's own exact way does it.
fn fixed(out: &mut Vec<u8>, x: f64, digits: usize) {
    const TENS: [f64; 9] = [1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8];
    let large = x.abs() * TENS[digits];
    let (whole, rest) = (large.floor(), large.fract());
    if large.is_nan() || large >= 1e12 || (rest - 0.5).abs() < 1e-3 {
        if x.is_nan() {
            out.extend(b"nan");
        } else {
            _ = write!(out, "{x:.digits$}");
        }
        return;
    }
    let mut left = whole as u64 + u64::from(rest > 0.5);
    let (mut text, mut at) = ([0; 24], 24);
    while at > 23 - digits || left > 0 {
        if digits > 0 && at == 24 - digits {
            at -= 1;
            text[at] = b'.';
        }
        at -= 1;
        text[at] = b'0' + (left % 10) as u8;
        left /= 10;
    }
    if x.is_sign_negative() {
        out.push(b'-');
    }
    out.extend(&text[at..]);
}

/// A frame: its place, then the ways to its right and up.
fn write_frame(out: &mut Vec<u8>, f: &Frame, place: usize, way: usize) {
    for (k, n) in [f.place(), f.axis(0), f.axis(1)]
        .concat()
        .iter()
        .enumerate()
    {
        if k > 0 {
            out.push(b' ');
        }
        fixed(out, f64::from(*n), if k < 3 { place } else { way });
    }
}

unsafe fn give_text(l: State, text: &[u8]) -> c_int {
    unsafe { lua_pushlstring(l, text.as_ptr().cast(), text.len()) };
    1
}

/// `rivet_native.told.placed(frame, digits of the place, digits of the ways)`: it as text.
unsafe extern "C-unwind" fn placed(l: State) -> c_int {
    unsafe {
        let mut out = Vec::with_capacity(120);
        if let Some(f) = crate::frame(l, 1) {
            let digits = |at| number(l, at).map_or(0, |n| (n as usize).min(8));
            write_frame(&mut out, f, digits(2), digits(3));
        }
        give_text(l, &out)
    }
}

/// Of a skeleton: the frame it stands at, a list of its bones' properties, each after the bone it hangs on, and for each the
/// place of that one in the list, 0 for none, and below 0 by one more if another bone after it has its name. The name of each
/// bone and by how much it has moved from where it is with no move on it, one after the other with a comma between.
unsafe fn write_posed(l: State, first: c_int, out: &mut Vec<u8>) {
    unsafe {
        let Some(base) = crate::frame(l, first) else {
            return;
        };
        let field = |name: &CStr| {
            lua_rawgetfield(l, -1, name.as_ptr());
            let f = crate::frame(l, -1).copied();
            lua_settop(l, -2);
            f
        };
        let mut stand: Vec<(Frame, Frame)> = Vec::with_capacity(32);
        let mut begun = false;
        for k in 1.. {
            if lua_rawgeti(l, first + 1, k) != TABLE {
                lua_settop(l, -2);
                break;
            }
            lua_rawgeti(l, first + 2, k);
            let up = number(l, -1).unwrap_or(0.) as i32;
            lua_settop(l, -2);
            let (up, hidden) = if up < 0 { (-up - 1, true) } else { (up, false) };
            let (on, still) = match up {
                0 => (*base, *base),
                up => stand[up as usize - 1],
            };
            let (own, moved) = (field(c"CFrame"), field(c"Transform"));
            let (at, rest) = match own {
                Some(own) => (on.times(&own), still.times(&own)),
                None => (on, still),
            };
            let at = moved.map_or(at, |moved| at.times(&moved));
            stand.push((at, rest));
            if !hidden {
                if begun {
                    out.push(b',');
                }
                begun = true;
                lua_rawgetfield(l, -1, c"Name".as_ptr());
                out.extend(text(l, -1).unwrap_or(b"?"));
                lua_settop(l, -2);
                out.push(b' ');
                // About the world's middle. Of a man 700 metres from there, one more in the fourth place of a turn is 7 cm.
                write_frame(out, &at.times(&rest.inverse()), 4, 8);
            }
            lua_settop(l, -2);
        }
    }
}

/// `rivet_native.told.posed(base, bones, ups)`: as text.
unsafe extern "C-unwind" fn posed(l: State) -> c_int {
    unsafe {
        let mut out = Vec::with_capacity(4096);
        write_posed(l, 1, &mut out);
        give_text(l, &out)
    }
}

/// `rivet_native.told.tell(...)`: one line for `swap`, texts and numbers with a tab between.
unsafe extern "C-unwind" fn tell(l: State) -> c_int {
    unsafe {
        let n = lua_gettop(l);
        TOLD.with_borrow_mut(|told| {
            for k in 1..=n {
                match number(l, k) {
                    Some(x) => _ = write!(told, "{x}"),
                    None => told.extend(text(l, k).unwrap_or(b"?")),
                }
                told.push(if k < n { b'\t' } else { b'\n' });
            }
        });
    }
    0
}
/// `rivet_native.told.tell_posed(kind, id, base, bones, ups)`: the same with the bones of a figure.
unsafe extern "C-unwind" fn tell_posed(l: State) -> c_int {
    unsafe {
        let id = number(l, 2).unwrap_or(0.);
        TOLD.with_borrow_mut(|told| {
            told.extend(text(l, 1).unwrap_or(b"?"));
            _ = write!(told, "\t{id}\t");
            write_posed(l, 3, told);
            told.push(b'\n');
        });
    }
    0
}

/// For so long after each frame the game does what it otherwise would in the middle of one (`rivet_rests`), even if the window has
/// answered already: a machine that has no time left would never get its machine code.
const LEAST: Duration = Duration::from_micros(500);

/// Whether the next line has begun to come in. Where that can't be known it has, so nobody waits for us.
#[cfg(unix)]
fn answered() -> bool {
    #[repr(C)]
    struct Asked {
        file: c_int,
        what: i16,
        is: i16,
    }
    unsafe extern "C" {
        fn poll(asked: *mut Asked, count: std::ffi::c_ulong, wait: c_int) -> c_int;
    }
    let mut stdin = Asked {
        file: 0,
        what: 1,
        is: 0,
    };
    unsafe { poll(&raw mut stdin, 1, 0) != 0 }
}
#[cfg(windows)]
fn answered() -> bool {
    use std::ffi::c_void;
    use std::os::windows::io::AsRawHandle;
    unsafe extern "system" {
        fn PeekNamedPipe(
            pipe: *mut c_void,
            into: *mut c_void,
            size: u32,
            read: *mut u32,
            there: *mut u32,
            left: *mut u32,
        ) -> i32;
    }
    let (none, mut there) = (std::ptr::null_mut(), 0);
    let peeked = unsafe {
        PeekNamedPipe(
            std::io::stdin().as_raw_handle(),
            none,
            0,
            none.cast(),
            &raw mut there,
            none.cast(),
        )
    };
    peeked == 0 || there > 0
}

/// `rivet_native.told.swap(plays)`: sends all that was told, and gives the next line that comes in, or nothing once nobody is
/// there any more. For a game that somebody plays in a window (`tools/window.py`): what is seen goes out after each frame, and
/// what the hands did comes in. With `plays`, what would hold up the next frame is done between the two (`rivet_rests`). It
/// speaks where errors do, since what the game prints waits in Luau's own output until that is full.
unsafe extern "C-unwind" fn swap(l: State) -> c_int {
    let mut line = String::new();
    let plays = unsafe { lua_toboolean(l, 1) } != 0;
    let got = TOLD.with_borrow_mut(|told| {
        let said = std::io::stderr().write_all(told);
        told.clear();
        let began = Instant::now();
        while plays
            && unsafe { rivet_rests(l, 0.0002) } != 0
            && (began.elapsed() < LEAST || !answered())
        {}
        said.and_then(|()| std::io::stdin().lock().read_line(&mut line))
    });
    unsafe {
        if matches!(got, Ok(n) if n > 0) {
            give_text(l, line.trim_end().as_bytes())
        } else {
            lua_pushnil(l);
            1
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn writes_as_c_does() {
        let mut dice = 7_u64;
        let mut some = vec![
            0.,
            -0.,
            0.5,
            -0.5,
            1.5,
            2.5,
            0.125,
            0.0625,
            1e-9,
            -1e-9,
            999.9995,
            1e30,
            -7e7,
            f64::INFINITY,
        ];
        for k in 0..200_000 {
            dice = dice
                .wrapping_mul(6_364_136_223_846_793_005)
                .wrapping_add(1_442_695_040_888_963_407);
            let share = f64::from((dice >> 32) as u32) / f64::from(u32::MAX) * 2. - 1.;
            some.push(f64::from((share * [1., 40., 3000., 1e5][k % 4]) as f32));
        }
        for x in some {
            for digits in [0, 3, 4, 8] {
                let mut out = vec![];
                fixed(&mut out, x, digits);
                assert_eq!(String::from_utf8(out).unwrap(), format!("{x:.digits$}"));
            }
        }
    }
}

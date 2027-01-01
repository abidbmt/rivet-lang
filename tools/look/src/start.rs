//! How a packed game (`pack.rs`) comes up on somebody's machine, where nobody sees what goes wrong. The program starts itself once
//! more and watches that one. Each step of it stands in `<name>.start.txt` beside the program before the next one begins, and
//! if it crashes before its first picture, it is tried in the other ways of `WAYS`. So it never ends without a word, and who made
//! it can read how far it came.

use std::fs::File;
use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::Mutex;

/// Says to the second program that it is the one that plays, and in which way.
const PLAYS: &str = "ANVIL_PLAYS";
/// The ways in which it is tried, each after a crash of the one before: what somebody reads of it, and what is set for it.
const WAYS: [(&str, &[(&str, &str)]); 3] = [
    ("as it is", &[]),
    // Programs that lay something over each game, such as a counter or a recorder, come in between it and the card.
    (
        "without what other programs lay over a game",
        &[("VK_LOADER_LAYERS_DISABLE", "~implicit~")],
    ),
    (
        "in a window, without them",
        &[
            ("VK_LOADER_LAYERS_DISABLE", "~implicit~"),
            ("ANVIL_SMALL", "1"),
        ],
    ),
];
/// What `step` writes once somebody sees the game.
pub const SEEN: &str = "the first picture";

static STEPS: Mutex<Option<File>> = Mutex::new(None);

fn beside() -> Result<PathBuf, String> {
    let own = std::env::current_exe().map_err(|e| e.to_string())?;
    Ok(own.with_extension("start.txt"))
}

/// Writes down that it has come so far. Without the file, as in a game that nobody packed, it does nothing.
pub fn step(what: &str) {
    if let Some(file) = STEPS.lock().unwrap_or_else(|e| e.into_inner()).as_mut() {
        let _ = writeln!(file, "{what}");
    }
    // `look.yml` asks for a crash, to see what somebody would get to read of it. The last way comes up.
    #[cfg(windows)]
    if std::env::var("ANVIL_CRASH").is_ok_and(|at| at == what)
        && std::env::var_os("ANVIL_SMALL").is_none()
    {
        crash::now();
    }
}

/// Whether this is the program that somebody started, and not the one that it starts itself. That one plays from here on.
pub fn first() -> bool {
    if std::env::var_os(PLAYS).is_none() {
        return true;
    }
    if let Ok(path) = beside() {
        let file = File::options().append(true).open(path);
        *STEPS.lock().unwrap() = file.ok();
    }
    #[cfg(windows)]
    crash::watch();
    false
}

/// Starts itself to play, and again in another way if that one crashes before anybody has seen the game.
pub fn watched(folder: &Path) -> Result<(), String> {
    let (own, steps) = (
        std::env::current_exe().map_err(|e| e.to_string())?,
        beside()?,
    );
    // Beside a program that lies where nobody may write there is no file, and it plays all the same.
    let _ = std::fs::write(&steps, format!("unpacked into {}\n", folder.display()));
    let read = || std::fs::read_to_string(&steps).unwrap_or_default();
    let write = |what: &str| {
        let file = File::options().append(true).open(&steps);
        let _ = file.and_then(|mut file| writeln!(file, "{what}"));
    };
    for (way, set) in WAYS {
        let before = read().len();
        write(&format!("-- {way}"));
        let ended = Command::new(&own)
            .args(std::env::args_os().skip(1))
            .env(PLAYS, "1")
            .envs(set.iter().copied())
            .status()
            .map_err(|e| format!("It can't start itself: {e}"))?;
        // It has said itself why, in a box.
        if matches!(ended.code(), Some(0 | 1)) {
            return Ok(());
        }
        write(&format!("it crashed: {ended}"));
        if read()[before..].lines().any(|line| line == SEEN) {
            return Err(format!(
                "The game crashed: {ended}\n\nWhat it did stands in {}.",
                steps.display()
            ));
        }
    }
    Err(format!(
        "The game doesn't start here. It was tried in {} ways, and this is how far it came:\n\n{}\nThis stands in {} too.",
        WAYS.len(),
        read(),
        steps.display()
    ))
}

/// What a crash leaves behind: which one, and in whose file. Nothing else would say whether it was ours, the card's or that of
/// another program which looks into each game.
#[cfg(windows)]
mod crash {
    use std::ffi::c_void;

    #[repr(C)]
    struct Record {
        code: u32,
        flags: u32,
        inner: *const Record,
        address: *const c_void,
    }

    #[repr(C)]
    struct Pointers {
        record: *const Record,
        context: *const c_void,
    }

    #[link(name = "kernel32")]
    unsafe extern "system" {
        fn SetUnhandledExceptionFilter(
            to: unsafe extern "system" fn(*const Pointers) -> i32,
        ) -> *const c_void;
        fn GetModuleHandleExW(flags: u32, of: *const c_void, to: *mut *const c_void) -> i32;
        fn GetModuleFileNameW(module: *const c_void, name: *mut u16, long: u32) -> u32;
    }

    pub fn watch() {
        unsafe { SetUnhandledExceptionFilter(crashed) };
    }

    pub fn now() {
        unsafe { std::ptr::null_mut::<u8>().write_volatile(0) };
    }

    unsafe extern "system" fn crashed(what: *const Pointers) -> i32 {
        // Windows hands over what it has just filled in.
        let record = unsafe { &*(*what).record };
        let (mut module, mut name) = (std::ptr::null(), [0; 260]);
        // By an address in it, and without holding on to it.
        let long = unsafe {
            GetModuleHandleExW(4 | 2, record.address, &mut module);
            GetModuleFileNameW(module, name.as_mut_ptr(), 260) as usize
        };
        super::step(&format!(
            "crash {:#010x} in {} at {:#x}",
            record.code,
            String::from_utf16_lossy(&name[..long]),
            record.address as usize - module as usize
        ));
        // As it would have ended without us, so that Windows writes it down as well.
        0
    }
}

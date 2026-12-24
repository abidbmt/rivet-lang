//! How things move and what a hit shows: `tests/moment/`. `spring/` holds
//! `rivet.spring` against its law, at 30 and at 240 frames a second, and `effect/`
//! what `rivet.effect` shows, in which frame, and what goes first. And
//! `rivet.camera`, in `tests/camera/`, past all that makes a camera jump.

use std::path::{Path, PathBuf};
use std::process::Command;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn luau_binary() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return p.into();
    }
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    home.join(version.trim()).join("build/luau")
}

fn passes(folder: &str) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["test", folder])
        .current_dir(repo())
        .env("RIVET_LUAU", luau_binary())
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}{}",
        String::from_utf8_lossy(&out.stderr),
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn motion_is_the_same_at_any_frame_rate() {
    passes("tests/moment/spring");
}

#[test]
fn a_hit_is_one_moment() {
    passes("tests/moment/effect");
}

#[test]
fn a_camera_never_cuts_and_is_never_in_a_wall() {
    passes("tests/camera");
}

//! What a player waits for before a game's first picture, `rivet.loading`:
//! `tests/loading/` builds a small world in the dark, once to its end and once
//! without one. In `tests/loading-late/` an earlier file holds up a later one,
//! and `tests/mesh/` makes forty shapes where eight fit, `rivet.mesh`.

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

fn passes(game: &str) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["test", game])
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
fn dark_until_all_is_there_and_never_for_ever() {
    passes("tests/loading");
}

#[test]
fn dark_for_what_a_file_held_up_loads() {
    passes("tests/loading-late");
}

#[test]
fn every_mesh_a_game_makes_has_its_turn() {
    passes("tests/mesh");
}

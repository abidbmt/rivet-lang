//! What a game asks of a player in their first minutes, `rivet.goals`: `tests/goals/`
//! plays every goal in any order from old saves of every kind, near the server and
//! far from it.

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

fn passes(flags: &[&str]) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["test", "tests/goals"])
        .args(flags)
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
fn every_goal_in_any_order_from_old_saves() {
    passes(&[]);
}

#[test]
fn far_from_the_server() {
    passes(&["--ping", "150", "--loss", "2"]);
}

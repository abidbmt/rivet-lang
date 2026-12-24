//! `rivet.car`, the car every game shares: `tests/car/` plays it on Rivet's
//! stand-in server. `rivet test tests/car/world --roblox` plays it in
//! Roblox's real world.

use std::path::{Path, PathBuf};
use std::process::Command;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

fn luau_binary() -> PathBuf {
    if let Ok(path) = std::env::var("RIVET_LUAU") {
        return PathBuf::from(path);
    }
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    home.join(version.trim()).join("build/luau")
}

fn passes(args: &[&str]) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(args)
        .current_dir(repo())
        .env("RIVET_LUAU", luau_binary())
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "rivet {}:\n{}{}",
        args.join(" "),
        String::from_utf8_lossy(&out.stderr),
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn five_cars_alone() {
    passes(&["test", "tests/car/alone"]);
}

#[test]
fn engines_against_their_papers() {
    passes(&["test", "tests/car/engine"]);
}

/// The guide's game, 100 ms away, with 2 of 100 messages lost.
#[test]
fn a_game_of_cars() {
    passes(&["test", "--ping", "100", "--loss", "2", "tests/car/game"]);
}

#[test]
fn a_driver_far_away() {
    if std::env::var_os("RIVET_LONG").is_some() {
        passes(&["test", "tests/car/pair"]);
    }
}

/// Only a real server has what these drive over.
#[test]
fn the_real_world_compiles() {
    passes(&["check", "tests/car/world"]);
    passes(&["check", "tests/car/beside"]);
}

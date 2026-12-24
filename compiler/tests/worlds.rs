//! `rivet.worlds`, what people build and find again the next evening:
//! `tests/worlds/` has the storm, whose pretend Roblox fails, stalls and
//! crashes while players build and trade, and counts what was lost or doubled.
//!
//! `python3 tests/worlds/run.py storms 1000` runs as many as wanted.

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

fn said(command: &mut Command) -> (bool, String) {
    let out = command.output().unwrap();
    let said = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    (out.status.success(), said.replace("\r\n", "\n"))
}

/// A game of `tests/worlds/` as a function of what Roblox gives it.
fn game(folder: &Path, from: &str, name: &str) -> String {
    let folder = folder.join(from);
    std::fs::create_dir_all(&folder).unwrap();
    std::fs::copy(
        repo().join("tests/worlds").join(from).join("main.rivet"),
        folder.join("main.rivet"),
    )
    .unwrap();
    let (built, text) = said(
        Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("build")
            .arg(&folder),
    );
    assert!(built, "{text}");
    format!(
        "local function {name}(game, workspace, Instance, task, os, DateTime, Enum, Vector3, typeof, math, print, warn)\n{}\nend\n",
        std::fs::read_to_string(folder.join("build/luau/main.luau")).unwrap()
    )
}

fn holds(mode: &str, first: u32, last: u32) {
    let folder = std::env::temp_dir().join(format!("rivet-worlds-{mode}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&folder);
    let whole = format!(
        "{}{}{}",
        game(&folder, "judge", "program"),
        game(&folder, "older", "older"),
        std::fs::read_to_string(repo().join("tests/worlds/storm.luau")).unwrap()
    );
    let file = folder.join("storm.luau");
    std::fs::write(&file, whole).unwrap();
    let (_, text) = said(Command::new(luau_binary()).arg("-O2").arg(&file).args([
        "-a",
        mode,
        &first.to_string(),
        &last.to_string(),
    ]));
    assert!(
        text.trim_end().ends_with("all passed"),
        "{mode} {first} to {last}:\n{}",
        &text[text.len().saturating_sub(4000)..]
    );
    std::fs::remove_dir_all(&folder).unwrap();
}

/// Four players, servers that crash and close, a store that refuses, stalls,
/// and says that it failed after it wrote.
#[test]
fn storms_lose_nothing_and_double_nothing() {
    let last = if std::env::var_os("RIVET_LONG").is_some() {
        400
    } else {
        25
    };
    holds("storms", 1, last);
}

/// One evening, over and over, the plug pulled one step later each time.
#[test]
fn a_plug_pulled_at_any_step_loses_nothing() {
    holds("plug", 1, 1);
}

/// A store that takes nothing for twenty minutes, an older game that doesn't
/// know every kind, and a square written by a newer one.
#[test]
fn a_full_store_and_an_older_game() {
    holds("edges", 1, 1);
}

/// Walls, crates and wrecks as a game writes them, with its tests.
#[test]
fn a_camp() {
    let (passed, text) = said(
        Command::new(env!("CARGO_BIN_EXE_rivet"))
            .args(["test", "tests/worlds/camp"])
            .current_dir(repo())
            .env("RIVET_LUAU", luau_binary()),
    );
    assert!(passed && text.contains("5 passed, 0 failed"), "{text}");
}

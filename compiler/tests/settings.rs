//! What each player sets for themselves, `rivet.settings`: `tests/settings/` changes
//! every kind of row and comes back to it, near the server and far from it. And the
//! machine they sit at, `$RIVET_PLAYER`.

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
        .args(["test", "tests/settings"])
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
fn each_row_changes_the_game_and_is_kept() {
    passes(&[]);
}

#[test]
fn far_from_the_server() {
    passes(&["--ping", "150", "--loss", "2"]);
}

#[test]
fn a_player_sits_at_the_machine_that_was_asked_for() {
    let said = |machine: &str| {
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .args(["test", "tests/settings", "--verbose", "--only"])
            .arg("a player's screen, frames and wish")
            .current_dir(repo())
            .env("RIVET_LUAU", luau_binary())
            .env("RIVET_PLAYER", machine)
            .output()
            .unwrap();
        format!(
            "{}{}",
            String::from_utf8_lossy(&out.stderr),
            String::from_utf8_lossy(&out.stdout)
        )
    };
    for (machine, line) in [
        (
            "",
            "1280 x 720, about 60 frames a second, less movement: false",
        ),
        (
            "frames=30, screen=844x390, calm",
            "844 x 390, about 30 frames a second, less movement: true",
        ),
        (
            "frames=20",
            "1280 x 720, about 20 frames a second, less movement: false",
        ),
        ("frames=0", "and not `frames=0`"),
        ("slow", "and not `slow`"),
    ] {
        let said = said(machine);
        assert!(said.contains(line), "{machine}: {said}");
    }
}

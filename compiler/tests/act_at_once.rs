//! `rivet.act`, the library for what a player does at once: `tests/act-at-once/`
//! has the sword fight, the car, the page's game and the library's own edges,
//! each on a perfect network and on one with 150 ms and 2% lost.
//!
//! `tests/others/` has how other players are drawn, on a network of its own.
//!
//! The car takes half a minute, so it runs on main alone (`RIVET_LONG`).

use std::path::{Path, PathBuf};
use std::process::Command;

const PERFECT: &[&str] = &[];
const LATE: &[&str] = &["--ping", "150", "--loss", "2"];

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

/// Runs `rivet test <network> tests/act-at-once/<game>`: whether it passed,
/// and all it said.
fn play(network: &[&str], game: &str) -> (bool, String) {
    play_at(network, &format!("tests/act-at-once/{game}"))
}

fn play_at(network: &[&str], path: &str) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("test")
        .args(network)
        .arg(path)
        .current_dir(repo())
        .env("RIVET_LUAU", luau_binary())
        .output()
        .unwrap();
    let said = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stderr),
        String::from_utf8_lossy(&out.stdout)
    );
    (out.status.success(), said.replace("\r\n", "\n"))
}

fn passes(network: &[&str], game: &str) {
    let (passed, said) = play(network, game);
    assert!(passed, "{game} with {network:?}:\n{said}");
}

#[test]
fn the_fight() {
    passes(PERFECT, "fight");
}

#[test]
fn the_fight_on_a_bad_network() {
    passes(LATE, "fight");
}

#[test]
fn the_library_and_the_game_on_its_page() {
    passes(PERFECT, "edges");
    passes(PERFECT, "dash");
    passes(LATE, "dash");
}

#[test]
fn the_car() {
    if std::env::var_os("RIVET_LONG").is_some() {
        passes(PERFECT, "car");
    }
}

/// `tests/others`, the drawing of other players: how close and how even, and
/// that nothing pops.
#[test]
fn others_move_smoothly() {
    let (passed, said) = play_at(PERFECT, "tests/others");
    assert!(passed, "{said}");
}

/// Steps that are wrong on purpose: `careful` stops two, and an error in the
/// other two stops neither the steps of the other things nor the screen.
#[test]
fn wrong_steps_are_told() {
    let (passed, said) = play(PERFECT, "stops");
    assert!(!passed && said.contains("0 passed, 4 failed"), "{said}");
    for part in [
        "gave another `near.x`",
        "a step on a player's side changed `near.x` of thing 2",
        "the three did 59, 60 and 60 steps",
        "her screen went on: true",
    ] {
        assert!(said.contains(part), "no `{part}` in:\n{said}");
    }
}

/// Each game is a project of its own, so each has the test network's file.
#[test]
fn the_network_is_one_file() {
    let of = |game: &str| {
        std::fs::read_to_string(repo().join(format!("tests/act-at-once/{game}/wire.rivet")))
            .unwrap()
    };
    assert!(of("car") == of("fight") && of("edges") == of("fight"));
}

/// `framework/act.md` shows the game that `dash` runs, word for word.
#[test]
fn the_page_shows_the_game_that_runs() {
    let read = |path: &str| {
        std::fs::read_to_string(repo().join(path))
            .unwrap()
            .replace("\r\n", "\n")
    };
    let game = read("tests/act-at-once/dash/runners.rivet");
    assert!(read("framework/act.md").contains(game.trim_end()));
}

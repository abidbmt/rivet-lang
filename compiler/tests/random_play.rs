//! `rivet test --random`: a game with faults its own test doesn't find plays
//! itself, a play by its number goes the same way every time, and what it
//! finds is cut down to a test. `tests/random-play/` has the game.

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

fn rivet(args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(args)
        .current_dir(repo())
        .env("RIVET_LUAU", luau_binary())
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&out.stdout).replace("\r\n", "\n");
    (out.status.success(), said)
}

const GAME: &str = "tests/random-play/faults.rivet";

/// What a play printed, less how long it took on this machine.
fn found(said: &str) -> String {
    said.lines()
        .filter(|l| {
            !l.contains(" played itself ")
                && !l.contains("found after")
                && !l.contains("on this machine")
        })
        .collect::<Vec<_>>()
        .join("\n")
}

#[test]
fn a_play_finds_what_the_games_own_test_does_not() {
    let (passed, said) = rivet(&["test", GAME]);
    assert!(passed, "{said}");

    let (passed, said) = rivet(&["test", "--random", "--play", "1", "--players", "3", GAME]);
    assert!(!passed, "{said}");
    assert!(said.contains("fault 1:"), "{said}");
    assert!(said.contains("faults.rivet:19"), "{said}");
    assert!(said.contains("a test that fails the same way"), "{said}");
    assert!(said.contains("choose(ana, "), "{said}");
    assert!(said.contains("`visits` at faults.rivet:9"), "{said}");
    // The same number is the same play.
    let (_, again) = rivet(&["test", "--random", "--play", "1", "--players", "3", GAME]);
    assert_eq!(found(&said), found(&again));
}

#[test]
fn a_game_whose_top_loop_never_ends_starts_its_tests() {
    let (passed, said) = rivet(&["test", "tests/random-play/top-loop.rivet"]);
    assert!(passed && said.contains("ok    rounds go on"), "{said}");
    let (passed, said) = rivet(&["test", "tests/random-play/top-wait.rivet"]);
    assert!(
        !passed && said.contains("top-wait.rivet:4: the game's top lines still run"),
        "{said}"
    );
}

#[test]
fn a_test_whose_side_stopped_is_not_ok() {
    let (passed, said) = rivet(&["test", "tests/random-play/stopped-side.rivet"]);
    assert!(passed && said.contains("part  a player comes"), "{said}");
    assert!(
        said.contains("1 test: 0 passed, 0 failed, 1 in part"),
        "{said}"
    );
}

#[test]
fn a_player_points_at_what_is_close_by() {
    let game = "tests/random-play/close-by.rivet";
    // Not every play picks the tree three times.
    let said = (1..=12)
        .map(|n| rivet(&["test", "--random", "--play", &n.to_string(), game]))
        .find(|(passed, _)| !passed)
        .expect("a play that picks the tree bare")
        .1;
    assert!(said.contains("no apple for "), "{said}");
    // Whoever finds it bare, it is one fault.
    assert!(!said.contains("fault 2:"), "{said}");
}

#[test]
fn both_sides_know_the_same_in_a_sound_game() {
    let game = "tests/random-play/two-sides.rivet";
    let (passed, said) = rivet(&["test", "--random", "--play", "1", "--players", "4", game]);
    assert!(passed && said.contains("no faults"), "{said}");
}

#[test]
fn what_is_earned_after_the_last_save_is_a_fault() {
    let game = "tests/random-play/late-save.rivet";
    let (passed, said) = rivet(&["test", game]);
    assert!(passed, "{said}");

    let (passed, said) = rivet(&["test", "--random", "--play", "1", "--players", "3", game]);
    assert!(!passed, "{said}");
    assert!(said.contains("so this change is lost"), "{said}");
    assert!(said.contains("late-save.rivet:15"), "{said}");
}

#[test]
fn a_machine_that_stands_still_gives_a_long_frame() {
    let game = "tests/random-play/long-frame.rivet";
    let (passed, said) = rivet(&["test", game]);
    assert!(passed, "{said}");

    let (passed, said) = rivet(&["test", "--random", "--play", "1", "--players", "2", game]);
    assert!(!passed, "{said}");
    assert!(said.contains("long-frame.rivet:9"), "{said}");
}

#[test]
fn an_hour_in_one_go_says_what_never_stops_growing() {
    let hour = |game: &str| {
        rivet(&[
            "test",
            "--random",
            "--minutes",
            "46",
            "--players",
            "2",
            game,
        ])
    };
    let (passed, said) = hour("tests/random-play/grows.rivet");
    assert!(!passed, "{said}");
    assert!(said.contains("`marks` at grows.rivet:4: "), "{said}");
    assert!(said.contains("more of Part \"Mark\""), "{said}");
    for game in ["steady", "left"] {
        let (passed, said) = hour(&format!("tests/random-play/{game}.rivet"));
        assert!(passed && said.contains("no faults"), "{said}");
        // The least the server held at once, early and late. A table of the
        // test server that has doubled makes it a third more in some plays;
        // each fault these two are for made it 1.9 times as much or more.
        let least = |from: f64, to: f64| {
            said.lines()
                .map(|l| {
                    l.split_whitespace()
                        .map_while(|w| w.parse().ok())
                        .collect::<Vec<f64>>()
                })
                .filter(|row| row.len() > 4 && row[0] >= from && row[0] <= to)
                .map(|row| row[3])
                .fold(f64::MAX, f64::min)
        };
        let (early, late) = (least(6.0, 16.0), least(36.0, 46.0));
        assert!(
            late < early * 1.6,
            "{game}: {early} MB, then {late} MB\n{said}"
        );
    }
}

/// A game whose screens follow the clock and loop: the runtime's part for
/// them runs in a play too.
#[test]
fn a_game_with_moving_screens_plays_itself() {
    let (passed, said) = rivet(&[
        "test",
        "--random",
        "--play",
        "1",
        "--players",
        "2",
        "tests/hidden",
    ]);
    assert!(passed, "{said}");
}

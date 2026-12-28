//! `rivet.act`, the library for what a player does at once: `tests/act-at-once/`
//! has the sword fight, the car, the page's game and the library's own edges,
//! each on a perfect network and on one with 150 ms and 2% lost.
//!
//! `tests/others/` has how other players are drawn, on a network of its own.
//!
//! `tests/act-attack/` has the faults the library once had, and random games on
//! random networks: a fixed few here, new ones each night.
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
    passes(PERFECT, "since");
    passes(PERFECT, "hands");
    passes(PERFECT, "kept");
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

/// `tests/own-hands`, a player's own keys and where they look.
#[test]
fn a_players_own_hands() {
    let (passed, said) = play_at(LATE, "tests/own-hands");
    assert!(passed, "{said}");
}

/// `tests/witness`, the last minutes played again: what a scene shows against
/// what was there, and against what a screen drew.
#[test]
fn the_last_minutes_play_again() {
    let (passed, said) = play_at(PERFECT, "tests/witness");
    assert!(passed, "{said}");
}

/// `tests/here`, the key that keeps a moment: what the game prints is opened by `tools/here.py`, which plays the same
/// moment again. It ends where it did, the eye stands where it stood, and no player's name is in it.
#[test]
fn a_kept_moment_plays_again() {
    let (passed, said) = play_at(&["--verbose", "--ping", "100"], "tests/here");
    assert!(passed, "{said}");

    let folder = std::env::temp_dir().join(format!("rivet-here-{}", std::process::id()));
    std::fs::create_dir_all(&folder).unwrap();
    let log = folder.join("log.txt");
    std::fs::write(&log, said).unwrap();
    let open = |args: &[&str]| {
        let out = Command::new("python3")
            .arg(repo().join("tools/here.py"))
            .arg(&log)
            .args(args)
            .args(["--no-film", "--game", "tests/here"])
            .arg("--out")
            .arg(&folder)
            .current_dir(repo())
            .env("RIVET", env!("CARGO_BIN_EXE_rivet"))
            .env("RIVET_LUAU", luau_binary())
            .output()
            .expect("python3 runs it");
        let said = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
        assert!(out.status.success(), "{said}");
        std::fs::read_to_string(folder.join("told.txt")).unwrap()
    };
    let told = open(&["--open", "last", "--today"]);
    for part in [
        "told [\"Hopped\", 1]",
        "runs beside you",
        "0 of them came out otherwise",
        "the camera was compared in 18 seconds",
    ] {
        assert!(told.contains(part), "no `{part}` in:\n{told}");
    }
    assert!(!told.contains("the camera is up to"), "{told}");
    assert!(!told.contains("Ana") && !told.contains("Ben"), "{told}");

    // The same seconds, out of the whole run.
    let told = open(&["--at", "15"]);
    for part in [
        "seconds of the whole run",
        "at     15 60 frames",
        "told [\"Hopped\", 1]",
        "As it went, whatever the rules say",
        "the camera was compared in 1",
    ] {
        assert!(told.contains(part), "no `{part}` in:\n{told}");
    }
    assert!(!told.contains("the camera is up to"), "{told}");
    std::fs::remove_dir_all(&folder).unwrap();
}

/// `tests/act-attack/short`: the faults that were found by attacking it.
#[test]
fn faults_it_once_had() {
    let (passed, said) = play_at(PERFECT, "tests/act-attack/short");
    assert!(passed, "{said}");
}

/// `tests/act-attack/waits`: what waits for a player's hands leaves everybody and everything else alone.
#[test]
fn waiting_for_hands() {
    let (passed, said) = play_at(PERFECT, "tests/act-attack/waits");
    assert!(passed, "{said}");
}

/// `tests/act-attack/lies`: a machine that lies gains no more than the page says.
#[test]
fn a_machine_that_lies() {
    let (passed, said) = play_at(PERFECT, "tests/act-attack/lies");
    assert!(passed, "{said}");
}

/// `tests/act-attack/values`: random values, sent as what changed in them.
#[test]
fn random_values() {
    let (passed, said) = play_at(PERFECT, "tests/act-attack/values");
    assert!(passed, "{said}");
}

/// `tests/act-attack/games`, the first 60. `hunt.py` there plays others, and
/// cuts one that goes wrong down.
#[test]
fn random_games() {
    let (passed, said) = play_at(PERFECT, "tests/act-attack/games");
    assert!(passed, "{said}");
}

/// What is wrong on purpose: `careful` stops two steps, an error in two others
/// stops neither the steps of the other things nor the screen, and one in the
/// game's own sound doesn't stop the message it came with.
#[test]
fn wrong_steps_are_told() {
    let (passed, said) = play(PERFECT, "stops");
    assert!(!passed && said.contains("0 passed, 8 failed"), "{said}");
    for part in [
        "gave another `near.x`",
        "a step on a player's side changed `near.x` of thing 2",
        "the three did 59, 60 and 60 steps",
        "her screen went on: true",
        "her screen has 1 of 1 things, and x is 5 of 5",
        "the others were 2 steps behind at most, and 0 are wrong once it is over",
        "what the server alone knew was wrong for 1 step",
        "while hers waited long, the others did 200 steps of 200",
    ] {
        assert!(said.contains(part), "no `{part}` in:\n{said}");
    }
}

/// The nightly hunt and the planted mistakes replace lines of the library, so a change of those lines says so
/// here, and not in the night.
#[test]
fn the_hunt_and_the_mistakes_find_their_lines() {
    for call in [
        "act-at-once/library_mistakes.py --lines",
        "others/mistakes.py --lines",
        "act-attack/hunt.py --first 40 --games 2 --jobs 1",
    ] {
        let mut words = call.split(' ');
        let out = Command::new("python3")
            .arg(repo().join("tests").join(words.next().unwrap()))
            .args(words)
            .env("RIVET", env!("CARGO_BIN_EXE_rivet"))
            .output()
            .expect("python3 runs it");
        assert!(
            out.status.success(),
            "{call}:\n{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
    }
}

/// Each game is a project of its own, so each has the test network's file.
#[test]
fn the_network_is_one_file() {
    let of = |game: &str| {
        std::fs::read_to_string(repo().join(format!("tests/{game}/wire.rivet"))).unwrap()
    };
    for game in [
        "act-at-once/car",
        "act-at-once/edges",
        "act-at-once/hands",
        "act-at-once/since",
        "act-at-once/kept",
        "act-attack/short",
        "act-attack/lies",
        "car/pair",
        "car/beside",
    ] {
        assert!(of(game) == of("act-at-once/fight"), "{game}");
    }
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

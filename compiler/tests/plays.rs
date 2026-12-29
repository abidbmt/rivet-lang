//! A game plays itself for a while (`rivet test --random`), so that green
//! checks mean a game can be played: its own tests passed on the day when
//! every game stopped on the player's side, twelve seconds into a play.
//!
//! The crypt always, and each big game that a pull request changes
//! (`RIVET_LONG=farm,crypt`), also by a kit it wears or a file it links to
//! (`RIVET_GAMES`); once a day all of them (`RIVET_LONG=every`).

use std::path::{Path, PathBuf};
use std::process::Command;

const GAMES: [&str; 7] = [
    "crypt", "depot", "evening", "farm", "flight", "racer", "road",
];

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

/// Whether a line of what a play said names a fault of the game, and not one
/// of the clock: GitHub's machine is slow, and others work on it.
fn is_fault(line: &str) -> bool {
    line.starts_with("fault ")
        && !line.contains(" take too long")
        && !line.contains(" takes too long")
}

#[test]
fn games_play_themselves_without_a_fault() {
    let long = std::env::var("RIVET_LONG").unwrap_or_default();
    let worn = std::env::var("RIVET_GAMES").unwrap_or_default();
    let changed: Vec<&str> = long.split(',').chain(worn.split(',')).collect();

    for game in GAMES {
        if game != "crypt" && long != "every" && !changed.contains(&game) {
            continue;
        }

        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .args(["test", "--random", "15s", "--from", "7", "--players", "2"])
            .arg(format!("examples/{game}"))
            .current_dir(repo())
            .output()
            .unwrap();
        let said = String::from_utf8_lossy(&out.stdout);
        assert!(
            said.contains(" played itself ") && !said.lines().any(is_fault),
            "examples/{game} at random:\n{said}{}",
            String::from_utf8_lossy(&out.stderr)
        );
    }
}

/// What the farm says of a fight of its bots, a number for each second.
fn sums(only: &str) -> Vec<String> {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["test", "examples/farm", "--verbose", "--only", only])
        .current_dir(repo())
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&out.stdout);
    assert!(
        out.status.success(),
        "{said}{}",
        String::from_utf8_lossy(&out.stderr)
    );
    said.lines()
        .filter_map(|line| line.trim().strip_prefix("SUM "))
        .map(str::to_string)
        .collect()
}

/// `tools/fights.py` stands on it: asking why a bot fell, many fights with
/// the same lucks, and what would have been.
#[test]
fn the_same_start_gives_the_same_fight() {
    let one = sums("whoever falls, one can ask why");
    let again = sums("whoever falls, one can ask why");
    assert!(one.len() >= 20 && one.len() == again.len(), "{one:?}");

    if let Some(at) = (0..one.len()).find(|&i| one[i] != again[i]) {
        panic!(
            "the same start gives another fight from second {} on: a bot's step reads the clock, \
             goes through a table by its own order, or draws from a `Random` that `begin_with` \
             in examples/farm/bots.rivet doesn't begin",
            at + 1
        );
    }

    let other = sums("a fight of bots, counted");
    assert_ne!(one[..other.len()], other[..], "another luck, another fight");
}

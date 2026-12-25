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

//! The liars of `tests/cheat/`, each played in its game: what a player gains
//! whose machine says what isn't so.
//!
//! They use the game's own files, so a pull request that changes a game plays
//! its liars (`RIVET_LONG=farm,crypt`), and main plays them all
//! (`RIVET_LONG=1`). The quick ones are always played. With RIVET_PART=2/4 this
//! is the second of four machines that share the games, one after another.

use std::path::{Path, PathBuf};
use std::process::Command;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

/// Whether this machine plays the liars of `game`.
fn ours(game: &str) -> bool {
    let Ok(part) = std::env::var("RIVET_PART") else {
        return true;
    };
    let (which, of) = part.split_once('/').expect("RIVET_PART is like 2/4");
    let (which, of): (usize, usize) = (which.parse().unwrap(), of.parse().unwrap());
    assert!(
        1 <= which && which <= of,
        "RIVET_PART is like 2/4, not {part}"
    );
    let mut games: Vec<_> = std::fs::read_dir(repo().join("tests/cheat"))
        .unwrap()
        .map(|e| e.unwrap().path())
        .filter(|p| p.extension().is_some_and(|x| x == "rivet"))
        .collect();
    games.sort();
    let place = games
        .iter()
        .position(|p| p.file_stem().unwrap() == game)
        .unwrap();
    place % of == which - 1
}

fn plays(game: &str, always: bool) {
    let long = std::env::var("RIVET_LONG").unwrap_or_default();
    if !always && long != "1" && long != "every" && !long.split([',', ' ', '\n']).any(|g| g == game)
    {
        return;
    }
    if !ours(game) {
        return;
    }
    let out = Command::new("python3")
        .arg(repo().join("tests/cheat/run.py"))
        .arg(game)
        .env("RIVET", env!("CARGO_BIN_EXE_rivet"))
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "tests/cheat/{game}.rivet uses the game's own files; `python3 tests/cheat/run.py {game}` plays it alone:\n{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn the_crypt() {
    plays("crypt", true);
}

#[test]
fn the_depot() {
    plays("depot", true);
}

#[test]
fn the_evening() {
    plays("evening", false);
}

#[test]
fn the_farm() {
    plays("farm", false);
}

#[test]
fn the_road() {
    plays("road", false);
}

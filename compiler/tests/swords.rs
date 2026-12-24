//! `rivet.moves`, `rivet.melee` and `rivet.turns`: `tests/swords/` has the
//! guide's sword fight, each rule on a server of the test's own, and then
//! played at two players' own keys, on a perfect network and on one with
//! 100 ms and 2% lost.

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

fn passes(network: &[&str]) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["test", "tests/swords"])
        .args(network)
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
fn a_sword_fight() {
    passes(&[]);
}

#[test]
fn the_same_on_a_bad_network() {
    passes(&["--ping", "100", "--loss", "2"]);
}

/// The guide shows the game that runs, word for word.
#[test]
fn the_guide_shows_this_game() {
    let read = |path: &str| std::fs::read_to_string(repo().join(path)).unwrap();
    let page = read("docs/guides/swords.md");
    for name in [
        "swords",
        "swordsman",
        "arena",
        "raiders",
        "keys",
        "view",
        "main",
    ] {
        let file = read(&format!("tests/swords/{name}.rivet"));
        let block = format!("```rivet\n-- {name}.rivet\n{}\n```", file.trim_end());
        assert!(
            page.contains(&block),
            "docs/guides/swords.md shows another {name}.rivet"
        );
    }
}

//! What `saved struct` does on servers that crash and over a data store that
//! fails: `tests/saving/storm.luau` runs many servers, each with a copy of
//! what the compiler writes for `tests/saving/main.rivet`, on one clock and
//! one store, and says what must hold.
//!
//! A run that finds something names the storm or the pull; the same numbers
//! play it again. On main alone (`RIVET_LONG`) there are more storms.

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

/// The Luau of a game in `tests/saving/` as a function called `name`, which
/// gives its saved struct to the storm.
fn game(dir: &Path, from: &str, name: &str) -> String {
    let dir = dir.join(name);
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::copy(
        repo().join("tests/saving").join(from),
        dir.join("main.rivet"),
    )
    .unwrap();
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("build")
        .arg(&dir)
        .env("RIVET_LUAU", luau_binary())
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let luau = std::fs::read_to_string(dir.join("build/luau/main.luau")).unwrap();
    let start = "rivet_saved_start({Purse})";
    assert!(luau.contains(start), "{from} starts its saves with {start}");
    format!(
        "local function {name}(game, Instance, task, os, DateTime, warn, print, Enum, expose)\n{}\nend\n",
        luau.replace(start, &format!("expose(Purse)\n{start}"))
    )
}

/// The storm's program: its games, then the storm.
fn program(dir: &Path) -> String {
    [
        game(dir, "main.rivet", "program"),
        game(dir, "older/main.rivet", "older"),
        game(dir, "newer/main.rivet", "newer"),
        std::fs::read_to_string(repo().join("tests/saving/storm.luau")).unwrap(),
    ]
    .concat()
}

fn holds(mode: &str, first: u32, last: u32) {
    let dir = std::env::temp_dir().join(format!("rivet-saving-{mode}-{}", std::process::id()));
    let text = program(&dir)
        .replace("{{MODE}}", mode)
        .replace("{{FIRST}}", &first.to_string())
        .replace("{{LAST}}", &last.to_string());
    let file = dir.join("storm.luau");
    std::fs::write(&file, text).unwrap();
    let out = Command::new(luau_binary())
        .arg("-O2")
        .arg(&file)
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&out.stdout);
    assert!(
        said.trim_end().ends_with("all passed"),
        "{mode} {first} to {last}:\n{said}{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn a_plug_pulled_at_any_step_loses_no_save() {
    holds("plug", 1, 1);
}

#[test]
fn storms_lose_no_save() {
    let last = if std::env::var_os("RIVET_LONG").is_some() {
        1200
    } else {
        120
    };
    holds("storms", 1, last);
}

/// Bodies that stay when their player leaves, each held by its server.
#[test]
fn storms_over_held_saves_lose_none() {
    let last = if std::env::var_os("RIVET_LONG").is_some() {
        600
    } else {
        60
    };
    holds("bodies", 1, last);
}

/// What a server asks of a save that another has, or nobody.
#[test]
fn storms_of_asks_do_each_once_or_never() {
    let last = if std::env::var_os("RIVET_LONG").is_some() {
        400
    } else {
        40
    };
    holds("asks", 1, last);
}

#[test]
fn a_store_that_fails_now_and_then_loses_no_save() {
    holds("mild", 1, 60);
}

/// One game's old servers and new ones over the same saves.
#[test]
fn an_older_server_writes_over_nothing_it_cannot_read() {
    holds("builds", 1, 1);
}

#[test]
fn storms_in_the_middle_of_an_update_lose_no_save() {
    let last = if std::env::var_os("RIVET_LONG").is_some() {
        1200
    } else {
        120
    };
    holds("updates", 1, last);
}

#[test]
fn studio_without_a_store_and_other_edges() {
    holds("edges", 1, 1);
}

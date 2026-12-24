//! `rivet.sector`, one front over several servers: `tests/sector/` has the
//! judge, whose pretend Roblox loses, doubles and delays messages and fails
//! one request in ten, and a front of three towns.
//!
//! `python3 tests/sector/run.py 1000` fights as many wars as wanted.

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

/// Four servers, twelve wars, and what the wars don't ask: how soon a change
/// is seen, how much it costs, and what a key put back by hand does.
#[test]
fn nothing_counts_twice_and_nothing_is_lost() {
    let folder = std::env::temp_dir().join(format!("rivet-sector-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&folder);
    std::fs::create_dir_all(&folder).unwrap();
    std::fs::copy(
        repo().join("tests/sector/judge/main.rivet"),
        folder.join("main.rivet"),
    )
    .unwrap();
    let (built, text) = said(
        Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("build")
            .arg(&folder),
    );
    assert!(built, "{text}");
    let game = std::fs::read_to_string(folder.join("build/luau/main.luau")).unwrap();
    let cloud = std::fs::read_to_string(repo().join("tests/sector/cloud.luau")).unwrap();
    let whole = folder.join("wars.luau");
    std::fs::write(
        &whole,
        format!(
            "local FROM, TO = 1, 12\nlocal SECONDS, FAULTS = nil, nil\n\
             local function rivet_game(game, workspace, task, Instance, typeof, Vector3, math, os, print, warn): any\n\
             {game}\nend\n{cloud}"
        ),
    )
    .unwrap();
    let (ran, text) = said(Command::new(luau_binary()).arg("-O2").arg(&whole));
    assert!(
        ran && text.contains("wars 12 wrong 0 ") && !text.contains("wrong 1: "),
        "{text}"
    );
    std::fs::remove_dir_all(&folder).unwrap();
}

/// The front of three towns: a convoy that arrives, one that comes home, a
/// town that falls and a master who gives it back.
#[test]
fn three_towns() {
    let (passed, text) = said(
        Command::new(env!("CARGO_BIN_EXE_rivet"))
            .args(["test", "tests/sector/front"])
            .current_dir(repo())
            .env("RIVET_LUAU", luau_binary()),
    );
    assert!(passed && text.contains("2 passed, 0 failed"), "{text}");
}

/// `framework/sector.md` shows the front that runs, word for word.
#[test]
fn the_page_shows_the_front_that_runs() {
    let read = |path: &str| {
        std::fs::read_to_string(repo().join(path))
            .unwrap()
            .replace("\r\n", "\n")
    };
    let game = read("tests/sector/front/main.rivet");
    let game = game.split("\ntest(").next().unwrap().trim_end();
    assert!(read("framework/sector.md").contains(game));
}

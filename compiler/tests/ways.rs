//! `rivet.ways` and `rivet.crowd`: `tests/ways/` has grounds made of chance,
//! with floors, stairs, ladders and walls that come and go, each answer held
//! against one worked out the slow way. And `rivet.skyline`, who sees what over
//! hills and through woods, in `tests/skyline/`, held against a slow look. And
//! `rivet.sky` and `rivet.daylight`, one hour and weather on every side, in
//! `tests/sky/`. And what a line meets among `rivet.boxes`, in `tests/boxes/`,
//! held against asking every box.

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

fn passes(folder: &str) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["test", folder])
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
fn many_find_their_way() {
    passes("tests/ways");
}

#[test]
fn a_hill_hides_what_is_behind_it() {
    passes("tests/skyline");
}

#[test]
fn one_sky_for_every_side() {
    passes("tests/sky");
}

#[test]
fn a_line_meets_the_box_that_is_there() {
    passes("tests/boxes");
}

/// `RIVET_FRAMEWORK` holds for a file that is compiled alone too, not only
/// for a game's folder: it was once read past there, without a word.
#[test]
fn a_file_alone_reads_the_frameworks_folder_that_is_named() {
    let at = std::env::temp_dir().join(format!("rivet-alone-{}", std::process::id()));
    std::fs::create_dir_all(at.join("framework")).unwrap();
    let game = at.join("alone.rivet");
    std::fs::write(&game, "use rivet.note.{tell}\n\nprint(tell == nil)\n").unwrap();
    std::fs::write(at.join("framework/note.rivet"), "nonsense (\n").unwrap();
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("check")
        .arg(&game)
        .env("RIVET_FRAMEWORK", at.join("framework"))
        .output()
        .unwrap();
    std::fs::remove_dir_all(&at).unwrap();
    let said =
        String::from_utf8_lossy(&out.stderr).into_owned() + &String::from_utf8_lossy(&out.stdout);
    assert!(said.contains("rivet/note.rivet:1:10"), "{said}");
}

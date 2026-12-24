//! `rivet.causes`, numbers made of named causes: `tests/causes/`. `numbers/`
//! holds that a hundred causes put on and taken off in any order end exactly
//! at the start, and `both-sides/` that a player far from the server works
//! out the same numbers as it does.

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

fn passes(args: &[&str]) {
    for level in ["-O0", "-O1"] {
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("test")
            .args(args)
            .arg(level)
            .current_dir(repo())
            .env("RIVET_LUAU", luau_binary())
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{level}: {}{}",
            String::from_utf8_lossy(&out.stderr),
            String::from_utf8_lossy(&out.stdout)
        );
    }
}

#[test]
fn a_number_is_all_its_causes_and_nothing_else() {
    passes(&["tests/causes/numbers"]);
}

#[test]
fn both_sides_have_the_same_number() {
    passes(&["tests/causes/both-sides", "--ping", "150", "--loss", "2"]);
}

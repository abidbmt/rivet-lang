//! A Luau package has Roblox's globals wherever the stand-in server runs it:
//! on the server, on each player's side and in a story (`tests/luau-packages/`).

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

#[test]
fn a_package_finds_robloxs_globals_everywhere() {
    for args in [&["-O0"][..], &["-O1"], &["--ping", "150", "--loss", "2"]] {
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("test")
            .args(args)
            .arg("tests/luau-packages")
            .current_dir(repo())
            .env("RIVET_LUAU", luau_binary())
            .output()
            .unwrap();
        let said = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stderr),
            String::from_utf8_lossy(&out.stdout)
        );
        assert!(out.status.success(), "{args:?}:\n{said}");
        assert!(said.contains("4 passed"), "{args:?}:\n{said}");
        assert!(!said.contains("warning"), "{args:?}:\n{said}");
    }
}

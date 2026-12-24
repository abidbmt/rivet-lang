//! Rivet's Studio plugin in a small stand-in for Studio
//! (`studio/studio.luau`), which has Studio's limits. Each check is a file in
//! `studio/`; `tests/roblox/sync.py` runs the same code on real Roblox.

use std::path::{Path, PathBuf};
use std::process::Command;

fn luau_binary() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return p.into();
    }
    let version = Path::new(env!("CARGO_MANIFEST_DIR")).join("../tools/luau-version");
    let version = std::fs::read_to_string(version).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    home.join(version.trim()).join("build/luau")
}

fn check(name: &str) {
    let studio = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/studio");
    let read = |name: &str| std::fs::read_to_string(studio.join(name)).unwrap();
    // The plugin's own locals are in a function of theirs, since Luau lets
    // one hold only 200.
    let text = format!(
        "{}\nlocal plugin, script = nil, {{}} :: any\nlocal Sync = (function(): any\n{}\nend)()\n{}",
        read("studio.luau"),
        rivet::sync::PLUGIN_SOURCE,
        read(&format!("{name}.luau"))
    );
    let file =
        std::env::temp_dir().join(format!("rivet-studio-{}-{name}.luau", std::process::id()));
    std::fs::write(&file, text).unwrap();
    let out = Command::new(luau_binary()).arg(&file).output().unwrap();
    let said = String::from_utf8_lossy(&out.stdout).into_owned();
    assert!(
        out.status.success() && said.contains("ok ") && !said.contains("FAIL"),
        "{said}{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let _ = std::fs::remove_file(&file);
}

#[test]
fn a_script_longer_than_source_takes_goes_in() {
    check("long");
}

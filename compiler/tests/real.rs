//! The files of syntax-map/real that Rivet builds, each beside stubs of the
//! files it uses (syntax-map/real/stubs/<name>/), at every level, with no
//! error. Where the stubs have a main.rivet, the real file is the module
//! `<name>` with `_` for `-`; otherwise it is main.rivet itself.

use std::path::{Path, PathBuf};

use rivet::optimize::Level;

/// Every real file that builds. treasure-chests stops at a Rivet rule
/// (research/real-code.md).
const BUILT: &[&str] = &[
    "physics",
    "event-emitter",
    "scheduler-group",
    "virtual-list",
    "throttle",
];

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

#[test]
fn real_files_build_beside_their_stubs() {
    let real = repo().join("syntax-map/real");
    let mut failed = Vec::new();
    for name in BUILT {
        let tmp = std::env::temp_dir().join(format!("rivet-real-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&tmp);
        std::fs::create_dir_all(&tmp).unwrap();
        let stubs = real.join("stubs").join(name);
        let mut has_main = false;
        if stubs.is_dir() {
            for entry in std::fs::read_dir(&stubs).unwrap() {
                let path = entry.unwrap().path();
                let file = path.file_name().unwrap();
                has_main |= file == "main.rivet";
                std::fs::copy(&path, tmp.join(file)).unwrap();
            }
        }
        let as_name = if has_main {
            format!("{}.rivet", name.replace('-', "_"))
        } else {
            "main.rivet".to_string()
        };
        std::fs::copy(real.join(format!("{name}.rivet")), tmp.join(as_name)).unwrap();
        for level in Level::ALL {
            if let Err(e) = rivet::project::build(&tmp, level) {
                failed.push(format!("{name} at {level:?}:\n{e}"));
            }
        }
        let _ = std::fs::remove_dir_all(&tmp);
    }
    assert!(failed.is_empty(), "{}", failed.join("\n"));
}

//! The ports: real Roblox code written again in Rivet (`ports/`), each run
//! beside its original, which must print the same.
//!
//! In each folder with `main.rivet`:
//! - `expected.out`: what the original prints, driven by its folder's drive.
//! - `drive.luau`, where the original runs off Roblox: it requires the
//!   original from `original/` unchanged, and must print `expected.out` at
//!   Luau's -O0 and -O2 and natively. An original that needs Roblox has no
//!   `drive.luau`: `ports/run.py` runs it on real Roblox.
//! - The port, at every level of Rivet's, must print `expected.out` too, at
//!   Luau's -O2 and natively. With `stand-in.luau` beside it, the port's Luau
//!   is made the function `program`, on the lines it has alone so the line
//!   map holds, and the stand-in, which gives it what it uses of Roblox, runs
//!   it. A port with a client's part, as of a client's module, runs that part.
//! - `port.out`, where the port can't do what its original does, such as a bug
//!   Rivet refuses to compile: what the port prints instead, which must differ
//!   from `expected.out`. The port's README names each line and why.
//!
//! - `warnings.out`, where the port gives warnings: what `rivet check` says.
//!   A port keeps its original's slips, such as a value worked out and never
//!   read, so the warnings name them; RIVET_ACCEPT=1 writes the file.
//!
//! - In either, a line `--#include path` is that file of the port's folder,
//!   so a harness and an original are written once and kept unchanged; in
//!   the stand-in, a line `--#program` is where the port runs, if not last.
//!
//! RIVET_PORTS=name runs only the ports whose name holds `name`.

use std::path::{Path, PathBuf};
use std::process::Command;

use rivet::optimize::Level;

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
    let p = home.join(version.trim()).join("build/luau");
    assert!(
        p.exists(),
        "no Luau at {}: run `eval \"$(sh tools/build-luau.sh)\"` first",
        p.display()
    );
    p
}

fn ports() -> Vec<PathBuf> {
    let mut all: Vec<PathBuf> = std::fs::read_dir(repo().join("ports"))
        .unwrap()
        .map(|e| e.unwrap().path())
        .filter(|p| p.join("main.rivet").exists())
        .collect();
    all.sort();
    if let Some(only) = std::env::var_os("RIVET_PORTS") {
        let only = only.to_string_lossy().into_owned();
        all.retain(|p| p.file_name().unwrap().to_string_lossy().contains(&only));
    }
    all
}

/// `text` with each `--#include path` line replaced by that file of `dir`.
fn expand(dir: &Path, text: &str) -> String {
    let mut out = String::new();
    for line in text.lines() {
        match line.strip_prefix("--#include ") {
            Some(path) => {
                let file = std::fs::read_to_string(dir.join(path.trim()))
                    .unwrap_or_else(|_| panic!("{}: no {path} to include", dir.display()));
                out.push_str(&file);
                if !file.ends_with('\n') {
                    out.push('\n');
                }
            }
            None => {
                out.push_str(line);
                out.push('\n');
            }
        }
    }
    out
}

/// What a Luau file prints, run from `dir` with Luau's `flags`.
fn run(dir: &Path, script: &Path, flags: &[&str]) -> String {
    let done = Command::new(luau_binary())
        .current_dir(dir)
        .args(flags)
        .arg(script)
        .output()
        .unwrap();
    rivet::tests::printed(&done)
}

#[test]
fn every_port_prints_what_its_original_prints() {
    let scratch = std::env::temp_dir().join(format!("rivet-ports-{}", std::process::id()));
    std::fs::create_dir_all(&scratch).unwrap();
    let mut failures = Vec::new();
    let all = ports();
    assert!(!all.is_empty() || std::env::var_os("RIVET_PORTS").is_some());
    for dir in &all {
        let name = dir.file_name().unwrap().to_string_lossy().into_owned();
        let expected = std::fs::read_to_string(dir.join("expected.out"))
            .unwrap_or_else(|_| panic!("ports/{name} has no expected.out"));
        let port_out = std::fs::read_to_string(dir.join("port.out")).ok();
        if port_out.as_ref() == Some(&expected) {
            failures.push(format!("ports/{name}: port.out is expected.out; remove it"));
        }
        let (port_expected, port_file) = match &port_out {
            Some(out) => (out.clone(), "port.out"),
            None => (expected.clone(), "expected.out"),
        };
        let check =
            |failures: &mut Vec<String>, what: String, printed: String, want: &str, file: &str| {
                if printed != want {
                    failures.push(format!(
                    "ports/{name}: {what} prints differently from {file}\n--- printed\n{printed}---"
                ));
                }
            };
        if let Ok(drive) = std::fs::read_to_string(dir.join("drive.luau")) {
            // A drive that includes files runs as one, written out; one that
            // requires its original runs where it is.
            let script = if drive.contains("--#include ") {
                let script = scratch.join(format!("{name}-original.luau"));
                std::fs::write(&script, expand(dir, &drive)).unwrap();
                script
            } else {
                PathBuf::from("drive.luau")
            };
            for flags in [&["-O0"][..], &["-O2"], &["-O2", "--codegen"]] {
                let printed = run(dir, &script, flags);
                check(
                    &mut failures,
                    format!("the original, at {}", flags.join(" ")),
                    printed,
                    &expected,
                    "expected.out",
                );
            }
        }
        let file = rivet::project::load(dir).unwrap();
        if let Ok(warnings) = rivet::warnings(&file) {
            let said = rivet::diag::render_all(&warnings, &file);
            let pinned = dir.join("warnings.out");
            let want = std::fs::read_to_string(&pinned).unwrap_or_default();
            if std::env::var_os("RIVET_ACCEPT").is_some() {
                if said.is_empty() {
                    let _ = std::fs::remove_file(&pinned);
                } else {
                    std::fs::write(&pinned, &said).unwrap();
                }
            } else if said != want {
                failures.push(format!(
                    "ports/{name}: warns differently from warnings.out\n--- said\n{said}---"
                ));
            }
        }
        let stand_in = std::fs::read_to_string(dir.join("stand-in.luau"))
            .ok()
            .map(|t| expand(dir, &t));
        for &level in &Level::ALL {
            let sides = match rivet::compile_sides(&file, level) {
                Ok(s) => s,
                Err(d) => {
                    failures.push(format!(
                        "ports/{name} did not compile at {}:\n{}",
                        level.name(),
                        rivet::diag::render_all(&d, &file)
                    ));
                    continue;
                }
            };
            let luau = sides.client.unwrap_or(sides.server);
            let text = match &stand_in {
                Some(around) => {
                    let rest = luau.text.split_once('\n').map_or("", |(_, rest)| rest);
                    let around = if around.lines().any(|l| l == "--#program") {
                        around.replace("\n--#program\n", "\nprogram()\n")
                    } else {
                        format!("{around}program()\n")
                    };
                    // A handler that ran long, on a busy machine, says so
                    // through Roblox's `warn`, which Luau alone hasn't.
                    format!(
                        "warn = warn or function() end local function program()\n{rest}end\n{around}"
                    )
                }
                None => luau.text.clone(),
            };
            let script = scratch.join(format!("{name}{}.luau", level.name()));
            std::fs::write(&script, &text).unwrap();
            for flags in [&["-O2"][..], &["-O2", "--codegen"]] {
                let printed = run(dir, &script, flags);
                let printed = luau.map.translate(&printed, &script.to_string_lossy());
                check(
                    &mut failures,
                    format!(
                        "the port, at {} and Luau's {}",
                        level.name(),
                        flags.join(" ")
                    ),
                    printed,
                    &port_expected,
                    port_file,
                );
            }
        }
    }
    let _ = std::fs::remove_dir_all(&scratch);
    assert!(
        failures.is_empty(),
        "{} of {} ports failed:\n\n{}",
        failures.len(),
        all.len(),
        failures.join("\n\n")
    );
}

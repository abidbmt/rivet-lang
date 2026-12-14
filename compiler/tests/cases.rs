//! The case tests: every `tests/cases/*.rivet` and `examples/*/main.rivet`,
//! compiled at every optimization level.
//!
//! Beside each file `x.rivet`:
//! - `x.err`: the compile errors it must give, at every level; or
//! - `x.out`: what it must print when run on Luau, at every level, with Luau's
//!   line numbers turned into Rivet's; and `x.luau`, the Luau written at -O1.
//!   A program that uses Roblox cannot run on Luau's command line: it has only
//!   `x.luau`, and its Luau at every level must compile in `luau-compile`.
//!
//! Every level must print the same: hard limit 1 in plan.md.
//!
//! Run with `cargo test` in compiler/. Luau comes from $RIVET_LUAU, else from
//! the build `tools/build-luau.sh` leaves in ~/.cache/rivet-luau. To write the
//! expected files from what the compiler does now, run with RIVET_ACCEPT=1 and
//! read the diff before committing it.

use std::path::{Path, PathBuf};
use std::process::Command;

use rivet::optimize::Level;
use rivet::source::SourceFile;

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

fn cases() -> Vec<PathBuf> {
    let mut all = Vec::new();
    for entry in std::fs::read_dir(repo().join("tests/cases")).unwrap() {
        let p = entry.unwrap().path();
        if p.extension().is_some_and(|x| x == "rivet") {
            all.push(p);
        }
    }
    for entry in std::fs::read_dir(repo().join("examples")).unwrap() {
        let p = entry.unwrap().path().join("main.rivet");
        if p.exists() {
            all.push(p);
        }
    }
    all.sort();
    all
}

/// `luau-compile`, beside `luau`.
fn luau_compile() -> PathBuf {
    luau_binary().with_file_name("luau-compile")
}

/// What one file did at one level.
struct Outcome {
    /// What it printed, or `None` for a program that runs only on Roblox,
    /// which is only compiled.
    printed: Option<String>,
    luau: String,
}

/// Compiles and runs one file at one level, or gives its errors. A program
/// that uses Roblox is not run, but its Luau must compile in Luau's compiler.
fn outcome(path: &Path, level: Level, scratch: &Path) -> Result<Outcome, String> {
    let name = path.file_name().unwrap().to_string_lossy().into_owned();
    let file = SourceFile::new(name, std::fs::read_to_string(path).unwrap());
    let luau = rivet::compile(&file, level).map_err(|d| rivet::diag::render_all(&d, &file))?;
    let stem = path.file_stem().unwrap().to_string_lossy();
    let parent = path
        .parent()
        .unwrap()
        .file_name()
        .unwrap()
        .to_string_lossy();
    let script = scratch.join(format!("{parent}-{stem}{}.luau", level.name()));
    std::fs::write(&script, &luau.text).unwrap();
    if luau.roblox {
        let check = Command::new(luau_compile())
            .arg("--null")
            .arg(&script)
            .output()
            .unwrap();
        if !check.status.success() {
            return Err(format!(
                "Luau's compiler rejects the Luau written at {}:\n{}{}",
                level.name(),
                String::from_utf8_lossy(&check.stdout),
                luau.text
            ));
        }
        return Ok(Outcome {
            printed: None,
            luau: luau.text,
        });
    }
    let run = Command::new(luau_binary()).arg(&script).output().unwrap();
    let chunk = script.to_string_lossy();
    let mut printed = luau
        .map
        .translate(&String::from_utf8_lossy(&run.stdout), &chunk);
    printed.push_str(
        &luau
            .map
            .translate(&String::from_utf8_lossy(&run.stderr), &chunk),
    );
    Ok(Outcome {
        printed: Some(printed),
        luau: luau.text,
    })
}

fn expect(path: &Path, actual: &str, failures: &mut Vec<String>, what: &str) {
    if std::env::var_os("RIVET_ACCEPT").is_some() {
        std::fs::write(path, actual).unwrap();
        return;
    }
    let expected = std::fs::read_to_string(path).unwrap_or_default();
    if expected != actual {
        failures.push(format!(
            "{}: {what} differs\n--- expected\n{expected}--- actual\n{actual}---",
            path.strip_prefix(repo()).unwrap().display()
        ));
    }
}

#[test]
fn cases_print_what_they_should_at_every_level() {
    let scratch = std::env::temp_dir().join(format!("rivet-cases-{}", std::process::id()));
    std::fs::create_dir_all(&scratch).unwrap();
    let mut failures = Vec::new();
    let all = cases();
    assert!(!all.is_empty());
    for path in &all {
        let err_file = path.with_extension("err");
        let results: Vec<_> = Level::ALL
            .iter()
            .map(|&l| (l, outcome(path, l, &scratch)))
            .collect();
        if err_file.exists() {
            for (level, r) in &results {
                match r {
                    Err(errors) => expect(
                        &err_file,
                        errors,
                        &mut failures,
                        &format!("errors at {}", level.name()),
                    ),
                    Ok(_) => failures.push(format!(
                        "{}: compiled at {}, but should not",
                        path.display(),
                        level.name()
                    )),
                }
            }
            continue;
        }
        let mut first: Option<String> = None;
        for (level, r) in &results {
            match r {
                Err(errors) => failures.push(format!(
                    "{}: did not compile at {}:\n{errors}",
                    path.display(),
                    level.name()
                )),
                Ok(Outcome { printed, luau }) => {
                    if *level == Level::O1 {
                        expect(
                            &path.with_extension("luau"),
                            luau,
                            &mut failures,
                            "Luau at -O1",
                        );
                    }
                    let Some(printed) = printed else {
                        if path.with_extension("out").exists() {
                            failures.push(format!(
                                "{}: uses Roblox, so it is only compiled; remove its .out",
                                path.display()
                            ));
                        }
                        continue;
                    };
                    expect(
                        &path.with_extension("out"),
                        printed,
                        &mut failures,
                        &format!("output at {}", level.name()),
                    );
                    match &first {
                        None => first = Some(printed.clone()),
                        Some(f) if f != printed => failures.push(format!(
                            "{}: prints differently at {} (hard limit 1)",
                            path.display(),
                            level.name()
                        )),
                        _ => {}
                    }
                }
            }
        }
    }
    let _ = std::fs::remove_dir_all(&scratch);
    assert!(
        failures.is_empty(),
        "{} of {} cases failed:\n\n{}",
        failures.len(),
        all.len(),
        failures.join("\n\n")
    );
}

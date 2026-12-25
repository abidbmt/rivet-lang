//! Luau code that requires a Rivet game's files, in `tests/requires/`.
//!
//! `game/` is a Rivet game of three files. Built, at every level, its build
//! folder holds a typed module beside `main` for each file but `main.rivet`,
//! which must be `typed/` as written there, since its `rivet.toml` says that
//! Luau of its own calls it. Without those lines, or a script in `place/`,
//! each stops who requires it and says so. Then, beside them:
//! - `uses.luau` requires two of them, in `--!strict`. `luau-analyze` finds
//!   nothing in it, and `luau` runs it and prints `uses.out`.
//! - `wrong.luau` calls them wrongly, and `luau-analyze` reports each call
//!   as `wrong.err` says.
//!
//! `RIVET_ACCEPT=1` writes `typed/`, `uses.out` and `wrong.err` again; then
//! read the diff.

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

/// `luau-analyze`, beside `luau`.
fn luau_analyze() -> PathBuf {
    let luau = luau_binary();
    let name = if cfg!(windows) {
        "luau-analyze.exe"
    } else {
        "luau-analyze"
    };
    luau.with_file_name(name)
}

/// Every file under `dir`, by its path from `dir` with `/`, with its text.
fn files(dir: &Path) -> Vec<(String, String)> {
    let mut out = Vec::new();
    let mut stack = vec![dir.to_path_buf()];
    while let Some(d) = stack.pop() {
        let Ok(entries) = std::fs::read_dir(&d) else {
            continue;
        };
        for e in entries.flatten() {
            let p = e.path();
            if p.is_dir() {
                stack.push(p);
            } else {
                let rel = p.strip_prefix(dir).unwrap();
                let key = rel
                    .components()
                    .map(|c| c.as_os_str().to_string_lossy().into_owned())
                    .collect::<Vec<_>>()
                    .join("/");
                out.push((key, std::fs::read_to_string(&p).unwrap()));
            }
        }
    }
    out.sort();
    out
}

fn copy(from: &Path, to: &Path) {
    std::fs::create_dir_all(to).unwrap();
    for e in std::fs::read_dir(from).unwrap().flatten() {
        let p = e.path();
        if p.is_dir() {
            if p.file_name().is_some_and(|n| n == "build") {
                continue;
            }
            copy(&p, &to.join(e.file_name()));
        } else {
            std::fs::copy(&p, to.join(e.file_name())).unwrap();
        }
    }
}

/// What a command printed, both streams, with `\r\n` as `\n`.
fn printed(out: &std::process::Output) -> String {
    format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    )
    .replace("\r\n", "\n")
}

/// Checks `got` against the file at `path`, or writes it there under
/// `RIVET_ACCEPT=1`.
fn expect(path: &Path, got: &str, failures: &mut Vec<String>) {
    if std::env::var_os("RIVET_ACCEPT").is_some() {
        std::fs::create_dir_all(path.parent().unwrap()).unwrap();
        std::fs::write(path, got).unwrap();
        return;
    }
    let want = std::fs::read_to_string(path)
        .unwrap_or_default()
        .replace("\r\n", "\n");
    if want != got {
        failures.push(format!(
            "{}: differs (RIVET_ACCEPT=1 writes it; then read the diff)\n--- want\n{want}\n--- got\n{got}",
            path.display()
        ));
    }
}

#[test]
fn luau_requires_a_rivet_game_with_its_types() {
    let here = repo().join("tests/requires");
    let scratch = std::env::temp_dir().join(format!("rivet-requires-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&scratch);
    let mut failures = Vec::new();
    let mut first: Option<Vec<(String, String)>> = None;
    for level in Level::ALL {
        let game = scratch.join(level.name()).join("game");
        copy(&here.join("game"), &game);
        let built = rivet::project::build(&game, level).unwrap_or_else(|e| panic!("{e}"));
        assert!(
            built.warnings.is_empty(),
            "tests/requires/game warns:\n{}",
            built.warnings
        );
        let luau = built.build.join("luau");

        // The typed modules: every file in the build's Luau but `main`'s.
        let typed: Vec<(String, String)> = files(&luau)
            .into_iter()
            .filter(|(p, _)| !p.starts_with("main."))
            .collect();
        match &first {
            None => {
                for (p, text) in &typed {
                    expect(&here.join("typed").join(p), text, &mut failures);
                }
                let names = |l: &[(String, String)]| -> Vec<String> {
                    l.iter().map(|(p, _)| p.clone()).collect()
                };
                let want = files(&here.join("typed"));
                if names(&typed) != names(&want) {
                    failures.push(format!(
                        "typed modules: the build has {:?}, tests/requires/typed {:?}",
                        names(&typed),
                        names(&want)
                    ));
                }
                first = Some(typed);
            }
            Some(f) if *f != typed => failures.push(format!(
                "the typed modules at {} differ from those at {}",
                level.name(),
                Level::ALL[0].name()
            )),
            _ => {}
        }

        for file in ["uses.luau", "wrong.luau"] {
            std::fs::copy(here.join(file), luau.join(file)).unwrap();
        }
        let analyze = |file: &str| {
            Command::new(luau_analyze())
                .current_dir(&luau)
                .arg(file)
                .output()
                .unwrap_or_else(|e| {
                    panic!(
                        "could not run luau-analyze ({e}): run `eval \"$(sh tools/build-luau.sh)\"`"
                    )
                })
        };
        let good = analyze("uses.luau");
        if !good.status.success() || !printed(&good).is_empty() {
            failures.push(format!(
                "luau-analyze reports on uses.luau at {}:\n{}",
                level.name(),
                printed(&good)
            ));
        }
        let run = Command::new(luau_binary())
            .current_dir(&luau)
            .arg("uses.luau")
            .output()
            .unwrap();
        if !run.status.success() {
            failures.push(format!(
                "uses.luau stops at {}:\n{}",
                level.name(),
                printed(&run)
            ));
        }
        expect(&here.join("uses.out"), &printed(&run), &mut failures);
        let wrong = analyze("wrong.luau");
        if wrong.status.success() {
            failures.push(format!(
                "luau-analyze finds nothing wrong in wrong.luau at {}",
                level.name()
            ));
        }
        // Each line names the file as luau-analyze was given it: `./` here,
        // `.\` on Windows.
        let said: String = printed(&wrong)
            .lines()
            .map(|l| format!("{}\n", l.trim_start_matches(".\\").trim_start_matches("./")))
            .collect();
        expect(&here.join("wrong.err"), &said, &mut failures);
    }
    let _ = std::fs::remove_dir_all(&scratch);
    assert!(failures.is_empty(), "{}", failures.join("\n\n"));
}

/// What `uses.luau` prints and luau-analyze says of it, once `change` has
/// changed a copy of the game it requires, and whether it ran.
fn used_after(name: &str, change: impl FnOnce(&Path)) -> (bool, String, String) {
    let here = repo().join("tests/requires");
    let game = std::env::temp_dir().join(format!("rivet-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&game);
    copy(&here.join("game"), &game);
    change(&game);
    let built = rivet::project::build(&game, Level::O1).unwrap_or_else(|e| panic!("{e}"));
    let luau = built.build.join("luau");
    std::fs::copy(here.join("uses.luau"), luau.join("uses.luau")).unwrap();
    let said = |program: PathBuf| {
        let mut run = Command::new(program);
        run.current_dir(&luau).arg("uses.luau").output().unwrap()
    };
    let (ran, analyzed) = (said(luau_binary()), said(luau_analyze()));
    let _ = std::fs::remove_dir_all(&game);
    (ran.status.success(), printed(&ran), printed(&analyzed))
}

/// Only a game with Luau of its own keeps its files open for it. In any
/// other, a script that requires one stops, and is told what opens it.
#[test]
fn a_file_closed_to_luau_says_what_opens_it() {
    let quiet = |game: &Path| std::fs::remove_file(game.join("rivet.toml")).unwrap();
    let with = |file: &'static str, text: String| {
        move |game: &Path| {
            quiet(game);
            let kept = game.join("place/ServerScriptService");
            std::fs::create_dir_all(&kept).unwrap();
            std::fs::write(kept.join(file), text).unwrap();
        }
    };
    let model = |class: &str| {
        format!(
            "<roblox version=\"4\">\n\t<Item class=\"Folder\" referent=\"0\">\n\t\t<Item class=\"{class}\" \
             referent=\"1\">\n\t\t</Item>\n\t</Item>\n</roblox>\n"
        )
    };
    let open = [
        ("a-script", with("Old.luau", "return nil\n".to_string())),
        ("a-held-script", with("Shed.rbxmx", model("ModuleScript"))),
    ];
    for (name, change) in open {
        let (ran, said, _) = used_after(name, change);
        assert!(ran, "{name}: {said}");
    }
    let none = [used_after("no-luau", quiet), {
        used_after("no-script", with("Shed.rbxmx", model("Part")))
    }];
    for (ran, said, analyzed) in none {
        assert!(!ran, "a closed file was used: {said}");
        assert!(said.contains("is closed to Luau"), "{said}");
        assert!(said.contains("[place]\nluau = true\n"), "{said}");
        // The types are closed too, and that is all Studio marks.
        let more = analyzed.lines().find(|l| !l.contains("Unknown type"));
        assert_eq!(more.filter(|l| !l.is_empty()), None, "{analyzed}");
    }
}

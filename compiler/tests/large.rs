//! Two games of 20,000 lines build with all their forms and pass their tests
//! (pain 9), on every pull request:
//!
//! - **Vesteria, six times over:** `examples/vesteria`'s own files, each
//!   copy's structs, remotes and synced names renamed. Real code, but no copy
//!   uses another.
//! - **A generated game** of parts that use each other: `large/part.rivet`,
//!   written out a hundred times with a number in each name. Each part uses
//!   the structs, functions, remotes, events and synced values of the part
//!   before it and of one long before, which every large game does.
//!
//! Each is compiled at both levels, held to `luau-compile`, and its tests run
//! on Rivet's stand-in server.

use std::collections::HashSet;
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
        return PathBuf::from(p);
    }
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    home.join(version.trim()).join("build/luau")
}

/// Builds the game of `files` as `rivet build` does, at both levels, and runs
/// its tests, which are as many as `tests`.
fn holds(name: &str, files: &[(String, String)], tests: usize) {
    let lines: usize = files.iter().map(|(_, t)| t.lines().count()).sum();
    assert!(lines >= 20_000, "{name} is {lines} lines");
    let dir = std::env::temp_dir().join(format!("rivet-large-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    for (file, text) in files {
        std::fs::write(dir.join(file), text).unwrap();
    }
    let file = rivet::project::load(&dir).unwrap_or_else(|e| panic!("{name}: {e}"));
    let refused = |d: Vec<rivet::diag::Diagnostic>| -> ! {
        panic!("{name}:\n{}", rivet::diag::render_all(&d, &file))
    };
    std::thread::scope(|s| {
        for level in [Level::O0, Level::O1] {
            let (file, dir) = (&file, &dir);
            s.spawn(move || {
                let sides = rivet::compile_sides(file, level).unwrap_or_else(|d| refused(d));
                let client = sides.client.expect("it has a client");
                for (side, module) in [("server", &sides.server), ("client", &client)] {
                    let at = dir.join(format!("{side}{}.luau", level.name()));
                    std::fs::write(&at, &module.text).unwrap();
                    let out = Command::new(luau_binary().with_file_name("luau-compile"))
                        .arg("--null")
                        .arg(&at)
                        .output()
                        .expect("luau-compile runs; set $RIVET_LUAU");
                    let said = String::from_utf8_lossy(&out.stderr);
                    assert!(
                        out.status.success() && said.is_empty(),
                        "{name}, {side} at {}: {said}",
                        level.name()
                    );
                }
            });
        }
        s.spawn(|| {
            let plan = rivet::plan_tests(&file, Level::O1, false)
                .unwrap_or_else(|d| refused(d))
                .expect("it has tests");
            let mut said = Vec::new();
            if let Some(module) = &plan.off {
                said.extend(rivet::tests::run(module, &luau_binary()).unwrap());
            }
            if let Some((module, names)) = &plan.roblox {
                let client = rivet::compile_test_sides(&file, Level::O1)
                    .ok()
                    .unwrap()
                    .client;
                let sides = rivet::standin::Sides {
                    client: client.as_ref(),
                    ..Default::default()
                };
                let ran = rivet::standin::run_with(module, Some(&sides), names, &luau_binary());
                said.extend(ran.unwrap().0);
            }
            for o in &said {
                assert!(o.passed, "{name}: {}\n{}", o.name, o.detail);
            }
            assert_eq!(said.len(), tests, "{name}: its tests");
            // A test marked for Roblox alone is skipped here.
            let ran = said.iter().filter(|o| !o.skipped).count();
            assert!(ran * 2 > tests, "{name}: {ran} of {tests} tests ran");
        });
    });
    let _ = std::fs::remove_dir_all(&dir);
}

/// `text` with `with(word)` in place of each word it gives one for. A word of
/// an attribute, `@was`, stays.
fn words(text: &str, with: impl Fn(&str) -> Option<String>) -> String {
    let mut out = String::with_capacity(text.len());
    let mut rest = text;
    let part = |c: char| c == '_' || c.is_ascii_alphanumeric();
    while let Some(at) = rest.find(part) {
        let (before, from) = rest.split_at(at);
        out.push_str(before);
        let (word, after) = from.split_at(from.find(|c| !part(c)).unwrap_or(from.len()));
        match with(word) {
            Some(new) if !out.ends_with('@') => out.push_str(&new),
            _ => out.push_str(word),
        }
        rest = after;
    }
    out.push_str(rest);
    out
}

/// The name a line at the top of a file declares, where two copies of a game
/// can't share it: a type's, a remote's or a synced value's.
fn shared_name(line: &str) -> Option<&str> {
    let line = line.strip_prefix("pub ").unwrap_or(line);
    let words: Vec<&str> = line
        .split(|c: char| c != '_' && !c.is_ascii_alphanumeric())
        .collect();
    let kind = words
        .iter()
        .position(|w| matches!(*w, "struct" | "enum" | "trait" | "remote" | "synced"))?;
    let name = match words[kind] {
        "remote" | "synced" => words.get(kind + 2),
        _ => words.get(kind + 1),
    }?;
    let declares = words[..kind].iter().all(|w| {
        matches!(
            *w,
            "saved" | "player" | "tag" | "entity" | "client" | "server" | "input" | "asset"
        )
    });
    (declares && !name.is_empty()).then_some(*name)
}

#[test]
fn a_real_game_six_times_over() {
    const COPIES: usize = 6;
    let dir = repo().join("examples/vesteria");
    let mut game: Vec<(String, String)> = std::fs::read_dir(&dir)
        .unwrap()
        .map(|e| e.unwrap().path())
        .filter(|p| p.extension().is_some_and(|x| x == "rivet"))
        .map(|p| {
            let name = p.file_stem().unwrap().to_string_lossy().into_owned();
            (name, std::fs::read_to_string(&p).unwrap())
        })
        .collect();
    game.sort();
    let own: HashSet<&str> = game
        .iter()
        .flat_map(|(_, t)| t.lines())
        .filter_map(shared_name)
        .collect();
    let modules: HashSet<&str> = game.iter().map(|(n, _)| n.as_str()).collect();
    let mut files = Vec::new();
    let mut main = String::new();
    let mut kept = 0;
    for copy in 0..COPIES {
        let mut test = 0;
        for (name, text) in &game {
            let mut out = String::new();
            // Each test is in one copy, so every copy has some.
            let mut leave_out = false;
            for line in text.lines() {
                if line.starts_with("test(") {
                    // Every copy would heal the one character there is.
                    let shared = line.contains("Regeneration heals those near");
                    leave_out = shared || test % COPIES != copy;
                    test += 1;
                    kept += !leave_out as usize;
                }
                if !leave_out {
                    let line = match line.split_once("use ") {
                        Some((before, after)) if before.is_empty() || before == "pub " => {
                            let end = after.find('.').unwrap_or(after.len());
                            match modules.contains(&after[..end]) {
                                true => format!("{before}use g{copy}_{after}"),
                                false => line.to_string(),
                            }
                        }
                        _ => line.to_string(),
                    };
                    out.push_str(&line);
                    out.push('\n');
                }
                leave_out &= line != "}";
            }
            let out = words(&out, |w| own.contains(w).then(|| format!("{w}G{copy}")));
            if name == "main" {
                files.push((
                    format!("m{copy}.rivet"),
                    format!("{out}\npub fn start{copy}() {{\n    print({copy})\n}}\n"),
                ));
                main += &format!("use m{copy}.{{start{copy}}}\n");
            } else {
                files.push((format!("g{copy}_{name}.rivet"), out));
            }
        }
    }
    for copy in 0..COPIES {
        main += &format!("start{copy}()\n");
    }
    files.push(("main.rivet".into(), main));
    holds("vesteria", &files, kept);
}

#[test]
fn a_game_whose_parts_use_each_other() {
    const PARTS: usize = 122;
    /// One part in so many is tested, and one in so many has a saved struct.
    const TESTED: usize = 40;
    const SAVED: usize = 10;
    let base = include_str!("large/base.rivet");
    let part = include_str!("large/part.rivet");
    let test = include_str!("large/test.rivet");
    let far = |i: usize| (i * 7 + 3) % (i - 1);
    // What `total_MY(left)` gives, down through the parts long before.
    fn total(i: usize, left: usize, far: &dyn Fn(usize) -> usize) -> usize {
        let own = left * (i % 7 + 1);
        match (i, left) {
            (0 | 1, _) => own,
            (_, 0) => 0,
            _ => own + total(far(i), left - 1, far),
        }
    }
    let mut files = Vec::new();
    for i in 0..PARTS {
        let mut text = if i < 2 {
            base.to_string()
        } else {
            let mut text = part.to_string();
            if i % TESTED == 0 {
                text += test;
            }
            let saved = i % SAVED == 0;
            text = text
                .lines()
                .filter_map(|l| match l.split_once("SAVED ") {
                    Some((before, l)) => saved.then(|| format!("{before}{l}\n")),
                    None => Some(format!("{l}\n")),
                })
                .collect();
            text.replace("TOTAL", &total(i, 4, &far).to_string())
                .replace("FAR", &far(i).to_string())
                .replace("BY", &(i - 1).to_string())
        };
        text = text.replace("MY", &i.to_string());
        files.push((format!("part_{i}.rivet"), text));
    }
    let last = PARTS - 1;
    files.push((
        "main.rivet".into(),
        format!(
            "use part_{last}.{{sold_{last}}}\n\non sold_{last} |player, count| {{\n    print(\"{{player.Name}} {{count}}\")\n}}\n"
        ),
    ));
    holds("parts", &files, (PARTS - 1) / TESTED);
}

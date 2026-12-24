//! No name of Rivet's own framework stops a game's. `every_name_of_the_
//! framework` writes a game from the framework's own files: it has a type,
//! a function or a number of its own for each name they give, uses every one
//! of theirs beside it, and runs the same at both levels. So a part added to
//! the framework is held to it without a line here. `tests/names/` is the
//! same as a game would write it, on the rifle, the sword fight, the crowd
//! and the sky.

use std::collections::{BTreeMap, BTreeSet};
use std::path::{Path, PathBuf};
use std::process::Command;

use rivet::framework::FILES;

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

fn passes(game: &Path) {
    for level in ["-O0", "-O1"] {
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .args(["test", level])
            .arg(game)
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

/// What a line of a file declares at its top: the words before the name, and
/// the name.
fn declared(line: &str) -> Option<(Vec<&str>, &str)> {
    let kinds = ["struct", "enum", "trait", "type", "fn", "let", "var"];
    let words: Vec<&str> = line.split(' ').collect();
    let at = words.iter().position(|w| kinds.contains(w))?;
    let plain = |w: &&str| !w.is_empty() && w.chars().all(|c| c.is_ascii_lowercase());
    if !words[..at].iter().all(plain) {
        return None;
    }
    let rest = words.get(at + 1)?;
    let end = rest
        .find(|c: char| !c.is_alphanumeric() && c != '_')
        .unwrap_or(rest.len());
    (end > 0).then(|| (words[..=at].to_vec(), &rest[..end]))
}

/// A game's own `name`, and what a test asks of it.
fn own(name: &str) -> (String, String) {
    if name.chars().all(|c| !c.is_lowercase()) {
        (
            format!("let {name} = \"own\"\n"),
            format!("{name} == \"own\""),
        )
    } else if name.starts_with(|c: char| c.is_uppercase()) {
        (
            format!("pub struct {name} {{\n    own: int = 1\n}}\n"),
            format!("\"{{{name}()}}\" == \"{name}(own: 1)\""),
        )
    } else {
        (
            format!("pub fn {name}() -> string {{\n    \"own\"\n}}\n"),
            format!("{name}() == \"own\""),
        )
    }
}

#[test]
fn every_name_of_the_framework_is_free_for_a_game() {
    let mut gives: BTreeMap<&str, Vec<&str>> = BTreeMap::new();
    let mut whole = BTreeSet::new();
    for (path, text) in FILES {
        let part = path
            .strip_prefix("rivet/")
            .and_then(|p| p.strip_suffix(".rivet"))
            .unwrap();
        for (kind, name) in text.lines().filter_map(declared) {
            if kind[0] == "pub" {
                gives.entry(part).or_default().push(name);
            }
            // A store knows a saved struct by its name, so a game can't have
            // one of the same: the framework's says that it is Rivet's.
            if kind.contains(&"saved") {
                assert!(name.starts_with("Rivet"), "call it `Rivet{name}`");
                continue;
            }
            // What Roblox knows by its name alone.
            if ["remote", "synced", "input", "asset", "tag"]
                .iter()
                .any(|k| kind.contains(k))
            {
                whole.insert((kind.join(" "), name));
            }
        }
    }
    let names: usize = gives.values().map(Vec::len).sum();
    assert!(names > 250, "the framework's files were read: {names}");

    let game = std::env::temp_dir().join(format!("rivet-names-{}", std::process::id()));
    std::fs::create_dir_all(&game).unwrap();
    let mut main = String::new();
    for (part, names) in &gives {
        let mut file = String::new();
        let mut tests = String::new();
        let theirs: Vec<String> = names
            .iter()
            .map(|n| match n.starts_with(|c: char| c.is_uppercase()) {
                true => format!("{n} as RIVET_{n}"),
                false => format!("{n} as rivet_{n}"),
            })
            .collect();
        file += &format!("use rivet.{part}.{{{}}}\n\n", theirs.join(", "));
        for name in names {
            let (item, holds) = own(name);
            file += &format!("{item}\n");
            tests += &format!("    expect({holds})\n");
        }
        file += &format!("pub test fn holds_{part}() {{\n{tests}}}\n");
        std::fs::write(game.join(format!("own_{part}.rivet")), file).unwrap();
        main += &format!("use own_{part}.{{holds_{part}}}\n");
    }
    main += "\n";
    for (kind, name) in &whole {
        main += &match kind.as_str() {
            k if k.contains("remote") => {
                format!("server remote fn {name}(player: Player, n: int) {{\n    print(n)\n}}\n\n")
            }
            k if k.contains("synced") => format!("synced var {name} = 1\n\n"),
            k if k.contains("input") => {
                format!(
                    "client input struct {name} {{\n    @keys(.Q, .ButtonY, touch: nil)\n    next: bool\n}}\n\n"
                )
            }
            k => panic!("say here how a game's own `{k}` named `{name}` is written"),
        };
    }
    for part in gives.keys() {
        main += &format!("test(\"beside rivet.{part}\") {{\n    holds_{part}()\n}}\n\n");
    }
    std::fs::write(game.join("main.rivet"), main).unwrap();
    passes(&game);
    std::fs::remove_dir_all(&game).unwrap();
}

#[test]
fn a_game_with_its_own_way_doing_plan_hit_and_weather() {
    passes(Path::new("tests/names"));
}

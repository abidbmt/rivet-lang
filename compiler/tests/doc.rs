//! `rivet doc` over Rivet's framework: what it shows is what was written, it
//! finds a thing by each name a game has for it, and every part begins with
//! what it is for and a use that compiles.

use std::path::PathBuf;
use std::process::Command;

use rivet::framework::{FILES, GIVEN, inner};
use rivet::optimize::Level;

/// A game of its own for one test.
fn game(tag: &str, main: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("rivet-doc-{tag}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("main.rivet"), main).unwrap();
    dir
}

/// What `rivet doc` prints, and whether it found something.
fn doc(dir: &PathBuf, words: &[&str]) -> (String, bool) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("doc")
        .arg(dir)
        .args(words)
        .output()
        .unwrap();
    let said = [out.stdout, out.stderr].concat();
    (String::from_utf8(said).unwrap(), out.status.success())
}

const PACES: &str = "    -- Backwards and sideways, against forwards.\n    back: number = 0.8\n";

#[test]
fn a_struct_as_it_was_written() {
    let dir = game("written", "print(1)\n");
    for name in [
        "Paces",
        "melee.Paces",
        "rivet.melee.Paces",
        "use rivet.melee.{Paces}",
        "Pacse",
    ] {
        let (said, found) = doc(&dir, &[name]);
        assert!(found, "{name}: {said}");
        assert!(said.contains(PACES), "{name}: {said}");
        assert!(said.contains("`use rivet.melee.{Paces}`"), "{name}: {said}");
        assert!(said.contains("Made in our game "), "{name}: {said}");
    }
    let (said, _) = doc(&dir, &["Fight.step"]);
    assert!(said.contains("able: bool = true"), "{said}");
    assert!(!said.contains("let mine"), "{said}");
    // What only a struct itself uses is counted, and there with `--source`.
    let (said, _) = doc(&dir, &["Views"]);
    assert!(
        said.contains("clears: string") && !said.contains("climbed: number"),
        "{said}"
    );
    assert!(said.contains(" fields that only it uses"), "{said}");
    let (said, _) = doc(&dir, &["rivet.ways.Ways"]);
    assert!(
        said.contains("fn slide(") && !said.contains("fn fresh("),
        "{said}"
    );
    assert!(said.contains(" functions that only it uses"), "{said}");
    let (said, _) = doc(&dir, &["--source", "Views"]);
    assert!(said.contains("climbed: number = 0"), "{said}");
    let (said, _) = doc(&dir, &["--source", "Fight.step"]);
    assert!(
        said.contains("let mine = self.fighting(man.near)"),
        "{said}"
    );
    let _ = std::fs::remove_dir_all(dir);
}

/// The game's own come first, with its own line that makes one, and a game
/// that doesn't parse still answers.
#[test]
fn a_game_with_a_mistake() {
    let dir = game(
        "mistake",
        "use rivet.melee.{Paces}\n\nlet SLOW = Paces(walk: 3, run: 4)\n\n-- A purse.\nstruct Purse {\n    @sent(nearest: 1)\n    coins: int = 5\n}\n\nfn broken( {\n",
    );
    let (said, found) = doc(&dir, &["Purse"]);
    assert!(found && said.contains("coins: int = 5"), "{said}");
    assert!(said.contains("-- A purse.\nstruct Purse {"), "{said}");
    assert!(said.contains("@sent(nearest: 1)"), "{said}");
    let (said, _) = doc(&dir, &["Paces"]);
    assert!(
        said.contains("Made in main.rivet:3:\n\n    let SLOW = Paces(walk: 3, run: 4)\n"),
        "{said}"
    );
    let (said, found) = doc(&dir, &[]);
    assert!(
        found && said.contains("struct Purse\n        A purse.\n"),
        "{said}"
    );
    let _ = std::fs::remove_dir_all(dir);
}

#[test]
fn parts_and_their_files() {
    let dir = game("parts", "print(1)\n");
    let (all, _) = doc(&dir, &["rivet"]);
    let whole = doc(&dir, &["--source", "rivet.melee"]).0;
    for (name, text) in FILES {
        let module = rivet::source::module_of(name);
        assert_eq!(
            all.contains(&format!("\n{module}: ")),
            !inner(text),
            "{all}"
        );
        let (said, found) = doc(&dir, &[&module]);
        assert!(found && said.starts_with(&format!("{name}\n")), "{said}");
        if *name == "rivet/melee.rivet" {
            assert_eq!(whole, *text);
        }
    }
    // A comment names its guide by a path, and the path finds it.
    let (said, _) = doc(&dir, &["docs/guides/swords.md"]);
    assert!(
        said.contains("docs/guides/swords.md#a-move-said-once"),
        "{said}"
    );
    let (said, _) = doc(&dir, &["docs/guides/swords.md#a-move-said-once"]);
    assert!(said.contains("pub let SWORD = Kit("), "{said}");
    let (code, _) = doc(
        &dir,
        &["--source", "docs/guides/swords.md#a-move-said-once"],
    );
    assert_eq!(code, said);
    for page in ["language.md", "docs/style.md"] {
        let (said, found) = doc(&dir, &[page]);
        assert!(found && said.starts_with(page), "{said}");
    }
    let (said, _) = doc(&dir, &["language.md#waiting-and-lifetimes"]);
    assert!(said.contains("await"), "{said}");
    let _ = std::fs::remove_dir_all(dir);
}

/// Each guide a part names is one `rivet doc` shows.
#[test]
fn every_part_names_a_guide_that_is_there() {
    for (name, text) in FILES {
        let top: String = text.lines().take_while(|l| l.starts_with("--")).collect();
        let Some((_, rest)) = top.split_once("How to use it:") else {
            continue;
        };
        let path = rest.replace("--", " ");
        let path = path
            .split_whitespace()
            .next()
            .unwrap()
            .trim_end_matches(['.', ',']);
        assert!(
            rivet::doc::written::page(path, false).is_some(),
            "{name} names {path}"
        );
    }
}

/// Words that name nothing find the part that does it.
#[test]
fn a_question() {
    let dir = game("question", "print(1)\n");
    for (question, part) in [
        ("throw a stone", "rivet.moves"),
        ("how fast one walks", "rivet.walk"),
        ("the engine has no fuel", "rivet.car"),
        ("fog and rain", "rivet.sky"),
        ("camera shake", "rivet.effect"),
        // Asked by readers who had only the command.
        ("show a number with commas", "rivet.text"),
        ("tutorial", "rivet.goals"),
        ("settings menu", "rivet.settings"),
        ("give the camera back to Roblox", "rivet.camera"),
        ("make it rain", "rivet.sky"),
    ] {
        let words: Vec<&str> = question.split(' ').collect();
        let (said, found) = doc(&dir, &words);
        assert!(
            found && said.contains(&format!("\n{part}: ")),
            "{question}: {said}"
        );
    }
    // A word of Rivet's own is no name misspelt, and its form has a section.
    let (said, _) = doc(&dir, &["Moment"]);
    assert!(said.contains("rivet doc language.md#the-clock\n"), "{said}");
    let (said, found) = doc(&dir, &["xyzzy"]);
    assert!(!found && said.contains("`rivet doc rivet` lists"), "{said}");
    let _ = std::fs::remove_dir_all(dir);
}

/// The sample at the top of a part: what is four spaces in.
fn sample(text: &str) -> Option<String> {
    let mut out = String::new();
    for line in text.lines().take_while(|l| l.starts_with("--")) {
        if let Some(code) = line.strip_prefix("--     ") {
            out.push_str(code);
            out.push('\n');
        } else if line == "--" {
            out.push('\n');
        }
    }
    let out = out.trim();
    (!out.is_empty()).then(|| format!("{out}\n"))
}

#[test]
fn every_part_begins_with_a_use_that_compiles() {
    let mut wrong = Vec::new();
    for (name, text) in FILES {
        if inner(text) {
            continue;
        }
        let module = rivet::source::module_of(name);
        let Some(mut code) = sample(text) else {
            wrong.push(format!(
                "{name} begins without its smallest use: `--     use {module}.{{...}}`, right under what it is for"
            ));
            continue;
        };
        if !GIVEN.contains(name) && !code.contains(&format!("use {module}.{{")) {
            wrong.push(format!(
                "the use at the top of {name} has no `use {module}`"
            ));
        }
        let more = "-- It goes on from the lines at the top of `rivet.";
        if let Some(from) = text.lines().find_map(|l| l.strip_prefix(more)) {
            let from = format!("rivet/{}.rivet", from.split('`').next().unwrap());
            let (_, text) = FILES.iter().find(|(n, _)| *n == from).unwrap();
            code = format!("{}\n{code}", sample(text).unwrap());
        }
        let main = vec![("main.rivet".to_string(), code)];
        let file = match rivet::project::load_files(main) {
            Ok(f) => f,
            Err(e) => {
                wrong.push(format!("the use at the top of {name}:\n{}", e.render()));
                continue;
            }
        };
        if let Err(d) = rivet::deep(|| rivet::compile(&file, Level::O1)) {
            let said = rivet::diag::render_all(&d, &file);
            wrong.push(format!("the use at the top of {name}:\n{said}"));
        }
    }
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}

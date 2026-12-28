//! What may be used in a game and not handed on never comes into this
//! repository, which anybody can read: tools/copied.py lays it over an empty
//! file as a place is built (decisions/2026-12-26-0715).

use std::path::{Path, PathBuf};

/// The files that have their real text in a place alone, and all that they
/// hold here but for `use` and what is said of them.
const EMPTY: &[(&str, &str)] = &[(
    "examples/crypt/recorded.rivet",
    "pub let REELS: [string: Reel] = [:]",
)];

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

#[test]
fn what_is_private_is_empty_here() {
    for (file, whole) in EMPTY {
        let text = std::fs::read_to_string(repo().join(file)).unwrap();
        let code: Vec<&str> = text
            .lines()
            .filter(|line| !line.is_empty() && !line.starts_with("--") && !line.starts_with("use "))
            .collect();
        assert_eq!(
            code,
            [*whole],
            "{file} holds what may not be handed on. Put it in the project's folder, in private/, and take it back here"
        );
    }
}

/// Each credits.toml of the repository.
fn credits(at: &Path, found: &mut Vec<PathBuf>) {
    for entry in std::fs::read_dir(at).unwrap().flatten() {
        let (path, name) = (entry.path(), entry.file_name());
        if path.is_dir()
            && !["target", ".git", "node_modules"]
                .iter()
                .any(|skip| name == *skip)
        {
            credits(&path, found);
        } else if name == "credits.toml" {
            found.push(path);
        }
    }
}

/// The files of one `[[credit]]` whose own words say that nobody may hand them on.
fn held_back(credit: &str) -> Vec<&str> {
    let words = credit.to_lowercase();
    if !words.contains("not to be handed on") && !words.contains("mixamo") {
        return Vec::new();
    }
    let files = credit
        .lines()
        .find(|line| line.starts_with("files"))
        .unwrap_or("");
    files.split('"').skip(1).step_by(2).collect()
}

#[test]
fn what_nobody_may_hand_on_is_known_as_private() {
    let mut all = Vec::new();
    credits(&repo(), &mut all);
    assert!(all.len() > 5, "found only {} credits.toml", all.len());
    let mut held = 0;
    for path in all {
        let text = std::fs::read_to_string(&path).unwrap();
        for credit in text.split("[[credit]]").skip(1) {
            for file in held_back(credit) {
                held += 1;
                let whole = path.with_file_name(file);
                let known = EMPTY.iter().any(|(name, _)| whole == repo().join(name));
                assert!(
                    known,
                    "{} may not be handed on, says its credits.toml, and this repository is public. \
                     Take it out, put it in the project's folder in private/<game>/, and leave an empty file \
                     here with its line in EMPTY. What was pushed once stays in the history: tools/CLAUDE.md",
                    whole.display()
                );
            }
        }
    }
    assert!(
        held > 0,
        "no credits.toml says it any more: does this still read them?"
    );
}

#[test]
fn a_file_that_may_not_be_handed_on_is_found() {
    let credit = "\nfiles = [\"art/limp.glb\", \"art/run.glb\"]\nmaker = \"Adobe, Mixamo\"\nlicense = \"free\"\n";
    assert_eq!(held_back(credit), ["art/limp.glb", "art/run.glb"]);
    assert!(held_back("\nfiles = [\"a.glb\"]\nlicense = \"ours\"\n").is_empty());
}

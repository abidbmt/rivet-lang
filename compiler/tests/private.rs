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
            .filter(|line| {
                !line.is_empty() && !line.starts_with("--") && !line.starts_with("use ")
            })
            .collect();
        assert_eq!(
            code,
            [*whole],
            "{file} holds what may not be handed on. Put it in the project's folder, in private/, and take it back here"
        );
    }
}

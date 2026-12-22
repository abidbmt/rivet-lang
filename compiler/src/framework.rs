//! Anvil's own framework: what the games each wrote again, written once in
//! Anvil. Its files are the repository's `framework/` folder, built into the
//! compiler. A game reads one as it reads its own files, `use anvil.note.
//! {tell}`, and only the ones a game uses are part of it.

use std::collections::HashMap;

/// Each file, by its path in a game.
pub const FILES: &[(&str, &str)] = &[
    ("anvil/hits.av", include_str!("../../framework/hits.av")),
    (
        "anvil/language.av",
        include_str!("../../framework/language.av"),
    ),
    ("anvil/note.av", include_str!("../../framework/note.av")),
    (
        "anvil/prelude.av",
        include_str!("../../framework/prelude.av"),
    ),
    ("anvil/random.av", include_str!("../../framework/random.av")),
    ("anvil/round.av", include_str!("../../framework/round.av")),
    ("anvil/text.av", include_str!("../../framework/text.av")),
    ("anvil/time.av", include_str!("../../framework/time.av")),
];

/// The prelude: the file whose `pub` functions every file of a game sees
/// without `use`, as its own names unless it declares the same. It is part of
/// a game that names one of them.
pub const PRELUDE: &str = "anvil/prelude.av";

/// The names the prelude gives.
pub const PRELUDE_NAMES: &[&str] = &["every"];

/// The framework's name, which a game's file or folder can't take.
pub const NAME: &str = "anvil";

/// Its name when Anvil was Rivet: `use rivet.note` is an old form of `use
/// anvil.note`, which reads the same file.
pub const OLD_NAME: &str = "rivet";

/// Whether a path in a game is the framework's.
pub fn owns(path: &str) -> bool {
    path == "anvil.av" || path.starts_with("anvil/")
}

/// The file a `use anvil.x` reads.
pub fn file(path: &[String]) -> String {
    match path {
        [_] => format!("{NAME}.av"),
        _ => format!("{NAME}/{}.av", path[1..].join("/")),
    }
}

/// What a `use` of a file the framework doesn't have hears.
pub fn missing(file: &str) -> String {
    let have: Vec<String> = FILES
        .iter()
        .filter(|(f, _)| *f != PRELUDE)
        .map(|(f, _)| format!("`{}`", crate::source::module_of(f)))
        .collect();
    format!(
        "Anvil's framework has no `{}`: it has {}",
        crate::source::module_of(file),
        have.join(" and ")
    )
}

/// Adds the framework's files to a game's texts. A game's own file named
/// as one of them is an error.
pub fn add(all: &[String], texts: &mut HashMap<String, String>) -> Result<(), String> {
    if let Some(mine) = all.iter().find(|f| owns(f)) {
        return Err(format!(
            "{mine}: `{NAME}` is the name of Anvil's own framework: name the file or folder another way"
        ));
    }
    for (name, text) in FILES {
        texts.insert(name.to_string(), text.to_string());
    }
    Ok(())
}

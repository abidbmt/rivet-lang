//! What a game keeps from when Anvil was Rivet: `.rivet` files, `rivet.toml`
//! and `rivet.lock`. A game that has one doesn't load: it is an old form,
//! whose fix `anvil fix` makes before it reads the game, renaming each file
//! and writing the toml's and the lock's words as Anvil's.

use std::path::{Path, PathBuf};

use crate::diag::{Diagnostic, Fix};
use crate::source::Span;

/// The extension Anvil's files had.
pub const OLD_EXT: &str = "rivet";
/// The files `anvil.toml` and `anvil.lock` were.
pub const OLD_MANIFEST: &str = "rivet.toml";
pub const OLD_LOCK: &str = "rivet.lock";

/// The name a file Rivet named takes now, or none for any other file.
pub fn new_name(name: &str) -> Option<String> {
    if name == OLD_MANIFEST {
        return Some(crate::packages::MANIFEST.to_string());
    }
    if name == OLD_LOCK {
        return Some(crate::packages::LOCK.to_string());
    }
    let stem = name.strip_suffix(&format!(".{OLD_EXT}"))?;
    (!stem.is_empty()).then(|| format!("{stem}.av"))
}

/// Each file under `dir` named as Rivet named it, by its path, sorted: not in
/// the build folder, the packages Anvil puts in, or a hidden folder.
pub fn old_files(dir: &Path) -> Vec<PathBuf> {
    let mut out = Vec::new();
    walk(dir, &mut out);
    out.sort();
    out
}

fn walk(dir: &Path, out: &mut Vec<PathBuf>) {
    let Ok(entries) = std::fs::read_dir(dir) else {
        return;
    };
    for e in entries.flatten() {
        let path = e.path();
        let name = e.file_name().to_string_lossy().into_owned();
        if path.is_dir() {
            if !name.starts_with('.') && name != "build" && name != crate::packages::FOLDER {
                walk(&path, out);
            }
        } else if new_name(&name).is_some() {
            out.push(path);
        }
    }
}

/// The error for the first file named as Rivet named it in the game at
/// `dir`, or in the game whose place `dir` is, at its path from `dir`: an
/// old form, whose fix names it as Anvil does.
pub fn check(dir: &Path) -> Result<(), crate::project::LoadError> {
    let mut found = old_files(dir);
    // A place's game keeps its toml, and the files its places share, above it.
    if let Some(parent) = dir.parent().filter(|p| !p.as_os_str().is_empty())
        && (parent.join(OLD_MANIFEST).is_file() || parent.join(crate::packages::MANIFEST).is_file())
    {
        for p in old_files(parent) {
            if !found.contains(&p) {
                found.push(p);
            }
        }
    }
    let Some(path) = found.first() else {
        return Ok(());
    };
    let name = path.file_name().unwrap().to_string_lossy().into_owned();
    let to = new_name(&name).unwrap();
    let shown = path
        .strip_prefix(dir)
        .unwrap_or(path)
        .to_string_lossy()
        .replace('\\', "/");
    let text = std::fs::read_to_string(path).unwrap_or_default();
    let more = match found.len() {
        1 => String::new(),
        2 => ", and the other file Rivet named".to_string(),
        n => format!(", and the other {} files Rivet named", n - 1),
    };
    let d = Diagnostic::new(
        Span { start: 0, end: 0 },
        format!("Rivet is Anvil now: `{name}` is `{to}`"),
    )
    .help(format!("`anvil fix` renames it{more}"))
    .old_form(Fix::Rename {
        title: format!("Name it `{to}`"),
        to,
    });
    Err(crate::project::LoadError::At {
        file: shown,
        text,
        diag: Box::new(d),
    })
}

/// Renames each file under `path` named as Rivet named it, or `path` itself
/// when it is one, and writes a toml's or a lock's Rivet words as Anvil's.
/// Gives each new path, and the path `anvil fix` goes on with.
pub fn rename(path: &Path) -> Result<(Vec<PathBuf>, PathBuf), String> {
    let (old, mut next) = if path.is_dir() {
        (old_files(path), path.to_path_buf())
    } else {
        (vec![path.to_path_buf()], path.to_path_buf())
    };
    let mut done = Vec::new();
    for from in old {
        let name = from
            .file_name()
            .map_or(String::new(), |n| n.to_string_lossy().into_owned());
        let Some(to_name) = new_name(&name) else {
            continue;
        };
        let to = from.with_file_name(&to_name);
        if to.exists() {
            return Err(format!(
                "{} and {} are both here: keep one",
                from.display(),
                to.display()
            ));
        }
        let text =
            std::fs::read_to_string(&from).map_err(|e| format!("{}: {e}", from.display()))?;
        let text = if name == OLD_MANIFEST || name == OLD_LOCK {
            toml_words(&text)
        } else {
            text
        };
        std::fs::write(&to, text).map_err(|e| format!("{}: {e}", to.display()))?;
        std::fs::remove_file(&from).map_err(|e| format!("{}: {e}", from.display()))?;
        if from == path {
            next = to.clone();
        }
        done.push(to);
    }
    Ok((done, next))
}

/// A `rivet.toml` or `rivet.lock` with its Rivet words as Anvil's: the
/// version a game needs (`rivet = "0.2.14"`), a package of the registry
/// (`"rivet:scope/name@1.0.0"`), the lock's Anvil packages (`[[rivet]]`,
/// `tally = "rivet"`), and the comments.
fn toml_words(text: &str) -> String {
    let mut out = String::new();
    for line in text.split_inclusive('\n') {
        let trimmed = line.trim_start();
        let line = if trimmed.starts_with('#') {
            line.replace("Rivet", "Anvil").replace("rivet", "anvil")
        } else if trimmed.starts_with("[[rivet]]") {
            line.replacen("[[rivet]]", "[[anvil]]", 1)
        } else {
            let mut l = line.to_string();
            if let Some(rest) = trimmed.strip_prefix("rivet")
                && rest.trim_start().starts_with('=')
            {
                l = line.replacen("rivet", "anvil", 1);
            }
            l.replace("\"rivet:", "\"anvil:")
                .replace("= \"rivet\"", "= \"anvil\"")
        };
        out.push_str(&line);
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn names() {
        assert_eq!(new_name("main.rivet").as_deref(), Some("main.av"));
        assert_eq!(new_name("rivet.toml").as_deref(), Some("anvil.toml"));
        assert_eq!(new_name("rivet.lock").as_deref(), Some("anvil.lock"));
        assert_eq!(new_name(".rivet"), None);
        assert_eq!(new_name("main.av"), None);
    }

    #[test]
    fn toml() {
        let old = "# The Rivet this game needs, or newer.\nrivet = \"0.2.14\"\n\n[packages]\nkit = \"rivet:abid/kit@1.0.0\"\n";
        assert_eq!(
            toml_words(old),
            "# The Anvil this game needs, or newer.\nanvil = \"0.2.14\"\n\n[packages]\nkit = \"anvil:abid/kit@1.0.0\"\n"
        );
        let lock = "[game]\ntally = \"rivet\"\n\n[[rivet]]\nname = \"tally\"\n";
        assert_eq!(
            toml_words(lock),
            "[game]\ntally = \"anvil\"\n\n[[anvil]]\nname = \"tally\"\n"
        );
    }
}

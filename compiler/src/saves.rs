//! `saves.lock`: the data store each saved struct of a game keeps its
//! players' saves in, as the game's builds made them. A build writes it; a
//! check reads it, and a saved struct an earlier build had that the game no
//! longer keeps is an error, since its saves would be lost with no word:
//!
//! ```toml
//! # Written by rivet: ...
//!
//! [saves]
//! Garden = "Yard"
//! ```
//!
//! Each key is a data store, and its value the saved struct that keeps its
//! saves there: `Yard`, renamed from `Garden` with `@was(Garden)` before it.
//! A store taken out of the lock by hand lets its saves go.

use std::path::Path;

use crate::diag::Diagnostic;
use crate::names::{Names, Sym};
use crate::packages::toml;
use crate::source::{SourceFile, Span};
use crate::typed::{Program, StructId};

/// The file beside the game's `main.rivet` that keeps the stores.
pub const LOCK: &str = "saves.lock";

/// The stores the lock names, each with the saved struct that kept its
/// saves there; `None` when there is no lock.
pub fn read(dir: &Path) -> Result<Option<Vec<(String, String)>>, String> {
    let path = dir.join(LOCK);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(None);
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let mut stores = Vec::new();
    for t in toml::parse(&text).map_err(at)? {
        match (t.name.as_str(), t.array) {
            ("", false) if t.entries.is_empty() => {}
            ("saves", false) => {
                for (k, v, line) in &t.entries {
                    let toml::Val::Str(name) = v else {
                        return Err(at(format!(
                            "line {line}: `{k}` takes the name of the saved struct that keeps its saves, `{k} = \"{k}\"`"
                        )));
                    };
                    stores.push((k.clone(), name.clone()));
                }
            }
            (name, _) => {
                return Err(at(format!(
                    "line {}: saves.lock holds one table, `[saves]`, and not `[{name}]`",
                    t.line
                )));
            }
        }
    }
    Ok(Some(stores))
}

/// Each saved struct's data store and its name, in the order the game
/// declares them.
pub fn of(p: &Program) -> Vec<(String, String)> {
    p.structs
        .iter()
        .filter(|s| s.saved)
        .map(|s| (s.kept_name().to_string(), s.name.clone()))
        .collect()
}

/// Writes the lock with the game's stores, when they differ from what it
/// holds. A game that saves nothing and has no lock gets none.
pub fn write(dir: &Path, stores: &[(String, String)]) -> Result<(), String> {
    let had = read(dir)?;
    if had.is_none() && stores.is_empty() {
        return Ok(());
    }
    let mut sorted = stores.to_vec();
    sorted.sort();
    if let Some(mut had) = had {
        had.sort();
        if had == sorted {
            return Ok(());
        }
    }
    let mut out = String::from(
        "# Written by rivet: the data store each saved struct keeps its players' saves in. A build adds each new one; taken out, a store's saves are let go.\n\n[saves]\n",
    );
    for (store, name) in &sorted {
        out.push_str(&format!("{} = {}\n", toml::key(store), toml::quote(name)));
    }
    let path = dir.join(LOCK);
    std::fs::write(&path, out).map_err(|e| format!("{}: {e}", path.display()))
}

/// The stores the lock names that no saved struct of the game keeps its
/// saves in now: each an error, on the saved struct that is new since, as a
/// rename would be, or else at the top of the game's main file.
pub fn lost(p: &Program, names: &Names, file: &SourceFile) -> Vec<Diagnostic> {
    let Some(locked) = &file.saves else {
        return Vec::new();
    };
    let now = of(p);
    let mut new = p
        .structs
        .iter()
        .enumerate()
        .filter(|(_, s)| s.saved && !locked.iter().any(|(store, _)| store == s.kept_name()))
        .map(|(i, _)| i);
    let mut out = Vec::new();
    for (store, name) in locked {
        if now.iter().any(|(s, _)| s == store) {
            continue;
        }
        let let_go = format!("to let them go, take `{store}` out of saves.lock");
        // Where they are, when it isn't the name they were kept by.
        let kept = if store == name {
            String::new()
        } else {
            format!(", in the data store `{store}`")
        };
        match new.next() {
            Some(i) => {
                let s = &p.structs[i];
                let at = names
                    .defs
                    .iter()
                    .find(|(_, d)| *d == Sym::Struct(i as StructId))
                    .map_or(Span::default(), |(at, _)| *at);
                out.push(
                    Diagnostic::new(
                        at,
                        format!(
                            "`{}` is a new saved struct, and none keeps the saves `{name}` kept in an earlier build{kept}",
                            s.name
                        ),
                    )
                    .help(format!(
                        "if `{}` is `{name}` renamed, write `@was({store})` above it, and every player keeps their save; {let_go}",
                        s.name
                    )),
                );
            }
            None => {
                let at = file.parts.last().map_or(Span::default(), |m| {
                    Span::new(m.start as usize, m.start as usize)
                });
                out.push(
                    Diagnostic::new(
                        at,
                        format!(
                            "no saved struct keeps the saves `{name}` kept in an earlier build{kept}"
                        ),
                    )
                    .help(format!(
                        "a saved struct renamed keeps them with `@was({store})` above it; {let_go}"
                    )),
                );
            }
        }
    }
    out
}

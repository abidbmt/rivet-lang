//! Rivet's framework as files an editor can open. It is built into the
//! compiler, so a jump into it goes to a copy in Rivet's cache folder, which
//! nobody can write in: another copy for each framework, by its text.

use std::collections::hash_map::DefaultHasher;
use std::hash::{Hash, Hasher};
use std::path::{Path, PathBuf};
use std::sync::LazyLock;

/// Each file by its name in a game, and its text.
pub static TEXTS: LazyLock<Vec<(String, String)>> = LazyLock::new(crate::framework::texts);

/// Where the copies of every framework are.
static ALL: LazyLock<Option<PathBuf>> = LazyLock::new(|| {
    let cache = crate::packages::registry::cache().ok()?;
    Some(std::path::absolute(cache).ok()?.join("framework"))
});

/// Where this one's are.
static HERE: LazyLock<Option<PathBuf>> = LazyLock::new(|| {
    let mut h = DefaultHasher::new();
    TEXTS.hash(&mut h);
    Some(ALL.as_ref()?.join(format!("{:016x}", h.finish())))
});

/// Where a file of the framework is, by its name in a game.
pub fn path(name: &str) -> Option<PathBuf> {
    Some(HERE.as_ref()?.join(name))
}

/// Whether a file is a copy of one of the framework's.
pub fn owns(path: &Path) -> bool {
    ALL.as_ref().is_some_and(|all| path.starts_with(all))
}

/// Writes the copy of a file, if it isn't there yet.
pub fn write(name: &str) {
    let (Some(path), Some((_, text))) = (path(name), TEXTS.iter().find(|(n, _)| n == name)) else {
        return;
    };
    if path.is_file() {
        return;
    }
    // Whole at once, so that another server never reads half of it.
    let part = path.with_extension(format!("{}.part", std::process::id()));
    let written = path
        .parent()
        .map_or(Ok(()), std::fs::create_dir_all)
        .and_then(|_| std::fs::write(&part, text))
        .and_then(|_| {
            let mut may = std::fs::metadata(&part)?.permissions();
            may.set_readonly(true);
            std::fs::set_permissions(&part, may)
        })
        .and_then(|_| std::fs::rename(&part, &path));
    if written.is_err() {
        let _ = std::fs::remove_file(&part);
    }
}

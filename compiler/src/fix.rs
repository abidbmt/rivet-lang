//! `rivet fix`: code written in a form Rivet has changed, rewritten in the
//! form that replaced it. A change to a form keeps the old form as an
//! error whose first fix writes the new one (`Diagnostic::old_form`); this
//! makes those fixes in a game's files, and checks again, until none is
//! left. Once the game checks, it makes each warning's sure fix too
//! (`Diagnostic::sure`): `>` for a sort's `>=`, `math.lerp` for a lerp
//! written out. Every other fix is the editor's to offer, and the person's
//! to pick: a near name is a guess.

use std::path::{Path, PathBuf};

use crate::diag::Diagnostic;
use crate::editor::fixes;
use crate::project::Mistakes;
use crate::source::{SourceFile, Span};

/// One rewrite: the file, its line and column there before the rewrite,
/// what the fix did, and whether it mended a warning rather than an old
/// form.
#[derive(Debug, Clone, PartialEq)]
pub struct Fixed {
    pub path: PathBuf,
    pub line: u32,
    pub col: u32,
    pub what: String,
    pub warning: bool,
}

/// What `rivet fix` did to a game or a file: each rewrite, and the errors
/// left, as `rivet check` prints them, or nothing when it checks.
#[derive(Debug, Default)]
pub struct Report {
    pub fixed: Vec<Fixed>,
    pub errors: String,
}

/// More rounds than any change of form needs: each round makes every fix
/// the check found, and an old form inside another shows the next round.
const ROUNDS: usize = 30;

/// A fix to make: the part (file) it changes, its edits there, its title,
/// and whether it mends a warning.
type Wanted = (usize, Vec<(Span, String)>, String, bool);

/// What one check reads: a place of a game, or a file alone.
enum Unit {
    Game {
        dir: PathBuf,
        root: PathBuf,
        /// Only this file is written, when `rivet fix` named one file of a
        /// game.
        only: Option<PathBuf>,
    },
    Alone(PathBuf),
}

/// Rewrites each old form in `path`: a game, each of its places; a file of
/// a game, which is read with the game and written alone; a file that is
/// no game's, alone; or any other folder, every game and file in it.
pub fn fix(path: &Path, log: &mut dyn FnMut(&str)) -> Result<Report, String> {
    let mut units = Vec::new();
    units_of(path, &mut units)?;
    let mut report = Report::default();
    for unit in &units {
        let done = match unit {
            Unit::Game { root, .. } => crate::packages::install(root, log).map(|_| ()),
            Unit::Alone(_) => Ok(()),
        }
        .and_then(|_| fix_unit(unit, &mut report));
        // A game that can't be read is said, and the rest still fixed.
        if let Err(e) = done {
            report.errors.push_str(e.trim_end());
            report.errors.push('\n');
        }
    }
    Ok(report)
}

fn units_of(path: &Path, out: &mut Vec<Unit>) -> Result<(), String> {
    if path.is_dir() {
        if let Some(places) = crate::project::places(path)? {
            for p in places {
                out.push(Unit::Game {
                    dir: path.join(p),
                    root: path.to_path_buf(),
                    only: None,
                });
            }
            return Ok(());
        }
        if path.join("main.rivet").is_file() {
            out.push(Unit::Game {
                dir: path.to_path_buf(),
                root: crate::project::root_of(path)?,
                only: None,
            });
            return Ok(());
        }
        let mut entries: Vec<PathBuf> = std::fs::read_dir(path)
            .map_err(|e| format!("{}: {e}", path.display()))?
            .filter_map(|e| e.ok().map(|e| e.path()))
            .collect();
        entries.sort();
        for e in entries {
            let name = e
                .file_name()
                .map_or(String::new(), |n| n.to_string_lossy().into_owned());
            if name.starts_with('.') || name == "build" || name == crate::packages::FOLDER {
                continue;
            }
            if e.is_dir() || name.ends_with(".rivet") {
                units_of(&e, out)?;
            }
        }
        return Ok(());
    }
    if !path.is_file() {
        return Err(format!("{}: no such file or folder", path.display()));
    }
    let dir = path.parent().filter(|d| !d.as_os_str().is_empty());
    match dir {
        Some(dir) if crate::project::is_game(dir) => out.push(Unit::Game {
            dir: dir.to_path_buf(),
            root: crate::project::root_of(dir)?,
            only: Some(path.to_path_buf()),
        }),
        None if Path::new("main.rivet").is_file() => out.push(Unit::Game {
            dir: PathBuf::from("."),
            root: crate::project::root_of(Path::new("."))?,
            only: Some(path.to_path_buf()),
        }),
        _ => out.push(Unit::Alone(path.to_path_buf())),
    }
    Ok(())
}

/// What `unit` holds, with every mistake it has when a file doesn't parse.
fn load(unit: &Unit) -> Result<(SourceFile, Vec<Diagnostic>), String> {
    match unit {
        Unit::Game { dir, .. } => match crate::project::load_or_mistakes(dir) {
            Ok(file) => Ok((file, Vec::new())),
            Err(Mistakes::In(file, diags)) => Ok((*file, diags)),
            Err(Mistakes::Io(e)) => Err(e),
        },
        Unit::Alone(path) => {
            let text =
                std::fs::read_to_string(path).map_err(|e| format!("{}: {e}", path.display()))?;
            let name = path
                .file_name()
                .map_or("main.rivet".into(), |n| n.to_string_lossy().into_owned());
            Ok((SourceFile::alone(name, text), Vec::new()))
        }
    }
}

/// Where a part (file) of what `unit` read is on disk, when `rivet fix`
/// may write it: never a package's or the framework's.
fn path_of(unit: &Unit, file: &SourceFile, part: usize) -> Option<PathBuf> {
    match unit {
        Unit::Alone(path) => {
            (!crate::framework::owns(&file.parts[part].name)).then(|| path.clone())
        }
        Unit::Game { root, only, .. } => {
            let name = &file.parts[part].name;
            if crate::source::package_of(name).is_some() || crate::framework::owns(name) {
                return None;
            }
            let path = root.join(name);
            match only {
                Some(o) if !same(o, &path) => None,
                _ => Some(path),
            }
        }
    }
}

fn same(a: &Path, b: &Path) -> bool {
    match (a.canonicalize(), b.canonicalize()) {
        (Ok(a), Ok(b)) => a == b,
        _ => a == b,
    }
}

/// What a check of `file` finds: its errors, if it has any, and true;
/// else its warnings, and false. `unread` are the mistakes found while it
/// was read.
fn found(file: &SourceFile, unread: Vec<Diagnostic>) -> (Vec<Diagnostic>, bool) {
    if !unread.is_empty() {
        return (unread, true);
    }
    match crate::warnings(file) {
        Ok(warnings) => (warnings, false),
        Err(errors) => (errors, true),
    }
}

fn fix_unit(unit: &Unit, report: &mut Report) -> Result<(), String> {
    for _ in 0..ROUNDS {
        let (file, unread) = load(unit)?;
        let (left, failed) = found(&file, unread);
        // Each old form's fix, or once it checks each sure fix of a
        // warning, as edits by the part they change.
        let mut wanted: Vec<Wanted> = Vec::new();
        for d in &left {
            let Some(fix) = d.rewrite() else {
                continue;
            };
            let Some(edits) = fixes::in_parts(&file, d.span, fix) else {
                continue;
            };
            let Some(&(part, _, _)) = edits.first() else {
                continue;
            };
            if edits.iter().any(|e| e.0 != part) || path_of(unit, &file, part).is_none() {
                continue;
            }
            let edits: Vec<(Span, String)> = edits.into_iter().map(|(_, s, t)| (s, t)).collect();
            // Two `for`s over one struct ask for one `: Iterator`.
            if wanted.iter().any(|(p, e, _, _)| *p == part && *e == edits) {
                continue;
            }
            // A fix that meets one already taken waits for the next round.
            let meets = wanted.iter().any(|(p, e, _, _)| {
                *p == part
                    && e.iter().any(|(a, _)| {
                        edits
                            .iter()
                            .any(|(b, _)| a.start <= b.end && b.start <= a.end)
                    })
            });
            if !meets {
                wanted.push((part, edits, fix.title(), d.is_warning()));
            }
        }
        if wanted.is_empty() {
            if failed {
                report
                    .errors
                    .push_str(&crate::diag::render_all(&left, &file));
            }
            return Ok(());
        }
        let mut round = Vec::new();
        let mut parts: Vec<usize> = wanted.iter().map(|w| w.0).collect();
        parts.sort();
        parts.dedup();
        for part in parts {
            let path = path_of(unit, &file, part).expect("a part rivet fix writes");
            let base = file.parts[part].start;
            let end = file
                .parts
                .get(part + 1)
                .map_or(file.text.len(), |p| p.start as usize);
            let mut text = file.text[base as usize..end].to_string();
            let mut edits: Vec<&(Span, String)> = Vec::new();
            let mut done: Vec<Fixed> = Vec::new();
            for (_, e, title, warning) in wanted.iter().filter(|w| w.0 == part) {
                let (line, col) = file.line_col(base + e[0].0.start);
                done.push(Fixed {
                    path: path.clone(),
                    line,
                    col,
                    what: title.clone(),
                    warning: *warning,
                });
                edits.extend(e.iter());
            }
            edits.sort_by_key(|(s, _)| std::cmp::Reverse((s.start, s.end)));
            for (s, t) in edits {
                text.replace_range(s.start as usize..s.end as usize, t);
            }
            std::fs::write(&path, text).map_err(|e| format!("{}: {e}", path.display()))?;
            round.extend(done);
        }
        round.sort_by(|a, b| (&a.path, a.line, a.col).cmp(&(&b.path, b.line, b.col)));
        report.fixed.extend(round);
    }
    let (file, unread) = load(unit)?;
    let (left, failed) = found(&file, unread);
    if failed {
        report
            .errors
            .push_str(&crate::diag::render_all(&left, &file));
    }
    Ok(())
}

//! `rivet convert`: a Luau game written again in Rivet.
//!
//! The game is read as Rojo lays it out (`packages::tree`): each script and
//! module of the place is a `Unit`. `infer` works out what every value is
//! across the files; `write` writes each file's Rivet as a person porting it
//! would. The Rivet is laid out by `rivet fmt` and checked. A file that
//! can't be written, or whose Rivet the checker refuses, is kept as Luau, at
//! its path in the place under `place/`, and the Rivet that uses it names
//! it by `use "@game/..."`: the game still builds, part Rivet, part Luau, as
//! Zig's translate-c keeps what it can't translate as an extern.

pub mod connections;
pub mod infer;
pub mod luau;
pub mod place;
pub mod remotes;
pub mod write;

use std::collections::HashSet;
use std::path::Path;

use crate::packages::tree::{self, Item, Kind};
use infer::{Unit, UnitKind};

/// A game written again in Rivet.
pub struct Converted {
    /// Each Rivet file, by its name in the project: `main.rivet`.
    pub files: Vec<(String, String)>,
    /// Each file kept as Luau: its path in the place, under `place/`, as
    /// Rojo names it (`place/ServerScriptService/Modules/Shop.luau`), its
    /// source, and why.
    pub kept: Vec<(String, String, String)>,
    /// What the Rivet says differently, or leaves out, by file and line.
    pub notes: Vec<String>,
    /// The files of the game that aren't converted: tests, packages, and
    /// what the place leaves out.
    pub left: Vec<String>,
    /// Rivet's warnings on the Rivet written, each naming a form of
    /// Rivet's the code could be rewritten in, by hand: `file:line: why`.
    pub warnings: Vec<String>,
    /// For a game read from a place file, the rest of the place, as the
    /// files the game keeps: `place/Workspace/Map.rbxmx` and its bytes.
    pub world: Vec<(String, Vec<u8>)>,
}

/// The game in `dir`, a folder laid out for Rojo or a place file, written in
/// Rivet. `keep` names files to keep as Luau
/// by their path in the place (`ServerScriptService/Modules/Shop`); `check`
/// checks the Rivet in `scratch`, a folder of its own, keeping each file
/// the checker refuses.
pub fn convert(dir: &Path, keep: &[String], scratch: &Path) -> Result<Converted, String> {
    // Each script: its path in the place, its kind, its source and the file
    // it was read from, as the notes name it.
    let mut found: Vec<(Vec<String>, UnitKind, String, String)> = Vec::new();
    let mut world = Vec::new();
    let mut left: Vec<String>;
    if place::is_place(dir) {
        let read = place::read(dir)?;
        left = read.left;
        world = read.world;
        for s in read.scripts {
            let ext = match s.kind {
                UnitKind::Server => ".server.lua",
                UnitKind::Client => ".client.lua",
                UnitKind::Module => ".lua",
            };
            let file = format!("{}{ext}", s.path.join("/"));
            found.push((s.path, s.kind, s.source, file));
        }
    } else {
        let package = tree::game(dir, "game")?;
        left = package
            .left
            .iter()
            .filter(|l| !l.contains("in default.project.json"))
            .cloned()
            .collect();
        let mut items = Vec::new();
        collect(&package.top, &mut Vec::new(), &mut items, &mut left);
        for (path, item) in items {
            let kind = match item.kind {
                Kind::Script => UnitKind::Server,
                Kind::Local => UnitKind::Client,
                _ => UnitKind::Module,
            };
            let file = item.file.as_ref().map_or(path.join("/"), |f| {
                f.strip_prefix(dir)
                    .unwrap_or(f)
                    .to_string_lossy()
                    .replace('\\', "/")
            });
            found.push((path, kind, item.source.clone(), file));
        }
    }
    let mut units = Vec::new();
    let mut sources = Vec::new();
    let mut next = 0;
    // The ids each unit's expressions were given, first to last, so a
    // `require` is known by the unit it is in.
    let mut ids = Vec::new();
    for (path, kind, source, file) in found {
        let first = next;
        let chunk = luau::parse_with(&source, &mut next).map_err(|e| format!("{file}: {e}"))?;
        ids.push(first..next);
        units.push(Unit {
            path,
            kind,
            chunk,
            file,
        });
        sources.push(source);
    }
    if units.is_empty() {
        return Err(format!("{}: no Luau scripts or modules", dir.display()));
    }
    let types = infer::infer(&units);
    let mut kept: HashSet<usize> = HashSet::new();
    let mut why: Vec<Option<String>> = vec![None; units.len()];
    for (i, u) in units.iter().enumerate() {
        if keep.iter().any(|k| k.trim_matches('/') == u.path.join("/")) {
            kept.insert(i);
            why[i] = Some("kept as asked".into());
        }
    }
    // Each module a unit requires: one kept as Luau still requires it by
    // its path in the place, so it stays Luau too.
    let mut required: Vec<(usize, usize)> = types
        .requires
        .iter()
        .filter_map(|(id, &m)| {
            let by = ids.iter().position(|r| r.contains(id))?;
            Some((by, m))
        })
        .collect();
    required.sort();
    let _ = std::fs::remove_dir_all(scratch);
    loop {
        loop {
            let mut more = false;
            for &(by, m) in &required {
                if kept.contains(&by) && kept.insert(m) {
                    why[m] = Some(format!(
                        "required by {}, which stays Luau",
                        units[by].path.join("/")
                    ));
                    more = true;
                }
            }
            if !more {
                break;
            }
        }
        let game = write::Game::new(&units, &types, kept.clone());
        let mut files = Vec::new();
        let mut notes = Vec::new();
        let mut refused = false;
        for i in 0..units.len() {
            if kept.contains(&i) {
                continue;
            }
            // A file the writer can't take yet is kept as Luau, with the
            // reason, so one file never stops the whole game.
            let written = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
                write::Writer::new(&game, i).write()
            }));
            let (text, unit_notes) = match written {
                Ok(w) => w,
                Err(e) => {
                    let what = e
                        .downcast_ref::<&str>()
                        .map(|s| s.to_string())
                        .or_else(|| e.downcast_ref::<String>().cloned())
                        .unwrap_or_default();
                    kept.insert(i);
                    why[i] = Some(format!("rivet convert can't write it yet ({what})"));
                    refused = true;
                    continue;
                }
            };
            if let Ok(d) = std::env::var("RIVET_CONVERT_DUMP") {
                let _ = std::fs::create_dir_all(&d);
                let _ = std::fs::write(
                    Path::new(&d).join(format!("{}.rivet", game.files[i])),
                    &text,
                );
            }
            if let Some(n) = unit_notes.iter().find(|n| n.blocks) {
                kept.insert(i);
                why[i] = Some(format!("line {}: {}", n.line, n.text));
                refused = true;
                continue;
            }
            let text = match crate::syntax::format::format(&text) {
                Ok(t) => t,
                Err(d) => {
                    let f = crate::source::SourceFile::new(
                        format!("{}.rivet", game.files[i]),
                        text.clone(),
                    );
                    kept.insert(i);
                    why[i] = Some(format!(
                        "the Rivet written doesn't read: {}",
                        d.render(&f).trim_end()
                    ));
                    refused = true;
                    continue;
                }
            };
            for n in &unit_notes {
                notes.push(format!("{}:{}: {}", units[i].file, n.line, n.text));
            }
            files.push((i, format!("{}.rivet", game.files[i]), text));
        }
        if refused {
            continue;
        }
        if !files.iter().any(|(_, f, _)| f == "main.rivet") {
            files.push((usize::MAX, "main.rivet".into(), String::new()));
        }
        // The checker, on the files as they'd be written.
        let _ = std::fs::remove_dir_all(scratch);
        std::fs::create_dir_all(scratch).map_err(|e| format!("{}: {e}", scratch.display()))?;
        for (_, name, text) in &files {
            std::fs::write(scratch.join(name), text).map_err(|e| e.to_string())?;
        }
        let source = crate::project::load(scratch)?;
        let (errors, warned) = match crate::warnings(&source) {
            Ok(w) => (Vec::new(), w),
            Err(d) => (d, Vec::new()),
        };
        let mut blamed = HashSet::new();
        for d in &errors {
            let part = &source.parts[source.part_at(d.span.start)];
            if let Some((i, _, _)) = files.iter().find(|(_, n, _)| *n == part.name)
                && *i != usize::MAX
                && blamed.insert(*i)
            {
                let (line, _) = source.line_col(d.span.start);
                why[*i] = Some(format!("{}:{line}: {}", part.name, d.message));
            }
        }
        if !errors.is_empty() && blamed.is_empty() {
            return Err(crate::diag::render_all(&errors, &source));
        }
        if !blamed.is_empty() {
            kept.extend(blamed);
            continue;
        }
        let mut kept_units: Vec<usize> = kept.iter().copied().collect();
        kept_units.sort();
        // A script that holds others kept as Luau, or a world file, is its
        // folder's `init`, as Rojo writes it.
        let holds = |path: &[String]| {
            let inside = |p: &[String]| p.len() > path.len() && p.starts_with(path);
            kept_units.iter().any(|&j| inside(&units[j].path))
                || world.iter().any(|(f, _)| {
                    let p: Vec<String> = f
                        .trim_start_matches("place/")
                        .split('/')
                        .map(str::to_string)
                        .collect();
                    inside(&p)
                })
        };
        let kept_files = kept_units
            .iter()
            .map(|&i| {
                let u = &units[i];
                let ext = match u.kind {
                    UnitKind::Server => ".server.luau",
                    UnitKind::Client => ".client.luau",
                    UnitKind::Module => ".luau",
                };
                let file = if holds(&u.path) {
                    format!("place/{}/init{ext}", u.path.join("/"))
                } else {
                    format!("place/{}{ext}", u.path.join("/"))
                };
                (file, sources[i].clone(), why[i].clone().unwrap_or_default())
            })
            .collect();
        let warnings = warned
            .iter()
            .map(|d| {
                let part = &source.parts[source.part_at(d.span.start)];
                let (line, _) = source.line_col(d.span.start);
                match &d.help {
                    Some(h) => format!("{}:{line}: {}: {h}", part.name, d.message),
                    None => format!("{}:{line}: {}", part.name, d.message),
                }
            })
            .collect();
        return Ok(Converted {
            files: files.into_iter().map(|(_, n, t)| (n, t)).collect(),
            kept: kept_files,
            notes,
            left,
            warnings,
            world,
        });
    }
}

/// What `rivet convert` says: the files written, those kept as Luau and
/// why, and the notes.
pub fn report(c: &Converted) -> String {
    let mut out = String::new();
    for (name, text) in &c.files {
        let lines = text
            .lines()
            .filter(|l| !l.trim().is_empty() && !l.trim().starts_with("--"))
            .count();
        out += &format!("wrote {name}, {lines} lines\n");
    }
    for (name, _, why) in &c.kept {
        out += &format!("kept {name} as Luau: {why}\n");
    }
    for (name, bytes) in &c.world {
        out += &format!(
            "kept {name}, {} KB of the place\n",
            bytes.len().div_ceil(1024)
        );
    }
    for l in &c.left {
        out += &format!("left {l}\n");
    }
    for n in &c.notes {
        out += &format!("note {n}\n");
    }
    for w in &c.warnings {
        out += &format!("by hand {w}\n");
    }
    out
}

/// Every script and module under `item`, by its path in the place, leaving
/// out tests and packages.
fn collect<'a>(
    item: &'a Item,
    path: &mut Vec<String>,
    out: &mut Vec<(Vec<String>, &'a Item)>,
    left: &mut Vec<String>,
) {
    let name = &item.name;
    let skip =
        |what: &str, left: &mut Vec<String>| left.push(format!("{}: {what}", path_of(path, name)));
    if !path.is_empty() || item.kind != Kind::Folder {
        if name.ends_with(".spec") || name.ends_with(".test") || name.ends_with(".story") {
            skip("a test or story, left out", left);
            return;
        }
        if matches!(
            name.as_str(),
            "Packages" | "ServerPackages" | "DevPackages" | "_Index"
        ) {
            skip("packages, used as they are", left);
            return;
        }
    }
    let top = path.is_empty() && item.name == "game";
    if !top {
        path.push(name.clone());
    }
    if matches!(item.kind, Kind::Module | Kind::Script | Kind::Local) {
        out.push((path.clone(), item));
    }
    for c in &item.children {
        collect(c, path, out, left);
    }
    if !top {
        path.pop();
    }
}

fn path_of(path: &[String], name: &str) -> String {
    let mut p = path.join("/");
    if !p.is_empty() {
        p.push('/');
    }
    p + name
}

#[cfg(test)]
mod shapes {
    /// A list that holds itself, as Vesteria's tables do, once sent the
    /// converter round forever writing its type.
    #[test]
    fn converts_a_list_that_holds_itself() {
        let dir = std::env::temp_dir().join(format!("rivet-convert-shapes-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(dir.join("src")).unwrap();
        std::fs::write(
            dir.join("default.project.json"),
            r#"{"name":"shapes","tree":{"$className":"DataModel","ServerScriptService":{"$className":"ServerScriptService","$path":"src"}}}"#,
        )
        .unwrap();
        std::fs::write(
            dir.join("src/main.server.lua"),
            "local nest = {}\ntable.insert(nest, nest)\nprint(#nest)\n",
        )
        .unwrap();
        let out = super::convert(&dir, &[], &dir.join("scratch")).unwrap();
        let _ = std::fs::remove_dir_all(&dir);
        let main = &out.files.iter().find(|(n, _)| n == "main.rivet").unwrap().1;
        assert!(main.contains("let nest: [any] = []"), "{main}");
        assert!(out.kept.is_empty(), "{:?}", out.kept);
    }
}

#[cfg(test)]
mod corpus {
    /// Every Luau file under `$RIVET_LUAU_CORPUS` reads.
    #[test]
    #[ignore]
    fn reads_every_file() {
        let Ok(dir) = std::env::var("RIVET_LUAU_CORPUS") else {
            return;
        };
        let mut stack = vec![std::path::PathBuf::from(dir)];
        let (mut ok, mut bad) = (0, 0);
        while let Some(d) = stack.pop() {
            for e in std::fs::read_dir(&d).unwrap().flatten() {
                let p = e.path();
                if p.is_dir() {
                    if !p.ends_with(".git") {
                        stack.push(p);
                    }
                    continue;
                }
                let ext = p.extension().and_then(|e| e.to_str()).unwrap_or("");
                if ext != "lua" && ext != "luau" {
                    continue;
                }
                let Ok(src) = std::fs::read_to_string(&p) else {
                    continue;
                };
                match super::luau::parse(&src) {
                    Ok(_) => ok += 1,
                    Err(e) => {
                        bad += 1;
                        eprintln!("{}: {e}", p.display());
                    }
                }
            }
        }
        eprintln!("{ok} read, {bad} not");
        assert_eq!(bad, 0);
    }
}

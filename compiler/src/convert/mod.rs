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
    /// The rest of the place, as the files the game keeps:
    /// `place/Workspace/Map.rbxmx` and its bytes. From a place file, every
    /// child of a service; from a Rojo game, each model as the game has it
    /// (`.rbxm`), or as Roblox's text format (`.rbxmx`) for one written as
    /// JSON, a service's settings as `place/Workspace.rbxmx`, a script with
    /// properties of its own (`Disabled`) as a model holding it, and each
    /// empty folder.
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
    // A script with properties of its own goes as a model, Luau and all
    // (`keep_models`): it is kept, and not written again as a `.luau`.
    let mut as_model: Vec<bool> = Vec::new();
    let mut rojo = None;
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
        // Given a project file, its files are named from its folder.
        let dir = if dir.is_file() {
            dir.parent().unwrap_or(Path::new("."))
        } else {
            dir
        };
        left = package
            .left
            .iter()
            .filter(|l| !l.contains("in default.project.json"))
            .cloned()
            .collect();
        let mut items = Vec::new();
        collect(&package.top, &mut Vec::new(), &mut items, &mut left);
        keep_models(&package.top, &mut Vec::new(), &mut world, &mut left)?;
        for (path, item) in items {
            as_model.push(!item.props.is_empty());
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
        rojo = Some(package);
    }
    as_model.resize(found.len(), false);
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
        if as_model[i] {
            kept.insert(i);
            why[i] = Some("a script with properties of its own, kept as a model".into());
        }
        // A module no file requires by its path is found some other way,
        // as a folder's children each required in a loop: it stays Luau,
        // where that finds it, since a Rivet file is no module there.
        if u.kind == UnitKind::Module
            && !kept.contains(&i)
            && !types.requires.values().any(|&r| r == i)
        {
            kept.insert(i);
            why[i] =
                Some("no file requires it by its path, so it stays where Luau finds it".into());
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
    // Files the checker refused with a kept module used by its path alone:
    // written again with a block of what each calls.
    let mut blocks: HashSet<usize> = HashSet::new();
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
        let mut kept_units: Vec<usize> = kept.iter().copied().filter(|&i| !as_model[i]).collect();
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
        let kept_paths: Vec<(usize, String)> = kept_units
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
                (i, file)
            })
            .collect();
        // The Luau kept, where the checker reads a module used by its path
        // alone.
        let _ = std::fs::remove_dir_all(scratch);
        for (i, file) in &kept_paths {
            let p = scratch.join(file);
            if let Some(d) = p.parent() {
                std::fs::create_dir_all(d).map_err(|e| format!("{}: {e}", d.display()))?;
            }
            std::fs::write(&p, &sources[*i]).map_err(|e| format!("{}: {e}", p.display()))?;
        }
        let mut game = write::Game::new(&units, &types, kept.clone());
        game.luau_typed = luau_typed(scratch, &game, &kept_units);
        game.luau_blocks = blocks.clone();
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
            // One that used a kept module by its path alone tries the
            // blocks before it is kept as Luau.
            let bare = game.luau_bare.borrow();
            let retry: Vec<usize> = blamed
                .iter()
                .copied()
                .filter(|i| bare.contains(i) && !blocks.contains(i))
                .collect();
            if retry.is_empty() {
                kept.extend(blamed);
            } else {
                blocks.extend(retry);
            }
            continue;
        }
        let kept_files: Vec<(String, String, String)> = kept_paths
            .into_iter()
            .map(|(i, file)| (file, sources[i].clone(), why[i].clone().unwrap_or_default()))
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
        if let Some(package) = &rojo {
            let taken: Vec<String> = kept_files
                .iter()
                .map(|(p, _, _)| p.clone())
                .chain(world.iter().map(|(p, _)| p.clone()))
                .collect();
            bare_folders(&package.top, &mut Vec::new(), &taken, &mut world);
        }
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

/// Each kept module's names its Luau types, as `use "@game/..." as x` reads
/// them from `scratch`'s `place/` folder (`packages::luau::read_place`): a
/// function whose values and result all have types, and a value with one.
/// What the Luau leaves untyped is `any` there, so it isn't.
fn luau_typed(
    scratch: &Path,
    game: &write::Game,
    kept: &[usize],
) -> std::collections::HashMap<usize, HashSet<String>> {
    use crate::roblox::{ApiType, Sig};
    fn says_any(t: &ApiType) -> bool {
        match t {
            ApiType::Any => true,
            ApiType::Optional(t) | ApiType::List(t) => says_any(t),
            ApiType::Map(k, v) => says_any(k) || says_any(v),
            ApiType::Fn(ps, r) => ps.iter().any(says_any) || says_any(r),
            ApiType::Tuple(ts) | ApiType::Event(ts) | ApiType::Generic(_, ts) => {
                ts.iter().any(says_any)
            }
            _ => false,
        }
    }
    let typed = |s: &Sig| {
        s.params.iter().all(|p| !says_any(&p.ty))
            && s.rest.as_ref().is_none_or(|r| !says_any(r))
            && !says_any(&s.ret)
    };
    let mut out = std::collections::HashMap::new();
    let Some(root) = tree::place_scripts(scratch) else {
        return out;
    };
    let modules: Vec<usize> = kept
        .iter()
        .copied()
        .filter(|&u| game.units[u].kind == UnitKind::Module)
        .collect();
    let uses: Vec<(String, Vec<String>)> = modules
        .iter()
        .map(|&u| (game.luau_alias(u), game.units[u].path.clone()))
        .collect();
    for (&u, read) in modules
        .iter()
        .zip(crate::packages::luau::read_place(&root, &uses))
    {
        let Ok(read) = read else { continue };
        let lib = read.library;
        let mut names: HashSet<String> = lib
            .consts
            .iter()
            .filter(|(_, t)| !says_any(t))
            .map(|(n, _)| n.clone())
            .collect();
        for (n, _) in &lib.functions {
            if lib
                .functions
                .iter()
                .filter(|(m, _)| m == n)
                .all(|(_, s)| typed(s))
            {
                names.insert(n.clone());
            }
        }
        names.retain(|n| !lib.left_out.contains_key(n));
        out.insert(u, names);
    }
    out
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

/// Every instance under `item` the game keeps that isn't a plain script or
/// folder, as a file under `place/`, by its path in the place. An instance
/// every place has one of already, with nothing set (Rojo's `Terrain` and
/// `StarterCharacterScripts`), is left out and named.
fn keep_models(
    item: &Item,
    path: &mut Vec<String>,
    out: &mut Vec<(String, Vec<u8>)>,
    left: &mut Vec<String>,
) -> Result<(), String> {
    use crate::place::{Dom, Instance, Value};
    let top = path.is_empty() && item.name == "game";
    if !top {
        path.push(item.name.clone());
    }
    let file = format!("place/{}", path.join("/"));
    let api = crate::roblox::base_for(true);
    let made_by_roblox = |class: &str| {
        api.class(class)
            .is_some_and(|c| !api.classes[c].creatable || api.classes[c].service)
    };
    match item.kind {
        Kind::Model => {
            let dom = &item.model.as_ref().expect("a model item holds its model").0;
            let root = &dom.instances[dom.roots[0]];
            let bare = root.props.iter().all(|(n, _)| n == "Name") && root.children.is_empty();
            let from = item.file.as_ref();
            if bare && made_by_roblox(&root.class) {
                left.push(format!("{file}: a {} every place has", root.class));
            } else if let Some(f) = from.filter(|f| f.extension().is_some_and(|x| x == "rbxm")) {
                let bytes = std::fs::read(f).map_err(|e| format!("{}: {e}", f.display()))?;
                out.push((format!("{file}.rbxm"), bytes));
            } else {
                out.push((
                    format!("{file}.rbxmx"),
                    crate::place::xml::write(dom).into_bytes(),
                ));
            }
        }
        Kind::Module | Kind::Script | Kind::Local if !item.props.is_empty() => {
            let mut dom = Dom::default();
            let class = item.class.as_deref().unwrap_or(item.kind.class());
            let mut i = Instance::new(class, &item.name);
            i.set("Source", Value::String(item.source.clone().into_bytes()));
            for (n, v) in &item.props {
                i.set(n, v.clone());
            }
            dom.add(i, None);
            out.push((
                format!("{file}.rbxmx"),
                crate::place::xml::write(&dom).into_bytes(),
            ));
        }
        Kind::Folder if !top && (item.class.is_some() || !item.props.is_empty()) => {
            let class = item.class.as_deref().unwrap_or("Folder");
            if item.props.is_empty() && made_by_roblox(class) {
                // A service or StarterPlayerScripts with nothing set.
            } else {
                let mut dom = Dom::default();
                let mut i = Instance::new(class, &item.name);
                for (n, v) in &item.props {
                    i.set(n, v.clone());
                }
                dom.add(i, None);
                out.push((
                    format!("{file}.rbxmx"),
                    crate::place::xml::write(&dom).into_bytes(),
                ));
            }
        }
        _ => {}
    }
    for c in &item.children {
        keep_models(c, path, out, left)?;
    }
    if !top {
        path.pop();
    }
    Ok(())
}

/// Each folder of the game that nothing kept under `place/` makes, as an
/// empty `Folder`: Luau finds it by its path, or puts things in it, as
/// Traitor's `ReplicatedStorage.Assets.ReplicatedMapList`.
fn bare_folders(
    item: &Item,
    path: &mut Vec<String>,
    taken: &[String],
    out: &mut Vec<(String, Vec<u8>)>,
) {
    use crate::place::{Dom, Instance};
    let top = path.is_empty() && item.name == "game";
    if !top {
        path.push(item.name.clone());
    }
    let file = format!("place/{}", path.join("/"));
    let made = |taken: &[String]| {
        taken.iter().any(|t| {
            t.strip_prefix(&file)
                .is_some_and(|rest| rest.starts_with('/') || rest.starts_with('.'))
        })
    };
    if !top && path.len() > 1 && item.kind == Kind::Folder && item.class.is_none() && !made(taken) {
        let mut dom = Dom::default();
        dom.add(Instance::new("Folder", &item.name), None);
        out.push((
            format!("{file}.rbxmx"),
            crate::place::xml::write(&dom).into_bytes(),
        ));
    } else {
        for c in &item.children {
            bare_folders(c, path, taken, out);
        }
    }
    if !top {
        path.pop();
    }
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

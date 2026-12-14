//! A Rivet project, and the build folder the compiler writes from it.
//!
//! A project is a folder of `.rivet` files, `main.rivet` among them. Each
//! file is a module; `load` puts them in the order they run, each after the
//! files it uses and `main.rivet` last, and the compiler reads them as one
//! program. Top levels run on the server, `client` parts on each player's
//! client. Its name is the folder's name. `rivet build` writes:
//!
//! ```text
//! build/
//!   luau/main.luau             the server's Luau, a ModuleScript
//!   luau/main.luau.map         its line map
//!   start.server.luau          a Script that runs main when the place runs
//!   luau/client.luau           the client's Luau, when there is a client part
//!   luau/client.luau.map       its line map
//!   start.client.luau          a LocalScript that runs it on each client
//!   standin-rojo.*.project.json  the stand-in's config, written from the above
//!   place.rbxl                 a whole place with a baseplate, from `rivet place`
//!   place.rbx                  the place as a Roblox Archive, in place of place.rbxl,
//!                              with `--archive` or a template that is an archive
//!   rivet.rbxm                 the folder `Rivet` alone, from `rivet place`
//! ```
//!
//! In a place, the server's two live in `ServerScriptService.Rivet`, and the
//! client's two in `StarterPlayer.StarterPlayerScripts.Rivet`. The program is a
//! ModuleScript so that anything can start it by requiring it: the Script when
//! the place runs in Studio or a live server, and the Open Cloud task, in which
//! scripts do not start on their own. A run on real Roblox puts `rivet.rbxm`
//! into the test place as it is, so Rivet owns only its folder there.

use std::path::{Path, PathBuf};

use crate::archive;

use crate::optimize::Level;
use crate::source::SourceFile;
use crate::standin;

/// What goes into the place, read by the stand-in that builds it.
pub struct Layout {
    pub name: String,
    pub scripts: Vec<Script>,
    /// Scripts in `StarterPlayer.StarterPlayerScripts.Rivet`, which Roblox
    /// copies to each player's client; empty when no code runs there.
    pub client_scripts: Vec<Script>,
    /// A plain baseplate in Workspace, so the place can be played in Studio
    /// before a game gives it a world of its own.
    pub baseplate: bool,
}

/// One script in `ServerScriptService.Rivet`.
pub struct Script {
    /// Its name in the place.
    pub name: String,
    /// Its file, relative to the build folder. `.server.luau` makes a Script,
    /// `.luau` a ModuleScript.
    pub path: String,
}

pub const START_SCRIPT: &str =
    "-- Written by Rivet: runs the program when the place runs.\nrequire(script.Parent.main)\n";

pub const CLIENT_START_SCRIPT: &str = "-- Written by Rivet: runs the client's part on each player's client.\nrequire(script.Parent.client)\n";

pub struct Built {
    pub build: PathBuf,
    pub layout: Layout,
}

/// A project's files as one source, in the order they run: each file after
/// the files it `use`s, files no other file orders by name, and `main.rivet`
/// last. Every `.rivet` file in the folder is part of the game. A file is a
/// module named by its path: `shared/look.rivet` is `use shared.look.{...}`.
pub fn load(dir: &Path) -> Result<SourceFile, String> {
    let mut all = Vec::new();
    rivet_files(dir, dir, &mut all)?;
    all.sort();
    if !all.iter().any(|n| n == "main.rivet") {
        return Err(format!("{}: no main.rivet", dir.display()));
    }
    let mut texts: std::collections::HashMap<String, String> = std::collections::HashMap::new();
    for name in &all {
        let path = dir.join(name);
        let text =
            std::fs::read_to_string(&path).map_err(|e| format!("{}: {e}", path.display()))?;
        texts.insert(name.clone(), text);
    }
    // Depth first, main.rivet last: a file goes in once every file it uses
    // is in, or is already being read (a circle of `use`s, which `check`
    // then orders by what runs at the start).
    let mut order: Vec<String> = Vec::new();
    let mut open: Vec<String> = Vec::new();
    for name in all.iter().filter(|n| *n != "main.rivet") {
        visit(name, &texts, &mut order, &mut open)?;
    }
    visit("main.rivet", &texts, &mut order, &mut open)?;
    Ok(SourceFile::join(
        order
            .into_iter()
            .map(|n| {
                let t = texts.remove(&n).unwrap();
                (n, t)
            })
            .collect(),
    ))
}

/// Every `.rivet` file under `at`, by its path from `root` with `/`, leaving
/// out the build folder.
fn rivet_files(root: &Path, at: &Path, out: &mut Vec<String>) -> Result<(), String> {
    for entry in std::fs::read_dir(at).map_err(|e| format!("{}: {e}", at.display()))? {
        let path = entry.map_err(|e| e.to_string())?.path();
        if path.is_dir() {
            if path.file_name().is_some_and(|n| n != "build") {
                rivet_files(root, &path, out)?;
            }
        } else if path.extension().is_some_and(|x| x == "rivet") {
            let rel = path.strip_prefix(root).unwrap();
            let parts: Vec<String> = rel
                .components()
                .map(|c| c.as_os_str().to_string_lossy().into_owned())
                .collect();
            out.push(parts.join("/"));
        }
    }
    Ok(())
}

fn visit(
    name: &str,
    texts: &std::collections::HashMap<String, String>,
    order: &mut Vec<String>,
    open: &mut Vec<String>,
) -> Result<(), String> {
    if order.iter().any(|n| n == name) || open.iter().any(|n| n == name) {
        return Ok(());
    }
    open.push(name.to_string());
    let text = &texts[name];
    let file = SourceFile::new(name, text.clone());
    let tree = crate::syntax::parse(text).map_err(|d| d.render(&file))?;
    for &id in &tree.top {
        if let crate::syntax::tree::StmtKind::Decl {
            decl: crate::syntax::tree::DeclKind::Use { path, .. },
            ..
        } = &tree.stmt(id).kind
        {
            let used: Vec<&str> = path.iter().map(|n| n.text.as_str()).collect();
            let used = format!("{}.rivet", used.join("/"));
            if !texts.contains_key(&used) {
                let span = path[0].span.to(path[path.len() - 1].span);
                return Err(crate::diag::Diagnostic::new(
                    span,
                    format!("no file `{used}` in this project"),
                )
                .render(&file));
            }
            if used == "main.rivet" {
                let span = path[0].span;
                return Err(crate::diag::Diagnostic::new(
                    span,
                    "main.rivet runs last, after every file, so no file can use it",
                )
                .help("move what this file needs from main.rivet into a file of its own")
                .render(&file));
            }
            visit(&used, texts, order, open)?;
        }
    }
    open.pop();
    order.push(name.to_string());
    Ok(())
}

/// Compiles a project into its build folder. On a mistake, the errors as the
/// `rivet` command prints them.
pub fn build(dir: &Path, level: Level) -> Result<Built, String> {
    let dir = dir
        .canonicalize()
        .map_err(|e| format!("{}: {e}", dir.display()))?;
    let name = dir
        .file_name()
        .and_then(|n| n.to_str())
        .unwrap_or("rivet")
        .to_string();
    let file = load(&dir)?;
    let sides =
        crate::compile_sides(&file, level).map_err(|d| crate::diag::render_all(&d, &file))?;
    let luau = sides.server;

    let build = dir.join("build");
    // The build folder is written whole each time, so nothing stale survives.
    if build.exists() {
        std::fs::remove_dir_all(&build).map_err(|e| format!("{}: {e}", build.display()))?;
    }
    let write = |rel: &str, text: &str| -> Result<(), String> {
        let path = build.join(rel);
        std::fs::create_dir_all(path.parent().unwrap()).map_err(|e| e.to_string())?;
        std::fs::write(&path, text).map_err(|e| format!("{}: {e}", path.display()))
    };
    write("luau/main.luau", &luau.text)?;
    write("luau/main.luau.map", &luau.map.to_json())?;
    write("start.server.luau", START_SCRIPT)?;
    let mut client_scripts = Vec::new();
    if let Some(client) = &sides.client {
        write("luau/client.luau", &client.text)?;
        write("luau/client.luau.map", &client.map.to_json())?;
        write("start.client.luau", CLIENT_START_SCRIPT)?;
        client_scripts = vec![
            Script {
                name: "client".into(),
                path: "luau/client.luau".into(),
            },
            Script {
                name: "start".into(),
                path: "start.client.luau".into(),
            },
        ];
    }
    let layout = Layout {
        name,
        scripts: vec![
            Script {
                name: "main".into(),
                path: "luau/main.luau".into(),
            },
            Script {
                name: "start".into(),
                path: "start.server.luau".into(),
            },
        ],
        client_scripts,
        baseplate: true,
    };
    standin::rojo::write_configs(&build, &layout).map_err(|e| e.to_string())?;
    Ok(Built { build, layout })
}

/// Builds a project, then its place file and the model of its scripts. With a
/// template, the place is the template with Rivet's folders put in, so every
/// setting saved in it stays; without one, a plain baseplate. The template may
/// be a place file or a Roblox Archive; with an archive, or with `archive`
/// asked for, the place is written as `build/place.rbx`, an archive holding
/// everything the template's archive held.
pub fn place(
    dir: &Path,
    level: Level,
    template: Option<&Path>,
    archive: bool,
) -> Result<standin::rojo::Outputs, String> {
    let built = build(dir, level)?;
    let mut outputs = standin::rojo::build(&built.build)?;
    let mut wrapper = None;
    if let Some(template) = template {
        let path = template_path(template);
        let bytes = std::fs::read(&path).map_err(|e| format!("{}: {e}", path.display()))?;
        let place_file = if archive::is_archive(&bytes) {
            let read = archive::read(&bytes).map_err(|e| format!("{}: {e}", path.display()))?;
            if read.outside() > 0 {
                // STAND-IN: Lune reads a source kept outside the place file as
                // empty, so it would wipe the template's own scripts.
                return Err(format!(
                    "{}: the archive keeps {} script source(s) outside its place file, which the stand-in that fills a template cannot read yet; use the place saved as .rbxl",
                    path.display(),
                    read.outside()
                ));
            }
            let inner = built.build.join(if read.place_path.ends_with(".rbxlx") {
                "template.rbxlx"
            } else {
                "template.rbxl"
            });
            std::fs::write(&inner, &read.place).map_err(|e| format!("{}: {e}", inner.display()))?;
            wrapper = Some(read);
            inner
        } else {
            path
        };
        standin::lune::merge(&built.build, &place_file, &outputs.place)?;
    }
    if archive || wrapper.is_some() {
        let place = std::fs::read(&outputs.place).map_err(|e| e.to_string())?;
        let wrapped = match wrapper {
            Some(mut template) => {
                template.place = place;
                template
            }
            None => archive::Archive::new(place),
        };
        let out = built.build.join("place.rbx");
        std::fs::write(&out, wrapped.write()?).map_err(|e| format!("{}: {e}", out.display()))?;
        std::fs::remove_file(&outputs.place).map_err(|e| e.to_string())?;
        outputs.place = out;
    }
    Ok(outputs)
}

/// The template as named, or, named without an extension, the `.rbx` or
/// `.rbxl` beside it that `tools/roblox-template.py` wrote.
fn template_path(template: &Path) -> PathBuf {
    if template.exists() || template.extension().is_some() {
        return template.to_path_buf();
    }
    ["rbx", "rbxl", "rbxlx"]
        .iter()
        .map(|ext| template.with_extension(ext))
        .find(|p| p.exists())
        .unwrap_or_else(|| template.to_path_buf())
}

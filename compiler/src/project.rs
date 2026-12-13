//! A Rivet project, and the build folder the compiler writes from it.
//!
//! For now a project is a folder holding `main.rivet`, which runs on the
//! server. Its name is the folder's name. `rivet build` writes:
//!
//! ```text
//! build/
//!   luau/main.luau             the Luau, a ModuleScript
//!   luau/main.luau.map         its line map
//!   start.server.luau          a Script that runs main when the place runs
//!   standin-rojo.*.project.json  the stand-in's config, written from the above
//!   place.rbxl                 a whole place with a baseplate, from `rivet place`
//!   rivet.rbxm                 the folder `Rivet` alone, from `rivet place`
//! ```
//!
//! In a place, both live in `ServerScriptService.Rivet`. The program is a
//! ModuleScript so that anything can start it by requiring it: the Script when
//! the place runs in Studio or a live server, and the Open Cloud task, in which
//! scripts do not start on their own. A run on real Roblox puts `rivet.rbxm`
//! into the test place as it is, so Rivet owns only its folder there.

use std::path::{Path, PathBuf};

use crate::optimize::Level;
use crate::source::SourceFile;
use crate::standin;

/// What goes into the place, read by the stand-in that builds it.
pub struct Layout {
    pub name: String,
    pub scripts: Vec<Script>,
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

pub struct Built {
    pub build: PathBuf,
    pub layout: Layout,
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
    let main = dir.join("main.rivet");
    let mut others = Vec::new();
    for entry in std::fs::read_dir(&dir).map_err(|e| format!("{}: {e}", dir.display()))? {
        let path = entry.map_err(|e| e.to_string())?.path();
        if path.extension().is_some_and(|x| x == "rivet") && path != main {
            others.push(path.file_name().unwrap().to_string_lossy().into_owned());
        }
    }
    if !others.is_empty() {
        others.sort();
        return Err(format!(
            "{}: a project has one file, main.rivet, until Rivet has modules; found also {}",
            dir.display(),
            others.join(", ")
        ));
    }
    let text = std::fs::read_to_string(&main).map_err(|e| format!("{}: {e}", main.display()))?;
    let file = SourceFile::new("main.rivet", text);
    let luau = crate::compile(&file, level).map_err(|d| crate::diag::render_all(&d, &file))?;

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
        baseplate: true,
    };
    standin::rojo::write_configs(&build, &layout).map_err(|e| e.to_string())?;
    Ok(Built { build, layout })
}

/// Builds a project, then its place file and the model of its scripts.
pub fn place(dir: &Path, level: Level) -> Result<standin::rojo::Outputs, String> {
    let built = build(dir, level)?;
    standin::rojo::build(&built.build)
}

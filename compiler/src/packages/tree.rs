//! A Luau package's instances, as Rojo lays out a folder (Wally's packages
//! are written for Rojo): its `default.project.json`, or with none, the
//! package's folder itself.
//!
//! ```text
//! name.luau, name.lua           ModuleScript
//! name.server.luau              Script
//! name.client.luau              LocalScript
//! name/ with init.luau          ModuleScript, with the folder's files as children
//! name/                         Folder
//! ```
//!
//! Anything else (models, JSON, text) is left out and named, so `rivet add`
//! can say so.

use std::path::{Path, PathBuf};

use crate::json::Json;

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Kind {
    Folder,
    Module,
    /// A Script with the Legacy run context, as Rojo makes `.server.luau`.
    Script,
    Local,
}

impl Kind {
    pub fn class(self) -> &'static str {
        match self {
            Kind::Folder => "Folder",
            Kind::Module => "ModuleScript",
            Kind::Script => "Script",
            Kind::Local => "LocalScript",
        }
    }
}

/// One instance of a package, or of the `Packages` folder Rivet writes.
#[derive(Debug, Clone)]
pub struct Item {
    pub name: String,
    pub kind: Kind,
    /// A script's source.
    pub source: String,
    /// The file it was read from, for reading a package's types.
    pub file: Option<PathBuf>,
    pub children: Vec<Item>,
}

impl Item {
    pub fn folder(name: &str, children: Vec<Item>) -> Item {
        Item {
            name: name.to_string(),
            kind: Kind::Folder,
            source: String::new(),
            file: None,
            children,
        }
    }

    pub fn module(name: &str, source: String) -> Item {
        Item {
            name: name.to_string(),
            kind: Kind::Module,
            source,
            file: None,
            children: Vec::new(),
        }
    }

    pub fn child(&self, name: &str) -> Option<&Item> {
        self.children.iter().find(|c| c.name == name)
    }

    /// The files Studio's Script Sync makes this instance from, under
    /// `at`: `name.luau`, or `name/init.luau` beside its children.
    pub fn sync_files(&self, at: &str, out: &mut Vec<(String, String)>) {
        let here = if at.is_empty() {
            self.name.clone()
        } else {
            format!("{at}/{}", self.name)
        };
        let suffix = match self.kind {
            Kind::Folder => "",
            Kind::Module => ".luau",
            Kind::Script => ".legacy.luau",
            Kind::Local => ".local.luau",
        };
        match self.kind {
            Kind::Folder => {
                for c in &self.children {
                    c.sync_files(&here, out);
                }
            }
            _ if self.children.is_empty() => {
                out.push((format!("{here}{suffix}"), self.source.clone()))
            }
            _ => {
                out.push((format!("{here}/init{suffix}"), self.source.clone()));
                for c in &self.children {
                    c.sync_files(&here, out);
                }
            }
        }
    }
}

/// What a script file is, by its name: its kind and its instance's name.
fn script_file(file: &str) -> Option<(Kind, &str)> {
    for (ext, kind) in [
        (".server.luau", Kind::Script),
        (".server.lua", Kind::Script),
        (".client.luau", Kind::Local),
        (".client.lua", Kind::Local),
        (".luau", Kind::Module),
        (".lua", Kind::Module),
    ] {
        if let Some(name) = file.strip_suffix(ext) {
            return Some((kind, name));
        }
    }
    None
}

/// A package's instances, its top one named `name`, and the files left out.
pub fn package(dir: &Path, name: &str) -> Result<(Item, Vec<String>), String> {
    let mut left = Vec::new();
    let project = dir.join("default.project.json");
    let item = if project.is_file() {
        let text = std::fs::read_to_string(&project).map_err(|e| e.to_string())?;
        let json = Json::parse(&text).map_err(|e| format!("default.project.json: {e}"))?;
        let tree = json
            .get("tree")
            .ok_or("default.project.json has no `tree`")?;
        node(dir, name, tree, &mut left)?
    } else {
        path(dir, dir, name, &mut left, true)?
    };
    Ok((item, left))
}

/// One node of a Rojo project's tree.
fn node(dir: &Path, name: &str, j: &Json, left: &mut Vec<String>) -> Result<Item, String> {
    let mut item = match j.get_str("$path") {
        Some(p) => path(dir, &dir.join(p), name, left, false)?,
        None => {
            let class = j.get_str("$className").unwrap_or("Folder");
            if class != "Folder" {
                left.push(format!("`{name}`, a {class} in default.project.json"));
            }
            Item::folder(name, Vec::new())
        }
    };
    if let Json::Obj(fields) = j {
        for (k, v) in fields {
            if !k.starts_with('$') {
                item.children.push(node(dir, k, v, left)?);
            }
        }
    }
    Ok(item)
}

/// The instance a file or folder makes. `top` leaves out the package's own
/// files: `wally.toml`, its lockfile and the like.
fn path(
    root: &Path,
    at: &Path,
    name: &str,
    left: &mut Vec<String>,
    top: bool,
) -> Result<Item, String> {
    let rel = |p: &Path| {
        p.strip_prefix(root)
            .unwrap_or(p)
            .to_string_lossy()
            .replace('\\', "/")
    };
    if at.is_file() {
        let file = at.file_name().unwrap().to_string_lossy().into_owned();
        let Some((kind, _)) = script_file(&file) else {
            left.push(format!("{}: not a script", rel(at)));
            return Ok(Item::folder(name, Vec::new()));
        };
        return Ok(Item {
            name: name.to_string(),
            kind,
            source: read(at)?,
            file: Some(at.to_path_buf()),
            children: Vec::new(),
        });
    }
    if !at.is_dir() {
        return Err(format!("{} is not in the package", rel(at)));
    }
    let mut entries: Vec<PathBuf> = std::fs::read_dir(at)
        .map_err(|e| format!("{}: {e}", at.display()))?
        .filter_map(|e| e.ok().map(|e| e.path()))
        .collect();
    entries.sort();
    let mut item = Item::folder(name, Vec::new());
    for p in entries {
        let file = p.file_name().unwrap().to_string_lossy().into_owned();
        if file.starts_with('.') {
            continue;
        }
        if p.is_dir() {
            item.children.push(path(root, &p, &file, left, false)?);
            continue;
        }
        match script_file(&file) {
            Some((kind, "init")) => {
                item.kind = kind;
                item.source = read(&p)?;
                item.file = Some(p.clone());
            }
            Some((kind, n)) => item.children.push(Item {
                name: n.to_string(),
                kind,
                source: read(&p)?,
                file: Some(p.clone()),
                children: Vec::new(),
            }),
            None if file.ends_with(".meta.json") => {}
            None if top
                && matches!(
                    file.as_str(),
                    "wally.toml"
                        | "wally.lock"
                        | "default.project.json"
                        | "LICENSE"
                        | "LICENSE.md"
                        | "README.md"
                        | "aftman.toml"
                        | "rokit.toml"
                        | "selene.toml"
                        | "stylua.toml"
                        | "pesde.toml"
                        | "foreman.toml"
                ) => {}
            None if file.ends_with(".md") || file.ends_with(".toml") || file == "LICENSE" => {}
            None => left.push(format!("{}: not a script", rel(&p))),
        }
    }
    Ok(item)
}

fn read(p: &Path) -> Result<String, String> {
    let bytes = std::fs::read(p).map_err(|e| format!("{}: {e}", p.display()))?;
    Ok(String::from_utf8_lossy(&bytes).into_owned())
}

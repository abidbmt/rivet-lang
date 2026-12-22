//! A game that is a place file, read for `anvil convert`: its scripts, each
//! by its path as Rojo would lay it out, and everything else it holds, the
//! world, as the files an Anvil game keeps in `place/`.
//!
//! Many Roblox games are only a place file, as Miner's Haven is: a tool like
//! rbxlx-to-rojo lays its scripts out as files, but leaves out each script
//! it can't name by a path, such as one inside a model of a folder of
//! models. Reading the place itself misses none.

use std::collections::{HashMap, HashSet};
use std::path::Path;

use crate::place::{Dom, Value};
use crate::project::keepable_name;

use super::infer::UnitKind;

/// The services whose children a game is made of. The rest are Roblox's.
const SERVICES: &[&str] = &[
    "Workspace",
    "ReplicatedFirst",
    "ReplicatedStorage",
    "ServerScriptService",
    "ServerStorage",
    "StarterGui",
    "StarterPack",
    "StarterPlayer",
    "Lighting",
    "SoundService",
    "Teams",
    "Chat",
];

/// A world file larger than this as XML is kept binary, `.rbxm`: XML
/// writes every property of every part on a line of its own, so a world of
/// 40,000 parts is 150 MB of it, and no diff of that reads.
const XML_LIMIT: usize = 2 << 20;

/// One script of the place.
pub struct Script {
    /// Its names from the service down: `ServerScriptService/Main`.
    pub path: Vec<String>,
    pub kind: UnitKind,
    pub source: String,
}

/// What a place file holds, for `anvil convert`.
pub struct Read {
    /// Each script whose path names it alone.
    pub scripts: Vec<Script>,
    /// Each file of the world, by its path under the game's folder,
    /// `place/Workspace/Map.rbxmx`, and its bytes.
    pub world: Vec<(String, Vec<u8>)>,
    /// What was left out, and why.
    pub left: Vec<String>,
}

/// Reads the place file at `file`, `.rbxl` or `.rbxlx`.
pub fn read(file: &Path) -> Result<Read, String> {
    let at = |e: String| format!("{}: {e}", file.display());
    let bytes = std::fs::read(file).map_err(|e| at(e.to_string()))?;
    let dom = if file.extension().is_some_and(|x| x == "rbxlx") {
        crate::place::xml::read(&String::from_utf8_lossy(&bytes))
            .map_err(at)?
            .0
    } else {
        Dom::read(&bytes).map_err(at)?
    };
    Ok(split(dom))
}

/// Whether `file` is a place file, `.rbxl` or `.rbxlx`.
pub fn is_place(file: &Path) -> bool {
    file.is_file()
        && file
            .extension()
            .is_some_and(|x| x == "rbxl" || x == "rbxlx")
}

fn kind_of(class: &str) -> Option<UnitKind> {
    match class {
        "Script" => Some(UnitKind::Server),
        "LocalScript" => Some(UnitKind::Client),
        "ModuleScript" => Some(UnitKind::Module),
        _ => None,
    }
}

fn text(dom: &Dom, i: usize, prop: &str) -> String {
    match dom.instances[i].get(prop) {
        Some(Value::String(s)) => String::from_utf8_lossy(s).into_owned(),
        _ => String::new(),
    }
}

fn split(mut dom: Dom) -> Read {
    let mut left = Vec::new();
    let mut tops = Vec::new();
    for &r in &dom.roots {
        let class = dom.instances[r].class.clone();
        if SERVICES.contains(&class.as_str()) {
            tops.push((r, class));
        } else if !dom.instances[r].children.is_empty() {
            left.push(format!(
                "{class}: Roblox's own, as the place it goes into has it"
            ));
        }
    }
    for (_, class) in &tops {
        if matches!(class.as_str(), "Workspace" | "Lighting" | "SoundService") {
            left.push(format!(
                "{class}'s own properties, as the place it goes into has them"
            ));
        }
    }

    // A script is taken out of the world when its path names it alone, as
    // a file of Rojo's must: no name on the way is shared with a sibling,
    // and each can be a file's name. A Script turned off is left where it
    // is outside storage, where turning it on is the game's.
    let mut path_of: HashMap<usize, Vec<String>> = HashMap::new();
    let mut taken: Vec<usize> = Vec::new();
    let mut scripts = Vec::new();
    for (root, service) in &tops {
        let mut stack: Vec<(usize, Vec<String>, bool)> = Vec::new();
        for &c in &dom.instances[*root].children {
            stack.push((c, vec![service.clone()], true));
        }
        while let Some((i, parent_path, named)) = stack.pop() {
            let name = dom.instances[i].name();
            let parent = dom.instances[i].parent.unwrap();
            let alone = dom.instances[parent]
                .children
                .iter()
                .filter(|&&s| dom.instances[s].name() == name)
                .count()
                == 1;
            let named = named && alone && keepable_name(&name);
            let mut path = parent_path.clone();
            path.push(name.clone());
            if let Some(kind) = kind_of(&dom.instances[i].class) {
                let off = matches!(dom.instances[i].get("Disabled"), Some(Value::Bool(true)));
                let stored = matches!(
                    service.as_str(),
                    "ReplicatedStorage" | "ServerStorage" | "Lighting"
                );
                if !named {
                    left.push(format!(
                        "{}: a script whose path names another too, left in the world as Luau",
                        path.join("/")
                    ));
                } else if off && !stored && kind == UnitKind::Server {
                    left.push(format!(
                        "{}: a Script turned off, left in the world as Luau",
                        path.join("/")
                    ));
                } else {
                    taken.push(i);
                    scripts.push(Script {
                        path: path.clone(),
                        kind,
                        source: text(&dom, i, "Source"),
                    });
                }
            }
            for &c in dom.instances[i].children.iter().rev() {
                stack.push((c, path.clone(), named));
            }
            path_of.insert(i, path);
        }
    }
    scripts.sort_by(|a, b| a.path.cmp(&b.path));

    // A script taken out that holds something of the world stays in it as a
    // folder of its name, which the script, put back as Luau or written as
    // Anvil, takes the place of. One holding nothing goes.
    let taken_set: HashSet<usize> = taken.iter().copied().collect();
    let holds_world = |dom: &Dom, i: usize| {
        let mut stack = dom.instances[i].children.clone();
        while let Some(c) = stack.pop() {
            if !taken_set.contains(&c) {
                return true;
            }
            stack.extend(dom.instances[c].children.iter().copied());
        }
        false
    };
    let mut gone = Vec::new();
    for &i in &taken {
        if holds_world(&dom, i) {
            let name = dom.instances[i].name();
            let inst = &mut dom.instances[i];
            inst.class = "Folder".into();
            inst.props.clear();
            inst.set("Name", Value::String(name.into_bytes()));
        } else {
            gone.push(i);
        }
    }
    dom.remove_all(&gone);

    // Each child of a service is a file of the world; a script taken out at
    // the top gives each thing it holds a file of its own, under its path.
    let mut world = Vec::new();
    let mut stack: Vec<usize> = Vec::new();
    for (root, _) in &tops {
        stack.extend(dom.instances[*root].children.iter().rev().copied());
    }
    while let Some(i) = stack.pop() {
        let path = &path_of[&i];
        let class = dom.instances[i].class.as_str();
        if taken_set.contains(&i) {
            stack.extend(dom.instances[i].children.iter().rev().copied());
            continue;
        }
        if matches!(class, "Camera" | "Terrain") {
            left.push(format!(
                "{}: the {class}, as the place it goes into has it",
                path.join("/")
            ));
            continue;
        }
        if !path.iter().all(|n| keepable_name(n))
            || dom.instances[dom.instances[i].parent.unwrap()]
                .children
                .iter()
                .filter(|&&s| dom.instances[s].name() == *path.last().unwrap())
                .count()
                > 1
        {
            left.push(format!(
                "{}: a name a file can't have, or a sibling's too",
                path.join("/")
            ));
            continue;
        }
        let mut alone = Dom::default();
        alone.graft(&dom, i, None);
        for inst in alone.instances.iter_mut() {
            inst.service = false;
        }
        let xml = crate::place::xml::write(&alone);
        let (ext, bytes) = if xml.len() > XML_LIMIT {
            match alone.write() {
                Ok(b) => ("rbxm", b),
                Err(e) => {
                    left.push(format!("{}: {e}", path.join("/")));
                    continue;
                }
            }
        } else {
            ("rbxmx", xml.into_bytes())
        };
        world.push((format!("place/{}.{ext}", path.join("/")), bytes));
    }
    world.sort_by(|a, b| a.0.cmp(&b.0));
    Read {
        scripts,
        world,
        left,
    }
}

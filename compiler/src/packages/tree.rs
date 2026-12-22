//! A Luau package's instances, as Rojo lays out a folder (Wally's packages
//! are written for Rojo): its `default.project.json`, or with none, the
//! package's folder itself.
//!
//! The files Rojo 7.7.1 makes instances of (its default sync rules,
//! `src/snapshot_middleware/mod.rs` at `1b7c43d`, read 2026-12-14):
//!
//! ```text
//! name.luau, name.lua           ModuleScript
//! name.server.luau              Script
//! name.client.luau              LocalScript
//! name/ with init.luau          ModuleScript, with the folder's files as children
//! name/                         Folder
//! name.json, name.toml          ModuleScript that gives back the file's table
//! name.txt                      StringValue holding the file's text
//! name.rbxm, name.rbxmx         the model's one instance, named `name`
//! name.model.json               the instance and children it writes as JSON
//! name.meta.json                the class and properties of the script `name`
//! init.meta.json                the class and properties of its folder
//! ```
//!
//! What Rojo makes and Anvil doesn't yet (`.csv`, `.yaml`,
//! `.plugin.luau`, a project inside the package) is left out and named, so
//! `anvil add` can say so. Any other file Rojo leaves out too.

use std::path::{Path, PathBuf};

use crate::json::Json;

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Kind {
    Folder,
    Module,
    /// A Script with the Legacy run context, as Rojo makes `.server.luau`.
    Script,
    Local,
    /// A StringValue, whose `Value` is the item's `source`.
    Text,
    /// The one instance of a model file, in `Item::model`.
    Model,
}

impl Kind {
    pub fn class(self) -> &'static str {
        match self {
            Kind::Folder => "Folder",
            Kind::Module => "ModuleScript",
            Kind::Script => "Script",
            Kind::Local => "LocalScript",
            Kind::Text => "StringValue",
            Kind::Model => "Model",
        }
    }
}

/// One instance of a package, or of the `Packages` folder Anvil writes.
#[derive(Debug, Clone)]
pub struct Item {
    pub name: String,
    pub kind: Kind,
    /// A script's source.
    pub source: String,
    /// The file it was read from, for reading a package's types.
    pub file: Option<PathBuf>,
    pub children: Vec<Item>,
    /// A model file's instances, for `Kind::Model`: its one top instance
    /// goes into the place under the item's name.
    pub model: Option<Model>,
    /// The class a Rojo project or `.meta.json` gives it, when not its
    /// kind's own: a folder that is a service or a `Configuration`.
    pub class: Option<String>,
    /// The properties a Rojo project or `.meta.json` sets on it, as a place
    /// file holds them.
    pub props: Vec<(String, crate::place::Value)>,
}

/// A model file a package ships, as read.
#[derive(Clone)]
pub struct Model(pub std::sync::Arc<crate::place::Dom>);

impl std::fmt::Debug for Model {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        write!(f, "Model({} instances)", self.0.instances.len())
    }
}

impl Item {
    pub fn folder(name: &str, children: Vec<Item>) -> Item {
        Item {
            name: name.to_string(),
            kind: Kind::Folder,
            source: String::new(),
            file: None,
            children,
            model: None,
            class: None,
            props: Vec::new(),
        }
    }

    pub fn module(name: &str, source: String) -> Item {
        Item {
            name: name.to_string(),
            kind: Kind::Module,
            source,
            file: None,
            children: Vec::new(),
            model: None,
            class: None,
            props: Vec::new(),
        }
    }

    pub fn child(&self, name: &str) -> Option<&Item> {
        self.children.iter().find(|c| c.name == name)
    }

    /// This instance as files for the tests off Roblox, under `at`:
    /// `name.luau`, or `name/init.luau` beside its children. Only scripts
    /// are files: a StringValue or a model reaches the place, through
    /// `anvil place` and Anvil's Studio plugin, and not the tests.
    pub fn test_files(&self, at: &str, out: &mut Vec<(String, String)>) {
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
            Kind::Text | Kind::Model => return,
        };
        match self.kind {
            Kind::Folder => {
                for c in &self.children {
                    c.test_files(&here, out);
                }
            }
            _ if self.children.is_empty() => {
                out.push((format!("{here}{suffix}"), self.source.clone()))
            }
            _ => {
                out.push((format!("{here}/init{suffix}"), self.source.clone()));
                for c in &self.children {
                    c.test_files(&here, out);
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

/// A package as instances.
pub struct Package {
    /// Its top instance, named for the package.
    pub top: Item,
    /// The files the place leaves out, and why.
    pub left: Vec<String>,
    /// The instance its code starts in, by names from the top: none for
    /// the top itself, as Wally has it; pesde names it in `pesde.toml`.
    pub lib: Vec<String>,
}

/// A package's instances, its top one named `name`.
pub fn package(dir: &Path, name: &str) -> Result<Package, String> {
    let mut left = Vec::new();
    let project = dir.join("default.project.json");
    let pesde = super::pesde::manifest(dir)?;
    let mut lib = Vec::new();
    let top = if let Some((start, build)) = pesde {
        // Only the build files go to Roblox, laid out as Rojo lays them.
        let only = (!build.is_empty()).then_some(build.as_slice());
        let top = path(dir, dir, name, &mut left, Some(only.unwrap_or(&[])))?;
        let parts: Vec<&str> = start
            .trim_start_matches("./")
            .split('/')
            .filter(|p| !p.is_empty() && *p != ".")
            .collect();
        for (k, p) in parts.iter().enumerate() {
            let last = k + 1 == parts.len();
            match script_file(p) {
                Some((_, "init")) if last => {}
                Some((_, n)) if last => lib.push(n.to_string()),
                _ => lib.push(p.to_string()),
            }
        }
        let mut at = &top;
        for n in &lib {
            at = at.child(n).ok_or_else(|| {
                format!("pesde.toml's `lib` is {start}, which its build files don't hold")
            })?;
        }
        if at.kind != Kind::Module {
            return Err(format!(
                "pesde.toml's `lib` is {start}, which is not a module"
            ));
        }
        top
    } else if project.is_file() {
        let text = std::fs::read_to_string(&project).map_err(|e| e.to_string())?;
        let json = Json::parse(&text).map_err(|e| format!("default.project.json: {e}"))?;
        let tree = json
            .get("tree")
            .ok_or("default.project.json has no `tree`")?;
        node(dir, name, tree, &mut left, false)?
    } else {
        path(dir, dir, name, &mut left, Some(&[]))?
    };
    Ok(Package { top, left, lib })
}

/// A game's instances, as its `default.project.json` lays them out, the
/// top one named `name`: a `$path` the folder doesn't hold, as `Packages`
/// before Wally installs them, is left out and named.
/// `dir` may be a project file itself, as `build.project.json`.
pub fn game(dir: &Path, name: &str) -> Result<Package, String> {
    let (dir, project) = if dir.is_file() {
        (dir.parent().unwrap_or(Path::new(".")), dir.to_path_buf())
    } else {
        (dir, dir.join("default.project.json"))
    };
    let file = project
        .file_name()
        .map(|f| f.to_string_lossy().into_owned())
        .unwrap_or_default();
    let mut left = Vec::new();
    let top = if project.is_file() {
        let text = std::fs::read_to_string(&project).map_err(|e| e.to_string())?;
        let json = Json::parse(&strip_json_comments(&text)).map_err(|e| format!("{file}: {e}"))?;
        let tree = json.get("tree").ok_or(format!("{file} has no `tree`"))?;
        let mut top = node(dir, name, tree, &mut left, true)?;
        if matches!(json.get("emitLegacyScripts"), Some(Json::Bool(false))) {
            for c in &mut top.children {
                run_contexts(c, &[]);
            }
        }
        top
    } else {
        path(dir, dir, name, &mut left, Some(&[]))?
    };
    Ok(Package {
        top,
        left,
        lib: Vec::new(),
    })
}

/// A project with `"emitLegacyScripts": false` makes each `.server.luau` and
/// `.client.luau` a Script whose `RunContext` is Server or Client, which
/// runs wherever it sits (Rojo 7.7.1, `src/project.rs` at `1b7c43d`). Where
/// a plain Script or LocalScript runs the same, under ServerScriptService,
/// or StarterPlayerScripts, StarterCharacterScripts, StarterGui and
/// ReplicatedFirst, it stays one; anywhere else it keeps its `RunContext`.
fn run_contexts(item: &mut Item, at: &[&str]) {
    use crate::place::Value;
    let top = at.first().copied().unwrap_or("");
    let client_runs = matches!(top, "StarterGui" | "ReplicatedFirst")
        || (top == "StarterPlayer"
            && matches!(
                at.get(1).copied(),
                Some("StarterPlayerScripts" | "StarterCharacterScripts")
            ));
    match item.kind {
        Kind::Script if top != "ServerScriptService" => {
            item.props.push(("RunContext".into(), Value::Enum(1)))
        }
        Kind::Local if !client_runs => {
            item.class = Some("Script".into());
            item.props.push(("RunContext".into(), Value::Enum(2)));
        }
        _ => {}
    }
    let mut below = at.to_vec();
    below.push(&item.name);
    for c in &mut item.children {
        run_contexts(c, &below);
    }
}

/// A game's own Luau files, which go into the place where they sit under
/// its `place/` folder, by Rojo's rules: `place/ServerScriptService/Shop.luau`
/// is the ModuleScript `ServerScriptService.Shop`. `None` when there is no
/// such folder.
pub fn place(dir: &Path) -> Result<Option<Item>, String> {
    let at = dir.join("place");
    if !at.is_dir() {
        return Ok(None);
    }
    let mut left = Vec::new();
    let item = path(&at, &at, "place", &mut left, None)?;
    match left.first() {
        Some(l) => Err(format!("place/{l}")),
        None => Ok(Some(item)),
    }
}

/// The scripts of a game's `place/` folder alone, for reading the types of
/// the Luau modules its Anvil uses: a folder each folder, a script each
/// script, by Rojo's rules (`init.luau` is its folder's script), and
/// nothing else, so a large map costs nothing. `None` when there is no
/// such folder.
pub fn place_scripts(dir: &Path) -> Option<Item> {
    fn walk(at: &Path, name: &str) -> Item {
        let mut item = Item::folder(name, Vec::new());
        let Ok(read_dir) = std::fs::read_dir(at) else {
            return item;
        };
        let mut entries: Vec<PathBuf> = read_dir.filter_map(|e| e.ok().map(|e| e.path())).collect();
        entries.sort();
        for p in entries {
            let file = p.file_name().unwrap().to_string_lossy().into_owned();
            if file.starts_with('.') {
                continue;
            }
            if p.is_dir() {
                item.children.push(walk(&p, &file));
                continue;
            }
            let Some((kind, stem)) = script_file(&file) else {
                continue;
            };
            let Ok(source) = read(&p) else {
                continue;
            };
            if stem == "init" {
                item.kind = kind;
                item.source = source;
                item.file = Some(p.clone());
            } else {
                let mut script = Item::module(stem, source);
                script.kind = kind;
                script.file = Some(p.clone());
                item.children.push(script);
            }
        }
        item
    }
    let at = dir.join("place");
    at.is_dir().then(|| walk(&at, "game"))
}

/// One node of a Rojo project's tree; with `lenient`, a `$path` that isn't
/// there is named in `left`.
fn node(
    dir: &Path,
    name: &str,
    j: &Json,
    left: &mut Vec<String>,
    lenient: bool,
) -> Result<Item, String> {
    let mut item = match j.get_str("$path") {
        Some(p) if lenient && !dir.join(p).exists() => {
            left.push(format!("{p}: not in the folder"));
            Item::folder(name, Vec::new())
        }
        Some(p) => path(dir, &dir.join(p), name, left, None)?,
        None => Item::folder(name, Vec::new()),
    };
    // `$className` names a service, or any class that isn't a Folder;
    // `$properties` are its properties, written as a `.meta.json` writes them.
    if let Some(class) = j.get_str("$className")
        && class != "Folder"
        && class != "DataModel"
    {
        item.class = Some(class.to_string());
    } else if j.get_str("$className").is_none() && item.kind == Kind::Folder {
        // Rojo infers a service's class from its name.
        item.class = item.class.take().or_else(|| service_named(name));
    }
    if let Some(Json::Obj(fields)) = j.get("$properties") {
        let class = item
            .class
            .clone()
            .unwrap_or_else(|| item.kind.class().to_string());
        for (prop, v) in fields {
            match crate::place::rojo::value(&class, prop, v) {
                Ok(pv) => item.props.push(pv),
                Err(e) => left.push(format!("`{name}`: {e}")),
            }
        }
    }
    if let Json::Obj(fields) = j {
        for (k, v) in fields {
            if !k.starts_with('$') {
                item.children.push(node(dir, k, v, left, lenient)?);
            }
        }
    }
    Ok(item)
}

/// The service a name is, as Rojo infers a class from a name.
fn service_named(name: &str) -> Option<String> {
    let api = crate::roblox::base_for(true);
    api.class(name)
        .filter(|&c| api.classes[c].service)
        .map(|_| name.to_string())
}

/// The instance a file or folder makes. At the package's `top`, its own
/// files are left out (`wally.toml`, its lockfile and the like), and with a
/// list of build files, everything but them.
fn path(
    root: &Path,
    at: &Path,
    name: &str,
    left: &mut Vec<String>,
    top: Option<&[String]>,
) -> Result<Item, String> {
    let rel = |p: &Path| {
        p.strip_prefix(root)
            .unwrap_or(p)
            .to_string_lossy()
            .replace('\\', "/")
    };
    if at.is_file() {
        let file = at.file_name().unwrap().to_string_lossy().into_owned();
        return match file_item(at, &file, left, &rel(at))? {
            Some(mut item) => {
                item.name = name.to_string();
                Ok(item)
            }
            None => {
                left.push(format!("{}: not a file Rojo makes an instance of", rel(at)));
                Ok(Item::folder(name, Vec::new()))
            }
        };
    }
    if !at.is_dir() {
        return Err(format!("{} is not in the package", rel(at)));
    }
    // A folder holding a Rojo project is that project, as Rojo reads a git
    // submodule such as Traitor's RoundRule.
    let project = at.join("default.project.json");
    if top.is_none() && project.is_file() {
        let text = strip_json_comments(&read(&project)?);
        let json = Json::parse(&text).map_err(|e| format!("{}: {e}", rel(&project)))?;
        let tree = json
            .get("tree")
            .ok_or_else(|| format!("{} has no `tree`", rel(&project)))?;
        let mut item = node(at, name, tree, left, false)?;
        item.name = name.to_string();
        return Ok(item);
    }
    let mut entries: Vec<PathBuf> = std::fs::read_dir(at)
        .map_err(|e| format!("{}: {e}", at.display()))?
        .filter_map(|e| e.ok().map(|e| e.path()))
        .collect();
    entries.sort();
    let mut item = Item::folder(name, Vec::new());
    let mut metas = Vec::new();
    for p in entries {
        let file = p.file_name().unwrap().to_string_lossy().into_owned();
        if file.starts_with('.') {
            continue;
        }
        if let Some(only) = top {
            if PACKAGE_FILES.contains(&file.as_str()) {
                continue;
            }
            let listed = only
                .iter()
                .any(|b| b.trim_start_matches("./").trim_end_matches('/') == file);
            if !only.is_empty() && !listed {
                continue;
            }
        }
        if p.is_dir() {
            item.children.push(path(root, &p, &file, left, None)?);
            continue;
        }
        if file.ends_with(".meta.json") || file.ends_with(".meta.jsonc") {
            metas.push(p);
            continue;
        }
        if let Some((kind, "init")) = script_file(&file) {
            item.kind = kind;
            item.source = read(&p)?;
            item.file = Some(p.clone());
            continue;
        }
        if let Some(made) = file_item(&p, &file, left, &rel(&p))? {
            item.children.push(made);
        }
    }
    // A `.meta.json` names the class and properties of the instance its
    // folder (`init.meta.json`) or the script of its name makes.
    for p in metas {
        let file = p.file_name().unwrap().to_string_lossy().into_owned();
        let stem = file
            .strip_suffix(".meta.json")
            .or_else(|| file.strip_suffix(".meta.jsonc"))
            .unwrap_or_default();
        let target = if stem == "init" {
            Some(&mut item)
        } else {
            item.children.iter_mut().find(|c| c.name == stem)
        };
        let Some(target) = target else {
            left.push(format!("{}: names no instance here", rel(&p)));
            continue;
        };
        let text = strip_json_comments(&read(&p)?);
        let mut why = Vec::new();
        // A folder named as a service is that service, as Rojo infers it.
        let class = target
            .class
            .clone()
            .or_else(|| service_named(&target.name).filter(|_| target.kind == Kind::Folder))
            .unwrap_or_else(|| target.kind.class().to_string());
        let meta = crate::place::rojo::meta(&text, &class, &mut why)
            .map_err(|e| format!("{}: {e}", rel(&p)))?;
        left.extend(why.into_iter().map(|w| format!("{}: {w}", rel(&p))));
        if meta.class.as_deref().is_some_and(|c| c != "Folder") {
            target.class = meta.class;
        }
        target.props.extend(meta.props);
    }
    Ok(item)
}

/// A package's own files at its top, which are no part of its code.
const PACKAGE_FILES: &[&str] = &[
    "wally.toml",
    "wally.lock",
    "pesde.toml",
    "pesde.lock",
    "default.project.json",
    "aftman.toml",
    "rokit.toml",
    "selene.toml",
    "stylua.toml",
    "foreman.toml",
];

/// The instance one file makes, by Rojo's rules, named for the file; none
/// for a file Rojo leaves out. What Rojo makes and Anvil doesn't is named
/// in `left`.
fn file_item(
    p: &Path,
    file: &str,
    left: &mut Vec<String>,
    rel: &str,
) -> Result<Option<Item>, String> {
    let item = |name: &str, kind: Kind, source: String| Item {
        name: name.to_string(),
        kind,
        source,
        file: Some(p.to_path_buf()),
        children: Vec::new(),
        model: None,
        class: None,
        props: Vec::new(),
    };
    if let Some(n) = file
        .strip_suffix(".plugin.luau")
        .or_else(|| file.strip_suffix(".plugin.lua"))
    {
        left.push(format!("{rel}: a plugin script, which a game doesn't run"));
        let _ = n;
        return Ok(None);
    }
    if let Some((kind, n)) = script_file(file) {
        return Ok(Some(item(n, kind, read(p)?)));
    }
    for (ext, what) in [
        (".project.json", "a Rojo project inside the package"),
        (".project.jsonc", "a Rojo project inside the package"),
    ] {
        if file.ends_with(ext) {
            left.push(format!("{rel}: {what}, which Anvil doesn't read yet"));
            return Ok(None);
        }
    }
    if file.ends_with(".meta.json") || file.ends_with(".meta.jsonc") {
        return Ok(None);
    }
    if let Some(n) = file
        .strip_suffix(".model.json")
        .or_else(|| file.strip_suffix(".model.jsonc"))
    {
        let text = strip_json_comments(&read(p)?);
        let mut why = Vec::new();
        let dom =
            crate::place::rojo::model(&text, n, &mut why).map_err(|e| format!("{rel}: {e}"))?;
        left.extend(why.into_iter().map(|w| format!("{rel}: {w}")));
        let mut it = item(n, Kind::Model, String::new());
        it.model = Some(Model(std::sync::Arc::new(dom)));
        return Ok(Some(it));
    }
    let stem = |ext: &str| file.strip_suffix(ext);
    if let Some(n) = stem(".json").or_else(|| stem(".jsonc")) {
        let text = read(p)?;
        let json = crate::json::Json::parse(&strip_json_comments(&text))
            .map_err(|e| format!("{rel}: {e}"))?;
        let mut src = String::from("return ");
        json_lua(&json, 0, &mut src);
        src.push('\n');
        return Ok(Some(item(n, Kind::Module, src)));
    }
    if let Some(n) = stem(".toml") {
        let doc = super::toml::document(&read(p)?).map_err(|e| format!("{rel}: {e}"))?;
        let mut src = String::from("return ");
        toml_lua(&doc, 0, &mut src);
        src.push('\n');
        return Ok(Some(item(n, Kind::Module, src)));
    }
    if let Some(n) = stem(".txt") {
        return Ok(Some(item(n, Kind::Text, read(p)?)));
    }
    if let Some(n) = stem(".rbxm").or_else(|| stem(".rbxmx")) {
        let bytes = std::fs::read(p).map_err(|e| format!("{rel}: {e}"))?;
        let dom = if file.ends_with(".rbxmx") {
            let text = String::from_utf8_lossy(&bytes);
            let (dom, out) = crate::place::xml::read(&text).map_err(|e| format!("{rel}: {e}"))?;
            for o in out {
                left.push(format!("{rel}: {o}, a property Anvil doesn't read yet"));
            }
            dom
        } else {
            crate::place::Dom::read(&bytes).map_err(|e| format!("{rel}: {e}"))?
        };
        // Rojo takes a model of exactly one instance.
        if dom.roots.len() != 1 {
            return Err(format!(
                "{rel}: a model file holds one instance at its top, as Rojo takes it, and this holds {}",
                dom.roots.len()
            ));
        }
        let mut it = item(n, Kind::Model, String::new());
        it.model = Some(Model(std::sync::Arc::new(dom)));
        return Ok(Some(it));
    }
    for (ext, what) in [
        (".csv", "a localization table"),
        (".yaml", "YAML"),
        (".yml", "YAML"),
    ] {
        if file.ends_with(ext) {
            left.push(format!("{rel}: {what}, which Anvil doesn't read yet"));
            return Ok(None);
        }
    }
    Ok(None)
}

/// JSON with `//` and `/* */` comments, as `.jsonc` has, without them.
fn strip_json_comments(text: &str) -> String {
    let b = text.as_bytes();
    let mut out = String::with_capacity(text.len());
    let mut i = 0;
    let mut in_str = false;
    let mut start = 0;
    while i < b.len() {
        let c = b[i];
        if in_str {
            if c == b'\\' {
                i += 2;
                continue;
            }
            if c == b'"' {
                in_str = false;
            }
            i += 1;
            continue;
        }
        if c == b'"' {
            in_str = true;
        } else if c == b'/' && b.get(i + 1) == Some(&b'/') {
            out.push_str(&text[start..i]);
            while i < b.len() && b[i] != b'\n' {
                i += 1;
            }
            start = i;
            continue;
        } else if c == b'/' && b.get(i + 1) == Some(&b'*') {
            out.push_str(&text[start..i]);
            i += 2;
            while i + 1 < b.len() && !(b[i] == b'*' && b[i + 1] == b'/') {
                i += 1;
            }
            i += 2;
            start = i.min(b.len());
            continue;
        }
        i += 1;
    }
    out.push_str(&text[start.min(text.len())..]);
    out
}

/// A string as a Luau literal.
fn lua_string(s: &str, out: &mut String) {
    out.push('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 || c as u32 == 0x7f => out.push_str(&format!("\\{}", c as u32)),
            c => out.push(c),
        }
    }
    out.push('"');
}

/// A table key as Luau writes it: bare when it is a name.
fn lua_key(k: &str, out: &mut String) {
    let name = k
        .chars()
        .next()
        .is_some_and(|c| c.is_ascii_alphabetic() || c == '_')
        && k.chars().all(|c| c.is_ascii_alphanumeric() || c == '_')
        && !crate::luau::is_keyword(k);
    if name {
        out.push_str(k);
    } else {
        out.push('[');
        lua_string(k, out);
        out.push(']');
    }
}

fn indent(depth: usize, out: &mut String) {
    for _ in 0..depth {
        out.push('\t');
    }
}

/// A JSON value as the Luau table Rojo makes of it: `null` is `nil`.
fn json_lua(j: &crate::json::Json, depth: usize, out: &mut String) {
    use crate::json::Json;
    match j {
        Json::Null => out.push_str("nil"),
        Json::Bool(b) => out.push_str(if *b { "true" } else { "false" }),
        Json::Num(n) => out.push_str(n),
        Json::Str(s) => lua_string(s, out),
        Json::Arr(items) if items.is_empty() => out.push_str("{}"),
        Json::Obj(fields) if fields.is_empty() => out.push_str("{}"),
        Json::Arr(items) => {
            out.push_str("{\n");
            for v in items {
                indent(depth + 1, out);
                json_lua(v, depth + 1, out);
                out.push_str(",\n");
            }
            indent(depth, out);
            out.push('}');
        }
        Json::Obj(fields) => {
            out.push_str("{\n");
            for (k, v) in fields {
                indent(depth + 1, out);
                lua_key(k, out);
                out.push_str(" = ");
                json_lua(v, depth + 1, out);
                out.push_str(",\n");
            }
            indent(depth, out);
            out.push('}');
        }
    }
}

/// A TOML value as the Luau table Rojo makes of it: a date is its text.
fn toml_lua(d: &super::toml::Doc, depth: usize, out: &mut String) {
    use super::toml::Doc;
    match d {
        Doc::Str(s) | Doc::Date(s) => lua_string(s, out),
        Doc::Int(n) => out.push_str(&n.to_string()),
        Doc::Float(f) if f.is_nan() => out.push_str("0 / 0"),
        Doc::Float(f) if f.is_infinite() => {
            out.push_str(if *f > 0.0 { "math.huge" } else { "-math.huge" })
        }
        Doc::Float(f) => out.push_str(&crate::luau::number(*f)),
        Doc::Bool(b) => out.push_str(if *b { "true" } else { "false" }),
        Doc::Arr(items) if items.is_empty() => out.push_str("{}"),
        Doc::Table(fields) if fields.is_empty() => out.push_str("{}"),
        Doc::Arr(items) => {
            out.push_str("{\n");
            for v in items {
                indent(depth + 1, out);
                toml_lua(v, depth + 1, out);
                out.push_str(",\n");
            }
            indent(depth, out);
            out.push('}');
        }
        Doc::Table(fields) => {
            out.push_str("{\n");
            for (k, v) in fields {
                indent(depth + 1, out);
                lua_key(k, out);
                out.push_str(" = ");
                toml_lua(v, depth + 1, out);
                out.push_str(",\n");
            }
            indent(depth, out);
            out.push('}');
        }
    }
}

fn read(p: &Path) -> Result<String, String> {
    let bytes = std::fs::read(p).map_err(|e| format!("{}: {e}", p.display()))?;
    Ok(String::from_utf8_lossy(&bytes).into_owned())
}

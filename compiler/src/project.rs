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
//!   luau/main.luau               the server's Luau
//!   luau/main.luau.map           its line map
//!   luau/client.luau             the client's Luau, when there is a client part
//!   luau/client.luau.map         its line map
//!   place.rbxl                   a whole place, from `rivet place`, or from
//!                                `rivet dev` when there is none
//!   place.rbx                    the place as a Roblox Archive, in place of
//!                                place.rbxl, with `--archive` or a template
//!                                that is an archive
//!   rivet.rbxm                   the folder `Rivet` alone, from `rivet place`
//!   published/<place>-<version>/ the line maps of each version `rivet publish`
//!                                uploaded, which builds leave alone
//! ```
//!
//! In a place, the server's scripts live in `ServerScriptService.Rivet`, and
//! the client's in `StarterPlayer.StarterPlayerScripts.Rivet`. The program is
//! a ModuleScript so that anything can start it by requiring it: the Script
//! when the place runs in Studio or a live server, and the Open Cloud task, in
//! which scripts do not start on their own. A run on real Roblox puts
//! `rivet.rbxm` into the test place as it is, so Rivet owns only its folder
//! there. The server's folder carries the game's name in its `RivetGame`
//! attribute, which Rivet's Studio plugin reads to know the place is the
//! game's (`sync.rs`).

use crate::editor::repair;
use std::path::{Path, PathBuf};

use crate::archive;
use crate::assets;

use crate::optimize::Level;
use crate::place::{Dom, Instance, Value};
use crate::source::SourceFile;

/// What goes into the place: Rivet's two folders.
pub struct Layout {
    pub name: String,
    pub scripts: Vec<Script>,
    /// Scripts in `StarterPlayer.StarterPlayerScripts.Rivet`, which Roblox
    /// copies to each player's client; empty when no code runs there.
    pub client_scripts: Vec<Script>,
    /// The game's Luau packages, in each Rivet folder as `Packages`.
    pub packages: Option<crate::packages::tree::Item>,
    pub client_packages: Option<crate::packages::tree::Item>,
    /// The game's own Luau scripts, from its `place/` folder, each put in
    /// the place where it sits there (`packages::tree::place`, `place_item`).
    pub luau: Option<crate::packages::tree::Item>,
    /// What the game keeps of its place as files, in `place/` (`kept`).
    pub kept: Vec<Kept>,
}

/// The folder of a game that holds what it keeps of its place: each
/// `place/<Service>/.../<Name>.rbxmx` is the instance `<Service>. ... .<Name>`.
/// A world too big to read as XML is kept as Roblox's binary model instead,
/// `<Name>.rbxm`.
pub const KEPT: &str = "place";

/// One instance a game keeps as a file, and everything in it.
pub struct Kept {
    /// Where it sits in a place: a service, then names.
    pub path: Vec<String>,
    pub file: PathBuf,
    /// The instance, the file's one root, named as its file is.
    pub dom: Dom,
}

impl Kept {
    /// Its path as one text, as Rivet's plugin names it: `Workspace/Map`.
    pub fn key(&self) -> String {
        self.path.join("/")
    }
}

/// Whether a name can be part of a kept instance's path, and so of a file's:
/// no separators, nothing a file system or a reader of paths gives a meaning,
/// and no space or dot at its end, which Windows takes off a file's name.
pub fn keepable_name(name: &str) -> bool {
    !name.is_empty()
        && !name.ends_with(' ')
        && !name.ends_with('.')
        && !name.starts_with(' ')
        && name.len() <= 100
        && !name.chars().any(|c| {
            c.is_control() || matches!(c, '/' | '\\' | ':' | '*' | '?' | '"' | '<' | '>' | '|')
        })
}

/// A path written `Workspace/Map`, checked: a service and at least one name.
pub fn kept_path(key: &str) -> Option<Vec<String>> {
    let path: Vec<String> = key.split('/').map(str::to_string).collect();
    (path.len() >= 2 && path.iter().all(|n| keepable_name(n))).then_some(path)
}

/// Reads one kept file: an `.rbxmx`, or a binary `.rbxm`, with one root,
/// which takes its file's name.
pub fn read_kept(file: &Path) -> Result<Dom, String> {
    let at = |e: String| format!("{}: {e}", file.display());
    let mut dom = if file.extension().is_some_and(|x| x == "rbxm") {
        let bytes = std::fs::read(file).map_err(|e| at(e.to_string()))?;
        Dom::read(&bytes).map_err(at)?
    } else {
        let text = std::fs::read_to_string(file).map_err(|e| at(e.to_string()))?;
        crate::place::xml::read(&text).map_err(at)?.0
    };
    if dom.roots.len() != 1 {
        return Err(at(format!(
            "holds {} instances at its top; a kept file holds one",
            dom.roots.len()
        )));
    }
    let name = file
        .file_stem()
        .map(|n| n.to_string_lossy().into_owned())
        .unwrap_or_default();
    let root = dom.roots[0];
    dom.instances[root].set("Name", Value::String(name.into_bytes()));
    Ok(dom)
}

/// Everything a game keeps of its place, by path, from `place/`, and the
/// materials of its Rivet packages. A material the game keeps itself wins.
pub fn kept(dir: &Path) -> Result<Vec<Kept>, String> {
    let mut out = kept_in(dir)?;
    let own = out.len();
    let root = root_of(dir)?;
    let installed = crate::packages::installed(&root)?;
    // The folder of the package each after the game's own is from.
    let mut from: Vec<String> = Vec::new();
    for kit in crate::assets::found::kits(dir, &root, &installed)? {
        let mut theirs = kept_in(&dir.join(&kit.at))?;
        theirs.retain(|k| k.path.len() > 1 && k.path[0] == assets::MATERIALS);
        for k in theirs {
            let Some(i) = out.iter().position(|o| o.path == k.path) else {
                out.push(k);
                from.push(kit.at.clone());
                continue;
            };
            if i >= own && std::fs::read(&out[i].file).ok() != std::fs::read(&k.file).ok() {
                return Err(format!(
                    "{} and {} each have a material called `{}`: keep the one you mean in the game's own {KEPT}/{}/",
                    from[i - own],
                    kit.at,
                    k.path[1..].join("/"),
                    assets::MATERIALS
                ));
            }
        }
    }
    Ok(out)
}

/// Everything one folder's `place/` keeps.
fn kept_in(dir: &Path) -> Result<Vec<Kept>, String> {
    fn walk(root: &Path, at: &Path, out: &mut Vec<Kept>) -> Result<(), String> {
        let mut entries: Vec<PathBuf> = std::fs::read_dir(at)
            .map_err(|e| format!("{}: {e}", at.display()))?
            .flatten()
            .map(|e| e.path())
            .collect();
        entries.sort();
        for path in entries {
            if path.is_dir() {
                walk(root, &path, out)?;
            } else if path
                .extension()
                .is_some_and(|x| x == "rbxmx" || x == "rbxm")
            {
                let rel = path.strip_prefix(root).unwrap_or(&path).with_extension("");
                let names: Vec<String> = rel
                    .components()
                    .map(|c| c.as_os_str().to_string_lossy().into_owned())
                    .collect();
                // `place/Workspace.rbxmx`: the service's own settings.
                if let [service] = names.as_slice() {
                    let dom = read_kept(&path)?;
                    let class = &dom.instances[dom.roots[0]].class;
                    let api = crate::roblox::base_for(true);
                    if class != service || !api.class(class).is_some_and(|c| api.classes[c].service)
                    {
                        return Err(format!(
                            "{}: a file at the top of place/ holds a service's settings, as place/Workspace.rbxmx holds a Workspace",
                            path.display()
                        ));
                    }
                    out.push(Kept {
                        path: names,
                        dom,
                        file: path,
                    });
                    continue;
                }
                let Some(p) = kept_path(&names.join("/")) else {
                    return Err(format!(
                        "{}: a kept file sits in a service's folder, as place/Workspace/Map.rbxmx",
                        path.display()
                    ));
                };
                out.push(Kept {
                    path: p,
                    dom: read_kept(&path)?,
                    file: path,
                });
            }
        }
        Ok(())
    }
    let root = dir.join(KEPT);
    let mut out = Vec::new();
    if root.is_dir() {
        walk(&root, &root, &mut out)?;
    }
    // An instance before what is kept inside it, so putting it in the place
    // doesn't take them out again.
    out.sort_by_key(|k| k.path.len());
    Ok(out)
}

/// The file that keeps the instance at `path`: `place/Workspace/Map.rbxmx`,
/// or the binary `Map.rbxm` where the game keeps it so.
pub fn kept_file(dir: &Path, path: &[String]) -> PathBuf {
    let mut file = dir.join(KEPT);
    for (i, n) in path.iter().enumerate() {
        file = if i + 1 == path.len() {
            let binary = file.join(format!("{n}.rbxm"));
            if binary.is_file() {
                binary
            } else {
                file.join(format!("{n}.rbxmx"))
            }
        } else {
            file.join(n)
        };
    }
    file
}

/// Writes what Studio holds at `path`, a model file as Studio serializes one,
/// as the game's kept file for it. Gives the file and the instance as the
/// file now reads.
pub fn write_kept(dir: &Path, path: &[String], model: &[u8]) -> Result<Kept, String> {
    let mut dom = Dom::read(model)?;
    let Some(&root) = dom.roots.first() else {
        return Err("the model holds no instance".into());
    };
    let mut alone = Dom::default();
    let name = path[path.len() - 1].clone();
    dom.instances[root].set("Name", Value::String(name.into_bytes()));
    alone.graft(&dom, root, None);
    for inst in alone.instances.iter_mut() {
        inst.service = false;
    }
    let file = kept_file(dir, path);
    let bytes = if file.extension().is_some_and(|x| x == "rbxm") {
        alone.write()?
    } else {
        crate::place::xml::write(&alone).into_bytes()
    };
    if std::fs::read(&file).ok().as_deref() != Some(bytes.as_slice()) {
        std::fs::create_dir_all(file.parent().unwrap())
            .map_err(|e| format!("{}: {e}", file.display()))?;
        std::fs::write(&file, &bytes).map_err(|e| format!("{}: {e}", file.display()))?;
    }
    Ok(Kept {
        path: path.to_vec(),
        dom: read_kept(&file)?,
        file,
    })
}

/// Puts a kept instance in a place: in its service, under Folders made where
/// a name on the way isn't there, in place of anything of its name.
///
/// A service's settings (`place/Workspace.rbxmx`), and an instance Roblox
/// makes and a place has one of (Terrain, a `ChatWindowConfiguration`),
/// set their properties on the place's own, and put what they hold in it.
pub fn put_kept(dom: &mut Dom, kept: &Kept) {
    let root = kept.dom.roots[0];
    let mut at = dom.service(&kept.path[0]);
    if kept.path.len() == 1 {
        settle(dom, at, kept, root);
        return;
    }
    for name in &kept.path[1..kept.path.len() - 1] {
        at = match dom.child(Some(at), name) {
            Some(c) => c,
            None => dom.add(Instance::new("Folder", name), Some(at)),
        };
    }
    let name = &kept.path[kept.path.len() - 1];
    let class = &kept.dom.instances[root].class;
    let api = crate::roblox::base_for(true);
    let roblox_made = api.class(class).is_some_and(|c| !api.classes[c].creatable);
    if roblox_made
        && let Some(own) = dom.child(Some(at), name)
        && dom.instances[own].class == *class
    {
        settle(dom, own, kept, root);
        return;
    }
    while let Some(old) = dom.child(Some(at), name) {
        dom.remove(old);
    }
    dom.graft(&kept.dom, root, Some(at));
}

/// Sets the kept instance's properties on the place's own `at`, and puts
/// its children in `at`, each in place of anything of its name.
fn settle(dom: &mut Dom, at: usize, kept: &Kept, root: usize) {
    for (prop, value) in &kept.dom.instances[root].props {
        if prop != "Name" {
            dom.instances[at].set(prop, value.clone());
        }
    }
    for &c in &kept.dom.instances[root].children {
        let name = kept.dom.instances[c].name();
        while let Some(old) = dom.child(Some(at), &name) {
            dom.remove(old);
        }
        dom.graft(&kept.dom, c, Some(at));
    }
}

/// One script in a Rivet folder.
pub struct Script {
    /// Its name in the place.
    pub name: String,
    pub kind: ScriptKind,
    pub source: String,
}

#[derive(Clone, Copy, PartialEq)]
pub enum ScriptKind {
    Module,
    /// A Script, run when the place runs, with the Legacy run context.
    Server,
    Local,
}

impl ScriptKind {
    fn class(self) -> &'static str {
        match self {
            ScriptKind::Module => "ModuleScript",
            ScriptKind::Server => "Script",
            ScriptKind::Local => "LocalScript",
        }
    }
}

pub const START_SCRIPT: &str =
    "-- Written by Rivet: runs the program when the place runs.\nrequire(script.Parent.main)\n";

pub const CLIENT_START_SCRIPT: &str = "-- Written by Rivet: runs the client's part on each player's client.\nrequire(script.Parent.client)\n";

pub struct Built {
    pub build: PathBuf,
    pub layout: Layout,
    /// The build folder's files that changed, by their path in it.
    pub changed: Vec<String>,
    /// The program's warnings, as the `rivet` command prints them. They
    /// never stop a build.
    pub warnings: String,
    /// In `rivet dev`'s build, each `@file` not uploaded yet, and where under
    /// Studio's content folder the build shows it from: `rivet/<game>/<path>`.
    pub in_studio: Vec<(PathBuf, String)>,
    /// The game's files as they were built, and in `rivet dev`'s build the
    /// numbers in them a running match can take, with the name of the code
    /// around them (`numbers::code`).
    pub file: SourceFile,
    pub numbers: Vec<crate::numbers::Number>,
    pub code: String,
}

/// A project's files as one source, in the order they run: each file after
/// the files it `use`s, files no other file orders by name, and `main.rivet`
/// last. Every `.rivet` file in the folder is part of the game. A file is a
/// module named by its path: `shared/look.rivet` is `use shared.look.{...}`.
pub fn load(dir: &Path) -> Result<SourceFile, String> {
    load_or_mistakes(dir).map_err(|e| match e {
        Mistakes::Io(e) => e,
        Mistakes::In(file, diags) => crate::diag::render_all(&diags, &file),
    })
}

/// Why a game could not be read.
pub enum Mistakes {
    /// A folder or file could not be read.
    Io(String),
    /// Every mistake that is sure though a file doesn't parse, and the files
    /// they are in.
    In(Box<SourceFile>, Vec<crate::diag::Diagnostic>),
}

/// `load`, or every mistake of the game.
pub fn load_or_mistakes(dir: &Path) -> Result<SourceFile, Mistakes> {
    or_mistakes(Texts::new(), &mut |given| load_with(dir, given))
}

/// `load_files`, or every mistake in them.
pub fn load_files_or_mistakes(files: Vec<(String, String)>) -> Result<SourceFile, Mistakes> {
    or_mistakes(files.into_iter().collect(), &mut |given| {
        load_files(given.iter().map(|(n, t)| (n.clone(), t.clone())).collect())
    })
}

/// Texts by their paths in the project.
type Texts = std::collections::HashMap<String, String>;

/// Reads files, some with the text given.
type Load<'a> = &'a mut dyn FnMut(&Texts) -> Result<SourceFile, LoadError>;

fn or_mistakes(given: Texts, load: Load) -> Result<SourceFile, Mistakes> {
    let first = match load(&given) {
        Ok(file) => return Ok(file),
        Err(LoadError::Io(e)) => {
            return Err(Mistakes::Io(e));
        }
        Err(LoadError::At { file, text, diag }) => {
            Mistakes::In(Box::new(SourceFile::new(file, text)), vec![*diag])
        }
    };
    let (loaded, repairs) = load_repaired(given, load);
    if let Ok(file) = loaded
        && !repairs.is_empty()
        && let Some((diags, file)) = crate::mistakes(file, &repairs)
    {
        return Err(Mistakes::In(Box::new(file), diags));
    }
    Err(first)
}

/// What `load` reads, a file that doesn't parse read again repaired, and one
/// that uses a file that isn't there without that line: with each repair,
/// by the part it is in.
pub fn load_repaired(
    mut given: Texts,
    load: Load,
) -> (Result<SourceFile, LoadError>, Vec<repair::InPart>) {
    let mut repaired: std::collections::HashMap<String, (String, repair::Repaired)> =
        std::collections::HashMap::new();
    let loaded = loop {
        let loaded = load(&given);
        let Err(LoadError::At { file, text, diag }) = &loaded else {
            break loaded;
        };
        let r = match repaired.remove(file) {
            None => repair::repair(text).map(|r| (text.clone(), r)).or_else(|| {
                crate::syntax::parse(text).ok()?;
                let r = repair::without(text, diag.span, (**diag).clone());
                Some((text.clone(), r))
            }),
            // It parses now, and a `use` of it is wrong.
            Some((written, mut r)) if r.diags.len() < 50 => {
                let mut w = repair::without(text, diag.span, (**diag).clone());
                // A line that was told already isn't told twice.
                if r.diags
                    .iter()
                    .any(|d| w.blanked[0].start <= d.span.start && d.span.start <= w.blanked[0].end)
                {
                    w.diags.clear();
                }
                r.add(w);
                Some((written, r))
            }
            Some(_) => None,
        };
        let Some((written, r)) = r.filter(|(_, r)| r.text != *text) else {
            break loaded;
        };
        given.insert(file.clone(), r.text.clone());
        repaired.insert(file.clone(), (written, r));
    };
    let repairs = loaded.as_ref().map_or(Vec::new(), |file| {
        file.parts
            .iter()
            .enumerate()
            .filter_map(|(i, p)| repaired.remove(&p.name).map(|(text, r)| (i, text, r)))
            .collect()
    });
    (loaded, repairs)
}

/// Where a game's files are. A game is a folder with `main.rivet`, or a
/// game of several places: a folder whose `rivet.toml` names them,
///
/// ```toml
/// places = ["lobby", "match"]
/// ```
///
/// each a folder in it with its own `main.rivet`. The game's other `.rivet`
/// files are shared: every place reads them as if they were in its own
/// folder. Packages, `rivet.toml` and `rivet.lock` are the game's, and each
/// place builds into its own `build/`.
#[derive(Debug, Clone, PartialEq)]
pub struct Game {
    /// The game's folder.
    pub root: PathBuf,
    /// Its places, by folder name; empty for a game of one place.
    pub places: Vec<String>,
    /// The place being read, when the game has several.
    pub place: Option<String>,
}

impl Game {
    /// A file's name in the place being read, from its path in the game's
    /// folder; none for a file of another place.
    pub fn name_of(&self, path: &str) -> Option<String> {
        let Some(place) = &self.place else {
            return Some(path.to_string());
        };
        if let Some(rest) = path.strip_prefix(&format!("{place}/")) {
            return Some(rest.to_string());
        }
        let first = path.split('/').next().unwrap_or(path);
        (!self.places.iter().any(|p| p == first)).then(|| path.to_string())
    }

    /// The game's name, which its places carry for Rivet's Studio plugin:
    /// the folder's, and the place's after a `/`.
    pub fn name(&self) -> String {
        let folder = self
            .root
            .canonicalize()
            .ok()
            .and_then(|d| d.file_name().map(|n| n.to_string_lossy().into_owned()))
            .unwrap_or_else(|| "rivet".to_string());
        match &self.place {
            Some(p) => format!("{folder}/{p}"),
            None => folder,
        }
    }
}

/// The places a folder's `rivet.toml` names, each checked to be a folder of
/// it with `main.rivet`; none when it names none.
pub fn places(dir: &Path) -> Result<Option<Vec<String>>, String> {
    use crate::packages::toml;
    let path = dir.join(crate::packages::MANIFEST);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(None);
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let tables = toml::parse(&text).map_err(at)?;
    let Some((_, value, line)) = tables[0].entries.iter().find(|(k, _, _)| k == "places") else {
        return Ok(None);
    };
    let toml::Val::List(list) = value else {
        return Err(at(format!(
            "line {line}: `places` lists the game's places, each a folder: places = [\"lobby\", \"match\"]"
        )));
    };
    if list.is_empty() {
        return Err(at(format!("line {line}: `places` lists no place")));
    }
    if dir.join("main.rivet").is_file() {
        return Err(at(format!(
            "line {line}: a game of several places has no main.rivet of its own: each place's is in its folder"
        )));
    }
    let mut seen: Vec<String> = Vec::new();
    for name in list {
        let ok = !name.is_empty()
            && name
                .chars()
                .all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '-');
        if !ok {
            return Err(at(format!(
                "line {line}: `{name}` names a place by its folder: letters, digits, `-` and `_`"
            )));
        }
        if name == "build"
            || name == KEPT
            || name == crate::packages::FOLDER
            || name == crate::framework::NAME
        {
            return Err(at(format!(
                "line {line}: `{name}` is a folder Rivet keeps for itself"
            )));
        }
        if seen.contains(name) {
            return Err(at(format!("line {line}: `{name}` is there twice")));
        }
        if !dir.join(name).join("main.rivet").is_file() {
            return Err(at(format!(
                "line {line}: the place `{name}` is {}, which has no main.rivet",
                dir.join(name).display()
            )));
        }
        seen.push(name.clone());
    }
    Ok(Some(seen))
}

/// The game a folder holds: a game of one place, or a place of a game of
/// several, whose `rivet.toml` is in the folder above. The folder of a game
/// of several places is not one place, so it is an error here: build each of
/// `targets`.
pub fn game_of(dir: &Path) -> Result<Game, String> {
    if let Some(places) = places(dir)? {
        return Err(format!(
            "{} is a game of several places, {}: name one, as {}",
            dir.display(),
            places.join(" and "),
            dir.join(&places[0]).display()
        ));
    }
    // Absolute but not canonical, so the editor's paths still match.
    let full = match std::path::absolute(dir) {
        Ok(p) if p.file_name().is_some() => Ok(p),
        _ => dir.canonicalize(),
    };
    if let Ok(full) = full
        && let (Some(parent), Some(name)) = (full.parent(), full.file_name())
        && let Some(places) = places(parent)?
    {
        let name = name.to_string_lossy().into_owned();
        if places.contains(&name) {
            let own = dir.join(crate::packages::MANIFEST);
            if let Ok(text) = std::fs::read_to_string(&own) {
                let tables = crate::packages::toml::parse(&text)
                    .map_err(|e| format!("{}: {e}", own.display()))?;
                for t in &tables {
                    if t.name != "place" && !(t.name.is_empty() && t.entries.is_empty()) {
                        return Err(format!(
                            "{}: a place's own rivet.toml holds only `[place]`; packages go in the game's, {}",
                            own.display(),
                            parent.join(crate::packages::MANIFEST).display()
                        ));
                    }
                }
            }
            return Ok(Game {
                root: parent.to_path_buf(),
                places,
                place: Some(name),
            });
        }
    }
    Ok(Game {
        root: dir.to_path_buf(),
        places: Vec::new(),
        place: None,
    })
}

/// The folders a command builds for a folder: the folder of each place of a
/// game of several, or the folder itself.
pub fn targets(dir: &Path) -> Result<Vec<PathBuf>, String> {
    Ok(match places(dir)? {
        Some(places) => places.iter().map(|p| dir.join(p)).collect(),
        None => vec![dir.to_path_buf()],
    })
}

/// Whether a folder holds a game: `main.rivet`, or places.
pub fn is_game(dir: &Path) -> bool {
    dir.join("main.rivet").is_file() || places(dir).is_ok_and(|p| p.is_some())
}

/// The folder of the game a folder is, or is a place of: where its
/// `rivet.toml` and packages are.
pub fn root_of(dir: &Path) -> Result<PathBuf, String> {
    if places(dir)?.is_some() {
        return Ok(dir.to_path_buf());
    }
    Ok(game_of(dir)?.root)
}

/// The files of a place, by their name in it: their path in the game's
/// folder.
#[derive(Default)]
struct Files {
    real: std::collections::BTreeMap<String, String>,
}

impl Files {
    fn add(&mut self, names: Vec<String>, prefix: &str) {
        for n in names {
            self.real.insert(n.clone(), format!("{prefix}{n}"));
        }
    }
}

/// Why a project's files could not be read as one source.
#[derive(Debug)]
pub enum LoadError {
    /// A folder or file could not be read.
    Io(String),
    /// A mistake in one file, by its path in the project, with its text.
    At {
        file: String,
        text: String,
        diag: Box<crate::diag::Diagnostic>,
    },
}

impl LoadError {
    pub fn render(&self) -> String {
        match self {
            LoadError::Io(e) => e.clone(),
            LoadError::At { file, text, diag } => {
                diag.render(&SourceFile::new(file.clone(), text.clone()))
            }
        }
    }
}

/// `load`, with the text of some files given instead of read from disk, by
/// their path in the project: the editor's unsaved files.
pub fn load_with(
    dir: &Path,
    given: &std::collections::HashMap<String, String>,
) -> Result<SourceFile, LoadError> {
    load_using(dir, given, &mut Uses::default())
}

/// A file's `use` of another: the file's path in the project, the names
/// of its path, and where its path and its first name are.
#[derive(Debug, Clone)]
pub struct Use {
    pub file: String,
    pub path: Vec<String>,
    pub span: crate::source::Span,
    pub first: crate::source::Span,
}

/// What files use, each read once for as long as its text stays the same.
#[derive(Default)]
pub struct Uses(std::collections::HashMap<u64, Used>);

type Used = Result<Vec<Use>, crate::diag::Diagnostic>;

impl Uses {
    fn key(text: &str) -> u64 {
        use std::hash::{DefaultHasher, Hash, Hasher};
        let mut h = DefaultHasher::new();
        text.hash(&mut h);
        h.finish()
    }

    /// Reads the new ones of these, side by side.
    fn read(&mut self, texts: &std::collections::HashMap<String, String>) {
        if self.0.len() > 4096 {
            self.0.clear();
        }
        let texts = texts.values().map(|t| (Uses::key(t), t));
        let new: Vec<(u64, &String)> = texts.filter(|(k, _)| !self.0.contains_key(k)).collect();
        let used = crate::side_by_side(&new, |(k, t)| (*k, uses_of(t)));
        self.0.extend(used);
    }

    fn of(&mut self, text: &str) -> Used {
        let used = self.0.entry(Uses::key(text));
        used.or_insert_with(|| uses_of(text)).clone()
    }
}

/// The files a file uses, in order, or why it doesn't parse.
pub fn uses_of(text: &str) -> Result<Vec<Use>, crate::diag::Diagnostic> {
    // A mended text's too; a file as written is read strictly after this.
    let tree = crate::syntax::parse_mended(text)?;
    let mut out = Vec::new();
    for &id in &tree.top {
        if let crate::syntax::tree::StmtKind::Decl {
            decl: crate::syntax::tree::DeclKind::Use { path, .. },
            ..
        } = &tree.stmt(id).kind
        {
            let used: Vec<&str> = path.iter().map(|n| n.text.as_str()).collect();
            out.push(Use {
                file: format!("{}.rivet", used.join("/")),
                path: used.iter().map(|s| s.to_string()).collect(),
                span: path[0].span.to(path[path.len() - 1].span),
                first: path[0].span,
            });
        }
        // A game's lines show through `rivet.text`'s `Language`, all but the
        // ones Rivet shows itself.
        // (The prelude, below, comes with a name it gives.)
        if let crate::syntax::tree::StmtKind::Decl {
            decl: crate::syntax::tree::DeclKind::Text { name, .. },
            ..
        } = &tree.stmt(id).kind
            && name.text != crate::text::away::NAME
        {
            out.push(Use {
                file: crate::framework::file(&["rivet".to_string(), "text".to_string()]),
                path: vec![crate::framework::NAME.to_string(), "text".to_string()],
                span: name.span,
                first: name.span,
            });
        }
    }
    // The prelude, for a file that names what it gives; `players`, for one
    // that hears `on Players.entered` or calls `Players.playing()`; `lives`,
    // for one that hears `on Players.spawned` or calls `player.life()`;
    // `parts`, for one that calls a method it adds to parts, `pad.players()`,
    // or hears `on pad.entered`.
    let names = tree.exprs.iter().any(|e| {
        matches!(&e.kind, crate::syntax::tree::ExprKind::Name(n)
            if crate::framework::PRELUDE_NAMES.contains(&n.as_str()))
    });
    use crate::syntax::tree::ExprKind;
    let of_players = |e: crate::syntax::tree::ExprId| matches!(&tree.expr(e).kind, ExprKind::Name(p) if p.as_str() == "Players");
    let member = |e: crate::syntax::tree::ExprId, name: &str| matches!(&tree.expr(e).kind, ExprKind::Field(o, n) if n.text == name && !of_players(*o));
    let players = (0..tree.exprs.len()).any(|i| {
        let e = i as crate::syntax::tree::ExprId;
        matches!(&tree.expr(e).kind, ExprKind::Field(o, n)
            if of_players(*o) && crate::framework::PLAYERS_MEMBERS.contains(&n.text.as_str()))
    });
    let lives = (0..tree.exprs.len()).any(|i| {
        let e = i as crate::syntax::tree::ExprId;
        match &tree.expr(e).kind {
            ExprKind::Field(o, n) => of_players(*o) && n.text == "spawned",
            ExprKind::Call(f, args) => args.is_empty() && member(*f, "life"),
            _ => false,
        }
    });
    let parts = (0..tree.exprs.len()).any(|i| {
        let e = i as crate::syntax::tree::ExprId;
        member(e, "entered")
            || matches!(&tree.expr(e).kind, ExprKind::Call(f, _) if member(*f, "players"))
    });
    for (file, given) in [
        (crate::framework::PRELUDE, names),
        (crate::framework::PLAYERS, players),
        (crate::framework::LIVES, lives),
        (crate::framework::PARTS, parts),
    ] {
        if !given {
            continue;
        }
        let path: Vec<String> = file
            .trim_end_matches(".rivet")
            .split('/')
            .map(String::from)
            .collect();
        let at = crate::source::Span { start: 0, end: 0 };
        out.push(Use {
            file: file.to_string(),
            path,
            span: at,
            first: at,
        });
    }
    Ok(out)
}

/// The files of the game a folder is, or is a place of.
fn files_of(
    game: &Game,
    dir: &Path,
    installed: &crate::packages::Installed,
) -> Result<Files, LoadError> {
    let root = &game.root;
    // Each file by its name in the place, which `use` reads, and its path
    // in the game's folder, which `given` and errors name: a place sees the
    // game's shared files as if they were in its own folder.
    let mut files = Files::default();
    match &game.place {
        None => {
            let mut own = Vec::new();
            rivet_files(root, root, &[], &mut own).map_err(LoadError::Io)?;
            files.add(own, "");
        }
        Some(place) => {
            let mut own = Vec::new();
            rivet_files(dir, dir, &[], &mut own).map_err(LoadError::Io)?;
            files.add(own, &format!("{place}/"));
            let mut shared = Vec::new();
            let skip: Vec<PathBuf> = game.places.iter().map(|p| root.join(p)).collect();
            rivet_files(root, root, &skip, &mut shared).map_err(LoadError::Io)?;
            for name in &shared {
                if files.real.contains_key(name) {
                    return Err(LoadError::Io(format!(
                        "{name} is in {place}/ and among the game's shared files: rename one, since `use` can't tell them apart"
                    )));
                }
            }
            files.add(shared, "");
        }
    }
    for folder in installed.rivet_folders() {
        let at = root.join(crate::packages::FOLDER).join(folder);
        let mut own = Vec::new();
        rivet_files(root, &at, &[], &mut own).map_err(LoadError::Io)?;
        files.add(own, "");
    }
    Ok(files)
}

/// The text of each file of a game, by its path in the game's folder, as it
/// is written: whether it parses or not.
pub fn texts(dir: &Path) -> Result<Vec<(String, String)>, String> {
    let game = game_of(dir)?;
    let installed = crate::packages::installed(&game.root).unwrap_or_default();
    let files = files_of(&game, dir, &installed).map_err(|e| e.render())?;
    let read = |real: &String| {
        let path = game.root.join(real);
        let text =
            std::fs::read_to_string(&path).map_err(|e| format!("{}: {e}", path.display()))?;
        Ok((real.clone(), text))
    };
    files.real.values().map(read).collect()
}

/// `load_with`, asking `uses` for each file's `use`s: the editor keeps
/// them, so a file not changed is not read again.
pub fn load_using(
    dir: &Path,
    given: &std::collections::HashMap<String, String>,
    uses: &mut Uses,
) -> Result<SourceFile, LoadError> {
    let game = game_of(dir).map_err(LoadError::Io)?;
    let root = &game.root;
    crate::version::check(root).map_err(LoadError::Io)?;
    let installed = crate::packages::installed(root).map_err(LoadError::Io)?;
    let scopes = installed.scopes();
    let mut files = files_of(&game, dir, &installed)?;
    for path in given.keys() {
        if let Some(name) = game.name_of(path)
            && !files.real.contains_key(&name)
        {
            files.real.insert(name, path.clone());
        }
    }
    let mut all: Vec<String> = files.real.keys().cloned().collect();
    all.sort();
    if !all.iter().any(|n| n == "main.rivet") {
        return Err(LoadError::Io(format!("{}: no main.rivet", dir.display())));
    }
    let mut texts: std::collections::HashMap<String, String> = std::collections::HashMap::new();
    for name in &all {
        let real = &files.real[name];
        let text = match given.get(real) {
            Some(t) => t.clone(),
            None => {
                let path = root.join(real);
                std::fs::read_to_string(&path)
                    .map_err(|e| LoadError::Io(format!("{}: {e}", path.display())))?
            }
        };
        texts.insert(name.clone(), text);
    }
    uses.read(&texts);
    crate::framework::add(&all, &mut texts).map_err(LoadError::Io)?;
    let kits = crate::assets::found::kits(dir, root, &installed).map_err(LoadError::Io)?;
    if let Some(text) = texts.get_mut("rivet/credits.rivet") {
        *text = crate::assets::found::credits_in(text, dir, root, &kits).map_err(LoadError::Io)?;
    }
    let no_lines = std::collections::HashMap::new();
    let names = Aliases {
        scopes: &scopes,
        lines: &no_lines,
    };
    let mut file = in_order(&all, texts, uses, &names).map_err(|e| match e {
        LoadError::At { file, text, diag } => LoadError::At {
            file: files.real.get(&file).cloned().unwrap_or(file),
            text,
            diag,
        },
        e => e,
    })?;
    // Named by their paths in the game's folder from here on, so errors and
    // line maps say where each file is.
    for part in file.parts.iter_mut() {
        if let Some(real) = files.real.get(&part.name) {
            part.name = real.clone();
        }
    }
    if let Some(last) = file.parts.last() {
        file.name = last.name.clone();
    }
    file.packages = luau_packages(&installed).map_err(LoadError::Io)?;
    if is_plugin(dir).map_err(LoadError::Io)? {
        let mut p = file.packages.as_deref().cloned().unwrap_or_default();
        p.plugin = true;
        file.packages = Some(std::sync::Arc::new(p));
    }
    let has_packages = scopes.values().any(|s| !s.is_empty());
    if has_packages {
        let shared: std::collections::HashMap<String, std::sync::Arc<_>> = scopes
            .iter()
            .map(|(k, v)| (k.clone(), std::sync::Arc::new(v.clone())))
            .collect();
        for part in file.parts.iter_mut() {
            let owner = crate::source::package_of(&part.name).unwrap_or("");
            if let Some(s) = shared.get(owner) {
                part.scope = s.clone();
            }
        }
    }
    file.scopes = scopes;
    // The ids of the game's developer products, where `rivet products` made them.
    if let Some(made) = crate::products::read(dir).map_err(LoadError::Io)? {
        file.products = made.ids.into_iter().collect();
    }
    let written = file
        .parts
        .iter()
        .enumerate()
        .map(|(i, p)| (p.name.as_str(), file.text_of(i)));
    let found = crate::assets::found::find(dir, root, kits, written).map_err(LoadError::Io)?;
    file.assets = crate::assets::ids(&found.locked);
    file.found = Some(std::sync::Arc::new(found));
    file.saves = crate::saves::read(dir).map_err(LoadError::Io)?;
    file.dir = Some(dir.to_path_buf());
    Ok(file)
}

/// A game's files given as text, by their path in the game, as one source
/// in the order they run: the playground's games, which have no folder.
/// There are no packages.
pub fn load_files(files: Vec<(String, String)>) -> Result<SourceFile, LoadError> {
    let mut all: Vec<String> = files.iter().map(|(n, _)| n.clone()).collect();
    all.sort();
    if !all.iter().any(|n| n == "main.rivet") {
        return Err(LoadError::Io("no main.rivet".into()));
    }
    let none = std::collections::HashMap::new();
    let no_lines = std::collections::HashMap::new();
    let names = Aliases {
        scopes: &none,
        lines: &no_lines,
    };
    let mut texts = files.into_iter().collect();
    crate::framework::add(&all, &mut texts).map_err(LoadError::Io)?;
    in_order(&all, texts, &mut Uses::default(), &names)
}

/// Depth first, main.rivet last: a file goes in once every file it uses is
/// in, or is already being read (a circle of `use`s, which `check` then
/// orders by what runs at the start).
fn in_order(
    all: &[String],
    mut texts: std::collections::HashMap<String, String>,
    uses: &mut Uses,
    names: &Aliases,
) -> Result<SourceFile, LoadError> {
    let mut order: Vec<String> = Vec::new();
    let mut open: Vec<String> = Vec::new();
    let lines = lines_files(&texts);
    let names = &Aliases {
        scopes: names.scopes,
        lines: &lines,
    };
    for name in all.iter().filter(|n| *n != "main.rivet") {
        visit(name, &texts, &mut order, &mut open, uses, names)?;
    }
    visit("main.rivet", &texts, &mut order, &mut open, uses, names)?;
    // The files a game reads without `use` run first, so the framework hears
    // joins before any of the game's own lines do.
    let given = |n: &String| crate::framework::GIVEN.iter().position(|g| g == n);
    order.sort_by_key(|n| given(n).unwrap_or(usize::MAX));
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

/// What the names of packages stand for, in the game's files and in each
/// Rivet package's: a `use` may start with one.
struct Aliases<'a> {
    scopes: &'a std::collections::HashMap<
        String,
        std::collections::HashMap<String, crate::packages::Named>,
    >,
    /// The files that hold blocks of each of the game's lines, `text Say in
    /// Spanish`: a file that uses one runs after them all.
    lines: &'a std::collections::HashMap<String, Vec<String>>,
}

/// Each name of a game's lines with the files that hold a block of them,
/// read from the lines that start `text Say in` or `pub text Say in`.
fn lines_files(
    texts: &std::collections::HashMap<String, String>,
) -> std::collections::HashMap<String, Vec<String>> {
    let mut out: std::collections::HashMap<String, Vec<String>> = Default::default();
    let mut files: Vec<&String> = texts.keys().collect();
    files.sort();
    for file in files {
        for line in texts[file].lines() {
            let rest = line.strip_prefix("pub ").unwrap_or(line);
            let Some(rest) = rest.strip_prefix("text ") else {
                continue;
            };
            let name: String = rest
                .chars()
                .take_while(|c| c.is_alphanumeric() || *c == '_')
                .collect();
            if !name.is_empty() && rest[name.len()..].starts_with(" in ") {
                let at = out.entry(name).or_default();
                if !at.contains(file) {
                    at.push(file.clone());
                }
            }
        }
    }
    out
}

impl Aliases<'_> {
    /// The file a `use` in file `from` reads, by its path in the game; none
    /// for a Luau package, which has no Rivet file.
    fn file(&self, from: &str, used: &Use) -> Option<String> {
        use crate::packages::Named;
        let path = &used.path;
        if path[0] == crate::framework::NAME {
            return Some(crate::framework::file(path));
        }
        let owner = crate::source::package_of(from);
        match self
            .scopes
            .get(owner.unwrap_or(""))
            .and_then(|s| s.get(&path[0]))
        {
            Some(Named::Luau(_)) => return None,
            Some(Named::Rivet(folder)) => {
                let rest = if path.len() == 1 {
                    "lib".to_string()
                } else {
                    path[1..].join("/")
                };
                return Some(format!("{}/{folder}/{rest}.rivet", crate::packages::FOLDER));
            }
            None => {}
        }
        if let Some(p) = owner {
            return Some(format!(
                "{}/{p}/{}.rivet",
                crate::packages::FOLDER,
                path.join("/")
            ));
        }
        Some(used.file.clone())
    }
}

/// Each Luau package the game names, read for the checker, once per
/// version and name.
pub fn luau_packages(
    installed: &crate::packages::Installed,
) -> Result<Option<std::sync::Arc<crate::roblox::Packages>>, String> {
    use std::collections::HashMap;
    use std::sync::{Arc, Mutex, OnceLock};
    static READ: OnceLock<Mutex<HashMap<String, Arc<crate::packages::luau::Read>>>> =
        OnceLock::new();
    let roots = installed.libraries();
    if roots.is_empty() {
        return Ok(None);
    }
    let mut luau = Vec::new();
    let mut key = String::new();
    for (alias, l, _) in roots {
        let dir = installed.luau_dir(l);
        let k = format!("{}={}", alias, dir.display());
        key.push_str(&k);
        key.push('\n');
        let cache = READ.get_or_init(|| Mutex::new(HashMap::new()));
        let found = cache.lock().unwrap().get(&k).cloned();
        let read = match found {
            Some(r) => r,
            None => {
                let r = Arc::new(
                    crate::packages::luau::read_package(&dir, &alias)
                        .map_err(|e| format!("{}: {e}", l.id()))?,
                );
                cache.lock().unwrap().insert(k, r.clone());
                r
            }
        };
        luau.push((*read).clone());
    }
    let layout = crate::packages::layout(installed)?;
    Ok(Some(Arc::new(crate::roblox::Packages {
        luau,
        key,
        layout,
        plugin: false,
    })))
}

/// Whether a folder is a Studio plugin rather than a game: its `rivet.toml`
/// has a `[plugin]` table.
///
/// ```toml
/// [plugin]
/// ```
pub fn is_plugin(dir: &Path) -> Result<bool, String> {
    use crate::packages::toml;
    let path = dir.join(crate::packages::MANIFEST);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(false);
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let mut plugin = false;
    for t in toml::parse(&text).map_err(at)? {
        if t.name != "plugin" {
            continue;
        }
        plugin = true;
        if let Some((key, _, line)) = t.entries.first() {
            return Err(at(format!(
                "line {line}: `{key}` is not a setting `[plugin]` has; it has none"
            )));
        }
    }
    Ok(plugin)
}

/// Every `.rivet` file under `at`, by its path from `root` with `/`, leaving
/// out the build folder and the folders in `skip`.
fn rivet_files(
    root: &Path,
    at: &Path,
    skip: &[PathBuf],
    out: &mut Vec<String>,
) -> Result<(), String> {
    for entry in std::fs::read_dir(at).map_err(|e| format!("{}: {e}", at.display()))? {
        let path = entry.map_err(|e| e.to_string())?.path();
        if path.is_dir() {
            // The build folder is Rivet's; `packages` holds what `rivet add`
            // put in, which `load` reads package by package.
            if path.file_name().is_some_and(|n| n != "build")
                && path != root.join(crate::packages::FOLDER)
                && !skip.contains(&path)
            {
                rivet_files(root, &path, skip, out)?;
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
    uses: &mut Uses,
    names: &Aliases,
) -> Result<(), LoadError> {
    if order.iter().any(|n| n == name) || open.iter().any(|n| n == name) {
        return Ok(());
    }
    open.push(name.to_string());
    let text = &texts[name];
    let at = |diag| LoadError::At {
        file: name.to_string(),
        text: text.clone(),
        diag: Box::new(diag),
    };
    for used in uses.of(text).map_err(at)? {
        let Some(file) = names.file(name, &used) else {
            continue;
        };
        if !texts.contains_key(&file) {
            let msg = match crate::source::package_of(&file) {
                _ if crate::framework::owns(&file) => crate::framework::missing(&file),
                Some(p) if names.scopes.contains_key(p) => {
                    format!("no file `{file}` in the package `{p}`")
                }
                _ => {
                    let owner = crate::source::package_of(name).unwrap_or("");
                    let mut others: Vec<&String> = names
                        .scopes
                        .iter()
                        .filter(|(o, s)| {
                            *o != owner && !o.is_empty() && s.contains_key(&used.path[0])
                        })
                        .map(|(o, _)| o)
                        .collect();
                    others.sort();
                    match others.first() {
                        Some(o) => format!(
                            "`{}` is a package of `{o}`, not of {}; `rivet add` it to use it here",
                            used.path[0],
                            if owner.is_empty() {
                                "this game".to_string()
                            } else {
                                format!("`{owner}`")
                            }
                        ),
                        None => format!("no file `{file}` in this project"),
                    }
                }
            };
            let d = crate::diag::Diagnostic::new(used.span, msg);
            let d = crate::check::always_there(d, &used.path.join("."), used.span);
            let near = (texts.keys().map(String::as_str)).filter(|f| *f != "main.rivet");
            let near = crate::check::nearest_name(&file, near)
                .filter(|_| d.help.is_none())
                .and_then(|f| Some(f.strip_suffix(".rivet")?.replace('/', ".")));
            return Err(at(match near {
                Some(near) => d.did_you_mean(near),
                None => d,
            }));
        }
        let used = Use { file, ..used };
        if used.file == "main.rivet" {
            return Err(at(crate::diag::Diagnostic::new(
                used.first,
                "main.rivet runs last, after every file, so no file can use it",
            )
            .help(
                "move what this file needs from main.rivet into a file of its own",
            )));
        }
        visit(&used.file, texts, order, open, uses, names)?;
        // A file that uses a game's lines runs after each language's block.
        for files in names.lines.values() {
            if files.contains(&used.file) {
                for other in files.iter().filter(|f| *f != name) {
                    visit(other, texts, order, open, uses, names)?;
                }
            }
        }
    }
    open.pop();
    order.push(name.to_string());
    Ok(())
}

/// What a build puts in the place beside Rivet's scripts: the Luau modules in
/// the game's `place/`, and what it keeps of its place.
pub type PlaceParts = (Option<crate::packages::tree::Item>, Vec<Kept>);

pub fn place_parts(dir: &Path) -> Result<PlaceParts, String> {
    Ok((crate::packages::tree::place(dir)?, kept(dir)?))
}

/// Compiles a project into its build folder. On a mistake, the errors as the
/// `rivet` command prints them, and the build folder as it was.
pub fn build(dir: &Path, level: Level) -> Result<Built, String> {
    build_for(dir, level, For::Players)
}

/// Who a build is for.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum For {
    Players,
    /// `rivet dev`'s, which goes to Studio alone: each `@file` not in
    /// `assets.lock` is its copy in Studio's content folder, which
    /// `Built::in_studio` lists for `rivet dev` to make.
    Studio,
    /// Whoever tries the game in Studio, with a slider for each named number
    /// (`tune::sliders`).
    Trying,
}

pub fn build_for(dir: &Path, level: Level, who: For) -> Result<Built, String> {
    let studio = who == For::Studio;
    let dir = dir
        .canonicalize()
        .map_err(|e| format!("{}: {e}", dir.display()))?;
    let game = game_of(&dir)?;
    let name = game.name();
    crate::packages::install(&game.root, &mut |line| eprintln!("{line}"))?;
    let mut file = load(&dir)?;
    let mut in_studio = Vec::new();
    if studio {
        let folder = studio_folder(&name);
        // A game that doesn't check gives its errors below, from the build.
        let wanted = if file.text.contains("@file") {
            crate::assets::wanted(&file).unwrap_or_default()
        } else {
            Vec::new()
        };
        // A sound or an image is played from there as it is now, whatever
        // was uploaded of it. Studio plays neither of the others from a file.
        for w in wanted {
            let changed = file.found.as_ref().is_some_and(|f| assets::changed(f, &w));
            let plays = matches!(w.kind, assets::Kind::Sound | assets::Kind::Image);
            if plays && (changed || !file.assets.contains_key(&w.key)) {
                file.assets.remove(&w.key);
                let to = format!("{folder}/{}", assets::in_content(&w.key));
                in_studio.push((dir.join(&w.key), to));
            }
        }
        file.in_studio = Some(folder);
    }
    file.sliders = who == For::Trying;
    let sides =
        crate::compile_sides(&file, level).map_err(|d| crate::diag::render_all(&d, &file))?;
    let (place, mut kept) = place_parts(&dir)?;
    let mut warnings = crate::diag::render_all(&sides.warnings, &file);
    let over = file
        .found
        .as_ref()
        .and_then(|f| assets::over_view(f, &kept, &sides.models));
    let stops = sides.warnings.iter().filter(|d| {
        use crate::lints::Lint;
        matches!(
            d.lint,
            Some(Lint::NoCredit | Lint::ChangedSince | Lint::Refused | Lint::OverLimit)
        )
    });
    let mut why: String = stops
        .map(|d| {
            let error = crate::diag::Diagnostic::new(d.span, d.message.clone());
            error.help(d.help.clone().unwrap_or_default()).render(&file)
        })
        .collect();
    why.push_str(over.as_deref().unwrap_or(""));
    // In Studio a game is still being made; what players get is whole.
    if !studio && !why.is_empty() {
        return Err(format!(
            "{why}nothing is built while players would get this"
        ));
    }
    warnings.push_str(over.as_deref().unwrap_or(""));
    kept.extend(sides.models);
    // Where its saves are, so a later build that loses one says so.
    crate::saves::write(&dir, &sides.saves)?;
    let luau = sides.server;

    let scripts = vec![
        Script {
            name: "main".into(),
            kind: ScriptKind::Module,
            source: luau.text.clone(),
        },
        Script {
            name: "start".into(),
            kind: ScriptKind::Server,
            source: START_SCRIPT.into(),
        },
    ];
    let mut files: Vec<(String, String)> = vec![
        ("luau/main.luau".into(), luau.text.clone()),
        ("luau/main.luau.map".into(), luau.map.to_json()),
    ];
    // Beside `main`, a typed module for each file Luau code can require.
    let mut scripts = scripts;
    for (path, text) in &luau.modules {
        if RIVET_SCRIPTS.contains(&path.as_str()) {
            continue;
        }
        files.push((format!("luau/{path}.luau"), text.clone()));
        scripts.push(Script {
            name: path.clone(),
            kind: ScriptKind::Module,
            source: text.clone(),
        });
    }
    let mut client_scripts = Vec::new();
    if let Some(client) = &sides.client {
        files.push(("luau/client.luau".into(), client.text.clone()));
        files.push(("luau/client.luau.map".into(), client.map.to_json()));
        client_scripts = vec![
            Script {
                name: "client".into(),
                kind: ScriptKind::Module,
                source: client.text.clone(),
            },
            Script {
                name: "start".into(),
                kind: ScriptKind::Local,
                source: CLIENT_START_SCRIPT.into(),
            },
        ];
        for (path, text) in &client.modules {
            if !RIVET_SCRIPTS.contains(&path.as_str()) {
                client_scripts.push(Script {
                    name: path.clone(),
                    kind: ScriptKind::Module,
                    source: text.clone(),
                });
            }
        }
    }
    if who == For::Trying {
        let (server, client) =
            crate::tune::sliders::scripts(&dir, &name, &file, &sides.numbers, &sides.code)?;
        scripts.extend(server);
        client_scripts.extend(client);
    }
    let layout = file
        .packages
        .as_ref()
        .map(|p| p.layout.clone())
        .unwrap_or_default();
    let client_packages = if sides.client.is_none() {
        None
    } else {
        layout.client.clone()
    };
    let build = dir.join("build");
    let changed = write_folder(&build, &files)?;
    let layout = Layout {
        name,
        scripts,
        client_scripts,
        packages: layout.server,
        client_packages,
        luau: place,
        kept,
    };
    Ok(Built {
        build,
        layout,
        changed,
        warnings,
        in_studio,
        numbers: sides.numbers,
        code: sides.code,
        file,
    })
}

/// The folder under Studio's content folder that holds a game's files
/// before they are uploaded: `rivet/<game>`, its name in lower case with
/// anything but letters, digits, `-`, `_` and `/` as `-`.
pub fn studio_folder(game: &str) -> String {
    let name: String = game
        .to_lowercase()
        .chars()
        .map(|c| {
            if c.is_ascii_alphanumeric() || matches!(c, '-' | '_' | '/') {
                c
            } else {
                '-'
            }
        })
        .collect();
    format!("rivet/{name}")
}

/// The folder in `build/` where `rivet publish` keeps each uploaded
/// version's line maps; a build leaves it alone.
pub const PUBLISHED: &str = "published";

/// What `rivet place` makes at the top of the build folder, which a build
/// leaves where it is: the owner may have it open in Studio.
pub const PLACE_FILES: [&str; 4] = [
    "place.rbxl",
    "place.rbx",
    "rivet.rbxm",
    crate::plugin::MODEL,
];

/// Whether what lies at the top of the build folder isn't a build's: a place,
/// Studio's lock on one it has open, `place.rbxl.lock`, which nobody else can
/// remove, and the set of numbers `rivet dev` keeps for comparing.
fn stays(name: &str) -> bool {
    PLACE_FILES.contains(&name) || name.ends_with(".lock") || name == crate::tune::COMPARE
}

/// Makes `folder` hold exactly `files`: each written only when its text
/// changed, and anything else in the folder removed but what `stays`. Gives the paths that
/// changed, written or removed.
fn write_folder(folder: &Path, files: &[(String, String)]) -> Result<Vec<String>, String> {
    let io = |p: &Path, e: std::io::Error| format!("{}: {e}", p.display());
    let mut changed = Vec::new();
    for (rel, text) in files {
        let path = folder.join(rel);
        if std::fs::read(&path).is_ok_and(|old| old == text.as_bytes()) {
            continue;
        }
        std::fs::create_dir_all(path.parent().unwrap()).map_err(|e| io(&path, e))?;
        std::fs::write(&path, text).map_err(|e| io(&path, e))?;
        changed.push(rel.clone());
    }
    // Anything else goes, so nothing stale survives.
    fn sweep(
        root: &Path,
        at: &Path,
        keep: &std::collections::HashSet<PathBuf>,
        changed: &mut Vec<String>,
    ) -> std::io::Result<bool> {
        let mut empty = true;
        for entry in std::fs::read_dir(at)? {
            let path = entry?.path();
            if path.is_dir() && path == root.join(PUBLISHED) {
                // What `rivet publish` keeps of each version it uploaded.
                empty = false;
            } else if path.is_dir() {
                if sweep(root, &path, keep, changed)? {
                    std::fs::remove_dir(&path)?;
                } else {
                    empty = false;
                }
            } else if keep.contains(&path)
                || (at == root
                    && path
                        .file_name()
                        .is_some_and(|n| stays(&n.to_string_lossy())))
            {
                empty = false;
            } else {
                std::fs::remove_file(&path)?;
                let rel = path.strip_prefix(root).unwrap_or(&path);
                changed.push(rel.to_string_lossy().replace('\\', "/"));
            }
        }
        Ok(empty)
    }
    let keep = files.iter().map(|(rel, _)| folder.join(rel)).collect();
    sweep(folder, folder, &keep, &mut changed).map_err(|e| io(folder, e))?;
    Ok(changed)
}

/// The files `rivet place` makes from one build folder.
pub struct Outputs {
    pub place: PathBuf,
    pub model: PathBuf,
    /// The program's warnings, as [`Built`] has them.
    pub warnings: String,
}

/// The scripts Rivet's own folders hold, whose names a file's typed module
/// can't take: `main` and `start` on the server, `client` and `start` on a
/// client, and `Packages`. A file of one of these names has none.
pub const RIVET_SCRIPTS: [&str; 4] = ["main", "start", "client", "Packages"];

/// A Rivet folder of scripts, and its `Packages`, as instances. A script
/// named by a path, `shared/money`, goes in a Folder for each folder.
pub fn folder(
    dom: &mut Dom,
    scripts: &[Script],
    packages: Option<&crate::packages::tree::Item>,
    parent: Option<usize>,
) -> usize {
    let f = dom.add(Instance::new("Folder", "Rivet"), parent);
    for s in scripts {
        let mut at = f;
        let mut parts: Vec<&str> = s.name.split('/').collect();
        let name = parts.pop().unwrap_or(&s.name);
        for p in parts {
            at = match dom.child(Some(at), p) {
                Some(c) => c,
                None => dom.add(Instance::new("Folder", p), Some(at)),
            };
        }
        let mut inst = Instance::new(s.kind.class(), name);
        if s.kind == ScriptKind::Server {
            // Enum.RunContext.Legacy.
            inst.set("RunContext", Value::Enum(0));
        }
        inst.set("Source", Value::String(s.source.as_bytes().to_vec()));
        dom.add(inst, Some(at));
    }
    if let Some(p) = packages {
        item(dom, p, f);
    }
    f
}

/// The attribute that names the game whose folder this is, on the server's
/// `Rivet` folder in every place and model Rivet writes. Rivet's Studio plugin
/// syncs a place by itself only when it names the game `rivet dev` runs.
pub const GAME_ATTRIBUTE: &str = "RivetGame";

/// Marks a Rivet folder as the game's: its `RivetGame` attribute.
pub fn mark(dom: &mut Dom, folder: usize, game: &str) {
    dom.instances[folder].set(
        "AttributesSerialize",
        Value::String(attributes(&[(GAME_ATTRIBUTE, game)])),
    );
}

/// String attributes as a place file holds them: a u32 count, then each
/// name and value as a u32 length and its bytes, the value after its type,
/// 0x02 for a string (rbx-dom's "Attributes" in its binary format notes;
/// checked on Roblox by `tests/roblox/sync.py`).
pub fn attributes(list: &[(&str, &str)]) -> Vec<u8> {
    let mut out = (list.len() as u32).to_le_bytes().to_vec();
    for (name, value) in list {
        out.extend((name.len() as u32).to_le_bytes());
        out.extend(name.as_bytes());
        out.push(0x02);
        out.extend((value.len() as u32).to_le_bytes());
        out.extend(value.as_bytes());
    }
    out
}

/// A game's `Packages` folder alone, as a model file whose one instance is a
/// Folder holding it: what a test on Roblox is sent.
pub fn packages_model(packages: &crate::packages::tree::Item) -> Result<Vec<u8>, String> {
    input_model(Some(packages), &[])
}

/// What a test's task on Roblox is sent as its binary input: the game's
/// `Packages`, and a `Kept` Folder holding, for each instance the game keeps
/// of its place, a Folder named by its path (`Workspace/Map`) with the
/// instance in it, as the stand-in makes it (`standin::kept_luau`). A
/// service's own settings aren't in it: the task sets them
/// (`tests::service_settings`).
pub fn input_model(
    packages: Option<&crate::packages::tree::Item>,
    kept: &[Kept],
) -> Result<Vec<u8>, String> {
    let mut dom = Dom::default();
    let f = dom.add(Instance::new("Folder", "Rivet"), None);
    if let Some(packages) = packages {
        item(&mut dom, packages, f);
    }
    if !kept.is_empty() {
        let all = dom.add(Instance::new("Folder", "Kept"), Some(f));
        for k in kept {
            let holder = dom.add(Instance::new("Folder", &k.key()), Some(all));
            let root = k.dom.roots[0];
            if k.path.len() > 1 {
                dom.graft(&k.dom, root, Some(holder));
                continue;
            }
            // No task can make a service: a Folder brings what it holds.
            let service = dom.add(Instance::new("Folder", &k.path[0]), Some(holder));
            for &c in &k.dom.instances[root].children {
                dom.graft(&k.dom, c, Some(service));
            }
        }
    }
    dom.write()
}

/// A package's instance and everything in it.
pub fn item(dom: &mut Dom, it: &crate::packages::tree::Item, parent: usize) -> usize {
    use crate::packages::tree::Kind;
    if let (Kind::Model, Some(model)) = (it.kind, &it.model) {
        // The model's one instance, named for its file, as Rojo names it.
        let at = dom.graft(&model.0, model.0.roots[0], Some(parent));
        dom.instances[at].set("Name", Value::String(it.name.as_bytes().to_vec()));
        return at;
    }
    let mut inst = Instance::new(it.kind.class(), &it.name);
    match it.kind {
        Kind::Folder | Kind::Model => {}
        Kind::Text => {
            inst.set("Value", Value::String(it.source.as_bytes().to_vec()));
        }
        Kind::Script => {
            inst.set("RunContext", Value::Enum(0));
            inst.set("Source", Value::String(it.source.as_bytes().to_vec()));
        }
        Kind::Module | Kind::Local => {
            inst.set("Source", Value::String(it.source.as_bytes().to_vec()));
        }
    }
    let at = dom.add(inst, Some(parent));
    for c in &it.children {
        item(dom, c, at);
    }
    at
}

/// A place with nothing but a baseplate, for a game with no template.
pub fn baseplate() -> Dom {
    let mut dom = Dom::default();
    let workspace = dom.service("Workspace");
    dom.instances[workspace].set("NeedsPivotMigration", Value::Bool(false));
    // As in each place that Studio makes: a file that doesn't say it gets
    // signals that run at once, which Rivet promises nobody (docs/language.md,
    // "Lifetimes"; read on a real server, 2026-12-29).
    dom.instances[workspace].set("SignalBehavior2", Value::Enum(2));
    let mut part = Instance::new("Part", "Baseplate");
    part.set("Anchored", Value::Bool(true));
    part.set("Locked", Value::Bool(true));
    // A place file puts a part where its CFrame says: Position does not
    // load (BasePart.Position, CanLoad false in Studio 0.750's API dump).
    // Size is saved as `size`. The top is at y = 0.
    part.set("size", Value::Vector3([2048., 16., 2048.]));
    part.set(
        "CFrame",
        Value::CFrame {
            rot: [1., 0., 0., 0., 1., 0., 0., 0., 1.],
            id: 2,
            pos: [0., -8., 0.],
        },
    );
    dom.add(part, Some(workspace));
    // What else a file doesn't say comes from Roblox's oldest defaults too: a
    // chat that no longer runs, a jump by its old measure, dead bodies that
    // fall apart. These are what a new place of Studio's has (the first
    // version of one, read on a server of Roblox 0.751, 2026-12-30). Streaming
    // stays off: it changes how a game must be written.
    for (service, settings) in [
        ("Workspace", vec![("StreamOutBehavior", Value::Enum(2))]),
        ("Players", vec![("RespawnTime", Value::Float32(3.))]),
        (
            "StarterPlayer",
            vec![
                ("CameraMaxZoomDistance", Value::Float32(128.)),
                ("CharacterBreakJointsOnDeath", Value::Bool(false)),
                ("CharacterUseJumpPower", Value::Bool(false)),
            ],
        ),
        ("StarterGui", vec![("ScreenOrientation", Value::Enum(4))]),
        (
            "SoundService",
            vec![
                ("DefaultListenerLocation", Value::Enum(3)),
                ("RespectFilteringEnabled", Value::Bool(true)),
            ],
        ),
        ("Chat", vec![("BubbleChatEnabled", Value::Bool(true))]),
        (
            "MaterialService",
            vec![("Use2022MaterialsXml", Value::Bool(true))],
        ),
        ("TextChatService", vec![("ChatVersion", Value::Enum(1))]),
        ("VoiceChatService", vec![("UseAudioApi", Value::Enum(2))]),
    ] {
        let at = dom.service(service);
        for (name, value) in settings {
            dom.instances[at].set(name, value);
        }
    }
    let mut terrain = Instance::new("Terrain", "Terrain");
    terrain.set("Decoration", Value::Bool(true));
    terrain.set(
        "WaterColor",
        Value::Color3([12. / 255., 84. / 255., 92. / 255.]),
    );
    // Six bytes of nothing, then a colour for each kind of ground: grass,
    // slate, concrete, brick, sand, wood planks, rock, glacier, snow,
    // sandstone, mud, basalt, ground, cracked lava, asphalt, cobblestone, ice,
    // leafy grass, salt, limestone and pavement.
    let mut colors = vec![0; 6];
    for color in [
        0x6f7e3eu32,
        0x585956,
        0x989898,
        0x8a6149,
        0xcfcba7,
        0xac946c,
        0x636466,
        0xdde4e5,
        0xebfdff,
        0x947c5f,
        0x797062,
        0x4b4a4a,
        0x8c8268,
        0xff1843,
        0x505454,
        0x868676,
        0xccd2df,
        0x6a8640,
        0xfffffe,
        0xfff3c0,
        0x8f9087,
    ] {
        colors.extend_from_slice(&color.to_be_bytes()[1..]);
    }
    terrain.set("MaterialColors", Value::String(colors));
    dom.add(terrain, Some(workspace));
    // Without a Sky Roblox draws no Atmosphere, and says nothing (seen in
    // Studio 0.752, 2026-12-24).
    let lighting = dom.service("Lighting");
    // Roblox takes what a file doesn't say about its light from its oldest
    // defaults: a sun of 1, nothing from the sky, no shadow under a car
    // (Studio, 2026-12-24). These are the owner's template's, so a game
    // looks the same built into it or not.
    let grey = Value::Color3([70. / 255.; 3]);
    let fog = Value::Color3([192. / 255.; 3]);
    for (name, value) in [
        ("FogColor", fog),
        ("GeographicLatitude", Value::Float32(0.)),
        ("LightingStyle", Value::Enum(0)),
        ("PrioritizeLightingQuality", Value::Bool(true)),
        ("Technology", Value::Enum(3)),
        ("Brightness", Value::Float32(4.)),
        ("Ambient", grey.clone()),
        ("OutdoorAmbient", grey),
        ("EnvironmentDiffuseScale", Value::Float32(1.)),
        ("EnvironmentSpecularScale", Value::Float32(1.)),
        ("ShadowSoftness", Value::Float32(0.2)),
        ("GlobalShadows", Value::Bool(true)),
        ("TimeOfDay", Value::String(b"14:30:00".to_vec())),
    ] {
        dom.instances[lighting].set(name, value);
    }
    dom.add(Instance::new("Sky", "Sky"), Some(lighting));
    let mut air = Instance::new("Atmosphere", "Atmosphere");
    air.set("Density", Value::Float32(0.3));
    air.set("Offset", Value::Float32(0.25));
    air.set("Color", Value::Color3([199. / 255.; 3]));
    air.set(
        "Decay",
        Value::Color3([106. / 255., 112. / 255., 125. / 255.]),
    );
    dom.add(air, Some(lighting));
    let mut bloom = Instance::new("BloomEffect", "Bloom");
    bloom.set("Intensity", Value::Float32(1.));
    bloom.set("Size", Value::Float32(24.));
    bloom.set("Threshold", Value::Float32(2.));
    dom.add(bloom, Some(lighting));
    let mut rays = Instance::new("SunRaysEffect", "SunRays");
    rays.set("Intensity", Value::Float32(0.01));
    rays.set("Spread", Value::Float32(0.1));
    dom.add(rays, Some(lighting));
    dom
}

/// A game asks for Roblox's Server Authority in its `rivet.toml`:
///
/// ```toml
/// [place]
/// authority = "server"
/// ```
///
/// The server then runs every character and a client only predicts its own,
/// so a client that moves faster or further than the server lets it is put
/// back. It changes how a game must be written (streaming, prediction and
/// rollback, deferred signals), so it is the game's choice, off unless asked
/// (decisions.md). `"automatic"`, or no `[place]`, leaves the template's
/// setting as it is.
pub fn place_settings(dir: &Path) -> Result<bool, String> {
    use crate::packages::toml;
    let path = place_manifest(dir);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(false);
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let mut server = false;
    for t in toml::parse(&text).map_err(at)? {
        if t.name != "place" {
            continue;
        }
        for (key, v, line) in &t.entries {
            match (key.as_str(), v) {
                ("authority", toml::Val::Str(s)) if s == "server" => server = true,
                ("authority", toml::Val::Str(s)) if s == "automatic" => server = false,
                // `own_luau` reads it.
                ("luau", toml::Val::Bool(_)) => {}
                ("luau", _) => {
                    return Err(at(format!("line {line}: `luau` is true or false")));
                }
                ("authority", _) => {
                    return Err(at(format!(
                        "line {line}: `authority` is \"server\" or \"automatic\""
                    )));
                }
                _ => {
                    return Err(at(format!(
                        "line {line}: `{key}` is not a setting `[place]` has; it has `authority` and `luau`"
                    )));
                }
            }
        }
    }
    Ok(server)
}

/// The `rivet.toml` whose `[place]` a place goes by: its own, or else the
/// game's.
fn place_manifest(dir: &Path) -> PathBuf {
    let own = dir.join(crate::packages::MANIFEST);
    match game_of(dir) {
        Ok(game) if !own.is_file() => game.root.join(crate::packages::MANIFEST),
        _ => own,
    }
}

/// Whether Luau code besides Rivet's may require this game's files: a script
/// among what `place/` keeps, or, for scripts only Studio holds, `rivet.toml`:
///
/// ```toml
/// [place]
/// luau = true
/// ```
///
/// Any other game's files are closed to Luau (`luau::exports`), so the
/// compiler knows every caller of a `pub` function, and its structs are kept
/// as is fastest. A script that only Studio holds and that requires one is
/// told these two lines. What can't be read counts as Luau.
pub fn own_luau(dir: &Path) -> bool {
    use crate::packages::toml;
    let asked = std::fs::read_to_string(place_manifest(dir))
        .ok()
        .and_then(|text| toml::parse(&text).ok())
        .is_some_and(|tables| {
            let mut place = tables.iter().filter(|t| t.name == "place");
            place.any(|t| {
                let mut entries = t.entries.iter();
                entries.any(|(k, v, _)| k == "luau" && *v == toml::Val::Bool(true))
            })
        });
    let kept = [
        Some(dir.join(KEPT)),
        root_of(dir).ok().map(|r| r.join(KEPT)),
    ];
    asked || kept.iter().flatten().any(|at| scripts(at))
}

/// Whether a folder of `place/` holds a script: a file of its own, or one
/// inside a model, which takes a look at the whole model.
fn scripts(at: &Path) -> bool {
    let (mut folders, mut models) = (vec![at.to_path_buf()], Vec::new());
    while let Some(folder) = folders.pop() {
        for path in std::fs::read_dir(folder).into_iter().flatten().flatten() {
            let path = path.path();
            match path.extension().and_then(|x| x.to_str()) {
                _ if path.is_dir() => folders.push(path),
                Some("luau" | "lua") => return true,
                Some("rbxm" | "rbxmx") => models.push(path),
                _ => {}
            }
        }
    }
    models.iter().any(|model| holds_script(model))
}

/// Whether a kept model holds a script. The editor asks with each letter
/// typed, so what a file held is known until it changes.
fn holds_script(model: &Path) -> bool {
    type Known = std::collections::BTreeMap<PathBuf, (u64, std::time::SystemTime, bool)>;
    static KNOWN: std::sync::Mutex<Known> = std::sync::Mutex::new(Known::new());
    let now = std::fs::metadata(model).and_then(|m| Ok((m.len(), m.modified()?)));
    if let Ok((size, time)) = now
        && let Some(&(s, t, holds)) = KNOWN.lock().unwrap().get(model)
        && (s, t) == (size, time)
    {
        return holds;
    }
    let holds = read_kept(model).map_or(true, |dom| {
        let mut classes = dom.instances.iter().map(|i| i.class.as_str());
        classes.any(|c| matches!(c, "Script" | "LocalScript" | "ModuleScript"))
    });
    if let Ok((size, time)) = now {
        let mut known = KNOWN.lock().unwrap();
        known.insert(model.to_path_buf(), (size, time, holds));
    }
    holds
}

/// Server Authority in a place: `Workspace.AuthorityMode = Server` needs the
/// five settings after it, which Studio turns on with it; a place file has to
/// say each (create.roblox.com/docs/projects/server-authority, "Setup", read
/// 2026-12-14). The names are the ones a place file holds: `SignalBehavior`
/// is saved as `SignalBehavior2` (the owner's test place, version 17).
pub fn server_authority(dom: &mut Dom) {
    const ENABLED: u32 = 2; // Enum.RolloutState.Enabled
    let workspace = dom.service("Workspace");
    let w = &mut dom.instances[workspace];
    w.set("AuthorityMode", Value::Enum(0)); // Enum.AuthorityMode.Server
    w.set("NextGenerationReplication", Value::Enum(ENABLED));
    w.set("PlayerScriptsUseInputActionSystem", Value::Enum(ENABLED));
    w.set("SignalBehavior2", Value::Enum(2)); // Enum.SignalBehavior.Deferred
    w.set("StreamingEnabled", Value::Bool(true));
    w.set("UseFixedSimulation", Value::Enum(ENABLED));
}

/// Every shape whole from its first picture. Rivet asks for `Precise` on each
/// mesh, and Roblox ignores that while this switch is on: it loads the coarsest
/// copy first (docs/guides/traps.md, "A shape close by has too few faces").
fn whole_shapes(dom: &mut Dom) {
    const DISABLED: u32 = 1; // Enum.RolloutState.Disabled
    let workspace = dom.service("Workspace");
    dom.instances[workspace].set("MeshStreamingAndImprovedLods", Value::Enum(DISABLED));
}

/// Puts Rivet's folders into a place: any `Rivet` folder already in
/// `ServerScriptService` or `StarterPlayer.StarterPlayerScripts` goes first,
/// so a place saved from an earlier build works too; everything else in the
/// place stays as it is.
pub fn put_folders(dom: &mut Dom, layout: &Layout) {
    let sss = dom.service("ServerScriptService");
    while let Some(old) = dom.child(Some(sss), "Rivet") {
        dom.remove(old);
    }
    // StarterPlayerScripts is made only when the client has scripts to go in.
    let player = match dom.child_of_class(None, "StarterPlayer") {
        Some(p) => Some(p),
        None if !layout.client_scripts.is_empty() => Some(dom.service("StarterPlayer")),
        None => None,
    };
    let mut scripts = player.and_then(|p| dom.child_of_class(Some(p), "StarterPlayerScripts"));
    if let Some(s) = scripts {
        while let Some(old) = dom.child(Some(s), "Rivet") {
            dom.remove(old);
        }
    }
    let server = folder(dom, &layout.scripts, layout.packages.as_ref(), Some(sss));
    mark(dom, server, &layout.name);
    if !layout.client_scripts.is_empty() {
        let player = player.unwrap();
        let scripts = *scripts.get_or_insert_with(|| {
            dom.add(
                Instance::new("StarterPlayerScripts", "StarterPlayerScripts"),
                Some(player),
            )
        });
        folder(
            dom,
            &layout.client_scripts,
            layout.client_packages.as_ref(),
            Some(scripts),
        );
    }
    // What is kept goes in first, so a script of the game's own Luau that
    // sits inside a kept model goes into it.
    for k in &layout.kept {
        put_kept(dom, k);
    }
    if let Some(luau) = &layout.luau {
        for top in &luau.children {
            let service = dom.service(&top.name);
            place_item(dom, top, service);
        }
    }
}

/// Puts the children of one of the game's `place/` folders into the place's
/// instance `at`: a folder into the one of its name there, made if missing;
/// a script in place of any of its name.
fn place_item(dom: &mut Dom, it: &crate::packages::tree::Item, at: usize) {
    use crate::packages::tree::Kind;
    for c in &it.children {
        let there = dom.child(Some(at), &c.name);
        if c.kind == Kind::Folder {
            let inside = match there {
                Some(x) => x,
                None => {
                    // `StarterPlayerScripts` and its like are of their own class.
                    let class = match c.name.as_str() {
                        "StarterPlayerScripts" | "StarterCharacterScripts" => c.name.as_str(),
                        _ => "Folder",
                    };
                    dom.add(Instance::new(class, &c.name), Some(at))
                }
            };
            place_item(dom, c, inside);
        } else if matches!(c.kind, Kind::Module | Kind::Script | Kind::Local) {
            let new = item(dom, c, at);
            // What the place held under that name, such as the folder a kept
            // file put there, gives the script what it held that the
            // script's own folder doesn't: a screen of its own, say.
            if let Some(old) = there {
                let own: Vec<String> = c.children.iter().map(|x| x.name.clone()).collect();
                for child in dom.instances[old].children.clone() {
                    if !own.contains(&dom.instances[child].name()) {
                        dom.move_to(child, new);
                    }
                }
                dom.remove(old);
            }
        }
        // A model file is an instance the game keeps (`put_kept`).
    }
}

/// Puts each script source an archive keeps outside its place file back
/// into the place, from the archive's object it names. Roblox writes a
/// property's values as one column of one type, so Rivet's own scripts, whose
/// sources are text, and the template's must agree; text is what a place
/// saved as `.rbxl` holds. A kept-outside value is a 1, the object's 16-byte
/// digest, then its length as a u64 (the owner's test place, saved from
/// Studio as an archive, 2026-12-14).
pub fn inline_sources(
    dom: &mut Dom,
    object: impl Fn(&str) -> Option<Vec<u8>>,
) -> Result<(), String> {
    for inst in dom.instances.iter_mut() {
        if !matches!(
            inst.class.as_str(),
            "Script" | "LocalScript" | "ModuleScript"
        ) {
            continue;
        }
        let name = inst.name();
        for (prop, v) in inst.props.iter_mut() {
            if let Value::Stored(bytes) = v {
                if bytes.len() != 25 || bytes[0] != 1 {
                    return Err(format!(
                        "{name}.{prop} is kept outside the place in a way Rivet does not know"
                    ));
                }
                let digest = archive::hex(&bytes[1..17]);
                let len = u64::from_le_bytes(bytes[17..25].try_into().unwrap()) as usize;
                let text = object(&digest).ok_or_else(|| {
                    format!("{name}.{prop} names object {digest}, which the archive does not hold")
                })?;
                if text.len() != len {
                    return Err(format!(
                        "{name}.{prop}: object {digest} holds {} bytes, not {len}",
                        text.len()
                    ));
                }
                *v = Value::String(text);
            }
        }
    }
    Ok(())
}

/// A place file or archive as instances, every script's source in place.
pub fn read_place(bytes: &[u8]) -> Result<Dom, String> {
    if archive::is_archive(bytes) {
        let read = archive::read(bytes)?;
        let mut dom = Dom::read(&read.place)?;
        inline_sources(&mut dom, |digest| read.object(digest).map(<[u8]>::to_vec))?;
        Ok(dom)
    } else {
        Dom::read(bytes)
    }
}

/// The source of the script at a path of names from the place's top, such as
/// `["ServerScriptService", "Rivet", "main"]`.
pub fn script_source(dom: &Dom, path: &[&str]) -> Option<String> {
    let mut at = None;
    for name in path {
        at = Some(dom.child(at, name)?);
    }
    match dom.instances[at?].get("Source")? {
        Value::String(s) => Some(String::from_utf8_lossy(s).into_owned()),
        _ => None,
    }
}

/// Builds a project, then its place file and the model of its scripts. With a
/// template, the place is the template with Rivet's folders put in, so every
/// setting saved in it stays, but Server Authority when the game's
/// `rivet.toml` asks for it (`place_settings`), and the switch that draws
/// shapes coarse first, which is off (`whole_shapes`); without one, a plain
/// baseplate. The template may be a place file or a Roblox Archive; with an archive, or with `archive`
/// asked for, the place is written as `build/place.rbx`, an archive holding
/// everything the template's archive held, and the place inside it holds
/// every script's source as text (`inline_sources`).
pub fn place(
    dir: &Path,
    level: Level,
    template: Option<&Path>,
    archive: bool,
) -> Result<Outputs, String> {
    place_for(dir, level, template, archive, For::Players)
}

/// A built game's place: a template or a plain baseplate, with everything of
/// Rivet's in it. Gives the archive that the template was in, too.
fn whole_place(
    dir: &Path,
    built: &Built,
    template: Option<&Path>,
) -> Result<(Dom, Option<archive::Archive>), String> {
    let mut wrapper = None;
    let mut place = match template {
        Some(t) => {
            let path = template_path(t);
            let bytes = std::fs::read(&path).map_err(|e| format!("{}: {e}", path.display()))?;
            if archive::is_archive(&bytes) {
                let read = archive::read(&bytes).map_err(|e| format!("{}: {e}", path.display()))?;
                let mut dom =
                    Dom::read(&read.place).map_err(|e| format!("{}: {e}", path.display()))?;
                inline_sources(&mut dom, |digest| read.object(digest).map(<[u8]>::to_vec))
                    .map_err(|e| format!("{}: {e}", path.display()))?;
                wrapper = Some(read);
                dom
            } else {
                Dom::read(&bytes).map_err(|e| format!("{}: {e}", path.display()))?
            }
        }
        None => baseplate(),
    };
    put_folders(&mut place, &built.layout);
    whole_shapes(&mut place);
    if place_settings(dir)? {
        server_authority(&mut place);
    }
    Ok((place, wrapper))
}

/// The game's place as players get it, for what is in it.
pub fn place_now(dir: &Path) -> Result<Dom, String> {
    let built = build_for(dir, Level::O1, For::Players)?;
    Ok(whole_place(dir, &built, None)?.0)
}

/// `place`, for whoever it is built for.
pub fn place_for(
    dir: &Path,
    level: Level,
    template: Option<&Path>,
    archive: bool,
    who: For,
) -> Result<Outputs, String> {
    if who == For::Trying && is_plugin(dir)? {
        return Err(
            "a Studio plugin has no match to turn numbers in: `--sliders` is for a game".into(),
        );
    }
    let built = build_for(dir, level, who)?;
    if is_plugin(dir)? {
        if template.is_some() || archive {
            return Err(
                "a Studio plugin builds into a model, not a place: `rivet place` takes no template"
                    .into(),
            );
        }
        let model = crate::plugin::write(&built.build, &built.layout)?;
        return Ok(Outputs {
            place: model.clone(),
            model,
            warnings: built.warnings,
        });
    }
    let mut outputs = Outputs {
        place: built.build.join(PLACE_FILES[0]),
        model: built.build.join(PLACE_FILES[2]),
        warnings: built.warnings.clone(),
    };
    let mut model = Dom::default();
    let server = folder(
        &mut model,
        &built.layout.scripts,
        built.layout.packages.as_ref(),
        None,
    );
    mark(&mut model, server, &built.layout.name);
    let (mut place, wrapper) = whole_place(dir, &built, template)?;
    let bare = assets::packs::fill(&mut place, &assets::packs::known(dir)?);
    if let Some(warning) = assets::packs::warning(&bare) {
        outputs.warnings.push_str(&warning);
    }
    let place = place.write()?;
    let model = model.write()?;
    let write = |path: &Path, bytes: &[u8]| {
        std::fs::write(path, bytes).map_err(|e| format!("{}: {e}", path.display()))
    };
    if archive || wrapper.is_some() {
        let wrapped = match wrapper {
            Some(mut template) => {
                template.place = place;
                template
            }
            None => archive::Archive::new(place),
        };
        outputs.place = built.build.join(PLACE_FILES[1]);
        write(&outputs.place, &wrapped.write()?)?;
    } else {
        write(&outputs.place, &place)?;
    }
    write(&outputs.model, &model)?;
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

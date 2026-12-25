//! What a game's folder says of its assets: each file an asset struct names
//! (`@file`), read once; whose it is, from `credits.toml`; and the limits the
//! game keeps itself to, `[limits]` in `rivet.toml`.

use std::cell::RefCell;
use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::sync::{Arc, Mutex, OnceLock};

use super::glb::Glb;
use super::model::{self, Model, Piece};
use crate::packages::{Kit, toml};
use crate::place::Dom;

/// The file beside `rivet.toml` that says whose each asset is.
pub const CREDITS: &str = "credits.toml";

/// One file of the game, read.
pub struct File {
    /// The BLAKE3 hash of what is uploaded of it: for a model its shapes,
    /// pictures and skeleton, so moving a point uploads nothing.
    pub hash: String,
    pub holds: Holds,
    /// Its pictures' width and height.
    pub pictures: Vec<(u64, u64)>,
}

pub enum Holds {
    /// A sound, or an image.
    Bytes,
    Glb(Box<Glb>, Model),
    /// Roblox's own format: `.rbxm` or `.rbxmx`.
    Roblox(Dom, Piece),
    /// It should hold a model or an animation, and can't be read.
    Bad(String),
}

/// One `[[credit]]`: who made something, and what lets the game use it.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Credit {
    /// The files it is about; one ending in `/` is a whole folder.
    pub files: Vec<String>,
    pub name: String,
    pub maker: String,
    pub source: String,
    pub license: String,
    pub taken: String,
    /// Where it is written: `credits.toml:12`.
    pub at: String,
}

impl Credit {
    pub fn covers(&self, file: &str) -> bool {
        self.files
            .iter()
            .any(|f| f == file || f.ends_with('/') && file.starts_with(f.as_str()))
    }

    /// What it leaves out, or says that no game can use; `None` when it is
    /// whole.
    pub fn wrong(&self) -> Option<String> {
        for (key, value) in [
            ("maker", &self.maker),
            ("source", &self.source),
            ("license", &self.license),
            ("taken", &self.taken),
        ] {
            let said = value.trim().to_ascii_lowercase();
            if said.is_empty() {
                return Some(format!("says no `{key}`"));
            }
            if matches!(said.as_str(), "?" | "unknown" | "todo" | "none" | "n/a") {
                return Some(format!(
                    "says `{key} = \"{value}\"`, which nobody can check"
                ));
            }
        }
        let license = self.license.to_ascii_lowercase();
        let words = license.split(|c: char| !c.is_ascii_alphanumeric());
        if words.clone().any(|w| w == "nc" || w == "noncommercial")
            || license.contains("non-commercial")
        {
            return Some(format!(
                "says `{}`, which forbids a game that earns anything",
                self.license
            ));
        }
        None
    }
}

/// What the game holds itself to; `None` for a limit it doesn't set.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Limits {
    /// Triangles of one model.
    pub model: Option<u64>,
    /// Triangles in one view of the place.
    pub view: Option<u64>,
    /// Megabytes of pictures in a phone's memory.
    pub pictures: Option<u64>,
}

impl Limits {
    /// Whether the game sets no limit on triangles.
    pub fn none(&self) -> bool {
        self.model.is_none() && self.view.is_none()
    }
}

/// The assets of one game.
#[derive(Default)]
pub struct Found {
    pub dir: PathBuf,
    /// Each file the code names, by its path; `None` for one that isn't
    /// there.
    pub files: HashMap<String, Option<Arc<File>>>,
    pub credits: Vec<Credit>,
    pub limits: Limits,
    pub locked: Vec<super::Locked>,
    /// The triangles of each mesh on Roblox somebody counted.
    pub meshes: HashMap<u64, u64>,
    /// The Rivet packages, whose files are in folders of their own.
    pub kits: Vec<Kit>,
}

thread_local! {
    static CURRENT: RefCell<Option<Arc<Found>>> = const { RefCell::new(None) };
}

/// Runs `f` while the checker sees this game's files.
pub fn with<R>(found: Option<&Arc<Found>>, f: impl FnOnce() -> R) -> R {
    let before = CURRENT.with(|c| c.replace(found.cloned()));
    struct Restore(Option<Arc<Found>>);
    impl Drop for Restore {
        fn drop(&mut self) {
            let b = self.0.take();
            CURRENT.with(|c| c.replace(b));
        }
    }
    let _restore = Restore(before);
    f()
}

/// The files of the game being checked; `None` for a file alone.
pub fn here() -> Option<Arc<Found>> {
    CURRENT.with(|c| c.borrow().clone())
}

/// Each path the text names with `@file`.
pub fn named(text: &str) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    for piece in text.split("@file(").skip(1) {
        if let Some(path) = piece
            .trim_start()
            .strip_prefix('"')
            .and_then(|p| p.split('"').next())
            && !out.iter().any(|o| o == path)
        {
            out.push(path.to_string());
        }
    }
    out
}

/// The Rivet packages of the game a folder is, or is a place of, each with
/// its folder as a path from this one.
pub fn kits(
    dir: &Path,
    root: &Path,
    installed: &crate::packages::Installed,
) -> Result<Vec<Kit>, String> {
    let mut kits = installed.sources()?;
    if dir != root {
        for k in kits.iter_mut().filter(|k| !Path::new(&k.at).is_absolute()) {
            k.at = format!("../{}", k.at);
        }
    }
    Ok(kits)
}

/// The game's assets, as its files name them: each file's path in the game,
/// and its text.
pub fn find<'a>(
    dir: &Path,
    root: &Path,
    kits: Vec<Kit>,
    files: impl Iterator<Item = (&'a str, &'a str)>,
) -> Result<Found, String> {
    let (mut locked, mut meshes) = (Vec::new(), HashMap::new());
    for k in &kits {
        let (theirs, counted) = super::read_all(&dir.join(&k.at))?;
        locked.extend(theirs.into_iter().map(|l| super::Locked {
            file: format!("{}/{}", k.at, l.file),
            ..l
        }));
        meshes.extend(counted);
    }
    let own = super::read_all(dir)?;
    locked.extend(own.0);
    meshes.extend(own.1);
    let mut found = Found {
        dir: dir.to_path_buf(),
        credits: credits(dir, root, &kits)?,
        limits: limits(root)?,
        locked,
        meshes,
        kits,
        ..Found::default()
    };
    let mut paths: Vec<String> = Vec::new();
    for (part, text) in files {
        paths.extend(named(text).iter().map(|path| found.key(part, path)));
    }
    paths.sort_unstable();
    paths.dedup();
    let files = side_by_side(&paths, |path| read(&dir.join(path)));
    found.files = paths.into_iter().zip(files).collect();
    Ok(found)
}

/// `f` of each, worked out on a few threads: a large game names 200 files,
/// and reading them one after another took a tenth of its check.
fn side_by_side<T: Sync, U: Send>(all: &[T], f: impl Fn(&T) -> U + Sync) -> Vec<U> {
    const THREADS: usize = 4;
    if cfg!(target_arch = "wasm32") || all.len() < THREADS {
        return all.iter().map(f).collect();
    }
    // Each takes the next that nobody has, so that one large file holds up
    // only its own thread.
    let next = std::sync::atomic::AtomicUsize::new(0);
    let work = || {
        let mut mine = Vec::new();
        loop {
            let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            let Some(x) = all.get(i) else { return mine };
            mine.push((i, f(x)));
        }
    };
    let mut done: Vec<(usize, U)> = std::thread::scope(|scope| {
        // Room for a model's parts, nested as deep as its maker nested them.
        let thread = || std::thread::Builder::new().stack_size(64 << 20);
        let threads: Vec<_> = (0..THREADS)
            .map(|_| thread().spawn_scoped(scope, work).expect("a thread"))
            .collect();
        let done = threads.into_iter().flat_map(|t| match t.join() {
            Ok(mine) => mine,
            Err(e) => std::panic::resume_unwind(e),
        });
        done.collect()
    });
    done.sort_by_key(|(i, _)| *i);
    done.into_iter().map(|(_, u)| u).collect()
}

type Known = HashMap<PathBuf, ((std::time::SystemTime, u64), Arc<File>)>;

/// A file, read and hashed once for as long as it stays the same, since the
/// editor asks on every key.
fn read(path: &Path) -> Option<Arc<File>> {
    static KNOWN: OnceLock<Mutex<Known>> = OnceLock::new();
    let about = std::fs::metadata(path).ok().filter(|m| m.is_file())?;
    let stamp = (about.modified().ok()?, about.len());
    let known = KNOWN.get_or_init(Default::default);
    if let Some((was, file)) = known.lock().unwrap().get(path)
        && *was == stamp
    {
        return Some(file.clone());
    }
    let bytes = std::fs::read(path).ok()?;
    let file = Arc::new(open(path, &bytes));
    known
        .lock()
        .unwrap()
        .insert(path.to_path_buf(), (stamp, file.clone()));
    Some(file)
}

fn open(path: &Path, bytes: &[u8]) -> File {
    let kind = path
        .extension()
        .map(|e| e.to_string_lossy().to_ascii_lowercase());
    // A model's is of what is sent of it; the rest are sent as they are.
    let mut hash = None;
    let mut pictures = Vec::new();
    let holds = match kind.as_deref() {
        Some("glb") => {
            let read = Glb::read(bytes).and_then(|g| Model::of(&g).map(|m| (g, m)));
            match read {
                Ok((glb, made)) => {
                    hash = Some(super::hash(&glb.kit(&made.shapes)));
                    pictures = glb.pictures.iter().flatten().copied().collect();
                    Holds::Glb(Box::new(glb), made)
                }
                Err(e) => Holds::Bad(e),
            }
        }
        Some("rbxm" | "rbxmx") => match crate::project::read_kept(path) {
            Ok(dom) => {
                let tree = model::kept(&dom, dom.roots[0]);
                Holds::Roblox(dom, tree)
            }
            Err(e) => Holds::Bad(e),
        },
        _ => {
            pictures.extend(super::picture_size(bytes));
            Holds::Bytes
        }
    };
    File {
        hash: hash.unwrap_or_else(|| super::hash(bytes)),
        holds,
        pictures,
    }
}

impl File {
    /// The triangles of the model it holds, each copy of a shape counted;
    /// `None` when a mesh of it was never counted.
    pub fn triangles(&self, meshes: &HashMap<u64, u64>) -> Option<u64> {
        fn sum(p: &Piece) -> u64 {
            p.shown.as_ref().map_or(0, |s| s.triangles) + p.children.iter().map(sum).sum::<u64>()
        }
        match &self.holds {
            Holds::Glb(_, m) => Some(sum(&m.root)),
            Holds::Roblox(dom, _) => {
                let parts = dom.instances.iter().filter(|i| i.class == "MeshPart");
                parts
                    .filter_map(model::mesh_of)
                    .map(|m| meshes.get(&m).copied())
                    .sum()
            }
            _ => Some(0),
        }
    }

    /// The memory its pictures take: a byte for each point, and a third more
    /// for the smaller copies seen from afar.
    pub fn picture_bytes(&self) -> u64 {
        self.pictures.iter().map(|(w, h)| w * h * 4 / 3).sum()
    }
}

/// The game's `credits.toml`, then each package's own, whose files are then
/// named from the game's folder too.
fn credits(dir: &Path, root: &Path, kits: &[Kit]) -> Result<Vec<Credit>, String> {
    let mut out = credits_of(&[dir, root])?;
    for k in kits {
        for mut c in credits_of(&[&dir.join(&k.at)])? {
            c.files
                .iter_mut()
                .for_each(|f| *f = format!("{}/{f}", k.at));
            c.at = format!("{}/{}", k.at, c.at);
            out.push(c);
        }
    }
    Ok(out)
}

/// The `credits.toml` of the first of these folders to have one.
fn credits_of(folders: &[&Path]) -> Result<Vec<Credit>, String> {
    let Some((path, text)) = folders.iter().find_map(|d| {
        let path = d.join(CREDITS);
        Some((path.clone(), std::fs::read_to_string(&path).ok()?))
    }) else {
        return Ok(Vec::new());
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let mut out = Vec::new();
    for t in toml::parse(&text).map_err(at)? {
        if t.name.is_empty() && t.entries.is_empty() {
            continue;
        }
        if t.name != "credit" || !t.array {
            return Err(at(format!(
                "line {}: it holds `[[credit]]` tables",
                t.line.max(1)
            )));
        }
        let mut c = Credit {
            at: format!("{CREDITS}:{}", t.line),
            ..Credit::default()
        };
        for (key, value, line) in &t.entries {
            let to = match key.as_str() {
                "files" => {
                    match value {
                        toml::Val::List(l) => c.files = l.clone(),
                        toml::Val::Str(s) => c.files = vec![s.clone()],
                        _ => {
                            return Err(at(format!(
                                "line {line}: `files` is a list of files: files = [\"art/crate.glb\"]"
                            )));
                        }
                    }
                    continue;
                }
                "name" => &mut c.name,
                "maker" => &mut c.maker,
                "source" => &mut c.source,
                "license" | "licence" => &mut c.license,
                "taken" => &mut c.taken,
                _ => {
                    return Err(at(format!(
                        "line {line}: a credit has `files`, `name`, `maker`, `source`, `license` and `taken`, not `{key}`"
                    )));
                }
            };
            match value {
                toml::Val::Str(s) => *to = s.clone(),
                toml::Val::Num(n) => *to = n.clone(),
                _ => return Err(at(format!("line {line}: `{key}` is text in quotes"))),
            }
        }
        out.push(c);
    }
    Ok(out)
}

/// `rivet.credits`, whose list is the game's `credits.toml`, and its packages'.
pub fn credits_in(module: &str, dir: &Path, root: &Path, kits: &[Kit]) -> Result<String, String> {
    let mut list = String::from("[\n");
    for c in credits(dir, root, kits)? {
        // The name of its first file, where nobody gave it one.
        let first = c.files.first().map_or("", String::as_str);
        let name = match c.name.as_str() {
            "" => first.trim_end_matches('/').rsplit('/').next().unwrap_or(""),
            n => n,
        };
        let text = |s: &str| {
            crate::luau::quoted(s)
                .replace('{', "\\{")
                .replace('}', "\\}")
        };
        list.push_str(&format!(
            "    Credit(name: {}, maker: {}, source: {}, license: {}),\n",
            text(name),
            text(&c.maker),
            text(&c.source),
            text(&c.license)
        ));
    }
    list.push(']');
    Ok(module.replace(
        "credits: [Credit] = []",
        &format!("credits: [Credit] = {list}"),
    ))
}

/// `[limits]` in the game's `rivet.toml`.
fn limits(root: &Path) -> Result<Limits, String> {
    let path = root.join("rivet.toml");
    let mut out = Limits::default();
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(out);
    };
    let at = |e: String| format!("{}: {e}", path.display());
    for t in toml::parse(&text).map_err(at)? {
        if t.name != "limits" {
            continue;
        }
        for (key, value, line) in &t.entries {
            let to = match key.as_str() {
                "model_triangles" => &mut out.model,
                "view_triangles" => &mut out.view,
                "picture_megabytes" => &mut out.pictures,
                _ => {
                    return Err(at(format!(
                        "line {line}: `[limits]` has `model_triangles`, `view_triangles` and `picture_megabytes`, not `{key}`"
                    )));
                }
            };
            *to = match value {
                toml::Val::Num(n) => n.replace('_', "").parse().ok(),
                _ => None,
            };
            if to.is_none() {
                return Err(at(format!(
                    "line {line}: `{key}` is a whole number: {key} = 20000"
                )));
            }
        }
    }
    Ok(out)
}

impl Found {
    /// A file as the game knows it: the path from the game's folder, of what
    /// a file of code names from its own, the game's or its package's.
    pub fn key(&self, part: &str, path: &str) -> String {
        let of = crate::source::package_of(part);
        match self.kits.iter().find(|k| Some(k.folder.as_str()) == of) {
            Some(k) => format!("{}/{path}", k.at),
            None => path.to_string(),
        }
    }

    /// The package a file is in, and its path there; `None` for the game's.
    pub fn kit<'a>(&self, key: &'a str) -> Option<(&Kit, &'a str)> {
        self.kits.iter().find_map(|k| {
            let rest = key.strip_prefix(k.at.as_str())?.strip_prefix('/')?;
            Some((k, rest))
        })
    }

    /// The folder that says whose a file is and keeps its id, from the
    /// game's, and the file's path there: its package's own, or the game's
    /// (`""`), for a package fetched too, whose folder is only a copy.
    pub fn keeper<'a>(&self, key: &'a str) -> (&str, &'a str) {
        match self.kit(key) {
            Some((k, path)) if !k.fetched => (&k.at, path),
            _ => ("", key),
        }
    }

    pub fn file(&self, path: &str) -> Option<&Arc<File>> {
        self.files.get(path).and_then(Option::as_ref)
    }

    pub fn lock(&self, path: &str) -> Option<&super::Locked> {
        self.locked.iter().find(|l| l.file == path)
    }

    /// Whether a file on Roblox isn't the one in the folder any more.
    pub fn changed(&self, path: &str) -> bool {
        match (self.lock(path), self.file(path)) {
            (Some(l), Some(f)) => l.hash != f.hash,
            _ => false,
        }
    }

    /// What Roblox made of an uploaded `.glb`, kept beside it.
    pub fn made(&self, path: &str) -> Option<Dom> {
        let bytes = std::fs::read(self.dir.join(super::made_file(path))).ok()?;
        Dom::read(&bytes).ok()
    }

    /// Where a file that isn't there went, when the lock remembers what was
    /// in it and another file of the folder holds the same.
    pub fn renamed(&self, path: &str) -> Option<String> {
        let was = &self.lock(path)?.hash;
        let own = self.kit(path).map_or("", |(k, _)| &k.at);
        let mut folders = vec![
            self.dir.join(path).parent()?.to_path_buf(),
            self.dir.join(own),
        ];
        folders.dedup();
        for folder in folders {
            for e in std::fs::read_dir(folder).ok()?.flatten() {
                let p = e.path();
                if read(&p).is_some_and(|f| f.hash == *was) {
                    let rel = p.strip_prefix(&self.dir).ok()?;
                    let names: Vec<_> = rel.iter().map(|n| n.to_string_lossy()).collect();
                    return Some(names.join("/"));
                }
            }
        }
        None
    }

    /// The paths of the files in the folder a path names.
    pub fn beside(&self, path: &str) -> Vec<String> {
        let folder = path.rsplit_once('/').map_or("", |(f, _)| f);
        let Ok(entries) = std::fs::read_dir(self.dir.join(folder)) else {
            return Vec::new();
        };
        let mut out: Vec<String> = entries
            .flatten()
            .filter(|e| e.path().is_file())
            .map(|e| e.file_name().to_string_lossy().into_owned())
            .map(|n| {
                if folder.is_empty() {
                    n
                } else {
                    format!("{folder}/{n}")
                }
            })
            .collect();
        out.sort();
        out
    }

    /// Why nobody can say the game may use a file; `None` when a line of
    /// `credits.toml` says it.
    pub fn uncredited(&self, path: &str) -> Option<Uncredited> {
        let mut whole = false;
        for c in self.credits.iter().filter(|c| c.covers(path)) {
            if let Some(w) = c.wrong() {
                return Some(Uncredited::Wrong(c.at.clone(), w));
            }
            whole = true;
        }
        (!whole).then_some(Uncredited::Nowhere)
    }
}

/// Why nobody can say the game may use a file.
#[derive(Clone, Debug, PartialEq)]
pub enum Uncredited {
    /// No `credits.toml` names it.
    Nowhere,
    /// Its credit, there (`credits.toml:12`), leaves something out or forbids
    /// the game.
    Wrong(String, String),
}

/// An animation's length in seconds and its moments, in order.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Timing {
    pub length: f64,
    pub moments: Vec<(String, f64)>,
}

impl File {
    /// The names of its animations.
    pub fn moves(&self) -> Vec<String> {
        match &self.holds {
            Holds::Glb(glb, _) => glb.moves.iter().map(|m| m.name.clone()).collect(),
            Holds::Roblox(dom, tree) if tree.class == "KeyframeSequence" => {
                vec![dom.instances[dom.roots[0]].name()]
            }
            _ => Vec::new(),
        }
    }

    /// When the animation at `i` of `moves` ends, and its moments.
    pub fn timing(&self, i: usize) -> Timing {
        match &self.holds {
            Holds::Glb(glb, _) => Timing {
                length: glb.moves[i].length,
                moments: glb.moves[i].moments.clone(),
            },
            Holds::Roblox(dom, _) => {
                let mut out = Timing::default();
                for key in dom.instances.iter().filter(|i| i.class == "Keyframe") {
                    let time = match key.get("Time") {
                        Some(crate::place::Value::Float32(t)) => *t as f64,
                        _ => 0.0,
                    };
                    out.length = out.length.max(time);
                    for &c in &key.children {
                        if dom.instances[c].class == "KeyframeMarker" {
                            out.moments.push((dom.instances[c].name(), time));
                        }
                    }
                }
                out.moments.sort_by(|a, b| a.1.total_cmp(&b.1));
                out
            }
            _ => Timing::default(),
        }
    }
}

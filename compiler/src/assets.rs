//! `rivet assets`: the files an asset struct names with `@file`, uploaded to
//! Roblox through Open Cloud, their ids kept in the game's `assets.lock`.
//!
//! The lock holds each file's path, the BLAKE3 hash of what was uploaded of
//! it and its id, so a file is uploaded once, and again only when it changes;
//! the ids go into the game when it compiles (`SourceFile::assets`). An asset
//! belongs to the creator of the game the place is in, a user or a group, so
//! the game plays it. Open Cloud's Assets API, read 2026-12-24:
//! <https://create.roblox.com/docs/cloud/guides/usage-assets>: audio as .mp3,
//! .ogg, .wav or .flac, up to 7 minutes, 100 uploads a month for a verified
//! creator; an image as .png, .jpeg, .bmp or .tga under 8000 by 8000; a model
//! as .glb; an animation as .rbxm; 20 MB a file. The key needs the Assets
//! permission, Read and Write, and for a model Luau execution, Write.
//!
//! A model's upload gives one id, and a part needs its mesh's own. A script
//! on Roblox (`MADE`) hands back what Roblox made of the file, which is kept
//! beside it (`made_file`) and which the build puts the model together from
//! (`model`).

pub mod found;
pub mod glb;
pub mod model;
pub mod view;

use std::collections::HashMap;
use std::path::Path;

use crate::cloud::{Body, Part, call};
use crate::json::Json;
use crate::packages::toml;
use crate::place::{Dom, Value};
use crate::project::Kept;
use crate::source::SourceFile;
use found::{File, Found, Holds, Uncredited};

/// The file beside `rivet.toml` that keeps the ids.
pub const LOCK: &str = "assets.lock";

/// The service whose folder in `place/` holds a game's or a package's
/// materials.
pub const MATERIALS: &str = "MaterialService";

/// One uploaded file.
#[derive(Clone, Debug, PartialEq)]
pub struct Locked {
    pub file: String,
    pub hash: String,
    pub id: u64,
}

/// The lock's files, in the order written, and the triangles of each mesh it
/// counted; none when there is no lock.
type Lock = (Vec<Locked>, HashMap<u64, u64>);

pub fn read_all(dir: &Path) -> Result<Lock, String> {
    let path = dir.join(LOCK);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(Lock::default());
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let (mut out, mut meshes) = Lock::default();
    for t in toml::parse(&text).map_err(at)? {
        if t.name.is_empty() && t.entries.is_empty() {
            continue;
        }
        let number = |key: &str| match t.get(key) {
            Some(toml::Val::Num(n)) => n.parse().ok(),
            _ => None,
        };
        if t.name == "mesh" && t.array {
            let (Some(id), Some(triangles)) = (number("id"), number("triangles")) else {
                return Err(at(format!(
                    "line {}: a mesh has `id` and `triangles`",
                    t.line
                )));
            };
            meshes.insert(id, triangles);
            continue;
        }
        if t.name != "asset" || !t.array {
            return Err(at(format!(
                "line {}: assets.lock holds `[[asset]]` and `[[mesh]]` tables",
                t.line
            )));
        }
        match (t.str("file"), t.str("hash"), number("id")) {
            (Some(file), Some(hash), Some(id)) => out.push(Locked {
                file: file.to_string(),
                hash: hash.to_string(),
                id,
            }),
            _ => {
                return Err(at(format!(
                    "line {}: an asset has `file`, `hash` and `id`",
                    t.line
                )));
            }
        }
    }
    Ok((out, meshes))
}

/// The lock's files, in the order written.
pub fn read(dir: &Path) -> Result<Vec<Locked>, String> {
    Ok(read_all(dir)?.0)
}

/// Each file's id, for the compiler. The first of a file's counts.
pub fn ids(locked: &[Locked]) -> HashMap<String, u64> {
    locked
        .iter()
        .rev()
        .map(|l| (l.file.clone(), l.id))
        .collect()
}

/// Where a file stands under the game's folder in Studio's content folder: a
/// package's, `../kit/art/tree.png`, as `kit/art/tree.png`.
pub fn in_content(key: &str) -> String {
    let parts = key.split('/').filter(|p| !p.is_empty() && *p != "..");
    parts.collect::<Vec<_>>().join("/").replace(':', "")
}

/// The lock as text, sorted by file, then the meshes by number.
pub fn write(dir: &Path, locked: &[Locked], meshes: &HashMap<u64, u64>) -> Result<(), String> {
    let mut locked = locked.to_vec();
    locked.sort_by(|a, b| a.file.cmp(&b.file));
    let mut text = String::from(
        "# Written by rivet: each file an asset struct names, and its id on Roblox. Keep it beside rivet.toml.\n",
    );
    for l in &locked {
        text.push_str(&format!(
            "\n[[asset]]\nfile = {}\nhash = {}\nid = {}\n",
            toml::quote(&l.file),
            toml::quote(&l.hash),
            l.id
        ));
    }
    let mut meshes: Vec<_> = meshes.iter().collect();
    meshes.sort();
    for (id, triangles) in meshes {
        text.push_str(&format!("\n[[mesh]]\nid = {id}\ntriangles = {triangles}\n"));
    }
    let path = dir.join(LOCK);
    std::fs::write(&path, text).map_err(|e| format!("{}: {e}", path.display()))
}

/// What a file is on Roblox.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Kind {
    Sound,
    Image,
    Model,
    Animation,
}

impl Kind {
    /// Roblox's name for it.
    fn name(self) -> &'static str {
        match self {
            Kind::Sound => "Audio",
            Kind::Image => "Image",
            Kind::Model => "Model",
            Kind::Animation => "Animation",
        }
    }
}

/// One file to upload: its path, and for an animation in a `.glb`, `#` and
/// the animation's name after it, which is its name in the lock.
#[derive(Clone, Debug, PartialEq)]
pub struct Wanted {
    pub key: String,
    pub kind: Kind,
}

impl Wanted {
    pub fn path(&self) -> &str {
        self.key.split_once('#').map_or(&self.key, |(p, _)| p)
    }
}

/// What a game's asset structs name that goes to Roblox, in the order the
/// code names them, each once. A model kept in Roblox's own format is on
/// Roblox already, and an animation only its moments are read of stays here.
pub fn wanted_of(program: &crate::typed::Program) -> Vec<Wanted> {
    let mut out: Vec<Wanted> = Vec::new();
    for (sid, item) in program
        .assets
        .iter()
        .flat_map(|d| d.items.iter().map(move |i| (d.sid, i)))
    {
        let Some(file) = &item.file else { continue };
        let kind = if item.sound {
            Kind::Sound
        } else if item.image {
            Kind::Image
        } else if item.model {
            Kind::Model
        } else {
            Kind::Animation
        };
        if kind == Kind::Model && !file.to_ascii_lowercase().ends_with(".glb")
            || kind == Kind::Animation && !plays(program, sid, &item.name)
        {
            continue;
        }
        let w = Wanted {
            key: file.clone(),
            kind,
        };
        if !out.contains(&w) {
            out.push(w);
        }
    }
    out
}

/// Whether the code plays an animation, or hands it to Roblox, rather than
/// only reading when its moments come.
pub fn plays(program: &crate::typed::Program, sid: crate::typed::StructId, name: &str) -> bool {
    use crate::typed::TExprKind;
    let def = &program.structs[sid as usize];
    let at = def.fields.iter().position(|f| f.0 == name);
    program.exprs.iter().any(|e| match e.kind {
        TExprKind::AssetOf(s, i, _) | TExprKind::AssetTemplate(s, i) => {
            s == sid && Some(i as usize) == at
        }
        TExprKind::Animate(s, ..) => s == sid,
        _ => false,
    })
}

pub fn wanted(file: &crate::source::SourceFile) -> Result<Vec<Wanted>, String> {
    let program = crate::typed_program(file).map_err(|d| {
        format!(
            "the game doesn't build:\n{}",
            crate::diag::render_all(&d, file)
        )
    })?;
    Ok(wanted_of(&program))
}

/// The BLAKE3 hash of a file's bytes, as hex.
fn hash(bytes: &[u8]) -> String {
    crate::archive::hex(&crate::archive::blake3(bytes))
}

/// The file beside a `.glb` that keeps what Roblox made of it.
pub fn made_file(path: &str) -> String {
    format!("{path}.rbxm")
}

/// A picture's width and height, from its first bytes: `None` for what is no
/// picture Roblox takes.
pub fn picture_size(b: &[u8]) -> Option<(u64, u64)> {
    let two = |at: usize| Some(u16::from_be_bytes([*b.get(at)?, *b.get(at + 1)?]) as u64);
    let four = |at: usize| Some(two(at)? << 16 | two(at + 2)?);
    let little = |at: usize| Some(u16::from_le_bytes([*b.get(at)?, *b.get(at + 1)?]) as u64);
    if b.starts_with(b"\x89PNG") {
        return Some((four(16)?, four(20)?));
    }
    if b.starts_with(b"BM") {
        return Some((little(18)?, little(22)?));
    }
    if b.starts_with(b"RIFF") || b.starts_with(b"OggS") || b.starts_with(b"fLaC") {
        return None;
    }
    if b.starts_with(&[0xFF, 0xD8]) {
        let mut at = 2;
        while *b.get(at)? == 0xFF {
            let mark = *b.get(at + 1)?;
            if matches!(mark, 0xC0..=0xCF) && !matches!(mark, 0xC4 | 0xC8 | 0xCC) {
                return Some((two(at + 7)?, two(at + 5)?));
            }
            at += 2 + two(at + 2)? as usize;
        }
        return None;
    }
    // A .tga says no name: its header is a picture's when these fit.
    (matches!(b.get(2)?, 1..=3 | 9..=11) && matches!(b.get(16)?, 8 | 16 | 24 | 32))
        .then(|| Some((little(12)?, little(14)?)))
        .flatten()
}

/// Most triangles Roblox takes in one shape
/// (<https://create.roblox.com/docs/art/modeling/specifications>, read
/// 2026-12-24).
pub const MOST_TRIANGLES: u64 = 20_000;

/// Where a place holds the asset structs' models: `Rifle.gun` is
/// `ReplicatedStorage.Rivet.Rifle.gun`.
pub const PLACE: [&str; 2] = ["ReplicatedStorage", "Rivet"];

/// A program's asset structs' models, each where its code finds it
/// (`runtime::ASSETS`): from the file, with the shapes of its upload.
pub fn models(program: &crate::typed::Program, file: &SourceFile) -> Vec<Kept> {
    let Some(found) = &file.found else {
        return Vec::new();
    };
    let mut out = Vec::new();
    let mut variants: Option<HashMap<String, u32>> = None;
    for (sid, item) in program
        .assets
        .iter()
        .flat_map(|d| d.items.iter().map(move |i| (d.sid, i)))
    {
        let (true, Some(path)) = (item.model, &item.file) else {
            continue;
        };
        let Some(read) = found.file(path) else {
            continue;
        };
        let def = &program.structs[sid as usize];
        let mut dom = match &read.holds {
            Holds::Glb(_, m) => {
                let variants = variants.get_or_insert_with(|| variants_of(found));
                m.dom(&item.name, found.made(path).as_ref(), variants)
            }
            Holds::Roblox(dom, _) => dom.clone(),
            _ => continue,
        };
        // `wall: MeshPart` is the model's one part.
        let root = dom.roots[0];
        let part = def
            .fields
            .iter()
            .find(|f| f.0 == item.name)
            .is_some_and(|f| {
                let class = program.types.class_of(f.1).map(|c| c as usize);
                class == crate::roblox::api().class("MeshPart")
            });
        if part && dom.instances[root].class == "Model" {
            let mut alone = Dom::default();
            alone.graft(&dom, dom.instances[root].children[0], None);
            dom = alone;
        }
        let root = dom.roots[0];
        dom.instances[root].set("Name", Value::String(item.name.clone().into_bytes()));
        out.push(Kept {
            path: PLACE
                .iter()
                .map(|p| p.to_string())
                .chain([def.name.clone(), item.name.clone()])
                .collect(),
            file: found.dir.join(path),
            dom,
        });
    }
    out
}

/// The MaterialVariants a game and its packages keep in
/// `place/MaterialService`, by name, each with the material it is one of. The
/// game's own come last, so they win.
fn variants_of(found: &Found) -> HashMap<String, u32> {
    let mut out = HashMap::new();
    let kits = found.kits.iter().map(|k| k.at.as_str());
    let files = kits.chain([""]).flat_map(|at| {
        let place = found.dir.join(at).join(crate::project::KEPT);
        std::fs::read_dir(place.join(MATERIALS))
            .into_iter()
            .flatten()
            .flatten()
    });
    for e in files {
        let Ok(dom) = crate::project::read_kept(&e.path()) else {
            continue;
        };
        for i in dom
            .instances
            .iter()
            .filter(|i| i.class == "MaterialVariant")
        {
            if let Some(Value::Enum(base)) = i.get("BaseMaterial") {
                out.insert(i.name(), *base);
            }
        }
    }
    out
}

/// What is wrong when a view of the place, or of one of its models, holds
/// more triangles than the game's limit; `None` while none does.
pub fn over_view(found: &Found, kept: &[Kept], models: &[Kept]) -> Option<String> {
    let limit = found.limits.view?;
    let (whose, most) = fullest(found, kept, models)?;
    if most.triangles <= limit {
        return None;
    }
    let n = crate::tests::thousands;
    let costs: Vec<String> = most
        .most
        .iter()
        .map(|(name, count, sum)| format!("{count} `{name}` with {}", n(*sum)))
        .collect();
    let from = most.seen.map(|([x, y, z], toward)| {
        format!("  seen from ({x:.0}, {y:.0}, {z:.0}) toward {toward}\n")
    });
    Some(format!(
        "rivet.toml: error: one view of {whose} holds {} triangles, and a view of this game may hold {}\n  most of it: {}\n{}  help: the limit is this game's own, `view_triangles` under `[limits]` in rivet.toml: raise it if the game is meant to show more, or make those plainer or fewer\n",
        n(most.triangles),
        n(limit),
        costs.join(", "),
        from.unwrap_or_default()
    ))
}

/// The fullest view of the place, and what it is of. A model as wide as
/// scenery is seen with the place's own Workspace, where its file has it; a
/// smaller one, a thing somebody holds or puts down, by itself.
fn fullest(found: &Found, kept: &[Kept], models: &[Kept]) -> Option<(String, view::Fullest)> {
    let of = |k: &Kept| {
        let path = k.file.strip_prefix(&found.dir).unwrap_or(&k.file);
        path.to_string_lossy().replace('\\', "/")
    };
    let things = |k: &Kept| {
        let read = found.file(&of(k));
        let known = read.and_then(|f| match &f.holds {
            Holds::Glb(_, m) => Some(m.triangles()),
            _ => None,
        });
        view::things(&k.dom, known.as_deref(), &found.meshes)
    };
    let mut place: Vec<view::Thing> = kept
        .iter()
        .filter(|k| k.path[0] == "Workspace")
        .flat_map(|k| view::things(&k.dom, None, &found.meshes))
        .collect();
    let mut all = Vec::new();
    for k in models {
        let own = things(k);
        if view::wide(&own) >= 100.0 {
            place.extend(own);
        } else {
            let all_of_it = view::whole(&own.iter().collect::<Vec<_>>());
            all.push((format!("`{}`", of(k)), all_of_it));
        }
    }
    all.extend(view::fullest(&place).map(|v| ("the place".to_string(), v)));
    all.into_iter().max_by_key(|(_, v)| v.triangles)
}

/// `rivet assets <project>`: what the game's assets cost, whose each is and
/// where it stands, and the lines `credits.toml` still needs.
pub fn report(dir: &Path) -> Result<String, String> {
    let file = crate::project::load(dir)?;
    let program = crate::typed_program(&file).map_err(|d| {
        format!(
            "the game doesn't build:\n{}",
            crate::diag::render_all(&d, &file)
        )
    })?;
    let found = file.found.clone().unwrap_or_default();
    let n = crate::tests::thousands;
    let going = wanted_of(&program);
    let mut paths: Vec<(&str, &str)> = Vec::new();
    for item in program.assets.iter().flat_map(|d| &d.items) {
        let Some(key) = &item.file else { continue };
        let path = key.split_once('#').map_or(key.as_str(), |(p, _)| p);
        let kind = if item.model {
            "model"
        } else if item.image {
            "image"
        } else if item.sound {
            "sound"
        } else {
            "animation"
        };
        match paths.iter_mut().find(|(p, _)| *p == path) {
            Some(p) if kind == "model" => p.1 = kind,
            Some(_) => {}
            None => paths.push((path, kind)),
        }
    }
    if paths.is_empty() {
        return Ok("no asset struct names a file\n".into());
    }
    let mut rows: Vec<[String; 6]> = Vec::new();
    let mut without = Vec::new();
    let mut pictures = 0;
    // Files that name their pictures by ids alone, so nothing here says how
    // large those are.
    let mut elsewhere = Vec::new();
    for (path, kind) in paths {
        let read = found.file(path);
        if let Some(Holds::Roblox(dom, _)) = read.map(|f| &f.holds)
            && dom.instances.iter().any(|i| i.class == "SurfaceAppearance")
        {
            elsewhere.push(format!("`{path}`"));
        }
        let triangles = match read.map(|f| f.triangles(&found.meshes)) {
            _ if kind != "model" => String::new(),
            Some(Some(t)) => format!("{} triangles", n(t)),
            _ => "triangles not counted".into(),
        };
        let size = read.map_or(0, |f| f.picture_bytes());
        pictures += size;
        let whose = match found.uncredited(path) {
            None => {
                let mut of = found.credits.iter().filter(|c| c.covers(path));
                let first = of.next().unwrap();
                match of.count() {
                    0 => format!("{}, {}", first.maker, first.license),
                    n => format!("{} credits", n + 1),
                }
            }
            Some(_) => {
                without.push(path);
                "no credit".into()
            }
        };
        let mut sent = going.iter().filter(|w| w.path() == path).peekable();
        let state = if sent.peek().is_none() {
            "stays in the game"
        } else if sent.clone().any(|w| found.lock(&w.key).is_none()) {
            "not uploaded"
        } else if sent.any(|w| changed(&found, w)) {
            "changed since its upload"
        } else {
            "on Roblox"
        };
        rows.push([
            path.to_string(),
            kind.to_string(),
            triangles,
            if size > 0 {
                megabytes(size)
            } else {
                String::new()
            },
            whose,
            state.to_string(),
        ]);
    }
    let mut out = String::new();
    let wide = [0, 1, 2, 3, 4].map(|c| rows.iter().map(|r| r[c].chars().count()).max().unwrap());
    for r in &rows {
        let mut line = String::new();
        for (c, w) in wide.iter().enumerate().filter(|(_, w)| **w > 0) {
            line.push_str(&format!("{:<w$}  ", r[c]));
        }
        out.push_str(&format!("{line}{}\n", r[5]));
    }
    let limit = |l: Option<u64>, unit: &str| match l {
        Some(l) => format!(", of {}{unit}", n(l)),
        None => String::new(),
    };
    out.push_str(&format!(
        "\npictures: {} of a phone's memory{}\n",
        megabytes(pictures),
        limit(found.limits.pictures, " MB")
    ));
    if !elsewhere.is_empty() {
        out.push_str(&format!(
            "  without those of {}, which are on Roblox alone\n",
            elsewhere.join(", ")
        ));
    }
    let kept = crate::project::kept(dir)?;
    if let Some((whose, v)) = fullest(&found, &kept, &models(&program, &file)) {
        out.push_str(&format!(
            "the fullest view, of {whose}: {} triangles{}\n",
            n(v.triangles),
            limit(found.limits.view, "")
        ));
        for (name, count, sum) in &v.most {
            out.push_str(&format!("  {count} `{name}`: {}\n", n(*sum)));
        }
        if v.unknown > 0 {
            out.push_str(&format!(
                "  and {} parts whose mesh nobody counted: `rivet assets <project> <place id>` counts them\n",
                v.unknown
            ));
        }
    }
    if !without.is_empty() {
        out.push_str(&format!(
            "\n{} without a credit: {}\n",
            match without.len() {
                1 => "one file".into(),
                n => format!("{n} files"),
            },
            credit_help(&found, &without)
        ));
    }
    for w in crate::traps::in_files(&found) {
        out.push_str(&format!("\n{w}"));
    }
    Ok(out)
}

fn megabytes(bytes: u64) -> String {
    format!("{:.1} MB", bytes as f64 / (1024.0 * 1024.0))
}

/// What is sent of a file: its bytes, and the hash the lock keeps.
fn sent(w: &Wanted, full: &Path, file: &File) -> Result<(Vec<u8>, String), String> {
    let said = |e: String| format!("{}: {e}", w.path());
    if let Holds::Bad(e) = &file.holds {
        return Err(said(e.clone()));
    }
    match (&file.holds, w.kind) {
        (Holds::Glb(glb, made), Kind::Model) => Ok((glb.kit(&made.shapes), file.hash.clone())),
        (Holds::Glb(glb, _), Kind::Animation) => {
            let name = w.key.split_once('#').map_or("", |(_, n)| n);
            let m = glb
                .moves
                .iter()
                .find(|m| m.name == name)
                .ok_or_else(|| said(format!("it has no animation `{name}`")))?;
            let bytes = model::sequence(glb, m).map_err(said)?.write()?;
            let h = hash(&bytes);
            Ok((bytes, h))
        }
        (Holds::Roblox(dom, _), _) => {
            let bytes = dom.write()?;
            let h = hash(&bytes);
            Ok((bytes, h))
        }
        _ => {
            let bytes = std::fs::read(full).map_err(|e| format!("{}: {e}", full.display()))?;
            let h = hash(&bytes);
            Ok((bytes, h))
        }
    }
}

/// Whether a file on Roblox isn't the one in the folder any more.
pub fn changed(found: &Found, w: &Wanted) -> bool {
    let Some(lock) = found.lock(&w.key) else {
        return false;
    };
    let Some(file) = found.file(w.path()) else {
        return false;
    };
    if w.kind == Kind::Animation {
        return sent(w, &found.dir.join(w.path()), file).is_ok_and(|(_, h)| h != lock.hash);
    }
    lock.hash != file.hash
        || w.kind == Kind::Model && !found.dir.join(made_file(w.path())).is_file()
}

/// `rivet assets <project> <place id>`: uploads each file the game names
/// that the lock lacks, or whose bytes changed, as the creator of the
/// place's game, and writes the lock. Gives a line for each file.
pub fn upload(dir: &Path, place: u64) -> Result<String, String> {
    let file = crate::project::load(dir)?;
    let found = file.found.clone().unwrap_or_default();
    let wanted = wanted(&file)?;
    // A package's own files keep their ids in its own lock, so the next game
    // that uses it uploads nothing: each lock, by its folder.
    let mut locks: Vec<(&str, Lock)> = vec![("", read_all(dir)?)];
    for k in found.kits.iter().filter(|k| !k.fetched) {
        locks.push((&k.at, read_all(&dir.join(&k.at))?));
    }
    // Whose a file is comes before anything is public.
    let mut nobodys = Vec::new();
    for w in &wanted {
        match found.uncredited(w.path()) {
            Some(Uncredited::Nowhere) if !nobodys.contains(&w.path()) => nobodys.push(w.path()),
            Some(Uncredited::Wrong(at, why)) => {
                return Err(format!(
                    "nothing is uploaded: `{}`'s credit, {at}, {why}",
                    w.path()
                ));
            }
            _ => {}
        }
    }
    if !nobodys.is_empty() {
        return Err(format!(
            "nothing is uploaded before it says whose it is: {}",
            credit_help(&found, &nobodys)
        ));
    }
    let mut said = String::new();
    let mut creator: Option<(String, String)> = None;
    for w in &wanted {
        let path = w.path();
        let full = dir.join(path);
        let read = found
            .file(path)
            .ok_or_else(|| format!("{}: there is no such file", full.display()))?;
        let (bytes, h) = sent(w, &full, read)?;
        if bytes.len() > 20 * 1024 * 1024 {
            return Err(format!(
                "{path} is {} MB; Roblox takes a file up to 20 MB",
                bytes.len() / (1024 * 1024)
            ));
        }
        let kept = found.locked.iter().find(|l| l.file == w.key && l.hash == h);
        let (at, key) = found.keeper(&w.key);
        let (_, (locked, meshes)) = locks.iter_mut().find(|l| l.0 == at).unwrap();
        let folder = dir.join(at);
        let made = dir.join(made_file(path));
        let id = match kept {
            Some(_) if w.kind != Kind::Model || made.is_file() => continue,
            Some(l) => l.id,
            None => {
                let who = match &creator {
                    Some(c) => c.clone(),
                    None => {
                        let c = creator_of(place)?;
                        creator = Some(c.clone());
                        c
                    }
                };
                let id = upload_one(&bytes, w, &who)?;
                locked.retain(|l| l.file != key);
                locked.push(Locked {
                    file: key.to_string(),
                    hash: h,
                    id,
                });
                write(&folder, locked, meshes)?;
                said.push_str(&format!("uploaded {}: {id}\n", w.key));
                id
            }
        };
        if w.kind == Kind::Model
            && let Holds::Glb(_, model) = &read.holds
        {
            let dom = fetch(place, id, path)?;
            for (i, shape) in counted(model).iter().enumerate() {
                let name = format!("s{}", i + 1);
                let part = dom.instances.iter().find(|p| p.name() == name);
                let mesh = part
                    .and_then(model::mesh_of)
                    .ok_or_else(|| format!("{path}: Roblox made nothing of its shape {}", i + 1))?;
                meshes.insert(mesh, *shape);
            }
            std::fs::write(&made, dom.write()?).map_err(|e| format!("{}: {e}", made.display()))?;
            write(&folder, locked, meshes)?;
        }
    }
    // The meshes of models kept in Roblox's own format, in the place or named.
    let mut unknown: Vec<u64> = Vec::new();
    let kept = crate::project::kept(dir)?;
    let doms = found
        .files
        .values()
        .flatten()
        .filter_map(|f| match &f.holds {
            Holds::Roblox(dom, _) => Some(dom),
            _ => None,
        });
    for dom in kept.iter().map(|k| &k.dom).chain(doms) {
        for m in dom.instances.iter().filter_map(model::mesh_of) {
            if !found.meshes.contains_key(&m) && !unknown.contains(&m) {
                unknown.push(m);
            }
        }
    }
    if !unknown.is_empty() && !found.limits.none() {
        let counts = count(place, &unknown)?;
        let missed = unknown.len() - counts.len();
        said.push_str(&format!(
            "counted the triangles of {} meshes\n",
            counts.len()
        ));
        if missed > 0 {
            said.push_str(&format!(
                "{missed} meshes belong to others, who don't let anybody count them\n"
            ));
        }
        let (locked, meshes) = &mut locks[0].1;
        meshes.extend(counts);
        write(dir, locked, meshes)?;
    }
    // A file no `@file` names any more leaves the lock. A package's stays for
    // as long as its code names it, whatever this game does with it.
    for (at, (locked, meshes)) in &mut locks {
        let before = locked.len();
        locked.retain(|l| match *at {
            "" => wanted.iter().any(|w| w.key == l.file),
            at => {
                let path = l.file.split('#').next().unwrap();
                found.files.contains_key(&format!("{at}/{path}"))
            }
        });
        if locked.len() != before {
            write(&dir.join(*at), locked, meshes)?;
        }
    }
    if said.is_empty() {
        said = format!(
            "{} on Roblox already, as assets.lock says\n",
            match wanted.len() {
                0 => "no asset struct names a file, so nothing is".to_string(),
                1 => "its one file is".to_string(),
                n => format!("all {n} files are"),
            }
        );
    }
    Ok(said)
}

/// The triangles of each of a model's shapes, in the order they are uploaded.
fn counted(m: &model::Model) -> Vec<u64> {
    fn walk(p: &model::Piece, out: &mut [u64]) {
        if let Some(s) = &p.shown {
            out[s.shape] = s.triangles;
        }
        p.children.iter().for_each(|c| walk(c, out));
    }
    let mut out = vec![0; m.shapes.len()];
    walk(&m.root, &mut out);
    out
}

/// The lines `credits.toml` needs for these files; those a package lacks go
/// in its own.
pub fn credit_help(found: &Found, paths: &[&str]) -> String {
    let mut by: Vec<(&str, Vec<&str>)> = Vec::new();
    for p in paths {
        let (at, path) = found.keeper(p);
        match by.iter_mut().find(|b| b.0 == at) {
            Some(b) => b.1.push(path),
            None => by.push((at, vec![path])),
        }
    }
    let each: Vec<String> = by.iter().map(|(at, paths)| credit_in(at, paths)).collect();
    each.join("\nand ")
}

fn credit_in(at: &str, paths: &[&str]) -> String {
    let list: Vec<String> = paths.iter().map(|p| format!("\"{p}\"")).collect();
    let file = match at {
        "" => format!("{}, beside rivet.toml,", found::CREDITS),
        at => format!("{at}/{}, the package's own,", found::CREDITS),
    };
    let list = match list.as_slice() {
        [one] => one.clone(),
        many => format!("\n    {},\n", many.join(",\n    ")),
    };
    format!(
        "write it in {file} as:\n\n[[credit]]\nfiles = [{list}]\nmaker = \"who made it\"\nsource = \"the page it is from, or how you made it\"\nlicense = \"CC0, or CC BY 4.0, or ours\"\ntaken = \"the day you took it, 2026-12-24\"\n"
    )
}

/// Hands back what Roblox made of an uploaded model.
const MADE: &str = r#"local made = game:GetService("InsertService"):LoadAsset(ASSET)
return { BinaryOutput = game:GetService("SerializationService"):SerializeInstancesAsync({ made }) }"#;

/// The parts Roblox made of a model's upload, and nothing else of it.
fn fetch(place: u64, id: u64, path: &str) -> Result<Dom, String> {
    let universe = crate::cloud::universe_of(place)?;
    let to = std::env::temp_dir().join(format!("rivet-made-{}-{id}", std::process::id()));
    let script = MADE.replace("ASSET", &id.to_string());
    let read = crate::cloud::luau_task_bytes(universe, place, &script, &to)
        .and_then(|_| std::fs::read(&to).map_err(|e| e.to_string()))
        .and_then(|b| Dom::read(&b));
    let _ = std::fs::remove_file(&to);
    let from = read.map_err(|e| format!("{path}: what Roblox made of it: {e}"))?;
    let mut out = Dom::default();
    let top = out.add(crate::place::Instance::new("Model", "Model"), None);
    for i in 0..from.instances.len() {
        if from.instances[i].class != "MeshPart" {
            continue;
        }
        let part = out.graft(&from, i, Some(top));
        let others: Vec<usize> = out.instances[part]
            .children
            .iter()
            .copied()
            .filter(|c| out.instances[*c].class != "SurfaceAppearance")
            .collect();
        others.into_iter().for_each(|c| out.remove(c));
    }
    for i in &mut out.instances {
        i.props.retain(|(_, v)| {
            !matches!(
                v,
                Value::SharedString(_) | Value::Ref(_) | Value::UniqueId(_)
            )
        });
    }
    out.shared.clear();
    Ok(out)
}

/// Each mesh's triangles, asked on a server of the place; one whose owner
/// lets nobody read it is left out.
fn count(place: u64, meshes: &[u64]) -> Result<HashMap<u64, u64>, String> {
    let universe = crate::cloud::universe_of(place)?;
    let list: Vec<String> = meshes.iter().map(u64::to_string).collect();
    let script = format!(
        r#"local assets = game:GetService("AssetService")
for _, id in {{ {} }} do
	local ok, faces = pcall(function()
		local mesh = assets:CreateEditableMeshAsync(Content.fromAssetId(id))
		local n = #mesh:GetFaces()
		mesh:Destroy()
		return n
	end)
	if ok then
		print(`mesh {{id}} {{faces}}`)
	end
end"#,
        list.join(", ")
    );
    let said = crate::cloud::luau_task(universe, place, &script)?;
    let line = |l: &str| {
        let mut words = l.strip_prefix("mesh ")?.split(' ');
        Some((words.next()?.parse().ok()?, words.next()?.parse().ok()?))
    };
    Ok(said.lines().filter_map(line).collect())
}

/// Who owns the game the place is in: `("userId", "66818151")` or
/// `("groupId", "...")`, as the Assets API names a creator.
fn creator_of(place: u64) -> Result<(String, String), String> {
    let universe = crate::cloud::universe_of(place)?;
    let game = call(
        "GET",
        &format!("/cloud/v2/universes/{universe}"),
        &Body::None,
        "universe:read",
    )?;
    if let Some(user) = game.get_str("user").and_then(|u| u.strip_prefix("users/")) {
        return Ok(("userId".into(), user.into()));
    }
    if let Some(group) = game
        .get_str("group")
        .and_then(|g| g.strip_prefix("groups/"))
    {
        return Ok(("groupId".into(), group.into()));
    }
    Err(format!("Open Cloud names no owner of game {universe}"))
}

/// The media type Open Cloud asks a file to be sent as, by its extension.
fn media(path: &str) -> &'static str {
    match path
        .rsplit_once('.')
        .map(|(_, e)| e.to_ascii_lowercase())
        .as_deref()
    {
        Some("mp3") => "audio/mpeg",
        Some("ogg") => "audio/ogg",
        Some("wav") => "audio/wav",
        Some("flac") => "audio/flac",
        Some("png") => "image/png",
        Some("jpg" | "jpeg") => "image/jpeg",
        Some("bmp") => "image/bmp",
        Some("glb") => "model/gltf-binary",
        Some("rbxm") => "model/x-rbxm",
        _ => "image/tga",
    }
}

/// Uploads one file and waits until Roblox has made the asset: its id.
fn upload_one(bytes: &[u8], w: &Wanted, (key, who): &(String, String)) -> Result<u64, String> {
    const SCOPE: &str = "asset:write";
    let path = w.key.as_str();
    let name: String = match w.key.split_once('#') {
        Some((_, animation)) => animation.to_string(),
        None => Path::new(path)
            .file_stem()
            .map_or_else(|| path.to_string(), |s| s.to_string_lossy().into_owned()),
    };
    // An animation goes as Roblox's own format, whatever it came in.
    let ending = match w.kind {
        Kind::Animation => "x.rbxm",
        _ => path,
    };
    struct Temp(std::path::PathBuf);
    impl Drop for Temp {
        fn drop(&mut self) {
            let _ = std::fs::remove_file(&self.0);
        }
    }
    let full = Temp(std::env::temp_dir().join(format!(
        "rivet-upload-{}-{}",
        std::process::id(),
        &hash(bytes)[..16]
    )));
    std::fs::write(&full.0, bytes).map_err(|e| format!("{}: {e}", full.0.display()))?;
    // A creator's id is sent as a number.
    let request = Json::Obj(vec![
        ("assetType".into(), Json::Str(w.kind.name().into())),
        ("displayName".into(), Json::Str(name)),
        (
            "description".into(),
            Json::Str(format!("{path}, uploaded by rivet")),
        ),
        (
            "creationContext".into(),
            Json::Obj(vec![(
                "creator".into(),
                Json::Obj(vec![(key.clone(), Json::Num(who.clone()))]),
            )]),
        ),
    ]);
    let made = call(
        "POST",
        "/assets/v1/assets",
        &Body::Form(vec![
            ("request", Part::Text(request.write())),
            ("fileContent", Part::Typed(&full.0, media(ending))),
        ]),
        SCOPE,
    )?;
    let mut op = made;
    let started = std::time::Instant::now();
    loop {
        if matches!(op.get("done"), Some(Json::Bool(true))) {
            break;
        }
        let Some(at) = op.get_str("path").or_else(|| op.get_str("operationId")) else {
            return Err(format!("uploading {path}: Open Cloud gave no operation"));
        };
        let at = if at.starts_with("operations/") {
            at.to_string()
        } else {
            format!("operations/{at}")
        };
        if started.elapsed().as_secs() > 120 {
            return Err(format!(
                "uploading {path}: Roblox hasn't made it after 2 minutes ({at})"
            ));
        }
        std::thread::sleep(std::time::Duration::from_secs(1));
        op = call("GET", &format!("/assets/v1/{at}"), &Body::None, SCOPE)?;
    }
    if let Some(e) = op.get("error") {
        return Err(format!("uploading {path}: {}", e.write()));
    }
    if let Some("Rejected") = op.at("response.moderationResult.moderationState").str() {
        return Err(format!("uploading {path}: Roblox's moderation refused it"));
    }
    crate::cloud::number(op.at("response").get("assetId"))
        .ok_or_else(|| format!("uploading {path}: Roblox gave no id: {}", op.write()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_lock_reads_what_it_writes() {
        let dir = std::env::temp_dir().join(format!("rivet-assets-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        assert!(read(&dir).unwrap().is_empty());
        let locked = vec![
            Locked {
                file: "sounds/thunk.ogg".into(),
                hash: hash(b"thunk"),
                id: 123,
            },
            Locked {
                file: "images/coin.png".into(),
                hash: hash(b"coin"),
                id: 45,
            },
        ];
        let meshes = HashMap::from([(7, 12), (3, 90)]);
        write(&dir, &locked, &meshes).unwrap();
        let (back, counts) = read_all(&dir).unwrap();
        assert_eq!(counts, meshes);
        assert_eq!(back, [locked[1].clone(), locked[0].clone()]);
        assert_eq!(ids(&back)["sounds/thunk.ogg"], 123);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_package_s_file_in_studio_s_content() {
        for (key, there) in [
            ("sounds/a.wav", "sounds/a.wav"),
            ("../../kits/valley/art/a.png", "kits/valley/art/a.png"),
            ("C:/kits/a.png", "C/kits/a.png"),
        ] {
            assert_eq!(super::in_content(key), there);
        }
    }
}

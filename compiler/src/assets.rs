//! `rivet assets`: the files an asset struct names with `@file`, uploaded to
//! Roblox through Open Cloud, their ids kept in the game's `assets.lock`.
//!
//! The lock (`lock`) holds each file's path, the BLAKE3 hash of what was
//! uploaded of it, its id and what Roblox said of it, so a file is uploaded
//! once, and again only when it changes (`roblox`);
//! the ids go into the game when it compiles (`SourceFile::assets`). An asset
//! belongs to the creator of the game the place is in, a user or a group, so
//! the game plays it. Open Cloud's Assets API, read 2026-12-24:
//! <https://create.roblox.com/docs/cloud/guides/usage-assets>: audio as .mp3,
//! .ogg, .wav or .flac, up to 7 minutes, 100 uploads a month for a verified
//! creator; an image as .png, .jpeg, .bmp or .tga under 8000 by 8000; a model
//! as .glb; an animation as .rbxm; 20 MB a file. The key needs the Assets
//! permission, Read and Write, and for a model Luau execution, Write.
//!
//! No picture goes up that nobody has looked at, laid flat (`seen`).
//!
//! A model's upload gives one id, and a part needs its mesh's own. A script
//! on Roblox (`MADE`) hands back what Roblox made of the file, which is kept
//! beside it (`made_file`) and which the build puts the model together from
//! (`model`).

pub mod found;
pub mod glb;
pub mod lock;
pub mod model;
pub mod packs;
mod roblox;
pub mod seen;
pub mod view;

use std::collections::{HashMap, HashSet};
use std::path::Path;
use std::time::Duration;

use crate::cloud::{Body, call, patience};
use crate::place::{Dom, Value};
use crate::project::Kept;
use crate::source::SourceFile;
use found::{File, Found, Holds, Uncredited};
pub use lock::{LOCK, Locked, Review, content, ids};
pub use roblox::AFTER_A_REFUSAL;
use roblox::{Held, Sent, ask, ask_one, look_for, named, told};

/// The service whose folder in `place/` holds a game's or a package's
/// materials.
pub const MATERIALS: &str = "MaterialService";

/// Where a file stands under the game's folder in Studio's content folder: a
/// package's, `../kit/art/tree.png`, as `kit/art/tree.png`.
pub fn in_content(key: &str) -> String {
    let parts = key.split('/').filter(|p| !p.is_empty() && *p != "..");
    parts.collect::<Vec<_>>().join("/").replace(':', "")
}

/// The asset that an address of Roblox's names, and its version:
/// `rbxassetid://1234&version=3`, `https://create.roblox.com/store/asset/1234/A-name`,
/// `https://assetdelivery.roblox.com/v1/asset/?id=1234`.
pub fn pasted(address: &str) -> Option<(u64, u64)> {
    let address = address.to_ascii_lowercase();
    let after = |what: &str| {
        let rest = address.split_once(what)?.1;
        let end = rest.find(|c: char| !c.is_ascii_digit());
        rest[..end.unwrap_or(rest.len())].parse().ok()
    };
    let version = after("?version=").or(after("&version="));
    let id = after("?id=")
        .or(after("&id="))
        .or(after("rbxassetid://"))
        .or_else(|| {
            let mut parts = address.split(['/', '?', '#']);
            parts.find_map(|part| part.parse().ok())
        })?;
    Some((id, version.filter(|v| *v > 0).unwrap_or(1)))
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
        } else if sent.clone().any(|w| changed(&found, w)) {
            "changed since its upload"
        } else {
            let mut said = sent.filter_map(|w| found.lock(&w.key).map(|l| l.review));
            match said.find(|r| *r != Review::Approved) {
                None => "on Roblox",
                Some(Review::Waiting) => "Roblox still looks at it",
                Some(Review::Refused) => "refused by Roblox",
                Some(_) => "a draft on Roblox",
            }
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

/// Each lock of a game, its own first, then those of its packages.
fn locks_of<'a>(dir: &Path, found: &'a Found) -> Result<Vec<Held<'a>>, String> {
    let kits = found.kits.iter().map(|k| (k.at.as_str(), k.fetched));
    let all = std::iter::once(("", false)).chain(kits);
    all.map(|(at, copy)| {
        let lock = lock::read(&dir.join(at))?;
        Ok(Held { at, copy, lock })
    })
    .collect()
}

/// Whether the game still names a file of a lock: its own by `@file`, a
/// package's wherever its code does, whatever this game does with it.
fn names(found: &Found, wanted: &[Wanted], at: &str, file: &str) -> bool {
    match at {
        "" => wanted.iter().any(|w| w.key == file),
        at => {
            let key = format!("{at}/{file}");
            // A move of a model is named alone, `wave.glb#Wave`.
            match file.contains('#') {
                true => wanted.iter().any(|w| w.key == key),
                false => found.files.contains_key(&key),
            }
        }
    }
}

/// Each lock with the uploads alone that a game gets.
fn now<'a>(locks: &[Held<'a>], found: &Found, wanted: &[Wanted]) -> Vec<Held<'a>> {
    let mut out = locks.to_vec();
    for Held { at, lock, .. } in &mut out {
        let files = lock::newest(&lock.files).filter(|l| names(found, wanted, at, &l.file));
        lock.files = files.cloned().collect();
    }
    out
}

/// `rivet assets <project> --check`: asks Roblox about every file of the game
/// again. One approved once can be refused later.
pub fn check(dir: &Path) -> Result<String, String> {
    let file = crate::project::load(dir)?;
    let found = file.found.clone().unwrap_or_default();
    let wanted = wanted(&file)?;
    let mut locks = locks_of(dir, &found)?;
    let in_game = |at: &str, file: &str| names(&found, &wanted, at, file);
    let asked = ask(dir, &mut locks, true, Duration::ZERO, &in_game);
    let locks = now(&locks, &found, &wanted);
    let said = match (told(&locks, |_, _| true), asked) {
        (Ok(said), Ok(news)) if news.is_empty() => said,
        (Ok(said) | Err(said), Ok(news)) => return Err(news + &said),
        (Ok(said), Err(e)) => return Err(format!("{said}{e}")),
        (Err(refused), Err(e)) => return Err(format!("{e}\n{refused}")),
    };
    let ours = locks.iter().filter(|h| !h.copy);
    let all = ours.map(|h| h.lock.files.len()).sum::<usize>();
    Ok(match (said.is_empty(), all) {
        (false, _) => said,
        (true, 0) => "assets.lock names no file\n".into(),
        (true, 1) => "Roblox approved its one file\n".into(),
        (true, n) => format!("Roblox approved all {n} files\n"),
    })
}

/// How `upload` ends when there was nothing to do.
pub const ALREADY: &str = "on Roblox already, as assets.lock says\n";

/// `rivet assets <project> <place id>`: uploads each file the game names
/// that the lock lacks, or whose bytes changed, as the creator of the
/// place's game, and writes the lock. Gives a line for each file, before the
/// error too when a later one fails.
pub fn upload(dir: &Path, place: u64) -> Result<String, String> {
    let mut said = String::new();
    match upload_all(dir, place, &mut said) {
        Ok(()) => Ok(said),
        Err(e) => Err(said + &e),
    }
}

fn upload_all(dir: &Path, place: u64, said: &mut String) -> Result<(), String> {
    let file = crate::project::load(dir)?;
    let found = file.found.clone().unwrap_or_default();
    let wanted = wanted(&file)?;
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
    let mut locks = locks_of(dir, &found)?;
    let in_game = |at: &str, file: &str| names(&found, &wanted, at, file);
    let asked = ask(dir, &mut locks, false, Duration::ZERO, &in_game);
    not_refused(dir, &found, &wanted, &locks)?;
    said.push_str(&asked?);
    seen::all(dir, &found, &wanted, &locks)?;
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
        let (at, key) = found.keeper(&w.key);
        let folder = dir.join(at);
        let made = dir.join(made_file(path));
        let mut newest = locks.iter().filter_map(|h| {
            let mut files = h.lock.files.iter();
            files.find(|l| named(h.at, &l.file) == w.key)
        });
        let have = newest.find(|l| l.hash == h).cloned();
        let id = match have {
            Some(_) if w.kind != Kind::Model || made.is_file() => continue,
            Some(l) => l.id,
            None => {
                // What Roblox made of the old one is no longer this one's.
                let _ = std::fs::remove_file(&made);
                // The same bytes went up by another name, from the game or
                // one of its packages, or before a change that was taken back.
                let mut all = locks.iter().flat_map(|h| &h.lock.files);
                let same = all.find(|l| l.hash == h).cloned();
                let to = locks.iter().position(|h| h.at == at).unwrap();
                let lock = &mut locks[to].lock;
                let new = match same {
                    Some(mut l) => {
                        l.file = key.to_string();
                        ask_one(&mut l).map_err(|e| format!("{}: {e}", w.key))?;
                        lock::change(&folder, lock, |lock| lock::keep(lock, &l, true))?;
                        if !l.review.ends_it() {
                            said.push_str(&format!("{} went up before\n", w.key));
                        }
                        l
                    }
                    None => {
                        let who = match &creator {
                            Some(c) => c.clone(),
                            None => {
                                let c = creator_of(place)?;
                                creator = Some(c.clone());
                                c
                            }
                        };
                        let l = up(&folder, lock, w, key, (&bytes, h), &who)
                            .map_err(|e| format!("uploading {}: {e}", w.key))?;
                        let which = match (l.id, l.version) {
                            _ if l.review.ends_it() => None,
                            (None, _) => Some("Roblox still makes it".to_string()),
                            (Some(id), 1) => Some(id.to_string()),
                            (Some(id), v) => Some(format!("{id}, version {v}")),
                        };
                        if let Some(which) = which {
                            said.push_str(&format!("uploaded {}: {which}\n", w.key));
                        }
                        l
                    }
                };
                if new.review.ends_it() {
                    not_refused(dir, &found, &wanted, &locks)?;
                }
                new.id
            }
        };
        if w.kind == Kind::Model
            && let (Holds::Glb(_, model), Some(id)) = (&read.holds, id)
        {
            let dom = fetch(place, id, path)?;
            let mut meshes = Vec::new();
            for (i, shape) in counted(model).iter().enumerate() {
                let name = format!("s{}", i + 1);
                let part = dom.instances.iter().find(|p| p.name() == name);
                let mesh = part
                    .and_then(model::mesh_of)
                    .ok_or_else(|| format!("{path}: Roblox made nothing of its shape {}", i + 1))?;
                meshes.push((mesh, *shape));
            }
            std::fs::write(&made, dom.write()?).map_err(|e| format!("{}: {e}", made.display()))?;
            let held = locks.iter_mut().find(|h| h.at == at).unwrap();
            lock::change(&folder, &mut held.lock, |l| l.meshes.extend(meshes))?;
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
        lock::change(dir, &mut locks[0].lock, |l| l.meshes.extend(counts))?;
    }
    said.push_str(&pack_up(dir, place, &found, &kept, &mut locks, creator)?);
    let most = patience(40).min(Duration::from_secs(40));
    let asked = ask(dir, &mut locks, false, most, &in_game);
    said.push_str(asked.as_deref().unwrap_or(""));
    said.push_str(&told(&now(&locks, &found, &wanted), |_, _| true)?);
    asked?;
    if said.is_empty() {
        let which = match wanted.len() {
            0 => "no asset struct names a file, so nothing is".to_string(),
            1 => "its one file is".to_string(),
            n => format!("all {n} files are"),
        };
        *said = format!("{which} {ALREADY}");
    }
    Ok(())
}

/// Makes the texture pack of each material in the place that has none
/// (`packs`). It goes into the lock of the package that the material is from,
/// so the next game that uses it makes nothing.
fn pack_up(
    dir: &Path,
    place: u64,
    found: &Found,
    kept: &[Kept],
    locks: &mut [Held],
    creator: Option<(String, String)>,
) -> Result<String, String> {
    let mut dom = crate::project::place_now(dir)?;
    let missing = packs::fill(&mut dom, &packs::known(dir)?);
    if missing.is_empty() {
        return Ok(String::new());
    }
    let who = match creator {
        Some(c) => c,
        None => creator_of(place)?,
    };
    // Which packs each package's own files need.
    let mut theirs: HashMap<&str, HashSet<packs::Pack>> = HashMap::new();
    for (path, file) in &found.files {
        if let Some(Holds::Roblox(dom, _)) = file.as_deref().map(|f| &f.holds) {
            let at = found.keeper(path).0;
            theirs.entry(at).or_default().extend(packs::needed(dom));
        }
    }
    for k in kept {
        let from = k.file.strip_prefix(dir).unwrap_or(&k.file);
        let at = found
            .keeper(&from.to_string_lossy().replace('\\', "/"))
            .0
            .to_string();
        if let Some(h) = locks.iter().find(|h| h.at == at) {
            theirs
                .entry(h.at)
                .or_default()
                .extend(packs::needed(&k.dom));
        }
    }
    let home = |pack: &packs::Pack| {
        let holds = |h: &&Held| {
            let ids = h.lock.files.iter().filter_map(|l| l.id);
            !h.copy
                && (theirs.get(h.at).is_some_and(|t| t.contains(pack))
                    || ids.into_iter().any(|id| pack.maps.contains(&Some(id))))
        };
        // A package's first: the game may show the same pictures itself.
        locks.iter().rposition(|h| holds(&h)).unwrap_or(0)
    };
    let homes: Vec<usize> = missing.keys().map(home).collect();
    let all: Vec<(&packs::Pack, usize)> = missing.keys().zip(homes).collect();
    let mut wrong = None;
    let mut made = 0;
    // A few at a time: Roblox takes some seconds for each.
    for some in all.chunks(6) {
        let ids: Vec<_> = std::thread::scope(|s| {
            let sent = some
                .iter()
                .map(|(pack, _)| s.spawn(|| roblox::send_pack(pack, &who)));
            let sent: Vec<_> = sent.collect();
            sent.into_iter().map(|t| t.join().unwrap()).collect()
        });
        for ((pack, at), id) in some.iter().zip(ids) {
            match id {
                Ok(id) => {
                    let held = &mut locks[*at];
                    lock::change(&dir.join(held.at), &mut held.lock, |l| {
                        l.packs.insert((*pack).clone(), id);
                    })?;
                    made += 1;
                }
                Err(e) => wrong = Some(e),
            }
        }
        if wrong.is_some() {
            break;
        }
    }
    let said = match made {
        0 => String::new(),
        1 => "made the texture pack of a material\n".into(),
        n => format!("made the texture packs of {n} materials\n"),
    };
    match wrong {
        Some(e) => Err(format!("{said}{e}")),
        None => Ok(said),
    }
}

/// `Err` when Roblox refused a file that the game names now, under this name
/// or another, or has it no more.
fn not_refused(dir: &Path, found: &Found, wanted: &[Wanted], locks: &[Held]) -> Result<(), String> {
    let mut ended = locks.iter().flat_map(|h| &h.lock.files);
    if !ended.any(|l| l.review.ends_it()) {
        return Ok(());
    }
    let mut hashes = Vec::new();
    for w in wanted {
        if let Some(read) = found.file(w.path()) {
            hashes.push(sent(w, &dir.join(w.path()), read)?.1);
        }
    }
    told(locks, |_, l| l.review.ends_it() && hashes.contains(&l.hash)).map(|_| ())
}

/// Uploads one file. The lock knows of it before it is sent, so whatever goes
/// wrong then, no later run sends it again.
fn up(
    folder: &Path,
    lock: &mut lock::Lock,
    w: &Wanted,
    key: &str,
    (bytes, hash): (&[u8], String),
    who: &(String, String),
) -> Result<Locked, String> {
    let newest = lock.files.iter().find(|l| l.file == key);
    let mut before = newest
        .filter(|_| matches!(w.kind, Kind::Image | Kind::Sound))
        .filter(|l| !l.review.ends_it() && l.operation.is_none())
        .and_then(|l| l.id);
    loop {
        let mut new = Locked {
            file: key.to_string(),
            hash: hash.clone(),
            id: before,
            version: 1,
            review: Review::Waiting,
            operation: Some(lock::SENT.to_string()),
            why: None,
        };
        let mut theirs = false;
        lock::change(folder, lock, |lock| {
            theirs = lock.files.iter().any(|l| l.hash == hash);
            if !theirs {
                lock::keep(lock, &new, true);
            }
        })?;
        if theirs {
            return Err(
                "another run began to send it meanwhile: run this again when it is done".into(),
            );
        }
        let not = match roblox::send(bytes, w, who, before) {
            Ok(Sent::Took(op)) => {
                new.operation = roblox::operation(&op);
                lock::change(folder, lock, |lock| lock::keep(lock, &new, false))?;
                let settled = roblox::settle(&mut new, Some(op), Duration::from_secs(120));
                let as_new = |why: &String| before.is_some() && roblox::no_versions(why);
                if !new.why.as_ref().is_some_and(as_new) {
                    lock::change(folder, lock, |lock| lock::keep(lock, &new, false))?;
                    return settled.map(|()| new);
                }
                None
            }
            Ok(Sent::Refused(why)) => {
                roblox::refused(&mut new, why);
                lock::change(folder, lock, |lock| lock::keep(lock, &new, false))?;
                return Ok(new);
            }
            Ok(Sent::Lost(e)) => return Err(format!("{e}\n{}", look_for(&new))),
            Ok(Sent::AsNew) => None,
            Ok(Sent::Not(e)) | Err(e) => Some(e),
        };
        lock::change(folder, lock, |lock| {
            let this = |l: &Locked| l.file == key && l.hash == hash;
            lock.files.retain(|l| !this(l));
        })?;
        match not {
            Some(e) => return Err(e),
            None => before = None,
        }
    }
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

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn an_address_names_an_asset() {
        for (address, is) in [
            ("rbxassetid://1234", Some((1234, 1))),
            ("rbxassetid://1234&version=3", Some((1234, 3))),
            (
                "https://assetdelivery.roblox.com/v1/asset/?id=1234",
                Some((1234, 1)),
            ),
            (
                "http://www.roblox.com/asset/?version=3&ID=1234",
                Some((1234, 3)),
            ),
            (
                "https://create.roblox.com/store/asset/1234/Pack-20260",
                Some((1234, 1)),
            ),
            ("https://www.roblox.com/library/77?x=1", Some((77, 1))),
            ("https://create.roblox.com/store", None),
        ] {
            assert_eq!(pasted(address), is, "{address}");
        }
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

//! `rivet assets`: the files an asset struct names with `@file`, uploaded to
//! Roblox through Open Cloud, their ids kept in the game's `assets.lock`.
//!
//! The lock holds each file's path, the BLAKE3 hash of its bytes and its id,
//! so a file is uploaded once, and again only when it changes; the ids go
//! into the game when it compiles (`SourceFile::assets`). An asset belongs to
//! the creator of the game the place is in, a user or a group, so the game
//! plays it. Open Cloud's Assets API, read 2026-12-15:
//! <https://create.roblox.com/docs/cloud/guides/usage-assets>: audio as .mp3,
//! .ogg, .wav or .flac, up to 7 minutes, 100 uploads a month for a verified
//! creator; an image as .png, .jpeg, .bmp or .tga under 8000 by 8000; 20 MB
//! a file. The key needs the Assets permission, Read and Write.

use std::collections::HashMap;
use std::path::Path;

use crate::cloud::{Body, Part, call};
use crate::json::Json;
use crate::packages::toml;

/// The file beside `rivet.toml` that keeps the ids.
pub const LOCK: &str = "assets.lock";

/// One uploaded file.
#[derive(Clone, Debug, PartialEq)]
pub struct Locked {
    pub file: String,
    pub hash: String,
    pub id: u64,
}

/// The lock's entries, in the order written; none when there is no lock.
pub fn read(dir: &Path) -> Result<Vec<Locked>, String> {
    let path = dir.join(LOCK);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(Vec::new());
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let mut out = Vec::new();
    for t in toml::parse(&text).map_err(at)? {
        if t.name.is_empty() && t.entries.is_empty() {
            continue;
        }
        if t.name != "asset" || !t.array {
            return Err(at(format!(
                "line {}: assets.lock holds `[[asset]]` tables",
                t.line
            )));
        }
        let id = match t.get("id") {
            Some(toml::Val::Num(n)) => n.parse().ok(),
            _ => None,
        };
        match (t.str("file"), t.str("hash"), id) {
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
    Ok(out)
}

/// Each file's id, for the compiler.
pub fn ids(dir: &Path) -> Result<HashMap<String, u64>, String> {
    Ok(read(dir)?.into_iter().map(|l| (l.file, l.id)).collect())
}

/// The lock as text, sorted by file.
pub fn write(dir: &Path, locked: &[Locked]) -> Result<(), String> {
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
    let path = dir.join(LOCK);
    std::fs::write(&path, text).map_err(|e| format!("{}: {e}", path.display()))
}

/// What a game's `@file`s name: each file, and whether it is a sound (else
/// an image), in the order the code names them, each once.
pub fn wanted(file: &crate::source::SourceFile) -> Result<Vec<(String, bool)>, String> {
    let program = crate::typed_program(file).map_err(|d| {
        format!(
            "the game doesn't build:\n{}",
            crate::diag::render_all(&d, file)
        )
    })?;
    let mut out: Vec<(String, bool)> = Vec::new();
    for item in program.assets.iter().flat_map(|d| d.items.iter()) {
        if let Some(f) = &item.file
            && !out.iter().any(|(g, _)| g == f)
        {
            out.push((f.clone(), item.sound));
        }
    }
    Ok(out)
}

/// The BLAKE3 hash of a file's bytes, as hex.
fn hash(bytes: &[u8]) -> String {
    crate::archive::hex(&crate::archive::blake3(bytes))
}

/// `rivet assets <project> <place id>`: uploads each file the game names
/// that the lock lacks, or whose bytes changed, as the creator of the
/// place's game, and writes the lock. Gives a line for each file.
pub fn upload(dir: &Path, place: u64) -> Result<String, String> {
    let file = crate::project::load(dir)?;
    let wanted = wanted(&file)?;
    let mut locked = read(dir)?;
    let mut said = String::new();
    let mut creator: Option<(String, String)> = None;
    for (path, sound) in &wanted {
        let full = dir.join(path);
        let bytes = std::fs::read(&full).map_err(|e| format!("{}: {e}", full.display()))?;
        if bytes.len() > 20 * 1024 * 1024 {
            return Err(format!(
                "{path} is {} MB; Roblox takes a file up to 20 MB",
                bytes.len() / (1024 * 1024)
            ));
        }
        let h = hash(&bytes);
        if locked.iter().any(|l| l.file == *path && l.hash == h) {
            continue;
        }
        let who = match &creator {
            Some(c) => c.clone(),
            None => {
                let c = creator_of(place)?;
                creator = Some(c.clone());
                c
            }
        };
        let id = upload_one(&full, path, *sound, &who)?;
        locked.retain(|l| l.file != *path);
        locked.push(Locked {
            file: path.clone(),
            hash: h,
            id,
        });
        write(dir, &locked)?;
        said.push_str(&format!("uploaded {path}: {id}\n"));
    }
    // A file no `@file` names any more leaves the lock.
    let before = locked.len();
    locked.retain(|l| wanted.iter().any(|(f, _)| *f == l.file));
    if locked.len() != before {
        write(dir, &locked)?;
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
        _ => "image/tga",
    }
}

/// Uploads one file and waits until Roblox has made the asset: its id.
fn upload_one(
    full: &Path,
    path: &str,
    sound: bool,
    (key, who): &(String, String),
) -> Result<u64, String> {
    const SCOPE: &str = "asset:write";
    let kind = if sound { "Audio" } else { "Image" };
    let name: String = Path::new(path)
        .file_stem()
        .map(|s| s.to_string_lossy().into_owned())
        .unwrap_or_else(|| path.to_string());
    // A creator's id is sent as a number.
    let request = Json::Obj(vec![
        ("assetType".into(), Json::Str(kind.into())),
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
            ("fileContent", Part::Typed(full, media(path))),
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
        write(&dir, &locked).unwrap();
        let back = read(&dir).unwrap();
        assert_eq!(back, [locked[1].clone(), locked[0].clone()]);
        assert_eq!(ids(&dir).unwrap()["sounds/thunk.ogg"], 123);
        let _ = std::fs::remove_dir_all(&dir);
    }
}

//! `assets.lock`, beside `rivet.toml` or in a package: what of each file went
//! to Roblox, the asset it became, and what Roblox's moderation said of it.
//!
//! Roblox counts a refused file against the account, and the same file sent
//! again counts again. So nothing that was sent is forgotten: an upload is
//! written down before it is sent (`SENT`), and stays when another takes its
//! place, as `[[before]]`, or when the game no longer names its file.

use std::collections::{HashMap, HashSet};
use std::path::Path;

use super::packs::{self, Pack};
use crate::json::Json;
use crate::packages::toml::{self, Val};

/// The file that keeps the ids.
pub const LOCK: &str = "assets.lock";

/// The `operation` of an upload that nobody knows Roblox took: it is being
/// sent now, or its run broke off.
pub const SENT: &str = "sent";

/// One upload.
#[derive(Clone, Debug, PartialEq)]
pub struct Locked {
    pub file: String,
    /// Of the bytes that were sent.
    pub hash: String,
    /// The asset; `None` until Roblox has made it. An upload that is to
    /// become an asset's next version has it from the start.
    pub id: Option<u64>,
    /// Which version of the asset the file is, from 1.
    pub version: u64,
    pub review: Review,
    /// The upload at Roblox while it isn't known how it ended.
    pub operation: Option<String>,
    /// Why Roblox made nothing of it, in its own words.
    pub why: Option<String>,
}

impl Locked {
    /// Whether Roblox has to be asked again.
    pub fn open(&self) -> bool {
        self.operation.is_some() || !matches!(self.review, Review::Approved | Review::Refused)
    }
}

/// What Roblox said of a file when it was last asked. An upload is done
/// before Roblox has looked at it, so the answer to an upload never settles
/// it (tried 2026-12-28: `Reviewing` when the operation was done, `Approved`
/// 40 seconds later).
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Review {
    Approved,
    /// Roblox still looks at it.
    Waiting,
    /// Approved, and not published: it loads in Studio alone, for its maker
    /// and who edits with them, and in the game for nobody, its maker neither.
    Draft,
    Refused,
    /// Roblox has no such asset any more: deleted, or taken down.
    Gone,
}

impl Review {
    /// Its word in the lock, which leaves out an approved file's.
    const WORDS: [(Review, &str); 4] = [
        (Review::Waiting, "waiting"),
        (Review::Draft, "draft"),
        (Review::Refused, "refused"),
        (Review::Gone, "gone"),
    ];

    /// Whether the file must not go up again before somebody has looked.
    pub fn ends_it(self) -> bool {
        matches!(self, Review::Refused | Review::Gone)
    }

    /// What an asset, or one version of it, says of itself in the Assets API;
    /// `None` when it says nothing. We never saw a refusal, so a word that isn't in its docs counts as
    /// one: it stops everything until somebody has looked.
    pub fn of(asset: &Json) -> Option<Review> {
        let published = asset.get("published").or_else(|| asset.get("isPublished"));
        Some(match asset.at("moderationResult.moderationState").str()? {
            "Approved" if published == Some(&Json::Bool(false)) => Review::Draft,
            "Approved" => Review::Approved,
            "Reviewing" | "Unspecified" => Review::Waiting,
            _ => Review::Refused,
        })
    }
}

/// The content id a game plays or shows an asset by. One without a version is
/// version 1 from the day Roblox gives that kind versions, at the earliest
/// 2027-01-19 for an image and 2027-02-17 for a sound:
/// <https://devforum.roblox.com/t/4977769>.
pub fn content(id: u64, version: u64) -> String {
    match version {
        1 => format!("rbxassetid://{id}"),
        v => format!("rbxassetid://{id}&version={v}"),
    }
}

/// A lock: each upload, a file's newest first, and the triangles of each mesh
/// it counted. Empty when there is no lock.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Lock {
    pub files: Vec<Locked>,
    pub meshes: HashMap<u64, u64>,
    /// What the pictures of each material are called together (`packs`).
    pub packs: HashMap<Pack, u64>,
}

/// Each file's newest upload, which is the one a game gets.
pub fn newest(files: &[Locked]) -> impl Iterator<Item = &Locked> {
    let mut seen = HashSet::new();
    files.iter().filter(move |l| seen.insert(&l.file))
}

/// Each file's content id, for the compiler. One that Roblox still makes has
/// none.
pub fn ids(files: &[Locked]) -> HashMap<String, String> {
    newest(files)
        .filter(|l| l.operation.is_none())
        .filter_map(|l| Some((l.file.clone(), content(l.id?, l.version))))
        .collect()
}

pub fn read(dir: &Path) -> Result<Lock, String> {
    let path = dir.join(LOCK);
    let text = match std::fs::read_to_string(&path) {
        Ok(text) => text,
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => return Ok(Lock::default()),
        Err(e) => return Err(format!("{}: {e}", path.display())),
    };
    let at = |e: String| format!("{}: {e}", path.display());
    // Read as no upload, it would send every file again.
    if text.trim().is_empty() {
        return Err(at(
            "it is empty, so nobody knows what went up. Take the newest one from version control, \
             and look on https://create.roblox.com/dashboard/creations for what went up after it"
                .into(),
        ));
    }
    let mut out = Lock::default();
    let mut before = Vec::new();
    for t in toml::parse(&text).map_err(at)? {
        if t.name.is_empty() && t.entries.is_empty() {
            continue;
        }
        let bad = |what: &str| at(format!("line {}: {what}", t.line));
        let number = |key: &str| match t.get(key) {
            None => Ok(None),
            Some(Val::Num(n)) if n.parse::<u64>().is_ok_and(|n| n > 0) => Ok(n.parse().ok()),
            _ => Err(bad(&format!("`{key}` is a whole number from 1"))),
        };
        let words = |key: &str| match t.get(key) {
            None => Ok(None),
            Some(Val::Str(s)) => Ok(Some(s.clone())),
            _ => Err(bad(&format!("`{key}` is text in quotes"))),
        };
        let only = |keys: &[&str]| match t.entries.iter().find(|e| !keys.contains(&e.0.as_str())) {
            Some((key, _, _)) => Err(bad(&format!("nothing here is called `{key}`"))),
            None => Ok(()),
        };
        let name = match t.name.as_str() {
            "mesh" if t.array => {
                only(&["id", "triangles"])?;
                let (Some(id), Some(Val::Num(n))) = (number("id")?, t.get("triangles")) else {
                    return Err(bad("a mesh has `id` and `triangles`"));
                };
                let n = n
                    .parse()
                    .map_err(|_| bad("`triangles` is a whole number"))?;
                out.meshes.insert(id, n);
                continue;
            }
            "pack" if t.array => {
                only(&packs::KEYS)?;
                let alpha = match t.get("alpha") {
                    Some(Val::Num(n)) => n.parse().ok(),
                    _ => None,
                };
                let (Some(id), Some(of), Some(alpha)) = (number("id")?, words("of")?, alpha) else {
                    return Err(bad("a pack has `id`, `of` and `alpha`"));
                };
                let Some(pack) = Pack::read(&of, alpha, number)? else {
                    return Err(bad("a pack is `of` a \"material\" or a \"surface\""));
                };
                out.packs.insert(pack, id);
                continue;
            }
            "asset" if t.array => "file",
            "before" if t.array => "was",
            _ => {
                return Err(bad(
                    "assets.lock holds `[[asset]]`, `[[before]]`, `[[mesh]]` and `[[pack]]` tables",
                ));
            }
        };
        only(&[name, "hash", "id", "version", "review", "operation", "why"])?;
        let (Some(file), Some(hash)) = (words(name)?, words("hash")?) else {
            return Err(bad(&format!("an upload has `{name}` and `hash`")));
        };
        let review = match words("review")? {
            None => Review::Approved,
            Some(s) => match Review::WORDS.iter().find(|w| w.1 == s) {
                Some(w) => w.0,
                None => {
                    return Err(bad(
                        "`review` is \"waiting\", \"draft\", \"refused\" or \"gone\", or isn't there",
                    ));
                }
            },
        };
        let one = Locked {
            file,
            hash,
            id: number("id")?,
            version: number("version")?.unwrap_or(1),
            review,
            operation: words("operation")?,
            why: words("why")?,
        };
        if one.id.is_none() && one.operation.is_none() && !one.review.ends_it() {
            return Err(bad("an upload has an `id`"));
        }
        match name {
            "file" => out.files.push(one),
            _ => before.push(one),
        }
    }
    out.files.extend(before);
    Ok(out)
}

/// The lock as text, sorted by file, then the meshes by number.
fn written(lock: &Lock) -> String {
    let mut text = String::from(
        "# Written by rivet: each file an asset struct names, and its id on Roblox. Keep it beside rivet.toml.\n",
    );
    let mut one = |kind: &str, name: &str, l: &Locked| {
        text.push_str(&format!(
            "\n[[{kind}]]\n{name} = {}\nhash = {}\n",
            toml::quote(&l.file),
            toml::quote(&l.hash)
        ));
        if let Some(id) = l.id {
            text.push_str(&format!("id = {id}\n"));
        }
        if l.version != 1 {
            text.push_str(&format!("version = {}\n", l.version));
        }
        if let Some((_, word)) = Review::WORDS.iter().find(|w| w.0 == l.review) {
            text.push_str(&format!("review = \"{word}\"\n"));
        }
        for (key, words) in [("operation", &l.operation), ("why", &l.why)] {
            if let Some(words) = words {
                text.push_str(&format!("{key} = {}\n", toml::quote(words)));
            }
        }
    };
    let mut now: Vec<&Locked> = newest(&lock.files).collect();
    now.sort_by(|a, b| a.file.cmp(&b.file));
    let mut before: Vec<&Locked> = lock
        .files
        .iter()
        .filter(|l| !now.iter().any(|n| std::ptr::eq(*n, *l)))
        .collect();
    before.sort_by(|a, b| a.file.cmp(&b.file));
    now.iter().for_each(|l| one("asset", "file", l));
    before.iter().for_each(|l| one("before", "was", l));
    let mut meshes: Vec<_> = lock.meshes.iter().collect();
    meshes.sort();
    for (id, triangles) in meshes {
        text.push_str(&format!("\n[[mesh]]\nid = {id}\ntriangles = {triangles}\n"));
    }
    let mut packs: Vec<_> = lock.packs.iter().collect();
    packs.sort();
    for (pack, id) in packs {
        text.push_str(&format!("\n[[pack]]\nid = {id}\n{}", pack.lines()));
    }
    text
}

/// Changes the lock as it stands in the folder now, since another run may
/// have written it meanwhile: two games can share a package. A run that
/// breaks off leaves the whole old one or the whole new one.
pub fn change(dir: &Path, lock: &mut Lock, by: impl FnOnce(&mut Lock)) -> Result<(), String> {
    let path = dir.join(LOCK);
    let new = dir.join(format!("{LOCK}.new"));
    let at = |e: std::io::Error| format!("{}: {e}", path.display());
    let mine = Mine::take(&new).map_err(at)?;
    *lock = read(dir)?;
    let before = lock.clone();
    by(lock);
    if *lock == before {
        return Ok(());
    }
    std::fs::write(&new, written(lock)).map_err(at)?;
    std::fs::rename(&new, &path).map_err(at)?;
    std::mem::forget(mine);
    Ok(())
}

/// The new lock while it is written. Whoever made the file has the turn, and
/// it is gone when the turn is over.
struct Mine<'a>(&'a Path);

impl Mine<'_> {
    fn take(new: &Path) -> std::io::Result<Mine<'_>> {
        let since = std::time::Instant::now();
        loop {
            match std::fs::File::create_new(new) {
                Ok(_) => return Ok(Mine(new)),
                Err(e) if e.kind() != std::io::ErrorKind::AlreadyExists => return Err(e),
                // A turn takes a few milliseconds: its run broke off.
                Err(_) if since.elapsed().as_secs() >= 5 => {
                    let _ = std::fs::remove_file(new);
                }
                Err(_) => std::thread::sleep(std::time::Duration::from_millis(20)),
            }
        }
    }
}

impl Drop for Mine<'_> {
    fn drop(&mut self) {
        let _ = std::fs::remove_file(self.0);
    }
}

/// Puts an upload before all others of its file, or in the place where the
/// same bytes of it stand.
pub fn keep(lock: &mut Lock, new: &Locked, first: bool) {
    let same = |l: &Locked| l.file == new.file && l.hash == new.hash;
    match lock.files.iter().position(same) {
        Some(i) if !first => lock.files[i] = new.clone(),
        _ => {
            lock.files.retain(|l| !same(l));
            lock.files.insert(0, new.clone());
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn one(file: &str, hash: &str, id: u64) -> Locked {
        Locked {
            file: file.into(),
            hash: hash.into(),
            id: Some(id),
            version: 1,
            review: Review::Approved,
            operation: None,
            why: None,
        }
    }

    fn folder(name: &str) -> std::path::PathBuf {
        let dir = std::env::temp_dir().join(format!("rivet-lock-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
    }

    #[test]
    fn the_lock_reads_what_it_writes() {
        let dir = folder("reads");
        assert_eq!(read(&dir).unwrap(), Lock::default());
        let files = vec![
            one("images/coin.png", "c2", 45),
            Locked {
                version: 3,
                review: Review::Waiting,
                ..one("sounds/thunk.ogg", "t2", 123)
            },
            Locked {
                id: None,
                review: Review::Waiting,
                operation: Some("operations/7".into()),
                ..one("sounds/toll.ogg", "l1", 0)
            },
            Locked {
                review: Review::Refused,
                why: Some("it said \"no\"".into()),
                ..one("images/coin.png", "c1", 44)
            },
            one("sounds/thunk.ogg", "t1", 122),
        ];
        let meshes = HashMap::from([(7, 12), (3, 0)]);
        let pack = |repeats, maps| Pack {
            repeats,
            alpha: 1,
            maps,
        };
        let packs = HashMap::from([
            (pack(true, [Some(5), Some(6), None, Some(7), None]), 90),
            (pack(false, [Some(5), None, Some(6), None, Some(8)]), 91),
        ]);
        let full = Lock {
            files,
            meshes,
            packs,
        };
        let mut lock = Lock::default();
        change(&dir, &mut lock, |l| *l = full.clone()).unwrap();
        assert_eq!(read(&dir).unwrap(), full);
        let ids = ids(&full.files);
        assert_eq!(ids["sounds/thunk.ogg"], "rbxassetid://123&version=3");
        assert_eq!(ids["images/coin.png"], "rbxassetid://45");
        assert!(!ids.contains_key("sounds/toll.ogg"));
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn two_runs_keep_each_other_s_uploads() {
        let dir = folder("two");
        let (mut mine, mut theirs) = (read(&dir).unwrap(), read(&dir).unwrap());
        change(&dir, &mut mine, |l| keep(l, &one("a.png", "a", 1), true)).unwrap();
        change(&dir, &mut theirs, |l| keep(l, &one("b.png", "b", 2), true)).unwrap();
        assert_eq!(read(&dir).unwrap().files.len(), 2);
        // Forty at the same moment.
        std::thread::scope(|all| {
            for i in 3..43 {
                let dir = &dir;
                all.spawn(move || {
                    let new = one(&format!("{i}.png"), &format!("{i}"), i);
                    change(dir, &mut Lock::default(), |l| keep(l, &new, true)).unwrap();
                });
            }
        });
        assert_eq!(read(&dir).unwrap().files.len(), 42);
        assert_eq!(std::fs::read_dir(&dir).unwrap().count(), 1);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_damaged_lock_is_no_lock() {
        let dir = folder("damaged");
        let good = "[[asset]]\nfile = \"a.png\"\nhash = \"a\"\n";
        for (more, says) in [
            ("id = 1\nreview = 3\n", "`review` is text"),
            ("id = 1\nreview = \"fine\"\n", "`review` is \"waiting\""),
            (
                "id = 1\nversion = 0\n",
                "`version` is a whole number from 1",
            ),
            ("id = 1\nversion = \"3\"\n", "`version` is a whole number"),
            (
                "id = 1\nreviw = \"refused\"\n",
                "nothing here is called `reviw`",
            ),
            ("", "an upload has an `id`"),
        ] {
            std::fs::write(dir.join(LOCK), format!("{good}{more}")).unwrap();
            let e = read(&dir).unwrap_err();
            assert!(e.contains(says), "{more}: {e}");
        }
        std::fs::write(dir.join(LOCK), "").unwrap();
        assert!(read(&dir).unwrap_err().contains("it is empty"));
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_word_nobody_knows_is_no_yes() {
        let says = |word: &str| {
            let text = format!("{{\"moderationResult\":{{\"moderationState\":\"{word}\"}}}}");
            Review::of(&Json::parse(&text).unwrap())
        };
        assert_eq!(says("Approved"), Some(Review::Approved));
        assert_eq!(says("Reviewing"), Some(Review::Waiting));
        assert_eq!(Review::of(&Json::Obj(Vec::new())), None);
        for word in ["Rejected", "MODERATION_STATE_REJECTED", "Blocked"] {
            assert_eq!(says(word), Some(Review::Refused), "{word}");
        }
    }
}

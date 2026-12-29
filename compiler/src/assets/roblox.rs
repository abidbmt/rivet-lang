//! An upload, from its bytes to Roblox's yes or no, through Open Cloud's
//! Assets API, read 2026-12-28:
//! <https://create.roblox.com/docs/cloud/guides/usage-assets>.

use std::path::Path;
use std::time::{Duration, Instant};

use super::lock::{LOCK, Lock, Locked, Review, SENT, change, keep, newest};
use super::packs::Pack;
use super::{Kind, Wanted, hash};
use crate::cloud::{
    Body, Fail, Part, USUAL, call, never_left, number, patience, read_answer, refused_key, request,
    request_once,
};
use crate::json::Json;

const WRITE: &str = "asset:write";

/// What to do about a refused file.
pub const AFTER_A_REFUSAL: &str = "put another file there, and never upload this one again. Roblox says why, \
     and takes an appeal for 30 days, at https://www.roblox.com/report-appeals; \
     after a won one `rivet assets <game> --check` asks again";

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

/// A file on its way, gone when it is up.
struct Temp(std::path::PathBuf);

impl Drop for Temp {
    fn drop(&mut self) {
        let _ = std::fs::remove_file(&self.0);
    }
}

/// How sending a file ended.
pub enum Sent {
    /// Roblox has it, and makes it: the operation.
    Took(Json),
    /// Roblox has read it and makes nothing of it, in its own words.
    Refused(String),
    /// Roblox takes no new version of this asset, only a new asset.
    AsNew,
    /// Roblox doesn't have it: the next run can send it.
    Not(String),
    /// Nobody knows whether Roblox has it.
    Lost(String),
}

/// Sends one file, once, as a new asset or as the next version of the asset
/// `before`. Roblox forbids uploading nearly the same thing again and again,
/// so a changed picture or sound becomes a version where Roblox takes one.
/// Until then (`lock::content`) it answers 400, "Updating Image is not
/// supported yet" (tried 2026-12-28).
pub fn send(
    bytes: &[u8],
    w: &Wanted,
    (key, who): &(String, String),
    before: Option<u64>,
) -> Result<Sent, String> {
    // An animation goes as Roblox's own format, whatever it came in.
    let ending = match w.kind {
        Kind::Animation => "x.rbxm",
        _ => &w.key,
    };
    let full = Temp(std::env::temp_dir().join(format!(
        "rivet-upload-{}-{}",
        std::process::id(),
        &hash(bytes)[..16]
    )));
    std::fs::write(&full.0, bytes).map_err(|e| format!("{}: {e}", full.0.display()))?;
    let form = |more: Vec<(&str, Json)>| {
        let mut request = vec![("assetType".to_string(), Json::Str(w.kind.name().into()))];
        request.extend(more.into_iter().map(|(k, v)| (k.to_string(), v)));
        // One day an upload becomes a draft, which no player gets, unless it
        // says this: <https://devforum.roblox.com/t/5023769>.
        request.push(("published".into(), Json::Bool(true)));
        Body::Form(vec![
            ("request", Part::Text(Json::Obj(request).write())),
            ("fileContent", Part::Typed(&full.0, media(ending))),
        ])
    };
    let (method, path, body) = match before {
        Some(id) => {
            let body = form(vec![("assetId", Json::Num(id.to_string()))]);
            ("PATCH", format!("/assets/v1/assets/{id}"), body)
        }
        None => {
            // A creator's id is sent as a number.
            let creator = Json::Obj(vec![(key.clone(), Json::Num(who.clone()))]);
            let body = form(vec![
                ("displayName", Json::Str(name(w.kind, &hash(bytes)))),
                ("description", Json::Str("uploaded by rivet".into())),
                (
                    "creationContext",
                    Json::Obj(vec![("creator".into(), creator)]),
                ),
            ]);
            ("POST", "/assets/v1/assets".to_string(), body)
        }
    };
    let answer = match request_once(method, &path, &body, patience(USUAL)) {
        Ok(answer) => answer,
        Err(Fail::Busy(e)) => return Ok(Sent::Not(e)),
        Err(Fail::Other(e)) if never_left(&e) => return Ok(Sent::Not(e)),
        Err(Fail::Other(e)) => return Ok(Sent::Lost(e)),
    };
    let text = answer.text();
    let said = read_answer(method, &path, &answer);
    let why = Json::parse(&text)
        .ok()
        .and_then(|j| j.get_str("message").map(str::to_string))
        .unwrap_or_else(|| text.trim().to_string());
    Ok(match (answer.status, said) {
        (200..=299, Ok(op)) if operation(&op).is_some() => Sent::Took(op),
        (200..=299, _) => Sent::Lost(format!(
            "{method} {path} answered without saying what it made: “{}”",
            text.trim()
        )),
        (400.., _) if moderated(&why) => Sent::Refused(why),
        // Not yet for this kind, an asset of somebody else's, or none any more.
        (403 | 404, _) if before.is_some() => Sent::AsNew,
        (400, _) if before.is_some() && no_versions(&why) => Sent::AsNew,
        // It is about what was sent, as an upload that fails later is.
        (400 | 422, _) => Sent::Refused(why),
        (401 | 403, _) => Sent::Not(refused_key(method, &path, &answer, WRITE)),
        (404 | 413, Err(e)) => Sent::Not(e),
        (_, said) => Sent::Lost(said.map_or_else(|e| e, |j| j.write())),
    })
}

/// Puts up one texture pack (`packs`), and gives its id. Two of one kind harm
/// nothing, and nobody looks at a pack, only at its pictures, so a request
/// that broke off is simply sent again by the next run.
pub fn send_pack(pack: &Pack, (key, who): &(String, String)) -> Result<u64, String> {
    let file = pack.file();
    let hash = hash(file.as_bytes());
    let full = Temp(std::env::temp_dir().join(format!(
        "rivet-upload-{}-{}",
        std::process::id(),
        &hash[..16]
    )));
    std::fs::write(&full.0, &file).map_err(|e| format!("{}: {e}", full.0.display()))?;
    let creator = Json::Obj(vec![(key.clone(), Json::Num(who.clone()))]);
    let request = Json::Obj(vec![
        ("assetType".into(), Json::Str("TexturePack".into())),
        (
            "displayName".into(),
            Json::Str(format!("Pack {}", &hash[..8])),
        ),
        ("description".into(), Json::Str("uploaded by rivet".into())),
        (
            "creationContext".into(),
            Json::Obj(vec![("creator".into(), creator)]),
        ),
        ("published".into(), Json::Bool(true)),
    ]);
    let body = Body::Form(vec![
        ("request", Part::Text(request.write())),
        ("fileContent", Part::Typed(&full.0, "application/xml")),
    ]);
    let mut said = call("POST", "/assets/v1/assets", &body, WRITE)?;
    let at = operation(&said).ok_or("Roblox took a texture pack and named no operation")?;
    for wait in [1, 1, 2, 2, 3, 5, 5, 10, 10, 20] {
        if said.get("done") == Some(&Json::Bool(true)) {
            break;
        }
        std::thread::sleep(Duration::from_secs(wait));
        said = call("GET", &format!("/assets/v1/{at}"), &Body::None, WRITE)?;
    }
    if let Some(why) = said.get("error").and_then(|e| e.get_str("message")) {
        return Err(format!("Roblox made no texture pack: {why}"));
    }
    said.get("response")
        .and_then(|r| crate::cloud::number(r.get("assetId")))
        .ok_or_else(|| "Roblox still makes a texture pack: run this again".into())
}

/// Whether Roblox's words are about what a file shows or says.
fn moderated(why: &str) -> bool {
    let why = why.to_ascii_lowercase();
    ["moderat", "violat", "community standards", "inappropriate"]
        .iter()
        .any(|w| why.contains(w))
}

/// Whether Roblox takes no new versions of that kind of asset yet.
pub fn no_versions(why: &str) -> bool {
    why.contains("not supported")
}

/// An asset's name on Roblox, whose filters read names too: it says nothing of
/// the file's.
fn name(kind: Kind, hash: &str) -> String {
    format!("{} {}", kind.name(), &hash[..8.min(hash.len())])
}

/// Where a person sees an asset.
fn page(id: u64) -> String {
    format!("https://create.roblox.com/dashboard/creations/store/{id}/configure")
}

/// What to do when nobody knows whether Roblox has an upload.
pub fn look_for(l: &Locked) -> String {
    let (look, write) = match l.id {
        Some(id) => (
            format!("look at the versions on {}", page(id)),
            "version = <the new one's number>",
        ),
        None => (
            format!(
                "look for a name that ends with “{}” on https://create.roblox.com/dashboard/creations",
                &l.hash[..8.min(l.hash.len())]
            ),
            "id = <its number>",
        ),
    };
    format!(
        "Roblox may have it all the same, and must not get it twice: {look}. \
         If it is there, write `{write}` into its assets.lock, in place of the line `operation`. \
         If it isn't, take out the `[[asset]]` or `[[before]]` with that line, and nothing else"
    )
}

/// The upload an answer names, `operations/...`.
pub fn operation(op: &Json) -> Option<String> {
    let at = op.get_str("path").or_else(|| op.get_str("operationId"))?;
    Some(match at.strip_prefix("operations/") {
        Some(_) => at.to_string(),
        None => format!("operations/{at}"),
    })
}

/// Asks how an upload went until Roblox has made the asset or `most` is over,
/// and writes it into `l`. `op` is what Roblox said of it last.
pub fn settle(l: &mut Locked, mut op: Option<Json>, most: Duration) -> Result<(), String> {
    let Some(at) = l.operation.clone() else {
        return Ok(());
    };
    if at == SENT {
        return Err(format!(
            "another run is sending it, or broke off when it was. When no other run is: {}",
            look_for(l)
        ));
    }
    let started = Instant::now();
    let op = loop {
        let said = match op.take() {
            Some(op) => op,
            None => {
                let path = format!("/assets/v1/{at}");
                let answer = request("GET", &path, &Body::None, WRITE, patience(USUAL))
                    .map_err(Fail::text)?;
                if answer.status == 404 {
                    return Err(format!(
                        "Roblox no longer says how its upload went. {}",
                        look_for(l)
                    ));
                }
                read_answer("GET", &path, &answer)?
            }
        };
        if said.get("done") == Some(&Json::Bool(true)) {
            break said;
        }
        if started.elapsed() >= most {
            return Ok(());
        }
        std::thread::sleep(Duration::from_secs(1));
    };
    // The same bytes would end the same way.
    if let Some(e) = op.get("error") {
        let why = e.get_str("message").map(str::to_string);
        refused(l, why.unwrap_or_else(|| e.write()));
        return Ok(());
    }
    let made = op.at("response");
    let version = match (number(made.get("revisionId")), l.id) {
        (Some(v), _) => Some(v),
        (None, None) => Some(1),
        // Without its version, a game would go on showing the old one.
        (None, Some(id)) => {
            let path = format!("/assets/v1/assets/{id}");
            let now = call("GET", &path, &Body::None, "asset:read")?;
            number(now.get("revisionId"))
        }
    };
    let (Some(id), Some(version)) = (number(made.get("assetId")).or(l.id), version) else {
        return Err(format!("Roblox gave no id, or no version: {}", op.write()));
    };
    l.id = Some(id);
    l.version = version;
    l.review = Review::of(made).unwrap_or(Review::Waiting);
    l.operation = None;
    Ok(())
}

/// Roblox made nothing of an upload. The asset it was to be the next version
/// of is as it was, and none of this file's.
pub fn refused(l: &mut Locked, why: String) {
    l.review = Review::Refused;
    l.why = Some(why);
    l.operation = None;
    l.id = None;
    l.version = 1;
}

/// What Roblox says of one upload now, written into `l`. Only a yes takes a
/// refusal back.
pub fn ask_one(l: &mut Locked) -> Result<(), String> {
    settle(l, None, Duration::ZERO)?;
    let (Some(id), None) = (l.id, &l.operation) else {
        return Ok(());
    };
    let path = format!("/assets/v1/assets/{id}/versions/{}", l.version);
    let answer =
        request("GET", &path, &Body::None, "asset:read", patience(USUAL)).map_err(Fail::text)?;
    let says = match answer.status {
        404 => Some(Review::Gone),
        _ => Review::of(&read_answer("GET", &path, &answer)?),
    };
    l.review = match says {
        Some(Review::Gone | Review::Waiting) | None if l.review == Review::Refused => l.review,
        Some(says) => says,
        None if l.review == Review::Waiting => l.review,
        None => return Err(format!("Roblox didn't say whether it approved asset {id}")),
    };
    Ok(())
}

/// A game's own lock, or one of its packages', whose files keep their ids
/// there, so the next game that uses it uploads nothing.
#[derive(Clone)]
pub struct Held<'a> {
    /// The package's folder from the game's, or `""`.
    pub at: &'a str,
    /// A fetched package's: only its maker writes it.
    pub copy: bool,
    pub lock: Lock,
}

/// Asks Roblox about each upload that isn't settled, or with `every` about
/// each that the game gets or Roblox refused, for up to `most`. Each answer is
/// kept at once. Gives a line for each upload that was refused after another
/// took its place; `Err` says of which that are `in_game` Roblox didn't say.
pub fn ask(
    dir: &Path,
    locks: &mut [Held],
    every: bool,
    most: Duration,
    in_game: &dyn Fn(&str, &str) -> bool,
) -> Result<String, String> {
    let started = Instant::now();
    let mut every = every;
    let mut news = String::new();
    loop {
        let (mut waiting, mut wrong) = (false, Vec::new());
        for Held { at, lock, .. } in locks.iter_mut().filter(|h| !h.copy) {
            let at: &str = at;
            let now = newest(&lock.files).filter(|l| in_game(at, &l.file));
            let now: Vec<Locked> = now.cloned().collect();
            for l in lock.files.clone() {
                let mine = now.contains(&l);
                if !l.open() && !(every && (mine || l.review == Review::Refused)) {
                    continue;
                }
                let mut said = l.clone();
                match ask_one(&mut said) {
                    Err(e) if mine => wrong.push(format!("{}: {e}", named(at, &l.file))),
                    _ => {}
                }
                waiting |= mine && said.review == Review::Waiting;
                if said == l {
                    continue;
                }
                change(&dir.join(at), lock, |lock| keep(lock, &said, false))?;
                if !mine && said.review == Review::Refused {
                    news.push_str(&format!(
                        "Roblox refused what {} was before, which counts against the account: {}\n",
                        named(at, &l.file),
                        said.why
                            .unwrap_or_else(|| said.id.map_or(String::new(), page))
                    ));
                }
            }
        }
        every = false;
        if !wrong.is_empty() {
            return Err(format!("{news}{}", wrong.join("\n")));
        }
        if !waiting || started.elapsed() >= most {
            return Ok(news);
        }
        std::thread::sleep(Duration::from_secs(5).min(most));
    }
}

/// A file as the game names it, from its lock's folder.
pub fn named(at: &str, file: &str) -> String {
    match at {
        "" => file.to_string(),
        at => format!("{at}/{file}"),
    }
}

/// A line for each file players don't get, of those that `counts`: `Err` when
/// Roblox refused one or has it no more, which stops everything that would
/// follow.
pub fn told(locks: &[Held], counts: impl Fn(&str, &Locked) -> bool) -> Result<String, String> {
    let (mut waiting, mut ends) = (String::new(), String::new());
    for Held { at, lock, copy } in locks {
        for l in lock.files.iter().filter(|l| counts(at, l)) {
            let file = named(at, &l.file);
            let page = l.id.map_or(String::new(), page);
            let lines = named(at, LOCK);
            match (l.review, &l.why) {
                (Review::Approved, _) => {}
                (Review::Waiting | Review::Draft, _) if *copy => waiting.push_str(&format!(
                    "Roblox had not approved {file} yet when its package was published: \
                     a newer version of the package may bring one that it did\n"
                )),
                (Review::Waiting, _) => waiting.push_str(&format!(
                    "Roblox still looks at {file}, and no player gets it before it says yes: \
                     the next `rivet assets` asks again\n"
                )),
                (Review::Draft, _) => waiting.push_str(&format!(
                    "Roblox keeps {file} as a draft, which loads only in Studio and for no player: \
                     publish {page} in Studio's Asset Manager \
                     (filter Status to Draft, right-click it, Publish)\n"
                )),
                (Review::Refused, Some(why)) if !moderated(why) => {
                    ends.push_str(&format!(
                        "Roblox made nothing of {file}: {why}\n  \
                         If that is about the key or the place and not about the file, \
                         take its lines out of {lines}, and it goes up again\n"
                    ));
                }
                // There is no asset whose review could be asked for again.
                (Review::Refused, Some(why)) => ends.push_str(&format!(
                    "Roblox refused {file}: {why}\n  \
                     After a won appeal, and only then, take its lines out of {lines}\n"
                )),
                (Review::Refused, None) => {
                    ends.push_str(&format!("Roblox refused {file}: {page}\n"));
                }
                (Review::Gone, _) => ends.push_str(&format!(
                    "Roblox no longer has {file}: Roblox took it down, or somebody deleted it\n  \
                     If somebody deleted it, take its lines out of {lines}, and it goes up again\n"
                )),
            }
        }
    }
    match ends.is_empty() {
        true => Ok(waiting),
        false => Err(format!(
            "{ends}Nothing more goes up while such a file is in the game, since each refused one \
             counts against the account: {AFTER_A_REFUSAL}"
        )),
    }
}

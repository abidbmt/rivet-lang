//! `assets.seen`: each picture that somebody looked at, laid flat, before it
//! went up to Roblox. `rivet assets` sends no other.
//!
//! Roblox judges a picture as it lies in the file, not as the game shows it:
//! a body's skin is a bare body, though clothes cover it in the game, and a
//! web address in a corner is a link. Most such pictures lie inside a `.glb`.

use std::path::{Path, PathBuf};

use super::found::Found;
use super::glb::Glb;
use super::roblox::Held;
use super::{Kind, Wanted, hash, sent};

/// The file that keeps what was looked at.
pub const SEEN: &str = "assets.seen";

/// A picture that is to go up: where it lies, and its bytes.
struct Picture {
    at: String,
    bytes: Vec<u8>,
}

/// The pictures that go up with a file: itself, or those inside a model.
fn pictures(w: &Wanted, bytes: Vec<u8>) -> Result<Vec<Picture>, String> {
    let at = |name: &str| format!("{}: {name}", w.path());
    if w.kind == Kind::Image {
        let at = w.path().to_string();
        return Ok(vec![Picture { at, bytes }]);
    }
    if bytes.starts_with(b"glTF") {
        let glb = Glb::read(&bytes).map_err(|e| at(&e))?;
        let all = glb.images().into_iter().enumerate();
        return Ok(all
            .map(|(i, (name, bytes))| Picture {
                at: at(&name.unwrap_or_else(|| format!("picture {}", i + 1))),
                bytes: bytes.to_vec(),
            })
            .collect());
    }
    // A song's cover goes up with the song.
    let jpeg = |b: &[u8]| {
        b.starts_with(&[0xFF, 0xD8, 0xFF]) && matches!(b.get(6..10), Some(b"JFIF" | b"Exif"))
    };
    if (0..bytes.len()).any(|i| bytes[i..].starts_with(b"\x89PNG\r\n") || jpeg(&bytes[i..])) {
        return Err(at(
            "a picture lies inside, as a song's cover does, and it would go up unseen: save the file without it",
        ));
    }
    Ok(Vec::new())
}

/// A web address that is written into a file, beside those that programs
/// write to say how their notes are to be read.
fn address(bytes: &[u8]) -> Option<String> {
    const NOTES: [&str; 5] = [
        "ns.adobe.com",
        "www.w3.org",
        "purl.org",
        "iptc.org",
        "ns.google.com",
    ];
    let starts = |i: &usize| {
        let b = &bytes[*i..bytes.len().min(*i + 8)].to_ascii_lowercase();
        b.starts_with(b"http://") || b.starts_with(b"https://") || b.starts_with(b"www.")
    };
    (0..bytes.len()).filter(starts).find_map(|i| {
        let says = |b: &&u8| b.is_ascii_graphic() && !b"\"'<>\\".contains(b);
        let text: String = bytes[i..]
            .iter()
            .take_while(says)
            .take(100)
            .map(|b| *b as char)
            .collect();
        let named = text.split_once("//").map_or(&text[..], |(_, host)| host);
        let long = named.len() > 5 && named[4..].contains(|c: char| c.is_ascii_alphanumeric());
        (long && !NOTES.iter().any(|n| named.starts_with(n))).then_some(text)
    })
}

fn seen(dir: &Path) -> Vec<String> {
    let text = std::fs::read_to_string(dir.join(SEEN)).unwrap_or_default();
    let lines = text.lines().filter(|l| !l.starts_with('#'));
    lines
        .filter_map(|l| l.split(' ').next())
        .map(str::to_string)
        .collect()
}

/// Each picture that would go up now and that nobody has looked at.
fn unseen(
    dir: &Path,
    found: &Found,
    wanted: &[Wanted],
    locks: &[Held],
) -> Result<Vec<Picture>, String> {
    let known = seen(dir);
    let mut out: Vec<Picture> = Vec::new();
    for w in wanted {
        let Some(file) = found.file(w.path()) else {
            continue;
        };
        let (bytes, h) = sent(w, &dir.join(w.path()), file)?;
        // The same bytes went up before, by this name or another.
        if locks
            .iter()
            .any(|l| l.lock.files.iter().any(|l| l.hash == h))
        {
            continue;
        }
        if let Some(address) = address(&bytes) {
            return Err(format!(
                "nothing is uploaded: a web address is written inside {}, “{address}”. Roblox forbids links in what goes up: save the file again without its notes",
                w.path()
            ));
        }
        for p in pictures(w, bytes)? {
            let h = hash(&p.bytes);
            if !known.contains(&h) && !out.iter().any(|o| o.bytes == p.bytes) {
                out.push(p);
            }
        }
    }
    Ok(out)
}

/// `Err` when a picture would go up that nobody has looked at.
pub fn all(dir: &Path, found: &Found, wanted: &[Wanted], locks: &[Held]) -> Result<(), String> {
    let new = unseen(dir, found, wanted, locks)?;
    if new.is_empty() {
        return Ok(());
    }
    let names: Vec<_> = new.iter().take(12).map(|p| format!("  {}", p.at)).collect();
    let more = match new.len().saturating_sub(12) {
        0 => String::new(),
        n => format!("\n  and {n} more"),
    };
    Err(format!(
        "nothing is uploaded before somebody has looked at each picture as Roblox does, laid flat:\n{}{more}\n`rivet assets {} --look` lays them out",
        names.join("\n"),
        dir.display()
    ))
}

/// The word that stands under the pictures: who read it has opened them.
fn word(new: &[Picture]) -> String {
    let mut all: Vec<String> = new.iter().map(|p| hash(&p.bytes)).collect();
    all.sort();
    hash(all.join(" ").as_bytes())[..6].to_string()
}

fn ending(bytes: &[u8]) -> &'static str {
    match bytes {
        [0x89, b'P', ..] => "png",
        [0xFF, 0xD8, ..] => "jpg",
        [b'B', b'M', ..] => "bmp",
        _ => "tga",
    }
}

/// Lays the pictures that nobody has looked at into a folder, with a page
/// that shows them all, and gives the page.
fn lay(dir: &Path, new: &[Picture]) -> Result<PathBuf, String> {
    // Each game and each set of pictures has a folder of its own. Its name
    // doesn't give away the word, which only the page's end says.
    let name = hash(format!("{} {}", dir.display(), word(new)).as_bytes());
    let to = std::env::temp_dir().join(format!("rivet-look-{}", &name[..6]));
    let write = |name: &str, bytes: &[u8]| {
        std::fs::write(to.join(name), bytes)
            .map_err(|e| format!("{}: {e}", to.join(name).display()))
    };
    std::fs::create_dir_all(&to).map_err(|e| format!("{}: {e}", to.display()))?;
    let mut page = String::from(
        "<!doctype html><meta charset=utf-8><title>What goes up to Roblox</title><style>body{font:16px sans-serif;max-width:1100px;margin:2em auto;background:#ddd}img{max-width:100%;display:block;image-rendering:auto;margin:.3em 0 2em}</style>\n\
         <h1>What goes up to Roblox, laid flat</h1>\n<p>Roblox judges each picture as it lies here, also what the game covers. None may show a bare body or its private parts, an address or the name of a web site, a real firm's sign, hate, drugs or real blood. What a game hides under clothes is painted out in the picture.</p>\n",
    );
    for (i, p) in new.iter().enumerate() {
        let name = format!("{:03}.{}", i + 1, ending(&p.bytes));
        write(&name, &p.bytes)?;
        let at = p.at.replace('&', "&amp;").replace('<', "&lt;");
        let size =
            super::picture_size(&p.bytes).map_or(String::new(), |(w, h)| format!(", {w} by {h}"));
        page.push_str(&match ending(&p.bytes) {
            "tga" => format!("<p>{}. {at}{size}: a browser shows no .tga, so open <a href={name}>{name}</a> itself</p>\n", i + 1),
            _ => format!("<p>{}. {at}{size}</p><img src={name}>\n", i + 1),
        });
    }
    page.push_str(&format!(
        "<p>All looked at? The word is <code>{}</code></p>\n",
        word(new)
    ));
    write("look.html", page.as_bytes())?;
    Ok(to.join("look.html"))
}

/// `rivet assets <project> --look`.
pub fn look(dir: &Path) -> Result<String, String> {
    let (found, wanted) = game(dir)?;
    let new = unseen(dir, &found, &wanted, &super::locks_of(dir, &found)?)?;
    if new.is_empty() {
        return Ok("every picture that would go up was looked at\n".into());
    }
    Ok(format!(
        "{} that nobody has looked at. Look at each in\n  {}\nand then say the word at its end: rivet assets {} --seen <word>\n",
        match new.len() {
            1 => "one picture".to_string(),
            n => format!("{n} pictures"),
        },
        lay(dir, &new)?.display(),
        dir.display()
    ))
}

/// `rivet assets <project> --seen <word>`: writes down that somebody has
/// looked at the pictures that the last `--look` laid out.
pub fn say(dir: &Path, said: &str) -> Result<String, String> {
    let (found, wanted) = game(dir)?;
    let new = unseen(dir, &found, &wanted, &super::locks_of(dir, &found)?)?;
    if new.is_empty() {
        return Ok("every picture that would go up was looked at\n".into());
    }
    if said != word(&new) {
        return Err(format!(
            "`{said}` isn't the word under the pictures that are there now: `rivet assets {} --look` lays them out, and the word stands at the page's end",
            dir.display()
        ));
    }
    let at = dir.join(SEEN);
    let mut text = std::fs::read_to_string(&at).unwrap_or_else(|_| {
        "# Written by rivet: each picture that somebody looked at, laid flat, before it went up. Keep it beside assets.lock.\n".into()
    });
    for p in &new {
        text.push_str(&format!("{} {}\n", hash(&p.bytes), p.at));
    }
    std::fs::write(&at, text).map_err(|e| format!("{}: {e}", at.display()))?;
    Ok(format!("{SEEN} says that {} were looked at\n", new.len()))
}

fn game(dir: &Path) -> Result<(std::sync::Arc<Found>, Vec<Wanted>), String> {
    let file = crate::project::load(dir)?;
    let wanted = super::wanted(&file)?;
    Ok((file.found.clone().unwrap_or_default(), wanted))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn addresses_are_found_and_programs_notes_arent() {
        let says = |text: &str| address(text.as_bytes());
        assert_eq!(
            says("\0\x01made at http://example.org/skins \0").as_deref(),
            Some("http://example.org/skins")
        );
        assert_eq!(
            says("see WWW.Example.org").as_deref(),
            Some("WWW.Example.org")
        );
        assert_eq!(
            says("xmlns:x=\"http://ns.adobe.com/xap/1.0/\" http://www.w3.org/1999/02/22"),
            None
        );
        assert_eq!(says("www.\0 http:// nothing"), None);
    }

    #[test]
    fn a_songs_cover_doesnt_go_up_unseen() {
        let song = Wanted {
            key: "song.mp3".into(),
            kind: Kind::Sound,
        };
        let with =
            |b: &[u8]| pictures(&song, [&[0u8; 40][..], b, &[1; 40]].concat()).map(|p| p.len());
        assert_eq!(with(b"nothing"), Ok(0));
        assert!(with(b"\x89PNG\r\n\x1a\n").is_err());
        assert!(with(b"\xFF\xD8\xFF\xE0\0\x10JFIF").is_err());
    }
}

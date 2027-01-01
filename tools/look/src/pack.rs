//! A game in one file: this program, and behind its last byte all that the game needs, as `tools/window.py` packs it. Whoever
//! starts it gets the game unpacked once into a folder of their own, and the window on it.

use std::io::{Read, Seek, SeekFrom};
use std::path::{Path, PathBuf};

/// The last bytes of such a file. Before them stand 16 letters that are another for each pack, and how long it is.
const LAST: &[u8; 8] = b"ANVILONE";
const TAIL: usize = 8 + 16 + 8;

/// The folder of the pack that this program carries, if it carries one.
pub fn unpacked() -> Result<Option<PathBuf>, String> {
    let own = std::env::current_exe().map_err(|e| e.to_string())?;
    opened(&own, &home()).map_err(|e| format!("The game couldn't be unpacked: {e}"))
}

/// Where a program of this user may keep things.
fn home() -> PathBuf {
    let own = ["ANVIL_HOME", "LOCALAPPDATA", "XDG_CACHE_HOME"].into_iter();
    let own = own.filter_map(std::env::var_os).next();
    own.map_or_else(std::env::temp_dir, PathBuf::from)
        .join("Anvil")
}

fn opened(file: &Path, home: &Path) -> std::io::Result<Option<PathBuf>> {
    let mut file = std::fs::File::open(file)?;
    let mut tail = [0; TAIL];
    if file.seek(SeekFrom::End(-(TAIL as i64))).is_err() {
        return Ok(None);
    }
    file.read_exact(&mut tail)?;
    if &tail[24..] != LAST {
        return Ok(None);
    }
    let long = u64::from_le_bytes(tail[16..24].try_into().expect("eight"));
    let to = home.join(&*String::from_utf8_lossy(&tail[..16]));
    // Written last, so a half unpacked one is done again.
    let whole = to.join("whole");
    if whole.exists() {
        return Ok(Some(to));
    }
    file.seek(SeekFrom::End(-((TAIL as u64 + long) as i64)))?;
    let mut all = flate2::read::ZlibDecoder::new(std::io::BufReader::new(file.take(long)));
    let mut eight = [0; 8];
    while all.read_exact(&mut eight[..4]).is_ok() {
        let mut name = vec![0; u32::from_le_bytes(eight[..4].try_into().expect("four")) as usize];
        all.read_exact(&mut name)?;
        all.read_exact(&mut eight)?;
        let name = String::from_utf8_lossy(&name).into_owned();
        // It writes into its own folder and nowhere else.
        let inside = Path::new(&name)
            .components()
            .all(|part| matches!(part, std::path::Component::Normal(_)));
        if !inside {
            return Err(std::io::Error::other(format!("a file named {name}")));
        }
        let path = to.join(&name);
        std::fs::create_dir_all(path.parent().expect("it lies in the folder"))?;
        let size = u64::from_le_bytes(eight);
        let wrote = std::io::copy(
            &mut all.by_ref().take(size),
            &mut std::fs::File::create(&path)?,
        )?;
        if wrote != size {
            return Err(std::io::Error::other(format!("{name} isn't whole")));
        }
    }
    std::fs::write(whole, "")?;
    Ok(Some(to))
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Write;

    fn packed(files: &[(&str, &[u8])]) -> Vec<u8> {
        let mut all = flate2::write::ZlibEncoder::new(vec![], flate2::Compression::fast());
        for (name, bytes) in files {
            all.write_all(&(name.len() as u32).to_le_bytes()).unwrap();
            all.write_all(name.as_bytes()).unwrap();
            all.write_all(&(bytes.len() as u64).to_le_bytes()).unwrap();
            all.write_all(bytes).unwrap();
        }
        let all = all.finish().unwrap();
        let long = (all.len() as u64).to_le_bytes();
        [b"the program", &all[..], b"farm-0123456789a", &long, LAST].concat()
    }

    #[test]
    fn a_pack_comes_out_as_it_went_in() {
        let at = std::env::temp_dir().join(format!("anvil-pack-{}", std::process::id()));
        std::fs::create_dir_all(&at).unwrap();
        let one = at.join("one");
        std::fs::write(&one, packed(&[("a.txt", b"first"), ("in/b.txt", b"")])).unwrap();
        let to = opened(&one, &at).unwrap().expect("it carries one");
        assert_eq!(std::fs::read(to.join("a.txt")).unwrap(), b"first");
        assert_eq!(std::fs::read(to.join("in/b.txt")).unwrap(), b"");
        // A second start finds it there.
        std::fs::write(to.join("a.txt"), "changed").unwrap();
        opened(&one, &at).unwrap();
        assert_eq!(std::fs::read(to.join("a.txt")).unwrap(), b"changed");
        // Nothing is written outside of it, and a program without a pack is none.
        std::fs::write(&one, packed(&[("../c.txt", b"no")])).unwrap();
        std::fs::remove_file(to.join("whole")).unwrap();
        assert!(opened(&one, &at).is_err());
        assert!(!at.join("c.txt").exists());
        std::fs::write(&one, [0; 99]).unwrap();
        assert!(opened(&one, &at).unwrap().is_none());
        std::fs::remove_dir_all(at).unwrap();
    }
}

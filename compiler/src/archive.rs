//! Roblox Archives (`.rbx`): a place file and the content kept beside it, in
//! one ZIP file. Read from the spec, create.roblox.com/docs/format/rbx, and
//! the announcement, devforum.roblox.com/t/5027517 (both read 2026-12-14).
//! From mid-January 2027 Roblox saves places to the cloud as archives, so the
//! test place downloads as one.
//!
//! ```text
//! place.rbx                 ZIP, every entry STORED (no compression)
//! ├── manifest.jsonl        {"kind":"header","version":1,"digestAlgorithm":"blake3-128"}
//! │                         {"kind":"package","type":"place","place":"Place.rbxl"}
//! │                         {"kind":"content","path":"Place.rbxl","objectDigest":"1d60…"}
//! │                         {"kind":"content","objectDigest":"f3ea…"}
//! ├── objects/1d60…         the place file's own bytes, named by their digest
//! └── objects/f3ea…         a script's source, which the place file names
//! ```
//!
//! `read` checks everything the spec asks a reader to check, and keeps every
//! record and object it does not need, so `write` gives the archive back with
//! only the place changed. The spec leaves the digest names unwritten; a Rojo
//! maintainer gave them in the announcement's thread, `sha-256` and
//! `blake3-128`, and the owner's test place saved from Studio (2026-12-14)
//! uses `blake3-128`, lowercase. In that place file a script's `Source` has
//! property type 0x82 instead of a string: 25 bytes, `01`, the source's
//! 16-byte digest, then its length as a little-endian u64.

use std::collections::{BTreeMap, HashSet};

/// Every ZIP file starts with a local file header.
const MAGIC: &[u8] = b"PK\x03\x04";
/// The spec's longest entry path.
const MAX_PATH: usize = 128;
/// More entries than any place needs; a guard against a file made to exhaust.
const MAX_ENTRIES: usize = 1_000_000;
const MANIFEST: &str = "manifest.jsonl";
const OBJECTS: &str = "objects/";

/// Whether the bytes are an archive rather than a place file: a place file
/// starts with `<roblox`, an archive with a ZIP header.
pub fn is_archive(bytes: &[u8]) -> bool {
    bytes.starts_with(MAGIC)
}

/// How an archive names its objects.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Algorithm {
    Sha256,
    /// BLAKE3's first 16 bytes.
    Blake3_128,
}

impl Algorithm {
    /// The names the header may give, compared without case, `-` or `_`.
    fn parse(name: &str) -> Option<Algorithm> {
        let plain: String = name
            .chars()
            .filter(|c| *c != '-' && *c != '_')
            .flat_map(char::to_lowercase)
            .collect();
        match plain.as_str() {
            "sha256" => Some(Algorithm::Sha256),
            "blake3128" => Some(Algorithm::Blake3_128),
            _ => None,
        }
    }

    pub fn name(self) -> &'static str {
        match self {
            Algorithm::Sha256 => "sha-256",
            Algorithm::Blake3_128 => "blake3-128",
        }
    }

    /// The digest of some bytes, in lowercase hex.
    pub fn digest(self, bytes: &[u8]) -> String {
        match self {
            Algorithm::Sha256 => hex(&sha256(bytes)),
            Algorithm::Blake3_128 => hex(&blake3(bytes)[..16]),
        }
    }
}

/// A place archive: its place file, and everything else it holds, kept as read.
#[derive(Clone, Debug)]
pub struct Archive {
    pub algorithm: Algorithm,
    header: Json,
    package: Json,
    /// The place file's path in the package, such as `Place.rbxl`.
    pub place_path: String,
    /// The place file's bytes: binary or XML, as the archive held it.
    pub place: Vec<u8>,
    /// Every content record, in order, the place's among them.
    content: Vec<Json>,
    /// Objects by digest, lowercase.
    objects: BTreeMap<String, Vec<u8>>,
    /// Entries that are neither the manifest nor an object, kept as they are.
    others: Vec<(String, Vec<u8>)>,
}

impl Archive {
    /// A new archive holding one place file, its digests BLAKE3's, as Studio
    /// writes them.
    pub fn new(place: Vec<u8>) -> Archive {
        let algorithm = Algorithm::Blake3_128;
        let place_path = if place.starts_with(b"<roblox!") {
            "Place.rbxl"
        } else {
            "Place.rbxlx"
        };
        let str = |s: &str| Json::Str(s.to_string());
        Archive {
            algorithm,
            header: Json::Obj(vec![
                ("kind".into(), str("header")),
                ("version".into(), Json::Num("1".into())),
                ("digestAlgorithm".into(), str(algorithm.name())),
            ]),
            package: Json::Obj(vec![
                ("kind".into(), str("package")),
                ("type".into(), str("place")),
                ("place".into(), str(place_path)),
            ]),
            place_path: place_path.to_string(),
            content: vec![Json::Obj(vec![
                ("kind".into(), str("content")),
                ("path".into(), str(place_path)),
                ("objectDigest".into(), str("")),
            ])],
            place,
            objects: BTreeMap::new(),
            others: Vec::new(),
        }
    }

    /// An object's bytes, by its digest in hex.
    pub fn object(&self, digest: &str) -> Option<&[u8]> {
        self.objects
            .get(&digest.to_ascii_lowercase())
            .map(Vec::as_slice)
    }

    /// How many objects the archive holds besides the place file. Studio keeps
    /// each script's source as one, which the place file names by digest.
    pub fn outside(&self) -> usize {
        self.objects.len()
    }

    /// The archive's bytes: the manifest, then every object a record names,
    /// with the place's record naming the place as it is now.
    pub fn write(&self) -> Result<Vec<u8>, String> {
        let place_digest = self.algorithm.digest(&self.place);
        let mut objects = self.objects.clone();
        objects.insert(place_digest.clone(), self.place.clone());
        let mut manifest = String::new();
        manifest.push_str(&self.header.write());
        manifest.push('\n');
        manifest.push_str(&self.package.write());
        manifest.push('\n');
        let mut named = Vec::new();
        for record in &self.content {
            let mut record = record.clone();
            if record.get_str("path") == Some(self.place_path.as_str()) {
                record.set("objectDigest", Json::Str(place_digest.clone()));
            }
            if let Some(d) = record.get_str("objectDigest") {
                named.push(d.to_ascii_lowercase());
            }
            manifest.push_str(&record.write());
            manifest.push('\n');
        }
        let mut entries: Vec<(String, &[u8])> = vec![(MANIFEST.to_string(), manifest.as_bytes())];
        let mut seen = HashSet::new();
        for d in &named {
            if seen.insert(d.clone()) {
                entries.push((format!("{OBJECTS}{d}"), &objects[d]));
            }
        }
        for (name, bytes) in &self.others {
            entries.push((name.clone(), bytes));
        }
        zip_write(&entries)
    }
}

/// Reads an archive and checks it as the spec's "Validation" asks: a STORED
/// ZIP, a manifest of a header, a package, then content records, valid and
/// unique paths, and every object present and matching its digest.
pub fn read(bytes: &[u8]) -> Result<Archive, String> {
    let entries = zip_read(bytes)?;
    let mut manifest = None;
    let mut files: BTreeMap<String, Vec<u8>> = BTreeMap::new();
    let mut others = Vec::new();
    for (name, data) in entries {
        if name == MANIFEST {
            manifest = Some(data);
        } else if let Some(digest) = name.strip_prefix(OBJECTS) {
            if !digest.is_empty() {
                files.insert(digest.to_ascii_lowercase(), data);
            }
        } else if !name.ends_with('/') {
            others.push((name, data));
        }
    }
    let manifest = manifest.ok_or("the archive has no manifest.jsonl")?;
    let text = std::str::from_utf8(&manifest).map_err(|_| "manifest.jsonl is not UTF-8")?;
    let mut records = Vec::new();
    for (i, line) in text.split('\n').enumerate() {
        let line = line.trim_end_matches('\r');
        if line.trim().is_empty() {
            continue;
        }
        let record =
            Json::parse(line).map_err(|e| format!("manifest.jsonl line {}: {e}", i + 1))?;
        if !matches!(record, Json::Obj(_)) {
            return Err(format!(
                "manifest.jsonl line {}: a record is an object",
                i + 1
            ));
        }
        records.push(record);
    }
    let mut records = records.into_iter();
    let header = records.next().ok_or("manifest.jsonl is empty")?;
    if header.get_str("kind") != Some("header") {
        return Err("manifest.jsonl must start with the header record".into());
    }
    match header.get("version") {
        Some(Json::Num(n)) if n == "1" => {}
        Some(v) => {
            return Err(format!(
                "archive version {} is not one Rivet reads (1)",
                v.write()
            ));
        }
        None => return Err("the header has no version".into()),
    }
    let name = header
        .get_str("digestAlgorithm")
        .ok_or("the header names no digestAlgorithm")?;
    let algorithm = Algorithm::parse(name).ok_or_else(|| {
        format!("digest algorithm `{name}` is not one Rivet reads (sha-256, blake3-128)")
    })?;
    let package = records.next().ok_or("the manifest has no package record")?;
    if package.get_str("kind") != Some("package") {
        return Err("the record after the header must be the package".into());
    }
    match package.get_str("type") {
        Some("place") => {}
        Some(other) => return Err(format!("the archive holds a {other}, not a place")),
        None => return Err("the package record has no type".into()),
    }
    let place_path = package
        .get_str("place")
        .ok_or("the package names no place file")?
        .to_string();
    let content: Vec<Json> = records.collect();
    let mut paths = HashSet::new();
    let mut place_digest = None;
    for record in &content {
        let at = || format!("content record {}", record.write());
        if record.get_str("kind") != Some("content") {
            return Err(format!(
                "{}: after the package every record is content",
                at()
            ));
        }
        let path = match record.get("path") {
            None => None,
            Some(Json::Str(p)) => {
                check_path(p).map_err(|e| format!("{}: {e}", at()))?;
                if !paths.insert(p.clone()) {
                    return Err(format!("{}: the path `{p}` is named twice", at()));
                }
                Some(p.as_str())
            }
            Some(_) => return Err(format!("{}: path is a string", at())),
        };
        let digest = match record.get("objectDigest") {
            None => None,
            Some(Json::Str(d)) => {
                let d = d.to_ascii_lowercase();
                if !files.contains_key(&d) {
                    return Err(format!("{}: no object {OBJECTS}{d} in the archive", at()));
                }
                Some(d)
            }
            Some(_) => return Err(format!("{}: objectDigest is a string", at())),
        };
        match record.get("asset") {
            None => {}
            Some(asset @ Json::Obj(_)) => {
                let whole = |v: Option<&Json>| matches!(v, Some(Json::Num(n)) if n.bytes().all(|b| b.is_ascii_digit()));
                if !whole(asset.get("id")) {
                    return Err(format!("{}: an asset's id is a whole number", at()));
                }
                if asset.get("version").is_some() && !whole(asset.get("version")) {
                    return Err(format!("{}: an asset's version is a whole number", at()));
                }
                if !matches!(asset.get("tag"), None | Some(Json::Str(_))) {
                    return Err(format!("{}: an asset's tag is a string", at()));
                }
            }
            Some(_) => return Err(format!("{}: asset is an object", at())),
        }
        if digest.is_none() && record.get("asset").is_none() {
            return Err(format!("{}: names neither an object nor an asset", at()));
        }
        if !matches!(record.get("metadata"), None | Some(Json::Obj(_))) {
            return Err(format!("{}: metadata is an object", at()));
        }
        if path == Some(place_path.as_str()) {
            place_digest = digest;
        }
    }
    for (digest, data) in &files {
        if algorithm.digest(data) != *digest {
            return Err(format!(
                "{OBJECTS}{digest} does not match its {} digest",
                algorithm.name()
            ));
        }
    }
    let place_digest = place_digest.ok_or_else(|| {
        format!("the package's place, `{place_path}`, has no content record with an object")
    })?;
    let place = files[&place_digest].clone();
    // The place goes back in as it is written; its old object stays only if
    // another record names it.
    let named: HashSet<String> = content
        .iter()
        .filter(|r| r.get_str("path") != Some(place_path.as_str()))
        .filter_map(|r| r.get_str("objectDigest").map(str::to_ascii_lowercase))
        .collect();
    files.retain(|d, _| named.contains(d));
    Ok(Archive {
        algorithm,
        header,
        package,
        place_path,
        place,
        content,
        objects: files,
        others,
    })
}

/// A path in the package or the ZIP: `/` between names, none empty, `.` or `..`.
fn check_path(path: &str) -> Result<(), String> {
    if path.is_empty() || path.contains('\\') || path.contains('\0') {
        return Err(format!("`{path}` is not a valid path"));
    }
    let trimmed = path.strip_suffix('/').unwrap_or(path);
    if trimmed
        .split('/')
        .any(|part| part.is_empty() || part == "." || part == "..")
    {
        return Err(format!("`{path}` is not a valid path"));
    }
    Ok(())
}

// ---- ZIP, STORED entries only -------------------------------------------

fn u16_at(b: &[u8], at: usize) -> Option<u16> {
    Some(u16::from_le_bytes(b.get(at..at + 2)?.try_into().ok()?))
}

fn u32_at(b: &[u8], at: usize) -> Option<u32> {
    Some(u32::from_le_bytes(b.get(at..at + 4)?.try_into().ok()?))
}

fn u64_at(b: &[u8], at: usize) -> Option<u64> {
    Some(u64::from_le_bytes(b.get(at..at + 8)?.try_into().ok()?))
}

/// Every entry of a ZIP file, by its central directory, ZIP64 included.
fn zip_read(b: &[u8]) -> Result<Vec<(String, Vec<u8>)>, String> {
    let bad = |what: &str| format!("the archive is not a valid ZIP file: {what}");
    // The end of central directory record: 22 bytes and a comment of at most 65,535.
    let lowest = b.len().saturating_sub(22 + 0xFFFF);
    let eocd = (lowest..=b.len().saturating_sub(22))
        .rev()
        .find(|&i| u32_at(b, i) == Some(0x0605_4b50))
        .ok_or_else(|| bad("no end of central directory"))?;
    let field16 = |o| u16_at(b, eocd + o).unwrap_or(0);
    let field32 = |o| u32_at(b, eocd + o).unwrap_or(0);
    if field16(4) != 0 || field16(6) != 0 {
        return Err(bad("split over several disks"));
    }
    let mut count = field16(10) as u64;
    let mut cd_size = field32(12) as u64;
    let mut cd_at = field32(16) as u64;
    if count == 0xFFFF || cd_size == 0xFFFF_FFFF || cd_at == 0xFFFF_FFFF {
        let locator = eocd
            .checked_sub(20)
            .ok_or_else(|| bad("no ZIP64 locator"))?;
        if u32_at(b, locator) != Some(0x0706_4b50) {
            return Err(bad("no ZIP64 locator"));
        }
        let at = u64_at(b, locator + 8).ok_or_else(|| bad("ZIP64 locator cut off"))? as usize;
        if u32_at(b, at) != Some(0x0606_4b50) {
            return Err(bad("no ZIP64 end of central directory"));
        }
        count = u64_at(b, at + 32).ok_or_else(|| bad("ZIP64 record cut off"))?;
        cd_size = u64_at(b, at + 40).ok_or_else(|| bad("ZIP64 record cut off"))?;
        cd_at = u64_at(b, at + 48).ok_or_else(|| bad("ZIP64 record cut off"))?;
    }
    if count as usize > MAX_ENTRIES {
        return Err(bad("too many entries"));
    }
    if cd_at
        .checked_add(cd_size)
        .is_none_or(|end| end > b.len() as u64)
    {
        return Err(bad("central directory past the end"));
    }
    let mut at = cd_at as usize;
    let mut names = HashSet::new();
    let mut entries = Vec::new();
    for _ in 0..count {
        if u32_at(b, at) != Some(0x0201_4b50) {
            return Err(bad("central directory entry missing"));
        }
        let get16 = |o| u16_at(b, at + o).ok_or_else(|| bad("entry cut off"));
        let get32 = |o| u32_at(b, at + o).ok_or_else(|| bad("entry cut off"));
        let flags = get16(8)?;
        let method = get16(10)?;
        let crc = get32(16)?;
        let mut csize = get32(20)? as u64;
        let mut size = get32(24)? as u64;
        let name_len = get16(28)? as usize;
        let extra_len = get16(30)? as usize;
        let comment_len = get16(32)? as usize;
        let mut local = get32(42)? as u64;
        let name = b
            .get(at + 46..at + 46 + name_len)
            .ok_or_else(|| bad("entry name cut off"))?;
        let name = std::str::from_utf8(name)
            .map_err(|_| bad("an entry's name is not UTF-8"))?
            .to_string();
        let extra = b
            .get(at + 46 + name_len..at + 46 + name_len + extra_len)
            .ok_or_else(|| bad("entry extra field cut off"))?;
        // ZIP64's extra field holds, in order, each value its 32-bit field could not.
        let mut e = 0;
        while e + 4 <= extra.len() {
            let id = u16_at(extra, e).unwrap_or(0);
            let len = u16_at(extra, e + 2).unwrap_or(0) as usize;
            if id == 0x0001 {
                let mut o = e + 4;
                for v in [&mut size, &mut csize, &mut local] {
                    if *v == 0xFFFF_FFFF {
                        *v = u64_at(extra, o).ok_or_else(|| bad("ZIP64 field cut off"))?;
                        o += 8;
                    }
                }
            }
            e += 4 + len;
        }
        at += 46 + name_len + extra_len + comment_len;
        if flags & 1 != 0 {
            return Err(bad(&format!("`{name}` is encrypted")));
        }
        if method != 0 || csize != size {
            return Err(format!(
                "the archive's entry `{name}` is compressed; Roblox Archives store every entry as it is"
            ));
        }
        if name.chars().count() > MAX_PATH {
            return Err(format!(
                "the archive's entry `{name}` is longer than {MAX_PATH} characters"
            ));
        }
        check_path(&name).map_err(|e| format!("the archive's entry {e}"))?;
        if !names.insert(name.clone()) {
            return Err(format!("the archive's entry `{name}` is there twice"));
        }
        let local = local as usize;
        if u32_at(b, local) != Some(0x0403_4b50) {
            return Err(bad(&format!("no local header for `{name}`")));
        }
        let lname = u16_at(b, local + 26).unwrap_or(0) as usize;
        let lextra = u16_at(b, local + 28).unwrap_or(0) as usize;
        let start = local + 30 + lname + lextra;
        let data = start
            .checked_add(size as usize)
            .and_then(|end| b.get(start..end))
            .ok_or_else(|| bad(&format!("`{name}` runs past the end")))?;
        if crc32(data) != crc {
            return Err(bad(&format!("`{name}` fails its CRC-32")));
        }
        entries.push((name, data.to_vec()));
    }
    Ok(entries)
}

/// A ZIP file of STORED entries, in the order given. The time is always
/// 1980-01-01, so the same input writes the same bytes.
fn zip_write(entries: &[(String, &[u8])]) -> Result<Vec<u8>, String> {
    const DATE: u16 = (1 << 5) | 1; // 1980-01-01
    const UTF8: u16 = 1 << 11;
    let too_big = || "the archive is over 4 GB, past what Rivet writes".to_string();
    let mut out = Vec::new();
    let mut central = Vec::new();
    for (name, data) in entries {
        let offset = u32::try_from(out.len()).map_err(|_| too_big())?;
        let size = u32::try_from(data.len()).map_err(|_| too_big())?;
        let crc = crc32(data);
        let name_len = u16::try_from(name.len()).map_err(|_| too_big())?;
        let common = |v: &mut Vec<u8>| {
            v.extend_from_slice(&10u16.to_le_bytes()); // version needed: 1.0, stored
            v.extend_from_slice(&UTF8.to_le_bytes());
            v.extend_from_slice(&0u16.to_le_bytes()); // stored
            v.extend_from_slice(&0u16.to_le_bytes()); // time
            v.extend_from_slice(&DATE.to_le_bytes());
            v.extend_from_slice(&crc.to_le_bytes());
            v.extend_from_slice(&size.to_le_bytes());
            v.extend_from_slice(&size.to_le_bytes());
            v.extend_from_slice(&name_len.to_le_bytes());
            v.extend_from_slice(&0u16.to_le_bytes()); // extra
        };
        out.extend_from_slice(&0x0403_4b50u32.to_le_bytes());
        common(&mut out);
        out.extend_from_slice(name.as_bytes());
        out.extend_from_slice(data);
        central.extend_from_slice(&0x0201_4b50u32.to_le_bytes());
        central.extend_from_slice(&20u16.to_le_bytes()); // made by: 2.0
        common(&mut central);
        central.extend_from_slice(&0u16.to_le_bytes()); // comment
        central.extend_from_slice(&0u16.to_le_bytes()); // disk
        central.extend_from_slice(&0u16.to_le_bytes()); // internal attributes
        central.extend_from_slice(&0u32.to_le_bytes()); // external attributes
        central.extend_from_slice(&offset.to_le_bytes());
        central.extend_from_slice(name.as_bytes());
    }
    let cd_at = u32::try_from(out.len()).map_err(|_| too_big())?;
    let cd_size = u32::try_from(central.len()).map_err(|_| too_big())?;
    let count = u16::try_from(entries.len()).map_err(|_| too_big())?;
    out.extend_from_slice(&central);
    out.extend_from_slice(&0x0605_4b50u32.to_le_bytes());
    out.extend_from_slice(&0u16.to_le_bytes());
    out.extend_from_slice(&0u16.to_le_bytes());
    out.extend_from_slice(&count.to_le_bytes());
    out.extend_from_slice(&count.to_le_bytes());
    out.extend_from_slice(&cd_size.to_le_bytes());
    out.extend_from_slice(&cd_at.to_le_bytes());
    out.extend_from_slice(&0u16.to_le_bytes());
    Ok(out)
}

/// ZIP's CRC-32 (the reflected 0xEDB88320 polynomial).
pub fn crc32(data: &[u8]) -> u32 {
    const TABLE: [u32; 256] = {
        let mut table = [0u32; 256];
        let mut i = 0;
        while i < 256 {
            let mut c = i as u32;
            let mut k = 0;
            while k < 8 {
                c = if c & 1 != 0 {
                    0xEDB8_8320 ^ (c >> 1)
                } else {
                    c >> 1
                };
                k += 1;
            }
            table[i] = c;
            i += 1;
        }
        table
    };
    let mut c = 0xFFFF_FFFFu32;
    for &byte in data {
        c = TABLE[((c ^ byte as u32) & 0xFF) as usize] ^ (c >> 8);
    }
    !c
}

pub fn hex(bytes: &[u8]) -> String {
    bytes.iter().map(|b| format!("{b:02x}")).collect()
}

// ---- SHA-256 (FIPS 180-4) ------------------------------------------------

const SHA256_IV: [u32; 8] = [
    0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
];

pub fn sha256(data: &[u8]) -> [u8; 32] {
    const K: [u32; 64] = [
        0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4,
        0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe,
        0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f,
        0x4a7484aa, 0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7,
        0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc,
        0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
        0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116,
        0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
        0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7,
        0xc67178f2,
    ];
    let mut h = SHA256_IV;
    let mut padded = data.to_vec();
    padded.push(0x80);
    while padded.len() % 64 != 56 {
        padded.push(0);
    }
    padded.extend_from_slice(&((data.len() as u64) * 8).to_be_bytes());
    for block in padded.as_chunks::<64>().0 {
        let mut w = [0u32; 64];
        for i in 0..16 {
            w[i] = u32::from_be_bytes(block[i * 4..i * 4 + 4].try_into().unwrap());
        }
        for i in 16..64 {
            let s0 = w[i - 15].rotate_right(7) ^ w[i - 15].rotate_right(18) ^ (w[i - 15] >> 3);
            let s1 = w[i - 2].rotate_right(17) ^ w[i - 2].rotate_right(19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16]
                .wrapping_add(s0)
                .wrapping_add(w[i - 7])
                .wrapping_add(s1);
        }
        let [mut a, mut b, mut c, mut d, mut e, mut f, mut g, mut hh] = h;
        for i in 0..64 {
            let s1 = e.rotate_right(6) ^ e.rotate_right(11) ^ e.rotate_right(25);
            let ch = (e & f) ^ (!e & g);
            let t1 = hh
                .wrapping_add(s1)
                .wrapping_add(ch)
                .wrapping_add(K[i])
                .wrapping_add(w[i]);
            let s0 = a.rotate_right(2) ^ a.rotate_right(13) ^ a.rotate_right(22);
            let maj = (a & b) ^ (a & c) ^ (b & c);
            let t2 = s0.wrapping_add(maj);
            hh = g;
            g = f;
            f = e;
            e = d.wrapping_add(t1);
            d = c;
            c = b;
            b = a;
            a = t1.wrapping_add(t2);
        }
        for (x, y) in h.iter_mut().zip([a, b, c, d, e, f, g, hh]) {
            *x = x.wrapping_add(y);
        }
    }
    let mut out = [0u8; 32];
    for (i, word) in h.iter().enumerate() {
        out[i * 4..i * 4 + 4].copy_from_slice(&word.to_be_bytes());
    }
    out
}

// ---- BLAKE3 (the BLAKE3 paper, 2020), the plain hash mode ---------------

const CHUNK_START: u32 = 1;
const CHUNK_END: u32 = 2;
const PARENT: u32 = 4;
const ROOT: u32 = 8;

fn blake3_compress(
    cv: &[u32; 8],
    block: &[u32; 16],
    counter: u64,
    len: u32,
    flags: u32,
) -> [u32; 16] {
    const PERMUTE: [usize; 16] = [2, 6, 3, 10, 7, 0, 4, 13, 1, 11, 12, 5, 9, 14, 15, 8];
    fn g(s: &mut [u32; 16], a: usize, b: usize, c: usize, d: usize, x: u32, y: u32) {
        s[a] = s[a].wrapping_add(s[b]).wrapping_add(x);
        s[d] = (s[d] ^ s[a]).rotate_right(16);
        s[c] = s[c].wrapping_add(s[d]);
        s[b] = (s[b] ^ s[c]).rotate_right(12);
        s[a] = s[a].wrapping_add(s[b]).wrapping_add(y);
        s[d] = (s[d] ^ s[a]).rotate_right(8);
        s[c] = s[c].wrapping_add(s[d]);
        s[b] = (s[b] ^ s[c]).rotate_right(7);
    }
    let mut s = [
        cv[0],
        cv[1],
        cv[2],
        cv[3],
        cv[4],
        cv[5],
        cv[6],
        cv[7],
        SHA256_IV[0],
        SHA256_IV[1],
        SHA256_IV[2],
        SHA256_IV[3],
        counter as u32,
        (counter >> 32) as u32,
        len,
        flags,
    ];
    let mut m = *block;
    for round in 0..7 {
        g(&mut s, 0, 4, 8, 12, m[0], m[1]);
        g(&mut s, 1, 5, 9, 13, m[2], m[3]);
        g(&mut s, 2, 6, 10, 14, m[4], m[5]);
        g(&mut s, 3, 7, 11, 15, m[6], m[7]);
        g(&mut s, 0, 5, 10, 15, m[8], m[9]);
        g(&mut s, 1, 6, 11, 12, m[10], m[11]);
        g(&mut s, 2, 7, 8, 13, m[12], m[13]);
        g(&mut s, 3, 4, 9, 14, m[14], m[15]);
        if round < 6 {
            m = PERMUTE.map(|i| m[i]);
        }
    }
    for i in 0..8 {
        s[i] ^= s[i + 8];
        s[i + 8] ^= cv[i];
    }
    s
}

fn first8(w: [u32; 16]) -> [u32; 8] {
    w[..8].try_into().unwrap()
}

fn words(bytes: &[u8]) -> [u32; 16] {
    let mut padded = [0u8; 64];
    padded[..bytes.len()].copy_from_slice(bytes);
    std::array::from_fn(|i| u32::from_le_bytes(padded[i * 4..i * 4 + 4].try_into().unwrap()))
}

/// The input of the last compression of a node, held so the root can add ROOT.
struct Node {
    cv: [u32; 8],
    block: [u32; 16],
    counter: u64,
    len: u32,
    flags: u32,
}

impl Node {
    fn chaining_value(&self) -> [u32; 8] {
        first8(blake3_compress(
            &self.cv,
            &self.block,
            self.counter,
            self.len,
            self.flags,
        ))
    }

    fn parent(left: [u32; 8], right: [u32; 8]) -> Node {
        let mut block = [0u32; 16];
        block[..8].copy_from_slice(&left);
        block[8..].copy_from_slice(&right);
        Node {
            cv: SHA256_IV,
            block,
            counter: 0,
            len: 64,
            flags: PARENT,
        }
    }

    /// A chunk of up to 1,024 bytes, all but its last block compressed.
    fn chunk(chunk: &[u8], counter: u64) -> Node {
        let blocks: Vec<&[u8]> = if chunk.is_empty() {
            vec![chunk]
        } else {
            chunk.chunks(64).collect()
        };
        let mut cv = SHA256_IV;
        let last = blocks.len() - 1;
        for (i, block) in blocks[..last].iter().enumerate() {
            let flags = if i == 0 { CHUNK_START } else { 0 };
            cv = first8(blake3_compress(&cv, &words(block), counter, 64, flags));
        }
        let start = if last == 0 { CHUNK_START } else { 0 };
        Node {
            cv,
            block: words(blocks[last]),
            counter,
            len: blocks[last].len() as u32,
            flags: start | CHUNK_END,
        }
    }
}

/// BLAKE3's 32-byte hash.
pub fn blake3(data: &[u8]) -> [u8; 32] {
    let chunks: Vec<&[u8]> = if data.is_empty() {
        vec![data]
    } else {
        data.chunks(1024).collect()
    };
    let last = chunks.len() - 1;
    // Each finished chunk joins the stack, merging pairs as the chunk count's low bits say.
    let mut stack: Vec<[u32; 8]> = Vec::new();
    for (i, chunk) in chunks[..last].iter().enumerate() {
        let mut cv = Node::chunk(chunk, i as u64).chaining_value();
        let mut total = i as u64 + 1;
        while total & 1 == 0 {
            cv = Node::parent(stack.pop().unwrap(), cv).chaining_value();
            total >>= 1;
        }
        stack.push(cv);
    }
    let mut node = Node::chunk(chunks[last], last as u64);
    while let Some(left) = stack.pop() {
        node = Node::parent(left, node.chaining_value());
    }
    let out = blake3_compress(
        &node.cv,
        &node.block,
        node.counter,
        node.len,
        node.flags | ROOT,
    );
    let mut bytes = [0u8; 32];
    for (i, w) in out[..8].iter().enumerate() {
        bytes[i * 4..i * 4 + 4].copy_from_slice(&w.to_le_bytes());
    }
    bytes
}

// ---- JSON, as much as the manifest needs ----------------------------------

/// A JSON value. Objects keep their keys in order and numbers keep their
/// text, so a record written back reads as it was.
#[derive(Clone, Debug, PartialEq)]
enum Json {
    Null,
    Bool(bool),
    Num(String),
    Str(String),
    Arr(Vec<Json>),
    Obj(Vec<(String, Json)>),
}

impl Json {
    fn get(&self, key: &str) -> Option<&Json> {
        match self {
            Json::Obj(fields) => fields.iter().find(|(k, _)| k == key).map(|(_, v)| v),
            _ => None,
        }
    }

    fn get_str(&self, key: &str) -> Option<&str> {
        match self.get(key) {
            Some(Json::Str(s)) => Some(s),
            _ => None,
        }
    }

    fn set(&mut self, key: &str, value: Json) {
        if let Json::Obj(fields) = self {
            match fields.iter_mut().find(|(k, _)| k == key) {
                Some(field) => field.1 = value,
                None => fields.push((key.to_string(), value)),
            }
        }
    }

    fn write(&self) -> String {
        let mut out = String::new();
        self.write_to(&mut out);
        out
    }

    fn write_to(&self, out: &mut String) {
        match self {
            Json::Null => out.push_str("null"),
            Json::Bool(b) => out.push_str(if *b { "true" } else { "false" }),
            Json::Num(n) => out.push_str(n),
            Json::Str(s) => write_string(s, out),
            Json::Arr(items) => {
                out.push('[');
                for (i, v) in items.iter().enumerate() {
                    if i > 0 {
                        out.push(',');
                    }
                    v.write_to(out);
                }
                out.push(']');
            }
            Json::Obj(fields) => {
                out.push('{');
                for (i, (k, v)) in fields.iter().enumerate() {
                    if i > 0 {
                        out.push(',');
                    }
                    write_string(k, out);
                    out.push(':');
                    v.write_to(out);
                }
                out.push('}');
            }
        }
    }

    fn parse(text: &str) -> Result<Json, String> {
        let mut p = JsonParser {
            b: text.as_bytes(),
            at: 0,
        };
        let v = p.value(0)?;
        p.space();
        if p.at != p.b.len() {
            return Err(format!("unexpected text at byte {}", p.at));
        }
        Ok(v)
    }
}

fn write_string(s: &str, out: &mut String) {
    out.push('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out.push('"');
}

struct JsonParser<'a> {
    b: &'a [u8],
    at: usize,
}

impl JsonParser<'_> {
    fn space(&mut self) {
        while matches!(self.b.get(self.at), Some(b' ' | b'\t' | b'\r' | b'\n')) {
            self.at += 1;
        }
    }

    fn err<T>(&self, what: &str) -> Result<T, String> {
        Err(format!("{what} at byte {}", self.at))
    }

    fn eat(&mut self, word: &str) -> bool {
        if self.b[self.at..].starts_with(word.as_bytes()) {
            self.at += word.len();
            true
        } else {
            false
        }
    }

    fn value(&mut self, depth: usize) -> Result<Json, String> {
        if depth > 64 {
            return self.err("nested too deeply");
        }
        self.space();
        match self.b.get(self.at) {
            None => self.err("unexpected end"),
            Some(b'{') => {
                self.at += 1;
                let mut fields = Vec::new();
                self.space();
                if self.eat("}") {
                    return Ok(Json::Obj(fields));
                }
                loop {
                    self.space();
                    if self.b.get(self.at) != Some(&b'"') {
                        return self.err("expected a key");
                    }
                    let key = self.string()?;
                    self.space();
                    if !self.eat(":") {
                        return self.err("expected `:`");
                    }
                    let value = self.value(depth + 1)?;
                    if fields.iter().any(|(k, _)| *k == key) {
                        return self.err(&format!("the key `{key}` twice"));
                    }
                    fields.push((key, value));
                    self.space();
                    if self.eat("}") {
                        return Ok(Json::Obj(fields));
                    }
                    if !self.eat(",") {
                        return self.err("expected `,` or `}`");
                    }
                }
            }
            Some(b'[') => {
                self.at += 1;
                let mut items = Vec::new();
                self.space();
                if self.eat("]") {
                    return Ok(Json::Arr(items));
                }
                loop {
                    items.push(self.value(depth + 1)?);
                    self.space();
                    if self.eat("]") {
                        return Ok(Json::Arr(items));
                    }
                    if !self.eat(",") {
                        return self.err("expected `,` or `]`");
                    }
                }
            }
            Some(b'"') => Ok(Json::Str(self.string()?)),
            Some(b't') if self.eat("true") => Ok(Json::Bool(true)),
            Some(b'f') if self.eat("false") => Ok(Json::Bool(false)),
            Some(b'n') if self.eat("null") => Ok(Json::Null),
            Some(b'-' | b'0'..=b'9') => {
                let start = self.at;
                self.eat("-");
                let digits = |p: &mut Self| {
                    let s = p.at;
                    while matches!(p.b.get(p.at), Some(b'0'..=b'9')) {
                        p.at += 1;
                    }
                    p.at > s
                };
                if !digits(self) {
                    return self.err("expected a digit");
                }
                if self.eat(".") && !digits(self) {
                    return self.err("expected a digit");
                }
                if matches!(self.b.get(self.at), Some(b'e' | b'E')) {
                    self.at += 1;
                    if !self.eat("+") {
                        self.eat("-");
                    }
                    if !digits(self) {
                        return self.err("expected a digit");
                    }
                }
                Ok(Json::Num(
                    String::from_utf8_lossy(&self.b[start..self.at]).into_owned(),
                ))
            }
            Some(_) => self.err("unexpected character"),
        }
    }

    fn string(&mut self) -> Result<String, String> {
        self.at += 1;
        let mut out = String::new();
        loop {
            let start = self.at;
            while !matches!(self.b.get(self.at), None | Some(b'"' | b'\\')) {
                if self.b[self.at] < 0x20 {
                    return self.err("a control character in a string");
                }
                self.at += 1;
            }
            out.push_str(std::str::from_utf8(&self.b[start..self.at]).map_err(|e| e.to_string())?);
            match self.b.get(self.at) {
                None => return self.err("a string runs to the end"),
                Some(b'"') => {
                    self.at += 1;
                    return Ok(out);
                }
                _ => {}
            }
            self.at += 1;
            let c = match self.b.get(self.at) {
                Some(b'"') => '"',
                Some(b'\\') => '\\',
                Some(b'/') => '/',
                Some(b'b') => '\u{8}',
                Some(b'f') => '\u{c}',
                Some(b'n') => '\n',
                Some(b'r') => '\r',
                Some(b't') => '\t',
                Some(b'u') => {
                    let unit = |p: &Self, at: usize| -> Option<u32> {
                        let h = std::str::from_utf8(p.b.get(at..at + 4)?).ok()?;
                        u32::from_str_radix(h, 16).ok()
                    };
                    let hi = unit(self, self.at + 1).ok_or("a bad \\u escape")?;
                    self.at += 4;
                    let code = if (0xD800..0xDC00).contains(&hi) {
                        let lo = (self.b.get(self.at + 1..self.at + 3) == Some(b"\\u"))
                            .then(|| unit(self, self.at + 3))
                            .flatten()
                            .filter(|lo| (0xDC00..0xE000).contains(lo))
                            .ok_or("a lone surrogate in a \\u escape")?;
                        self.at += 6;
                        0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00)
                    } else {
                        hi
                    };
                    char::from_u32(code).ok_or("a bad \\u escape")?
                }
                _ => return self.err("a bad escape"),
            };
            out.push(c);
            self.at += 1;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn json_reads_and_writes_back() {
        let line = r#"{"kind":"content","path":"Scripts/Main.luau","asset":{"id":1818,"version":3},"metadata":{"a":[1.5e3,true,null,"é😀\n"]}}"#;
        let v = Json::parse(line).unwrap();
        assert_eq!(v.get_str("path"), Some("Scripts/Main.luau"));
        assert_eq!(Json::parse(&v.write()).unwrap(), v);
        assert!(Json::parse(r#"{"a":1,"a":2}"#).is_err());
        assert!(Json::parse(r#"{"a":1} x"#).is_err());
    }
}

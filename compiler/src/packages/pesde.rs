//! pesde's registry: its index, a git repository of one TOML file per
//! package, and its API, which sends a version's files as a `.tar.gz`. Read
//! as pesde 0.7.6 reads them (`src/source/pesde/`, tag
//! `v0.7.6+registry.0.2.4`, read 2026-12-14). A package is named
//! `pesde:scope/name`, so it never mixes with Wally's of the same name.
//!
//! ```text
//! index/outerfaith/format_number      ["0.1.0 roblox"]
//!                                     ["0.1.0 roblox".target]
//!                                     environment = "roblox"
//!                                     lib = "src/init.luau"
//!                                     build_files = ["src"]
//!                                     ["0.1.0 roblox".dependencies]
//!                                     Signal = [{ wally = "wally#sleitnick/signal", version = "^2" }, "standard"]
//! ```
//!
//! Only a version for Roblox counts: target `roblox`, or `roblox_server`,
//! which only the server may hold. A package's own dependencies are put in
//! a `roblox_packages` folder inside it, as pesde puts them, so its own
//! requires find them unchanged.

use std::path::Path;

use super::Release;
use super::semver::{Req, Version};
use super::toml::{self, Doc};

/// The prefix that names a package of pesde's registry.
pub const PREFIX: &str = "pesde:";

/// Where a pesde package's own dependencies go, inside it.
pub const DEPS_FOLDER: &str = "roblox_packages";

/// pesde's index, as raw files. `$ANVIL_PESDE` points the index and the API
/// at another address, for the tests' stand-in server.
fn index_base() -> String {
    match std::env::var("ANVIL_PESDE") {
        Ok(b) if !b.is_empty() => format!("{}/index", b.trim_end_matches('/')),
        _ => "https://raw.githubusercontent.com/pesde-pkg/index/main".into(),
    }
}

/// The indexes pesde's own index allows its packages to name: itself, by
/// its new and old addresses (the old one is the same repository, renamed),
/// and Wally's (`config.toml`, read 2026-12-14).
fn is_pesde_index(url: &str) -> bool {
    let u = url
        .trim_end_matches('/')
        .trim_end_matches(".git")
        .to_lowercase();
    u == "https://github.com/pesde-pkg/index" || u == "https://github.com/daimond113/pesde-index"
}

fn is_wally_index(url: &str) -> bool {
    let u = url
        .trim_end_matches('/')
        .trim_end_matches(".git")
        .to_lowercase();
    u == "https://github.com/upliftgames/wally-index"
}

/// The API's address and the form of its download address, from the
/// index's `config.toml`, read once.
fn config() -> Result<(String, String), String> {
    use std::sync::OnceLock;
    static CONFIG: OnceLock<Result<(String, String), String>> = OnceLock::new();
    CONFIG
        .get_or_init(|| {
            let url = format!("{}/config.toml", index_base());
            let answer = crate::cloud::send("GET", &url, &crate::cloud::Body::None, None)?;
            if answer.status != 200 {
                return Err(format!(
                    "pesde's index answered {} for its config",
                    answer.status
                ));
            }
            let doc =
                toml::document(&answer.text()).map_err(|e| format!("pesde's config.toml: {e}"))?;
            let api = doc
                .str("api")
                .ok_or("pesde's config.toml names no `api`")?
                .trim_end_matches('/')
                .to_string();
            let download = doc
                .str("download")
                .unwrap_or(
                    "{API_URL}/v1/packages/{PACKAGE}/{PACKAGE_VERSION}/{PACKAGE_TARGET}/archive",
                )
                .to_string();
            Ok((api, download))
        })
        .clone()
}

/// Every version of `pesde:scope/name` for Roblox in pesde's index.
pub fn fetch_index(name: &str) -> Result<Vec<Release>, String> {
    let bare = name.strip_prefix(PREFIX).unwrap_or(name);
    let url = format!("{}/{bare}", index_base());
    let answer = crate::cloud::send("GET", &url, &crate::cloud::Body::None, None)?;
    match answer.status {
        200 => parse_index(&answer.text()).map_err(|e| format!("pesde's index for {bare}: {e}")),
        404 => Err(format!("pesde's registry has no package `{bare}`")),
        s => Err(format!("pesde's index answered {s} for {bare}")),
    }
}

/// pesde's index file for a package: a table per version and target.
pub fn parse_index(text: &str) -> Result<Vec<Release>, String> {
    let doc = toml::document(text)?;
    let Doc::Table(entries) = doc else {
        return Ok(Vec::new());
    };
    let mut out: Vec<Release> = Vec::new();
    for (key, entry) in &entries {
        let Some((version, target)) = key.split_once(' ') else {
            continue;
        };
        let realm = match target {
            "roblox" => "shared",
            "roblox_server" => "server",
            _ => continue,
        };
        let version = Version::parse(version)?;
        if entry.get("yanked") == Some(&Doc::Bool(true)) {
            continue;
        }
        let mut deps = Vec::new();
        if let Some(Doc::Table(list)) = entry.get("dependencies") {
            for (alias, spec) in list {
                // `[{ name = ..., version = ... }, "standard"]`.
                let (spec, kind) = match spec {
                    Doc::Arr(parts) if parts.len() == 2 => (&parts[0], &parts[1]),
                    _ => return Err(format!("`{alias}` is not `[{{...}}, kind]`")),
                };
                if *kind == Doc::Str("dev".into()) {
                    continue;
                }
                let req = Req::parse(spec.str("version").unwrap_or("*"))?;
                let index = spec.str("index").unwrap_or("");
                let dep = if let Some(w) = spec.str("wally") {
                    if !index.is_empty() && !is_wally_index(index) {
                        return Err(format!(
                            "`{alias}` comes from {index}, an index Anvil doesn't read"
                        ));
                    }
                    w.strip_prefix("wally#").unwrap_or(w).to_lowercase()
                } else if let Some(n) = spec.str("name") {
                    if !index.is_empty() && !is_pesde_index(index) {
                        return Err(format!(
                            "`{alias}` comes from {index}, an index Anvil doesn't read"
                        ));
                    }
                    if let Some(t) = spec.str("target")
                        && t != "roblox"
                        && t != "roblox_server"
                    {
                        return Err(format!("`{alias}` is for {t}, not Roblox"));
                    }
                    format!("{PREFIX}{n}")
                } else {
                    return Err(format!(
                        "`{alias}` comes from a source Anvil doesn't read (git or a workspace)"
                    ));
                };
                let server = spec.str("target") == Some("roblox_server");
                deps.push((alias.clone(), dep, req, server));
            }
        }
        // A version for both: the one every side can hold.
        if let Some(i) = out.iter().position(|r| r.version == version) {
            if realm == "shared" {
                out[i] = Release {
                    version,
                    realm: realm.into(),
                    deps,
                };
            }
            continue;
        }
        out.push(Release {
            version,
            realm: realm.into(),
            deps,
        });
    }
    Ok(out)
}

/// A version's files, as pesde's registry sends them: a `.tar.gz`.
pub fn download(name: &str, version: &Version, realm: &str) -> Result<Vec<u8>, String> {
    let bare = name.strip_prefix(PREFIX).unwrap_or(name);
    let (api, form) = config()?;
    let target = if realm == "server" {
        "roblox_server"
    } else {
        "roblox"
    };
    let url = form
        .replace("{API_URL}", &api)
        .replace("{PACKAGE}", &bare.replace('/', "%2F"))
        .replace(
            "{PACKAGE_VERSION}",
            &version.to_string().replace('+', "%2B"),
        )
        .replace("{PACKAGE_TARGET}", target);
    let to = std::env::temp_dir().join(format!(
        "anvil-{}-{}.tar.gz",
        std::process::id(),
        bare.replace('/', "_")
    ));
    let answer = crate::cloud::get_following(&url, &to)?;
    let bytes = std::fs::read(&to).unwrap_or_default();
    let _ = std::fs::remove_file(&to);
    if answer.status != 200 {
        return Err(format!(
            "pesde's registry answered {} for {bare}@{version}",
            answer.status
        ));
    }
    Ok(bytes)
}

/// The files of a `.tar.gz` (or of a `.tar`, when the download was already
/// unzipped on the way), by path.
pub fn tar_entries(data: &[u8], limit: usize) -> Result<Vec<(String, Vec<u8>)>, String> {
    let tar = if data.starts_with(&[0x1f, 0x8b]) {
        gunzip(data, limit)?
    } else {
        data.to_vec()
    };
    let mut out = Vec::new();
    let mut at = 0;
    let mut long_name: Option<String> = None;
    while at + 512 <= tar.len() {
        let h = &tar[at..at + 512];
        if h.iter().all(|&b| b == 0) {
            break;
        }
        let field = |from: usize, len: usize| {
            let f = &h[from..from + len];
            let end = f.iter().position(|&b| b == 0).unwrap_or(len);
            String::from_utf8_lossy(&f[..end]).into_owned()
        };
        let size_text = field(124, 12);
        let size = usize::from_str_radix(size_text.trim(), 8)
            .map_err(|_| "a tar entry whose size is not a number")?;
        let kind = h[156];
        let body_at = at + 512;
        let body = tar
            .get(body_at..body_at + size)
            .ok_or("a tar entry runs past the end")?;
        at = body_at + size.div_ceil(512) * 512;
        let mut name = field(0, 100);
        let prefix = field(345, 155);
        if &h[257..262] == b"ustar" && !prefix.is_empty() {
            name = format!("{prefix}/{name}");
        }
        if let Some(n) = long_name.take() {
            name = n;
        }
        match kind {
            // GNU's long name, for the entry after it.
            b'L' => {
                let end = body.iter().position(|&b| b == 0).unwrap_or(body.len());
                long_name = Some(String::from_utf8_lossy(&body[..end]).into_owned());
                continue;
            }
            // A pax header: `path` gives the next entry's name.
            b'x' => {
                let text = String::from_utf8_lossy(body);
                for line in text.lines() {
                    if let Some((_, kv)) = line.split_once(' ')
                        && let Some(p) = kv.strip_prefix("path=")
                    {
                        long_name = Some(p.to_string());
                    }
                }
                continue;
            }
            b'0' | 0 | b'7' => {}
            // Folders, links and the like hold no file.
            _ => continue,
        }
        let name = name.trim_start_matches("./").to_string();
        if name.starts_with('/')
            || name.contains('\\')
            || name.split('/').any(|p| p == "..")
            || name.contains(':')
        {
            return Err(format!("a file `{name}` outside the package"));
        }
        if name.is_empty() || name.ends_with('/') {
            continue;
        }
        out.push((name, body.to_vec()));
    }
    Ok(out)
}

/// The bytes a gzip file holds (RFC 1952).
fn gunzip(data: &[u8], limit: usize) -> Result<Vec<u8>, String> {
    if data.len() < 18 || data[2] != 8 {
        return Err("not a gzip file Anvil reads".into());
    }
    let flags = data[3];
    let mut at = 10;
    if flags & 4 != 0 {
        let n = u16::from_le_bytes([data[at], data[at + 1]]) as usize;
        at += 2 + n;
    }
    for bit in [8, 16] {
        if flags & bit != 0 {
            while *data.get(at).ok_or("a gzip header with no end")? != 0 {
                at += 1;
            }
            at += 1;
        }
    }
    if flags & 2 != 0 {
        at += 2;
    }
    let body = data.get(at..).ok_or("a gzip header with no end")?;
    let out = super::inflate::inflate(body, limit)?;
    let n = data.len();
    let crc = u32::from_le_bytes([data[n - 8], data[n - 7], data[n - 6], data[n - 5]]);
    if crate::archive::crc32(&out) != crc {
        return Err("a gzip file that fails its check".into());
    }
    Ok(out)
}

/// What a pesde package's own `pesde.toml` says goes to Roblox: the file or
/// folder its code starts in, and the files and folders that make its
/// instances. None for a package that isn't pesde's.
pub fn manifest(dir: &Path) -> Result<Option<(String, Vec<String>)>, String> {
    let path = dir.join("pesde.toml");
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(None);
    };
    let doc = toml::document(&text).map_err(|e| format!("pesde.toml: {e}"))?;
    let target = doc.get("target").ok_or("pesde.toml names no target")?;
    let lib = target
        .str("lib")
        .ok_or("pesde.toml's target has no `lib`: it is not a library")?
        .to_string();
    let build = match target.get("build_files") {
        Some(Doc::Arr(files)) => files
            .iter()
            .filter_map(|f| match f {
                Doc::Str(s) => Some(s.clone()),
                _ => None,
            })
            .collect(),
        _ => Vec::new(),
    };
    Ok(Some((lib, build)))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_an_index_file() {
        let r = parse_index(
            "[\"0.1.0 roblox\"]\nlicense = \"MIT\"\n[\"0.1.0 roblox\".target]\nenvironment = \"roblox\"\nlib = \"src/init.luau\"\n[\"0.1.0 roblox\".dependencies]\nSignal = [{ wally = \"wally#sleitnick/signal\", version = \"^2.0.1\", index = \"https://github.com/UpliftGames/wally-index\" }, \"standard\"]\nPack = [{ name = \"miagobble/value_packer\", version = \"^1.0.0\", index = \"https://github.com/pesde-pkg/index\", target = \"roblox\" }, \"standard\"]\nrojo = [{ name = \"pesde/rojo\", version = \"^7\", target = \"lune\" }, \"dev\"]\n[\"0.1.0 lune\"]\n[\"0.1.0 lune\".target]\nenvironment = \"lune\"\n[\"0.2.0 roblox_server\"]\n[\"0.2.0 roblox_server\".target]\nenvironment = \"roblox_server\"\n",
        )
        .unwrap();
        assert_eq!(r.len(), 2);
        assert_eq!(r[0].version.to_string(), "0.1.0");
        assert_eq!(r[0].realm, "shared");
        let deps: Vec<&str> = r[0].deps.iter().map(|d| d.1.as_str()).collect();
        assert_eq!(deps, ["sleitnick/signal", "pesde:miagobble/value_packer"]);
        assert_eq!(r[1].realm, "server");
    }
}

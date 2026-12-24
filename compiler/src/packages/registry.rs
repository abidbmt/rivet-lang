//! Rivet's own registries, where `rivet publish` puts a Rivet package and
//! `rivet add rivet:scope/name` finds it: a git repository, or a folder,
//! laid out as plain files, as crater's are (decisions.md, 2026-12-15).
//!
//! ```text
//! rivet-registry.toml            marks the registry
//! abid/shapes/index.toml         a [[release]] for each version: its number and hash
//! abid/shapes/0.1.0/lib.rivet    the package's files, as published
//! abid/shapes/0.1.0/rivet.toml
//! ```
//!
//! A game names its registry in `rivet.toml`, `[registry] rivet = "..."`,
//! and so does a package, which publishes there. A git registry is cloned
//! into Rivet's cache, and fetched again when `rivet add`, `rivet publish`
//! or `rivet outdated` asks what is in it; a build reads only `packages/`.
//! A version, once published, never changes: its files' hash is in the
//! index, and `rivet.lock` keeps it.

use std::path::{Path, PathBuf};

use super::semver::Version;
use super::toml;

/// How `rivet.toml` names a package of a Rivet registry: `rivet:abid/shapes`.
pub const PREFIX: &str = "rivet:";

/// The file that marks a folder or repository as a Rivet registry.
pub const MARK: &str = "rivet-registry.toml";

const INDEX: &str = "index.toml";

/// One version of a package, as the registry's index lists it.
#[derive(Debug, Clone, PartialEq)]
pub struct Release {
    pub version: Version,
    /// The BLAKE3 of its files (`files_hash`), in hex.
    pub blake3: String,
}

/// A registry, where Rivet can read its files.
pub struct Registry {
    /// As `rivet.toml` names it, a folder made whole.
    pub address: String,
    /// The folder, or the clone of the repository in Rivet's cache.
    pub root: PathBuf,
    git: bool,
}

/// Whether an address names a git repository rather than a folder.
pub fn is_git(address: &str) -> bool {
    address.contains("://") || address.starts_with("git@")
}

/// The registry a project names in its `rivet.toml`, a folder made whole
/// from the project's own; `None` when it names none.
pub fn named(dir: &Path) -> Result<Option<String>, String> {
    let path = dir.join(super::MANIFEST);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(None);
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let mut found = None;
    for t in toml::parse(&text).map_err(at)? {
        if t.name != "registry" || t.array {
            continue;
        }
        for (k, v, line) in &t.entries {
            if k != "rivet" {
                return Err(at(format!(
                    "line {line}: `[registry]` names Rivet's own registry, `rivet = \"...\"`"
                )));
            }
            let toml::Val::Str(s) = v else {
                return Err(at(format!(
                    "line {line}: `{k}` takes the registry's git address or folder, in quotes"
                )));
            };
            found = Some(whole(dir, s));
        }
    }
    Ok(found)
}

/// A folder's address made whole from `dir`; a git address as it is.
fn whole(dir: &Path, address: &str) -> String {
    if is_git(address) {
        return address.to_string();
    }
    let p = super::resolve_path(dir, address);
    p.canonicalize().unwrap_or(p).display().to_string()
}

/// Where Rivet keeps what it fetched: `$RIVET_CACHE`, else the system's
/// cache folder.
pub fn cache() -> Result<PathBuf, String> {
    if let Some(c) = std::env::var_os("RIVET_CACHE") {
        return Ok(PathBuf::from(c));
    }
    if cfg!(windows)
        && let Some(local) = std::env::var_os("LOCALAPPDATA")
    {
        return Ok(PathBuf::from(local).join("Rivet").join("cache"));
    }
    if let Some(x) = std::env::var_os("XDG_CACHE_HOME") {
        return Ok(PathBuf::from(x).join("rivet"));
    }
    let home = std::env::var_os("HOME")
        .or_else(|| std::env::var_os("USERPROFILE"))
        .ok_or("no home folder for Rivet's cache: set RIVET_CACHE")?;
    Ok(PathBuf::from(home).join(".cache").join("rivet"))
}

/// Runs the system's `git` in `at`, giving what it printed.
fn git(args: &[&str], at: &Path) -> Result<String, String> {
    let out = std::process::Command::new("git")
        .current_dir(at)
        .args(args)
        .output()
        .map_err(|e| format!("could not run git, which Rivet reads registries with: {e}"))?;
    if !out.status.success() {
        return Err(format!(
            "git {}: {}",
            args.join(" "),
            String::from_utf8_lossy(&out.stderr).trim()
        ));
    }
    Ok(String::from_utf8_lossy(&out.stdout).trim().to_string())
}

/// Opens the registry at `address`. A git registry is cloned the first
/// time, and fetched again when `fresh`. With `make`, a folder or an empty
/// repository becomes a registry; otherwise one without the mark is an
/// error.
pub fn open(
    address: &str,
    fresh: bool,
    make: bool,
    log: &mut dyn FnMut(&str),
) -> Result<Registry, String> {
    let reg = if is_git(address) {
        let root = cache()?
            .join("registries")
            .join(&crate::archive::hex(&crate::archive::blake3(address.as_bytes()))[..16]);
        if !root.join(".git").is_dir() {
            fetched_now(address);
            log(&format!("fetching the registry {address}"));
            let _ = std::fs::remove_dir_all(&root);
            std::fs::create_dir_all(&root).map_err(|e| format!("{}: {e}", root.display()))?;
            // Files as published, byte for byte: their hash is checked, so
            // Git for Windows must not turn `\n` into `\r\n`.
            git(
                &[
                    "clone",
                    "--quiet",
                    "--config",
                    "core.autocrlf=false",
                    address,
                    ".",
                ],
                &root,
            )?;
        } else if fresh && fetched_now(address) {
            log(&format!("fetching the registry {address}"));
            git(&["fetch", "--quiet", "origin"], &root)?;
            // An empty repository has nothing to follow yet.
            if git(&["rev-parse", "--verify", "--quiet", "@{u}"], &root).is_ok() {
                git(&["reset", "--quiet", "--hard", "@{u}"], &root)?;
            }
        }
        Registry {
            address: address.to_string(),
            root,
            git: true,
        }
    } else {
        Registry {
            address: address.to_string(),
            root: PathBuf::from(address),
            git: false,
        }
    };
    if !reg.root.join(MARK).is_file() {
        let empty = std::fs::read_dir(&reg.root)
            .map(|d| {
                d.flatten()
                    .all(|e| e.file_name().to_string_lossy().starts_with('.'))
            })
            .unwrap_or(true);
        if !(make && empty) {
            return Err(format!(
                "{address} is not a Rivet registry: it has no {MARK}{}",
                if make { ", and holds other files" } else { "" }
            ));
        }
        std::fs::create_dir_all(&reg.root).map_err(|e| format!("{address}: {e}"))?;
        std::fs::write(
            reg.root.join(MARK),
            "# A Rivet registry: `rivet publish` puts packages here, and `rivet add rivet:scope/name` takes them.\n",
        )
        .map_err(|e| format!("{address}: {e}"))?;
    }
    Ok(reg)
}

/// Whether `address` is fetched now: once a run, however many times `rivet
/// add` and the install after it open it.
fn fetched_now(address: &str) -> bool {
    static FETCHED: std::sync::Mutex<Vec<String>> = std::sync::Mutex::new(Vec::new());
    let mut fetched = FETCHED.lock().unwrap();
    if fetched.iter().any(|a| a == address) {
        return false;
    }
    fetched.push(address.to_string());
    true
}

/// A registry package's name, `scope/name`, checked.
pub fn check_name(name: &str) -> Result<(), String> {
    let ok = |s: &str| {
        !s.is_empty()
            && s.chars()
                .all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '-' || c == '_')
    };
    match name.split_once('/') {
        Some((scope, n)) if ok(scope) && ok(n) => Ok(()),
        _ => Err(format!(
            "`{name}` is not a package's name: give `scope/name`, in lowercase letters, digits, `-` and `_`"
        )),
    }
}

impl Registry {
    /// Every version of `name` the registry holds, oldest first.
    pub fn releases(&self, name: &str) -> Result<Vec<Release>, String> {
        let path = self.root.join(name).join(INDEX);
        let Ok(text) = std::fs::read_to_string(&path) else {
            return Err(format!(
                "the registry {} has no package `{name}`",
                self.address
            ));
        };
        let at = |e: String| format!("{name}'s index in {}: {e}", self.address);
        let mut out = Vec::new();
        for t in toml::parse(&text).map_err(at)? {
            if t.name != "release" {
                continue;
            }
            let need = |k: &str| {
                t.str(k)
                    .map(str::to_string)
                    .ok_or_else(|| at(format!("line {}: no `{k}`", t.line)))
            };
            out.push(Release {
                version: Version::parse(&need("version")?).map_err(at)?,
                blake3: need("blake3")?,
            });
        }
        out.sort_by(|a, b| a.version.cmp(&b.version));
        Ok(out)
    }

    /// Puts one published version's files into `to`, which then holds them
    /// alone, and checks them against the index's hash.
    pub fn fetch(&self, name: &str, release: &Release, to: &Path) -> Result<(), String> {
        let from = self.root.join(name).join(release.version.to_string());
        super::copy_rivet(&from, to)?;
        let got = files_hash(to)?;
        if got != release.blake3 {
            return Err(format!(
                "{name} {} in {} is not the version that was published: its files' hash is {got}, and the index says {}",
                release.version, self.address, release.blake3
            ));
        }
        Ok(())
    }
}

/// The BLAKE3 of a Rivet package's files, in hex: each file's path from the
/// package, `/` between folders, then its length and its bytes, in the
/// paths' order.
pub fn files_hash(dir: &Path) -> Result<String, String> {
    let mut files = Vec::new();
    super::rivet_package_files(dir, dir, &mut files)?;
    let mut named: Vec<(String, PathBuf)> = files
        .into_iter()
        .map(|p| {
            let key = p
                .components()
                .map(|c| c.as_os_str().to_string_lossy().into_owned())
                .collect::<Vec<_>>()
                .join("/");
            (key, p)
        })
        .collect();
    named.sort();
    let mut all = Vec::new();
    for (key, p) in named {
        let bytes = std::fs::read(dir.join(&p)).map_err(|e| format!("{}: {e}", p.display()))?;
        all.extend_from_slice(key.as_bytes());
        all.push(0);
        all.extend_from_slice(&(bytes.len() as u64).to_le_bytes());
        all.extend_from_slice(&bytes);
    }
    Ok(crate::archive::hex(&crate::archive::blake3(&all)))
}

/// A package's `[package]`: its name and version.
pub fn package_of(dir: &Path) -> Result<(String, Version), String> {
    let path = dir.join(super::MANIFEST);
    let text = std::fs::read_to_string(&path).map_err(|_| {
        format!(
            "{}: no {}, which names the package and its version:\n\n[package]\nname = \"scope/name\"\nversion = \"0.1.0\"",
            dir.display(),
            super::MANIFEST
        )
    })?;
    let at = |e: String| format!("{}: {e}", path.display());
    for t in toml::parse(&text).map_err(at)? {
        if t.name == "package" && !t.array {
            let name = t
                .str("name")
                .ok_or_else(|| at("`[package]` has no `name = \"scope/name\"`".into()))?;
            check_name(name).map_err(at)?;
            let version = t
                .str("version")
                .ok_or_else(|| at("`[package]` has no `version = \"0.1.0\"`".into()))?;
            return Ok((name.to_string(), Version::parse(version).map_err(at)?));
        }
    }
    Err(at(
        "no `[package]` with the package's `name` and `version`".into()
    ))
}

/// `rivet publish <package>`: checks the package, then puts it in the
/// registry its `rivet.toml` names, as a version that never changes.
pub fn publish(dir: &Path, log: &mut dyn FnMut(&str)) -> Result<String, String> {
    if !dir.join("lib.rivet").is_file() {
        return Err(format!(
            "{}: no lib.rivet, so not a Rivet package",
            dir.display()
        ));
    }
    if dir.join("main.rivet").is_file() {
        return Err(format!(
            "{} is a game (it has main.rivet): `rivet publish <game> <place id>` publishes a place",
            dir.display()
        ));
    }
    let (name, version) = package_of(dir)?;
    let address = named(dir)?.ok_or_else(|| {
        format!(
            "{}: name the registry to publish to in {}:\n\n[registry]\nrivet = \"https://github.com/you/rivet-packages.git\"",
            dir.display(),
            super::MANIFEST
        )
    })?;
    for w in super::read_manifest(dir)? {
        if matches!(w.source, super::Source::Path(_) | super::Source::Git { .. }) {
            return Err(format!(
                "{name} names `{}` by {}: a published package names its packages by registry, so it builds anywhere",
                w.alias,
                if matches!(w.source, super::Source::Path(_)) {
                    "folder"
                } else {
                    "git address"
                }
            ));
        }
    }
    check(dir, log)?;
    let reg = open(&address, true, true, log)?;
    let mut tries = 0;
    loop {
        put(&reg, dir, &name, &version)?;
        if !reg.git {
            break;
        }
        git(&["add", "--all"], &reg.root)?;
        git(
            &["commit", "--quiet", "-m", &format!("{name} {version}")],
            &reg.root,
        )?;
        match git(&["push", "--quiet", "-u", "origin", "HEAD"], &reg.root) {
            Ok(_) => break,
            // Someone published first: take theirs, then put this one again.
            Err(e) if tries == 0 => {
                tries += 1;
                log(&format!(
                    "the registry changed while publishing ({e}); again"
                ));
                git(&["fetch", "--quiet", "origin"], &reg.root)?;
                git(&["reset", "--quiet", "--hard", "@{u}"], &reg.root)?;
            }
            Err(e) => {
                git(&["reset", "--quiet", "--hard", "@{u}"], &reg.root).ok();
                return Err(e);
            }
        }
    }
    Ok(format!(
        "published {name} {version} to {address}\na game with `[registry] rivet = \"{address}\"` adds it: rivet add {PREFIX}{name}"
    ))
}

/// Puts one version into the registry's files: the package, then its line
/// in the index. A version already there is an error.
fn put(reg: &Registry, dir: &Path, name: &str, version: &Version) -> Result<(), String> {
    let held = match reg.releases(name) {
        Ok(r) => r,
        Err(_) if !reg.root.join(name).join(INDEX).exists() => Vec::new(),
        Err(e) => return Err(e),
    };
    if held.iter().any(|r| r.version == *version) {
        return Err(format!(
            "{name} {version} is in {} already, and a published version never changes: raise `version` in {}",
            reg.address,
            super::MANIFEST
        ));
    }
    let to = reg.root.join(name).join(version.to_string());
    super::copy_rivet(dir, &to)?;
    let hash = files_hash(&to)?;
    let index = reg.root.join(name).join(INDEX);
    let mut text = std::fs::read_to_string(&index).unwrap_or_else(|_| {
        format!("# Written by rivet publish: each version of {name} in this registry.\n")
    });
    text.push_str(&format!(
        "\n[[release]]\nversion = {}\nblake3 = {}\n",
        toml::quote(&version.to_string()),
        toml::quote(&hash)
    ));
    std::fs::write(&index, text).map_err(|e| format!("{}: {e}", index.display()))
}

/// Checks a package as a game that holds its files would check: its own
/// packages installed beside it, in a folder of its own.
fn check(dir: &Path, log: &mut dyn FnMut(&str)) -> Result<(), String> {
    let scratch = std::env::temp_dir().join(format!("rivet-publish-check-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&scratch);
    let result = (|| {
        super::copy_rivet(dir, &scratch)?;
        std::fs::write(scratch.join("main.rivet"), "").map_err(|e| e.to_string())?;
        super::install(&scratch, log)?;
        let file = crate::project::load(&scratch)?;
        match crate::warnings(&file) {
            Ok(_) => Ok(()),
            Err(d) => Err(format!(
                "{} does not check, so it is not published:\n{}",
                dir.display(),
                crate::diag::render_all(&d, &file)
            )),
        }
    })();
    let _ = std::fs::remove_dir_all(&scratch);
    result
}

//! Packages: `rivet add` puts a community Luau package, from Wally's
//! registry or pesde's (`pesde.rs`), or a Rivet one, from a folder, a git
//! repository or a Rivet registry (`registry.rs`), into a game.
//!
//! ```text
//! rivet.toml        what the game asks for, by the name its code uses:
//!                     [packages]
//!                     astar = "daemon6109/astar-pathfinding@1.1.8"
//!                     fmt = "pesde:outerfaith/format_number@0.1.0"
//!                     shapes = "../shapes"
//!                     dice = "rivet:abid/dice@0.2"
//!                   the Rivet registry it adds from, and publishes to:
//!                     [registry]
//!                     rivet = "https://github.com/abid/rivet-packages.git"
//!                   and how its place is set up (`project::place_settings`):
//!                     [place]
//!                     authority = "server"
//! rivet.lock        the exact version of every package, each Luau package's
//!                   BLAKE3, and what each one's dependencies resolved to
//! packages/
//!   _Index/daemon6109_astar-pathfinding@1.1.8/   a Luau package as Wally sends it
//!   _Index/outerfaith+format_number@0.1.0/       one as pesde sends it
//!   shapes/                                      a Rivet package's files
//! ```
//!
//! A Luau package's dependencies come with it, and two versions of one
//! package sit side by side when no single version fits every requirement,
//! as Wally lays them out (research/editors-packages-runtimes.md: two of four
//! real projects need that). Requests go through the system's `curl`
//! (`cloud`), so they use the system's certificates and work behind a proxy.
//! Building never asks the network for anything `rivet.lock` already names
//! and `packages/` already holds.

pub mod inflate;
pub mod luau;
pub mod needs;
pub mod outdated;
pub mod pesde;
pub mod registry;
pub mod semver;
pub mod toml;
pub mod tree;

use std::collections::{BTreeMap, HashMap};
use std::path::{Path, PathBuf};

use semver::{Req, Version};

pub const MANIFEST: &str = "rivet.toml";
pub const LOCK: &str = "rivet.lock";
pub const FOLDER: &str = "packages";
pub const INDEX: &str = "_Index";

/// Where Wally's registry is: its index, a git repository of one file per
/// package, and its API, which sends a version's files. `$RIVET_WALLY` points
/// both at another address, for the tests' stand-in server.
fn wally_index() -> String {
    match std::env::var("RIVET_WALLY") {
        Ok(b) if !b.is_empty() => format!("{}/index", b.trim_end_matches('/')),
        _ => "https://raw.githubusercontent.com/UpliftGames/wally-index/main".into(),
    }
}

fn wally_api() -> String {
    match std::env::var("RIVET_WALLY") {
        Ok(b) if !b.is_empty() => b.trim_end_matches('/').to_string(),
        _ => "https://api.wally.run".into(),
    }
}

/// The Wally version whose registry API Rivet speaks (Wally 0.3.2, its
/// newest stable release on 2026-12-14).
const WALLY_VERSION: &str = "0.3.2";

/// Where a package comes from, as `rivet.toml` writes it.
#[derive(Debug, Clone, PartialEq)]
pub enum Source {
    /// `scope/name@1.2`: a Luau package in Wally's registry; with its name
    /// `pesde:scope/name`, in pesde's.
    Registry { name: String, req: Req },
    /// `../shapes`: a Rivet package in a folder.
    Path(String),
    /// `https://github.com/owner/shapes#v1.0`: a Rivet package in a git
    /// repository, at a tag, branch or commit.
    Git { url: String, rev: Option<String> },
    /// `rivet:scope/name@1.2`: a Rivet package in the Rivet registry the
    /// project names (`registry.rs`).
    Rivet { name: String, req: Req },
}

impl Source {
    pub fn parse(text: &str) -> Result<Source, String> {
        let text = text.trim();
        if text.starts_with('.')
            || text.starts_with('/')
            || text.starts_with('~')
            || text.get(1..3) == Some(":\\")
            || text.get(1..3) == Some(":/")
        {
            return Ok(Source::Path(text.to_string()));
        }
        if let Some(rest) = text.strip_prefix(registry::PREFIX) {
            let (name, req) = match rest.split_once('@') {
                Some((n, r)) => (n, Req::parse(r)?),
                None => (rest, Req::parse("*")?),
            };
            let name = name.to_lowercase();
            registry::check_name(&name)?;
            return Ok(Source::Rivet { name, req });
        }
        if text.contains("://") || text.starts_with("git@") {
            let (url, rev) = match text.rsplit_once('#') {
                Some((u, r)) => (u.to_string(), Some(r.to_string())),
                None => (text.to_string(), None),
            };
            return Ok(Source::Git { url, rev });
        }
        // roblox-ts's packages (decisions/2026-12-15-0610-npm-roblox-ts-packages-are-not-read.md).
        if text.starts_with('@') {
            return Err(format!(
                "`{text}` is a package from npm, which Rivet doesn't read: most of roblox-ts's wrap a Luau library on Wally, which `rivet add` takes by its `scope/name`"
            ));
        }
        let (name, req) = match text.split_once('@') {
            Some((n, r)) => (n, Req::parse(r)?),
            None => (text, Req::parse("*")?),
        };
        let name = name.to_lowercase();
        let (prefix, bare) = match name.strip_prefix(pesde::PREFIX) {
            Some(b) => (pesde::PREFIX, b),
            None => ("", name.strip_prefix("wally:").unwrap_or(&name)),
        };
        let ok = |s: &str| {
            !s.is_empty()
                && s.chars()
                    .all(|c| c.is_ascii_alphanumeric() || c == '-' || c == '_')
        };
        match bare.split_once('/') {
            Some((scope, n)) if ok(scope) && ok(n) => Ok(Source::Registry {
                name: format!("{prefix}{bare}"),
                req,
            }),
            _ => Err(format!(
                "`{text}` is not a package: give Wally's `scope/name`, pesde's `pesde:scope/name`, a Rivet registry's `rivet:scope/name`, a folder such as `../shapes`, or a git address"
            )),
        }
    }

    pub fn write(&self) -> String {
        match self {
            Source::Registry { name, req } if req.to_string() == "*" => name.clone(),
            Source::Registry { name, req } => format!("{name}@{req}"),
            Source::Path(p) => p.clone(),
            Source::Git { url, rev: Some(r) } => format!("{url}#{r}"),
            Source::Git { url, rev: None } => url.clone(),
            Source::Rivet { name, req } if req.to_string() == "*" => {
                format!("{}{name}", registry::PREFIX)
            }
            Source::Rivet { name, req } => format!("{}{name}@{req}", registry::PREFIX),
        }
    }
}

/// One line of `rivet.toml`'s `[packages]`.
#[derive(Debug, Clone, PartialEq)]
pub struct Want {
    /// The name the game's code uses: `use astar`.
    pub alias: String,
    pub source: Source,
}

/// What `rivet.toml` asks for; nothing when there is no `rivet.toml`.
pub fn read_manifest(dir: &Path) -> Result<Vec<Want>, String> {
    let path = dir.join(MANIFEST);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(Vec::new());
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let tables = toml::parse(&text).map_err(at)?;
    let mut wants = Vec::new();
    for t in &tables {
        match t.name.as_str() {
            "packages" if !t.array => {
                for (alias, v, line) in &t.entries {
                    let toml::Val::Str(s) = v else {
                        return Err(at(format!(
                            "line {line}: `{alias}` takes where the package comes from, in quotes"
                        )));
                    };
                    check_alias(alias).map_err(|e| at(format!("line {line}: {e}")))?;
                    let source = Source::parse(s).map_err(|e| at(format!("line {line}: {e}")))?;
                    wants.push(Want {
                        alias: alias.clone(),
                        source,
                    });
                }
            }
            "" | "limits" | "package" | "place" | "plugin" | "registry" | "sliders" if !t.array => {
            }
            other => {
                return Err(at(format!(
                    "line {}: `[{other}]` is not a table rivet.toml has",
                    t.line
                )));
            }
        }
    }
    Ok(wants)
}

/// A package's name in the game's code must be a Rivet name that nothing
/// else already holds.
pub fn check_alias(alias: &str) -> Result<(), String> {
    let mut chars = alias.chars();
    let first_ok = chars
        .next()
        .is_some_and(|c| c.is_ascii_lowercase() || c == '_');
    if !first_ok
        || !alias
            .chars()
            .all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '_')
    {
        return Err(format!(
            "`{alias}` can't name a package: use lowercase letters, digits and `_`, as `astar`"
        ));
    }
    if crate::syntax::lexer::keywords().any(|k| k == alias) {
        return Err(format!("`{alias}` is one of Rivet's words"));
    }
    let api = crate::roblox::base();
    if api.library_index.contains_key(alias) || api.globals.contains_key(alias) {
        return Err(format!("`{alias}` is Roblox's already"));
    }
    if alias == "main" || alias == "packages" || alias == "build" {
        return Err(format!("`{alias}` names a file or folder of the game"));
    }
    Ok(())
}

/// Puts `alias = "source"` into `rivet.toml`'s `[packages]`, replacing a
/// line of that name and keeping every other line as it was; with `None`,
/// takes the line out.
fn write_want(dir: &Path, alias: &str, source: Option<&Source>) -> Result<(), String> {
    let path = dir.join(MANIFEST);
    let text = std::fs::read_to_string(&path).unwrap_or_default();
    let mut lines: Vec<String> = text.lines().map(str::to_string).collect();
    let new_line = source.map(|s| format!("{} = {}", toml::key(alias), toml::quote(&s.write())));
    let header = lines.iter().position(|l| l.trim() == "[packages]");
    let key_of = |l: &str| -> Option<String> {
        let t = l.trim();
        if t.starts_with('#') || t.starts_with('[') {
            return None;
        }
        let (k, _) = t.split_once('=')?;
        let k = k.trim();
        Some(k.trim_matches('"').to_string())
    };
    match header {
        Some(h) => {
            let end = lines[h + 1..]
                .iter()
                .position(|l| l.trim_start().starts_with('['))
                .map_or(lines.len(), |p| h + 1 + p);
            let found = (h + 1..end).find(|&i| key_of(&lines[i]).as_deref() == Some(alias));
            match (found, new_line) {
                (Some(i), Some(l)) => lines[i] = l,
                (Some(i), None) => {
                    lines.remove(i);
                }
                (None, Some(l)) => {
                    // After the last line of the table that holds anything.
                    let mut at = end;
                    while at > h + 1 && lines[at - 1].trim().is_empty() {
                        at -= 1;
                    }
                    lines.insert(at, l);
                }
                (None, None) => {}
            }
        }
        None => {
            if let Some(l) = new_line {
                if lines.is_empty() {
                    lines.push(format!(
                        "# The packages this game uses, by the name its code gives each: `use {alias}`."
                    ));
                    lines.push(
                        "# `rivet add` writes here; rivet.lock holds the exact versions.".into(),
                    );
                } else if !lines.last().is_some_and(|l| l.trim().is_empty()) {
                    lines.push(String::new());
                }
                lines.push("[packages]".into());
                lines.push(l);
            }
        }
    }
    let mut out = lines.join("\n");
    out.push('\n');
    std::fs::write(&path, out).map_err(|e| format!("{}: {e}", path.display()))
}

// ---- The lockfile ----------------------------------------------------------

/// One Luau package at one version, as `rivet.lock` holds it.
#[derive(Debug, Clone, PartialEq)]
pub struct LockedLuau {
    /// `scope/name`.
    pub name: String,
    pub version: Version,
    /// Wally's realm: `shared` or `server`. A server package never goes to
    /// the client.
    pub realm: String,
    /// The BLAKE3 of the ZIP file Wally sent, in hex.
    pub blake3: String,
    /// Each dependency, by the name the package's own code gives it, and the
    /// `scope/name@version` it resolved to.
    pub deps: Vec<(String, String)>,
}

impl LockedLuau {
    /// `scope/name@1.2.3`.
    pub fn id(&self) -> String {
        format!("{}@{}", self.name, self.version)
    }

    /// Its folder in `packages/_Index`, as Wally names it:
    /// `scope_name@1.2.3`; a pesde package's as pesde escapes its name,
    /// `scope+name@1.2.3`, so the two registries never share a folder.
    pub fn folder(&self) -> String {
        match self.name.strip_prefix(pesde::PREFIX) {
            Some(bare) => format!("{}@{}", bare.replacen('/', "+", 1), self.version),
            None => format!("{}@{}", self.name.replacen('/', "_", 1), self.version),
        }
    }

    /// The package's own name, without its scope: the name of its top
    /// instance, as Wally and pesde give it.
    pub fn short(&self) -> &str {
        self.name.split_once('/').map_or(&self.name, |(_, n)| n)
    }

    /// Whether it comes from pesde's registry.
    pub fn is_pesde(&self) -> bool {
        self.name.starts_with(pesde::PREFIX)
    }
}

/// A Rivet package, as `rivet.lock` holds it.
#[derive(Debug, Clone, PartialEq)]
pub struct LockedRivet {
    /// Its folder in `packages/`: for one the game names, the game's name
    /// for it; for one only a package names, that name, made one no other
    /// package holds.
    pub alias: String,
    /// Where it came from, as the first `rivet.toml` to name it writes it.
    pub source: String,
    /// For a git repository, the commit; for a folder, nothing, since its
    /// files are copied again on every build.
    pub commit: Option<String>,
    /// For a Rivet registry's package, the version and its files' BLAKE3.
    pub release: Option<(Version, String)>,
    /// The packages its own `rivet.toml` names, by its own name for each:
    /// `scope/name@1.2.3` for a Luau package, `rivet:<folder>` for a Rivet
    /// one.
    pub uses: Vec<(String, String)>,
}

#[derive(Debug, Clone, Default, PartialEq)]
pub struct Lock {
    /// What each of the game's names resolved to: `scope/name@1.2.3` for a
    /// Luau package, `rivet` for a Rivet one.
    pub game: Vec<(String, String)>,
    pub luau: Vec<LockedLuau>,
    pub rivet: Vec<LockedRivet>,
}

/// `alias = target`, as a list entry of `rivet.lock` writes it.
fn pairs(
    list: Option<&toml::Val>,
    at: &dyn Fn(String) -> String,
) -> Result<Vec<(String, String)>, String> {
    match list {
        Some(toml::Val::List(l)) => l
            .iter()
            .map(|d| {
                d.split_once('=')
                    .map(|(a, b)| (a.trim().to_string(), b.trim().to_string()))
                    .ok_or_else(|| at(format!("`{d}` is not `name = what it stands for`")))
            })
            .collect(),
        _ => Ok(Vec::new()),
    }
}

fn write_pairs(key: &str, list: &[(String, String)], out: &mut String) {
    if list.is_empty() {
        return;
    }
    let items: Vec<String> = list
        .iter()
        .map(|(a, id)| toml::quote(&format!("{a} = {id}")))
        .collect();
    out.push_str(&format!("{key} = [{}]\n", items.join(", ")));
}

impl Lock {
    pub fn read(dir: &Path) -> Result<Option<Lock>, String> {
        let path = dir.join(LOCK);
        let Ok(text) = std::fs::read_to_string(&path) else {
            return Ok(None);
        };
        let at = |e: String| format!("{}: {e}", path.display());
        let mut lock = Lock::default();
        for t in toml::parse(&text).map_err(at)? {
            let need = |k: &str| -> Result<String, String> {
                t.str(k)
                    .map(str::to_string)
                    .ok_or_else(|| at(format!("line {}: no `{k}`", t.line)))
            };
            match (t.name.as_str(), t.array) {
                ("", false) => {}
                ("game", false) => {
                    for (k, v, _) in &t.entries {
                        if let toml::Val::Str(s) = v {
                            lock.game.push((k.clone(), s.clone()));
                        }
                    }
                }
                ("luau", true) => {
                    lock.luau.push(LockedLuau {
                        name: need("name")?,
                        version: Version::parse(&need("version")?).map_err(at)?,
                        realm: t.str("realm").unwrap_or("shared").to_string(),
                        blake3: need("blake3")?,
                        deps: pairs(t.get("dependencies"), &at)?,
                    });
                }
                ("rivet", true) => lock.rivet.push(LockedRivet {
                    alias: need("name")?,
                    source: need("source")?,
                    commit: t.str("commit").map(str::to_string),
                    release: match (t.str("version"), t.str("blake3")) {
                        (Some(v), Some(h)) => Some((Version::parse(v).map_err(at)?, h.to_string())),
                        _ => None,
                    },
                    uses: pairs(t.get("uses"), &at)?,
                }),
                (name, _) => {
                    return Err(at(format!(
                        "line {}: `{name}` is not a table rivet.lock has",
                        t.line
                    )));
                }
            }
        }
        Ok(Some(lock))
    }

    pub fn write(&self, dir: &Path) -> Result<(), String> {
        let mut out = String::from(
            "# Written by rivet: the exact packages this game builds with. Keep it beside rivet.toml.\n",
        );
        if !self.game.is_empty() {
            out.push_str("\n[game]\n");
            for (k, v) in &self.game {
                out.push_str(&format!("{} = {}\n", toml::key(k), toml::quote(v)));
            }
        }
        for l in &self.luau {
            out.push_str("\n[[luau]]\n");
            out.push_str(&format!("name = {}\n", toml::quote(&l.name)));
            out.push_str(&format!(
                "version = {}\n",
                toml::quote(&l.version.to_string())
            ));
            out.push_str(&format!("realm = {}\n", toml::quote(&l.realm)));
            out.push_str(&format!("blake3 = {}\n", toml::quote(&l.blake3)));
            write_pairs("dependencies", &l.deps, &mut out);
        }
        for r in &self.rivet {
            out.push_str("\n[[rivet]]\n");
            out.push_str(&format!("name = {}\n", toml::quote(&r.alias)));
            out.push_str(&format!("source = {}\n", toml::quote(&r.source)));
            if let Some(c) = &r.commit {
                out.push_str(&format!("commit = {}\n", toml::quote(c)));
            }
            if let Some((v, h)) = &r.release {
                out.push_str(&format!("version = {}\n", toml::quote(&v.to_string())));
                out.push_str(&format!("blake3 = {}\n", toml::quote(h)));
            }
            write_pairs("uses", &r.uses, &mut out);
        }
        let path = dir.join(LOCK);
        if std::fs::read_to_string(&path).is_ok_and(|old| old == out) {
            return Ok(());
        }
        std::fs::write(&path, out).map_err(|e| format!("{}: {e}", path.display()))
    }

    fn luau_by_id(&self, id: &str) -> Option<&LockedLuau> {
        self.luau.iter().find(|l| l.id() == id)
    }

    /// What one owner's names stand for: the game's (`None`) or a Rivet
    /// package's, by its folder.
    fn names_of(&self, owner: Option<&str>) -> &[(String, String)] {
        match owner {
            None => &self.game,
            Some(f) => self
                .rivet
                .iter()
                .find(|r| r.alias == f)
                .map_or(&[], |r| r.uses.as_slice()),
        }
    }

    /// Whether this lock holds a version for every Luau package each owner
    /// asks for, and no other, so nothing needs resolving again.
    fn answers_luau(&self, wants: &[(Option<String>, Want)]) -> bool {
        for (owner, w) in wants {
            let Source::Registry { name, req } = &w.source else {
                continue;
            };
            let Some((_, id)) = self
                .names_of(owner.as_deref())
                .iter()
                .find(|(a, _)| *a == w.alias)
            else {
                return false;
            };
            let Some(l) = self.luau_by_id(id) else {
                return false;
            };
            if l.name != *name || !req.matches(&l.version) {
                return false;
            }
        }
        let held = self
            .game
            .iter()
            .chain(self.rivet.iter().flat_map(|r| r.uses.iter()))
            .filter(|(_, t)| t != "rivet" && !t.starts_with("rivet:"))
            .count();
        let asked = wants
            .iter()
            .filter(|(_, w)| matches!(w.source, Source::Registry { .. }))
            .count();
        held == asked
    }
}

// ---- Wally's index and resolving --------------------------------------------

/// One version of a package, as Wally's index lists it.
#[derive(Debug, Clone)]
pub struct Release {
    pub version: Version,
    pub realm: String,
    /// `(name its code gives it, scope/name, requirement, server only)`.
    pub deps: Vec<(String, String, Req, bool)>,
}

/// Every version of `scope/name` in Wally's index, or of
/// `pesde:scope/name` in pesde's.
fn fetch_index(name: &str) -> Result<Vec<Release>, String> {
    if name.starts_with(pesde::PREFIX) {
        return pesde::fetch_index(name);
    }
    let url = format!("{}/{name}", wally_index());
    let answer = crate::cloud::send_with("GET", &url, &[], &crate::cloud::Body::None, None)?;
    match answer.status {
        200 => parse_index(&answer.text()).map_err(|e| format!("Wally's index for {name}: {e}")),
        404 => Err(format!("Wally's registry has no package `{name}`")),
        s => Err(format!("Wally's index answered {s} for {name}")),
    }
}

/// Wally's index file for a package: one JSON manifest per line, one per
/// version.
pub fn parse_index(text: &str) -> Result<Vec<Release>, String> {
    use crate::json::Json;
    let mut out = Vec::new();
    for line in text.lines().filter(|l| !l.trim().is_empty()) {
        let j = Json::parse(line)?;
        let pkg = j.get("package").ok_or("a line with no `package`")?;
        let version = Version::parse(pkg.get_str("version").ok_or("a version with no number")?)?;
        let realm = pkg.get_str("realm").unwrap_or("shared").to_string();
        let mut deps = Vec::new();
        for (field, server) in [("dependencies", false), ("server-dependencies", true)] {
            if let Some(Json::Obj(fields)) = j.get(field) {
                for (alias, v) in fields {
                    let Json::Str(spec) = v else { continue };
                    let (dep, req) = spec
                        .split_once('@')
                        .ok_or_else(|| format!("`{spec}` names no version"))?;
                    deps.push((alias.clone(), dep.to_lowercase(), Req::parse(req)?, server));
                }
            }
        }
        out.push(Release {
            version,
            realm,
            deps,
        });
    }
    Ok(out)
}

/// One package version a resolve picked.
#[derive(Debug, Clone)]
struct Pick {
    name: String,
    release: Release,
}

/// The roots as locked (`name`, `version`), and every package reached.
type Resolved = (Vec<(String, String)>, Vec<LockedLuau>);

/// Picks a version for every Luau package the game reaches. Requirements on
/// one package that can share a version (`1.x` with `1.x`) share the newest
/// that fits them all; requirements that can't, such as `0.2` and `0.3`, or
/// `=1.5.1` beside `>=1.6`, get a version each, side by side. Versions in
/// `prefer` (the lock as it was) are kept while they still fit.
fn resolve(
    roots: &[(String, String, Req)],
    prefer: &[(String, Version)],
    index: &mut dyn FnMut(&str) -> Result<Vec<Release>, String>,
) -> Result<Resolved, String> {
    let mut releases: HashMap<String, Vec<Release>> = HashMap::new();
    // What every requirement seen so far asks of each package's line.
    let mut asks: HashMap<(String, String), Vec<Req>> = HashMap::new();
    for _round in 0..64 {
        let mut grew = false;
        let mut picks: Vec<Pick> = Vec::new();
        let mut edges: BTreeMap<usize, Vec<(String, usize)>> = BTreeMap::new();
        let mut shared: Vec<bool> = Vec::new();
        let mut game = Vec::new();
        // (from, alias, name, req, server)
        let mut queue: std::collections::VecDeque<(Option<usize>, String, String, Req, bool)> =
            roots
                .iter()
                .map(|(a, n, r)| (None, a.clone(), n.clone(), r.clone(), false))
                .collect();
        while let Some((from, alias, name, req, server)) = queue.pop_front() {
            if !releases.contains_key(&name) {
                let list = index(&name)?;
                releases.insert(name.clone(), list);
            }
            let list = &releases[&name];
            let mut fitting: Vec<&Release> =
                list.iter().filter(|r| req.matches(&r.version)).collect();
            if fitting.is_empty() {
                let by = match from {
                    Some(f) => format!("{}@{}", picks[f].name, picks[f].release.version),
                    None => "the game".into(),
                };
                return Err(format!(
                    "no version of {name} fits `{req}`, which {by} asks for"
                ));
            }
            fitting.sort_by(|a, b| {
                let pa = prefer.iter().any(|(n, v)| *n == name && *v == a.version);
                let pb = prefer.iter().any(|(n, v)| *n == name && *v == b.version);
                pb.cmp(&pa).then(b.version.cmp(&a.version))
            });
            let fits_line = |r: &Release| {
                asks.get(&(name.clone(), r.version.line()))
                    .is_none_or(|reqs| reqs.iter().all(|q| q.matches(&r.version)))
            };
            let chosen = fitting
                .iter()
                .find(|r| fits_line(r))
                .copied()
                .unwrap_or(fitting[0])
                .clone();
            let key = (name.clone(), chosen.version.line());
            let reqs = asks.entry(key).or_default();
            if !reqs.contains(&req) {
                reqs.push(req.clone());
                grew = true;
            }
            let at = match picks
                .iter()
                .position(|p| p.name == name && p.release.version == chosen.version)
            {
                Some(i) => i,
                None => {
                    picks.push(Pick {
                        name: name.clone(),
                        release: chosen.clone(),
                    });
                    shared.push(false);
                    for (a, n, r, s) in &chosen.deps {
                        queue.push_back((
                            Some(picks.len() - 1),
                            a.clone(),
                            n.clone(),
                            r.clone(),
                            *s,
                        ));
                    }
                    picks.len() - 1
                }
            };
            let reached_shared =
                !server && chosen.realm != "server" && from.is_none_or(|f| shared[f]);
            if reached_shared && !shared[at] {
                shared[at] = true;
                // What it reaches is shared too: walk it again.
                for (a, n, r, s) in &chosen.deps {
                    queue.push_back((Some(at), a.clone(), n.clone(), r.clone(), *s));
                }
            }
            match from {
                Some(f) => {
                    let e = edges.entry(f).or_default();
                    if !e.iter().any(|(a, _)| *a == alias) {
                        e.push((alias, at));
                    }
                }
                None => game.push((alias, at)),
            }
        }
        if grew {
            continue;
        }
        let id = |i: usize| format!("{}@{}", picks[i].name, picks[i].release.version);
        let mut luau: Vec<LockedLuau> = picks
            .iter()
            .enumerate()
            .map(|(i, p)| LockedLuau {
                name: p.name.clone(),
                version: p.release.version.clone(),
                realm: if shared[i] {
                    "shared".into()
                } else {
                    "server".into()
                },
                blake3: String::new(),
                deps: edges
                    .get(&i)
                    .map(|e| e.iter().map(|(a, t)| (a.clone(), id(*t))).collect())
                    .unwrap_or_default(),
            })
            .collect();
        luau.sort_by(|a, b| a.name.cmp(&b.name).then(a.version.cmp(&b.version)));
        let game = game.into_iter().map(|(a, t)| (a, id(t))).collect();
        return Ok((game, luau));
    }
    Err("resolving the packages' versions went round 64 times without settling".into())
}

// ---- Installing ------------------------------------------------------------

/// What a game's packages are, once installed: read by `project::load`.
#[derive(Debug, Clone, Default)]
pub struct Installed {
    /// The game's folder.
    pub dir: PathBuf,
    pub lock: Lock,
}

/// What a name a file writes after `use` stands for, in the game or in a
/// Rivet package.
/// A Luau package as the game's files reach it: its name in `Packages`, the
/// package, and who calls it what, `None` being the game.
pub type Library<'a> = (String, &'a LockedLuau, Vec<(Option<String>, String)>);

/// A package wanted, and by whom: `None` is the game, else a Rivet package
/// by its folder.
type OwnedWant = (Option<String>, Want);

/// A Rivet package's own folder.
#[derive(Debug, Clone, PartialEq)]
pub struct Kit {
    /// Its folder in `packages/`, which holds its code.
    pub folder: String,
    /// The folder that holds its other files, from the game's, `/` between.
    pub at: String,
    /// Whether that is a copy from a registry or a git repository, which the
    /// next version replaces.
    pub fetched: bool,
}

/// A path without its `.`s, and without each `..` that a folder before it
/// answers: `../kit/../other/.` is `../other`.
fn folded(path: &str) -> String {
    let path = path.replace('\\', "/");
    let mut out: Vec<&str> = Vec::new();
    for p in path.split('/') {
        match p {
            "" | "." => {}
            ".." if out.last().is_some_and(|l| *l != "..") => {
                out.pop();
            }
            p => out.push(p),
        }
    }
    let root = if path.starts_with('/') { "/" } else { "" };
    format!("{root}{}", out.join("/"))
}

#[derive(Debug, Clone, PartialEq)]
pub enum Named {
    /// A Luau package, by the name the checker and the Luau know it by.
    Luau(String),
    /// A Rivet package, by its folder in `packages/`.
    Rivet(String),
}

impl Installed {
    /// The Luau package each of the game's names stands for.
    pub fn luau_roots(&self) -> Vec<(String, &LockedLuau)> {
        self.lock
            .game
            .iter()
            .filter_map(|(a, id)| Some((a.clone(), self.lock.luau_by_id(id)?)))
            .collect()
    }

    /// The game's Rivet packages, by name.
    pub fn rivet(&self) -> Vec<String> {
        self.lock
            .game
            .iter()
            .filter(|(_, t)| t == "rivet")
            .map(|(a, _)| a.clone())
            .collect()
    }

    /// Every Rivet package's folder in `packages/`: the game's and theirs.
    pub fn rivet_folders(&self) -> Vec<String> {
        self.lock.rivet.iter().map(|r| r.alias.clone()).collect()
    }

    /// Where each Rivet package's own files are, its pictures and models among
    /// them, as a path from the game's folder. One from a folder stays there,
    /// `../kit`, so every game that uses it reads the same files; one fetched
    /// brought them along, `packages/kit`.
    pub fn sources(&self) -> Result<Vec<Kit>, String> {
        let mut out: Vec<Kit> = Vec::new();
        // Each package, as somebody names it, and from which folder.
        let mut queue: std::collections::VecDeque<(String, Source, Option<String>)> =
            read_manifest(&self.dir)?
                .into_iter()
                .map(|w| (w.alias, w.source, Some(String::new())))
                .collect();
        while let Some((folder, source, by)) = queue.pop_front() {
            let known = self.lock.rivet.iter().find(|r| r.alias == folder);
            let Some(known) = known.filter(|_| !out.iter().any(|k| k.folder == folder)) else {
                continue;
            };
            let here = match (&source, &by) {
                (Source::Path(p), Some(by)) => {
                    let at = resolve_path(Path::new(by), p);
                    Some(folded(&at.to_string_lossy()))
                }
                _ => None,
            };
            for w in read_manifest(&self.dir.join(FOLDER).join(&folder))? {
                let to = known.uses.iter().find(|(a, _)| *a == w.alias);
                if let Some(f) = to.and_then(|(_, t)| t.strip_prefix("rivet:")) {
                    queue.push_back((f.to_string(), w.source, here.clone()));
                }
            }
            out.push(Kit {
                fetched: here.is_none(),
                at: here.unwrap_or_else(|| format!("{FOLDER}/{folder}")),
                folder,
            });
        }
        Ok(out)
    }

    pub fn luau_dir(&self, l: &LockedLuau) -> PathBuf {
        self.dir.join(FOLDER).join(INDEX).join(l.folder())
    }

    /// Every Luau package a file of the game or of a Rivet package names,
    /// each under one name for the whole game: the game's name for it, or
    /// a package's own name for it when no other package already stands
    /// for that name, or the package's folder and its name, `tally_signal`.
    /// Each with who names it and how. The game's come first.
    pub fn libraries(&self) -> Vec<Library<'_>> {
        let mut out: Vec<Library<'_>> = self
            .luau_roots()
            .into_iter()
            .map(|(a, l)| (a.clone(), l, vec![(None, a)]))
            .collect();
        for r in &self.lock.rivet {
            for (alias, id) in &r.uses {
                let Some(l) = self.lock.luau_by_id(id) else {
                    continue;
                };
                let user = (Some(r.alias.clone()), alias.clone());
                if let Some(e) = out.iter_mut().find(|(n, x, _)| n == alias && x.id() == *id) {
                    e.2.push(user);
                    continue;
                }
                let taken = |n: &str, out: &[Library<'_>]| {
                    out.iter().any(|(m, _, _)| m == n) || self.lock.game.iter().any(|(g, _)| g == n)
                };
                let mut name = alias.clone();
                let mut k = 1;
                while taken(&name, &out) {
                    name = if k == 1 {
                        format!("{}_{alias}", r.alias)
                    } else {
                        format!("{}_{alias}{k}", r.alias)
                    };
                    k += 1;
                }
                out.push((name, l, vec![user]));
            }
        }
        out
    }

    /// What each name stands for in each file: the game's (`""`) and each
    /// Rivet package's, by its folder.
    pub fn scopes(&self) -> HashMap<String, HashMap<String, Named>> {
        let mut out: HashMap<String, HashMap<String, Named>> = HashMap::new();
        out.insert(String::new(), HashMap::new());
        for r in &self.lock.rivet {
            out.insert(r.alias.clone(), HashMap::new());
        }
        for (alias, t) in &self.lock.game {
            if t == "rivet" {
                out.get_mut("")
                    .unwrap()
                    .insert(alias.clone(), Named::Rivet(alias.clone()));
            }
        }
        for r in &self.lock.rivet {
            for (alias, t) in &r.uses {
                if let Some(f) = t.strip_prefix("rivet:") {
                    out.get_mut(&r.alias)
                        .unwrap()
                        .insert(alias.clone(), Named::Rivet(f.to_string()));
                }
            }
        }
        for (name, _, users) in self.libraries() {
            for (owner, alias) in users {
                out.entry(owner.unwrap_or_default())
                    .or_default()
                    .insert(alias, Named::Luau(name.clone()));
            }
        }
        out
    }
}

/// The game's packages as `rivet.lock` names them, without touching the
/// network. A game with no `rivet.toml` has none. A lock that no longer
/// answers `rivet.toml`, or a Rivet package's own, or a package missing
/// from `packages/`, is an error that says to build once.
pub fn installed(dir: &Path) -> Result<Installed, String> {
    let wants = read_manifest(dir)?;
    if wants.is_empty() {
        return Ok(Installed {
            dir: dir.to_path_buf(),
            lock: Lock::default(),
        });
    }
    let lock = Lock::read(dir)?.unwrap_or_default();
    let fetch = || {
        format!(
            "{} asks for packages that aren't in packages/ yet: `rivet build` fetches them",
            MANIFEST
        )
    };
    let root = dir.join(FOLDER);
    // Every owner's wants: the game's, and each Rivet package's own.
    let mut all: Vec<(Option<String>, Want)> = wants.iter().map(|w| (None, w.clone())).collect();
    for r in &lock.rivet {
        for w in read_manifest(&root.join(&r.alias))? {
            all.push((Some(r.alias.clone()), w));
        }
    }
    if !lock.answers_luau(&all) {
        return Err(fetch());
    }
    for (owner, w) in &all {
        if matches!(w.source, Source::Registry { .. }) {
            continue;
        }
        let held = lock
            .names_of(owner.as_deref())
            .iter()
            .find(|(a, _)| *a == w.alias)
            .map(|(_, t)| t.clone());
        let folder = match (owner, held) {
            (None, Some(t)) if t == "rivet" => w.alias.clone(),
            (Some(_), Some(t)) if t.starts_with("rivet:") => t["rivet:".len()..].to_string(),
            _ => return Err(fetch()),
        };
        if !lock.rivet.iter().any(|r| r.alias == folder) {
            return Err(fetch());
        }
        if owner.is_none() {
            let src = w.source.write();
            if !lock
                .rivet
                .iter()
                .any(|r| r.alias == folder && r.source == src)
            {
                return Err(fetch());
            }
        }
    }
    let inst = Installed {
        dir: dir.to_path_buf(),
        lock,
    };
    for l in &inst.lock.luau {
        if !inst.luau_dir(l).is_dir() {
            return Err(fetch());
        }
    }
    for r in &inst.lock.rivet {
        if !root.join(&r.alias).is_dir() {
            return Err(fetch());
        }
    }
    Ok(inst)
}

/// The Rivet packages a game reads from folders beside it; none while they
/// aren't installed.
pub fn from_folders(root: &Path) -> Vec<Kit> {
    let kits = installed(root).and_then(|i| i.sources());
    let mut kits = kits.unwrap_or_default();
    kits.retain(|k| !k.fetched);
    kits
}

/// A Rivet package waiting to be installed: who names it, by what name, and
/// where its folder's relative paths start (none inside a git repository).
struct Pending {
    owner: Option<String>,
    alias: String,
    source: Source,
    base: Option<PathBuf>,
    /// The Rivet registry its owner names, where a `rivet:` package is.
    registry: Option<String>,
}

/// Puts every Rivet package the game reaches into `packages/`: the game's
/// own under the game's name for each, then the ones they name, each once
/// for the place it comes from. Gives each package's own wants, and where
/// each owner's name for a Rivet package went.
fn install_rivet(
    dir: &Path,
    wants: &[Want],
    old: &Lock,
    log: &mut dyn FnMut(&str),
) -> Result<(Vec<LockedRivet>, Vec<OwnedWant>), String> {
    let root = dir.join(FOLDER);
    let game_registry = registry::named(dir)?;
    let mut queue: std::collections::VecDeque<Pending> = wants
        .iter()
        .filter(|w| !matches!(w.source, Source::Registry { .. }))
        .map(|w| Pending {
            owner: None,
            alias: w.alias.clone(),
            source: w.source.clone(),
            base: Some(dir.to_path_buf()),
            registry: game_registry.clone(),
        })
        .collect();
    // Each Rivet registry this install opened, fetched once.
    let mut opened: HashMap<String, registry::Registry> = HashMap::new();
    // The game's names are its packages' folders, so keep them first.
    let game_names: Vec<String> = queue.iter().map(|p| p.alias.clone()).collect();
    let mut out: Vec<LockedRivet> = Vec::new();
    // Where each package went, by where it comes from.
    let mut seen: HashMap<String, String> = HashMap::new();
    let mut theirs: Vec<(Option<String>, Want)> = Vec::new();
    let mut origin: HashMap<String, Option<PathBuf>> = HashMap::new();
    while let Some(p) = queue.pop_front() {
        let from_path = |base: &Option<PathBuf>, path: &str| -> Result<PathBuf, String> {
            let Some(b) = base else {
                return Err(format!(
                    "`{}` names the folder {path}, and a package fetched with git can only name packages by git address or registry",
                    p.owner.clone().unwrap_or_default()
                ));
            };
            let at = resolve_path(b, path);
            Ok(at.canonicalize().unwrap_or(at))
        };
        // A registry's package: the version the lock holds while it still
        // fits, else the newest that fits, from the registry.
        let pick = match &p.source {
            Source::Rivet { name, req } => {
                let address = p.registry.clone().ok_or_else(|| {
                    format!(
                        "`{}` is in a Rivet registry, and {} names none: add\n\n[registry]\nrivet = \"<the registry's git address or folder>\"",
                        p.source.write(),
                        p.owner
                            .clone()
                            .map_or_else(|| MANIFEST.to_string(), |o| format!("{o}'s {MANIFEST}"))
                    )
                })?;
                let src = p.source.write();
                let held = old
                    .rivet
                    .iter()
                    .filter(|r| r.source == src)
                    .find_map(|r| r.release.clone())
                    .filter(|(v, _)| req.matches(v));
                let release = match held {
                    Some((version, blake3)) => registry::Release { version, blake3 },
                    None => {
                        let reg = open_registry(&mut opened, &address, log)?;
                        newest_release(&reg.releases(name)?, req).ok_or_else(|| {
                            format!("{address} has no version of {name} that fits `{req}`")
                        })?
                    }
                };
                Some((address, name.clone(), release))
            }
            _ => None,
        };
        let key = match &p.source {
            Source::Path(path) => from_path(&p.base, path)?.display().to_string(),
            Source::Git { url, rev } => format!("{url}#{}", rev.clone().unwrap_or_default()),
            Source::Rivet { .. } => {
                let (address, name, release) = pick.as_ref().unwrap();
                format!("{address} {name}@{}", release.version)
            }
            Source::Registry { .. } => unreachable!(),
        };
        let folder = match seen.get(&key) {
            Some(f) => f.clone(),
            None => {
                let mut folder = p.alias.clone();
                if p.owner.is_some() {
                    let taken = |f: &str| {
                        out.iter().any(|r| r.alias == f) || game_names.iter().any(|g| g == f)
                    };
                    let mut k = 2;
                    while taken(&folder) {
                        folder = format!("{}{k}", p.alias);
                        k += 1;
                    }
                }
                let src = p.source.write();
                let to = root.join(&folder);
                let mut release = None;
                let mut its_registry = p.registry.clone();
                let (commit, base) = match &p.source {
                    Source::Path(path) => {
                        let from = from_path(&p.base, path)?;
                        copy_rivet(&from, &to, false)?;
                        its_registry = registry::named(&from)?.or(its_registry);
                        (None, Some(from))
                    }
                    Source::Rivet { .. } => {
                        let (address, name, r) = pick.clone().unwrap();
                        let stamp = format!("{name}@{} {}", r.version, r.blake3);
                        let current = std::fs::read_to_string(to.join(".rivet-release")).ok();
                        if current.as_deref() != Some(stamp.as_str()) {
                            log(&format!(
                                "fetching {}{name}@{}",
                                registry::PREFIX,
                                r.version
                            ));
                            let reg = open_registry(&mut opened, &address, log)?;
                            reg.fetch(&name, &r, &to)?;
                            std::fs::write(to.join(".rivet-release"), &stamp)
                                .map_err(|e| e.to_string())?;
                        }
                        // Its own `rivet:` packages are in the same registry.
                        its_registry = Some(address);
                        release = Some((r.version, r.blake3));
                        (None, None)
                    }
                    Source::Git { url, rev } => {
                        let held = old
                            .rivet
                            .iter()
                            .find(|r| r.alias == folder && r.source == src)
                            .and_then(|h| h.commit.clone());
                        let current = std::fs::read_to_string(to.join(".rivet-commit")).ok();
                        let commit = match held {
                            Some(h) if current.as_ref() == Some(&h) => h,
                            _ => fetch_git(url, held.as_deref().or(rev.as_deref()), &to, log)?,
                        };
                        its_registry = registry::named(&to)?.or(its_registry);
                        (Some(commit), None)
                    }
                    Source::Registry { .. } => unreachable!(),
                };
                seen.insert(key, folder.clone());
                origin.insert(folder.clone(), base.clone());
                out.push(LockedRivet {
                    alias: folder.clone(),
                    source: src,
                    commit,
                    release,
                    uses: Vec::new(),
                });
                for w in read_manifest(&to)? {
                    match &w.source {
                        Source::Registry { .. } => theirs.push((Some(folder.clone()), w)),
                        _ => queue.push_back(Pending {
                            owner: Some(folder.clone()),
                            alias: w.alias.clone(),
                            source: w.source.clone(),
                            base: base.clone(),
                            registry: its_registry.clone(),
                        }),
                    }
                }
                folder
            }
        };
        if let Some(o) = &p.owner {
            let entry = out.iter_mut().find(|r| r.alias == *o).unwrap();
            entry
                .uses
                .push((p.alias.clone(), format!("rivet:{folder}")));
        }
    }
    out.sort_by(|a, b| a.alias.cmp(&b.alias));
    Ok((out, theirs))
}

/// The registry at `address`, opened and fetched the first time an install
/// needs it.
fn open_registry<'r>(
    opened: &'r mut HashMap<String, registry::Registry>,
    address: &str,
    log: &mut dyn FnMut(&str),
) -> Result<&'r registry::Registry, String> {
    if !opened.contains_key(address) {
        let reg = registry::open(address, true, false, log)?;
        opened.insert(address.to_string(), reg);
    }
    Ok(&opened[address])
}

/// The newest release that fits `req`; a pre-release only when nothing
/// else does.
fn newest_release(list: &[registry::Release], req: &Req) -> Option<registry::Release> {
    let fits: Vec<&registry::Release> = list.iter().filter(|r| req.matches(&r.version)).collect();
    fits.iter()
        .filter(|r| r.version.pre.is_empty())
        .max_by(|a, b| a.version.cmp(&b.version))
        .or_else(|| fits.iter().max_by(|a, b| a.version.cmp(&b.version)))
        .map(|r| (*r).clone())
}

/// Makes `packages/` hold what `rivet.toml` asks for, and what the Rivet
/// packages it names ask for in theirs: resolves again only what
/// `rivet.lock` no longer answers, downloads what is missing, checks each
/// download against the lock, copies Rivet packages from their folders,
/// and takes out what nothing asks for. Says what it did on `log`.
pub fn install(dir: &Path, log: &mut dyn FnMut(&str)) -> Result<Installed, String> {
    install_from(dir, Lock::read(dir)?, log)
}

/// `install`, from the lock `old` instead of `rivet.lock`'s: what it lacks
/// is resolved again, as `rivet outdated --update` has it.
fn install_from(
    dir: &Path,
    old: Option<Lock>,
    log: &mut dyn FnMut(&str),
) -> Result<Installed, String> {
    let wants = read_manifest(dir)?;
    if wants.is_empty() && old.is_none() {
        return Ok(Installed {
            dir: dir.to_path_buf(),
            lock: Lock::default(),
        });
    }
    let old = old.unwrap_or_default();
    let (mut rivet, theirs) = install_rivet(dir, &wants, &old, log)?;
    // Every Luau package anyone asks for, by who asks.
    let mut luau_wants: Vec<(Option<String>, Want)> = wants
        .iter()
        .filter(|w| matches!(w.source, Source::Registry { .. }))
        .map(|w| (None, w.clone()))
        .collect();
    luau_wants.extend(theirs);
    // The lock as it was, with the Rivet packages as they are now.
    let mut lock = old.clone();
    for r in rivet.iter_mut() {
        let before = old.rivet.iter().find(|o| o.alias == r.alias);
        if let Some(b) = before {
            r.uses.extend(
                b.uses
                    .iter()
                    .filter(|(a, t)| {
                        !t.starts_with("rivet:")
                            && luau_wants
                                .iter()
                                .any(|(o, w)| o.as_deref() == Some(&r.alias) && w.alias == *a)
                    })
                    .cloned(),
            );
        }
    }
    lock.rivet = rivet.clone();
    if !lock.answers_luau(&luau_wants) {
        lock = relock(&luau_wants, &old, rivet, &mut |n| fetch_index(n))?;
    }
    lock.game = wants
        .iter()
        .map(|w| match &w.source {
            Source::Registry { .. } => lock
                .game
                .iter()
                .find(|(a, _)| *a == w.alias)
                .cloned()
                .unwrap_or_else(|| (w.alias.clone(), String::new())),
            _ => (w.alias.clone(), "rivet".into()),
        })
        .collect();
    let root = dir.join(FOLDER);
    // Luau packages: downloaded when missing, and checked against the lock.
    for l in lock.luau.iter_mut() {
        let folder = root.join(INDEX).join(l.folder());
        if folder.is_dir() && !l.blake3.is_empty() {
            continue;
        }
        log(&format!("fetching {}", l.id()));
        let zip = if l.is_pesde() {
            pesde::download(&l.name, &l.version, "shared")
                .or_else(|_| pesde::download(&l.name, &l.version, "server"))?
        } else {
            download(&l.name, &l.version)?
        };
        let digest = crate::archive::hex(&crate::archive::blake3(&zip));
        if l.blake3.is_empty() {
            l.blake3 = digest;
        } else if l.blake3 != digest {
            return Err(format!(
                "{} from {} is not what rivet.lock says it was (BLAKE3 {digest}, not {}); \
                 if the package really changed, take it out of rivet.lock and build again",
                l.id(),
                if l.is_pesde() { "pesde" } else { "Wally" },
                l.blake3
            ));
        }
        let unpacked = if l.is_pesde() {
            pesde::tar_entries(&zip, MAX_UNPACKED).and_then(|e| write_files(&e, &folder))
        } else {
            unpack(&zip, &folder)
        };
        unpacked.map_err(|e| format!("{}: {e}", l.id()))?;
    }
    // What nothing asks for goes.
    if root.is_dir() {
        let keep_index: Vec<String> = lock.luau.iter().map(|l| l.folder()).collect();
        if let Ok(entries) = std::fs::read_dir(root.join(INDEX)) {
            for e in entries.flatten() {
                let n = e.file_name().to_string_lossy().into_owned();
                if !keep_index.contains(&n) {
                    log(&format!("removing {}", n));
                    let _ = std::fs::remove_dir_all(e.path());
                }
            }
        }
        for e in std::fs::read_dir(&root)
            .map_err(|e| e.to_string())?
            .flatten()
        {
            let n = e.file_name().to_string_lossy().into_owned();
            if n != INDEX && !lock.rivet.iter().any(|r| r.alias == n) {
                let _ = std::fs::remove_dir_all(e.path());
            }
        }
    }
    if wants.is_empty() && lock.luau.is_empty() && lock.rivet.is_empty() {
        let _ = std::fs::remove_file(dir.join(LOCK));
        let _ = std::fs::remove_dir_all(&root);
        return Ok(Installed {
            dir: dir.to_path_buf(),
            lock: Lock::default(),
        });
    }
    lock.write(dir)?;
    installed(dir)
}

/// A lock for every owner's Luau wants, resolved again, keeping the
/// versions `old` held wherever they still fit. Requirements from the game
/// and from its Rivet packages are resolved together, so one line of
/// versions gets one version for all of them.
fn relock(
    wants: &[(Option<String>, Want)],
    old: &Lock,
    mut rivet: Vec<LockedRivet>,
    index: &mut dyn FnMut(&str) -> Result<Vec<Release>, String>,
) -> Result<Lock, String> {
    // Each root by `owner/alias`, `/alias` for the game's.
    let key = |owner: &Option<String>, alias: &str| {
        format!("{}/{alias}", owner.clone().unwrap_or_default())
    };
    let roots: Vec<(String, String, Req)> = wants
        .iter()
        .filter_map(|(o, w)| match &w.source {
            Source::Registry { name, req } => Some((key(o, &w.alias), name.clone(), req.clone())),
            _ => None,
        })
        .collect();
    let prefer: Vec<(String, Version)> = old
        .luau
        .iter()
        .map(|l| (l.name.clone(), l.version.clone()))
        .collect();
    let (picked, mut luau) = resolve(&roots, &prefer, index)?;
    for l in luau.iter_mut() {
        if let Some(o) = old
            .luau
            .iter()
            .find(|o| o.name == l.name && o.version == l.version)
        {
            l.blake3 = o.blake3.clone();
        }
    }
    let mut game = Vec::new();
    for r in rivet.iter_mut() {
        r.uses.retain(|(_, t)| t.starts_with("rivet:"));
    }
    for (o, w) in wants {
        let Some((_, id)) = picked.iter().find(|(k, _)| *k == key(o, &w.alias)) else {
            continue;
        };
        match o {
            None => game.push((w.alias.clone(), id.clone())),
            Some(f) => {
                if let Some(r) = rivet.iter_mut().find(|r| r.alias == *f) {
                    r.uses.push((w.alias.clone(), id.clone()));
                }
            }
        }
    }
    Ok(Lock { game, luau, rivet })
}

fn resolve_path(dir: &Path, p: &str) -> PathBuf {
    if let Some(rest) = p.strip_prefix("~/")
        && let Some(home) = std::env::var_os("HOME").or_else(|| std::env::var_os("USERPROFILE"))
    {
        return PathBuf::from(home).join(rest);
    }
    dir.join(p)
}

/// A version's files, as Wally's registry sends them: a ZIP file.
fn download(name: &str, version: &Version) -> Result<Vec<u8>, String> {
    let url = format!("{}/v1/package-contents/{name}/{version}", wally_api());
    let to = std::env::temp_dir().join(format!(
        "rivet-{}-{}.zip",
        std::process::id(),
        name.replace('/', "_")
    ));
    let answer = crate::cloud::send_with(
        "GET",
        &url,
        &[("Wally-Version", WALLY_VERSION)],
        &crate::cloud::Body::None,
        Some(&to),
    )?;
    let bytes = std::fs::read(&to).unwrap_or_default();
    let _ = std::fs::remove_file(&to);
    if answer.status != 200 {
        return Err(format!(
            "Wally's registry answered {} for {name}@{version}",
            answer.status
        ));
    }
    Ok(bytes)
}

/// The most a package may hold once unpacked.
const MAX_UNPACKED: usize = 256 << 20;

/// Writes a package's ZIP file out into `folder`, which it replaces.
pub fn unpack(zip: &[u8], folder: &Path) -> Result<(), String> {
    let entries = crate::archive::zip_entries(zip, true)?;
    write_files(&entries, folder)
}

/// Writes a package's files out into `folder`, which they replace. Each
/// path has been checked: no `..`, nothing absolute.
fn write_files(entries: &[(String, Vec<u8>)], folder: &Path) -> Result<(), String> {
    let total: usize = entries.iter().map(|(_, b)| b.len()).sum();
    if total > MAX_UNPACKED {
        return Err(format!("it holds more than {} MB", MAX_UNPACKED >> 20));
    }
    let tmp = folder.with_extension("partial");
    let _ = std::fs::remove_dir_all(&tmp);
    for (name, bytes) in entries {
        let path = tmp.join(name);
        std::fs::create_dir_all(path.parent().unwrap()).map_err(|e| e.to_string())?;
        std::fs::write(&path, bytes).map_err(|e| format!("{}: {e}", path.display()))?;
    }
    let _ = std::fs::remove_dir_all(folder);
    std::fs::create_dir_all(folder.parent().unwrap()).map_err(|e| e.to_string())?;
    if entries.is_empty() {
        std::fs::create_dir_all(&tmp).map_err(|e| e.to_string())?;
    }
    std::fs::rename(&tmp, folder).map_err(|e| format!("{}: {e}", folder.display()))
}

/// A Rivet package's files: its `.rivet` files and `rivet.toml`.
fn rivet_package_files(root: &Path, at: &Path, out: &mut Vec<PathBuf>) -> Result<(), String> {
    for e in std::fs::read_dir(at).map_err(|e| format!("{}: {e}", at.display()))? {
        let path = e.map_err(|e| e.to_string())?.path();
        let name = path.file_name().unwrap().to_string_lossy().into_owned();
        if path.is_dir() {
            if !name.starts_with('.') && name != "build" && name != FOLDER {
                rivet_package_files(root, &path, out)?;
            }
        } else if path.extension().is_some_and(|x| x == "rivet") || name == MANIFEST {
            out.push(path.strip_prefix(root).unwrap().to_path_buf());
        }
    }
    Ok(())
}

/// Those, and what its code names with `@file`: each file, what Roblox made of
/// it, their ids, whose they are, and the package's materials.
fn whole_package_files(root: &Path) -> Result<Vec<PathBuf>, String> {
    use crate::assets;
    let mut out = Vec::new();
    rivet_package_files(root, root, &mut out)?;
    let mut named: Vec<String> = Vec::new();
    for rel in out.iter().filter(|p| !p.ends_with(MANIFEST)) {
        let text = std::fs::read_to_string(root.join(rel))
            .map_err(|e| format!("{}: {e}", rel.display()))?;
        for path in assets::found::named(&text) {
            named.push(assets::made_file(&path));
            named.push(path);
        }
    }
    if named.is_empty() {
        return Ok(out);
    }
    named.extend([assets::LOCK, assets::found::CREDITS].map(String::from));
    let materials = format!("{}/{}", crate::project::KEPT, assets::MATERIALS);
    let kept = std::fs::read_dir(root.join(&materials));
    for e in kept.into_iter().flatten().flatten() {
        named.push(format!("{materials}/{}", e.file_name().to_string_lossy()));
    }
    named.sort();
    named.dedup();
    out.extend(
        named
            .into_iter()
            .map(PathBuf::from)
            .filter(|p| root.join(p).is_file()),
    );
    Ok(out)
}

/// Copies a Rivet package's code into `to`, which then holds its files alone;
/// `whole`, with the files its code names, for one whose folder won't be there.
fn copy_rivet(from: &Path, to: &Path, whole: bool) -> Result<(), String> {
    if !from.join("lib.rivet").is_file() {
        return Err(format!(
            "{} is not a Rivet package: it has no lib.rivet, the file `use` reads first",
            from.display()
        ));
    }
    if from.join("main.rivet").is_file() {
        return Err(format!(
            "{} is a game (it has main.rivet), not a package",
            from.display()
        ));
    }
    // Checks its own rivet.toml before anything is copied.
    read_manifest(from)?;
    let files_of = |at: &Path| {
        if whole {
            return whole_package_files(at);
        }
        let mut files = Vec::new();
        rivet_package_files(at, at, &mut files)?;
        Ok(files)
    };
    let files = files_of(from)?;
    let mut keep = std::collections::HashSet::new();
    for rel in &files {
        let src = std::fs::read(from.join(rel)).map_err(|e| format!("{}: {e}", rel.display()))?;
        let dst = to.join(rel);
        keep.insert(dst.clone());
        if std::fs::read(&dst).is_ok_and(|old| old == src) {
            continue;
        }
        std::fs::create_dir_all(dst.parent().unwrap()).map_err(|e| e.to_string())?;
        std::fs::write(&dst, src).map_err(|e| format!("{}: {e}", dst.display()))?;
    }
    // Files the package no longer has go.
    for rel in files_of(to)? {
        if !keep.contains(&to.join(&rel)) {
            let _ = std::fs::remove_file(to.join(rel));
        }
    }
    Ok(())
}

/// Fetches a Rivet package from a git repository with the system's `git`,
/// at `rev` (a tag, branch or commit) or the default branch, into `to`, and
/// gives the commit it holds.
fn fetch_git(
    url: &str,
    rev: Option<&str>,
    to: &Path,
    log: &mut dyn FnMut(&str),
) -> Result<String, String> {
    log(&format!(
        "fetching {url}{}",
        rev.map(|r| format!("#{r}")).unwrap_or_default()
    ));
    let tmp = std::env::temp_dir().join(format!("rivet-git-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&tmp);
    let git = |args: &[&str], at: Option<&Path>| -> Result<String, String> {
        let mut c = std::process::Command::new("git");
        if let Some(at) = at {
            c.current_dir(at);
        }
        let out = c.args(args).output().map_err(|e| {
            format!("could not run git, which Rivet fetches repositories with: {e}")
        })?;
        if !out.status.success() {
            return Err(format!(
                "git {}: {}",
                args.join(" "),
                String::from_utf8_lossy(&out.stderr).trim()
            ));
        }
        Ok(String::from_utf8_lossy(&out.stdout).trim().to_string())
    };
    let tmp_s = tmp.to_string_lossy().into_owned();
    git(&["clone", "--quiet", url, &tmp_s], None)?;
    if let Some(rev) = rev {
        git(&["checkout", "--quiet", rev], Some(&tmp))?;
    }
    let commit = git(&["rev-parse", "HEAD"], Some(&tmp))?;
    let result = copy_rivet(&tmp, to, true);
    let _ = std::fs::remove_dir_all(&tmp);
    result?;
    std::fs::write(to.join(".rivet-commit"), &commit).map_err(|e| e.to_string())?;
    Ok(commit)
}

// ---- rivet add, rivet remove -----------------------------------------------

/// The name a package gets in the game's code when `rivet add` is given
/// none: its own name, in Rivet's style.
pub fn default_alias(source: &Source) -> String {
    let base = match source {
        Source::Registry { name, .. } => name.split('/').next_back().unwrap_or(name).to_string(),
        Source::Path(p) => p
            .trim_end_matches(['/', '\\'])
            .rsplit(['/', '\\'])
            .next()
            .unwrap_or(p)
            .to_string(),
        Source::Git { url, .. } => url
            .trim_end_matches('/')
            .trim_end_matches(".git")
            .rsplit(['/', ':'])
            .next()
            .unwrap_or(url)
            .to_string(),
        Source::Rivet { name, .. } => name.split('/').next_back().unwrap_or(name).to_string(),
    };
    let mut out: String = base
        .chars()
        .map(|c| {
            if c.is_ascii_alphanumeric() {
                c.to_ascii_lowercase()
            } else {
                '_'
            }
        })
        .collect();
    if out.is_empty() || out.starts_with(|c: char| c.is_ascii_digit()) {
        out.insert(0, '_');
    }
    out
}

/// `rivet add`: asks for a package in `rivet.toml` under `alias`, resolves
/// and installs, and gives what the game can now use.
pub fn add(
    dir: &Path,
    spec: &str,
    alias: Option<&str>,
    log: &mut dyn FnMut(&str),
) -> Result<String, String> {
    if !crate::project::is_game(dir) {
        return Err(format!("{}: no main.rivet, so not a game", dir.display()));
    }
    // A place of several takes the game's packages.
    let root = crate::project::root_of(dir)?;
    let dir = root.as_path();
    let mut source = Source::parse(spec)?;
    let alias = match alias {
        Some(a) => a.to_string(),
        None => default_alias(&source),
    };
    check_alias(&alias)?;
    // A Wally package named without a version takes its newest release,
    // and any later one in the same line.
    if let Source::Registry { name, req } = &source
        && req.to_string() == "*"
    {
        let list = fetch_index(name)?;
        let newest = list
            .iter()
            .filter(|r| r.version.pre.is_empty())
            .map(|r| &r.version)
            .max()
            .or_else(|| list.iter().map(|r| &r.version).max())
            .ok_or_else(|| format!("Wally's registry lists no version of {name}"))?;
        source = Source::Registry {
            name: name.clone(),
            req: Req::caret(newest),
        };
    }
    // So does a Rivet registry's.
    if let Source::Rivet { name, req } = &source
        && req.to_string() == "*"
    {
        let address = registry::named(dir)?.ok_or_else(|| {
            format!(
                "{} names no Rivet registry to add `{spec}` from: add\n\n[registry]\nrivet = \"<the registry's git address or folder>\"",
                dir.join(MANIFEST).display()
            )
        })?;
        let reg = registry::open(&address, true, false, log)?;
        let newest = newest_release(&reg.releases(name)?, req)
            .ok_or_else(|| format!("{address} lists no version of {name}"))?;
        source = Source::Rivet {
            name: name.clone(),
            req: Req::caret(&newest.version),
        };
    }
    if let Source::Path(p) = &source {
        let from = resolve_path(dir, p);
        if !from.join("lib.rivet").is_file() {
            return Err(format!(
                "{} is not a Rivet package: it has no lib.rivet",
                from.display()
            ));
        }
    }
    if dir.join(format!("{alias}.rivet")).exists() || dir.join(&alias).is_dir() {
        return Err(format!(
            "the game already has a file or folder named `{alias}`: give the package another name, `as <name>`"
        ));
    }
    let manifest_before = std::fs::read_to_string(dir.join(MANIFEST)).ok();
    write_want(dir, &alias, Some(&source))?;
    let done = install(dir, log).and_then(|inst| describe(&inst, &alias));
    if done.is_err() {
        // Leave rivet.toml as it was.
        match &manifest_before {
            Some(t) => {
                let _ = std::fs::write(dir.join(MANIFEST), t);
            }
            None => {
                let _ = std::fs::remove_file(dir.join(MANIFEST));
            }
        }
    }
    let what = done?;
    Ok(format!(
        "added {alias} = \"{}\" to {MANIFEST}\n{what}",
        source.write()
    ))
}

/// `rivet remove`: takes a package out of the game.
pub fn remove(dir: &Path, alias: &str, log: &mut dyn FnMut(&str)) -> Result<String, String> {
    let root = crate::project::root_of(dir)?;
    let dir = root.as_path();
    let wants = read_manifest(dir)?;
    if !wants.iter().any(|w| w.alias == alias) {
        let names: Vec<&str> = wants.iter().map(|w| w.alias.as_str()).collect();
        return Err(format!(
            "{MANIFEST} has no package `{alias}`{}",
            if names.is_empty() {
                String::new()
            } else {
                format!(" (it has {})", names.join(", "))
            }
        ));
    }
    write_want(dir, alias, None)?;
    install(dir, log)?;
    Ok(format!("removed {alias} from {MANIFEST}"))
}

/// What a package gives the game's code, as `rivet add` reports it.
pub fn describe(inst: &Installed, alias: &str) -> Result<String, String> {
    if let Some((_, l)) = inst.luau_roots().into_iter().find(|(a, _)| a == alias) {
        let read = luau::read_package(&inst.luau_dir(l), alias)?;
        let mut out = format!("{}: `use {alias}`, then", l.id());
        let mut names: Vec<String> = read
            .library
            .functions
            .iter()
            .map(|(n, _)| format!("{alias}.{n}()"))
            .collect();
        names.extend(read.library.consts.keys().map(|n| format!("{alias}.{n}")));
        names.sort();
        names.dedup();
        out.push(' ');
        out.push_str(&if names.is_empty() {
            "nothing Rivet can type".to_string()
        } else {
            names.join(", ")
        });
        if !read.types.is_empty() {
            let types: Vec<String> = read
                .types
                .iter()
                .map(|t| {
                    if t.params.is_empty() {
                        t.name.clone()
                    } else {
                        format!("{}[{}]", t.name, t.params.join(", "))
                    }
                })
                .collect();
            out.push_str(&format!("\n  types: {}", types.join(", ")));
        }
        for (what, why) in &read.left_out {
            out.push_str(&format!("\n  left out: {what}: {why}"));
        }
        // What it reaches, itself left out.
        let mut reach = vec![l.id()];
        let mut k = 0;
        while k < reach.len() {
            if let Some(p) = inst.lock.luau_by_id(&reach[k]) {
                for (_, d) in &p.deps {
                    if !reach.contains(d) {
                        reach.push(d.clone());
                    }
                }
            }
            k += 1;
        }
        let deps = reach.len() - 1;
        if deps > 0 {
            out.push_str(&format!(
                "\n  with {deps} package{} it needs",
                if deps == 1 { "" } else { "s" }
            ));
        }
        return Ok(out);
    }
    Ok(format!(
        "a Rivet package: `use {alias}.{{name}}` reads packages/{alias}/lib.rivet"
    ))
}

// ---- Where packages go in the place -----------------------------------------

/// A game's Luau packages as instances: a `Packages` folder for each side,
/// laid out as Wally lays one out, and the same as files for the tests.
///
/// ```text
/// Packages/
///   astar                      return require(script.Parent._Index["daemon6109_astar-pathfinding@1.1.8"]["astar-pathfinding"])
///   _Index/
///     daemon6109_astar-pathfinding@1.1.8/
///       astar-pathfinding/     the package's own instances
///       Signal                 a dependency, by the package's name for it
///     outerfaith+format_number@0.1.0/
///       format_number/         a pesde package's instances, its code in `src`
///         src/
///         roblox_packages/
///           Signal             its dependency, where pesde puts it
/// ```
#[derive(Debug, Clone, Default)]
pub struct Layout {
    /// The server's `Packages` folder, in `ServerScriptService.Rivet`.
    pub server: Option<tree::Item>,
    /// The client's, without the packages that only the server may hold.
    pub client: Option<tree::Item>,
    /// The tests' copy, by path from the tests' module: the same modules,
    /// each requiring the next by a path, since there is no `script` off
    /// Roblox.
    pub test_files: Vec<(String, String)>,
}

/// A package's code as an Instance path, `["name"]["src"]`, and as a file
/// path, `name/src`, from its folder in `_Index`.
fn lib_paths(l: &LockedLuau, lib: &[String]) -> (String, String) {
    let mut inst = format!("[\"{}\"]", l.short());
    let mut file = l.short().to_string();
    for n in lib {
        inst.push_str(&format!("[\"{n}\"]"));
        file.push('/');
        file.push_str(n);
    }
    (inst, file)
}

/// The module, in the tests' `Packages`, that hands a package the tests'
/// stand-ins for Roblox's globals: their `task` on the tests' clock, `warn`,
/// `os` and `Vector3`. The tests' module fills it before it requires a
/// package.
pub const STAND_IN_MODULE: &str = "rivet_roblox";

/// Put before a package's own first line off Roblox, on that line, so its
/// lines keep their numbers.
pub const STAND_INS: &str = "local rivet_roblox = require(\"@rivet_roblox/rivet_roblox\"); local task, warn, os, Vector3, Random = rivet_roblox.task, rivet_roblox.warn, rivet_roblox.os, rivet_roblox.Vector3, rivet_roblox.Random; ";

/// The stand-in module: the tests' module fills in their own globals, and
/// `Random` is its own, a Park-Miller generator from its seed, since a
/// package may make one as it loads.
const STAND_IN_TEXT: &str = r#"-- Written by Rivet: Roblox's globals as the tests stand in for them, for the packages.
local Random = {}
Random.__index = Random
local function new(seed: number?)
	local s = math.floor(seed or os.clock() * 1e6) % 2147483647
	if s <= 0 then
		s += 2147483646
	end
	return setmetatable({ s = s }, Random)
end
function Random.NextNumber(self: any, min: number?, max: number?): number
	self.s = self.s * 16807 % 2147483647
	local lo, hi = min or 0, max or 1
	return lo + (self.s - 1) / 2147483646 * (hi - lo)
end
function Random.NextInteger(self: any, min: number, max: number): number
	return min + math.floor(self:NextNumber() * (max - min + 1))
end
return { Random = { new = new } }
"#;

/// The `Packages` folders of an installed game.
pub fn layout(inst: &Installed) -> Result<Layout, String> {
    let lock = &inst.lock;
    if lock.luau.is_empty() {
        return Ok(Layout::default());
    }
    let mut tops = Vec::new();
    for l in &lock.luau {
        let p =
            tree::package(&inst.luau_dir(l), l.short()).map_err(|e| format!("{}: {e}", l.id()))?;
        tops.push(p);
    }
    let lib_of = |id: &str| -> Result<(&LockedLuau, &[String]), String> {
        let i = lock
            .luau
            .iter()
            .position(|l| l.id() == id)
            .ok_or_else(|| format!("rivet.lock names {id}, which it doesn't hold"))?;
        Ok((&lock.luau[i], tops[i].lib.as_slice()))
    };
    let mut index_server = Vec::new();
    let mut index_client = Vec::new();
    let mut tests = Vec::new();
    for (i, l) in lock.luau.iter().enumerate() {
        let mut top = tops[i].top.clone();
        let at = format!("Packages/{INDEX}/{}", l.folder());
        let mut links = Vec::new();
        for (alias, dep) in &l.deps {
            let (d, dlib) = lib_of(dep).map_err(|_| {
                format!("rivet.lock: {} needs {dep}, which it doesn't hold", l.id())
            })?;
            let (dinst, dfile) = lib_paths(d, dlib);
            let note = format!("-- Written by Rivet: {} as {} names it.\n", d.id(), l.name);
            if l.is_pesde() {
                // In the package's own `roblox_packages`, as pesde puts it.
                links.push(tree::Item::module(
                    alias,
                    format!(
                        "{note}return require(script.Parent.Parent.Parent.Parent[\"{}\"]{dinst})\n",
                        d.folder()
                    ),
                ));
                tests.push((
                    format!("{at}/{}/{}/{alias}.luau", l.short(), pesde::DEPS_FOLDER),
                    format!("return require(\"../../../{}/{dfile}\")\n", d.folder()),
                ));
            } else {
                links.push(tree::Item::module(
                    alias,
                    format!(
                        "{note}return require(script.Parent.Parent[\"{}\"]{dinst})\n",
                        d.folder()
                    ),
                ));
                tests.push((
                    format!("{at}/{alias}.luau"),
                    format!("return require(\"../{}/{dfile}\")\n", d.folder()),
                ));
            }
        }
        // The tests' links were written above, as files that require by
        // path; these require by Instance. Off Roblox, the package's own
        // files see the tests' stand-ins for Roblox's globals.
        let from = tests.len();
        top.test_files(&at, &mut tests);
        for (_, text) in &mut tests[from..] {
            text.insert_str(0, STAND_INS);
        }
        let folder = if l.is_pesde() {
            if !links.is_empty() {
                top.children
                    .push(tree::Item::folder(pesde::DEPS_FOLDER, links));
            }
            tree::Item::folder(&l.folder(), vec![top])
        } else {
            let mut f = tree::Item::folder(&l.folder(), vec![top]);
            f.children.extend(links);
            f
        };
        if l.realm != "server" {
            index_client.push(folder.clone());
        }
        index_server.push(folder);
    }
    let mut roots_server = Vec::new();
    let mut roots_client = Vec::new();
    for (alias, l, users) in inst.libraries() {
        let (_, lib) = lib_of(&l.id())?;
        let (linst, lfile) = lib_paths(l, lib);
        let called: Vec<String> = users
            .iter()
            .map(|(owner, name)| match owner {
                None => format!("the game calls `{name}`"),
                Some(o) => format!("{o} calls `{name}`"),
            })
            .collect();
        let link = tree::Item::module(
            &alias,
            format!(
                "-- Written by Rivet: {}, which {}.\nreturn require(script.Parent._Index[\"{}\"]{linst})\n",
                l.id(),
                called.join(" and "),
                l.folder(),
            ),
        );
        tests.push((
            format!("Packages/{alias}.luau"),
            format!("return require(\"./{INDEX}/{}/{lfile}\")\n", l.folder()),
        ));
        if l.realm != "server" {
            roots_client.push(link.clone());
        }
        roots_server.push(link);
    }
    tests.push((
        format!("Packages/{STAND_IN_MODULE}.luau"),
        STAND_IN_TEXT.into(),
    ));
    tests.push((
        ".luaurc".into(),
        format!("{{ \"aliases\": {{ \"{STAND_IN_MODULE}\": \"./Packages\" }} }}\n"),
    ));
    let folder = |mut roots: Vec<tree::Item>, index: Vec<tree::Item>| {
        roots.push(tree::Item::folder(INDEX, index));
        tree::Item::folder("Packages", roots)
    };
    let client = (!roots_client.is_empty()).then(|| folder(roots_client, index_client));
    Ok(Layout {
        server: Some(folder(roots_server, index_server)),
        client,
        test_files: tests,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn rel(version: &str, deps: &[(&str, &str, &str)]) -> Release {
        Release {
            version: Version::parse(version).unwrap(),
            realm: "shared".into(),
            deps: deps
                .iter()
                .map(|(a, n, r)| (a.to_string(), n.to_string(), Req::parse(r).unwrap(), false))
                .collect(),
        }
    }

    fn index(name: &str) -> Result<Vec<Release>, String> {
        Ok(match name {
            "a/app" => vec![rel(
                "1.0.0",
                &[("Fusion", "e/fusion", "0.2"), ("Story", "f/story", "1")],
            )],
            "f/story" => vec![rel("1.0.0", &[("Fusion", "e/fusion", "0.3")])],
            "e/fusion" => vec![rel("0.2.0", &[]), rel("0.2.1", &[]), rel("0.3.0", &[])],
            "p/photo" => vec![rel(
                "1.0.0",
                &[("Trove", "s/trove", "1.5.1"), ("Par", "p/par", "1")],
            )],
            "p/par" => vec![rel("1.0.0", &[("Trove", "s/trove", "=1.5.1")])],
            "s/trove" => vec![rel("1.5.1", &[]), rel("1.6.0", &[])],
            _ => return Err(format!("no {name}")),
        })
    }

    fn ids(lock: &[LockedLuau]) -> Vec<String> {
        lock.iter().map(|l| l.id()).collect()
    }

    #[test]
    fn two_lines_side_by_side() {
        let (game, lock) = resolve(
            &[("app".into(), "a/app".into(), Req::parse("1").unwrap())],
            &[],
            &mut index,
        )
        .unwrap();
        assert_eq!(game, vec![("app".to_string(), "a/app@1.0.0".to_string())]);
        assert_eq!(
            ids(&lock),
            [
                "a/app@1.0.0",
                "e/fusion@0.2.1",
                "e/fusion@0.3.0",
                "f/story@1.0.0"
            ]
        );
        let story = lock.iter().find(|l| l.name == "f/story").unwrap();
        assert_eq!(
            story.deps,
            vec![("Fusion".to_string(), "e/fusion@0.3.0".to_string())]
        );
    }

    #[test]
    fn one_version_that_fits_both() {
        let (_, lock) = resolve(
            &[("photo".into(), "p/photo".into(), Req::parse("1").unwrap())],
            &[],
            &mut index,
        )
        .unwrap();
        assert_eq!(
            ids(&lock),
            ["p/par@1.0.0", "p/photo@1.0.0", "s/trove@1.5.1"]
        );
    }

    #[test]
    fn a_locked_version_stays() {
        let (_, lock) = resolve(
            &[("f".into(), "e/fusion".into(), Req::parse("0.2").unwrap())],
            &[("e/fusion".into(), Version::parse("0.2.0").unwrap())],
            &mut index,
        )
        .unwrap();
        assert_eq!(ids(&lock), ["e/fusion@0.2.0"]);
    }

    #[test]
    fn sources() {
        assert_eq!(
            Source::parse("Daemon6109/astar-pathfinding@1.1")
                .unwrap()
                .write(),
            "daemon6109/astar-pathfinding@1.1"
        );
        assert_eq!(
            Source::parse("../shapes").unwrap(),
            Source::Path("../shapes".into())
        );
        assert_eq!(
            Source::parse("https://github.com/o/shapes.git#v1").unwrap(),
            Source::Git {
                url: "https://github.com/o/shapes.git".into(),
                rev: Some("v1".into())
            }
        );
        assert!(Source::parse("nothing").is_err());
        assert!(
            Source::parse("@rbxts/ripple")
                .unwrap_err()
                .starts_with("`@rbxts/ripple` is a package from npm")
        );
        assert_eq!(
            default_alias(&Source::parse("daemon6109/astar-pathfinding").unwrap()),
            "astar_pathfinding"
        );
        assert!(check_alias("math").is_err());
        assert!(check_alias("Astar").is_err());
        assert!(check_alias("astar").is_ok());
    }
}

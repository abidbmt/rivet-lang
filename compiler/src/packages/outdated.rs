//! `anvil outdated`: each package the game names, at the version
//! `anvil.lock` holds, beside the newest its requirement fits and the newest
//! there is. With `--update` each moves to what fits; with `--latest` its
//! requirement in `anvil.toml` is raised first, so it moves to the newest.
//!
//! ```text
//! package  from                    locked  fits   latest
//! trove    sleitnick/trove@1.1.0   1.1.0   1.1.2  2.0.0
//! dice     anvil:you/dice@0.1.0    0.1.0   0.1.0  0.2.0
//! ```
//!
//! A Wally or pesde package's versions come from its registry's index, a
//! Anvil one's from the game's Anvil registry, and a git one's from the
//! repository's branches and tags (`git ls-remote`): what fits is the commit
//! its branch or tag names now, and the latest is its newest version tag. A
//! folder's package is copied again on every build, so it is never behind.

use std::path::Path;

use super::semver::{Req, Version};
use super::{Lock, MANIFEST, Source, Want, read_manifest, registry, write_want};

/// One package of the game, as `anvil outdated` shows it.
pub struct Row {
    pub alias: String,
    /// Where it comes from, as `anvil.toml` writes it.
    pub from: String,
    /// What `anvil.lock` holds: a version, or a commit's first 7 digits.
    pub locked: Option<String>,
    /// The newest its requirement takes: a version, or the commit its
    /// branch or tag names now.
    pub fits: Option<String>,
    /// The newest version there is; for git, the newest version tag.
    pub latest: Option<String>,
    /// Its source with the requirement raised to `latest`, when the
    /// requirement doesn't take it.
    pub raised: Option<Source>,
}

impl Row {
    /// Whether `--update` would move it.
    fn moves(&self) -> bool {
        self.fits.is_some() && self.fits != self.locked
    }

    /// Whether it is behind: `--update` or `--latest` would move it.
    fn behind(&self) -> bool {
        self.moves() || self.raised.is_some()
    }
}

/// The newest version that `req` takes: a pre-release only when nothing
/// else fits.
fn newest<'v>(versions: impl Iterator<Item = &'v Version> + Clone, req: &Req) -> Option<Version> {
    let fits = versions.filter(|v| req.matches(v));
    fits.clone()
        .filter(|v| v.pre.is_empty())
        .max()
        .or_else(|| fits.max())
        .cloned()
}

/// The newest of all, pre-releases left out while there is anything else.
fn newest_of_all<'v>(versions: impl Iterator<Item = &'v Version> + Clone) -> Option<Version> {
    versions
        .clone()
        .filter(|v| v.pre.is_empty())
        .max()
        .or_else(|| versions.max())
        .cloned()
}

/// The game's packages that come from a registry or git, each with its
/// versions, in the order `anvil.toml` names them.
pub fn rows(dir: &Path, wants: &[Want], log: &mut dyn FnMut(&str)) -> Result<Vec<Row>, String> {
    let lock = Lock::read(dir)?.unwrap_or_default();
    let mut opened: Option<registry::Registry> = None;
    let mut out = Vec::new();
    for w in wants {
        let from = w.source.write();
        let row = match &w.source {
            Source::Path(_) => continue,
            Source::Registry { name, req } => {
                let list = super::fetch_index(name)?;
                let versions = list.iter().map(|r| &r.version);
                let locked = lock
                    .game
                    .iter()
                    .find(|(a, _)| *a == w.alias)
                    .and_then(|(_, id)| id.rsplit_once('@'))
                    .map(|(_, v)| v.to_string());
                let latest = newest_of_all(versions.clone());
                let raised =
                    latest
                        .as_ref()
                        .filter(|l| !req.matches(l))
                        .map(|l| Source::Registry {
                            name: name.clone(),
                            req: Req::caret(l),
                        });
                Row {
                    alias: w.alias.clone(),
                    from,
                    locked,
                    fits: newest(versions, req).map(|v| v.to_string()),
                    latest: latest.map(|v| v.to_string()),
                    raised,
                }
            }
            Source::Anvil { name, req } => {
                if opened.is_none() {
                    let address = registry::named(dir)?.ok_or_else(|| {
                        format!(
                            "`{from}` is in an Anvil registry, and {} names none",
                            dir.join(MANIFEST).display()
                        )
                    })?;
                    opened = Some(registry::open(&address, true, false, log)?);
                }
                let list = opened.as_ref().unwrap().releases(name)?;
                let versions = list.iter().map(|r| &r.version);
                let locked = lock
                    .anvil
                    .iter()
                    .find(|r| r.alias == w.alias && r.source == from)
                    .and_then(|r| r.release.as_ref())
                    .map(|(v, _)| v.to_string());
                let latest = newest_of_all(versions.clone());
                let raised = latest
                    .as_ref()
                    .filter(|l| !req.matches(l))
                    .map(|l| Source::Anvil {
                        name: name.clone(),
                        req: Req::caret(l),
                    });
                Row {
                    alias: w.alias.clone(),
                    from,
                    locked,
                    fits: newest(versions, req).map(|v| v.to_string()),
                    latest: latest.map(|v| v.to_string()),
                    raised,
                }
            }
            Source::Git { url, rev } => {
                let refs = remote_refs(url)?;
                let locked = lock
                    .anvil
                    .iter()
                    .find(|r| r.alias == w.alias && r.source == from)
                    .and_then(|r| r.commit.as_deref())
                    .map(short);
                let fits = match rev.as_deref() {
                    None => refs
                        .iter()
                        .find(|(_, r)| r == "HEAD")
                        .map(|(c, _)| short(c)),
                    Some(r) if is_commit(r) => Some(short(r)),
                    Some(r) => commit_of(&refs, r).map(short),
                };
                // The newest version tag, and the version the rev names.
                let tags: Vec<(Version, &str)> = refs
                    .iter()
                    .filter_map(|(_, r)| r.strip_prefix("refs/tags/"))
                    .filter(|t| !t.ends_with("^{}"))
                    .filter_map(|t| Some((tag_version(t)?, t)))
                    .collect();
                let latest = newest_of_all(tags.iter().map(|(v, _)| v))
                    .and_then(|v| tags.iter().find(|(t, _)| *t == v))
                    .map(|(v, t)| (v.clone(), t.to_string()));
                let now = rev.as_deref().and_then(tag_version);
                let raised = match (&latest, now) {
                    (Some((newest, tag)), Some(now)) if *newest > now => Some(Source::Git {
                        url: url.clone(),
                        rev: Some(tag.clone()),
                    }),
                    _ => None,
                };
                Row {
                    alias: w.alias.clone(),
                    from,
                    locked,
                    fits,
                    latest: latest.map(|(_, t)| t),
                    raised,
                }
            }
        };
        out.push(row);
    }
    Ok(out)
}

/// A commit's first 7 digits, as git shows it.
fn short(commit: &str) -> String {
    commit.chars().take(7).collect()
}

/// Whether a rev is a commit, written out: 7 to 40 hex digits.
fn is_commit(rev: &str) -> bool {
    (7..=40).contains(&rev.len()) && rev.chars().all(|c| c.is_ascii_hexdigit())
}

/// A tag's version: `v1.2.0` and `1.2.0` are 1.2.0.
fn tag_version(tag: &str) -> Option<Version> {
    Version::parse(tag.strip_prefix('v').unwrap_or(tag)).ok()
}

/// The commit a branch or tag names, a tag's own commit before the tag.
fn commit_of<'r>(refs: &'r [(String, String)], rev: &str) -> Option<&'r str> {
    let find = |name: &str| {
        refs.iter()
            .find(|(_, r)| r == name)
            .map(|(c, _)| c.as_str())
    };
    find(&format!("refs/tags/{rev}^{{}}"))
        .or_else(|| find(&format!("refs/tags/{rev}")))
        .or_else(|| find(&format!("refs/heads/{rev}")))
}

/// Every branch and tag of a git repository, with its commit.
fn remote_refs(url: &str) -> Result<Vec<(String, String)>, String> {
    let out = std::process::Command::new("git")
        .args(["ls-remote", url])
        .output()
        .map_err(|e| format!("could not run git, which Anvil reads git packages with: {e}"))?;
    if !out.status.success() {
        return Err(format!(
            "git ls-remote {url}: {}",
            String::from_utf8_lossy(&out.stderr).trim()
        ));
    }
    Ok(String::from_utf8_lossy(&out.stdout)
        .lines()
        .filter_map(|l| {
            let (commit, name) = l.split_once('\t')?;
            Some((commit.trim().to_string(), name.trim().to_string()))
        })
        .collect())
}

/// The packages `names` picks, or every one when it is empty.
fn picked<'w>(wants: &'w [Want], names: &[String]) -> Result<Vec<&'w Want>, String> {
    for n in names {
        if !wants.iter().any(|w| w.alias == *n) {
            let all: Vec<&str> = wants.iter().map(|w| w.alias.as_str()).collect();
            return Err(format!(
                "`{n}` is not a package of this game: {MANIFEST} names {}",
                if all.is_empty() {
                    "none".to_string()
                } else {
                    all.join(", ")
                }
            ));
        }
    }
    Ok(wants
        .iter()
        .filter(|w| names.is_empty() || names.contains(&w.alias))
        .collect())
}

/// `anvil outdated`: the table of packages that are behind, and what to run.
pub fn outdated(dir: &Path, names: &[String], log: &mut dyn FnMut(&str)) -> Result<String, String> {
    let root = crate::project::root_of(dir)?;
    let wants = read_manifest(&root)?;
    let picked: Vec<Want> = picked(&wants, names)?.into_iter().cloned().collect();
    let rows = rows(&root, &picked, log)?;
    if rows.is_empty() {
        return Ok("no package of this game comes from a registry or git".into());
    }
    let behind: Vec<&Row> = rows.iter().filter(|r| r.behind()).collect();
    if behind.is_empty() {
        return Ok(format!(
            "every package is up to date ({} of {})",
            rows.len(),
            rows.len()
        ));
    }
    let cell = |s: &Option<String>| s.clone().unwrap_or_else(|| "-".into());
    let mut table: Vec<[String; 5]> = vec![[
        "package".into(),
        "from".into(),
        "locked".into(),
        "fits".into(),
        "latest".into(),
    ]];
    for r in &behind {
        table.push([
            r.alias.clone(),
            r.from.clone(),
            cell(&r.locked),
            cell(&r.fits),
            cell(&r.latest),
        ]);
    }
    let widths: Vec<usize> = (0..5)
        .map(|c| table.iter().map(|row| row[c].len()).max().unwrap_or(0))
        .collect();
    let mut out = String::new();
    for row in &table {
        let line: Vec<String> = row
            .iter()
            .enumerate()
            .map(|(c, s)| format!("{s:<w$}", w = widths[c]))
            .collect();
        out.push_str(line.join("  ").trim_end());
        out.push('\n');
    }
    let project = if dir == Path::new(".") {
        String::new()
    } else {
        format!(" {}", dir.display())
    };
    out.push_str(&format!(
        "\n{} of {} {} behind: `anvil outdated{project} --update` takes what each requirement fits, and `--latest` the latest, raising the requirement in {MANIFEST}",
        behind.len(),
        rows.len(),
        if behind.len() == 1 { "is" } else { "are" },
    ));
    Ok(out)
}

/// `anvil outdated --update`: each package `names` picks, or every one,
/// moved to the newest its requirement fits; with `latest`, to the newest
/// of all, its requirement in `anvil.toml` raised to take it. Says what
/// moved.
pub fn update(
    dir: &Path,
    names: &[String],
    latest: bool,
    log: &mut dyn FnMut(&str),
) -> Result<String, String> {
    let root = crate::project::root_of(dir)?;
    let dir = root.as_path();
    let manifest_before = std::fs::read_to_string(dir.join(MANIFEST)).ok();
    let mut wants = read_manifest(dir)?;
    let mut said = Vec::new();
    if latest {
        let picked: Vec<Want> = picked(&wants, names)?.into_iter().cloned().collect();
        for r in rows(dir, &picked, log)? {
            if let Some(source) = &r.raised {
                write_want(dir, &r.alias, Some(source))?;
                said.push(format!(
                    "{} = \"{}\" in {MANIFEST}, which was \"{}\"",
                    r.alias,
                    source.write(),
                    r.from
                ));
            }
        }
        wants = read_manifest(dir)?;
    }
    let picked: Vec<Want> = picked(&wants, names)?.into_iter().cloned().collect();
    let old = Lock::read(dir)?.unwrap_or_default();
    // What the lock holds for the picked packages goes, so the install
    // takes the newest that fits; the rest stays as it is.
    let mut freed = old.clone();
    for w in &picked {
        match &w.source {
            Source::Registry { name, .. } => {
                freed.luau.retain(|l| l.name != *name);
                freed.game.retain(|(a, _)| *a != w.alias);
            }
            Source::Anvil { .. } | Source::Git { .. } => {
                freed.anvil.retain(|r| r.alias != w.alias);
            }
            Source::Path(_) => {}
        }
    }
    if names.is_empty() {
        freed.luau.clear();
        freed.game.clear();
        freed.anvil.clear();
    }
    let done = super::install_from(dir, Some(freed), log);
    if let Err(e) = done {
        // Leave anvil.toml as it was.
        if let Some(t) = &manifest_before {
            let _ = std::fs::write(dir.join(MANIFEST), t);
        }
        return Err(e);
    }
    let new = Lock::read(dir)?.unwrap_or_default();
    // What moved: each Luau package by name, each Anvil one by its folder.
    let version_of = |lock: &Lock, name: &str| -> Vec<String> {
        let mut v: Vec<String> = lock
            .luau
            .iter()
            .filter(|l| l.name == name)
            .map(|l| l.version.to_string())
            .collect();
        v.sort();
        v
    };
    let mut names_seen: Vec<&str> = old
        .luau
        .iter()
        .chain(new.luau.iter())
        .map(|l| l.name.as_str())
        .collect();
    names_seen.sort();
    names_seen.dedup();
    for n in names_seen {
        let (a, b) = (version_of(&old, n), version_of(&new, n));
        if a != b {
            said.push(format!(
                "{n} {} → {}",
                if a.is_empty() {
                    "-".into()
                } else {
                    a.join(", ")
                },
                if b.is_empty() {
                    "-".into()
                } else {
                    b.join(", ")
                }
            ));
        }
    }
    let held = |lock: &Lock, alias: &str| -> Option<String> {
        let r = lock.anvil.iter().find(|r| r.alias == alias)?;
        r.release
            .as_ref()
            .map(|(v, _)| v.to_string())
            .or_else(|| r.commit.as_deref().map(short))
    };
    let mut aliases: Vec<&str> = old
        .anvil
        .iter()
        .chain(new.anvil.iter())
        .map(|r| r.alias.as_str())
        .collect();
    aliases.sort();
    aliases.dedup();
    for a in aliases {
        let (x, y) = (held(&old, a), held(&new, a));
        if x != y && (x.is_some() || y.is_some()) {
            said.push(format!(
                "{a} {} → {}",
                x.unwrap_or_else(|| "-".into()),
                y.unwrap_or_else(|| "-".into())
            ));
        }
    }
    if said.is_empty() {
        return Ok(if latest {
            "every package already has its latest version".into()
        } else {
            "every package already has the newest version its requirement fits".into()
        });
    }
    Ok(format!("updated\n{}", said.join("\n")))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn v(s: &str) -> Version {
        Version::parse(s).unwrap()
    }

    #[test]
    fn fits_and_latest() {
        let all = [v("1.1.0"), v("1.1.2"), v("1.2.0-rc1"), v("2.0.0")];
        let req = Req::parse("1.1.0").unwrap();
        assert_eq!(newest(all.iter(), &req), Some(v("1.1.2")));
        assert_eq!(newest_of_all(all.iter()), Some(v("2.0.0")));
        let pre = [v("0.1.0-alpha")];
        assert_eq!(newest_of_all(pre.iter()), Some(v("0.1.0-alpha")));
    }

    #[test]
    fn tags_and_commits() {
        assert_eq!(tag_version("v1.2.0"), Some(v("1.2.0")));
        assert_eq!(tag_version("main"), None);
        assert!(is_commit("59680b8"));
        assert!(!is_commit("main"));
        let refs = vec![
            ("aaa".to_string(), "refs/tags/v1.0".to_string()),
            ("bbb".to_string(), "refs/tags/v1.0^{}".to_string()),
            ("ccc".to_string(), "refs/heads/main".to_string()),
        ];
        assert_eq!(commit_of(&refs, "v1.0"), Some("bbb"));
        assert_eq!(commit_of(&refs, "main"), Some("ccc"));
    }
}

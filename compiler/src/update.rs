//! `anvil update`: the newest build of anvil, luau and the VS Code extension,
//! from the release "latest" that CI makes on every merge to main, installed
//! by that build's own `anvil setup`.

use std::path::Path;
use std::process::Command;

use crate::cloud;
use crate::version;

const REPO: &str = "abidbmt/rivet-lang";

/// Where GitHub's API is: `$ANVIL_GITHUB`, or GitHub's own address.
fn base() -> String {
    std::env::var("ANVIL_GITHUB")
        .ok()
        .filter(|b| !b.is_empty())
        .unwrap_or_else(|| "https://api.github.com".into())
        .trim_end_matches('/')
        .to_string()
}

/// The release's file for this system.
fn asset_name() -> String {
    format!("anvil-{}.zip", std::env::consts::OS)
}

/// A GitHub login, if there is one: `$GITHUB_TOKEN` or `$GH_TOKEN`, then the
/// GitHub CLI's. Anvil's releases are public, so none is needed; with one,
/// GitHub allows more requests an hour.
fn token() -> Option<String> {
    for var in ["GITHUB_TOKEN", "GH_TOKEN"] {
        if let Ok(t) = std::env::var(var)
            && !t.trim().is_empty()
        {
            return Some(t.trim().to_string());
        }
    }
    let out = Command::new("gh").args(["auth", "token"]).output().ok()?;
    let t = String::from_utf8_lossy(&out.stdout).trim().to_string();
    (out.status.success() && !t.is_empty()).then_some(t)
}

/// `anvil update`: says so and does nothing when this anvil is the newest.
pub fn update() -> Result<String, String> {
    let auth = token().map(|t| format!("Bearer {t}"));
    let with_auth = |accept: &'static str| {
        let mut h = vec![("Accept", accept), ("User-Agent", "anvil")];
        if let Some(a) = &auth {
            h.push(("Authorization", a.as_str()));
        }
        h
    };
    let headers = with_auth("application/vnd.github+json");
    // The newest numbered release, as GitHub marks it.
    let url = format!("{}/repos/{REPO}/releases/latest", base());
    let answer = cloud::send_with("GET", &url, &headers, &cloud::Body::None, None)?;
    match answer.status {
        200 => {}
        401 | 403 | 404 => {
            return Err(format!(
                "GitHub gave {} for the release \"latest\": too many requests this hour \
                 without a login (set GITHUB_TOKEN), or there is no release yet",
                answer.status
            ));
        }
        n => return Err(format!("GitHub gave {n} for the release \"latest\"")),
    }
    let release = crate::json::parse(&answer.text())?;
    let tag = release.get_str("tag_name").unwrap_or("");
    let newest = version::parse(tag)
        .ok_or_else(|| format!("the newest release's tag, `{tag}`, is no version"))?;
    let newest_text = tag.trim_start_matches('v');
    if let Some(have) = version::RELEASE.and_then(version::parse)
        && have >= newest
    {
        return Ok(format!(
            "anvil {} is the newest release\n",
            version::RELEASE.unwrap_or_default()
        ));
    }
    let name = asset_name();
    let asset = release
        .get("assets")
        .map(|a| a.arr())
        .unwrap_or_default()
        .iter()
        .find(|a| a.get_str("name") == Some(name.as_str()))
        .ok_or_else(|| {
            format!("release {newest_text} has no {name}, so build anvil from the repository")
        })?;
    let id = asset
        .get("id")
        .and_then(|i| i.num())
        .ok_or("the release's file has no id")? as u64;

    let dir = std::env::temp_dir().join(format!("anvil-update-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    let zip = dir.join(&name);
    let file_url = format!("{}/repos/{REPO}/releases/assets/{id}", base());
    let got = cloud::get_following_with(&file_url, &with_auth("application/octet-stream"), &zip)?;
    if got.status != 200 {
        return Err(format!("GitHub gave {} for {name}", got.status));
    }
    let bytes = std::fs::read(&zip).map_err(|e| format!("{}: {e}", zip.display()))?;
    let unzipped = dir.join("build");
    crate::packages::unpack(&bytes, &unzipped).map_err(|e| format!("{name}: {e}"))?;
    let new = unzipped.join(format!("anvil{}", std::env::consts::EXE_SUFFIX));
    if !new.is_file() {
        return Err(format!("{name} holds no anvil"));
    }
    executable(&new);
    executable(&unzipped.join(format!("luau{}", std::env::consts::EXE_SUFFIX)));

    match version::RELEASE {
        Some(have) => println!("downloaded anvil {newest_text} (this is {have})"),
        None => println!("downloaded anvil {newest_text}"),
    }
    // The new anvil installs itself, so what setup does is always the newest.
    let status = Command::new(&new)
        .arg("setup")
        .status()
        .map_err(|e| format!("{}: {e}", new.display()))?;
    let _ = std::fs::remove_dir_all(&dir);
    if status.success() {
        Ok(String::new())
    } else {
        Err("the new anvil's setup failed".to_string())
    }
}

#[cfg(unix)]
fn executable(path: &Path) {
    use std::os::unix::fs::PermissionsExt;
    if path.is_file() {
        let _ = std::fs::set_permissions(path, std::fs::Permissions::from_mode(0o755));
    }
}

#[cfg(not(unix))]
fn executable(_: &Path) {}

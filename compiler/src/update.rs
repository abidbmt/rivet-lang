//! `rivet update`: the newest build of rivet, luau and the VS Code extension,
//! from the release "latest" that CI makes on every merge to main, installed
//! by that build's own `rivet setup`.

use std::path::Path;
use std::process::Command;

use crate::cloud;

/// The commit this rivet was built from, when CI built it.
pub const COMMIT: Option<&str> = option_env!("RIVET_COMMIT");

const REPO: &str = "abidbmt/rivet-lang";

/// Where GitHub's API is: `$RIVET_GITHUB`, or GitHub's own address.
fn base() -> String {
    std::env::var("RIVET_GITHUB")
        .ok()
        .filter(|b| !b.is_empty())
        .unwrap_or_else(|| "https://api.github.com".into())
        .trim_end_matches('/')
        .to_string()
}

/// The release's file for this system.
fn asset_name() -> String {
    format!("rivet-{}.zip", std::env::consts::OS)
}

/// A GitHub login, since the repository is private: `$GITHUB_TOKEN` or
/// `$GH_TOKEN`, then the GitHub CLI's, then the one git keeps for github.com
/// (Git Credential Manager on Windows), which may ask to sign in once.
fn token() -> Result<String, String> {
    for var in ["GITHUB_TOKEN", "GH_TOKEN"] {
        if let Ok(t) = std::env::var(var)
            && !t.trim().is_empty()
        {
            return Ok(t.trim().to_string());
        }
    }
    if let Ok(out) = Command::new("gh").args(["auth", "token"]).output()
        && out.status.success()
    {
        let t = String::from_utf8_lossy(&out.stdout).trim().to_string();
        if !t.is_empty() {
            return Ok(t);
        }
    }
    if let Some(t) = git_credential() {
        return Ok(t);
    }
    Err(
        "rivet update needs your GitHub login, since Rivet's repository is private. \
         Sign in once with `git clone https://github.com/abidbmt/rivet-lang` (or `gh auth login`), \
         or set GITHUB_TOKEN"
            .to_string(),
    )
}

fn git_credential() -> Option<String> {
    use std::io::Write;
    let mut child = Command::new("git")
        .args(["credential", "fill"])
        .stdin(std::process::Stdio::piped())
        .stdout(std::process::Stdio::piped())
        .stderr(std::process::Stdio::inherit())
        .spawn()
        .ok()?;
    child
        .stdin
        .take()?
        .write_all(b"protocol=https\nhost=github.com\n\n")
        .ok()?;
    let out = child.wait_with_output().ok()?;
    if !out.status.success() {
        return None;
    }
    String::from_utf8_lossy(&out.stdout)
        .lines()
        .find_map(|l| l.strip_prefix("password="))
        .map(|p| p.trim().to_string())
        .filter(|p| !p.is_empty())
}

/// `rivet update`: says so and does nothing when this rivet is the newest.
pub fn update() -> Result<String, String> {
    let token = token()?;
    let auth = format!("Bearer {token}");
    let headers = [
        ("Authorization", auth.as_str()),
        ("Accept", "application/vnd.github+json"),
        ("User-Agent", "rivet"),
    ];
    let url = format!("{}/repos/{REPO}/releases/tags/latest", base());
    let answer = cloud::send_with("GET", &url, &headers, &cloud::Body::None, None)?;
    match answer.status {
        200 => {}
        401 | 403 | 404 => {
            return Err(format!(
                "GitHub gave {} for the release \"latest\": the login found can't see {REPO}, \
                 or there is no release yet",
                answer.status
            ));
        }
        n => return Err(format!("GitHub gave {n} for the release \"latest\"")),
    }
    let release = crate::json::parse(&answer.text())?;
    let commit = release.get_str("target_commitish").unwrap_or("");
    let short = &commit[..commit.len().min(12)];
    if COMMIT.is_some_and(|c| c == commit) {
        return Ok(format!(
            "rivet is already the newest build (main at {short})\n"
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
            format!(
                "the release has no {name}: builds are made for Windows only, so build rivet from the repository"
            )
        })?;
    let id = asset
        .get("id")
        .and_then(|i| i.num())
        .ok_or("the release's file has no id")? as u64;

    let dir = std::env::temp_dir().join(format!("rivet-update-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    let zip = dir.join(&name);
    let file_url = format!("{}/repos/{REPO}/releases/assets/{id}", base());
    let got = cloud::get_following_with(
        &file_url,
        &[
            ("Authorization", auth.as_str()),
            ("Accept", "application/octet-stream"),
            ("User-Agent", "rivet"),
        ],
        &zip,
    )?;
    if got.status != 200 {
        return Err(format!("GitHub gave {} for {name}", got.status));
    }
    let bytes = std::fs::read(&zip).map_err(|e| format!("{}: {e}", zip.display()))?;
    let unzipped = dir.join("build");
    crate::packages::unpack(&bytes, &unzipped).map_err(|e| format!("{name}: {e}"))?;
    let new = unzipped.join(format!("rivet{}", std::env::consts::EXE_SUFFIX));
    if !new.is_file() {
        return Err(format!("{name} holds no rivet"));
    }
    executable(&new);
    executable(&unzipped.join(format!("luau{}", std::env::consts::EXE_SUFFIX)));

    println!("downloaded the build of main at {short}");
    // The new rivet installs itself, so what setup does is always the newest.
    let status = Command::new(&new)
        .arg("setup")
        .status()
        .map_err(|e| format!("{}: {e}", new.display()))?;
    let _ = std::fs::remove_dir_all(&dir);
    if status.success() {
        Ok(String::new())
    } else {
        Err("the new rivet's setup failed".to_string())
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

/// `rivet --version`: the commit it was built from.
pub fn version() -> String {
    match COMMIT {
        Some(c) => format!("rivet, built from main at {}\n", &c[..c.len().min(12)]),
        None => "rivet, built here (not by CI)\n".to_string(),
    }
}

//! `rivet setup` and `rivet new`: Rivet put on the PATH with the VS Code
//! extension and the Studio plugin beside it, and a game folder to start from,
//! one of several (`STARTS`), with a GitHub workflow that checks and tests it.

use std::path::{Path, PathBuf};
use std::process::Command;

/// The VS Code extension's package, as the release ships it beside rivet.exe.
pub const EXTENSION: &str = "rivet-vscode-win32-x64.vsix";

/// A game `rivet new` starts from: the repository's `starters/<name>/`.
pub struct Start {
    pub name: &'static str,
    /// What it is, in the list `rivet new` prints.
    pub about: &'static str,
    /// Its files, by their path in the game.
    pub files: &'static [(&'static str, &'static str)],
}

pub const STARTS: &[Start] = &[
    Start {
        name: "pad",
        about: "the smallest game: a pad that changes colour as you step on it",
        files: &[("main.rivet", include_str!("../../starters/pad/main.rivet"))],
    },
    Start {
        name: "obby",
        about: "an obstacle course whose checkpoints are kept between visits",
        files: &[("main.rivet", include_str!("../../starters/obby/main.rivet"))],
    },
    Start {
        name: "round",
        about: "rounds: wait for players, count down, take the most coins, wins kept",
        files: &[(
            "main.rivet",
            include_str!("../../starters/round/main.rivet"),
        )],
    },
    Start {
        name: "lobby",
        about: "a lobby and a match, two places of one game sharing code",
        files: &[
            (
                "rivet.toml",
                include_str!("../../starters/lobby/rivet.toml"),
            ),
            (
                "places.rivet",
                include_str!("../../starters/lobby/places.rivet"),
            ),
            (
                "record.rivet",
                include_str!("../../starters/lobby/record.rivet"),
            ),
            (
                "screen.rivet",
                include_str!("../../starters/lobby/screen.rivet"),
            ),
            (
                "lobby/main.rivet",
                include_str!("../../starters/lobby/lobby/main.rivet"),
            ),
            (
                "match/main.rivet",
                include_str!("../../starters/lobby/match/main.rivet"),
            ),
        ],
    },
];

/// The GitHub workflow every new game gets: Rivet installed from its
/// release, then the game formatted, checked and tested on every push and
/// pull request.
pub const WORKFLOW: &str = include_str!("starter/rivet.yml");

/// What git leaves out of a new game: the build folders.
pub const GITIGNORE: &str = "build/\n";

/// `rivet new <dir> [<start>]`: a folder holding the starting point's game,
/// a workflow that checks and tests it on GitHub, and a `.gitignore`. It
/// writes over nothing.
pub fn new_game(dir: &Path, start: Option<&str>) -> Result<String, String> {
    let list = || {
        STARTS
            .iter()
            .map(|s| format!("  {:<7}{}\n", s.name, s.about))
            .collect::<String>()
    };
    let chosen = start.unwrap_or(STARTS[0].name);
    let Some(start) = STARTS.iter().find(|s| s.name == chosen) else {
        return Err(format!(
            "`{chosen}` is not a starting point; `rivet new <folder> <start>` takes one of\n{}",
            list()
        ));
    };
    let mut files: Vec<(String, &str)> = start
        .files
        .iter()
        .map(|(path, text)| (path.to_string(), *text))
        .collect();
    files.push((".github/workflows/rivet.yml".into(), WORKFLOW));
    files.push((".gitignore".into(), GITIGNORE));
    for (path, _) in &files {
        let at = dir.join(path);
        if at.exists() {
            return Err(format!(
                "{} is already there: `rivet new` writes over nothing",
                at.display()
            ));
        }
    }
    if crate::project::is_game(dir) {
        return Err(format!("{} already holds a game", dir.display()));
    }
    for (path, text) in &files {
        let at = dir.join(path);
        std::fs::create_dir_all(at.parent().unwrap())
            .map_err(|e| format!("{}: {e}", at.display()))?;
        std::fs::write(&at, text).map_err(|e| format!("{}: {e}", at.display()))?;
    }
    let places = crate::project::targets(dir)?;
    let made: Vec<String> = places
        .iter()
        .map(|p| p.join("build").join("place.rbxl").display().to_string())
        .collect();
    let mut out = format!(
        "made {}, from the starting point `{}`: {}\n",
        dir.display(),
        start.name,
        start.about
    );
    out.push_str(&format!(
        "next: rivet dev {}, which makes {}: open {} in Studio\n",
        dir.display(),
        made.join(" and "),
        if made.len() == 1 { "it" } else { "each" },
    ));
    out.push_str(
        ".github/workflows/rivet.yml checks and tests the game on GitHub: while Rivet is private, \
         give the repository a secret RIVET_TOKEN, a GitHub token that can read abidbmt/rivet-lang\n",
    );
    if start.name == STARTS[0].name {
        out.push_str(&format!(
            "other starting points, as `rivet new <folder> <start>`:\n{}",
            {
                STARTS[1..]
                    .iter()
                    .map(|s| format!("  {:<7}{}\n", s.name, s.about))
                    .collect::<String>()
            }
        ));
    }
    Ok(out)
}

/// Where `rivet setup` puts rivet and luau: `%LOCALAPPDATA%\Rivet\bin` on
/// Windows, `~/.rivet/bin` elsewhere.
pub fn install_dir() -> Result<PathBuf, String> {
    if cfg!(windows) {
        let local = std::env::var_os("LOCALAPPDATA").ok_or("LOCALAPPDATA is not set")?;
        Ok(PathBuf::from(local).join("Rivet").join("bin"))
    } else {
        let home = std::env::var_os("HOME").ok_or("HOME is not set")?;
        Ok(PathBuf::from(home).join(".rivet").join("bin"))
    }
}

fn exe(name: &str) -> String {
    format!("{name}{}", std::env::consts::EXE_SUFFIX)
}

/// `rivet setup`: copies this rivet, and the luau beside it, into
/// `install_dir`, puts that folder on the user's PATH, installs the VS Code
/// extension beside it when VS Code's `code` command is there, and puts
/// Rivet's plugin in Studio's plugins folder. Each step says what it did; one
/// that can't be done says what to do by hand.
pub fn setup() -> Result<String, String> {
    let me = std::env::current_exe().map_err(|e| format!("where is rivet: {e}"))?;
    let from = me.parent().ok_or("rivet is in no folder")?.to_path_buf();
    let to = install_dir()?;
    std::fs::create_dir_all(&to).map_err(|e| format!("{}: {e}", to.display()))?;
    let mut out = String::new();

    for name in [exe("rivet"), exe("luau")] {
        let src = from.join(&name);
        let dst = to.join(&name);
        if !src.is_file() {
            if name == exe("luau") && !dst.is_file() {
                out.push_str(&format!(
                    "no {name} beside rivet: `rivet test` and `rivet dev` run tests with luau on the PATH\n"
                ));
            }
            continue;
        }
        if same_file(&src, &dst) {
            out.push_str(&format!("{name} is already in {}\n", to.display()));
            continue;
        }
        // A running rivet.exe can't be overwritten on Windows, but it can be
        // renamed out of the way.
        if dst.exists() {
            let old = to.join(format!("{name}.old"));
            let _ = std::fs::remove_file(&old);
            let _ = std::fs::rename(&dst, &old);
        }
        std::fs::copy(&src, &dst).map_err(|e| format!("{}: {e}", dst.display()))?;
        out.push_str(&format!("copied {name} to {}\n", to.display()));
    }

    out.push_str(&on_path(&to)?);

    let vsix = from.join(EXTENSION);
    if vsix.is_file() {
        out.push_str(&install_extension(&vsix));
    } else {
        out.push_str(&format!(
            "no {EXTENSION} beside rivet, so the VS Code extension was left as it is\n"
        ));
    }
    out.push_str(&match crate::sync::install_plugin()? {
        crate::sync::Installed::Written(file) => format!(
            "put Rivet's Studio plugin in {}: if Studio is open, restart it, and if Studio asks to let Rivet reach 127.0.0.1, allow it\n",
            file.display()
        ),
        crate::sync::Installed::Same(file) => {
            format!("Rivet's Studio plugin is already in {}\n", file.display())
        }
        crate::sync::Installed::NoStudio => {
            "Roblox Studio isn't installed for this user, so Rivet's Studio plugin waits: \
             `rivet dev` puts it in once Studio is there\n"
                .to_string()
        }
    });
    out.push_str("\nOpen a new terminal, then: rivet new my-game\n");
    Ok(out)
}

fn same_file(a: &Path, b: &Path) -> bool {
    match (a.canonicalize(), b.canonicalize()) {
        (Ok(a), Ok(b)) => a == b,
        _ => false,
    }
}

/// Puts `dir` on the user's PATH: in the user's environment on Windows, which
/// new terminals read; elsewhere it says the line to add.
fn on_path(dir: &Path) -> Result<String, String> {
    let shown = dir.display().to_string();
    if !cfg!(windows) {
        let there =
            std::env::var_os("PATH").is_some_and(|p| std::env::split_paths(&p).any(|p| p == dir));
        return Ok(if there {
            format!("{shown} is on the PATH\n")
        } else {
            format!("add {shown} to the PATH: export PATH=\"{shown}:$PATH\"\n")
        });
    }
    // The user's own Path, read and written through .NET, which keeps its
    // other entries and tells running programs it changed. The folder goes in
    // through an environment variable, never inside the script's text.
    let script = "$d = $env:RIVET_BIN; \
        $p = [Environment]::GetEnvironmentVariable('Path', 'User'); \
        $parts = @(); if ($p) { $parts = $p.Split(';') | Where-Object { $_ -ne '' } }; \
        if ($parts -contains $d) { 'there' } else { \
        [Environment]::SetEnvironmentVariable('Path', (@($parts) + $d) -join ';', 'User'); 'added' }";
    let run = Command::new("powershell")
        .args(["-NoProfile", "-NonInteractive", "-Command", script])
        .env("RIVET_BIN", &shown)
        .output()
        .map_err(|e| format!("powershell: {e}"))?;
    let said = String::from_utf8_lossy(&run.stdout);
    Ok(match said.trim() {
        "there" => format!("{shown} is already on your PATH\n"),
        "added" => format!("added {shown} to your PATH\n"),
        _ => format!(
            "could not add {shown} to your PATH ({}); add it in Settings, \"Edit environment variables for your account\"\n",
            String::from_utf8_lossy(&run.stderr).trim()
        ),
    })
}

/// `code --install-extension`, which replaces an older Rivet extension.
fn install_extension(vsix: &Path) -> String {
    // `code` is a .cmd on Windows, which only cmd runs.
    let mut cmd = if cfg!(windows) {
        let mut c = Command::new("cmd");
        c.args(["/C", "code"]);
        c
    } else {
        Command::new("code")
    };
    let run = cmd
        .arg("--install-extension")
        .arg(vsix)
        .arg("--force")
        .output();
    match run {
        Ok(o) if o.status.success() => {
            "installed the VS Code extension; reload any open VS Code window\n".to_string()
        }
        _ => format!(
            "VS Code's `code` command wasn't found, so install the extension by hand: \
             Extensions, ..., Install from VSIX, and pick {}\n",
            vsix.display()
        ),
    }
}

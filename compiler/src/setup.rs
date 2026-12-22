//! `anvil setup` and `anvil new`: Anvil put on the PATH with the VS Code
//! extension and the Studio plugin beside it, and a game folder to start from,
//! one of several (`STARTS`), with a GitHub workflow that checks and tests it.

use std::path::{Path, PathBuf};
use std::process::Command;

/// The VS Code extension's package for this system, as the release ships it
/// beside anvil: `anvil-vscode-win32-x64.vsix`, by VS Code's names for
/// systems and processors.
pub fn extension() -> String {
    let os = match std::env::consts::OS {
        "windows" => "win32",
        "macos" => "darwin",
        other => other,
    };
    let arch = match std::env::consts::ARCH {
        "x86_64" => "x64",
        "aarch64" => "arm64",
        other => other,
    };
    format!("anvil-vscode-{os}-{arch}.vsix")
}

/// Anvil's Neovim plugin, file by file, as `anvil setup` puts it in
/// Neovim's packages (`editors/nvim`).
pub const NEOVIM: &[(&str, &str)] = &[
    (
        "plugin/anvil.lua",
        include_str!("../../editors/nvim/plugin/anvil.lua"),
    ),
    (
        "ftdetect/anvil.lua",
        include_str!("../../editors/nvim/ftdetect/anvil.lua"),
    ),
    (
        "ftplugin/anvil.lua",
        include_str!("../../editors/nvim/ftplugin/anvil.lua"),
    ),
    (
        "syntax/anvil.vim",
        include_str!("../../editors/nvim/syntax/anvil.vim"),
    ),
];

/// A game `anvil new` starts from: the repository's `starters/<name>/`.
pub struct Start {
    pub name: &'static str,
    /// What it is, in the list `anvil new` prints.
    pub about: &'static str,
    /// Its files, by their path in the game.
    pub files: &'static [(&'static str, &'static str)],
}

pub const STARTS: &[Start] = &[
    Start {
        name: "pad",
        about: "the smallest game: a pad that changes colour as you step on it",
        files: &[("main.av", include_str!("../../starters/pad/main.av"))],
    },
    Start {
        name: "obby",
        about: "an obstacle course whose checkpoints are kept between visits",
        files: &[("main.av", include_str!("../../starters/obby/main.av"))],
    },
    Start {
        name: "round",
        about: "rounds: wait for players, count down, take the most coins, wins kept",
        files: &[("main.av", include_str!("../../starters/round/main.av"))],
    },
    Start {
        name: "lobby",
        about: "a lobby and a match, two places of one game sharing code",
        files: &[
            (
                "anvil.toml",
                include_str!("../../starters/lobby/anvil.toml"),
            ),
            ("places.av", include_str!("../../starters/lobby/places.av")),
            ("record.av", include_str!("../../starters/lobby/record.av")),
            ("screen.av", include_str!("../../starters/lobby/screen.av")),
            (
                "lobby/main.av",
                include_str!("../../starters/lobby/lobby/main.av"),
            ),
            (
                "match/main.av",
                include_str!("../../starters/lobby/match/main.av"),
            ),
        ],
    },
];

/// The GitHub workflow every new game gets: Anvil installed from its
/// release, then the game formatted, checked and tested on every push and
/// pull request.
pub const WORKFLOW: &str = include_str!("starter/anvil.yml");

/// What git leaves out of a new game: the build folders.
pub const GITIGNORE: &str = "build/\n";

/// `anvil new <dir> [<start>]`: a folder holding the starting point's game,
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
            "`{chosen}` is not a starting point; `anvil new <folder> <start>` takes one of\n{}",
            list()
        ));
    };
    let mut files: Vec<(String, &str)> = start
        .files
        .iter()
        .map(|(path, text)| (path.to_string(), *text))
        .collect();
    files.push((".github/workflows/anvil.yml".into(), WORKFLOW));
    files.push((".gitignore".into(), GITIGNORE));
    for (path, _) in &files {
        let at = dir.join(path);
        if at.exists() {
            return Err(format!(
                "{} is already there: `anvil new` writes over nothing",
                at.display()
            ));
        }
    }
    if crate::project::is_game(dir) || dir.join(crate::packages::MANIFEST).exists() {
        return Err(format!(
            "{} already holds a game, or its anvil.toml: `anvil new` writes over nothing",
            dir.display()
        ));
    }
    for (path, text) in &files {
        let at = dir.join(path);
        std::fs::create_dir_all(at.parent().unwrap())
            .map_err(|e| format!("{}: {e}", at.display()))?;
        // The game needs at least the Anvil that made it.
        let text = match crate::version::RELEASE {
            Some(v) if path == crate::packages::MANIFEST => {
                format!("# The Anvil this game needs, or newer.\nanvil = \"{v}\"\n\n{text}")
            }
            _ => text.to_string(),
        };
        std::fs::write(&at, text).map_err(|e| format!("{}: {e}", at.display()))?;
    }
    if let Some(v) = crate::version::RELEASE
        && !start
            .files
            .iter()
            .any(|(p, _)| *p == crate::packages::MANIFEST)
    {
        let toml = dir.join(crate::packages::MANIFEST);
        std::fs::write(
            &toml,
            format!("# The Anvil this game needs, or newer.\nanvil = \"{v}\"\n"),
        )
        .map_err(|e| format!("{}: {e}", toml.display()))?;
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
        "next: anvil dev {}, which makes {}: open {} in Studio\n",
        dir.display(),
        made.join(" and "),
        if made.len() == 1 { "it" } else { "each" },
    ));
    out.push_str(
        ".github/workflows/anvil.yml checks and tests the game on GitHub on every push and pull request\n",
    );
    if start.name == STARTS[0].name {
        out.push_str(&format!(
            "other starting points, as `anvil new <folder> <start>`:\n{}",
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

/// Where `anvil setup` puts anvil and luau: `%LOCALAPPDATA%\Anvil\bin` on
/// Windows, `~/.anvil/bin` elsewhere.
pub fn install_dir() -> Result<PathBuf, String> {
    if cfg!(windows) {
        let local = std::env::var_os("LOCALAPPDATA").ok_or("LOCALAPPDATA is not set")?;
        Ok(PathBuf::from(local).join("Anvil").join("bin"))
    } else {
        let home = std::env::var_os("HOME").ok_or("HOME is not set")?;
        Ok(PathBuf::from(home).join(".anvil").join("bin"))
    }
}

fn exe(name: &str) -> String {
    format!("{name}{}", std::env::consts::EXE_SUFFIX)
}

/// `anvil setup`: copies this anvil, and the luau beside it, into
/// `install_dir`, puts that folder on the user's PATH, installs the VS Code
/// extension beside it when VS Code's `code` command is there, and puts
/// Anvil's plugin in Studio's plugins folder. Each step says what it did; one
/// that can't be done says what to do by hand.
pub fn setup() -> Result<String, String> {
    let me = std::env::current_exe().map_err(|e| format!("where is anvil: {e}"))?;
    let from = me.parent().ok_or("anvil is in no folder")?.to_path_buf();
    let to = install_dir()?;
    std::fs::create_dir_all(&to).map_err(|e| format!("{}: {e}", to.display()))?;
    let mut out = String::new();

    for name in [exe("anvil"), exe("luau")] {
        let src = from.join(&name);
        let dst = to.join(&name);
        if !src.is_file() {
            if name == exe("luau") && !dst.is_file() {
                out.push_str(&format!(
                    "no {name} beside anvil: `anvil test` and `anvil dev` run tests with luau on the PATH\n"
                ));
            }
            continue;
        }
        if same_file(&src, &dst) {
            out.push_str(&format!("{name} is already in {}\n", to.display()));
            continue;
        }
        // A running anvil.exe can't be overwritten on Windows, but it can be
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

    let extension = extension();
    let vsix = from.join(&extension);
    if vsix.is_file() {
        // Kept beside the installed anvil, so the file a by-hand install names
        // is still there once `anvil update` or install.sh deletes its download.
        let kept = to.join(&extension);
        if !same_file(&vsix, &kept) {
            std::fs::copy(&vsix, &kept).map_err(|e| format!("{}: {e}", kept.display()))?;
        }
        out.push_str(&install_extension(&kept));
    } else {
        out.push_str(&format!(
            "no {extension} beside anvil, so the VS Code extension was left as it is\n"
        ));
    }
    out.push_str(&match crate::sync::install_plugin()? {
        crate::sync::Installed::Written(file) => format!(
            "put Anvil's Studio plugin in {}: if Studio is open, restart it, and if Studio asks to let Anvil reach 127.0.0.1, allow it\n",
            file.display()
        ),
        crate::sync::Installed::Same(file) => {
            format!("Anvil's Studio plugin is already in {}\n", file.display())
        }
        crate::sync::Installed::NoStudio => {
            "Roblox Studio isn't installed for this user, so Anvil's Studio plugin waits: \
             `anvil dev` puts it in once Studio is there\n"
                .to_string()
        }
    });
    out.push_str(&install_neovim()?);
    out.push_str(&leave_rivet());
    out.push_str("\nOpen a new terminal, then: anvil new my-game\n");
    Ok(out)
}

/// What an install of Rivet, Anvil's name until 15 December 2026, left:
/// its folder of programs, on the PATH on Windows; its Studio plugin, which
/// would ask `anvil dev` for builds it can't read; its Neovim plugin; and its
/// VS Code extension. Each is taken out, and said.
fn leave_rivet() -> String {
    let mut out = String::new();
    let (home, name) = if cfg!(windows) {
        ("LOCALAPPDATA", "Rivet")
    } else {
        ("HOME", ".rivet")
    };
    let Some(home) = std::env::var_os(home).map(PathBuf::from) else {
        return out;
    };
    let old = home.join(name);
    let bin = old.join("bin");
    let installed = bin.is_dir();
    if installed {
        match std::fs::remove_dir_all(&bin) {
            Ok(()) => out.push_str(&format!(
                "took out Rivet, Anvil's old name, from {}\n",
                bin.display()
            )),
            Err(e) => out.push_str(&format!(
                "could not take Rivet, Anvil's old name, out of {} ({e}): delete the folder\n",
                bin.display()
            )),
        }
        let _ = std::fs::remove_dir(&old);
        if cfg!(windows) {
            out.push_str(&off_path(&bin));
        }
    }
    if let Some(dir) = crate::sync::plugins_dir() {
        let file = dir.join("Rivet.rbxm");
        if file.is_file() && std::fs::remove_file(&file).is_ok() {
            out.push_str(&format!(
                "took Rivet's Studio plugin out of {}\n",
                dir.display()
            ));
        }
    }
    if let Some((_, data)) = neovim_dirs() {
        let dir = data.join("site/pack/rivet");
        if dir.is_dir() && std::fs::remove_dir_all(&dir).is_ok() {
            out.push_str(&format!(
                "took Rivet's Neovim plugin out of {}\n",
                dir.display()
            ));
        }
    }
    if installed {
        let mut cmd = if cfg!(windows) {
            let mut c = Command::new("cmd");
            c.args(["/C", "code"]);
            c
        } else {
            Command::new("code")
        };
        if cmd
            .args(["--uninstall-extension", "rivet-lang.rivet"])
            .output()
            .is_ok_and(|o| o.status.success())
        {
            out.push_str("took Rivet's VS Code extension out\n");
        }
    }
    out
}

/// Takes `dir` off the user's PATH on Windows, as `on_path` puts one on.
fn off_path(dir: &Path) -> String {
    let shown = dir.display().to_string();
    let script = "$d = $env:ANVIL_OLD_BIN; \
        $p = [Environment]::GetEnvironmentVariable('Path', 'User'); \
        $parts = @(); if ($p) { $parts = $p.Split(';') | Where-Object { $_ -ne '' } }; \
        if ($parts -contains $d) { \
        [Environment]::SetEnvironmentVariable('Path', (@($parts | Where-Object { $_ -ne $d })) -join ';', 'User'); 'taken' }";
    match Command::new("powershell")
        .args(["-NoProfile", "-NonInteractive", "-Command", script])
        .env("ANVIL_OLD_BIN", &shown)
        .output()
    {
        Ok(o) if String::from_utf8_lossy(&o.stdout).trim() == "taken" => {
            format!("took {shown} off your PATH\n")
        }
        _ => String::new(),
    }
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
    let script = "$d = $env:ANVIL_BIN; \
        $p = [Environment]::GetEnvironmentVariable('Path', 'User'); \
        $parts = @(); if ($p) { $parts = $p.Split(';') | Where-Object { $_ -ne '' } }; \
        if ($parts -contains $d) { 'there' } else { \
        [Environment]::SetEnvironmentVariable('Path', (@($parts) + $d) -join ';', 'User'); 'added' }";
    let run = Command::new("powershell")
        .args(["-NoProfile", "-NonInteractive", "-Command", script])
        .env("ANVIL_BIN", &shown)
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

/// Neovim's own folders: its config and its data, where packages go
/// (`stdpath('config')` and `stdpath('data')`).
fn neovim_dirs() -> Option<(PathBuf, PathBuf)> {
    if cfg!(windows) {
        let local = PathBuf::from(std::env::var_os("LOCALAPPDATA")?);
        return Some((local.join("nvim"), local.join("nvim-data")));
    }
    let home = PathBuf::from(std::env::var_os("HOME")?);
    let xdg = |var: &str, default: &str| {
        std::env::var_os(var)
            .filter(|v| !v.is_empty())
            .map_or_else(|| home.join(default), PathBuf::from)
    };
    Some((
        xdg("XDG_CONFIG_HOME", ".config").join("nvim"),
        xdg("XDG_DATA_HOME", ".local/share").join("nvim"),
    ))
}

/// Puts Anvil's plugin in Neovim's packages, where Neovim loads it at
/// start, when Neovim has been used on this computer.
fn install_neovim() -> Result<String, String> {
    let Some((config, data)) = neovim_dirs() else {
        return Ok(String::new());
    };
    if !config.is_dir() && !data.is_dir() {
        return Ok(String::new());
    }
    let dir = data.join("site/pack/anvil/start/anvil");
    let mut changed = false;
    for (name, text) in NEOVIM {
        let file = dir.join(name);
        if std::fs::read_to_string(&file).is_ok_and(|t| t == *text) {
            continue;
        }
        std::fs::create_dir_all(file.parent().unwrap())
            .map_err(|e| format!("{}: {e}", dir.display()))?;
        std::fs::write(&file, text).map_err(|e| format!("{}: {e}", file.display()))?;
        changed = true;
    }
    Ok(if changed {
        format!(
            "put Anvil's Neovim plugin in {}: it starts `anvil lsp` for .av files in Neovim 0.11 or newer\n",
            dir.display()
        )
    } else {
        format!("Anvil's Neovim plugin is already in {}\n", dir.display())
    })
}

/// `code --install-extension`, which replaces an older Anvil extension.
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
        Ok(o) => {
            let said = format!(
                "{}{}",
                String::from_utf8_lossy(&o.stderr),
                String::from_utf8_lossy(&o.stdout)
            );
            let said: String = said
                .lines()
                .filter(|l| !l.trim().is_empty())
                .map(|l| format!("  {}\n", l.trim_end()))
                .collect();
            format!(
                "VS Code's `code --install-extension` failed ({}), so install the extension by hand: \
                 Extensions, ..., Install from VSIX, and pick {}\n{said}",
                o.status,
                vsix.display()
            )
        }
        Err(_) => format!(
            "VS Code's `code` command wasn't found, so install the extension by hand: \
             Extensions, ..., Install from VSIX, and pick {}\n",
            vsix.display()
        ),
    }
}

//! `rivet setup` and `rivet new`: Rivet put on the PATH with the VS Code
//! extension and the Studio plugin beside it, and a game folder to start from.

use std::path::{Path, PathBuf};
use std::process::Command;

/// The game `rivet new` writes: a pad that changes colour, and one test.
pub const STARTER: &str = include_str!("starter/main.rivet");

/// The VS Code extension's package for this system, as the release ships it
/// beside rivet: `rivet-vscode-win32-x64.vsix`, by VS Code's names for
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
    format!("rivet-vscode-{os}-{arch}.vsix")
}

/// Rivet's Neovim plugin, file by file, as `rivet setup` puts it in
/// Neovim's packages (`editors/nvim`).
pub const NEOVIM: &[(&str, &str)] = &[
    (
        "plugin/rivet.lua",
        include_str!("../../editors/nvim/plugin/rivet.lua"),
    ),
    (
        "ftdetect/rivet.lua",
        include_str!("../../editors/nvim/ftdetect/rivet.lua"),
    ),
    (
        "ftplugin/rivet.lua",
        include_str!("../../editors/nvim/ftplugin/rivet.lua"),
    ),
    (
        "syntax/rivet.vim",
        include_str!("../../editors/nvim/syntax/rivet.vim"),
    ),
];

/// `rivet new <dir>`: a folder holding `main.rivet`, ready for `rivet dev`.
pub fn new_game(dir: &Path) -> Result<String, String> {
    let main = dir.join("main.rivet");
    if main.exists() {
        return Err(format!("{} is already there", main.display()));
    }
    std::fs::create_dir_all(dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    std::fs::write(&main, STARTER).map_err(|e| format!("{}: {e}", main.display()))?;
    // The game needs at least the Rivet that made it.
    if let Some(v) = crate::version::RELEASE {
        let toml = dir.join(crate::packages::MANIFEST);
        if !toml.exists() {
            std::fs::write(
                &toml,
                format!("# The Rivet this game needs, or newer.\nrivet = \"{v}\"\n"),
            )
            .map_err(|e| format!("{}: {e}", toml.display()))?;
        }
    }
    let place = dir.join("build").join("place.rbxl");
    Ok(format!(
        "made {}\nnext: rivet dev {}, which makes {}: open it in Studio\n",
        main.display(),
        dir.display(),
        place.display(),
    ))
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

    let extension = extension();
    let vsix = from.join(&extension);
    if vsix.is_file() {
        out.push_str(&install_extension(&vsix));
    } else {
        out.push_str(&format!(
            "no {extension} beside rivet, so the VS Code extension was left as it is\n"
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
    out.push_str(&install_neovim()?);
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

/// Puts Rivet's plugin in Neovim's packages, where Neovim loads it at
/// start, when Neovim has been used on this computer.
fn install_neovim() -> Result<String, String> {
    let Some((config, data)) = neovim_dirs() else {
        return Ok(String::new());
    };
    if !config.is_dir() && !data.is_dir() {
        return Ok(String::new());
    }
    let dir = data.join("site/pack/rivet/start/rivet");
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
            "put Rivet's Neovim plugin in {}: it starts `rivet lsp` for .rivet files in Neovim 0.11 or newer\n",
            dir.display()
        )
    } else {
        format!("Rivet's Neovim plugin is already in {}\n", dir.display())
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

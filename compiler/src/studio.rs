//! `anvil play`: Studio opened on the game's place, and a playtest started in
//! it, with Studio's output in the terminal, named by Anvil's lines.
//!
//! Studio opens a local place from its command line, `--task EditFile
//! --localPlaceFile <path>` (create.roblox.com/docs/studio/command-line-interface,
//! read 2026-12-15). The playtest is started by Anvil's own plugin, which
//! calls `StudioTestService:ExecutePlayModeAsync` (plugin security, Studio
//! 0.750.0.7502041's API dump) once the place has the newest build; the
//! plugin in the playtest's server and client sends their output to
//! `anvil dev` (`sync.rs`, `POST /output`).

use std::path::{Path, PathBuf};
use std::process::Command;
use std::time::{Duration, Instant};

/// How long `anvil play` waits for a Studio that has the place open already
/// to find it (the plugin looks every 2 s), before opening Studio itself.
pub const WAIT_FOR_OPEN: Duration = Duration::from_millis(4500);

/// Studio's program: `$ANVIL_STUDIO`; on Windows, the newest of Roblox's
/// versions folders; on macOS, the app.
pub fn studio() -> Option<PathBuf> {
    if let Some(s) = std::env::var_os("ANVIL_STUDIO").filter(|s| !s.is_empty()) {
        return Some(PathBuf::from(s));
    }
    if cfg!(windows) {
        let mut roots = Vec::new();
        if let Some(local) = std::env::var_os("LOCALAPPDATA") {
            roots.push(PathBuf::from(local).join("Roblox").join("Versions"));
        }
        for var in ["ProgramFiles(x86)", "ProgramFiles"] {
            if let Some(p) = std::env::var_os(var) {
                roots.push(PathBuf::from(p).join("Roblox").join("Versions"));
            }
        }
        let mut found: Vec<(std::time::SystemTime, PathBuf)> = Vec::new();
        for root in roots {
            let Ok(entries) = std::fs::read_dir(&root) else {
                continue;
            };
            for e in entries.flatten() {
                let exe = e.path().join("RobloxStudioBeta.exe");
                if let Ok(meta) = exe.metadata() {
                    found.push((meta.modified().unwrap_or(std::time::UNIX_EPOCH), exe));
                }
            }
        }
        found.sort();
        return found.pop().map(|(_, p)| p);
    }
    if cfg!(target_os = "macos") {
        let mut apps = vec![PathBuf::from("/Applications")];
        if let Some(home) = std::env::var_os("HOME") {
            apps.push(PathBuf::from(home).join("Applications"));
        }
        return apps
            .into_iter()
            .map(|a| a.join("RobloxStudio.app/Contents/MacOS/RobloxStudio"))
            .find(|p| p.is_file());
    }
    None
}

/// Studio's content folder, where `rbxasset://` paths start:
/// `$ANVIL_STUDIO_CONTENT`; else beside Studio's program on Windows,
/// `content`, and in the app on macOS, `Contents/Resources/content`, as
/// roblox_install 1.2.0 finds it (`src/lib.rs`, read 2026-12-15), which
/// asphalt uses to show a file in Studio before it is uploaded.
pub fn content() -> Option<PathBuf> {
    if let Some(s) = std::env::var_os("ANVIL_STUDIO_CONTENT").filter(|s| !s.is_empty()) {
        return Some(PathBuf::from(s));
    }
    let program = studio()?;
    let content = if cfg!(target_os = "macos") {
        program
            .parent()?
            .parent()?
            .join("Resources")
            .join("content")
    } else {
        program.parent()?.join("content")
    };
    content.is_dir().then_some(content)
}

/// Copies each file an `anvil dev` build shows from Studio's content folder
/// there (`Built::in_studio`), when its bytes changed. Gives a line for each
/// copied, or one saying why none could be.
pub fn copy_in(files: &[(PathBuf, String)]) -> String {
    if files.is_empty() {
        return String::new();
    }
    let Some(content) = content() else {
        let names: Vec<String> = files
            .iter()
            .map(|(_, to)| format!("`{}`", to.splitn(3, '/').nth(2).unwrap_or(to)))
            .collect();
        let (show, them) = if names.len() == 1 {
            ("shows", "it")
        } else {
            ("show", "them")
        };
        return format!(
            "no Studio found, so {} {show} nothing until `anvil assets` uploads {them}\n",
            names.join(", ")
        );
    };
    let mut out = String::new();
    for (from, to) in files {
        let path = content.join(to);
        let bytes = match std::fs::read(from) {
            Ok(b) => b,
            Err(e) => {
                out.push_str(&format!("{}: {e}\n", from.display()));
                continue;
            }
        };
        if std::fs::read(&path).is_ok_and(|old| old == bytes) {
            continue;
        }
        let made = path
            .parent()
            .map_or(Ok(()), std::fs::create_dir_all)
            .and_then(|_| std::fs::write(&path, &bytes));
        match made {
            Ok(()) => out.push_str(&format!(
                "in Studio before it is uploaded: rbxasset://{to}\n"
            )),
            Err(e) => out.push_str(&format!("{}: {e}\n", path.display())),
        }
    }
    out
}

/// Opens Studio on a place file, without waiting for it.
pub fn open(place: &Path) -> Result<String, String> {
    let Some(studio) = studio() else {
        return Err(format!(
            "Roblox Studio wasn't found: open {} in Studio, and the playtest starts",
            place.display()
        ));
    };
    let place = place.canonicalize().unwrap_or_else(|_| place.to_path_buf());
    let shown = place.display().to_string();
    let shown = shown.trim_start_matches(r"\\?\");
    Command::new(&studio)
        .args(["--task", "EditFile", "--localPlaceFile", shown])
        .spawn()
        .map_err(|e| format!("{}: {e}", studio.display()))?;
    Ok(format!("opened Studio on {shown}"))
}

/// An `anvil dev` of this game already running on this computer: its port.
pub fn running_dev(game: &str, dir: &Path) -> Option<u16> {
    let dir = dir.canonicalize().ok()?;
    for port in crate::sync::PORTS {
        let Ok(body) = get(port, "/anvil", Duration::from_millis(400)) else {
            continue;
        };
        let Ok(info) = crate::json::parse(&body) else {
            continue;
        };
        let same_dir = info
            .get_str("dir")
            .and_then(|d| Path::new(d).canonicalize().ok())
            .is_some_and(|d| d == dir);
        if info.get_str("game") == Some(game) && same_dir {
            return Some(port);
        }
    }
    None
}

/// One plain HTTP request to `anvil dev` on 127.0.0.1: the body of a 200.
pub fn request(port: u16, method: &str, path: &str, wait: Duration) -> Result<String, String> {
    use std::io::{Read, Write};
    let addr = std::net::SocketAddr::from(([127, 0, 0, 1], port));
    let mut s = std::net::TcpStream::connect_timeout(&addr, Duration::from_millis(400))
        .map_err(|e| e.to_string())?;
    let _ = s.set_read_timeout(Some(wait + Duration::from_secs(5)));
    write!(
        s,
        "{method} {path} HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
    )
    .map_err(|e| e.to_string())?;
    let mut all = Vec::new();
    s.read_to_end(&mut all).map_err(|e| e.to_string())?;
    let text = String::from_utf8_lossy(&all);
    let (head, body) = text.split_once("\r\n\r\n").ok_or("no answer")?;
    if !head.starts_with("HTTP/1.1 200") {
        return Err(head.lines().next().unwrap_or("").to_string());
    }
    Ok(body.to_string())
}

fn get(port: u16, path: &str, wait: Duration) -> Result<String, String> {
    request(port, "GET", path, wait)
}

/// `anvil play` with an `anvil dev` of the game running: asks it for a
/// playtest, then prints Studio's output from it until stopped.
pub fn play_through(port: u16) -> ! {
    let mut next = match get(port, "/output?after=999999999", Duration::from_millis(100)) {
        Ok(b) => crate::json::parse(&b)
            .ok()
            .and_then(|j| j.at("next").num())
            .unwrap_or(0.0) as usize,
        Err(_) => 0,
    };
    match request(port, "POST", "/play", Duration::from_secs(1)) {
        Ok(_) => println!(
            "asked the anvil dev on 127.0.0.1:{port} for a playtest; Studio's output follows (Ctrl+C stops)"
        ),
        Err(e) => {
            eprintln!("anvil dev on 127.0.0.1:{port} didn't answer: {e}");
            std::process::exit(1);
        }
    }
    let mut quiet_since = Instant::now();
    loop {
        match get(
            port,
            &format!("/output?after={next}"),
            Duration::from_secs(15),
        ) {
            Ok(body) => {
                let j = crate::json::parse(&body).unwrap_or(crate::json::Json::Null);
                for l in j.at("lines").arr() {
                    println!("{}", l.str().unwrap_or(""));
                }
                next = j.at("next").num().unwrap_or(next as f64) as usize;
                quiet_since = Instant::now();
            }
            Err(_) if quiet_since.elapsed() > Duration::from_secs(3) => {
                println!("anvil dev stopped");
                std::process::exit(0);
            }
            Err(_) => std::thread::sleep(Duration::from_millis(500)),
        }
    }
}

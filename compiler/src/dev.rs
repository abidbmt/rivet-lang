//! `rivet dev`: the one command to leave running while you work. It builds
//! the game, runs its tests off Roblox, and does both again each time a
//! `.rivet` file is saved. Studio's own Script Sync keeps the place up to
//! date: it syncs `ServerScriptService.Rivet` and
//! `StarterPlayer.StarterPlayerScripts.Rivet` with the build's two `studio/`
//! folders, and the build rewrites only the scripts whose text changed, so a
//! save shows in Studio with nothing else to do.
//!
//! Files are watched by reading their times and sizes four times a second:
//! no dependency, and a game's few dozen files cost nothing to look at.

use std::io::Write;
use std::path::{Path, PathBuf};
use std::time::{Duration, Instant, SystemTime};

use crate::optimize::Level;
use crate::project;

/// Each `.rivet` file of a project, with when it last changed and its size.
type Snapshot = Vec<(PathBuf, SystemTime, u64)>;

fn snapshot(dir: &Path) -> Snapshot {
    fn walk(at: &Path, out: &mut Snapshot) {
        let Ok(entries) = std::fs::read_dir(at) else {
            return;
        };
        for entry in entries.flatten() {
            let path = entry.path();
            if path.is_dir() {
                if path.file_name().is_some_and(|n| n != "build") {
                    walk(&path, out);
                }
            } else if path.extension().is_some_and(|x| x == "rivet")
                && let Ok(meta) = entry.metadata()
            {
                let changed = meta.modified().unwrap_or(SystemTime::UNIX_EPOCH);
                out.push((path, changed, meta.len()));
            }
        }
    }
    let mut out = Vec::new();
    walk(dir, &mut out);
    out.sort();
    out
}

/// One build and test run, as the lines `rivet dev` prints for it.
pub fn step(dir: &Path, level: Level, luau: &Path) -> String {
    let started = Instant::now();
    let built = match project::build(dir, level) {
        Ok(b) => b,
        Err(e) => {
            let mut out = e;
            if !out.ends_with('\n') {
                out.push('\n');
            }
            out.push_str("not built: Studio keeps the last build\n");
            return out;
        }
    };
    let studio: Vec<&String> = built
        .changed
        .iter()
        .filter(|c| c.starts_with("studio/"))
        .collect();
    let mut out = built.warnings.clone();
    out.push_str(&format!(
        "built {} in {} ms: {}\n",
        built.layout.name,
        started.elapsed().as_millis(),
        match studio.len() {
            0 => "no script changed".to_string(),
            1 => format!("{} changed", studio[0]),
            n => format!("{n} scripts changed"),
        }
    ));
    out.push_str(&tests(dir, level, luau));
    out
}

/// The program's tests, run off Roblox: a line when all pass, the report
/// when one fails, nothing when there are none.
fn tests(dir: &Path, level: Level, luau: &Path) -> String {
    let file = match project::load(dir) {
        Ok(f) => f,
        Err(e) => return e,
    };
    let plan = match crate::plan_tests(&file, level, false) {
        Ok(Some(p)) => p,
        Ok(None) => return String::new(),
        Err(d) => return crate::diag::render_all(&d, &file),
    };
    let off = match &plan.off {
        Some(module) => match crate::tests::run(module, luau) {
            Ok(o) => o,
            Err(e) => return format!("tests not run: {e}\n"),
        },
        None => Vec::new(),
    };
    let on_roblox = plan.reach.roblox.len();
    let also = if on_roblox > 0 {
        format!(", and {on_roblox} on Roblox with `rivet test --roblox`")
    } else {
        String::new()
    };
    if off.iter().all(|o| o.passed) {
        format!("tests: all {} passed{also}\n", off.len())
    } else {
        crate::tests::report(&off)
    }
}

/// Where Studio's Script Sync should point, as the lines that say so.
pub fn studio_note(dir: &Path) -> String {
    let build = dir
        .canonicalize()
        .unwrap_or_else(|_| dir.to_path_buf())
        .join("build");
    let show = |rel: &str| {
        let p = rel.split('/').fold(build.clone(), |p, part| p.join(part));
        // Windows' canonical paths start with \\?\, which Studio's folder
        // picker does not take.
        p.display()
            .to_string()
            .trim_start_matches(r"\\?\")
            .to_string()
    };
    let mut out = String::from(
        "In Studio, sync each Rivet folder once: right-click it in the Explorer, then\n\
         Script Sync > Sync with Directory, and pick its folder (\"Keep Disk\" if asked):\n",
    );
    out.push_str(&format!(
        "  ServerScriptService.Rivet                 {}\n",
        show(project::STUDIO_SERVER)
    ));
    if build.join(project::STUDIO_CLIENT).exists() {
        out.push_str(&format!(
            "  StarterPlayer.StarterPlayerScripts.Rivet  {}\n",
            show(project::STUDIO_CLIENT)
        ));
    }
    out.push_str("Studio remembers the sync, so this is once per place. No Rivet folder yet? `rivet place` makes build/place.rbxl with them: open it in Studio.\n");
    out
}

/// Builds and tests, then again after every save, until stopped.
pub fn run(dir: &Path, level: Level, luau: &Path) -> ! {
    let mut stdout = std::io::stdout();
    // Looked at before the first build, so a save during it is not missed.
    let mut seen = snapshot(dir);
    let _ = write!(stdout, "{}", step(dir, level, luau));
    let _ = write!(stdout, "{}", studio_note(dir));
    let _ = writeln!(stdout, "watching {} (Ctrl+C stops)", dir.display());
    let _ = stdout.flush();
    loop {
        std::thread::sleep(Duration::from_millis(250));
        let now = snapshot(dir);
        if now == seen {
            continue;
        }
        // An editor may write a file in more than one go: wait until it is
        // still for a moment.
        let mut settled = now;
        loop {
            std::thread::sleep(Duration::from_millis(60));
            let again = snapshot(dir);
            if again == settled {
                break;
            }
            settled = again;
        }
        seen = settled;
        let _ = write!(stdout, "\n{}", step(dir, level, luau));
        let _ = stdout.flush();
    }
}

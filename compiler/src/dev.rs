//! `rivet dev`: the one command to leave running while you work. It builds
//! the game, runs its tests off Roblox, and does both again each time a
//! `.rivet` file, `rivet.toml` or a file in `place/` is saved. Each build goes to Studio through
//! Rivet's own plugin (`sync.rs`), which finds `rivet dev` by itself and keeps
//! the open place in step: a save shows in Studio with nothing else to do.
//!
//! Files are watched by reading their times and sizes ten times a second:
//! no dependency, and a game's few dozen files cost nothing to look at.

use std::io::Write;
use std::path::{Path, PathBuf};
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};
use std::time::{Duration, Instant, SystemTime};

use crate::optimize::Level;
use crate::project;
use crate::sync;

/// Each `.rivet` file of a project, and each file it keeps of its place
/// (`place/*.rbxmx`), with when it last changed and its size.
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
            } else if (path
                .extension()
                .is_some_and(|x| x == "rivet" || x == "rbxmx")
                || path
                    .file_name()
                    .is_some_and(|n| n == crate::packages::MANIFEST || n == crate::products::LOCK))
                && let Ok(meta) = entry.metadata()
            {
                let changed = meta.modified().unwrap_or(SystemTime::UNIX_EPOCH);
                out.push((path, changed, meta.len()));
            }
        }
    }
    let mut out = Vec::new();
    walk(dir, &mut out);
    // A package from a folder is changed there; its copy here is the build's.
    for kit in crate::packages::from_folders(dir) {
        let copy = dir.join(crate::packages::FOLDER).join(&kit.folder);
        out.retain(|f| !f.0.starts_with(&copy));
        walk(&dir.join(&kit.at), &mut out);
    }
    out.sort();
    out.dedup();
    out
}

/// One build: the lines `rivet dev` prints for it, and the build, or its
/// errors. Its tests run after it has gone to Studio.
fn step(dir: &Path, level: Level) -> (String, Result<project::Built, String>) {
    let started = Instant::now();
    let built = match project::build_for(dir, level, project::For::Studio) {
        Ok(b) => b,
        Err(e) => {
            let mut out = e.clone();
            if !out.ends_with('\n') {
                out.push('\n');
            }
            out.push_str("not built: Studio keeps the last build\n");
            return (out, Err(e));
        }
    };
    let changed: Vec<&str> = ["main", "client"]
        .into_iter()
        .filter(|s| built.changed.iter().any(|c| *c == format!("luau/{s}.luau")))
        .collect();
    let mut out = built.warnings.clone();
    out.push_str(&crate::studio::copy_in(&built.in_studio));
    out.push_str(&format!(
        "built {} in {} ms: {}\n",
        built.layout.name,
        started.elapsed().as_millis(),
        match changed.as_slice() {
            [] => "no script changed".to_string(),
            [one] => format!("{one} changed"),
            _ => "main and client changed".to_string(),
        }
    ));
    (out, Ok(built))
}

/// The program's tests, run off Roblox: a line when all pass, the report
/// when one fails, nothing when there are none, or once `stop` is set.
fn tests(dir: &Path, level: Level, luau: &Path, stop: &AtomicBool) -> String {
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
        Some(module) => match crate::tests::run_until(module, luau, stop) {
            Ok(o) => o,
            Err(_) if stop.load(Ordering::Relaxed) => return String::new(),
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

/// For tests that nothing ends early.
static NEVER: AtomicBool = AtomicBool::new(false);

/// How long the tests wait after a build that brings only what the panel in
/// Studio turned: they shouldn't run beside a match whose numbers are still
/// being tried.
const TURNING: Duration = Duration::from_secs(3);

/// The tests of what was just built, beside the watching, so the next save
/// is built at once: setting what this gives ends them, unprinted.
fn tests_beside(dirs: Vec<PathBuf>, level: Level, luau: &Path, wait: Duration) -> Arc<AtomicBool> {
    let stop = Arc::new(AtomicBool::new(false));
    let (luau, stopped) = (luau.to_path_buf(), stop.clone());
    std::thread::spawn(move || {
        let until = Instant::now() + wait;
        while Instant::now() < until && !stopped.load(Ordering::Relaxed) {
            std::thread::sleep(Duration::from_millis(50));
        }
        for dir in dirs {
            if stopped.load(Ordering::Relaxed) {
                return;
            }
            let said = tests(&dir, level, &luau, &stopped);
            if !stopped.load(Ordering::Relaxed) {
                print!("{said}");
                let _ = std::io::stdout().flush();
            }
        }
    });
    stop
}

/// Gives a build to the plugin: the build, or its errors. Says whether it
/// brings only what the panel turned.
fn send(
    server: &Option<sync::Server>,
    dir: &Path,
    outcome: &Result<project::Built, String>,
) -> bool {
    let Some(server) = server else {
        return false;
    };
    let result = match outcome {
        Ok(built) => {
            project::place_settings(dir).and_then(|authority| server.built(built, authority))
        }
        Err(e) => {
            server.failed(e);
            Ok(false)
        }
    };
    result.unwrap_or_else(|e| {
        println!("not sent to Studio: {e}");
        false
    })
}

/// A path as a person types it: Windows' canonical paths start with `\\?\`.
fn shown(path: &Path) -> String {
    path.display()
        .to_string()
        .trim_start_matches(r"\\?\")
        .to_string()
}

/// One place `rivet dev` keeps built: a game's only one, or each of a game
/// of several, with its own server for the plugin, since each is a place of
/// its own in Studio.
struct Watched {
    dir: PathBuf,
    server: Option<sync::Server>,
}

/// Waits for the next save, and gives the files as they are once still.
fn next_save(seen: &mut Snapshot, dir: &Path) {
    loop {
        std::thread::sleep(Duration::from_millis(100));
        let now = snapshot(dir);
        if now == *seen {
            continue;
        }
        // An editor may write a file in more than one go: wait until it is
        // still for a moment. One it has just emptied is about to be written.
        let mut settled = now;
        let mut still = 0;
        loop {
            std::thread::sleep(Duration::from_millis(60));
            let again = snapshot(dir);
            if again != settled {
                settled = again;
                still = 0;
                continue;
            }
            still += 1;
            let emptied = settled.iter().any(|f| f.2 == 0 && !seen.contains(f));
            if !emptied || still > 16 {
                break;
            }
        }
        *seen = settled;
        return;
    }
}

/// Puts a plugin's good build in Studio's plugins folder, and says where.
fn install(outcome: &Result<project::Built, String>) -> String {
    let Ok(built) = outcome else {
        return String::new();
    };
    let model = crate::plugin::write(&built.build, &built.layout);
    match model.and_then(|_| crate::plugin::install(&built.layout)) {
        Ok(Some(file)) => format!("put in {}\n", shown(&file)),
        Ok(None) => format!(
            "no Studio here: built {}\n",
            shown(&built.build.join(crate::plugin::MODEL))
        ),
        Err(e) => format!("not put in Studio: {e}\n"),
    }
}

/// `rivet dev` on a Studio plugin: builds and tests it on every save, and
/// puts each good build in Studio's plugins folder, which Studio loads again
/// when its "Reload plugins on file changed" setting is on.
fn plugin(dir: &Path, level: Level, luau: &Path) -> ! {
    let mut stdout = std::io::stdout();
    let mut seen = snapshot(dir);
    let mut first = true;
    loop {
        if !first {
            next_save(&mut seen, dir);
        }
        let (text, outcome) = step(dir, level);
        let _ = write!(
            stdout,
            "{}{text}{}",
            if first { "" } else { "\n" },
            install(&outcome)
        );
        if outcome.is_ok() {
            let _ = write!(stdout, "{}", tests(dir, level, luau, &NEVER));
        }
        if first {
            let _ = writeln!(
                stdout,
                "watching {} (Ctrl+C stops); turn on Studio's \"Reload plugins on file changed\" to load each build, or restart Studio",
                dir.display()
            );
            first = false;
        }
        let _ = stdout.flush();
    }
}

/// Builds and tests, then again after every save, until stopped. Each build
/// goes to Studio. The plugin is put in Studio's plugins folder if it isn't
/// there, and the game's place is made if there is none, so the first
/// `rivet dev` needs nothing else. A game of several places builds each, on
/// any save, since a shared file is in every one.
pub fn run(dir: &Path, level: Level, luau: &Path) -> ! {
    run_with(dir, level, luau, false)
}

/// The game's name, as Studio's place is marked with it.
pub fn game_name(dir: &Path) -> String {
    project::game_of(dir)
        .map(|g| g.name())
        .unwrap_or_else(|_| "rivet".to_string())
}

/// `rivet dev`, and with `play`, `rivet play`: once the first build is in
/// the place, a playtest, in the Studio that has the place open, or in one
/// opened on it when none finds `rivet dev` within a few seconds. A game of
/// several places plays its first.
pub fn run_with(dir: &Path, level: Level, luau: &Path, play: bool) -> ! {
    let mut stdout = std::io::stdout();
    if project::is_plugin(dir).unwrap_or(false) {
        plugin(dir, level, luau);
    }
    match sync::install_plugin() {
        Ok(sync::Installed::Written(file)) => println!(
            "put Rivet's Studio plugin in {}: if Studio is open, restart it, and if Studio asks to let Rivet reach localhost, allow it",
            shown(&file)
        ),
        Ok(_) => {}
        Err(e) => println!("Rivet's Studio plugin could not be put in: {e}"),
    }
    let (root, targets) = match project::root_of(dir).and_then(|r| Ok((r, project::targets(dir)?)))
    {
        Ok(found) => found,
        Err(e) => {
            println!("{e}");
            std::process::exit(1)
        }
    };
    let mut places: Vec<Watched> = Vec::new();
    for dir in targets {
        let game = game_name(&dir);
        let server = match sync::Server::start(&game, &dir, |line| println!("{line}")) {
            Ok(s) => Some(s),
            Err(e) => {
                println!("{e}");
                None
            }
        };
        places.push(Watched { dir, server });
    }
    // Looked at before the first build, so a save during it is not missed.
    let mut seen = snapshot(&root);
    for (i, watched) in places.iter().enumerate() {
        let dir = watched.dir.as_path();
        // The game's place first, when it has none: it is written with the
        // game's own build, and Studio's is the one build/ keeps, whose line
        // maps name the lines of what Studio runs.
        let build = dir.join("build");
        let place = project::PLACE_FILES[..2]
            .iter()
            .map(|f| build.join(f))
            .find(|p| p.exists());
        let made = match &place {
            Some(_) => None,
            None => Some(project::place(dir, level, None, false)),
        };
        let (text, outcome) = step(dir, level);
        send(&watched.server, dir, &outcome);
        let _ = write!(stdout, "{text}");
        if outcome.is_ok() {
            let _ = write!(stdout, "{}", tests(dir, level, luau, &NEVER));
        }
        let place = match made {
            None => place,
            // The build above has said why.
            Some(_) if outcome.is_err() => None,
            Some(Ok(made)) => {
                println!("made {}", shown(&made.place));
                Some(made.place)
            }
            Some(Err(e)) => {
                println!("no place made: {e}");
                None
            }
        };
        if let Some(server) = &watched.server {
            let open = place
                .as_ref()
                .map(|p| format!("open {} in Studio", shown(p)))
                .unwrap_or_else(|| "open the game's place in Studio".to_string());
            println!(
                "syncing with Studio on 127.0.0.1:{}: {open}, and Rivet's plugin syncs it by itself",
                server.port
            );
        }
        if play
            && i == 0
            && let Some(server) = &watched.server
        {
            if outcome.is_err() {
                println!("no playtest: the game doesn't build");
            } else {
                server.play();
                let started = Instant::now();
                while !server.connected() && started.elapsed() < crate::studio::WAIT_FOR_OPEN {
                    std::thread::sleep(Duration::from_millis(100));
                }
                if server.connected() {
                    println!("asked Studio for a playtest");
                } else if let Some(place) = &place {
                    match crate::studio::open(place) {
                        Ok(said) => {
                            println!(
                                "{said}; the playtest starts once Rivet's plugin has the build"
                            )
                        }
                        Err(e) => println!("{e}"),
                    }
                }
            }
        }
    }
    let _ = writeln!(stdout, "watching {} (Ctrl+C stops)", root.display());
    let _ = stdout.flush();
    let mut testing: Option<Arc<AtomicBool>> = None;
    loop {
        next_save(&mut seen, &root);
        if let Some(stop) = testing.take() {
            stop.store(true, Ordering::Relaxed);
        }
        let _ = writeln!(stdout);
        let mut quiet = true;
        let mut good = Vec::new();
        for watched in &places {
            let dir = watched.dir.as_path();
            let (text, outcome) = step(dir, level);
            // The build is the plugin's before the line saying so is printed.
            quiet &= send(&watched.server, dir, &outcome);
            let _ = write!(stdout, "{text}");
            let _ = stdout.flush();
            if outcome.is_ok() {
                good.push(dir.to_path_buf());
            }
        }
        let wait = if quiet { TURNING } else { Duration::ZERO };
        testing = Some(tests_beside(good, level, luau, wait));
    }
}

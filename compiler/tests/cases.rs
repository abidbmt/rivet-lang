//! The case tests: every `tests/cases/*.rivet` and `examples/*/main.rivet`,
//! and each more place a game builds, `examples/*/*/main.rivet`, compiled at
//! every optimization level.
//!
//! Beside each file `x.rivet`:
//! - `x.err`: the compile errors it must give, at every level; or
//! - `x.out`: what it must print when run on Luau, at every level, with Luau's
//!   line numbers turned into Rivet's. A program that uses Roblox cannot run
//!   on Luau's command line, so its Luau at every level must only compile in
//!   `luau-compile`, as each client's module must. One that needs only a
//!   clock, `task` and Instances to destroy can have an `x.out` too: it runs
//!   on `tests/stand-in.luau`, Roblox's stand-in.
//! - `x.luau`, and `x.client.luau` for a client's module: the program's own
//!   part of the Luau written at -O1 (`own_part`), without the runtime, whose
//!   text is `compiler/src/runtime.rs`. A case that neither prints nor has
//!   `test`s must have it; another has it where the text is the point, such
//!   as an optimization, and `touch x.luau` before RIVET_ACCEPT=1 asks for it.
//!   A game in `examples/` never has it. `tools/luau-diff.py` shows what a
//!   change does to any program's Luau.
//! - Every Luau written, at every level, server's and client's, must give
//!   nothing in `luau-analyze` run as Studio runs it: Studio's type checks and
//!   lints stay quiet on Rivet's output.
//!
//! - `x.tests`: for a program with `test`s, the report `rivet test` prints,
//!   the same at every level. An example's tests must all pass.
//! - `x.coverage`: where there is one, what `rivet test --coverage` adds at -O1.
//! - `x.bench`: for a case with `bench`es, what `rivet bench` reports at -O1,
//!   each timing left out. Every bench of a case or example must be timed
//!   both ways, interpreted and native.
//! - `x.story`: for a program with `story`s, what `rivet story` shows, the
//!   same at every level. An example's stories must all show.
//! - `x.warn`: the warnings it gives, where it gives any. An example gives
//!   none.
//!
//! Every level must print the same, and -O1 the same in native code: hard
//! limit 1 in plan.md.
//!
//! The cases run on every core. A game's test is given up after five seconds,
//! which is no failure (`PATIENCE`), but at -O1 with RIVET_LONG=1, as main's
//! checks run, or with its folder in RIVET_LONG; and at every level with
//! RIVET_LONG=every, once a day. With RIVET_QUICK=1, as in a pull request, a
//! game RIVET_LONG doesn't name runs at -O1 alone. With
//! RIVET_GAMES=farm,crypt no other game runs at all, as in a pull request
//! that changes only those (tools/needed.sh). RIVET_PART=2/4 is the second of
//! four machines that share the tests written in Rivet: each plays every
//! fourth case and game, and every fourth test of a game with many (`MANY`).
//!
//! Run with `cargo test` in compiler/. Luau comes from $RIVET_LUAU, else from
//! the build `tools/build-luau.sh` leaves in ~/.cache/rivet-luau. To write the
//! expected files from what the compiler does now, run with RIVET_ACCEPT=1 and
//! read the diff before committing it. RIVET_CASES=name runs only the cases
//! whose path holds `name`.

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::Mutex;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::time::Duration;

use rivet::luau::limits;
use rivet::optimize::Level;
use rivet::source::SourceFile;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn luau_binary() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return p.into();
    }
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    let p = home.join(version.trim()).join("build/luau");
    assert!(
        p.exists(),
        "no Luau at {}: run `eval \"$(sh tools/build-luau.sh)\"` first",
        p.display()
    );
    p
}

fn cases() -> Vec<PathBuf> {
    let mut all = Vec::new();
    for entry in std::fs::read_dir(repo().join("tests/cases")).unwrap() {
        let p = entry.unwrap().path();
        if p.extension().is_some_and(|x| x == "rivet") {
            all.push(p);
        } else if p.join("main.rivet").exists() {
            // A folder is a project of several files.
            all.push(p.join("main.rivet"));
        }
    }
    // A game, and each more place it builds: a folder in it with a main of
    // its own.
    let mut games = vec![repo().join("examples")];
    for depth in 0..2 {
        for dir in std::mem::take(&mut games) {
            for entry in std::fs::read_dir(dir).unwrap() {
                let p = entry.unwrap().path();
                if p.join("main.rivet").exists() {
                    all.push(p.join("main.rivet"));
                }
                if depth == 0 && p.is_dir() {
                    games.push(p);
                }
            }
        }
    }
    // RIVET_GAMES=farm,crypt leaves the other games out.
    if let Ok(only) = std::env::var("RIVET_GAMES") {
        all.retain(|p| game_of(p).is_none_or(|game| only.split(',').any(|g| g == game)));
    }
    all.sort();
    // RIVET_CASES=children runs only the cases whose path holds that text.
    if let Some(only) = std::env::var_os("RIVET_CASES") {
        let only = only.to_string_lossy().into_owned();
        all.retain(|p| p.to_string_lossy().contains(&only));
    }
    all
}

/// `luau-compile`, beside `luau`.
fn luau_compile() -> PathBuf {
    luau_binary().with_file_name("luau-compile")
}

/// `luau-analyze`, beside `luau`.
fn luau_analyze() -> PathBuf {
    luau_binary().with_file_name("luau-analyze")
}

/// What `luau-analyze`, with its defaults (nonstrict, the new solver, lints
/// on), says about every Luau file in `dir`: what Studio's Script Analysis
/// would show.
fn analyzed(dir: &Path) -> String {
    let mut files: Vec<_> = std::fs::read_dir(dir)
        .unwrap()
        .map(|e| e.unwrap().path())
        .filter(|p| p.extension().is_some_and(|x| x == "luau"))
        .collect();
    files.sort();
    // One of five has the same Luau at both levels, but for the line that names the level.
    let mut seen = std::collections::HashSet::new();
    files.retain(|f| {
        let text = std::fs::read_to_string(f).unwrap();
        seen.insert(text.replacen("at -O0.", "at -O1.", 1))
    });
    // RIVET_CASES may pick only cases that write no Luau.
    if files.is_empty() && std::env::var_os("RIVET_CASES").is_some() {
        return String::new();
    }
    assert!(!files.is_empty());
    // Names, not whole paths, and a few hundred at a time: Windows takes a
    // command line of at most 32,767 characters, and every case at every
    // level is a file here.
    let names: Vec<_> = files.iter().map(|f| f.file_name().unwrap()).collect();
    let mut said = String::new();
    for some in names.chunks(200) {
        let run = Command::new(luau_analyze())
            .current_dir(dir)
            .args(some)
            .output()
            .unwrap_or_else(|e| {
                panic!("could not run luau-analyze ({e}): run `eval \"$(sh tools/build-luau.sh)\"`")
            });
        said += &rivet::tests::printed(&run);
    }
    said
}

/// Runs `each` on every case, on every core. `each` says whether the case
/// had something to run, and adds what went wrong; those that had are
/// counted, and what went wrong comes in the cases' order.
fn on_all(
    cases: &[PathBuf],
    each: impl Fn(&Path, &mut Vec<String>) -> bool + Sync,
) -> (usize, Vec<String>) {
    let next = AtomicUsize::new(0);
    let ran = AtomicUsize::new(0);
    let wrong = Mutex::new(Vec::new());
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            s.spawn(|| {
                while let Some((i, path)) = {
                    let i = next.fetch_add(1, Ordering::Relaxed);
                    cases.get(i).map(|p| (i, p))
                } {
                    let mut failures = Vec::new();
                    if each(path, &mut failures) {
                        ran.fetch_add(1, Ordering::Relaxed);
                    }
                    wrong.lock().unwrap().push((i, failures));
                }
            });
        }
    });
    let mut wrong = wrong.into_inner().unwrap();
    wrong.sort_by_key(|(i, _)| *i);
    (
        ran.into_inner(),
        wrong.into_iter().flat_map(|(_, f)| f).collect(),
    )
}

/// A case or a game: `main.rivet` is a project, it and the files it uses.
fn loaded(path: &Path) -> Result<SourceFile, String> {
    let name = path.file_name().unwrap().to_string_lossy().into_owned();
    if name == "main.rivet" {
        return rivet::project::load(path.parent().unwrap());
    }
    Ok(SourceFile::alone(
        name,
        std::fs::read_to_string(path).unwrap(),
    ))
}

/// The game in `examples/` that the program in `path` belongs to.
fn game_of(path: &Path) -> Option<String> {
    let inside = path.strip_prefix(repo().join("examples")).ok()?;
    Some(inside.iter().next()?.to_string_lossy().into_owned())
}

/// How long a test of a game may run where not all of it is asked for: a
/// test that is slow is played whole on main, and one that is wrong mostly
/// says so at once.
const PATIENCE: Duration = Duration::from_secs(5);

/// Whether the tests of `game` run to their end: RIVET_LONG=1 plays every
/// game's whole, and `RIVET_LONG=farm,crypt` those two's.
fn runs_long(game: &str) -> bool {
    let long = std::env::var("RIVET_LONG").unwrap_or_default();
    long == "1" || long == "every" || long.split([',', ' ', '\n']).any(|g| g == game)
}

/// Whether the tests of the program in `path` run at `level`, and then how
/// long each may: whole at -O1, which a game is built with, since a game
/// plays its tests anew at each level.
fn runs_at(path: &Path, level: Level) -> Option<Option<Duration>> {
    let set = |name: &str, to: &str| std::env::var(name).is_ok_and(|v| v == to);
    let Some(game) = game_of(path) else {
        return Some(None);
    };
    let long = runs_long(&game);
    if level != Level::O1 && !long && set("RIVET_QUICK", "1") {
        return None;
    }
    let whole = long && (level == Level::O1 || set("RIVET_LONG", "every"));
    Some((!whole).then_some(PATIENCE))
}

/// A game with this many tests is shared test by test when machines share the
/// games, since the longest take one machine a quarter of an hour. Any other
/// is played whole by one of them, so that only that one compiles it.
/// tools/needed.sh counts the same way.
const MANY: usize = 50;

/// Which of how many machines this is, counted from 0: RIVET_PART=2/4 is
/// (1, 4), and without it one machine does all.
fn part() -> (usize, usize) {
    let Ok(part) = std::env::var("RIVET_PART") else {
        return (0, 1);
    };
    let read = part
        .split_once('/')
        .and_then(|(which, of)| Some((which.parse().ok()?, of.parse().ok()?)));
    let read: Option<(usize, usize)> = read.filter(|&(which, of)| 1 <= which && which <= of);
    let (which, of) = read.unwrap_or_else(|| panic!("RIVET_PART is like 2/4, not {part}"));
    (which - 1, of)
}

/// Whether the game in `path` has `MANY` tests.
fn has_many(path: &Path) -> bool {
    let tests = |text: &str| text.lines().filter(|l| l.starts_with("test(")).count();
    loaded(path).is_ok_and(|file| tests(&file.text) >= MANY)
}

/// What one file did at one level.
struct Outcome {
    /// What it printed, or `None` for a program that runs only on Roblox,
    /// which is only compiled.
    printed: Option<String>,
    /// What it printed at -O1 in native code, as Roblox's servers run it.
    native: Option<String>,
    luau: String,
    /// The client's module, for a program with a client part. It is only
    /// compiled.
    client: Option<String>,
    /// Whether it holds a `test`.
    tests: bool,
}

type AtEachLevel = Vec<(Level, Result<Outcome, String>)>;

/// One file at every level, and its warnings, as `rivet check` shows them.
fn outcomes(path: &Path, scratch: &Path) -> (AtEachLevel, String) {
    let all = |e: String| Level::ALL.map(|l| (l, Err(e.clone()))).into();
    let file = match loaded(path) {
        Ok(file) => file,
        Err(e) => return (all(e), String::new()),
    };
    let checked = match rivet::Checked::new(&file) {
        Ok(checked) => checked,
        Err(d) => return (all(rivet::diag::render_all(&d, &file)), String::new()),
    };
    let at = |level| (level, outcome(path, &file, &checked, level, scratch));
    let warnings = rivet::diag::render_all(&checked.warnings(), &file);
    (Level::ALL.map(at).into(), warnings)
}

/// Compiles and runs one file at one level, or gives its errors. A program
/// that uses Roblox is not run, but its Luau must compile in Luau's compiler.
fn outcome(
    path: &Path,
    file: &SourceFile,
    checked: &rivet::Checked,
    level: Level,
    scratch: &Path,
) -> Result<Outcome, String> {
    let sides = checked
        .sides(level)
        .map_err(|d| rivet::diag::render_all(&d, file))?;
    let tests = file.text.lines().any(|l| l.starts_with("test("));
    let luau = sides.server;
    let stem = path.file_stem().unwrap().to_string_lossy();
    let parent = path
        .parent()
        .unwrap()
        .file_name()
        .unwrap()
        .to_string_lossy();
    let script = scratch.join(format!("{parent}-{stem}{}.luau", level.name()));
    std::fs::write(&script, &luau.text).unwrap();
    let compiles = |script: &Path, text: &str, what: &str| -> Result<(), String> {
        let check = Command::new(luau_compile())
            .arg("--null")
            .arg(script)
            .output()
            .unwrap();
        // Luau's compiler passes it, and so must Rivet's own count of what
        // Luau allows, with the writer's room to spare.
        let past = limits::check(text, limits::LUAU).past;
        if !past.is_empty() {
            Err(format!("the {what} written at {}: {past:?}", level.name()))
        } else if check.status.success() {
            Ok(())
        } else {
            Err(format!(
                "Luau's compiler rejects the {what} written at {}:\n{}{}",
                level.name(),
                String::from_utf8_lossy(&check.stdout),
                text
            ))
        }
    };
    let client = match sides.client {
        Some(c) => {
            let cscript = scratch.join(format!("{parent}-{stem}{}.client.luau", level.name()));
            std::fs::write(&cscript, &c.text).unwrap();
            compiles(&cscript, &c.text, "client's Luau")?;
            Some(c.text)
        }
        None => None,
    };
    let stand_in = luau.roblox && path.with_extension("out").exists();
    if luau.roblox && !stand_in {
        compiles(&script, &luau.text, "Luau")?;
        return Ok(Outcome {
            printed: None,
            native: None,
            luau: luau.text,
            client,
            tests,
        });
    }
    let script = if stand_in {
        // The program is the function `program`, on the lines it has alone,
        // so the line map holds; the stand-in after it runs it at -O2, as
        // the program's header asks. It is written in a folder of its own,
        // so the module beside it is what Studio's checks read.
        compiles(&script, &luau.text, "Luau")?;
        let rest = luau.text.split_once('\n').map_or("", |(_, rest)| rest);
        let around = std::fs::read_to_string(repo().join("tests/stand-in.luau")).unwrap();
        let on_stand_in = scratch.join("stand-in").join(script.file_name().unwrap());
        std::fs::create_dir_all(on_stand_in.parent().unwrap()).unwrap();
        std::fs::write(
            &on_stand_in,
            format!("local function program()\n{rest}end\n{around}"),
        )
        .unwrap();
        on_stand_in
    } else {
        compiles(&script, &luau.text, "Luau")?;
        script
    };
    let chunk = script.to_string_lossy();
    let run = |native: Option<&str>| {
        let ran = Command::new(luau_binary())
            .args(stand_in.then_some("-O2"))
            .args(native)
            .arg(&script)
            .output()
            .unwrap();
        let said = |out: &[u8]| luau.map.translate(&String::from_utf8_lossy(out), &chunk);
        said(&ran.stdout) + &said(&ran.stderr)
    };
    Ok(Outcome {
        printed: Some(run(None)),
        native: (level == Level::O1).then(|| run(Some("--codegen"))),
        luau: luau.text,
        client,
        tests,
    })
}

/// The lines of `compiler/src/runtime.rs` and its parts, without their indent, and the
/// names of its functions.
struct Runtime {
    lines: std::collections::HashSet<String>,
    functions: std::collections::HashSet<String>,
}

impl Runtime {
    fn read() -> Runtime {
        let text = ["runtime.rs", "runtime/hidden.rs"]
            .map(|f| std::fs::read_to_string(repo().join("compiler/src").join(f)).unwrap())
            .join("\n");
        let mut runtime = Runtime {
            lines: Default::default(),
            functions: Default::default(),
        };
        for line in text.lines() {
            // The first and last lines of a string share theirs with Rust, and
            // `@fields ` before a line says which programs get it.
            let line = line.split_once("#\"").map_or(line, |(_, l)| l);
            let line = line.split_once("\"#").map_or(line, |(l, _)| l).trim();
            let mut line = line;
            while let Some((mark, l)) = line.split_once(' ')
                && mark.starts_with('@')
                && mark != "@native"
            {
                line = l.trim();
            }
            // `format!` may fill something in just before a function.
            if let Some(at) = line.find("function rivet_") {
                let name = function_name(&line[at..]).unwrap();
                runtime.functions.insert(name.to_string());
            }
            runtime.lines.insert(line.to_string());
            runtime
                .lines
                .insert(line.replace("{{", "{").replace("}}", "}"));
        }
        runtime
    }

    fn holds(&self, line: &str) -> bool {
        // The length of a row of the last calls, which each program sets.
        self.lines.contains(line.trim())
            || ["local first = table.create(", "row[1] = table.create("]
                .iter()
                .any(|l| line.trim().starts_with(l))
    }
}

/// `rivet_x` where a line starts the function `rivet_x`.
fn function_name(line: &str) -> Option<&str> {
    let rest = line.strip_prefix("local ").unwrap_or(line);
    let name = rest.strip_prefix("function ")?;
    let end = name
        .find(|c: char| !c.is_alphanumeric() && c != '_')
        .unwrap_or(name.len());
    name.starts_with("rivet_").then_some(&name[..end])
}

/// Written Luau without Rivet's runtime: each statement but those that are
/// the runtime's text or one of its functions, looking inside `do` blocks.
fn own_part(luau: &str, runtime: &Runtime) -> String {
    let lines: Vec<&str> = luau.lines().collect();
    format!(
        "-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.\n{}\n",
        own_lines(&lines, 0, runtime).join("\n")
    )
}

fn own_lines<'a>(lines: &[&'a str], depth: usize, runtime: &Runtime) -> Vec<&'a str> {
    // Where each statement of this block starts: a line indented as the block
    // is, that closes nothing.
    let starts: Vec<usize> = (0..lines.len())
        .filter(|&i| {
            lines[i].len() - lines[i].trim_start_matches('\t').len() == depth
                && !lines[i].trim().is_empty()
                && !["end", "else", "until", "}", ")", "]"]
                    .iter()
                    .any(|c| lines[i].trim().starts_with(c))
        })
        .collect();
    let mut out = Vec::new();
    for (n, &start) in starts.iter().enumerate() {
        let part = &lines[start..starts.get(n + 1).copied().unwrap_or(lines.len())];
        let first = part[0].trim();
        let runtimes = function_name(first).is_some_and(|f| runtime.functions.contains(f))
            // The line map moves with every line above it.
            || first.starts_with("local map, files, shift = ")
            || part.iter().all(|l| runtime.holds(l) || l.trim().starts_with("--"));
        if runtimes {
            continue;
        }
        if first == "do"
            && let Some(end) = part.iter().rposition(|l| l.trim() == "end")
        {
            let inner = own_lines(&part[1..end], depth + 1, runtime);
            if !inner.is_empty() {
                out.push(part[0]);
                out.extend(inner);
                out.extend(&part[end..]);
            }
            continue;
        }
        out.extend(part);
    }
    // A blank line stands between statements, not at the end of a block.
    while out.last().is_some_and(|l| l.trim().is_empty()) {
        out.pop();
    }
    out
}

/// Compares the program's own part of its Luau at -O1, where the case holds it.
fn expect_own_part(
    path: &Path,
    ending: &str,
    luau: Option<&str>,
    runs: bool,
    runtime: &Runtime,
    failures: &mut Vec<String>,
) {
    let file = path.with_extension(ending);
    let accept = std::env::var_os("RIVET_ACCEPT").is_some();
    let kept = file.exists();
    let example = path.starts_with(repo().join("examples"));
    if kept && (example || luau.is_none()) {
        if accept {
            std::fs::remove_file(&file).unwrap();
        } else {
            failures.push(format!(
                "{}: {}; remove it",
                file.strip_prefix(repo()).unwrap().display(),
                if example {
                    "a game's Luau isn't kept: tools/luau-diff.py shows it"
                } else {
                    "the program has no client part"
                }
            ));
        }
        return;
    }
    if let Some(luau) = luau
        && !example
        && (kept || !runs)
    {
        let what = format!("its own part of the {ending} at -O1");
        expect(&file, &own_part(luau, runtime), failures, &what);
    }
}

fn expect(path: &Path, actual: &str, failures: &mut Vec<String>, what: &str) {
    if std::env::var_os("RIVET_ACCEPT").is_some() {
        std::fs::write(path, actual).unwrap();
        return;
    }
    let expected = std::fs::read_to_string(path).unwrap_or_default();
    if expected != actual {
        failures.push(format!(
            "{}: {what} differs\n--- expected\n{expected}--- actual\n{actual}---",
            path.strip_prefix(repo()).unwrap().display()
        ));
    }
}

#[test]
fn cases_print_what_they_should_at_every_level() {
    let scratch = std::env::temp_dir().join(format!("rivet-cases-{}", std::process::id()));
    std::fs::create_dir_all(&scratch).unwrap();
    let runtime = Runtime::read();
    let all = cases();
    assert!(!all.is_empty());
    let (_, mut failures) = on_all(&all, |path, failures| {
        let err_file = path.with_extension("err");
        let (results, warnings) = outcomes(path, &scratch);
        if err_file.exists() {
            for (level, r) in &results {
                match r {
                    Err(errors) => expect(
                        &err_file,
                        errors,
                        failures,
                        &format!("errors at {}", level.name()),
                    ),
                    Ok(_) => failures.push(format!(
                        "{}: compiled at {}, but should not",
                        path.display(),
                        level.name()
                    )),
                }
            }
            return true;
        }
        let mut first: Option<String> = None;
        for (level, r) in &results {
            match r {
                Err(errors) => failures.push(format!(
                    "{}: did not compile at {}:\n{errors}",
                    path.display(),
                    level.name()
                )),
                Ok(Outcome {
                    printed,
                    native,
                    luau,
                    client,
                    tests,
                }) => {
                    if *level == Level::O1 {
                        let warn_file = path.with_extension("warn");
                        if path.starts_with(repo().join("examples")) {
                            if !warnings.is_empty() {
                                failures.push(format!(
                                    "{}: a game gives no warnings, but this gives:\n{warnings}",
                                    path.display()
                                ));
                            }
                        } else if !warnings.is_empty() || warn_file.exists() {
                            if warnings.is_empty() && std::env::var_os("RIVET_ACCEPT").is_some() {
                                std::fs::remove_file(&warn_file).unwrap();
                            } else {
                                expect(&warn_file, &warnings, failures, "warnings");
                            }
                        }
                    }
                    if *level == Level::O1 {
                        let runs = printed.is_some() || *tests;
                        for (ending, luau) in
                            [("luau", Some(luau)), ("client.luau", client.as_ref())]
                        {
                            let luau = luau.map(String::as_str);
                            expect_own_part(path, ending, luau, runs, &runtime, failures);
                        }
                    }
                    let Some(printed) = printed else {
                        if path.with_extension("out").exists() {
                            failures.push(format!(
                                "{}: uses Roblox, so it is only compiled; remove its .out",
                                path.display()
                            ));
                        }
                        continue;
                    };
                    expect(
                        &path.with_extension("out"),
                        printed,
                        failures,
                        &format!("output at {}", level.name()),
                    );
                    if native.as_ref().is_some_and(|n| n != printed) {
                        failures.push(format!(
                            "{}: prints differently in native code (hard limit 1)",
                            path.display()
                        ));
                    }
                    match &first {
                        None => first = Some(printed.clone()),
                        Some(f) if f != printed => failures.push(format!(
                            "{}: prints differently at {} (hard limit 1)",
                            path.display(),
                            level.name()
                        )),
                        _ => {}
                    }
                }
            }
        }
        true
    });
    let said = analyzed(&scratch);
    if !said.is_empty() {
        failures.push(format!(
            "luau-analyze, as Studio checks scripts, reports on Rivet's Luau:\n{said}"
        ));
    }
    let _ = std::fs::remove_dir_all(&scratch);
    assert!(
        failures.is_empty(),
        "{} of {} cases failed:\n\n{}",
        failures.len(),
        all.len(),
        failures.join("\n\n")
    );
}

#[test]
fn tests_written_in_rivet_report_the_same_at_every_level() {
    let all = cases();
    let (which, of) = part();
    let (ran, failures) = on_all(&all, |path, failures| {
        if path.with_extension("err").exists() {
            return false;
        }
        // A long game's tests on the stand-in are shared one by one, by their place in the program, which is the same
        // at every level. Those off Roblox are quick, and run on each machine: a test may be of the one kind at -O0
        // and of the other at -O1.
        let place = all.iter().position(|p| p == path).unwrap();
        let ours = |i: usize| (place + i) % of == which;
        let shared = of > 1 && game_of(path).is_some() && has_many(path);
        if !shared && !ours(0) {
            return false;
        }
        let file = loaded(path).unwrap();
        let checked = match rivet::Checked::new(&file) {
            Ok(checked) => checked,
            Err(d) => {
                failures.push(format!(
                    "{}: did not compile:\n{}",
                    path.display(),
                    rivet::diag::render_all(&d, &file)
                ));
                return false;
            }
        };
        let mut first: Option<(String, Vec<Option<String>>)> = None;
        for &level in &Level::ALL {
            let Some(patience) = runs_at(path, level) else {
                continue;
            };
            let mut plan = match checked.tests(level, false, None) {
                Ok(Some(p)) => p,
                Ok(None) => break,
                Err(d) => {
                    failures.push(format!(
                        "{}: did not compile at {}:\n{}",
                        path.display(),
                        level.name(),
                        rivet::diag::render_all(&d, &file)
                    ));
                    break;
                }
            };
            if path.ends_with("main.rivet") {
                plan.keep(path.parent().unwrap()).unwrap();
            }
            // The tests on Roblox run here on the stand-in server, and their
            // task's Luau must compile for a real one.
            if let Some((module, _)) = &plan.roblox {
                let script = std::env::temp_dir().join(format!(
                    "rivet-roblox-tests-{}-{:?}.luau",
                    std::process::id(),
                    std::thread::current().id()
                ));
                std::fs::write(&script, rivet::tests::task_script(module, true)).unwrap();
                let check = Command::new(luau_compile())
                    .arg("--null")
                    .arg(&script)
                    .output()
                    .unwrap();
                let _ = std::fs::remove_file(&script);
                if !check.status.success() {
                    failures.push(format!(
                        "{}: Luau's compiler rejects the task of its tests on Roblox at {}:\n{}",
                        path.display(),
                        level.name(),
                        String::from_utf8_lossy(&check.stdout)
                    ));
                }
            }
            let off = match &plan.off {
                Some(module) => rivet::tests::run(module, &luau_binary()).unwrap(),
                None => Vec::new(),
            };
            let on = plan.roblox.as_ref().map(|(module, names)| {
                // Each player who joins has the client's program running too.
                let fns = plan.program.fns.iter();
                let tests: Vec<&String> = fns.filter_map(|f| f.test.as_ref()).collect();
                let ours = |i: usize| ours(tests.iter().position(|&t| *t == names[i]).unwrap());
                let sides = rivet::standin::Sides {
                    client: plan.client.as_ref(),
                    patience,
                    runs: shared.then_some(&ours),
                    ..Default::default()
                };
                let ran = rivet::standin::run_with(module, Some(&sides), names, &luau_binary());
                ran.unwrap().0
            });
            let outcomes = rivet::tests::merge(&plan.program, &plan.reach, off, on);
            // What a player's side lacks there is said first.
            let lacks = plan.roblox.as_ref().map(|(module, _)| {
                rivet::standin::lacks(&plan.program, module, &file, &luau_binary()).unwrap()
            });
            let lacks = lacks.unwrap_or_default();
            let report = format!("{lacks}{}", rivet::tests::report(&outcomes));
            // For a game's maker such a test is only skipped. Here it is ours to mend.
            if report.contains("where it fails itself") {
                failures.push(format!(
                    "{}: the stand-in server has a fault of its own:\n{report}",
                    path.display()
                ));
            }
            let is_example = path.starts_with(repo().join("examples"));
            if is_example && outcomes.iter().any(|o| !o.passed) {
                failures.push(format!(
                    "{}: a test fails at {}:\n{report}",
                    path.display(),
                    level.name()
                ));
            }
            if !is_example {
                expect(
                    &path.with_extension("tests"),
                    &report,
                    failures,
                    &format!("test report at {}", level.name()),
                );
            }
            // The levels are held to each other by the tests that ended here at both.
            let said: Vec<Option<String>> = outcomes
                .iter()
                .map(|o| {
                    let left = [rivet::standin::UNFINISHED, rivet::standin::ELSEWHERE];
                    let ended = !left.contains(&o.detail.as_str());
                    ended.then(|| rivet::tests::report(std::slice::from_ref(o)))
                })
                .collect();
            match &first {
                None => first = Some((lacks, said)),
                Some((lacked, before))
                    if *lacked != lacks
                        || before.len() != said.len()
                        || before
                            .iter()
                            .zip(&said)
                            .any(|(a, b)| a.is_some() && b.is_some() && a != b) =>
                {
                    failures.push(format!(
                        "{}: its tests report differently at {} (hard limit 1)",
                        path.display(),
                        level.name()
                    ))
                }
                _ => {}
            }
        }
        first.is_some()
    });
    assert!(ran > 0, "no case has tests");
    assert!(failures.is_empty(), "{}", failures.join("\n\n"));
}

/// `rivet test --coverage` at -O1, for each case or example with an
/// `x.coverage` beside it: the report must be the same.
#[test]
fn coverage_names_the_rivet_lines_no_test_ran() {
    let (ran, failures) = on_all(&cases(), |path, failures| {
        let expected = path.with_extension("coverage");
        if !expected.exists() {
            return false;
        }
        let file = loaded(path).unwrap();
        let Ok(Some(module)) = rivet::compile_tests_with(&file, Level::O1, true) else {
            return false;
        };
        let (_, lines) = rivet::tests::run_counting(&module, &luau_binary(), true).unwrap();
        let report = rivet::tests::coverage_report(&lines.unwrap(), &file, &module.map);
        expect(&expected, &report, failures, "coverage report");
        true
    });
    // One is a game's, and RIVET_GAMES may leave that out.
    let least = if std::env::var_os("RIVET_GAMES").is_some() {
        1
    } else {
        2
    };
    assert!(ran >= least, "no case reports coverage");
    assert!(failures.is_empty(), "{}", failures.join("\n\n"));
}

/// `rivet bench` at -O1, briefly, for each case or example with a `bench`:
/// every bench is timed both ways, and the report, its numbers left out, is
/// the case's `x.bench`.
#[test]
fn benches_report_their_timings() {
    let mut failures = Vec::new();
    let mut ran = 0;
    for path in cases() {
        if path.with_extension("err").exists() {
            continue;
        }
        let file = loaded(&path).unwrap();
        // Most have none, and are not compiled to learn it.
        if !file.text.contains("bench") {
            continue;
        }
        let Ok(Some(plan)) = rivet::plan_tests(&file, Level::O1, false) else {
            continue;
        };
        let p = &plan.program;
        if p.benches.is_empty() {
            continue;
        }
        let names: Vec<String> = p
            .benches
            .iter()
            .map(|&b| p.fns[b as usize].test.clone().unwrap())
            .collect();
        let timings =
            rivet::tests::bench(plan.off.as_ref().unwrap(), &luau_binary(), &names, 0.01).unwrap();
        ran += 1;
        for t in &timings {
            if !t.passed || t.ways.len() != 2 || t.ways.iter().any(|w| w.1 <= 0.0 || w.3 == 0) {
                failures.push(format!(
                    "{}: the bench \"{}\" was not timed both ways:\n{}",
                    path.display(),
                    t.name,
                    rivet::tests::bench_report(&timings)
                ));
            }
        }
        let expected = path.with_extension("bench");
        if expected.exists() || !path.starts_with(repo().join("examples")) {
            let report: String = rivet::tests::bench_report(&timings)
                .lines()
                .map(|l| match l.find(" a run") {
                    Some(at) => format!(
                        "{} a run\n",
                        l[..at]
                            .split_whitespace()
                            .next()
                            .map_or(l, |w| &l[..l.find(w).unwrap() + w.len()])
                    ),
                    None => format!("{l}\n"),
                })
                .collect();
            expect(&expected, &report, &mut failures, "bench report");
        }
    }
    assert!(ran >= 1, "no case has a bench");
    assert!(failures.is_empty(), "{}", failures.join("\n\n"));
}

/// `rivet story` at every level, for each case or example with a `story`:
/// each screen shows on the stand-in server, the same at every level, and
/// the report is the case's `x.story`. At `-O1` it is drawn too.
#[test]
fn stories_show_their_screens() {
    let (ran, failures) = on_all(&cases(), |path, failures| {
        if path.with_extension("err").exists() {
            return false;
        }
        let file = loaded(path).unwrap();
        if !file.text.contains("story") {
            return false;
        }
        let Ok(checked) = rivet::Checked::new(&file) else {
            return false;
        };
        let mut reports = Vec::new();
        for level in [Level::O0, Level::O1] {
            let Ok(Some((module, names))) = checked.stories(level, None) else {
                break;
            };
            let drawn = level == Level::O1;
            let shown = rivet::standin::stories(&module, &names, &luau_binary(), drawn).unwrap();
            if path.starts_with(repo().join("examples")) && shown.iter().any(|s| !s.passed) {
                failures.push(format!(
                    "{}: a story is wrong:\n{}",
                    path.display(),
                    rivet::standin::stories_report(&shown)
                ));
            }
            reports.push(rivet::standin::stories_report(&shown));
        }
        let Some(first) = reports.first() else {
            return false;
        };
        if reports.iter().any(|r| r != first) {
            failures.push(format!(
                "{}: the stories show differently at -O0 and -O1:\n{}\n{}",
                path.display(),
                reports[0],
                reports[1]
            ));
        }
        expect(&path.with_extension("story"), first, failures, "stories");
        true
    });
    assert!(ran >= 1, "no case has a story");
    assert!(failures.is_empty(), "{}", failures.join("\n\n"));
}

/// The stand-in server gives the answers Roblox gave to the same questions
/// (`tests/standin/probe.luau`; `python3 tests/standin/check.py` asks Roblox
/// again and writes them to `probe.roblox`).
#[test]
fn the_stand_in_answers_as_roblox_did() {
    answers_as_roblox_did("probe");
}

/// What only a name holds is cleared away, and nothing else, wherever a cleaning stands when something changes.
#[test]
fn luau_clears_away_what_nobody_holds_and_nothing_else() {
    for seed in ["1", "2", "3"] {
        let out = Command::new(luau_binary())
            .args(["tests/cleans.luau", "-a", seed])
            .current_dir(env!("CARGO_MANIFEST_DIR"))
            .output()
            .unwrap();
        assert_eq!(
            String::from_utf8_lossy(&out.stdout).trim(),
            "0 wrong, 0 left over",
            "seed {seed}: {}",
            String::from_utf8_lossy(&out.stderr)
        );
    }
}

/// What is written down for the window in Rust is what Luau would write, to the last digit.
#[test]
fn what_a_window_hears_is_what_luau_would_write() {
    let asked = include_str!("told.luau");
    let out = rivet::standin::ask_file(asked, &luau_binary()).unwrap();
    assert_eq!(out.trim(), "0 wrong");
}

/// The same of the math of CFrame, Vector3 and Vector2, to the last digit.
#[test]
fn the_stand_ins_math_is_robloxs() {
    answers_as_roblox_did("math");
}

/// The same of tweens, parts in a box, BindableEvents, collision groups,
/// ordered data stores and BrickColors.
#[test]
fn the_stand_in_calls_as_roblox_does() {
    answers_as_roblox_did("calls");
}

/// The same of the numbers that `Random` draws for a seed, to the last digit.
#[test]
fn the_stand_in_draws_robloxs_random_numbers() {
    answers_as_roblox_did("random");
}

/// The same of what players' sides and servers do that was found wrong at the end of 2026: who may wait where, the 80th
/// step of an event, the states of a body, the light, tags, sounds that load, walking, thin parts and dead threads.
#[test]
fn the_stand_in_answers_the_later_files_as_roblox_did() {
    for name in [
        "yields",
        "deep",
        "states",
        "light",
        "taglife",
        "roots",
        "move",
        "beside",
        "loads",
        "invokes",
        "thin",
        "dead",
        "tweened",
        "tracks",
        "acted",
        "focus",
        "cursor",
        "pages",
        "leaves",
        "posted",
        "tag_order",
        "whose",
        "stopped",
    ] {
        answers_as_roblox_did(name);
    }
}

/// The same of what a property takes and how far it goes, of who hears of a
/// change and when, of what Roblox works out itself, of how its ground lies
/// and of what scripts of real games do. Those from `wakes` on were asked by somebody who hadn't seen the stand-in, and by
/// whoever followed up what they found. In these files the stand-in may also say that it doesn't know, as
/// many times as it did when they were last looked at.
#[test]
fn the_stand_in_answers_as_roblox_did_or_says_that_it_cant() {
    let files = [
        ("properties", 9),
        ("order", 13),
        ("json", 0),
        ("saves", 3),
        ("worked", 17),
        ("types", 67),
        ("called", 31),
        ("texts", 0),
        ("ground", 1),
        ("surface", 10),
        ("games", 95),
        ("casts", 2),
        ("parents", 16),
        ("wakes", 46),
        ("instances", 27),
        ("tweens", 7),
        ("library", 10),
        ("values", 11),
        ("letters", 104),
        ("pivots", 13),
        ("screens", 31),
        ("services", 45),
        ("odd", 69),
        ("clones", 27),
        ("clocks", 142),
        ("chance", 40),
        ("daily", 80),
        ("shops", 67),
        ("turns", 20),
        ("fights", 71),
        ("numbers", 8),
        ("kinds", 110),
        ("nearest", 0),
        ("rigs", 5),
        ("ends", 0),
        ("places", 1),
        ("edges", 1),
        ("named", 6),
        ("reasons", 2),
        ("tried", 0),
        ("everyday", 0),
        ("fans", 0),
        ("boxes", 0),
        ("tables", 345),
        ("small", 30),
        ("heard", 0),
        ("turned", 0),
        ("odds", 10),
        ("bent", 10),
        ("rounds", 0),
        ("reset", 0),
        ("rights", 63),
        ("marks", 0),
        ("miscalled", 23),
        ("canvas", 9),
        ("ordered", 3),
        ("hid", 0),
        ("together", 0),
        ("cars", 0),
        ("begins", 5),
        ("singles", 0),
        ("wrongly", 66),
        ("made", 5),
        ("sounds", 1),
        ("stored", 3),
        ("limited", 0),
        ("tagged", 4),
        ("stats", 11),
        ("fields", 7),
        ("strays", 120),
        ("forgotten", 0),
        ("learned", 75),
    ];
    let wrong: Vec<String> = std::thread::scope(|threads| {
        let asked: Vec<_> = files
            .into_iter()
            .map(|(name, unknown)| threads.spawn(move || wrong_answers(name, unknown)))
            .collect();
        asked.into_iter().flat_map(|t| t.join().unwrap()).collect()
    });
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}

/// The answers of one file of questions that are neither Roblox's nor an honest
/// "I can't say", and a line if there are more of those than there were.
fn wrong_answers(name: &str, most_unknown: usize) -> Vec<String> {
    let read =
        |end| std::fs::read_to_string(repo().join(format!("tests/standin/{name}.{end}"))).unwrap();
    // The files that begin with `head.luau`, as `check.py` names them, and what is known to be otherwise in them.
    let beside =
        |file: &str| std::fs::read_to_string(repo().join("tests/standin").join(file)).unwrap();
    let own = read("luau");
    let check = beside("check.py");
    let (_, headed) = check.split_once("HEADED = [").unwrap();
    let headed = headed
        .split_once(']')
        .unwrap()
        .0
        .contains(&format!("\"{name}\""));
    let asks = if headed {
        beside("head.luau") + &own
    } else {
        own
    };
    // What the system prints is Roblox's only where the system is.
    let elsewhere = !cfg!(all(target_os = "linux", target_arch = "x86_64"));
    let mut known = beside("otherwise.txt");
    if elsewhere {
        known += &beside("elsewhere.txt");
    }
    let known: Vec<&str> = known
        .lines()
        .filter_map(|l| {
            l.strip_prefix(name)?
                .strip_prefix(" :: ")?
                .split(" :: ")
                .next()
        })
        .collect();
    let out = without_places(&rivet::standin::ask_file(&asks, &luau_binary()).unwrap());
    if let Some(died) = out.lines().find(|l| l.starts_with(rivet::tests::DIED)) {
        return vec![format!("{name}: {died}")];
    }
    let said = answers_in(&out);
    let ours: std::collections::HashMap<&str, &str> = said.iter().copied().collect();
    let theirs = read("roblox");
    let theirs = answers_in(&theirs);
    // Some questions have "not a number" in their name, which another system prints otherwise.
    let here = |(q, _): &&(&str, &str)| !elsewhere || !q.contains("nan");
    let there: Vec<_> = theirs.iter().filter(here).copied().collect();
    let own: Vec<_> = said.iter().filter(here).copied().collect();
    let mut wrong: Vec<String> = beyond(&there, &own, &out)
        .into_iter()
        .map(|w| format!("{name}: {w}"))
        .collect();
    let mut unknown = 0;
    for (question, roblox) in theirs {
        let answer = ours.get(question).map_or("(nothing)", |a| a.trim());
        let rounded = headed || ["surface", "games", "casts"].contains(&name);
        // A processor by ARM gives `0 / 0` the other sign, and Windows writes it `-nan(ind)`.
        let no_sign = |s: &str| s.replace("(ind)", "").replace("-nan", "nan");
        let same = same_answer(roblox.trim(), answer, rounded)
            || elsewhere && no_sign(roblox.trim()) == no_sign(answer);
        if known.contains(&question) || same {
            continue;
        } else if answer.contains("the stand-in") {
            unknown += 1;
        } else {
            wrong.push(format!(
                "{name}: {question}\nRoblox:   {}\nstand-in: {answer}",
                roblox.trim()
            ));
        }
    }
    if unknown > most_unknown {
        wrong.push(format!(
            "{name}: the stand-in doesn't know {unknown} answers, and it was {most_unknown}"
        ));
    }
    wrong
}

/// The answers in what a file of questions printed, each with its question, as `keyed` in `check.py` finds them.
fn answers_in(text: &str) -> Vec<(&str, &str)> {
    text.lines()
        .filter(|l| !l.starts_with(['[', ' ', '\t']))
        .filter_map(|l| l.split_once(" ="))
        .collect()
}

/// What is wrong with our answers beside their words: one that Roblox never gave, one given twice, one in another place,
/// and an error after the last. `differing` in `check.py` has the same rules.
fn beyond(theirs: &[(&str, &str)], ours: &[(&str, &str)], out: &str) -> Vec<String> {
    use std::collections::HashSet;
    let asked: HashSet<&str> = theirs.iter().map(|(q, _)| *q).collect();
    let mut seen = HashSet::new();
    let mut wrong = Vec::new();
    for (question, answer) in ours {
        if !seen.insert(*question) {
            wrong.push(format!(
                "{question}\nanswered twice, the second time:{answer}"
            ));
        } else if !asked.contains(question) && !answer.contains("the stand-in") {
            wrong.push(format!(
                "{question}\nRoblox:   (nothing)\nstand-in:{answer}"
            ));
        }
    }
    let theirs = theirs.iter().map(|(q, _)| *q).filter(|q| seen.contains(q));
    let ours = ours.iter().map(|(q, _)| *q).filter(|q| asked.contains(q));
    if let Some((roblox, own)) = theirs.zip(ours).find(|(a, b)| a != b) {
        wrong.push(format!(
            "Roblox answers `{roblox}` next, and the stand-in `{own}`"
        ));
    }
    if let Some(end) = out
        .lines()
        .rfind(|l| !l.is_empty() && !l.starts_with("[warning] "))
        && end.starts_with("[error] ")
    {
        wrong.push(format!("an error after the last answer: {end}"));
    }
    wrong
}

/// `beyond` finds what it is there for. Until 2026-12-31 each of these passed.
#[test]
fn answers_beside_robloxs_are_wrong_too() {
    let asked = "one = 1\ntwo = 2\nthree = 3";
    let found = |ours: &str| beyond(&answers_in(asked), &answers_in(ours), ours).len();
    assert_eq!(found(asked), 0);
    assert_eq!(
        found("one = 1\n[error] a thread's own\ntwo = 2\nthree = 3"),
        0
    );
    assert_eq!(
        found("one = 1\ntwo = 2\nthree = 3\nfour = the stand-in can't"),
        0
    );
    assert_eq!(found("two = 2\none = 1\nthree = 3"), 1);
    assert_eq!(found("one = 1\ntwo = 2\nthree = 3\nthree = 3"), 1);
    assert_eq!(found("one = 1\ntwo = 2\nthree = 3\nfour = 4"), 1);
    assert_eq!(
        found("one = 1\ntwo = 2\nthree = 3\n[error] task.luau: x"),
        1
    );
}

/// Whether two answers are the same, where `rounded` numbers may differ by one
/// in their last digit, and those behind a `~` by five: they hang on how long
/// Roblox's frames took.
fn same_answer(roblox: &str, ours: &str, rounded: bool) -> bool {
    let digits = |s: &str| s.split_once('.').map_or(0, |(_, after)| after.len());
    let near = |a: &str, b: &str| match (a.parse::<f64>(), b.parse::<f64>()) {
        (Ok(x), Ok(y)) if digits(a) > 0 && digits(a) == digits(b) => {
            (x - y).abs() < 1.5 * 0.1_f64.powi(digits(a) as i32)
        }
        _ => false,
    };
    let numbers = |s: &str| -> Option<Vec<i64>> {
        let s = s.trim_start_matches('|').trim_end_matches(',');
        s.strip_prefix('~')?
            .split('/')
            .map(|n| n.parse().ok())
            .collect()
    };
    let about = |a: &str, b: &str| {
        numbers(a).zip(numbers(b)).is_some_and(|(a, b)| {
            a.len() == b.len() && a.iter().zip(&b).all(|(x, y)| (x - y).abs() <= 5)
        })
    };
    roblox == ours
        || rounded
            && roblox.split(' ').count() == ours.split(' ').count()
            && roblox
                .split(' ')
                .zip(ours.split(' '))
                .all(|(a, b)| a == b || near(a, b) || about(a, b))
}

/// Without where in a file of questions an error was raised (`task.luau:12: `),
/// which is named otherwise on each side.
fn without_places(answers: &str) -> String {
    let mut out = answers.to_string();
    for file in ["task.luau:", "TaskScript:"] {
        let mut from = 0;
        while let Some(at) = out[from..].find(file).map(|i| i + from) {
            let digits = at + file.len();
            let end = digits
                + out[digits..]
                    .bytes()
                    .take_while(|b| b.is_ascii_digit())
                    .count();
            if end == digits || !out[end..].starts_with(": ") {
                from = digits;
                continue;
            }
            let start = if out[..at].ends_with("./") {
                at - 2
            } else {
                at
            };
            out.replace_range(start..end + 2, "");
            from = start;
        }
    }
    out
}

fn answers_as_roblox_did(name: &str) {
    let read =
        |end| std::fs::read_to_string(repo().join(format!("tests/standin/{name}.{end}"))).unwrap();
    let (probe, roblox) = (read("luau"), read("roblox"));
    let out = rivet::standin::ask_file(&probe, &luau_binary()).unwrap();
    // Where an error was raised names a different file on each side.
    let answers: Vec<String> = out
        .lines()
        .filter(|l| {
            let l = l.to_lowercase();
            !["[error] ", "[warning] ", "    "]
                .iter()
                .any(|b| l.starts_with(b))
        })
        .map(|line| match line.split_once(" = ") {
            Some((q, a)) => {
                let (stops, a) = a.split_at(if a.starts_with("stops: ") { 7 } else { 0 });
                let a = match a.split_once(": ") {
                    Some((at, rest))
                        if at.rsplit_once(':').is_some_and(|(_, n)| {
                            !n.is_empty() && n.bytes().all(|b| b.is_ascii_digit())
                        }) =>
                    {
                        rest
                    }
                    _ => a,
                };
                format!("{q} = {stops}{a}")
            }
            None => line.to_string(),
        })
        .collect();
    // What the stand-in says after Roblox's last answer is as wrong as what it leaves out.
    let robloxs: Vec<&str> = roblox.lines().collect();
    let differ: Vec<String> = (0..robloxs.len().max(answers.len()))
        .map(|i| {
            let ours = answers.get(i).map_or("(nothing)", String::as_str);
            (robloxs.get(i).copied().unwrap_or("(nothing)"), ours)
        })
        .filter(|(r, s)| r != s)
        .map(|(r, s)| format!("Roblox:   {r}\nstand-in: {s}"))
        .collect();
    assert!(
        differ.is_empty(),
        "the stand-in answers otherwise than Roblox did:\n{}",
        differ.join("\n")
    );
}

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
//! The cases run on every core. The tests in `LONG` run only with
//! RIVET_LONG=1, as main's checks do, or with their game's folder in it, and
//! then at -O1 alone: at every level with RIVET_LONG=every, once a day. With
//! RIVET_QUICK=1, as in a pull request, a game RIVET_LONG doesn't name runs
//! at -O1 alone too. With RIVET_GAMES=farm,crypt no other game runs at all,
//! as in a pull request that changes only those (tools/needed.sh).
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

/// The tests that take a quarter of a minute or more: each game's folder, the
/// file, and the test's name. They run on main with RIVET_LONG=1, and in a
/// pull request that changes their game, whose folder RIVET_LONG then names.
const LONG: [(&str, &str, &str); 24] = [
    (
        "crypt",
        "played.rivet",
        "three friends go down, and forty come",
    ),
    (
        "crypt",
        "played.rivet",
        "a part stands wherever the map has a wall",
    ),
    (
        "evening",
        "begun.rivet",
        "the first words say when the squad leaves, and stay until they were seen",
    ),
    (
        "evening",
        "lived.rivet",
        "the plug pulled at each write of a death: whoever was told is dead for good",
    ),
    ("evening", "lived.rivet", "a server that ends hurts nobody"),
    (
        "evening",
        "dug.rivet",
        "a row of sandbags stops a bullet, and lies there the next evening",
    ),
    (
        "evening",
        "dug.rivet",
        "a squad of programs digs in where it stops, and lays no more than its rows",
    ),
    (
        "evening",
        "ridden.rivet",
        "the truck waits for the player, and leaves when they sit",
    ),
    (
        "evening",
        "ridden.rivet",
        "the farm is taken and held, they come back for it twice, and then it all begins again",
    ),
    (
        "evening",
        "taught.rivet",
        "a recruit learns the map, the squad, the breath and the truck in any order, and is told of none twice",
    ),
    (
        "evening",
        "ways.rivet",
        "every place can be walked to from the camp, and every spot in it",
    ),
    (
        "evening",
        "lived.rivet",
        "while the store fails nobody is told of a death, and then they are dead",
    ),
    (
        "road",
        "friends.rivet",
        "the car stops for the driver who gets out at speed, and waits until the crew drives on",
    ),
    (
        "evening",
        "cared.rivet",
        "a player who dies is somebody else minutes later, and knows nothing",
    ),
    (
        "evening",
        "cared.rivet",
        "a squad far from the camp gets its recruit by truck",
    ),
    (
        "evening",
        "driven.rivet",
        "a player drives it, gets off, and it stands where they left it",
    ),
    (
        "evening",
        "driven.rivet",
        "a program drives it over the bridge, turns round and comes back",
    ),
    (
        "farm",
        "played.rivet",
        "eight players fight among twelve bots",
    ),
    ("farm", "played.rivet", "two players fight among the bots"),
    (
        "road",
        "played.rivet",
        "Ana drives, Ben turns the turret and Cleo looks out, over the ruts and through the ford",
    ),
    (
        "road",
        "shot.rivet",
        "at 100 ms a shell hits what the gunner's screen had in its way, while both drive",
    ),
    (
        "road",
        "walked.rivet",
        "two men stand still in the bed of a truck on a rough road, for whoever looks",
    ),
    (
        "salient",
        "played.rivet",
        "a full server of 200 fights over every point",
    ),
    (
        "frontier",
        "scale.rivet",
        "each player is sent what they see of 1,600 units at war, by Rivet and by hand",
    ),
];

/// The game in `examples/` that the program in `path` belongs to.
fn game_of(path: &Path) -> Option<String> {
    let inside = path.strip_prefix(repo().join("examples")).ok()?;
    Some(inside.iter().next()?.to_string_lossy().into_owned())
}

/// Whether the long tests of `game` run: RIVET_LONG=1 runs every game's, and
/// `RIVET_LONG=farm,crypt` those two's.
fn runs_long(game: &str) -> bool {
    let long = std::env::var("RIVET_LONG").unwrap_or_default();
    long == "1" || long == "every" || long.split([',', ' ', '\n']).any(|g| g == game)
}

/// Whether the tests of the program in `path` run at `level`, and then
/// whether its long ones do: -O1 is what a game is built with, and a game
/// plays its tests anew at each level.
fn runs_at(path: &Path, level: Level) -> Option<bool> {
    let set = |name: &str, to: &str| std::env::var(name).is_ok_and(|v| v == to);
    let Some(game) = game_of(path) else {
        return Some(false);
    };
    let long = runs_long(&game);
    if level == Level::O1 {
        return Some(long);
    }
    let quick = set("RIVET_QUICK", "1") && !long;
    (!quick).then(|| long && set("RIVET_LONG", "every"))
}

/// `loaded`, without the long tests unless `long`: their lines are left
/// empty, so every other line keeps its number.
fn loaded_for_tests(path: &Path, long: bool) -> SourceFile {
    let dir = path.parent().unwrap();
    let mut given: std::collections::HashMap<String, String> = Default::default();
    if path.ends_with("main.rivet") {
        for (game, file, test) in LONG {
            if long || dir != repo().join("examples").join(game) {
                continue;
            }
            let text = given
                .remove(file)
                .unwrap_or_else(|| std::fs::read_to_string(dir.join(file)).unwrap());
            let start = text
                .find(&format!("\ntest(\"{test}\") {{\n"))
                .unwrap_or_else(|| panic!("{game}/{file} has no test \"{test}\""));
            let end = start + text[start..].find("\n}\n").unwrap() + 2;
            let lines = "\n".repeat(text[start..end].matches('\n').count());
            given.insert(
                file.to_string(),
                format!("{}{lines}{}", &text[..start], &text[end..]),
            );
        }
    }
    if given.is_empty() {
        return loaded(path).unwrap();
    }
    rivet::project::load_with(dir, &given).unwrap_or_else(|e| panic!("{}", e.render()))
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
    /// Its warnings, as `rivet check` shows them.
    warnings: String,
    /// Whether it holds a `test`.
    tests: bool,
}

/// Compiles and runs one file at one level, or gives its errors. A program
/// that uses Roblox is not run, but its Luau must compile in Luau's compiler.
fn outcome(path: &Path, level: Level, scratch: &Path) -> Result<Outcome, String> {
    let file = loaded(path)?;
    let sides =
        rivet::compile_sides(&file, level).map_err(|d| rivet::diag::render_all(&d, &file))?;
    let warnings = rivet::diag::render_all(&sides.warnings, &file);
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
            warnings,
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
        warnings,
        tests,
    })
}

/// The lines of `compiler/src/runtime.rs`, without their indent, and the
/// names of its functions.
struct Runtime {
    lines: std::collections::HashSet<String>,
    functions: std::collections::HashSet<String>,
}

impl Runtime {
    fn read() -> Runtime {
        let text = std::fs::read_to_string(repo().join("compiler/src/runtime.rs")).unwrap();
        let mut runtime = Runtime {
            lines: Default::default(),
            functions: Default::default(),
        };
        for line in text.lines() {
            // The first and last lines of a string share theirs with Rust, and
            // `@fields ` before a line says which programs get it.
            let line = line.split_once("#\"").map_or(line, |(_, l)| l);
            let line = line.split_once("\"#").map_or(line, |(l, _)| l).trim();
            let line = match line.split_once(' ') {
                Some((mark, l)) if mark.starts_with('@') && mark != "@native" => l.trim(),
                _ => line,
            };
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
        let results: Vec<_> = Level::ALL
            .iter()
            .map(|&l| (l, outcome(path, l, &scratch)))
            .collect();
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
                    warnings,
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
                                expect(&warn_file, warnings, failures, "warnings");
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
    let (ran, failures) = on_all(&cases(), |path, failures| {
        if path.with_extension("err").exists() {
            return false;
        }
        let mut first: Option<String> = None;
        for &level in &Level::ALL {
            let Some(long) = runs_at(path, level) else {
                continue;
            };
            let file = loaded_for_tests(path, long);
            let mut plan = match rivet::plan_tests(&file, level, false) {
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
                std::fs::write(&script, rivet::tests::task_script(module, 0, true)).unwrap();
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
                let client = rivet::compile_test_sides(&file, level).ok().unwrap().client;
                let sides = rivet::standin::Sides {
                    client: client.as_ref(),
                    ..Default::default()
                };
                let ran = rivet::standin::run_with(module, Some(&sides), names, &luau_binary());
                ran.unwrap().0
            });
            let mut outcomes = rivet::tests::merge(&plan.program, &plan.reach, off, on);
            // What a player's side lacks there is said first.
            let lacks = plan.roblox.as_ref().map(|(module, _)| {
                rivet::standin::lacks(&plan.program, module, &file, &luau_binary()).unwrap()
            });
            let lacks = lacks.unwrap_or_default();
            let mut report = format!("{lacks}{}", rivet::tests::report(&outcomes));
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
            // The levels are held to each other by the tests that run at each.
            if long && runs_at(path, Level::O0) == Some(false) {
                outcomes.retain(|o| LONG.iter().all(|(_, _, test)| *test != o.name));
                report = format!("{lacks}{}", rivet::tests::report(&outcomes));
            }
            match &first {
                None => first = Some(report),
                Some(f) if *f != report => failures.push(format!(
                    "{}: its tests report differently at {} (hard limit 1)",
                    path.display(),
                    level.name()
                )),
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
        let mut reports = Vec::new();
        for level in [Level::O0, Level::O1] {
            let Ok(Some((module, names))) = rivet::compile_stories(&file, level) else {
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

fn answers_as_roblox_did(name: &str) {
    let read =
        |end| std::fs::read_to_string(repo().join(format!("tests/standin/{name}.{end}"))).unwrap();
    let (probe, roblox) = (read("luau"), read("roblox"));
    let out = rivet::standin::run_file(&probe, &luau_binary()).unwrap();
    // Where an error was raised names a different file on each side.
    let answers: Vec<String> = out
        .lines()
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
    let differ: Vec<String> = roblox
        .lines()
        .zip(
            answers
                .iter()
                .map(String::as_str)
                .chain(std::iter::repeat("(nothing)")),
        )
        .filter(|(r, s)| r != s)
        .map(|(r, s)| format!("Roblox:   {r}\nstand-in: {s}"))
        .collect();
    assert!(
        differ.is_empty(),
        "the stand-in answers otherwise than Roblox did:\n{}",
        differ.join("\n")
    );
}

//! The Rivet compiler. compiler/README.md lays out the stages:
//!
//! source → syntax tree (`syntax`) → typed program (`check`, `typed`,
//! `follow`)
//! → optimizer (`optimize`, `effects`) → where values live (`storage`)
//! → Luau and line map (`luau`, `linemap`)
//! → build folder and place (`project`, `place`), and Roblox Archives
//! (`archive`).

pub mod again;
pub mod archive;
pub mod assets;
pub mod attributes;
pub mod board;
pub mod changes;
pub mod check;
pub mod cloud;
pub mod codes;
pub mod convert;
pub mod cores;
pub mod data;
pub mod debug;
pub mod dev;
pub mod diag;
pub mod doc;
pub mod editor;
pub mod effects;
pub mod fast;
pub mod fix;
pub mod follow;
pub mod framework;
pub mod goes;
pub mod inline;
pub mod json;
pub mod linemap;
pub mod lints;
pub mod lists;
pub mod luau;
pub mod modules;
pub mod name;
pub mod names;
pub mod native;
pub mod next;
pub mod numbers;
pub mod on_client;
pub mod opening;
pub mod optimize;
pub mod order;
pub mod packages;
pub mod place;
pub mod plugin;
pub mod products;
pub mod profile;
pub mod project;
pub mod proofs;
pub mod publish;
pub mod random;
pub mod ranges;
pub mod repl;
pub mod roblox;
pub mod runtime;
pub mod saves;
pub mod servers;
pub mod setup;
pub mod share;
pub mod source;
pub mod standin;
pub mod storage;
pub mod studio;
pub mod sync;
pub mod syntax;
pub mod tests;
pub mod text;
pub mod traps;
pub mod tune;
pub mod typed;
pub mod types;
pub mod update;
pub mod uses;
pub mod version;
pub mod waits;

use diag::Diagnostic;
use optimize::Level;
use source::SourceFile;

/// One Rivet file to Luau: the server's module. On a mistake, every error
/// found, in source order.
pub fn compile(file: &SourceFile, level: Level) -> Result<luau::Luau, Vec<Diagnostic>> {
    compile_sides(file, level).map(|s| s.server)
}

/// The Luau of each side of one Rivet file.
pub struct Sides {
    pub server: luau::Luau,
    /// Each player's client's module, when any of the file runs there.
    pub client: Option<luau::Luau>,
    /// What the lints found (`lints.rs`): code that checks, and is likely a
    /// mistake. The Luau is written all the same.
    pub warnings: Vec<Diagnostic>,
    /// Each saved struct's data store and its name, which a build keeps in
    /// saves.lock (`saves.rs`).
    pub saves: Vec<(String, String)>,
    /// In a play build, the numbers `rivet dev` can change while a match
    /// runs, and the name of the code around them (`numbers::code`).
    pub numbers: Vec<numbers::Number>,
    pub code: String,
    /// Its asset structs' models, each where its code finds it.
    pub models: Vec<project::Kept>,
}

/// One Rivet file to the Luau of each side.
pub fn compile_sides(file: &SourceFile, level: Level) -> Result<Sides, Vec<Diagnostic>> {
    deep(|| roblox::with(file.api().as_deref(), || compile_sides_now(file, level)))
}

/// The mistakes that show only in the Luau of `program`, which the editor has
/// checked and found no other in.
pub(crate) fn past_checks(
    mut program: typed::Program,
    file: &SourceFile,
) -> Result<(), Vec<Diagnostic>> {
    deep(|| {
        roblox::with(file.api().as_deref(), || {
            given_ids(&mut program, file);
            written(ready(program, file), file, Level::O1).map(drop)
        })
    })
}

/// Room for code nested deep: Rivet reads, checks and writes an expression
/// by recursion, so a sum of 5,000 terms is 5,000 calls deep, past the 2 MB a
/// thread has by default, and the 1 MB of a main thread on Windows.
const STACK: usize = 256 << 20;

/// Runs `f` on a thread with `STACK` of room, and waits for it. WebAssembly,
/// the playground's, has no threads: there `f` runs where it is.
#[cfg(target_arch = "wasm32")]
pub fn deep<T: Send>(f: impl FnOnce() -> T + Send) -> T {
    f()
}

/// Runs `f` on a thread with `STACK` of room, and waits for it.
#[cfg(not(target_arch = "wasm32"))]
pub fn deep<T: Send>(f: impl FnOnce() -> T + Send) -> T {
    std::thread::scope(|scope| {
        let thread = std::thread::Builder::new()
            .name("rivet".into())
            .stack_size(STACK)
            .spawn_scoped(scope, f)
            .expect("a thread for the compiler");
        match thread.join() {
            Ok(v) => v,
            Err(e) => std::panic::resume_unwind(e),
        }
    })
}

/// Runs two parts of the work side by side, and waits for both.
pub(crate) fn both<A, B: Send>(a: impl FnOnce() -> A, b: impl FnOnce() -> B + Send) -> (A, B) {
    #[cfg(target_arch = "wasm32")]
    return (a(), b());
    #[cfg(not(target_arch = "wasm32"))]
    std::thread::scope(|scope| {
        let other = std::thread::Builder::new()
            .name("rivet".into())
            .stack_size(STACK)
            .spawn_scoped(scope, roblox::carried(b))
            .expect("a thread for the compiler");
        let a = a();
        match other.join() {
            Ok(b) => (a, b),
            Err(e) => std::panic::resume_unwind(e),
        }
    })
}

/// `f` of each, worked out on a few threads: a large game has 100 files and
/// names 200 more, and reading them one after another took a fifth of its
/// check.
pub(crate) fn side_by_side<T: Sync, U: Send>(all: &[T], f: impl Fn(&T) -> U + Sync) -> Vec<U> {
    const THREADS: usize = 4;
    if cfg!(target_arch = "wasm32") || all.len() < THREADS {
        return all.iter().map(f).collect();
    }
    // Each takes the next that nobody has, so that one large file holds up
    // only its own thread.
    let next = std::sync::atomic::AtomicUsize::new(0);
    let work = || {
        let mut mine = Vec::new();
        loop {
            let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            let Some(x) = all.get(i) else { return mine };
            mine.push((i, f(x)));
        }
    };
    let mut done: Vec<(usize, U)> = std::thread::scope(|scope| {
        let thread = || std::thread::Builder::new().stack_size(STACK);
        let threads: Vec<_> = (0..THREADS)
            .map(|_| thread().spawn_scoped(scope, work).expect("a thread"))
            .collect();
        let done = threads.into_iter().flat_map(|t| match t.join() {
            Ok(mine) => mine,
            Err(e) => std::panic::resume_unwind(e),
        });
        done.collect()
    });
    done.sort_by_key(|(i, _)| *i);
    done.into_iter().map(|(_, u)| u).collect()
}

fn compile_sides_now(file: &SourceFile, level: Level) -> Result<Sides, Vec<Diagnostic>> {
    let found = Found::new(file)?;
    // The lints read the program as it was found, beside the rest.
    let program = found.program.clone();
    let (sides, warnings) = both(
        || written(ready(program, file), file, level),
        || found.warnings(file),
    );
    sides.map(|s| Sides { warnings, ..s })
}

/// The first line of a client's module.
fn client_header(file: &SourceFile, level: Level) -> String {
    format!(
        "-- Written by Rivet from {}, the client's part, at {}. Edit the Rivet file, not this one.",
        file.name,
        level.name()
    )
}

/// The Luau of a program with no errors, its warnings still to come.
fn written(
    mut program: typed::Program,
    file: &SourceFile,
    level: Level,
) -> Result<Sides, Vec<Diagnostic>> {
    tests::leave_out_remotes(&mut program);
    let theirs = luau::has_client(&program)
        .then(|| on_client::left_out(&program))
        .flatten();
    let made = |p: typed::Program| optimize::optimize(p, level);
    // What a client runs where the server alone does more, optimized by
    // itself: no read of the server's is moved out of its block.
    let ((program, storage), mut theirs) = match theirs {
        Some(theirs) => {
            let (all, theirs) = both(|| made(program), || made(theirs));
            (all, Some(theirs))
        }
        None => (made(program), None),
    };
    if let Some((p, _)) = &mut theirs {
        p.bounds = Some(ranges::int_fields(&program));
    }
    let header = format!(
        "-- Written by Rivet from {} at {}. Edit the Rivet file, not this one.",
        file.name,
        level.name()
    );
    let (mut server, mut client) = both(
        || luau::write_side(&program, &storage, file, &header, luau::Side::Server),
        || {
            let (p, storage) = theirs
                .as_ref()
                .map_or((&program, &storage), |(p, s)| (p, s));
            let header = client_header(file, level);
            luau::has_client(&program)
                .then(|| luau::write_side(p, storage, file, &header, luau::Side::Client))
        },
    );
    past_limits(std::iter::once(&mut server).chain(client.as_mut()))?;
    let code = (!program.numbers.is_empty()).then(|| {
        let texts: Vec<&str> = std::iter::once(&server)
            .chain(client.as_ref())
            .map(|l| l.text.as_str())
            .collect();
        numbers::code(&texts)
    });
    if let Some(code) = &code {
        for side in std::iter::once(&mut server).chain(client.as_mut()) {
            side.text = side.text.replacen(numbers::CODE, code, 1);
        }
    }
    Ok(Sides {
        server,
        client,
        warnings: Vec::new(),
        models: assets::models(&program, file),
        saves: saves::of(&program),
        numbers: program.numbers,
        code: code.unwrap_or_default(),
    })
}

/// The client's module with the program's stories (`luau::write_stories`),
/// and their names in order, or those with `only` in their name; `None` when
/// there are none.
pub fn compile_stories(
    file: &SourceFile,
    level: Level,
    only: Option<&str>,
) -> Result<Option<(luau::Luau, Vec<String>)>, Vec<Diagnostic>> {
    Checked::new(file)?.stories(level, only)
}

/// A REPL session's program at `-O0`, the Rivet as written, and its
/// server's Luau (`repl.rs`): its warnings are left out, since a session is
/// lines tried, not a game.
pub fn compile_repl(file: &SourceFile) -> Result<(typed::Program, luau::Luau), Vec<Diagnostic>> {
    deep(|| {
        roblox::with(file.api().as_deref(), || {
            let (program, _) = checked(file)?;
            let (program, storage) = optimize::optimize(program, Level::O0);
            let header = "-- Written by Rivet from the REPL. Edit the Rivet, not this.";
            let mut server = luau::write_side(&program, &storage, file, header, luau::Side::Server);
            past_limits(std::iter::once(&mut server))?;
            Ok((program, server))
        })
    })
}

/// Where the Luau written still passes one of Luau's limits, Roblox would
/// refuse the script: each place is an error, in source order.
fn past_limits<'a>(
    modules: impl Iterator<Item = &'a mut luau::Luau>,
) -> Result<(), Vec<Diagnostic>> {
    let mut past: Vec<Diagnostic> = modules.flat_map(|m| std::mem::take(&mut m.past)).collect();
    if past.is_empty() {
        return Ok(());
    }
    past.sort_by_key(|d| (d.span.start, d.span.end));
    past.dedup_by_key(|d| d.span.start);
    Err(past)
}

/// A program's warnings, as `rivet check` lists them: its errors when it
/// has any, else what the lints found.
pub fn warnings(file: &SourceFile) -> Result<Vec<Diagnostic>, Vec<Diagnostic>> {
    roblox::with(file.api().as_deref(), || checked(file).map(|(_, w)| w))
}

/// The developer products a game declares, in the order written: what
/// `rivet products` makes on Roblox.
pub fn products(file: &SourceFile) -> Result<Vec<typed::Product>, Vec<Diagnostic>> {
    deep(|| {
        roblox::with(file.api().as_deref(), || {
            checked(file).map(|(p, _)| p.fns.into_iter().filter_map(|f| f.product).collect())
        })
    })
}

/// The typed program, as the checker gives it, before any optimization
/// level: what `rivet data` reads a game's saved structs from.
pub fn typed_program(file: &SourceFile) -> Result<typed::Program, Vec<Diagnostic>> {
    deep(|| roblox::with(file.api().as_deref(), || checked(file).map(|(p, _)| p)))
}

/// Every mistake of a program some of whose files were repaired, by place,
/// and its files as they were written. `None` when what is left of them
/// can't be read either.
pub fn mistakes(
    file: SourceFile,
    repairs: &[editor::repair::InPart],
) -> Option<(Vec<Diagnostic>, SourceFile)> {
    let api = file.api();
    deep(|| {
        roblox::with(api.as_deref(), || {
            let a = editor::analysis::analyze_broken(file, repairs, None);
            (a.parsed && !a.diags.is_empty()).then_some((a.diags, a.file))
        })
    })
}

/// The mistakes of a file alone that doesn't parse: `first`, where the
/// parser stopped, and those that are sure in the rest of it.
fn all_mistakes(file: &SourceFile, first: Diagnostic) -> Vec<Diagnostic> {
    if file.parts.len() > 1 || file.packages.is_some() {
        return vec![first];
    }
    let Some(r) = editor::repair::repair(&file.text) else {
        return vec![first];
    };
    // Read again as a file alone, since what it uses of the framework is
    // known only once it parses; those files come before it.
    let whole = SourceFile::alone(file.name.clone(), r.text.clone());
    let part = whole.parts.len() - 1;
    let base = whole.parts[part].start;
    let Some((diags, _)) = mistakes(whole, &[(part, file.text.clone(), r)]) else {
        return vec![first];
    };
    let to = |s: source::Span| source::Span {
        start: s.start - base,
        end: s.end - base,
    };
    diags
        .into_iter()
        .filter(|d| d.span.start >= base)
        .map(|d| d.moved(to))
        .collect()
}

/// The typed program, and what the lints found in it.
fn checked(file: &SourceFile) -> Result<(typed::Program, Vec<Diagnostic>), Vec<Diagnostic>> {
    let found = Found::new(file)?;
    let warnings = found.warnings(file);
    Ok((ready(found.program, file), warnings))
}

/// What the checker makes of a file with no errors.
struct Found {
    tree: syntax::tree::Tree,
    program: typed::Program,
    names: names::Names,
}

impl Found {
    fn new(file: &SourceFile) -> Result<Found, Vec<Diagnostic>> {
        let tree = match syntax::parse(&file.text) {
            Ok(tree) => tree,
            Err(d) => return Err(all_mistakes(file, d)),
        };
        let (mut program, mut diags, names) = assets::found::with(file.found.as_ref(), || {
            check::check_names(&tree, &file.parts, None)
        });
        if file.api().is_some_and(|p| p.plugin) {
            diags.extend(plugin::mistakes(&tree));
        }
        // A saved struct an earlier build had, whose saves none keeps now.
        diags.extend(saves::lost(&program, &names, file));
        editor::cases::tell(&mut diags, &tree, &program, &names, file);
        if !diags.is_empty() {
            return Err(diags);
        }
        given_ids(&mut program, file);
        Ok(Found {
            tree,
            program,
            names,
        })
    }

    /// What the lints find. They read the program as the checker gave it,
    /// before any optimization level, so every level gives the same warnings.
    fn warnings(&self, file: &SourceFile) -> Vec<Diagnostic> {
        lints::lint(&self.tree, &self.program, &self.names, file)
    }
}

/// Gives what Roblox knows by an id the id it has.
fn given_ids(program: &mut typed::Program, file: &SourceFile) {
    // Each developer product's id, where `rivet products` made it.
    for f in program.fns.iter_mut() {
        if let Some(p) = &mut f.product {
            p.id = file.products.get(&p.name).copied();
        }
    }
    // Each `@file` asset takes its id from `assets.lock`; in `rivet dev`'s
    // build, one not uploaded yet is its copy in Studio's content folder.
    for item in program.assets.iter_mut().flat_map(|d| d.items.iter_mut()) {
        let Some(f) = &item.file else { continue };
        if let Some(id) = file.assets.get(f) {
            item.id = id.clone();
        } else if let Some(folder) = &file.in_studio {
            item.id = format!("rbxasset://{folder}/{}", assets::in_content(f));
        }
    }
}

/// A checked program as every later stage reads it.
fn ready(mut program: typed::Program, file: &SourceFile) -> typed::Program {
    if file.dir.as_deref().is_some_and(|d| !project::own_luau(d)) {
        program.closed = program.exports.drain(..).map(|e| e.path).collect();
    }
    program.erase_distinct();
    program.carry();
    numbers::ready(&mut program, file);
    program
}

/// Every test of a program, and the modules that run them: the tests off
/// Roblox and what they reach, and the game with its tests on Roblox.
pub struct TestPlan {
    pub program: typed::Program,
    pub reach: tests::Reach,
    /// The tests that run off Roblox; `None` when none does.
    pub off: Option<luau::Luau>,
    /// The game with its tests on Roblox, with their names in order; `None`
    /// when none runs there.
    pub roblox: Option<(luau::Luau, Vec<String>)>,
    /// What each player who joins one of those runs, where somebody asked
    /// for it (`Checked::tests`, `played_tests`) and the game has such a side.
    /// It is made with the tests: both sides pack an int in the bytes that its
    /// bounds need, and what else is compiled changes those.
    pub client: Option<luau::Luau>,
    /// The program's warnings, which never stop its tests.
    pub warnings: Vec<Diagnostic>,
    /// Its asset structs' models.
    models: Vec<project::Kept>,
}

impl TestPlan {
    /// Puts what the game in `dir` keeps of its place (`project::kept`) in
    /// the world its tests on Roblox start in, as in the place it builds.
    pub fn keep(&mut self, dir: &std::path::Path) -> Result<(), String> {
        if let Some((module, _)) = &mut self.roblox {
            module.kept = project::kept(dir)?;
            module.kept.append(&mut self.models);
            module.authority = project::place_settings(dir)?;
        }
        Ok(())
    }
}

/// The program's tests, ready to run; `None` when it has none.
pub fn plan_tests(
    file: &SourceFile,
    level: Level,
    coverage: bool,
) -> Result<Option<TestPlan>, Vec<Diagnostic>> {
    plan_tests_of(file, level, coverage, None)
}

/// `plan_tests`, of the tests and benches that `only` names: those with it in
/// their name, or in the file it names (`tests::keep_only`).
pub fn plan_tests_of(
    file: &SourceFile,
    level: Level,
    coverage: bool,
    only: Option<&str>,
) -> Result<Option<TestPlan>, Vec<Diagnostic>> {
    Checked::new(file)?.plan(level, coverage, only, false)
}

/// `plan_tests_of`, with what each player who joins runs.
pub fn played_tests(
    file: &SourceFile,
    level: Level,
    only: Option<&str>,
) -> Result<Option<TestPlan>, Vec<Diagnostic>> {
    Checked::new(file)?.tests(level, false, only)
}

/// A program without mistakes, read and checked once for all that is made of it. `rivet test` checked a game three times
/// side by side, for its stories, its tests and its players, which was half of what one test took.
pub struct Checked<'a> {
    file: &'a SourceFile,
    found: Found,
    /// The program that was found, as every later stage reads it.
    program: typed::Program,
}

impl<'a> Checked<'a> {
    pub fn new(file: &'a SourceFile) -> Result<Checked<'a>, Vec<Diagnostic>> {
        let found = in_deep(file, || Found::new(file))?;
        let program = in_deep(file, || ready(found.program.clone(), file));
        Ok(Checked {
            file,
            found,
            program,
        })
    }

    /// `compile_stories`.
    pub fn stories(
        &self,
        level: Level,
        only: Option<&str>,
    ) -> Result<Option<(luau::Luau, Vec<String>)>, Vec<Diagnostic>> {
        if self.program.stories.is_empty() {
            return Ok(None);
        }
        in_deep(self.file, || {
            stories_of(self.program.clone(), self.file, level, only)
        })
    }

    /// `plan_tests_of`, with what each player who joins runs.
    pub fn tests(
        &self,
        level: Level,
        coverage: bool,
        only: Option<&str>,
    ) -> Result<Option<TestPlan>, Vec<Diagnostic>> {
        self.plan(level, coverage, only, true)
    }

    fn plan(
        &self,
        level: Level,
        coverage: bool,
        only: Option<&str>,
        players: bool,
    ) -> Result<Option<TestPlan>, Vec<Diagnostic>> {
        in_deep(self.file, || {
            let program = self.program.clone();
            let (plan, warnings) = both(
                || tests_of(program, self.file, level, coverage, only, players),
                || self.found.warnings(self.file),
            );
            Ok(plan?.map(|p| TestPlan { warnings, ..p }))
        })
    }

    /// `compile_sides`, with no warnings in it.
    pub fn sides(&self, level: Level) -> Result<Sides, Vec<Diagnostic>> {
        in_deep(self.file, || {
            written(self.program.clone(), self.file, level)
        })
    }

    /// What the lints found, the same at every level.
    pub fn warnings(&self) -> Vec<Diagnostic> {
        in_deep(self.file, || self.found.warnings(self.file))
    }
}

/// `f` with room for code nested deep, where Roblox is as the file's packages have it.
fn in_deep<T: Send>(file: &SourceFile, f: impl FnOnce() -> T + Send) -> T {
    deep(|| roblox::with(file.api().as_deref(), f))
}

fn stories_of(
    mut program: typed::Program,
    file: &SourceFile,
    level: Level,
    only: Option<&str>,
) -> Result<Option<(luau::Luau, Vec<String>)>, Vec<Diagnostic>> {
    if let Some(only) = only {
        tests::keep_stories(&mut program, only);
    }
    if program.stories.is_empty() {
        return Ok(None);
    }
    let program = on_client::left_out(&program).unwrap_or(program);
    let (program, storage) = optimize::optimize(program, level);
    let header = format!(
        "-- Written by Rivet from {}'s stories at {}. Edit the Rivet file, not this one.",
        file.name,
        level.name()
    );
    let mut module = luau::write_stories(&program, &storage, file, &header);
    if let Some(p) = &file.packages {
        module.beside = p.layout.test_files.clone();
    }
    past_limits(std::iter::once(&mut module))?;
    let names = program
        .stories
        .iter()
        .filter_map(|&f| program.fns[f as usize].test.clone())
        .collect();
    Ok(Some((module, names)))
}

/// A program's tests, its warnings still to come. With `players`, what each
/// one who joins runs too.
fn tests_of(
    mut program: typed::Program,
    file: &SourceFile,
    level: Level,
    coverage: bool,
    only: Option<&str>,
    players: bool,
) -> Result<Option<TestPlan>, Vec<Diagnostic>> {
    if let Some(only) = only {
        tests::keep_only(&mut program, file, only);
    }
    let tested = |(i, f): (usize, &typed::Function)| {
        f.test.is_some() && !program.stories.contains(&(i as typed::FnId))
    };
    if !program.fns.iter().enumerate().any(tested) {
        return Ok(None);
    }
    program.counted = coverage;
    let theirs = (players && luau::has_client(&program))
        .then(|| on_client::left_out(&program).unwrap_or_else(|| program.clone()));
    tests::guard_lines(&mut program);
    let ((program, storage), theirs) = both(
        || optimize::optimize(program, level),
        || theirs.map(|p| optimize::optimize(p, level)),
    );
    let mut reach = tests::reach(&program, file);
    if coverage {
        tests::testable(&program, file, &mut reach);
    }
    let all = program
        .fns
        .iter()
        .enumerate()
        .filter(|(i, f)| f.test.is_some() && !program.stories.contains(&(*i as typed::FnId)))
        .count();
    let on_roblox = !reach.roblox.is_empty();
    let off = || {
        let header = format!(
            "-- Written by Rivet from {}'s tests at {}. Edit the Rivet file, not this one.",
            file.name,
            level.name()
        );
        let mut module = luau::write_tests(&program, &storage, file, &header, &reach);
        if let Some(p) = &file.packages {
            module.beside = p.layout.test_files.clone();
        }
        module
    };
    let roblox = || {
        let header = format!(
            "-- Written by Rivet from {} and its tests on Roblox at {}. Edit the Rivet file, not this one.",
            file.name,
            level.name()
        );
        let mut on = reach.clone();
        on.on_roblox = true;
        let names = program
            .fns
            .iter()
            .enumerate()
            .filter(|(f, _)| on.roblox.iter().any(|(g, _)| *g as usize == *f))
            .filter_map(|(_, d)| d.test.clone())
            .collect();
        let mut module = luau::write_roblox_tests(&program, &storage, file, &header, &on);
        if let Some(p) = &file.packages {
            module.packages = p.layout.server.clone();
            module.beside = p.layout.test_files.clone();
        }
        (module, names)
    };
    let client = || {
        // Tests that nobody joins have no player whose side runs.
        let (mut p, storage) = theirs.filter(|(p, _)| on_roblox && luau::has_client(p))?;
        p.bounds = Some(ranges::int_fields(&program));
        let header = client_header(file, level);
        Some(luau::write_side(
            &p,
            &storage,
            file,
            &header,
            luau::Side::Client,
        ))
    };
    let ((mut off, mut roblox), mut client) = both(
        || {
            both(
                || (all > reach.roblox.len()).then(off),
                || on_roblox.then(roblox),
            )
        },
        client,
    );
    let models = assets::models(&program, file);
    let on = roblox.iter_mut().map(|(m, _)| m);
    past_limits(off.iter_mut().chain(on).chain(client.as_mut()))?;
    Ok(Some(TestPlan {
        program,
        reach,
        off,
        roblox,
        client,
        warnings: Vec::new(),
        models,
    }))
}

/// The program and its tests' module for `rivet debug`: at -O0, each
/// statement and last value of the tests off Roblox, and of what they reach,
/// a place it can stop. `None` when no test runs off Roblox.
pub fn debug_tests(
    file: &SourceFile,
) -> Result<Option<(typed::Program, luau::Luau)>, Vec<Diagnostic>> {
    deep(|| {
        roblox::with(file.api().as_deref(), || {
            let (mut program, _) = checked(file)?;
            tests::guard_lines(&mut program);
            let (program, storage) = optimize::optimize(program, Level::O0);
            let mut reach = tests::reach(&program, file);
            reach.debug = true;
            let all = program.fns.iter().filter(|f| f.test.is_some()).count();
            if all == reach.roblox.len() {
                return Ok(None);
            }
            let header = format!(
                "-- Written by Rivet from {}'s tests for rivet debug. Edit the Rivet file, not this one.",
                file.name
            );
            let mut module = luau::write_tests(&program, &storage, file, &header, &reach);
            // Luau leaves a native function's callers out of `debug.info`.
            module.text = tests::uninlined(&module.text);
            if let Some(p) = &file.packages {
                module.beside = p.layout.test_files.clone();
            }
            past_limits(std::iter::once(&mut module))?;
            Ok(Some((program, module)))
        })
    })
}

/// The module `rivet test` runs on Luau's own runtime: the program's tests
/// and what they reach. `None` when the program has no tests that run off
/// Roblox.
pub fn compile_tests(
    file: &SourceFile,
    level: Level,
) -> Result<Option<luau::Luau>, Vec<Diagnostic>> {
    compile_tests_with(file, level, false)
}

/// `compile_tests`, and with `coverage`, every other function that can run
/// off Roblox too, so that `rivet test --coverage` counts its lines.
pub fn compile_tests_with(
    file: &SourceFile,
    level: Level,
    coverage: bool,
) -> Result<Option<luau::Luau>, Vec<Diagnostic>> {
    Ok(plan_tests(file, level, coverage)?.and_then(|p| p.off))
}

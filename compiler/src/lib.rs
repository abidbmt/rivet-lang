//! The Rivet compiler. compiler/README.md lays out the stages:
//!
//! source → syntax tree (`syntax`) → typed program (`check`, `typed`,
//! `follow`)
//! → optimizer (`optimize`, `effects`) → where values live (`storage`)
//! → Luau and line map (`luau`, `linemap`)
//! → build folder and place (`project`, `place`), and Roblox Archives
//! (`archive`).

pub mod archive;
pub mod check;
pub mod cloud;
pub mod dev;
pub mod diag;
pub mod editor;
pub mod effects;
pub mod entities;
pub mod follow;
pub mod json;
pub mod linemap;
pub mod luau;
pub mod names;
pub mod optimize;
pub mod packages;
pub mod place;
pub mod profile;
pub mod project;
pub mod publish;
pub mod roblox;
pub mod runtime;
pub mod share;
pub mod source;
pub mod storage;
pub mod syntax;
pub mod tests;
pub mod typed;
pub mod types;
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
}

/// One Rivet file to the Luau of each side.
pub fn compile_sides(file: &SourceFile, level: Level) -> Result<Sides, Vec<Diagnostic>> {
    roblox::with(file.packages.as_deref(), || compile_sides_now(file, level))
}

fn compile_sides_now(file: &SourceFile, level: Level) -> Result<Sides, Vec<Diagnostic>> {
    let program = checked(file)?;
    let program = optimize::optimize(program, level);
    // Where values live: one list per field, enum values in their struct's
    // fields. `-O0` keeps a table each, so the tests compare the two.
    let storage = match level {
        Level::O0 => storage::Storage::default(),
        Level::O1 => storage::storage(&program),
    };
    let header = |side: &str| {
        format!(
            "-- Written by Rivet from {}{side} at {}. Edit the Rivet file, not this one.",
            file.name,
            level.name()
        )
    };
    let server = luau::write_side(&program, &storage, file, &header(""), luau::Side::Server);
    let client = luau::has_client(&program).then(|| {
        luau::write_side(
            &program,
            &storage,
            file,
            &header(", the client's part,"),
            luau::Side::Client,
        )
    });
    Ok(Sides { server, client })
}

/// The typed program, with its tests checked to run off Roblox.
fn checked(file: &SourceFile) -> Result<typed::Program, Vec<Diagnostic>> {
    let tree = syntax::parse(&file.text).map_err(|d| vec![d])?;
    let program = check::check(&tree, &file.parts)?;
    let (_, diags) = tests::reach(&program, file);
    if diags.is_empty() {
        Ok(program)
    } else {
        Err(diags)
    }
}

/// The module `rivet test` runs on Luau's own runtime: the program's tests
/// and what they reach. `None` when the program has no tests.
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
    roblox::with(file.packages.as_deref(), || {
        compile_tests_now(file, level, coverage)
    })
}

fn compile_tests_now(
    file: &SourceFile,
    level: Level,
    coverage: bool,
) -> Result<Option<luau::Luau>, Vec<Diagnostic>> {
    let program = checked(file)?;
    if !program.fns.iter().any(|f| f.test.is_some()) {
        return Ok(None);
    }
    let program = optimize::optimize(program, level);
    let storage = match level {
        Level::O0 => storage::Storage::default(),
        Level::O1 => storage::storage(&program),
    };
    let (mut reach, _) = tests::reach(&program, file);
    if coverage {
        tests::testable(&program, &mut reach);
    }
    let header = format!(
        "-- Written by Rivet from {}'s tests at {}. Edit the Rivet file, not this one.",
        file.name,
        level.name()
    );
    let mut module = luau::write_tests(&program, &storage, file, &header, &reach);
    if let Some(p) = &file.packages {
        module.beside = p.layout.test_files.clone();
    }
    Ok(Some(module))
}

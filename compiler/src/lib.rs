//! The Rivet compiler. compiler/README.md lays out the stages:
//!
//! source → syntax tree (`syntax`) → typed program (`check`, `typed`)
//! → optimizer (`optimize`) → Luau and line map (`luau`, `linemap`)
//! → build folder and place (`project`, `standin`).

pub mod check;
pub mod diag;
pub mod linemap;
pub mod luau;
pub mod optimize;
pub mod project;
pub mod roblox;
pub mod source;
pub mod standin;
pub mod syntax;
pub mod typed;
pub mod types;

use diag::Diagnostic;
use optimize::Level;
use source::SourceFile;

/// One Rivet file to Luau. On a mistake, every error found, in source order.
pub fn compile(file: &SourceFile, level: Level) -> Result<luau::Luau, Vec<Diagnostic>> {
    let tree = syntax::parse(&file.text).map_err(|d| vec![d])?;
    let program = check::check(&tree)?;
    let program = optimize::optimize(program, level);
    let header = format!(
        "-- Written by Rivet from {} at {}. Edit the Rivet file, not this one.",
        file.name,
        level.name()
    );
    Ok(luau::write(&program, file, &header))
}

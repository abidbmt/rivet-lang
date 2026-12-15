//! Rivet in an editor: `rivet lsp`, the language server, and what it reads
//! from the compiler. `analysis.rs` answers from the lexer and the checker's
//! `names.rs`; `server.rs` speaks the Language Server Protocol, with messages read
//! and written by `crate::json`; `fixes.rs` makes a diagnostic's fixes into
//! edits; `outline.rs` lists what a file declares.

pub mod analysis;
pub mod fixes;
pub mod grammar;
pub mod outline;
pub mod server;
pub mod signature;

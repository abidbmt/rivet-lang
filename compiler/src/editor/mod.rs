//! Rivet in an editor: `rivet lsp`, the language server, and what it reads
//! from the compiler. `analysis.rs` answers from the lexer and the checker's
//! `names.rs`; `server.rs` speaks the Language Server Protocol, with messages read
//! and written by `crate::json`.

pub mod analysis;
pub mod grammar;
pub mod server;

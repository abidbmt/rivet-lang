//! Rivet in an editor: `rivet lsp`, the language server, and what it reads
//! from the compiler. `analysis.rs` answers from the lexer and the checker's
//! `names.rs`; `server.rs` speaks the Language Server Protocol; `json.rs`
//! reads and writes its messages.

pub mod analysis;
pub mod grammar;
pub mod json;
pub mod server;

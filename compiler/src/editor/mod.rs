//! Rivet in an editor: `rivet lsp`, the language server, and what it reads
//! from the compiler. `analysis.rs` answers from the lexer and the checker's
//! `names.rs`; `server.rs` speaks the Language Server Protocol, with messages read
//! and written by `crate::json`; `fixes.rs` makes a diagnostic's fixes into
//! edits; `outline.rs` lists what a file declares; `repair.rs` reads code half
//! written, and `mend.rs` puts the one bracket, `,` or name right that it
//! lacks; `complete.rs` says what fits at the cursor; `sides.rs` where each
//! line runs; `sent.rs` what a remote and told state send, where state changes;
//! `forms.rs` what the docs say of Rivet's own words; `cases.rs` who takes a
//! case of an enum without naming it; `library.rs` the framework's files, for a
//! jump into them.

pub mod analysis;
pub mod cases;
pub mod complete;
pub mod fixes;
pub mod forms;
pub mod grammar;
pub mod library;
pub mod mend;
pub mod outline;
pub mod repair;
pub mod sent;
pub mod server;
pub mod sides;
pub mod signature;
pub mod spot;

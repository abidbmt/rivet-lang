//! The front: Rivet text to a syntax tree, and a tree back to text.
//!
//! It reads every form in language.md, built and planned. The formal statement
//! is compiler/grammar/rivet.y; tests/syntax.rs checks that the parser reads
//! exactly its language. Nothing after the syntax tree depends on how the text
//! looked.

pub mod format;
pub mod habits;
pub mod lexer;
pub mod parser;
pub mod print;
pub mod tree;

pub use parser::{parse, parse_mended};

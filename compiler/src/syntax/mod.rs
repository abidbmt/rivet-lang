//! The front: Rivet text to a syntax tree.
//!
//! STAND-IN. The forms read here are the walking skeleton's few stand-in forms
//! (language.md, "Stand-in forms"). The syntax map, plan step 3, chooses Rivet's
//! real forms; this folder is then rewritten for them. Nothing after the syntax
//! tree depends on how the text looked.

pub mod lexer;
pub mod parser;
pub mod tree;

pub use parser::parse;

//! STAND-INS: community tools Rivet uses until it has its own, as plan.md's
//! "Rivet's own framework and tools" says. A stand-in never shapes Rivet: the
//! compiler decides the build folder, then writes whatever config the stand-in
//! needs from it. Nobody writes a stand-in's files by hand, and replacing one
//! changes nothing in a game's source.

pub mod lune;
pub mod rojo;

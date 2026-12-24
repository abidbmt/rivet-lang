//! Writes `src/editor/usual.txt`, how often Rivet's games wrote each of
//! Rivet's and Roblox's words, which the editor's completion reads:
//!
//! ```sh
//! cargo run --release --example usual -- ../examples/*/ > /tmp/usual.txt
//! mv /tmp/usual.txt src/editor/usual.txt
//! ```
//!
//! The farm is left out: `editors/first-five.py` measures the editor on it.

use std::path::{Path, PathBuf};

fn files(dir: &Path, out: &mut Vec<PathBuf>) {
    let Ok(all) = std::fs::read_dir(dir) else {
        return;
    };
    let mut all: Vec<PathBuf> = all.flatten().map(|e| e.path()).collect();
    all.sort();
    for p in all {
        if p.is_dir() {
            files(&p, out);
        } else if p.extension().is_some_and(|e| e == "rivet") {
            out.push(p);
        }
    }
}

fn main() {
    let mut found = Vec::new();
    for dir in std::env::args().skip(1) {
        let dir = PathBuf::from(dir);
        if dir.file_name().is_some_and(|n| n != "farm") {
            files(&dir, &mut found);
        }
    }
    let texts: Vec<String> = found
        .iter()
        .filter_map(|f| std::fs::read_to_string(f).ok())
        .collect();
    print!("{}", rivet::editor::complete::count_usual(&texts));
}

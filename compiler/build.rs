//! What `rivet doc` shows beside the framework's own files, for whoever has
//! only the command: the guides, and a line of our games for each thing the
//! framework gives.
//!
//! It is made when the framework changes, and for every release. A game or a
//! guide alone doesn't build the compiler again, so a rivet built by hand may
//! show either as it was.

use std::path::{Path, PathBuf};

#[path = "src/doc/made.rs"]
mod made;

fn main() {
    for changed in ["build.rs", "src/doc/made.rs", "../framework"] {
        println!("cargo:rerun-if-changed={changed}");
    }
    println!("cargo:rerun-if-env-changed=RIVET_VERSION");
    let out = PathBuf::from(std::env::var_os("OUT_DIR").expect("cargo says where"));
    pages(&out);
    std::fs::write(out.join("made.txt"), games()).unwrap();
}

/// The files of a folder with this ending, by name.
fn files(folder: &Path, ending: &str) -> Vec<PathBuf> {
    let mut out: Vec<PathBuf> = std::fs::read_dir(folder)
        .map(|all| all.flatten().map(|e| e.path()).collect())
        .unwrap_or_default();
    out.retain(|p| p.extension().is_some_and(|x| x == ending));
    out.sort();
    out
}

/// pages.rs: each form of Rivet, how to write it well, each guide and each
/// page of the framework, by its path in the repository.
fn pages(out: &Path) {
    let mut all = vec!["language.md".to_string(), "docs/style.md".to_string()];
    for folder in ["docs/guides", "framework"] {
        for page in files(&Path::new("..").join(folder), "md") {
            let name = page.file_name().unwrap().to_str().unwrap();
            if !matches!(name, "README.md" | "CLAUDE.md") {
                all.push(format!("{folder}/{name}"));
            }
        }
    }
    let mut list = String::from("&[\n");
    for path in all {
        let copy = out.join(path.replace('/', "-"));
        std::fs::copy(Path::new("..").join(&path), &copy).unwrap();
        list.push_str(&format!(
            "    ({path:?}, include_str!({:?})),\n",
            copy.to_str().unwrap()
        ));
    }
    list.push_str("]\n");
    std::fs::write(out.join("pages.rs"), list).unwrap();
}

/// made.txt: for each struct a file of the framework gives, one line of a
/// game that makes one, `melee<tab>Paces<tab>crypt/kinds.rivet<tab>the line`,
/// a line that goes on over several with `\r` between them.
fn games() -> String {
    let mut sources = Vec::new();
    let mut folders = vec![PathBuf::from("../examples")];
    while let Some(folder) = folders.pop() {
        for e in std::fs::read_dir(&folder).into_iter().flatten().flatten() {
            let path = e.path();
            if path.is_dir() {
                if !matches!(e.file_name().to_str(), Some("build" | "art" | "packages")) {
                    folders.push(path);
                }
            } else if path.extension().is_some_and(|x| x == "rivet") {
                let name = path.strip_prefix("../examples").unwrap();
                let name = name.to_string_lossy().replace('\\', "/");
                sources.push((name, std::fs::read_to_string(&path).unwrap_or_default()));
            }
        }
    }
    sources.sort();
    let mut out = String::new();
    for file in files(Path::new("../framework"), "rivet") {
        let part = file.file_stem().unwrap().to_str().unwrap();
        let text = std::fs::read_to_string(&file).unwrap();
        let uses = format!("use rivet.{part}.{{");
        for line in text.lines() {
            let Some(name) = line
                .strip_prefix("pub ")
                .and_then(|l| l.split_once("struct "))
                .map(|(_, l)| l.split(['[', ' ', '{']).next().unwrap())
            else {
                continue;
            };
            let best = sources
                .iter()
                .filter(|(_, t)| {
                    t.split(uses.as_str()).skip(1).any(|u| {
                        let used = u.split('}').next().unwrap();
                        used.split(',').any(|n| n.trim() == name)
                    })
                })
                .filter_map(|(game, t)| {
                    let (_, said) = made::making(t, name)?;
                    Some((made::worth(&said, name)?, game, said))
                })
                .max_by_key(|(worth, game, _)| (*worth, std::cmp::Reverse(*game)));
            if let Some((_, game, said)) = best {
                let said = said.replace('\n', "\r");
                out.push_str(&format!("{part}\t{name}\t{game}\t{said}\n"));
            }
        }
    }
    out
}

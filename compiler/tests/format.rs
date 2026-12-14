//! `rivet fmt`: the repository's Rivet is in its layout, the layout is
//! reached in one pass, and a file in a mess comes out as the layout says.

use std::path::{Path, PathBuf};

use rivet::syntax::format::format;

fn rivet_files(dir: &Path, out: &mut Vec<PathBuf>) {
    let mut entries: Vec<PathBuf> = std::fs::read_dir(dir)
        .unwrap()
        .map(|e| e.unwrap().path())
        .collect();
    entries.sort();
    for e in entries {
        if e.is_dir() && !e.ends_with("build") {
            rivet_files(&e, out);
        } else if e.extension().is_some_and(|x| x == "rivet") {
            out.push(e);
        }
    }
}

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

/// Every game, every case that reads, and the syntax map's family B and real code are in
/// `rivet fmt`'s layout already, so CI fails on a file left out of it.
#[test]
fn the_repository_is_in_the_layout() {
    let mut files = Vec::new();
    for dir in [
        "examples",
        "tests/cases",
        "tests/packages",
        "syntax-map/b-braces",
        "syntax-map/real",
        "bench",
        "research/bench",
        "ports",
    ] {
        rivet_files(&root().join(dir), &mut files);
    }
    let mut wrong = Vec::new();
    for f in &files {
        let text = std::fs::read_to_string(f).unwrap();
        if rivet::syntax::parse(&text).is_err() {
            continue;
        }
        let out = format(&text).unwrap_or_else(|d| panic!("{}: {}", f.display(), d.message));
        if out != text {
            wrong.push(f.display().to_string());
        }
    }
    assert!(
        wrong.is_empty(),
        "not in rivet fmt's layout (run `cargo run -- fmt <file>`):\n{}",
        wrong.join("\n")
    );
}

/// language.md's samples, built and planned, keep their tokens, and a
/// second pass changes nothing.
#[test]
fn language_md_reaches_the_layout_in_one_pass() {
    let sheet = std::fs::read_to_string(root().join("language.md")).unwrap();
    let mut block = String::new();
    let mut inside = false;
    for line in sheet.lines() {
        if line == "```rivet" {
            inside = true;
            block.clear();
        } else if inside && line == "```" {
            inside = false;
            if rivet::syntax::parse(&block).is_ok() {
                let once = format(&block).unwrap();
                assert_eq!(format(&once).unwrap(), once, "{block}");
            }
        } else if inside {
            block.push_str(line);
            block.push('\n');
        }
    }
}

#[test]
fn a_file_in_a_mess_comes_out_in_the_layout() {
    let messy = r#"let   coins=40   -- start
var speed  =  2.5
fn add( a:int,b : int )->int{
a+b
}



fn sign(x: number) -> int {

  if x<0 { return -1 }
      if x==0 {0} else {1}

}
let k = Kind(value:1,size: 2,
  color: Color3.fromRGB(255,200 ,40))
let ok = coins > 2
and not false
on coin.Touched |hit| {
let character = hit.Parent as? Model ?? return
  match goal {
  Walking=>print(- -1)
  Hitting(b,t) if t>2 =>
  print(b)
  }
}
use hero.{ Hero , price }
let m: [string: int] = [ : ]
let s = "Wave {wave+1} of {n}"
-- the end
"#;
    let tidy = r#"let coins = 40   -- start
var speed = 2.5
fn add(a: int, b: int) -> int {
    a + b
}

fn sign(x: number) -> int {
    if x < 0 { return -1 }
    if x == 0 { 0 } else { 1 }
}
let k = Kind(value: 1, size: 2,
    color: Color3.fromRGB(255, 200, 40))
let ok = coins > 2
    and not false
on coin.Touched |hit| {
    let character = hit.Parent as? Model ?? return
    match goal {
        Walking => print(- -1)
        Hitting(b, t) if t > 2 =>
            print(b)
    }
}
use hero.{Hero, price}
let m: [string: int] = [:]
let s = "Wave {wave + 1} of {n}"
-- the end
"#;
    assert_eq!(format(messy).unwrap(), tidy);
    assert_eq!(format(tidy).unwrap(), tidy);
}

#[test]
fn a_file_that_does_not_read_is_left_alone() {
    assert!(format("let = 5\n").is_err());
}

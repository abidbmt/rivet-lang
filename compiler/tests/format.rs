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

/// Every game, every case that reads, the checks on Roblox, the editor's game, the framework, the starting points and the real code of syntax-map/real are in
/// `rivet fmt`'s layout already, so CI fails on a file left out of it.
#[test]
fn the_repository_is_in_the_layout() {
    let mut files = Vec::new();
    for dir in [
        "examples",
        "tests/cases",
        "tests/fix",
        "tests/packages",
        "syntax-map/real",
        "bench",
        "tests/roblox",
        "compiler/tests/editor/game",
        "ports",
        "framework",
        "starters",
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

/// language.md's samples, built and planned, are in the layout: the owner
/// reads them as the games are written.
#[test]
fn language_md_is_in_the_layout() {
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
                assert_eq!(once, block, "not in rivet fmt's layout");
            }
        } else if inside {
            block.push_str(line);
            block.push('\n');
        }
    }
}

/// Both pages are searched more than they are read, and a search gives back
/// whole lines: no line of prose holds a paragraph.
#[test]
fn a_searched_page_has_a_sentence_on_each_line() {
    let mut long = Vec::new();
    for page in ["language.md", "docs/style.md"] {
        let text = std::fs::read_to_string(root().join(page)).unwrap();
        let mut code = false;
        for (n, line) in text.lines().enumerate() {
            code ^= line.trim_start().starts_with("```");
            if !code && !line.starts_with('|') && line.chars().count() > 400 {
                long.push(format!("{page}:{}", n + 1));
            }
        }
    }
    assert!(
        long.is_empty(),
        "a line over 400 characters: `python3 tools/lines.py` puts each sentence on its own, \
         and what is still too long is several sentences or a list: {long:?}"
    );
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

/// A statement or member that takes more than one line stands apart, and so
/// does a comment of its own after code; one-line statements stay together,
/// attributes stay on their declaration, and a `match`'s arms stay as written.
#[test]
fn parts_stand_apart() {
    let packed = r#"struct Tally {
    kills: int = 0
    -- damage to enemies
    hurt: int = 0
    fn total(self) -> int {
        self.kills + self.hurt
    }
}
@limit(per_second: 4)
server remote fn pick(player: Player, side: Side) {
    if fighting {
        return
    }
    picks[player] = side
    show(player)
    -- and tell the rest
    for other in Players.GetPlayers() {
        match side {
            Red => {
                tell(other)
            }
            Blue => {
                tell(other)
            }
        }
    }
}
"#;
    let apart = r#"struct Tally {
    kills: int = 0

    -- damage to enemies
    hurt: int = 0

    fn total(self) -> int {
        self.kills + self.hurt
    }
}

@limit(per_second: 4)
server remote fn pick(player: Player, side: Side) {
    if fighting {
        return
    }

    picks[player] = side
    show(player)

    -- and tell the rest
    for other in Players.GetPlayers() {
        match side {
            Red => {
                tell(other)
            }
            Blue => {
                tell(other)
            }
        }
    }
}
"#;
    assert_eq!(format(packed).unwrap(), apart);
    assert_eq!(format(apart).unwrap(), apart);
}

/// Lines with a comma after each, in an `enum`, a `struct` or a `use`, are a
/// list: none carries on the one before.
#[test]
fn a_comma_at_a_lines_end_moves_nothing_in() {
    let tidy = r#"use hero.{
    Hero,
    price,
}

enum Move {
    Punch(damage: int, reach: int),
    Kick(damage: int),
    Block,
}

struct Tally {
    kills: int = 0,
    hurt: int = 0,
}
"#;
    let messy = tidy.replace("    Kick", "        Kick");
    assert_eq!(format(&messy).unwrap(), tidy);
    assert_eq!(format(tidy).unwrap(), tidy);
}

#[test]
fn a_file_that_does_not_read_is_left_alone() {
    assert!(format("let = 5\n").is_err());
}

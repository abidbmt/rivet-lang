//! The owner's pages (site/README.md): for each game, its key lines beside
//! the Luau Rivet writes for them and the Luau a careful hand would write,
//! and a few common slips with what Rivet says to each.
//!
//! `site/games/<game>.md` names them; this test reads the game, compiles it,
//! and writes what the pages show into `site/pages.json`, which must match.
//! So a page never shows Luau the compiler no longer writes, or an error it
//! no longer gives: a game that changes fails here until
//! `RIVET_ACCEPT=1 cargo test --test site` writes the file again. A slip that
//! compiles fails here too.

use std::path::{Path, PathBuf};

use rivet::json::Json;
use rivet::optimize::Level;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

/// One `site/games/<game>.md`.
struct Spec {
    game: String,
    title: String,
    about: String,
    beside: Vec<Beside>,
    slips: Vec<Slip>,
}

/// Key lines of the game, and the Luau a careful hand writes for them.
struct Beside {
    title: String,
    file: String,
    from: String,
    to: Option<String>,
    note: String,
    by_hand: String,
}

/// A slip: text in one file changed to other text, and what Luau would do.
struct Slip {
    title: String,
    file: String,
    old: String,
    new: String,
    note: String,
}

/// The text between the first two backticks of `s`, and what follows.
fn ticked(s: &str) -> Option<(&str, &str)> {
    let a = s.find('`')?;
    let b = a + 1 + s[a + 1..].find('`')?;
    Some((&s[a + 1..b], &s[b + 1..]))
}

/// The text between the first two double quotes of `s`, and what follows.
fn quoted(s: &str) -> Option<(&str, &str)> {
    let a = s.find('"')?;
    let b = a + 1 + s[a + 1..].find('"')?;
    Some((&s[a + 1..b], &s[b + 1..]))
}

/// The part of a spec a paragraph belongs to.
enum Part {
    Game,
    Beside,
    Slip,
}

fn parse(game: &str, text: &str) -> Spec {
    let mut spec = Spec {
        game: game.to_string(),
        title: String::new(),
        about: String::new(),
        beside: Vec::new(),
        slips: Vec::new(),
    };
    let mut lines = text.lines().peekable();
    let mut fence: Option<String> = None;
    let mut part = Part::Game;
    while let Some(line) = lines.next() {
        if let Some(code) = &mut fence {
            if line == "```" {
                let b = spec.beside.last_mut().expect("a fence outside a beside");
                b.by_hand = std::mem::take(code);
                fence = None;
            } else {
                code.push_str(line);
                code.push('\n');
            }
            continue;
        }
        if let Some(t) = line.strip_prefix("# ") {
            spec.title = t.to_string();
        } else if let Some(t) = line.strip_prefix("## beside: ") {
            let at = lines.next().expect("a beside names its lines");
            let rest = at
                .strip_prefix("rivet: ")
                .unwrap_or_else(|| panic!("{game}: `rivet: file \"anchor\"` after {t}"));
            let (file, rest) = rest.split_once(' ').unwrap();
            let (from, rest) = quoted(rest).unwrap();
            let to = rest
                .trim()
                .strip_prefix("to ")
                .map(|r| quoted(r).unwrap().0.to_string());
            part = Part::Beside;
            spec.beside.push(Beside {
                title: t.to_string(),
                file: file.to_string(),
                from: from.to_string(),
                to,
                note: String::new(),
                by_hand: String::new(),
            });
        } else if let Some(t) = line.strip_prefix("## slip: ") {
            let at = lines.next().expect("a slip names its change");
            let (file, rest) = at.split_once(": ").unwrap();
            let (old, rest) = ticked(rest).unwrap_or_else(|| panic!("{game}: {at}"));
            let (new, _) = ticked(rest).unwrap_or_else(|| panic!("{game}: {at}"));
            part = Part::Slip;
            spec.slips.push(Slip {
                title: t.to_string(),
                file: file.to_string(),
                old: old.to_string(),
                new: new.to_string(),
                note: String::new(),
            });
        } else if line.starts_with("```") {
            fence = Some(String::new());
        } else if !line.trim().is_empty() {
            // A paragraph: the game's, or the note of the last part.
            let mut para = line.trim().to_string();
            while lines.peek().is_some_and(|l| {
                !l.trim().is_empty() && !l.starts_with('#') && !l.starts_with("```")
            }) {
                para.push(' ');
                para.push_str(lines.next().unwrap().trim());
            }
            let note = match part {
                Part::Game => &mut spec.about,
                Part::Beside => &mut spec.beside.last_mut().unwrap().note,
                Part::Slip => &mut spec.slips.last_mut().unwrap().note,
            };
            if !note.is_empty() {
                note.push('\n');
            }
            note.push_str(&para);
        }
    }
    assert!(fence.is_none(), "{game}: a fence that never closes");
    spec
}

/// The lines a beside shows, 1-based and inclusive: from the line holding
/// `from` to the line holding `to`, or the first line, and on until the
/// brackets they open are closed.
fn lines_of(text: &str, b: &Beside, game: &str) -> (usize, usize) {
    let lines: Vec<&str> = text.lines().collect();
    let found: Vec<usize> = (0..lines.len())
        .filter(|&i| lines[i].contains(&b.from))
        .collect();
    assert!(
        found.len() == 1,
        "{game}/{}: \"{}\" is on {} lines, not one",
        b.file,
        b.from,
        found.len()
    );
    let start = found[0];
    // The last line: the one holding `to`, or the first. An attribute line
    // goes with the declaration under it.
    let mut end = start;
    while lines[end].trim_start().starts_with('@') {
        end += 1;
    }
    if let Some(to) = &b.to {
        end = (start..lines.len())
            .find(|&i| lines[i].contains(to.as_str()))
            .unwrap_or_else(|| panic!("{game}/{}: no \"{to}\" after \"{}\"", b.file, b.from));
    }
    // Then on until every bracket opened since the first line is closed.
    let mut depth = 0i32;
    for (i, line) in lines.iter().enumerate().skip(start) {
        let code = line.split("--").next().unwrap();
        let mut in_string = false;
        for c in code.chars() {
            match c {
                '"' => in_string = !in_string,
                '{' | '(' | '[' if !in_string => depth += 1,
                '}' | ')' | ']' if !in_string => depth -= 1,
                _ => {}
            }
        }
        if i >= end && depth <= 0 {
            return (start + 1, i + 1);
        }
    }
    panic!(
        "{game}/{}: the brackets after \"{}\" never close",
        b.file, b.from
    )
}

/// Lines without the indent they all share.
fn dedent(lines: &[&str]) -> String {
    let indent = lines
        .iter()
        .filter(|l| !l.trim().is_empty())
        .map(|l| l.len() - l.trim_start().len())
        .min()
        .unwrap_or(0);
    let mut out = String::new();
    for l in lines {
        out.push_str(if l.len() >= indent {
            &l[indent..]
        } else {
            l.trim()
        });
        out.push('\n');
    }
    out
}

/// The Luau lines a module writes for Rivet lines `from..=to` of the whole
/// text: from the first that comes from one of them to the last.
fn luau_for(luau: &rivet::luau::Luau, from: u32, to: u32) -> Option<String> {
    let hits: Vec<usize> = (0..luau.map.lines.len())
        .filter(|&i| (from..=to).contains(&luau.map.lines[i]))
        .collect();
    let (first, last) = (*hits.first()?, *hits.last()?);
    let lines: Vec<&str> = luau.text.lines().collect();
    // Stop before a line indented less than the first: the end of a block
    // the lines sit in, which the map gives to its last line.
    let indent = |l: &str| l.len() - l.trim_start().len();
    let base = indent(lines[first]);
    let last = (first..=last)
        .take_while(|&i| lines[i].trim().is_empty() || indent(lines[i]) >= base)
        .last()
        .unwrap();
    Some(dedent(&lines[first..=last]))
}

fn s(t: &str) -> Json {
    Json::Str(t.to_string())
}

fn page(spec: &Spec) -> Json {
    let dir = repo().join("examples").join(&spec.game);
    let file = rivet::project::load(&dir).unwrap();
    let sides = rivet::compile_sides(&file, Level::O1)
        .unwrap_or_else(|d| panic!("{}", rivet::diag::render_all(&d, &file)));
    let mut beside = Vec::new();
    for b in &spec.beside {
        let part = file
            .parts
            .iter()
            .find(|p| p.name == b.file)
            .unwrap_or_else(|| panic!("{}: no file {}", spec.game, b.file));
        let own = std::fs::read_to_string(dir.join(&b.file)).unwrap();
        let (from, to) = lines_of(&own, b, &spec.game);
        let own_lines: Vec<&str> = own.lines().collect();
        let (a, z) = (
            part.lines_before + from as u32,
            part.lines_before + to as u32,
        );
        let server = luau_for(&sides.server, a, z);
        let client = sides.client.as_ref().and_then(|c| luau_for(c, a, z));
        assert!(
            !b.by_hand.is_empty(),
            "{}: \"{}\" has no hand-written Luau",
            spec.game,
            b.title
        );
        beside.push(Json::Obj(vec![
            ("title".into(), s(&b.title)),
            ("file".into(), s(&b.file)),
            ("line".into(), Json::Num(from.to_string())),
            ("note".into(), s(&b.note)),
            ("rivet".into(), s(&dedent(&own_lines[from - 1..to]))),
            ("server".into(), server.map_or(Json::Null, |t| s(&t))),
            ("client".into(), client.map_or(Json::Null, |t| s(&t))),
            ("by_hand".into(), s(&b.by_hand)),
        ]));
    }
    let mut slips = Vec::new();
    for slip in &spec.slips {
        let own = std::fs::read_to_string(dir.join(&slip.file)).unwrap();
        let count = own.matches(&slip.old).count();
        assert!(
            count == 1,
            "{}/{}: `{}` is there {count} times, not once",
            spec.game,
            slip.file,
            slip.old
        );
        let changed = own.replacen(&slip.old, &slip.new, 1);
        let at = own.find(&slip.old).unwrap();
        let line = own[..at].matches('\n').count();
        let before = own.lines().nth(line).unwrap().trim().to_string();
        let after = changed.lines().nth(line).unwrap().trim().to_string();
        let given = std::collections::HashMap::from([(slip.file.clone(), changed)]);
        let errors = match rivet::project::load_with(&dir, &given) {
            Err(e) => e.render(),
            Ok(f) => match rivet::compile_sides(&f, Level::O1) {
                Err(d) => rivet::diag::render_all(&d, &f),
                Ok(_) => panic!(
                    "{}: the slip \"{}\" compiles, so the page would show no error",
                    spec.game, slip.title
                ),
            },
        };
        slips.push(Json::Obj(vec![
            ("title".into(), s(&slip.title)),
            ("file".into(), s(&slip.file)),
            ("line".into(), Json::Num((line + 1).to_string())),
            ("before".into(), s(&before)),
            ("after".into(), s(&after)),
            ("note".into(), s(&slip.note)),
            ("error".into(), s(&errors)),
        ]));
    }
    Json::Obj(vec![
        ("game".into(), s(&spec.game)),
        ("title".into(), s(&spec.title)),
        ("about".into(), s(&spec.about)),
        ("beside".into(), Json::Arr(beside)),
        ("slips".into(), Json::Arr(slips)),
    ])
}

/// JSON with one value a line inside objects and arrays, so a diff of the
/// file reads.
fn pretty(j: &Json, indent: usize, out: &mut String) {
    let pad = "  ".repeat(indent + 1);
    match j {
        Json::Obj(fields) if !fields.is_empty() => {
            out.push_str("{\n");
            for (i, (k, v)) in fields.iter().enumerate() {
                out.push_str(&pad);
                out.push_str(&Json::Str(k.clone()).write());
                out.push_str(": ");
                pretty(v, indent + 1, out);
                out.push_str(if i + 1 < fields.len() { ",\n" } else { "\n" });
            }
            out.push_str(&"  ".repeat(indent));
            out.push('}');
        }
        Json::Arr(items) if !items.is_empty() => {
            out.push_str("[\n");
            for (i, v) in items.iter().enumerate() {
                out.push_str(&pad);
                pretty(v, indent + 1, out);
                out.push_str(if i + 1 < items.len() { ",\n" } else { "\n" });
            }
            out.push_str(&"  ".repeat(indent));
            out.push(']');
        }
        other => out.push_str(&other.write()),
    }
}

#[test]
fn pages_show_what_the_compiler_does() {
    let games_dir = repo().join("site/games");
    let mut specs = Vec::new();
    for entry in std::fs::read_dir(&games_dir).unwrap() {
        let p = entry.unwrap().path();
        if p.extension().is_some_and(|x| x == "md") {
            let game = p.file_stem().unwrap().to_string_lossy().into_owned();
            specs.push(parse(&game, &std::fs::read_to_string(&p).unwrap()));
        }
    }
    // In the order the games were made; large games, which have no number, by name, so every
    // machine writes the same file whatever order its disk lists them in.
    let number = |s: &Spec| -> u32 {
        s.title
            .strip_prefix("Game ")
            .and_then(|t| t.split(':').next())
            .and_then(|n| n.parse().ok())
            .unwrap_or(0)
    };
    specs.sort_by(|a, b| number(a).cmp(&number(b)).then_with(|| a.game.cmp(&b.game)));
    let games = Json::Arr(specs.iter().map(page).collect());
    let mut text = String::new();
    pretty(&Json::Obj(vec![("games".into(), games)]), 0, &mut text);
    text.push('\n');
    let path = repo().join("site/pages.json");
    if std::env::var_os("RIVET_ACCEPT").is_some() {
        std::fs::write(&path, &text).unwrap();
        return;
    }
    let had = std::fs::read_to_string(&path).unwrap_or_default();
    assert!(
        had == text,
        "site/pages.json is not what the games and site/games/*.md give now: \
         RIVET_ACCEPT=1 cargo test --test site, then read the diff"
    );
}

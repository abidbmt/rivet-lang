//! `rivet place --sliders`: a place whose numbers its player can turn, with
//! no `rivet dev` beside it. It is built as `rivet dev` builds one, with every
//! named number in a table (`crate::numbers`), and three scripts beside the
//! game's own put `rivet dev`'s panel on the screen (`sync/panel.luau`), hand
//! the match what is turned there, and print it once its player presses Send.
//!
//! The panel shows the few numbers the game's `rivet.toml` names first, by
//! their plain names, and all others behind a button:
//!
//! ```toml
//! [sliders]
//! CAMERA_NEAR = "How far the camera stands behind you"
//! "GUN.damage" = "What a hit takes, 10 to 60"
//! ```
//!
//! With `10 to 60` at its end the slider goes from 10 to 60 and no further:
//! a number the game divides by never comes to 0. An int goes by whole steps,
//! unless an end has a point: `0 to 3.0`.

use std::path::Path;

use super::{Build, Tune};
use crate::json::{Json, obj};
use crate::numbers::{Number, When};
use crate::packages::toml;
use crate::project::{Script, ScriptKind, game_of};
use crate::source::SourceFile;

const SERVER: &str = include_str!("sliders.server.luau");
const CLIENT: &str = include_str!("sliders.client.luau");

/// So many numbers a player can still tell apart: eight of what is tried, and
/// the two laws of its world, gravity and pace.
pub const MOST: usize = 10;

/// A number the game names in `[sliders]`.
#[derive(Debug, Clone, PartialEq)]
pub struct Chosen {
    /// Its place in the build's numbers.
    pub at: usize,
    /// What a player calls it.
    pub says: String,
    /// Its slider's ends, where the game says them.
    pub ends: Option<(f64, f64)>,
    /// Whether it goes by whole steps.
    pub whole: bool,
}

/// The scripts of a place with sliders, for the server and for each client.
pub fn scripts(
    dir: &Path,
    game: &str,
    file: &SourceFile,
    numbers: &[Number],
    code: &str,
) -> Result<(Vec<Script>, Vec<Script>), String> {
    let chosen = chosen(dir, file, numbers)?;
    // No folder of it holds a set to compare with, as `rivet dev`'s does.
    let mut tune = Tune::new(dir, &dir.join("build/no-sets"));
    tune.built(Build {
        file,
        numbers,
        code,
        rest: "",
        kept: "",
    });
    let mut first = tune.json(0);
    let mut list = first.at("list").arr().to_vec();
    // Only `rivet dev` can start the match again.
    list.retain(|item| item.get_str("when") != Some(When::Start.name()));
    for item in &mut list {
        let n = item.at("n").num().unwrap_or(0.0) as usize;
        if let Some(rank) = chosen.iter().position(|c| c.at + 1 == n) {
            let c = &chosen[rank];
            item.set("rank", Json::from(rank + 1));
            item.set("says", Json::from(c.says.as_str()));
            item.set("whole", Json::from(c.whole));
            if let Some((low, high)) = c.ends {
                let step = if c.whole {
                    1.0
                } else {
                    super::step(high - low)
                };
                item.set("low", Json::from(low));
                item.set("high", Json::from(high));
                item.set("step", Json::from(step));
                item.set("fixed", Json::from(true));
            }
        }
    }
    first.set("list", Json::from(list));
    first.set("playing", Json::from("ours"));

    let shown = &tune.numbers;
    let all =
        |f: &dyn Fn(&super::Shown) -> Json| Json::from(shown.iter().map(f).collect::<Vec<_>>());
    let server = obj![
        ("game", game),
        ("code", code),
        ("names", all(&|s| s.number.name.as_str().into())),
        ("files", all(&|s| s.file.as_str().into())),
        ("values", all(&|s| s.number.value.into())),
    ];
    let script = |name: &str, kind, source: String| Script {
        name: name.into(),
        kind,
        source,
    };
    // A name with a space is no file's, so no typed module has it.
    Ok((
        vec![script(
            "Rivet sliders",
            ScriptKind::Server,
            SERVER.replacen("RIVET_SAID", &quoted(&server.write()), 1),
        )],
        vec![
            script(
                "Rivet sliders",
                ScriptKind::Local,
                CLIENT.replacen("RIVET_SAID", &quoted(&first.write()), 1),
            ),
            script(
                "Rivet sliders panel",
                ScriptKind::Module,
                crate::sync::PANEL_SOURCE.into(),
            ),
        ],
    ))
}

/// Text as a Luau string nothing in it can end.
fn quoted(text: &str) -> String {
    let mut level = String::new();
    while text.contains(&format!("]{level}]")) || text.ends_with(&format!("]{level}")) {
        level.push('=');
    }
    format!("[{level}[{text}]{level}]")
}

/// The numbers `[sliders]` names, in its order. Each has to be one of the
/// game's that shows while a match runs.
pub fn chosen(dir: &Path, file: &SourceFile, numbers: &[Number]) -> Result<Vec<Chosen>, String> {
    let path = game_of(dir)?.root.join(crate::packages::MANIFEST);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(Vec::new());
    };
    let at = |line: usize, e: String| format!("{}: line {line}: {e}", path.display());
    let tables = toml::parse(&text).map_err(|e| format!("{}: {e}", path.display()))?;
    let Some(table) = tables.iter().find(|t| t.name == "sliders") else {
        return Ok(Vec::new());
    };
    if table.entries.len() > MOST {
        return Err(at(
            table.line,
            format!(
                "`[sliders]` names {} numbers, and at most {MOST} are shown first: every other one is behind the panel's `All`",
                table.entries.len()
            ),
        ));
    }
    let in_file = |n: &Number| file.parts[file.part_at(n.span.start)].name.as_str();
    let mut out: Vec<Chosen> = Vec::new();
    for (key, value, line) in &table.entries {
        let toml::Val::Str(says) = value else {
            return Err(at(
                *line,
                format!("`{key}` is a number's name, and what a player calls it in quotes"),
            ));
        };
        // `view.rivet NEAR` where two files have a `NEAR`.
        let (from, name) = match key.split_once(' ') {
            Some((from, name)) => (Some(from), name),
            None => (None, key.as_str()),
        };
        let found: Vec<usize> = (0..numbers.len())
            .filter(|&i| numbers[i].name == name && from.is_none_or(|f| in_file(&numbers[i]) == f))
            .collect();
        let i = match found.as_slice() {
            [i] => *i,
            [] => {
                let own = name.rsplit('.').next().unwrap_or(name);
                let near: Vec<&str> = numbers
                    .iter()
                    .filter(|n| n.name.rsplit('.').next() == Some(own))
                    .map(|n| n.name.as_str())
                    .take(3)
                    .collect();
                let help = if near.is_empty() {
                    "a top-level `let` or a field's default has the name its file gives it"
                        .to_string()
                } else {
                    format!("there is `{}`", near.join("`, `"))
                };
                return Err(at(*line, format!("no number is called `{key}`: {help}")));
            }
            [i, ..] => {
                return Err(at(
                    *line,
                    format!(
                        "several files have a `{name}`: say which, \"{} {name}\"",
                        in_file(&numbers[*i])
                    ),
                ));
            }
        };
        match numbers[i].when {
            When::Start => {
                return Err(at(
                    *line,
                    format!(
                        "`{name}` is read only as the match starts, so its slider would do nothing"
                    ),
                ));
            }
            When::Unused => {
                return Err(at(
                    *line,
                    format!("nothing reads `{name}`, so its slider would do nothing"),
                ));
            }
            When::Now | When::New | When::Part => {}
        }
        let points = ends_of(says).1.is_some() && says.rsplit(", ").next().unwrap().contains('.');
        let (says, ends) = ends_of(says);
        let value = numbers[i].value;
        if let Some((low, high)) = ends
            && !(low < high && low <= value && value <= high)
        {
            return Err(at(
                *line,
                format!("`{name}` is {value}, which is not from {low} to {high}"),
            ));
        }
        let whole = numbers[i].whole && !points;
        out.push(Chosen {
            at: i,
            says,
            ends,
            whole,
        });
    }
    Ok(out)
}

/// `How fast you run, 4 to 6` as its words and its ends.
fn ends_of(says: &str) -> (String, Option<(f64, f64)>) {
    let ends = || {
        let (words, ends) = says.rsplit_once(", ")?;
        let (low, high) = ends.split_once(" to ")?;
        Some((words, (low.parse().ok()?, high.parse().ok()?)))
    };
    match ends() {
        Some((words, ends)) => (words.to_string(), Some(ends)),
        None => (says.to_string(), None),
    }
}

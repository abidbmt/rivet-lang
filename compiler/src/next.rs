//! `rivet test --roblox --next`: a game's tests on the Roblox that is
//! coming. Roblox rolls out a change of behaviour in three phases, through a
//! property of type `Enum.RolloutState` on a service: opt-in (`Default` is
//! off, a place may set `Enabled`), opt-out (`Default` is on), then always
//! on. `Default` follows the engine's phase (creator-docs,
//! `enums/RolloutState.yaml`, read 2026-12-15). Most of these switches are
//! not scriptable, so only a place file sets them.
//!
//! `--next` downloads the test place, sets each switch it leaves at
//! `Default` to `Enabled`, saves that as a new version (never published, so
//! no live server runs it), and runs the tests on that version. A test that
//! fails there runs again once per switch, each alone, to name the one that
//! changes it. The versions go to the scratch place when one is named
//! (`tests::scratch_place`); without one, to the test place itself, whose
//! version as downloaded is then saved back on top.
//!
//! The switches are in `roblox/rollouts.txt`, which `tools/roblox-api.py`
//! writes from Roblox's API dump with `api.txt`.
//!
//! `rivet test --roblox --switches`: the tests in eight places, whose
//! switches are set so that each two of them meet in all four ways: both on,
//! both off, and one of each. A game's maker sets them as they like, and the
//! test place has nearly all of them on. Which switch a test fails with
//! follows from the places it fails in, since no two switches are set alike
//! in all eight.

use std::path::Path;

use crate::place::{Dom, Value};

const ROLLOUTS: &str = include_str!("../roblox/rollouts.txt");

/// `Enum.RolloutState`'s values, as a place file holds them.
const DEFAULT: u32 = 0;
const DISABLED: u32 = 1;
const ENABLED: u32 = 2;

/// A switch: a service's property of type `Enum.RolloutState`.
#[derive(Clone, Debug, PartialEq)]
pub struct Switch {
    pub service: String,
    pub name: String,
}

impl std::fmt::Display for Switch {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        write!(f, "{}.{}", self.service, self.name)
    }
}

/// Every switch a place file may hold, as `roblox/rollouts.txt` lists them.
pub fn switches() -> Vec<Switch> {
    ROLLOUTS
        .lines()
        .filter(|l| !l.starts_with("--") && !l.trim().is_empty())
        .filter_map(|l| {
            let (service, name) = l.trim().split_once(' ')?;
            Some(Switch {
                service: service.into(),
                name: name.into(),
            })
        })
        .collect()
}

/// Something a place's maker sets one way or the other: a switch, or one of
/// the few other settings that change when a game's code runs.
#[derive(Clone, Debug)]
pub struct Setting {
    pub switch: Switch,
    /// What a place file holds, and what the maker reads, off and on.
    values: [(Value, &'static str); 2],
}

impl Setting {
    /// `Workspace.UseFixedSimulation is Disabled`.
    pub fn said(&self, on: bool) -> String {
        let name = self.switch.name.trim_end_matches('2');
        format!(
            "{}.{name} is {}",
            self.switch.service, self.values[on as usize].1
        )
    }
}

/// How many places `--switches` runs the tests in.
pub const PLACES: usize = 8;

/// Every switch, and what else of a place decides when code runs and what a
/// player has: signals at once or deferred, parts that come as a player nears
/// them, and physics in steps of one length or of several.
pub fn settings() -> Vec<Setting> {
    let of = |name: &str, off: (Value, &'static str), on: (Value, &'static str)| Setting {
        switch: Switch {
            service: "Workspace".into(),
            name: name.into(),
        },
        values: [off, on],
    };
    let mut all: Vec<Setting> = switches()
        .into_iter()
        .map(|switch| Setting {
            switch,
            values: [
                (Value::Enum(DISABLED), "Disabled"),
                (Value::Enum(ENABLED), "Enabled"),
            ],
        })
        .collect();
    all.push(of(
        "SignalBehavior2",
        (Value::Enum(1), "Immediate"),
        (Value::Enum(2), "Deferred"),
    ));
    all.push(of(
        "StreamingEnabled",
        (Value::Bool(false), "false"),
        (Value::Bool(true), "true"),
    ));
    all.push(of(
        "PhysicsSteppingMethod",
        (Value::Enum(1), "Fixed"),
        (Value::Enum(2), "Adaptive"),
    ));
    all
}

/// How each of `count` settings is set in each of the eight places. The first
/// has all of them off. Of the other seven each setting is on in four, no two
/// in the same four: then any two are both on somewhere, and each is on
/// somewhere without the other. There are 35 ways to pick four of seven.
pub fn mixed(count: usize) -> Vec<[bool; PLACES]> {
    let fours = (0u32..1 << (PLACES - 1)).filter(|places| places.count_ones() == 4);
    let all: Vec<[bool; PLACES]> = fours
        .map(|places| std::array::from_fn(|k| k > 0 && places >> (k - 1) & 1 == 1))
        .take(count)
        .collect();
    assert!(
        all.len() == count,
        "more settings than eight places can mix"
    );
    all
}

/// What a test that fails in these places needs, by how their settings stand:
/// one setting if one says it, or else each two that do.
pub fn blamed(all: &[Setting], sets: &[[bool; PLACES]], failed: [bool; PLACES]) -> Vec<String> {
    let ways: Vec<(usize, bool)> = (0..all.len())
        .flat_map(|k| [(k, false), (k, true)])
        .collect();
    let holds = |with: &[(usize, bool)]| {
        (0..PLACES).all(|p| with.iter().all(|&(k, on)| sets[k][p] == on) == failed[p])
    };
    let one: Vec<String> = ways
        .iter()
        .filter(|w| holds(&[**w]))
        .map(|&(k, on)| all[k].said(on))
        .collect();
    if !one.is_empty() {
        return one;
    }
    let mut two = Vec::new();
    for (n, a) in ways.iter().enumerate() {
        for b in &ways[n + 1..] {
            if a.0 != b.0 && holds(&[*a, *b]) {
                two.push(format!("{} and {}", all[a.0].said(a.1), all[b.0].said(b.1)));
            }
        }
    }
    two
}

/// A line without its numbers, each a `#`, and those numbers.
fn shape(line: &str) -> (String, Vec<f64>) {
    let mut text = String::new();
    let mut numbers = Vec::new();
    let mut rest = line;
    while let Some(at) = rest.find(|c: char| c.is_ascii_digit()) {
        let minus = rest[..at].ends_with('-');
        text.push_str(&rest[..at - usize::from(minus)]);
        let number = &rest[at..];
        let mut end = 0;
        for (i, c) in number.char_indices() {
            let dot = c == '.' && number[i + 1..].starts_with(|c: char| c.is_ascii_digit());
            if !c.is_ascii_digit() && !dot {
                break;
            }
            end = i + 1;
        }
        let value: f64 = number[..end].parse().unwrap_or(0.0);
        numbers.push(if minus { -value } else { value });
        text.push('#');
        rest = &number[end..];
    }
    text.push_str(rest);
    (text, numbers)
}

/// How often as far apart as places set alike must places set otherwise lie,
/// for a number that isn't the same twice, such as a time. With the 25
/// settings about one number in a hundred gets that far by chance.
const APART: f64 = 5.0;

/// What a test printed in each place, where it differs: which line, how, and
/// which setting it goes with. A test that says how far a ball rolled or how
/// long a step took needs no `expect` for it.
pub fn told(all: &[Setting], sets: &[[bool; PLACES]], said: &[Vec<String>]) -> Vec<String> {
    let mut shapes: Vec<String> = Vec::new();
    let mut found: Vec<Vec<Vec<Vec<f64>>>> = Vec::new();
    for (p, lines) in said.iter().enumerate() {
        for line in lines {
            let (text, numbers) = shape(line);
            let k = shapes.iter().position(|s| *s == text).unwrap_or_else(|| {
                shapes.push(text);
                found.push(vec![Vec::new(); PLACES]);
                shapes.len() - 1
            });
            found[k][p].push(numbers);
        }
    }
    let mut out = Vec::new();
    for (text, places) in shapes.iter().zip(&found) {
        let here: [bool; PLACES] = std::array::from_fn(|p| !places[p].is_empty());
        if here != [true; PLACES] {
            for why in blamed(all, sets, here).into_iter().take(1) {
                out.push(format!("prints `{text}` only where {why}"));
            }
            continue;
        }
        let count = places[0][0].len();
        for n in 0..count {
            let means: [f64; PLACES] = std::array::from_fn(|p| {
                places[p].iter().map(|row| row[n]).sum::<f64>() / places[p].len() as f64
            });
            let Some((k, off, on, sure)) = goes_with(sets, &means) else {
                continue;
            };
            let which = if count == 1 {
                String::new()
            } else {
                format!(", number {} of {count}", n + 1)
            };
            let sure = if sure.is_infinite() {
                "the same in each such place".to_string()
            } else {
                format!("{sure:.0} times as far apart as places set alike")
            };
            out.push(format!(
                "`{text}`{which}: {} where {}, {} where {} ({sure})",
                short(off),
                all[k].said(false),
                short(on),
                all[k].said(true)
            ));
        }
    }
    out
}

/// A number with four digits that count.
fn short(n: f64) -> String {
    if n == 0.0 {
        return "0".into();
    }
    let digits = (3 - n.abs().log10().floor() as i32).clamp(0, 6) as usize;
    let text = format!("{n:.digits$}");
    if text.contains('.') {
        text.trim_end_matches('0').trim_end_matches('.').to_string()
    } else {
        text
    }
}

/// The setting that a number goes with: its mean where that is off, where it
/// is on, and how far apart they lie, beside places that are set alike. A
/// hundredth at least, since less than that is nobody's trouble.
fn goes_with(sets: &[[bool; PLACES]], means: &[f64; PLACES]) -> Option<(usize, f64, f64, f64)> {
    let mut best: Option<(usize, f64, f64, f64)> = None;
    for (k, set) in sets.iter().enumerate() {
        let of = |on: bool| -> Vec<f64> {
            (0..PLACES)
                .filter(|&p| set[p] == on)
                .map(|p| means[p])
                .collect()
        };
        let (off, on) = (of(false), of(true));
        let mean = |v: &[f64]| v.iter().sum::<f64>() / v.len() as f64;
        let (a, b) = (mean(&off), mean(&on));
        let least = (a.abs().max(b.abs()) * 0.01).max(1e-9);
        if (a - b).abs() < least {
            continue;
        }
        let square = |v: &[f64], m: f64| v.iter().map(|x| (x - m) * (x - m)).sum::<f64>();
        let within = ((square(&off, a) + square(&on, b)) / (PLACES - 2) as f64).sqrt();
        let sure = if within < least * 0.01 {
            f64::INFINITY
        } else {
            (a - b).abs() / within
        };
        if sure >= APART && best.is_none_or(|b| sure > b.3) {
            best = Some((k, a, b, sure));
        }
    }
    best
}

/// A place file as Roblox gives it: a place, or a Roblox Archive around one.
struct PlaceFile {
    dom: Dom,
    archive: Option<crate::archive::Archive>,
}

impl PlaceFile {
    fn read(bytes: &[u8]) -> Result<PlaceFile, String> {
        if crate::archive::is_archive(bytes) {
            let archive = crate::archive::read(bytes)?;
            let dom = Dom::read(&archive.place)?;
            Ok(PlaceFile {
                dom,
                archive: Some(archive),
            })
        } else if bytes.starts_with(b"<roblox ") {
            let text = std::str::from_utf8(bytes).map_err(|e| e.to_string())?;
            Ok(PlaceFile {
                dom: crate::place::xml::read(text)?.0,
                archive: None,
            })
        } else {
            Ok(PlaceFile {
                dom: Dom::read(bytes)?,
                archive: None,
            })
        }
    }

    fn write(&self) -> Result<Vec<u8>, String> {
        let place = self.dom.write()?;
        match &self.archive {
            Some(a) => {
                let mut a = a.clone();
                a.place = place;
                a.write()
            }
            None => Ok(place),
        }
    }
}

/// The switches a place leaves at `Default`: those it doesn't hold, or holds
/// as `Default`.
pub fn left_at_default(dom: &Dom, all: &[Switch]) -> Vec<Switch> {
    all.iter()
        .filter(|s| {
            let held = dom
                .child_of_class(None, &s.service)
                .and_then(|i| dom.instances[i].get(&s.name));
            matches!(held, None | Some(Value::Enum(DEFAULT)))
        })
        .cloned()
        .collect()
}

/// Sets each switch to `Enabled`, making its service where the place has none.
pub fn turn_on(dom: &mut Dom, on: &[Switch]) {
    for s in on {
        let i = dom.service(&s.service);
        dom.instances[i].set(&s.name, Value::Enum(ENABLED));
    }
}

/// The test place, downloaded, and where its trial versions go.
pub struct Trial {
    /// The universe and place the versions are saved to, and run on.
    pub place: (u64, u64),
    /// The test place as it was, saved back when the versions went to it.
    original: Vec<u8>,
    restore: bool,
    /// The switches the test place leaves at `Default`.
    pub left: Vec<Switch>,
}

impl Trial {
    /// Downloads the test place; the versions go to `scratch` when named.
    pub fn start(test: (u64, u64), scratch: Option<u64>) -> Result<Trial, String> {
        let original = crate::publish::download(test.1, None)?;
        let file = PlaceFile::read(&original)
            .map_err(|e| format!("the test place {} as Roblox gives it: {e}", test.1))?;
        let left = left_at_default(&file.dom, &switches());
        let (place, restore) = match scratch {
            Some(p) if p != test.1 => ((crate::cloud::universe_of(p)?, p), false),
            _ => (test, true),
        };
        Ok(Trial {
            place,
            original,
            restore,
            left,
        })
    }

    /// Saves the test place with these switches on as a new version of the
    /// trial's place, and gives its number.
    pub fn save_with(&self, on: &[Switch]) -> Result<u64, String> {
        let mut file = PlaceFile::read(&self.original)?;
        turn_on(&mut file.dom, on);
        upload_bytes(self.place.1, &file.write()?)
    }

    /// Saves the test place with each setting as one of the eight places has
    /// it, and gives the version's number.
    pub fn save_mixed(
        &self,
        all: &[Setting],
        sets: &[[bool; PLACES]],
        place: usize,
    ) -> Result<u64, String> {
        let mut file = PlaceFile::read(&self.original)?;
        for (setting, set) in all.iter().zip(sets) {
            let i = file.dom.service(&setting.switch.service);
            let (value, _) = &setting.values[set[place] as usize];
            file.dom.instances[i].set(&setting.switch.name, value.clone());
        }
        upload_bytes(self.place.1, &file.write()?)
    }

    /// Saves the test place back as it was, when the versions went to it;
    /// gives that version's number.
    pub fn finish(&self) -> Result<Option<u64>, String> {
        if !self.restore {
            return Ok(None);
        }
        upload_bytes(self.place.1, &self.original).map(Some)
    }
}

fn upload_bytes(place: u64, bytes: &[u8]) -> Result<u64, String> {
    let file = std::env::temp_dir().join(format!("rivet-next-{}-{place}.rbxl", std::process::id()));
    std::fs::write(&file, bytes).map_err(|e| format!("{}: {e}", file.display()))?;
    let saved = crate::publish::upload(place, Path::new(&file), false);
    let _ = std::fs::remove_file(&file);
    saved
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rollouts_list_services_and_names() {
        let all = switches();
        assert!(all.len() >= 20);
        assert!(all.contains(&Switch {
            service: "Workspace".into(),
            name: "UseFixedSimulation".into()
        }));
    }

    #[test]
    fn each_two_settings_meet_in_all_four_ways_and_none_is_set_like_another() {
        let all = settings();
        let sets = mixed(all.len());
        for (n, a) in sets.iter().enumerate() {
            for b in &sets[n + 1..] {
                for (one, other) in [(false, false), (false, true), (true, false), (true, true)] {
                    assert!((0..PLACES).any(|p| a[p] == one && b[p] == other));
                }
                assert!((0..PLACES).any(|p| a[p] == b[p]), "{a:?} {b:?}");
            }
        }
        assert!(sets.iter().all(|s| !s[0]));
    }

    #[test]
    fn the_places_a_test_fails_in_say_which_setting_it_was() {
        let all = settings();
        let sets = mixed(all.len());
        for (k, setting) in all.iter().enumerate() {
            for on in [false, true] {
                let failed = sets[k].map(|s| s == on);
                assert_eq!(blamed(&all, &sets, failed), [setting.said(on)]);
            }
        }
        // Two of them together: they are among the few that fit.
        let failed = std::array::from_fn(|p| sets[3][p] && !sets[20][p]);
        let both = format!("{} and {}", all[3].said(true), all[20].said(false));
        assert!(blamed(&all, &sets, failed).contains(&both));
        assert_eq!(blamed(&all, &sets, [true; PLACES]), Vec::<String>::new());
    }

    #[test]
    fn what_a_test_prints_is_laid_beside_the_settings() {
        let all = settings();
        let sets = mixed(all.len());
        let which = 7;
        let said: Vec<Vec<String>> = (0..PLACES)
            .map(|p| {
                let on = sets[which][p];
                vec![
                    format!("fell {} studs in 2 s", if on { -31.5 } else { -33.25 }),
                    format!("a step: {} ms", 4.0 + p as f64 * 0.01),
                    format!(
                        "load {:.2} ms",
                        if on { 6.0 } else { 3.0 } + p as f64 * 0.02
                    ),
                    if on { "a, then b" } else { "b, then a" }.to_string(),
                ]
            })
            .collect();
        let told = told(&all, &sets, &said);
        assert_eq!(told.len(), 4, "{told:#?}");
        let (off, on) = (all[which].said(false), all[which].said(true));
        assert_eq!(
            told[0],
            format!(
                "`fell # studs in # s`, number 1 of 2: -33.25 where {off}, -31.5 where {on} (the same in each such place)"
            )
        );
        assert!(told[1].starts_with("`load # ms`: 3.0") && told[1].contains(&on));
        assert_eq!(told[2], format!("prints `b, then a` only where {off}"));
        assert_eq!(told[3], format!("prints `a, then b` only where {on}"));
    }

    #[test]
    fn only_switches_at_default_are_turned_on() {
        let mut dom = Dom::default();
        let w = dom.service("Workspace");
        dom.instances[w].set("UseFixedSimulation", Value::Enum(ENABLED));
        dom.instances[w].set("TouchEventsUseCollisionGroups", Value::Enum(1));
        dom.instances[w].set("ExpandedTerrain", Value::Enum(DEFAULT));
        let all = switches();
        let left = left_at_default(&dom, &all);
        let named: Vec<String> = left.iter().map(|s| s.to_string()).collect();
        assert!(!named.contains(&"Workspace.UseFixedSimulation".to_string()));
        assert!(!named.contains(&"Workspace.TouchEventsUseCollisionGroups".to_string()));
        assert!(named.contains(&"Workspace.ExpandedTerrain".to_string()));
        assert!(named.contains(&"SoundService.AudioApiByDefault".to_string()));
        turn_on(&mut dom, &left);
        assert!(left_at_default(&dom, &all).is_empty());
        let back = Dom::read(&dom.write().unwrap()).unwrap();
        let w = back.child_of_class(None, "Workspace").unwrap();
        assert_eq!(
            back.instances[w].get("ExpandedTerrain"),
            Some(&Value::Enum(ENABLED))
        );
        assert_eq!(
            back.instances[w].get("TouchEventsUseCollisionGroups"),
            Some(&Value::Enum(1))
        );
    }
}

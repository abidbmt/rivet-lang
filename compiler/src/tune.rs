//! The game's numbers while `rivet dev` runs: what the panel in Studio shows
//! and turns, what a running match has, and what a file gets back.
//!
//! `rivet dev` hands each good build here (`Tune::built`), and the panel each
//! number its owner turned (`Tune::set`). What comes out:
//!
//! - `values`, every number in the table's order, which the playtest's server
//!   puts into the match (`runtime::NUMBERS`) as soon as they change;
//! - `starts`, which rises when a build holds more than other numbers, so the
//!   match has to start again, with the reason in a line (`why`);
//! - `write`, the files with the panel's numbers in them, each in its place,
//!   everything around it as it was.
//!
//! Two sets, A and B, are kept for comparing: the match and the files have
//! the one that is played. The other is kept in `build/compare.json`.

pub mod sliders;

use std::collections::{BTreeMap, HashMap, HashSet};
use std::path::{Path, PathBuf};
use std::time::{Duration, Instant};

use crate::json::{Json, obj};
use crate::numbers::{Number, When};
use crate::source::SourceFile;
use crate::syntax::lexer::{Tok, lex_partial};

/// The set not played, in the build folder.
pub const COMPARE: &str = "compare.json";

/// How long after the panel's last change its numbers go into the files: a
/// slider still being pulled writes nothing.
pub const STILL: Duration = Duration::from_millis(600);

/// One number, as the panel shows it.
struct Shown {
    number: Number,
    /// The file it is in, by its path in the game's folder, and where there.
    file: String,
    from: usize,
    to: usize,
    line: u32,
}

impl Shown {
    /// What it is called over builds: a set and a range are kept by it.
    fn key(&self) -> String {
        format!("{} {}", self.file, self.number.name)
    }

    fn at(&self) -> String {
        format!("{}:{}", self.file, self.line)
    }

    /// Its name, or where it is when it has none.
    fn called(&self) -> String {
        if self.number.name.is_empty() {
            self.at()
        } else {
            format!("{} ({})", self.number.name, self.at())
        }
    }
}

/// A slider's ends and its step.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Range {
    pub low: f64,
    pub high: f64,
    pub step: f64,
}

/// A number the panel turned that the build doesn't hold yet.
struct Turned {
    value: f64,
    /// Once a file has it: what the file had before, which a build begun
    /// before the write still shows.
    over: Option<f64>,
}

#[derive(Default)]
pub struct Tune {
    root: PathBuf,
    build: PathBuf,
    /// The build's code, by name (`numbers::code`), and everything in it that
    /// isn't the game's own code.
    code: String,
    rest: String,
    kept: String,
    files: BTreeMap<String, String>,
    numbers: Vec<Shown>,
    /// Every number as the match has it.
    values: Vec<f64>,
    turned: HashMap<usize, Turned>,
    last: Option<Instant>,
    ranges: HashMap<String, Range>,
    /// Counts the changes to `values`, the sets and the list.
    pub seq: usize,
    /// The `seq` the list of numbers last changed at.
    pub listed: usize,
    /// Counts the builds a running match has to start again for.
    pub starts: usize,
    /// Why it had to, the last time.
    pub why: String,
    /// What the last build brings a match that goes on; empty when there is
    /// nothing to say.
    pub said: String,
    /// A restart asked for while the files were being written.
    again: bool,
    /// Whether a number that shows only after a restart was turned since the
    /// match began.
    due: bool,
    /// Which set is played, 0 for A; and the other, once there are two.
    set: usize,
    other: Option<HashMap<String, f64>>,
}

/// What `Tune` needs of a build.
pub struct Build<'a> {
    pub file: &'a SourceFile,
    pub numbers: &'a [Number],
    pub code: &'a str,
    /// Stands for the packages and settings that come with it, and for what
    /// the game keeps in its place/ folder.
    pub rest: &'a str,
    pub kept: &'a str,
}

impl Tune {
    /// For a game's folder and the build folder of the place played.
    pub fn new(root: &Path, build: &Path) -> Tune {
        let mut t = Tune {
            root: root.to_path_buf(),
            build: build.to_path_buf(),
            ..Tune::default()
        };
        if let Ok(text) = std::fs::read_to_string(build.join(COMPARE))
            && let Ok(j) = crate::json::parse(&text)
        {
            t.set = usize::from(j.get_str("playing") == Some("B"));
            if let Json::Obj(all) = j.at("other") {
                t.other = Some(
                    all.iter()
                        .filter_map(|(k, v)| Some((k.clone(), v.num()?)))
                        .collect(),
                );
            }
        }
        t
    }

    /// A build that compiled. A number the panel turned and no file has yet
    /// stays as it was turned.
    pub fn built(&mut self, b: Build) {
        let files: BTreeMap<String, String> = b
            .file
            .parts
            .iter()
            .enumerate()
            .filter(|(_, p)| !crate::framework::owns(&p.name))
            .map(|(i, p)| {
                let end = b
                    .file
                    .parts
                    .get(i + 1)
                    .map_or(b.file.text.len(), |n| n.start as usize);
                let text = &b.file.text[p.start as usize..end];
                (p.name.clone(), text.to_string())
            })
            .collect();
        let numbers: Vec<Shown> = b
            .numbers
            .iter()
            .map(|n| {
                let part = &b.file.parts[b.file.part_at(n.span.start)];
                Shown {
                    number: n.clone(),
                    file: part.name.clone(),
                    from: (n.span.start - part.start) as usize,
                    to: (n.span.end - part.start) as usize,
                    line: b.file.line(n.span.start),
                }
            })
            .collect();
        let same =
            b.code == self.code && b.rest == self.rest && numbers.len() == self.numbers.len();
        let mut values: Vec<f64> = numbers.iter().map(|n| n.number.value).collect();

        // What the panel turned is the newest, until a file says otherwise.
        let mut turned = HashMap::new();
        for (i, t) in std::mem::take(&mut self.turned) {
            let to = if same {
                Some(i)
            } else {
                let key = self.numbers[i].key();
                numbers.iter().position(|n| n.key() == key)
            };
            let Some(to) = to else { continue };
            let now = values[to];
            let stale = t.over.is_none_or(|was| was == now);
            if now != t.value && stale {
                values[to] = t.value;
                turned.insert(to, t);
            }
        }
        self.turned = turned;

        self.said.clear();
        if self.numbers.is_empty() && self.files.is_empty() {
            // The first build: no match runs an older one.
        } else if !same {
            self.start(why(&self.files, &files, &numbers, b.rest != self.rest));
        } else {
            let changed: Vec<usize> = (0..values.len())
                .filter(|&i| values[i] != self.values[i])
                .collect();
            let used = changed
                .iter()
                .find(|&&i| numbers[i].number.when == When::Start);
            if let Some(&i) = used {
                self.start(format!(
                    "{} is read only as the match starts",
                    numbers[i].called()
                ));
            } else {
                self.said = match changed.as_slice() {
                    [] if b.kept != self.kept => {
                        "what place/ holds shows in the next playtest".to_string()
                    }
                    // The panel's own, which a file now has.
                    [] => String::new(),
                    [i] => format!(
                        "{} is now {}, and the match goes on",
                        numbers[*i].called(),
                        values[*i]
                    ),
                    all => format!("{} numbers changed, and the match goes on", all.len()),
                };
            }
        }
        if self.again && self.turned.is_empty() {
            self.start(ASKED.to_string());
        }

        self.code = b.code.to_string();
        self.rest = b.rest.to_string();
        self.kept = b.kept.to_string();
        self.files = files;
        self.numbers = numbers;
        self.values = values;
        self.seq += 1;
        self.listed = self.seq;
    }

    fn start(&mut self, why: String) {
        self.starts += 1;
        self.why = why;
        self.again = false;
        self.due = false;
    }

    /// The panel turned a number of the build named `code`. Says whether it
    /// was one.
    pub fn set(&mut self, code: &str, n: usize, value: f64, done: bool) -> bool {
        if code != self.code || n >= self.numbers.len() || !value.is_finite() {
            return false;
        }
        let value = if self.numbers[n].number.whole {
            value.round()
        } else {
            value
        } + 0.0;
        self.turn(n, value);
        // One pulled to an end of its slider gets a longer one.
        let r = self.range(n);
        if done && (value <= r.low && r.low < 0.0 || value >= r.high) {
            self.ranges
                .insert(self.numbers[n].key(), range(&self.numbers[n].number, value));
            self.listed = self.seq + 1;
        }
        self.seq += 1;
        self.last = Some(Instant::now());
        true
    }

    fn turn(&mut self, n: usize, value: f64) {
        if self.values[n] == value {
            return;
        }
        self.values[n] = value;
        self.due |= matches!(self.numbers[n].number.when, When::Start | When::Part);
        if self.numbers[n].number.value == value
            && self.turned.get(&n).is_none_or(|t| t.over.is_none())
        {
            self.turned.remove(&n);
        } else {
            self.turned.insert(n, Turned { value, over: None });
        }
    }

    /// Plays the other set. The first time, both are what is played now.
    pub fn flip(&mut self) {
        let now: HashMap<String, f64> = self
            .numbers
            .iter()
            .zip(&self.values)
            .filter(|(s, _)| !s.number.name.is_empty())
            .map(|(s, &v)| (s.key(), v))
            .collect();
        let other = self.other.replace(now).unwrap_or_default();
        self.set = 1 - self.set;
        for n in 0..self.numbers.len() {
            if let Some(&v) = other.get(&self.numbers[n].key())
                && !self.numbers[n].number.name.is_empty()
            {
                self.turn(n, v);
            }
        }
        self.seq += 1;
        self.last = Some(Instant::now());
        self.save();
    }

    /// Ends comparing: the set that is played is the only one, and A again.
    pub fn one(&mut self) {
        self.set = 0;
        self.other = None;
        self.seq += 1;
        self.save();
    }

    fn save(&self) {
        let path = self.build.join(COMPARE);
        let _ = match &self.other {
            None => std::fs::remove_file(path),
            Some(all) => {
                let mut all: Vec<(String, Json)> = all
                    .iter()
                    .map(|(k, v)| (k.clone(), Json::from(*v)))
                    .collect();
                all.sort_by(|a, b| a.0.cmp(&b.0));
                let j = obj![("playing", self.playing()), ("other", Json::Obj(all))];
                std::fs::write(path, j.write())
            }
        };
    }

    fn playing(&self) -> &'static str {
        if self.set == 0 { "A" } else { "B" }
    }

    /// The panel's button: the match starts again, with the numbers as they
    /// are. Those no file has yet go in first. Says whether it starts now.
    pub fn restart(&mut self) -> bool {
        self.seq += 1;
        if self.turned.is_empty() {
            self.start(ASKED.to_string());
            return true;
        }
        self.again = true;
        self.last = None;
        false
    }

    /// A playtest began, on the newest build.
    pub fn began(&mut self) {
        self.due = false;
    }

    /// How long until the panel's numbers are to be written, or `None` when
    /// every file has them.
    pub fn waits(&self) -> Option<Duration> {
        self.turned.values().any(|t| t.over.is_none()).then(|| {
            self.last
                .map_or(Duration::ZERO, |at| STILL.saturating_sub(at.elapsed()))
        })
    }

    /// Writes the panel's numbers into their files, and gives a line for each
    /// written. A file that changed since the build is left for the next
    /// build, which knows where its numbers are.
    pub fn write(&mut self) -> Vec<String> {
        let mut said = Vec::new();
        let mut by_file: BTreeMap<String, Vec<usize>> = BTreeMap::new();
        for (&n, t) in &self.turned {
            if t.over.is_none() {
                by_file
                    .entry(self.numbers[n].file.clone())
                    .or_default()
                    .push(n);
            }
        }
        for (file, mut all) in by_file {
            let path = self.root.join(&file);
            let Ok(now) = std::fs::read_to_string(&path) else {
                continue;
            };
            let built = &self.files[&file];
            // The source ends each file in a line break, which it may not have.
            if now != *built && format!("{now}\n") != *built {
                continue;
            }
            all.sort_by_key(|&n| std::cmp::Reverse(self.numbers[n].from));
            let mut text = now;
            for &n in &all {
                let s = &self.numbers[n];
                text = put(&text, s.from, s.to, self.values[n], s.number.whole);
            }
            if let Err(e) = std::fs::write(&path, &text) {
                said.push(format!("{file} not written: {e}"));
                continue;
            }
            for &n in all.iter().rev() {
                let s = &self.numbers[n];
                let was = s.number.value;
                said.push(format!("{}: {was} to {}", s.called(), self.values[n]));
                self.turned.get_mut(&n).unwrap().over = Some(was);
            }
        }
        said
    }

    fn range(&self, n: usize) -> Range {
        let s = &self.numbers[n];
        match self.ranges.get(&s.key()) {
            Some(r) => *r,
            None => range(&s.number, s.number.value),
        }
    }

    /// Everything for the panel and the match, as JSON: the list of numbers
    /// when it changed after `have`, and the rest always.
    pub fn json(&mut self, have: usize) -> Json {
        let mut out = obj![
            ("seq", self.seq),
            ("listed", self.listed),
            ("starts", self.starts),
            ("code", self.code.as_str()),
            ("playing", self.playing()),
            ("due", self.due),
        ];
        let texts: Vec<String> = self.values.iter().map(|v| format!("{v}")).collect();
        out.set("values", Json::from(texts.join(" ")));
        if let Some(other) = &self.other {
            let all = self
                .numbers
                .iter()
                .enumerate()
                .filter(|(n, s)| other.get(&s.key()).is_some_and(|v| *v != self.values[*n]))
                .map(|(n, s)| ((n + 1).to_string(), Json::from(other[&s.key()])));
            out.set("other", Json::Obj(all.collect()));
        }
        if have < self.listed || have == 0 {
            // A range stays as it is while its slider is used.
            let mut list = Vec::new();
            let mut order: Vec<usize> = (0..self.numbers.len())
                .filter(|&n| {
                    let s = &self.numbers[n].number;
                    !s.name.is_empty() && s.when != When::Unused
                })
                .collect();
            order.sort_by(|&a, &b| {
                let (a, b) = (&self.numbers[a], &self.numbers[b]);
                a.file.cmp(&b.file).then(a.from.cmp(&b.from))
            });
            for n in order {
                let mut r = self.range(n);
                let v = self.values[n];
                if v < r.low || v > r.high {
                    r = range(&self.numbers[n].number, v);
                }
                self.ranges.insert(self.numbers[n].key(), r);
                let s = &self.numbers[n];
                let (above, mut beside) = notes(&self.files[&s.file], s.from);
                if let Some(sum) = sum(&self.files[&s.file], s) {
                    beside = format!("of {sum}  {beside}").trim_end().to_string();
                }
                list.push(obj![
                    ("n", n + 1),
                    ("name", s.number.name.as_str()),
                    ("file", s.file.as_str()),
                    ("line", s.line),
                    ("above", above),
                    ("beside", beside),
                    ("when", s.number.when.name()),
                    ("whole", s.number.whole),
                    ("low", r.low),
                    ("high", r.high),
                    ("step", r.step),
                ]);
            }
            out.set("list", Json::from(list));
        }
        out
    }
}

/// Why a match starts again when the panel's button is pressed.
const ASKED: &str = "you asked for it";

/// The first thing that differs between two builds and is more than a number
/// a running match can take.
fn why(
    old: &BTreeMap<String, String>,
    new: &BTreeMap<String, String>,
    numbers: &[Shown],
    rest: bool,
) -> String {
    let open: HashSet<(&str, usize)> = numbers.iter().map(|n| (n.file.as_str(), n.to)).collect();
    for (name, text) in new {
        let Some(was) = old.get(name) else {
            return format!("{name} is new");
        };
        if was == text {
            continue;
        }
        let (a, b) = (lex_partial(was), lex_partial(text));
        for (i, t) in b.iter().enumerate() {
            let line = text[..t.span.start as usize].matches('\n').count() + 1;
            match (a.get(i).map(|t| &t.tok), &t.tok) {
                (Some(x), y) if x == y => {}
                (Some(Tok::Number(..)), Tok::Number(..)) => {
                    if !open.contains(&(name.as_str(), t.span.end as usize)) {
                        return format!("{name}:{line} changes a number inside the code");
                    }
                }
                _ => return format!("{name}:{line} changes more than a number"),
            }
        }
        if a.len() > b.len() {
            return format!("{name} changes more than a number");
        }
    }
    if let Some(gone) = old.keys().find(|k| !new.contains_key(*k)) {
        return format!("{gone} is gone");
    }
    if rest {
        "the game's packages or settings changed".to_string()
    } else {
        "its Luau changed".to_string()
    }
}

/// A number as Rivet writes it where `old` was: whole where it has to be, and
/// with a `.0` where the old one had its point.
fn literal(old: &str, value: f64, whole: bool) -> String {
    let mut text = format!("{value}");
    if !whole && old.contains('.') && !text.contains('.') {
        text.push_str(".0");
    }
    if old.contains('_')
        && let Some(digits) = text.split('.').next().map(|d| d.trim_start_matches('-'))
        && digits.len() > 3
    {
        let mut grouped = String::new();
        for (i, c) in digits.chars().enumerate() {
            if i > 0 && (digits.len() - i).is_multiple_of(3) {
                grouped.push('_');
            }
            grouped.push(c);
        }
        text = text.replacen(digits, &grouped, 1);
    }
    text
}

/// `text` with the number from `from` to `to` replaced. A comment set apart
/// from the code on its line stays in its column.
fn put(text: &str, from: usize, to: usize, value: f64, whole: bool) -> String {
    let mut new = literal(&text[from..to], value, whole);
    if value < 0.0 && !text[from..to].starts_with('-') {
        // `a - 2` must not become `a --2`, a comment.
        let before = text[..from].trim_end().chars().next_back();
        let after = text[to..].trim_start_matches([' ', '\t']);
        let alone = before.is_none_or(|c| "=:(,[{".contains(c))
            && (after.is_empty() || after.starts_with([',', ')', ']', '}', '\r', '\n', '-']))
            && (!after.starts_with('-') || after.starts_with("--"));
        if !alone {
            new = format!("({new})");
        }
    }
    let end = to + text[to..].find(['\n', '\r']).unwrap_or(text.len() - to);
    let mut rest = text[to..end].to_string();
    if let Some(at) = comment(&rest) {
        let code = rest[..at].trim_end_matches(' ').len();
        let gap = at - code;
        if gap > 1 {
            let gap = (gap + (to - from)).saturating_sub(new.len()).max(1);
            rest = format!("{}{}{}", &rest[..code], " ".repeat(gap), &rest[at..]);
        }
    }
    format!("{}{new}{rest}{}", &text[..from], &text[end..])
}

/// Where a line's comment begins, one inside a string aside.
fn comment(line: &str) -> Option<usize> {
    let b = line.as_bytes();
    let mut inside = false;
    let mut i = 0;
    while i < b.len() {
        match b[i] {
            b'\\' if inside => i += 1,
            b'"' => inside = !inside,
            b'-' if !inside && b.get(i + 1) == Some(&b'-') => return Some(i),
            _ => {}
        }
        i += 1;
    }
    None
}

/// What the file says of a number: the comment right above its line, and the
/// one at its line's end.
fn notes(text: &str, from: usize) -> (String, String) {
    let start = text[..from].rfind('\n').map_or(0, |i| i + 1);
    let line = text[start..].lines().next().unwrap_or("");
    let said = |line: &str| -> Option<String> {
        let line = line.trim();
        let line = line.strip_prefix("--")?;
        Some(line.trim_start_matches('-').trim().to_string())
    };
    let beside = comment(line)
        .and_then(|at| said(&line[at..]))
        .unwrap_or_default();
    let mut above: Vec<String> = text[..start].lines().rev().map_while(said).collect();
    above.reverse();
    (above.join(" "), beside)
}

/// The sum a number is one part of, `1 / STEPS`, when its line is all of the
/// name's value.
fn sum(text: &str, s: &Shown) -> Option<String> {
    let start = text[..s.from].rfind('\n').map_or(0, |i| i + 1);
    let line = text[start..].lines().next()?;
    let line = &line[..comment(line).unwrap_or(line.len())];
    let (name, value) = line.split_once(" = ")?;
    let own = s.number.name.rsplit('.').next()?;
    let words = name.split(|c: char| !c.is_alphanumeric() && c != '_');
    let value = value.trim();
    (words.into_iter().any(|w| w == own)
        && value != &text[s.from..s.to]
        && !value.ends_with(['(', '[', '{', ',']))
    .then(|| value.to_string())
}

/// The next longer of the lengths a slider has: 1, 1.5, 2, 3, 4, 5, 6 or 8,
/// ten times that, and so on.
fn round_up(v: f64) -> f64 {
    let ten = 10f64.powf(v.log10().floor());
    for d in [1.0, 1.5, 2.0, 3.0, 4.0, 5.0, 6.0, 8.0] {
        if v <= d * ten * 1.000001 {
            return tidy(d * ten);
        }
    }
    tidy(10.0 * ten)
}

/// 0.30000000000000004 as 0.3.
fn tidy(v: f64) -> f64 {
    format!("{v:.12}").parse().unwrap_or(v)
}

/// A slider for a number no one gave a range: from none of it to three times
/// as much; one below nothing, or a place in the world, as far to either
/// side; a part of a whole, from nothing to all.
fn range(n: &Number, value: f64) -> Range {
    let size = value.abs();
    let place = [".X", ".Y", ".Z"].iter().any(|a| n.name.ends_with(a));
    let high = if n.whole {
        round_up((size * 3.0).max(10.0))
    } else if size == 0.0 || (0.1..=1.0).contains(&size) && !place {
        1.0
    } else {
        round_up(size * 3.0)
    };
    let low = if value < 0.0 || place { -high } else { 0.0 };
    let step = if n.whole { 1.0 } else { step(high) };
    Range { low, high, step }
}

/// A two-hundredth of a slider's length, as 1, 2 or 5 of some place.
fn step(long: f64) -> f64 {
    let each = long / 200.0;
    let ten = 10f64.powf(each.log10().floor());
    let digit = [5.0, 2.0, 1.0]
        .into_iter()
        .find(|d| d * ten <= each * 1.000001)
        .unwrap_or(1.0);
    tidy(digit * ten)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_number_goes_in_and_the_rest_stays() {
        let line = "    walk: number = 2.8    -- metres\r\n    b: int = 3\r\n";
        let from = line.find("2.8").unwrap();
        assert_eq!(
            put(line, from, from + 3, 4.25, false),
            "    walk: number = 4.25   -- metres\r\n    b: int = 3\r\n"
        );
        assert_eq!(
            put(line, from, from + 3, 3.0, false),
            "    walk: number = 3.0    -- metres\r\n    b: int = 3\r\n"
        );
        let at = |text: &str, old: &str, v: f64| {
            let from = text.find(old).unwrap();
            put(text, from, from + old.len(), v, false)
        };
        assert_eq!(at("let A = B - 2\n", "2", -3.0), "let A = B - (-3)\n");
        assert_eq!(at("let A = 2 -- x", "2", -3.0), "let A = -3 -- x");
        assert_eq!(at("let A = -2", "-2", 30.0), "let A = 30");
        assert_eq!(at("f(\"--\", 2)  -- x", "2", 10.0), "f(\"--\", 10) -- x");
        assert_eq!(
            at("let A = 10_000", "10_000", 2500000.0),
            "let A = 2_500_000"
        );
    }

    #[test]
    fn a_slider_fits_its_number() {
        let of = |name: &str, value: f64, whole: bool| {
            let n = Number {
                span: crate::source::Span { start: 0, end: 0 },
                value,
                whole,
                name: name.into(),
                when: When::Now,
            };
            let r = range(&n, value);
            (r.low, r.high, r.step)
        };
        assert_eq!(of("walk", 2.8, false), (0.0, 10.0, 0.05));
        assert_eq!(of("share", 0.3, false), (0.0, 1.0, 0.005));
        assert_eq!(of("stray", 0.017, false), (0.0, 0.06, 0.0002));
        assert_eq!(of("rounds", 30.0, true), (0.0, 100.0, 1.0));
        assert_eq!(of("team", 2.0, true), (0.0, 10.0, 1.0));
        assert_eq!(of("drop", -20.0, false), (-60.0, 60.0, 0.2));
        assert_eq!(of("SPAWN.X", 0.5, false), (-1.5, 1.5, 0.005));
    }

    #[test]
    fn the_comments_of_a_number() {
        let text = "-- Far.\n\n-- One,\n-- and two.\nlet A = 1 --- here\nlet B = 2\n";
        let at = |s: &str| notes(text, text.find(s).unwrap());
        assert_eq!(at("1"), ("One, and two.".into(), "here".into()));
        assert_eq!(at("2\n"), (String::new(), String::new()));
    }
}

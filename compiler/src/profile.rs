//! `rivet profile`: where a game's time went, by Rivet's own names and lines.
//!
//! Two profilers name Luau functions by their source, Luau name and line:
//! Studio's Script Profiler, whose export is JSON (create.roblox.com,
//! studio/optimization/scriptprofiler, read 2026-12-14), and `luau --profile`
//! off Roblox, which writes `profile.out`, one stack a line, leaf first:
//!
//! ```text
//! 27330 ./main.luau,step,120;./main.luau,,1
//! ```
//!
//! Both are read into the time each function took in all and by itself, then
//! each function of a Rivet module gets its Rivet name from the module's
//! `Luau::functions` and its place from the line map.

use std::collections::HashMap;

use crate::luau::Luau;

/// One function as a profiler names it.
#[derive(Clone, PartialEq, Eq, Hash)]
pub struct Func {
    pub source: String,
    pub name: String,
    pub line: u32,
}

/// What a profile says: each function's time in all and by itself, in
/// microseconds, and the whole time profiled.
pub struct Profile {
    pub funcs: HashMap<Func, (f64, f64)>,
    pub whole: f64,
    /// Which profiler, for the report's first line.
    pub from: &'static str,
}

/// Reads either kind of profile, by its first character.
pub fn read(text: &str) -> Result<Profile, String> {
    if text.trim_start().starts_with('{') {
        script_profiler(text)
    } else {
        luau_profile(text)
    }
}

/// `luau --profile`'s `profile.out`: a time, then the stack, leaf first,
/// each frame `source,name,line`.
pub fn luau_profile(text: &str) -> Result<Profile, String> {
    let mut funcs: HashMap<Func, (f64, f64)> = HashMap::new();
    let mut whole = 0.0;
    for line in text.lines().filter(|l| !l.trim().is_empty()) {
        let (time, stack) = line
            .split_once(' ')
            .ok_or_else(|| format!("not a line of luau --profile: {line}"))?;
        let time: f64 = time
            .parse()
            .map_err(|_| format!("not a line of luau --profile: {line}"))?;
        whole += time;
        let mut seen: Vec<Func> = Vec::new();
        for (i, frame) in stack.split(';').enumerate() {
            let mut parts = frame.rsplitn(3, ',');
            let (Some(at), Some(name), Some(source)) = (parts.next(), parts.next(), parts.next())
            else {
                return Err(format!("not a frame of luau --profile: {frame}"));
            };
            let f = Func {
                source: source.to_string(),
                name: name.to_string(),
                line: at.parse().unwrap_or(0),
            };
            let entry = funcs.entry(f.clone()).or_default();
            if i == 0 {
                entry.1 += time;
            }
            // A function on the stack twice counts once.
            if !seen.contains(&f) {
                entry.0 += time;
                seen.push(f);
            }
        }
    }
    Ok(Profile {
        funcs,
        whole,
        from: "luau --profile",
    })
}

/// The Script Profiler's export: `Functions` with their whole time, and a
/// tree of `Nodes` under each category, where a node's `FunctionIds[i]` is the
/// function called to reach its child `NodeIds[i]` (both counted from 1). A
/// function's own time is its nodes' time less their children's.
pub fn script_profiler(text: &str) -> Result<Profile, String> {
    let json = Json::parse(text)?;
    let field = |v: &Json, k: &str| v.get(k).and_then(Json::num).unwrap_or(0.0);
    let functions = json.get("Functions").map(Json::items).unwrap_or_default();
    let nodes = json.get("Nodes").map(Json::items).unwrap_or_default();
    let ids = |v: &Json, k: &str| -> Vec<usize> {
        v.get(k)
            .map(Json::items)
            .unwrap_or_default()
            .iter()
            .filter_map(|x| x.num())
            .map(|x| x as usize)
            .collect()
    };
    let func = |i: usize| -> Option<Func> {
        let f = functions.get(i.checked_sub(1)?)?;
        Some(Func {
            source: f
                .get("Source")
                .and_then(Json::str)
                .unwrap_or("")
                .to_string(),
            name: f.get("Name").and_then(Json::str).unwrap_or("").to_string(),
            line: field(f, "Line") as u32,
        })
    };
    let mut funcs: HashMap<Func, (f64, f64)> = HashMap::new();
    for (i, f) in functions.iter().enumerate() {
        if let Some(key) = func(i + 1) {
            funcs.entry(key).or_default().0 += field(f, "TotalDuration");
        }
    }
    for node in &nodes {
        for (&fid, &nid) in ids(node, "FunctionIds").iter().zip(&ids(node, "NodeIds")) {
            let (Some(key), Some(child)) =
                (func(fid), nid.checked_sub(1).and_then(|n| nodes.get(n)))
            else {
                continue;
            };
            let below: f64 = ids(child, "NodeIds")
                .iter()
                .filter_map(|&n| nodes.get(n.checked_sub(1)?))
                .map(|n| field(n, "TotalDuration"))
                .sum();
            funcs.entry(key).or_default().1 += field(child, "TotalDuration") - below;
        }
    }
    let whole = json
        .get("Categories")
        .map(Json::items)
        .unwrap_or_default()
        .iter()
        .filter_map(|c| nodes.get((field(c, "NodeId") as usize).checked_sub(1)?))
        .map(|n| field(n, "TotalDuration"))
        .sum();
    Ok(Profile {
        funcs,
        whole,
        from: "Studio's Script Profiler",
    })
}

/// A Rivet module a profile may hold, and how its source ends there: off
/// Roblox `main.luau`, on Roblox `ServerScriptService.Rivet.main`.
pub struct Module<'a> {
    pub luau: &'a Luau,
    pub ends: &'a [&'a str],
}

/// The report: each Rivet function, handler, timer, `spawn` block and remote
/// the profile saw, by its time in all, then the rest of the time.
///
/// ```text
/// 1.84 s profiled by luau --profile
///    all   self
///  99.6%   0.0%  the top level, main.rivet
///  98.9%  70.2%  step, main.rivet:65
///  28.7%  28.7%  fire, main.rivet:104
/// ```
pub fn report(p: &Profile, modules: &[Module]) -> String {
    let mut rows: HashMap<String, (f64, f64)> = HashMap::new();
    let mut ours = 0.0;
    let mut collector = 0.0;
    for (f, &(all, own)) in &p.funcs {
        // Luau's collector, which many small tables keep busy (pain 38).
        if f.name == "GC" && (f.source == "GC" || f.source.is_empty()) {
            collector += own;
            continue;
        }
        let Some(m) = modules
            .iter()
            .find(|m| m.ends.iter().any(|e| f.source.ends_with(e)))
        else {
            continue;
        };
        ours += own;
        let name = rivet_name(m.luau, f);
        let row = rows.entry(name).or_default();
        row.0 += all;
        row.1 += own;
    }
    let whole = if p.whole > 0.0 { p.whole } else { 1.0 };
    let mut out = format!("{} profiled by {}\n", seconds(p.whole), p.from);
    out.push_str("   all   self\n");
    let mut rows: Vec<(String, (f64, f64))> = rows.into_iter().collect();
    rows.sort_by(|a, b| b.1.0.total_cmp(&a.1.0).then(a.0.cmp(&b.0)));
    for (name, (all, own)) in rows {
        if all / whole < 0.001 {
            continue;
        }
        out.push_str(&format!(
            "{:>5.1}% {:>5.1}%  {name}\n",
            all / whole * 100.0,
            own / whole * 100.0
        ));
    }
    if collector / whole >= 0.001 {
        out.push_str(&format!(
            "{:>12.1}%  Luau's collector, freeing what the game no longer holds\n",
            collector / whole * 100.0
        ));
    }
    let rest = p.whole - ours - collector;
    if rest / whole >= 0.001 {
        out.push_str(&format!(
            "{:>12.1}%  outside Rivet's scripts: Roblox, other scripts and the profiler\n",
            rest / whole * 100.0
        ));
    }
    out
}

/// A function's Rivet name and place.
fn rivet_name(luau: &Luau, f: &Func) -> String {
    if let Some((_, name)) = luau.functions.iter().find(|(l, _)| *l == f.line) {
        if name.starts_with("the ") {
            return name.clone();
        }
        let line = luau.map.rivet_line(f.line).unwrap_or(0);
        return format!("{name}, {}", luau.map.place(line));
    }
    let raw = luau
        .map
        .lines
        .get((f.line as usize).wrapping_sub(1))
        .copied();
    match raw {
        // The chunk itself: the program's lines at the top level.
        _ if f.name.is_empty() && f.line <= 1 => {
            let first = luau
                .map
                .files
                .first()
                .map_or(luau.map.source.as_str(), |(n, _)| n);
            format!("the top level, {first}")
        }
        Some(line) if line != 0 => format!("a function value at {}", luau.map.place(line)),
        _ => "Rivet's own Luau".to_string(),
    }
}

fn seconds(micros: f64) -> String {
    if micros >= 1e6 {
        format!("{:.2} s", micros / 1e6)
    } else {
        format!("{:.1} ms", micros / 1e3)
    }
}

/// Just enough JSON to read the Script Profiler's export.
enum Json {
    /// `null`, `true` and `false`, which the export's fields never need.
    Other,
    Num(f64),
    Str(String),
    Arr(Vec<Json>),
    Obj(Vec<(String, Json)>),
}

impl Json {
    fn parse(text: &str) -> Result<Json, String> {
        let mut p = JsonReader {
            b: text.as_bytes(),
            at: 0,
        };
        let v = p.value()?;
        p.space();
        if p.at != p.b.len() {
            return Err(p.fail());
        }
        Ok(v)
    }

    fn get(&self, key: &str) -> Option<&Json> {
        match self {
            Json::Obj(fields) => fields.iter().find(|(k, _)| k == key).map(|(_, v)| v),
            _ => None,
        }
    }

    fn items(&self) -> Vec<&Json> {
        match self {
            Json::Arr(items) => items.iter().collect(),
            _ => Vec::new(),
        }
    }

    fn num(&self) -> Option<f64> {
        match self {
            Json::Num(n) => Some(*n),
            _ => None,
        }
    }

    fn str(&self) -> Option<&str> {
        match self {
            Json::Str(s) => Some(s),
            _ => None,
        }
    }
}

struct JsonReader<'a> {
    b: &'a [u8],
    at: usize,
}

impl JsonReader<'_> {
    fn fail(&self) -> String {
        format!("not a Script Profiler export: bad JSON at byte {}", self.at)
    }

    fn space(&mut self) {
        while self.at < self.b.len() && self.b[self.at].is_ascii_whitespace() {
            self.at += 1;
        }
    }

    fn eat(&mut self, c: u8) -> bool {
        self.space();
        if self.b.get(self.at) == Some(&c) {
            self.at += 1;
            true
        } else {
            false
        }
    }

    fn word(&mut self, w: &str, v: Json) -> Result<Json, String> {
        if self.b[self.at..].starts_with(w.as_bytes()) {
            self.at += w.len();
            Ok(v)
        } else {
            Err(self.fail())
        }
    }

    fn value(&mut self) -> Result<Json, String> {
        self.space();
        match self.b.get(self.at) {
            Some(b'{') => {
                self.at += 1;
                let mut fields = Vec::new();
                if self.eat(b'}') {
                    return Ok(Json::Obj(fields));
                }
                loop {
                    self.space();
                    let Json::Str(k) = self.string()? else {
                        return Err(self.fail());
                    };
                    if !self.eat(b':') {
                        return Err(self.fail());
                    }
                    fields.push((k, self.value()?));
                    if self.eat(b'}') {
                        return Ok(Json::Obj(fields));
                    }
                    if !self.eat(b',') {
                        return Err(self.fail());
                    }
                }
            }
            Some(b'[') => {
                self.at += 1;
                let mut items = Vec::new();
                if self.eat(b']') {
                    return Ok(Json::Arr(items));
                }
                loop {
                    items.push(self.value()?);
                    if self.eat(b']') {
                        return Ok(Json::Arr(items));
                    }
                    if !self.eat(b',') {
                        return Err(self.fail());
                    }
                }
            }
            Some(b'"') => self.string(),
            Some(b't') => self.word("true", Json::Other),
            Some(b'f') => self.word("false", Json::Other),
            Some(b'n') => self.word("null", Json::Other),
            Some(_) => {
                let start = self.at;
                while self.at < self.b.len()
                    && matches!(
                        self.b[self.at],
                        b'0'..=b'9' | b'-' | b'+' | b'.' | b'e' | b'E'
                    )
                {
                    self.at += 1;
                }
                std::str::from_utf8(&self.b[start..self.at])
                    .ok()
                    .and_then(|s| s.parse().ok())
                    .map(Json::Num)
                    .ok_or_else(|| self.fail())
            }
            None => Err(self.fail()),
        }
    }

    fn string(&mut self) -> Result<Json, String> {
        if self.b.get(self.at) != Some(&b'"') {
            return Err(self.fail());
        }
        self.at += 1;
        let mut out = Vec::new();
        while let Some(&c) = self.b.get(self.at) {
            self.at += 1;
            match c {
                b'"' => return Ok(Json::Str(String::from_utf8_lossy(&out).into_owned())),
                b'\\' => {
                    let e = *self.b.get(self.at).ok_or_else(|| self.fail())?;
                    self.at += 1;
                    match e {
                        b'n' => out.push(b'\n'),
                        b't' => out.push(b'\t'),
                        b'r' => out.push(b'\r'),
                        b'b' => out.push(8),
                        b'f' => out.push(12),
                        b'u' => {
                            let hex = self
                                .b
                                .get(self.at..self.at + 4)
                                .ok_or_else(|| self.fail())?;
                            self.at += 4;
                            let code = u32::from_str_radix(&String::from_utf8_lossy(hex), 16)
                                .map_err(|_| self.fail())?;
                            let ch = char::from_u32(code).unwrap_or('\u{fffd}');
                            let mut buf = [0; 4];
                            out.extend_from_slice(ch.encode_utf8(&mut buf).as_bytes());
                        }
                        other => out.push(other),
                    }
                }
                _ => out.push(c),
            }
        }
        Err(self.fail())
    }
}

//! `rivet test --random 10m <game>`: the game plays itself on the stand-in
//! server. Test players join, act and leave at random, with the client's
//! program running for each; whatever stops, never ends, grows without end or
//! can't be saved is a fault, with a number that plays it again and a short
//! `test` that shows it. The author writes no line for it.
//!
//! What a player can do is read from the typed program: a `test` is written
//! for each server remote and each key of an `input struct`, its values made
//! from their types by asking `math.random`, which the play answers and keeps
//! (`standin/random.luau`). The same walk over the types turns the answers
//! back into Rivet, so what is printed is what ran.

use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::Mutex;
use std::sync::atomic::{AtomicU64, Ordering};
use std::time::{Duration, Instant};

use crate::optimize::Level;
use crate::roblox::api;
use crate::source::SourceFile;
use crate::typed::*;
use crate::types::{Ty, TypeId};

/// The play itself, in Luau.
pub const PLAY: &str = include_str!("standin/random.luau");

/// What `rivet test --random` was asked for.
#[derive(Clone, Debug)]
pub struct Run {
    /// How long to play, in real seconds.
    pub seconds: f64,
    /// One play again, by its name.
    pub only: Option<String>,
    /// The number of the first play.
    pub from: u64,
    /// The most players at once.
    pub players: u32,
    pub ping: Option<f64>,
    pub loss: Option<f64>,
    /// Plays at once, each a Luau of its own.
    pub at_once: usize,
    /// One play that lasts this many of the game's minutes, and what is held
    /// after each.
    pub minutes: Option<u32>,
}

impl Default for Run {
    fn default() -> Run {
        Run {
            seconds: 60.0,
            only: None,
            from: 1,
            players: 200,
            ping: None,
            loss: None,
            at_once: std::thread::available_parallelism().map_or(2, |n| n.get()),
            minutes: None,
        }
    }
}

// ---------------------------------------------------------------------------
// What a player can do
// ---------------------------------------------------------------------------

/// One thing a player does through the game's own names.
#[derive(Clone, Debug)]
enum Does {
    /// A server remote, by its function.
    Remote(FnId),
    /// A verb of a test on a key: `press(ana, .Q)`, and the kind of what
    /// comes after the key, if anything does.
    Key(&'static str, String, After),
}

#[derive(Clone, Copy, Debug, PartialEq)]
enum After {
    Nothing,
    /// `at:` a point.
    Aim,
    /// `at:` a part close by.
    Part,
    /// A trigger's number, or a stick's Vector2.
    Trigger,
    Stick,
    /// A head's or hand's CFrame.
    Pose,
}

#[derive(Clone, Debug)]
struct Action {
    does: Does,
    /// The file its test goes in, by its place in the program.
    part: usize,
    /// How a report names it: `buy`, `Keys.reload`.
    name: String,
}

/// How a value is written: as Rivet that asks `math.random` for each choice,
/// or as the value the choices gave.
enum Mode<'a> {
    Make,
    Show(&'a mut dyn Iterator<Item = i64>),
}

struct Writer<'a> {
    p: &'a Program,
    /// Whole numbers and texts the game's own code names, likely to matter.
    ints: Vec<i64>,
    texts: Vec<String>,
}

type Alt<'w> = Box<dyn Fn(&mut Mode) -> Option<String> + 'w>;

/// `math.random(1, n)`, or what it gave.
fn draw(mode: &mut Mode, n: usize) -> Result<usize, String> {
    match mode {
        Mode::Make => Err(format!("math.random(1, {n})")),
        Mode::Show(from) => Ok((from.next().unwrap_or(1).max(1) as usize).min(n)),
    }
}

/// A whole number from a range, or what was drawn.
fn whole(mode: &mut Mode, from: i64, to: i64) -> String {
    match mode {
        Mode::Make => format!("math.random({from}, {to})"),
        Mode::Show(it) => it.next().unwrap_or(from).clamp(from, to).to_string(),
    }
}

impl Writer<'_> {
    /// The numbers and texts the program itself writes.
    fn written_in(p: &Program) -> (Vec<i64>, Vec<String>) {
        let mut ints: BTreeSet<i64> = BTreeSet::new();
        let mut texts: BTreeSet<String> = BTreeSet::new();
        for e in &p.exprs {
            match &e.kind {
                TExprKind::Number(n) if n.fract() == 0.0 && n.abs() < 1e6 => {
                    ints.insert(*n as i64);
                }
                TExprKind::String(s)
                    if !s.is_empty()
                        && s.len() <= 24
                        && !s.contains(['{', '}', '\\', '"', '\n']) =>
                {
                    texts.insert(s.clone());
                }
                _ => {}
            }
        }
        let some = |n: usize, len: usize| (len / n).max(1);
        let step = some(24, ints.len());
        let ints = ints.into_iter().step_by(step).collect();
        let step = some(24, texts.len());
        let texts = texts.into_iter().step_by(step).collect();
        (ints, texts)
    }

    /// One of several ways to make a value, the sensible ones first.
    fn one_of(&self, mode: &mut Mode, alts: Vec<Alt>) -> Option<String> {
        let alts: Vec<Alt> = alts
            .into_iter()
            .filter(|a| a(&mut Mode::Make).is_some())
            .collect();
        match alts.len() {
            0 => return None,
            1 => return alts[0](mode),
            _ => {}
        }
        match draw(mode, alts.len()) {
            Ok(k) => alts[k - 1](mode),
            Err(ask) => {
                let mut out = format!("match {ask} {{\n");
                for (i, a) in alts.iter().enumerate() {
                    let v = a(mode)?;
                    if i + 1 == alts.len() {
                        out.push_str(&format!("_ => {v}\n"));
                    } else {
                        out.push_str(&format!("{} => {v}\n", i + 1));
                    }
                }
                out.push('}');
                Some(out)
            }
        }
    }

    /// One of a list of values written out.
    fn listed(&self, mode: &mut Mode, all: &[String]) -> Option<String> {
        if all.is_empty() {
            return None;
        }
        Some(match draw(mode, all.len()) {
            Ok(k) => all[k - 1].clone(),
            Err(ask) => format!("[{}][{ask}]", all.join(", ")),
        })
    }

    fn number(&self, mode: &mut Mode, whole_only: bool) -> Option<String> {
        let mut all: Vec<String> = ["1", "2", "3", "0", "5", "10", "-1"]
            .iter()
            .map(|s| s.to_string())
            .collect();
        for n in &self.ints {
            let n = n.to_string();
            if !all.contains(&n) {
                all.push(n);
            }
        }
        for n in ["100", "1000", "-1000", "2147483647", "-2147483648"] {
            if !all.iter().any(|a| a == n) {
                all.push(n.into());
            }
        }
        if !whole_only {
            for n in ["0.5", "-0.5", "0.001", "1000000000000.5"] {
                all.push(n.into());
            }
            all.extend(
                ["math.huge", "-math.huge", "math.sqrt(-1)"]
                    .iter()
                    .map(|s| s.to_string()),
            );
        } else {
            all.push("9007199254740991".into());
        }
        self.listed(mode, &all)
    }

    /// A point or a way. With `real`, one that a player's own screen gives:
    /// a cheat's comes by `cheat`.
    fn vector(&self, mode: &mut Mode, real: bool) -> Option<String> {
        let mut alts: Vec<Alt> = vec![
            // Near whoever sends it.
            Box::new(|m| {
                let (x, y, z) = (whole(m, -12, 12), whole(m, -4, 4), whole(m, -12, 12));
                Some(format!("(rivet_at(rivet_p) + Vector3({x}, {y}, {z}))"))
            }),
            // Straight at somebody, and where they are.
            Box::new(|m| {
                let n = whole(m, 1, 1000);
                Some(format!(
                    "(rivet_at(rivet_player({n})) - rivet_at(rivet_p) + Vector3(0, 0, -0.01)).Unit"
                ))
            }),
            Box::new(|m| {
                let n = whole(m, 1, 1000);
                Some(format!("rivet_at(rivet_player({n}))"))
            }),
            Box::new(|m| {
                let n = whole(m, 1, 1000);
                let y = whole(m, 0, 4);
                Some(format!("(rivet_part({n}) + Vector3(0, {y}, 0))"))
            }),
            Box::new(|m| {
                self.listed(
                    m,
                    &[
                        "Vector3(0, 0, -1)".to_string(),
                        "Vector3(1, 0, 0)".to_string(),
                        "Vector3(0, 1, 0)".to_string(),
                        "Vector3(0.6, 0, 0.8)".to_string(),
                        "Vector3(0, 0, 0)".to_string(),
                    ],
                )
            }),
            Box::new(|m| {
                let (x, y, z) = (whole(m, -300, 300), whole(m, -50, 100), whole(m, -300, 300));
                Some(format!("Vector3({x}, {y}, {z})"))
            }),
            Box::new(|m| {
                self.listed(
                    m,
                    &[
                        "Vector3(1000000, 1000000, 1000000)".to_string(),
                        "Vector3(0, -1000000, 0)".to_string(),
                        "Vector3(math.huge, 0, 0)".to_string(),
                        "Vector3(math.sqrt(-1), 0, 0)".to_string(),
                    ],
                )
            }),
        ];
        if real {
            alts.pop();
        }
        self.one_of(mode, alts)
    }

    /// A value of a type, or `None` for one no client sends or that can't be
    /// written here.
    fn value(&self, ty: TypeId, mode: &mut Mode, depth: usize) -> Option<String> {
        let types = &self.p.types;
        if depth > 5 {
            return None;
        }
        let texts = |s: &[&str]| -> Vec<String> { s.iter().map(|s| s.to_string()).collect() };
        match types.get(ty) {
            Ty::Bool => self.listed(mode, &texts(&["true", "false"])),
            Ty::Int => self.number(mode, true),
            Ty::Number => self.number(mode, false),
            Ty::Moment => self.one_of(
                mode,
                vec![
                    Box::new(|_| Some("Moment.now()".into())),
                    Box::new(|m| {
                        self.listed(
                            m,
                            &texts(&[
                                "(Moment.now() - 0.1)",
                                "(Moment.now() - 1)",
                                "(Moment.now() + 1)",
                                "(Moment.now() - 100000)",
                                "(Moment.now() + 100000)",
                            ]),
                        )
                    }),
                ],
            ),
            Ty::String => {
                let mut all: Vec<String> = self.texts.iter().map(|t| format!("\"{t}\"")).collect();
                all.extend(texts(&[
                    "\"a\"",
                    "\"\"",
                    "\" \"",
                    "\"Ana\"",
                    "\"<b>\"",
                    "\"100%\"",
                    "\"😀\"",
                    "string.rep(\"x\", 200)",
                ]));
                self.listed(mode, &all)
            }
            Ty::Optional(t) => {
                let t = *t;
                self.one_of(
                    mode,
                    vec![
                        Box::new(move |m| self.value(t, m, depth + 1)),
                        Box::new(|_| Some("nil".into())),
                    ],
                )
            }
            Ty::List(t) => {
                let t = *t;
                self.value(t, &mut Mode::Make, depth + 1)?;
                self.one_of(
                    mode,
                    vec![
                        Box::new(move |m| Some(format!("[{}]", self.value(t, m, depth + 1)?))),
                        Box::new(|_| Some("[]".into())),
                        Box::new(move |m| {
                            let (a, b) =
                                (self.value(t, m, depth + 2)?, self.value(t, m, depth + 2)?);
                            Some(format!("[{a}, {b}]"))
                        }),
                    ],
                )
            }
            Ty::Set(t) => {
                let t = *t;
                Some(format!("Set([{}])", self.value(t, mode, depth + 1)?))
            }
            Ty::Map(k, v) => {
                let (k, v) = (*k, *v);
                self.one_of(
                    mode,
                    vec![
                        Box::new(move |m| {
                            let k = self.value(k, m, depth + 1)?;
                            Some(format!("[{k}: {}]", self.value(v, m, depth + 1)?))
                        }),
                        Box::new(|_| Some("[:]".into())),
                    ],
                )
            }
            Ty::Tuple(ts) => {
                let all: Option<Vec<String>> =
                    ts.iter().map(|&t| self.value(t, mode, depth + 1)).collect();
                Some(format!("({})", all?.join(", ")))
            }
            Ty::Struct(s, args) => {
                let def = &self.p.structs[*s as usize];
                let held = self.held(ty, args.is_empty(), || {
                    def.fields.iter().map(|(_, t, _)| *t).collect()
                })?;
                let mut fields = Vec::new();
                for ((name, _, _), t) in def.fields.iter().zip(held) {
                    fields.push(format!("{name}: {}", self.value(t, mode, depth + 1)?));
                }
                Some(format!("{}({})", def.name, fields.join(", ")))
            }
            Ty::OwnEnum(e, args) => {
                let def = &self.p.enums[*e as usize];
                let held = self.held(ty, args.is_empty(), || {
                    def.cases
                        .iter()
                        .flat_map(|c| c.fields.iter().map(|(_, t)| *t))
                        .collect()
                })?;
                let mut at = 0;
                let mut alts: Vec<Alt> = Vec::new();
                for c in &def.cases {
                    let types: Vec<TypeId> = held[at..at + c.fields.len()].to_vec();
                    at += c.fields.len();
                    alts.push(Box::new(move |m| {
                        if types.is_empty() {
                            return Some(format!("{}.{}", def.name, c.name));
                        }
                        let mut values = Vec::new();
                        for ((name, _), &t) in c.fields.iter().zip(&types) {
                            values.push(format!("{name}: {}", self.value(t, m, depth + 1)?));
                        }
                        Some(format!("{}.{}({})", def.name, c.name, values.join(", ")))
                    }));
                }
                self.one_of(mode, alts)
            }
            Ty::Class(c) if api().classes[*c as usize].name == "Player" => {
                let n = whole(mode, 1, 200);
                Some(format!("rivet_player({n})"))
            }
            Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_) => {
                let n = whole(mode, 1, 1000);
                Some(format!("(rivet_pick_{}({n}) ?? return)", types.name(ty)))
            }
            Ty::Data(d, _) => match api().datatypes[*d as usize].name.as_str() {
                "Vector3" => self.vector(mode, false),
                "Vector2" => self.listed(
                    mode,
                    &texts(&[
                        "Vector2(0, 1)",
                        "Vector2(1, 0)",
                        "Vector2(-0.6, 0.8)",
                        "Vector2(0, 0)",
                        "Vector2(0, -1)",
                        "Vector2(100000, -100000)",
                        "Vector2(math.sqrt(-1), 0)",
                    ]),
                ),
                "CFrame" => Some(format!("CFrame({})", self.vector(mode, false)?)),
                "Color3" => self.listed(
                    mode,
                    &texts(&["Color3(1, 0, 0)", "Color3(0, 0, 0)", "Color3(9, -1, 0)"]),
                ),
                _ => None,
            },
            Ty::Enum(e) => {
                let all: Vec<String> = api().enums[*e as usize]
                    .items
                    .iter()
                    .take(12)
                    .map(|(item, _)| format!(".{item}"))
                    .collect();
                self.listed(mode, &all)
            }
            _ => None,
        }
    }

    /// The types of what a struct or enum holds: its own, or for a generic
    /// one, those noted for the remotes that carry it.
    fn held(&self, ty: TypeId, plain: bool, own: impl Fn() -> Vec<TypeId>) -> Option<Vec<TypeId>> {
        if plain {
            Some(own())
        } else {
            self.p.carried.get(&ty).cloned()
        }
    }

    /// An action as a line of a test, `who` doing it.
    fn line(&self, a: &Action, who: &str, mode: &mut Mode) -> Option<String> {
        match &a.does {
            Does::Remote(f) => {
                let def = &self.p.fns[*f as usize];
                let mut args = vec![who.to_string()];
                for &l in &def.params[1..] {
                    args.push(self.value(self.p.locals[l as usize].ty, mode, 0)?);
                }
                let call = format!("{}({})", def.name, args.join(", "));
                Some(if def.ret == crate::types::UNIT {
                    call
                } else {
                    format!("spawn {{\n    await {call}\n}}")
                })
            }
            Does::Key(verb, key, after) => {
                let rest = match after {
                    After::Nothing => String::new(),
                    After::Aim => format!(", at: {}", self.vector(mode, true)?),
                    After::Part => {
                        let n = whole(mode, 1, 1000);
                        format!(", at: (rivet_by(rivet_p, {n}) ?? return)")
                    }
                    After::Trigger => {
                        let all: Vec<String> = ["1", "0.5", "0", "-1", "-0.3"]
                            .iter()
                            .map(|s| s.to_string())
                            .collect();
                        format!(", {}", self.listed(mode, &all)?)
                    }
                    After::Stick => {
                        let all: Vec<String> = [
                            "Vector2(0, 1)",
                            "Vector2(1, 0)",
                            "Vector2(0, -1)",
                            "Vector2(-1, 0)",
                            "Vector2(0.6, 0.8)",
                            "Vector2(0, 0)",
                        ]
                        .iter()
                        .map(|s| s.to_string())
                        .collect();
                        format!(", {}", self.listed(mode, &all)?)
                    }
                    After::Pose => format!(", CFrame({})", self.vector(mode, true)?),
                };
                Some(format!("{verb}({who}, {key}{rest})"))
            }
        }
    }
}

/// Everything a player can do by name, and what no value could be made for.
fn actions(p: &Program, file: &SourceFile, w: &Writer) -> (Vec<Action>, Vec<String>) {
    let mut out = Vec::new();
    let mut left = Vec::new();
    for (i, f) in p.fns.iter().enumerate() {
        if f.remote != Remote::Server || f.product.is_some() || f.params.is_empty() {
            continue;
        }
        let part = file.part_at(f.span.start);
        // The framework's own remotes are pressed by its clients.
        if file.parts[part].name.starts_with("rivet/")
            || file.parts[part].name.starts_with("rivet.")
        {
            continue;
        }
        let a = Action {
            does: Does::Remote(i as FnId),
            part,
            name: f.name.clone(),
        };
        match w.line(&a, "p", &mut Mode::Make) {
            Some(_) => out.push(a),
            None => left.push(format!("{}: no value can be made for it", f.name)),
        }
    }
    let part = file.parts.len() - 1;
    for def in &p.inputs {
        let owner = &p.structs[def.sid as usize].name;
        for a in &def.actions {
            let name = format!("{owner}.{}", a.name);
            let mut add = |verb: &'static str, key: String, after: After| {
                out.push(Action {
                    does: Does::Key(verb, key, after),
                    part,
                    name: name.clone(),
                });
            };
            if let Some((track, _)) = &a.track {
                add("pose", format!(".{track}"), After::Pose);
                continue;
            }
            match a.keys.first() {
                Some(keys) => {
                    for (key, _) in keys.parts() {
                        let key = format!(".{key}");
                        let aim = if a.kind == ActionKind::Aim {
                            After::Aim
                        } else {
                            After::Nothing
                        };
                        if a.kind.button() {
                            add("press", key.clone(), aim);
                            if aim == After::Aim {
                                add("press", key.clone(), After::Part);
                            }
                        }
                        if key.contains("Thumbstick") {
                            add("tilt", key, After::Stick);
                        } else if matches!(keys, Keys::One(_)) && !a.kind.button() {
                            add("tilt", key, After::Trigger);
                        } else {
                            add("hold", key.clone(), aim);
                            add("release", key, After::Nothing);
                        }
                    }
                }
                None => {
                    if let Some(t) = &a.touch {
                        add("press", format!("\"{t}\""), After::Nothing);
                    }
                }
            }
        }
    }
    (out, left)
}

/// The helpers a line may call, by the names it uses.
fn helpers(text: &str, prefix: &str) -> String {
    let mut out = String::new();
    let by = text.contains(&format!("{prefix}by("));
    if by {
        out.push_str(&format!(
            "\nfn {prefix}by(player: Player, n: int) -> BasePart? {{\n    let here = {prefix}at(player)\n    var near: [BasePart] = []\n\n    for it in workspace.GetDescendants() {{\n        if let part = it as? BasePart {{\n            let close = (part.Position - here).Magnitude < 24 and part.Size.Magnitude < 60\n            let limb = part.Name != \"HumanoidRootPart\" and part.Parent?.FindFirstChild(\"Humanoid\") != nil\n\n            if close and not limb {{\n                near.push(part)\n            }}\n        }}\n    }}\n\n    if near.len() == 0 {{\n        return nil\n    }}\n\n    near[n % near.len() + 1]\n}}\n"
        ));
    }
    if by || text.contains(&format!("{prefix}at(")) {
        out.push_str(&format!(
            "\nfn {prefix}at(player: Player) -> Vector3 {{\n    player.Character?.HumanoidRootPart?.Position ?? Vector3.zero\n}}\n"
        ));
    }
    if text.contains(&format!("{prefix}part(")) {
        out.push_str(&format!(
            "\nfn {prefix}part(n: int) -> Vector3 {{\n    var found: [Vector3] = []\n\n    for it in workspace.GetDescendants() {{\n        if let part = it as? BasePart {{\n            found.push(part.Position)\n        }}\n    }}\n\n    if found.len() == 0 {{\n        return Vector3.zero\n    }}\n\n    found[n % found.len() + 1]\n}}\n"
        ));
    }
    if text.contains(&format!("{prefix}player(")) {
        out.push_str(&format!(
            "\nfn {prefix}player(n: int) -> Player {{\n    let all = Players.GetPlayers()\n    all[n % all.len() + 1]\n}}\n"
        ));
    }
    let mut seen = BTreeSet::new();
    for rest in text.split(&format!("{prefix}pick_")).skip(1) {
        let class: String = rest
            .chars()
            .take_while(|c| c.is_ascii_alphanumeric() || *c == '_')
            .collect();
        if !seen.insert(class.clone()) {
            continue;
        }
        out.push_str(&format!(
            "\nfn {prefix}pick_{class}(n: int) -> {class}? {{\n    var found: [{class}] = []\n\n    for it in workspace.GetDescendants() {{\n        if let one = it as? {class} {{\n            found.push(one)\n        }}\n    }}\n\n    if found.len() == 0 {{\n        return nil\n    }}\n\n    found[n % found.len() + 1]\n}}\n"
        ));
    }
    out
}

/// The game with more text at the end of some of its files.
fn with_text(file: &SourceFile, more: &HashMap<usize, String>) -> SourceFile {
    let mut files = Vec::new();
    for (i, part) in file.parts.iter().enumerate() {
        let mut text = file.text_of(i).to_string();
        if let Some(more) = more.get(&i) {
            text.push_str(more);
        }
        files.push((part.name.clone(), text));
    }
    let mut out = SourceFile::join(files);
    for (new, old) in out.parts.iter_mut().zip(&file.parts) {
        new.module = old.module.clone();
        new.root = old.root.clone();
        new.scope = old.scope.clone();
    }
    out.name = file.name.clone();
    out.packages = file.packages.clone();
    out.scopes = file.scopes.clone();
    out.products = file.products.clone();
    out.assets = file.assets.clone();
    out.found = file.found.clone();
    out.in_studio = file.in_studio.clone();
    out.sliders = file.sliders;
    out.saves = file.saves.clone();
    out.dir = file.dir.clone();
    out
}

/// A test for each file that says how much each of its top-level lists, maps
/// and sets holds.
fn sizes(p: &Program, file: &SourceFile) -> HashMap<usize, String> {
    let mut out: HashMap<usize, String> = HashMap::new();
    let mut add = |at: u32, name: &str| {
        let part = file.part_at(at);
        let from = &file.parts[part].name;
        if from.starts_with("rivet/") || crate::framework::FILES.iter().any(|(f, _)| f == from) {
            return;
        }
        let line = file.line(at);
        out.entry(part).or_default().push_str(&format!(
            "    print(\"rivet-size {{{name}.len()}} `{name}` at {from}:{line}\")\n"
        ));
    };
    for s in &p.body.stmts {
        if let TStmt::Let { local, span, .. } = s {
            let l = &p.locals[*local as usize];
            if matches!(p.types.get(l.ty), Ty::List(_) | Ty::Map(..) | Ty::Set(_))
                && !p.client_locals.get(*local as usize).is_some_and(|c| *c)
            {
                add(span.start, &l.name);
            }
        }
    }
    let mut tests: HashMap<usize, String> = HashMap::new();
    for (part, lines) in out {
        tests.insert(
            part,
            // Asking for the players makes it a test that needs Roblox, which
            // the others are.
            format!("\ntest(\"rivet:size {part}\") {{\n    print(\"{{Players.GetPlayers().len()}}\")\n{lines}}}\n"),
        );
    }
    tests
}

/// The tests that do each action, by the file each goes in.
fn written(w: &Writer, all: &[Action], on: &[bool]) -> HashMap<usize, String> {
    let mut out: HashMap<usize, String> = HashMap::new();
    for (k, a) in all.iter().enumerate() {
        if !on[k] {
            continue;
        }
        let Some(line) = w.line(a, "rivet_p", &mut Mode::Make) else {
            continue;
        };
        out.entry(a.part).or_default().push_str(&format!(
            "\ntest(\"rivet:{k}\") {{\n    let rivet_p = Players.GetPlayers()[math.random(1, 1000)]\n    {line}\n}}\n"
        ));
    }
    for text in out.values_mut() {
        let more = helpers(text, "rivet_");
        text.push_str(&more);
    }
    out
}

// ---------------------------------------------------------------------------
// One play
// ---------------------------------------------------------------------------

/// One thing done in a play, as `random.luau` prints it: `act 3 Ana 1 2`.
pub type Op = Vec<String>;

#[derive(Clone, Debug, Default)]
struct Played {
    ops: Vec<Op>,
    /// Kind, the op it came in, the frame, and the message.
    faults: Vec<(String, usize, u64, String)>,
    gaps: BTreeSet<(String, String)>,
    warned: BTreeMap<String, u64>,
    /// What there is more of than before the play, though everybody left.
    left: Vec<String>,
    frames: u64,
    /// The slowest second's step, in microseconds.
    worst: u64,
    ping: f64,
    loss: f64,
    players: u64,
    /// How many of them had a side of their own.
    sides: u64,
    /// Where the game's own dice began. A test's begin at 1.
    luck: u64,
    /// It never got to its end: what it printed instead.
    broke: Option<String>,
}

fn unescape(s: &str) -> String {
    let mut out = String::new();
    let mut chars = s.chars();
    while let Some(c) = chars.next() {
        if c != '\\' {
            out.push(c);
            continue;
        }
        match chars.next() {
            Some('n') => out.push('\n'),
            Some('t') => out.push('\t'),
            Some(c) => out.push(c),
            None => {}
        }
    }
    out
}

fn read(text: &str) -> Played {
    let mut p = Played::default();
    let mut ended = false;
    let mut other = String::new();
    for line in text.lines() {
        let Some(rest) = line.strip_prefix("--rivet-random--") else {
            other.push_str(line);
            other.push('\n');
            continue;
        };
        let parts: Vec<String> = rest.split('\t').map(unescape).collect();
        let num = |i: usize| {
            parts
                .get(i)
                .and_then(|n| n.parse::<f64>().ok())
                .unwrap_or(0.0)
        };
        match parts[0].as_str() {
            "op" => p.ops.push(parts[1..].to_vec()),
            "fault" => {
                let mut message = parts[4..].join("\t");
                if parts[1] == "never" || parts[1] == "long" {
                    // The innermost line that is the game's own Rivet.
                    let mut lines = message.lines();
                    let what = lines.next().unwrap_or("");
                    let at = lines
                        .find(|l| !l.contains("Rivet's own Luau"))
                        .unwrap_or("");
                    message = format!("{what}\n{at}");
                }
                p.faults
                    .push((parts[1].clone(), num(2) as usize, num(3) as u64, message));
            }
            "gap" => {
                p.gaps
                    .insert((parts[1].clone(), parts.get(2).cloned().unwrap_or_default()));
            }
            "warned" => {
                *p.warned.entry(parts[2..].join("\t")).or_default() += num(1) as u64;
            }
            "left" => {
                if std::env::var_os("RIVET_GROWTH").is_some() {
                    eprintln!("{line}");
                }
                p.left.push(parts[1].clone());
            }
            "broke" => p.broke = Some(parts[1..].join("\t")),
            "growth" if std::env::var_os("RIVET_GROWTH").is_some() => eprintln!("{line}"),
            "end" => {
                ended = true;
                p.frames = num(1) as u64;
                p.worst = num(2) as u64;
                p.ping = num(3) * 1.0;
                p.loss = num(4);
                p.players = num(5) as u64;
                p.sides = num(7) as u64;
                p.luck = num(8) as u64;
            }
            _ => {}
        }
    }
    if !ended {
        p.broke = Some(other.trim().to_string());
    }
    p
}

/// A call in the head of each loop: `random.luau` finds one that never ends.
/// The line stays the one it was.
fn ticking(text: &str) -> String {
    let mut out = String::with_capacity(text.len() + text.len() / 50);
    for line in text.split_inclusive('\n') {
        let body = line.trim();
        let head = (body.starts_with("for ") || body.starts_with("while "))
            && body.ends_with(" do")
            || body == "repeat";
        if head {
            out.push_str(line.trim_end_matches(['\n', '\r']));
            out.push_str(" rivet_random_loop();\n");
        } else {
            out.push_str(&angled(line));
        }
    }
    out
}

/// Where the value begins that `before` ends with: names and fields, and calls
/// and indexes with what is in their brackets, `car[4].gun(at).LookVector`.
fn receiver(before: &str) -> usize {
    let mut open = 0;
    for (i, c) in before.char_indices().rev() {
        match c {
            ')' | ']' => open += 1,
            '(' | '[' if open == 0 => return i + 1,
            '(' | '[' => open -= 1,
            _ if open > 0 || c.is_ascii_alphanumeric() || "_.:".contains(c) => {}
            _ => return i + c.len_utf8(),
        }
    }
    0
}

/// `way:Angle(to)` as `rivet_s.rivet_angle(way, to)`: outside Roblox, a Luau
/// vector has none of a Vector3's methods.
fn angled(line: &str) -> String {
    let mut out = String::new();
    let mut rest = line;
    while let Some(at) = rest.find(":Angle(") {
        let (before, after) = (&rest[..at], &rest[at + 7..]);
        let of = receiver(before);
        if of == before.len() {
            out.push_str(&rest[..at + 7]);
        } else {
            let (head, of) = before.split_at(of);
            out.push_str(&format!("{head}rivet_s.rivet_angle({of}, "));
        }
        rest = after;
    }
    out + rest
}

/// How often each line of Luau ran: the server's module, and the client's.
type Lines = (HashMap<u32, u64>, HashMap<u32, u64>);

/// The game built to play itself, in a folder of its own.
struct Built {
    dir: PathBuf,
    luau: PathBuf,
    map: crate::linemap::LineMap,
    client: Option<crate::linemap::LineMap>,
    scripts: AtomicU64,
}

impl Drop for Built {
    fn drop(&mut self) {
        // Kept to look at when a play itself goes wrong.
        if std::env::var_os("RIVET_KEEP_PLAYS").is_none() {
            let _ = std::fs::remove_dir_all(&self.dir);
        }
    }
}

impl Built {
    fn new(
        module: &crate::luau::Luau,
        client: Option<&crate::luau::Luau>,
        luau: &Path,
        named: &str,
    ) -> Result<Built, String> {
        let dir = std::env::temp_dir().join(format!("rivet-random-{}{named}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
        let sides = crate::standin::Sides {
            client,
            ..Default::default()
        };
        crate::standin::write_files(module, Some(&sides), &dir)?;
        let write = |name: &str, text: &str| {
            std::fs::write(dir.join(name), text).map_err(|e| e.to_string())
        };
        write("random.luau", &crate::standin::own("random.luau", PLAY))?;
        if client.is_some() {
            let text =
                std::fs::read_to_string(dir.join("client.luau")).map_err(|e| e.to_string())?;
            let text = text.replacen(
                "return function(rivet_s) ",
                "return function(rivet_s) local rivet_random_loop = rivet_s.rivet_random_loop ",
                1,
            );
            let text = told(
                text,
                &[(
                    "local function rivet_mine(",
                    "local mine = { record = fresh() }",
                    "rivet_s.mine(name, mine)",
                )],
            )?;
            write("client.luau", &ticking(&text))?;
        }
        let head = "local rivet_random = require(\"./random\")(rivet_s, {...}, function(name) return require(name) end) \
                    local math, rivet_random_loop = rivet_random.math, rivet_random.tick rivet_s.rivet_random_loop = rivet_random_loop ";
        let task = crate::standin::task_file_with(module, Some(&sides), head);
        let task = playing(&crate::tests::uninlined(&task))?;
        write("task.luau", &ticking(&task))?;
        Ok(Built {
            dir,
            luau: crate::tests::absolute(luau),
            map: module.map.clone(),
            client: client.map(|c| c.map.clone()),
            scripts: AtomicU64::new(0),
        })
    }

    /// Runs one play: by its number, or by the things done in it.
    /// With `lines`, also how often each line of Luau ran, on the server and
    /// on the players' sides: for one play at a time in this folder.
    fn play(
        &self,
        id: &str,
        run: &Run,
        limit: f64,
        script: Option<&str>,
        lines: bool,
    ) -> (Played, Option<Lines>) {
        let mut name = String::new();
        if let Some(text) = script {
            let n = self.scripts.fetch_add(1, Ordering::Relaxed);
            name = format!("./script{n}");
            let _ = std::fs::write(self.dir.join(format!("script{n}.luau")), text);
        }
        let mut command = crate::tests::luau(&self.luau);
        command.current_dir(&self.dir).env("RIVET_COMPILED", ".");
        if lines {
            command.arg("--coverage");
        }
        command
            .arg("./task.luau")
            .arg("-a")
            .arg(id)
            .arg(run.minutes.map_or(GAME_SECONDS, |n| n * 60).to_string())
            .arg(limit.to_string())
            .arg(&name)
            .arg(run.players.to_string());
        let asked = run.ping.is_some() || run.loss.is_some() || run.minutes.is_some();
        if asked {
            command
                .arg((run.ping.unwrap_or(0.0)).to_string())
                .arg((run.loss.unwrap_or(0.0)).to_string());
        }
        if run.minutes.is_some() {
            command.arg("hour");
        }
        let text = until(command, Duration::from_secs_f64(limit * 4.0 + 60.0));
        if script.is_some() {
            let _ = std::fs::remove_file(self.dir.join(format!("{}.luau", &name[2..])));
        }
        let mut counts = None;
        if lines && text.is_ok() {
            let (mut server, mut sides) = (HashMap::new(), HashMap::new());
            let count = crate::tests::count_lines;
            if count("", &self.dir, Some("task"), &mut server).is_ok()
                && count("", &self.dir, Some("client"), &mut sides).is_ok()
            {
                counts = Some((server, sides));
            }
        }
        let played = match text {
            Ok(text) => {
                let mut text = self.map.translate(&text, "./task.luau");
                if let Some(c) = &self.client {
                    text = c.translate(&text, "./client.luau");
                }
                read(&text)
            }
            Err(e) => Played {
                broke: Some(e),
                ..Played::default()
            },
        };
        (played, counts)
    }
}

/// How long a play is at most, in the game's seconds.
const GAME_SECONDS: u32 = 240;

/// Runs a command to its end, or stops it after `most`.
fn until(mut command: Command, most: Duration) -> Result<String, String> {
    use std::io::{BufRead, Read};
    let mut child = command
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
    let mut out = std::io::BufReader::new(child.stdout.take().unwrap());
    let mut err = child.stderr.take().unwrap();
    let reads = std::thread::spawn(move || {
        let mut bytes = Vec::new();
        loop {
            let from = bytes.len();
            if out.read_until(b'\n', &mut bytes).unwrap_or(0) == 0 {
                return bytes;
            }
            let line = String::from_utf8_lossy(&bytes[from..]);
            if let Some(minute) = line.strip_prefix("--rivet-random--minute\t") {
                println!("{}", row(minute));
                bytes.truncate(from);
            }
        }
    });
    let errors = std::thread::spawn(move || {
        let mut bytes = Vec::new();
        let _ = err.read_to_end(&mut bytes);
        bytes
    });
    let began = Instant::now();
    let mut late = false;
    loop {
        match child.try_wait() {
            Ok(Some(_)) => break,
            Ok(None) if began.elapsed() > most => {
                late = true;
                let _ = child.kill();
                let _ = child.wait();
                break;
            }
            Ok(None) => std::thread::sleep(Duration::from_millis(4)),
            Err(e) => return Err(e.to_string()),
        }
    }
    let mut text = String::from_utf8_lossy(&reads.join().unwrap_or_default()).to_string();
    text.push_str(&String::from_utf8_lossy(&errors.join().unwrap_or_default()));
    if late {
        return Err(format!("it still ran after {} s", most.as_secs()));
    }
    Ok(crate::tests::lf(&text))
}

/// The task with the play in its one test's place, and each stop told to it
/// in place of ending the run.
fn playing(task: &str) -> Result<String, String> {
    let mut out = task.to_string();
    for (from, to) in [
        (
            "\tif rivet_failed == nil then\n\t\trivet_failed = message\n\tend",
            "\trivet_random.failed(message)",
        ),
        // The game as it is: no test's `empty: true` counts here.
        ("rivet_play.pick = rivet_s.pick", "rivet_play.pick = 0"),
        (
            "local test = rivet_tests[rivet_play.pick]",
            "local test = { \"random\", rivet_random.play({ play = rivet_play, tests = rivet_tests, list = rivet_list, used = rivet_used, remotes = rivet_remotes, by_player = { rivet_held, rivet_states, rivet_posed, rivet_pose_numbers } }) }",
        ),
        ("os.clock() - started < 240 do", "true do"),
    ] {
        if !out.contains(from) {
            return Err(format!(
                "random play no longer fits the test's task: {from:?}"
            ));
        }
        out = out.replacen(from, to, 1);
    }
    told(
        out,
        &[
            (
                "local function rivet_dirty(",
                "local function rivet_dirty(saved: any, record: any?)",
                "if saved.remote ~= nil then rivet_s.mirrored(saved, record) end",
            ),
            // The end of a trade, which has written both saves itself.
            (
                "local function shown(saved, record)",
                "local function shown(saved, record)",
                "rivet_s.traded(record)",
            ),
            (
                "local function rivet_sync(",
                "local s = { get = get, all = all, sent = rivet_sync_copy(get()) }",
                "rivet_s.synced(s)",
            ),
        ],
    )
}

/// What each side knows, told to `random.luau` where it is made: when the text
/// has the first of each three, the third goes after the second, in its line.
fn told(mut text: String, places: &[(&str, &str, &str)]) -> Result<String, String> {
    for (has, after, call) in places {
        if !text.contains(has) {
            continue;
        }
        if !text.contains(after) {
            return Err(format!("random play no longer fits the runtime: {after:?}"));
        }
        text = text.replacen(after, &format!("{after} {call}"), 1);
    }
    Ok(text)
}

/// A list of things done, as `random.luau` reads it.
fn script(ops: &[Op], ping: f64, loss: f64, sides: u64, luck: u64, repeats: Option<u32>) -> String {
    let mut out =
        format!("return {{ ping = {ping}, loss = {loss}, sides = {sides}, luck = {luck}, ");
    if let Some(n) = repeats {
        out.push_str(&format!("repeats = {n}, "));
    }
    out.push('\n');
    for op in ops {
        let mut parts = Vec::new();
        for (i, v) in op.iter().enumerate() {
            let text =
                i == 0 || (matches!(op[0].as_str(), "act") && i == 2) || v.parse::<f64>().is_err();
            if v == "nil" {
                parts.push("nil".to_string());
            } else if text {
                parts.push(crate::luau::quoted(v));
            } else {
                parts.push(v.clone());
            }
        }
        out.push_str(&format!("\t{{ {} }},\n", parts.join(", ")));
    }
    out.push_str("}\n");
    out
}

// ---------------------------------------------------------------------------
// Many plays, and what they found
// ---------------------------------------------------------------------------

/// What makes two faults one: the kind, the message with its numbers and
/// players' names taken out, and the line it stopped at.
fn key_of(kind: &str, message: &str) -> String {
    let mut lines = message.lines();
    let first = lines.next().unwrap_or("");
    let mut out = format!("{kind} ");
    let first = match first.split_once("'s side: ") {
        Some((who, rest)) if who.starts_with("on ") => {
            out.push_str("on P's side: ");
            rest
        }
        _ => first,
    };
    // `main.rivet:12: ` stays; any other number goes.
    let (place, rest) = match first.split_once(": ") {
        Some((p, r)) if p.contains(".rivet:") => (p, r),
        _ => ("", first),
    };
    out.push_str(place);
    out.push(' ');
    let mut digits = false;
    for c in rest.chars() {
        if c.is_ascii_digit() {
            if !digits {
                // A number below nothing is a number too.
                if out.ends_with(" -") {
                    out.pop();
                }
                out.push('#');
            }
            digits = true;
        } else {
            digits = false;
            out.push(c);
        }
    }
    let mut out = nameless(&out);
    if matches!(kind, "long" | "never")
        && let Some(at) = lines.next()
    {
        out.push_str(at);
    }
    out
}

/// One fault, over all plays.
struct Fault {
    key: String,
    kind: String,
    message: String,
    /// The play it showed in first, the op and the frame.
    id: String,
    op: usize,
    after: Duration,
    plays: u64,
    first: Played,
}

/// A fault cut down.
struct Short {
    ops: Vec<Op>,
    ping: f64,
    loss: f64,
    message: String,
    repeats: Option<u32>,
    /// Whether the play shows it again at all.
    again: bool,
}

/// Everything a run played and found.
#[derive(Default)]
struct Total {
    plays: u64,
    frames: u64,
    ops: BTreeMap<String, u64>,
    acts: BTreeMap<usize, u64>,
    joins: u64,
    faults: Vec<Fault>,
    gaps: BTreeSet<(String, String)>,
    warned: BTreeMap<String, u64>,
    broke: Vec<(String, String)>,
    /// Each play that ran a line none had before it, and how much was done in
    /// it: where later plays go on from.
    new: Vec<(String, usize)>,
    hits: HashMap<u32, u64>,
    side_hits: HashMap<u32, u64>,
    most: u64,
    worst: u64,
}

/// Plays a game for a while, and says what it found. Gives the report and
/// whether nothing was found.
pub fn run(
    file: &SourceFile,
    game: Option<&Path>,
    level: Level,
    luau: &Path,
    run: &Run,
) -> Result<(String, bool), String> {
    let program = crate::typed_program(file).map_err(|d| crate::diag::render_all(&d, file))?;
    let (ints, texts) = Writer::written_in(&program);
    let w = Writer {
        p: &program,
        ints,
        texts,
    };
    let (all, mut left) =
        crate::roblox::with(file.api().as_deref(), || actions(&program, file, &w));
    Command::new(luau)
        .arg("--help")
        .output()
        .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
    let mut on = vec![true; all.len()];
    let mut sized = true;
    // What a value names that its remote's file doesn't use, by that file.
    let mut uses: BTreeSet<(usize, String)> = BTreeSet::new();
    // An action the checker refuses, such as a key nothing hears, is left
    // out, and the rest are tried again.
    let (played_file, plan) = loop {
        let mut more = crate::roblox::with(file.api().as_deref(), || written(&w, &all, &on));
        if sized {
            for (part, text) in sizes(&program, file) {
                more.entry(part).or_default().push_str(&text);
            }
        }
        for (part, line) in &uses {
            more.entry(*part).or_default().push_str(line);
        }
        more.entry(file.parts.len() - 1)
            .or_default()
            .push_str("\ntest(\"rivet:here\") {\n    print(\"{Players.GetPlayers().len()}\")\n}\n");
        let new = with_text(file, &more);
        let diags = match crate::plan_tests(&new, level, false) {
            Ok(Some(plan)) => break (new, plan),
            Ok(None) => return Err("the game has nothing to play".into()),
            Err(diags) => diags,
        };
        let mut off = false;
        let had = uses.clone();
        for d in &diags {
            let at = d.span.start as usize;
            let Some(from) = new.text[..at.min(new.text.len())].rfind("test(\"rivet:") else {
                continue;
            };
            let digits: String = new.text[from + 12..]
                .chars()
                .take_while(char::is_ascii_digit)
                .collect();
            if let Ok(k) = digits.parse::<usize>()
                && on[k]
            {
                if let Some(from) = use_of(file, &d.message)
                    && !had.contains(&(all[k].part, from.clone()))
                {
                    uses.insert((all[k].part, from));
                    off = true;
                    continue;
                }
                on[k] = false;
                off = true;
                let again = all
                    .iter()
                    .enumerate()
                    .any(|(i, a)| on[i] && a.name == all[k].name);
                if !again {
                    left.push(format!("{}: {}", all[k].name, d.message));
                }
            }
        }
        // A size that can't be read is only a name less in a report.
        if !off && std::mem::take(&mut sized) {
            if std::env::var_os("RIVET_GROWTH").is_some() {
                eprintln!("{}", crate::diag::render_all(&diags, &new));
            }
            continue;
        }
        if !off {
            return Err(crate::diag::render_all(&diags, &new));
        }
    };
    let mut plan = plan;
    if let Some(dir) = game {
        plan.keep(dir)?;
    }
    let (module, _) = plan.roblox.as_ref().ok_or("the game has nothing to play")?;
    let client = crate::compile_test_sides(&played_file, level)
        .map_err(|d| crate::diag::render_all(&d, &played_file))?
        .client;
    let built = Built::new(module, client.as_ref(), luau, "")?;
    let game_name = game.map_or(file.name.clone(), |g| g.display().to_string());
    if run.minutes.is_some() {
        return long(&built, run, &game_name);
    }
    // Luau writes how often each line ran into the folder it runs in, so each
    // play that counts them at one time has its own.
    let counting = (0..run.at_once.max(1))
        .map(|n| Built::new(module, client.as_ref(), luau, &format!("-lines-{n}")))
        .collect::<Result<Vec<Built>, String>>()?;

    let began = Instant::now();
    let mut total = Total::default();
    if let Some(id) = &run.only {
        let mut played = built.play(id, run, 600.0, None, false).0;
        growing(&built, run, &mut played, &Tried::default());
        add(&mut total, id, played, began.elapsed(), None);
    } else {
        let next = AtomicU64::new(run.from);
        let shared = Mutex::new(&mut total);
        let tried = Tried::default();
        std::thread::scope(|scope| {
            for counting in &counting {
                let (next, shared, tried) = (&next, &shared, &tried);
                let built = &built;
                scope.spawn(move || {
                    let mut turn = 0;
                    let mut growth = Duration::ZERO;
                    while began.elapsed().as_secs_f64() < run.seconds {
                        let seed = next.fetch_add(1, Ordering::Relaxed);
                        let id = {
                            let total = shared.lock().unwrap();
                            further(&total.new, seed)
                        };
                        let left = run.seconds - began.elapsed().as_secs_f64();
                        let limit = (run.seconds / 6.0).min(left).clamp(4.0, 20.0);
                        // Every third play counts the lines that run, which
                        // is slower.
                        let (mut played, lines) = if turn % 3 == 0 {
                            counting.play(&id, run, limit, None, true)
                        } else {
                            built.play(&id, run, limit, None, false)
                        };
                        turn += 1;
                        // At most a third of the time goes to what grows.
                        if growth * 3 <= began.elapsed() {
                            let from = Instant::now();
                            growing(built, run, &mut played, tried);
                            growth += from.elapsed();
                        }
                        let mut total = shared.lock().unwrap();
                        add(&mut total, &id, played, began.elapsed(), lines);
                    }
                });
            }
        });
    }
    let took = began.elapsed();
    if total.frames == 0
        && let Some((_, why)) = total.broke.first()
    {
        return Err(format!("the game can't play itself: {}", short_of(why)));
    }

    // Each fault cut down, several at once.
    let faults = std::mem::take(&mut total.faults);
    let shorts: Mutex<Vec<Option<Short>>> = Mutex::new(faults.iter().map(|_| None).collect());
    let next = AtomicU64::new(0);
    std::thread::scope(|scope| {
        for _ in 0..run.at_once.max(1) {
            scope.spawn(|| {
                loop {
                    let i = next.fetch_add(1, Ordering::Relaxed) as usize;
                    let Some(f) = faults.get(i) else { break };
                    let short = cut(&built, run, f);
                    shorts.lock().unwrap()[i] = Some(short);
                }
            });
        }
    });
    let shorts = shorts.into_inner().unwrap();
    // Time taken once, and not when played again, was this machine's; and what
    // grows without end grows again.
    let (faults, shorts): (Vec<Fault>, Vec<Option<Short>>) = faults
        .into_iter()
        .zip(shorts)
        .filter(|(f, short)| {
            !matches!(f.kind.as_str(), "long" | "step" | "never" | "grows")
                || short.as_ref().is_some_and(|s| s.again)
        })
        .unzip();

    let mut out = String::new();
    out.push_str(&format!(
        "{game_name} played itself {} time{} in {}: {} of the game's time, up to {} players at once\n",
        total.plays,
        if total.plays == 1 { "" } else { "s" },
        length(took.as_secs_f64()),
        length(total.frames as f64 / 60.0),
        total.most,
    ));
    for (n, (f, short)) in faults.iter().zip(&shorts).enumerate() {
        let short = short.as_ref().unwrap();
        out.push_str(&format!("\nfault {}: {}\n", n + 1, in_words(&f.kind)));
        for line in crate::tests::stopped(&short.message)
            .trim_start_matches("stopped with an error: ")
            .lines()
        {
            out.push_str(&format!("  {line}\n"));
        }
        out.push_str(&format!(
            "  found after {}, in {} of {} plays\n",
            length(f.after.as_secs_f64()),
            f.plays,
            total.plays
        ));
        out.push_str(&format!(
            "  play it again: rivet test --random --play {} {game_name}\n",
            f.id
        ));
        if !short.again {
            out.push_str("  it didn't show again when played again: something in it differs from run to run, such as the order of a map keyed by players\n");
            continue;
        }
        let (text, runs) = crate::roblox::with(played_file.api().as_deref(), || {
            as_test(&w, &all, short, &f.id)
        });
        // A test nobody would read is no help.
        let lines = text.trim().lines().count();
        if lines > 80 {
            out.push_str(&format!(
                "  the shortest way there found has {lines} lines, too many for a test\n"
            ));
            continue;
        }
        let checked = runs && fails_too(file, game, level, luau, &all, short, &text);
        let how = if short.ping > 0.0 || short.loss > 0.0 {
            format!(", with --ping {} --loss {}", short.ping, short.loss)
        } else {
            String::new()
        };
        out.push_str(&match (runs, checked) {
            (true, true) => format!("  a test that fails the same way{how}:\n\n"),
            (true, false) => {
                format!("  the shortest way there{how}, though as a test it passes:\n\n")
            }
            _ => format!("  the shortest way there{how}, some of which a test can't do:\n\n"),
        });
        for line in text.trim().lines() {
            out.push_str(&if line.is_empty() {
                "\n".to_string()
            } else {
                format!("    {line}\n")
            });
        }
    }
    if faults.is_empty() {
        out.push_str("\nno faults\n");
    }
    // A stop is warned of too, by its first line, and is told above.
    let mut warned: BTreeMap<String, u64> = BTreeMap::new();
    for (text, n) in std::mem::take(&mut total.warned) {
        let first = numberless(text.lines().next().unwrap_or(""));
        let told = first.starts_with("the stand-in server ")
            || faults.iter().any(|f| {
                let stop = numberless(f.message.lines().next().unwrap_or(""));
                stop.ends_with(&first) || first.ends_with(&stop)
            });
        if !told {
            *warned.entry(first).or_default() += n;
        }
    }
    total.warned = warned;
    out.push_str(&totals(
        &total,
        &all,
        &on,
        &left,
        file,
        module,
        client.as_ref(),
    ));
    Ok((out, faults.is_empty() && total.broke.is_empty()))
}

/// One play of so many minutes with the first player here to its end: a line
/// for each minute of what is held while they play, and what kept growing.
fn long(built: &Built, run: &Run, game_name: &str) -> Result<(String, bool), String> {
    let id = run.only.clone().unwrap_or(run.from.to_string());
    let began = Instant::now();
    println!("                        the server                      | a player's side");
    println!(
        "minute players step ms     MB Instances  waiting on blocks | Instances waiting calls"
    );
    let played = built.play(&id, run, LONG_LIMIT, None, false).0;
    if let Some(why) = &played.broke {
        return Err(format!("the game can't play itself: {}", short_of(why)));
    }
    let mut out = format!(
        "\n{game_name} played itself for {} of its own time, in {}, up to {} players at once\n",
        length(played.frames as f64 / 60.0),
        length(began.elapsed().as_secs_f64()),
        played.players,
    );
    for (n, (kind, _, frame, message)) in played.faults.iter().enumerate() {
        out.push_str(&format!("\nfault {}: {}\n", n + 1, in_words(kind)));
        for line in crate::tests::stopped(message)
            .trim_start_matches("stopped with an error: ")
            .lines()
        {
            out.push_str(&format!("  {line}\n"));
        }
        out.push_str(&format!("  after {}\n", length(*frame as f64 / 60.0)));
    }
    if played.faults.is_empty() {
        out.push_str("\nno faults\n");
    }
    Ok((out, played.faults.is_empty()))
}

/// What was held after a minute, as `random.luau` says it, under its headings.
fn row(minute: &str) -> String {
    let numbers: Vec<f64> = minute
        .split('\t')
        .map(|n| n.trim().parse().unwrap_or(0.0))
        .collect();
    let at = |i: usize| numbers.get(i).copied().unwrap_or(0.0);
    format!(
        "{:6} {:7} {:7.2} {:6.1} {:9} {:8} {:9} | {:9} {:7} {:5}",
        at(0),
        at(1),
        at(2),
        at(3),
        at(4),
        at(5),
        at(6),
        at(7),
        at(8),
        at(9),
    )
}

/// How long a long play may take, in real seconds.
const LONG_LIMIT: f64 = 7200.0;

fn in_words(kind: &str) -> &str {
    match kind {
        "stop" => "the game's code stops",
        "never" => "code that never ends",
        "long" => "code that takes too long",
        "step" => "steps that take too long",
        "grows" => "something grows without end",
        "save" => "a save goes wrong",
        "differs" => "a player's side differs from the server",
        kind => kind,
    }
}

fn length(seconds: f64) -> String {
    if seconds < 120.0 {
        format!("{} s", seconds.round())
    } else if seconds < 7200.0 {
        format!("{} min", (seconds / 60.0).round())
    } else {
        format!("{:.1} h", seconds / 3600.0)
    }
}

/// The `use` that gives a file the struct or enum an error says it doesn't
/// know, when another file of the game has it for others.
fn use_of(file: &SourceFile, message: &str) -> Option<String> {
    let name = message.strip_prefix("no name `")?.strip_suffix("` here")?;
    let part = file.parts.iter().enumerate().find(|(i, part)| {
        let end = file
            .parts
            .get(i + 1)
            .map_or(file.text.len(), |n| n.start as usize);
        file.text[part.start as usize..end].lines().any(|line| {
            let mut words = line.split(|c: char| !c.is_alphanumeric() && c != '_');
            line.starts_with("pub ")
                && words.by_ref().any(|w| w == "struct" || w == "enum")
                && words.next() == Some(name)
        })
    })?;
    let part = part.1;
    Some(format!("\nuse {}.{{{name}}}\n", part.module))
}

/// How often each thing plays left behind was looked into.
type Tried = Mutex<HashMap<String, u32>>;

/// How often a play is done over to see what grows: memory goes up and down by
/// itself and some is let go of only after minutes, while anything else is counted.
fn rounds(what: &str) -> u32 {
    if what.starts_with("memory") { 12 } else { 5 }
}

/// Does a play that left something behind again and again, everybody leaving
/// after each: what grows each time is a fault of the play.
fn growing(built: &Built, run: &Run, played: &mut Played, tried: &Tried) {
    // A crowd's play takes long to do seven times, and a few players leave the
    // same things behind.
    if played.players > 8 && run.only.is_none() {
        return;
    }
    let new = {
        let mut tried = tried.lock().unwrap();
        let mut most = None;
        for what in &played.left {
            let n = tried.entry(what.clone()).or_default();
            if *n < 3 {
                *n += 1;
                most = most.max(Some((*n, what.clone())));
            }
        }
        most
    };
    let Some((nth, what)) = new else { return };
    // The first seconds of it, the first time; more of it after that.
    let mut frames = 0;
    let mut ops = Vec::new();
    for op in &played.ops {
        if op[0] == "wait" {
            frames += op[1].parse::<u64>().unwrap_or(0);
        }
        if frames > (if what == "memory" { 3600 } else { 900 }) << (nth - 1) {
            break;
        }
        ops.push(op.clone());
    }
    let text = script(
        &ops,
        played.ping,
        played.loss,
        played.sides,
        played.luck,
        Some(rounds(&what)),
    );
    let plain = Run {
        ping: None,
        loss: None,
        ..run.clone()
    };
    let again = built.play("1", &plain, 20.0, Some(&text), false).0;
    let grew: Vec<_> = again
        .faults
        .into_iter()
        .filter(|(kind, ..)| kind == "grows")
        .map(|(kind, _, frame, message)| (kind, ops.len(), frame, message))
        .collect();
    played.frames += again.frames;
    played.faults.extend(grew);
}

/// The name of the next play: every other one goes on from the middle of a play
/// that reached something new. `12.340.57` is play 12 until 340 things were
/// done, then play 57's choices, so a name says a whole play.
fn further(new: &[(String, usize)], seed: u64) -> String {
    if new.is_empty() || seed.is_multiple_of(2) {
        return seed.to_string();
    }
    // The newest more often than not: what is hard to reach is reached late.
    let mix = |by: u64| ((seed + 1).wrapping_mul(by) >> 24) as usize;
    let at = (mix(0x9E37_79B9_7F4A_7C15) % new.len()).max(mix(0xC2B2_AE3D_27D4_EB4F) % new.len());
    let (id, done) = &new[at];
    let parts: Vec<&str> = id.split('.').collect();
    let least = if parts.len() > 1 {
        parts[parts.len() - 2].parse().unwrap_or(0) + 1
    } else {
        1
    };
    if parts.len() > 9 || *done <= least + 2 {
        return seed.to_string();
    }
    let from = (done / 3).max(least);
    let cut = from + mix(0x1656_67B1_9E37_79F9) % (done - from).max(1);
    format!("{id}.{cut}.{seed}")
}

/// Puts one play into the total.
fn add(total: &mut Total, id: &str, played: Played, after: Duration, lines: Option<Lines>) {
    total.plays += 1;
    total.frames += played.frames;
    total.most = total.most.max(played.players);
    total.worst = total.worst.max(played.worst);
    for op in &played.ops {
        *total.ops.entry(op[0].clone()).or_default() += 1;
        if op[0] == "act"
            && let Some(k) = op.get(1).and_then(|k| k.parse().ok())
        {
            *total.acts.entry(k).or_default() += 1;
        }
        if op[0].starts_with("join") {
            total.joins += 1;
        }
    }
    total.gaps.extend(played.gaps.iter().cloned());
    for (k, n) in &played.warned {
        *total.warned.entry(k.clone()).or_default() += n;
    }
    if let Some((server, sides)) = lines {
        let more = |now: &HashMap<u32, u64>, before: &HashMap<u32, u64>| {
            now.iter()
                .any(|(l, n)| *n > 0 && !before.get(l).is_some_and(|n| *n > 0))
        };
        if played.broke.is_none() && (more(&server, &total.hits) || more(&sides, &total.side_hits))
        {
            total.new.push((id.to_string(), played.ops.len()));
        }
        for (l, n) in server {
            *total.hits.entry(l).or_default() += n;
        }
        for (l, n) in sides {
            *total.side_hits.entry(l).or_default() += n;
        }
    }
    if let Some(why) = &played.broke {
        total.broke.push((id.to_string(), why.clone()));
    }
    let mut seen = BTreeSet::new();
    for (kind, op, _, message) in &played.faults {
        let key = key_of(kind, message);
        if !seen.insert(key.clone()) {
            continue;
        }
        if let Some(f) = total.faults.iter_mut().find(|f| f.key == key) {
            f.plays += 1;
            // The shorter way there is cut down.
            if *op < f.op {
                f.op = *op;
                f.id = id.to_string();
                f.first = played.clone();
                f.message = message.clone();
            }
        } else {
            // A long run says what it finds as it finds it.
            eprintln!(
                "{}: {}",
                length(after.as_secs_f64()),
                message.lines().map(str::trim).collect::<Vec<_>>().join(" ")
            );
            total.faults.push(Fault {
                key,
                kind: kind.clone(),
                message: message.clone(),
                id: id.to_string(),
                op: *op,
                after,
                plays: 1,
                first: played.clone(),
            });
        }
    }
}

/// How long one fault is cut down for, in seconds.
const CUTTING: f64 = 60.0;

/// Cuts a fault's play down to the shortest list that still shows it: what
/// came after it first, then players, then runs of things done, then waits,
/// then values.
fn cut(built: &Built, run: &Run, f: &Fault) -> Short {
    let began = Instant::now();
    let (mut ping, mut loss) = (f.first.ping, f.first.loss);
    let luck = std::cell::Cell::new(f.first.luck);
    let repeats = (f.kind == "grows").then(|| rounds(&f.message));
    let mut ops = f.first.ops.clone();
    ops.truncate(f.op.max(1));
    let mut message = f.message.clone();
    let shows = |ops: &[Op], ping: f64, loss: f64| -> Option<String> {
        let text = script(ops, ping, loss, f.first.sides, luck.get(), repeats);
        let plain = Run {
            ping: None,
            loss: None,
            ..run.clone()
        };
        let limit = if repeats.is_some() { 20.0 } else { 1.0 };
        let played = built.play("1", &plain, limit, Some(&text), false).0;
        played
            .faults
            .iter()
            .find(|(k, _, _, m)| key_of(k, m) == f.key)
            .map(|(_, _, _, m)| m.clone())
    };
    let mut again = false;
    for whole in [false, false, true] {
        if whole && repeats.is_none() {
            ops = f.first.ops.clone();
        }
        if let Some(m) = shows(&ops, ping, loss) {
            message = m;
            again = true;
            break;
        }
    }
    if !again {
        return Short {
            ops,
            ping,
            loss,
            message,
            repeats,
            again,
        };
    }
    let late = || began.elapsed().as_secs_f64() > CUTTING;
    if (ping > 0.0 || loss > 0.0)
        && let Some(m) = shows(&ops, 0.0, 0.0)
    {
        (ping, loss, message) = (0.0, 0.0, m);
    }
    // With a test's dice.
    if luck.get() != 1 {
        let own = luck.replace(1);
        match shows(&ops, ping, loss) {
            Some(m) => message = m,
            None => luck.set(own),
        }
    }
    // Without each player in turn.
    let names: BTreeSet<String> = ops.iter().filter_map(|o| who(o).cloned()).collect();
    let mut names: Vec<String> = names.into_iter().collect();
    let mut size = (names.len() / 2).max(1);
    loop {
        let mut at = names.len();
        while at > 0 && !late() {
            let from = at.saturating_sub(size);
            let without = &names[from..at];
            let less: Vec<Op> = ops
                .iter()
                .filter(|o| !who(o).is_some_and(|w| without.contains(w)))
                .cloned()
                .collect();
            if !less.is_empty()
                && less.len() < ops.len()
                && let Some(m) = shows(&less, ping, loss)
            {
                (ops, message) = (less, m);
                names.drain(from..at);
            }
            at = from;
        }
        if late() || size == 1 {
            break;
        }
        size = size.div_ceil(2);
    }
    // One wait for each run of them.
    let mut less: Vec<Op> = Vec::new();
    for op in &ops {
        match less.last_mut() {
            Some(last) if op[0] == "wait" && last[0] == "wait" => {
                let n = |op: &Op| op[1].parse::<u64>().unwrap_or(1);
                last[1] = (n(last) + n(op)).to_string();
            }
            _ => less.push(op.clone()),
        }
    }
    if less.len() < ops.len()
        && !late()
        && let Some(m) = shows(&less, ping, loss)
    {
        (ops, message) = (less, m);
    }
    // Without runs of what was done, the longest first.
    let mut size = (ops.len() / 2).max(1);
    loop {
        let mut at = ops.len();
        let mut any = false;
        while at > 0 && !late() {
            let from = at.saturating_sub(size);
            let mut less = ops.clone();
            less.drain(from..at);
            if !less.is_empty()
                && let Some(m) = shows(&less, ping, loss)
            {
                (ops, message) = (less, m);
                any = true;
            }
            at = from.min(ops.len());
        }
        if late() || (size == 1 && !any) {
            break;
        }
        if size > 1 {
            size = size.div_ceil(2);
        }
    }
    // Shorter waits, then plainer values.
    for i in 0..ops.len() {
        if ops[i][0] == "wait" {
            let n: u64 = ops[i][1].parse().unwrap_or(1);
            for to in [1, n / 8, n / 2] {
                if to == 0 || to >= n || late() {
                    continue;
                }
                let mut less = ops.clone();
                less[i][1] = to.to_string();
                if let Some(m) = shows(&less, ping, loss) {
                    (ops, message) = (less, m);
                    break;
                }
            }
        }
        if ops[i][0] == "act" {
            for k in 3..ops[i].len() {
                if ops[i][k] == "1" || late() {
                    continue;
                }
                let mut less = ops.clone();
                less[i][k] = "1".into();
                if let Some(m) = shows(&less, ping, loss) {
                    (ops, message) = (less, m);
                }
            }
        }
        if ops[i][0] == "joining" || ops[i][0] == "leaving" {
            let mut less = ops.clone();
            less[i][0] = if ops[i][0] == "joining" {
                "join"
            } else {
                "leave"
            }
            .into();
            if !late()
                && let Some(m) = shows(&less, ping, loss)
            {
                (ops, message) = (less, m);
            }
        }
    }
    Short {
        ops,
        ping,
        loss,
        message,
        repeats,
        again,
    }
}

/// Whose op it is.
fn who(op: &Op) -> Option<&String> {
    match op[0].as_str() {
        "act" => op.get(2),
        "wait" => None,
        _ => op.get(1),
    }
}

/// A short play as a `test`, and whether a test can do all of it.
fn as_test(w: &Writer, all: &[Action], short: &Short, id: &str) -> (String, bool) {
    let mut lines: Vec<String> = Vec::new();
    let mut runs = short.repeats.is_none();
    // Each player here, by the name a line calls them.
    let mut here: HashMap<String, String> = HashMap::new();
    let mut times: HashMap<String, u32> = HashMap::new();
    for (i, op) in short.ops.iter().enumerate() {
        let name = who(op).cloned().unwrap_or_default();
        let var = |times: &HashMap<String, u32>| {
            let n = times.get(&name).copied().unwrap_or(1);
            let low = name.to_lowercase();
            if n > 1 { format!("{low}{n}") } else { low }
        };
        // One who joined in a thread of their own is found by name.
        if !matches!(op[0].as_str(), "join" | "joining" | "wait")
            && here.get(&name).is_some_and(|v| v.is_empty())
        {
            let v = var(&times);
            lines.push(format!(
                "let {v} = Players.GetPlayers().find(|p| p.Name == \"{name}\")!"
            ));
            here.insert(name.clone(), v);
        }
        let known = here.get(&name).cloned();
        let named_later = short.ops[i + 1..]
            .iter()
            .take_while(|o| !(matches!(o[0].as_str(), "join" | "joining") && who(o) == Some(&name)))
            .any(|o| who(o) == Some(&name));
        match op[0].as_str() {
            "wait" => {
                let frames: f64 = op[1].parse().unwrap_or(1.0);
                let s = format!("{:.3}", frames / 60.0);
                let s = s.trim_end_matches('0').trim_end_matches('.');
                lines.push(format!("await task.wait({s})"));
            }
            "join" | "joining" => {
                if known.is_some() {
                    continue;
                }
                *times.entry(name.clone()).or_default() += 1;
                let mut call = format!("await join(\"{name}\"");
                if op.len() > 4 && op[2] != "nil" {
                    call.push_str(&format!(", at: Vector3({}, {}, {})", op[2], op[3], op[4]));
                }
                if let Some(s) = op.get(5).filter(|s| *s != "nil") {
                    call.push_str(&format!(", loading: {s}"));
                }
                call.push(')');
                if op[0] == "joining" {
                    lines.push(format!("spawn {{\n    {call}\n}}"));
                    here.insert(name, String::new());
                } else {
                    let v = var(&times);
                    lines.push(if named_later {
                        format!("let {v} = {call}")
                    } else {
                        call
                    });
                    here.insert(name, v);
                }
            }
            _ if known.is_none() => {}
            "leave" | "leaving" => {
                let v = known.unwrap();
                here.remove(&name);
                lines.push(if op[0] == "leave" {
                    format!("await leave({v})")
                } else {
                    format!("spawn {{\n    await leave({v})\n}}")
                });
            }
            "go" => lines.push(format!(
                "{}.Character!.PivotTo(CFrame({}, {}, {}))",
                known.unwrap(),
                op[2],
                op[3],
                op[4]
            )),
            "die" => lines.push(format!("{}.Character!.Humanoid.Health = 0", known.unwrap())),
            // Off the edge of the world.
            "fall" => {
                let v = known.unwrap();
                lines.push(format!("{v}.Character!.Humanoid.Health = 0"));
                lines.push(format!("{v}.Character!.HumanoidRootPart.Destroy()"));
            }
            "respawn" => lines.push(format!("{}.LoadCharacterAsync()", known.unwrap())),
            "act" => {
                let v = known.unwrap();
                let k: usize = op[1].parse().unwrap_or(0);
                let mut drawn = op[3..].iter().filter_map(|n| n.parse::<i64>().ok());
                match w.line(&all[k], &v, &mut Mode::Show(&mut drawn)) {
                    Some(line) => lines.push(
                        line.replace("rivet_p)", &format!("{v})"))
                            .replace("rivet_p,", &format!("{v},"))
                            .replace("rivet_", "")
                            .replace(" ?? return)", ")!")
                            .replace("(pick_", "pick_")
                            .replace("(by(", "by(")
                            .replace("))!", ")!"),
                    ),
                    None => runs = false,
                }
            }
            "click" => {
                runs = false;
                lines.push(format!(
                    "-- {name} presses the button {} on their screen",
                    op[2]
                ));
            }
            // Roblox gives each new character a copy of what is there.
            "hold" => {
                let v = known.unwrap();
                lines.push(format!(
                    "StarterPack.FindFirstChild(\"{}\")!.Clone().Parent = {v}.Character!",
                    op[2]
                ));
            }
            "look" => {
                runs = false;
                lines.push(format!("-- {name} moves the mouse by {}, {}", op[2], op[3]));
            }
            "swing" => {
                runs = false;
                lines.push(format!("-- {name} clicks with the tool in hand"));
            }
            "use" => {
                runs = false;
                lines.push(format!("-- {name} goes to {} and uses it", op[2]));
            }
            "cheat" => {
                runs = false;
                lines.push(format!(
                    "-- {name} is a cheat, who sends remote {} what no client of the game would",
                    op[2]
                ));
            }
            _ => {}
        }
    }
    if let Some(n) = short.repeats {
        lines.push(format!(
            "-- and all of it {n} times, everybody leaving after each"
        ));
    }
    let body = lines.join("\n");
    let text = format!("test(\"random play {id}\") {{\n{body}\n}}\n");
    let text = format!("{text}{}", helpers(&text, ""));
    let text = crate::syntax::format::format(&text).unwrap_or(text);
    (text, runs)
}

/// Whether the test, put in the game, fails with the same fault.
fn fails_too(
    file: &SourceFile,
    game: Option<&Path>,
    level: Level,
    luau: &Path,
    all: &[Action],
    short: &Short,
    text: &str,
) -> bool {
    // In the file of the first remote it calls, whose names it uses.
    let part = short
        .ops
        .iter()
        .filter(|o| o[0] == "act")
        .filter_map(|o| all.get(o[1].parse::<usize>().ok()?))
        .find(|a| matches!(a.does, Does::Remote(_)))
        .map_or(file.parts.len() - 1, |a| a.part);
    let mut text = text.to_string();
    // It ends once what it did has had a moment.
    if let Some(end) = text.find("\n}\n") {
        text.insert_str(end, "\n    await task.wait(3)");
    }
    let new = with_text(file, &HashMap::from([(part, format!("\n{text}"))]));
    let Ok(Some(mut plan)) = crate::plan_tests(&new, level, false) else {
        return false;
    };
    if let Some(dir) = game
        && plan.keep(dir).is_err()
    {
        return false;
    }
    let Some((module, names)) = &plan.roblox else {
        return false;
    };
    let Some(i) = names.iter().position(|n| n.starts_with("random play ")) else {
        return false;
    };
    let Ok(sides) = crate::compile_test_sides(&new, level) else {
        return false;
    };
    let sides = crate::standin::Sides {
        client: sides.client.as_ref(),
        network: crate::standin::Network {
            ping: short.ping,
            loss: short.loss,
            pause: 0.0,
        },
        ..Default::default()
    };
    crate::standin::run_one(module, Some(&sides), i, luau).is_ok_and(|o| !o.passed)
}

/// The end of the report: what was done, what was never reached, and what
/// the stand-in could not do.
fn totals(
    total: &Total,
    all: &[Action],
    on: &[bool],
    left: &[String],
    file: &SourceFile,
    module: &crate::luau::Luau,
    client: Option<&crate::luau::Luau>,
) -> String {
    let mut out = String::from("\n");
    let count = |k: &str| total.ops.get(k).copied().unwrap_or(0);
    out.push_str(&format!(
        "did: {} joins, {} remotes and keys, {} screen buttons, {} walks, {} prompts, {} tools, {} cheats' calls\n",
        total.joins,
        count("act"),
        count("click"),
        count("go"),
        count("use"),
        count("hold") + count("swing"),
        count("cheat"),
    ));
    if total.worst > 0 {
        out.push_str(&format!(
            "the slowest second: {:.1} ms a step of the server, on this machine\n",
            total.worst as f64 / 1000.0
        ));
    }
    let mut never: Vec<&str> = Vec::new();
    for (k, a) in all.iter().enumerate() {
        let done = all
            .iter()
            .enumerate()
            .any(|(i, b)| b.name == a.name && total.acts.contains_key(&i));
        if on[k] && !done && !never.contains(&a.name.as_str()) {
            never.push(&a.name);
        }
    }
    if !never.is_empty() && total.plays > 1 {
        out.push_str(&format!("never done: {}\n", never.join(", ")));
    }
    if !left.is_empty() {
        out.push_str("can't be done here:\n");
        for l in left {
            out.push_str(&format!("  {l}\n"));
        }
    }
    if !total.hits.is_empty() {
        let mut sides = vec![(module, &total.hits)];
        if let Some(client) = client {
            sides.push((client, &total.side_hits));
        }
        out.push_str(&lines_ran(file, &sides));
    }
    if !total.gaps.is_empty() {
        out.push_str("where the stand-in can't say what Roblox does, code stopped there:\n");
        for (what, at) in total.gaps.iter().take(20) {
            let at = if at.is_empty() {
                String::new()
            } else {
                format!(", at {}", at.trim_start_matches("./"))
            };
            out.push_str(&format!("  it {what}{at}\n"));
        }
    }
    if !total.warned.is_empty() {
        let mut warned: Vec<(&String, &u64)> = total.warned.iter().collect();
        warned.sort_by_key(|(_, n)| std::cmp::Reverse(**n));
        out.push_str("the game's own warnings:\n");
        for (text, n) in warned.iter().take(8) {
            out.push_str(&format!(
                "  {n} time{}: {text}\n",
                if **n == 1 { "" } else { "s" }
            ));
        }
    }
    for (id, why) in total.broke.iter().take(3) {
        out.push_str(&format!("play {id} broke off: {}\n", short_of(why)));
    }
    if total.broke.len() > 3 {
        out.push_str(&format!("and {} more broke off\n", total.broke.len() - 3));
    }
    out
}

/// A line with each player's name in it as `P`: whoever it happened to, it is
/// the same.
fn nameless(text: &str) -> String {
    let mut out = String::new();
    let mut word = String::new();
    for c in text.chars().chain(['\n']) {
        if c.is_ascii_alphanumeric() || c == '_' || c == '#' {
            word.push(c);
            continue;
        }
        out.push_str(match word.as_str() {
            "Ana" | "Bo" | "Cy" | "Di" | "Eli" | "Fay" | "Gus" | "Hal" | "P#" => "P",
            w => w,
        });
        word.clear();
        out.push(c);
    }
    out.pop();
    out
}

/// A line with each number in it as `#`, and each player as `P`, so two that
/// differ in one are one.
fn numberless(text: &str) -> String {
    let mut out = String::new();
    for c in text.chars() {
        if !c.is_ascii_digit() {
            out.push(c);
        } else if !out.ends_with('#') {
            out.push('#');
        }
    }
    nameless(&out.replace(" -#", " #"))
}

fn short_of(why: &str) -> String {
    let ours = |l: &&str| !["", "--rivet--", "error"].contains(&l.trim());
    let lines: Vec<&str> = why
        .lines()
        .filter(|l| ours(l) && !l.starts_with("Coverage dump written"))
        .collect();
    // What went wrong comes first, and then where, from the inside out.
    let end = &lines[lines.len().saturating_sub(6).max(1).min(lines.len())..];
    let first = lines.first().into_iter();
    first.chain(end).copied().collect::<Vec<_>>().join("\n  ")
}

/// How much of the game's own code ran, on the server or on a player's side,
/// and the longest stretches of it that ran on neither.
fn lines_ran(file: &SourceFile, sides: &[(&crate::luau::Luau, &HashMap<u32, u64>)]) -> String {
    // The map names lines of the text played, whose files are longer: each
    // is told by its file and its line there.
    let own: HashMap<&str, u32> = file
        .parts
        .iter()
        .enumerate()
        .map(|(i, p)| {
            let end = file
                .parts
                .get(i + 1)
                .map_or(file.text.lines().count() as u32, |n| n.lines_before);
            (p.name.as_str(), end - p.lines_before)
        })
        .collect();
    let tests = test_lines(file);
    let mut ran: BTreeSet<(String, u32)> = BTreeSet::new();
    let mut missed = BTreeSet::new();
    for (module, hits) in sides {
        let place = |l: u32| -> Option<(String, u32)> {
            let at = module.map.place(l);
            let (name, line) = at.rsplit_once(':')?;
            let line: u32 = line.parse().ok()?;
            (!name.starts_with("rivet/")
                && !crate::framework::FILES.iter().any(|(f, _)| *f == name)
                && line <= *own.get(name)?
                && !tests.contains(&(name.to_string(), line)))
            .then(|| (name.to_string(), line))
        };
        let c = crate::tests::covered(module, hits);
        ran.extend(c.ran.iter().filter_map(|&l| place(l)));
        missed.extend(c.missed.iter().filter_map(|&l| place(l)));
    }
    let missed: Vec<(String, u32)> = missed.difference(&ran).cloned().collect();
    let all = ran.len() + missed.len();
    if all == 0 {
        return String::new();
    }
    let mut out = format!(
        "{} of the game's {all} lines ran ({}%)\n",
        ran.len(),
        ran.len() * 100 / all
    );
    // Each line nothing reached, for whoever works on this file.
    if std::env::var_os("RIVET_LINES").is_some() {
        for (name, line) in &missed {
            let part = file.parts.iter().find(|p| p.name == *name).unwrap();
            eprintln!("{name}:{line} {}", file.line_text(part.lines_before + line));
        }
    }
    // The longest stretches nothing reached.
    let mut runs: Vec<(String, u32, u32, u32)> = Vec::new();
    for (name, line) in &missed {
        match runs.last_mut() {
            Some((n, _, last, count))
                if n == name
                    && !ran
                        .range((name.clone(), *last)..(name.clone(), *line))
                        .any(|_| true) =>
            {
                *last = *line;
                *count += 1;
            }
            _ => runs.push((name.clone(), *line, *line, 1)),
        }
    }
    runs.sort_by_key(|r| std::cmp::Reverse(r.3));
    for (name, from, to, _) in runs.iter().take(8) {
        let part = file.parts.iter().find(|p| p.name == *name).unwrap();
        let text = file.line_text(part.lines_before + from).trim();
        out.push_str(&format!("  never: {name}:{from}-{to}  {text}\n"));
    }
    out
}

/// Every line of the game's tests by file, and of each function only they
/// call.
fn test_lines(file: &SourceFile) -> BTreeSet<(String, u32)> {
    // Each line's file and number, and the function it is in.
    struct Line<'a> {
        at: (String, u32),
        text: &'a str,
        within: Option<&'a str>,
        test: bool,
    }
    let mut lines = Vec::new();
    let mut names = BTreeSet::new();
    for (i, part) in file.parts.iter().enumerate() {
        let end = file
            .parts
            .get(i + 1)
            .map_or(file.text.len(), |p| p.start as usize);
        let (mut test, mut within) = (false, None);
        for (n, text) in file.text[part.start as usize..end].lines().enumerate() {
            if ["test(", "bench(", "story("]
                .iter()
                .any(|w| text.starts_with(w))
            {
                test = true;
            }
            let head = text
                .trim_start_matches("pub ")
                .trim_start_matches("client ");
            if let Some(rest) = head.strip_prefix("fn ") {
                within = rest
                    .split(|c: char| !c.is_alphanumeric() && c != '_')
                    .next();
                names.extend(within);
            }
            if !text.starts_with("use ") && !text.trim_start().starts_with("--") {
                lines.push(Line {
                    at: (part.name.clone(), n as u32 + 1),
                    text,
                    within,
                    test,
                });
            }
            if text.starts_with('}') {
                (test, within) = (false, None);
            }
        }
    }
    loop {
        let mut called = BTreeSet::new();
        for line in lines.iter().filter(|l| !l.test) {
            for word in line.text.split(|c: char| !c.is_alphanumeric() && c != '_') {
                if line.within != Some(word) && names.contains(word) {
                    called.insert(word);
                }
            }
        }
        let before = lines.iter().filter(|l| l.test).count();
        for line in &mut lines {
            line.test |= line.within.is_some_and(|name| !called.contains(name));
        }
        if lines.iter().filter(|l| l.test).count() == before {
            break;
        }
    }
    lines.into_iter().filter(|l| l.test).map(|l| l.at).collect()
}

#[cfg(test)]
mod tests {
    use super::{angled, short_of};

    #[test]
    fn an_angle_is_asked_of_whatever_stands_before_it() {
        for (line, asked) in [
            ("way:Angle(to)", "rivet_s.rivet_angle(way, to)"),
            (
                "x = deg(a.b.look:Angle(to)) + 1",
                "x = deg(rivet_s.rivet_angle(a.b.look, to)) + 1",
            ),
            (
                "deg(top.gun(car, 1).LookVector:Angle(to))",
                "deg(rivet_s.rivet_angle(top.gun(car, 1).LookVector, to))",
            ),
            (
                "f(car[4].LookVector:Angle(first), 2)",
                "f(rivet_s.rivet_angle(car[4].LookVector, first), 2)",
            ),
        ] {
            assert_eq!(angled(line), asked);
        }
    }

    #[test]
    fn what_went_wrong_is_said_before_where() {
        let why = "./client.luau:8: Expected ')'\nstacktrace:\n1\n2\n3\n4\n5\n6\n7";
        assert_eq!(
            short_of(why),
            "./client.luau:8: Expected ')'\n  2\n  3\n  4\n  5\n  6\n  7"
        );
        assert_eq!(short_of("one\ntwo"), "one\n  two");
    }
}

//! Tests that reach Roblox, run off Roblox on a stand-in server written in
//! Luau (`standin/server.luau`): each test's task, the same Luau a Luau
//! execution task runs on a real server, with the stand-in's `game`,
//! `Instance`, `task` and data types in place of Roblox's. Whatever the
//! stand-in can't give as Roblox would is a gap: the test is set aside for
//! `--roblox`, never given another answer.

use std::collections::BTreeSet;
use std::path::Path;
use std::process::Command;

use crate::roblox::{ApiType, Member, api};
use crate::tests::Outcome;

/// The stand-in server.
pub const SERVER: &str = include_str!("standin/server.luau");

/// The names the task's first line takes from the stand-in, in place of
/// Roblox's globals.
const GLOBALS: &[&str] = &[
    "game",
    "Instance",
    "workspace",
    "task",
    "os",
    "typeof",
    "print",
    "warn",
    "debug",
    "tick",
    "time",
    "Vector3",
    "Vector2",
    "CFrame",
    "Color3",
    "BrickColor",
    "UDim",
    "UDim2",
    "Enum",
    "NumberRange",
    "NumberSequence",
    "NumberSequenceKeypoint",
    "ColorSequence",
    "ColorSequenceKeypoint",
    "TweenInfo",
    "PhysicalProperties",
    "Rect",
    "DateTime",
    "Random",
    "require",
    "Ray",
    "RaycastParams",
    "OverlapParams",
    "Region3",
    "Region3int16",
    "Vector3int16",
    "Vector2int16",
    "Axes",
    "Faces",
    "Font",
    "Content",
    "SharedTable",
    "CatalogSearchParams",
    "Path2DControlPoint",
    "FloatCurveKey",
    "RotationCurveKey",
    "ValueCurveKey",
    "settings",
    "UserSettings",
    "stats",
    "wait",
    "delay",
    "spawn",
    "elapsedTime",
    "version",
    "plugin",
];

/// Classes the stand-in or the test players make whatever the program says.
const ALWAYS: &[&str] = &[
    "DataModel",
    "Workspace",
    "Players",
    "Lighting",
    "ReplicatedFirst",
    "ReplicatedStorage",
    "ServerScriptService",
    "ServerStorage",
    "StarterGui",
    "StarterPack",
    "StarterPlayer",
    "StarterPlayerScripts",
    "StarterCharacterScripts",
    "Teams",
    "SoundService",
    "CollectionService",
    "RunService",
    "DataStoreService",
    "HttpService",
    "ScriptContext",
    "Folder",
    "Model",
    "Part",
    "Humanoid",
    "Backpack",
    "Player",
    "PlayerGui",
];

/// Enums the stand-in's own defaults use, and its test players
/// (`PlayerPresence`, `Loading` until they can play).
const ENUMS: &[&str] = &[
    "Material",
    "PartType",
    "PlayerPresence",
    "RaycastFilterType",
    "SurfaceType",
    "TextXAlignment",
    "TextYAlignment",
];

/// The task file for the `i`th test: its first line brings in the stand-in
/// and starts the task in it, so every line after keeps its number. Luau's
/// own `require` stays as `rivet_require`, for the game's packages: the
/// stand-in's `require` is a gap, for a script's require of a ModuleScript.
pub fn task_file(module: &crate::luau::Luau, i: usize) -> String {
    let names = GLOBALS.join(", ");
    let values: Vec<String> = GLOBALS.iter().map(|g| format!("rivet_s.{g}")).collect();
    format!(
        "local rivet_require = require local rivet_s = require(\"./server\") local {names} = {} return rivet_s.run(function() {}end)\n",
        values.join(", "),
        crate::tests::task_script(module, i, false)
    )
}

/// The classes and enums of Roblox's API that the module could use, as
/// `data.luau`: each class with its superclass and its own members, and each
/// enum with its items.
pub fn data(module: &str) -> String {
    let api = api();
    let mut wanted: BTreeSet<usize> = BTreeSet::new();
    let add = |name: &str, wanted: &mut BTreeSet<usize>| {
        let mut at = api.class_index.get(name).copied();
        while let Some(c) = at {
            if !wanted.insert(c) {
                break;
            }
            at = api.classes[c].superclass;
        }
    };
    for name in ALWAYS {
        add(name, &mut wanted);
    }
    // Every quoted name that is a class's: `Instance.new("Part")`,
    // `GetService("Lighting")`, `IsA("BasePart")`. Every piece between two
    // quotes, not every other one: a `\"` in a test's message would put the
    // pieces after it out of step.
    for quoted in module.split('"').skip(1) {
        if quoted.len() < 64 && quoted.bytes().all(|b| b.is_ascii_alphanumeric()) {
            add(quoted, &mut wanted);
        }
    }
    // An Animator's `LoadAnimation` makes an `AnimationTrack`, which no
    // script names.
    if api
        .class_index
        .get("Animator")
        .is_some_and(|c| wanted.contains(c))
    {
        add("AnimationTrack", &mut wanted);
    }
    let mut out = String::from(
        "-- Roblox's API for the stand-in, written by Rivet.\nreturn {\n\tclasses = {\n",
    );
    for &c in &wanted {
        let class = &api.classes[c];
        let mut props = Vec::new();
        let mut events = Vec::new();
        let mut methods = Vec::new();
        let mut callbacks = Vec::new();
        let mut names: Vec<&String> = class.members.keys().collect();
        names.sort();
        for name in names {
            match &class.members[name] {
                Member::Prop { ty, .. } => props.push(format!("{name}:{}", kind(ty))),
                Member::Event(_) => events.push(name.clone()),
                Member::Method(_) => methods.push(name.clone()),
                Member::Callback(_) => callbacks.push(name.clone()),
            }
        }
        let superclass = class
            .superclass
            .map_or(String::new(), |s| api.classes[s].name.clone());
        out.push_str(&format!(
            "\t\t{} = {{ \"{superclass}\", \"{}\", \"{}\", \"{}\", \"{}\", {}, {} }},\n",
            class.name,
            props.join(" "),
            events.join(" "),
            methods.join(" "),
            callbacks.join(" "),
            class.creatable,
            class.service,
        ));
    }
    out.push_str("\t},\n\tenums = {\n");
    let mut enums: BTreeSet<&str> = ENUMS.iter().copied().collect();
    for part in module.split("Enum.").skip(1) {
        let name: String = part
            .chars()
            .take_while(|c| c.is_ascii_alphanumeric())
            .collect();
        if let Some(&e) = api.enum_index.get(&name) {
            enums.insert(&api.enums[e].name);
        }
    }
    for name in enums {
        let Some(&e) = api.enum_index.get(name) else {
            continue;
        };
        let items: Vec<String> = api.enums[e]
            .items
            .iter()
            .map(|(item, value)| format!("{item} = {value}"))
            .collect();
        out.push_str(&format!("\t\t{name} = {{ {} }},\n", items.join(", ")));
    }
    out.push_str("\t},\n}\n");
    out
}

/// A property's type as the stand-in needs it: a number Roblox keeps in 32
/// bits, a whole number, an Instance (nil until set), or anything else.
fn kind(ty: &ApiType) -> char {
    match ty {
        ApiType::Number => 'n',
        ApiType::Int => 'i',
        ApiType::Optional(inner) => match inner.as_ref() {
            ApiType::Named(n) if api().class_index.contains_key(n) => 'o',
            _ => 'x',
        },
        ApiType::Named(n) if api().class_index.contains_key(n) => 'o',
        // A kind built into Rivet, `PlaceId`: its base.
        ApiType::Named(n) => match crate::types::built_in_base(n) {
            Some(crate::types::INT) => 'i',
            Some(crate::types::NUMBER) => 'n',
            _ => 'x',
        },
        _ => 'x',
    }
}

/// Runs a Luau file on the stand-in as a Luau execution task runs on a real
/// server, and gives what it printed.
pub fn run_file(text: &str, luau: &Path) -> Result<String, String> {
    let dir = std::env::temp_dir().join(format!(
        "rivet-standin-{}-{}",
        std::process::id(),
        RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let names = GLOBALS.join(", ");
    let values: Vec<String> = GLOBALS.iter().map(|g| format!("rivet_s.{g}")).collect();
    let task = format!(
        "local rivet_require = require local rivet_s = require(\"./server\") local {names} = {} return rivet_s.run(function() {text}\nend)\n",
        values.join(", ")
    );
    let result = std::fs::write(dir.join("server.luau"), SERVER)
        .and_then(|()| std::fs::write(dir.join("data.luau"), data(text)))
        .and_then(|()| std::fs::write(dir.join("task.luau"), task))
        .map_err(|e| e.to_string())
        .and_then(|()| {
            Command::new(luau)
                .arg("task.luau")
                .current_dir(&dir)
                .output()
                .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))
        });
    let _ = std::fs::remove_dir_all(&dir);
    let out = result?;
    Ok(crate::tests::printed(&out))
}

static RUNS: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

/// Runs each test of a module of tests on Roblox (`luau::write_roblox_tests`)
/// on the stand-in, each in a Luau of its own: a passing or failing test, or
/// one set aside for `--roblox` at the first gap it reached.
pub fn run(
    module: &crate::luau::Luau,
    names: &[String],
    luau: &Path,
) -> Result<Vec<Outcome>, String> {
    let dir = std::env::temp_dir().join(format!(
        "rivet-standin-{}-{}",
        std::process::id(),
        RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let result = run_in(module, names, luau, &dir);
    let _ = std::fs::remove_dir_all(&dir);
    result
}

fn run_in(
    module: &crate::luau::Luau,
    names: &[String],
    luau: &Path,
    dir: &Path,
) -> Result<Vec<Outcome>, String> {
    let write =
        |name: &str, text: &str| std::fs::write(dir.join(name), text).map_err(|e| e.to_string());
    write("server.luau", SERVER)?;
    write("data.luau", &data(&module.text))?;
    // The game's packages, as the tests off Roblox have them.
    for (rel, text) in &module.beside {
        let path = dir.join(rel);
        std::fs::create_dir_all(path.parent().unwrap()).map_err(|e| e.to_string())?;
        std::fs::write(&path, text).map_err(|e| e.to_string())?;
    }
    let mut outcomes = Vec::new();
    for (i, name) in names.iter().enumerate() {
        let file = dir.join(format!("task{}.luau", i + 1));
        std::fs::write(&file, task_file(module, i)).map_err(|e| e.to_string())?;
        // By its bare name from its own folder, as `tests::run` does.
        let bare = format!("./task{}.luau", i + 1);
        let out = Command::new(crate::tests::absolute(luau))
            .arg(&bare)
            .current_dir(dir)
            .output()
            .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
        let text = crate::tests::printed(&out);
        let chunk = bare.as_str();
        let text = module.map.translate(&text, chunk);
        outcomes.push(outcome(name, &text));
    }
    Ok(outcomes)
}

/// How a test went, from what its task printed.
fn outcome(name: &str, text: &str) -> Outcome {
    if let Some((_, gap)) = text.rsplit_once("--rivet-gap--\n") {
        let mut lines = gap.lines();
        let what = lines.next().unwrap_or("");
        let at = lines.next().unwrap_or("");
        let at = if at.is_empty() {
            String::new()
        } else {
            format!(", at {at}")
        };
        if let Some(doing) = what.strip_prefix("needs physics to ") {
            return Outcome {
                name: name.to_string(),
                passed: true,
                detail: format!(
                    "needs physics{at}: neither the stand-in nor a Luau execution task can {doing}; \
                     a playtest or a live server can"
                ),
                on_roblox: false,
                skipped: true,
                physics: true,
            };
        }
        return Outcome {
            name: name.to_string(),
            passed: true,
            detail: format!("runs on Roblox, with --roblox: the stand-in server {what}{at}"),
            on_roblox: true,
            skipped: true,
            physics: false,
        };
    }
    // A Roblox method of a vector, which a Luau vector has none of.
    if let Some(at) = text.find("attempt to index vector with '") {
        let rest = &text[at + "attempt to index vector with '".len()..];
        let method = rest.split('\'').next().unwrap_or("");
        return Outcome {
            name: name.to_string(),
            passed: true,
            detail: format!(
                "runs on Roblox, with --roblox: the stand-in server has no `Vector3.{method}`"
            ),
            on_roblox: true,
            skipped: true,
            physics: false,
        };
    }
    let (printed, result) = match text.rsplit_once("--rivet--\n") {
        Some((p, r)) => (p.to_string(), r.trim_end().to_string()),
        None => (String::new(), format!("error\n{}", text.trim_end())),
    };
    let (passed, why) = match result.split_once('\n') {
        None if result == "ok" => (true, String::new()),
        // A warning Roblox printed after the outcome, such as a data
        // store's queue, doesn't change it.
        Some(("ok", _)) => (true, String::new()),
        Some(("expect", why)) => (false, why.to_string()),
        Some(("error", why)) => (false, format!("stopped with an error: {why}")),
        _ => (false, result.clone()),
    };
    let mut detail = why;
    let printed: Vec<&str> = printed.lines().filter(|l| !l.trim().is_empty()).collect();
    if !passed && !printed.is_empty() {
        detail.push_str("\nit printed:\n");
        detail.push_str(&printed.join("\n"));
    }
    Outcome {
        name: name.to_string(),
        passed,
        detail,
        on_roblox: false,
        skipped: false,
        physics: false,
    }
}

/// With `--roblox`: Roblox's outcomes, each failed where the stand-in gave
/// another answer, since then the stand-in is wrong and would mislead.
pub fn compare(roblox: Vec<Outcome>, stand_in: &[Outcome]) -> Vec<Outcome> {
    roblox
        .into_iter()
        .map(|mut o| {
            if let Some(s) = stand_in.iter().find(|s| s.name == o.name)
                && !s.skipped
                && s.passed != o.passed
            {
                o.passed = false;
                let said = if s.passed {
                    "passed".to_string()
                } else {
                    format!("failed: {}", s.detail.lines().next().unwrap_or(""))
                };
                o.detail.push_str(&format!(
                    "{}Roblox and the stand-in server disagree: on the stand-in it {said}",
                    if o.detail.is_empty() { "" } else { "\n" }
                ));
            }
            o
        })
        .collect()
}

/// How one story showed on the stand-in: the Instances of its screen, a line
/// each, or why it could not.
pub struct Shown {
    pub name: String,
    pub screen: String,
    pub passed: bool,
    pub detail: String,
}

/// Shows each story of a stories' module (`luau::write_stories`) on the
/// stand-in, each in a Luau of its own.
pub fn stories(
    module: &crate::luau::Luau,
    names: &[String],
    luau: &Path,
) -> Result<Vec<Shown>, String> {
    let mut out = Vec::new();
    for (i, name) in names.iter().enumerate() {
        // A stop is said, on the first line, so the line map holds.
        let text = format!(
            "game:GetService(\"ScriptContext\").Error:Connect(function(m) print(\"--rivet-stop--\") print(m) end) {}",
            module.text.replacen(
                "local rivet_pick = tonumber((...))",
                &format!("local rivet_pick = {}", i + 1),
                1
            )
        );
        let printed = run_file(&text, luau)?;
        let printed = module.map.translate(&printed, "./task.luau");
        let shown = match printed.split_once("--rivet-story--\n") {
            Some((said, screen))
                if !printed.contains("--rivet-gap--") && !printed.contains("--rivet-stop--") =>
            {
                Shown {
                    name: name.clone(),
                    screen: screen.to_string(),
                    passed: true,
                    detail: said.trim_end().to_string(),
                }
            }
            _ => {
                let why = match printed.rsplit_once("--rivet-gap--\n") {
                    Some((_, gap)) => {
                        let mut lines = gap.lines();
                        let what = lines.next().unwrap_or("");
                        let at = lines
                            .next()
                            .map(|a| format!(", at {a}"))
                            .unwrap_or_default();
                        format!("the stand-in server {what}{at}")
                    }
                    None => match printed.split_once("--rivet-stop--\n") {
                        Some((_, stop)) => {
                            format!("it stopped: {}", stop.lines().next().unwrap_or("").trim())
                        }
                        None => "it stopped before it gave its screen".to_string(),
                    },
                };
                Shown {
                    name: name.clone(),
                    screen: String::new(),
                    passed: false,
                    detail: why,
                }
            }
        };
        out.push(shown);
    }
    Ok(out)
}

/// `rivet story`'s report: each story's name, then its screen indented.
pub fn stories_report(shown: &[Shown]) -> String {
    let mut out = String::new();
    for s in shown {
        if !s.passed {
            out.push_str("FAIL  ");
        }
        out.push_str(&s.name);
        out.push('\n');
        for line in s.detail.lines().chain(s.screen.lines()) {
            out.push_str("  ");
            out.push_str(line);
            out.push('\n');
        }
    }
    out
}

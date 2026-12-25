//! `rivet convert` on the Luau games in `tests/convert/`.
//!
//! Each folder `x/` there is a Luau game as its repository lays it out, for
//! Rojo, and each `x.rbxlx` a game that is a place file. Beside it:
//! - `x.rivet/` is what `rivet convert` writes from it: its Rivet files, the
//!   files kept as Luau under `place/`, a place file's world there too, and
//!   `convert.txt`, what the command says. `RIVET_ACCEPT=1` writes it again; then read the diff.
//! - The Rivet must build, at every level of Rivet's. Its warnings, which
//!   name a form to rewrite it in by hand, are in `convert.txt`.
//! - `x.port`, when there is one, names a port in `ports/` that plays the
//!   same game: the converted server runs on that port's `stand-in.luau`,
//!   at every level, and must print the port's `expected.out`, which is
//!   what the original prints. A line `keep <path>` after it names a module
//!   the port's world stands in for, as it does for the original's (one
//!   that loads models from Roblox's cloud): the game is converted again
//!   with `--keep` for each, and that one plays.

use std::path::{Path, PathBuf};
use std::process::Command;

use rivet::optimize::Level;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn luau_binary() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return p.into();
    }
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    let p = home.join(version.trim()).join("build/luau");
    assert!(
        p.exists(),
        "no Luau at {}: run `eval \"$(sh tools/build-luau.sh)\"` first",
        p.display()
    );
    p
}

/// Every file under `dir`, by its path from `dir`, with its text.
fn files(dir: &Path) -> Vec<(String, String)> {
    let mut out = Vec::new();
    let mut stack = vec![dir.to_path_buf()];
    while let Some(d) = stack.pop() {
        let Ok(entries) = std::fs::read_dir(&d) else {
            continue;
        };
        for e in entries.flatten() {
            let p = e.path();
            if p.is_dir() {
                stack.push(p);
            } else {
                let rel = p
                    .strip_prefix(dir)
                    .unwrap()
                    .to_string_lossy()
                    .replace('\\', "/");
                out.push((rel, std::fs::read_to_string(&p).unwrap_or_default()));
            }
        }
    }
    out.sort();
    out
}

/// `text` with each `--#include path` line replaced by that file of `dir`.
fn expand(dir: &Path, text: &str) -> String {
    let mut out = String::new();
    for line in text.lines() {
        match line.strip_prefix("--#include ") {
            Some(path) => {
                let file = std::fs::read_to_string(dir.join(path.trim()))
                    .unwrap_or_else(|_| panic!("{}: no {path} to include", dir.display()));
                out.push_str(&file);
                if !file.ends_with('\n') {
                    out.push('\n');
                }
            }
            None => {
                out.push_str(line);
                out.push('\n');
            }
        }
    }
    out
}

#[test]
fn every_game_converts_builds_and_plays() {
    let root = repo().join("tests/convert");
    let scratch = std::env::temp_dir().join(format!("rivet-convert-test-{}", std::process::id()));
    let mut games: Vec<PathBuf> = std::fs::read_dir(&root)
        .unwrap()
        .flatten()
        .map(|e| e.path())
        .filter(|p| {
            (p.is_dir() && p.extension().is_none()) || p.extension().is_some_and(|x| x == "rbxlx")
        })
        .collect();
    games.sort();
    assert!(!games.is_empty());
    let mut failures = Vec::new();
    for game in &games {
        let name = game.file_stem().unwrap().to_string_lossy().into_owned();
        let out = match rivet::convert::convert(game, &[], &scratch.join(&name)) {
            Ok(o) => o,
            Err(e) => {
                failures.push(format!("{name}: {e}"));
                continue;
            }
        };
        let mut written: Vec<(String, String)> = out.files.clone();
        for (path, text, _) in &out.kept {
            written.push((path.clone(), text.clone()));
        }
        for (path, bytes) in &out.world {
            written.push((path.clone(), String::from_utf8_lossy(bytes).into_owned()));
        }
        written.push(("convert.txt".into(), rivet::convert::report(&out)));
        written.sort();
        let expected_dir = root.join(format!("{name}.rivet"));
        if std::env::var_os("RIVET_ACCEPT").is_some() {
            let _ = std::fs::remove_dir_all(&expected_dir);
            for (path, text) in &written {
                let p = expected_dir.join(path);
                std::fs::create_dir_all(p.parent().unwrap()).unwrap();
                std::fs::write(&p, text).unwrap();
            }
        }
        let expected = files(&expected_dir);
        if expected != written {
            let names =
                |v: &[(String, String)]| v.iter().map(|(n, _)| n.clone()).collect::<Vec<_>>();
            let differ: Vec<String> = written
                .iter()
                .filter(|w| !expected.contains(w))
                .map(|(n, _)| n.clone())
                .collect();
            failures.push(format!(
                "{name}: rivet convert writes differently from {name}.rivet/ (RIVET_ACCEPT=1 writes it): {differ:?}; written {:?}, expected {:?}",
                names(&written),
                names(&expected)
            ));
            continue;
        }
        let file = match rivet::project::load(&expected_dir) {
            Ok(f) => f,
            Err(e) => {
                failures.push(format!("{name}.rivet: {e}"));
                continue;
            }
        };
        let port_text =
            std::fs::read_to_string(root.join(format!("{name}.port"))).unwrap_or_default();
        let mut port_lines = port_text.lines().map(str::trim).filter(|l| !l.is_empty());
        let port = port_lines.next().map(|p| repo().join(p));
        let keep: Vec<String> = port_lines
            .filter_map(|l| l.strip_prefix("keep "))
            .map(|k| k.trim().to_string())
            .collect();
        // What plays: the converted game, with what the port's world
        // stands in for kept as Luau.
        let played = if keep.is_empty() {
            None
        } else {
            let out = match rivet::convert::convert(game, &keep, &scratch.join(&name)) {
                Ok(o) => o,
                Err(e) => {
                    failures.push(format!("{name} with {keep:?} kept: {e}"));
                    continue;
                }
            };
            let dir = scratch.join(format!("{name}-played"));
            for (path, text) in out
                .files
                .iter()
                .map(|(p, t)| (p, t))
                .chain(out.kept.iter().map(|(p, t, _)| (p, t)))
            {
                let p = dir.join(path);
                std::fs::create_dir_all(p.parent().unwrap()).unwrap();
                std::fs::write(&p, text).unwrap();
            }
            match rivet::project::load(&dir) {
                Ok(f) => Some(f),
                Err(e) => {
                    failures.push(format!("{name} with {keep:?} kept: {e}"));
                    continue;
                }
            }
        };
        for &level in &Level::ALL {
            let sides = match rivet::compile_sides(&file, level) {
                Ok(s) => s,
                Err(d) => {
                    failures.push(format!(
                        "{name}.rivet did not build at {}:\n{}",
                        level.name(),
                        rivet::diag::render_all(&d, &file)
                    ));
                    continue;
                }
            };
            let Some(port) = &port else { continue };
            let around = expand(
                port,
                &std::fs::read_to_string(port.join("stand-in.luau")).unwrap(),
            );
            let want = std::fs::read_to_string(port.join("expected.out")).unwrap();
            let luau = match &played {
                None => sides.server,
                Some(f) => match rivet::compile_sides(f, level) {
                    Ok(s) => s.server,
                    Err(d) => {
                        failures.push(format!(
                            "{name} with {keep:?} kept did not build at {}:\n{}",
                            level.name(),
                            rivet::diag::render_all(&d, f)
                        ));
                        continue;
                    }
                },
            };
            let rest = luau.text.split_once('\n').map_or("", |(_, rest)| rest);
            let around = if around.lines().any(|l| l == "--#program") {
                around.replace("\n--#program\n", "\nprogram()\n")
            } else {
                format!("{around}program()\n")
            };
            let text = format!("local function program()\n{rest}end\n{around}");
            std::fs::create_dir_all(&scratch).unwrap();
            let script = scratch.join(format!("{name}{}.luau", level.name()));
            std::fs::write(&script, &text).unwrap();
            let done = Command::new(luau_binary())
                .current_dir(port)
                .arg("-O2")
                .arg(&script)
                .output()
                .unwrap();
            let printed = format!(
                "{}{}",
                String::from_utf8_lossy(&done.stdout),
                String::from_utf8_lossy(&done.stderr)
            );
            let printed = luau.map.translate(&printed, &script.to_string_lossy());
            if printed != want {
                failures.push(format!(
                    "{name}.rivet at {} prints differently from {}/expected.out\n--- printed\n{printed}---",
                    level.name(),
                    port.display()
                ));
            }
        }
    }
    let _ = std::fs::remove_dir_all(&scratch);
    assert!(failures.is_empty(), "{}", failures.join("\n\n"));
}

/// A Luau game that builds Instances by hand: made, their properties set,
/// their children put in them, then put in their parent.
const TREES: &str = r#"local function spawnDummy(home: Vector3)
	local model = Instance.new("Model")
	model.Name = "Dummy"

	-- The root, welded to the head
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Position = home
	root.Anchored = true
	local weld = Instance.new("WeldConstraint", root)
	weld.Part0 = root
	root.Parent = model

	local head = Instance.new("Part", model)
	head.Name = "Head"
	Instance.new("Humanoid", model)
	model.PrimaryPart = root -- what moves it
	model.Parent = workspace
	return head
end

local function sign()
	local board = Instance.new("Part")
	board.Name = "Sign"
	board.Anchored = true
	Instance.new("SurfaceGui", board).Face = Enum.NormalId.Front
	local light = Instance.new("PointLight")
	light.Brightness = 2
	light.Parent = board
	board.Parent = workspace
end

local function tag(target: Instance)
	local value = Instance.new("StringValue")
	value.Name = "Tag"
	Instance.new("ObjectValue", value).Name = "Source"
	print("tagged")
	value.Parent = target
end

workspace.ChildAdded:Connect(function(child)
	print("in:", child.Name, #child:GetChildren())
end)
local head = spawnDummy(Vector3.new(0, 3, 0))
sign()
tag(head)
local model = workspace:FindFirstChild("Dummy") :: Model
print(model.PrimaryPart == model:FindFirstChild("HumanoidRootPart"), head.Parent == model)
for _, child in model:GetChildren() do
	print(child.Name, child.ClassName, #child:GetChildren())
end
for _, child in (workspace:FindFirstChild("Sign") :: Part):GetChildren() do
	print(child.ClassName)
end
print(#head:GetChildren())
"#;

/// What `rivet convert` writes from `TREES`: each tree one tree, its
/// children in its block, the names read after it made there; the one with
/// another line between stays as it was, and warns.
const TREES_RIVET: &str = r#"fn spawn_dummy(home: Vector3) -> Part {
    let model = Model(Name: "Dummy", Parent: workspace) {
        -- The root, welded to the head
        let root = Part(
            Name: "HumanoidRootPart",
            Position: home,
            Anchored: true,
        ) {
            WeldConstraint(Part0: root)
        }

        let head = Part(Name: "Head")
        Humanoid()
        model.PrimaryPart = root -- what moves it
    }

    head
}

fn sign() {
    Part(
        Name: "Sign",
        Anchored: true,
        Parent: workspace,
    ) {
        SurfaceGui(Face: Enum.NormalId.Front)
        PointLight(Brightness: 2)
    }
}

fn tag(target: Instance) {
    let value = StringValue(Name: "Tag")
    ObjectValue(Parent: value).Name = "Source"
    print("tagged")
    value.Parent = target
}
"#;

/// A game of one server script, converted: what `rivet convert` gives, the
/// text of its `main.rivet`, and the folder it was done in.
fn converted_script(name: &str, script: &str) -> (rivet::convert::Converted, String, PathBuf) {
    let dir = std::env::temp_dir().join(format!("rivet-convert-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("game/src")).unwrap();
    std::fs::write(
        dir.join("game/default.project.json"),
        r#"{"name": "Trees", "tree": {"$className": "DataModel", "ServerScriptService": {"$className": "ServerScriptService", "$path": "src"}}}"#,
    )
    .unwrap();
    std::fs::write(dir.join("game/src/Main.server.lua"), script).unwrap();
    let out = rivet::convert::convert(&dir.join("game"), &[], &dir.join("scratch")).unwrap();
    assert!(out.kept.is_empty(), "kept as Luau: {:?}", out.kept);
    let (_, main) = out.files.iter().find(|(n, _)| n == "main.rivet").unwrap();
    let main = main.clone();
    (out, main, dir)
}

/// Whether the Rivet in `main` prints what the script it was written from
/// does, at every level; gives what that is.
fn plays_as_the_script(dir: &Path, main: &str, script: &str) -> String {
    std::fs::create_dir_all(dir.join("rivet")).unwrap();
    std::fs::write(dir.join("rivet/main.rivet"), main).unwrap();
    let file = rivet::project::load(&dir.join("rivet")).unwrap();
    let luau = luau_binary();
    let want = rivet::standin::run_file(script, &luau).unwrap();
    for &level in &Level::ALL {
        let sides = rivet::compile_sides(&file, level)
            .unwrap_or_else(|d| panic!("{}", rivet::diag::render_all(&d, &file)));
        let printed = rivet::standin::run_file(&sides.server.text, &luau).unwrap();
        assert_eq!(printed, want, "at {}", level.name());
    }
    want
}

#[test]
fn a_tree_built_by_hand_converts_to_one_tree_and_plays_the_same() {
    let (out, main, dir) = converted_script("trees", TREES);
    assert!(
        main.starts_with(TREES_RIVET),
        "rivet convert wrote:\n{main}"
    );
    let warned: Vec<&String> = out
        .warnings
        .iter()
        .filter(|w| w.contains("built by hand"))
        .collect();
    assert_eq!(warned.len(), 1, "{:?}", out.warnings);
    assert!(warned[0].contains("`value` is built by hand"), "{warned:?}");
    let printed = plays_as_the_script(&dir, &main, TREES);
    assert!(
        printed.contains("in: Dummy 3"),
        "the original printed:\n{printed}"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

/// Loops over a pattern's matches: called both ways, with fewer names than
/// captures, a place in the text, a pattern kept in a name.
const MATCHES: &str = r#"local line = "gold=40 rope=3"

for word in string.gmatch("hold the gate", "%a+") do
	print(word)
end

for key, value in line:gmatch("(%w+)=(%w*)") do
	print(key, tonumber(value))
end

for key in string.gmatch(line, "(%w+)=(%w*)") do
	print(key)
end

for at, word in line:gmatch("()(%a+)") do
	print(at + 1, word)
end

local digits = "%d+"

local function written(text: string): number
	local total = 0
	for count in text:gmatch(digits) do
		total += #count
	end
	return total
end

print(written(line))
"#;

const MATCHES_RIVET: &str = r#"let line = "gold=40 rope=3"

for word in string.gmatch("hold the gate", "%a+") {
    print(word)
}

for (key, value) in string.gmatch(line, "(%w+)=(%w*)") {
    print("{key} {number.parse(value)!}")
}

for (key, _) in string.gmatch(line, "(%w+)=(%w*)") {
    print(key)
}

for (at, word) in string.gmatch(line, "()(%a+)") {
    print("{at + 1} {word}")
}

let digits = "%d+"

fn written(text: string) -> int {
    var total = 0

    for count in string.gmatch(text, digits) {
        total += string.len(count)
    }

    total
}

print(written(line))
"#;

#[test]
fn a_loop_over_a_patterns_matches_converts_and_plays_the_same() {
    let (_, main, dir) = converted_script("matches", MATCHES);
    assert_eq!(main, MATCHES_RIVET, "rivet convert wrote:\n{main}");
    plays_as_the_script(&dir, &main, MATCHES);
    let _ = std::fs::remove_dir_all(&dir);
}

/// A class made the long way, `setmetatable(self, Class)` on a table made
/// before it, as Maid and Promise are: the module is kept as Luau with why,
/// and the rest of the game is still written.
#[test]
fn a_module_rivet_convert_cant_write_is_kept_and_the_rest_written() {
    let dir = std::env::temp_dir().join(format!("rivet-convert-kept-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("game/src")).unwrap();
    std::fs::write(
        dir.join("game/default.project.json"),
        r#"{"name": "Kept", "tree": {"$className": "DataModel", "ServerScriptService": {"$className": "ServerScriptService", "$path": "src"}}}"#,
    )
    .unwrap();
    std::fs::write(
        dir.join("game/src/Bag.lua"),
        "local Bag = {}\nBag.__index = Bag\n\nfunction Bag.new()\n\tlocal self = {}\n\tself.count = 0\n\treturn setmetatable(self, Bag)\nend\n\nreturn Bag\n",
    )
    .unwrap();
    std::fs::write(
        dir.join("game/src/Main.server.lua"),
        "require(script.Parent.Bag)\nprint(\"hi\")\n",
    )
    .unwrap();
    let out = rivet::convert::convert(&dir.join("game"), &[], &dir.join("scratch")).unwrap();
    assert_eq!(out.kept.len(), 1, "kept as Luau: {:?}", out.kept);
    assert_eq!(out.kept[0].0, "place/ServerScriptService/Bag.luau");
    assert!(
        out.kept[0].2.contains("setmetatable"),
        "{:?}",
        out.kept[0].2
    );
    let (_, main) = out.files.iter().find(|(n, _)| n == "main.rivet").unwrap();
    assert!(
        main.starts_with("use \"@game/ServerScriptService/Bag\"\n\nprint(\"hi\")"),
        "rivet convert wrote:\n{main}"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

/// A game laid out as Traitor! is: a project file of its own name, scripts
/// that run by their `RunContext`, settings in `init.meta.json`, models in
/// `.model.json` and `.rbxm`, an empty folder, a module with children, a
/// module found by a loop, and a library that is a Rojo project of its own.
/// What Rivet can't write is kept where it sits, and the place it builds
/// holds all of it.
#[test]
fn a_rojo_game_converts_into_a_place_that_holds_it_all() {
    use rivet::place::{Dom, Instance, Value};
    let dir = std::env::temp_dir().join(format!("rivet-convert-rojo-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let game = dir.join("game");
    let files: &[(&str, &str)] = &[
        (
            "build.project.json",
            r#"{
  // Rojo reads comments here.
  "name": "Whole",
  "emitLegacyScripts": false,
  "tree": {
    "$className": "DataModel",
    "Workspace": {"$path": "Services/Workspace"},
    "ServerScriptService": {"$path": "Server"},
    "ReplicatedStorage": {
      "Shared": {"$className": "Folder", "$path": "Shared"},
      "Assets": {"$className": "Folder", "$path": "Assets"},
      "Lib": {"$path": "Lib"}
    }
  }
}"#,
        ),
        (
            "Services/Workspace/init.meta.json",
            r#"{"properties": {"Gravity": 50}}"#,
        ),
        (
            "Server/Main.server.luau",
            "require(script.Parent.Rounds)\nprint(\"started\")\n",
        ),
        (
            "Server/Rounds/init.luau",
            "for _, m in script.Modes:GetChildren() do\n\trequire(m)\nend\nlocal env = getfenv()\nreturn {}\n",
        ),
        (
            "Server/Rounds/Modes/Duel.luau",
            "print(\"duel\")\nreturn {}\n",
        ),
        ("Shared/Hello.client.luau", "print(\"client\")\n"),
        ("Assets/Maps/.gitkeep", ""),
        (
            "Assets/Crate.model.json",
            r#"{"className": "Part", "properties": {"Anchored": true}}"#,
        ),
        (
            "Lib/default.project.json",
            r#"{"name": "Lib", "tree": {"$path": "src"}}"#,
        ),
        ("Lib/rokit.toml", "[tools]\n"),
        ("Lib/src/init.luau", "return {}\n"),
    ];
    for (name, text) in files {
        let p = game.join(name);
        std::fs::create_dir_all(p.parent().unwrap()).unwrap();
        std::fs::write(p, text).unwrap();
    }
    let mut barrel = Dom::default();
    let mut part = Instance::new("Part", "Barrel");
    part.set("Anchored", Value::Bool(true));
    barrel.add(part, None);
    std::fs::write(game.join("Assets/Barrel.rbxm"), barrel.write().unwrap()).unwrap();

    let out = rivet::convert::convert(&game.join("build.project.json"), &[], &dir.join("scratch"))
        .unwrap();
    let mut kept: Vec<&str> = out.kept.iter().map(|(n, _, _)| n.as_str()).collect();
    kept.sort();
    assert_eq!(
        kept,
        [
            "place/ReplicatedStorage/Lib.luau",
            "place/ServerScriptService/Rounds/Modes/Duel.luau",
            "place/ServerScriptService/Rounds/init.luau",
        ],
        "{}",
        rivet::convert::report(&out)
    );
    let mut models: Vec<&str> = out.world.iter().map(|(n, _)| n.as_str()).collect();
    models.sort();
    assert_eq!(
        models,
        [
            "place/ReplicatedStorage/Assets/Barrel.rbxm",
            "place/ReplicatedStorage/Assets/Crate.rbxmx",
            "place/ReplicatedStorage/Assets/Maps.rbxmx",
            "place/ReplicatedStorage/Shared/Hello.rbxmx",
            "place/Workspace.rbxmx",
        ],
        "{}",
        rivet::convert::report(&out)
    );
    let (_, main) = out.files.iter().find(|(n, _)| n == "main.rivet").unwrap();
    assert!(
        main.starts_with("use \"@game/ServerScriptService/Rounds\"\n\nprint(\"started\")"),
        "rivet convert wrote:\n{main}"
    );

    let to = dir.join("rivet");
    for (name, text) in &out.files {
        std::fs::create_dir_all(to.join(name).parent().unwrap()).unwrap();
        std::fs::write(to.join(name), text).unwrap();
    }
    for (name, text, _) in &out.kept {
        std::fs::create_dir_all(to.join(name).parent().unwrap()).unwrap();
        std::fs::write(to.join(name), text).unwrap();
    }
    for (name, bytes) in &out.world {
        std::fs::create_dir_all(to.join(name).parent().unwrap()).unwrap();
        std::fs::write(to.join(name), bytes).unwrap();
    }
    let built = rivet::project::place(&to, Level::O1, None, false).unwrap();
    let place = Dom::read(&std::fs::read(&built.place).unwrap()).unwrap();
    let ws = place.child_of_class(None, "Workspace").unwrap();
    assert_eq!(
        place.instances[ws].get("Gravity"),
        Some(&Value::Float32(50.))
    );
    let rs = place.child_of_class(None, "ReplicatedStorage").unwrap();
    let assets = place.child(Some(rs), "Assets").unwrap();
    for (name, class) in [("Maps", "Folder"), ("Crate", "Part"), ("Barrel", "Part")] {
        let c = place
            .child(Some(assets), name)
            .unwrap_or_else(|| panic!("no {name}"));
        assert_eq!(place.instances[c].class, class);
    }
    let shared = place.child(Some(rs), "Shared").unwrap();
    let hello = place.child(Some(shared), "Hello").unwrap();
    assert_eq!(place.instances[hello].class, "Script");
    assert_eq!(
        place.instances[hello].get("RunContext"),
        Some(&Value::Enum(2))
    );
    let sss = place.child_of_class(None, "ServerScriptService").unwrap();
    let rounds = place.child(Some(sss), "Rounds").unwrap();
    assert_eq!(place.instances[rounds].class, "ModuleScript");
    let modes = place.child(Some(rounds), "Modes").unwrap();
    assert!(place.child(Some(modes), "Duel").is_some());
    assert!(place.child(Some(rs), "Lib").is_some());
    let _ = std::fs::remove_dir_all(&dir);
}

/// Traitor!'s shape that overflowed the stack: a type alias read through a
/// call that gives it. The alias is `any` there, and the game converts.
#[test]
fn a_type_alias_that_reads_itself_converts() {
    let dir = std::env::temp_dir().join(format!("rivet-convert-alias-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("game/src")).unwrap();
    std::fs::write(
        dir.join("game/default.project.json"),
        r#"{"name": "Alias", "tree": {"$className": "DataModel", "ReplicatedStorage": {"$className": "ReplicatedStorage", "$path": "src"}}}"#,
    )
    .unwrap();
    std::fs::write(
        dir.join("game/src/Point.luau"),
        "local Point = {}\ntype Point = typeof(Point.new(0))\nfunction Point.new(x: number): Point\n\treturn { x = x }\nend\nfunction Point.copy(p: Point): Point\n\treturn Point.new(p.x)\nend\nreturn Point\n",
    )
    .unwrap();
    rivet::convert::convert(&dir.join("game"), &[], &dir.join("scratch")).unwrap();
    let _ = std::fs::remove_dir_all(&dir);
}

//! Tests that reach Roblox, run off Roblox on a stand-in server written in
//! Luau (`standin/server.luau`): each test's task, the same Luau a Luau
//! execution task runs on a real server, with the stand-in's `game`,
//! `Instance`, `task` and data types in place of Roblox's. Whatever the
//! stand-in can't give as Roblox would is a gap: the test is set aside for
//! `--roblox`, never given another answer.

use std::collections::{BTreeMap, BTreeSet, HashMap, HashSet};
use std::path::Path;
use std::process::Command;
use std::sync::OnceLock;
use std::time::Duration;

use crate::roblox::{ApiType, Member, api};
use crate::tests::{Outcome, stand_in_requires};

/// What of the stand-in is in Rust lies in the Luau program that runs it.
#[path = "../stand/src/made_of.rs"]
mod made_of;

/// The stand-in server.
pub const SERVER: &str = include_str!("standin/server.luau");

/// More of what a game calls: tweens, parts in a box, groups, stores.
const CALLS: &str = include_str!("standin/calls.luau");
const HANDS: &str = include_str!("standin/hands.luau");
const PEOPLE: &str = include_str!("standin/people.luau");
const REACH: &str = include_str!("standin/reach.luau");
const NEAR: &str = include_str!("standin/near.luau");
const ENV: &str = include_str!("standin/env.luau");
const GRID: &str = include_str!("standin/grid.luau");
const BODY: &str = include_str!("standin/body.luau");
/// What a property is at the start, takes and keeps.
const VALUES: &str = include_str!("standin/values.luau");
const WORKED: &str = include_str!("standin/worked.luau");
const OTHERS: &str = include_str!("../roblox/others.txt");
const SERVICES: &str = include_str!("../roblox/services.txt");
const JSON: &str = include_str!("standin/json.luau");
const TYPES: &str = include_str!("standin/types.luau");
const GROUND: &str = include_str!("standin/ground.luau");
const RULES: &str = include_str!("standin/rules.luau");
const TOGETHER: &str = include_str!("standin/together.luau");
/// What of a thing grows with its model: `Beam: Width0 1 Width1 1`.
const SCALES: &str = include_str!("../roblox/scales.txt");
const LIMITS: &str = include_str!("standin/limits.luau");

/// Each player's side of a test, and the network to it.
pub const PLAYERS: &str = include_str!("standin/players.luau");

/// Lays a player's screen out as Roblox does, with the width of each letter
/// of Roblox's fonts, and says what is wrong with it on a device.
const SCREEN: &str = include_str!("standin/screen.luau");
const LETTERS: &str = include_str!("standin/letters.luau");
const MARKS: &str = include_str!("standin/marks.luau");
const SHOWN: &str = include_str!("standin/shown.luau");

/// The network between the server and each player's side in a test
/// (`rivet test --ping 150 --loss 2 --pause 300`). The default is a perfect one.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Network {
    /// There and back, in milliseconds.
    pub ping: f64,
    /// Of every hundred sends, how many are lost.
    pub loss: f64,
    /// For how long nothing arrives, about every ten seconds, in milliseconds.
    pub pause: f64,
}

/// What runs on each player's side of a test: the client's module, when the
/// game has one, over a network. With no `Sides`, only the server runs.
#[derive(Default)]
pub struct Sides<'a> {
    pub client: Option<&'a crate::luau::Luau>,
    pub network: Network,
    /// Count each line of the client's module that runs.
    pub coverage: bool,
    /// How long a test may run, by the wall's clock, before it is given up as
    /// `UNFINISHED`, which is no failure.
    pub patience: Option<Duration>,
    /// Which tests run, by their place, when machines share a game's tests.
    /// The others' outcome is `ELSEWHERE`.
    pub runs: Option<&'a (dyn Fn(usize) -> bool + Sync)>,
}

/// The detail of a test that ran out of `Sides::patience`.
pub const UNFINISHED: &str = "not finished";

/// The detail of a test that `Sides::runs` leaves to another machine.
pub const ELSEWHERE: &str = "runs elsewhere";

/// The most players of one test whose side runs; the report says how many
/// more played without. Each side is a whole client, and a test that fills a
/// server with 200 players would run 200 of them on one thread.
const MOST_SIDES: usize = 8;

/// What only a player's side uses of Roblox's API, whatever the game says.
const ON_A_SIDE: &str = "\"Camera\" \"PlayerScripts\" \"UserInputService\" \"VRService\" \"GuiService\" \
    \"RemoteEvent\" \"UnreliableRemoteEvent\" \"InputContext\" \"InputAction\" \
    Enum.CameraMode Enum.CameraType Enum.DisplaySize Enum.InputActionType Enum.MouseBehavior Enum.PreferredInput \
    Enum.ProximityPromptExclusivity ";

/// What a story uses besides, to lay its screen out and look at it
/// (`standin/screen.luau`, `standin/shown.luau`).
const ON_A_SCREEN: &str = "\"ScreenGui\" \"UIListLayout\" \"UIGridLayout\" \"UITableLayout\" \"UIPageLayout\" \"UIPadding\" \"UIScale\" \
    \"UISizeConstraint\" \"UITextSizeConstraint\" \"UIAspectRatioConstraint\" \"UIFlexItem\" \"UIStroke\" \"UIGradient\" \"UICorner\" \
    \"TextLabel\" \"TextButton\" \"TextBox\" \"ImageLabel\" \"ImageButton\" \"ScrollingFrame\" \"CanvasGroup\" \"InputActionLabel\" \
    Enum.ApplyStrokeMode Enum.AspectType Enum.AutomaticSize Enum.DominantAxis Enum.FillDirection Enum.Font Enum.FontStyle Enum.FontWeight \
    Enum.HorizontalAlignment Enum.ItemLineAlignment Enum.PreferredTextSize Enum.ScaleType Enum.ScreenInsets \
    Enum.ScrollBarInset Enum.ScrollingDirection Enum.SizeConstraint Enum.SortOrder Enum.StartCorner Enum.TextTruncate \
    Enum.UIFlexAlignment Enum.UIFlexMode Enum.VerticalAlignment Enum.ZIndexBehavior ";

/// Luau's own libraries and tables a player's side has its own of, besides
/// `GLOBALS`.
const SIDE_GLOBALS: &[&str] = &["math"];

/// The names the task's first line takes from the stand-in, in place of
/// Roblox's globals.
const GLOBALS: &[&str] = &[
    "game",
    "Instance",
    "workspace",
    "task",
    "os",
    "typeof",
    "type",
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
    "User",
    "DateTime",
    "InstanceHandle",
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
    "getfenv",
    "setfenv",
    "settings",
    "UserSettings",
    "stats",
    "wait",
    "delay",
    "spawn",
    "elapsedTime",
    "version",
    "PathWaypoint",
    "DockWidgetPluginGuiInfo",
    "SecurityCapabilities",
    "PluginDrag",
    "CellId",
    "AdReward",
    "printidentity",
    "PluginManager",
    "ypcall",
    "ElapsedTime",
    "Stats",
    "Version",
    "Wait",
    "Delay",
    "Spawn",
    "Game",
    "Workspace",
    "utf8",
    "_G",
    "shared",
];

/// Luau's own functions that Roblox's scripts have otherwise, or whose errors
/// the stand-in looks at first. A file takes only those it names, since Luau
/// gives it 200 locals.
const LUAUS: &[&str] = &[
    "pcall",
    "xpcall",
    "getmetatable",
    "collectgarbage",
    "loadstring",
    "coroutine",
];

/// What a file takes from the stand-in in place of its globals.
fn globals_for(text: &str) -> impl Iterator<Item = &'static str> {
    let named = LUAUS.iter().copied().filter(|g| text.contains(g));
    GLOBALS.iter().copied().chain(named)
}

/// Classes the stand-in or the test players make whatever the program says.
const ALWAYS: &[&str] = &[
    "DataModel",
    "Workspace",
    "Camera",
    "Terrain",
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
    "MessagingService",
    "ScriptContext",
    "Folder",
    "Model",
    "Part",
    "Humanoid",
    "Animator",
    "LocalScript",
    "Backpack",
    "StarterGear",
    "Player",
    "PlayerGui",
];

/// Enums the stand-in's own defaults use, and its test players
/// (`PlayerPresence`, `Loading` until they can play).
const ENUMS: &[&str] = &[
    "Axis",
    "ContentSourceType",
    "CreateContentResult",
    "CreatorType",
    "MeshAttribute",
    "EasingDirection",
    "EasingStyle",
    "MessageType",
    "Material",
    "NormalId",
    "PartType",
    "PlaybackState",
    "MembershipType",
    "PlayerPresence",
    "RaycastFilterType",
    "SurfaceType",
    "TextXAlignment",
    "TextYAlignment",
];

/// The task file, one for all tests: its first line brings in the stand-in
/// and starts the task in it, so every line after keeps its number.
/// `rivet_require` finds the game's packages: the stand-in's `require` is a
/// gap, for a script's require of a ModuleScript.
pub fn task_file(module: &crate::luau::Luau, sides: Option<&Sides>) -> String {
    task_file_with(module, sides, "")
}

/// The file that Luau is given for the `i`th test: it says which, and runs
/// the task. So the game's text is one for every test, and what Luau made of
/// it for the first is taken by the others (`$RIVET_COMPILED`,
/// stand/luau.patch).
fn picks(i: usize) -> String {
    format!(
        "require(\"./server\").pick = {} require(\"./task\")\n",
        i + 1
    )
}

/// `task_file`, with Luau of its own on the first line, right after the
/// stand-in: what plays a game at random (`crate::random`).
pub fn task_file_with(module: &crate::luau::Luau, sides: Option<&Sides>, head: &str) -> String {
    let text = starting(&crate::tests::task_script(module, false));
    let names: Vec<&str> = globals_for(&text).collect();
    let values: Vec<String> = names.iter().map(|g| format!("rivet_s.{g}")).collect();
    // A random play says for itself how far its players are, and how many of
    // them have a side.
    let (to, lost, most) = match head {
        "" => ("", "", MOST_SIDES.to_string()),
        _ => (
            " + rivet_random.ping / 1000",
            " + rivet_random.loss / 100",
            "rivet_random.sides".to_string(),
        ),
    };
    let with = match sides {
        None => String::new(),
        Some(s) => format!(
            "local rivet_sides = require(\"./players\")(rivet_s, {{ ping = {}{to}, loss = {}{lost}, pause = {}, most = {most}, verbose = {}, client = {}, packages = {} }}) ",
            s.network.ping / 1000.0,
            s.network.loss / 100.0,
            s.network.pause / 1000.0,
            crate::tests::WEIGH.load(std::sync::atomic::Ordering::Relaxed),
            if s.client.is_some() {
                "require(\"./client\")"
            } else {
                "nil"
            },
            if module.beside.is_empty() {
                "nil"
            } else {
                "rivet_packages"
            },
        ),
    };
    let packages = if module.beside.is_empty() {
        ""
    } else {
        FIND_PACKAGES
    };
    let kept = if module.kept.is_empty() {
        ""
    } else {
        "local rivet_kept = require(\"./kept\") "
    };
    // Each test's chance starts from the same number, and the test in the
    // same frame of the game, so a run is the same each time. On Roblox both
    // are others each time, as `$RIVET_LUCK` makes them here.
    let luck = match std::env::var("RIVET_LUCK").map(|l| l.trim().parse::<u32>()) {
        Ok(Ok(n)) => format!("rivet_s.luck, rivet_s.late = {n}, {} ", n % 60 * 37 % 60),
        _ => String::new(),
    };
    let luck = luck + &played_on(&std::env::var("RIVET_PLAYER").unwrap_or_default());
    let authority = if module.authority {
        "rivet_s.authority = true "
    } else {
        ""
    };
    format!(
        "local rivet_require = require local rivet_s = require(\"./server\") {packages}{kept}{authority}{luck}{head}{with}local {} = {} return rivet_s.run(function() {text}end)\n",
        names.join(", "),
        values.join(", "),
    )
}

/// The task saying when the game's top lines start and when they have ended,
/// so the stand-in can say which never end.
fn starting(task: &str) -> String {
    task.replacen(
        "local rivet_ok, rivet_tests = ",
        "rivet_s.starting = true local rivet_ok, rivet_tests = ",
        1,
    )
    .replacen(
        "\nif not rivet_ok then",
        "\nrivet_s.starting = false rivet_s.begin() if not rivet_ok then",
        1,
    )
}

/// The client's module as each player's side runs it: a function of what it
/// sees in place of Roblox's globals, so each side has its own of every
/// variable. The module starts on the first line, and keeps its lines.
fn client_file(client: &crate::luau::Luau) -> String {
    let all: Vec<&str> = globals_for(&client.text)
        .chain(SIDE_GLOBALS.iter().copied())
        .collect();
    let values: Vec<String> = all.iter().map(|g| format!("rivet_s.{g}")).collect();
    format!(
        "return function(rivet_s) local rivet_require = rivet_s.rivet_require local {} = {} return (function() {}\nend)() end\n",
        all.join(", "),
        values.join(", "),
        stand_in_requires(&client.text),
    )
}

/// The game's Luau packages for the stand-in: each file a function of its
/// `require` and of what it sees in place of Roblox's globals, and
/// `side_packages.luau`, which gives the server, a story and each player's side
/// its own copy of each module it asks for, since Luau's own `require` gives
/// everyone one.
fn side_packages(beside: &[(String, String)]) -> Vec<(String, String)> {
    let mut out = Vec::new();
    let mut list = String::new();
    for (rel, text) in beside {
        let Some(path) = crate::packages::needs::module_path(rel) else {
            continue;
        };
        // What the tests off Roblox put before a package's first line.
        let text = text
            .strip_prefix(crate::packages::STAND_INS)
            .unwrap_or(text);
        // A type can be exported only from a file, and here it is none's.
        let text: String = text
            .split_inclusive('\n')
            .map(|l| match l.strip_prefix("export type ") {
                Some(rest) => format!("type {rest}"),
                None => l.to_string(),
            })
            .collect();
        out.push((
            format!("side/{rel}"),
            format!(
                "return function(require, rivet_g, script) {}{text}\nend\n",
                globals_of(&text)
            ),
        ));
        list.push_str(&format!("\t[\"{path}\"] = \"./side/{path}\",\n"));
    }
    out.push((
        // Not `packages.luau`: on Windows and macOS that is the folder
        // `Packages` too, and Luau's `require` can't tell which is meant.
        "side_packages.luau".into(),
        format!("local files = {{\n{list}}}\n{SIDE_REQUIRE}"),
    ));
    out
}

/// Whether a package that names this global needs Roblox, or the stand-in: the
/// tests off Roblox have no such thing (`packages::STAND_INS`, and Luau's own).
pub fn only_robloxs(name: &str) -> bool {
    const THERE: &[&str] = &[
        "task", "os", "typeof", "type", "print", "warn", "debug", "Vector3", "Random", "require",
        "utf8", "_G",
    ];
    name == "script" || (GLOBALS.contains(&name) && !THERE.contains(&name))
}

/// The line that takes, from `rivet_g`, each of Roblox's globals that a
/// package's file names: only those, since Luau gives a file 200 locals.
fn globals_of(text: &str) -> String {
    let words: BTreeSet<&str> = text
        .split(|c: char| !c.is_ascii_alphanumeric() && c != '_')
        .collect();
    let mut names = Vec::new();
    let mut values = Vec::new();
    for g in GLOBALS.iter().chain(LUAUS) {
        if *g != "require" && words.contains(g) {
            names.push(*g);
            values.push(format!("rivet_g.{g}"));
        }
    }
    for g in SIDE_GLOBALS {
        if words.contains(g) {
            names.push(*g);
            // The server has Luau's own.
            values.push(format!("rivet_g.{g} or {g}"));
        }
    }
    if names.is_empty() {
        return String::new();
    }
    format!("local {} = {}; ", names.join(", "), values.join(", "))
}

/// What the task's first line needs to find the game's packages, once
/// `rivet_s` is there: `rivet_packages`, which gives whoever asks a `require`.
const FIND_PACKAGES: &str =
    "local rivet_packages = require(\"./side_packages\") rivet_require = rivet_packages(rivet_s) ";

/// How a package's module is found, by the path Luau's `require` takes:
/// from the module that asks, `./` beside it, `../` above, `@self/` in it, or
/// by its place from the module's own `script`, as `script.Parent.Signal`.
const SIDE_REQUIRE: &str = r#"local rivet_require = require
-- Each file, and each folder on the way to one.
local places = {}
for path in files do
	local at: string? = path
	while at do
		places[at] = true
		at = string.match(at, "^(.*)/[^/]*$")
	end
end
return function(globals)
	local made = {}
	local load
	-- A script or a folder of the packages', as far as a package looks for its
	-- own parts with it.
	local nodes, path_of = {}, {}
	local function node(path: string)
		if nodes[path] or not places[path] then
			return nodes[path]
		end
		local parts = string.split(path, "/")
		local name = table.remove(parts)
		local class = if files[path] then "ModuleScript" else "Folder"
		local own = { Name = name, ClassName = class }
		function own.FindFirstChild(_, child: string)
			return node(`{path}/{child}`)
		end
		function own.WaitForChild(_, child: string)
			return node(`{path}/{child}`) or error(`Infinite yield possible on '{path}:WaitForChild("{child}")'`, 2)
		end
		function own.IsA(_, of: string)
			return of == class or of == "Instance" or class == "ModuleScript" and of == "LuaSourceContainer"
		end
		function own.GetChildren()
			local out = {}
			for at in places do
				if string.match(at, "^(.*)/[^/]*$") == path then
					table.insert(out, at)
				end
			end
			table.sort(out)
			for i, at in out do
				out[i] = node(at)
			end
			return out
		end
		local it = setmetatable({}, {
			__index = function(_, key: string)
				if key == "Parent" then
					return node(table.concat(parts, "/"))
				end
				return own[key] or node(`{path}/{key}`) or error(`{key} is not a valid member of {class} "{path}"`, 2)
			end,
			__tostring = function()
				return name
			end,
		})
		nodes[path], path_of[it] = it, path
		return it
	end
	local function from(at: string)
		return function(name: any)
			if path_of[name] then
				return load(path_of[name])
			end
			local parts = string.split(at, "/")
			if string.sub(name, 1, 6) == "@self/" then
				name = string.sub(name, 7)
			else
				table.remove(parts)
			end
			for _, part in string.split(name, "/") do
				if part == ".." then
					table.remove(parts)
				elseif part ~= "." and part ~= "" then
					table.insert(parts, part)
				end
			end
			return load(table.concat(parts, "/"))
		end
	end
	function load(path: string)
		local m = made[path]
		if m == nil then
			local file = files[path]
			if file == nil then
				error(`no package module {path}`, 0)
			end
			m = { rivet_require(file)(from(path), globals, node(path)) }
			made[path] = m
		end
		return m[1]
	end
	return from("task")
end
"#;

/// Before a line of `begins.txt` that holds only with Server Authority.
const AUTHORITY: &str = "authority ";

/// What each property is before a game sets it, how far it goes and what
/// changes with it, as Roblox's own server said (`tools/roblox-values.py`):
/// the lines of each class, ` Size = 4 1.2 2 | 0.001..2048 > Mass`.
fn values() -> &'static HashMap<&'static str, String> {
    static VALUES: OnceLock<HashMap<&'static str, String>> = OnceLock::new();
    VALUES.get_or_init(|| {
        let mut out: HashMap<&'static str, String> = HashMap::new();
        // What the services of a new game are like is a file of its own: the place's file says it.
        let mut begins: BTreeMap<&str, &str> = include_str!("../roblox/begins.txt")
            .lines()
            .filter(|l| !l.starts_with("--") && !l.starts_with(AUTHORITY))
            .filter_map(|l| l.split_once(" = "))
            .collect();
        let mut add = |class, line: String| {
            let lines = out.entry(class).or_default();
            lines.push('\n');
            lines.push_str(&line);
        };
        for line in include_str!("../roblox/values.txt").lines() {
            if let Some((class, rest)) = line.split_once('.')
                && !line.starts_with("--")
            {
                let (key, limits) = rest.split_once(' ').unwrap_or((rest, ""));
                add(
                    class,
                    match begins.remove(&line[..class.len() + 1 + key.len()]) {
                        Some(value) => format!("{key} = {value} {limits}"),
                        None => rest.to_string(),
                    },
                );
            }
        }
        for (name, value) in begins {
            let (class, key) = name.split_once('.').expect("a class and its property");
            add(class, format!("{key} = {value}"));
        }
        out
    })
}

/// What Roblox's class has that a game may not use and the module names: an
/// old property such as `Velocity`, or one for plugins. The stand-in server has none of them, but
/// says so, and not that Roblox hasn't.
fn others(class: &str, words: &BTreeSet<&str>) -> String {
    let line = OTHERS
        .lines()
        .find_map(|l| l.strip_prefix(class)?.strip_prefix(": "));
    let named: Vec<&str> = line
        .into_iter()
        .flat_map(|l| l.split(' '))
        .filter(|n| {
            // `velocity` is `Velocity`, unless there is an old one of that very name.
            let small = n[..1].to_lowercase() + &n[1..];
            words.contains(n) || words.contains(small.as_str())
        })
        .collect();
    named.join(" ")
}

/// What `game:GetService` gives for the names that a module has: `services`, where it isn't that service
/// (`services.txt`), and `words`, which are no service's and which Roblox knows, so that they stop nothing.
fn services(words: &BTreeSet<&str>) -> String {
    let mut out = String::from("\tservices = {");
    let mut known: BTreeSet<&str> = BTreeSet::new();
    let said = SERVICES.lines().filter(|l| !l.starts_with("--"));
    for (how, names) in said.filter_map(|l| l.split_once(": ")) {
        for name in names.split(' ').filter(|n| words.contains(n)) {
            if how == "words" {
                known.insert(name);
            } else {
                out.push_str(&format!(" {name} = \"{how}\","));
            }
        }
    }
    static API: OnceLock<HashSet<&'static str>> = OnceLock::new();
    let names = API.get_or_init(|| {
        let api = api();
        let classes = api.classes.iter().flat_map(|c| {
            let members = c.members.keys().map(String::as_str);
            members.chain([c.name.as_str()])
        });
        let enums = api.enums.iter().flat_map(|e| {
            let items = e.items.iter().map(|(item, _)| item.as_str());
            items.chain([e.name.as_str()])
        });
        let others = OTHERS
            .lines()
            .filter(|l| !l.starts_with("--"))
            .flat_map(|l| l.split([' ', ':', '=', '.']));
        classes.chain(enums).chain(others).collect()
    });
    known.extend(words.iter().filter(|w| names.contains(*w)));
    // What `tostring` says of a signal and of a connection, which no file writes out.
    known.extend(["Connection", "EventInstance"]);
    let known: Vec<&str> = known.into_iter().collect();
    out.push_str(&format!(" }},\n\twords = \" {} \",\n", known.join(" ")));
    out.push_str("\tauthority = {");
    let begins = include_str!("../roblox/begins.txt").lines();
    for line in begins.filter_map(|l| l.strip_prefix(AUTHORITY)) {
        let (name, value) = line.split_once(" = ").expect("a property and its value");
        out.push_str(&format!(" [{name:?}] = {value:?},"));
    }
    out.push_str(" },\n");
    out
}

/// `:Vector3,Object?`, the kinds of value that a method takes, in the words of
/// Roblox's messages (`tools/roblox-api.py`); nothing when it takes none.
fn takes(class: &str, method: &str) -> &'static str {
    static TAKES: OnceLock<HashMap<&'static str, &'static str>> = OnceLock::new();
    let all = TAKES.get_or_init(|| {
        include_str!("../roblox/takes.txt")
            .lines()
            .filter(|l| !l.starts_with("--"))
            .filter_map(|l| l.split_once(' '))
            .collect()
    });
    all.get(format!("{class}.{method}").as_str())
        .copied()
        .unwrap_or("")
}

/// The classes and enums of Roblox's API that the module could use, as
/// `data.luau`: each class with its superclass, its own members and what is
/// known of its properties (`values`), and each enum with its items.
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
    // A few names have a `_` in them. Most of a large game's million words are the same few thousand, so they are sorted
    // only once they are told apart.
    let mut words: crate::fast::HashSet<&str> = Default::default();
    for word in module.split(|c: char| !c.is_ascii_alphanumeric() && c != '_') {
        if words.insert(word) && word.contains('_') {
            words.extend(word.split('_'));
        }
    }
    let words: BTreeSet<&str> = words.into_iter().collect();
    // A service, whichever way it is named: `game.Chat`, or one name in a list. And all of them for whoever looks through
    // `game`.
    for word in &words {
        let class = api.class_index.get(*word).map(|&c| &api.classes[c]);
        if class.is_some_and(|c| c.service) {
            add(word, &mut wanted);
        }
    }
    let whole = ["game:GetChildren", "game:GetDescendants"]
        .iter()
        .any(|t| module.contains(t));
    if whole {
        for class in api.classes.iter().filter(|c| c.service) {
            add(&class.name, &mut wanted);
        }
    }
    // What a call makes that no script names: an Animator's `LoadAnimation`
    // an `AnimationTrack`, TweenService's `Create` a `Tween`, and AssetService
    // a mesh and the part that wears it.
    for (of, made) in [
        ("Animator", "AnimationTrack"),
        ("TweenService", "Tween"),
        ("AssetService", "EditableMesh"),
        ("AssetService", "MeshPart"),
        ("DataStoreService", "DataStore"),
        ("DataStoreService", "OrderedDataStore"),
        ("DataStoreService", "DataStoreKeyInfo"),
        ("DataStoreService", "DataStorePages"),
        ("GuiService", "ScreenshotHud"),
        ("Stats", "StatsItem"),
        ("TextChatService", "ChatWindowConfiguration"),
        ("TextChatService", "ChatInputBarConfiguration"),
        ("TextChatService", "BubbleChatConfiguration"),
        ("TextChatService", "ChannelTabsConfiguration"),
        ("TextChannel", "TextChatMessage"),
        ("Tool", "Weld"),
        ("BasePart", "TouchTransmitter"),
        ("Accoutrement", "Weld"),
        ("Accoutrement", "Vector3Value"),
    ] {
        if api.class_index.get(of).is_some_and(|c| wanted.contains(c)) {
            add(made, &mut wanted);
        }
    }
    let mut out = String::from(
        "-- Roblox's API for the stand-in, written by Rivet.\nreturn {\n\tclasses = {\n",
    );
    if whole {
        // A script may see it, and only a plugin may use it, so `api()` leaves it out.
        out.push_str(
            "\t\tPlaceSettings = { \"Instance\", \" \", \"\", \"\", \"\", false, true, \"\", \"\" },\n",
        );
    }
    let mut asked: BTreeSet<&str> = ENUMS.iter().copied().collect();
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
                Member::Prop { ty, readonly } => {
                    let fixed = if *readonly { "!" } else { "" };
                    props.push(format!("{name}:{}{}{fixed}", kind(ty), type_name(ty)));
                    let ty = if let ApiType::Optional(t) = ty { t } else { ty };
                    if let ApiType::Enum(e) = ty {
                        asked.insert(e);
                    }
                }
                Member::Event(_) => events.push(name.clone()),
                Member::Method(_) => methods.push(format!("{name}:{}", takes(&class.name, name))),
                Member::Callback(_) => callbacks.push(name.clone()),
            }
        }
        let superclass = class
            .superclass
            .map_or(String::new(), |s| api.classes[s].name.clone());
        out.push_str(&format!(
            "\t\t{} = {{ \"{superclass}\", \" {}\", \"{}\", \"{}\", \"{}\", {}, {}, [=[\n{}\n]=], \"{}\" }},\n",
            class.name,
            props.join(" "),
            events.join(" "),
            methods.join(" "),
            callbacks.join(" "),
            class.creatable,
            class.service,
            values().get(class.name.as_str()).map_or("", String::as_str),
            others(&class.name, &words),
        ));
    }
    out.push_str("\t},\n\tscales = {\n");
    for line in SCALES.lines().filter(|l| !l.starts_with("--")) {
        if let Some((class, grows)) = line.split_once(": ")
            && api
                .class_index
                .get(class)
                .is_some_and(|c| wanted.contains(c))
        {
            out.push_str(&format!("\t\t{class} = \"{grows}\",\n"));
        }
    }
    // What a script could make too, or ask `game` for, had it named it.
    let others: Vec<&str> = (0..api.classes.len())
        .filter(|c| (api.classes[*c].creatable || api.classes[*c].service) && !wanted.contains(c))
        .map(|c| api.classes[c].name.as_str())
        .collect();
    out.push_str(&format!(
        "\t}},\n\tothers = \" {} \",\n\ttypes = {{\n",
        others.join(" ")
    ));
    // What a script may ask of each kind of value.
    for t in &api.datatypes {
        let all: BTreeSet<&String> = t.fields.keys().chain(t.methods.keys()).collect();
        let all: Vec<&str> = all.iter().map(|m| m.as_str()).collect();
        out.push_str(&format!("\t\t{} = \" {} \",\n", t.name, all.join(" ")));
    }
    out.push_str("\t},\n\tenums = {\n");
    let mut enums = asked;
    for part in module.split("Enum.").skip(1) {
        let name: String = part
            .chars()
            .take_while(|c| c.is_ascii_alphanumeric())
            .collect();
        if let Some(&e) = api.enum_index.get(&name) {
            enums.insert(&api.enums[e].name);
        }
    }
    // A script may name a Humanoid's state by its text.
    if api
        .class_index
        .get("Humanoid")
        .is_some_and(|c| wanted.contains(c))
    {
        enums.insert("HumanoidStateType");
    }
    // The second way of moving many parts at once may be named by its number.
    if module.contains("BulkMoveTo") {
        enums.insert("BulkMoveMode");
    }
    // A prompt says its keys and its look in enums the code may not name.
    if api
        .class_index
        .get("ProximityPrompt")
        .is_some_and(|c| wanted.contains(c))
    {
        enums.extend([
            "KeyCode",
            "ProximityPromptExclusivity",
            "ProximityPromptStyle",
        ]);
    }
    // A font is a family, a weight and a style, whichever way it is made.
    if enums.contains("Font") || module.contains("Font.") || module.contains("face=") {
        enums.extend(["Font", "FontWeight", "FontStyle"]);
    }
    for name in enums {
        let Some(&e) = api.enum_index.get(name) else {
            continue;
        };
        let mut items: Vec<String> = api.enums[e]
            .items
            .iter()
            .map(|(item, value)| format!("{item}={value}"))
            .collect();
        // Its old items, which Roblox still has.
        let old = format!("Enum.{name}: ");
        items.extend(
            OTHERS
                .lines()
                .find_map(|l| l.strip_prefix(&old))
                .map(String::from),
        );
        out.push_str(&format!("\t\t{name} = \"{}\",\n", items.join(" ")));
    }
    out.push_str("\t},\n");
    out.push_str(&format!("\tglobals = \" {} \",\n", GLOBALS.join(" ")));
    out.push_str(&services(&words));
    // Whoever asks for the parts in a place gets them in an order that only a world watched from the start knows.
    if module.contains("GetPartBounds") {
        out.push_str("\tfinds = true,\n");
    }
    out.push_str("}\n");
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
        _ => 'x',
    }
}

/// One of the server's own files: the one built in, or that of the folder
/// `RIVET_STANDIN` names, so a change to the server is tried without building
/// Rivet again.
pub fn own(name: &str, built_in: &str) -> String {
    std::env::var_os("RIVET_STANDIN")
        .and_then(|dir| std::fs::read_to_string(Path::new(&dir).join(name)).ok())
        .unwrap_or_else(|| built_in.to_string())
}

/// A property's type as Roblox's errors and `typeof` name it, near enough for
/// `values.luau`, which knows the few that differ.
fn type_name(ty: &ApiType) -> String {
    match ty {
        ApiType::Number => "number".to_string(),
        ApiType::Int => "int".to_string(),
        ApiType::Bool => "bool".to_string(),
        ApiType::String => "string".to_string(),
        ApiType::Named(n) => n.clone(),
        ApiType::Enum(n) => format!("Enum.{n}"),
        ApiType::Optional(inner) => type_name(inner),
        _ => "any".to_string(),
    }
}

/// Writes the server's own files in `dir`.
fn write_server(dir: &Path) -> std::io::Result<()> {
    for (name, text) in [
        ("server.luau", SERVER),
        ("near.luau", NEAR),
        ("env.luau", ENV),
        ("grid.luau", GRID),
        ("body.luau", BODY),
        ("values.luau", VALUES),
        ("worked.luau", WORKED),
        ("json.luau", JSON),
        ("types.luau", TYPES),
        ("limits.luau", LIMITS),
        ("calls.luau", CALLS),
        ("hands.luau", HANDS),
        ("people.luau", PEOPLE),
        ("ground.luau", GROUND),
        ("rules.luau", RULES),
        ("together.luau", TOGETHER),
    ] {
        std::fs::write(dir.join(name), own(name, text))?;
    }
    let made_of = format!("return \"{:x}\"\n", made_of::MADE_OF);
    std::fs::write(dir.join("made_of.luau"), made_of)
}

/// Runs a Luau file on the stand-in as a Luau execution task runs on a real
/// server, and gives what it printed.
pub fn run_file(text: &str, luau: &Path) -> Result<String, String> {
    run_file_using(text, "", "", &[], luau)
}

/// `run_file` for a file of questions: what this server can't do is an error
/// that a `pcall` catches, "the stand-in server …", and the file goes on.
pub fn ask_file(text: &str, luau: &Path) -> Result<String, String> {
    // `--!gaps aloud` in it: each thing that this server doesn't know is printed where it is asked for, though the file
    // catches it without a word (`tests/standin/outside.py`).
    let how = if text.contains("--!gaps aloud") {
        "\"aloud\""
    } else {
        "true"
    };
    // `--!authority server`: as in a game whose `rivet.toml` asks for Server Authority.
    let authority = text.contains("--!authority server");
    let head = format!("rivet_s.asking, rivet_s.authority = {how}, {authority} ");
    run_file_using(text, &head, "", &[], luau)
}

/// `run_file`, with Luau that runs before the task (`head`), the names of
/// what more of Roblox's API it uses, and more files of the stand-in's
/// beside it.
fn run_file_using(
    text: &str,
    head: &str,
    uses: &str,
    beside: &[(String, String)],
    luau: &Path,
) -> Result<String, String> {
    in_a_folder(text, head, uses, beside, |dir| {
        ran(
            crate::tests::luau(luau).args([level(text), "task.luau"]),
            dir,
        )
    })?
}

/// `run` in a folder with the stand-in, what is `beside` it, and `text` as its task (`run_file_using`).
fn in_a_folder<T>(
    text: &str,
    head: &str,
    uses: &str,
    beside: &[(String, String)],
    run: impl FnOnce(&Path) -> T,
) -> Result<T, String> {
    let dir = std::env::temp_dir().join(format!(
        "rivet-standin-{}-{}",
        std::process::id(),
        RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let names: Vec<&str> = globals_for(text).collect();
    let values: Vec<String> = names.iter().map(|g| format!("rivet_s.{g}")).collect();
    let task = format!(
        "local rivet_require = require local rivet_s = require(\"./server\") {head}local {} = {} return rivet_s.run(function() {}\nend)\n",
        names.join(", "),
        values.join(", "),
        text
    );
    let result = write_server(&dir)
        .and_then(|()| std::fs::write(dir.join("data.luau"), data(&format!("{text}{uses}"))))
        .and_then(|()| {
            beside.iter().try_for_each(|(name, text)| {
                let path = dir.join(name);
                std::fs::create_dir_all(path.parent().unwrap())?;
                std::fs::write(path, text)
            })
        })
        .and_then(|()| std::fs::write(dir.join("task.luau"), task))
        .map_err(|e| e.to_string())
        .map(|()| run(&dir));
    let _ = std::fs::remove_dir_all(&dir);
    result
}

/// As Roblox's servers run it, where a short function called from one place leaves no line of its own, unless the script
/// asks for `getfenv`.
fn level(text: &str) -> &'static str {
    let fast = !text.contains("getfenv") && !text.contains("setfenv");
    if fast { "-O2" } else { "-O1" }
}

/// What Luau printed, run in `dir`.
fn ran(luau: &mut Command, dir: &Path) -> Result<String, String> {
    let out = luau
        .current_dir(dir)
        .output()
        .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
    Ok(crate::tests::printed(&out))
}

static RUNS: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

/// The machine that each player of a test sits at, from `$RIVET_PLAYER`, such as
/// `frames=30,screen=844x390,calm`: nothing for what isn't said.
fn played_on(said: &str) -> String {
    let mut sets = String::new();
    for one in said.split(',').map(str::trim).filter(|one| !one.is_empty()) {
        let number = |text: &str| text.parse::<u32>().ok().filter(|n| *n > 0);
        let set = match one.split_once('=') {
            Some(("frames", n)) => number(n).map(|n| format!("every = {}, ", (60 / n).max(1))),
            Some(("screen", size)) => size.split_once('x').and_then(|(x, y)| {
                Some(format!("screen = {{ {}, {} }}, ", number(x)?, number(y)?))
            }),
            None if one == "calm" => Some("calm = true, ".to_string()),
            _ => None,
        };
        let how = "RIVET_PLAYER is frames=30, screen=844x390, calm, or some of them with commas";
        sets += &set.unwrap_or_else(|| panic!("{how}, and not `{one}`"));
    }
    if sets.is_empty() {
        return sets;
    }
    format!("rivet_s.machine = {{ {sets}}} ")
}

/// Runs each test of a module of tests on Roblox (`luau::write_roblox_tests`)
/// on the stand-in, each in a Luau of its own: a passing or failing test, or
/// one set aside for `--roblox` at the first gap it reached.
pub fn run(
    module: &crate::luau::Luau,
    names: &[String],
    luau: &Path,
) -> Result<Vec<Outcome>, String> {
    run_with(module, None, names, luau).map(|(outcomes, _)| outcomes)
}

/// `run`, with each player's side beside the server, and with
/// `Sides::coverage`, the lines of the client's module that ran over all.
pub fn run_with(
    module: &crate::luau::Luau,
    sides: Option<&Sides>,
    names: &[String],
    luau: &Path,
) -> Result<(Vec<Outcome>, Counted), String> {
    let dir = std::env::temp_dir().join(format!(
        "rivet-standin-{}-{}",
        std::process::id(),
        RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let result = run_in(module, sides, names, luau, &dir);
    let _ = std::fs::remove_dir_all(&dir);
    result
}

/// Runs the `i`th test alone.
pub fn run_one(
    module: &crate::luau::Luau,
    sides: Option<&Sides>,
    i: usize,
    luau: &Path,
) -> Result<Outcome, String> {
    let dir = std::env::temp_dir().join(format!(
        "rivet-standin-{}-{}",
        std::process::id(),
        RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let out = write_files(module, sides, &dir).and_then(|()| {
        let text = crate::tests::uninlined(&task_file(module, sides));
        std::fs::write(dir.join("task.luau"), text).map_err(|e| e.to_string())?;
        std::fs::write(dir.join("task1.luau"), picks(i)).map_err(|e| e.to_string())?;
        crate::tests::luau(luau)
            .arg("./task1.luau")
            .current_dir(&dir)
            .output()
            .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))
    });
    let _ = std::fs::remove_dir_all(&dir);
    let text = module
        .map
        .translate(&crate::tests::printed(&out?), "./task.luau");
    Ok(outcome("", &take_notes(&text).0))
}

/// Writes what a test's task needs beside it in `dir`: the stand-in, its
/// data, each player's side, the game's packages and what it keeps of its
/// place.
pub fn write_files(
    module: &crate::luau::Luau,
    sides: Option<&Sides>,
    dir: &Path,
) -> Result<(), String> {
    let write =
        |name: &str, text: &str| std::fs::write(dir.join(name), text).map_err(|e| e.to_string());
    write_server(dir).map_err(|e| e.to_string())?;
    // The module's text, and what else says which of Roblox's API it uses.
    let mut uses = String::new();
    if !module.kept.is_empty() {
        let (kept, names) = kept_luau(&module.kept);
        uses.push('\n');
        uses.push_str(&names);
        write("kept.luau", &kept)?;
    }
    if let Some(sides) = sides {
        for (name, text) in [
            ("players.luau", PLAYERS),
            ("reach.luau", REACH),
            ("screen.luau", SCREEN),
            ("letters.luau", LETTERS),
            ("marks.luau", MARKS),
        ] {
            write(name, &own(name, text))?;
        }
        uses.push('\n');
        uses.push_str(ON_A_SIDE);
        uses.push_str(ON_A_SCREEN);
        if let Some(client) = sides.client {
            uses.push_str(&client.text);
            write(
                "client.luau",
                &crate::tests::uninlined(&client_file(client)),
            )?;
        }
    }
    if !module.beside.is_empty() {
        for (rel, text) in side_packages(&module.beside) {
            let path = dir.join(rel);
            std::fs::create_dir_all(path.parent().unwrap()).map_err(|e| e.to_string())?;
            std::fs::write(&path, &text).map_err(|e| e.to_string())?;
            uses.push('\n');
            uses.push_str(&text);
        }
    }
    write("data.luau", &data(&format!("{}{uses}", module.text)))
}

/// The Rivet lines the tests on the stand-in ran, with `Sides::coverage`: of
/// the game's own server, and of the players' sides.
#[derive(Default)]
pub struct Counted {
    pub server: Option<crate::tests::Coverage>,
    pub client: Option<crate::tests::Coverage>,
}

fn run_in(
    module: &crate::luau::Luau,
    sides: Option<&Sides>,
    names: &[String],
    luau: &Path,
    dir: &Path,
) -> Result<(Vec<Outcome>, Counted), String> {
    write_files(module, sides, dir)?;
    let counting = sides.is_some_and(|s| s.coverage);
    // Lines are counted into one file, so then one test runs at a time.
    type Hits = std::collections::HashMap<u32, u64>;
    let one = std::sync::Mutex::new((Hits::new(), Hits::new()));
    // What didn't run to its end here, and why.
    let left = |i: usize, why: &str| Outcome {
        name: names[i].clone(),
        passed: true,
        detail: why.to_string(),
        on_roblox: false,
        skipped: false,
        unchecked: false,
        part: false,
        hides: false,
        said: Vec::new(),
    };
    let text = crate::tests::uninlined(&task_file(module, sides));
    std::fs::write(dir.join("task.luau"), text).map_err(|e| e.to_string())?;
    let outcomes = crate::cores::on_each_named(names, |i| {
        if sides.and_then(|s| s.runs).is_some_and(|runs| !runs(i)) {
            return Ok(left(i, ELSEWHERE));
        }
        // By its bare name from its own folder, as `tests::run` does.
        let bare = format!("./task{}.luau", i + 1);
        std::fs::write(dir.join(&bare), picks(i)).map_err(|e| e.to_string())?;
        let mut command = crate::tests::luau(luau);
        let mut hits = counting.then(|| one.lock().unwrap());
        if hits.is_some() {
            command.arg("--coverage");
        } else {
            command.args(quick(luau));
        }
        command
            .arg(&bare)
            .current_dir(dir)
            .env("RIVET_COMPILED", ".");
        let out = match sides.and_then(|s| s.patience) {
            Some(patience) => within(patience, command, &dir.join(format!("said{}", i + 1))),
            None => command.output().map(Some),
        };
        let out = out.map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
        let Some(out) = out else {
            return Ok(left(i, UNFINISHED));
        };
        let mut text = crate::tests::printed(&out);
        if let Some(hits) = &mut hits {
            let (server, client) = &mut **hits;
            text = crate::tests::count_lines(&text, dir, Some("client"), client)?;
            text = crate::tests::count_lines(&text, dir, Some("task"), server)?;
        }
        drop(hits);
        let mut text = module.map.translate(&text, "./task.luau");
        if let Some(client) = sides.and_then(|s| s.client) {
            text = client.map.translate(&text, "./client.luau");
        }
        let (text, notes, stopped) = take_notes(&text);
        let mut outcome = outcome(&names[i], &text);
        if !outcome.skipped {
            outcome.part = stopped && outcome.passed;
            for note in notes {
                if !outcome.detail.is_empty() {
                    outcome.detail.push('\n');
                }
                outcome.detail.push_str(&note);
            }
        }
        Ok(outcome)
    });
    let outcomes = outcomes.into_iter().collect::<Result<_, String>>()?;
    let (server, client) = one.into_inner().unwrap();
    let counted = Counted {
        server: counting.then(|| crate::tests::covered(module, &server)),
        client: sides
            .filter(|_| counting)
            .and_then(|s| s.client)
            .map(|c| crate::tests::covered(c, &client)),
    };
    Ok((outcomes, counted))
}

/// What makes this Luau turn the functions that run most into machine code while it runs, as it can since 0.745: each
/// answer stays the same, and a long test ends a seventh sooner (`platform/luau.md`). Nothing for an older one.
fn quick(luau: &Path) -> &'static [&'static str] {
    const WAYS: [&str; 2] = ["--codegen-lazy", "--jit-inliner"];
    static KNOWN: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    let known = KNOWN.get_or_init(|| {
        let help = crate::tests::luau(luau).arg("--help").output();
        help.is_ok_and(|h| {
            let said = String::from_utf8_lossy(&h.stdout);
            WAYS.iter().all(|w| said.contains(w))
        })
    });
    if *known { &WAYS } else { &[] }
}

/// What a command says, or nothing when it has not ended after `patience`.
/// It speaks into files at `said`, since a full pipe would hold it.
fn within(
    patience: Duration,
    mut command: Command,
    said: &Path,
) -> std::io::Result<Option<std::process::Output>> {
    let [out, err] = ["out", "err"].map(|to| said.with_extension(to));
    let mut child = command
        .stdout(std::fs::File::create(&out)?)
        .stderr(std::fs::File::create(&err)?)
        .spawn()?;
    let until = std::time::Instant::now() + patience;
    let status = loop {
        if let Some(status) = child.try_wait()? {
            break status;
        }
        if std::time::Instant::now() >= until {
            child.kill()?;
            child.wait()?;
            return Ok(None);
        }
        std::thread::sleep(Duration::from_millis(5));
    };
    Ok(Some(std::process::Output {
        status,
        stdout: std::fs::read(out)?,
        stderr: std::fs::read(err)?,
    }))
}

/// What a player's side of the game asks of Roblox that the stand-in lacks,
/// each with where it is asked first, said before the tests run: the side
/// stops there, or listens and hears nothing, and either could leave every
/// test passing. Empty when no test in `module` has a player.
pub fn lacks(
    p: &crate::typed::Program,
    module: &crate::luau::Luau,
    file: &crate::source::SourceFile,
    luau: &Path,
) -> Result<String, String> {
    if !module.text.contains("rivet_play.join(") {
        return Ok(String::new());
    }
    let uses: Vec<_> = uses::uses(p, &|span| {
        !file.parts[file.part_at(span.start)]
            .name
            .starts_with("rivet/")
    })
    .into_iter()
    .collect();
    if uses.is_empty() {
        return Ok(String::new());
    }
    // Every class asked of, quoted as `data` finds them.
    let mut classes = ON_A_SIDE.to_string();
    let mut asks = Vec::new();
    for (ask, _) in &uses {
        let (kind, of, name) = ask.parts();
        classes.push_str(&format!(" \"{of}\""));
        asks.push(format!("{{ \"{kind}\", \"{of}\", \"{name}\" }}"));
    }
    let task = format!(
        "local s = require(\"./server\")\n\
         local sides = require(\"./players\")(s, {{ ping = 0, loss = 0, most = 1 }})\n\
         for _, n in sides.lacks({{ {} }}) do\n\tprint(n)\nend\n",
        asks.join(", ")
    );
    let dir = std::env::temp_dir().join(format!(
        "rivet-lacks-{}-{}",
        std::process::id(),
        RUNS.fetch_add(1, std::sync::atomic::Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let written = write_server(&dir).and_then(|()| {
        [
            ("players.luau", &own("players.luau", PLAYERS)),
            ("reach.luau", &own("reach.luau", REACH)),
            ("data.luau", &data(&classes)),
            ("task.luau", &task),
        ]
        .iter()
        .try_for_each(|(name, text)| std::fs::write(dir.join(name), text))
    });
    let out = written.map_err(|e| e.to_string()).and_then(|()| {
        crate::tests::luau(luau)
            .arg("./task.luau")
            .current_dir(&dir)
            .output()
            .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))
    });
    let _ = std::fs::remove_dir_all(&dir);
    let said = crate::tests::printed(&out?);
    let (mut side, mut unheard) = (Vec::new(), Vec::new());
    for l in said.lines() {
        let n: usize = l
            .parse()
            .map_err(|_| format!("the stand-in could not say what it lacks:\n{said}"))?;
        let (ask, span) = &uses[n - 1];
        let part = &file.parts[file.part_at(span.start)];
        let line = format!("{ask} ({}:{})", part.name, file.line(span.start));
        match ask {
            uses::Ask::Event(..) => unheard.push(line),
            _ => side.push(line),
        }
    }
    let mut out = String::new();
    for (what, then, list) in [
        ("a test player's side has no", "it stops there", side),
        (
            "a test player's side never hears",
            "it goes on without",
            unheard,
        ),
    ] {
        if !list.is_empty() {
            out.push_str(&format!("{what} {}: {then}\n", list.join(", ")));
        }
    }
    Ok(out)
}

/// Takes what the players' sides say of themselves out of what a task
/// printed, each as the report's line: a side that stopped where the stand-in
/// can't say what Roblox does, how many players had none, and with
/// `--verbose`, what each heard and sent. Gives too whether a side stopped.
fn take_notes(text: &str) -> (String, Vec<String>, bool) {
    let mut rest = String::new();
    let mut notes = Vec::new();
    // Players whose sides stopped for one reason share a line.
    let mut stopped: Vec<(String, Vec<&str>)> = Vec::new();
    for line in text.lines() {
        let Some(note) = line.strip_prefix("--rivet-side-- ") else {
            rest.push_str(line);
            rest.push('\n');
            continue;
        };
        let parts: Vec<&str> = note.split('\t').collect();
        match parts[..] {
            ["stopped", who, what, at] => {
                let why = match at {
                    "" => format!("the stand-in {what}"),
                    at => format!("at {at} the stand-in {what}"),
                };
                match stopped.iter_mut().find(|(w, _)| *w == why) {
                    Some((_, players)) => players.push(who),
                    None => stopped.push((why, vec![who])),
                }
            }
            ["moved", who] => notes.push(format!(
                "{who}'s side moved {who}'s own character: Roblox sends that to the server, the stand-in doesn't"
            )),
            ["without", n] => notes.push(format!(
                "{n} more player{} without their side: a test runs the first {MOST_SIDES}",
                if n == "1" { " played" } else { "s played" }
            )),
            ["heard", who, things, heard, sent, lost, stops] => notes.push(format!(
                "{who}'s side: {things} Instances, {heard} calls heard, {sent} sent, {lost} lost{}",
                match stops {
                    "0" => String::new(),
                    "1" => "; its line stopped once".to_string(),
                    n => format!("; its line stopped {n} times"),
                }
            )),
            ["sign", who, words] => notes.push(format!(
                "{who} presses \"{words}\" on a sign in the world: whether they can see it from there isn't checked"
            )),
            _ => {}
        }
    }
    let any = !stopped.is_empty();
    for (why, players) in stopped {
        notes.push(match players[..] {
            [who] => format!("{who}'s side stopped early: {why}"),
            _ => format!("the sides of {} stopped early: {why}", players.join(", ")),
        });
    }
    (rest, notes, any)
}

/// What a Roblox `Vector3` has (`server.luau`, `VECTOR`).
const VECTOR: &[&str] = &[
    "magnitude",
    "unit",
    "lerp",
    "isClose",
    "Magnitude",
    "Unit",
    "Abs",
    "Ceil",
    "Floor",
    "Sign",
    "Cross",
    "Angle",
    "Dot",
    "FuzzyEq",
    "Lerp",
    "Max",
    "Min",
];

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
        return Outcome {
            name: name.to_string(),
            passed: true,
            detail: format!("runs on Roblox, with --roblox: the stand-in server {what}{at}"),
            on_roblox: true,
            skipped: true,
            unchecked: false,
            part: false,
            hides: false,
            said: Vec::new(),
        };
    }
    // A Roblox method of a vector, which a Luau vector has none of; any other
    // name stops on Roblox too.
    if let Some(at) = text.find("attempt to index vector with '") {
        let rest = &text[at + "attempt to index vector with '".len()..];
        let method = rest.split('\'').next().unwrap_or("");
        if VECTOR.contains(&method) {
            return Outcome {
                name: name.to_string(),
                passed: true,
                detail: format!(
                    "runs on Roblox, with --roblox: the stand-in server has no `Vector3.{method}`"
                ),
                on_roblox: true,
                skipped: true,
                unchecked: false,
                part: false,
                hides: false,
                said: Vec::new(),
            };
        }
    }
    let (printed, result) = match text.rsplit_once("--rivet--\n") {
        Some((p, r)) => (p.to_string(), r.trim_end().to_string()),
        None => (String::new(), format!("error\n{}", text.trim_end())),
    };
    let (passed, unchecked, why) = crate::tests::went(&result);
    let mut detail = why;
    let printed: Vec<&str> = printed.lines().filter(|l| !l.trim().is_empty()).collect();
    let shows = !passed || crate::tests::WEIGH.load(std::sync::atomic::Ordering::Relaxed);
    let hides = !shows && !printed.is_empty();
    if shows && !printed.is_empty() {
        detail.push_str(if detail.is_empty() {
            "it printed:\n"
        } else {
            "\nit printed:\n"
        });
        detail.push_str(&printed.join("\n"));
    }
    Outcome {
        name: name.to_string(),
        passed,
        detail,
        on_roblox: false,
        skipped: false,
        unchecked,
        part: false,
        hides,
        said: Vec::new(),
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
                && !o.skipped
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
    /// Whether it gave its screen, and a player on every device can read and
    /// press it.
    pub passed: bool,
    pub detail: String,
    /// What is wrong with the screen, a line each, with the devices it is
    /// wrong on.
    pub faults: Vec<Fault>,
    /// Its picture on each device, as SVG, as it is and with the largest text.
    pub pictures: Vec<Picture>,
}

/// One thing wrong with a story's screen (`standin/shown.luau`).
pub struct Fault {
    pub text: String,
    /// The devices it is wrong on, by name.
    pub on: Vec<&'static str>,
    /// Only with Roblox's largest text and words 40% longer.
    pub hard: bool,
    /// Advice, which fails nothing.
    pub soft: bool,
}

pub struct Picture {
    pub device: &'static str,
    pub hard: bool,
    pub svg: String,
}

/// The devices a story is shown on (`M.devices` in standin/shown.luau), and
/// what they are called.
const DEVICES: &[(&str, &str)] = &[
    ("computer", "computer"),
    ("phone", "phone"),
    ("upright", "phone upright"),
    ("tablet", "tablet"),
    ("tv", "TV"),
];

/// Shows each story of a stories' module (`luau::write_stories`) on the
/// stand-in, on every device, each in a Luau of its own.
pub fn stories(
    module: &crate::luau::Luau,
    names: &[String],
    luau: &Path,
    pictures: bool,
) -> Result<Vec<Shown>, String> {
    let mut beside = vec![
        ("screen.luau".to_string(), own("screen.luau", SCREEN)),
        ("letters.luau".to_string(), own("letters.luau", LETTERS)),
        ("marks.luau".to_string(), own("marks.luau", MARKS)),
        ("shown.luau".to_string(), own("shown.luau", SHOWN)),
    ];
    let mut uses = format!("{ON_A_SIDE}{ON_A_SCREEN}");
    let mut find = "";
    if !module.beside.is_empty() {
        find = FIND_PACKAGES;
        for (rel, text) in side_packages(&module.beside) {
            uses.push('\n');
            uses.push_str(&text);
            beside.push((rel, text));
        }
    }
    // A stop is said, on the first line, so the line map holds.
    let story = format!(
        "game:GetService(\"ScriptContext\").Error:Connect(function(m) print(\"--rivet-stop--\") print(m) end) {}",
        stand_in_requires(&module.text).replacen(
            "local rivet_pick = tonumber((...))",
            "local rivet_pick = rivet_s.pick",
            1
        )
    );
    let head = format!("{find}rivet_s.pictures = {pictures} ");
    // One text for all of them, as for tests (`picks`): each says which it is, and on what device.
    let runs = in_a_folder(&story, &head, &uses, &beside, |dir| {
        crate::cores::on_each(names.len() * DEVICES.len(), |n| {
            let (device, _) = DEVICES[n % DEVICES.len()];
            let bare = format!("./task{}.luau", n + 1);
            let pick = n / DEVICES.len() + 1;
            let text = format!(
                "local s = require(\"./server\") s.pick = {pick} s.device = \"{device}\" require(\"./task\")\n"
            );
            std::fs::write(dir.join(&bare), text).map_err(|e| e.to_string())?;
            let mut command = crate::tests::luau(luau);
            command
                .args([level(&story), &bare])
                .env("RIVET_COMPILED", ".");
            ran(&mut command, dir).map(|printed| module.map.translate(&printed, "./task.luau"))
        })
    })?;
    let runs = runs.into_iter().collect::<Result<Vec<_>, _>>()?;
    Ok(names
        .iter()
        .zip(runs.chunks(DEVICES.len()))
        .map(|(name, on)| shown(name, on))
        .collect())
}

/// One story from what it printed on each device.
fn shown(name: &str, on: &[String]) -> Shown {
    let mut all = Shown {
        name: name.to_string(),
        screen: String::new(),
        passed: true,
        detail: String::new(),
        faults: Vec::new(),
        pictures: Vec::new(),
    };
    let mut meant: Vec<String> = Vec::new();
    for (printed, (_, device)) in on.iter().zip(DEVICES) {
        let stopped = printed.contains("--rivet-gap--") || printed.contains("--rivet-stop--");
        let Some((said, rest)) = printed.split_once("--rivet-story--\n").filter(|_| !stopped)
        else {
            all.passed = false;
            all.detail = why_not(printed);
            all.screen = String::new();
            all.faults.clear();
            all.pictures.clear();
            return all;
        };
        let mut parts = rest.split("--rivet-screen--\n");
        let screen = parts.next().unwrap_or("");
        if all.screen.is_empty() {
            all.screen = screen.to_string();
            all.detail = said.trim_end().to_string();
        }
        for part in parts {
            let (how, lines) = part.split_once('\n').unwrap_or((part, ""));
            let hard = how == "hard";
            for line in lines.lines() {
                let Some((kind, text)) = line.split_once('\t') else {
                    continue;
                };
                match kind {
                    "picture" => all.pictures.push(Picture {
                        device,
                        hard,
                        svg: text.to_string(),
                    }),
                    // What a computer covers too is meant.
                    "covered" if *device == "computer" => meant.push(text.to_string()),
                    "covered" if meant.iter().any(|m| m == text) => {}
                    "fault" | "soft" | "covered" => {
                        let soft = kind == "soft";
                        match all
                            .faults
                            .iter_mut()
                            .find(|f| f.text == text && f.soft == soft)
                        {
                            // What is wrong as it is, is wrong with larger text.
                            Some(f) if f.on.contains(device) || f.hard != hard => {
                                if !f.on.contains(device) {
                                    f.on.push(device);
                                }
                            }
                            Some(f) => f.on.push(device),
                            None => all.faults.push(Fault {
                                text: text.to_string(),
                                on: vec![device],
                                hard,
                                soft,
                            }),
                        }
                    }
                    _ => {}
                }
            }
        }
    }
    all.faults.sort_by_key(|f| (f.soft, f.hard));
    all.passed = all.faults.iter().all(|f| f.soft);
    all
}

/// Why a story that gave no screen gave none, from what it printed, or which
/// of its buttons stopped as it was pressed.
fn why_not(printed: &str) -> String {
    let pressed = printed
        .split_once("--rivet-press--\n")
        .map(|(_, rest)| {
            let before = rest
                .split("--rivet-stop--\n")
                .next()
                .unwrap_or(rest)
                .split("--rivet-gap--\n")
                .next()
                .unwrap_or(rest);
            let last = before.rsplit("--rivet-press--\n").next().unwrap_or("");
            format!(
                "as \"{}\" was pressed, ",
                last.lines().next().unwrap_or("").trim()
            )
        })
        .unwrap_or_default();
    pressed
        + &match printed.rsplit_once("--rivet-gap--\n") {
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
        }
}

impl Shown {
    /// What fails it: why it gave no screen, or what is wrong with the screen.
    pub fn fails(&self) -> String {
        if self.screen.is_empty() {
            return self.detail.clone();
        }
        let hard: Vec<String> = self
            .faults
            .iter()
            .filter(|f| !f.soft)
            .map(Fault::line)
            .collect();
        hard.join("\n")
    }
}

impl Fault {
    /// `phone, tablet: "Buy" is 60 by 20: a finger needs 44`
    pub fn line(&self) -> String {
        let on = if self.on.len() == DEVICES.len() {
            "every device".to_string()
        } else {
            self.on.join(", ")
        };
        format!(
            "{on}{}: {}",
            if self.hard {
                " with the largest text and longer words"
            } else {
                ""
            },
            self.text
        )
    }
}

/// `rivet story`'s report: each story's name, its screen indented, then what
/// is wrong with it.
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
        if !s.faults.is_empty() {
            out.push('\n');
        }
        for f in &s.faults {
            out.push_str(if f.soft { "  small  " } else { "  wrong  " });
            out.push_str(&f.line());
            out.push('\n');
        }
        if !s.faults.is_empty() {
            out.push('\n');
        }
    }
    out
}

/// Writes each story's pictures into `folder`, a file each, and `index.html`,
/// which shows them all.
pub fn write_pictures(shown: &[Shown], folder: &Path) -> Result<(), String> {
    let text = |t: &str| {
        t.replace('&', "&amp;")
            .replace('<', "&lt;")
            .replace('>', "&gt;")
    };
    std::fs::create_dir_all(folder).map_err(|e| e.to_string())?;
    let mut page = String::from(
        "<!doctype html><meta charset=\"utf-8\"><title>Stories</title><style>body{background:#1b1d1f;color:#ddd;font:15px sans-serif;margin:24px}figure{display:inline-block;margin:0 16px 20px 0;vertical-align:top}img{height:300px;display:block}figcaption{color:#999;padding-top:4px}li{color:#ff8a80}li.small{color:#ffd54f}</style>\n",
    );
    for s in shown {
        page.push_str(&format!("<h2>{}</h2>\n<ul>", text(&s.name)));
        if s.screen.is_empty() {
            page.push_str(&format!("<li>{}</li>", text(&s.detail)));
        }
        for f in &s.faults {
            page.push_str(&format!(
                "<li{}>{}</li>",
                if f.soft { " class=\"small\"" } else { "" },
                text(&f.line())
            ));
        }
        page.push_str("</ul>\n");
        for p in &s.pictures {
            let plain: String = s
                .name
                .chars()
                .map(|c| if c.is_ascii_alphanumeric() { c } else { '-' })
                .collect();
            let how = if p.hard { " largest" } else { "" };
            let file = format!("{plain}-{}{how}.svg", p.device).replace(' ', "-");
            std::fs::write(folder.join(&file), &p.svg).map_err(|e| e.to_string())?;
            page.push_str(&format!(
                "<figure><img src=\"{file}\"><figcaption>{}{}</figcaption></figure>\n",
                p.device,
                if p.hard {
                    ", the largest text and longer words"
                } else {
                    ""
                }
            ));
        }
    }
    std::fs::write(folder.join("index.html"), page).map_err(|e| e.to_string())
}

/// Names a saved property goes by that a script doesn't: `BasePart.Size` is
/// saved as `size`. Any other saved name is the script's.
const SAVED_AS: &[(&str, &str)] = &[
    ("size", "Size"),
    ("shape", "Shape"),
    ("Color3uint8", "Color"),
    ("formFactorRaw", "FormFactor"),
    ("Health_XML", "Health"),
    ("WorldPivotData", "WorldPivot"),
];

/// The hour in "15:30:00", as `Lighting.ClockTime` has it.
fn hour_of(time: &[u8]) -> Option<f32> {
    let mut parts = std::str::from_utf8(time).ok()?.split(':');
    let mut next = || {
        parts
            .next()
            .map_or(Some(0), |p| p.trim().parse::<u32>().ok())
    };
    let (h, m, s) = (next()?, next()?, next()?);
    Some((((h * 60 + m) * 60 + s) % 86400) as f32 / 3600.)
}

/// The pictures of a `SurfaceAppearance`, as files of now and of before name
/// them. No script can read them, and the stand-in lets none: they are for
/// whoever draws what a player sees (`tools/watch/seen.luau`).
const WORN: &[(&str, &str)] = &[
    ("ColorMapContent", "ColorMapContent"),
    ("ColorMap", "ColorMapContent"),
    ("NormalMapContent", "NormalMapContent"),
    ("NormalMap", "NormalMapContent"),
    ("RoughnessMapContent", "RoughnessMapContent"),
    ("RoughnessMap", "RoughnessMapContent"),
    ("MetalnessMapContent", "MetalnessMapContent"),
    ("MetalnessMap", "MetalnessMapContent"),
];

/// What a game keeps of its place (`project::kept`), for the stand-in to
/// make in each test's world: `kept.luau`, a function of the stand-in that
/// gives a Folder holding, for each kept instance, a Folder named by its
/// path with the instance in it, and the names of the classes and enums it
/// uses, for `data`. A test's task on Roblox gets the same Folder as its
/// binary input (`project::input_model`), and `tests::PUT_KEPT` puts each in
/// its place.
///
/// The world is written once a run, as bytes the stand-in reads
/// (`S.kept` in server.luau), not as Luau that makes each instance: Miner's
/// Haven keeps 56,000 instances, which took Luau 5 s a test to compile as
/// code. Each test's Luau reads its own copy. A saved property no script can
/// set, such as a part's `UniqueId`, is left out; a value the stand-in has no
/// way to make, such as a `PhysicalProperties`, is kept as read, and a test
/// that reads it is set aside for `--roblox`.
pub fn kept_luau(kept: &[crate::project::Kept]) -> (String, String) {
    let mut w = KeptWriter::default();
    w.u32(kept.len() as u32);
    for k in kept {
        w.kept(k);
    }
    let mut out = Vec::new();
    out.extend((w.strings.len() as u32).to_le_bytes());
    for s in &w.strings {
        out.extend((s.len() as u32).to_le_bytes());
        out.extend(s);
    }
    out.extend((w.pairs.len() as u32).to_le_bytes());
    for p in &w.pairs {
        out.extend(p);
    }
    out.extend(&w.out);
    let text = format!(
        "-- What the game keeps of its place, for the stand-in, written by Rivet.\n\
         return function(S)\n\
         \treturn S.kept({})\n\
         end\n",
        luau_string(&out)
    );
    let mut names: Vec<String> = w.classes.iter().map(|c| format!("\"{c}\"")).collect();
    names.extend(w.enums.iter().map(|e| format!("Enum.{e}")));
    (text, names.join(" "))
}

/// The bytes `S.kept` reads: strings by their number in one list; each
/// property or attribute with its value, by its number in another, since
/// most of a world's parts share most of theirs (Miner's Haven's 55,724
/// instances hold 890,606, of which 63,322 differ); then each kept file's
/// instances, parents first, each with its class, parent (by its number in
/// the file, 0 for the file's Folder), name, properties, the properties that
/// name another instance of the file, tags and attributes.
#[derive(Default)]
struct KeptWriter {
    out: Vec<u8>,
    strings: Vec<Vec<u8>>,
    index: std::collections::HashMap<Vec<u8>, u32>,
    pairs: Vec<Vec<u8>>,
    pair_index: std::collections::HashMap<Vec<u8>, u32>,
    classes: BTreeSet<String>,
    enums: BTreeSet<String>,
}

/// The kind of each value `S.kept` reads, before the value.
mod uses;

mod tag {
    pub const UNKNOWN: u8 = 0;
    pub const STRING: u8 = 1;
    pub const TRUE: u8 = 2;
    pub const FALSE: u8 = 3;
    pub const NUMBER: u8 = 4;
    pub const UDIM: u8 = 5;
    pub const UDIM2: u8 = 6;
    pub const BRICK_COLOR: u8 = 7;
    pub const COLOR3: u8 = 8;
    pub const VECTOR2: u8 = 9;
    pub const VECTOR3: u8 = 10;
    pub const CFRAME: u8 = 11;
    pub const NUMBER_RANGE: u8 = 12;
    pub const ENUM: u8 = 13;
    pub const RECT: u8 = 15;
    pub const NUMBER_SEQUENCE: u8 = 16;
    pub const COLOR_SEQUENCE: u8 = 17;
    pub const COLOR3_BYTES: u8 = 18;
}

impl KeptWriter {
    fn u8(&mut self, n: u8) {
        self.out.push(n);
    }
    fn u16(&mut self, n: u16) {
        self.out.extend(n.to_le_bytes());
    }
    fn u32(&mut self, n: u32) {
        self.out.extend(n.to_le_bytes());
    }
    fn f32(&mut self, n: f32) {
        self.out.extend(n.to_le_bytes());
    }
    fn f64(&mut self, n: f64) {
        self.out.extend(n.to_le_bytes());
    }
    fn f32s(&mut self, ns: &[f32]) {
        for &n in ns {
            self.f32(n);
        }
    }
    fn string(&mut self, s: &[u8]) {
        let n = match self.index.get(s) {
            Some(&n) => n,
            None => {
                self.strings.push(s.to_vec());
                let n = self.strings.len() as u32;
                self.index.insert(s.to_vec(), n);
                n
            }
        };
        self.u32(n);
    }
    fn unknown(&mut self, what: &str) {
        self.u8(tag::UNKNOWN);
        self.string(what.as_bytes());
    }
    /// A name and its value, by its number among the pairs.
    fn pair(&mut self, name: &[u8], value: impl FnOnce(&mut Self)) -> u32 {
        let start = self.out.len();
        self.string(name);
        value(self);
        let bytes = self.out.split_off(start);
        match self.pair_index.get(&bytes) {
            Some(&n) => n,
            None => {
                self.pairs.push(bytes.clone());
                let n = self.pairs.len() as u32;
                self.pair_index.insert(bytes, n);
                n
            }
        }
    }

    fn kept(&mut self, k: &crate::project::Kept) {
        let dom = &k.dom;
        self.classes.insert(k.path[0].clone());
        self.string(k.key().as_bytes());
        // Each instance by its number in the file, parents first.
        let mut order: Vec<(usize, u32)> = Vec::new();
        let mut at: Vec<u32> = vec![0; dom.instances.len()];
        let mut todo: Vec<(usize, u32)> = vec![(dom.roots[0], 0)];
        while let Some((i, parent)) = todo.pop() {
            order.push((i, parent));
            at[i] = order.len() as u32;
            for &c in dom.instances[i].children.iter().rev() {
                todo.push((c, at[i]));
            }
        }
        self.u32(order.len() as u32);
        for (i, parent) in order {
            self.instance(dom, i, parent, &at);
        }
    }

    fn instance(&mut self, dom: &crate::place::Dom, i: usize, parent: u32, at: &[u32]) {
        use crate::place::Value;
        let api = api();
        let inst = &dom.instances[i];
        self.classes.insert(inst.class.clone());
        self.string(inst.class.as_bytes());
        self.u32(parent);
        self.string(inst.name().as_bytes());
        let class = api.class(&inst.class);
        let has_color = inst.props.iter().any(|(k, _)| k == "Color3uint8");
        // Each property a script could set, by its script's name.
        let mut props: Vec<(&str, &ApiType, &Value)> = Vec::new();
        let mut tags: Vec<&[u8]> = Vec::new();
        let mut attributes: Option<&[u8]> = None;
        let hour = inst.props.iter().find_map(|(k, v)| match v {
            Value::String(said) if k == "TimeOfDay" => hour_of(said),
            _ => None,
        });
        let hour = hour.map(Value::Float32);
        for (saved, value) in &inst.props {
            match (saved.as_str(), value) {
                ("Name", _) => continue,
                // A place keeps its hour as a text, and both names read the one number.
                ("TimeOfDay", _) => {
                    props.extend(hour.as_ref().map(|h| ("ClockTime", &ApiType::Number, h)));
                    continue;
                }
                ("Tags", Value::String(bytes)) => {
                    tags.extend(bytes.split(|&b| b == 0).filter(|t| !t.is_empty()));
                    continue;
                }
                ("AttributesSerialize", Value::String(bytes)) => {
                    attributes = Some(bytes);
                    continue;
                }
                // A part saved with both keeps its colour, not the nearest
                // BrickColor.
                ("BrickColor", _) if has_color => continue,
                _ => {}
            }
            let name = SAVED_AS
                .iter()
                .find(|(s, _)| s == saved)
                .map_or(saved.as_str(), |(_, to)| to);
            if let Some((
                _,
                Member::Prop {
                    ty,
                    readonly: false,
                },
            )) = class.and_then(|c| api.member(c, name))
            {
                props.push((name, ty, value));
            } else if let Some((_, map)) = WORN
                .iter()
                .find(|(s, _)| *s == saved && inst.class == "SurfaceAppearance")
                .filter(|_| {
                    matches!(
                        value,
                        Value::String(_) | Value::Content(crate::place::Content::Uri(_))
                    )
                })
            {
                props.push((map, &ApiType::String, value));
            }
        }
        let mut plain = Vec::new();
        let mut refs = Vec::new();
        for (name, ty, value) in props {
            match value {
                Value::Ref(Some(r)) if at.get(*r).is_some_and(|&n| n != 0) => {
                    refs.push((name, at[*r]))
                }
                _ => plain.push(self.pair(name.as_bytes(), |w| w.value(value, ty, &dom.shared))),
            }
        }
        let list = attributes.map(read_attributes).unwrap_or_default();
        let attrs: Vec<u32> = list
            .iter()
            .map(|(name, value)| {
                self.pair(name, |w| match value {
                    Ok(v) => w.value(v, &ApiType::Number, &[]),
                    Err(what) => w.unknown(what),
                })
            })
            .collect();
        self.u16(plain.len() as u16);
        for n in plain {
            self.u32(n);
        }
        self.u16(refs.len() as u16);
        for (name, n) in refs {
            self.string(name.as_bytes());
            self.u32(n);
        }
        self.u16(tags.len() as u16);
        for t in tags {
            self.string(t);
        }
        self.u16(attrs.len() as u16);
        for n in attrs {
            self.u32(n);
        }
    }

    fn value(&mut self, value: &crate::place::Value, ty: &ApiType, shared: &[([u8; 16], Vec<u8>)]) {
        use crate::place::{Content, Value};
        match value {
            Value::String(s) => {
                self.u8(tag::STRING);
                self.string(s);
            }
            Value::SharedString(n) => match shared.get(*n) {
                Some((_, s)) => {
                    self.u8(tag::STRING);
                    self.string(&s.clone());
                }
                None => self.unknown("`SharedString`"),
            },
            Value::Bool(b) => self.u8(if *b { tag::TRUE } else { tag::FALSE }),
            Value::Int32(v) => {
                self.u8(tag::NUMBER);
                self.f64(*v as f64);
            }
            Value::Int64(v) => {
                self.u8(tag::NUMBER);
                self.f64(*v as f64);
            }
            Value::Float32(v) => {
                self.u8(tag::NUMBER);
                self.f64(*v as f64);
            }
            Value::Float64(v) => {
                self.u8(tag::NUMBER);
                self.f64(*v);
            }
            Value::UDim(s, o) => {
                self.u8(tag::UDIM);
                self.f32(*s);
                self.f64(*o as f64);
            }
            Value::UDim2(s, o) => {
                self.u8(tag::UDIM2);
                self.f32(s[0]);
                self.f64(o[0] as f64);
                self.f32(s[1]);
                self.f64(o[1] as f64);
            }
            Value::BrickColor(c) => {
                self.u8(tag::BRICK_COLOR);
                self.u32(*c);
            }
            Value::Color3(c) => {
                self.u8(tag::COLOR3);
                self.f32s(c);
            }
            Value::Color3uint8(c) => {
                self.u8(tag::COLOR3_BYTES);
                self.out.extend(c);
            }
            Value::Vector2(v) => {
                self.u8(tag::VECTOR2);
                self.f32s(v);
            }
            Value::Vector3(v) => {
                self.u8(tag::VECTOR3);
                self.f32s(v);
            }
            Value::CFrame { rot, pos, .. } | Value::OptionalCFrame(Some((rot, _, pos))) => {
                self.u8(tag::CFRAME);
                self.f32s(pos);
                self.f32s(rot);
            }
            Value::NumberRange(a, b) => {
                self.u8(tag::NUMBER_RANGE);
                self.f32s(&[*a, *b]);
            }
            Value::Rect(r) => {
                self.u8(tag::RECT);
                self.f32s(r);
            }
            Value::NumberSequence(keys) => {
                self.u8(tag::NUMBER_SEQUENCE);
                self.u32((keys.len() / 3) as u32);
                self.f32s(keys);
            }
            Value::ColorSequence(keys) => {
                self.u8(tag::COLOR_SEQUENCE);
                self.u32((keys.len() / 5) as u32);
                self.f32s(keys);
            }
            Value::Enum(v) => match ty {
                ApiType::Enum(e) => {
                    self.enums.insert(e.clone());
                    self.u8(tag::ENUM);
                    self.string(e.as_bytes());
                    self.u32(*v);
                }
                _ => self.unknown("an enum item of no known enum"),
            },
            Value::Content(Content::Uri(s)) => {
                self.u8(tag::STRING);
                self.string(s);
            }
            Value::Ref(Some(_)) => self.unknown("an Instance outside the file it was kept in"),
            Value::Ref(None) | Value::OptionalCFrame(None) => self.unknown("nil"),
            Value::Content(_) => self.unknown("`Content` other than a URI"),
            Value::Ray(_) => self.unknown("`Ray`"),
            Value::Faces(_) => self.unknown("`Faces`"),
            Value::Axes(_) => self.unknown("`Axes`"),
            Value::Vector3int16(_) => self.unknown("`Vector3int16`"),
            Value::PhysicalProperties { .. } => self.unknown("`PhysicalProperties`"),
            Value::Font { .. } => self.unknown("`Font`"),
            Value::UniqueId(_)
            | Value::Bytecode(_)
            | Value::SecurityCapabilities(_)
            | Value::AssetContentMap(_)
            | Value::Stored(_) => self.unknown("a value no script can make"),
        }
    }
}

/// The attributes a place file holds (`AttributesSerialize`), by the
/// layout in rbx-dom's docs/attributes.md (read 2026-12-15): a u32 count,
/// then each a name (u32 length and bytes), a type byte and its value. A
/// value of a type the stand-in can't make is its name; a blob cut short
/// ends the list where it stops.
fn read_attributes(b: &[u8]) -> Vec<(Vec<u8>, Result<crate::place::Value, &'static str>)> {
    use crate::place::Value;
    struct R<'a>(&'a [u8], usize);
    impl R<'_> {
        fn take(&mut self, n: usize) -> Option<&[u8]> {
            let s = self.0.get(self.1..self.1 + n)?;
            self.1 += n;
            Some(s)
        }
        fn u8(&mut self) -> Option<u8> {
            Some(self.take(1)?[0])
        }
        fn u16(&mut self) -> Option<u16> {
            Some(u16::from_le_bytes(self.take(2)?.try_into().ok()?))
        }
        fn u32(&mut self) -> Option<u32> {
            Some(u32::from_le_bytes(self.take(4)?.try_into().ok()?))
        }
        fn f32(&mut self) -> Option<f32> {
            Some(f32::from_le_bytes(self.take(4)?.try_into().ok()?))
        }
        fn f32s<const N: usize>(&mut self) -> Option<[f32; N]> {
            let mut out = [0.0; N];
            for x in &mut out {
                *x = self.f32()?;
            }
            Some(out)
        }
        fn bytes(&mut self) -> Option<Vec<u8>> {
            let n = self.u32()? as usize;
            Some(self.take(n)?.to_vec())
        }
        fn one(&mut self) -> Option<(Vec<u8>, Result<Value, &'static str>)> {
            let name = self.bytes()?;
            let value = match self.u8()? {
                0x02 => Ok(Value::String(self.bytes()?)),
                0x03 => Ok(Value::Bool(self.u8()? != 0)),
                0x04 => Ok(Value::Int32(self.u32()? as i32)),
                0x05 => Ok(Value::Float32(self.f32()?)),
                0x06 => Ok(Value::Float64(f64::from_le_bytes(
                    self.take(8)?.try_into().ok()?,
                ))),
                0x09 => Ok(Value::UDim(self.f32()?, self.u32()? as i32)),
                0x0A => {
                    let (xs, xo) = (self.f32()?, self.u32()? as i32);
                    let (ys, yo) = (self.f32()?, self.u32()? as i32);
                    Ok(Value::UDim2([xs, ys], [xo, yo]))
                }
                0x0E => Ok(Value::BrickColor(self.u32()?)),
                0x0F => Ok(Value::Color3(self.f32s::<3>()?)),
                0x10 => Ok(Value::Vector2(self.f32s::<2>()?)),
                0x11 => Ok(Value::Vector3(self.f32s::<3>()?)),
                0x14 => {
                    let pos = self.f32s::<3>()?;
                    let id = self.u8()?;
                    if id == 0 {
                        let rot = self.f32s::<9>()?;
                        Ok(Value::CFrame { rot, id, pos })
                    } else {
                        match crate::place::binary::special_rotation(id) {
                            Some(rot) => Ok(Value::CFrame { rot, id, pos }),
                            None => Err("a `CFrame` of a rotation id no file has"),
                        }
                    }
                }
                0x15 => {
                    self.bytes()?;
                    self.u32()?;
                    Err("an `EnumItem`")
                }
                0x17 => {
                    let n = self.u32()? as usize;
                    let mut keys = Vec::new();
                    for _ in 0..n {
                        let [envelope, time, value] = self.f32s::<3>()?;
                        keys.extend([time, value, envelope]);
                    }
                    Ok(Value::NumberSequence(keys))
                }
                0x19 => {
                    let n = self.u32()? as usize;
                    let mut keys = Vec::new();
                    for _ in 0..n {
                        let [_, time, r, g, b] = self.f32s::<5>()?;
                        keys.extend([time, r, g, b, 0.0]);
                    }
                    Ok(Value::ColorSequence(keys))
                }
                0x1B => {
                    let [a, b] = self.f32s::<2>()?;
                    Ok(Value::NumberRange(a, b))
                }
                0x1C => Ok(Value::Rect(self.f32s::<4>()?)),
                0x21 => {
                    self.u16()?;
                    self.u8()?;
                    self.bytes()?;
                    self.bytes()?;
                    Err("a `Font`")
                }
                _ => return None,
            };
            Some((name, value))
        }
    }
    let mut r = R(b, 0);
    let n = r.u32().unwrap_or(0);
    let mut out = Vec::new();
    for _ in 0..n {
        match r.one() {
            Some(one) => out.push(one),
            None => break,
        }
    }
    out
}

/// A Luau string literal of any bytes. A byte escaped by its number takes
/// as few digits as it can: `\0`, unless a digit follows.
fn luau_string(bytes: &[u8]) -> String {
    let mut out = String::from("\"");
    for (i, &b) in bytes.iter().enumerate() {
        match b {
            b'"' => out.push_str("\\\""),
            b'\\' => out.push_str("\\\\"),
            0x20..=0x7e => out.push(b as char),
            _ if bytes.get(i + 1).is_some_and(u8::is_ascii_digit) => {
                out.push_str(&format!("\\{b:03}"))
            }
            _ => out.push_str(&format!("\\{b}")),
        }
    }
    out.push('"');
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The names after `I.` or `S.` in a line, and whether each is called.
    fn names<'a>(line: &'a str, of: &str) -> Vec<(&'a str, bool)> {
        let mut out = Vec::new();
        for (at, _) in line.match_indices(of) {
            let before = line[..at].chars().next_back();
            if before.is_some_and(|c| c.is_alphanumeric() || c == '_' || c == '.') {
                continue;
            }
            let rest = &line[at + of.len()..];
            let end = rest
                .find(|c: char| !c.is_alphanumeric() && c != '_')
                .unwrap_or(rest.len());
            out.push((&rest[..end], rest[end..].starts_with('(')));
        }
        out
    }

    /// The server's files give each other their functions in two tables, `S`
    /// and `S.inside`, which most of them call `I`. Luau looks a name up when
    /// it is called, so a wrong one stops only the test that gets there.
    #[test]
    fn what_one_file_calls_another_gives() {
        let files = [
            ("server", SERVER),
            ("calls", CALLS),
            ("hands", HANDS),
            ("people", PEOPLE),
            ("reach", REACH),
            ("near", NEAR),
            ("env", ENV),
            ("grid", GRID),
            ("body", BODY),
            ("random", crate::random::PLAY),
            ("values", VALUES),
            ("worked", WORKED),
            ("json", JSON),
            ("types", TYPES),
            ("ground", GROUND),
            ("rules", RULES),
            ("limits", LIMITS),
            ("players", PLAYERS),
            ("screen", SCREEN),
            ("letters", LETTERS),
            ("marks", MARKS),
            ("shown", SHOWN),
        ];
        let files = files.map(|(name, text)| (name, text.replace("S.inside.", "I.")));
        let inside = SERVER.split("\nS.inside = {").nth(1).unwrap();
        let inside = inside.split("\n}").next().unwrap();
        let mut wrong = Vec::new();
        for of in ["S.", "I."] {
            let mut given: Vec<&str> = Vec::new();
            for (_, text) in &files {
                for line in text.lines() {
                    let code = line.split("--").next().unwrap();
                    if let Some(name) = code.trim_start().strip_prefix("function ") {
                        given.extend(names(name, of).first().map(|n| n.0));
                    }
                    if let Some((left, _)) = code.split_once(" =") {
                        given.extend(names(left, of).iter().map(|n| n.0));
                    }
                }
            }
            if of == "I." {
                given.extend(inside.split(" =").filter_map(|part| {
                    part.rsplit(|c: char| !c.is_alphanumeric() && c != '_')
                        .next()
                }));
            }
            for (file, text) in &files {
                // In some an `I` is a table of their own.
                if of == "I." && *file != "server" && !text.contains("local I = S.inside") {
                    continue;
                }
                for (n, line) in text.lines().enumerate() {
                    let code = line.split("--").next().unwrap();
                    if code.trim_start().starts_with("function ") {
                        continue;
                    }
                    for (name, called) in names(code, of) {
                        if called && !given.contains(&name) {
                            wrong.push(format!("{file}.luau:{}: {of}{name}", n + 1));
                        }
                    }
                }
            }
        }
        assert!(wrong.is_empty(), "nobody gives:\n{}", wrong.join("\n"));
    }
}

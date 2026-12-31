//! Small tests of single parts. The case tests in cases.rs cover the whole pipe.

use rivet::linemap::LineMap;
use rivet::optimize::Level;
use rivet::source::SourceFile;

#[test]
fn line_map_names_the_rivet_line() {
    let mut map = LineMap::new("main.rivet");
    for line in [0, 1, 3, 0] {
        map.push(line);
    }
    assert_eq!(map.rivet_line(1), None);
    assert_eq!(map.rivet_line(2), Some(1));
    assert_eq!(map.rivet_line(3), Some(3));
    // A Luau line from no Rivet line names the nearest one above.
    assert_eq!(map.rivet_line(4), Some(3));
    assert_eq!(
        map.translate(
            "ServerScriptService.Rivet.main:3: out of coins",
            "ServerScriptService.Rivet.main"
        ),
        "main.rivet:3: out of coins"
    );
    assert_eq!(
        map.to_json(),
        "{\"version\":1,\"source\":\"main.rivet\",\"lines\":[0,1,3,0]}\n"
    );
}

#[test]
fn numbers_are_written_back_exactly() {
    for (rivet, luau) in [
        ("print(0.1)", "print(0.1)"),
        ("print(1_000_000)", "print(1000000)"),
        ("print(-0)", "print(0)"),
        ("print(-0.0)", "print(-0)"),
        ("print(10000000000000000000000)", "print(1e22)"),
        ("print(- -5)", "print(5)"),
        ("print(1 / 0)", "print(1 / 0)"),
    ] {
        let file = SourceFile::new("t.rivet", rivet);
        let out = rivet::compile(&file, Level::O1).unwrap().text;
        let first = out.lines().find(|l| !l.starts_with("--"));
        assert_eq!(first, Some(luau), "{rivet}");
    }
}

/// Git and editors on Windows may end a line with `\r\n`: a string of several
/// lines, such as a map drawn in letters, is the same there.
#[test]
fn a_file_with_windows_line_ends_is_the_same_program() {
    let text = "let n = 3\nlet MAP = \"\"\"\n    #..#\n\n    #{n}#\n      end\n    \"\"\"\nlet NONE = \"\"\"\n    \"\"\"\nprint(\"{MAP}{NONE}\")\n";
    let luau = |text: &str| {
        let file = SourceFile::new("t.rivet", text);
        rivet::compile(&file, Level::O1).unwrap().text
    };
    assert_eq!(luau(text), luau(&text.replace('\n', "\r\n")));
}

#[test]
fn nested_negation_never_writes_a_comment() {
    let file = SourceFile::new("t.rivet", "let a = 5.5\nprint(- -a)\n");
    let out = rivet::compile(&file, Level::O0).unwrap().text;
    assert!(out.contains("print(- -a)"), "{out}");
}

#[test]
fn a_rivet_name_that_is_a_luau_keyword_is_renamed() {
    let file = SourceFile::new(
        "t.rivet",
        "let end = 5\nlet end_ = 1\nlet print = 2\nerror(\"x\")\n",
    );
    let out = rivet::compile(&file, Level::O0).unwrap().text;
    assert!(out.contains("local end__: number = 5"), "{out}");
    assert!(out.contains("local end_: number = 1"), "{out}");
    assert!(out.contains("local print_: number = 2"), "{out}");
}

/// The Luau Rivet writes keeps every name that begins with `rivet`, in any
/// case, for itself (`luau::game_name`): so all its own at the top of a module
/// must begin so, but for Luau's and Roblox's own, which no game name takes.
#[test]
fn every_name_of_the_runtime_begins_with_rivet() {
    let source = ["runtime.rs", "runtime/hidden.rs"].map(|f| {
        std::fs::read_to_string(format!("{}/src/{f}", env!("CARGO_MANIFEST_DIR"))).unwrap()
    });
    let mut other = Vec::new();
    for text in source.join("\n").split("\npub const ").skip(1) {
        // In a block of their own (`luau/wire.rs`, `luau/sending.rs`).
        if text.starts_with("WIRE:") || text.starts_with("SENDING:") {
            continue;
        }
        let luau = text.split_once("r#\"");
        let Some((_, luau)) = luau.or_else(|| text.split_once("r##\"")) else {
            continue;
        };
        for line in luau.split("\"#").next().unwrap().lines() {
            let line = line.strip_prefix("@native ").unwrap_or(line);
            let Some(names) = line.strip_prefix("local ") else {
                continue;
            };
            let names = names.strip_prefix("function ").unwrap_or(names);
            for name in names.split(['=', '(']).next().unwrap().split(',') {
                let name = name.split(':').next().unwrap().trim();
                if !name.to_lowercase().starts_with("rivet")
                    && !["Vector3", "warn", "task", "os"].contains(&name)
                {
                    other.push(name.to_string());
                }
            }
        }
    }
    assert!(other.is_empty(), "{other:?}");
}

/// The names a line of Luau declares: `local function f(`, `local a, b = `.
fn declared(text: &str) -> std::collections::BTreeSet<String> {
    let mut out = std::collections::BTreeSet::new();
    for after in text.split("local ").skip(1) {
        let names = after.strip_prefix("function ").unwrap_or(after);
        for name in names.split(['=', '(', '\n']).next().unwrap().split(',') {
            let name = name.split(':').next().unwrap().trim();
            if name.starts_with("rivet_") && !name.contains(' ') {
                out.insert(name.to_string());
            }
        }
    }
    out
}

/// What random play and the stand-in write around a game's Luau has names of
/// its own. Both once had a `rivet_loops`: every game whose screens follow
/// the clock stopped in random play, and nowhere else.
#[test]
fn what_is_put_around_a_game_takes_no_name_of_the_runtime() {
    let names = |files: &[&str]| {
        let read = |f: &&str| {
            std::fs::read_to_string(format!("{}/src/{f}", env!("CARGO_MANIFEST_DIR"))).unwrap()
        };
        declared(&files.iter().map(read).collect::<String>())
    };
    let runtime = names(&["runtime.rs", "runtime/hidden.rs"]);
    let around = names(&["random.rs", "standin.rs"]);
    assert!(runtime.contains("rivet_loops"), "{runtime:?}");
    assert!(around.contains("rivet_random_loop"), "{around:?}");
    // These they look for in the runtime's text, to change its lines.
    let sought = [
        "rivet_dirty",
        "rivet_mine",
        "rivet_ok",
        "rivet_pick",
        "rivet_sync",
        "rivet_tests",
    ];
    let both: Vec<_> = runtime.intersection(&around).collect();
    assert_eq!(both, sought, "a name in both, or one no longer sought");
}

/// The file language.md's Studio plugin is shown as.
const PLUGIN: &str = "tidy/main.rivet";

/// The built forms in language.md compile, so the sheet never shows a built
/// form the compiler does not read.
#[test]
fn language_md_code_compiles() {
    let sheet =
        std::fs::read_to_string(concat!(env!("CARGO_MANIFEST_DIR"), "/../language.md")).unwrap();
    let built = sheet
        .split("\n## Built\n")
        .nth(1)
        .and_then(|rest| rest.split("\n## Planned\n").next())
        .expect("language.md has a Built section before its Planned one");
    // A block that starts `-- gems.rivet` is that file; the rest is one.
    // Only ```rivet blocks are Rivet: a ```text block shows a command's output.
    let mut code = String::new();
    let mut files: Vec<(String, String)> = Vec::new();
    let mut fence: Option<bool> = None;
    let mut own: Option<usize> = None;
    for line in built.lines() {
        if line.starts_with("```") {
            fence = match fence {
                Some(_) => None,
                None => Some(line == "```rivet"),
            };
            own = None;
        } else if fence == Some(true) {
            let named = line
                .strip_prefix("-- ")
                .filter(|n| n.ends_with(".rivet") && !n.contains(' '));
            // A block that starts `-- tidy/main.rivet` is a Studio plugin,
            // compiled on its own as one.
            if named == Some(PLUGIN) && own.is_none() {
                files.push((PLUGIN.to_string(), String::new()));
                own = Some(files.len() - 1);
                continue;
            }
            if let (Some(name), None) = (named, own)
                && !files.iter().any(|(n, _)| n == name)
            {
                files.push((name.to_string(), String::new()));
                own = Some(files.len() - 1);
                continue;
            }
            let into = match own {
                Some(i) => &mut files[i].1,
                None => &mut code,
            };
            into.push_str(line);
            into.push('\n');
        }
    }
    assert!(!code.is_empty());
    let at = files
        .iter()
        .position(|(n, _)| n == PLUGIN)
        .expect("language.md shows a plugin");
    let plugin = files.remove(at).1;
    // A block that starts `-- vr/main.rivet` is a game of its own, with the
    // blocks named `-- vr/...` after it: one program holding every sample
    // would pass the 200 locals a Luau function keeps.
    let games: Vec<String> = files
        .iter()
        .filter_map(|(name, _)| name.strip_suffix("/main.rivet").map(str::to_string))
        .collect();
    let mut apart: Vec<(String, Vec<(String, String)>)> = Vec::new();
    files.retain(|(name, text)| {
        let Some((game, _)) = name
            .split_once('/')
            .filter(|(g, _)| games.iter().any(|x| x == g))
        else {
            return true;
        };
        match apart.iter_mut().find(|(g, _)| g == game) {
            Some((_, own)) => own.push((name.clone(), text.clone())),
            None => apart.push((game.to_string(), vec![(name.clone(), text.clone())])),
        }
        false
    });
    for (game, mut own) in apart {
        own.sort_by_key(|(name, _)| name != &format!("{game}/main.rivet"));
        for (i, (name, text)) in rivet::framework::FILES.iter().enumerate() {
            own.insert(i, (name.to_string(), text.to_string()));
        }
        let file = SourceFile::join(own);
        if let Err(d) = rivet::compile(&file, Level::O1) {
            panic!("{}", rivet::diag::render_all(&d, &file));
        }
    }
    let mut file = SourceFile::new("main.rivet", plugin);
    file.packages = Some(std::sync::Arc::new(rivet::roblox::Packages {
        plugin: true,
        ..Default::default()
    }));
    if let Err(d) = rivet::compile(&file, Level::O1) {
        panic!("{}", rivet::diag::render_all(&d, &file));
    }
    files.push(("language.md".to_string(), code));
    // `use rivet.note` reads Rivet's framework, as a game's loader adds it.
    for (i, (name, text)) in rivet::framework::FILES.iter().enumerate() {
        files.insert(i, (name.to_string(), text.to_string()));
    }
    let mut file = SourceFile::join(files);
    // `use astar` is game 13's package, as `rivet add` left it there;
    // `signal`, `numbers` and `events` are tests/cases/kits'.
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("..");
    let read = |game: &str| {
        let installed = rivet::packages::installed(&root.join(game)).unwrap();
        rivet::project::luau_packages(&installed).unwrap().unwrap()
    };
    let (hedge, kits) = (read("examples/hedge"), read("tests/cases/kits"));
    let mut both = (*hedge).clone();
    both.luau.extend(kits.luau.iter().cloned());
    both.key.push_str(&kits.key);
    file.packages = Some(std::sync::Arc::new(both));
    // `use "@game/ReplicatedStorage/Pets"` reads the Luau of tests/cases/luau-types.
    file.dir = Some(root.join("tests/cases/luau-types"));
    if let Err(d) = rivet::compile(&file, Level::O1) {
        panic!("{}", rivet::diag::render_all(&d, &file));
    }
}

/// Roblox's API file reads, and holds what game 1 uses.
#[test]
fn roblox_api_reads() {
    use rivet::roblox::{ApiType, Member, api};
    let api = api();
    let part = api.class("Part").unwrap();
    let base = api.class("BasePart").unwrap();
    assert!(api.classes[part].creatable);
    assert!(api.is_a(part, base));
    assert!(api.classes[api.class("Players").unwrap()].service);
    assert!(matches!(
        api.member(part, "Touched"),
        Some((_, Member::Event(p))) if p[0].ty == ApiType::Named("BasePart".into())
    ));
    assert!(matches!(
        api.member(part, "Parent"),
        Some((
            _,
            Member::Prop {
                ty: ApiType::Optional(_),
                readonly: false
            }
        ))
    ));
    assert!(
        api.enums[api.enum_index["PartType"]]
            .items
            .iter()
            .any(|(n, _)| n == "Cylinder")
    );
    let v3 = &api.datatypes[api.datatype_index["Vector3"]];
    assert!(
        v3.constructors
            .iter()
            .any(|(n, s)| n == "new" && s.params.len() == 3)
    );
    let math = &api.libraries[api.library_index["math"]];
    assert_eq!(
        math.functions.iter().filter(|(n, _)| n == "random").count(),
        3
    );
    assert!(api.source.starts_with("Roblox 0."), "{}", api.source);
}

/// The place's baseplate has its top at y = 0. A place file puts a part where
/// its CFrame says; a Position there does not load, which left the baseplate
/// at y = 0 with game 1's coins inside it.
#[test]
fn baseplate_top_is_at_zero() {
    use rivet::place::{Dom, Value};
    let dom = Dom::read(&rivet::project::baseplate().write().unwrap()).unwrap();
    let ws = dom.child_of_class(None, "Workspace").unwrap();
    let part = &dom.instances[dom.child(Some(ws), "Baseplate").unwrap()];
    assert_eq!(part.get("size"), Some(&Value::Vector3([2048., 16., 2048.])));
    let Some(Value::CFrame { pos, .. }) = part.get("CFrame") else {
        panic!("no CFrame")
    };
    assert_eq!(pos, &[0., -8., 0.]);
    assert!(part.get("Position").is_none());
}

/// Signals wait for the end of what runs, as the language promises. A place
/// file that doesn't say so gets signals that run at once.
#[test]
fn a_bare_place_has_deferred_signals() {
    use rivet::place::{Dom, Value};
    let dom = Dom::read(&rivet::project::baseplate().write().unwrap()).unwrap();
    let workspace = &dom.instances[dom.child_of_class(None, "Workspace").unwrap()];
    assert_eq!(workspace.get("SignalBehavior2"), Some(&Value::Enum(2)));
}

/// A place made without a template says how it is lit, as the owner's does:
/// without that, nothing in it threw a shadow, and its sun had a quarter of
/// the light.
#[test]
fn a_bare_place_says_how_it_is_lit() {
    use rivet::place::{Dom, Value};
    let dom = Dom::read(&rivet::project::baseplate().write().unwrap()).unwrap();
    let lighting = &dom.instances[dom.child_of_class(None, "Lighting").unwrap()];
    assert_eq!(lighting.get("LightingStyle"), Some(&Value::Enum(0)));
    assert_eq!(
        lighting.get("PrioritizeLightingQuality"),
        Some(&Value::Bool(true))
    );
    assert_eq!(lighting.get("Technology"), Some(&Value::Enum(3)));
    assert_eq!(lighting.get("Brightness"), Some(&Value::Float32(4.)));
    assert_eq!(
        lighting.get("EnvironmentDiffuseScale"),
        Some(&Value::Float32(1.))
    );
}

#[test]
fn archive_hashes_match_their_published_values() {
    use rivet::archive::{blake3, crc32, hex, sha256};
    assert_eq!(crc32(b"123456789"), 0xCBF4_3926);
    assert_eq!(
        hex(&sha256(b"")),
        "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
    );
    assert_eq!(
        hex(&sha256(b"abc")),
        "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
    );
    assert_eq!(
        hex(&sha256(&[b'a'; 1_000_000])),
        "cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0"
    );
    // BLAKE3's own test vectors (test_vectors/test_vectors.json in its
    // repository): the input is 0, 1, ..., 250, 0, 1, ... of each length.
    for (len, hash) in [
        (
            0,
            "af1349b9f5f9a1a6a0404dea36dcc9499bcb25c9adc112b7cc9a93cae41f3262",
        ),
        (
            1,
            "2d3adedff11b61f14c886e35afa036736dcd87a74d27b5c1510225d0f592e213",
        ),
        (
            64,
            "4eed7141ea4a5cd4b788606bd23f46e212af9cacebacdc7d1f4c6dc7f2511b98",
        ),
        (
            1023,
            "10108970eeda3eb932baac1428c7a2163b0e924c9a9e25b35bba72b28f70bd11",
        ),
        (
            1024,
            "42214739f095a406f3fc83deb889744ac00df831c10daa55189b5d121c855af7",
        ),
        (
            1025,
            "d00278ae47eb27b34faecf67b4fe263f82d5412916c1ffd97c8cb7fb814b8444",
        ),
        (
            2049,
            "5f4d72f40d7a5f82b15ca2b2e44b1de3c2ef86c426c95c1af0b6879522563030",
        ),
        (
            3073,
            "7124b49501012f81cc7f11ca069ec9226cecb8a2c850cfe644e327d22d3e1cd3",
        ),
        (
            8193,
            "bab6c09cb8ce8cf459261398d2e7aef35700bf488116ceb94a36d0f5f1b7bc3b",
        ),
        (
            16384,
            "f875d6646de28985646f34ee13be9a576fd515f76b5b0a26bb324735041ddde4",
        ),
        (
            31744,
            "62b6960e1a44bcc1eb1a611a8d6235b6b4b78f32e7abc4fb4c6cdcce94895c47",
        ),
        (
            102400,
            "bc3e3d41a1146b069abffad3c0d44860cf664390afce4d9661f7902e7943e085",
        ),
    ] {
        let input: Vec<u8> = (0..len).map(|i| (i % 251) as u8).collect();
        assert_eq!(hex(&blake3(&input)), hash, "BLAKE3 of {len} bytes");
    }
}

#[test]
fn an_archive_reads_back_what_it_wrote() {
    use rivet::archive::{self, Archive};
    let place = b"<roblox!\x89\xff\r\n\x1a\n0000 a place".to_vec();
    let bytes = Archive::new(place.clone()).write().unwrap();
    assert!(archive::is_archive(&bytes));
    assert!(!archive::is_archive(&place));
    let read = archive::read(&bytes).unwrap();
    assert_eq!(read.place, place);
    assert_eq!(read.place_path, "Place.rbxl");
    // The same place writes the same bytes.
    assert_eq!(read.write().unwrap(), bytes);
}

#[test]
fn an_archive_keeps_everything_but_the_place() {
    use rivet::archive::{self, Algorithm};
    // Made by Python's zipfile, not by Rivet: tests/archive/kept.rbx holds a
    // place, a script beside it, an asset, a file outside objects/, and its
    // digests are BLAKE3's (tests/archive/README.md says how it was made).
    let bytes = std::fs::read("tests/archive/kept.rbx").unwrap();
    let mut read = archive::read(&bytes).unwrap();
    assert_eq!(read.algorithm, Algorithm::Blake3_128);
    assert_eq!(read.place, b"<roblox!old place");
    read.place = b"<roblox!new place".to_vec();
    let again = archive::read(&read.write().unwrap()).unwrap();
    assert_eq!(again.place, b"<roblox!new place");
    let text = String::from_utf8_lossy(&read.write().unwrap()).into_owned();
    assert!(text.contains(r#""path":"Scripts/Main.luau""#));
    assert!(text.contains(r#""asset":{"id":1818,"version":3}"#));
    assert!(text.contains("notes/readme.txt"));
    assert!(text.contains("print('kept')"));
    assert!(!text.contains("old place"));
}

#[test]
fn a_broken_archive_says_what_is_wrong() {
    use rivet::archive;
    for (file, error) in [
        ("compressed.rbx", "is compressed"),
        ("wrong-digest.rbx", "does not match its sha-256 digest"),
        ("dot-dot.rbx", "is not a valid path"),
        ("no-header.rbx", "must start with the header"),
        ("model.rbx", "holds a model, not a place"),
    ] {
        let bytes = std::fs::read(format!("tests/archive/{file}")).unwrap();
        let err = archive::read(&bytes).unwrap_err();
        assert!(err.contains(error), "{file}: {err}");
    }
    assert!(archive::read(b"PK\x03\x04 cut off").is_err());
}

/// `rivet profile` names game 2's handler, its step and a press's handler in Rivet,
/// from a Script Profiler export in the form Roblox's docs give
/// (create.roblox.com, studio/optimization/scriptprofiler, read 2026-12-14),
/// and from a `luau --profile` dump.
#[test]
fn a_profile_names_rivet_handlers_and_functions() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../examples/wave-defense");
    let file = rivet::project::load(&root).unwrap();
    let sides = rivet::compile_sides(&file, Level::O1).unwrap();
    let server = &sides.server;
    let at = |name: &str| {
        server
            .functions
            .iter()
            .find(|(_, n)| n.starts_with(name))
            .unwrap_or_else(|| panic!("no {name} in {:?}", server.functions))
            .0
    };
    let (beat, step, press) = (
        at("the `on` at main.rivet:379"),
        at("step"),
        at("the `on` at main.rivet:396"),
    );
    let src = "ServerScriptService.Rivet.main";
    // Heartbeat → the handler (10 ms, 2 by itself) → step (8 ms); and a
    // press's handler, 1 ms; 1 ms of another script.
    let json = format!(
        r#"{{"Version":2,"SessionStartTime":1,"SessionEndTime":2,
        "Categories":[{{"Name":"Heartbeat","NodeId":1}}],
        "Nodes":[
          {{"TotalDuration":12000,"FunctionIds":[1,3,4],"NodeIds":[2,4,5]}},
          {{"TotalDuration":10000,"FunctionIds":[2],"NodeIds":[3]}},
          {{"TotalDuration":8000}},
          {{"TotalDuration":1000}},
          {{"TotalDuration":1000}}
        ],
        "Functions":[
          {{"Source":"{src}","Line":{beat},"TotalDuration":10000}},
          {{"Source":"{src}","Name":"step","Line":{step},"TotalDuration":8000}},
          {{"Source":"{src}","Line":{press},"TotalDuration":1000}},
          {{"Source":"Workspace.Other","Name":"spin","Line":3,"TotalDuration":1000}}
        ]}}"#
    );
    let modules = [rivet::profile::Module {
        luau: server,
        ends: &[".Rivet.main"],
    }];
    let report = rivet::profile::report(&rivet::profile::read(&json).unwrap(), &modules);
    assert_eq!(
        report,
        "12.0 ms profiled by Studio's Script Profiler\n   all   self\n \
         83.3%  16.7%  the `on` at main.rivet:379\n \
         66.7%  66.7%  step, main.rivet:190\n  \
         8.3%   8.3%  the `on` at main.rivet:396\n         \
         8.3%  outside Rivet's scripts: Roblox, other scripts and the profiler\n"
    );
    let dump = format!(
        "800 x/main.luau,step,{step};x/main.luau,,{beat};x/main.luau,,1\n200 x/main.luau,,{beat};x/main.luau,,1\n"
    );
    let modules = [rivet::profile::Module {
        luau: server,
        ends: &["main.luau"],
    }];
    let report = rivet::profile::report(&rivet::profile::read(&dump).unwrap(), &modules);
    assert!(
        report.contains(" 80.0%  80.0%  step, main.rivet:190\n"),
        "{report}"
    );
    assert!(
        report.contains("100.0%  20.0%  the `on` at main.rivet:379\n"),
        "{report}"
    );
}

#[test]
fn the_framework_is_read_where_a_game_uses_it() {
    let load = |files: &[(&str, &str)]| {
        rivet::project::load_files(
            files
                .iter()
                .map(|(n, t)| (n.to_string(), t.to_string()))
                .collect(),
        )
    };
    let used = load(&[("main.rivet", "use rivet.note.{tell}\n")]).unwrap();
    assert!(used.parts.iter().any(|p| p.name == "rivet/note.rivet"));
    assert!(!used.parts.iter().any(|p| p.name == "rivet/round.rivet"));
    let error = |files: &[(&str, &str)]| match load(files) {
        Ok(_) => panic!("{files:?} loads"),
        Err(e) => e.render(),
    };
    let missing = error(&[("main.rivet", "use rivet.notes.{tell}\n")]);
    assert!(
        missing.contains(
            "Rivet's framework has no `rivet.notes`, and the nearest is `rivet.note`. `rivet doc rivet` lists what it has"
        ),
        "{missing}"
    );
    let missing = error(&[("main.rivet", "use rivet.leaderboards.{board}\n")]);
    assert!(
        missing.contains("has no `rivet.leaderboards`. `rivet doc rivet` lists"),
        "{missing}"
    );
    let taken = error(&[
        ("main.rivet", "print(1)\n"),
        ("rivet/a.rivet", "print(2)\n"),
    ]);
    assert!(
        taken.contains("`rivet` is the name of Rivet's own framework"),
        "{taken}"
    );
}

/// A remote only tests call is in neither side of the live game, nor what
/// alone calls it; one the game calls too stays.
#[test]
fn a_remote_only_tests_call_is_not_in_the_live_game() {
    let path =
        std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../tests/cases/test-remotes.rivet");
    let file = SourceFile::new("test-remotes.rivet", std::fs::read_to_string(path).unwrap());
    for level in [Level::O0, Level::O1] {
        let sides = rivet::compile_sides(&file, level).unwrap();
        for text in [&sides.server.text, &sides.client.unwrap().text] {
            assert!(text.contains("remote_buy") && text.contains("remote_show_coins"));
            for gone in ["ask_told", "ask_all", "remote_tell", "answer("] {
                assert!(!text.contains(gone), "`{gone}` at {}", level.name());
            }
        }
        let tested = rivet::played_tests(&file, level, None).unwrap().unwrap();
        assert!(tested.client.unwrap().text.contains("ask_told"));
    }
}

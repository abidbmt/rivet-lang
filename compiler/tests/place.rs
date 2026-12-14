//! Place files and `rivet dev`: Rivet's own reader and writer of Roblox's
//! binary format, its LZ4 and Zstandard, the folders Studio syncs, and the
//! watch loop end to end.

use std::path::{Path, PathBuf};

use rivet::place::{Content, Dom, Instance, Value, lz4, zstd};

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

/// Bytes that look like many kinds of file: text, runs, noise.
fn samples() -> Vec<Vec<u8>> {
    let mut seed = 0x2545_F491_4F6C_DD1Du64;
    let mut noise = |n: usize| -> Vec<u8> {
        (0..n)
            .map(|_| {
                seed ^= seed << 13;
                seed ^= seed >> 7;
                seed ^= seed << 17;
                seed as u8
            })
            .collect()
    };
    let text = std::fs::read(root().join("language.md")).unwrap();
    vec![
        Vec::new(),
        b"a".to_vec(),
        b"abcdefghijkl".to_vec(),
        vec![7; 100_000],
        noise(5_000),
        text.clone(),
        [text.clone(), noise(3_000), text].concat(),
        (0..70_000u64).map(|i| (i * i % 251) as u8).collect(),
    ]
}

#[test]
fn lz4_round_trips() {
    for s in samples() {
        let packed = lz4::compress(&s);
        assert_eq!(lz4::decompress(&packed, s.len()).unwrap(), s);
    }
    // A run compresses: a match may overlap what it writes.
    assert!(lz4::compress(&[7; 100_000]).len() < 500);
}

/// Frames made by the zstd library 1.5.6 (through python-zstandard 0.23.0)
/// from the `.raw` files beside them: levels from -5 to 19, with and without
/// a checksum and a size, and one written in many pieces.
#[test]
fn zstd_reads_what_zstd_wrote() {
    let dir = root().join("compiler/tests/zstd");
    let mut count = 0;
    for entry in std::fs::read_dir(&dir).unwrap() {
        let path = entry.unwrap().path();
        if path.extension().is_some_and(|x| x == "zst") {
            let raw = std::fs::read(path.with_extension("raw")).unwrap();
            let got = zstd::decompress(&std::fs::read(&path).unwrap())
                .unwrap_or_else(|e| panic!("{}: {e}", path.display()));
            assert!(got == raw, "{} decompressed wrongly", path.display());
            count += 1;
        }
    }
    assert!(count >= 4, "only {count} frames in {}", dir.display());
}

/// Hundreds more frames, from any folder of `x.raw` beside `x.zst`: set
/// RIVET_ZSTD_CASES to one to run it.
#[test]
fn zstd_reads_a_folder_of_frames() {
    let Some(dir) = std::env::var_os("RIVET_ZSTD_CASES") else {
        return;
    };
    let mut count = 0;
    for entry in std::fs::read_dir(dir).unwrap() {
        let path = entry.unwrap().path();
        if path.extension().is_some_and(|x| x == "zst") {
            let raw = std::fs::read(path.with_extension("raw")).unwrap();
            let got = zstd::decompress(&std::fs::read(&path).unwrap())
                .unwrap_or_else(|e| panic!("{}: {e}", path.display()));
            assert!(got == raw, "{} decompressed wrongly", path.display());
            count += 1;
        }
    }
    println!("{count} frames read");
}

/// A model with a value of every type the format has, written and read
/// back: every value comes back the same, bit for bit.
#[test]
fn every_type_round_trips() {
    let mut dom = Dom::default();
    dom.shared.push(([1; 16], b"shared text".to_vec()));
    let folder = dom.add(Instance::new("Folder", "All"), None);
    let rot = [0.36, 0.48, -0.8, -0.8, 0.6, 0.0, 0.48, 0.64, 0.6];
    let values = |i: usize, target: usize| -> Vec<(&'static str, Value)> {
        let f = i as f32;
        vec![
            ("S", Value::String(format!("text {i}").into_bytes())),
            ("B", Value::Bool(i.is_multiple_of(2))),
            ("I", Value::Int32(-7 * i as i32)),
            ("F", Value::Float32(-0.15625 * f)),
            ("D", Value::Float64(1e300 / (i as f64 + 1.0))),
            ("U", Value::UDim(0.5, -30)),
            ("U2", Value::UDim2([0.75, -1.5], [-30, 60])),
            ("R", Value::Ray([1., 2., 3., f, 5., 6.])),
            ("Fa", Value::Faces(0b100110)),
            ("Ax", Value::Axes(0b101)),
            ("Bc", Value::BrickColor(1004 + i as u32)),
            ("C", Value::Color3([1.0, 180. / 255., 20. / 255.])),
            ("V2", Value::Vector2([-100.8, 200.55])),
            ("V3", Value::Vector3([1., -2., f])),
            (
                "Cf",
                if i == 0 {
                    Value::CFrame {
                        rot,
                        id: 0,
                        pos: [4., 5., 6.],
                    }
                } else {
                    Value::CFrame {
                        rot: [0., -1., 0., 1., 0., 0., 0., 0., 1.],
                        id: 0x0a,
                        pos: [1., 2., 3.],
                    }
                },
            ),
            ("E", Value::Enum(3 + i as u32)),
            ("Rf", Value::Ref(if i == 0 { Some(target) } else { None })),
            ("V3i", Value::Vector3int16([1, -2, i16::MIN])),
            (
                "Ns",
                Value::NumberSequence(vec![0., 0., 0., 0.5, 1., 0., 1., 1., 0.5]),
            ),
            (
                "Cs",
                Value::ColorSequence(vec![0., 1., 1., 1., 0., 1., 0., 0., 1., 0.]),
            ),
            ("Nr", Value::NumberRange(0., 0.5)),
            ("Re", Value::Rect([-1., -10., 8., 9.])),
            (
                "Pp",
                if i == 0 {
                    Value::PhysicalProperties {
                        flags: 0,
                        values: vec![],
                    }
                } else {
                    Value::PhysicalProperties {
                        flags: 3,
                        values: vec![0.25, 0.5, 0.125, 1., 0.25, 0.5],
                    }
                },
            ),
            ("C8", Value::Color3uint8([0, 255, 63 + i as u8])),
            ("L", Value::Int64(i64::MIN + i as i64)),
            ("Ss", Value::SharedString(0)),
            ("By", Value::Bytecode(vec![0, 1, 2, i as u8])),
            (
                "Oc",
                Value::OptionalCFrame((i == 1).then_some((rot, 0, [7., 8., 9.]))),
            ),
            ("Id", Value::UniqueId([i as u8; 16])),
            (
                "Fo",
                Value::Font {
                    family: b"rbxasset://fonts/families/GothamSSm.json".to_vec(),
                    weight: 700,
                    style: i as u8,
                    cached: Vec::new(),
                },
            ),
            ("Sc", Value::SecurityCapabilities(-(i as i64) - 1)),
            (
                "Co",
                Value::Content(match i {
                    0 => Content::Uri(b"rbxassetid://1".to_vec()),
                    1 => Content::Object(Some(target)),
                    _ => Content::None,
                }),
            ),
            (
                "Ac",
                Value::AssetContentMap(vec![2, 0, 0, 0, 0, 0, 0, 0, 0]),
            ),
            ("St", Value::Stored(vec![1; 25])),
        ]
    };
    let target = dom.add(Instance::new("Part", "Target"), Some(folder));
    for i in 0..3 {
        let mut inst = Instance::new("Thing", &format!("thing {i}"));
        for (name, v) in values(i, target) {
            inst.set(name, v);
        }
        dom.add(inst, Some(folder));
    }
    let bytes = dom.write().unwrap();
    let back = Dom::read(&bytes).unwrap();
    assert_eq!(back.dump(), dom.dump());
    let things: Vec<&Instance> = back
        .instances
        .iter()
        .filter(|i| i.class == "Thing")
        .collect();
    for (i, thing) in things.iter().enumerate() {
        let target = back
            .instances
            .iter()
            .position(|x| x.name() == "Target")
            .unwrap();
        for (name, v) in values(i, target) {
            assert_eq!(thing.get(name), Some(&v), "thing {i}'s {name}");
        }
    }
    // Written again, the bytes are the same.
    assert_eq!(back.write().unwrap(), bytes);
}

/// A property only some instances of a class set: the others give the
/// type's plain value, and Roblox's default where that differs.
#[test]
fn a_missing_property_takes_its_default() {
    let mut dom = Dom::default();
    let mut a = Instance::new("ModuleScript", "a");
    a.set("SourceAssetId", Value::Int64(5));
    a.set("Tags", Value::SharedString(0));
    dom.shared.push(([0; 16], b"tag".to_vec()));
    dom.add(a, None);
    dom.add(Instance::new("ModuleScript", "b"), None);
    let back = Dom::read(&dom.write().unwrap()).unwrap();
    let b = back.instances.iter().find(|i| i.name() == "b").unwrap();
    assert_eq!(b.get("SourceAssetId"), Some(&Value::Int64(-1)));
    let Some(Value::SharedString(s)) = b.get("Tags") else {
        panic!()
    };
    assert_eq!(back.shared[*s].1, b"");
}

/// The tree Studio's Script Sync makes of a folder, by its naming rules
/// (create.roblox.com/docs/scripting/sync, updated 2026-12-11): class, path
/// and source of each script, and each folder, sorted. A folder holding
/// `init.luau` is a ModuleScript with children.
fn synced(folder: &Path) -> Vec<(String, String, Vec<u8>)> {
    let mut out = Vec::new();
    synced_into(folder, "", &mut out);
    out.sort();
    out
}

fn synced_into(folder: &Path, at: &str, out: &mut Vec<(String, String, Vec<u8>)>) {
    for entry in std::fs::read_dir(folder).unwrap() {
        let path = entry.unwrap().path();
        let file = path.file_name().unwrap().to_string_lossy().into_owned();
        if path.is_dir() {
            let inside = format!("{at}{file}/");
            match std::fs::read(path.join("init.luau")) {
                Ok(source) => out.push(("ModuleScript".into(), format!("{at}{file}"), source)),
                Err(_) => out.push(("Folder".into(), format!("{at}{file}"), Vec::new())),
            }
            synced_into(&path, &inside, out);
            continue;
        }
        if file == "init.luau" && !at.is_empty() {
            continue;
        }
        let (name, class) = if let Some(n) = file.strip_suffix(".legacy.luau") {
            (n, "Script")
        } else if let Some(n) = file.strip_suffix(".local.luau") {
            (n, "LocalScript")
        } else if let Some(n) = file.strip_suffix(".luau") {
            assert!(
                !n.contains('.'),
                "{file}: Script Sync would read another kind"
            );
            (n, "ModuleScript")
        } else {
            panic!("{file}: Script Sync leaves it out");
        };
        out.push((
            class.into(),
            format!("{at}{name}"),
            std::fs::read(&path).unwrap(),
        ));
    }
}

fn folder_of(dom: &Dom, i: usize) -> Vec<(String, String, Vec<u8>)> {
    let mut out = Vec::new();
    folder_into(dom, i, "", &mut out);
    out.sort();
    out
}

fn folder_into(dom: &Dom, i: usize, at: &str, out: &mut Vec<(String, String, Vec<u8>)>) {
    for &c in &dom.instances[i].children {
        let inst = &dom.instances[c];
        let source = match inst.get("Source") {
            Some(Value::String(source)) => source.clone(),
            _ => Vec::new(),
        };
        out.push((inst.class.clone(), format!("{at}{}", inst.name()), source));
        folder_into(dom, c, &format!("{at}{}/", inst.name()), out);
    }
}

/// Every example: the scripts Studio syncs from `build/studio/` are the
/// scripts `rivet place` puts in the place, class, name and text.
#[test]
fn studio_folders_hold_what_the_place_holds() {
    let examples = root().join("examples");
    let mut names: Vec<PathBuf> = std::fs::read_dir(&examples)
        .unwrap()
        .map(|e| e.unwrap().path())
        .filter(|p| p.join("main.rivet").exists())
        .collect();
    names.sort();
    assert!(names.len() >= 11);
    for game in names {
        let tmp = std::env::temp_dir().join(format!(
            "rivet-place-{}-{}",
            std::process::id(),
            game.file_name().unwrap().to_string_lossy()
        ));
        let _ = std::fs::remove_dir_all(&tmp);
        copy(&game, &tmp);
        let out = rivet::project::place(&tmp, rivet::optimize::Level::O1, None, false)
            .unwrap_or_else(|e| panic!("{}: {e}", game.display()));
        let place = Dom::read(&std::fs::read(&out.place).unwrap()).unwrap();
        let sss = place.child_of_class(None, "ServerScriptService").unwrap();
        let server = place.child(Some(sss), "Rivet").unwrap();
        let build = tmp.join("build");
        assert_eq!(
            synced(&build.join("studio/server")),
            folder_of(&place, server)
        );
        let client = place
            .child_of_class(None, "StarterPlayer")
            .and_then(|p| place.child_of_class(Some(p), "StarterPlayerScripts"))
            .and_then(|s| place.child(Some(s), "Rivet"));
        match client {
            Some(c) => assert_eq!(synced(&build.join("studio/client")), folder_of(&place, c)),
            None => assert!(!build.join("studio/client").exists()),
        }
        // The model is the server's folder alone.
        let model = Dom::read(&std::fs::read(&out.model).unwrap()).unwrap();
        assert_eq!(model.roots.len(), 1);
        assert_eq!(folder_of(&model, model.roots[0]), folder_of(&place, server));
        let _ = std::fs::remove_dir_all(&tmp);
    }
}

/// A template keeps everything it holds, its authority mode too unless the
/// game's rivet.toml asks for Server Authority, which comes with the five
/// settings it needs; Rivet's folders replace any earlier ones.
#[test]
fn a_template_keeps_its_place() {
    let tmp = std::env::temp_dir().join(format!("rivet-template-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&tmp);
    copy(&root().join("examples/harbor"), &tmp);
    // A template with a world of its own and an earlier build in it.
    let mut template = Dom::default();
    let ws = template.service("Workspace");
    template.instances[ws].set("AuthorityMode", Value::Enum(1));
    template.instances[ws].set("SignalBehavior2", Value::Enum(1));
    template.instances[ws].set("Gravity", Value::Float32(50.));
    let mut tower = Instance::new("Part", "Tower");
    tower.set("size", Value::Vector3([4., 40., 4.]));
    let tower = template.add(tower, Some(ws));
    let mut pointer = Instance::new("ObjectValue", "Points");
    pointer.set("Value", Value::Ref(Some(tower)));
    template.add(pointer, Some(ws));
    let sss = template.service("ServerScriptService");
    let old = template.add(Instance::new("Folder", "Rivet"), Some(sss));
    let mut stale = Instance::new("ModuleScript", "main");
    stale.set("Source", Value::String(b"error('old')".to_vec()));
    template.add(stale, Some(old));
    let path = tmp.join("template.rbxl");
    std::fs::write(&path, template.write().unwrap()).unwrap();

    let out = rivet::project::place(&tmp, rivet::optimize::Level::O1, Some(&path), false).unwrap();
    let place = Dom::read(&std::fs::read(&out.place).unwrap()).unwrap();
    let ws = place.child_of_class(None, "Workspace").unwrap();
    let w = &place.instances[ws];
    assert_eq!(w.get("Gravity"), Some(&Value::Float32(50.)));
    assert_eq!(w.get("AuthorityMode"), Some(&Value::Enum(1)));
    assert_eq!(w.get("SignalBehavior2"), Some(&Value::Enum(1)));
    assert_eq!(w.get("StreamingEnabled"), None);
    let tower = place.child(Some(ws), "Tower").unwrap();
    let points = place.child(Some(ws), "Points").unwrap();
    assert_eq!(
        place.instances[points].get("Value"),
        Some(&Value::Ref(Some(tower)))
    );
    let sss = place.child_of_class(None, "ServerScriptService").unwrap();
    let rivets: Vec<usize> = place.instances[sss]
        .children
        .iter()
        .copied()
        .filter(|&c| place.instances[c].name() == "Rivet")
        .collect();
    assert_eq!(rivets.len(), 1);
    let main = place.child(Some(rivets[0]), "main").unwrap();
    let Some(Value::String(src)) = place.instances[main].get("Source") else {
        panic!()
    };
    assert!(!src.starts_with(b"error('old')"));
    let player = place.child_of_class(None, "StarterPlayer").unwrap();
    assert!(place.instances[player].service);
    let _ = std::fs::remove_dir_all(&tmp);
}

/// `[place] authority = "server"` in rivet.toml turns on Server Authority
/// and the five settings it needs; anything else under `[place]` is an error.
#[test]
fn rivet_toml_asks_for_server_authority() {
    let tmp = std::env::temp_dir().join(format!("rivet-authority-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&tmp);
    copy(&root().join("examples/hello"), &tmp);
    let mut template = Dom::default();
    let ws = template.service("Workspace");
    template.instances[ws].set("AuthorityMode", Value::Enum(1));
    template.instances[ws].set("Gravity", Value::Float32(50.));
    let path = tmp.join("template.rbxl");
    std::fs::write(&path, template.write().unwrap()).unwrap();
    std::fs::write(tmp.join("rivet.toml"), "[place]\nauthority = \"server\"\n").unwrap();
    let out = rivet::project::place(&tmp, rivet::optimize::Level::O1, Some(&path), false).unwrap();
    let place = Dom::read(&std::fs::read(&out.place).unwrap()).unwrap();
    let w = &place.instances[place.child_of_class(None, "Workspace").unwrap()];
    assert_eq!(w.get("Gravity"), Some(&Value::Float32(50.)));
    assert_eq!(w.get("AuthorityMode"), Some(&Value::Enum(0)));
    assert_eq!(w.get("SignalBehavior2"), Some(&Value::Enum(2)));
    for rollout in [
        "NextGenerationReplication",
        "PlayerScriptsUseInputActionSystem",
        "UseFixedSimulation",
    ] {
        assert_eq!(w.get(rollout), Some(&Value::Enum(2)), "{rollout}");
    }
    assert_eq!(w.get("StreamingEnabled"), Some(&Value::Bool(true)));
    std::fs::write(tmp.join("rivet.toml"), "[place]\nauthority = \"client\"\n").unwrap();
    let err = rivet::project::place(&tmp, rivet::optimize::Level::O1, Some(&path), false)
        .err()
        .unwrap();
    assert!(
        err.contains("`authority` is \"server\" or \"automatic\""),
        "{err}"
    );
    let _ = std::fs::remove_dir_all(&tmp);
}

/// A source kept outside the place file (type 0x82, as Studio saves a
/// script in an archive) is read back into the place as text, from the
/// object it names; a value Rivet cannot follow is an error, never a script
/// left empty.
#[test]
fn sources_kept_outside_come_back_as_text() {
    let digest = [0xab; 16];
    let source = b"print('kept outside')".to_vec();
    let mut stored = vec![1u8];
    stored.extend_from_slice(&digest);
    stored.extend_from_slice(&(source.len() as u64).to_le_bytes());
    let mut dom = Dom::default();
    let sss = dom.service("ServerScriptService");
    let mut kept = Instance::new("ModuleScript", "Kept");
    kept.set("Source", Value::Stored(stored.clone()));
    let kept = dom.add(kept, Some(sss));
    let back = Dom::read(&dom.write().unwrap()).unwrap();
    let again = back.instances.iter().find(|i| i.name() == "Kept").unwrap();
    assert_eq!(again.get("Source"), Some(&Value::Stored(stored)));

    let hex = rivet::archive::hex(&digest);
    let mut missing = dom.clone();
    let err = rivet::project::inline_sources(&mut missing, |_| None).unwrap_err();
    assert!(err.contains(&hex), "{err}");
    rivet::project::inline_sources(&mut dom, |d| (d == hex).then(|| source.clone())).unwrap();
    assert_eq!(
        dom.instances[kept].get("Source"),
        Some(&Value::String(source))
    );
}

/// A template saved as a Roblox Archive gives an archive, with Rivet's
/// folders in its place.
#[test]
fn an_archive_template_gives_an_archive() {
    let tmp = std::env::temp_dir().join(format!("rivet-archive-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&tmp);
    copy(&root().join("examples/hello"), &tmp);
    let mut template = Dom::default();
    let ws = template.service("Workspace");
    template.add(Instance::new("Part", "Tower"), Some(ws));
    let path = tmp.join("template.rbx");
    let wrapped = rivet::archive::Archive::new(template.write().unwrap());
    std::fs::write(&path, wrapped.write().unwrap()).unwrap();
    let out = rivet::project::place(&tmp, rivet::optimize::Level::O1, Some(&path), false).unwrap();
    assert!(out.place.ends_with("place.rbx"));
    let back = rivet::archive::read(&std::fs::read(&out.place).unwrap()).unwrap();
    let place = Dom::read(&back.place).unwrap();
    let ws = place.child_of_class(None, "Workspace").unwrap();
    assert!(place.child(Some(ws), "Tower").is_some());
    let sss = place.child_of_class(None, "ServerScriptService").unwrap();
    assert!(place.child(Some(sss), "Rivet").is_some());
    let _ = std::fs::remove_dir_all(&tmp);
}

fn copy(from: &Path, to: &Path) {
    std::fs::create_dir_all(to).unwrap();
    for entry in std::fs::read_dir(from).unwrap() {
        let path = entry.unwrap().path();
        let name = path.file_name().unwrap();
        if path.is_dir() {
            if name != "build" {
                copy(&path, &to.join(name));
            }
        } else if path.extension().is_some_and(|x| x == "rivet")
            || name == "rivet.toml"
            || name == "rivet.lock"
            || to.components().any(|c| c.as_os_str() == "packages")
        {
            // The game's files, and its packages as `rivet add` left them.
            std::fs::copy(&path, to.join(name)).unwrap();
        }
    }
}

/// `rivet dev`, run as the owner runs it: it builds, then a save changes
/// the one script it should, a mistake leaves Studio's scripts as they were,
/// and fixing it builds again.
#[test]
fn dev_rebuilds_on_save() {
    use std::io::{BufRead, BufReader};
    use std::process::{Command, Stdio};
    use std::time::{Duration, Instant};

    let top = std::env::temp_dir().join(format!("rivet-dev-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&top);
    let tmp = top.join("beacons");
    copy(&root().join("examples/beacons"), &tmp);
    /// Stops `rivet dev` however the test ends.
    struct Running(std::process::Child);
    impl Drop for Running {
        fn drop(&mut self) {
            let _ = self.0.kill();
            let _ = self.0.wait();
        }
    }
    let mut child = Running(
        Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("dev")
            .arg(&tmp)
            .stdout(Stdio::piped())
            .stderr(Stdio::inherit())
            .spawn()
            .unwrap(),
    );
    let (send, lines) = std::sync::mpsc::channel::<String>();
    let stdout = child.0.stdout.take().unwrap();
    std::thread::spawn(move || {
        for line in BufReader::new(stdout).lines() {
            if send.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    let mut seen = String::new();
    let mut wait_for = |what: &str| {
        let until = Instant::now() + Duration::from_secs(60);
        loop {
            let left = until.saturating_duration_since(Instant::now());
            match lines.recv_timeout(left) {
                Ok(line) => {
                    seen.push_str(&line);
                    seen.push('\n');
                    if line.contains(what) {
                        return line;
                    }
                }
                Err(_) => panic!("no line with `{what}` from rivet dev; it printed:\n{seen}"),
            }
        }
    };
    let main = tmp.join("build/studio/server/main.luau");
    let client = tmp.join("build/studio/client/client.luau");
    wait_for("watching");
    let before = std::fs::read_to_string(&main).unwrap();
    let client_time = std::fs::metadata(&client).unwrap().modified().unwrap();

    // A line changes: only the server's script is written again.
    let arena = tmp.join("arena.rivet");
    let text = std::fs::read_to_string(&arena).unwrap();
    assert!(text.contains("let BASE_X = 130"));
    std::fs::write(
        &arena,
        text.replace("let BASE_X = 130", "let BASE_X = 9371"),
    )
    .unwrap();
    let line = wait_for("built");
    assert!(line.ends_with("studio/server/main.luau changed"), "{line}");
    let after = std::fs::read_to_string(&main).unwrap();
    assert_ne!(before, after);
    assert!(after.contains("9371") && !before.contains("9371"));
    assert_eq!(
        std::fs::metadata(&client).unwrap().modified().unwrap(),
        client_time
    );

    // A mistake: an error, and Studio's scripts stay as they were.
    std::fs::write(&arena, format!("{text}\nlet = 3\n")).unwrap();
    wait_for("not built");
    assert_eq!(std::fs::read_to_string(&main).unwrap(), after);

    // Put back: built again, as it was at first.
    std::fs::write(&arena, &text).unwrap();
    wait_for("built beacons");
    drop(child);
    assert_eq!(std::fs::read_to_string(&main).unwrap(), before);
    let _ = std::fs::remove_dir_all(&top);
}

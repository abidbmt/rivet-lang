//! Place files: Rivet's own reader and writer of Roblox's binary format, its
//! LZ4 and Zstandard, and the build `rivet dev` sends Studio beside the place
//! `rivet place` makes. `tests/sync.rs` runs `rivet dev` end to end.

use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicUsize, Ordering};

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

/// A property only some instances of a class set: the file says nothing of it
/// for the others, and Roblox gives them its default.
#[test]
fn a_missing_property_stays_missing() {
    let mut dom = Dom::default();
    let mut a = Instance::new("ModuleScript", "a");
    a.set("SourceAssetId", Value::Int64(5));
    a.set("Tags", Value::SharedString(0));
    dom.shared.push(([0; 16], b"tag".to_vec()));
    let a_props = a.props.clone();
    dom.add(a, None);
    dom.add(Instance::new("ModuleScript", "b"), None);
    let back = Dom::read(&dom.write().unwrap()).unwrap();
    let of = |name: &str| {
        let i = back.instances.iter().find(|i| i.name() == name);
        i.unwrap().props.clone()
    };
    assert_eq!(of("a"), a_props);
    assert_eq!(of("b"), [("Name".into(), Value::String(b"b".to_vec()))]);
    assert_eq!(back.shared.len(), 1);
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
        let mut source = match inst.get("Source") {
            Some(Value::String(source)) => source.clone(),
            _ => Vec::new(),
        };
        // `rivet dev` sends the start scripts that can restart a playtest.
        if source == rivet::sync::LIVE_START.as_bytes() {
            source = rivet::project::START_SCRIPT.as_bytes().to_vec();
        } else if source == rivet::sync::LIVE_CLIENT_START.as_bytes() {
            source = rivet::project::CLIENT_START_SCRIPT.as_bytes().to_vec();
        }
        out.push((inst.class.clone(), format!("{at}{}", inst.name()), source));
        folder_into(dom, c, &format!("{at}{}/", inst.name()), out);
    }
}

/// Every example: the build `rivet dev` sends Studio holds the folders
/// `rivet place` puts in the place, class, name and text, each in the Folder
/// named for its place in `sync::OWNS`, but for start scripts that can also
/// restart a playtest; and the server's folder, in both, names the game.
#[test]
fn the_sync_holds_what_the_place_holds() {
    let examples = root().join("examples");
    let mut names: Vec<PathBuf> = std::fs::read_dir(&examples)
        .unwrap()
        .map(|e| e.unwrap().path())
        .filter(|p| p.join("main.rivet").exists())
        .filter(|p| !rivet::project::is_plugin(p).unwrap())
        .collect();
    names.sort();
    assert!(names.len() >= 11);
    // On every core.
    let next = AtomicUsize::new(0);
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            s.spawn(|| {
                while let Some(game) = names.get(next.fetch_add(1, Ordering::Relaxed)) {
                    sync_and_place_agree(game);
                }
            });
        }
    });
}

fn sync_and_place_agree(game: &Path) {
    let name = game.file_name().unwrap();
    let base = std::env::temp_dir().join(format!(
        "rivet-place-{}-{}",
        std::process::id(),
        name.to_string_lossy()
    ));
    let _ = std::fs::remove_dir_all(&base);
    let tmp = base.join("examples").join(name);
    copy(game, &tmp);
    // A kit that several games wear lies beside them, in kits/.
    if std::fs::read_to_string(game.join("rivet.toml")).is_ok_and(|t| t.contains("../../kits/")) {
        copy(&root().join("kits"), &base.join("kits"));
    }
    let out = rivet::project::place(&tmp, rivet::optimize::Level::O1, None, false)
        .unwrap_or_else(|e| panic!("{}: {e}", game.display()));
    let place = Dom::read(&std::fs::read(&out.place).unwrap()).unwrap();
    let built = rivet::project::build(&tmp, rivet::optimize::Level::O1).unwrap();
    let sync = Dom::read(&rivet::sync::model(&built.layout).unwrap().bytes).unwrap();
    let sss = place.child_of_class(None, "ServerScriptService").unwrap();
    let server = place.child(Some(sss), "Rivet").unwrap();
    let sent = sync.child(sync.child(None, "1"), "Rivet").unwrap();
    assert_eq!(folder_of(&sync, sent), folder_of(&place, server));
    let named =
        rivet::project::attributes(&[(rivet::project::GAME_ATTRIBUTE, built.layout.name.as_str())]);
    for (dom, folder) in [(&place, server), (&sync, sent)] {
        assert_eq!(
            dom.instances[folder].get("AttributesSerialize"),
            Some(&Value::String(named.clone()))
        );
    }
    let client = place
        .child_of_class(None, "StarterPlayer")
        .and_then(|p| place.child_of_class(Some(p), "StarterPlayerScripts"))
        .and_then(|s| place.child(Some(s), "Rivet"));
    let sent_client = sync
        .child(None, "2")
        .and_then(|w| sync.child(Some(w), "Rivet"));
    match (client, sent_client) {
        (Some(c), Some(s)) => assert_eq!(folder_of(&sync, s), folder_of(&place, c)),
        (None, None) => {}
        _ => panic!(
            "{}: the place and the sync differ on the client",
            game.display()
        ),
    }
    // The model is the server's folder alone.
    let model = Dom::read(&std::fs::read(&out.model).unwrap()).unwrap();
    assert_eq!(model.roots.len(), 1);
    assert_eq!(folder_of(&model, model.roots[0]), folder_of(&place, server));
    let _ = std::fs::remove_dir_all(&base);
}

/// A template keeps everything it holds, its authority mode too unless the
/// game's rivet.toml asks for Server Authority, which comes with the five
/// settings it needs, and but the switch that draws shapes coarse first, which
/// is off in every place; Rivet's folders replace any earlier ones.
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
    template.instances[ws].set("MeshStreamingAndImprovedLods", Value::Enum(2));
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
    assert_eq!(w.get("MeshStreamingAndImprovedLods"), Some(&Value::Enum(1)));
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
        } else {
            std::fs::copy(&path, to.join(name)).unwrap();
        }
    }
}

/// A Studio plugin builds into one model: a Folder named for it, holding the
/// program as the Script `main`, which Studio runs with `plugin` set.
#[test]
fn a_plugin_builds_into_a_model_studio_runs() {
    let tmp = std::env::temp_dir().join(format!("rivet-plugin-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&tmp);
    copy(&root().join("examples/tidy"), &tmp);
    let out = rivet::project::place(&tmp, rivet::optimize::Level::O1, None, false).unwrap();
    assert_eq!(out.place, out.model);
    assert!(out.place.ends_with(rivet::plugin::MODEL));
    let model = Dom::read(&std::fs::read(&out.place).unwrap()).unwrap();
    let folder = model.roots[0];
    assert_eq!(model.instances[folder].class, "Folder");
    let main = model.child(Some(folder), "main").unwrap();
    assert_eq!(model.instances[main].class, "Script");
    let luau = std::fs::read_to_string(tmp.join("build/luau/main.luau")).unwrap();
    assert_eq!(
        model.instances[main].get("Source"),
        Some(&Value::String(luau.into_bytes()))
    );
    assert!(!tmp.join("build/place.rbxl").exists());
    // A template is a place's, which a plugin has none of.
    assert!(
        rivet::project::place(&tmp, rivet::optimize::Level::O1, Some(&out.place), false).is_err()
    );
    let _ = std::fs::remove_dir_all(&tmp);
}

/// A place made with `RIVET_STOPS`, as `tools/still.py` makes it, stands still while the workspace says `Stopped`.
/// No player's place ever asks.
#[test]
fn only_a_place_for_a_picture_can_be_stopped() {
    let dir = std::env::temp_dir().join(format!("rivet-stops-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(
        dir.join("main.rivet"),
        "var n = 0\non RunService.Heartbeat {\n    n += 1\n}\nevery(0.5) {\n    n += 1\n    print(n)\n}\n",
    )
    .unwrap();
    let asks = |stops: bool| {
        let mut build = std::process::Command::new(env!("CARGO_BIN_EXE_rivet"));
        build.arg("build").arg(&dir).env_remove("RIVET_STOPS");
        if stops {
            build.env("RIVET_STOPS", "1");
        }
        let ran = build.output().unwrap();
        assert!(
            ran.status.success(),
            "{}",
            String::from_utf8_lossy(&ran.stderr)
        );
        let luau = std::fs::read_to_string(dir.join("build/luau/main.luau")).unwrap();
        luau.matches("GetAttribute(\"Stopped\")").count()
    };
    // Whoever begins anew, and whoever waits.
    assert_eq!((asks(true), asks(false)), (2, 0));
    std::fs::remove_dir_all(&dir).unwrap();
}

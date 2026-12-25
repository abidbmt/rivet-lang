//! `rivet add` end to end, against a stand-in for Wally's registry on this
//! machine: its index and the ZIP files of each version. The real registry was
//! used for game 12 (decisions.md, 2026-12-14); this keeps it working offline.

use std::collections::HashMap;
use std::io::{BufRead, BufReader, Write};
use std::net::TcpListener;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::{Arc, Mutex};

/// The registry: an index line per version, and a ZIP file per version;
/// and pesde's: an index file per package, and a `.tar.gz` per version.
#[derive(Default)]
struct Registry {
    index: HashMap<String, Vec<String>>,
    zips: HashMap<String, Vec<u8>>,
    pesde_index: HashMap<String, String>,
    tarballs: HashMap<String, Vec<u8>>,
    heard: Vec<String>,
}

impl Registry {
    fn publish(
        &mut self,
        name: &str,
        version: &str,
        deps: &[(&str, &str)],
        files: &[(&str, &str)],
    ) {
        let deps: Vec<String> = deps
            .iter()
            .map(|(alias, spec)| format!("\"{alias}\":\"{spec}\""))
            .collect();
        self.index.entry(name.to_string()).or_default().push(format!(
            "{{\"package\":{{\"name\":\"{name}\",\"version\":\"{version}\",\"realm\":\"shared\"}},\"dependencies\":{{{}}},\"server-dependencies\":{{}}}}",
            deps.join(",")
        ));
        let files: Vec<(&str, &[u8])> = files.iter().map(|(n, t)| (*n, t.as_bytes())).collect();
        self.zips.insert(format!("{name}/{version}"), zip(&files));
    }
}

/// A ZIP file whose entries are stored, as some packages' are.
fn zip(files: &[(&str, &[u8])]) -> Vec<u8> {
    let mut out = Vec::new();
    let mut central = Vec::new();
    for (name, text) in files {
        let at = out.len() as u32;
        let crc = rivet::archive::crc32(text);
        let header = |sig: u32, central: bool| {
            let mut h = Vec::new();
            h.extend_from_slice(&sig.to_le_bytes());
            if central {
                h.extend_from_slice(&20u16.to_le_bytes());
            }
            h.extend_from_slice(&20u16.to_le_bytes());
            h.extend_from_slice(&[0, 0, 0, 0, 0, 0, 0, 0]);
            h.extend_from_slice(&crc.to_le_bytes());
            h.extend_from_slice(&(text.len() as u32).to_le_bytes());
            h.extend_from_slice(&(text.len() as u32).to_le_bytes());
            h.extend_from_slice(&(name.len() as u16).to_le_bytes());
            h.extend_from_slice(&0u16.to_le_bytes());
            if central {
                h.extend_from_slice(&[0; 6]);
                h.extend_from_slice(&0u32.to_le_bytes());
                h.extend_from_slice(&at.to_le_bytes());
            }
            h.extend_from_slice(name.as_bytes());
            h
        };
        out.extend(header(0x0403_4b50, false));
        out.extend_from_slice(text);
        central.extend(header(0x0201_4b50, true));
    }
    let cd_at = out.len() as u32;
    out.extend_from_slice(&central);
    out.extend_from_slice(&0x0605_4b50u32.to_le_bytes());
    out.extend_from_slice(&[0, 0, 0, 0]);
    out.extend_from_slice(&(files.len() as u16).to_le_bytes());
    out.extend_from_slice(&(files.len() as u16).to_le_bytes());
    out.extend_from_slice(&(central.len() as u32).to_le_bytes());
    out.extend_from_slice(&cd_at.to_le_bytes());
    out.extend_from_slice(&0u16.to_le_bytes());
    out
}

/// A stand-in for Wally, answering on a free port until the test ends.
fn stand_in(registry: Arc<Mutex<Registry>>) -> String {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let base = format!("http://{}", listener.local_addr().unwrap());
    std::thread::spawn(move || {
        for stream in listener.incoming() {
            let mut stream = stream.unwrap();
            let mut reader = BufReader::new(stream.try_clone().unwrap());
            let mut first = String::new();
            reader.read_line(&mut first).unwrap();
            let path = first.split_whitespace().nth(1).unwrap_or("").to_string();
            let mut wally_version = String::new();
            loop {
                let mut line = String::new();
                reader.read_line(&mut line).unwrap();
                let line = line.trim_end().to_ascii_lowercase();
                if line.is_empty() {
                    break;
                }
                if let Some(v) = line.strip_prefix("wally-version:") {
                    wally_version = v.trim().to_string();
                }
            }
            let mut r = registry.lock().unwrap();
            r.heard.push(path.clone());
            let mut location = String::new();
            let (status, out) = if path == "/pesde/index/config.toml" {
                let api = format!("{}/pesde/api", base_of(&stream));
                (200, format!("api = \"{api}\"\n").into_bytes())
            } else if let Some(name) = path.strip_prefix("/pesde/index/") {
                match r.pesde_index.get(name) {
                    Some(text) => (200, text.clone().into_bytes()),
                    None => (404, b"404: Not Found".to_vec()),
                }
            } else if let Some(rest) = path.strip_prefix("/pesde/api/v1/packages/") {
                // `scope%2Fname/version/target/archive`: sent on to storage.
                let key = rest.trim_end_matches("/archive").replace("%2F", "/");
                if r.tarballs.contains_key(&key) {
                    location = format!("{}/pesde/files/{key}", base_of(&stream));
                    (307, Vec::new())
                } else {
                    (404, b"{}".to_vec())
                }
            } else if let Some(key) = path.strip_prefix("/pesde/files/") {
                match r.tarballs.get(key) {
                    Some(t) => (200, t.clone()),
                    None => (404, Vec::new()),
                }
            } else if let Some(name) = path.strip_prefix("/index/") {
                match r.index.get(name) {
                    Some(lines) => (200, lines.join("\n").into_bytes()),
                    None => (404, b"404: Not Found".to_vec()),
                }
            } else if let Some(rest) = path.strip_prefix("/v1/package-contents/") {
                match r.zips.get(rest) {
                    // Wally's API turns away a client that names no version.
                    Some(z) if wally_version == "0.3.2" => (200, z.clone()),
                    Some(_) => (400, b"no Wally-Version".to_vec()),
                    None => (404, b"{}".to_vec()),
                }
            } else {
                (404, Vec::new())
            };
            drop(r);
            let location = if location.is_empty() {
                String::new()
            } else {
                format!("Location: {location}\r\n")
            };
            write!(
                stream,
                "HTTP/1.1 {status} X\r\n{location}Content-Length: {}\r\nConnection: close\r\n\r\n",
                out.len()
            )
            .unwrap();
            stream.write_all(&out).unwrap();
        }
    });
    base
}

/// The stand-in's own address, as a client reached it.
fn base_of(stream: &std::net::TcpStream) -> String {
    format!("http://{}", stream.local_addr().unwrap())
}

/// A `.tar.gz` of `files`, its DEFLATE stream in stored blocks.
fn tar_gz(files: &[(&str, &[u8])]) -> Vec<u8> {
    let mut tar = Vec::new();
    for (name, body) in files {
        let mut h = [0u8; 512];
        h[..name.len()].copy_from_slice(name.as_bytes());
        h[100..107].copy_from_slice(b"0000644");
        let size = format!("{:011o}", body.len());
        h[124..135].copy_from_slice(size.as_bytes());
        h[136..147].copy_from_slice(b"00000000000");
        h[156] = b'0';
        h[257..263].copy_from_slice(b"ustar\0");
        h[263..265].copy_from_slice(b"00");
        h[148..156].copy_from_slice(b"        ");
        let sum: u32 = h.iter().map(|&b| b as u32).sum();
        h[148..155].copy_from_slice(format!("{sum:06o}\0").as_bytes());
        tar.extend_from_slice(&h);
        tar.extend_from_slice(body);
        tar.resize(tar.len().div_ceil(512) * 512, 0);
    }
    tar.extend_from_slice(&[0u8; 1024]);
    let mut gz = vec![0x1f, 0x8b, 8, 0, 0, 0, 0, 0, 0, 255];
    let chunks: Vec<&[u8]> = tar.chunks(65535).collect();
    for (i, c) in chunks.iter().enumerate() {
        gz.push(if i + 1 == chunks.len() { 1 } else { 0 });
        gz.extend_from_slice(&(c.len() as u16).to_le_bytes());
        gz.extend_from_slice(&(!(c.len() as u16)).to_le_bytes());
        gz.extend_from_slice(c);
    }
    gz.extend_from_slice(&rivet::archive::crc32(&tar).to_le_bytes());
    gz.extend_from_slice(&(tar.len() as u32).to_le_bytes());
    gz
}

fn rivet(base: &str, args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(args)
        .env("RIVET_WALLY", base)
        .env("RIVET_PESDE", format!("{base}/pesde"))
        .env("NO_PROXY", "127.0.0.1")
        .env("no_proxy", "127.0.0.1")
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    (out.status.success(), text)
}

fn fresh(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("rivet-packages-{}-{name}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

/// What a game's build puts in `ServerScriptService.Rivet.Packages`, as
/// `class name` lines.
fn in_place(game: &Path) -> Vec<String> {
    let built = rivet::project::build(game, rivet::optimize::Level::O1).unwrap();
    let model = rivet::sync::model(&built.layout).unwrap();
    let dom = rivet::place::Dom::read(&model.bytes).unwrap();
    let rivet_folder = dom.child(dom.child(None, "1"), "Rivet").unwrap();
    let packages = dom.child(Some(rivet_folder), "Packages").unwrap();
    dom.instances[packages]
        .children
        .iter()
        .map(|&c| format!("{} {}", dom.instances[c].class, dom.instances[c].name()))
        .collect()
}

fn read(p: &Path) -> String {
    std::fs::read_to_string(p).unwrap_or_else(|e| panic!("{}: {e}", p.display()))
}

const VEC_1: &str = "--!strict
export type Vec = { x: number, y: number }
local Vec = {}
function Vec.add(a: Vec, b: Vec): Vec
\treturn { x = a.x + b.x, y = a.y + b.y }
end
function Vec.length(v: Vec): number
\treturn math.sqrt(v.x * v.x + v.y * v.y)
end
return Vec
";

const PROJECT: &str = r#"{ "name": "vec", "tree": { "$path": "src" } }"#;

#[test]
fn add_a_luau_package_then_a_rivet_one() {
    let registry = Arc::new(Mutex::new(Registry::default()));
    {
        let mut r = registry.lock().unwrap();
        for v in ["1.1.0", "1.2.0"] {
            r.publish(
                "acme/vec",
                v,
                &[],
                &[("default.project.json", PROJECT), ("src/init.luau", VEC_1)],
            );
        }
        r.publish(
            "acme/vec",
            "0.1.4",
            &[],
            &[("default.project.json", PROJECT), ("src/init.luau", VEC_1)],
        );
        // A package that needs the old line of vec, beside the game's new one.
        r.publish(
            "acme/arrows",
            "2.0.0",
            &[("Vec", "acme/vec@0.1.0")],
            &[(
                "init.luau",
                "local Arrows = {}\nfunction Arrows.count(): number\n\treturn 4\nend\nreturn Arrows\n",
            )],
        );
    }
    let base = stand_in(registry.clone());
    let game = fresh("game");
    std::fs::write(
        game.join("main.rivet"),
        "use vec\n\nfn reach(x: number, y: number) -> number {\n    vec.length(vec.add(vec.Vec(x: x, y: y), vec.Vec(x: 0, y: 1)))\n}\n\ntest(\"a package adds\") {\n    expect(reach(3, 3) == 5)\n}\n",
    )
    .unwrap();
    let g = game.to_str().unwrap();

    // No version: the newest, and any later one in its line.
    let (ok, out) = rivet(&base, &["add", g, "acme/vec"]);
    assert!(ok, "{out}");
    assert!(
        out.contains("`use vec`, then vec.add(), vec.length()"),
        "{out}"
    );
    assert!(read(&game.join("rivet.toml")).contains("vec = \"acme/vec@1.2.0\""));
    let lock = read(&game.join("rivet.lock"));
    assert!(
        lock.contains("name = \"acme/vec\"\nversion = \"1.2.0\""),
        "{lock}"
    );
    assert!(
        game.join("packages/_Index/acme_vec@1.2.0/src/init.luau")
            .is_file()
    );

    // The game uses it, and its tests pass off Roblox.
    let (ok, out) = rivet(&base, &["test", g]);
    assert!(ok && out.contains("1 passed"), "{out}");

    // What the checker says when a package is used wrong.
    let main = read(&game.join("main.rivet"));
    for (code, said) in [
        ("use vec.{add}\n", "`vec` is a Luau package, used whole"),
        ("use vec\nlet v = vec.Vec(x: 1)\n", "`vec.Vec` needs `y`"),
        (
            "use vec\nlet v = vec.Vec(x: 1, y: 2, z: 3)\n",
            "`vec.Vec` takes no field `z`",
        ),
        (
            "use vec\nlet n: string = vec.length(vec.Vec(x: 1, y: 2))\n",
            "string",
        ),
        (
            "let n = vec.length(1)\n",
            "`vec` is a package of this game, not used here",
        ),
    ] {
        std::fs::write(game.join("main.rivet"), code).unwrap();
        let (ok, out) = rivet(&base, &["build", g]);
        assert!(!ok && out.contains(said), "{code}\n{out}");
    }
    std::fs::write(game.join("main.rivet"), main).unwrap();

    // A package needing vec 0.1 puts that version beside 1.2.0.
    let (ok, out) = rivet(&base, &["add", g, "acme/arrows@2"]);
    assert!(ok, "{out}");
    let lock = read(&game.join("rivet.lock"));
    assert!(
        lock.contains("version = \"0.1.4\"") && lock.contains("version = \"1.2.0\""),
        "{lock}"
    );
    assert!(game.join("packages/_Index/acme_vec@0.1.4").is_dir());
    assert!(game.join("packages/_Index/acme_vec@1.2.0").is_dir());

    // A newer release doesn't move a locked game; the lock is all a build needs.
    registry.lock().unwrap().publish(
        "acme/vec",
        "1.3.0",
        &[],
        &[("default.project.json", PROJECT), ("src/init.luau", VEC_1)],
    );
    let heard = registry.lock().unwrap().heard.len();
    let (ok, out) = rivet(&base, &["build", g]);
    assert!(ok, "{out}");
    assert_eq!(
        registry.lock().unwrap().heard.len(),
        heard,
        "a locked build asks nothing"
    );
    assert!(read(&game.join("rivet.lock")).contains("version = \"1.2.0\""));
    let packages = in_place(&game);
    assert!(
        packages.contains(&"ModuleScript vec".to_string()),
        "{packages:?}"
    );
    assert!(
        packages.contains(&"ModuleScript arrows".to_string()),
        "{packages:?}"
    );

    // A version whose files changed since the lock is refused.
    std::fs::remove_dir_all(game.join("packages")).unwrap();
    registry.lock().unwrap().publish(
        "acme/vec",
        "1.2.0",
        &[],
        &[
            ("default.project.json", PROJECT),
            ("src/init.luau", "return {}\n"),
        ],
    );
    let (ok, out) = rivet(&base, &["build", g]);
    assert!(!ok && out.contains("acme/vec@1.2.0"), "{out}");
    assert!(!game.join("packages/_Index/acme_vec@1.2.0").exists());

    // A Rivet package, from a folder beside the game.
    let beside = fresh("beside");
    let shapes = beside.join("shapes");
    std::fs::create_dir_all(&shapes).unwrap();
    std::fs::write(
        shapes.join("lib.rivet"),
        "use geo.{times}\n\npub fn area(w: int, h: int) -> int {\n    times(w, h)\n}\n",
    )
    .unwrap();
    std::fs::write(
        shapes.join("geo.rivet"),
        "pub fn times(a: int, b: int) -> int {\n    a * b\n}\n",
    )
    .unwrap();
    let plain = fresh("plain");
    std::fs::write(
        plain.join("main.rivet"),
        "use shapes.{area}\nuse shapes.geo.{times}\n\ntest(\"a Rivet package's functions\") {\n    expect(area(3, 4) == times(2, 6))\n}\n",
    )
    .unwrap();
    let (ok, out) = rivet(
        &base,
        &["add", plain.to_str().unwrap(), shapes.to_str().unwrap()],
    );
    assert!(ok, "{out}");
    assert!(plain.join("packages/shapes/lib.rivet").is_file());
    let (ok, out) = rivet(&base, &["test", plain.to_str().unwrap()]);
    assert!(ok && out.contains("1 passed"), "{out}");

    // Taking a package out.
    let (ok, out) = rivet(&base, &["remove", plain.to_str().unwrap(), "shapes"]);
    assert!(ok, "{out}");
    assert!(!plain.join("packages/shapes").exists());
    for d in [game, beside, plain] {
        let _ = std::fs::remove_dir_all(d);
    }
}

/// A model file of one Part named `name`, as Studio saves one.
fn part_model(name: &str) -> Vec<u8> {
    let mut dom = rivet::place::Dom::default();
    let mut part = rivet::place::Instance::new("Part", name);
    part.set("Anchored", rivet::place::Value::Bool(true));
    dom.add(part, None);
    dom.write().unwrap()
}

#[test]
fn a_package_ships_data_text_and_models() {
    let registry = Arc::new(Mutex::new(Registry::default()));
    {
        let mut r = registry.lock().unwrap();
        let files: Vec<(&str, Vec<u8>)> = vec![
            (
                "init.luau",
                b"local data = require(\"@self/data\")\nlocal limits = require(\"@self/limits\")\nlocal Kit = {}\nfunction Kit.first(): string\n\treturn data.names[1]\nend\nfunction Kit.most(): number\n\treturn limits.round.most\nend\nreturn Kit\n"
                    .to_vec(),
            ),
            (
                "data.json",
                b"{ \"names\": [\"Ana\", \"Bo\"], \"odd key\": null, \"end\": 1.5e2 }".to_vec(),
            ),
            (
                "limits.toml",
                b"[round]\nmost = 3 # players\nname = 'first'\n".to_vec(),
            ),
            ("notes.txt", b"Lamps glow at night.\n".to_vec()),
            ("lamp.rbxm", part_model("Whatever")),
            (
                "sign.rbxmx",
                b"<roblox version=\"4\"><Item class=\"Part\" referent=\"A\"><Properties><string name=\"Name\">Old</string><bool name=\"Anchored\">true</bool></Properties></Item></roblox>"
                    .to_vec(),
            ),
            ("strings.csv", b"Key,en\nhi,Hello\n".to_vec()),
            ("wally.toml", b"[package]\nname = \"acme/kit\"\n".to_vec()),
        ];
        let refs: Vec<(&str, &[u8])> = files.iter().map(|(n, b)| (*n, b.as_slice())).collect();
        r.index.entry("acme/kit".into()).or_default().push(
            "{\"package\":{\"name\":\"acme/kit\",\"version\":\"1.0.0\",\"realm\":\"shared\"},\"dependencies\":{},\"server-dependencies\":{}}".into(),
        );
        r.zips.insert("acme/kit/1.0.0".into(), zip(&refs));
    }
    let base = stand_in(registry);
    let game = fresh("files");
    std::fs::write(
        game.join("main.rivet"),
        "use kit\n\nprint(kit.first())\n\ntest(\"a package reads its own JSON and TOML\") {\n    expect(kit.first() == \"Ana\")\n    expect(kit.most() == 3)\n}\n",
    )
    .unwrap();
    let g = game.to_str().unwrap();
    let (ok, out) = rivet(&base, &["add", g, "acme/kit"]);
    assert!(ok, "{out}");
    assert!(
        out.contains("left out: strings.csv: a localization table"),
        "{out}"
    );
    let (ok, out) = rivet(&base, &["test", g]);
    assert!(ok && out.contains("1 passed"), "{out}");
    let (ok, out) = rivet(&base, &["place", g]);
    assert!(ok, "{out}");
    let model = std::fs::read(game.join("build/rivet.rbxm")).unwrap();
    let dom = rivet::place::Dom::read(&model).unwrap();
    let find = |path: &[&str]| -> usize {
        let mut at = None;
        for p in path {
            at = Some(
                dom.child(at, p)
                    .unwrap_or_else(|| panic!("no {p} in {path:?}:\n{}", dom.dump())),
            );
        }
        at.unwrap()
    };
    let kit = ["Rivet", "Packages", "_Index", "acme_kit@1.0.0", "kit"];
    let at = |last: &str| {
        let mut p = kit.to_vec();
        p.push(last);
        find(&p)
    };
    let data = &dom.instances[at("data")];
    assert_eq!(data.class, "ModuleScript");
    let rivet::place::Value::String(src) = data.get("Source").unwrap() else {
        panic!()
    };
    let src = String::from_utf8_lossy(src);
    assert!(
        src.contains("names = {")
            && src.contains("[\"odd key\"] = nil")
            && src.contains("[\"end\"] = 1.5e2"),
        "{src}"
    );
    assert_eq!(dom.instances[at("limits")].class, "ModuleScript");
    let notes = &dom.instances[at("notes")];
    assert_eq!(notes.class, "StringValue");
    assert_eq!(
        notes.get("Value"),
        Some(&rivet::place::Value::String(
            b"Lamps glow at night.\n".to_vec()
        ))
    );
    // A model's one instance, named for its file.
    for name in ["lamp", "sign"] {
        let m = &dom.instances[at(name)];
        assert_eq!(m.class, "Part");
        assert_eq!(m.get("Anchored"), Some(&rivet::place::Value::Bool(true)));
    }
    assert!(dom.child(Some(find(&kit)), "strings").is_none());
    assert!(dom.child(Some(find(&kit)), "wally").is_none());
    let _ = std::fs::remove_dir_all(game);
}

#[test]
fn a_package_from_pesde() {
    let registry = Arc::new(Mutex::new(Registry::default()));
    {
        let mut r = registry.lock().unwrap();
        r.publish(
            "acme/vec",
            "1.2.0",
            &[],
            &[("default.project.json", PROJECT), ("src/init.luau", VEC_1)],
        );
        r.pesde_index.insert(
            "acme/fmt".into(),
            "[\"0.1.0 roblox\"]\nlicense = \"MIT\"\n\n[\"0.1.0 roblox\".target]\nenvironment = \"roblox\"\nlib = \"src/init.luau\"\nbuild_files = [\"src\"]\n\n[\"0.1.0 roblox\".dependencies]\nVec = [{ wally = \"wally#acme/vec\", version = \"^1.2.0\", index = \"https://github.com/UpliftGames/wally-index\" }, \"standard\"]\nrojo = [{ name = \"pesde/rojo\", version = \"^7\", index = \"https://github.com/pesde-pkg/index\", target = \"lune\" }, \"dev\"]\n\n[\"0.1.0 lune\"]\n[\"0.1.0 lune\".target]\nenvironment = \"lune\"\nlib = \"src/init.luau\"\n"
                .into(),
        );
        let files: Vec<(&str, &[u8])> = vec![
            (
                "pesde.toml",
                b"name = \"acme/fmt\"\nversion = \"0.1.0\"\n[target]\nenvironment = \"roblox\"\nlib = \"src/init.luau\"\nbuild_files = [\"src\"]\n",
            ),
            (
                "src/init.luau",
                b"local Vec = require(\"./roblox_packages/Vec\")\nlocal Fmt = {}\nfunction Fmt.reach(x: number, y: number): string\n\treturn `{Vec.length({ x = x, y = y })} studs`\nend\nreturn Fmt\n",
            ),
            ("README.md", b"# fmt\n"),
            ("tests/fmt.test.luau", b"return nil\n"),
        ];
        r.tarballs
            .insert("acme/fmt/0.1.0/roblox".into(), tar_gz(&files));
    }
    let base = stand_in(registry);
    let game = fresh("pesde");
    std::fs::write(
        game.join("main.rivet"),
        "use fmt\n\nprint(fmt.reach(3, 4))\n\ntest(\"a pesde package and the Wally one it needs\") {\n    expect(fmt.reach(3, 4) == \"5 studs\")\n}\n",
    )
    .unwrap();
    let g = game.to_str().unwrap();
    let (ok, out) = rivet(&base, &["add", g, "pesde:acme/fmt"]);
    assert!(ok, "{out}");
    assert!(out.contains("`use fmt`, then fmt.reach()"), "{out}");
    assert!(
        read(&game.join("rivet.toml")).contains("fmt = \"pesde:acme/fmt@0.1.0\""),
        "{}",
        read(&game.join("rivet.toml"))
    );
    let lock = read(&game.join("rivet.lock"));
    assert!(
        lock.contains("name = \"pesde:acme/fmt\"")
            && lock.contains("dependencies = [\"Vec = acme/vec@1.2.0\"]"),
        "{lock}"
    );
    assert!(
        game.join("packages/_Index/acme+fmt@0.1.0/src/init.luau")
            .is_file()
    );
    let (ok, out) = rivet(&base, &["test", g]);
    assert!(ok && out.contains("1 passed"), "{out}");
    let (ok, out) = rivet(&base, &["place", g]);
    assert!(ok, "{out}");
    let dom =
        rivet::place::Dom::read(&std::fs::read(game.join("build/rivet.rbxm")).unwrap()).unwrap();
    let find = |path: &[&str]| -> Option<usize> {
        let mut at = None;
        for p in path {
            at = Some(dom.child(at, p)?);
        }
        at
    };
    let source = |i: usize| match dom.instances[i].get("Source") {
        Some(rivet::place::Value::String(s)) => String::from_utf8_lossy(s).into_owned(),
        _ => String::new(),
    };
    let top = ["Rivet", "Packages", "_Index", "acme+fmt@0.1.0", "fmt"];
    let src = find(&[&top[..], &["src"]].concat()).unwrap_or_else(|| panic!("{}", dom.dump()));
    assert_eq!(dom.instances[src].class, "ModuleScript");
    let link = find(&[&top[..], &["roblox_packages", "Vec"]].concat())
        .unwrap_or_else(|| panic!("{}", dom.dump()));
    assert!(
        source(link).contains("script.Parent.Parent.Parent.Parent[\"acme_vec@1.2.0\"][\"vec\"]"),
        "{}",
        source(link)
    );
    assert!(find(&[&top[..], &["README"]].concat()).is_none());
    assert!(find(&[&top[..], &["tests"]].concat()).is_none());
    let root = find(&["Rivet", "Packages", "fmt"]).unwrap();
    assert!(
        source(root).contains("script.Parent._Index[\"acme+fmt@0.1.0\"][\"fmt\"][\"src\"]"),
        "{}",
        source(root)
    );
    let _ = std::fs::remove_dir_all(game);
}

#[test]
fn a_rivet_package_with_packages_of_its_own() {
    let registry = Arc::new(Mutex::new(Registry::default()));
    {
        let mut r = registry.lock().unwrap();
        for v in ["0.1.4", "1.2.0"] {
            r.publish(
                "acme/vec",
                v,
                &[],
                &[("default.project.json", PROJECT), ("src/init.luau", VEC_1)],
            );
        }
    }
    let base = stand_in(registry.clone());
    let beside = fresh("nested-beside");
    let shapes = beside.join("shapes");
    std::fs::create_dir_all(&shapes).unwrap();
    std::fs::write(
        shapes.join("lib.rivet"),
        "pub fn area(w: int, h: int) -> int {\n    w * h\n}\n",
    )
    .unwrap();
    // tally names its own packages: vec's old line, and shapes beside it.
    let tally = beside.join("tally");
    std::fs::create_dir_all(&tally).unwrap();
    std::fs::write(
        tally.join("rivet.toml"),
        "[packages]\nvec = \"acme/vec@0.1.4\"\nshapes = \"../shapes\"\n",
    )
    .unwrap();
    std::fs::write(
        tally.join("lib.rivet"),
        "use vec\nuse shapes.{area}\n\npub fn reach(x: number, y: number) -> number {\n    vec.length(vec.Vec(x: x, y: y))\n}\n\npub fn cells(w: int, h: int) -> int {\n    area(w, h)\n}\n",
    )
    .unwrap();
    let game = fresh("nested-game");
    std::fs::write(
        game.join("main.rivet"),
        "use vec\nuse tally.{reach, cells}\nuse shapes.{area}\n\ntest(\"packages that use packages\") {\n    expect(reach(3, 4) == 5)\n    expect(cells(2, 3) == area(3, 2))\n    expect(vec.length(vec.Vec(x: 6, y: 8)) == 10)\n}\n",
    )
    .unwrap();
    let g = game.to_str().unwrap();
    for what in [
        "acme/vec",
        shapes.to_str().unwrap(),
        tally.to_str().unwrap(),
    ] {
        let (ok, out) = rivet(&base, &["add", g, what]);
        assert!(ok, "{what}: {out}");
    }

    // tally's vec is the 0.1 line, beside the game's 1.2; shapes is one copy.
    let lock = read(&game.join("rivet.lock"));
    assert!(
        lock.contains("version = \"0.1.4\"") && lock.contains("version = \"1.2.0\""),
        "{lock}"
    );
    assert!(lock.contains("\"vec = acme/vec@0.1.4\""), "{lock}");
    assert!(lock.contains("\"shapes = rivet:shapes\""), "{lock}");
    assert!(game.join("packages/tally/lib.rivet").is_file());
    assert!(game.join("packages/shapes/lib.rivet").is_file());
    assert!(!game.join("packages/shapes2").exists());

    let (ok, out) = rivet(&base, &["test", g]);
    assert!(ok && out.contains("1 passed"), "{out}");
    let (ok, out) = rivet(&base, &["build", g]);
    assert!(ok, "{out}");
    let packages = in_place(&game);
    assert!(
        packages.contains(&"ModuleScript vec".to_string()),
        "{packages:?}"
    );
    assert!(
        packages.contains(&"ModuleScript tally_vec".to_string()),
        "{packages:?}"
    );
    let tally_luau = read(&game.join("build/luau/main.luau"));
    assert!(tally_luau.contains("tally_vec"), "{tally_luau}");

    // A build with no packages/ installs them again from the lock alone.
    std::fs::remove_dir_all(game.join("packages")).unwrap();
    let heard = registry.lock().unwrap().heard.len();
    let (ok, out) = rivet(&base, &["build", g]);
    assert!(ok, "{out}");
    let asked = registry.lock().unwrap().heard[heard..].to_vec();
    assert!(asked.iter().all(|h| !h.contains("index")), "{asked:?}");
    assert!(game.join("packages/tally/rivet.toml").is_file());
    assert_eq!(read(&game.join("rivet.lock")), lock);

    // A package's own names stay its own: the game didn't name tally's.
    std::fs::write(
        game.join("main.rivet"),
        "use tally.{reach}\n\nlet n = vec.length(vec.Vec(x: 1, y: 2)) + reach(1, 1)\n",
    )
    .unwrap();
    let toml = read(&game.join("rivet.toml")).replace("vec = \"acme/vec@1.2.0\"\n", "");
    std::fs::write(game.join("rivet.toml"), toml).unwrap();
    let (ok, out) = rivet(&base, &["build", g]);
    assert!(!ok && out.contains("no name `vec` here"), "{out}");
    std::fs::write(
        game.join("main.rivet"),
        "use tally.{reach}\nuse shapes.{area}\n\nlet n = reach(1, 1)\n",
    )
    .unwrap();
    std::fs::write(
        game.join("rivet.toml"),
        read(&game.join("rivet.toml")).replace("shapes = ", "# shapes = "),
    )
    .unwrap();
    let (ok, out) = rivet(&base, &["build", g]);
    assert!(
        !ok && out.contains("`shapes` is a package of `tally`, not of this game"),
        "{out}"
    );

    for d in [game, beside] {
        let _ = std::fs::remove_dir_all(d);
    }
}

/// A kit's files read Rivet's framework as a game's do, and a file of it its
/// own `lib.rivet`.
#[test]
fn a_rivet_package_uses_the_framework_and_its_own_lib() {
    let beside = fresh("kit-beside");
    let kit = beside.join("kit");
    std::fs::create_dir_all(&kit).unwrap();
    std::fs::write(
        kit.join("lib.rivet"),
        "use rivet.metre.{METRE}\n\npub let WIDE: number = 7\n\npub fn metres() -> number {\n    WIDE / METRE\n}\n",
    )
    .unwrap();
    std::fs::write(
        kit.join("pads.rivet"),
        "use lib.{WIDE}\nuse rivet.metre.{METRE}\n\npub fn pad(metres: number) -> Part {\n    Part(Size: Vector3(metres * METRE, 1, WIDE), Anchored: true, Parent: workspace)\n}\n\npub fn on_it(pad: Part) -> int {\n    pad.players().len()\n}\n",
    )
    .unwrap();
    let game = fresh("kit-game");
    std::fs::write(
        game.join("main.rivet"),
        "use kit.{metres}\nuse kit.pads.{pad, on_it}\nuse rivet.metre.{METRE}\n\ntest(\"a kit in metres\") {\n    expect(math.abs(metres() * METRE - 7) < 0.001)\n    let one = pad(metres())\n    expect(math.abs(one.Size.X - one.Size.Z) < 0.001)\n    expect(on_it(one) == 0)\n}\n",
    )
    .unwrap();
    let g = game.to_str().unwrap();
    let (ok, out) = rivet("", &["add", g, kit.to_str().unwrap()]);
    assert!(ok, "{out}");
    let (ok, out) = rivet("", &["test", g]);
    assert!(ok && out.contains("1 passed"), "{out}");
    let (ok, out) = rivet("", &["build", g]);
    assert!(ok, "{out}");

    // A file of the framework that isn't there is told as in a game.
    std::fs::write(
        kit.join("pads.rivet"),
        "use rivet.meter.{METRE}\n\npub let STEP: number = METRE\n",
    )
    .unwrap();
    std::fs::write(
        game.join("main.rivet"),
        "use kit.pads.{STEP}\n\nprint(STEP)\n",
    )
    .unwrap();
    let (ok, out) = rivet("", &["check", g]);
    assert!(
        !ok && out.contains("metre") && !out.contains("kit/rivet"),
        "{out}"
    );
    for d in [game, beside] {
        let _ = std::fs::remove_dir_all(d);
    }
}

const SIGNAL: &str = "--!strict
export type Connection = { Connected: boolean, Disconnect: (self: Connection) -> () }
export type Signal<T...> = {
\tFire: (self: Signal<T...>, T...) -> (),
\tConnect: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
}
local RANDOM = Random.new(7)
local Signal = {}
Signal.__index = Signal
function Signal.new<T...>(): Signal<T...>
\treturn setmetatable({ handlers = {}, seed = RANDOM:NextInteger(1, 6) }, Signal) :: any
end
function Signal.Fire(self: any, ...)
\tfor _, h in self.handlers do
\t\tif h.Connected then
\t\t\ttask.spawn(h.fn, ...)
\t\tend
\tend
end
function Signal.Connect(self: any, fn)
\tlocal c = { Connected = true, fn = fn }
\tfunction c.Disconnect(me)
\t\tme.Connected = false
\tend
\ttable.insert(self.handlers, c)
\treturn c
end
return { new = Signal.new }
";

#[test]
fn a_generic_package_function() {
    let registry = Arc::new(Mutex::new(Registry::default()));
    registry
        .lock()
        .unwrap()
        .publish("acme/signal", "2.0.0", &[], &[("init.luau", SIGNAL)]);
    let base = stand_in(registry.clone());
    let game = fresh("generic");
    let g = game.to_str().unwrap();
    std::fs::write(game.join("main.rivet"), "fn none() {}\n").unwrap();
    let (ok, out) = rivet(&base, &["add", g, "acme/signal"]);
    assert!(ok, "{out}");
    assert!(out.contains("`use signal`, then signal.new()"), "{out}");
    assert!(
        out.contains("types: signal.Signal[T], signal.Connection"),
        "{out}"
    );

    // Its `task.spawn` and `Random` are the tests' own, off Roblox.
    std::fs::write(
        game.join("main.rivet"),
        "use signal\n\nvar heard: [int] = []\n\ntest(\"a generic package's signal\") {\n    let hits: signal.Signal[int] = signal.new()\n    let c = hits.Connect(|n| heard.push(n))\n    hits.Fire(2)\n    c.Disconnect()\n    hits.Fire(3)\n    expect(heard.len() == 1 and heard[1] == 2)\n}\n",
    )
    .unwrap();
    let (ok, out) = rivet(&base, &["test", g]);
    assert!(ok && out.contains("1 passed"), "{out}");

    let main = read(&game.join("main.rivet"));
    for (code, said) in [
        (
            "use signal\nlet s = signal.new()\n",
            "`signal.new` can't tell what `T` is here",
        ),
        (
            "use signal\nlet s: signal.Signal = signal.new()\n",
            "`signal.Signal` is given its types where it is named: `signal.Signal[int]`",
        ),
        (
            "use signal\nlet s: signal.Signal[int, string] = signal.new()\n",
            "`signal.Signal` takes one type in `[]`",
        ),
        (
            "use signal\nlet s: signal.Signal[int] = signal.new()\nlet go = s.Fire(\"two\")\n",
            "expected int, and this is string",
        ),
        (
            "use signal\nlet s: signal.Signal[int] = signal.new()\nlet t: signal.Signal[string] = s\n",
            "signal.Signal[string]",
        ),
    ] {
        std::fs::write(game.join("main.rivet"), code).unwrap();
        let (ok, out) = rivet(&base, &["build", g]);
        assert!(!ok && out.contains(said), "{code}\n{out}");
    }
    std::fs::write(game.join("main.rivet"), main).unwrap();
    let _ = std::fs::remove_dir_all(game);
}

/// `rivet` with a cache of its own and a git identity, for the tests of
/// Rivet's registries.
fn rivet_in(cache: &Path, args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(args)
        .env("RIVET_CACHE", cache)
        .env("GIT_AUTHOR_NAME", "Rivet test")
        .env("GIT_AUTHOR_EMAIL", "test@rivet.invalid")
        .env("GIT_COMMITTER_NAME", "Rivet test")
        .env("GIT_COMMITTER_EMAIL", "test@rivet.invalid")
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    (out.status.success(), text)
}

fn git_in(at: &Path, args: &[&str]) {
    let out = Command::new("git")
        .current_dir(at)
        .args(args)
        .env("GIT_AUTHOR_NAME", "Rivet test")
        .env("GIT_AUTHOR_EMAIL", "test@rivet.invalid")
        .env("GIT_COMMITTER_NAME", "Rivet test")
        .env("GIT_COMMITTER_EMAIL", "test@rivet.invalid")
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "git {args:?}: {}",
        String::from_utf8_lossy(&out.stderr)
    );
}

/// A folder as a git address: `file:///tmp/x`, and `file:///C:/x` on
/// Windows, whose `\` would be TOML's escapes.
fn file_url(dir: &Path) -> String {
    let path = dir.display().to_string().replace('\\', "/");
    if path.starts_with('/') {
        format!("file://{path}")
    } else {
        format!("file:///{path}")
    }
}

/// A Rivet package `abid/dice` at `version`, whose `roll` gives `rolled`.
/// The registry is a TOML literal string, so a Windows path stays as it is.
fn dice(dir: &Path, registry: &str, version: &str, rolled: &str) {
    std::fs::create_dir_all(dir).unwrap();
    std::fs::write(
        dir.join("rivet.toml"),
        format!(
            "[package]\nname = \"abid/dice\"\nversion = \"{version}\"\n\n[registry]\nrivet = '{registry}'\n"
        ),
    )
    .unwrap();
    std::fs::write(
        dir.join("lib.rivet"),
        format!("pub fn roll(sides: int) -> int {{\n    {rolled}\n}}\n"),
    )
    .unwrap();
}

#[test]
fn publish_to_a_rivet_registry_then_add_from_it() {
    let place = fresh("registry");
    let cache = place.join("cache");
    // The registry: a git repository of its own, here a bare one on this
    // machine, as GitHub would hold it.
    let bare = place.join("packages.git");
    std::fs::create_dir_all(&bare).unwrap();
    git_in(&bare, &["init", "--quiet", "--bare"]);
    let url = file_url(&bare);
    let pkg = place.join("dice");

    dice(&pkg, &url, "0.1.0", "sides");
    let p = pkg.to_str().unwrap();
    let (ok, out) = rivet_in(&cache, &["publish", p]);
    assert!(ok, "{out}");
    assert!(out.contains("published abid/dice 0.1.0"), "{out}");
    // A version never changes.
    let (ok, out) = rivet_in(&cache, &["publish", p]);
    assert!(!ok && out.contains("never changes"), "{out}");
    dice(&pkg, &url, "0.2.0", "sides - 1");
    let (ok, out) = rivet_in(&cache, &["publish", p]);
    assert!(ok, "{out}");

    // The registry's files, as anyone who clones it sees them.
    let seen = place.join("seen");
    git_in(&place, &["clone", "--quiet", &url, seen.to_str().unwrap()]);
    let index = read(&seen.join("abid/dice/index.toml"));
    assert!(
        index.contains("version = \"0.1.0\"") && index.contains("version = \"0.2.0\""),
        "{index}"
    );
    assert!(read(&seen.join("abid/dice/0.2.0/lib.rivet")).contains("sides - 1"));
    assert!(seen.join("rivet-registry.toml").is_file());

    // A game that names the registry adds the newest, and an older line
    // beside it under another name.
    let game = fresh("registry-game");
    std::fs::write(
        game.join("rivet.toml"),
        format!("[registry]\nrivet = \"{url}\"\n"),
    )
    .unwrap();
    std::fs::write(
        game.join("main.rivet"),
        "use dice.{roll}\nuse older.{first_roll}\n\ntest(\"both versions\") {\n    expect(roll(6) == 5)\n    expect(first_roll(6) == 6)\n}\n",
    )
    .unwrap();
    std::fs::write(
        game.join("older.rivet"),
        "use first.{roll}\n\npub fn first_roll(sides: int) -> int {\n    roll(sides)\n}\n",
    )
    .unwrap();
    let g = game.to_str().unwrap();
    let (ok, out) = rivet_in(&cache, &["add", g, "rivet:abid/dice"]);
    assert!(ok, "{out}");
    assert!(
        out.contains("added dice = \"rivet:abid/dice@0.2.0\""),
        "{out}"
    );
    let (ok, out) = rivet_in(&cache, &["add", g, "rivet:abid/dice@0.1", "as", "first"]);
    assert!(ok, "{out}");
    let lock = read(&game.join("rivet.lock"));
    assert!(
        lock.contains("source = \"rivet:abid/dice@0.2.0\"\nversion = \"0.2.0\"\nblake3 = ")
            && lock.contains("source = \"rivet:abid/dice@0.1\"\nversion = \"0.1.0\"\nblake3 = "),
        "{lock}"
    );
    let (ok, out) = rivet_in(&cache, &["test", g]);
    assert!(ok, "{out}");

    // The lock holds: a newer version in the registry changes nothing until
    // asked, and a build needs no registry at all.
    dice(&pkg, &url, "0.2.1", "sides - 2");
    let (ok, out) = rivet_in(&cache, &["publish", p]);
    assert!(ok, "{out}");
    std::fs::rename(&bare, place.join("gone.git")).unwrap();
    let (ok, out) = rivet_in(&cache, &["test", g]);
    assert!(ok, "the lock and packages/ are enough: {out}");
    assert_eq!(read(&game.join("rivet.lock")), lock);
    std::fs::rename(place.join("gone.git"), &bare).unwrap();

    // A version whose files were changed in the registry after it was
    // published is refused.
    git_in(&seen, &["pull", "--quiet"]);
    std::fs::write(
        seen.join("abid/dice/0.2.0/lib.rivet"),
        "pub fn roll(sides: int) -> int {\n    sides + 100\n}\n",
    )
    .unwrap();
    git_in(&seen, &["commit", "--quiet", "-am", "change 0.2.0"]);
    git_in(&seen, &["push", "--quiet"]);
    std::fs::remove_dir_all(game.join("packages")).unwrap();
    let (ok, out) = rivet_in(&cache, &["test", g]);
    assert!(
        !ok && out.contains("is not the version that was published"),
        "{out}"
    );

    // A folder is a registry too, made by the first publish into it.
    let folder = place.join("shelf");
    let pkg2 = place.join("dice-folder");
    dice(&pkg2, folder.to_str().unwrap(), "1.0.0", "sides * 2");
    let (ok, out) = rivet_in(&cache, &["publish", pkg2.to_str().unwrap()]);
    assert!(ok, "{out}");
    assert!(folder.join("abid/dice/1.0.0/lib.rivet").is_file());

    // A published package names its packages by registry, never by folder.
    std::fs::write(
        pkg2.join("rivet.toml"),
        format!(
            "[package]\nname = \"abid/dice\"\nversion = \"1.0.1\"\n\n[registry]\nrivet = '{}'\n\n[packages]\nshapes = \"../shapes\"\n",
            folder.display()
        ),
    )
    .unwrap();
    let (ok, out) = rivet_in(&cache, &["publish", pkg2.to_str().unwrap()]);
    assert!(
        !ok && out.contains("names its packages by registry"),
        "{out}"
    );

    // A package that doesn't check is not published.
    dice(&pkg2, folder.to_str().unwrap(), "1.0.2", "sides + \"one\"");
    let (ok, out) = rivet_in(&cache, &["publish", pkg2.to_str().unwrap()]);
    assert!(!ok && out.contains("does not check"), "{out}");
    assert!(!folder.join("abid/dice/1.0.2").exists());
}

#[test]
fn outdated_packages_listed_then_updated() {
    // Three packages, one from each place a newer version comes from:
    // Wally, a Rivet registry and git.
    let registry = Arc::new(Mutex::new(Registry::default()));
    let kit = |v: &str| {
        format!(
            "local Kit = {{}}\nfunction Kit.version(): string\n\treturn \"{v}\"\nend\nreturn Kit\n"
        )
    };
    registry
        .lock()
        .unwrap()
        .publish("acme/kit", "1.0.0", &[], &[("init.luau", &kit("1.0.0"))]);
    let base = stand_in(registry.clone());
    let place = fresh("outdated");
    let cache = place.join("cache");
    let run = |args: &[&str]| -> (bool, String) {
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .args(args)
            .env("RIVET_WALLY", &base)
            .env("RIVET_CACHE", &cache)
            .env("NO_PROXY", "127.0.0.1")
            .env("no_proxy", "127.0.0.1")
            .env("GIT_AUTHOR_NAME", "Rivet test")
            .env("GIT_AUTHOR_EMAIL", "test@rivet.invalid")
            .env("GIT_COMMITTER_NAME", "Rivet test")
            .env("GIT_COMMITTER_EMAIL", "test@rivet.invalid")
            .output()
            .unwrap();
        let text = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
        (out.status.success(), text)
    };
    let shelf = place.join("shelf");
    let pkg = place.join("dice");
    let publish_dice = |version: &str, rolled: &str| {
        dice(&pkg, shelf.to_str().unwrap(), version, rolled);
        let (ok, out) = run(&["publish", pkg.to_str().unwrap()]);
        assert!(ok, "{out}");
    };
    publish_dice("0.1.0", "sides");
    let repo = place.join("shapes");
    std::fs::create_dir_all(&repo).unwrap();
    git_in(&repo, &["init", "--quiet"]);
    let tag = |sides: &str, tag: &str| {
        std::fs::write(
            repo.join("lib.rivet"),
            format!("pub fn sides() -> int {{\n    {sides}\n}}\n"),
        )
        .unwrap();
        git_in(&repo, &["add", "--all"]);
        git_in(&repo, &["commit", "--quiet", "-m", tag]);
        git_in(&repo, &["tag", tag]);
        let out = Command::new("git")
            .current_dir(&repo)
            .args(["rev-parse", "--short=7", "HEAD"])
            .output()
            .unwrap();
        String::from_utf8_lossy(&out.stdout).trim().to_string()
    };
    let first = tag("4", "v1.0.0");
    let url = file_url(&repo);

    let game = fresh("outdated-game");
    std::fs::write(
        game.join("rivet.toml"),
        format!("[registry]\nrivet = '{}'\n", shelf.display()),
    )
    .unwrap();
    std::fs::write(
        game.join("main.rivet"),
        "use dice.{roll}\nuse kit\nuse shapes.{sides}\n\ntest(\"packages\") {\n    expect(kit.version() != \"\")\n    expect(roll(sides()) > 0)\n}\n",
    )
    .unwrap();
    let g = game.to_str().unwrap();
    for spec in ["acme/kit", "rivet:abid/dice", &format!("{url}#v1.0.0")] {
        let (ok, out) = run(&["add", g, spec]);
        assert!(ok, "{out}");
    }
    let (ok, out) = run(&["outdated", g]);
    assert!(
        ok && out.contains("every package is up to date (3 of 3)"),
        "{out}"
    );

    // Newer versions come out: in the line each requirement takes, and past it.
    {
        let mut r = registry.lock().unwrap();
        r.publish("acme/kit", "1.0.1", &[], &[("init.luau", &kit("1.0.1"))]);
        r.publish("acme/kit", "2.0.0", &[], &[("init.luau", &kit("2.0.0"))]);
    }
    publish_dice("0.1.1", "sides");
    publish_dice("0.2.0", "sides - 1");
    let second = tag("6", "v1.1.0");

    let (ok, out) = run(&["outdated", g]);
    assert!(ok, "{out}");
    let shapes = format!("{url}#v1.0.0");
    let w = shapes.len();
    let want = format!(
        "package  {:<w$}  locked   fits     latest\n\
         kit      {:<w$}  1.0.0    1.0.1    2.0.0\n\
         dice     {:<w$}  0.1.0    0.1.1    0.2.0\n\
         shapes   {shapes}  {first}  {first}  v1.1.0\n\
         \n\
         3 of 3 are behind: `rivet outdated {g} --update` takes what each requirement fits, and `--latest` the latest, raising the requirement in rivet.toml\n",
        "from", "acme/kit@1.0.0", "rivet:abid/dice@0.1.0"
    );
    assert!(out.ends_with(&want), "{out}\n--- want\n{want}");

    // --update moves each to what fits, and rivet.toml stays.
    let toml_before = read(&game.join("rivet.toml"));
    let (ok, out) = run(&["outdated", g, "--update"]);
    assert!(ok, "{out}");
    assert!(
        out.starts_with("updated\nacme/kit 1.0.0 → 1.0.1\ndice 0.1.0 → 0.1.1\n"),
        "{out}"
    );
    assert_eq!(read(&game.join("rivet.toml")), toml_before);

    // --latest with a name moves that one past its requirement.
    let (ok, out) = run(&["outdated", g, "shapes", "--latest"]);
    assert!(ok, "{out}");
    assert!(
        out.starts_with(&format!(
            "updated\nshapes = \"{url}#v1.1.0\" in rivet.toml, which was \"{shapes}\"\nshapes {first} → {second}\n"
        )),
        "{out}"
    );
    let (ok, out) = run(&["outdated", g, "--latest"]);
    assert!(ok, "{out}");
    assert!(
        out.contains("kit = \"acme/kit@2.0.0\" in rivet.toml"),
        "{out}"
    );
    assert!(out.contains("acme/kit 1.0.1 → 2.0.0"), "{out}");
    assert!(out.contains("dice 0.1.1 → 0.2.0"), "{out}");
    let (ok, out) = run(&["outdated", g]);
    assert!(
        ok && out.contains("every package is up to date (3 of 3)"),
        "{out}"
    );
    let (ok, out) = run(&["test", g]);
    assert!(ok && out.contains("1 passed"), "{out}");

    // A name the game doesn't have.
    let (ok, out) = run(&["outdated", g, "dise", "--update"]);
    assert!(
        !ok && out
            .contains("`dise` is not a package of this game: rivet.toml names kit, dice, shapes"),
        "{out}"
    );
}

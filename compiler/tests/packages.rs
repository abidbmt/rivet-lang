//! `rivet add` end to end, against a stand-in for Wally's registry on this
//! machine: its index and the ZIP files of each version. The real registry was
//! used for game 12 (decisions.md, 2026-12-14); this keeps it working offline.

use std::collections::HashMap;
use std::io::{BufRead, BufReader, Write};
use std::net::TcpListener;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::{Arc, Mutex};

/// The registry: an index line per version, and a ZIP file per version.
#[derive(Default)]
struct Registry {
    index: HashMap<String, Vec<String>>,
    zips: HashMap<String, Vec<u8>>,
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
        self.zips.insert(format!("{name}/{version}"), zip(files));
    }
}

/// A ZIP file whose entries are stored, as some packages' are.
fn zip(files: &[(&str, &str)]) -> Vec<u8> {
    let mut out = Vec::new();
    let mut central = Vec::new();
    for (name, text) in files {
        let at = out.len() as u32;
        let crc = rivet::archive::crc32(text.as_bytes());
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
        out.extend_from_slice(text.as_bytes());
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
            let (status, out) = if let Some(name) = path.strip_prefix("/index/") {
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
            write!(
                stream,
                "HTTP/1.1 {status} X\r\nContent-Length: {}\r\nConnection: close\r\n\r\n",
                out.len()
            )
            .unwrap();
            stream.write_all(&out).unwrap();
        }
    });
    base
}

fn rivet(base: &str, args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(args)
        .env("RIVET_WALLY", base)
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
    let place = game.join("build/studio/server/Packages");
    assert!(place.join("vec.luau").is_file() && place.join("arrows.luau").is_file());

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

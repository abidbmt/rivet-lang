//! `rivet dev` run as the owner runs it, with this test as Rivet's Studio
//! plugin: it asks on HTTP as the plugin asks, and checks each build it gets.
//! `tests/roblox/sync.py` puts the same builds into a place on real Roblox
//! with the plugin's own code.

use std::io::{BufRead, BufReader, Read, Write};
use std::net::TcpStream;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::mpsc::Receiver;
use std::time::{Duration, Instant};

use rivet::json::Json;
use rivet::place::{Dom, Value};

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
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

/// Stops `rivet dev` however the test ends.
struct Running(std::process::Child);

impl Drop for Running {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}

/// What `rivet dev` printed, a line at a time.
struct Output {
    lines: Receiver<String>,
    seen: String,
}

impl Output {
    /// Waits for a line holding `what`, and gives it.
    fn wait_for(&mut self, what: &str) -> String {
        let until = Instant::now() + Duration::from_secs(60);
        loop {
            let left = until.saturating_duration_since(Instant::now());
            match self.lines.recv_timeout(left) {
                Ok(line) => {
                    self.seen.push_str(&line);
                    self.seen.push('\n');
                    if line.contains(what) {
                        return line;
                    }
                }
                Err(_) => panic!(
                    "no line with `{what}` from rivet dev; it printed:\n{}",
                    self.seen
                ),
            }
        }
    }
}

/// One request, as the plugin's `HttpService:RequestAsync` sends it.
fn ask(port: u16, method: &str, path: &str, body: &str) -> (u16, String) {
    let mut stream = TcpStream::connect(("127.0.0.1", port)).unwrap();
    write!(
        stream,
        "{method} {path} HTTP/1.1\r\nHost: 127.0.0.1:{port}\r\nContent-Length: {}\r\n\r\n{body}",
        body.len()
    )
    .unwrap();
    let mut answer = String::new();
    stream.read_to_string(&mut answer).unwrap();
    let (head, body) = answer.split_once("\r\n\r\n").unwrap();
    let status = head.split(' ').nth(1).unwrap().parse().unwrap();
    (status, body.to_string())
}

fn json(text: &str) -> Json {
    rivet::json::parse(text).unwrap_or_else(|e| panic!("{e}: {text}"))
}

fn unbase64(text: &str) -> Vec<u8> {
    let mut out = Vec::new();
    let (mut acc, mut bits) = (0u32, 0);
    for c in text.bytes() {
        let v = match c {
            b'A'..=b'Z' => c - b'A',
            b'a'..=b'z' => c - b'a' + 26,
            b'0'..=b'9' => c - b'0' + 52,
            b'+' => 62,
            b'/' => 63,
            _ => break,
        };
        acc = (acc << 6) | v as u32;
        bits += 6;
        if bits >= 8 {
            bits -= 8;
            out.push((acc >> bits) as u8);
            acc &= (1 << bits) - 1;
        }
    }
    out
}

/// The source of a script in a build's model, by its path from the top.
fn source(model: &Dom, path: &[&str]) -> String {
    let mut at = None;
    for name in path {
        at = Some(model.child(at, name).unwrap_or_else(|| panic!("no {name}")));
    }
    match model.instances[at.unwrap()].get("Source") {
        Some(Value::String(s)) => String::from_utf8(s.clone()).unwrap(),
        other => panic!("{other:?}"),
    }
}

#[test]
fn base64_reads_back() {
    for text in ["", "a", "ab", "abc", "abcd", "any carnal pleasure."] {
        assert_eq!(
            unbase64(&rivet::sync::base64(text.as_bytes())),
            text.as_bytes()
        );
    }
    assert_eq!(rivet::sync::base64(b"Man"), "TWFu");
    assert_eq!(rivet::sync::base64(b"Ma"), "TWE=");
    assert_eq!(rivet::sync::base64(b"M"), "TQ==");
}

/// The plugin's file is one Script holding the plugin, which compiles.
/// Studio asks at `localhost`, which is 127.0.0.1 or ::1, and nobody else
/// reaches `rivet dev`.
#[test]
fn dev_answers_at_localhost_and_nowhere_else() {
    let dir = std::env::temp_dir().join(format!("rivet-localhost-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let server = rivet::sync::Server::start("check", &dir, |_| {}).unwrap();
    let port = server.port;
    let answers = |address: std::net::IpAddr| {
        let Ok(mut stream) = TcpStream::connect((address, port)) else {
            return false;
        };
        write!(
            stream,
            "GET /rivet HTTP/1.1\r\nHost: localhost:{port}\r\n\r\n"
        )
        .unwrap();
        let mut answer = String::new();
        stream.read_to_string(&mut answer).unwrap();
        answer.contains("\"game\":\"check\"")
    };
    assert!(answers(std::net::Ipv4Addr::LOCALHOST.into()));
    // Not every computer has IPv6.
    if std::net::TcpListener::bind((std::net::Ipv6Addr::LOCALHOST, 0)).is_ok() {
        assert!(answers(std::net::Ipv6Addr::LOCALHOST.into()));
    }
    // This computer's address on its network: no packet is sent to find it.
    let outside = std::net::UdpSocket::bind("0.0.0.0:0").unwrap();
    if outside.connect("192.0.2.1:9").is_ok() {
        let own = outside.local_addr().unwrap().ip();
        assert!(own.is_loopback() || !answers(own), "answers at {own}");
    }
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn the_plugin_is_one_script_that_compiles() {
    let model = Dom::read(&rivet::sync::plugin_model().unwrap()).unwrap();
    assert_eq!(model.roots.len(), 1);
    let script = &model.instances[model.roots[0]];
    assert_eq!(
        (script.class.as_str(), script.name().as_str()),
        ("Script", "Rivet")
    );
    assert!(
        rivet::sync::PLUGIN_SOURCE.contains(&format!("local PROTOCOL = {}", rivet::sync::PROTOCOL))
    );
    // Studio refuses 127.0.0.1 (platform/roblox.md).
    for source in [rivet::sync::PLUGIN_SOURCE, rivet::sync::PANEL_SOURCE] {
        assert!(!source.contains("http://127."), "{source}");
    }
    let ports = rivet::sync::PORTS;
    assert!(rivet::sync::PLUGIN_SOURCE.contains(&format!("local FIRST_PORT = {}", ports.start())));
    assert!(rivet::sync::PLUGIN_SOURCE.contains(&format!("local LAST_PORT = {}", ports.end())));
    let Some(luau) = std::env::var_os("RIVET_LUAU") else {
        return;
    };
    let compile = Path::new(&luau).with_file_name("luau-compile");
    let file = std::env::temp_dir().join(format!("rivet-plugin-{}.luau", std::process::id()));
    for source in [rivet::sync::PLUGIN_SOURCE, rivet::sync::PANEL_SOURCE] {
        std::fs::write(&file, source).unwrap();
        let out = Command::new(&compile)
            .arg("--text")
            .arg(&file)
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "{}",
            String::from_utf8_lossy(&out.stderr)
        );
    }
    let _ = std::fs::remove_file(&file);
}

/// `rivet dev` on a copy of Beacons: it puts the plugin in, makes the place,
/// and serves each build; a save reaches the plugin as a new build, a mistake
/// as its errors with the last good build kept, and the fix as a build again.
/// What the plugin says back, `rivet dev` prints.
#[test]
fn dev_sends_each_build_to_studio() {
    let top = std::env::temp_dir().join(format!("rivet-dev-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&top);
    let tmp = top.join("beacons");
    copy(&root().join("examples/beacons"), &tmp);
    let plugins = top.join("Plugins");
    let mut child = Running(
        Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("dev")
            .arg(&tmp)
            .env("RIVET_PLUGINS_DIR", &plugins)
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
    let mut out = Output {
        lines,
        seen: String::new(),
    };
    out.wait_for("put Rivet's Studio plugin in");
    assert!(plugins.join(rivet::sync::PLUGIN_FILE).is_file());
    out.wait_for("built beacons");
    out.wait_for("made ");
    assert!(tmp.join("build/place.rbxl").is_file());
    let line = out.wait_for("syncing with Studio on 127.0.0.1:");
    let port: u16 = line
        .split("127.0.0.1:")
        .nth(1)
        .unwrap()
        .split(':')
        .next()
        .unwrap()
        .parse()
        .unwrap();
    assert!(rivet::sync::PORTS.contains(&port));
    out.wait_for("watching");

    let (status, info) = ask(port, "GET", "/rivet", "");
    let info = json(&info);
    assert_eq!(status, 200);
    assert_eq!(info.get_str("game"), Some("beacons"));
    assert_eq!(
        info.at("protocol").num(),
        Some(rivet::sync::PROTOCOL as f64)
    );

    // The first ask: build 1, whole.
    let (status, first) = ask(port, "GET", "/sync?after=0&good=0&place=My%20Place", "");
    assert_eq!(status, 200);
    out.wait_for("Studio connected: My Place");
    let first = json(&first);
    assert_eq!(first.at("version").num(), Some(1.0));
    assert_eq!(first.at("good").num(), Some(1.0));
    assert_eq!(first.get_str("authority"), Some("automatic"));
    assert!(first.get("error").is_none());
    let model = Dom::read(&unbase64(first.get_str("model").unwrap())).unwrap();
    let main = source(&model, &["1", "Rivet", "main"]);
    assert_eq!(
        main,
        std::fs::read_to_string(tmp.join("build/luau/main.luau")).unwrap()
    );
    // The start scripts sent are those that let the plugin restart a playtest.
    assert_eq!(
        source(&model, &["1", "Rivet", "start"]),
        rivet::sync::LIVE_START
    );
    assert_eq!(
        source(&model, &["2", "Rivet", "start"]),
        rivet::sync::LIVE_CLIENT_START
    );
    let client = source(&model, &["2", "Rivet", "client"]);
    assert_eq!(
        client,
        std::fs::read_to_string(tmp.join("build/luau/client.luau")).unwrap()
    );
    let owns: Vec<Vec<&str>> = first
        .at("owns")
        .arr()
        .iter()
        .map(|p| p.arr().iter().map(|n| n.str().unwrap()).collect())
        .collect();
    assert_eq!(owns[0], ["ServerScriptService", "Rivet"]);
    assert_eq!(owns[1], ["StarterPlayer", "StarterPlayerScripts", "Rivet"]);

    // A number changes: build 2, with the new one in each script's table of
    // the game's numbers, and the same code.
    let arena = tmp.join("arena.rivet");
    let text = std::fs::read_to_string(&arena).unwrap();
    assert!(text.contains("let BASE_X = 130"));
    std::fs::write(
        &arena,
        text.replace("let BASE_X = 130", "let BASE_X = 9371"),
    )
    .unwrap();
    let line = out.wait_for("built beacons");
    assert!(line.ends_with("main and client changed"), "{line}");
    let (_, second) = ask(port, "GET", "/sync?after=1&good=1&place=My%20Place", "");
    let second = json(&second);
    assert_eq!(second.at("good").num(), Some(2.0));
    let model = Dom::read(&unbase64(second.get_str("model").unwrap())).unwrap();
    let changed = source(&model, &["1", "Rivet", "main"]);
    assert!(changed.contains("9371") && !main.contains("9371"));
    let of = |text: &str| rivet::numbers::code(&[text]);
    assert_eq!(of(&source(&model, &["2", "Rivet", "client"])), of(&client));
    assert_eq!(of(&changed), of(&main));

    // A mistake: its errors, and no model, since the plugin has build 2.
    std::fs::write(&arena, format!("{text}\nlet = 3\n")).unwrap();
    out.wait_for("not built");
    let (_, third) = ask(port, "GET", "/sync?after=2&good=2&place=My%20Place", "");
    let third = json(&third);
    assert_eq!(third.at("version").num(), Some(3.0));
    assert_eq!(third.at("good").num(), Some(2.0));
    assert!(third.get("model").is_none());
    assert!(third.get_str("error").unwrap().contains("arena.rivet"));
    // A place that asks afresh still gets the last good build, beside the errors.
    let (_, fresh) = ask(port, "GET", "/sync?after=0&good=0&place=Other", "");
    let fresh = json(&fresh);
    assert_eq!(fresh.at("good").num(), Some(2.0));
    assert!(fresh.get("model").is_some() && fresh.get("error").is_some());

    // Put back: build 4, as it was at first.
    std::fs::write(&arena, &text).unwrap();
    out.wait_for("built beacons");
    let (_, fourth) = ask(port, "GET", "/sync?after=3&good=2&place=My%20Place", "");
    let fourth = json(&fourth);
    assert_eq!(fourth.at("good").num(), Some(4.0));
    assert!(fourth.get("error").is_none());
    let model = Dom::read(&unbase64(fourth.get_str("model").unwrap())).unwrap();
    assert_eq!(source(&model, &["1", "Rivet", "main"]), main);

    // What the plugin did, `rivet dev` says.
    let said = r#"{"version":4,"place":"My Place","said":"1 script changed","ms":3,"edited":["ServerScriptService.Rivet.main"]}"#;
    assert_eq!(ask(port, "POST", "/synced", said).0, 200);
    let line = out.wait_for("Studio has build 4");
    assert_eq!(
        line,
        "Studio has build 4 in My Place: 1 script changed (3 ms)"
    );
    out.wait_for("ServerScriptService.Rivet.main was changed in Studio");
    assert_eq!(ask(port, "GET", "/nothing", "").0, 404);
    drop(child);
    let _ = std::fs::remove_dir_all(&top);
}

/// A model as Studio serializes one: a Model holding a Part at `x`.
fn map_model(x: f32) -> String {
    let mut dom = Dom::default();
    let map = dom.add(rivet::place::Instance::new("Model", "Map"), None);
    let mut part = rivet::place::Instance::new("Part", "Floor");
    part.set("Anchored", Value::Bool(true));
    part.set(
        "CFrame",
        Value::CFrame {
            rot: [1., 0., 0., 0., 1., 0., 0., 0., 1.],
            id: 2,
            pos: [x, 0.5, 0.],
        },
    );
    part.set("size", Value::Vector3([64., 1., 64.]));
    dom.add(part, Some(map));
    rivet::sync::base64(&dom.write().unwrap())
}

/// What Studio builds, both ways: Keep in Studio writes `place/Workspace/
/// Map.rbxmx`; the next build sends it whole, with the hash the plugin was
/// told, so Studio's copy stays; a part moved in Studio changes one line of
/// the file; the file changed on disk is a new hash, which Studio takes; and
/// `rivet place` puts it in the place.
#[test]
fn dev_keeps_what_studio_builds() {
    let top = std::env::temp_dir().join(format!("rivet-keep-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&top);
    let tmp = top.join("hello");
    copy(&root().join("examples/hello"), &tmp);
    let mut child = Running(
        Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("dev")
            .arg(&tmp)
            .env("RIVET_PLUGINS_DIR", top.join("Plugins"))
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
    let mut out = Output {
        lines,
        seen: String::new(),
    };
    let line = out.wait_for("syncing with Studio on 127.0.0.1:");
    let port: u16 = line
        .split("127.0.0.1:")
        .nth(1)
        .unwrap()
        .split(':')
        .next()
        .unwrap()
        .parse()
        .unwrap();
    out.wait_for("watching");
    let (_, first) = ask(port, "GET", "/sync?after=0&good=0&place=P", "");
    assert_eq!(json(&first).at("owns").arr().len(), 2);

    // Only what the game keeps, or what the owner asks to keep, is written.
    let body = |key: &str, x: f32, keep: bool| {
        format!(
            r#"{{"key":"{key}","model":"{}","keep":{keep}}}"#,
            map_model(x)
        )
    };
    let after_seeing = |seen: &str, x: f32| {
        format!(
            r#"{{"key":"Workspace/Map","model":"{}","keep":false,"seen":"{seen}"}}"#,
            map_model(x)
        )
    };
    assert_eq!(
        ask(port, "POST", "/kept", &body("Workspace/Map", 0., false)).0,
        400
    );
    assert_eq!(
        ask(port, "POST", "/kept", &body("Workspace/../x", 0., true)).0,
        400
    );
    let (status, kept) = ask(port, "POST", "/kept", &body("Workspace/Map", 0., true));
    assert_eq!(status, 200, "{kept}");
    let hash = json(&kept).get_str("hash").unwrap().to_string();
    out.wait_for("Studio keeps Workspace.Map: wrote place");
    let file = tmp.join("place/Workspace/Map.rbxmx");
    let text = std::fs::read_to_string(&file).unwrap();
    assert!(
        text.contains(r#"<Item class="Model""#) && text.contains("<X>0</X><Y>0.5</Y>"),
        "{text}"
    );

    // The file brings a build that sends it whole, as Studio has it.
    out.wait_for("built hello");
    let (_, second) = ask(port, "GET", "/sync?after=1&good=1&place=P", "");
    let second = json(&second);
    let owns = second.at("owns").arr();
    assert_eq!(owns.len(), 3);
    assert_eq!(
        owns[2]
            .arr()
            .iter()
            .map(|n| n.str().unwrap())
            .collect::<Vec<_>>(),
        ["Workspace", "Map"]
    );
    assert_eq!(
        second.at("whole").get_str("Workspace/Map"),
        Some(hash.as_str())
    );
    let model = Dom::read(&unbase64(second.get_str("model").unwrap())).unwrap();
    let map = model.child(model.child(None, "3"), "Map").unwrap();
    assert!(model.child(Some(map), "Floor").is_some());

    // A part moved in Studio: one line of the file changes.
    let (status, moved) = ask(port, "POST", "/kept", &after_seeing(&hash, 12.));
    assert_eq!(status, 200);
    out.wait_for("Studio changed Workspace.Map");
    let after = std::fs::read_to_string(&file).unwrap();
    let changed: Vec<(&str, &str)> = text
        .lines()
        .zip(after.lines())
        .filter(|(a, b)| a != b)
        .collect();
    assert_eq!(changed.len(), 1, "{changed:?}");
    assert!(changed[0].1.contains("<X>12</X>"));
    let moved = json(&moved).get_str("hash").unwrap().to_string();
    assert_ne!(moved, hash);

    // The file changed on disk, by an editor or git: a new hash, which the
    // plugin takes as the file's copy to put in.
    out.wait_for("built hello");
    std::fs::write(&file, after.replace("<X>12</X>", "<X>30</X>")).unwrap();
    out.wait_for("built hello");
    let until = Instant::now() + Duration::from_secs(10);
    loop {
        let (_, third) = ask(port, "GET", "/sync?after=0&good=0&place=P", "");
        let now = json(&third)
            .at("whole")
            .get_str("Workspace/Map")
            .unwrap()
            .to_string();
        if now != moved && now != hash {
            break;
        }
        assert!(
            Instant::now() < until,
            "the file's change never reached a build"
        );
        std::thread::sleep(Duration::from_millis(50));
    }

    // Studio's copy from before the file changed is not written over it.
    let (status, _) = ask(port, "POST", "/kept", &after_seeing(&moved, 50.));
    assert_eq!(status, 409);
    out.wait_for("its file changed since Studio had it");
    assert!(
        std::fs::read_to_string(&file)
            .unwrap()
            .contains("<X>30</X>")
    );
    drop(child);

    let place = rivet::project::place(&tmp, rivet::optimize::Level::O1, None, false).unwrap();
    let place = Dom::read(&std::fs::read(place.place).unwrap()).unwrap();
    let workspace = place.child_of_class(None, "Workspace").unwrap();
    let map = place.child(Some(workspace), "Map").unwrap();
    let floor = place.child(Some(map), "Floor").unwrap();
    match place.instances[floor].get("CFrame") {
        Some(Value::CFrame { pos, .. }) => assert_eq!(pos[0], 30.),
        other => panic!("{other:?}"),
    }
    let _ = std::fs::remove_dir_all(&top);
}

/// Two of the tests take turns: `rivet dev` has five ports, and Studio may
/// use some of them beside the tests.
static ONE: std::sync::Mutex<()> = std::sync::Mutex::new(());

/// `rivet` started with its output read a line at a time.
fn start(args: &[&str], dir: &Path, envs: &[(&str, &Path)]) -> (Running, Output) {
    let mut cmd = Command::new(env!("CARGO_BIN_EXE_rivet"));
    cmd.args(args)
        .arg(dir)
        .stdout(Stdio::piped())
        .stderr(Stdio::inherit());
    for (k, v) in envs {
        cmd.env(k, v);
    }
    let mut child = Running(cmd.spawn().unwrap());
    let (send, lines) = std::sync::mpsc::channel::<String>();
    let stdout = child.0.stdout.take().unwrap();
    std::thread::spawn(move || {
        for line in BufReader::new(stdout).lines() {
            if send.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    (
        child,
        Output {
            lines,
            seen: String::new(),
        },
    )
}

/// `rivet play` with no Studio that has the place: it opens Studio on the
/// place, here a stand-in program that writes down how it was started, and
/// the first place to ask gets the playtest. Studio's output comes back with
/// Rivet's lines; a second `rivet play` asks the first for another
/// playtest, and prints the output too.
#[cfg(unix)]
#[test]
fn play_opens_studio_and_names_rivet_lines_in_its_output() {
    let top = std::env::temp_dir().join(format!("rivet-play-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&top);
    let tmp = top.join("lanterns");
    copy(&root().join("examples/lanterns"), &tmp);
    let plugins = top.join("Plugins");
    let opened = top.join("opened.txt");
    let studio = top.join("studio.sh");
    std::fs::write(
        &studio,
        // Moved there whole: a file is there, and empty, before anything is written into it.
        format!(
            "#!/bin/sh\necho \"$@\" > '{0}.part'\nmv '{0}.part' '{0}'\n",
            opened.display()
        ),
    )
    .unwrap();
    use std::os::unix::fs::PermissionsExt;
    std::fs::set_permissions(&studio, std::fs::Permissions::from_mode(0o755)).unwrap();
    let envs = [
        ("RIVET_PLUGINS_DIR", plugins.as_path()),
        ("RIVET_STUDIO", studio.as_path()),
    ];
    let (_first, mut out) = start(&["play"], &tmp, &envs);
    let line = out.wait_for("syncing with Studio on 127.0.0.1:");
    let port: u16 = line
        .split("127.0.0.1:")
        .nth(1)
        .unwrap()
        .split(':')
        .next()
        .unwrap()
        .parse()
        .unwrap();
    out.wait_for("opened Studio on");
    let place = tmp.join("build/place.rbxl").canonicalize().unwrap();
    let until = Instant::now() + Duration::from_secs(10);
    while !opened.is_file() && Instant::now() < until {
        std::thread::sleep(Duration::from_millis(50));
    }
    assert_eq!(
        std::fs::read_to_string(&opened).unwrap().trim(),
        format!("--task EditFile --localPlaceFile {}", place.display())
    );
    out.wait_for("watching");

    // The plugin of the place Studio opened asks: the build, and the playtest.
    let (_, first) = ask(port, "GET", "/sync?after=0&good=0&place=lanterns", "");
    let first = json(&first);
    assert_eq!(first.at("play").num(), Some(1.0));
    assert!(first.get("model").is_some());
    // Taken once: another place asking gets the build alone.
    let (_, other) = ask(port, "GET", "/sync?after=0&good=0&place=Other", "");
    assert!(json(&other).get("play").is_none());

    // The playtest's server stops on a line of the game's Luau.
    let map = rivet::linemap::LineMap::from_json(
        &std::fs::read_to_string(tmp.join("build/luau/main.luau.map")).unwrap(),
    )
    .unwrap();
    let luau = map.lines.iter().position(|&l| l > 0).unwrap() as u32 + 1;
    let rivet_line = map.place(map.rivet_line(luau).unwrap());
    assert!(rivet_line.contains(".rivet:"), "{rivet_line}");
    let sent = format!(
        r#"{{"side":"server","lines":[{{"text":"hello","kind":"MessageOutput"}},{{"text":"ServerScriptService.Rivet.main:{luau}: attempt to index nil","kind":"MessageError"}}]}}"#
    );
    assert_eq!(ask(port, "POST", "/output", &sent).0, 200);
    assert_eq!(out.wait_for("[server] hello"), "[server] hello");
    assert_eq!(
        out.wait_for("attempt to index nil"),
        format!("[server] error: {rivet_line}: attempt to index nil")
    );

    // A second `rivet play` asks the first, and follows the output.
    let (_second, mut out2) = start(&["play"], &tmp, &envs);
    out2.wait_for("asked the rivet dev on 127.0.0.1");
    let (_, again) = ask(port, "GET", "/sync?after=1&good=1&place=lanterns", "");
    assert_eq!(json(&again).at("play").num(), Some(2.0));
    let sent = r#"{"side":"client","lines":[{"text":"a lantern lit","kind":"MessageWarning"}]}"#;
    assert_eq!(ask(port, "POST", "/output", sent).0, 200);
    assert_eq!(
        out2.wait_for("a lantern lit"),
        "[client] warning: a lantern lit"
    );
    out.wait_for("[client] warning: a lantern lit");
    let _ = std::fs::remove_dir_all(&top);
}

/// `rivet dev` on a game whose sound and image are files not uploaded yet:
/// it copies each into Studio's content folder, here a folder of the test's,
/// and the build it sends to Studio shows each from there, while the build
/// `rivet place` and `rivet publish` make has no such path. The warning that
/// each isn't on Roblox yet stays.
#[test]
fn dev_shows_files_not_uploaded_from_studios_content_folder() {
    let _one = ONE.lock().unwrap_or_else(|failed| failed.into_inner());
    let top = std::env::temp_dir().join(format!("rivet-dev-files-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&top);
    let tmp = top.join("Bell Tower");
    copy(&root().join("tests/roblox/assets"), &tmp);
    std::fs::remove_file(tmp.join("assets.lock")).unwrap();
    let content = top.join("content");
    let (child, mut out) = start(
        &["dev"],
        &tmp,
        &[
            ("RIVET_PLUGINS_DIR", &top.join("Plugins")),
            ("RIVET_STUDIO_CONTENT", &content),
        ],
    );
    out.wait_for("`sounds/chime.wav` isn't on Roblox yet");
    out.wait_for("in Studio before it is uploaded: rbxasset://rivet/bell-tower/sounds/chime.wav");
    out.wait_for("in Studio before it is uploaded: rbxasset://rivet/bell-tower/images/coin.png");
    out.wait_for("built Bell Tower");
    let line = out.wait_for("syncing with Studio on 127.0.0.1:");
    let port: u16 = line
        .split("127.0.0.1:")
        .nth(1)
        .unwrap()
        .split(':')
        .next()
        .unwrap()
        .parse()
        .unwrap();
    for file in ["sounds/chime.wav", "images/coin.png"] {
        assert_eq!(
            std::fs::read(content.join("rivet/bell-tower").join(file)).unwrap(),
            std::fs::read(tmp.join(file)).unwrap()
        );
    }
    let (_, first) = ask(port, "GET", "/sync?after=0&good=0&place=Bell", "");
    let first = json(&first);
    let model = Dom::read(&unbase64(first.get_str("model").unwrap())).unwrap();
    let main = source(&model, &["1", "Rivet", "main"]);
    assert!(
        main.contains("\"rbxasset://rivet/bell-tower/images/coin.png\""),
        "{main}"
    );
    assert!(main.contains("\"rbxasset://rivet/bell-tower/sounds/chime.wav\""));
    drop(child);

    // The build for a place to publish shows nothing from Studio's folder.
    let built = rivet::project::build(&tmp, rivet::optimize::Level::O1).unwrap();
    let luau = std::fs::read_to_string(built.build.join("luau/main.luau")).unwrap();
    assert!(!luau.contains("rbxasset://rivet/"), "{luau}");
    assert!(built.in_studio.is_empty());
    let _ = std::fs::remove_dir_all(&top);
}

/// The game's numbers while a match runs: a save that changes only numbers
/// leaves it running, any other says in a line why it starts again; a number
/// the panel turns goes to the match at once and into its file, nothing else
/// of which changes; and two sets are kept to compare.
#[test]
fn dev_changes_numbers_in_a_match() {
    let _one = ONE.lock().unwrap_or_else(|failed| failed.into_inner());
    let top = std::env::temp_dir().join(format!("rivet-dev-numbers-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&top);
    let game = top.join("coins");
    std::fs::create_dir_all(&game).unwrap();
    let main = game.join("main.rivet");
    let read = || std::fs::read_to_string(&main).unwrap();
    let save = |from: &str, to: &str| {
        let text = read();
        assert!(text.contains(from), "{text}");
        // Slowly: the file is empty for a moment, as on a busy computer.
        std::fs::write(&main, "").unwrap();
        std::thread::sleep(Duration::from_millis(300));
        std::fs::write(&main, text.replace(from, to)).unwrap();
    };
    std::fs::write(
        &main,
        "-- How fast coins fall.
let FALL = 2.5    -- studs a second

let COINS = 3

for i in 1..COINS {
    let coin = Part(Name: \"Coin\", Position: Vector3(i * 4, 30, 0), Parent: workspace)
    every(0.1) {
        coin.Position -= Vector3(0, FALL / 10, 0)
    }
}
",
    )
    .unwrap();
    let plugins = top.join("Plugins");
    let (child, mut out) = start(&["dev"], &game, &[("RIVET_PLUGINS_DIR", &plugins)]);
    let line = out.wait_for("syncing with Studio on 127.0.0.1:");
    let port: u16 = line
        .split("127.0.0.1:")
        .nth(1)
        .and_then(|l| l.split(':').next())
        .unwrap()
        .parse()
        .unwrap();
    out.wait_for("watching");
    // Studio's own, while it has the place open.
    let lock = game.join("build/place.rbxl.lock");
    std::fs::write(&lock, "").unwrap();

    let version = std::cell::Cell::new(1);
    let starts = std::cell::Cell::new(0);
    // What a playtest that last started at `starts` hears of the next build.
    let sync = || {
        let (status, body) = ask(
            port,
            "GET",
            &format!(
                "/sync?after={}&good=0&playtest=1&starts={}&place=Play",
                version.get(),
                starts.get()
            ),
            "",
        );
        assert_eq!(status, 200);
        let build = json(&body);
        version.set(build.at("version").num().unwrap() as usize);
        assert!(build.get("error").is_none(), "{body}");
        let again = build.at("starts").num().unwrap() as usize;
        assert_eq!(build.get("model").is_some(), again > starts.get());
        if again > starts.get() {
            starts.set(again);
            format!("again: {}", build.get_str("why").unwrap())
        } else {
            build.get_str("said").unwrap().to_string()
        }
    };
    let numbers = |after: usize, have: usize| {
        let (status, body) = ask(
            port,
            "GET",
            &format!("/numbers?after={after}&have={have}"),
            "",
        );
        assert_eq!(status, 200);
        json(&body)
    };
    let post = |path: &str, body: String| ask(port, "POST", path, &body).0;

    let first = numbers(0, 0);
    let list = first.at("list").arr();
    assert_eq!(list.len(), 2, "{}", first.write());
    assert_eq!(first.get_str("values"), Some("2.5 3"));
    assert_eq!(list[0].get_str("name"), Some("FALL"));
    assert_eq!(list[0].get_str("when"), Some("now"));
    assert_eq!(list[0].get_str("above"), Some("How fast coins fall."));
    assert_eq!(list[0].get_str("beside"), Some("studs a second"));
    assert_eq!(list[1].get_str("when"), Some("start"));
    let code = first.get_str("code").unwrap().to_string();
    let seq = |j: &Json| j.at("seq").num().unwrap() as usize;
    let turn = |n: usize, value: f64| {
        let body = format!(r#"{{"code":"{code}","n":{n},"value":{value},"done":true}}"#);
        assert_eq!(post("/number", body), 200);
    };

    // The panel: the match has it before the file does, and the build that
    // follows has nothing to say.
    turn(1, 14.0);
    let now = numbers(seq(&first), usize::MAX);
    assert_eq!(now.get_str("values"), Some("14 3"));
    assert!(now.get("list").is_none());
    out.wait_for("FALL (main.rivet:2): 2.5 to 14");
    assert!(read().contains("\nlet FALL = 14.0   -- studs a second\n"));
    assert_eq!(sync(), "");
    assert_eq!(numbers(0, usize::MAX).get_str("values"), Some("14 3"));

    // Saves.
    save("14.0", "5");
    assert_eq!(
        sync(),
        "FALL (main.rivet:2) is now 5, and the match goes on"
    );
    save("-- How fast coins fall.", "-- How fast they fall.");
    assert_eq!(sync(), "");
    save("COINS = 3", "COINS = 4");
    assert_eq!(
        sync(),
        "again: COINS (main.rivet:4) is read only as the match starts"
    );
    save("FALL / 10", "FALL / 12");
    assert_eq!(
        sync(),
        "again: main.rivet:9 changes a number inside the code"
    );
    save("\"Coin\"", "\"Gold\"");
    assert_eq!(sync(), "again: main.rivet:7 changes more than a number");
    assert_eq!(
        post("/number", r#"{"code":"old","n":1,"value":9}"#.into()),
        409
    );

    // Two sets.
    let code = numbers(0, 0).get_str("code").unwrap().to_string();
    let turn = |n: usize, value: f64| {
        let body = format!(r#"{{"code":"{code}","n":{n},"value":{value},"done":true}}"#);
        assert_eq!(post("/number", body), 200);
    };
    assert_eq!(post("/compare", "{}".into()), 200);
    turn(1, 8.0);
    let b = numbers(0, usize::MAX);
    assert_eq!(b.get_str("playing"), Some("B"));
    assert_eq!(b.get_str("values"), Some("8 4"));
    assert_eq!(b.at("other").write(), r#"{"1":5}"#);
    out.wait_for("FALL (main.rivet:2): 5 to 8");
    assert_eq!(sync(), "");
    assert_eq!(post("/compare", "{}".into()), 200);
    let a = numbers(0, usize::MAX);
    assert_eq!(a.get_str("playing"), Some("A"));
    assert_eq!(a.get_str("values"), Some("5 4"));
    assert_eq!(a.at("other").write(), r#"{"1":8}"#);
    out.wait_for("FALL (main.rivet:2): 8 to 5");
    assert_eq!(sync(), "");
    assert!(game.join("build/compare.json").is_file());
    assert_eq!(post("/compare", r#"{"one":true}"#.into()), 200);
    assert!(numbers(0, usize::MAX).get("other").is_none());

    // A number the match read as it started, and the button that starts it
    // again: with the number in it.
    turn(2, 6.0);
    assert_eq!(
        numbers(0, usize::MAX).at("due").write(),
        "true",
        "a restart is due"
    );
    assert_eq!(post("/restart", "{}".into()), 200);
    assert_eq!(sync(), "again: you asked for it");
    assert!(read().contains("let COINS = 6\n"));
    assert!(lock.is_file(), "a build took Studio's lock away");
    drop(child);
    let _ = std::fs::remove_dir_all(&top);
}

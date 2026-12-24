//! Rivet's sync with Studio. While `rivet dev` runs it serves each build on
//! localhost, and Rivet's own Studio plugin (`sync/plugin.luau`) finds it
//! there, by itself, and keeps the open place in step with it. Chosen over
//! Studio's Script Sync, Studio's MCP server and Open Cloud's Instances API
//! (decisions.md, 2026-12-15; research/sync.md).
//!
//! The plugin asks on HTTP, which a plugin may do whatever the place's "Allow
//! HTTP Requests" says, once Studio has asked the owner, a single time, to let
//! it reach localhost (platform/roblox.md):
//!
//! ```text
//! GET  /rivet                     {"rivet":1,"protocol":1,"game":…,"dir":…,"version":…}
//! GET  /sync?after=V&good=G&place=P
//!                                 waits up to 15 s for a build after V, then
//!                                 that build, or 204 when none came
//! POST /synced                    what the plugin did with build G, which
//!                                 `rivet dev` prints
//! GET  /numbers?after=S&have=L    waits up to 15 s for the game's numbers to
//!                                 change after S (`tune.rs`): each one's
//!                                 value, what a slider needs of each when
//!                                 the list changed after L, and which of the
//!                                 two sets is played
//! POST /number                    the panel turned a number
//! POST /compare                   play the other set, or keep only this one
//! POST /restart                   the panel's button: the match starts again
//! POST /play                      `rivet play` or the editor asks for a
//!                                 playtest: the next `/sync` answer carries
//!                                 `play`, which one place takes
//! POST /output                    `{"lines":[{"side":…,"text":…,"kind":…}]}`:
//!                                 Studio's output in a playtest, which
//!                                 `rivet dev` prints with Rivet's lines
//! GET  /output?after=N            waits up to 15 s for the lines `rivet dev`
//!                                 printed after its Nth: `{"next":…,"lines":[…]}`
//! ```
//!
//! A running playtest asks `/sync` with `playtest` and `starts`, the count it
//! last started at: a build that rose it comes with its model and the reason
//! (`why`), and any other with what it changed (`said`), while the numbers
//! themselves come from `/numbers`.
//!
//! A build is JSON: its `version` (every build, good or not), `good` (the last
//! build that compiled), `owns` (where each instance Rivet owns sits in a
//! place), `whole` (the instances put in whole, by path, with a hash of each),
//! `authority`, `error` when the newest build failed, and `model` when the
//! plugin hasn't got build `good` yet: a model file in base64 whose roots are
//! Folders named `1`, `2`, … after the `owns` they fill. Roblox reads the model
//! itself (`SerializationService:DeserializeInstancesAsync`), so every class
//! and property Rivet's place files hold comes across as the place file would
//! hold it.

use std::io::{ErrorKind, Read, Write};
use std::net::{Ipv4Addr, Ipv6Addr, TcpListener, TcpStream};
use std::path::{Path, PathBuf};
use std::sync::{Arc, Condvar, Mutex};
use std::time::Duration;

use crate::archive;
use crate::json::{Json, obj};
use crate::place::{Dom, Instance, Value};
use crate::project::{self, Layout};
use crate::tune::{Build, Tune};

/// The plugin, as Studio runs it.
pub const PLUGIN_SOURCE: &str = include_str!("sync/plugin.luau");

/// Its panel with the game's numbers, a module inside it.
pub const PANEL_SOURCE: &str = include_str!("sync/panel.luau");

/// What the plugin and `rivet dev` speak; the plugin's `PROTOCOL` is the same.
pub const PROTOCOL: u32 = 1;

/// The start scripts of a build `rivet dev` sends: as `rivet place` writes
/// them, and they also let the plugin restart the game in a playtest. Each
/// run notes what the place held before the first; a later run takes out what
/// the runs before it made, keeping players and their characters, then counts
/// itself in `ReplicatedStorage`'s `RivetRun`, which tells each client's
/// plugin to restart its client (`plugin.luau`, `live`).
pub const LIVE_START: &str = include_str!("sync/start.server.luau");
pub const LIVE_CLIENT_START: &str = include_str!("sync/start.client.luau");

/// The ports `rivet dev` tries, first free first; the plugin asks each.
/// Rojo's 34872 and the window other sync tools scan, 34872 to 34881, are
/// left alone.
pub const PORTS: std::ops::RangeInclusive<u16> = 34890..=34894;

/// The plugin's file in Studio's plugins folder.
pub const PLUGIN_FILE: &str = "Rivet.rbxm";

/// How long a plugin's ask for the next build is held: as long as Roblox's
/// own Studio MCP plugin held its asks (studio-rust-mcp-server,
/// `LONG_POLL_DURATION`).
const WAIT: Duration = Duration::from_secs(15);

/// Where each instance Rivet owns sits in a place: the server's folder and
/// the client's.
pub const OWNS: [&[&str]; 2] = [
    &["ServerScriptService", "Rivet"],
    &["StarterPlayer", "StarterPlayerScripts", "Rivet"],
];

/// A build as the plugin gets it: its model, where each of its roots goes,
/// and the instances in it that go in whole.
pub struct Model {
    pub bytes: Vec<u8>,
    /// Where the instance in each root Folder goes, root `1` first: Rivet's
    /// two folders (`OWNS`), then each instance the game keeps in `place/`.
    pub owns: Vec<Vec<String>>,
    pub whole: Vec<(String, String)>,
    /// Stands for everything in Rivet's two folders but the game's own code,
    /// and for what the game keeps in `place/`.
    pub rest: String,
    pub kept: String,
}

/// The hash the plugin compares to know a whole instance changed.
fn whole_hash(dom: &Dom, at: usize) -> Result<String, String> {
    let mut alone = Dom::default();
    alone.graft(dom, at, None);
    let hash = archive::blake3(&alone.write()?);
    Ok(archive::hex(&hash[..16]))
}

/// The hash a kept instance is sent with: Studio's copy matches the file's
/// when the plugin's hash is this.
pub fn kept_hash(kept: &project::Kept) -> Result<String, String> {
    whole_hash(&kept.dom, kept.dom.roots[0])
}

/// The build's instances for a place: each instance of `OWNS` the game has,
/// in a Folder named for its place in `OWNS`, counted from 1.
pub fn model(layout: &Layout) -> Result<Model, String> {
    let live = |scripts: &[project::Script], start: &str| -> Vec<project::Script> {
        scripts
            .iter()
            .map(|s| project::Script {
                name: s.name.clone(),
                kind: s.kind,
                source: if s.name == "start" && s.kind != project::ScriptKind::Module {
                    start.to_string()
                } else {
                    s.source.clone()
                },
            })
            .collect()
    };
    let scripts = live(&layout.scripts, LIVE_START);
    let client_scripts = live(&layout.client_scripts, LIVE_CLIENT_START);
    let mut dom = Dom::default();
    let first = dom.add(Instance::new("Folder", "1"), None);
    let server = project::folder(&mut dom, &scripts, layout.packages.as_ref(), Some(first));
    project::mark(&mut dom, server, &layout.name);
    if !client_scripts.is_empty() {
        let second = dom.add(Instance::new("Folder", "2"), None);
        project::folder(
            &mut dom,
            &client_scripts,
            layout.client_packages.as_ref(),
            Some(second),
        );
    }
    let rest = {
        let folders: Vec<usize> = (1..=OWNS.len())
            .filter_map(|i| dom.child(None, &i.to_string()))
            .collect();
        let code: Vec<(usize, Value)> = folders
            .iter()
            .flat_map(|&f| dom.instances[f].children.clone())
            .flat_map(|rivet| dom.instances[rivet].children.clone())
            .filter(|&i| matches!(dom.instances[i].name().as_str(), "main" | "client"))
            .filter_map(|i| Some((i, dom.instances[i].get("Source")?.clone())))
            .collect();
        for (i, _) in &code {
            dom.instances[*i].set("Source", Value::String(Vec::new()));
        }
        let hash = archive::blake3(&dom.write()?);
        for (i, source) in code {
            dom.instances[i].set("Source", source);
        }
        archive::hex(&hash[..16])
    };
    let mut whole = Vec::new();
    for (i, path) in OWNS.iter().enumerate() {
        let Some(wrapper) = dom.child(None, &(i + 1).to_string()) else {
            continue;
        };
        if let Some(folder) = dom.child(Some(wrapper), path[path.len() - 1]) {
            wholes(&dom, folder, &path.join("/"), &mut whole)?;
        }
    }
    let mut owns: Vec<Vec<String>> = OWNS
        .iter()
        .map(|p| p.iter().map(|n| n.to_string()).collect())
        .collect();
    let api = crate::roblox::base_for(true);
    let mut kept = String::new();
    for k in &layout.kept {
        // A service's settings and an instance only Roblox makes go into the
        // place `rivet place` writes; Studio can't make a second of either.
        let class = &k.dom.instances[k.dom.roots[0]].class;
        if k.path.len() == 1 || api.class(class).is_some_and(|c| !api.classes[c].creatable) {
            continue;
        }
        owns.push(k.path.clone());
        let wrapper = dom.add(Instance::new("Folder", &owns.len().to_string()), None);
        dom.graft(&k.dom, k.dom.roots[0], Some(wrapper));
        let hash = kept_hash(k)?;
        kept.push_str(&hash);
        whole.push((k.key(), hash));
    }
    Ok(Model {
        bytes: dom.write()?,
        owns,
        whole,
        rest,
        kept,
    })
}

/// The classes Rivet writes itself, which the plugin changes in place; any
/// other, such as a package's model, is put in whole.
fn in_place(class: &str) -> bool {
    matches!(
        class,
        "Folder" | "Script" | "LocalScript" | "ModuleScript" | "StringValue"
    )
}

/// Each instance put in whole under `at`, by its path of names, with a hash
/// of it and everything in it, so the plugin puts it in again only when it
/// changed.
fn wholes(dom: &Dom, at: usize, key: &str, out: &mut Vec<(String, String)>) -> Result<(), String> {
    for &c in &dom.instances[at].children {
        let inst = &dom.instances[c];
        let path = format!("{key}/{}", inst.name());
        if in_place(&inst.class) {
            wholes(dom, c, &path, out)?;
        } else {
            out.push((path, whole_hash(dom, c)?));
        }
    }
    Ok(())
}

/// Base64, as `EncodingService:Base64Decode` reads it.
pub fn base64(bytes: &[u8]) -> String {
    const DIGITS: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut out = String::with_capacity(bytes.len().div_ceil(3) * 4);
    for chunk in bytes.chunks(3) {
        let b = [
            chunk[0],
            chunk.get(1).copied().unwrap_or(0),
            chunk.get(2).copied().unwrap_or(0),
        ];
        let n = (b[0] as u32) << 16 | (b[1] as u32) << 8 | b[2] as u32;
        for i in 0..4 {
            if i <= chunk.len() {
                out.push(DIGITS[(n >> (18 - 6 * i) & 63) as usize] as char);
            } else {
                out.push('=');
            }
        }
    }
    out
}

/// A good build's model as the plugin gets it: in base64, with what it puts
/// in whole.
struct Sent {
    base64: String,
    owns: Vec<Vec<String>>,
    whole: Vec<(String, String)>,
}

/// What `rivet dev` last built, as the plugin is told it.
#[derive(Default)]
struct State {
    /// Counts every build, good or not; 0 before the first.
    version: usize,
    /// The version of the last build that compiled; 0 before one.
    good: usize,
    model: Option<Arc<Sent>>,
    error: Option<String>,
    authority: bool,
    /// The places that have asked, by name, so each is said once.
    places: Vec<String>,
    /// Playtests asked for, counted from 1; and the last one a place took.
    play: usize,
    played: usize,
    /// Every line `rivet dev` printed for Studio, for `GET /output`.
    said: Vec<String>,
    /// The game's numbers, as the match has them.
    tune: Tune,
}

struct Shared {
    state: Mutex<State>,
    changed: Condvar,
    game: String,
    dir: String,
    /// The game's folder, where Studio's changes to what it keeps are written.
    root: PathBuf,
    /// Says a line from the plugin in `rivet dev`'s output.
    say: Box<dyn Fn(String) + Send + Sync>,
    /// The game's build folder, whose line maps name Rivet's lines in
    /// Studio's output.
    build: PathBuf,
}

impl Shared {
    /// A line in `rivet dev`'s output, kept for `GET /output`.
    fn tell(&self, line: String) {
        (self.say)(line.clone());
        let mut state = self.state.lock().unwrap();
        state.said.push(line);
        self.changed.notify_all();
    }
}

/// The server `rivet dev` runs for the plugin.
pub struct Server {
    shared: Arc<Shared>,
    pub port: u16,
}

impl Server {
    /// Listens on the first free port of `PORTS`, on this computer's own two
    /// addresses only, so nothing else reaches it: Studio asks at `localhost`,
    /// which is 127.0.0.1 or, first on many computers, ::1.
    pub fn start(
        game: &str,
        dir: &Path,
        say: impl Fn(String) + Send + Sync + 'static,
    ) -> Result<Server, String> {
        let files = project::game_of(dir).map_or(dir.to_path_buf(), |g| g.root);
        let build = dir.join("build");
        let shared = Arc::new(Shared {
            state: Mutex::new(State {
                tune: Tune::new(&files, &build),
                ..State::default()
            }),
            changed: Condvar::new(),
            game: game.to_string(),
            dir: shown(dir),
            root: dir.to_path_buf(),
            say: Box::new(say),
            build,
        });
        for port in PORTS {
            let Ok(listener) = TcpListener::bind((Ipv4Addr::LOCALHOST, port)) else {
                continue;
            };
            let six = match TcpListener::bind((Ipv6Addr::LOCALHOST, port)) {
                Ok(six) => Some(six),
                // Another program would answer Studio there.
                Err(e) if e.kind() == ErrorKind::AddrInUse => continue,
                // A computer without IPv6.
                Err(_) => None,
            };
            for listener in [Some(listener), six].into_iter().flatten() {
                let s = shared.clone();
                std::thread::spawn(move || {
                    for stream in listener.incoming().flatten() {
                        let s = s.clone();
                        std::thread::spawn(move || serve(stream, &s));
                    }
                });
            }
            let s = shared.clone();
            std::thread::spawn(move || write_numbers(&s));
            return Ok(Server { shared, port });
        }
        Err(format!(
            "ports {} to {} are all taken, so Studio can't sync: stop another `rivet dev`",
            PORTS.start(),
            PORTS.end()
        ))
    }

    /// A build that compiled: the plugin gets it at once. Gives whether it
    /// brings only what the panel turned, which the match has already.
    pub fn built(&self, built: &project::Built, authority: bool) -> Result<bool, String> {
        let model = model(&built.layout)?;
        let mut state = self.shared.state.lock().unwrap();
        state.version += 1;
        state.good = state.version;
        state.model = Some(Arc::new(Sent {
            base64: base64(&model.bytes),
            owns: model.owns,
            whole: model.whole,
        }));
        state.error = None;
        state.authority = authority;
        let starts = state.tune.starts;
        state.tune.built(Build {
            file: &built.file,
            numbers: &built.numbers,
            code: &built.code,
            rest: &format!("{} {authority}", model.rest),
            kept: &model.kept,
        });
        let quiet = state.good > 1 && state.tune.starts == starts && state.tune.said.is_empty();
        self.shared.changed.notify_all();
        Ok(quiet)
    }

    /// Asks the place for a playtest, which it starts once it has the
    /// newest build.
    pub fn play(&self) {
        let mut state = self.shared.state.lock().unwrap();
        state.play += 1;
        self.shared.changed.notify_all();
    }

    /// Whether a place has asked for builds.
    pub fn connected(&self) -> bool {
        !self.shared.state.lock().unwrap().places.is_empty()
    }

    /// A build that didn't: the plugin shows its errors, and the place
    /// keeps the last good build.
    pub fn failed(&self, error: &str) {
        let mut state = self.shared.state.lock().unwrap();
        state.version += 1;
        state.error = Some(error.to_string());
        self.shared.changed.notify_all();
    }
}

/// Writes what the panel turned into the game's files, once it has been still
/// for a moment.
fn write_numbers(shared: &Shared) {
    let mut state = shared.state.lock().unwrap();
    loop {
        state = match state.tune.waits() {
            None => shared.changed.wait(state).unwrap(),
            Some(left) if !left.is_zero() => shared.changed.wait_timeout(state, left).unwrap().0,
            Some(_) => {
                let said = state.tune.write();
                if said.is_empty() {
                    // Its file changed since the build: the next one knows
                    // where the number is now.
                    let wait = Duration::from_millis(500);
                    shared.changed.wait_timeout(state, wait).unwrap().0
                } else {
                    drop(state);
                    for line in said {
                        shared.tell(line);
                    }
                    shared.state.lock().unwrap()
                }
            }
        };
    }
}

/// A path as a person types it: Windows' canonical paths start with `\\?\`.
fn shown(path: &Path) -> String {
    let full = path.canonicalize().unwrap_or_else(|_| path.to_path_buf());
    full.display()
        .to_string()
        .trim_start_matches(r"\\?\")
        .to_string()
}

/// One HTTP request, as much of it as the plugin sends.
struct Request {
    method: String,
    path: String,
    query: Vec<(String, String)>,
    body: Vec<u8>,
}

impl Request {
    fn query(&self, key: &str) -> Option<&str> {
        self.query
            .iter()
            .find(|(k, _)| k == key)
            .map(|(_, v)| v.as_str())
    }
}

/// Reads a request: its line, its headers, and a body of `Content-Length`.
/// Anything larger than a plugin sends is refused.
fn read_request(stream: &mut TcpStream) -> Option<Request> {
    const MOST: usize = 1 << 20;
    let mut data = Vec::new();
    let mut buf = [0u8; 4096];
    let head_end = loop {
        if let Some(at) = data.windows(4).position(|w| w == b"\r\n\r\n") {
            break at;
        }
        let n = stream.read(&mut buf).ok()?;
        if n == 0 || data.len() > MOST {
            return None;
        }
        data.extend_from_slice(&buf[..n]);
    };
    let head = String::from_utf8_lossy(&data[..head_end]).to_string();
    let mut lines = head.split("\r\n");
    let mut first = lines.next()?.split(' ');
    let method = first.next()?.to_string();
    let target = first.next()?.to_string();
    let mut length = 0usize;
    for line in lines {
        if let Some((name, value)) = line.split_once(':')
            && name.trim().eq_ignore_ascii_case("content-length")
        {
            length = value.trim().parse().ok()?;
        }
    }
    if length > MOST {
        return None;
    }
    let mut body = data[head_end + 4..].to_vec();
    while body.len() < length {
        let n = stream.read(&mut buf).ok()?;
        if n == 0 {
            return None;
        }
        body.extend_from_slice(&buf[..n]);
    }
    body.truncate(length);
    let (path, query) = match target.split_once('?') {
        Some((p, q)) => (p.to_string(), q),
        None => (target.clone(), ""),
    };
    let query = query
        .split('&')
        .filter(|kv| !kv.is_empty())
        .map(|kv| {
            let (k, v) = kv.split_once('=').unwrap_or((kv, ""));
            (unescape(k), unescape(v))
        })
        .collect();
    Some(Request {
        method,
        path,
        query,
        body,
    })
}

/// A query's `%XX` and `+`, as `HttpService:UrlEncode` writes them.
fn unescape(s: &str) -> String {
    let b = s.as_bytes();
    let mut out = Vec::with_capacity(b.len());
    let mut i = 0;
    let hex = |c: u8| (c as char).to_digit(16);
    while i < b.len() {
        let pair = (i + 2 < b.len())
            .then(|| hex(b[i + 1]).zip(hex(b[i + 2])))
            .flatten();
        match (b[i], pair) {
            (b'+', _) => out.push(b' '),
            (b'%', Some((h, l))) => {
                out.push((h * 16 + l) as u8);
                i += 2;
            }
            (c, _) => out.push(c),
        }
        i += 1;
    }
    String::from_utf8_lossy(&out).into_owned()
}

fn serve(mut stream: TcpStream, shared: &Shared) {
    let _ = stream.set_read_timeout(Some(Duration::from_secs(10)));
    let Some(request) = read_request(&mut stream) else {
        return;
    };
    let (status, body) = answer(shared, &request);
    let reason = match status {
        200 => "OK",
        204 => "No Content",
        400 => "Bad Request",
        409 => "Conflict",
        _ => "Not Found",
    };
    let head = format!(
        "HTTP/1.1 {status} {reason}\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n",
        body.len()
    );
    let _ = stream.write_all(head.as_bytes());
    let _ = stream.write_all(body.as_bytes());
    let _ = stream.flush();
}

/// The answer to one request: its status and body.
fn answer(shared: &Shared, request: &Request) -> (u16, String) {
    match (request.method.as_str(), request.path.as_str()) {
        ("GET", "/rivet") => {
            let (version, starts) = {
                let state = shared.state.lock().unwrap();
                (state.version, state.tune.starts)
            };
            let info = obj![
                ("rivet", 1u32),
                ("protocol", PROTOCOL),
                ("game", shared.game.as_str()),
                ("dir", shared.dir.as_str()),
                ("version", version),
                ("starts", starts),
            ];
            (200, info.write())
        }
        ("GET", "/sync") => {
            let number = |key| {
                request
                    .query(key)
                    .and_then(|v| v.parse::<usize>().ok())
                    .unwrap_or(0)
            };
            let (after, mut good) = (number("after"), number("good"));
            let place = request.query("place").unwrap_or("a place").to_string();
            let mut state = shared.state.lock().unwrap();
            if !state.places.contains(&place) {
                state.places.push(place.clone());
                drop(state);
                shared.tell(format!("Studio connected: {place}"));
                state = shared.state.lock().unwrap();
            }
            let deadline = std::time::Instant::now() + WAIT;
            // A playtest asked for goes to the first place that asks after
            // it, once; never to a playtest's own server (`live`).
            let playtest = request.query("playtest").is_some();
            let wants_play = |s: &State| !playtest && s.play > s.played && s.good > 0;
            while state.version <= after && !wants_play(&state) {
                let left = deadline.saturating_duration_since(std::time::Instant::now());
                if left.is_zero() {
                    return (204, String::new());
                }
                state = shared.changed.wait_timeout(state, left).unwrap().0;
            }
            let play = wants_play(&state);
            if play {
                state.played = state.play;
            }
            // A match that goes on needs no model.
            if playtest
                && request.query("starts").is_some()
                && number("starts") == state.tune.starts
            {
                good = state.good;
            }
            let mut body = build_json(shared, &state, good);
            if play {
                let mut j = crate::json::parse(&body).unwrap_or(Json::Null);
                j.set("play", Json::from(state.play));
                body = j.write();
            }
            (200, body)
        }
        ("GET", "/numbers") => {
            let number = |key| {
                request
                    .query(key)
                    .and_then(|v| v.parse::<usize>().ok())
                    .unwrap_or(0)
            };
            let after = number("after");
            let mut state = shared.state.lock().unwrap();
            if request.query("began").is_some() {
                state.tune.began();
            }
            let deadline = std::time::Instant::now() + WAIT;
            while state.tune.seq <= after {
                let left = deadline.saturating_duration_since(std::time::Instant::now());
                if left.is_zero() {
                    return (204, String::new());
                }
                state = shared.changed.wait_timeout(state, left).unwrap().0;
            }
            (200, state.tune.json(number("have")).write())
        }
        ("POST", "/number") => {
            let Ok(sent) = crate::json::parse(&String::from_utf8_lossy(&request.body)) else {
                return (400, "{}".into());
            };
            let (Some(n), Some(value)) = (sent.at("n").num(), sent.at("value").num()) else {
                return (400, "{}".into());
            };
            let done = matches!(sent.at("done"), Json::Bool(true));
            let mut state = shared.state.lock().unwrap();
            let code = sent.get_str("code").unwrap_or("");
            if n < 1.0 || !state.tune.set(code, n as usize - 1, value, done) {
                return (
                    409,
                    obj![("error", "the game's code changed: turn it again")].write(),
                );
            }
            shared.changed.notify_all();
            (200, obj![("seq", state.tune.seq)].write())
        }
        ("POST", "/compare") => {
            let sent = crate::json::parse(&String::from_utf8_lossy(&request.body));
            let mut state = shared.state.lock().unwrap();
            if sent.is_ok_and(|s| matches!(s.at("one"), Json::Bool(true))) {
                state.tune.one();
            } else {
                state.tune.flip();
            }
            shared.changed.notify_all();
            (200, obj![("seq", state.tune.seq)].write())
        }
        ("POST", "/restart") => {
            let mut state = shared.state.lock().unwrap();
            if state.tune.restart() {
                state.version += 1;
            }
            shared.changed.notify_all();
            (200, obj![("starts", state.tune.starts)].write())
        }
        ("POST", "/play") => {
            let mut state = shared.state.lock().unwrap();
            state.play += 1;
            shared.changed.notify_all();
            (200, obj![("play", state.play)].write())
        }
        ("POST", "/output") => {
            let Ok(sent) = crate::json::parse(&String::from_utf8_lossy(&request.body)) else {
                return (400, "{}".into());
            };
            let side = sent.get_str("side").unwrap_or("studio");
            let maps = [
                read_map(&shared.build.join("luau/main.luau.map")),
                read_map(&shared.build.join("luau/client.luau.map")),
            ];
            for line in sent.at("lines").arr() {
                let text = line.get_str("text").unwrap_or("");
                let kind = line.get_str("kind").unwrap_or("");
                let side = line.get_str("side").unwrap_or(side);
                for l in output_lines(side, kind, text, maps[0].as_ref(), maps[1].as_ref()) {
                    shared.tell(l);
                }
            }
            (200, "{}".into())
        }
        ("GET", "/output") => {
            let after = request
                .query("after")
                .and_then(|v| v.parse::<usize>().ok())
                .unwrap_or(0);
            let mut state = shared.state.lock().unwrap();
            let deadline = std::time::Instant::now() + WAIT;
            while state.said.len() <= after {
                let left = deadline.saturating_duration_since(std::time::Instant::now());
                if left.is_zero() {
                    break;
                }
                state = shared.changed.wait_timeout(state, left).unwrap().0;
            }
            let lines: Vec<Json> = state
                .said
                .iter()
                .skip(after)
                .map(|l| Json::from(l.as_str()))
                .collect();
            (
                200,
                obj![("next", state.said.len()), ("lines", lines)].write(),
            )
        }
        ("POST", "/synced") => {
            let Ok(said) = crate::json::parse(&String::from_utf8_lossy(&request.body)) else {
                return (400, "{}".into());
            };
            let place = said.get_str("place").unwrap_or("a place");
            let version = said.at("version").num().unwrap_or(0.0);
            let what = said.get_str("said").unwrap_or("synced");
            let ms = said.at("ms").num().unwrap_or(0.0);
            shared.tell(format!(
                "Studio has build {version} in {place}: {what} ({ms} ms)"
            ));
            for name in said.at("edited").arr() {
                if let Some(name) = name.str() {
                    shared.tell(format!(
                        "  {name} was changed in Studio; the build put Rivet's back. Change the .rivet file instead"
                    ));
                }
            }
            (200, "{}".into())
        }
        ("POST", "/kept") => kept(shared, &request.body),
        _ => (404, "{}".into()),
    }
}

fn read_map(path: &Path) -> Option<crate::linemap::LineMap> {
    crate::linemap::LineMap::from_json(&std::fs::read_to_string(path).ok()?).ok()
}

/// One message of Studio's output as `rivet dev` prints it: each line after
/// the side it came from, a warning or error marked, and every line of
/// Rivet's Luau named by its Rivet line, `main.rivet:12`, which an editor's
/// terminal links to the file.
pub fn output_lines(
    side: &str,
    kind: &str,
    text: &str,
    server: Option<&crate::linemap::LineMap>,
    client: Option<&crate::linemap::LineMap>,
) -> Vec<String> {
    let text = crate::publish::translate(text, server, client);
    let mark = match kind {
        "MessageError" => "error: ",
        "MessageWarning" => "warning: ",
        _ => "",
    };
    text.lines()
        .enumerate()
        .map(|(i, line)| {
            if i == 0 {
                format!("[{side}] {mark}{line}")
            } else {
                format!("[{side}]   {line}")
            }
        })
        .collect()
}

/// Studio's copy of an instance the game keeps, or one the owner asked to
/// keep (`keep`), written to its file in `place/`. Answers the hash the next
/// build sends it with, so the plugin doesn't put it in again.
fn kept(shared: &Shared, body: &[u8]) -> (u16, String) {
    let Ok(said) = crate::json::parse(&String::from_utf8_lossy(body)) else {
        return (400, "{}".into());
    };
    let key = said.get_str("key").unwrap_or("");
    let Some(path) = project::kept_path(key) else {
        return (400, obj![("error", "not a path Rivet keeps")].write());
    };
    let known = shared
        .state
        .lock()
        .unwrap()
        .model
        .as_ref()
        .is_some_and(|m| m.owns.iter().skip(OWNS.len()).any(|p| *p == path));
    let asked = matches!(said.at("keep"), Json::Bool(true));
    if !known && !asked {
        return (400, obj![("error", "the game doesn't keep this")].write());
    }
    // Studio's copy came from the file as it was when Studio last had it
    // (`seen`); a file changed since then is the truth, and goes to Studio.
    if let Some(seen) = said.get_str("seen") {
        let file = project::kept_file(&shared.root, &path);
        let now = project::read_kept(&file).and_then(|dom| {
            kept_hash(&project::Kept {
                path: path.clone(),
                file,
                dom,
            })
        });
        if now.is_ok_and(|now| now != seen) {
            (shared.say)(format!(
                "Studio's {} not written: its file changed since Studio had it",
                path.join(".")
            ));
            return (
                409,
                obj![(
                    "error",
                    "its file changed in the project, and Studio gets that"
                )]
                .write(),
            );
        }
    }
    let Some(bytes) = said.get_str("model").and_then(from_base64) else {
        return (400, obj![("error", "no model")].write());
    };
    if path.starts_with(&crate::assets::PLACE.map(String::from)) {
        (shared.say)(format!(
            "Studio's {} not written: the build makes it from its file, so change that",
            path.join(".")
        ));
        return (
            400,
            obj![("error", "it is made from the game's own file")].write(),
        );
    }
    match project::write_kept(&shared.root, &path, &bytes).and_then(|k| {
        let hash = kept_hash(&k)?;
        Ok((k, hash))
    }) {
        Ok((k, hash)) => {
            let file = k.file.strip_prefix(&shared.root).unwrap_or(&k.file);
            (shared.say)(format!(
                "Studio {} {}: wrote {}",
                if known { "changed" } else { "keeps" },
                path.join("."),
                file.display()
            ));
            (200, obj![("hash", hash.as_str())].write())
        }
        Err(e) => {
            (shared.say)(format!("Studio's {} not written: {e}", path.join(".")));
            (400, obj![("error", e.as_str())].write())
        }
    }
}

/// Base64 as `EncodingService:Base64Encode` writes it.
pub fn from_base64(text: &str) -> Option<Vec<u8>> {
    let mut out = Vec::with_capacity(text.len() / 4 * 3);
    let (mut acc, mut bits) = (0u32, 0);
    for c in text.bytes() {
        let v = match c {
            b'A'..=b'Z' => c - b'A',
            b'a'..=b'z' => c - b'a' + 26,
            b'0'..=b'9' => c - b'0' + 52,
            b'+' => 62,
            b'/' => 63,
            b'=' => break,
            b'\r' | b'\n' => continue,
            _ => return None,
        };
        acc = (acc << 6) | v as u32;
        bits += 6;
        if bits >= 8 {
            bits -= 8;
            out.push((acc >> bits) as u8);
            acc &= (1 << bits) - 1;
        }
    }
    Some(out)
}

/// A build as JSON, with its model when the plugin's good build isn't it.
fn build_json(shared: &Shared, state: &State, have: usize) -> String {
    let owns: Vec<Json> = state
        .model
        .iter()
        .flat_map(|m| m.owns.iter())
        .map(|p| Json::Arr(p.iter().map(|n| Json::from(n.as_str())).collect()))
        .collect();
    let mut out = obj![
        ("rivet", 1u32),
        ("protocol", PROTOCOL),
        ("game", shared.game.as_str()),
        ("version", state.version),
        ("good", state.good),
        ("starts", state.tune.starts),
        ("why", state.tune.why.as_str()),
        ("said", state.tune.said.as_str()),
        (
            "authority",
            if state.authority {
                "server"
            } else {
                "automatic"
            }
        ),
    ];
    if let Some(model) = &state.model {
        out.set("owns", Json::Arr(owns));
        out.set(
            "whole",
            Json::Obj(
                model
                    .whole
                    .iter()
                    .map(|(k, h)| (k.clone(), Json::from(h.as_str())))
                    .collect(),
            ),
        );
        if have != state.good {
            out.set("model", Json::from(model.base64.as_str()));
        }
    }
    if let Some(error) = &state.error {
        out.set("error", Json::from(error.as_str()));
    }
    out.write()
}

/// Studio's plugins folder for this user, where Studio loads plugins from
/// files when it starts: `%LOCALAPPDATA%\Roblox\Plugins` on Windows,
/// `~/Documents/Roblox/Plugins` on macOS, where `rojo plugin install`,
/// rojohub and Tripwire put theirs; `$RIVET_PLUGINS_DIR` in its place. None where Studio
/// was never installed, or where it doesn't run.
pub fn plugins_dir() -> Option<PathBuf> {
    if let Some(dir) = std::env::var_os("RIVET_PLUGINS_DIR").filter(|d| !d.is_empty()) {
        return Some(PathBuf::from(dir));
    }
    let roblox = if cfg!(windows) {
        PathBuf::from(std::env::var_os("LOCALAPPDATA")?).join("Roblox")
    } else if cfg!(target_os = "macos") {
        PathBuf::from(std::env::var_os("HOME")?)
            .join("Documents")
            .join("Roblox")
    } else {
        return None;
    };
    roblox.is_dir().then(|| roblox.join("Plugins"))
}

/// The plugin as a model file: one Script, which Studio runs as a plugin,
/// with its panel in it.
pub fn plugin_model() -> Result<Vec<u8>, String> {
    let mut dom = Dom::default();
    let mut script = Instance::new("Script", "Rivet");
    script.set("Source", Value::String(PLUGIN_SOURCE.as_bytes().to_vec()));
    let script = dom.add(script, None);
    let mut panel = Instance::new("ModuleScript", "Panel");
    panel.set("Source", Value::String(PANEL_SOURCE.as_bytes().to_vec()));
    dom.add(panel, Some(script));
    dom.write()
}

/// What putting the plugin in did.
pub enum Installed {
    /// Written, new or newer; Studio loads it when it next starts.
    Written(PathBuf),
    /// Already there as this Rivet has it.
    Same(PathBuf),
    /// No Studio for this user here.
    NoStudio,
}

/// Puts the plugin in Studio's plugins folder, unless it is there already.
pub fn install_plugin() -> Result<Installed, String> {
    let Some(dir) = plugins_dir() else {
        return Ok(Installed::NoStudio);
    };
    let file = dir.join(PLUGIN_FILE);
    let bytes = plugin_model()?;
    if std::fs::read(&file).is_ok_and(|b| b == bytes) {
        return Ok(Installed::Same(file));
    }
    std::fs::create_dir_all(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    std::fs::write(&file, &bytes).map_err(|e| format!("{}: {e}", file.display()))?;
    Ok(Installed::Written(file))
}

//! Open Cloud, for `rivet publish` and `rivet errors`.
//!
//! Rust's standard library has no HTTPS, and the compiler has no
//! dependencies, so requests go through the system's `curl`, which Windows
//! (since Windows 10 1803), macOS and Linux all ship. The Open Cloud key comes
//! from `$ROBLOX_API_KEY` and reaches curl through its standard input, never
//! its command line, so other programs can't read it from the process list.
//! Where the network adds the key to every request itself, as the cloud
//! environment does, the variable can be left unset. `$RIVET_CLOUD` points
//! every request at another address, for the tests' stand-in server.
//!
//! API references, read 2026-12-14:
//! <https://create.roblox.com/docs/cloud/guides/usage-place-publishing>
//! <https://create.roblox.com/docs/cloud/reference/features/observability>

use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::time::{Duration, Instant};

use crate::json::Json;

const ROBLOX: &str = "https://apis.roblox.com";

/// Where Open Cloud is: `$RIVET_CLOUD`, or Roblox's own address.
pub fn base() -> String {
    std::env::var("RIVET_CLOUD")
        .ok()
        .filter(|b| !b.is_empty())
        .unwrap_or_else(|| ROBLOX.into())
        .trim_end_matches('/')
        .to_string()
}

/// What a request sends.
pub enum Body<'a> {
    None,
    Json(String),
    /// A form of parts: text, or a file sent as bytes.
    Form(Vec<(&'a str, Part<'a>)>),
    /// A file's bytes, as they are.
    Bytes(&'a Path),
}

pub enum Part<'a> {
    Text(String),
    File(&'a Path),
    /// A file sent with its media type, `audio/ogg`.
    Typed(&'a Path, &'a str),
}

/// One request's answer: its status and what it sent back.
pub struct Answer {
    pub status: u16,
    pub body: Vec<u8>,
}

impl Answer {
    pub fn text(&self) -> String {
        String::from_utf8_lossy(&self.body).into_owned()
    }
}

/// A temporary file, removed when dropped.
struct Temp(PathBuf);

impl Temp {
    fn new(what: &str) -> Temp {
        use std::sync::atomic::{AtomicUsize, Ordering};
        static N: AtomicUsize = AtomicUsize::new(0);
        let n = N.fetch_add(1, Ordering::Relaxed);
        Temp(std::env::temp_dir().join(format!("rivet-{}-{n}-{what}", std::process::id())))
    }
}

impl Drop for Temp {
    fn drop(&mut self) {
        let _ = std::fs::remove_file(&self.0);
    }
}

/// Quotes a value for curl's config file.
fn quoted(s: &str) -> String {
    format!("\"{}\"", s.replace('\\', "\\\\").replace('"', "\\\""))
}

/// Sends one request. `to`, when given, takes what comes back in place of
/// the answer's body, for a download.
pub fn send(method: &str, url: &str, body: &Body, to: Option<&Path>) -> Result<Answer, String> {
    send_with(method, url, &[], body, to)
}

/// `send`, with headers of its own, such as the `Wally-Version` that
/// Wally's registry asks for (`packages`).
pub fn send_with(
    method: &str,
    url: &str,
    headers: &[(&str, &str)],
    body: &Body,
    to: Option<&Path>,
) -> Result<Answer, String> {
    send_opts(method, url, headers, body, to, false)
}

/// A GET whose answer may send it on to another address, as pesde's
/// registry sends a package's files from its storage, downloaded to `to`.
pub fn get_following(url: &str, to: &Path) -> Result<Answer, String> {
    send_opts("GET", url, &[], &Body::None, Some(to), true)
}

/// `get_following` with headers of its own, such as a GitHub login for a
/// private release's file (`update`). curl sends them on only to the same
/// host, so a login never reaches where the file is stored.
pub fn get_following_with(
    url: &str,
    headers: &[(&str, &str)],
    to: &Path,
) -> Result<Answer, String> {
    send_opts("GET", url, headers, &Body::None, Some(to), true)
}

/// While a folder above has `tools/roblox-stopped`, nothing is asked with the
/// key: whoever told us to stop takes the file away (`tools/roblox-run.py`).
fn stopped() -> Result<(), String> {
    let here = std::env::current_dir().unwrap_or_default();
    here.ancestors()
        .find_map(|folder| std::fs::read_to_string(folder.join("tools/roblox-stopped")).ok())
        .map_or(Ok(()), |why| Err(why.trim().into()))
}

fn send_opts(
    method: &str,
    url: &str,
    headers: &[(&str, &str)],
    body: &Body,
    to: Option<&Path>,
    follow: bool,
) -> Result<Answer, String> {
    if url.starts_with(ROBLOX) {
        stopped()?;
    }
    // The config goes to curl's standard input: the key, and the headers.
    let mut config = String::new();
    for (name, value) in headers {
        config.push_str(&format!(
            "header = {}\n",
            quoted(&format!("{name}: {value}"))
        ));
    }
    if let Ok(key) = std::env::var("ROBLOX_API_KEY") {
        let key = key.trim();
        // A key is sent only to Open Cloud, never to the addresses it hands
        // out for downloads and uploads.
        if !key.is_empty() && url.starts_with(&base()) {
            config.push_str(&format!(
                "header = {}\n",
                quoted(&format!("x-api-key: {key}"))
            ));
        }
    }
    let out = Temp::new("answer");
    let data = Temp::new("body");
    let mut cmd = Command::new("curl");
    cmd.args(["-sS", "-K", "-", "-X", method, "-w", "%{http_code}"])
        .arg("-o")
        .arg(to.unwrap_or(&out.0));
    if to.is_some() {
        // Roblox's downloads come gzipped, and say so.
        cmd.arg("--compressed");
    }
    if follow {
        cmd.args(["-L", "--max-redirs", "5"]);
    }
    match body {
        Body::None => {}
        Body::Json(text) => {
            std::fs::write(&data.0, text).map_err(|e| e.to_string())?;
            config.push_str("header = \"Content-Type: application/json\"\n");
            cmd.arg("--data-binary")
                .arg(format!("@{}", data.0.display()));
        }
        Body::Bytes(path) => {
            config.push_str("header = \"Content-Type: application/octet-stream\"\n");
            cmd.arg("--data-binary").arg(format!("@{}", path.display()));
        }
        Body::Form(parts) => {
            for (name, part) in parts {
                match part {
                    Part::Text(text) => {
                        cmd.arg("--form-string").arg(format!("{name}={text}"));
                    }
                    Part::Typed(path, kind) => {
                        // Quoted, so a `;` or `,` in the name stays the name's.
                        let quoted = path
                            .display()
                            .to_string()
                            .replace('\\', "\\\\")
                            .replace('"', "\\\"");
                        cmd.arg("-F")
                            .arg(format!("{name}=@\"{quoted}\";type={kind}"));
                    }
                    Part::File(path) => {
                        cmd.arg("-F").arg(format!(
                            "{name}=@{};type=application/octet-stream",
                            path.display()
                        ));
                    }
                }
            }
        }
    }
    cmd.arg(url)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped());
    let mut child = cmd
        .spawn()
        .map_err(|e| format!("could not run curl, which Rivet sends requests with: {e}"))?;
    child
        .stdin
        .take()
        .ok_or("curl took no input")?
        .write_all(config.as_bytes())
        .map_err(|e| e.to_string())?;
    let done = child.wait_with_output().map_err(|e| e.to_string())?;
    if !done.status.success() {
        return Err(format!(
            "{method} {url} failed: {}",
            String::from_utf8_lossy(&done.stderr).trim()
        ));
    }
    let status = String::from_utf8_lossy(&done.stdout)
        .trim()
        .parse()
        .map_err(|_| format!("{method} {url}: curl gave no status"))?;
    let body = match to {
        Some(_) => Vec::new(),
        None => std::fs::read(&out.0).unwrap_or_default(),
    };
    Ok(Answer { status, body })
}

/// How long a request waits out Roblox's limits (429) before it gives up:
/// `$RIVET_PATIENCE` seconds, else `usual`. The limits are shared by every
/// run that uses the key.
pub fn patience(usual: u64) -> Duration {
    Duration::from_secs(
        std::env::var("RIVET_PATIENCE")
            .ok()
            .and_then(|s| s.trim().parse().ok())
            .unwrap_or(usual),
    )
}

/// The patience of a usual request, in seconds.
pub const USUAL: u64 = 330;

/// Why a request got no answer to use.
#[derive(Debug, Clone, PartialEq)]
pub enum Fail {
    /// Roblox's limit held for longer than the request's patience: nothing
    /// is wrong with the run, only too many share the key or the place.
    Busy(String),
    /// Anything else, said as a person reads it.
    Other(String),
}

impl Fail {
    pub fn text(self) -> String {
        match self {
            Fail::Busy(s) | Fail::Other(s) => s,
        }
    }
}

impl From<String> for Fail {
    fn from(s: String) -> Fail {
        Fail::Other(s)
    }
}

impl From<&str> for Fail {
    fn from(s: &str) -> Fail {
        Fail::Other(s.to_string())
    }
}

/// A time as a person says it: `45 s`, `5 minutes`.
fn lasting(d: Duration) -> String {
    let s = d.as_secs();
    match s {
        0..=119 => format!("{s} s"),
        _ if s.is_multiple_of(60) => format!("{} minutes", s / 60),
        _ => format!("{} min {} s", s / 60, s % 60),
    }
}

/// Sends a request to Open Cloud. Roblox's limit (429) is waited out for up
/// to `patience`, and said on standard error once it lasts, with how long it
/// has been and may be; a server's hiccup (5xx) is tried again nine times.
/// Any other answer is given back, a refused key as an error that says what
/// it may lack.
pub fn request(
    method: &str,
    path: &str,
    body: &Body,
    scope: &str,
    patience: Duration,
) -> Result<Answer, Fail> {
    let answer = asked(method, path, body, patience, true)?;
    match answer.status {
        401 | 403 => Err(Fail::Other(refused_key(method, path, &answer, scope))),
        _ => Ok(answer),
    }
}

/// `request`, for what must not reach Roblox twice, such as an upload: only
/// its limit is waited out, which says that nothing was taken. Whatever else
/// it answers is given back.
pub fn request_once(
    method: &str,
    path: &str,
    body: &Body,
    patience: Duration,
) -> Result<Answer, Fail> {
    asked(method, path, body, patience, false)
}

/// Whether a request that failed never left this computer, by curl's words:
/// it didn't start, or found nobody to talk to.
pub fn never_left(failed: &str) -> bool {
    let codes = ["(5)", "(6)", "(7)", "(35)"].map(|c| format!("curl: {c}"));
    failed.starts_with("could not run curl")
        || failed.contains("CONNECT tunnel failed")
        || codes.iter().any(|c| failed.contains(c))
}

/// What a refused key may lack.
pub fn refused_key(method: &str, path: &str, answer: &Answer, scope: &str) -> String {
    format!(
        "{method} {path} answered {}: {}\nThe Open Cloud key is missing, \
         or lacks `{scope}` for this game: add it on Creator Hub, under the \
         key's Access Permissions.",
        answer.status,
        answer.text().trim()
    )
}

fn asked(
    method: &str,
    path: &str,
    body: &Body,
    patience: Duration,
    again: bool,
) -> Result<Answer, Fail> {
    let url = format!("{}{path}", base());
    let mut wait = 1;
    let mut hiccups = 0;
    let mut busy: Option<Instant> = None;
    let mut say_at = Duration::from_secs(10);
    let mut said = false;
    loop {
        let answer = send(method, &url, body, None)?;
        match answer.status {
            429 => {
                let waited = busy.get_or_insert_with(Instant::now).elapsed();
                let why = Json::parse(&answer.text())
                    .ok()
                    .and_then(|j| j.get_str("detail").map(|d| d.trim().to_string()))
                    .filter(|d| !d.is_empty())
                    .map_or(String::new(), |d| format!(" ({d})"));
                if waited >= patience {
                    return Err(Fail::Busy(format!(
                        "Roblox's limit held for {}{why}",
                        lasting(waited)
                    )));
                }
                if waited >= say_at {
                    eprintln!(
                        "waiting for Roblox's limit: {} so far, {} at most{why}",
                        lasting(waited),
                        lasting(patience)
                    );
                    say_at = waited * 2;
                    said = true;
                }
                // Runs that wait together don't ask together: each waits up
                // to a quarter more or less.
                let part = std::time::SystemTime::now()
                    .duration_since(std::time::UNIX_EPOCH)
                    .map_or(0, |t| u64::from(t.subsec_micros() % 500));
                let turn = Duration::from_millis(wait * (750 + part));
                std::thread::sleep(turn.min(patience - waited));
                wait = (wait * 2).min(15);
            }
            500 | 502..=504 if again && hiccups < 9 => {
                hiccups += 1;
                std::thread::sleep(Duration::from_secs(wait));
                wait = (wait * 2).min(15);
            }
            _ => {
                if let Some(since) = busy.filter(|_| said) {
                    eprintln!("went on after {}", lasting(since.elapsed()));
                }
                return Ok(answer);
            }
        }
    }
}

/// An answer's JSON, or an error for any status but 2xx.
pub fn read_answer(method: &str, path: &str, answer: &Answer) -> Result<Json, String> {
    let text = answer.text();
    match answer.status {
        200..=299 if text.trim().is_empty() => Ok(Json::Obj(Vec::new())),
        200..=299 => Json::parse(&text).map_err(|e| format!("{method} {path}: {e}")),
        status => Err(format!(
            "{method} {path} answered {status}: {}",
            text.trim()
        )),
    }
}

/// Sends a request to Open Cloud and reads its JSON answer (`request`); any
/// answer but 2xx is an error.
pub fn call(method: &str, path: &str, body: &Body, scope: &str) -> Result<Json, String> {
    let answer = request(method, path, body, scope, patience(USUAL)).map_err(Fail::text)?;
    read_answer(method, path, &answer)
}

/// A JSON value's number, written as a number or as a string.
pub fn number(v: Option<&Json>) -> Option<u64> {
    match v? {
        Json::Num(n) | Json::Str(n) => n.parse().ok(),
        _ => None,
    }
}

/// The game a place is in.
pub fn universe_of(place: u64) -> Result<u64, String> {
    let answer = call(
        "GET",
        &format!("/universes/v1/places/{place}/universe"),
        &Body::None,
        "",
    )?;
    number(answer.get("universeId")).ok_or_else(|| format!("place {place} is in no game"))
}

/// Runs `script` as a Luau execution task on a server of the place, as it is
/// on Roblox, and gives what it printed, a warning marked `[warning]`. A task
/// that stops is an error with its message. Open Cloud's Luau Execution API,
/// read 2026-12-15:
/// <https://create.roblox.com/docs/cloud/reference/features/luau-execution>
pub fn luau_task(universe: u64, place: u64, script: &str) -> Result<String, String> {
    run_task(universe, place, script, None)
}

/// `luau_task` of a script that returns `{ BinaryOutput = ... }`, whose bytes
/// are downloaded to `to`.
pub fn luau_task_bytes(
    universe: u64,
    place: u64,
    script: &str,
    to: &Path,
) -> Result<String, String> {
    run_task(universe, place, script, Some(to))
}

fn run_task(universe: u64, place: u64, script: &str, to: Option<&Path>) -> Result<String, String> {
    const SCOPE: &str = "universe.place.luau-execution-session:write";
    let mut body = Json::Obj(vec![
        ("script".into(), Json::Str(script.to_string())),
        ("timeout".into(), Json::Str("60s".into())),
    ]);
    if to.is_some() {
        body = match body {
            Json::Obj(mut fields) => {
                fields.push(("enableBinaryOutput".into(), Json::Bool(true)));
                Json::Obj(fields)
            }
            other => other,
        };
    }
    let mut task = call(
        "POST",
        &format!("/cloud/v2/universes/{universe}/places/{place}/luau-execution-session-tasks"),
        &Body::Json(body.write()),
        SCOPE,
    )?;
    let path = task
        .get_str("path")
        .ok_or("Open Cloud gave the task no path")?
        .to_string();
    let started = Instant::now();
    loop {
        let state = task.get_str("state").unwrap_or("");
        if matches!(state, "COMPLETE" | "FAILED" | "CANCELLED") {
            break;
        }
        if started.elapsed().as_secs() > 180 {
            return Err(format!("the task is still {state} after 3 minutes: {path}"));
        }
        std::thread::sleep(Duration::from_secs(1));
        task = call("GET", &format!("/cloud/v2/{path}"), &Body::None, SCOPE)?;
    }
    let mut printed = String::new();
    let mut token = String::new();
    loop {
        let mut query = "view=STRUCTURED&maxPageSize=10000".to_string();
        if !token.is_empty() {
            query.push_str("&pageToken=");
            query.push_str(&token);
        }
        let page = call(
            "GET",
            &format!("/cloud/v2/{path}/logs?{query}"),
            &Body::None,
            SCOPE,
        )?;
        for chunk in page.at("luauExecutionSessionTaskLogs").arr() {
            for m in chunk.at("structuredMessages").arr() {
                match m.get_str("messageType").unwrap_or("OUTPUT") {
                    "OUTPUT" | "INFO" => {}
                    kind => printed.push_str(&format!("[{}] ", kind.to_lowercase())),
                }
                printed.push_str(m.get_str("message").unwrap_or(""));
                printed.push('\n');
            }
        }
        token = page.get_str("nextPageToken").unwrap_or("").to_string();
        if token.is_empty() {
            break;
        }
    }
    match task.get_str("state") {
        Some("COMPLETE") => {
            if let Some(to) = to {
                let from = task
                    .get_str("binaryOutputUri")
                    .ok_or("Open Cloud gave the task's file no address")?;
                let answer = send("GET", from, &Body::None, Some(to))?;
                if answer.status != 200 {
                    return Err(format!("the task's file: status {}", answer.status));
                }
            }
            Ok(printed)
        }
        state => Err(format!(
            "the task {}: {}\n{printed}",
            state.unwrap_or("ended").to_lowercase(),
            task.at("error.message").str().unwrap_or("")
        )),
    }
}

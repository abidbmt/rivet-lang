//! Open Cloud, for `anvil publish` and `anvil errors`.
//!
//! Rust's standard library has no HTTPS, and the compiler has no
//! dependencies, so requests go through the system's `curl`, which Windows
//! (since Windows 10 1803), macOS and Linux all ship. The Open Cloud key comes
//! from `$ROBLOX_API_KEY` and reaches curl through its standard input, never
//! its command line, so other programs can't read it from the process list.
//! Where the network adds the key to every request itself, as the cloud
//! environment does, the variable can be left unset. `$ANVIL_CLOUD` points
//! every request at another address, for the tests' stand-in server.
//!
//! API references, read 2026-12-14:
//! <https://create.roblox.com/docs/cloud/guides/usage-place-publishing>
//! <https://create.roblox.com/docs/cloud/reference/features/observability>

use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};

use crate::json::Json;

/// Where Open Cloud is: `$ANVIL_CLOUD`, or Roblox's own address.
pub fn base() -> String {
    std::env::var("ANVIL_CLOUD")
        .ok()
        .filter(|b| !b.is_empty())
        .unwrap_or_else(|| "https://apis.roblox.com".into())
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
        Temp(std::env::temp_dir().join(format!("anvil-{}-{n}-{what}", std::process::id())))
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

fn send_opts(
    method: &str,
    url: &str,
    headers: &[(&str, &str)],
    body: &Body,
    to: Option<&Path>,
    follow: bool,
) -> Result<Answer, String> {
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
        .map_err(|e| format!("could not run curl, which Anvil sends requests with: {e}"))?;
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

/// Sends a request to Open Cloud and reads its JSON answer. A busy minute
/// (429) and a server's hiccup (5xx) are waited out, a busy minute for up to
/// five, since the key's 5 tasks a minute are shared by every run that uses
/// it; any other answer but 2xx is an error that says what the key may lack.
pub fn call(method: &str, path: &str, body: &Body, scope: &str) -> Result<Json, String> {
    let url = format!("{}{path}", base());
    let mut wait = 1;
    for attempt in 0.. {
        let answer = send(method, &url, body, None)?;
        match answer.status {
            200..=299 => {
                let text = answer.text();
                return if text.trim().is_empty() {
                    Ok(Json::Obj(Vec::new()))
                } else {
                    Json::parse(&text).map_err(|e| format!("{method} {path}: {e}"))
                };
            }
            429 if attempt < 24 => {
                std::thread::sleep(std::time::Duration::from_secs(wait));
                wait = (wait * 2).min(15);
            }
            500 | 502..=504 if attempt < 9 => {
                std::thread::sleep(std::time::Duration::from_secs(wait));
                wait = (wait * 2).min(15);
            }
            401 | 403 => {
                return Err(format!(
                    "{method} {path} answered {}: {}\nThe Open Cloud key is missing, \
                     or lacks `{scope}` for this game: add it on Creator Hub, under the \
                     key's Access Permissions.",
                    answer.status,
                    answer.text().trim()
                ));
            }
            status => {
                return Err(format!(
                    "{method} {path} answered {status}: {}",
                    answer.text().trim()
                ));
            }
        }
    }
    unreachable!()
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
    const SCOPE: &str = "universe.place.luau-execution-session:write";
    let body = Json::Obj(vec![
        ("script".into(), Json::Str(script.to_string())),
        ("timeout".into(), Json::Str("60s".into())),
    ]);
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
    let started = std::time::Instant::now();
    loop {
        let state = task.get_str("state").unwrap_or("");
        if matches!(state, "COMPLETE" | "FAILED" | "CANCELLED") {
            break;
        }
        if started.elapsed().as_secs() > 180 {
            return Err(format!("the task is still {state} after 3 minutes: {path}"));
        }
        std::thread::sleep(std::time::Duration::from_secs(1));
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
        Some("COMPLETE") => Ok(printed),
        state => Err(format!(
            "the task {}: {}\n{printed}",
            state.unwrap_or("ended").to_lowercase(),
            task.at("error.message").str().unwrap_or("")
        )),
    }
}

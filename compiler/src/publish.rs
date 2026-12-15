//! `rivet publish`: a project built into a place on Roblox, through Open
//! Cloud, `rivet errors`: that place's live errors, named by Rivet line, and
//! `rivet logs`: its live prints and warnings, grouped.
//!
//! Publishing starts from the place as it is on Roblox, downloaded, so the
//! owner's world and settings stay and only Rivet's folders change, as with
//! `rivet place --template`. It uploads through Update Asset: a saved version
//! by default, which a live server never runs, and a published one with
//! `--live`. Each publish keeps the build's line maps in
//! `build/published/<place>-<version>/`, so an error from that version is named
//! by the Rivet lines it was built from, whatever was built since.
//!
//! Errors come from the game server logs of each version published from here,
//! and from the client logs of each play session on those servers; `rivet
//! logs` reads every other line there, each kind once by its template.
//!
//! References, read 2026-12-14:
//! <https://create.roblox.com/docs/cloud/guides/usage-place-publishing>
//! <https://create.roblox.com/docs/cloud/reference/features/observability>

use std::path::{Path, PathBuf};

use crate::cloud::{self, Body, Part};
use crate::json::Json;
use crate::linemap::LineMap;
use crate::optimize::Level;

/// What a publish did.
pub struct Published {
    pub universe: u64,
    pub place: u64,
    pub version: u64,
    pub live: bool,
    /// Servers and players a restart moves to the new version, when asked.
    pub restarted: Option<(u64, u64)>,
    /// The program's warnings, which never stop a publish.
    pub warnings: String,
}

/// The folder a publish keeps its line maps in.
fn record_dir(build: &Path, place: u64, version: u64) -> PathBuf {
    build
        .join(crate::project::PUBLISHED)
        .join(format!("{place}-{version}"))
}

/// A place as it is on Roblox: its latest version, or the version named.
pub fn download(place: u64, version: Option<u64>) -> Result<Vec<u8>, String> {
    let which = version.map_or(String::new(), |v| format!("/version/{v}"));
    let found = cloud::call(
        "GET",
        &format!("/asset-delivery-api/v1/assetId/{place}{which}"),
        &Body::None,
        "legacy-asset:manage",
    )?;
    let named = match version {
        Some(v) => format!("version {v} of place {place}"),
        None => format!("place {place}"),
    };
    let location = found
        .get_str("location")
        .ok_or_else(|| format!("Roblox gave no download for {named}"))?;
    let file = std::env::temp_dir().join(format!(
        "rivet-download-{}-{place}{}",
        std::process::id(),
        which.replace('/', "-")
    ));
    let got = cloud::send("GET", location, &Body::None, Some(&file))?;
    let bytes = std::fs::read(&file);
    let _ = std::fs::remove_file(&file);
    if got.status != 200 {
        return Err(format!("downloading {named} answered {}", got.status));
    }
    bytes.map_err(|e| e.to_string())
}

/// Uploads a place file as a new version of the place, through Update
/// Asset: saved, which a live server never runs, or published with `live`.
/// Gives the version's number.
pub fn upload(place: u64, file: &Path, live: bool) -> Result<u64, String> {
    let request = format!("{{\"assetId\":{place},\"assetType\":\"Place\",\"published\":{live}}}");
    let scope = if live {
        "universe:publish"
    } else {
        "universe-places:write"
    };
    let started = cloud::call(
        "PATCH",
        &format!("/assets/v1/assets/{place}"),
        &Body::Form(vec![
            ("request", Part::Text(request)),
            ("fileContent", Part::File(file)),
        ]),
        scope,
    )?;
    let operation = started
        .get_str("path")
        .ok_or("Update Asset gave no operation")?
        .to_string();
    let mut wait = 1;
    let done = loop {
        let op = cloud::call(
            "GET",
            &format!("/assets/v1/{operation}"),
            &Body::None,
            scope,
        )?;
        if op.get("done") == Some(&Json::Bool(true)) {
            break op;
        }
        if wait > 120 {
            return Err(format!("{operation} not done after 4 minutes"));
        }
        std::thread::sleep(std::time::Duration::from_secs(wait.min(5)));
        wait += wait.min(5);
    };
    if let Some(error) = done.get("error") {
        return Err(format!(
            "Roblox turned the place away: {}",
            error.get_str("message").unwrap_or("no reason given")
        ));
    }
    let response = done
        .get("response")
        .ok_or("the operation ended with no answer")?;
    cloud::number(response.get("revisionId"))
        .ok_or_else(|| "the operation gave no version number".into())
}

/// Builds the project into the place as it is on Roblox, and uploads it.
pub fn publish(
    dir: &Path,
    level: Level,
    place: u64,
    live: bool,
    restart: bool,
) -> Result<Published, String> {
    if restart && !live {
        return Err("`--restart` moves players to a published version: add `--live`".into());
    }
    let universe = cloud::universe_of(place)?;
    // The game's products first, so the build carries their ids.
    crate::products::sync(dir, universe, &mut |line| println!("{line}"))?;
    let build = dir.join("build");
    std::fs::create_dir_all(&build).map_err(|e| format!("{}: {e}", build.display()))?;

    // The place as it is now, the template the build goes into.
    let template =
        std::env::temp_dir().join(format!("rivet-publish-{}-{place}", std::process::id()));
    std::fs::write(&template, download(place, None)?).map_err(|e| e.to_string())?;
    let outputs = crate::project::place(dir, level, Some(&template), false);
    let _ = std::fs::remove_file(&template);
    let outputs = outputs?;

    let version = upload(place, &outputs.place, live)?;

    // Roblox gives back what it keeps of this version: Rivet's scripts
    // must be in it, as built.
    let bytes = download(place, Some(version))?;
    let kept = crate::project::read_place(&bytes)
        .map_err(|e| format!("version {version} as Roblox gives it back: {e}"))?;
    let built =
        std::fs::read_to_string(build.join("luau").join("main.luau")).map_err(|e| e.to_string())?;
    if crate::project::script_source(&kept, &["ServerScriptService", "Rivet", "main"]).as_deref()
        != Some(built.as_str())
    {
        return Err(format!(
            "version {version} of place {place} was uploaded, but Roblox gives it back \
             without this build's ServerScriptService.Rivet.main"
        ));
    }

    // The line maps this version was built with, and its Luau, where
    // `rivet logs` finds each line's template.
    let record = record_dir(&build, place, version);
    std::fs::create_dir_all(&record).map_err(|e| format!("{}: {e}", record.display()))?;
    for map in [
        "main.luau.map",
        "client.luau.map",
        "main.luau",
        "client.luau",
    ] {
        let from = build.join("luau").join(map);
        if from.exists() {
            std::fs::copy(&from, record.join(map))
                .map_err(|e| format!("{}: {e}", from.display()))?;
        }
    }
    std::fs::write(record.join("universe"), format!("{universe}\n")).map_err(|e| e.to_string())?;

    let mut restarted = None;
    if restart {
        // Servers on older versions of this place restart; the newest stays.
        let body = format!("{{\"places\":{{\"{place}\":{{\"excludeCurrentVersion\":true}}}}}}");
        let answer = cloud::call(
            "POST",
            &format!("/server-management/v1/universes/{universe}/restarts"),
            &Body::Json(body),
            "universe:write",
        )?;
        restarted = Some((
            cloud::number(answer.get("instancesImpacted")).unwrap_or(0),
            cloud::number(answer.get("playersImpacted")).unwrap_or(0),
        ));
    }
    Ok(Published {
        universe,
        place,
        version,
        live,
        restarted,
        warnings: outputs.warnings,
    })
}

/// One error, as many times as it happened.
struct Seen {
    /// The error's message and stack, which repeats are counted by.
    key: String,
    /// The same with the rest of its last stop, when it had one.
    text: String,
    side: &'static str,
    times: u64,
    last: String,
}

/// Every version published from this project, newest first: place, version,
/// universe and the folder of its line maps.
fn records(build: &Path) -> Vec<(u64, u64, u64, PathBuf)> {
    let mut out = Vec::new();
    let Ok(entries) = std::fs::read_dir(build.join(crate::project::PUBLISHED)) else {
        return out;
    };
    for e in entries.flatten() {
        let name = e.file_name().to_string_lossy().into_owned();
        let Some((place, version)) = name.split_once('-') else {
            continue;
        };
        let universe = std::fs::read_to_string(e.path().join("universe"))
            .ok()
            .and_then(|u| u.trim().parse().ok());
        if let (Ok(p), Ok(v), Some(u)) = (place.parse(), version.parse(), universe) {
            out.push((p, v, u, e.path()));
        }
    }
    out.sort_by_key(|r| std::cmp::Reverse((r.1, r.0)));
    out
}

fn read_map(path: &Path) -> Option<LineMap> {
    LineMap::from_json(&std::fs::read_to_string(path).ok()?).ok()
}

/// A severity as the logs give it: Enum.MessageType's number, or its name.
fn is_error(entry: &Json) -> bool {
    match entry.get("severity") {
        Some(Json::Num(n)) => n == "3",
        Some(Json::Str(s)) => s.contains("Error") || s == "3",
        _ => false,
    }
}

/// Turns the Luau lines of Rivet's modules in an error into Rivet's lines:
/// `ServerScriptService.Rivet.main:12` and the stack's
/// `Script 'ServerScriptService.Rivet.main', Line 12`, and on a client
/// `Players.Ana.PlayerScripts.Rivet.client:12`.
pub fn translate(text: &str, server: Option<&LineMap>, client: Option<&LineMap>) -> String {
    let mut out = String::with_capacity(text.len());
    let mut rest = text;
    loop {
        // The nearest module name of either side.
        let found = [(".Rivet.main", server), (".Rivet.client", client)]
            .into_iter()
            .filter_map(|(name, map)| Some((rest.find(name)?, name, map?)))
            .min_by_key(|(at, _, _)| *at);
        let Some((at, name, map)) = found else {
            out.push_str(rest);
            return out;
        };
        // Back to the start of the instance's full name.
        let start = rest[..at]
            .rfind(|c: char| c.is_whitespace() || c == '\'')
            .map_or(0, |i| i + 1);
        let after = &rest[at + name.len()..];
        let (digits_at, quoted) = if let Some(a) = after.strip_prefix(':') {
            (a, false)
        } else if let Some(a) = after.strip_prefix("', Line ") {
            (a, true)
        } else {
            out.push_str(&rest[..at + name.len()]);
            rest = after;
            continue;
        };
        let digits = digits_at.bytes().take_while(u8::is_ascii_digit).count();
        let rivet = digits_at[..digits]
            .parse::<u32>()
            .ok()
            .and_then(|n| map.rivet_line(n));
        match rivet {
            Some(line) => {
                // `Script '` before a stack line goes with it.
                let start = if quoted {
                    rest[..start]
                        .strip_suffix("Script '")
                        .map_or(start, |s| s.len())
                } else {
                    start
                };
                out.push_str(&rest[..start]);
                out.push_str(&map.place(line));
                rest = &digits_at[digits..];
            }
            None => {
                out.push_str(&rest[..at + name.len()]);
                rest = after;
            }
        }
    }
}

/// Reads the live errors of every version published from the project.
pub fn errors(dir: &Path, versions: usize) -> Result<String, String> {
    let build = dir.join("build");
    let records = records(&build);
    if records.is_empty() {
        return Err(format!(
            "nothing was published from {}: `rivet publish {} <place id>` first",
            dir.display(),
            dir.display()
        ));
    }
    let mut report = String::new();
    for (place, version, universe, folder) in records.into_iter().take(versions) {
        let server = read_map(&folder.join("main.luau.map"));
        let client = read_map(&folder.join("client.luau.map"));
        let mut seen: Vec<Seen> = Vec::new();
        let mut add = |log: &[Json], side: &'static str| {
            let mut rests = stop_rests(log);
            for entry in log.iter().filter(|e| is_error(e)) {
                let message = entry.get_str("message").unwrap_or("");
                let stack = entry.get_str("stackTrace").unwrap_or("");
                let when = entry
                    .get_str("messageTimestampMs")
                    .unwrap_or("")
                    .to_string();
                let mut key = translate(message, server.as_ref(), client.as_ref());
                let stack = translate(stack, server.as_ref(), client.as_ref());
                // The stack's Rivet lines; Roblox's own frames, Rivet's start
                // script and the "Stack Begin" and "Stack End" around them add
                // nothing a Rivet game can change.
                let frames: Vec<&str> = stack
                    .lines()
                    .map(str::trim)
                    .filter(|l| l.contains(".rivet:"))
                    .collect();
                let rest = take_rest(&mut rests, message, &when);
                let mut text = key.clone();
                if let Some(rest) = rest {
                    text.push('\n');
                    text.push_str(rest.trim_end());
                }
                if !frames.is_empty() {
                    let mut lines = String::from("\n  stack:\n");
                    for line in frames {
                        lines.push_str(&format!("    {line}\n"));
                    }
                    key.push_str(&lines);
                    text.push_str(&lines);
                }
                match seen.iter_mut().find(|s| s.key == key && s.side == side) {
                    Some(s) => {
                        s.times += 1;
                        if when >= s.last {
                            s.last = when;
                            s.text = text;
                        }
                    }
                    None => seen.push(Seen {
                        key,
                        text,
                        side,
                        times: 1,
                        last: when,
                    }),
                }
            }
        };

        let (servers, sessions, logs) = read_logs(place, version, universe)?;
        for (log, side) in &logs {
            add(log, side);
        }
        let count: u64 = seen.iter().map(|s| s.times).sum();
        report.push_str(&format!(
            "place {place}, version {version}: {} on {} {}, {} {}\n",
            plural(count, "error"),
            servers,
            if servers == 1 { "server" } else { "servers" },
            sessions,
            if sessions == 1 {
                "play session"
            } else {
                "play sessions"
            },
        ));
        seen.sort_by(|a, b| b.last.cmp(&a.last));
        for s in seen {
            let mut lines = s.text.lines();
            report.push_str(&format!(
                "\n{}\n  {} on the {}, last at {}\n",
                lines.next().unwrap_or(""),
                plural(s.times, "time"),
                s.side,
                s.last
            ));
            for line in lines {
                report.push_str(line);
                report.push('\n');
            }
        }
        report.push('\n');
    }
    Ok(report)
}

/// One kind of line, by its template: as many times as it was written.
struct Line {
    side: &'static str,
    severity: u8,
    /// Its template, or its text when it was written as plain text.
    template: String,
    times: u64,
    /// Lines Roblox left out as repeats of it, counted in `times`.
    skipped: u64,
    last: String,
    /// The values of the latest, in the template's order.
    values: Vec<(String, String)>,
}

/// Reads the live lines of every version published from the project, each
/// kind once by its template, with the Rivet line that writes it. A stop
/// is left to `rivet errors`.
pub fn logs(dir: &Path, versions: usize) -> Result<String, String> {
    let build = dir.join("build");
    let records = records(&build);
    if records.is_empty() {
        return Err(format!(
            "nothing was published from {}: `rivet publish {} <place id>` first",
            dir.display(),
            dir.display()
        ));
    }
    let mut report = String::new();
    for (place, version, universe, folder) in records.into_iter().take(versions) {
        let server = read_map(&folder.join("main.luau.map"));
        let client = read_map(&folder.join("client.luau.map"));
        let built = [
            (
                "server",
                std::fs::read_to_string(folder.join("main.luau")).ok(),
                server.as_ref(),
            ),
            (
                "client",
                std::fs::read_to_string(folder.join("client.luau")).ok(),
                client.as_ref(),
            ),
        ];
        let (servers, sessions, logs) = read_logs(place, version, universe)?;
        let mut lines: Vec<Line> = Vec::new();
        let (mut stops, mut limited) = (0u64, 0u64);
        for (log, side) in &logs {
            for entry in log {
                limited += cloud::number(entry.get("rateLimitedCount")).unwrap_or(0);
                let severity = severity(entry);
                let message = entry.get_str("message").unwrap_or("");
                let template = entry
                    .get_str("messageTemplate")
                    .filter(|t| !t.is_empty())
                    .unwrap_or(message);
                // A stop is an error and the warning just before it.
                if severity == 3 || template == "{stop}\n{more}" {
                    if severity == 3 {
                        stops += 1;
                    }
                    continue;
                }
                let template = translate(template, server.as_ref(), client.as_ref());
                let context = entry.get_str("context").and_then(|c| Json::parse(c).ok());
                let values = keys(&template)
                    .into_iter()
                    .filter_map(|k| {
                        let v = context.as_ref()?.get(&k)?;
                        Some((k, shown(v)))
                    })
                    .collect();
                let when = entry
                    .get_str("messageTimestampMs")
                    .unwrap_or("")
                    .to_string();
                let skipped = cloud::number(entry.get("skippedCount")).unwrap_or(0);
                match lines
                    .iter_mut()
                    .find(|l| l.side == *side && l.severity == severity && l.template == template)
                {
                    Some(l) => {
                        l.times += 1 + skipped;
                        l.skipped += skipped;
                        if when >= l.last {
                            l.last = when;
                            l.values = values;
                        }
                    }
                    None => lines.push(Line {
                        side,
                        severity,
                        template,
                        times: 1 + skipped,
                        skipped,
                        last: when,
                        values,
                    }),
                }
            }
        }
        let count: u64 = lines.iter().map(|l| l.times).sum();
        report.push_str(&format!(
            "place {place}, version {version}: {} on {} {}, {} {}",
            plural(count, "line"),
            servers,
            if servers == 1 { "server" } else { "servers" },
            sessions,
            if sessions == 1 {
                "play session"
            } else {
                "play sessions"
            },
        ));
        if stops > 0 {
            report.push_str(&format!(", and {} (`rivet errors`)", plural(stops, "stop")));
        }
        report.push('\n');
        if limited > 0 {
            report.push_str(&format!(
                "Roblox dropped {limited} more {} over its rate limit\n",
                if limited == 1 { "line" } else { "lines" }
            ));
        }
        lines.sort_by(|a, b| b.times.cmp(&a.times).then_with(|| b.last.cmp(&a.last)));
        let width = lines
            .iter()
            .map(|l| l.times.to_string().len())
            .max()
            .unwrap_or(1);
        for l in lines {
            let kind = match l.severity {
                0 => "print",
                1 => "info",
                _ => "warning",
            };
            let mut first = l.template.lines();
            report.push_str(&format!(
                "\n{kind:<7}  {:>width$}  {}\n",
                l.times,
                first.next().unwrap_or("")
            ));
            let pad = " ".repeat(9 + width + 2);
            for more in first {
                report.push_str(&format!("{pad}{more}\n"));
            }
            let from =
                built
                    .iter()
                    .find(|(side, _, _)| *side == l.side)
                    .and_then(|(_, luau, map)| {
                        written_at(luau.as_deref()?, (*map)?, &l.template, l.severity)
                    });
            let mut said = match from {
                Some(at) => format!("{at}, on the {}", l.side),
                None => format!("on the {}", l.side),
            };
            said.push_str(&format!(", last at {}", l.last));
            if l.skipped > 0 {
                said.push_str(&format!(", {} skipped by Roblox as repeats", l.skipped));
            }
            report.push_str(&format!("{pad}{said}\n"));
            if !l.values.is_empty() {
                let values: Vec<String> =
                    l.values.iter().map(|(k, v)| format!("{k} = {v}")).collect();
                report.push_str(&format!("{pad}{}\n", values.join(", ")));
            }
        }
        report.push('\n');
    }
    Ok(report)
}

/// A line's severity as the logs give it: Enum.MessageType's number, 0 to
/// 3, or its name.
fn severity(entry: &Json) -> u8 {
    match entry.get("severity") {
        Some(Json::Num(n)) => n.parse().unwrap_or(0),
        Some(Json::Str(s)) if s.contains("Error") => 3,
        Some(Json::Str(s)) if s.contains("Warning") => 2,
        Some(Json::Str(s)) if s.contains("Info") => 1,
        Some(Json::Str(s)) => s.parse().unwrap_or(0),
        _ => 0,
    }
}

/// The keys of a template, in order, each once: what is between `{` and
/// `}`, where `{{` and `}}` are a brace.
fn keys(template: &str) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    let mut rest = template;
    while let Some(at) = rest.find(['{', '}']) {
        let c = &rest[at..at + 1];
        let after = &rest[at + 1..];
        if after.starts_with(c) {
            rest = &after[1..];
        } else if c == "{"
            && let Some(close) = after.find('}')
        {
            let key = &after[..close];
            if !out.iter().any(|k| k == key) {
                out.push(key.to_string());
            }
            rest = &after[close + 1..];
        } else {
            rest = after;
        }
    }
    out
}

/// A value of a line's context, as Rivet writes it: a string in quotes.
fn shown(v: &Json) -> String {
    match v {
        Json::Str(s) => format!("{s:?}"),
        Json::Num(n) => n.clone(),
        Json::Bool(b) => b.to_string(),
        Json::Null => "nil".into(),
        other => other.to_string(),
    }
}

/// The Rivet line that writes a template, found in the Luau a version was
/// built with: `rivet_logs:Warn("...")` for a structured line, and
/// `print("...")` or `warn("...")` for one of plain text.
fn written_at(luau: &str, map: &LineMap, template: &str, severity: u8) -> Option<String> {
    let quoted = crate::luau::quoted(template);
    let calls = if severity == 2 {
        [
            format!("rivet_logs:Warn({quoted}, "),
            format!("warn({quoted})"),
        ]
    } else {
        [
            format!("rivet_logs:Output({quoted}, "),
            format!("print({quoted})"),
        ]
    };
    let at = luau
        .lines()
        .position(|l| calls.iter().any(|c| l.contains(c.as_str())))?;
    let line = map.rivet_line(at as u32 + 1)?;
    (line != 0).then(|| map.place(line))
}

/// The logs of one published version: those of every server that ran it,
/// and of every play session's client on it. Gives the count of servers and
/// of play sessions, and each log with its side.
#[allow(clippy::type_complexity)]
fn read_logs(
    place: u64,
    version: u64,
    universe: u64,
) -> Result<(usize, usize, Vec<(Vec<Json>, &'static str)>), String> {
    let mut out = Vec::new();
    let servers = pages(
        &format!(
            "/server-management/v1/universes/{universe}/places/{place}/versions/{version}/game-servers"
        ),
        "gameServers",
    )?;
    for s in &servers {
        let Some(job) = s.get_str("jobId") else {
            continue;
        };
        let log = pages(
            &format!(
                "/server-management/v1/universes/{universe}/places/{place}/versions/{version}/game-servers/{job}/logs"
            ),
            "gameServerLogs",
        )?;
        out.push((log, "server"));
    }
    let sessions = cloud::call(
        "POST",
        &format!("/universe-session-metadata-service/v1/universes/{universe}/play-sessions/query"),
        &Body::Json(format!(
            "{{\"placeIds\":[{place}],\"placeVersions\":[{version}]}}"
        )),
        "universe:read",
    )?;
    let sessions = match sessions.get("playSessions") {
        Some(Json::Arr(list)) => list.clone(),
        _ => Vec::new(),
    };
    for s in &sessions {
        let (Some(job), Some(id)) = (s.get_str("jobId"), s.get_str("playSessionId")) else {
            continue;
        };
        let log = pages(
            &format!(
                "/server-management/v1/universes/{universe}/places/{place}/game-servers/{job}/client-sessions/{id}/logs"
            ),
            "clientLogs",
        )?;
        out.push((log, "client"));
    }
    Ok((servers.len(), sessions.len(), out))
}

/// A thread's stop on Roblox is two entries: a warning with all of it, its
/// first line and then the rest, written by `LogService:Warn("{stop}\n{more}")`,
/// and just after it the error, the first line alone, which the Error Report
/// counts by its text (runtime.rs, THREADS). These are the warnings of one log
/// that can be such a rest: their first line, their time and the rest.
fn stop_rests(log: &[Json]) -> Vec<(String, String, String)> {
    let mut out = Vec::new();
    for entry in log {
        let warning = match entry.get("severity") {
            Some(Json::Num(n)) => n == "2",
            Some(Json::Str(s)) => s.contains("Warning") || s == "2",
            _ => false,
        };
        if !warning {
            continue;
        }
        let when = entry
            .get_str("messageTimestampMs")
            .unwrap_or("")
            .to_string();
        let message = entry.get_str("message").unwrap_or("");
        // The message as written, or its template with the values beside it.
        let (first, rest) = match message.split_once('\n') {
            Some((first, rest)) if message != "{stop}\n{more}" => (first, rest),
            _ => {
                // Roblox gives the values as JSON text in `context`.
                let parsed = entry.get_str("context").and_then(|c| Json::parse(c).ok());
                match parsed
                    .as_ref()
                    .and_then(find_context)
                    .or_else(|| find_context(entry))
                {
                    Some((first, rest)) => {
                        out.push((first.to_string(), when, rest.to_string()));
                        continue;
                    }
                    None => continue,
                }
            }
        };
        out.push((first.to_string(), when, rest.to_string()));
    }
    out
}

/// The values of a structured warning, wherever the log puts them: an object
/// with the strings `stop` and `more`.
fn find_context(v: &Json) -> Option<(&str, &str)> {
    match v {
        Json::Obj(fields) => match (v.get_str("stop"), v.get_str("more")) {
            (Some(stop), Some(more)) => Some((stop, more)),
            _ => fields.iter().find_map(|(_, f)| find_context(f)),
        },
        Json::Arr(items) => items.iter().find_map(find_context),
        _ => None,
    }
}

/// The rest of the stop whose error is `message` at `when`: the warning with
/// the same first line, the latest not after it, which is then taken.
fn take_rest(
    rests: &mut Vec<(String, String, String)>,
    message: &str,
    when: &str,
) -> Option<String> {
    let best = rests
        .iter()
        .enumerate()
        .filter(|(_, (first, at, _))| first == message && at.as_str() <= when)
        .max_by(|a, b| a.1.1.cmp(&b.1.1))
        .or_else(|| {
            rests
                .iter()
                .enumerate()
                .filter(|(_, (first, _, _))| first == message)
                .min_by(|a, b| a.1.1.cmp(&b.1.1))
        })
        .map(|(i, _)| i)?;
    Some(rests.remove(best).2)
}

fn plural(n: u64, what: &str) -> String {
    if n == 1 {
        format!("1 {what}")
    } else {
        format!("{n} {what}s")
    }
}

/// Every item of a listing, through its pages, up to 1,000.
fn pages(path: &str, field: &str) -> Result<Vec<Json>, String> {
    let mut out = Vec::new();
    let mut token = String::new();
    loop {
        let mut query = "?MaxPageSize=100".to_string();
        if !token.is_empty() {
            query.push_str("&PageToken=");
            for b in token.bytes() {
                if b.is_ascii_alphanumeric() || b"-_.~".contains(&b) {
                    query.push(b as char);
                } else {
                    query.push_str(&format!("%{b:02X}"));
                }
            }
        }
        let page = cloud::call(
            "GET",
            &format!("{path}{query}"),
            &Body::None,
            "universe:read",
        )?;
        if let Some(Json::Arr(items)) = page.get(field) {
            out.extend(items.iter().cloned());
        }
        match page.get_str("nextPageToken") {
            Some(t) if !t.is_empty() && out.len() < 1000 => token = t.to_string(),
            _ => return Ok(out),
        }
    }
}

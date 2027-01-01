//! `rivet publish` and `rivet errors` end to end, against a stand-in for Open
//! Cloud on this machine: the requests Rivet makes, through curl, in order,
//! and what it does with the answers. The real thing was checked on Roblox
//! (decisions.md, 2026-12-14); this keeps it working without a key.

use std::io::{BufRead, BufReader, Read, Write};
use std::net::TcpListener;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::{Arc, Mutex};

const UNIVERSE: u64 = 55;
const PLACE: u64 = 77;

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

/// What the stand-in heard, and the place file it keeps.
#[derive(Default)]
struct World {
    heard: Vec<String>,
    place: Vec<u8>,
    published: Option<bool>,
    /// The Luau lines of the server's and the client's stops, as built.
    server_line: usize,
    client_line: usize,
    /// The game's developer products: id, name, description, price, on sale.
    products: Vec<(u64, String, String, u64, bool)>,
    /// The body of each asset uploaded.
    uploads: Vec<String>,
    /// What moderation says of an asset, `Approved` where nothing is said.
    says: std::collections::HashMap<u64, &'static str>,
    /// Whether a picture that is there takes a new version, and how many each
    /// asset got.
    takes_versions: bool,
    /// Why Roblox makes nothing of an upload, by its number; and whether it
    /// takes one and answers 504.
    fails: std::collections::HashMap<u64, &'static str>,
    lost: bool,
    versions: std::collections::HashMap<u64, u64>,
    /// The server's log, when not the stops `rivet errors` reads.
    server_log: Option<String>,
    /// The servers that ran version 7, when not one that is running.
    servers: Option<String>,
    /// The place's crash dumps, when the key may read them.
    dumps: Option<String>,
}

/// The text parts of a multipart body, by name.
fn form_fields(body: &[u8]) -> Vec<(String, String)> {
    let text = String::from_utf8_lossy(body);
    let boundary = text.lines().next().unwrap_or("").trim().to_string();
    text.split(boundary.as_str())
        .filter_map(|part| {
            let name = part.split("name=\"").nth(1)?.split('"').next()?.to_string();
            let value = part
                .split("\r\n\r\n")
                .nth(1)?
                .trim_end_matches("\r\n--")
                .trim_end_matches("\r\n");
            Some((name, value.to_string()))
        })
        .collect()
}

/// A product as Open Cloud's List and Create give it.
fn product_json(p: &(u64, String, String, u64, bool)) -> String {
    format!(
        "{{\"productId\":{},\"name\":\"{}\",\"description\":\"{}\",\"iconImageAssetId\":null,\"universeId\":{UNIVERSE},\"isForSale\":{},\"priceInformation\":{{\"defaultPriceInRobux\":{},\"enabledFeatures\":[]}},\"isImmutable\":false,\"createdTimestamp\":\"2026-12-15T04:20:01Z\",\"updatedTimestamp\":\"2026-12-15T04:20:01Z\",\"isManagedPricingEnabled\":false}}",
        p.0, p.1, p.2, p.4, p.3
    )
}

/// The file part of a multipart body.
fn file_part(body: &[u8]) -> Vec<u8> {
    let marker = b"name=\"fileContent\"";
    let at = body
        .windows(marker.len())
        .position(|w| w == marker)
        .unwrap();
    let start = at
        + body[at..]
            .windows(4)
            .position(|w| w == b"\r\n\r\n")
            .unwrap()
        + 4;
    let boundary_line = body.split(|&b| b == b'\r').next().unwrap();
    let mut end_marker = b"\r\n".to_vec();
    end_marker.extend_from_slice(boundary_line);
    let len = body[start..]
        .windows(end_marker.len())
        .position(|w| w == end_marker.as_slice())
        .unwrap();
    body[start..start + len].to_vec()
}

fn answer(
    world: &Mutex<World>,
    base: &str,
    method: &str,
    path: &str,
    body: &[u8],
) -> (u16, Vec<u8>) {
    let mut w = world.lock().unwrap();
    w.heard
        .push(format!("{method} {}", path.split('?').next().unwrap()));
    let json = |s: String| (200, s.into_bytes());
    let servers = format!(
        "/server-management/v1/universes/{UNIVERSE}/places/{PLACE}/versions/7/game-servers"
    );
    match (method, path) {
        ("GET", p) if p == format!("/universes/v1/places/{PLACE}/universe") => {
            json(format!("{{\"universeId\":{UNIVERSE}}}"))
        }
        ("GET", p) if p == format!("/asset-delivery-api/v1/assetId/{PLACE}") => {
            json(format!("{{\"location\":\"{base}/file\"}}"))
        }
        ("GET", p) if p == format!("/asset-delivery-api/v1/assetId/{PLACE}/version/7") => {
            json(format!("{{\"location\":\"{base}/file\"}}"))
        }
        ("GET", "/file") => (200, w.place.clone()),
        ("GET", p)
            if p.starts_with(&format!(
                "/developer-products/v2/universes/{UNIVERSE}/developer-products/creator?"
            )) =>
        {
            let all: Vec<String> = w.products.iter().map(product_json).collect();
            json(format!(
                "{{\"developerProducts\":[{}],\"nextPageToken\":null}}",
                all.join(",")
            ))
        }
        ("POST", p) if p == format!("/developer-products/v2/universes/{UNIVERSE}/developer-products") => {
            let f = form_fields(body);
            let get = |k: &str| f.iter().find(|(n, _)| n == k).map(|(_, v)| v.clone()).unwrap();
            let made = (
                1001 + w.products.len() as u64,
                get("name"),
                get("description"),
                get("price").parse().unwrap(),
                get("isForSale") == "true",
            );
            let out = product_json(&made);
            w.products.push(made);
            json(out)
        }
        ("PATCH", p) if p.starts_with(&format!("/developer-products/v2/universes/{UNIVERSE}/developer-products/")) => {
            let id: u64 = p.rsplit('/').next().unwrap().parse().unwrap();
            let f = form_fields(body);
            let Some(have) = w.products.iter_mut().find(|p| p.0 == id) else {
                return (404, b"{}".to_vec());
            };
            for (k, v) in f {
                match k.as_str() {
                    "name" => have.1 = v,
                    "description" => have.2 = v,
                    "price" => have.3 = v.parse().unwrap(),
                    "isForSale" => have.4 = v == "true",
                    _ => {}
                }
            }
            (204, Vec::new())
        }
        ("PATCH", p) if p == format!("/assets/v1/assets/{PLACE}") => {
            let text = String::from_utf8_lossy(body);
            w.published = Some(text.contains("\"published\":true"));
            w.place = file_part(body);
            json("{\"path\":\"operations/abc\"}".into())
        }
        ("GET", "/assets/v1/operations/abc") => json(format!(
            "{{\"path\":\"operations/abc\",\"done\":true,\"response\":{{\"path\":\"assets/{PLACE}\",\"revisionId\":\"7\",\"isPublished\":true}}}}"
        )),
        ("GET", p) if p.starts_with(&format!("{servers}?")) => json(
            w.servers
                .clone()
                .unwrap_or_else(|| "{\"gameServers\":[{\"jobId\":\"job-1\",\"status\":\"active\"}]}".into()),
        ),
        ("GET", p) if p.starts_with(&format!("{servers}/job-1/logs?")) && w.server_log.is_some() => {
            json(w.server_log.clone().unwrap())
        }
        // A crashed server's log: nothing it could write.
        ("GET", p) if p.starts_with(&format!("{servers}/job-")) && !p.starts_with(&format!("{servers}/job-1/")) => {
            json("{\"gameServerLogs\":[]}".into())
        }
        // As Roblox answered our key on 2026-12-22, which lacks the scope.
        ("GET", p) if p.starts_with("/gameserver-datamodel-dumps/v1/crash-dumps?") => match &w.dumps {
            Some(d) => json(d.clone()),
            None => (403, br#"{"errors":[{"code":0,"message":"Scope not authorized."}]}"#.to_vec()),
        },
        ("GET", p) if p.starts_with(&format!("{servers}/job-1/logs?")) => json(
            r#"{"gameServerLogs":[
              {"messageTimestampMs":"2026-12-14T15:40:00Z","severity":3,"message":"ServerScriptService.Rivet.main:LINE: the server stops","stackTrace":"Script 'ServerScriptService.Rivet.main', Line LINE\nScript 'ServerScriptService.Rivet.start', Line 1"},
              {"messageTimestampMs":"2026-12-14T15:40:01Z","severity":0,"message":"Ana joined","stackTrace":""},
              {"messageTimestampMs":"2026-12-14T15:40:03Z","severity":3,"message":"ServerScriptService.Rivet.main:LINE: the server stops","stackTrace":"Script 'ServerScriptService.Rivet.main', Line LINE\nScript 'ServerScriptService.Rivet.start', Line 1"},
              {"messageTimestampMs":"2026-12-14T15:41:00Z","severity":2,"message":"rules.rivet:2: an int // by 0\n  in the remote `give`, sent by Ana (1): give(0)\n  the last calls the server heard, oldest first:\n    Ana (1): give(0), 0.0 s before","stackTrace":""},
              {"messageTimestampMs":"2026-12-14T15:41:00Z","severity":3,"message":"rules.rivet:2: an int // by 0","stackTrace":"Script 'ServerScriptService.Rivet.main', Line 9"},
              {"messageTimestampMs":"2026-12-14T15:41:30Z","severity":2,"message":"slow: the remote `give` ran 5.1 ms in one go (a frame has 16.7 ms)","stackTrace":""},
              {"messageTimestampMs":"2026-12-14T15:42:00Z","severity":2,"message":"{stop}\n{more}","messageTemplate":"{stop}\n{more}","context":"{\"stop\":\"rules.rivet:2: an int // by 0\",\"more\":\"  in the remote `give`, sent by Bo (2): give(0)\\n  the last calls the server heard, oldest first:\\n    Ana (1): give(0), 60.0 s before\\n    Bo (2): give(0), 0.0 s before\"}","stackTrace":""},
              {"messageTimestampMs":"2026-12-14T15:42:00Z","severity":3,"message":"rules.rivet:2: an int // by 0","stackTrace":"Script 'ServerScriptService.Rivet.main', Line 9"}
            ]}"#
            .replace("LINE", &w.server_line.to_string()),
        ),
        ("POST", p) if p.ends_with("/play-sessions/query") => json(
            r#"{"playSessions":[{"playSessionId":"s-1","jobId":"job-1"}]}"#.into(),
        ),
        ("GET", p) if p.contains("/game-servers/job-1/client-sessions/s-1/logs?") => json(
            r#"{"clientLogs":[{"messageTimestampMs":"2026-12-14T15:40:05Z","severity":3,"message":"Players.Ana.PlayerScripts.Rivet.client:LINE: Ana's client stops","stackTrace":""}]}"#
                .replace("LINE", &w.client_line.to_string()),
        ),
        ("GET", p) if p == format!("/cloud/v2/universes/{UNIVERSE}") => {
            json(format!("{{\"path\":\"universes/{UNIVERSE}\",\"user\":\"users/66\"}}"))
        }
        ("POST", "/assets/v1/assets") => {
            let text = String::from_utf8_lossy(body).into_owned();
            w.uploads.push(text);
            let n = w.uploads.len();
            if w.lost {
                return (504, b"upstream request timeout".to_vec());
            }
            json(format!("{{\"path\":\"operations/up-{n}\",\"done\":false}}"))
        }
        ("GET", p) if p.starts_with("/assets/v1/operations/up-") => {
            let n: u64 = p.trim_start_matches("/assets/v1/operations/up-").parse().unwrap();
            if let Some(why) = w.fails.get(&n) {
                return json(format!(
                    "{{\"path\":\"operations/up-{n}\",\"done\":true,\"error\":{{\"code\":3,\"message\":\"{why}\"}}}}"
                ));
            }
            json(format!(
                "{{\"path\":\"operations/up-{n}\",\"done\":true,\"response\":{{\"assetId\":\"{}\",\"revisionId\":\"1\",\"moderationResult\":{{\"moderationState\":\"Reviewing\"}},\"isPublished\":true}}}}",
                9000 + n
            ))
        }
        // As Roblox answered on 2026-12-28; versions come from 2027-01-19 on.
        ("PATCH", p) if p.starts_with("/assets/v1/assets/9") && !w.takes_versions => (
            400,
            br#"{"code":"INVALID_ARGUMENT","message":"Updating Image is not supported yet"}"#.to_vec(),
        ),
        ("PATCH", p) if p.starts_with("/assets/v1/assets/9") => {
            let id: u64 = p.rsplit('/').next().unwrap().parse().unwrap();
            w.uploads.push(String::from_utf8_lossy(body).into_owned());
            if let Some(why) = w.fails.get(&(w.uploads.len() as u64)) {
                return json(format!(
                    "{{\"path\":\"operations/new\",\"done\":true,\"error\":{{\"code\":3,\"message\":\"{why}\"}}}}"
                ));
            }
            let version = *w.versions.entry(id).and_modify(|v| *v += 1).or_insert(2);
            json(format!(
                "{{\"path\":\"operations/new\",\"done\":true,\"response\":{{\"assetId\":\"{id}\",\"revisionId\":\"{version}\",\"moderationResult\":{{\"moderationState\":\"Reviewing\"}},\"isPublished\":true}}}}"
            ))
        }
        ("GET", p) if p.starts_with("/assets/v1/assets/9") && p.contains("/versions/") => {
            let id: u64 = p.split('/').nth(4).unwrap().parse().unwrap();
            let says = w.says.get(&id).copied().unwrap_or("Approved");
            if says == "gone" {
                return (404, br#"{"code":"NOT_FOUND"}"#.to_vec());
            }
            json(format!(
                "{{\"path\":\"{}\",\"moderationResult\":{{\"moderationState\":\"{says}\"}},\"published\":true}}",
                p.trim_start_matches("/assets/v1/")
            ))
        }
        _ => (404, b"{}".to_vec()),
    }
}

/// A stand-in for Open Cloud, answering on a free port until the test ends.
fn stand_in(world: Arc<Mutex<World>>) -> String {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let base = format!("http://{}", listener.local_addr().unwrap());
    let b = base.clone();
    std::thread::spawn(move || {
        for stream in listener.incoming() {
            let mut stream = stream.unwrap();
            let mut reader = BufReader::new(stream.try_clone().unwrap());
            let mut first = String::new();
            reader.read_line(&mut first).unwrap();
            let mut parts = first.split_whitespace();
            let (method, path) = (
                parts.next().unwrap_or("").to_string(),
                parts.next().unwrap_or("").to_string(),
            );
            let (mut length, mut expect) = (0, false);
            loop {
                let mut line = String::new();
                reader.read_line(&mut line).unwrap();
                let line = line.trim_end().to_ascii_lowercase();
                if line.is_empty() {
                    break;
                }
                if let Some(n) = line.strip_prefix("content-length:") {
                    length = n.trim().parse().unwrap();
                }
                if line.starts_with("expect:") {
                    expect = true;
                }
            }
            if expect {
                stream.write_all(b"HTTP/1.1 100 Continue\r\n\r\n").unwrap();
            }
            let mut body = vec![0; length];
            reader.read_exact(&mut body).unwrap();
            let (status, out) = answer(&world, &b, &method, &path, &body);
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

/// Runs `rivet`. Before an upload, somebody looks at the pictures that would go up.
fn rivet(base: &str, args: &[&str]) -> (bool, String) {
    if let ["assets" | "publish", dir, "77"] = args {
        look(base, dir);
    }
    unseen(base, args)
}

/// Says the word under the pictures that would go up, when there are any.
fn look(base: &str, dir: &str) {
    let (_, out) = unseen(base, &["assets", dir, "--look"]);
    let page = out.lines().find(|l| l.ends_with("look.html"));
    let Some(page) = page.map(|l| std::fs::read_to_string(l.trim()).unwrap()) else {
        return;
    };
    let word = page.split("<code>").nth(1).unwrap();
    let word = word.split("</code>").next().unwrap();
    let (ok, out) = unseen(base, &["assets", dir, "--seen", word]);
    assert!(ok, "{out}");
}

fn unseen(base: &str, args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(args)
        .env("RIVET_PATIENCE", "0")
        .env("RIVET_CLOUD", base)
        .env("ROBLOX_API_KEY", "a-key-for-the-stand-in")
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

#[test]
fn publish_then_read_errors() {
    // A copy of the check game, so its build folder is the test's own.
    let dir = std::env::temp_dir().join(format!("rivet-cloud-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    for f in ["main.rivet", "rules.rivet"] {
        std::fs::copy(root().join("tests/roblox/oops").join(f), dir.join(f)).unwrap();
    }
    let d = dir.to_str().unwrap();
    let (ok, out) = rivet("http://127.0.0.1:9", &["build", d]);
    assert!(ok, "{out}");
    let line_of = |file: &str, text: &str| {
        let luau = std::fs::read_to_string(dir.join("build/luau").join(file)).unwrap();
        luau.lines().position(|l| l.contains(text)).unwrap() + 1
    };
    let world = Arc::new(Mutex::new(World {
        place: rivet::project::baseplate().write().unwrap(),
        server_line: line_of("main.luau", "coins //"),
        client_line: line_of("client.luau", "client stops"),
        ..World::default()
    }));
    let base = stand_in(world.clone());

    let (ok, out) = rivet(&base, &["errors", d]);
    assert!(!ok && out.contains("nothing was published"), "{out}");
    let (ok, out) = rivet(&base, &["publish", d, "77", "--restart"]);
    assert!(!ok && out.contains("add `--live`"), "{out}");

    let (ok, out) = rivet(&base, &["publish", d, "77"]);
    assert!(ok, "{out}");
    assert_eq!(out, "saved version 7 of place 77 (game 55)\n");
    {
        let w = world.lock().unwrap();
        assert_eq!(w.published, Some(false));
        assert_eq!(
            w.heard,
            [
                "GET /universes/v1/places/77/universe",
                "GET /asset-delivery-api/v1/assetId/77",
                "GET /file",
                "PATCH /assets/v1/assets/77",
                "GET /assets/v1/operations/abc",
                "GET /asset-delivery-api/v1/assetId/77/version/7",
                "GET /file",
            ]
        );
        // What was uploaded is the place with Rivet's scripts in it.
        let dom = rivet::project::read_place(&w.place).unwrap();
        let main = rivet::project::script_source(&dom, &["ServerScriptService", "Rivet", "main"]);
        assert_eq!(
            main.as_deref(),
            std::fs::read_to_string(dir.join("build/luau/main.luau"))
                .ok()
                .as_deref()
        );
    }
    assert!(dir.join("build/published/77-7/main.luau.map").exists());
    assert!(dir.join("build/published/77-7/client.luau.map").exists());

    // A later build leaves the published line maps alone.
    let (ok, out) = rivet(&base, &["build", d]);
    assert!(ok, "{out}");
    assert!(dir.join("build/published/77-7/main.luau.map").exists());

    let (ok, out) = rivet(&base, &["errors", d]);
    assert!(ok, "{out}");
    assert_eq!(
        out,
        "place 77, version 7: 5 errors on 1 server, 1 play session\n\
         \n\
         rules.rivet:2: an int // by 0\n  \
           2 times on the server, last at 2026-12-14T15:42:00Z\n  \
           in the remote `give`, sent by Bo (2): give(0)\n  \
           the last calls the server heard, oldest first:\n    \
             Ana (1): give(0), 60.0 s before\n    \
             Bo (2): give(0), 0.0 s before\n\
         \n\
         main.rivet:14: Ana's client stops\n  \
           1 time on the client, last at 2026-12-14T15:40:05Z\n\
         \n\
         rules.rivet:2: the server stops\n  \
           2 times on the server, last at 2026-12-14T15:40:03Z\n  \
           stack:\n    \
             rules.rivet:2\n\
         \n\
         Crash dumps were not read: the Open Cloud key lacks `universe.crash-dump:read` \
         (add it on Creator Hub, under the key's Access Permissions), so crashed servers \
         show without their dumps.\n"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn logs_grouped_by_template() {
    // The game whose remote warns with values and stops on 0.
    let dir = std::env::temp_dir().join(format!("rivet-logs-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::copy(
        root().join("tests/roblox/stops/main.rivet"),
        dir.join("main.rivet"),
    )
    .unwrap();
    let d = dir.to_str().unwrap();
    // Two lines of one template, with their values; a print of another
    // that Roblox wrote once and skipped twice as repeats; a plain line twice;
    // a stop, which is `rivet errors`'s; and a line over the rate limit.
    let log = r#"{"gameServerLogs":[
      {"messageTimestampMs":"2026-12-15T10:00:01Z","severity":2,"message":"Ana shares with 0 players","messageTemplate":"{player.Name} shares with {players} players","context":"{\"player.Name\":\"Ana\",\"players\":0}","skippedCount":0,"rateLimitedCount":0},
      {"messageTimestampMs":"2026-12-15T10:00:01Z","severity":2,"message":"{stop}\n{more}","messageTemplate":"{stop}\n{more}","context":"{\"stop\":\"main.rivet:11: an int // by 0\",\"more\":\"  in the remote `share`\"}"},
      {"messageTimestampMs":"2026-12-15T10:00:01Z","severity":3,"message":"main.rivet:11: an int // by 0","stackTrace":""},
      {"messageTimestampMs":"2026-12-15T10:00:03Z","severity":2,"message":"Bo shares with 1 players","messageTemplate":"{player.Name} shares with {players} players","context":"{\"player.Name\":\"Bo\",\"players\":1}","skippedCount":0,"rateLimitedCount":0},
      {"messageTimestampMs":"2026-12-15T10:00:03Z","severity":0,"message":"10","skippedCount":2,"rateLimitedCount":0},
      {"messageTimestampMs":"2026-12-15T10:00:04Z","severity":2,"message":"slow: the remote `share` ran 5.1 ms in one go (a frame has 16.7 ms)","messageTemplate":"slow: the remote `share` ran {ms} ms in one go (a frame has 16.7 ms)","context":"{\"ms\":\"5.1\"}","skippedCount":0,"rateLimitedCount":3}
    ]}"#;
    let world = Arc::new(Mutex::new(World {
        place: rivet::project::baseplate().write().unwrap(),
        server_log: Some(log.to_string()),
        ..World::default()
    }));
    let base = stand_in(world.clone());

    let (ok, out) = rivet(&base, &["logs", d]);
    assert!(!ok && out.contains("nothing was published"), "{out}");
    let (ok, out) = rivet(&base, &["publish", d, "77"]);
    assert!(ok, "{out}");
    // What `rivet logs` reads the template's Rivet line from.
    assert!(dir.join("build/published/77-7/main.luau").exists());

    let (ok, out) = rivet(&base, &["logs", d]);
    assert!(ok, "{out}");
    assert_eq!(
        out,
        "place 77, version 7: 6 lines on 1 server, 1 play session, and 2 stops (`rivet errors`)\n\
         Roblox dropped 3 more lines over its rate limit\n\
         \n\
         print    3  10\n            \
                     on the server, last at 2026-12-15T10:00:03Z, 2 skipped by Roblox as repeats\n\
         \n\
         warning  2  {player.Name} shares with {players} players\n            \
                     main.rivet:9, on the server, last at 2026-12-15T10:00:03Z\n            \
                     player.Name = \"Bo\", players = 1\n\
         \n\
         warning  1  slow: the remote `share` ran {ms} ms in one go (a frame has 16.7 ms)\n            \
                     on the server, last at 2026-12-15T10:00:04Z\n            \
                     ms = \"5.1\"\n\
         \n"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn crashed_servers_beside_errors() {
    let dir = std::env::temp_dir().join(format!("rivet-crashes-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    for f in ["main.rivet", "rules.rivet"] {
        std::fs::copy(root().join("tests/roblox/oops").join(f), dir.join(f)).unwrap();
    }
    let d = dir.to_str().unwrap();
    let (ok, out) = rivet("http://127.0.0.1:9", &["build", d]);
    assert!(ok, "{out}");
    let luau = std::fs::read_to_string(dir.join("build/luau/client.luau")).unwrap();
    let client_line = luau
        .lines()
        .position(|l| l.contains("client stops"))
        .unwrap()
        + 1;
    // Four servers ran version 7, as Roblox lists them: one still running,
    // one that crashed, one that ran out of memory past a day, and one
    // restarted, which is no crash. Their fields as Roblox wrote them on
    // 2026-12-22.
    let servers = r#"{"gameServers":[
      {"placeId":"77","placeVersion":"7","jobId":"job-1","engineVersion":"0.751.0.7511598","createTime":"2026-12-14T15:30:00+00:00","uptime":"00:20:00","shutDown":false,"status":"active","terminationTime":null},
      {"placeId":"77","placeVersion":"7","jobId":"job-2","engineVersion":"0.751.0.7511598","createTime":"2026-12-14T15:40:07+00:00","uptime":"00:12:03.5000000","shutDown":true,"status":"crashed","terminationTime":"2026-12-14T15:52:10.5+00:00"},
      {"placeId":"77","placeVersion":"7","jobId":"job-3","engineVersion":"0.751.0.7511598","createTime":"2026-12-14T15:39:56+00:00","uptime":"1.02:03:04.2500000","shutDown":true,"status":"out_of_memory","terminationTime":"2026-12-15T17:43:00+00:00"},
      {"placeId":"77","placeVersion":"7","jobId":"job-4","engineVersion":"0.751.0.7511598","createTime":"2026-12-14T15:00:00+00:00","uptime":"00:00:09.2590000","shutDown":true,"status":"restarted","terminationTime":"2026-12-14T15:00:09+00:00"}
    ],"nextPageToken":null,"totalCount":4}"#;
    // Three dumps of the place: one 50 seconds after job-2's end, which is
    // its; one of version 7 no listed server took; one of version 6.
    let dumps = r#"{"data":[
      {"dump_id":"d-1","engine_version":"0.751.0.7511598","place_id":77,"place_version":7,"server_uptime":773,"timestamp":"2026-12-14T15:53:00Z"},
      {"dump_id":"d-2","engine_version":"0.750.0.7502040","place_id":77,"place_version":7,"server_uptime":60,"timestamp":"2026-12-14T09:00:00Z"},
      {"dump_id":"d-3","engine_version":"0.750.0.7502040","place_id":77,"place_version":6,"server_uptime":5,"timestamp":"2026-12-13T09:00:00Z"}
    ],"total":3}"#;
    let world = Arc::new(Mutex::new(World {
        place: rivet::project::baseplate().write().unwrap(),
        client_line,
        server_log: Some("{\"gameServerLogs\":[]}".into()),
        servers: Some(servers.into()),
        dumps: Some(dumps.into()),
        ..World::default()
    }));
    let base = stand_in(world.clone());
    let (ok, out) = rivet(&base, &["publish", d, "77"]);
    assert!(ok, "{out}");

    let report = "place 77, version 7: 1 error on 4 servers, 1 play session, 3 crashes\n\
         \n\
         the server ran out of memory after 26 h 3 min\n  \
           at 2026-12-15T17:43:00+00:00, engine 0.751.0.7511598, job job-3\n\
         \n\
         the server crashed after 12 min 3 s\n  \
           at 2026-12-14T15:52:10.5+00:00, engine 0.751.0.7511598, job job-2\n  \
           crash dump d-1\n\
         \n\
         a server crashed, by crash dump d-2\n  \
           at 2026-12-14T09:00:00Z, engine 0.750.0.7502040\n\
         \n\
         main.rivet:14: Ana's client stops\n  \
           1 time on the client, last at 2026-12-14T15:40:05Z\n\
         \n";
    let (ok, out) = rivet(&base, &["errors", d]);
    assert!(ok, "{out}");
    assert_eq!(out, report);

    // A key without `universe.crash-dump:read` still lists the crashed
    // servers, and says once what it lacks.
    world.lock().unwrap().dumps = None;
    let (ok, out) = rivet(&base, &["errors", d]);
    assert!(ok, "{out}");
    assert_eq!(
        out,
        report.replace("  crash dump d-1\n", "").replace(
            "a server crashed, by crash dump d-2\n  at 2026-12-14T09:00:00Z, engine 0.750.0.7502040\n\n",
            ""
        ).replace("3 crashes", "2 crashes")
            + "Crash dumps were not read: the Open Cloud key lacks `universe.crash-dump:read` \
               (add it on Creator Hub, under the key's Access Permissions), so crashed servers \
               show without their dumps.\n"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn products_made_changed_and_taken_off_sale() {
    let dir = std::env::temp_dir().join(format!("rivet-products-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let game = |crate_too: bool| {
        let mut text = String::from(
            "saved struct Wallet {\n    coins: int = 0\n}\n\n\
             @product(\"250 coins\", robux: 25)\n\
             server remote fn coin_pack(player: Player, wallet: Wallet) {\n    wallet.coins += 250\n}\n",
        );
        if crate_too {
            text.push_str(
                "\n@product(\"Crate\", robux: 40, description: \"A crate of parts\")\n\
                 server remote fn open_crate(player: Player, wallet: Wallet) {\n    wallet.coins += 1\n}\n",
            );
        }
        text.push_str("\nclient {\n    coin_pack.buy()\n}\n");
        std::fs::write(dir.join("main.rivet"), text).unwrap();
    };
    game(true);
    let d = dir.to_str().unwrap();
    // Built before any product is made: the prompt says so, and nothing waits
    // for a purchase.
    let (ok, out) = rivet("http://127.0.0.1:9", &["build", d]);
    assert!(ok, "{out}");
    let client = std::fs::read_to_string(dir.join("build/luau/client.luau")).unwrap();
    assert!(
        client.contains("warn(\"the product \\\"250 coins\\\" isn't on Roblox yet"),
        "{client}"
    );

    // A crate made by hand on Creator Hub, off sale at another price.
    let world = Arc::new(Mutex::new(World {
        products: vec![(900, "Crate".into(), String::new(), 50, false)],
        ..World::default()
    }));
    let base = stand_in(world.clone());
    let (ok, out) = rivet(&base, &["products", d, "77"]);
    assert!(ok, "{out}");
    assert_eq!(
        out,
        "made \"250 coins\" for 25 Robux: product 1002\n\
         changed product 900 to \"Crate\" for 40 Robux\n"
    );
    assert_eq!(
        world.lock().unwrap().products,
        [
            (900, "Crate".into(), "A crate of parts".into(), 40, true),
            (1002, "250 coins".into(), String::new(), 25, true),
        ]
    );
    let lock = std::fs::read_to_string(dir.join("products.lock")).unwrap();
    assert!(
        lock.ends_with("game = 55\n\n[products]\n\"250 coins\" = 1002\nCrate = 900\n"),
        "{lock}"
    );

    // The build carries the ids.
    let (ok, out) = rivet(&base, &["build", d]);
    assert!(ok, "{out}");
    let client = std::fs::read_to_string(dir.join("build/luau/client.luau")).unwrap();
    assert!(
        client.contains("PromptProductPurchase(game:GetService(\"Players\").LocalPlayer, 1002)"),
        "{client}"
    );
    let server = std::fs::read_to_string(dir.join("build/luau/main.luau")).unwrap();
    assert!(
        server.contains("[1002] = {") && server.contains("[900] = {"),
        "{server}"
    );

    // Again: nothing to change, and nothing written.
    world.lock().unwrap().heard.clear();
    let (ok, out) = rivet(&base, &["products", d, "77"]);
    assert!(ok, "{out}");
    assert_eq!(out, "the products of game 55 already match the code\n");
    assert_eq!(
        world.lock().unwrap().heard,
        [
            "GET /universes/v1/places/77/universe",
            "GET /developer-products/v2/universes/55/developer-products/creator",
        ]
    );

    // The crate no longer sold: off sale, and out of products.lock.
    game(false);
    let (ok, out) = rivet(&base, &["products", d, "77"]);
    assert!(ok, "{out}");
    assert_eq!(
        out,
        "took \"Crate\" off sale: product 900, which the code no longer sells\n"
    );
    assert!(!world.lock().unwrap().products[0].4);
    let lock = std::fs::read_to_string(dir.join("products.lock")).unwrap();
    assert!(
        lock.ends_with("game = 55\n\n[products]\n\"250 coins\" = 1002\n"),
        "{lock}"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

/// `rivet assets`: each file an asset struct names is uploaded once, as the
/// owner of the place's game, its id kept in assets.lock and written into
/// the game; a file that changes is uploaded again.
#[test]
fn assets_upload_once_and_their_ids_go_in() {
    let dir = std::env::temp_dir().join(format!("rivet-assets-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let game = root().join("tests/roblox/assets");
    for f in [
        "main.rivet",
        "credits.toml",
        "sounds/chime.wav",
        "images/coin.png",
    ] {
        std::fs::create_dir_all(dir.join(f).parent().unwrap()).unwrap();
        std::fs::copy(game.join(f), dir.join(f)).unwrap();
    }
    let d = dir.to_str().unwrap();
    let (ok, out) = rivet("http://127.0.0.1:9", &["check", d]);
    assert!(
        !ok && out.contains("`sounds/chime.wav` isn't on Roblox yet"),
        "{out}"
    );

    let world = Arc::new(Mutex::new(World::default()));
    let base = stand_in(world.clone());

    // Nobody has looked at the coin yet, and no word but the one under it says so.
    let (ok, out) = unseen(&base, &["assets", d, "77"]);
    assert!(
        !ok && out.contains("nothing is uploaded before somebody has looked"),
        "{out}"
    );
    assert!(out.contains("  images/coin.png\n"), "{out}");
    let (ok, out) = unseen(&base, &["assets", d, "--seen", "a word"]);
    assert!(!ok && out.contains("isn't the word"), "{out}");
    let coin = std::fs::read(dir.join("images/coin.png")).unwrap();
    let noted = [&coin[..], b"made at https://example.org/coins"].concat();
    std::fs::write(dir.join("images/coin.png"), noted).unwrap();
    let (ok, out) = unseen(&base, &["assets", d, "--look"]);
    assert!(!ok && out.contains("“https://example.org/coins”"), "{out}");
    std::fs::write(dir.join("images/coin.png"), coin).unwrap();
    assert_eq!(world.lock().unwrap().heard, [""; 0]);

    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok, "{out}");
    assert_eq!(
        out,
        "uploaded sounds/chime.wav: 9001\nuploaded images/coin.png: 9002\n"
    );
    {
        let w = world.lock().unwrap();
        assert_eq!(
            w.heard,
            [
                "GET /universes/v1/places/77/universe",
                "GET /cloud/v2/universes/55",
                "POST /assets/v1/assets",
                "GET /assets/v1/operations/up-1",
                "POST /assets/v1/assets",
                "GET /assets/v1/operations/up-2",
                "GET /assets/v1/assets/9002/versions/1",
                "GET /assets/v1/assets/9001/versions/1",
            ]
        );
        let sound = &w.uploads[0];
        assert!(sound.contains(r#""assetType":"Audio""#), "{sound}");
        assert!(sound.contains(r#""creator":{"userId":66}"#), "{sound}");
        assert!(sound.contains("Content-Type: audio/wav"), "{sound}");
        assert!(sound.contains(r#""published":true"#), "{sound}");
        assert!(!sound.contains("chime"), "{sound}");
        assert!(w.uploads[1].contains(r#""assetType":"Image""#));
        assert!(w.uploads[1].contains("Content-Type: image/png"));
    }
    let (ok, out) = rivet(&base, &["check", d]);
    assert!(ok, "{out}");
    let (ok, out) = rivet(&base, &["build", d]);
    assert!(ok, "{out}");
    let luau = std::fs::read_to_string(dir.join("build/luau/main.luau")).unwrap();
    assert!(luau.contains(r#"id = "rbxassetid://9001""#), "{luau}");
    assert!(luau.contains(r#"Texture = "rbxassetid://9002""#), "{luau}");

    // Nothing changed: nothing goes up. A changed file goes up again.
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok, "{out}");
    assert_eq!(
        out,
        "all 2 files are on Roblox already, as assets.lock says\n"
    );
    std::fs::write(dir.join("images/coin.png"), b"another coin").unwrap();
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok, "{out}");
    assert_eq!(out, "uploaded images/coin.png: 9003\n");
    let lock = std::fs::read_to_string(dir.join("assets.lock")).unwrap();
    assert!(
        lock.contains("id = 9003") && lock.contains("id = 9001"),
        "{lock}"
    );
    // The one that it replaced stays written down.
    assert!(
        !lock.contains("review") && lock.find("[[before]]") < lock.find("id = 9002"),
        "{lock}"
    );

    // Once Roblox takes versions, the picture keeps its id.
    world.lock().unwrap().takes_versions = true;
    std::fs::write(dir.join("images/coin.png"), b"a third coin").unwrap();
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok, "{out}");
    assert_eq!(out, "uploaded images/coin.png: 9003, version 2\n");
    let (ok, out) = rivet(&base, &["build", d]);
    assert!(ok, "{out}");
    let luau = std::fs::read_to_string(dir.join("build/luau/main.luau")).unwrap();
    assert!(
        luau.contains(r#"Texture = "rbxassetid://9003&version=2""#),
        "{luau}"
    );
    let _ = std::fs::remove_dir_all(&dir);
}

/// The code of a game that shows each of these pictures.
fn pictures(files: &[&str]) -> String {
    let mut fields = String::new();
    let mut shown = String::new();
    for f in files {
        let name = f.trim_end_matches(".png");
        fields.push_str(&format!("    @file(\"{f}\")\n    {name}: Image\n"));
        shown.push_str(&format!("Decal(Texture: Look.{name}, Parent: workspace)\n"));
    }
    format!("asset struct Look {{\n{fields}}}\n\n{shown}")
}

/// A game with one picture, coin.png, and a credit for money.png too.
fn a_coin(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("rivet-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("main.rivet"), pictures(&["coin.png"])).unwrap();
    std::fs::write(dir.join("coin.png"), "a coin").unwrap();
    std::fs::write(
        dir.join("credits.toml"),
        "[[credit]]\nfiles = [\"coin.png\", \"money.png\"]\nmaker = \"us\"\nsource = \"drawn by hand\"\nlicense = \"ours\"\ntaken = \"2026-12-28\"\n",
    )
    .unwrap();
    dir
}

/// Roblox looks at an upload after it took it: `rivet assets` asks again, and
/// a refusal stops everything, for the same file under any name.
#[test]
fn a_refused_file_never_goes_up_again() {
    let dir = a_coin("refused");
    let write = |file: &str, text: &str| std::fs::write(dir.join(file), text).unwrap();
    let d = dir.to_str().unwrap();
    let lock = || std::fs::read_to_string(dir.join("assets.lock")).unwrap();
    let world = Arc::new(Mutex::new(World::default()));
    let base = stand_in(world.clone());
    let says = |id: u64, what: &'static str| {
        world.lock().unwrap().says.insert(id, what);
    };

    says(9001, "Reviewing");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(
        ok && out.starts_with("uploaded coin.png: 9001\nRoblox still looks at coin.png"),
        "{out}"
    );
    assert!(lock().contains("review = \"waiting\""), "{}", lock());

    says(9001, "Rejected");
    for name in ["coin.png", "money.png"] {
        if name == "money.png" {
            std::fs::rename(dir.join("coin.png"), dir.join(name)).unwrap();
            write("main.rivet", &pictures(&[name]));
        }
        let (ok, out) = rivet(&base, &["assets", d, "77"]);
        assert!(!ok && out.contains("Roblox refused coin.png"), "{out}");
        assert!(lock().contains("review = \"refused\""), "{}", lock());
    }
    assert_eq!(world.lock().unwrap().uploads.len(), 1);
    std::fs::rename(dir.join("money.png"), dir.join("coin.png")).unwrap();
    write("main.rivet", &pictures(&["coin.png"]));
    let (ok, out) = rivet(&base, &["check", d]);
    assert!(
        !ok && out.contains("Roblox refused `coin.png`, so no player gets it"),
        "{out}"
    );
    let (ok, out) = rivet(&base, &["build", d]);
    assert!(!ok && out.contains("nothing is built"), "{out}");

    // Another file goes up, as an asset of its own; the refused one stays
    // written down.
    write("coin.png", "another coin");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok, "{out}");
    assert_eq!(out, "uploaded coin.png: 9002\n");
    assert!(
        lock().find("id = 9002") < lock().find("id = 9001") && lock().contains("9001"),
        "{}",
        lock()
    );
    let (ok, out) = rivet(&base, &["assets", d, "--check"]);
    assert!(ok, "{out}");
    assert_eq!(out, "Roblox approved its one file\n");
    write("coin.png", "a coin");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(!ok && out.contains("Roblox refused coin.png"), "{out}");

    // What was approved once can be refused later: `--check` finds out.
    write("coin.png", "another coin");
    says(9002, "Rejected");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok && out.contains("on Roblox already"), "{out}");
    let (ok, out) = rivet(&base, &["assets", d, "--check"]);
    assert!(!ok && out.contains("Roblox refused coin.png"), "{out}");
    let _ = std::fs::remove_dir_all(&dir);
}

/// An upload that was replaced while Roblox still looked at it, one it made
/// nothing of, and one it never answered: none goes up a second time.
#[test]
fn what_was_sent_is_never_forgotten() {
    let dir = a_coin("sent");
    let write = |file: &str, text: &str| std::fs::write(dir.join(file), text).unwrap();
    let d = dir.to_str().unwrap();
    let lock = || std::fs::read_to_string(dir.join("assets.lock")).unwrap();
    let world = Arc::new(Mutex::new(World::default()));
    let base = stand_in(world.clone());
    let says = |id: u64, what: &'static str| {
        world.lock().unwrap().says.insert(id, what);
    };
    let uploads = || world.lock().unwrap().uploads.len();

    // Replaced while Roblox looks at it, then refused.
    says(9001, "Reviewing");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok, "{out}");
    write("coin.png", "another coin");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok && out == "uploaded coin.png: 9002\n", "{out}");
    assert!(lock().contains("[[before]]"), "{}", lock());
    says(9001, "MODERATION_STATE_REJECTED");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(
        ok && out.contains("Roblox refused what coin.png was before"),
        "{out}"
    );
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok && out.contains("on Roblox already"), "{out}");
    assert!(lock().contains("review = \"refused\""), "{}", lock());
    let (ok, out) = rivet(&base, &["assets", d, "--check"]);
    assert!(ok && out == "Roblox approved its one file\n", "{out}");
    write("coin.png", "a coin");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(!ok && out.contains("Roblox refused coin.png"), "{out}");
    assert_eq!(uploads(), 2);

    // An approved one that comes back is on Roblox already, by any name.
    write("coin.png", "a third coin");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok && out == "uploaded coin.png: 9003\n", "{out}");
    write("coin.png", "another coin");
    write("money.png", "a third coin");
    write("main.rivet", &pictures(&["coin.png", "money.png"]));
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(
        ok && out == "coin.png went up before\nmoney.png went up before\n",
        "{out}"
    );
    assert_eq!(uploads(), 3);

    // Roblox makes nothing of one: the run ends there, and so does the next.
    world
        .lock()
        .unwrap()
        .fails
        .insert(4, "Content is moderated");
    write("coin.png", "a fourth coin");
    write("money.png", "a fifth coin");
    for _ in 0..2 {
        let (ok, out) = rivet(&base, &["assets", d, "77"]);
        assert!(
            !ok && out.contains("Roblox refused coin.png: Content is moderated"),
            "{out}"
        );
        assert!(!out.contains("money.png"), "{out}");
        assert_eq!(uploads(), 4);
    }

    // No answer: nobody knows whether Roblox has it, so no run sends it again
    // before somebody has looked.
    write("coin.png", "another coin");
    world.lock().unwrap().lost = true;
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(
        !ok && out.contains("answered 504") && out.contains("look for a name that ends with"),
        "{out}"
    );
    world.lock().unwrap().lost = false;
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(
        !ok && out.contains("money.png: another run is sending it, or broke off"),
        "{out}"
    );
    assert_eq!(uploads(), 5);
    write(
        "assets.lock",
        &lock().replace("operation = \"sent\"", "id = 9005"),
    );
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok && out.contains("on Roblox already"), "{out}");
    assert!(!lock().contains("waiting"), "{}", lock());

    // A run that broke off after Roblox took a file: the next asks how it
    // went, and one asset that is gone hides nothing of another.
    let half = lock().replace(
        "id = 9002\n",
        "operation = \"operations/up-1\"\nreview = \"waiting\"\n",
    );
    write("assets.lock", &half);
    write("money.png", "a third coin");
    says(9001, "Approved");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok, "{out}");
    assert!(
        !lock().contains("operation") && lock().contains("id = 9001"),
        "{}",
        lock()
    );
    says(9003, "gone");
    says(9001, "Rejected");
    let (ok, out) = rivet(&base, &["assets", d, "--check"]);
    assert!(
        !ok && out.contains("Roblox no longer has money.png")
            && out.contains("Roblox refused coin.png"),
        "{out}"
    );
    assert_eq!(uploads(), 5);
    let _ = std::fs::remove_dir_all(&dir);
}

/// Roblox refuses the next version of a picture whose first one it approved:
/// the first one's yes is not the second one's, and a file that left the game
/// is remembered.
#[test]
fn a_refused_version_is_not_the_one_before_it() {
    let dir = a_coin("version");
    let write = |file: &str, text: &str| std::fs::write(dir.join(file), text).unwrap();
    let d = dir.to_str().unwrap();
    let world = Arc::new(Mutex::new(World::default()));
    let base = stand_in(world.clone());
    let uploads = || world.lock().unwrap().uploads.len();
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok, "{out}");

    world.lock().unwrap().takes_versions = true;
    world.lock().unwrap().fails.insert(2, "Asset is moderated");
    write("coin.png", "another coin");
    let refused = |args: &[&str]| {
        let (ok, out) = rivet(&base, args);
        assert!(!ok && out.contains("Roblox refused"), "{out}");
        assert_eq!(uploads(), 2);
    };
    refused(&["assets", d, "77"]);
    refused(&["assets", d, "--check"]);
    refused(&["build", d]);
    // Nor does an answer that names no yes and no no take it back.
    world.lock().unwrap().says.insert(9001, "Reviewing");
    refused(&["assets", d, "--check"]);
    world.lock().unwrap().says.clear();
    write("main.rivet", "print(\"no picture\")\n");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok && out.contains("no asset struct names a file"), "{out}");
    write("main.rivet", &pictures(&["coin.png"]));
    refused(&["assets", d, "77"]);
    // The one before it is still there.
    write("coin.png", "a coin");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok && out == "coin.png went up before\n", "{out}");
    // Roblox takes a version, and then says that it has none for pictures.
    let no = "Updating Image is not supported yet";
    world.lock().unwrap().fails.insert(3, no);
    write("coin.png", "a third coin");
    let (ok, out) = rivet(&base, &["assets", d, "77"]);
    assert!(ok && out == "uploaded coin.png: 9004\n", "{out}");
    let _ = std::fs::remove_dir_all(&dir);
}

/// A file of a package from a folder goes up once: its id is kept beside the
/// package, so another game that uses it, here through a package of its own,
/// uploads nothing.
#[test]
fn a_package_s_files_upload_once_for_every_game() {
    let dir = std::env::temp_dir().join(format!("rivet-assets-kit-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let game = root().join("tests/roblox/assets");
    for f in ["credits.toml", "sounds/chime.wav"] {
        let to = dir.join("kit").join(f);
        std::fs::create_dir_all(to.parent().unwrap()).unwrap();
        std::fs::copy(game.join(f), to).unwrap();
    }
    let write = |file: &str, text: &str| {
        let to = dir.join(file);
        std::fs::create_dir_all(to.parent().unwrap()).unwrap();
        std::fs::write(to, text).unwrap();
    };
    write(
        "kit/lib.rivet",
        "pub asset struct Bell {\n    @file(\"sounds/chime.wav\")\n    chime: Sound\n}\n\npub fn ring(x: Part) {\n    Bell.of(x).chime.Play()\n}\n",
    );
    write(
        "town/lib.rivet",
        "use kit.{ring}\n\npub fn toll(x: Part) {\n    ring(x)\n}\n",
    );
    write("town/rivet.toml", "[packages]\nkit = \"../kit\"\n");
    write("one/main.rivet", "use kit.{ring}\n\nring(Part())\n");
    write("one/rivet.toml", "[packages]\nkit = \"../kit\"\n");
    write("two/main.rivet", "use town.{toll}\n\ntoll(Part())\n");
    write("two/rivet.toml", "[packages]\ntown = \"../town\"\n");

    let world = Arc::new(Mutex::new(World::default()));
    let base = stand_in(world.clone());
    for g in ["one", "two"] {
        let at = dir.join(g);
        let at = at.to_str().unwrap();
        let (ok, out) = rivet(&base, &["check", at]);
        assert!(ok == (g == "two"), "{out}");
        assert_eq!(out.contains("isn't on Roblox yet"), g == "one", "{out}");
        let (ok, out) = rivet(&base, &["assets", at, "77"]);
        assert!(ok, "{out}");
        if g == "one" {
            assert_eq!(out, "uploaded ../kit/sounds/chime.wav: 9001\n");
        } else {
            assert_eq!(
                out,
                "its one file is on Roblox already, as assets.lock says\n"
            );
        }
        let (ok, out) = rivet(&base, &["build", at]);
        assert!(ok, "{out}");
        let luau = std::fs::read_to_string(dir.join(g).join("build/luau/main.luau")).unwrap();
        assert!(luau.contains(r#"id = "rbxassetid://9001""#), "{luau}");
        assert!(!dir.join(g).join("assets.lock").exists());
    }
    // One that uses it from the registry gets the ids that came with it.
    write(
        "kit/rivet.toml",
        "[package]\nname = \"ours/kit\"\nversion = \"0.1.0\"\n\n[registry]\nrivet = \"../registry\"\n",
    );
    std::fs::create_dir_all(dir.join("registry")).unwrap();
    let kit = dir.join("kit");
    let (ok, out) = rivet(&base, &["publish", kit.to_str().unwrap()]);
    assert!(ok, "{out}");
    write("far/main.rivet", "use kit.{ring}\n\nring(Part())\n");
    write(
        "far/rivet.toml",
        "[registry]\nrivet = \"../registry\"\n\n[packages]\nkit = \"rivet:ours/kit@0.1.0\"\n",
    );
    let far = dir.join("far");
    let far = far.to_str().unwrap();
    let (ok, out) = rivet(&base, &["build", far]);
    assert!(ok, "{out}");
    let (ok, out) = rivet(&base, &["assets", far, "77"]);
    assert!(ok && out.contains("on Roblox already"), "{out}");
    // A sound that moves from a package into a game was there before.
    write(
        "own/main.rivet",
        "asset struct Door {\n    @file(\"bell.wav\")\n    bell: Sound\n}\n\nuse kit.{ring}\n\nring(Part())\nDoor.of(Part()).bell.Play()\n",
    );
    write("own/rivet.toml", "[packages]\nkit = \"../kit\"\n");
    write(
        "own/credits.toml",
        "[[credit]]\nfiles = [\"bell.wav\"]\nmaker = \"us\"\nsource = \"by hand\"\nlicense = \"ours\"\ntaken = \"2026-12-28\"\n",
    );
    std::fs::copy(dir.join("kit/sounds/chime.wav"), dir.join("own/bell.wav")).unwrap();
    let own = dir.join("own");
    let own = own.to_str().unwrap();
    let (_, out) = rivet(&base, &["check", own]);
    assert!(out.contains("`bell.wav` isn't on Roblox yet"), "{out}");
    let (ok, out) = rivet(&base, &["assets", own, "77"]);
    assert!(ok && out == "bell.wav went up before\n", "{out}");
    assert_eq!(world.lock().unwrap().uploads.len(), 1);
    let lock = std::fs::read_to_string(dir.join("kit/assets.lock")).unwrap();
    assert!(lock.contains("file = \"sounds/chime.wav\""), "{lock}");
    let _ = std::fs::remove_dir_all(&dir);
}

/// A material, or a surface of a shape, as Studio saves it to a file.
fn material(color: u64) -> String {
    format!(
        "<roblox version=\"4\"><Item class=\"MaterialVariant\" referent=\"A\"><Properties>\
         <string name=\"Name\">x</string><token name=\"BaseMaterial\">1360</token>\
         <Content name=\"ColorMap\"><url>rbxassetid://{color}</url></Content>\
         </Properties></Item></roblox>"
    )
}

/// A material has its pack before a player's Roblox asks for it, and a
/// package's is made once for every game.
#[test]
fn a_material_s_pack_is_made_once_and_goes_into_the_place() {
    let dir = std::env::temp_dir().join(format!("rivet-assets-packs-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let write = |file: &str, text: &str| {
        let to = dir.join(file);
        std::fs::create_dir_all(to.parent().unwrap()).unwrap();
        std::fs::write(to, text).unwrap();
    };
    write(
        "kit/lib.rivet",
        "pub fn hum(x: number) -> number {\n    return x\n}\n",
    );
    write("kit/place/MaterialService/Mud.rbxmx", &material(41));
    for g in ["one", "two"] {
        write(
            &format!("{g}/main.rivet"),
            "use kit.{hum}\n\nprint(hum(1))\n",
        );
        write(&format!("{g}/rivet.toml"), "[packages]\nkit = \"../kit\"\n");
    }
    write("two/place/MaterialService/Turf.rbxmx", &material(42));

    let world = Arc::new(Mutex::new(World::default()));
    let base = stand_in(world.clone());
    let at = |g: &str| dir.join(g).to_str().unwrap().to_string();
    let (ok, out) = rivet(&base, &["place", &at("one")]);
    assert!(
        ok && out.contains("the material `Mud` has no texture pack yet"),
        "{out}"
    );
    let place = |g: &str| {
        let bytes = std::fs::read(dir.join(g).join("build/place.rbxl")).unwrap();
        rivet::project::read_place(&bytes).unwrap().dump()
    };
    assert!(!place("one").contains("TexturePack"));

    let (ok, out) = rivet(&base, &["assets", &at("one"), "77"]);
    assert!(
        ok && out.ends_with("made the texture pack of a material\n"),
        "{out}"
    );
    let sent = world.lock().unwrap().uploads[0].clone();
    assert!(sent.contains("\"assetType\":\"TexturePack\""), "{sent}");
    assert!(sent.contains("<color>41</color>"), "{sent}");
    assert!(!dir.join("one/assets.lock").exists());
    let lock = std::fs::read_to_string(dir.join("kit/assets.lock")).unwrap();
    assert!(
        lock.contains("[[pack]]\nid = 9001\nof = \"material\"\n"),
        "{lock}"
    );

    // The second game finds the package's, and keeps its own itself.
    assert!(rivet(&base, &["check", &at("two")]).0);
    let (ok, out) = rivet(&base, &["assets", &at("two"), "77"]);
    assert!(
        ok && out.ends_with("made the texture pack of a material\n"),
        "{out}"
    );
    let lock = std::fs::read_to_string(dir.join("two/assets.lock")).unwrap();
    assert!(
        lock.contains("color = 42\n") && !lock.contains("color = 41\n"),
        "{lock}"
    );
    let (ok, out) = rivet(&base, &["assets", &at("two"), "77"]);
    assert!(ok && !out.contains("made"), "{out}");
    let (ok, out) = rivet(&base, &["place", &at("two")]);
    assert!(ok && !out.contains("texture pack"), "{out}");
    let two = place("two");
    for id in [9001, 9002] {
        assert!(
            two.contains(&format!("{:?}", format!("rbxassetid://{id}").into_bytes())),
            "{two}"
        );
    }
    let _ = std::fs::remove_dir_all(&dir);
}

//! `rivet test --roblox` against a stand-in for Open Cloud's Game Server API
//! on this machine: what it does when a server dies in a test, when Roblox's
//! limit holds, and when a test leaves what can't be put back. What a real
//! server does was checked on Roblox (`servers.rs`).

use std::io::{BufRead, BufReader, Read, Write};
use std::net::TcpListener;
use std::process::Command;
use std::sync::{Arc, Mutex};

const GAME: &str = "\
test(\"one\") {
    let part = Part()
    expect(part.Name == \"Part\")
}

test(\"two\") {
    let part = Part()
    expect(part.Name == \"Part\")
}

test(\"three\") {
    let part = Part()
    expect(part.Name == \"Part\")
}
";

/// What the stand-in answers a question of how far the tests are.
#[derive(Clone, Copy)]
enum Say {
    /// How the driver ended, empty while it runs, then the results since the
    /// last question.
    Gives(&'static str, &'static [&'static str]),
    /// The server dies: the task goes on for good.
    Dies,
    /// Roblox's limit, from here on.
    Limit,
}

const HEAD: &str = "0 0.0\n--rivet-roblox-- 0.751.0\n";

#[derive(Default)]
struct World {
    /// What each server answers, in turn.
    plan: Vec<Vec<Say>>,
    started: usize,
    stopped: usize,
    asked: usize,
    dead: bool,
    limit: bool,
    output: String,
}

fn answer(w: &mut World, method: &str, path: &str, body: &str) -> (u16, String) {
    if w.limit {
        return (429, "{\"detail\":\"too many requests\"}".into());
    }
    if method == "DELETE" {
        w.stopped += 1;
        return (200, "{}".into());
    }
    let task = |state: &str, out: &str| {
        format!(
            "{{\"path\":\"s/tasks/t\",\"state\":\"{state}\",\"output\":{{\"results\":[{out}]}}}}"
        )
    };
    if method == "POST" && path.ends_with("/game-servers") {
        w.started += 1;
        w.asked = 0;
        w.dead = false;
        return (201, "{\"path\":\"p/s\",\"status\":\"PENDING\"}".into());
    }
    if method == "POST" {
        if !body.contains("driver:SetAttribute") {
            w.output = "\"true\"".into();
            return (201, task("QUEUED", ""));
        }
        let say = w.plan[w.started - 1][w.asked];
        w.asked += 1;
        match say {
            Say::Gives(over, results) => {
                // Each value as the JSON of itself, in a string.
                let json =
                    |s: &str| rivet::json::Json::from(rivet::json::Json::from(s).write()).write();
                let all: Vec<String> = [over].iter().chain(results).map(|s| json(s)).collect();
                w.output = all.join(",");
            }
            Say::Dies => w.dead = true,
            Say::Limit => {
                w.limit = true;
                return (429, String::new());
            }
        }
        return (201, task("QUEUED", ""));
    }
    if path.contains("/tasks/") {
        return (
            200,
            if w.dead {
                task("PROCESSING", "")
            } else {
                task("COMPLETE", &w.output)
            },
        );
    }
    let status = if w.dead { "STOPPED" } else { "READY" };
    (200, format!("{{\"status\":\"{status}\"}}"))
}

/// Runs the game's tests against a stand-in that answers by `plan`: whether
/// they passed, what was printed, and how many servers were started and
/// stopped.
fn run(name: &str, plan: Vec<Vec<Say>>, patience: &str) -> (bool, String, usize, usize) {
    let world = Arc::new(Mutex::new(World {
        plan,
        ..World::default()
    }));
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let base = format!("http://{}", listener.local_addr().unwrap());
    let w = world.clone();
    std::thread::spawn(move || {
        for stream in listener.incoming() {
            let mut stream = stream.unwrap();
            let mut reader = BufReader::new(stream.try_clone().unwrap());
            let mut first = String::new();
            reader.read_line(&mut first).unwrap();
            let mut words = first.split_whitespace().map(str::to_string);
            let (method, path) = (words.next().unwrap(), words.next().unwrap());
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
                expect |= line.starts_with("expect:");
            }
            if expect {
                stream.write_all(b"HTTP/1.1 100 Continue\r\n\r\n").unwrap();
            }
            let mut body = vec![0; length];
            reader.read_exact(&mut body).unwrap();
            let body = String::from_utf8_lossy(&body);
            let (status, out) = answer(&mut w.lock().unwrap(), &method, &path, &body);
            write!(
                stream,
                "HTTP/1.1 {status} X\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{out}",
                out.len()
            )
            .unwrap();
        }
    });
    let file =
        std::env::temp_dir().join(format!("rivet-servers-{}-{name}.rivet", std::process::id()));
    std::fs::write(&file, GAME).unwrap();
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("test")
        .arg(&file)
        .arg("--roblox")
        .env("RIVET_CLOUD", base)
        .env("RIVET_UNIVERSE_ID", "55")
        .env("RIVET_PLACE_ID", "77")
        .env("RIVET_PATIENCE", patience)
        .env_remove("RIVET_ORDER")
        .env("NO_PROXY", "127.0.0.1")
        .env("no_proxy", "127.0.0.1")
        .output()
        .unwrap();
    let _ = std::fs::remove_file(&file);
    let text =
        String::from_utf8_lossy(&out.stdout).into_owned() + &String::from_utf8_lossy(&out.stderr);
    let w = world.lock().unwrap();
    (out.status.success(), text, w.started, w.stopped)
}

const ONE: &str = "1 0.1\n\n--rivet--\nok\n";
const TWO: &str = "2 0.1\n\n--rivet--\nok\n";
const THREE: &str = "3 0.1\n\n--rivet--\nok\n";

#[test]
fn a_games_tests_take_one_server() {
    let (passed, text, started, stopped) = run(
        "one",
        vec![vec![
            Say::Gives("", &[HEAD, ONE]),
            Say::Gives("done in 1 s", &[TWO, THREE]),
        ]],
        "5",
    );
    assert!(passed, "{text}");
    assert!(
        text.contains("3 tests: 3 passed, 0 failed, 3 on Roblox 0.751.0"),
        "{text}"
    );
    assert_eq!((started, stopped), (1, 1), "{text}");
}

#[test]
fn the_test_a_server_dies_in_is_named_and_the_rest_go_on() {
    let (passed, text, started, _) = run(
        "dies",
        vec![
            vec![Say::Gives("", &[HEAD, ONE]), Say::Dies],
            // Now each test waits until the one before is in.
            vec![Say::Gives("", &[HEAD]), Say::Dies],
            vec![Say::Gives("done in 1 s", &[HEAD, THREE])],
        ],
        "5",
    );
    assert!(!passed, "{text}");
    assert!(text.contains("ok    one, on Roblox"), "{text}");
    assert!(
        text.contains("FAIL  two, on Roblox\n      stopped with an error: Roblox's server stopped while this test ran"),
        "{text}"
    );
    assert!(text.contains("ok    three, on Roblox"), "{text}");
    assert_eq!(started, 3, "{text}");
}

#[test]
fn a_test_that_leaves_something_ends_its_server() {
    let (passed, text, started, stopped) = run(
        "unclean",
        vec![
            vec![Say::Gives(
                "unclean Workspace lost its Camera",
                &[HEAD, ONE],
            )],
            vec![Say::Gives("done in 1 s", &[HEAD, TWO, THREE])],
        ],
        "5",
    );
    assert!(passed, "{text}");
    assert!(
        text.contains("the tests left go on a new server: Workspace lost its Camera"),
        "{text}"
    );
    assert_eq!((started, stopped), (2, 2), "{text}");
}

#[test]
fn results_that_are_in_outlive_roblox_s_limit() {
    let (passed, text, _, _) = run(
        "limit",
        vec![vec![Say::Gives("", &[HEAD, ONE]), Say::Limit]],
        "1",
    );
    assert!(!passed, "{text}");
    assert!(text.contains("ok    one, on Roblox"), "{text}");
    assert!(
        text.contains("skip  two\n      not run: Roblox's limit held for "),
        "{text}"
    );
    assert!(
        text.contains("3 tests: 1 passed, 0 failed, 2 on Roblox not run"),
        "{text}"
    );
    assert!(!text.contains("disagree"), "{text}");
}

#[test]
fn a_test_that_needs_a_new_server_s_data_stores_runs_again_last() {
    let (passed, text, started, stopped) = run(
        "again",
        vec![
            vec![Say::Gives(
                "done in 1 s",
                &[HEAD, ONE, "2 0.1\n\n--rivet-again--", THREE],
            )],
            vec![Say::Gives("done in 1 s", &[HEAD, TWO])],
        ],
        "5",
    );
    assert!(passed, "{text}");
    assert!(
        text.contains("one test runs again on a new server"),
        "{text}"
    );
    assert_eq!((started, stopped), (2, 2), "{text}");
}

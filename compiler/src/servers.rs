//! Open Cloud's Game Server API, for `rivet test --roblox`: a real Team Test
//! server of a place, started, given Luau tasks to run, and stopped. Unlike a
//! Luau execution task's, its game is running: Scripts start, physics steps,
//! and destroying a Script stops every thread and connection it made, which
//! is what lets many tests share one server.
//!
//! The API, beta since 2026-12-16:
//! <https://create.roblox.com/docs/cloud/reference/features/luau-execution>
//! and <https://devforum.roblox.com/t/5035788>. What it did on the test
//! places, Roblox 0.751, 2026-12-24:
//!
//! - A server is ready in about 3 seconds, and stops after 3 idle minutes.
//! - A task takes 3 MB of Luau at least, and gives as much back.
//! - A task can't reach the data stores (`GetService` gives nil), but a
//!   Script it puts in the place can, so the tests are Scripts.
//! - A task that runs out of its time fails, and what it did to the place
//!   stays for the next task. Its logs come back empty.
//! - When a server dies, its tasks stay `PROCESSING` for good, their logs
//!   empty: only the server's own status says `STOPPED`.
//! - Limits: a server started a second and 12 a minute, 45 other requests a
//!   minute, and five Team Test servers a place; past one, a 429.

use std::time::{Duration, Instant};

use crate::cloud::{Body, Fail, USUAL, patience, read_answer, request};
use crate::json::Json;

const SCOPE: &str = "universe.place.luau-execution-session:write";

/// How long a start waits for its turn, in seconds: a place holds five
/// servers, and one is taken for as long as a game's tests last.
const TURN: u64 = 900;

/// The longest a task may take beyond its own time before its server is
/// looked at, in seconds.
const LATE: u64 = 4;

/// A Team Test server of a place, running until dropped.
pub struct GameServer {
    path: String,
}

/// What a task gave back.
pub enum Done {
    /// Each value it returned.
    Gave(Vec<Json>),
    /// It stopped, with why.
    Failed(String),
    /// The server is gone.
    Dead,
}

impl GameServer {
    /// Starts a server of the place, of its saved `version` when one is
    /// named, else its latest, and waits until it is ready. When the place
    /// has none free, it waits for its turn, or gives up at once.
    pub fn start(
        (universe, place): (u64, u64),
        version: Option<u64>,
        waits: bool,
    ) -> Result<GameServer, Fail> {
        let of = format!("/game-runtime/v1/universes/{universe}/places/{place}");
        let path = format!(
            "{of}/{}game-servers",
            version.map_or(String::new(), |v| format!("versions/{v}/"))
        );
        let body = Json::Obj(vec![("serverType".into(), Json::from("TEAM_TEST"))]);
        let answer = request(
            "POST",
            &path,
            &Body::Json(body.write()),
            SCOPE,
            if waits {
                patience(TURN)
            } else {
                Duration::ZERO
            },
        )?;
        let made = read_answer("POST", &path, &answer)?;
        let job = made
            .get_str("path")
            .and_then(|p| p.rsplit('/').next())
            .ok_or("Open Cloud gave the server no path")?;
        let server = GameServer {
            path: format!("{of}/game-servers/{job}"),
        };
        let started = Instant::now();
        loop {
            std::thread::sleep(Duration::from_millis(1500));
            match server.status()?.as_str() {
                "READY" => return Ok(server),
                // It may not be found for a moment while it registers.
                "" | "PENDING" | "STARTING" | "PROVISIONING" => {}
                other => {
                    return Err(Fail::Other(format!(
                        "the server of place {place} is {other}, not ready"
                    )));
                }
            }
            if started.elapsed() > Duration::from_secs(120) {
                return Err(Fail::Other(format!(
                    "the server of place {place} was not ready after 2 minutes"
                )));
            }
        }
    }

    /// The server's status, `READY` while it runs; empty when it isn't found.
    fn status(&self) -> Result<String, Fail> {
        let answer = request("GET", &self.path, &Body::None, SCOPE, patience(USUAL))?;
        if answer.status == 404 {
            return Ok(String::new());
        }
        let got = read_answer("GET", &self.path, &answer)?;
        Ok(got.get_str("status").unwrap_or("").to_string())
    }

    /// Runs `script` as a task that should end within `most` seconds, and
    /// waits for it. It is asked about first after `first` seconds, since
    /// each question counts against the limit every run shares.
    pub fn run(&self, script: &str, first: u64, most: u64) -> Result<Done, Fail> {
        let tasks = format!("{}/tasks", self.path);
        let body = Json::Obj(vec![
            ("script".into(), Json::from(script)),
            ("timeoutSeconds".into(), Json::Num((most + 30).to_string())),
        ]);
        let answer = request(
            "POST",
            &tasks,
            &Body::Json(body.write()),
            SCOPE,
            patience(USUAL),
        )?;
        if gone(&answer) {
            return Ok(Done::Dead);
        }
        let task = read_answer("POST", &tasks, &answer)?;
        let id = task
            .get_str("path")
            .and_then(|p| p.rsplit('/').next())
            .ok_or("Open Cloud gave the task no path")?;
        let path = format!("{tasks}/{id}");
        let started = Instant::now();
        std::thread::sleep(Duration::from_secs(first));
        loop {
            let answer = request("GET", &path, &Body::None, SCOPE, patience(USUAL))?;
            if gone(&answer) {
                return Ok(Done::Dead);
            }
            let task = read_answer("GET", &path, &answer)?;
            match task.get_str("state").unwrap_or("") {
                "COMPLETE" => {
                    return Ok(Done::Gave(task.at("output.results").arr().to_vec()));
                }
                "FAILED" | "CANCELLED" => {
                    return Ok(Done::Failed(
                        task.at("error.message")
                            .str()
                            .unwrap_or("the task was cancelled")
                            .to_string(),
                    ));
                }
                _ => {}
            }
            let late = started.elapsed().as_secs().saturating_sub(most);
            if late > LATE {
                // A server busy with a loop that never waits comes back when
                // Roblox stops the loop, after 10 seconds; a dead one never.
                if self.status()? != "READY" || late > 90 {
                    return Ok(Done::Dead);
                }
                std::thread::sleep(Duration::from_secs(5));
            }
            std::thread::sleep(Duration::from_secs(2));
        }
    }
}

/// Whether an answer says its server has stopped.
fn gone(answer: &crate::cloud::Answer) -> bool {
    answer.status == 404 || (answer.status == 400 && answer.text().contains("is stopped"))
}

impl Drop for GameServer {
    /// Stops the server. One Roblox doesn't stop now ends by itself after 3
    /// idle minutes.
    fn drop(&mut self) {
        let _ = request(
            "DELETE",
            &self.path,
            &Body::None,
            SCOPE,
            patience(20).min(Duration::from_secs(20)),
        );
    }
}

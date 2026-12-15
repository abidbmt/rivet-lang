//! `rivet debug` as an editor sees it: the real binary, spoken to with the
//! Debug Adapter Protocol over stdin and stdout, on a copy of the editor
//! tests' game (`tests/editor/game`). Breakpoints go on Rivet lines, a stop
//! shows the Rivet frames and what each name holds, and a step goes to the
//! next Rivet line.

use std::io::{BufRead, BufReader, Read, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, ChildStdin, ChildStdout, Command, Stdio};

use rivet::json::{self, Json};

struct Editor {
    child: Child,
    input: ChildStdin,
    output: BufReader<ChildStdout>,
    seq: u32,
    /// Events that came while a response was waited for.
    events: Vec<Json>,
    dir: PathBuf,
}

impl Editor {
    fn on(tag: &str) -> Editor {
        let src = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/editor/game");
        let dir = std::env::temp_dir().join(format!("rivet-debug-{tag}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        for e in std::fs::read_dir(&src).unwrap() {
            let p = e.unwrap().path();
            if p.extension().is_some_and(|x| x == "rivet") {
                std::fs::copy(&p, dir.join(p.file_name().unwrap())).unwrap();
            }
        }
        let mut child = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("debug")
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        let input = child.stdin.take().unwrap();
        let output = BufReader::new(child.stdout.take().unwrap());
        Editor {
            child,
            input,
            output,
            seq: 0,
            events: Vec::new(),
            dir,
        }
    }

    fn read(&mut self) -> Json {
        let mut length = 0;
        loop {
            let mut line = String::new();
            assert!(
                self.output.read_line(&mut line).unwrap() > 0,
                "rivet debug ended"
            );
            let line = line.trim_end();
            if line.is_empty() {
                break;
            }
            if let Some(n) = line.strip_prefix("Content-Length:") {
                length = n.trim().parse().unwrap();
            }
        }
        let mut body = vec![0; length];
        self.output.read_exact(&mut body).unwrap();
        json::parse(&String::from_utf8(body).unwrap()).unwrap()
    }

    /// Sends a request and gives its response's body, once it succeeded.
    fn ask(&mut self, command: &str, args: &str) -> Json {
        self.seq += 1;
        let body = format!(
            r#"{{"seq":{},"type":"request","command":"{command}","arguments":{args}}}"#,
            self.seq
        );
        write!(self.input, "Content-Length: {}\r\n\r\n{body}", body.len()).unwrap();
        self.input.flush().unwrap();
        loop {
            let m = self.read();
            if m.get_str("type") == Some("response") {
                assert_eq!(m.get_str("command"), Some(command));
                assert_eq!(
                    m.get("success"),
                    Some(&Json::Bool(true)),
                    "{command} failed: {}",
                    m.write()
                );
                return m.get("body").cloned().unwrap_or(Json::Null);
            }
            self.events.push(m);
        }
    }

    /// The next event of one of these kinds, and what was printed before.
    fn wait(&mut self, kinds: &[&str]) -> (Json, String) {
        let mut printed = String::new();
        loop {
            let m = if self.events.is_empty() {
                self.read()
            } else {
                self.events.remove(0)
            };
            let kind = m.get_str("event").unwrap_or("");
            if kind == "output" {
                printed.push_str(m.at("body").get_str("output").unwrap_or(""));
            }
            if kinds.contains(&kind) {
                return (m, printed);
            }
        }
    }

    fn path(&self, file: &str) -> String {
        self.dir.join(file).to_string_lossy().replace('\\', "\\\\")
    }

    /// The frames where it stopped, as `function file:line`.
    fn frames(&mut self) -> Vec<String> {
        let st = self.ask("stackTrace", r#"{"threadId":1}"#);
        st.at("stackFrames")
            .arr()
            .iter()
            .map(|f| {
                format!(
                    "{} {}:{}",
                    f.get_str("name").unwrap(),
                    f.at("source").get_str("name").unwrap(),
                    f.at("line").num().unwrap()
                )
            })
            .collect()
    }

    /// The names of a frame, as `name = value: type`.
    fn names(&mut self, frame: u32) -> Vec<String> {
        let scopes = self.ask("scopes", &format!(r#"{{"frameId":{frame}}}"#));
        let r = scopes.at("scopes").arr()[0]
            .at("variablesReference")
            .num()
            .unwrap();
        if r == 0.0 {
            return Vec::new();
        }
        let vars = self.ask("variables", &format!(r#"{{"variablesReference":{r}}}"#));
        vars.at("variables")
            .arr()
            .iter()
            .map(|v| {
                format!(
                    "{} = {}: {}",
                    v.get_str("name").unwrap(),
                    v.get_str("value").unwrap(),
                    v.get_str("type").unwrap()
                )
            })
            .collect()
    }
}

impl Drop for Editor {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = std::fs::remove_dir_all(&self.dir);
    }
}

#[test]
fn a_test_stops_at_a_rivet_line_and_shows_its_names() {
    let mut e = Editor::on("stops");
    e.ask("initialize", r#"{"adapterID":"rivet"}"#);
    let dir = e.path("");
    e.ask("launch", &format!(r#"{{"program":"{dir}"}}"#));
    e.wait(&["initialized"]);
    // Line 46 is blank: the breakpoint goes to the next line that runs.
    let placed = e.ask(
        "setBreakpoints",
        &format!(
            r#"{{"source":{{"path":"{}"}},"breakpoints":[{{"line":46}},{{"line":35}},{{"line":2}}]}}"#,
            e.path("rules.rivet")
        ),
    );
    let placed: Vec<String> = placed
        .at("breakpoints")
        .arr()
        .iter()
        .map(|b| format!("{} {}", b.at("verified").write(), b.at("line").write()))
        .collect();
    assert_eq!(placed, ["true 47", "true 35", "false 2"]);
    e.ask("configurationDone", "{}");

    // `orb_damage(1, 10)` returns before line 47; `orb_damage(1, 160)` doesn't.
    let (stopped, _) = e.wait(&["stopped"]);
    assert_eq!(stopped.at("body").get_str("reason"), Some("breakpoint"));
    assert_eq!(
        e.frames(),
        [
            "orb_damage rules.rivet:47",
            "test(\"an orb hits for less past its full reach\") rules.rivet:72"
        ]
    );
    assert_eq!(
        e.names(1),
        ["level = 1: int", "flown = 160: number", "full = 13: int"]
    );

    // A step goes to the next line, where `past` holds its value.
    e.ask("next", r#"{"threadId":1}"#);
    e.wait(&["stopped"]);
    assert_eq!(e.frames()[0], "orb_damage rules.rivet:48");
    assert!(e.names(1).contains(&"past = 1: number".to_string()));

    // A match arm's names, and an enum with values in the frame outside.
    e.ask("continue", r#"{"threadId":1}"#);
    e.wait(&["stopped"]);
    assert_eq!(e.frames()[0], "goal_says rules.rivet:35");
    assert_eq!(
        e.names(1),
        [
            "goal = .Hitting(target: \"the wall\", next_swing: 2): Goal",
            "target = \"the wall\": string",
            "next_swing = 2: number"
        ]
    );

    // The rest runs to the end, and the report is `rivet test`'s.
    e.ask("continue", r#"{"threadId":1}"#);
    let (_, printed) = e.wait(&["terminated"]);
    assert!(printed.contains("2 tests: 2 passed, 0 failed"), "{printed}");
}

#[test]
fn a_step_out_goes_back_to_the_test() {
    let mut e = Editor::on("out");
    e.ask("initialize", r#"{"adapterID":"rivet"}"#);
    let dir = e.path("");
    e.ask(
        "launch",
        &format!(r#"{{"program":"{dir}","test":"an orb hits for less past its full reach"}}"#),
    );
    e.wait(&["initialized"]);
    e.ask(
        "setBreakpoints",
        &format!(
            r#"{{"source":{{"path":"{}"}},"breakpoints":[{{"line":41}}]}}"#,
            e.path("rules.rivet")
        ),
    );
    e.ask("configurationDone", "{}");
    e.wait(&["stopped"]);
    assert_eq!(e.frames()[0], "orb_damage rules.rivet:41");
    assert_eq!(e.names(1), ["level = 1: int", "flown = 10: number"]);
    e.ask("stepOut", r#"{"threadId":1}"#);
    e.wait(&["stopped"]);
    assert_eq!(
        e.frames(),
        ["test(\"an orb hits for less past its full reach\") rules.rivet:72"]
    );
    e.ask("disconnect", "{}");
}

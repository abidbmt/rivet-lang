//! `rivet lsp` as an editor sees it: the real binary, spoken to over stdin
//! and stdout, on a copy of a small game of five files kept for these tests
//! (`tests/editor/game`). Each test is one thing the editor shows: errors and
//! warnings as you type, colours, going to where a name is made, renaming,
//! completing, hovering and formatting.

use std::collections::{HashMap, HashSet};
use std::io::{BufRead, BufReader, Read, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, ChildStdin, ChildStdout, Command, Stdio};
use std::sync::Mutex;

use rivet::json::{self, Json};

struct Editor {
    child: Child,
    input: ChildStdin,
    output: BufReader<ChildStdout>,
    next: u32,
    /// Notifications the server sent while a request waited.
    notes: Vec<Json>,
    dir: PathBuf,
    legend: Vec<String>,
}

impl Editor {
    /// A copy of a game in a folder of its own, and the server started on
    /// it. `game` is a folder, from the compiler's.
    fn on(game: &str, tag: &str) -> Editor {
        let src = Path::new(env!("CARGO_MANIFEST_DIR")).join(game);
        let dir = std::env::temp_dir().join(format!("rivet-lsp-{tag}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        for e in std::fs::read_dir(&src).unwrap() {
            let p = e.unwrap().path();
            if p.extension().is_some_and(|x| x == "rivet") {
                std::fs::copy(&p, dir.join(p.file_name().unwrap())).unwrap();
            }
        }
        Editor::start(dir)
    }

    /// The server started on a game already in its folder.
    fn start(dir: PathBuf) -> Editor {
        let mut child = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("lsp")
            // Rivet's framework is written out for a jump: into a folder of
            // the tests' own, not the user's cache.
            .env("RIVET_CACHE", std::env::temp_dir().join("rivet-lsp-cache"))
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        let input = child.stdin.take().unwrap();
        let output = BufReader::new(child.stdout.take().unwrap());
        let mut e = Editor {
            child,
            input,
            output,
            next: 0,
            notes: Vec::new(),
            dir,
            legend: Vec::new(),
        };
        let init = e.request("initialize", r#"{"processId":null,"capabilities":{}}"#);
        e.legend = init
            .at("capabilities.semanticTokensProvider.legend.tokenTypes")
            .arr()
            .iter()
            .map(|t| t.str().unwrap().to_string())
            .collect();
        e.notify("initialized", "{}");
        e
    }

    fn uri(&self, file: &str) -> String {
        rivet::editor::server::path_to_uri(&self.dir.join(file))
    }

    fn text(&self, file: &str) -> String {
        std::fs::read_to_string(self.dir.join(file)).unwrap()
    }

    fn write(&mut self, body: &str) {
        write!(self.input, "Content-Length: {}\r\n\r\n{body}", body.len()).unwrap();
        self.input.flush().unwrap();
    }

    fn read(&mut self) -> Json {
        let mut length = 0;
        loop {
            let mut line = String::new();
            assert!(
                self.output.read_line(&mut line).unwrap() > 0,
                "the server closed"
            );
            let line = line.trim_end();
            if line.is_empty() {
                break;
            }
            if let Some(v) = line.strip_prefix("Content-Length:") {
                length = v.trim().parse().unwrap();
            }
        }
        let mut body = vec![0; length];
        self.output.read_exact(&mut body).unwrap();
        json::parse(std::str::from_utf8(&body).unwrap()).unwrap()
    }

    fn notify(&mut self, method: &str, params: &str) {
        self.write(&format!(
            r#"{{"jsonrpc":"2.0","method":"{method}","params":{params}}}"#
        ));
    }

    /// The result, or the error's message as `Err`.
    fn ask(&mut self, method: &str, params: &str) -> Result<Json, String> {
        self.next += 1;
        let id = self.next;
        self.write(&format!(
            r#"{{"jsonrpc":"2.0","id":{id},"method":"{method}","params":{params}}}"#
        ));
        loop {
            let m = self.read();
            if m.at("id").num() == Some(id as f64) {
                return match m.at("error").at("message").str() {
                    Some(e) => Err(e.to_string()),
                    None => Ok(m.at("result").clone()),
                };
            }
            self.notes.push(m);
        }
    }

    fn request(&mut self, method: &str, params: &str) -> Json {
        self.ask(method, params).unwrap()
    }

    fn open(&mut self, file: &str) {
        let text = self.text(file);
        let uri = self.uri(file);
        self.notify(
            "textDocument/didOpen",
            &format!(
                r#"{{"textDocument":{{"uri":"{uri}","languageId":"rivet","version":1,"text":{}}}}}"#,
                Json::from(text)
            ),
        );
    }

    /// The editor's text changes, unsaved.
    fn change(&mut self, file: &str, text: &str) {
        let uri = self.uri(file);
        self.notify(
            "textDocument/didChange",
            &format!(
                r#"{{"textDocument":{{"uri":"{uri}","version":2}},"contentChanges":[{{"text":{}}}]}}"#,
                Json::from(text)
            ),
        );
    }

    /// What the server last sent for a file, once it has answered a request
    /// sent after the change.
    fn diagnostics(&mut self, file: &str) -> Vec<Json> {
        self.request("textDocument/hover", &self.at(file, 0, 0));
        let uri = self.uri(file);
        let last = self
            .notes
            .iter()
            .rev()
            .find(|n| {
                n.at("method").str() == Some("textDocument/publishDiagnostics")
                    && n.at("params.uri").str() == Some(&uri)
            })
            .unwrap_or_else(|| panic!("no diagnostics sent for {file}"));
        last.at("params.diagnostics").arr().to_vec()
    }

    /// The errors and warnings the server last sent for a file:
    /// `(line, column, end column, message)`.
    fn errors(&mut self, file: &str) -> Vec<(u32, u32, u32, String)> {
        self.diagnostics(file)
            .iter()
            .map(|d| {
                let n = |p: &str| d.at(p).num().unwrap() as u32;
                (
                    n("range.start.line"),
                    n("range.start.character"),
                    n("range.end.character"),
                    d.at("message").str().unwrap().to_string(),
                )
            })
            .collect()
    }

    fn at(&self, file: &str, line: u32, col: u32) -> String {
        format!(
            r#"{{"textDocument":{{"uri":"{}"}},"position":{{"line":{line},"character":{col}}}}}"#,
            self.uri(file)
        )
    }

    /// Where a piece of text first is in a file, as a position on it.
    fn find(&self, file: &str, what: &str, nth: usize) -> (u32, u32) {
        let text = self.text(file);
        let mut from = 0;
        let mut at = 0;
        for _ in 0..=nth {
            at = from
                + text[from..]
                    .find(what)
                    .unwrap_or_else(|| panic!("no `{what}` in {file}"));
            from = at + 1;
        }
        let line = text[..at].matches('\n').count() as u32;
        let col = (at - text[..at].rfind('\n').map_or(0, |i| i + 1)) as u32;
        (line, col)
    }

    /// Each coloured piece of a file: its text and colour.
    fn colours(&mut self, file: &str, text: &str) -> Vec<(String, String)> {
        let uri = self.uri(file);
        let r = self.request(
            "textDocument/semanticTokens/full",
            &format!(r#"{{"textDocument":{{"uri":"{uri}"}}}}"#),
        );
        let data: Vec<u32> = r
            .at("data")
            .arr()
            .iter()
            .map(|n| n.num().unwrap() as u32)
            .collect();
        let lines: Vec<Vec<u16>> = text
            .split('\n')
            .map(|l| l.encode_utf16().collect())
            .collect();
        let (mut line, mut col) = (0, 0);
        let mut out = Vec::new();
        for t in data.chunks(5) {
            line += t[0];
            col = if t[0] == 0 { col + t[1] } else { t[1] };
            let piece =
                String::from_utf16(&lines[line as usize][col as usize..(col + t[2]) as usize])
                    .unwrap();
            out.push((piece, self.legend[t[3] as usize].clone()));
        }
        out
    }

    fn close(mut self) {
        self.request("shutdown", "null");
        self.notify("exit", "null");
        assert!(self.child.wait().unwrap().success());
        let _ = std::fs::remove_dir_all(&self.dir);
    }
}

#[test]
fn a_mistake_shows_as_it_is_typed_and_goes_when_fixed() {
    let mut e = Editor::on("tests/editor/game", "errors");
    e.open("round.rivet");
    for f in ["main.rivet", "round.rivet", "rules.rivet", "fighter.rivet"] {
        assert_eq!(e.errors(f), vec![], "{f}");
    }
    // A typo, unsaved: `left` spelled `lft`.
    let good = e.text("round.rivet");
    let bad = good.replacen("left -= dt", "lft -= dt", 1);
    e.change("round.rivet", &bad);
    let (line, col) = e.find("round.rivet", "left -= dt", 0);
    assert_eq!(
        e.errors("round.rivet"),
        vec![(
            line,
            col,
            col + 3,
            "no name `lft` here\nhelp: did you mean `left`?".to_string()
        )]
    );
    // Nothing was saved.
    assert_eq!(e.text("round.rivet"), good);
    e.change("round.rivet", &good);
    assert_eq!(e.errors("round.rivet"), vec![]);

    // A change in one file shows where it breaks another: rules.rivet's
    // `side_name` renamed by hand, unsaved, breaks round.rivet's `use`.
    e.open("rules.rivet");
    let rules = e
        .text("rules.rivet")
        .replace("pub fn side_name(", "pub fn side_label(");
    e.change("rules.rivet", &rules);
    let errs = e.errors("round.rivet");
    assert_eq!(errs.len(), 2, "{errs:?}");
    assert!(
        errs[0].3.starts_with("rules.rivet has no `side_name`"),
        "{errs:?}"
    );
    assert_eq!(errs[1].3, "no name `side_name` here");
    assert_eq!(e.errors("rules.rivet"), vec![]);

    // A line that doesn't read yet is told, and hides no other error.
    let half = good.replacen("finish()\n", "finish(\n", 1);
    e.change("round.rivet", &half);
    let errs = e.errors("round.rivet");
    assert_eq!(errs.len(), 3, "{errs:?}");
    assert_eq!(errs[2].3, "this `(` is never closed");
    e.close();
}

#[test]
fn a_warning_shows_faded_beside_its_lint_and_goes_when_fixed() {
    let mut e = Editor::on("tests/editor/game", "warnings");
    e.open("rules.rivet");
    assert_eq!(e.errors("rules.rivet"), vec![]);
    // A name worked out and never read, unsaved.
    let good = e.text("rules.rivet");
    let bad = good.replacen(
        "    let full = 10 + level * 3\n",
        "    let full = 10 + level * 3\n    let spare = full * 2\n",
        1,
    );
    e.change("rules.rivet", &bad);
    let d = e.diagnostics("rules.rivet");
    assert_eq!(d.len(), 1, "{d:?}");
    let text = &bad;
    let at = text.find("spare").unwrap();
    let line = text[..at].matches('\n').count() as f64;
    assert_eq!(d[0].at("range.start.line").num(), Some(line));
    assert_eq!(d[0].at("range.start.character").num(), Some(8.0));
    assert_eq!(d[0].at("range.end.character").num(), Some(13.0));
    assert_eq!(d[0].at("severity").num(), Some(2.0), "a warning");
    assert_eq!(d[0].at("code").str(), Some("unused"));
    assert_eq!(d[0].at("tags").arr(), &[Json::from(1u32)], "shown faded");
    assert_eq!(
        d[0].at("message").str(),
        Some("`spare` is never read\nhelp: remove it")
    );
    // A warning that isn't about unused code is not faded.
    let swapped = good.replacen(
        "    let full = 10 + level * 3\n",
        "    var full = 10 + level * 3\n",
        1,
    );
    e.change("rules.rivet", &swapped);
    let d = e.diagnostics("rules.rivet");
    assert_eq!(d.len(), 1, "{d:?}");
    assert_eq!(d[0].at("code").str(), Some("never_set"));
    assert_eq!(d[0].at("tags"), &Json::Null);
    // An error hides the warnings until it is fixed.
    let both = bad.replacen("full * (1 - past", "ful * (1 - past", 1);
    e.change("rules.rivet", &both);
    let d = e.diagnostics("rules.rivet");
    assert_eq!(d.len(), 1, "{d:?}");
    assert_eq!(d[0].at("severity").num(), Some(1.0));
    e.change("rules.rivet", &good);
    assert_eq!(e.errors("rules.rivet"), vec![]);
    e.close();
}

#[test]
fn colours_come_from_the_checker() {
    let mut e = Editor::on("tests/editor/game", "colours");
    e.open("rules.rivet");
    let text = e.text("rules.rivet");
    let c = e.colours("rules.rivet", &text);
    let has = |piece: &str, kind: &str| {
        assert!(
            c.iter().any(|(p, k)| p == piece && k == kind),
            "`{piece}` is not coloured {kind}: {:?}",
            c.iter().filter(|(p, _)| p == piece).collect::<Vec<_>>()
        )
    };
    has("pub", "keyword");
    has("enum", "keyword");
    has("Side", "enum");
    has("Red", "enumMember");
    has("ORB_REACH", "variable");
    has("orb_damage", "function");
    has("level", "parameter");
    has("math", "namespace");
    has("floor", "function");
    has("Vector3", "class");
    has("int", "type");
    has("160", "number");
    has("\"Red\"", "string");
    has("-- Seconds between shots.", "comment");
    has("<=", "operator");
    has("next_swing", "property");
    has("Hitting", "enumMember");

    // While a line doesn't read, names keep the colours they had.
    let broken = text.replacen("    var p = 30\n", "    var = 30\n", 1);
    e.change("rules.rivet", &broken);
    assert_eq!(e.errors("rules.rivet").len(), 1);
    let c = e.colours("rules.rivet", &broken);
    assert!(
        c.iter().any(|(p, k)| p == "orb_damage" && k == "function"),
        "{c:?}"
    );
    assert!(c.iter().any(|(p, k)| p == "Side" && k == "enum"), "{c:?}");
    e.close();
}

#[test]
fn a_game_of_several_places_is_checked_with_its_shared_files() {
    let dir = std::env::temp_dir().join(format!("rivet-lsp-places-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let made = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["new", dir.to_str().unwrap(), "lobby"])
        .output()
        .unwrap();
    assert!(made.status.success());
    let mut e = Editor::start(dir);
    e.open("match/main.rivet");
    e.open("places.rivet");
    assert_eq!(e.errors("match/main.rivet"), vec![]);
    assert_eq!(e.errors("places.rivet"), vec![]);

    // A slip in a shared file shows in that file, where it is.
    let good = e.text("places.rivet");
    e.change("places.rivet", &good.replacen("id_of(to)", "id_off(to)", 1));
    let errs = e.errors("places.rivet");
    assert_eq!(errs.len(), 1, "{errs:?}");
    assert!(errs[0].3.starts_with("no name `id_off` here"), "{errs:?}");
    e.change("places.rivet", &good);
    assert_eq!(e.errors("places.rivet"), vec![]);

    // A place's `Record` is the shared file's.
    let (line, col) = e.find("match/main.rivet", "Record.of", 0);
    let d = e.request(
        "textDocument/definition",
        &e.at("match/main.rivet", line, col + 1),
    );
    assert_eq!(d.at("uri").str(), Some(e.uri("record.rivet").as_str()));
    e.close();
}

#[test]
fn go_to_definition_and_references_cross_files() {
    let mut e = Editor::on("tests/editor/game", "definition");
    e.open("round.rivet");
    // `side_name`, used in round.rivet, is made in rules.rivet.
    let (line, col) = e.find("round.rivet", "side_name(", 0);
    let d = e.request(
        "textDocument/definition",
        &e.at("round.rivet", line, col + 2),
    );
    assert_eq!(d.at("uri").str(), Some(e.uri("rules.rivet").as_str()));
    let (l, c) = e.find("rules.rivet", "side_name(", 0);
    assert_eq!(d.at("range.start.line").num(), Some(l as f64));
    assert_eq!(d.at("range.start.character").num(), Some(c as f64));

    // A field: `view.stage`'s `stage` is the struct's field.
    let (line, col) = e.find("round.rivet", "a.stage", 0);
    let d = e.request(
        "textDocument/definition",
        &e.at("round.rivet", line, col + 3),
    );
    let (l, c) = e.find("round.rivet", "stage: string", 0);
    assert_eq!(d.at("range.start.line").num(), Some(l as f64));
    assert_eq!(d.at("range.start.character").num(), Some(c as f64));

    // Every use of ORB_REACH, in every file, with where it is made.
    e.open("rules.rivet");
    let (line, col) = e.find("rules.rivet", "ORB_REACH", 0);
    let refs = e.request("textDocument/references", &format!(
        r#"{{"textDocument":{{"uri":"{}"}},"position":{{"line":{line},"character":{col}}},"context":{{"includeDeclaration":true}}}}"#,
        e.uri("rules.rivet")
    ));
    let files: Vec<String> = refs
        .arr()
        .iter()
        .map(|r| {
            r.at("uri")
                .str()
                .unwrap()
                .rsplit('/')
                .next()
                .unwrap()
                .to_string()
        })
        .collect();
    let all: usize = [
        "rules.rivet",
        "round.rivet",
        "fighter.rivet",
        "rocks.rivet",
        "main.rivet",
    ]
    .iter()
    .map(|f| e.text(f).matches("ORB_REACH").count())
    .sum();
    assert_eq!(files.len(), all, "{files:?}");
    assert!(files.iter().any(|f| f != "rules.rivet"), "{files:?}");

    // A Roblox name has nowhere to go.
    let (line, col) = e.find("round.rivet", "Players.playing", 0);
    assert!(
        e.request(
            "textDocument/definition",
            &e.at("round.rivet", line, col + 1)
        )
        .is_null()
    );
    e.close();
}

/// A jump into Rivet's framework opens its file, which reads as any other
/// and which nobody writes in.
#[test]
fn go_to_definition_into_the_framework() {
    let dir = std::env::temp_dir().join(format!("rivet-lsp-framework-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let main = "use rivet.melee.{Paces}\n\nlet slow = Paces(walk: 3, run: 4)\nprint(slow.back)\n";
    std::fs::write(dir.join("main.rivet"), main).unwrap();
    let mut e = Editor::start(dir);
    e.open("main.rivet");
    let to = |e: &mut Editor, uri: &str, line: usize, character: usize| {
        let at = format!(
            r#"{{"textDocument":{{"uri":"{uri}"}},"position":{{"line":{line},"character":{character}}}}}"#
        );
        e.request("textDocument/definition", &at)
    };
    let main = e.uri("main.rivet");
    let place = |d: &Json| {
        let uri = d.at("uri").str().unwrap().to_string();
        let path = rivet::editor::server::uri_to_path(&uri).unwrap();
        assert!(std::fs::metadata(&path).unwrap().permissions().readonly());
        let text = std::fs::read_to_string(&path).unwrap();
        let line = d.at("range.start.line").num().unwrap() as usize;
        (uri, text.lines().nth(line).unwrap().to_string(), text)
    };
    // A struct, a field of it, and the file by its name after `use`.
    let (uri, line, text) = place(&to(&mut e, &main, 2, 13));
    assert!(uri.ends_with("/rivet/melee.rivet"), "{uri}");
    assert_eq!(line, "pub struct Paces {");
    let (_, line, _) = place(&to(&mut e, &main, 3, 12));
    assert_eq!(line, "    back: number = 0.8");
    let first = to(&mut e, &main, 0, 12);
    assert_eq!(first.at("uri").str(), Some(uri.as_str()));
    assert_eq!(first.at("range.start.line").num(), Some(0.0));

    // From there on into another of its files, without an error to see.
    e.notify(
        "textDocument/didOpen",
        &format!(
            r#"{{"textDocument":{{"uri":"{uri}","languageId":"rivet","version":1,"text":{}}}}}"#,
            Json::from(text.as_str())
        ),
    );
    let at = text
        .lines()
        .position(|l| l.starts_with("use rivet.moves.{Blade"))
        .unwrap();
    let (next, line, _) = place(&to(&mut e, &uri, at, 18));
    assert!(next.ends_with("/rivet/moves.rivet"), "{next}");
    assert_eq!(line, "pub struct Blade {");
    for n in e
        .notes
        .iter()
        .filter(|n| n.at("params.uri").str() == Some(uri.as_str()))
    {
        assert!(n.at("params.diagnostics").arr().is_empty(), "{n}");
    }
    let refused = format!(
        r#"{{"textDocument":{{"uri":"{main}"}},"position":{{"line":2,"character":13}},"newName":"Speeds"}}"#
    );
    let said = e.ask("textDocument/rename", &refused).unwrap_err();
    assert!(said.contains("is of Rivet's framework"), "{said}");
    e.close();
}

/// The edits a rename gives, applied: each file's new text.
fn applied(e: &Editor, edit: &Json) -> Vec<(String, String)> {
    let mut out = Vec::new();
    let Json::Obj(changes) = edit.at("changes") else {
        panic!("no changes: {edit}")
    };
    for (uri, edits) in changes {
        let file = uri.rsplit('/').next().unwrap().to_string();
        let mut text = e.text(&file);
        let offset = |text: &str, p: &Json| {
            let line = p.at("line").num().unwrap() as usize;
            let col = p.at("character").num().unwrap() as usize;
            text.split_inclusive('\n')
                .take(line)
                .map(str::len)
                .sum::<usize>()
                + col
        };
        let mut list: Vec<&Json> = edits.arr().iter().collect();
        list.sort_by_key(|x| std::cmp::Reverse(offset(&text, x.at("range.start"))));
        for x in list {
            let (a, b) = (
                offset(&text, x.at("range.start")),
                offset(&text, x.at("range.end")),
            );
            text.replace_range(a..b, x.at("newText").str().unwrap());
        }
        out.push((file, text));
    }
    out.sort();
    out
}

fn rename(e: &mut Editor, file: &str, what: &str, nth: usize, to: &str) -> Result<Json, String> {
    let (line, col) = e.find(file, what, nth);
    e.ask(
        "textDocument/rename",
        &format!(
            r#"{{"textDocument":{{"uri":"{}"}},"position":{{"line":{line},"character":{col}}},"newName":"{to}"}}"#,
            e.uri(file)
        ),
    )
}

#[test]
fn rename_changes_every_use_and_keeps_saves() {
    let mut e = Editor::on("tests/editor/game", "rename");
    e.open("rules.rivet");
    // A `pub let` used in other files.
    let (line, col) = e.find("rules.rivet", "ORB_REACH", 0);
    let prep = e.request(
        "textDocument/prepareRename",
        &e.at("rules.rivet", line, col + 1),
    );
    assert_eq!(prep.at("placeholder").str(), Some("ORB_REACH"));
    let edit = rename(&mut e, "rules.rivet", "ORB_REACH", 0, "ORB_RANGE").unwrap();
    let files = applied(&e, &edit);
    assert!(files.len() >= 2, "{files:?}");
    for (f, text) in &files {
        assert!(!text.contains("ORB_REACH"), "{f}");
        assert!(text.contains("ORB_RANGE"), "{f}");
    }
    // The renamed game still checks, as one program.
    for (f, text) in &files {
        std::fs::write(e.dir.join(f), text).unwrap();
    }
    let file = rivet::project::load(&e.dir).unwrap();
    rivet::compile(&file, rivet::optimize::Level::O1).unwrap();

    // A saved field: every use changes, and the field loads old saves from
    // its old name.
    e.open("fighter.rivet");
    let edit = rename(&mut e, "fighter.rivet", "coins: int", 0, "gold").unwrap();
    let files = applied(&e, &edit);
    let fighter = &files.iter().find(|(f, _)| f == "fighter.rivet").unwrap().1;
    assert!(
        fighter.contains("    @was(coins)\n    gold: int = 0\n"),
        "{fighter}"
    );
    assert!(fighter.contains("fighter.gold += KILL_COINS"), "{fighter}");
    let round = &files.iter().find(|(f, _)| f == "round.rivet").unwrap().1;
    assert!(round.contains("    fighter.gold\n"), "{round}");

    // A saved struct: every use changes, and it keeps its saves in its old
    // data store; renamed back, it needs no `@was`.
    let edit = rename(&mut e, "fighter.rivet", "Fighter {", 0, "Brawler").unwrap();
    let files = applied(&e, &edit);
    let fighter = &files.iter().find(|(f, _)| f == "fighter.rivet").unwrap().1;
    assert!(
        fighter.contains("\n@was(Fighter)\npub saved struct Brawler {\n"),
        "{fighter}"
    );
    let round = &files.iter().find(|(f, _)| f == "round.rivet").unwrap().1;
    assert!(round.contains("use fighter.{Brawler, reward}"), "{round}");
    for (f, text) in &files {
        std::fs::write(e.dir.join(f), text).unwrap();
        e.change(f, text);
    }
    let edit = rename(&mut e, "fighter.rivet", "Brawler {", 0, "Fighter").unwrap();
    let files = applied(&e, &edit);
    let fighter = &files.iter().find(|(f, _)| f == "fighter.rivet").unwrap().1;
    assert!(!fighter.contains("@was(Fighter)"), "{fighter}");
    assert!(fighter.contains("pub saved struct Fighter {"), "{fighter}");
    for (f, text) in &files {
        std::fs::write(e.dir.join(f), text).unwrap();
        e.change(f, text);
    }

    // What renaming would break is refused, with why.
    let err = rename(&mut e, "rules.rivet", "MAX_LEVEL", 0, "while").unwrap_err();
    assert!(err.contains("Rivet's words"), "{err}");
    let err = rename(&mut e, "rules.rivet", "KILL_COINS", 0, "MAX_LEVEL").unwrap_err();
    assert!(
        err.contains("already a name") || err.contains("would not check"),
        "{err}"
    );
    let err = rename(&mut e, "rules.rivet", "flown: number", 0, "level").unwrap_err();
    assert!(
        err.contains("would not check") || err.contains("already a name"),
        "{err}"
    );
    let (line, col) = e.find("rules.rivet", "math.min", 0);
    let err = e
        .ask(
            "textDocument/prepareRename",
            &e.at("rules.rivet", line, col + 6),
        )
        .unwrap_err();
    assert!(err.contains("Roblox's or Luau's"), "{err}");
    e.close();
}

/// A name a file calls another way, `use rivet.moves.{Way as BladeWay}`: a
/// rename of that way stays in the file, and a rename of the name itself
/// leaves the way. Two files' names of one spelling are two.
#[test]
fn rename_keeps_to_whose_name_it_is() {
    let mut e = Editor::on("../tests/names", "whose");
    e.open("yard.rivet");
    let edit = rename(&mut e, "yard.rivet", "BladeWay(left", 0, "Blade").unwrap();
    let files = applied(&e, &edit);
    assert_eq!(files.len(), 1, "{files:?}");
    let (_, yard) = &files[0];
    assert!(yard.contains("way_in, Way as Blade}"), "{yard}");
    assert!(yard.contains("-> Blade {"), "{yard}");
    assert!(!yard.contains("BladeWay"), "{yard}");
    assert!(yard.contains("pub struct Way {"), "{yard}");

    let edit = rename(&mut e, "yard.rivet", "Doing {", 0, "Work").unwrap();
    let files = applied(&e, &edit);
    let main = &files.iter().find(|(f, _)| f == "main.rivet").unwrap().1;
    let yard = &files.iter().find(|(f, _)| f == "yard.rivet").unwrap().1;
    assert!(main.contains("fn show(doing: Work,"), "{main}");
    assert!(yard.contains("Doing as FightDoing}"), "{yard}");
    assert!(yard.contains("let last: FightDoing"), "{yard}");
    let err = rename(&mut e, "yard.rivet", "BladeWay(left", 0, "Way").unwrap_err();
    assert!(
        err.contains("already a name") || err.contains("would not check"),
        "{err}"
    );
    e.close();
}

/// Two `use`s of one name: the fix calls the second another way.
#[test]
fn a_name_two_files_give_is_called_another_way() {
    let mut e = Editor::on("../tests/names", "two-uses");
    e.open("yard.rivet");
    let text = e
        .text("yard.rivet")
        .replacen("Doing as FightDoing", "Doing", 1);
    e.change("yard.rivet", &text);
    let at = position_of(&text, "Doing}");
    let fixes = e.fixes("yard.rivet", at, at);
    let fixed = fix_applied(&text, &e.uri("yard.rivet"), &fixes[0]);
    assert!(
        fixed.contains("use rivet.melee.{Fighting, Doing as MeleeDoing}"),
        "{fixed}"
    );
    e.close();
}

#[test]
fn rename_in_a_tag_struct_keeps_studio_attributes() {
    let mut e = Editor::on("tests/editor/game", "tags");
    e.open("rocks.rivet");
    // The struct keeps its tag, which Instances in Studio carry.
    let edit = rename(&mut e, "rocks.rivet", "Rock:", 0, "Stone").unwrap();
    let files = applied(&e, &edit);
    let q = &files.iter().find(|(f, _)| f == "rocks.rivet").unwrap().1;
    assert!(
        q.contains("\n@was(Rock)\npub tag struct Stone: BasePart {"),
        "{q}"
    );
    let edit = rename(&mut e, "rocks.rivet", "hits: int", 0, "strikes").unwrap();
    let files = applied(&e, &edit);
    let q = &files.iter().find(|(f, _)| f == "rocks.rivet").unwrap().1;
    assert!(q.contains("    @was(hits)\n    strikes: int = 3"), "{q}");
    assert!(q.contains("rock.strikes > 0"), "{q}");
    e.close();
}

fn labels(r: &Json) -> Vec<String> {
    r.at("items")
        .arr()
        .iter()
        .map(|i| i.at("label").str().unwrap().to_string())
        .collect()
}

#[test]
fn completion_knows_what_can_go_here() {
    let mut e = Editor::on("tests/editor/game", "completion");
    e.open("round.rivet");
    let text = e.text("round.rivet");
    // After `.` on a struct: its fields, typed or not.
    let typed = text.replacen(
        "    a.stage == b.stage",
        "    a.\n    a.stage == b.stage",
        1,
    );
    e.change("round.rivet", &typed);
    let (line, _) = e.find("round.rivet", "    a.stage == b.stage", 0);
    let got = labels(&e.request("textDocument/completion", &e.at("round.rivet", line, 6)));
    for f in ["stage", "seconds", "red", "blue", "winner"] {
        assert!(got.contains(&f.to_string()), "{f} in {got:?}");
    }
    assert!(!got.contains(&"print".to_string()), "{got:?}");

    // Part of a name after a library: `math.fl` gives `floor`.
    let typed = text.replacen("seconds = math.floor(", "seconds = math.fl(", 1);
    e.change("round.rivet", &typed);
    let (line, col) = e.find("round.rivet", "math.floor(", 0);
    let got = labels(&e.request(
        "textDocument/completion",
        &e.at("round.rivet", line, col + 7),
    ));
    assert!(got.contains(&"floor".to_string()), "{got:?}");

    // A Roblox Instance: its properties, methods and events.
    e.change("round.rivet", &text);
    let (line, col) = e.find("round.rivet", "Players.playing", 0);
    let got = labels(&e.request(
        "textDocument/completion",
        &e.at("round.rivet", line, col + 8),
    ));
    for f in [
        "GetPlayers",
        "PlayerAdded",
        "LocalPlayer",
        "playing",
        "entered",
    ] {
        assert!(got.contains(&f.to_string()), "{f} in {got:?}");
    }

    // A name: what is in scope there, locals and the file's own first.
    let typed = text.replacen("        left -= dt\n", "        left -= dt\n        \n", 1);
    e.change("round.rivet", &typed);
    let (line, _) = e.find("round.rivet", "        left -= dt\n", 0);
    let got = labels(&e.request("textDocument/completion", &e.at("round.rivet", line + 1, 8)));
    for n in [
        "dt",
        "left",
        "fight",
        "finish",
        "seconds",
        "RoundView",
        "print",
        "math",
        "workspace",
        "while",
    ] {
        assert!(got.contains(&n.to_string()), "{n} in {got:?}");
    }
    assert!(!got.contains(&"rivet_completing".to_string()));

    // A type.
    let typed = text.replacen("fn same(a: RoundView,", "fn same(a: Ro,", 1);
    e.change("round.rivet", &typed);
    let (line, col) = e.find("round.rivet", "fn same(a: ", 0);
    let got = labels(&e.request(
        "textDocument/completion",
        &e.at("round.rivet", line, col + 13),
    ));
    for n in ["RoundView", "Side", "int", "Part", "Vector3"] {
        assert!(got.contains(&n.to_string()), "{n} in {got:?}");
    }
    assert!(!got.contains(&"finish".to_string()), "{got:?}");

    // While the line doesn't read yet, a `.` still gives the fields, from
    // the last time it did.
    let reads = text.replacen(
        "fn finish() {\n",
        "fn finish() {\n    let v = RoundView()\n    print(v.seconds)\n",
        1,
    );
    e.change("round.rivet", &reads);
    assert_eq!(e.errors("round.rivet"), vec![]);
    let broken = reads.replacen("print(v.seconds)", "print(v.(", 1);
    e.change("round.rivet", &broken);
    assert_eq!(e.errors("round.rivet").len(), 1);
    let line = broken[..broken.find("    let v = RoundView()").unwrap()]
        .matches('\n')
        .count() as u32;
    let got = labels(&e.request(
        "textDocument/completion",
        &e.at("round.rivet", line + 1, 12),
    ));
    for f in ["stage", "seconds", "winner"] {
        assert!(got.contains(&f.to_string()), "{f} in {got:?}");
    }
    e.close();
}

/// The likeliest first, and nothing that can't go there.
#[test]
fn what_fits_comes_first() {
    let mut e = Editor::on("tests/editor/game", "fits");
    e.open("round.rivet");
    let text = e.text("round.rivet");
    let mut ask = |line: &str| {
        let typed = text.replacen(
            "fn finish() {\n",
            &format!("fn finish() {{\n    {line}\n"),
            1,
        );
        e.change("round.rivet", &typed);
        let at = typed.find("fn finish() {").unwrap();
        let n = typed[..at].matches('\n').count() as u32 + 1;
        let r = e.request(
            "textDocument/completion",
            &e.at("round.rivet", n, 4 + line.len() as u32),
        );
        labels(&r)
    };
    // An Instance's properties, those games set most first, and those given
    // already left out.
    let got = ask("let pad = Part(");
    assert!(got[..5].contains(&"Anchored".to_string()), "{got:?}");
    assert!(!got.contains(&"print".to_string()), "{got:?}");
    assert!(!ask("let pad = Part(Anchored: true, ").contains(&"Anchored".to_string()));
    // A struct's fields.
    let got = ask("let v = RoundView(");
    assert!(got.contains(&"seconds".to_string()), "{got:?}");
    assert!(!got.contains(&"print".to_string()), "{got:?}");
    // An enum's cases, without those the `match` has.
    let got = ask("let side: Side = .");
    assert_eq!(got[..2].len(), 2);
    assert!(got.contains(&"Red".to_string()) && !got.contains(&"print".to_string()));
    let got = ask("match Side.cases[1] { ");
    assert!(got[..2].contains(&"Red".to_string()), "{got:?}");
    // After a whole value, only what goes on from it.
    let got = ask("if left > 2 ");
    assert!(
        got.contains(&"and".to_string()) && got.len() < 10,
        "{got:?}"
    );
    // `let` makes a name up, and a comment is no code.
    assert_eq!(ask("let "), Vec::<String>::new());
    assert_eq!(ask("-- the "), Vec::<String>::new());
    assert_eq!(ask("print(\"the "), Vec::<String>::new());

    // A `use`: the game's files, then what one gives.
    let typed = format!("use \n{text}");
    e.change("round.rivet", &typed);
    let got = labels(&e.request("textDocument/completion", &e.at("round.rivet", 0, 4)));
    assert!(got.contains(&"rules".to_string()), "{got:?}");
    assert!(!got.contains(&"print".to_string()), "{got:?}");
    let typed = format!("use rules.{{\n{text}");
    e.change("round.rivet", &typed);
    let got = labels(&e.request("textDocument/completion", &e.at("round.rivet", 0, 11)));
    assert!(got.contains(&"side_name".to_string()), "{got:?}");
    assert!(!got.contains(&"print".to_string()), "{got:?}");
    e.close();
}

/// A name of another file: its `use` is a quick fix, and comes with the name
/// when it is completed.
/// What two people new to Rivet looked for in the list and didn't find.
#[test]
fn what_rivet_gives_every_file_is_listed() {
    let mut e = Editor::on("../examples/hello", "given");
    e.open("main.rivet");
    for (line, wanted) in [
        ("eve", "every"),
        ("let x = Moment.", "now"),
        ("let x: Mom", "Moment"),
        ("Players.", "playing"),
        ("@l", "limit"),
    ] {
        e.change("main.rivet", line);
        let r = e.request(
            "textDocument/completion",
            &e.at("main.rivet", 0, line.len() as u32),
        );
        let names = labels(&r);
        assert!(names.iter().any(|n| n == wanted), "{line}: {names:?}");
    }
    e.close();
}

#[test]
fn a_missing_use_is_added() {
    let mut e = Editor::on("tests/editor/game", "missing-use");
    e.open("round.rivet");
    let text = e.text("round.rivet").replacen("side_name", "Side", 1);
    let text = text.replacen("Side, Side", "Side", 1);
    e.change("round.rivet", &text);
    let at = position_of(&text, "side_name");
    let fixes = e.fixes("round.rivet", at, at);
    assert_eq!(
        fixes[0].at("title").str(),
        Some("Add `use rules.{side_name}`"),
        "{fixes:?}"
    );
    let fixed = fix_applied(&text, &e.uri("round.rivet"), &fixes[0]);
    assert!(
        fixed.lines().next().unwrap().contains("side_name"),
        "{fixed}"
    );
    e.close();
}

/// After an enum's name: its cases, and `cases`, every one, which hover
/// says.
#[test]
fn an_enums_cases_are_offered_and_shown() {
    let mut e = Editor::on("tests/editor/game", "cases");
    e.open("round.rivet");
    let text = e.text("round.rivet");
    let typed = text.replacen(
        "fn finish() {\n",
        "fn finish() {\n    print(Side.cases)\n",
        1,
    );
    e.change("round.rivet", &typed);
    assert_eq!(e.errors("round.rivet"), vec![]);
    let at = typed.find("Side.cases").unwrap();
    let line = typed[..at].matches('\n').count() as u32;
    let col = (at - typed[..at].rfind('\n').unwrap() - 1) as u32;
    let got = labels(&e.request(
        "textDocument/completion",
        &e.at("round.rivet", line, col + 5),
    ));
    for f in ["Red", "Blue", "cases"] {
        assert!(got.contains(&f.to_string()), "{f} in {got:?}");
    }
    let h = e.request("textDocument/hover", &e.at("round.rivet", line, col + 6));
    assert_eq!(
        h.at("contents.value").str(),
        Some("```rivet\nSide.cases: [Side], every case in the order written\n```")
    );
    e.close();
}

#[test]
fn completion_leaves_out_what_only_another_file_may_name() {
    let dir = std::env::temp_dir().join(format!("rivet-lsp-private-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let tank = "pub struct Tank {\n    @private\n    litres: int = 0\n\n    name: string = \"\"\n\n    fn fill(self) {\n        self.\n    }\n}\n";
    std::fs::write(dir.join("tank.rivet"), tank).unwrap();
    let main = "use tank.{Tank}\n\nlet tank = Tank(name: \"red\")\ntank.\n";
    std::fs::write(dir.join("main.rivet"), main).unwrap();
    let mut e = Editor::start(dir);
    e.open("tank.rivet");
    e.open("main.rivet");
    let mut at = |file: &str, line: u32, col: u32| {
        labels(&e.request("textDocument/completion", &e.at(file, line, col)))
    };

    // After the `.`, and among the values it is made with.
    for got in [at("main.rivet", 3, 5), at("main.rivet", 2, 16)] {
        assert!(got.iter().any(|l| l == "name"), "{got:?}");
        assert!(!got.iter().any(|l| l == "litres"), "{got:?}");
    }

    // Its own file has it.
    let got = at("tank.rivet", 7, 13);
    assert!(got.iter().any(|l| l == "litres"), "{got:?}");
    e.close();
}

#[test]
fn hover_shows_what_a_name_is() {
    let mut e = Editor::on("tests/editor/game", "hover");
    e.open("rules.rivet");
    let mut show = |file: &str, what: &str, nth: usize, by: u32| {
        let (line, col) = e.find(file, what, nth);
        let h = e.request("textDocument/hover", &e.at(file, line, col + by));
        h.at("contents.value").str().unwrap_or("").to_string()
    };
    assert_eq!(
        show("rules.rivet", "orb_damage", 0, 1),
        "```rivet\nfn orb_damage(level: int, flown: number) -> int\n```\n\nAn orb's damage: full for the first stretch, then less, down to half at its reach.\n\nRuns on the server."
    );
    assert_eq!(
        show("rules.rivet", "let full", 0, 5),
        "```rivet\nlet full: int\n```"
    );
    assert_eq!(
        show("rules.rivet", "math.min", 0, 6),
        "```rivet\nmath.min(x: number, ...: any) -> number\n```"
    );
    // The comment at the end of its line.
    assert_eq!(
        show("rules.rivet", "FULL_REACH", 0, 1),
        "```rivet\nlet FULL_REACH: int\n```\n\nan orb hits for full damage this far, then less"
    );
    assert!(
        show("rules.rivet", "Side {", 0, 1)
            .starts_with("```rivet\nenum Side {\n    Red\n    Blue\n}")
    );
    e.close();
}

/// A case's hover and its references hold each `_` and `else` that takes it
/// without its name.
#[test]
fn a_case_shows_who_takes_it_without_its_name() {
    let mut e = Editor::on("tests/editor/game", "cases");
    e.open("rules.rivet");
    let text = format!(
        "{}\nfn cold(side: Side) -> bool {{\n    match side {{\n        Red => false\n        _ => true\n    }}\n}}\n\nfn hue(side: Side) -> int {{\n    if side == .Red {{ 0 }} else {{ 240 }}\n}}\n",
        e.text("rules.rivet")
    );
    e.change("rules.rivet", &text);
    let place = |what: &str, by: usize| {
        let at = text.find(what).unwrap() + by;
        let line = text[..at].matches('\n').count() as u32;
        let col = (at - text[..at].rfind('\n').unwrap() - 1) as u32;
        (line, col)
    };
    let (line, col) = place("    Blue\n", 5);
    let h = e.request("textDocument/hover", &e.at("rules.rivet", line, col));
    let said = h.at("contents.value").str().unwrap().to_string();
    let rest = place("        _ => true", 8);
    let other = place("{ 240 }", 0);
    assert!(said.contains("Taken without its name at:\n"), "{said}");
    for (at, words) in [
        (rest, "`_` of `match side`"),
        (other, "`else` of `if side == .Red`"),
    ] {
        let link = format!("[rules.rivet:{}]", at.0 + 1);
        assert!(
            said.lines()
                .any(|l| l.starts_with(&format!("- {link}")) && l.ends_with(words)),
            "{link} {words} in {said}"
        );
    }
    let refs = e.request("textDocument/references", &format!(
        r#"{{"textDocument":{{"uri":"{}"}},"position":{{"line":{line},"character":{col}}},"context":{{"includeDeclaration":true}}}}"#,
        e.uri("rules.rivet")
    ));
    let starts: Vec<(u32, u32)> = refs
        .arr()
        .iter()
        .map(|r| {
            let n = |k: &str| r.at(&format!("range.start.{k}")).num().unwrap() as u32;
            (n("line"), n("character"))
        })
        .collect();
    assert!(
        starts.contains(&rest) && starts.contains(&other),
        "{starts:?}"
    );
    // Renaming the case leaves them as they are, or the edits would clash.
    let edit = rename(&mut e, "rules.rivet", "Blue", 0, "Azure").unwrap();
    let whole: String = applied(&e, &edit).into_iter().map(|(_, t)| t).collect();
    assert!(whole.contains("    Azure\n"), "{whole}");
    e.close();
}

#[test]
fn format_puts_a_file_in_rivets_layout() {
    let mut e = Editor::on("../examples/hello", "format");
    e.open("main.rivet");
    let good = e.text("main.rivet");
    let messy = good.replace("    ", "  ");
    e.change("main.rivet", &messy);
    let uri = e.uri("main.rivet");
    let r = e.request(
        "textDocument/formatting",
        &format!(
            r#"{{"textDocument":{{"uri":"{uri}"}},"options":{{"tabSize":4,"insertSpaces":true}}}}"#
        ),
    );
    if messy == good {
        assert_eq!(r.arr().len(), 0);
    } else {
        assert_eq!(r.arr()[0].at("newText").str(), Some(good.as_str()));
    }
    e.close();
}

/// Every case and game, read as the editor reads it: colours in order and
/// inside their file, every name the checker read has a colour, and every
/// name the program declares is found from each of its uses.
#[test]
fn every_program_reads_in_the_editor() {
    // A test's thread has 2 MB; the language server runs with room for the
    // deep sums of the limits cases (`rivet::deep`).
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("..");
    let mut units = Vec::new();
    for dir in ["tests/cases", "examples"] {
        for e in std::fs::read_dir(root.join(dir)).unwrap() {
            let p = e.unwrap().path();
            if p.is_dir() && p.join("main.rivet").is_file() {
                units.push(rivet::project::load(&p).unwrap());
            } else if p.extension().is_some_and(|x| x == "rivet") {
                let text = std::fs::read_to_string(&p).unwrap();
                units.push(rivet::source::SourceFile::new(
                    p.file_name().unwrap().to_string_lossy(),
                    text,
                ));
            }
        }
    }
    // On every core, the largest first: a game takes far longer than a case.
    units.sort_by_key(|f| f.text.len());
    let units = Mutex::new(units);
    let missing: Vec<String> = std::thread::scope(|s| {
        let cores = std::thread::available_parallelism().map_or(1, |n| n.get());
        let each = || {
            let mut missing = Vec::new();
            loop {
                let file = units.lock().unwrap().pop();
                let Some(file) = file else { return missing };
                missing.extend(rivet::deep(|| names_without_colour(file)));
            }
        };
        let parts: Vec<_> = (0..cores).map(|_| s.spawn(each)).collect();
        parts.into_iter().flat_map(|p| p.join().unwrap()).collect()
    });
    assert!(
        missing.is_empty(),
        "names with no colour:\n{}",
        missing.join("\n")
    );
}

/// Reads one program as an editor does, and gives its names without a colour.
fn names_without_colour(file: rivet::source::SourceFile) -> Vec<String> {
    use rivet::editor::analysis::{Meaning, analyze};
    use rivet::syntax::lexer::{Tok, lex};
    let mut missing = Vec::new();
    let name = file.name.clone();
    let a = analyze(file, None);
    if !a.parsed {
        return missing;
    }
    let none = HashMap::new();
    // Where each name is used, asked for once.
    let mut uses = HashMap::new();
    for part in 0..a.file.parts.len() {
        let text = a.part_text(part);
        let base = a.file.parts[part].start;
        let colours = a.colours(part, &none);
        let mut end = 0;
        for c in &colours {
            assert!(
                c.start >= end && c.end > c.start && c.end as usize <= text.len(),
                "{name}: {c:?}"
            );
            end = c.end;
        }
        for t in lex(text).unwrap() {
            let Tok::Name(n) = &t.tok else { continue };
            let at = base + t.span.start;
            if let Some((_, m)) = a.meaning_at(at) {
                let _ = a.describe(&m);
                if let Meaning::Own(sym) = m {
                    let starts: &HashSet<u32> = uses
                        .entry(sym)
                        .or_insert_with(|| a.references(sym).iter().map(|r| r.start).collect());
                    assert!(
                        starts.contains(&at),
                        "{name}: `{n}` is not among its own references"
                    );
                }
            }
            // The colours come in the text's order.
            let coloured = colours
                .binary_search_by_key(&t.span.start, |c| c.start)
                .is_ok();
            if !coloured && n != "_" && a.diags.is_empty() {
                let line = text[..t.span.start as usize].matches('\n').count() + 1;
                missing.push(format!("{}:{line} `{n}`", a.file.parts[part].name));
            }
        }
    }
    missing
}

/// The extension's TextMate grammar is the one the compiler writes from its
/// own words.
#[test]
fn the_extension_grammar_is_the_compilers() {
    let path = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../editors/vscode/syntaxes/rivet.tmLanguage.json");
    let want = rivet::editor::grammar::textmate();
    if std::env::var("RIVET_ACCEPT").is_ok() {
        std::fs::create_dir_all(path.parent().unwrap()).unwrap();
        std::fs::write(&path, &want).unwrap();
    }
    let have = std::fs::read_to_string(&path).unwrap_or_default();
    assert!(
        have == want,
        "{} is not what the compiler writes: RIVET_ACCEPT=1 cargo test",
        path.display()
    );
    json::parse(&have).unwrap();
}

/// Paths and URIs as VS Code writes them, on Windows too.
#[test]
fn uris_read_as_vs_code_writes_them() {
    use rivet::editor::server::{path_to_uri, uri_to_path};
    assert_eq!(
        uri_to_path("file:///c%3A/Users/Ana%20B/game/main.rivet").unwrap(),
        PathBuf::from("c:/Users/Ana B/game/main.rivet")
    );
    assert_eq!(
        path_to_uri(Path::new("C:\\Users\\Ana B\\game\\main.rivet")),
        "file:///c%3A/Users/Ana%20B/game/main.rivet"
    );
    assert_eq!(
        path_to_uri(Path::new("/home/ana/game/main.rivet")),
        "file:///home/ana/game/main.rivet"
    );
    assert_eq!(uri_to_path("untitled:Untitled-1"), None);
}

impl Editor {
    /// The quick fixes the server offers over a span of a file's text.
    fn fixes(&mut self, file: &str, at: (u32, u32), end: (u32, u32)) -> Vec<Json> {
        let uri = self.uri(file);
        let r = self.request(
            "textDocument/codeAction",
            &format!(
                r#"{{"textDocument":{{"uri":"{uri}"}},"range":{{"start":{{"line":{},"character":{}}},"end":{{"line":{},"character":{}}}}},"context":{{"diagnostics":[]}}}}"#,
                at.0, at.1, end.0, end.1
            ),
        );
        r.arr().to_vec()
    }
}

/// The text with a code action's edits made, as the editor makes them.
fn fix_applied(text: &str, uri: &str, action: &Json) -> String {
    let offset = |p: &Json| {
        let line = p.at("line").num().unwrap() as usize;
        let col = p.at("character").num().unwrap() as usize;
        text.split_inclusive('\n')
            .take(line)
            .map(str::len)
            .sum::<usize>()
            + col
    };
    // A URI's dots aren't a path to `at`.
    let Json::Obj(changes) = action.at("edit.changes") else {
        panic!("no changes in {action:?}");
    };
    let (_, edits) = changes.iter().find(|(k, _)| k == uri).unwrap();
    let mut edits: Vec<(usize, usize, String)> = edits
        .arr()
        .iter()
        .map(|e| {
            (
                offset(e.at("range.start")),
                offset(e.at("range.end")),
                e.at("newText").str().unwrap().to_string(),
            )
        })
        .collect();
    edits.sort_by_key(|e| std::cmp::Reverse(e.0));
    let mut out = text.to_string();
    for (s, e, t) in edits {
        out.replace_range(s..e, &t);
    }
    out
}

fn position_of(text: &str, what: &str) -> (u32, u32) {
    let at = text.find(what).unwrap_or_else(|| panic!("no `{what}`"));
    let line = text[..at].matches('\n').count() as u32;
    let col = (at - text[..at].rfind('\n').map_or(0, |i| i + 1)) as u32;
    (line, col)
}

#[test]
fn an_errors_own_fix_is_a_quick_fix() {
    let mut e = Editor::on("tests/editor/game", "fixes");
    e.open("round.rivet");
    e.open("rules.rivet");
    let uri = e.uri("round.rivet");

    // A typo: the fix writes the name it meant.
    let good = e.text("round.rivet");
    let bad = good.replacen("left -= dt", "lft -= dt", 1);
    e.change("round.rivet", &bad);
    assert_eq!(e.errors("round.rivet").len(), 1);
    let at = position_of(&bad, "lft");
    let fixes = e.fixes("round.rivet", at, (at.0, at.1 + 3));
    assert_eq!(fixes.len(), 1, "{fixes:?}");
    assert_eq!(fixes[0].at("title").str(), Some("Change to `left`"));
    assert_eq!(fixes[0].at("kind").str(), Some("quickfix"));
    assert_eq!(fixes[0].at("isPreferred"), &Json::Bool(true));
    assert_eq!(fix_applied(&bad, &uri, &fixes[0]), good);
    e.change("round.rivet", &good);

    // A `match` that misses a case: the fix adds its arm, and the file
    // checks.
    let ruri = e.uri("rules.rivet");
    let rules = e.text("rules.rivet");
    let missing = rules.replacen(
        "        Red => \"Red\"\n        Blue => \"Blue\"\n",
        "        Red => \"Red\"\n",
        1,
    );
    e.change("rules.rivet", &missing);
    let errs = e.errors("rules.rivet");
    assert_eq!(errs.len(), 1, "{errs:?}");
    assert!(
        errs[0].3.starts_with("this `match` misses `Blue`"),
        "{errs:?}"
    );
    let at = (errs[0].0, errs[0].1);
    let fixes = e.fixes("rules.rivet", at, at);
    assert_eq!(fixes[0].at("title").str(), Some("Add `Blue => ...`"));
    let fixed = fix_applied(&missing, &ruri, &fixes[0]);
    assert!(
        fixed.contains("        Red => \"Red\"\n        Blue => error(\"not written yet\")\n    }"),
        "{fixed}"
    );
    e.change("rules.rivet", &fixed);
    assert_eq!(e.errors("rules.rivet"), vec![]);
    e.change("rules.rivet", &rules);

    // A warning's fix: a name never read goes, with its line.
    let unused = rules.replacen(
        "    let full = 10 + level * 3\n",
        "    let full = 10 + level * 3\n    let spare = full * 2\n",
        1,
    );
    e.change("rules.rivet", &unused);
    let at = position_of(&unused, "spare");
    let fixes = e.fixes("rules.rivet", at, at);
    assert_eq!(fixes.len(), 1, "{fixes:?}");
    assert_eq!(fixes[0].at("title").str(), Some("Remove `spare`"));
    assert_eq!(fixes[0].at("isPreferred"), &Json::Bool(false));
    assert_eq!(fix_applied(&unused, &ruri, &fixes[0]), rules);
    e.close();
}

/// An old form's fix is the quick fix the editor prefers, and may change
/// another file: `: Moves` goes where the asset struct is declared.
#[test]
fn an_old_forms_fix_changes_the_file_that_declares() {
    let mut e = Editor::on("../tests/fix/game", "old-forms");
    e.open("main.rivet");
    e.open("moves.rivet");
    let main = e.text("main.rivet");
    let moves = e.text("moves.rivet");
    let at = position_of(&main, "animate");
    let fixes = e.fixes("main.rivet", at, (at.0, at.1 + 7));
    assert_eq!(fixes.len(), 1, "{fixes:?}");
    assert_eq!(
        fixes[0].at("title").str(),
        Some("Say `asset struct Heavy: Moves`")
    );
    assert_eq!(fixes[0].at("isPreferred"), &Json::Bool(true));
    assert_eq!(
        fix_applied(&moves, &e.uri("moves.rivet"), &fixes[0]),
        moves.replacen("Heavy {", "Heavy: Moves {", 1)
    );

    // One in its own file.
    let at = position_of(&main, "loaded");
    let fixes = e.fixes("main.rivet", at, at);
    assert_eq!(fixes[0].at("title").str(), Some("Write `on Garden.added`"));
    assert_eq!(
        fix_applied(&main, &e.uri("main.rivet"), &fixes[0]),
        main.replacen("Garden.loaded", "Garden.added", 1)
    );
}

#[test]
fn a_call_shows_what_it_takes_as_it_is_written() {
    let mut e = Editor::on("tests/editor/game", "signature");
    e.open("rules.rivet");
    let rules = e.text("rules.rivet");
    let sig = |e: &mut Editor, line: u32, col: u32| {
        e.request(
            "textDocument/signatureHelp",
            &e.at("rules.rivet", line, col),
        )
    };

    // Roblox's own: the second value of `math.min`.
    let (line, col) = position_of(&rules, "math.min(1, ");
    let r = sig(&mut e, line, col + "math.min(1, ".len() as u32);
    let label = r.at("signatures").arr()[0]
        .at("label")
        .str()
        .unwrap()
        .to_string();
    assert!(label.starts_with("math.min("), "{label}");
    assert_eq!(r.at("activeParameter").num(), Some(1.0));

    // The game's own, half typed, so the file doesn't parse: the last
    // check that did knows it.
    let half = rules.replacen(
        "    let full = 10 + level * 3\n",
        "    let full = 10 + level * 3\n    orb_damage(level, \n",
        1,
    );
    e.change("rules.rivet", &half);
    let (line, col) = position_of(&half, "orb_damage(level, ");
    let r = sig(&mut e, line, col + "orb_damage(level, ".len() as u32);
    let s = &r.at("signatures").arr()[0];
    assert_eq!(
        s.at("label").str(),
        Some("orb_damage(level: int, flown: number) -> int")
    );
    assert_eq!(r.at("activeParameter").num(), Some(1.0));
    let p = s.at("parameters").arr()[1].at("label").arr();
    let (from, to) = (p[0].num().unwrap() as usize, p[1].num().unwrap() as usize);
    assert_eq!(&s.at("label").str().unwrap()[from..to], "flown: number");

    // Outside any call, nothing.
    e.change("rules.rivet", &rules);
    assert_eq!(sig(&mut e, 0, 0), Json::Null);
    e.close();
}

#[test]
fn a_name_without_a_type_shows_the_one_it_has() {
    let mut e = Editor::on("tests/editor/game", "hints");
    e.open("rules.rivet");
    let rules = e.text("rules.rivet");
    let uri = e.uri("rules.rivet");
    let lines = rules.matches('\n').count();
    let r = e.request(
        "textDocument/inlayHint",
        &format!(
            r#"{{"textDocument":{{"uri":"{uri}"}},"range":{{"start":{{"line":0,"character":0}},"end":{{"line":{lines},"character":0}}}}}}"#
        ),
    );
    let hints: Vec<(u32, u32, String)> = r
        .arr()
        .iter()
        .map(|h| {
            (
                h.at("position.line").num().unwrap() as u32,
                h.at("position.character").num().unwrap() as u32,
                h.at("label").str().unwrap().to_string(),
            )
        })
        .collect();
    let after = |what: &str, name: &str| {
        let (l, c) = position_of(&rules, what);
        let c = c + what.find(name).unwrap() as u32 + name.len() as u32;
        (l, c)
    };
    let (l, c) = after("let full = 10", "full");
    assert!(hints.contains(&(l, c, ": int".into())), "{hints:?}");
    let (l, c) = after("let past = math.min", "past");
    assert!(hints.contains(&(l, c, ": number".into())), "{hints:?}");
    // A parameter has its type written: no hint.
    let (l, _) = position_of(&rules, "pub fn orb_damage(level: int");
    assert!(!hints.iter().any(|h| h.0 == l), "{hints:?}");
    e.close();
}

#[test]
fn the_outline_lists_what_a_file_declares() {
    let mut e = Editor::on("tests/editor/game", "outline");
    e.open("rules.rivet");
    let uri = e.uri("rules.rivet");
    let r = e.request(
        "textDocument/documentSymbol",
        &format!(r#"{{"textDocument":{{"uri":"{uri}"}}}}"#),
    );
    let names: Vec<String> = r
        .arr()
        .iter()
        .map(|s| s.at("name").str().unwrap().to_string())
        .collect();
    for n in ["Side", "Goal", "ORB_REACH", "orb_damage", "price"] {
        assert!(names.contains(&n.to_string()), "{n}: {names:?}");
    }
    let side = r
        .arr()
        .iter()
        .find(|s| s.at("name").str() == Some("Side"))
        .unwrap();
    assert_eq!(side.at("kind").num(), Some(10.0), "an enum");
    let cases: Vec<&str> = side
        .at("children")
        .arr()
        .iter()
        .map(|c| c.at("name").str().unwrap())
        .collect();
    assert_eq!(cases, ["Red", "Blue"]);
    let price = r
        .arr()
        .iter()
        .find(|s| s.at("name").str() == Some("price"))
        .unwrap();
    assert_eq!(price.at("detail").str(), Some("(level: int) -> int"));
    e.close();
}

/// Neovim's syntax file is the one the compiler writes from its own words.
#[test]
fn the_neovim_syntax_is_the_compilers() {
    let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("../editors/nvim/syntax/rivet.vim");
    let want = rivet::editor::grammar::vim();
    if std::env::var("RIVET_ACCEPT").is_ok() {
        std::fs::write(&path, &want).unwrap();
    }
    let have = std::fs::read_to_string(&path).unwrap_or_default();
    assert!(
        have == want,
        "{} is not what the compiler writes: RIVET_ACCEPT=1 cargo test",
        path.display()
    );
}

/// What only the Luau shows, more values in one call than Luau takes, the
/// editor says once typing stops, as `rivet build` does; and takes it back
/// once it is mended.
#[test]
fn what_only_a_build_refuses_shows_a_moment_later() {
    let mut e = Editor::on("tests/editor/game", "late");
    e.open("main.rivet");
    let good = e.text("main.rivet");
    let names: Vec<String> = (0..260).map(|i| format!("v{i}: int")).collect();
    let sums: Vec<String> = (0..260).map(|i| format!("v{i}")).collect();
    let ones = vec!["1"; 260].join(", ");
    let bad = format!(
        "{good}\nfn sum({}) -> int {{\n    {}\n}}\n\nprint(sum({ones}))\n",
        names.join(", "),
        sums.join(" + ")
    );
    e.change("main.rivet", &bad);
    let line = good.matches('\n').count() as u32 + 1;
    let mut said = Vec::new();
    for _ in 0..100 {
        said = e.errors("main.rivet");
        if !said.is_empty() {
            break;
        }
        std::thread::sleep(std::time::Duration::from_millis(500));
    }
    assert_eq!(said[0].0, line, "{said:?}");
    assert!(said[0].3.contains("more than 200 values"), "{said:?}");
    e.change("main.rivet", &good);
    assert_eq!(e.errors("main.rivet"), Vec::new());
}

/// A game that sends in every way a remote can be weighed: what a hover says
/// of each is what `rivet test --verbose` weighs a call at.
const SENDS: &str = r#"
enum Side { North, South }
enum Doing { Idle, Walk(speed: number), Look(at: Vector3) }
struct Small { side: Side, low: bool, ammo: int, at: Vector3, far: int }
struct Placed { at: CFrame, lit: bool, color: Color3 }

synced var round = 1
client var heard = 0.0

fn worth(x: number) -> number {
    x + 1
}

fn close(x: number) -> number {
    worth(x) * 2
}

client remote fn small(one: Small, turn: number) {
    heard += close(one.at.X + turn)
}

client remote fn placed(it: Placed) {
    heard += it.at.X + it.color.R
    heard += if it.lit { 1 } else { 0 }
}

client remote fn moved(to: Vector2, side: Side) {
    heard += to.X
    heard += if side == .North { 1 } else { 0 }
}

client remote fn doing(what: Doing) {
    print(what)
}

server remote fn fire(player: Player, at: Vector3) {
    print("{player.Name} {at} {worth(1)}")
    round += 1
}

client {
    on RunService.PreSimulation |dt| {
        if dt > 1 {
            fire(Vector3.zero)
        }
    }
}

test("weigh") {
    let ana = await join("Ana")

    for i in 1..100 {
        small(ana, Small(side: .South, low: i > 3, ammo: 30, at: Vector3(1, 2, 3), far: 9000), 2)
        placed(ana, Placed(at: CFrame.identity, lit: true, color: Color3.new(1, 1, 1)))
        moved(ana, Vector2(1, 2), .North)
        await task.wait(0.02)
    }
}
"#;

fn sends(tag: &str) -> Editor {
    let dir = std::env::temp_dir().join(format!("rivet-lsp-{tag}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("main.rivet"), SENDS).unwrap();
    let mut e = Editor::start(dir);
    e.open("main.rivet");
    e
}

#[test]
fn a_hover_weighs_a_remote_as_a_test_does() {
    let mut e = sends("weigh");
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["test", "--verbose"])
        .arg(&e.dir)
        .output()
        .unwrap();
    let out = String::from_utf8_lossy(&out.stdout).into_owned();
    let after = |head: &str| {
        let at = out.find(head).unwrap_or_else(|| panic!("{head}: {out}"));
        &out[at + head.len()..]
    };
    let number = |s: &str| -> f64 {
        let end = s.find(|c: char| c != '.' && !c.is_ascii_digit());
        s[..end.unwrap_or(s.len())].parse().unwrap()
    };
    // Three remotes, each called as often.
    let calls = number(after(", in ")) / 3.0;
    for name in ["small", "placed", "moved"] {
        let a_call = number(after(&format!(" {name} "))) / calls;
        let (line, col) = e.find("main.rivet", &format!("{name}("), 0);
        let h = e.request("textDocument/hover", &e.at("main.rivet", line, col));
        let h = h.at("contents.value").str().unwrap().to_string();
        let told = number(h.split("**").nth(1).unwrap());
        // Nine bytes go with every call, one with the buffer its values are
        // packed in, and one says how long that is.
        assert!(
            (a_call - 11.0 - told).abs() < 0.5,
            "{name}: {told} told, {a_call} weighed\n{h}\n{out}"
        );
    }
    e.close();
}

#[test]
fn a_hover_says_what_is_sent_and_where_state_changes() {
    let mut e = sends("sent");
    let mut show = |what: &str, by: u32| {
        let (line, col) = e.find("main.rivet", what, 0);
        let h = e.request("textDocument/hover", &e.at("main.rivet", line, col + by));
        let said = h.at("contents.value").str().unwrap_or("").to_string();
        let uri = e.uri("main.rivet");
        said.split("```").last().unwrap().trim().replace(&uri, "")
    };
    assert_eq!(
        show("fire(player", 0),
        "A client sends the server **12 bytes**.\n\n\
         Sent at [main.rivet:44](#L44), in `on RunService.PreSimulation`, every frame."
    );
    assert_eq!(
        show("doing(what", 0),
        "The server sends a client **1 to 13 bytes**.\n\nSent nowhere."
    );
    assert_eq!(
        show("round = 1", 0),
        "The server sends every client **1 to 8 bytes**, whole, each time it changed, \
         and once to a player who joins.\n\nChanged at [main.rivet:38](#L38)."
    );
    assert_eq!(
        show("worth(x: number)", 0),
        "Runs on both the server and each client."
    );
    assert_eq!(show("close(x: number)", 0), "Runs on the client.");
    assert!(show("synced var", 0).ends_with("docs/guides/synced.md#state-every-client-sees)"));
    assert_eq!(
        show("heard = 0.0", 0),
        "Changed at:\n- [main.rivet:19](#L19)\n- [main.rivet:23](#L23)\n- [main.rivet:24](#L24)\n\
         - [main.rivet:28](#L28)\n- [main.rivet:29](#L29)"
    );
    e.close();
}

/// `strike` is one name: what is declared, what a call takes and gives, and
/// what `on strike` hears.
#[test]
fn a_saved_remote_shows_who_it_is_called_with_and_where_it_runs() {
    let mut e = Editor::on("../tests/cases/save-asked", "asked");
    e.open("main.rivet");
    let text = e.text("main.rivet");
    let uri = e.uri("main.rivet");
    let mut show = |what: &str, by: u32| {
        let (line, col) = e.find("main.rivet", what, 0);
        let h = e.request("textDocument/hover", &e.at("main.rivet", line, col + by));
        let said = h.at("contents.value").str().unwrap_or("").to_string();
        said.replace(&uri, "")
    };
    let declared = show("fn strike", 3);
    assert!(
        declared.starts_with(
            "```rivet\nsaved remote fn strike(person: Person, name: string, blow: Blow) -> Verdict\n```"
        ) && declared.contains("Runs on the server that has the save, wherever that is.\n\nCalled at"),
        "{declared}"
    );
    assert_eq!(show("await strike(user", 6), declared);
    assert_eq!(show("on strike", 3), declared);
    assert!(show("saved remote", 1).ends_with("#somebody-on-another-server-or-on-none)"));

    let mut label = |what: &str| {
        let (line, col) = position_of(&text, what);
        let r = e.request(
            "textDocument/signatureHelp",
            &e.at("main.rivet", line, col + what.len() as u32),
        );
        r.at("signatures").arr()[0]
            .at("label")
            .str()
            .unwrap_or("")
            .to_string()
    };
    assert_eq!(
        label("await strike("),
        "strike(person: Player, name: string, blow: Blow) -> Verdict?"
    );
    assert_eq!(
        label("await give("),
        "give(person: Player, gift: string, coins: int, note: string?) -> bool"
    );
    e.close();
}

/// The marks of the last `rivet/sides`, each `from-to side`, from line 1.
fn marks(e: &mut Editor) -> Vec<String> {
    let uri = e.uri("main.rivet");
    let _ = e.request(
        "textDocument/documentSymbol",
        &format!(r#"{{"textDocument":{{"uri":"{uri}"}}}}"#),
    );
    let mine = |m: &&Json| m.at("method").str() == Some("rivet/sides");
    let Some(last) = e.notes.iter().rev().find(mine) else {
        return Vec::new();
    };
    let marks = last.at("params.marks").arr().iter().map(|m| {
        format!(
            "{}-{} {}",
            m.at("from").num().unwrap() + 1.0,
            m.at("to").num().unwrap() + 1.0,
            m.at("side").str().unwrap()
        )
    });
    marks.collect()
}

#[test]
fn each_line_is_marked_with_where_it_runs() {
    let mut e = sends("sides");
    // An editor that doesn't ask is told nothing.
    assert_eq!(marks(&mut e), Vec::<String>::new());
    e.request(
        "initialize",
        r#"{"processId":null,"capabilities":{},"initializationOptions":{"sides":true}}"#,
    );
    e.change("main.rivet", SENDS);
    let all = [
        "8-8 client",
        "10-12 both",
        "14-16 client",
        "18-20 client",
        "22-25 client",
        "27-30 client",
        "32-34 client",
        "36-39 server",
        "41-47 client",
    ];
    let told = marks(&mut e);
    assert_eq!(told, all);
    e.notes.clear();
    // A line half written leaves them as they were.
    e.change("main.rivet", &SENDS.replace("worth(x) * 2", "worth(x) * ("));
    assert_eq!(marks(&mut e), Vec::<String>::new());
    // One call fewer, and `worth` is the client's alone.
    e.change("main.rivet", &SENDS.replace(" {worth(1)}", ""));
    let told = marks(&mut e);
    assert!(told[1].ends_with("client"), "{told:?}");
    e.close();
}

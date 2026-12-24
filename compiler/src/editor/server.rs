//! `rivet lsp`: Rivet's language server, spoken over stdin and stdout as the
//! Language Server Protocol 3.17 says
//! (microsoft.github.io/language-server-protocol/specifications/lsp/3.17).
//!
//! Every open file belongs to a unit: the project whose folder holds
//! `main.rivet` above it, or the file alone. A change checks the whole unit
//! again with the editor's unsaved text, so an error shows in every file it
//! touches. Messages that arrive together are read first and the unit
//! checked once, so typing fast does not queue checks. A unit with no errors
//! has its Luau written too, on a thread of its own once typing stops, for
//! the few mistakes that show only there: the editor says what `rivet build`
//! says, a moment later.

use std::cell::RefCell;
use std::collections::hash_map::DefaultHasher;
use std::collections::{HashMap, HashSet};
use std::hash::{Hash, Hasher};
use std::io::{BufRead, Write};
use std::path::{Path, PathBuf};
use std::sync::mpsc;
use std::time::{Duration, Instant};

use super::analysis::{self, Analysis, Kind, Meaning, TOKEN_MODIFIERS, TOKEN_TYPES};
use super::repair;
use super::{cases, complete, fixes, forms, library, outline, sent, sides, signature};
use crate::diag::Diagnostic;
use crate::json::{self, Json, obj};
use crate::names::Sym;
use crate::project::Use;
use crate::source::{SourceFile, Span};
use crate::typed::Side;

/// Runs the server until the editor says `exit` or closes stdin.
pub fn run() -> Result<(), String> {
    let (tx, rx) = mpsc::channel();
    let said = tx.clone();
    std::thread::spawn(move || {
        let stdin = std::io::stdin();
        let mut input = stdin.lock();
        while let Some(m) = read_message(&mut input) {
            if said.send(Said::Message(m)).is_err() {
                return;
            }
        }
        let _ = said.send(Said::Closed);
    });
    let mut server = Server::default();
    loop {
        let first = if server.unwritten.is_empty() {
            rx.recv().map_err(|_| mpsc::RecvTimeoutError::Disconnected)
        } else {
            let wait = QUIET.saturating_sub(server.heard.elapsed());
            rx.recv_timeout(wait)
        };
        let mut batch = match first {
            Ok(m) => vec![m],
            Err(mpsc::RecvTimeoutError::Timeout) => {
                server.write(&tx);
                continue;
            }
            Err(mpsc::RecvTimeoutError::Disconnected) => return Ok(()),
        };
        batch.extend(rx.try_iter());
        for m in batch {
            match m {
                Said::Message(m) => {
                    server.heard = Instant::now();
                    if let Some(code) = server.handle(m) {
                        server.flush();
                        std::process::exit(code);
                    }
                }
                Said::Written(key, turn, diags) => server.written(&key, turn, diags),
                Said::Closed => return Ok(()),
            }
        }
        server.flush();
    }
}

/// How long the editor says nothing before a unit's Luau is written.
const QUIET: Duration = Duration::from_millis(400);

/// What the server hears.
enum Said {
    /// A message of the editor's.
    Message(Json),
    /// What stopped a unit's Luau, checked at that `Unit::turn`.
    Written(UnitKey, u64, Vec<Diagnostic>),
    /// The editor closed stdin.
    Closed,
}

/// One message: its headers, then `Content-Length` bytes of JSON.
pub(crate) fn read_message(input: &mut impl BufRead) -> Option<Json> {
    loop {
        let mut length = None;
        loop {
            let mut line = String::new();
            if input.read_line(&mut line).ok()? == 0 {
                return None;
            }
            let line = line.trim_end();
            if line.is_empty() {
                break;
            }
            if let Some(v) = line.strip_prefix("Content-Length:") {
                length = v.trim().parse::<usize>().ok();
            }
        }
        let mut body = vec![0; length?];
        input.read_exact(&mut body).ok()?;
        match json::parse(&String::from_utf8_lossy(&body)) {
            Ok(j) => return Some(j),
            Err(e) => eprintln!("rivet lsp: {e}"),
        }
    }
}

fn send(m: Json) {
    let body = m.to_string();
    let mut out = std::io::stdout().lock();
    let _ = write!(out, "Content-Length: {}\r\n\r\n{body}", body.len());
    let _ = out.flush();
}

/// What the editor sees as one program.
#[derive(Clone, PartialEq, Eq, Hash, Debug)]
enum UnitKey {
    /// A project: the folder holding `main.rivet`.
    Project(PathBuf),
    /// A file alone, by its URI.
    File(String),
    /// Rivet's framework, opened by a jump into it.
    Framework,
}

#[derive(Default)]
struct Unit {
    /// The last check, if it got as far as reading the files.
    now: Option<Analysis>,
    /// The last check that parsed, while `now` did not: its colours and
    /// names stand in.
    good: Option<Analysis>,
    /// The URI of each part of `now`.
    uris: Vec<String>,
    /// URIs given diagnostics last time, so a fixed file is cleared.
    published: HashSet<String>,
    /// How many times it was checked.
    turn: u64,
}

struct Server {
    /// Open files' text, by URI.
    docs: HashMap<String, String>,
    units: HashMap<UnitKey, Unit>,
    dirty: HashSet<UnitKey>,
    /// Units with no errors whose Luau is still to be written, and when the
    /// editor last said something.
    unwritten: HashSet<UnitKey>,
    heard: Instant,
    shutdown: bool,
    /// Whether the editor can ask again by itself after a word is taken, as
    /// VS Code does: its extension says so as it starts the server.
    asks_again: bool,
    /// Whether the editor marks where each line runs, and so wants
    /// `rivet/sides` with each check.
    marks: bool,
    /// The open files that have marks.
    marked: HashSet<String>,
    /// Each file's `use`s, by a hash of its text, so a check reads again
    /// only the files that changed.
    uses: RefCell<HashMap<u64, Result<Vec<Use>, Diagnostic>>>,
}

impl Default for Server {
    fn default() -> Server {
        Server {
            docs: HashMap::new(),
            units: HashMap::new(),
            dirty: HashSet::new(),
            unwritten: HashSet::new(),
            heard: Instant::now(),
            shutdown: false,
            asks_again: false,
            marks: false,
            marked: HashSet::new(),
            uses: RefCell::default(),
        }
    }
}

/// A unit that stopped at one file's mistake: that file's URI, its text and
/// the mistake.
type Stopped = (String, String, Box<Diagnostic>);

/// A unit's files as one source, the URI of each, and each part that didn't
/// parse: its text as it was written, and how it was repaired.
struct Loaded {
    file: SourceFile,
    uris: Vec<String>,
    repairs: Vec<repair::InPart>,
}

/// Why a request failed: shown to the person in the editor.
struct Failed(String);

impl Server {
    /// Handles one message. `Some(code)` when the server should exit.
    fn handle(&mut self, m: Json) -> Option<i32> {
        let method = m.at("method").str().unwrap_or("").to_string();
        let id = m.at("id").clone();
        let params = m.at("params");
        if id.is_null() {
            match method.as_str() {
                "exit" => return Some(if self.shutdown { 0 } else { 1 }),
                "textDocument/didOpen" => {
                    let uri = params
                        .at("textDocument.uri")
                        .str()
                        .unwrap_or("")
                        .to_string();
                    let text = params
                        .at("textDocument.text")
                        .str()
                        .unwrap_or("")
                        .to_string();
                    self.docs.insert(uri.clone(), text);
                    let key = self.unit_of(&uri);
                    self.dirty.insert(key);
                }
                "textDocument/didChange" => {
                    let uri = params
                        .at("textDocument.uri")
                        .str()
                        .unwrap_or("")
                        .to_string();
                    if let Some(c) = params.at("contentChanges").arr().last()
                        && let Some(t) = c.at("text").str()
                    {
                        self.docs.insert(uri.clone(), t.to_string());
                    }
                    let key = self.unit_of(&uri);
                    self.dirty.insert(key);
                }
                "textDocument/didClose" => {
                    let uri = params
                        .at("textDocument.uri")
                        .str()
                        .unwrap_or("")
                        .to_string();
                    let key = self.unit_of(&uri);
                    self.docs.remove(&uri);
                    self.marked.remove(&uri);
                    if let UnitKey::File(_) = key {
                        if let Some(u) = self.units.remove(&key) {
                            for uri in u.published {
                                publish(&uri, Vec::new());
                            }
                        }
                    } else {
                        self.dirty.insert(key);
                    }
                }
                "workspace/didChangeWatchedFiles" => {
                    for k in self.units.keys() {
                        if let UnitKey::Project(_) = k {
                            self.dirty.insert(k.clone());
                        }
                    }
                }
                _ => {}
            }
            return None;
        }
        self.flush();
        if method == "initialize" {
            self.asks_again = params.at("initializationOptions.asksAgain") == &Json::Bool(true);
            self.marks = params.at("initializationOptions.sides") == &Json::Bool(true);
        }
        if method == "shutdown" {
            self.shutdown = true;
        }
        // A game's Luau packages add to Roblox's API: every answer about
        // its files reads them.
        let uri = params
            .at("textDocument.uri")
            .str()
            .unwrap_or("")
            .to_string();
        let packages = self.find(&uri).and_then(|(_, a, _)| a.file.api());
        let result = crate::roblox::with(packages.as_deref(), || match method.as_str() {
            "initialize" => Ok(capabilities()),
            "shutdown" => Ok(Json::Null),
            "textDocument/semanticTokens/full" => self.semantic_tokens(params),
            "textDocument/definition" => self.definition(params),
            "textDocument/references" => self.references(params),
            "textDocument/prepareRename" => self.prepare_rename(params),
            "textDocument/rename" => self.rename(params),
            "textDocument/completion" => self.completion(params),
            "textDocument/hover" => self.hover(params),
            "textDocument/formatting" => self.formatting(params),
            "textDocument/codeAction" => self.code_action(params),
            "textDocument/documentSymbol" => self.document_symbol(params),
            "textDocument/signatureHelp" => self.signature_help(params),
            "textDocument/inlayHint" => self.inlay_hint(params),
            _ => Err(Failed(String::new())),
        });
        if matches!(&result, Err(Failed(m)) if m.is_empty()) {
            send(obj![
                ("jsonrpc", "2.0"),
                ("id", id),
                (
                    "error",
                    obj![
                        ("code", Json::from(-32601)),
                        ("message", format!("rivet lsp has no `{method}`"))
                    ]
                ),
            ]);
            return None;
        }
        match result {
            Ok(r) => send(obj![("jsonrpc", "2.0"), ("id", id), ("result", r)]),
            Err(Failed(msg)) => send(obj![
                ("jsonrpc", "2.0"),
                ("id", id),
                (
                    "error",
                    obj![("code", Json::from(-32803)), ("message", msg)]
                ),
            ]),
        }
        None
    }

    /// The unit a file belongs to: the nearest folder above it holding
    /// `main.rivet`, on disk or open in the editor.
    fn unit_of(&self, uri: &str) -> UnitKey {
        let Some(path) = uri_to_path(uri) else {
            return UnitKey::File(uri.to_string());
        };
        if library::owns(&path) {
            return UnitKey::Framework;
        }
        let mut dir = path.parent();
        while let Some(d) = dir {
            let main = d.join("main.rivet");
            if main.is_file() || self.docs.contains_key(&path_to_uri(&main)) {
                return UnitKey::Project(d.to_path_buf());
            }
            // A game of several places: a shared file is checked as part of
            // the first place.
            if let Ok(Some(places)) = crate::project::places(d) {
                return UnitKey::Project(d.join(&places[0]));
            }
            dir = d.parent();
        }
        UnitKey::File(uri.to_string())
    }

    /// Checks every unit that changed, and sends each file its errors.
    fn flush(&mut self) {
        for key in std::mem::take(&mut self.dirty) {
            self.check(&key);
        }
    }

    /// The unit's files as one source, with the editor's text for those
    /// open, and the URI of each; or the one file a mistake stops it at.
    fn load(&self, key: &UnitKey, change: Option<(&str, &str)>) -> Result<Loaded, Stopped> {
        match key {
            UnitKey::Framework => {
                let mut files = library::TEXTS.clone();
                files.push(("main.rivet".into(), String::new()));
                let file = SourceFile::join(files);
                let uris = file.parts.iter().map(|p| self.framework_uri(&p.name));
                Ok(Loaded {
                    uris: uris.map(Option::unwrap_or_default).collect(),
                    file,
                    repairs: Vec::new(),
                })
            }
            UnitKey::File(uri) => {
                let written = match change {
                    Some((u, t)) if u == uri => t.to_string(),
                    _ => self.docs.get(uri).cloned().unwrap_or_default(),
                };
                let repaired = repair::repair(&written);
                let text = repaired
                    .as_ref()
                    .map_or_else(|| written.clone(), |r| r.text.clone());
                let name = uri.rsplit('/').next().unwrap_or("main.rivet").to_string();
                let file = SourceFile::alone(name, text);
                // The framework's prelude, when the file names it, as if beside it.
                let dir = uri.rsplit_once('/').map_or("", |(d, _)| d);
                let uris = file
                    .parts
                    .iter()
                    .map(|p| {
                        if crate::framework::owns(&p.name) {
                            self.framework_uri(&p.name)
                                .unwrap_or_else(|| format!("{dir}/{}", p.name))
                        } else {
                            uri.clone()
                        }
                    })
                    .collect();
                let part = file.parts.len() - 1;
                let repairs = repaired.map(|r| (part, written, r)).into_iter().collect();
                Ok(Loaded {
                    file,
                    uris,
                    repairs,
                })
            }
            UnitKey::Project(dir) => {
                // Files are named by their path in the game's folder, which
                // for a place of several is the folder above it.
                let game = crate::project::root_of(dir).unwrap_or_else(|_| dir.clone());
                let root = &game;
                let mut given = HashMap::new();
                for (uri, text) in &self.docs {
                    if let Some(name) = uri_to_path(uri).and_then(|p| relative(root, &p)) {
                        given.insert(name, text.clone());
                    }
                }
                if let Some((u, t)) = change
                    && let Some(name) = uri_to_path(u).and_then(|p| relative(root, &p))
                {
                    given.insert(name, t.to_string());
                }
                let mut cache = self.uses.borrow_mut();
                if cache.len() > 4096 {
                    cache.clear();
                }
                let mut uses = |text: &str| {
                    let mut h = DefaultHasher::new();
                    text.hash(&mut h);
                    cache
                        .entry(h.finish())
                        .or_insert_with(|| crate::project::uses_of(text))
                        .clone()
                };
                let (loaded, repairs) = crate::project::load_repaired(given, &mut |given| {
                    crate::project::load_using(dir, given, &mut uses)
                });
                drop(cache);
                match loaded {
                    Ok(file) => {
                        let uris = file
                            .parts
                            .iter()
                            .map(|p| {
                                self.framework_uri(&p.name)
                                    .unwrap_or_else(|| self.uri_for(&root.join(&p.name)))
                            })
                            .collect();
                        Ok(Loaded {
                            file,
                            uris,
                            repairs,
                        })
                    }
                    Err(crate::project::LoadError::At { file, text, diag }) => {
                        Err((self.uri_for(&root.join(&file)), text, diag))
                    }
                    Err(crate::project::LoadError::Io(e)) => {
                        let main = self.uri_for(&dir.join("main.rivet"));
                        Err((
                            main,
                            String::new(),
                            Box::new(Diagnostic::new(Span::default(), e)),
                        ))
                    }
                }
            }
        }
    }

    /// The URI of a file of Rivet's framework, `rivet/melee.rivet`.
    fn framework_uri(&self, name: &str) -> Option<String> {
        if !crate::framework::owns(name) {
            return None;
        }
        Some(self.uri_for(&library::path(name)?))
    }

    /// The URI the editor uses for a file: its own, when it is open.
    fn uri_for(&self, path: &Path) -> String {
        let uri = path_to_uri(path);
        self.docs
            .keys()
            .find(|u| uri_to_path(u).is_some_and(|p| p == path))
            .cloned()
            .unwrap_or(uri)
    }

    fn check(&mut self, key: &UnitKey) {
        let mut sent: HashMap<String, Vec<Json>> = HashMap::new();
        self.unwritten.remove(key);
        match self.load(key, None) {
            Ok(Loaded {
                file,
                uris,
                repairs,
            }) => {
                let packages = file.api();
                let a = crate::roblox::with(packages.as_deref(), || {
                    analysis::analyze_broken(file, &repairs, None)
                });
                // What a copy of the framework says to its own writer is no
                // news to who reads it.
                if *key != UnitKey::Framework {
                    sent = diagnostics(&a, &uris);
                }
                if a.parsed && a.broken.is_empty() && a.diags.iter().all(|d| d.lint.is_some()) {
                    self.unwritten.insert(key.clone());
                }
                let unit = self.units.entry(key.clone()).or_default();
                if a.parsed && a.broken.is_empty() {
                    unit.now = Some(a);
                    unit.good = None;
                } else {
                    if let Some(prev) = unit.now.take()
                        && prev.parsed
                        && prev.broken.is_empty()
                    {
                        unit.good = Some(prev);
                    }
                    unit.now = Some(a);
                }
                unit.uris = uris;
            }
            Err((uri, text, d)) => {
                sent.entry(uri)
                    .or_default()
                    .push(diagnostic(&text, d.span, &d));
                let unit = self.units.entry(key.clone()).or_default();
                if let Some(prev) = unit.now.take()
                    && prev.parsed
                    && prev.broken.is_empty()
                {
                    unit.good = Some(prev);
                }
                unit.uris.clear();
            }
        }
        self.units.entry(key.clone()).or_default().turn += 1;
        self.publish(key, sent);
        self.tell_sides(key);
    }

    /// Tells the editor where each line of the unit's open files runs, as
    /// `rivet/sides`: from a line to a line, and `server`, `client` or
    /// `both`. While the unit has mistakes, a file marked before keeps its
    /// marks, moving with their lines: a call that isn't right yet would
    /// take the mark off what it calls.
    fn tell_sides(&mut self, key: &UnitKey) {
        let Some(unit) = self.units.get(key).filter(|_| self.marks) else {
            return;
        };
        let Some(a) = unit.now.as_ref().filter(|a| a.parsed) else {
            return;
        };
        let right = a.broken.is_empty() && a.diags.iter().all(|d| d.is_warning());
        let marks = sides::marks(a);
        for (part, uri) in unit.uris.iter().enumerate() {
            if !self.docs.contains_key(uri) || !(self.marked.insert(uri.clone()) || right) {
                continue;
            }
            let base = a.file.parts[part].start;
            let text = a.part_text(part);
            let lines = Lines::new(text);
            let here: Vec<Json> = marks
                .iter()
                .filter(|m| a.part_of(m.span.start) == part)
                .map(|m| {
                    let side = match m.side {
                        Side::Server => "server",
                        Side::Client => "client",
                        Side::Both => "both",
                    };
                    let end = m.span.end.max(m.span.start + 1) - 1;
                    obj![
                        ("from", lines.pos(text, m.span.start - base).0),
                        ("to", lines.pos(text, end - base).0),
                        ("side", side)
                    ]
                })
                .collect();
            send(obj![
                ("jsonrpc", "2.0"),
                ("method", "rivet/sides"),
                ("params", obj![("uri", uri.as_str()), ("marks", here)]),
            ]);
        }
    }

    /// Starts writing the Luau of each unit with no errors, as `rivet build`
    /// would, each on a thread of its own.
    fn write(&mut self, to: &mpsc::Sender<Said>) {
        for key in std::mem::take(&mut self.unwritten) {
            let Ok(Loaded { file, .. }) = self.load(&key, None) else {
                continue;
            };
            let turn = self.units.get(&key).map_or(0, |u| u.turn);
            let to = to.clone();
            std::thread::spawn(move || {
                if let Err(diags) = crate::compile_sides(&file, crate::optimize::Level::O1) {
                    let _ = to.send(Said::Written(key, turn, diags));
                }
            });
        }
    }

    /// Shows what stopped a unit's Luau, unless it changed since.
    fn written(&mut self, key: &UnitKey, turn: u64, diags: Vec<Diagnostic>) {
        let Some(unit) = self.units.get_mut(key) else {
            return;
        };
        let Some(a) = unit.now.as_mut().filter(|_| unit.turn == turn) else {
            return;
        };
        // An error takes the warnings' place, as in a build.
        a.diags = diags;
        let sent = diagnostics(a, &unit.uris);
        self.publish(key, sent);
    }

    /// Sends each file of a unit its diagnostics, and none to those that had
    /// some last time.
    fn publish(&mut self, key: &UnitKey, mut sent: HashMap<String, Vec<Json>>) {
        let unit = self.units.entry(key.clone()).or_default();
        for uri in unit.published.iter() {
            sent.entry(uri.clone()).or_default();
        }
        unit.published = sent
            .iter()
            .filter(|(_, d)| !d.is_empty())
            .map(|(u, _)| u.clone())
            .collect();
        let mut sent: Vec<_> = sent.into_iter().collect();
        sent.sort_by(|a, b| a.0.cmp(&b.0));
        for (uri, diags) in sent {
            publish(&uri, diags);
        }
    }

    /// The unit, its analysis and the part a URI is.
    fn find(&self, uri: &str) -> Option<(&Unit, &Analysis, usize)> {
        let unit = self.units.get(&self.unit_of(uri))?;
        let a = unit.now.as_ref()?;
        let part = unit.uris.iter().position(|u| u == uri)?;
        Some((unit, a, part))
    }

    /// The byte of the joined text at a request's position.
    fn offset(&self, params: &Json) -> Option<(String, &Unit, &Analysis, u32)> {
        let uri = params.at("textDocument.uri").str()?.to_string();
        let (unit, a, part) = self.find(&uri)?;
        let local = position_to_offset(a.part_text(part), params.at("position"));
        Some((uri, unit, a, a.file.parts[part].start + local))
    }

    fn location(&self, unit: &Unit, a: &Analysis, span: Span) -> Json {
        let part = a.part_of(span.start);
        library::write(&a.file.parts[part].name);
        obj![
            ("uri", unit.uris[part].as_str()),
            ("range", range_in(a, span)),
        ]
    }

    fn semantic_tokens(&self, params: &Json) -> Result<Json, Failed> {
        let uri = params.at("textDocument.uri").str().unwrap_or("");
        // While a project's file doesn't read, the file is coloured alone:
        // its tokens, and its names as they were last.
        let empty = HashMap::new();
        let alone;
        let (a, part, fallback) = match self.find(uri) {
            Some((unit, a, part)) => (a, part, fallback_of(Some(unit), &empty)),
            None => {
                let Some(text) = self.docs.get(uri) else {
                    return Ok(obj![("data", Vec::<Json>::new())]);
                };
                alone = Analysis::unread(SourceFile::new("", text.clone()));
                let unit = self.units.get(&self.unit_of(uri));
                return Ok(Self::tokens(&alone, 0, fallback_of(unit, &empty)));
            }
        };
        Ok(Self::tokens(a, part, fallback))
    }

    fn tokens(a: &Analysis, part: usize, fallback: &HashMap<String, (Kind, u32)>) -> Json {
        let text = a.part_text(part);
        let colours = a.colours(part, fallback);
        let lines = Lines::new(text);
        let mut data = Vec::new();
        let (mut last_line, mut last_col) = (0u32, 0u32);
        for c in colours {
            // A token never spans lines; a comment or string that would is
            // cut at its line's end.
            let (line, col) = lines.pos(text, c.start);
            let end = (c.end as usize).min(lines.line_end(text, line) as usize);
            let len = utf16_len(&text[c.start as usize..end.max(c.start as usize)]);
            if len == 0 {
                continue;
            }
            let dl = line - last_line;
            let dc = if dl == 0 { col - last_col } else { col };
            data.extend([dl, dc, len, c.kind as u32, c.mods].map(Json::from));
            (last_line, last_col) = (line, col);
        }
        obj![("data", data)]
    }

    fn definition(&self, params: &Json) -> Result<Json, Failed> {
        let Some((_, unit, a, at)) = self.offset(params) else {
            return Ok(Json::Null);
        };
        let Some((_, Meaning::Own(sym))) = a.meaning_at(at) else {
            // `use rivet.melee.{Paces}`: a word of its path is the file.
            return Ok(used_file(a, at).map_or(Json::Null, |i| {
                let start = a.file.parts[i].start;
                self.location(unit, a, Span { start, end: start })
            }));
        };
        Ok(a.def_span(sym)
            .map_or(Json::Null, |sp| self.location(unit, a, sp)))
    }

    fn references(&self, params: &Json) -> Result<Json, Failed> {
        let Some((_, unit, a, at)) = self.offset(params) else {
            return Ok(Json::Null);
        };
        let Some((_, Meaning::Own(sym))) = a.meaning_at(at) else {
            return Ok(Json::Null);
        };
        let declaration = params.at("context.includeDeclaration") != &Json::Bool(false);
        let mut spans = a.references(sym);
        if !declaration && let Some(d) = a.def_span(sym) {
            spans.retain(|s| s.start != d.start);
        }
        // A case is used too where a `_` or an `else` takes it.
        if matches!(sym, Sym::Case(..)) {
            spans.extend(a.takers(sym).iter().map(|p| p.at));
        }
        Ok(Json::Arr(
            spans
                .into_iter()
                .map(|s| self.location(unit, a, s))
                .collect(),
        ))
    }

    /// A place in the game's files, for a hover: its file and line, which a
    /// click goes to.
    fn link(&self, unit: &Unit, a: &Analysis, span: Span) -> String {
        let part = a.part_of(span.start);
        library::write(&a.file.parts[part].name);
        let text = a.part_text(part);
        let (line, _) = Lines::new(text).pos(text, span.start - a.file.parts[part].start);
        let line = line + 1;
        format!(
            "[{}:{line}]({}#L{line})",
            a.file.parts[part].name, unit.uris[part]
        )
    }

    fn hover(&self, params: &Json) -> Result<Json, Failed> {
        let Some((_, unit, a, at)) = self.offset(params) else {
            return Ok(Json::Null);
        };
        let Some((span, meaning)) = a.meaning_at(at) else {
            // A word of Rivet's own: what the docs say of it.
            let part = a.part_of(at);
            let base = a.file.parts[part].start;
            let Some((start, end, said)) = forms::at(a.part_text(part), (at - base) as usize)
            else {
                return Ok(Json::Null);
            };
            let span = Span {
                start: base + start as u32,
                end: base + end as u32,
            };
            return Ok(obj![
                ("contents", obj![("kind", "markdown"), ("value", said)]),
                ("range", range_in(a, span)),
            ]);
        };
        Ok(obj![
            (
                "contents",
                obj![
                    ("kind", "markdown"),
                    ("value", {
                        let mut said = format!("```rivet\n{}\n```", a.describe(&meaning));
                        if let Meaning::Own(sym) = &meaning {
                            let link = |s: Span| self.link(unit, a, s);
                            let more = [
                                a.doc(*sym),
                                sent::about(a, *sym, &link),
                                cases::about(a, *sym, &link),
                            ];
                            for m in more.into_iter().flatten() {
                                said.push_str(&format!("\n\n{m}"));
                            }
                        }
                        said
                    }),
                ]
            ),
            ("range", range_in(a, span)),
        ])
    }

    /// Each fix of each diagnostic in the range, as a quick fix. A fix may
    /// change another of the game's files: `: Moves` goes where the struct
    /// is declared.
    fn code_action(&self, params: &Json) -> Result<Json, Failed> {
        let uri = params.at("textDocument.uri").str().unwrap_or("");
        let Some((unit, a, part)) = self.find(uri) else {
            return Ok(Json::Arr(Vec::new()));
        };
        let text = a.part_text(part);
        let base = a.file.parts[part].start;
        let from = position_to_offset(text, params.at("range.start"));
        let to = position_to_offset(text, params.at("range.end"));
        let mut out = Vec::new();
        for d in &a.diags {
            if a.part_of(d.span.start) != part {
                continue;
            }
            let local = Span {
                start: d.span.start - base,
                end: d.span.end.max(d.span.start) - base,
            };
            if local.end < from || local.start > to {
                continue;
            }
            // A name another file gives: the `use` its help names, and no
            // near name, since the game has this one.
            if let Some((module, name)) = d.help.as_deref().and_then(use_named) {
                let (sp, new) = fixes::use_name(text, module, name);
                let edit = obj![("range", span_range(text, sp)), ("newText", new)];
                let changes = vec![(uri.to_string(), Json::Arr(vec![edit]))];
                out.push(obj![
                    ("title", format!("Add `use {module}.{{{name}}}`")),
                    ("kind", "quickfix"),
                    ("diagnostics", vec![diagnostic(text, local, d)]),
                    ("isPreferred", true),
                    ("edit", obj![("changes", Json::Obj(changes))]),
                ]);
                continue;
            }
            for (i, fix) in d.fixes().iter().enumerate() {
                let Some(edits) = fixes::in_parts(&a.file, d.span, fix) else {
                    continue;
                };
                let mut by_part: Vec<(usize, Vec<Json>)> = Vec::new();
                for (p, sp, new) in edits {
                    let edit = obj![("range", span_range(a.part_text(p), sp)), ("newText", new)];
                    match by_part.iter_mut().find(|(q, _)| *q == p) {
                        Some((_, list)) => list.push(edit),
                        None => by_part.push((p, vec![edit])),
                    }
                }
                let Some(changes) = by_part
                    .into_iter()
                    .map(|(p, list)| unit.uris.get(p).map(|u| (u.clone(), Json::Arr(list))))
                    .collect::<Option<Vec<_>>>()
                else {
                    continue;
                };
                out.push(obj![
                    ("title", fix.title()),
                    ("kind", "quickfix"),
                    ("diagnostics", vec![diagnostic(text, local, d)]),
                    ("isPreferred", i == 0 && !d.is_warning()),
                    ("edit", obj![("changes", Json::Obj(changes))]),
                ]);
            }
        }
        Ok(Json::Arr(out))
    }

    /// What the file declares, from its tokens, so a file that doesn't
    /// parse yet still has its outline.
    fn document_symbol(&self, params: &Json) -> Result<Json, Failed> {
        let uri = params.at("textDocument.uri").str().unwrap_or("");
        let Some(text) = self.docs.get(uri) else {
            return Ok(Json::Arr(Vec::new()));
        };
        let toks = analysis::lex_lenient(text);
        Ok(Json::Arr(
            outline::outline(text, &toks)
                .iter()
                .map(|i| symbol(text, i))
                .collect(),
        ))
    }

    /// The call the cursor is in: its signatures, and the value being
    /// written. When the text doesn't parse, as while a call is half
    /// typed, the last check that did names the function.
    fn signature_help(&self, params: &Json) -> Result<Json, Failed> {
        let uri = params.at("textDocument.uri").str().unwrap_or("");
        let Some(text) = self.docs.get(uri) else {
            return Ok(Json::Null);
        };
        let at = position_to_offset(text, params.at("position"));
        let Some(call) = signature::call_at(text, at) else {
            return Ok(Json::Null);
        };
        let unit = self.units.get(&self.unit_of(uri));
        let now = self.find(uri).filter(|(_, a, _)| a.parsed);
        let sigs = match now {
            Some((_, a, part)) => {
                let base = a.file.parts[part].start;
                let callee = base + call.callee.start;
                let mut sigs = signature::signatures(a, Some(callee), &call);
                if sigs.is_empty() && a.is_broken(callee) {
                    let done = complete::finished(text, at as usize, &self.checker(uri));
                    if let Some((a, base)) = done {
                        sigs = signature::signatures(&a, Some(base + call.callee.start), &call);
                    }
                    if sigs.is_empty() {
                        sigs = signature::signatures(a, None, &call);
                    }
                }
                sigs
            }
            None => match unit.and_then(|u| u.good.as_ref()) {
                Some(g) => signature::signatures(g, None, &call),
                None => Vec::new(),
            },
        };
        if sigs.is_empty() {
            return Ok(Json::Null);
        }
        let active_param = |sig: &signature::Sig| -> u32 {
            if let Some(name) = &call.named
                && let Some(i) = sig.params.iter().position(|p| p.name == *name)
            {
                return i as u32;
            }
            call.comma.min(sig.params.len().saturating_sub(1) as u32)
        };
        let active = sigs
            .iter()
            .position(|s| s.params.len() as u32 > call.comma || s.rest)
            .unwrap_or(0);
        let signatures: Vec<Json> = sigs
            .iter()
            .map(|sig| {
                obj![
                    ("label", sig.label.as_str()),
                    (
                        "parameters",
                        sig.params
                            .iter()
                            .map(|p| obj![("label", vec![Json::from(p.from), Json::from(p.to)])])
                            .collect::<Vec<_>>()
                    ),
                    ("activeParameter", active_param(sig)),
                ]
            })
            .collect();
        Ok(obj![
            ("signatures", signatures),
            ("activeSignature", active as u32),
            ("activeParameter", active_param(&sigs[active])),
        ])
    }

    /// The type of each name declared without one, after it.
    fn inlay_hint(&self, params: &Json) -> Result<Json, Failed> {
        let uri = params.at("textDocument.uri").str().unwrap_or("");
        let Some((_, a, part)) = self.find(uri) else {
            return Ok(Json::Arr(Vec::new()));
        };
        if !a.parsed {
            return Ok(Json::Arr(Vec::new()));
        }
        let text = a.part_text(part);
        let base = a.file.parts[part].start;
        let from = position_to_offset(text, params.at("range.start"));
        let to = position_to_offset(text, params.at("range.end"));
        let lines = Lines::new(text);
        let mut out = Vec::new();
        for (end, label) in signature::type_hints(a, part) {
            let local = end - base;
            if local < from || local > to {
                continue;
            }
            let (line, character) = lines.pos(text, local);
            out.push(obj![
                ("position", obj![("line", line), ("character", character)]),
                ("label", label),
                ("kind", 1u32),
            ]);
        }
        Ok(Json::Arr(out))
    }

    fn formatting(&self, params: &Json) -> Result<Json, Failed> {
        let uri = params.at("textDocument.uri").str().unwrap_or("");
        let Some(text) = self.docs.get(uri) else {
            return Ok(Json::Null);
        };
        match crate::syntax::format::format(text) {
            Ok(out) if out == *text => Ok(Json::Arr(Vec::new())),
            Ok(out) => {
                let lines = Lines::new(text);
                let (l, c) = lines.pos(text, text.len() as u32);
                Ok(Json::Arr(vec![obj![
                    ("range", range(0, 0, l, c)),
                    ("newText", out),
                ]]))
            }
            // The error is already shown under the line.
            Err(_) => Ok(Json::Null),
        }
    }

    /// What can be renamed at a point: a name the program declares, and not
    /// one whose old name stays in players' saves with no `@was` to keep it:
    /// a saved enum's case, or a saved field renamed once already.
    fn renamable(a: &Analysis, at: u32) -> Result<(Span, Sym), Failed> {
        let Some((span, meaning)) = a.meaning_at(at) else {
            return Err(Failed("no name here that this program declares".into()));
        };
        let Meaning::Own(sym) = meaning else {
            return Err(Failed(format!(
                "`{}` is Roblox's or Luau's, so it keeps its name",
                &a.file.text[span.start as usize..span.end as usize]
            )));
        };
        let p = &a.program;
        match sym {
            Sym::Case(e, _) if a.program.saves_enum(e) => Err(Failed(format!(
                "saves hold `{}`'s cases by name: renamed, a save holding this one would load the field's default",
                p.enums[e as usize].name
            ))),
            Sym::Field(s, i)
                if keeps_name(a, s) && p.structs[s as usize].was[i as usize].is_some() =>
            {
                Err(Failed(format!(
                    "`{}` already loads from `@was({})`; one rename at a time, once old saves have moved",
                    p.structs[s as usize].fields[i as usize].0,
                    p.structs[s as usize].was[i as usize].as_ref().unwrap()
                )))
            }
            _ => Ok((span, sym)),
        }
    }

    /// Whether the name at a point is one its file calls something by itself,
    /// `use moves.{Way as MoveWay}`.
    fn called_here(a: &Analysis, at: Span, sym: Sym) -> bool {
        a.def_span(sym).is_some_and(|def| a.text(def) != a.text(at))
    }

    /// A name of Rivet's framework keeps it, but where a file calls it
    /// something itself.
    fn the_games(a: &Analysis, at: Span, sym: Sym) -> Result<(), Failed> {
        let theirs = a
            .def_span(sym)
            .is_some_and(|def| crate::framework::owns(&a.file.parts[a.part_of(def.start)].name));
        if theirs && !Self::called_here(a, at, sym) {
            let name = a.text(at);
            return Err(Failed(format!(
                "`{name}` is of Rivet's framework, so it keeps its name: a file calls it another way with `use rivet.x.{{{name} as Other}}`"
            )));
        }
        Ok(())
    }

    /// Every place a rename at `at` changes. A name's own changes wherever it
    /// is said, and leaves what a file calls it; what a file calls it changes
    /// in that file.
    fn named(a: &Analysis, sym: Sym, at: Span, called: bool) -> Vec<Span> {
        let mut out = a.references(sym);
        out.retain(|&sp| {
            a.text(sp) == a.text(at) && (!called || a.part_of(sp.start) == a.part_of(at.start))
        });
        out
    }

    fn prepare_rename(&self, params: &Json) -> Result<Json, Failed> {
        let Some((_, _, a, at)) = self.offset(params) else {
            return Ok(Json::Null);
        };
        let (span, sym) = Self::renamable(a, at)?;
        Self::the_games(a, span, sym)?;
        Ok(obj![
            ("range", range_in(a, span)),
            (
                "placeholder",
                &a.file.text[span.start as usize..span.end as usize]
            ),
        ])
    }

    fn rename(&self, params: &Json) -> Result<Json, Failed> {
        let Some((uri, unit, a, at)) = self.offset(params) else {
            return Ok(Json::Null);
        };
        let new = params.at("newName").str().unwrap_or("");
        let ok = new
            .chars()
            .next()
            .is_some_and(|c| c.is_ascii_alphabetic() || c == '_')
            && new.chars().all(|c| c.is_ascii_alphanumeric() || c == '_');
        if !ok {
            return Err(Failed(format!(
                "`{new}` is not a name: letters, digits and `_`"
            )));
        }
        if crate::syntax::lexer::keywords().any(|k| k == new) {
            return Err(Failed(format!("`{new}` is one of Rivet's words")));
        }
        if !a.broken.is_empty() {
            return Err(Failed(
                "a line doesn't read yet, and a name in it would keep its old name: finish it first"
                    .into(),
            ));
        }
        let (span, sym) = Self::renamable(a, at)?;
        let called = Self::called_here(a, span, sym);
        Self::the_games(a, span, sym)?;
        let old_len = span.end - span.start;
        let mut edits: Vec<(usize, Span, String)> = Self::named(a, sym, span, called)
            .into_iter()
            .map(|sp| (a.part_of(sp.start), sp, new.to_string()))
            .collect();
        // A saved or tag struct keeps its old name for its data store or
        // its tag: `@was(Garden)` above it, once; renamed back to that
        // name, it needs none.
        if !called
            && let Sym::Struct(s) = sym
            && let def = &a.program.structs[s as usize]
            && (def.saved || def.tag.is_some())
            && let Some(at) = a.def_span(sym)
        {
            let part = a.part_of(at.start);
            let line_start = |i: u32| a.file.text[..i as usize].rfind('\n').map_or(0, |i| i + 1);
            match &def.kept_as {
                None => {
                    let start = line_start(at.start);
                    let indent: String = a.file.text[start..]
                        .chars()
                        .take_while(|c| *c == ' ' || *c == '\t')
                        .collect();
                    let at = Span::new(start, start);
                    edits.push((part, at, format!("{indent}@was({})\n", def.name)));
                }
                Some((old, was)) if old == new => {
                    let start = line_start(was.start);
                    let end = a.file.text[was.end as usize..]
                        .find('\n')
                        .map_or(a.file.text.len(), |i| was.end as usize + i + 1);
                    edits.push((a.part_of(was.start), Span::new(start, end), String::new()));
                }
                Some(_) => {}
            }
        }
        // A saved field keeps its old name for the saves already written.
        if let Sym::Field(s, i) = sym
            && keeps_name(a, s)
            && let Some(def) = a.def_span(sym)
        {
            let part = a.part_of(def.start);
            let line_start = a.file.text[..def.start as usize]
                .rfind('\n')
                .map_or(0, |i| i + 1);
            let indent: String = a.file.text[line_start..]
                .chars()
                .take_while(|c| *c == ' ' || *c == '\t')
                .collect();
            let old = &a.program.structs[s as usize].fields[i as usize].0;
            let at = Span::new(line_start, line_start);
            edits.push((part, at, format!("{indent}@was({old})\n")));
        }
        // The program after the rename must check as well as before.
        let before: HashSet<String> = a
            .diags
            .iter()
            .filter(|d| !d.is_warning())
            .map(|d| d.message.clone())
            .collect();
        let mut texts: HashMap<usize, String> = HashMap::new();
        let mut sorted = edits.clone();
        sorted.sort_by_key(|x| std::cmp::Reverse(x.1.start));
        for (part, sp, t) in &sorted {
            let base = a.file.parts[*part].start;
            let text = texts
                .entry(*part)
                .or_insert_with(|| a.part_text(*part).to_string());
            text.replace_range((sp.start - base) as usize..(sp.end - base) as usize, t);
        }
        let key = self.unit_of(&uri);
        let mut copy = Server {
            docs: self.docs.clone(),
            ..Server::default()
        };
        for (part, t) in &texts {
            copy.docs.insert(unit.uris[*part].clone(), t.clone());
        }
        if let Ok(Loaded { file, .. }) = copy.load(&key, None) {
            let after = analysis::analyze(file, None);
            if let Some(d) = after
                .diags
                .iter()
                .find(|d| !d.is_warning() && !before.contains(&d.message))
            {
                return Err(Failed(format!(
                    "renamed to `{new}`, the program would not check: {}",
                    d.message
                )));
            }
            // Each renamed name must still mean the one thing, and nothing
            // else may come to mean it: `new` must not hide, or be hidden by,
            // a name already there.
            let grown = new.len() as i64 - old_len as i64;
            let mut meant = HashSet::new();
            let mut first = None;
            let mut count = 0;
            for (part, sp, t) in &edits {
                if t != new {
                    continue;
                }
                let base = a.file.parts[*part].start;
                let local = (sp.start - base) as i64;
                let shift: i64 = edits
                    .iter()
                    .filter(|(p, s, _)| p == part && s.start < sp.start)
                    .map(|(_, s, t)| {
                        if t == new {
                            grown
                        } else {
                            t.len() as i64 - (s.end - s.start) as i64
                        }
                    })
                    .sum();
                let name = &a.file.parts[*part].name;
                let Some(np) = after.file.parts.iter().find(|p| &p.name == name) else {
                    continue;
                };
                let at = np.start as i64 + local + shift;
                count += 1;
                first.get_or_insert(Span::new(at as usize, at as usize + new.len()));
                match after.meaning_at(at as u32) {
                    Some((_, Meaning::Own(s))) => {
                        meant.insert(s);
                    }
                    _ => {
                        meant.insert(Sym::Fn(u32::MAX));
                    }
                }
            }
            let same = meant.len() == 1
                && meant
                    .iter()
                    .next()
                    .zip(first)
                    .is_some_and(|(&s, at)| Self::named(&after, s, at, called).len() == count);
            if !same {
                return Err(Failed(format!(
                    "`{new}` is already a name there: renamed, some names would mean something else"
                )));
            }
        }
        let mut changes: Vec<(String, Json)> = Vec::new();
        for (part, sp, t) in edits {
            let base = a.file.parts[part].start;
            let text = a.part_text(part);
            let local = Span::new((sp.start - base) as usize, (sp.end - base) as usize);
            let edit = obj![("range", span_range(text, local)), ("newText", t)];
            let uri = &unit.uris[part];
            match changes.iter_mut().find(|(u, _)| u == uri) {
                Some((_, Json::Arr(list))) => list.push(edit),
                _ => changes.push((uri.clone(), Json::Arr(vec![edit]))),
            }
        }
        Ok(obj![("changes", Json::Obj(changes))])
    }

    /// Checks a file's program with other text for the file, noting what is at
    /// a byte of it.
    fn checker<'a>(&'a self, uri: &'a str) -> impl Fn(&str, u32) -> Option<(Analysis, usize)> + 'a {
        let key = self.unit_of(uri);
        move |new, at| {
            let l = self.load(&key, Some((uri, new))).ok()?;
            let part = l.uris.iter().position(|u| u == uri)?;
            let at = l.file.parts[part].start + at;
            let a = analysis::analyze_broken(l.file, &l.repairs, Some(at));
            Some((a, part))
        }
    }

    fn completion(&self, params: &Json) -> Result<Json, Failed> {
        let empty = || Ok(Json::Arr(Vec::new()));
        let Some(uri) = params.at("textDocument.uri").str() else {
            return empty();
        };
        let Some(text) = self.docs.get(uri) else {
            return empty();
        };
        let cursor = position_to_offset(text, params.at("position")) as usize;
        let key = self.unit_of(uri);
        let check = self.checker(uri);
        let unit = self.units.get(&key);
        let known = unit.and_then(|u| {
            u.now
                .as_ref()
                .filter(|a| a.parsed)
                .or(u.good.as_ref())
                .or(u.now.as_ref())
        });
        let items = complete::complete(text, cursor, &check, known);
        let lines = Lines::new(text);
        let items: Vec<Json> = items
            .into_iter()
            .enumerate()
            .map(|(i, it)| {
                let mut out = vec![
                    ("label".to_string(), Json::from(it.label)),
                    ("kind".to_string(), Json::from(completion_kind(it.kind))),
                    ("detail".to_string(), Json::from(it.detail)),
                    ("sortText".to_string(), Json::from(format!("{i:04}"))),
                ];
                if let Some(t) = it.insert {
                    out.push(("insertText".to_string(), Json::from(t)));
                }
                if let Some(d) = it.doc {
                    let d = obj![("kind", "markdown"), ("value", d)];
                    out.push(("documentation".to_string(), d));
                }
                if it.again && self.asks_again {
                    let c = obj![
                        ("title", "What fits"),
                        ("command", "editor.action.triggerSuggest")
                    ];
                    out.push(("command".to_string(), c));
                }
                if let Some(m) = it.module {
                    let name = out[0].1.str().unwrap_or("").to_string();
                    let (sp, new) = fixes::use_name(text, &m, &name);
                    let (l1, c1) = lines.pos(text, sp.start);
                    let (l2, c2) = lines.pos(text, sp.end);
                    out.push((
                        "additionalTextEdits".to_string(),
                        Json::Arr(vec![obj![
                            ("range", range(l1, c1, l2, c2)),
                            ("newText", new)
                        ]]),
                    ));
                    out.push((
                        "labelDetails".to_string(),
                        obj![("description", format!("use {m}"))],
                    ));
                }
                Json::Obj(out)
            })
            .collect();
        // Another letter may bring names that waited for it.
        Ok(obj![("isIncomplete", true), ("items", items)])
    }
}

/// The file and the name of the `use` a message's help tells to write.
fn use_named(help: &str) -> Option<(&str, &str)> {
    let from = help.find("`use ")? + "`use ".len();
    let line = &help[from..from + help[from..].find('`')?];
    let (module, name) = line.split_once(".{")?;
    let name = name.strip_suffix('}')?;
    (!name.contains(',')).then_some((module, name))
}

/// Whether a struct's field names live outside the code: in saves, or as
/// attributes on Instances.
fn keeps_name(a: &Analysis, s: u32) -> bool {
    a.program.kept()[s as usize] || a.program.structs[s as usize].tag.is_some()
}

/// The program's functions, structs, enums and top-level names, with
/// Rivet's words: what completes when the text does not read.
pub fn top_names(a: &Analysis) -> Vec<(String, Kind, String)> {
    let p = &a.program;
    let mut out: Vec<(String, Kind, String)> = Vec::new();
    let dones: HashSet<_> = p.dones().collect();
    for (i, f) in p.fns.iter().enumerate() {
        if f.test.is_none() && !dones.contains(&(i as u32)) {
            out.push((
                f.name.clone(),
                Kind::Function,
                a.describe(&Meaning::Own(Sym::Fn(i as u32))),
            ));
        }
    }
    for (i, s) in p.structs.iter().enumerate() {
        out.push((
            s.name.clone(),
            Kind::Struct,
            a.describe(&Meaning::Own(Sym::Struct(i as u32))),
        ));
    }
    for (i, e) in p.enums.iter().enumerate() {
        out.push((
            e.name.clone(),
            Kind::Enum,
            a.describe(&Meaning::Own(Sym::Enum(i as u32))),
        ));
    }
    for k in crate::syntax::lexer::keywords() {
        out.push((k.to_string(), Kind::Keyword, String::new()));
    }
    out
}

fn completion_kind(k: Kind) -> u32 {
    match k {
        Kind::Method => 2,
        Kind::Function => 3,
        Kind::Parameter | Kind::Variable => 6,
        Kind::Class | Kind::Type => 7,
        Kind::Namespace => 9,
        Kind::Property => 10,
        Kind::Enum => 13,
        Kind::Keyword => 14,
        Kind::EnumMember => 20,
        Kind::Struct => 22,
        Kind::Event => 23,
        Kind::TypeParameter => 25,
        _ => 1,
    }
}

fn capabilities() -> Json {
    obj![
        (
            "capabilities",
            obj![
                ("positionEncoding", "utf-16"),
                (
                    "textDocumentSync",
                    obj![("openClose", true), ("change", 1u32)]
                ),
                (
                    "semanticTokensProvider",
                    obj![
                        (
                            "legend",
                            obj![
                                (
                                    "tokenTypes",
                                    TOKEN_TYPES
                                        .iter()
                                        .map(|t| Json::from(*t))
                                        .collect::<Vec<_>>()
                                ),
                                (
                                    "tokenModifiers",
                                    TOKEN_MODIFIERS
                                        .iter()
                                        .map(|t| Json::from(*t))
                                        .collect::<Vec<_>>()
                                ),
                            ]
                        ),
                        ("full", true),
                    ]
                ),
                ("definitionProvider", true),
                ("referencesProvider", true),
                ("hoverProvider", true),
                ("documentFormattingProvider", true),
                (
                    "codeActionProvider",
                    obj![("codeActionKinds", vec![Json::from("quickfix")])]
                ),
                ("documentSymbolProvider", true),
                (
                    "signatureHelpProvider",
                    obj![
                        ("triggerCharacters", vec![Json::from("("), Json::from(",")]),
                        ("retriggerCharacters", vec![Json::from(":")]),
                    ]
                ),
                ("inlayHintProvider", true),
                ("renameProvider", obj![("prepareProvider", true)]),
                (
                    "completionProvider",
                    obj![(
                        "triggerCharacters",
                        vec![Json::from("."), Json::from("("), Json::from("@")]
                    )]
                ),
            ]
        ),
        (
            "serverInfo",
            obj![("name", "rivet"), ("version", env!("CARGO_PKG_VERSION"))]
        ),
    ]
}

/// The diagnostics of an analysis for each of its files, by URI.
fn diagnostics(a: &Analysis, uris: &[String]) -> HashMap<String, Vec<Json>> {
    let mut sent: HashMap<String, Vec<Json>> = HashMap::new();
    for d in &a.diags {
        let part = a.part_of(d.span.start);
        let base = a.file.parts[part].start;
        let local = Span {
            start: d.span.start - base,
            end: d.span.end.max(d.span.start) - base,
        };
        sent.entry(uris[part].clone())
            .or_default()
            .push(diagnostic(a.part_text(part), local, d));
    }
    for uri in uris {
        sent.entry(uri.clone()).or_default();
    }
    sent
}

fn publish(uri: &str, diags: Vec<Json>) {
    send(obj![
        ("jsonrpc", "2.0"),
        ("method", "textDocument/publishDiagnostics"),
        ("params", obj![("uri", uri), ("diagnostics", diags)]),
    ]);
}

fn diagnostic(text: &str, span: Span, d: &Diagnostic) -> Json {
    let mut message = d.message.clone();
    if let Some(h) = &d.help {
        message.push_str("\nhelp: ");
        message.push_str(h);
    }
    let Some(lint) = d.lint else {
        // An error, with its code (`rivet explain <code>`) where it has one.
        let mut e = obj![
            ("range", span_range(text, span)),
            ("severity", 1u32),
            ("source", "rivet"),
            ("message", message),
        ];
        if let (Some(code), Json::Obj(fields)) = (d.code(), &mut e) {
            fields.push(("code".to_string(), Json::from(code)));
        }
        return e;
    };
    // A warning, named by its lint; code that does nothing is shown faded
    // (the tag Unnecessary), as editors show unused code.
    let mut d = obj![
        ("range", span_range(text, span)),
        ("severity", 2u32),
        ("source", "rivet"),
        ("code", lint.name()),
        ("message", message),
    ];
    if lint.unnecessary()
        && let Json::Obj(fields) = &mut d
    {
        fields.push(("tags".to_string(), Json::Arr(vec![Json::from(1u32)])));
    }
    d
}

/// An outline item as the editor's `DocumentSymbol`.
fn symbol(text: &str, item: &outline::Item) -> Json {
    let mut o = obj![
        ("name", item.name.as_str()),
        ("kind", item.kind as u32),
        ("range", span_range(text, item.span)),
        ("selectionRange", span_range(text, item.name_span)),
        (
            "children",
            item.children
                .iter()
                .map(|c| symbol(text, c))
                .collect::<Vec<_>>()
        ),
    ];
    if !item.detail.is_empty()
        && let Json::Obj(fields) = &mut o
    {
        fields.push(("detail".to_string(), Json::from(item.detail.as_str())));
    }
    o
}

/// Line starts of a text, for turning bytes into the editor's positions:
/// lines from 0, and columns in UTF-16 units, as LSP counts by default.
struct Lines {
    starts: Vec<u32>,
}

impl Lines {
    fn new(text: &str) -> Lines {
        let mut starts = vec![0];
        starts.extend(
            text.bytes()
                .enumerate()
                .filter(|(_, b)| *b == b'\n')
                .map(|(i, _)| i as u32 + 1),
        );
        Lines { starts }
    }

    fn pos(&self, text: &str, offset: u32) -> (u32, u32) {
        let offset = offset.min(text.len() as u32);
        let line = match self.starts.binary_search(&offset) {
            Ok(i) => i,
            Err(i) => i - 1,
        };
        let start = self.starts[line] as usize;
        let mut end = offset as usize;
        while !text.is_char_boundary(end) {
            end -= 1;
        }
        (line as u32, utf16_len(&text[start..end]))
    }

    /// The byte where a line's text ends, before its line break.
    fn line_end(&self, text: &str, line: u32) -> u32 {
        let end = self
            .starts
            .get(line as usize + 1)
            .map_or(text.len() as u32, |s| s - 1);
        if end > 0 && text.as_bytes().get(end as usize - 1) == Some(&b'\r') {
            end - 1
        } else {
            end
        }
    }
}

fn utf16_len(s: &str) -> u32 {
    s.chars().map(|c| c.len_utf16() as u32).sum()
}

fn range(l1: u32, c1: u32, l2: u32, c2: u32) -> Json {
    obj![
        ("start", obj![("line", l1), ("character", c1)]),
        ("end", obj![("line", l2), ("character", c2)]),
    ]
}

/// A span of one file's own text as the editor's range.
fn span_range(text: &str, span: Span) -> Json {
    let lines = Lines::new(text);
    let (l1, c1) = lines.pos(text, span.start);
    let (l2, c2) = lines.pos(text, span.end.max(span.start));
    range(l1, c1, l2, c2)
}

/// A span of the joined text as a range in its own file.
fn range_in(a: &Analysis, span: Span) -> Json {
    let part = a.part_of(span.start);
    let base = a.file.parts[part].start;
    span_range(
        a.part_text(part),
        Span {
            start: span.start - base,
            end: span.end - base,
        },
    )
}

/// The byte of a text an editor position names.
fn position_to_offset(text: &str, pos: &Json) -> u32 {
    let line = pos.at("line").num().unwrap_or(0.0) as usize;
    let col = pos.at("character").num().unwrap_or(0.0) as u32;
    let start = text
        .split_inclusive('\n')
        .take(line)
        .map(str::len)
        .sum::<usize>();
    let mut units = 0;
    let mut at = start;
    for c in text[start..].chars() {
        if units >= col || c == '\n' {
            break;
        }
        units += c.len_utf16() as u32;
        at += c.len_utf8();
    }
    at as u32
}

/// A file's path in a project, with `/`, if it is in the project's folder.
fn relative(root: &Path, path: &Path) -> Option<String> {
    let rel = path.strip_prefix(root).ok()?;
    let parts: Vec<String> = rel
        .components()
        .map(|c| c.as_os_str().to_string_lossy().into_owned())
        .collect();
    let name = parts.join("/");
    (name.ends_with(".rivet") && !parts.iter().any(|p| p == "build")).then_some(name)
}

/// The file whose name after `use` a byte of the program is in.
fn used_file(a: &Analysis, at: u32) -> Option<usize> {
    let part = a.part_of(at);
    let text = a.part_text(part);
    let at = (at - a.file.parts[part].start) as usize;
    let start = text[..at].rfind('\n').map_or(0, |i| i + 1);
    let line = text[start..].lines().next()?;
    let path = line.trim_start_matches("pub ").strip_prefix("use ")?;
    let path = path.split(".{").next()?.split(" as ").next()?.trim();
    let from = start + line.find(path)?;
    let here = from <= at && at <= from + path.len();
    a.file.parts.iter().position(|p| here && p.module == path)
}

/// A `file:` URI as a path: `file:///c%3A/x/main.rivet` is `c:/x/main.rivet`.
pub fn uri_to_path(uri: &str) -> Option<PathBuf> {
    let rest = uri.strip_prefix("file://")?;
    let bytes = rest.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'%'
            && let Some(h) = rest
                .get(i + 1..i + 3)
                .and_then(|h| u8::from_str_radix(h, 16).ok())
        {
            out.push(h);
            i += 3;
            continue;
        }
        out.push(bytes[i]);
        i += 1;
    }
    let mut path = String::from_utf8(out).ok()?;
    // `/c:/x` on Windows is `c:/x`.
    let b = path.as_bytes();
    if b.len() >= 3 && b[0] == b'/' && b[2] == b':' && b[1].is_ascii_alphabetic() {
        path = format!("{}{}", (b[1] as char).to_ascii_lowercase(), &path[2..]);
    }
    Some(PathBuf::from(path))
}

/// A path as a `file:` URI, written as VS Code writes them.
pub fn path_to_uri(path: &Path) -> String {
    let mut p = path.to_string_lossy().replace('\\', "/");
    let b = p.as_bytes();
    if b.len() >= 2 && b[1] == b':' && b[0].is_ascii_alphabetic() {
        p = format!("/{}{}", (b[0] as char).to_ascii_lowercase(), &p[1..]);
    }
    let mut out = String::from("file://");
    for c in p.bytes() {
        if c.is_ascii_alphanumeric() || b"-._~/".contains(&c) {
            out.push(c as char);
        } else {
            out.push_str(&format!("%{c:02X}"));
        }
    }
    out
}

/// Names coloured by their text, from the unit's last check that parsed,
/// for a check that did not.
fn fallback_of<'a>(
    unit: Option<&'a Unit>,
    empty: &'a HashMap<String, (Kind, u32)>,
) -> &'a HashMap<String, (Kind, u32)> {
    unit.and_then(|u| u.good.as_ref())
        .map_or(empty, |g| g.name_colours())
}

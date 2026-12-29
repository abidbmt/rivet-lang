//! Rivet's documentation, `docs/`, is true: every sample compiles, in rivet
//! fmt's layout, and what a page says a sample prints, fails with or reports
//! is what Rivet prints, fails with and reports today.
//!
//! How a page's code blocks are read (docs/CLAUDE.md says the same for
//! writers):
//!
//! - ```` ```rivet ```` adds to the page's program, which starts empty; every
//!   block of a page is one program, as language.md's are. A block whose
//!   first line is `-- name.rivet` is that file of the program; the rest is
//!   `main.rivet`. The program compiles at -O0 and -O1 after each block,
//!   and once whole gives no warning but a name nothing uses, since a page
//!   shows a piece of a game.
//! - ```` ```rivet,new ```` starts a new program with this block.
//! - ```` ```rivet,fails ```` is a program of its own that must fail; the
//!   ```` ```text ```` block after it is the errors, exactly.
//! - ```` ```rivet,warns ```` is a program of its own that compiles with
//!   warnings; the ```` ```text ```` block after it is the warnings, exactly.
//! - ```` ```rivet,starter ```` is the game `rivet new` writes, exactly.
//! - ```` ```rivet,before ```` and ```` ```luau,before ```` are what the next block of an entry in docs/changed/
//!   replaced: Rivet may no longer read it. ```` ```rivet,piece ```` needs a file or a package the
//!   page doesn't show, so it is only laid out.
//! - ```` ```rivet,kits ```` gives the program tests/cases/kits' packages,
//!   `use signal` among them.
//! - A ```` ```text ```` block right after a ```` ```rivet ```` block that
//!   starts `$ rivet run <file>`, `$ rivet test <folder>`, `$ rivet story
//!   <folder>`, `$ rivet doc <folder>` or `$ rivet check
//!   <folder>` is checked: the program, as it is after that block, is
//!   written there and the command run; the rest of the block is what it
//!   prints.
//! - A ```` ```text ```` block that starts `$ rivet explain` is checked
//!   anywhere: the rest of the block is what it prints.
//! - ```` ```luau ```` blocks compile with Luau's own compiler. One whose
//!   first line is `-- place/ReplicatedStorage/Pets.luau` is that file of
//!   the game's place/ folder, for the next ```` ```rivet ```` block's
//!   program and those after it, which read it with `use "@game/..."`.
//! - ```` ```luau,beside ```` is the Luau a careful hand writes for the
//!   `rivet` block it stands right after, or, on a page that starts from the
//!   Luau, right before; the site shows the two side by side. Where the
//!   page's program is run with `$ rivet run`, those blocks run too, one
//!   after another as one script, and each that prints must print what the
//!   Rivet beside it prints.
//! - A link to a file of the repository goes to one that is there.
//!
//! `RIVET_ACCEPT=1` writes each block of what Rivet says again as Rivet
//! says it today; read the diff. `RIVET_DOCS=tour/03` checks only the pages
//! whose path holds it.
//!
//! framework/act.md, sector.md and witness.md are pages of the reference, and
//! are read as those are.
//!
//! docs/style.md is the style thread's, and checks its own samples.

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::atomic::{AtomicUsize, Ordering};

use rivet::lints::Lint;
use rivet::optimize::Level;
use rivet::project::Mistakes;
use rivet::source::SourceFile;
use rivet::syntax::format::format;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn luau_home() -> PathBuf {
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        })
        .join(version.trim())
        .join("build")
}

fn luau_binary() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return p.into();
    }
    let p = luau_home().join("luau");
    assert!(
        p.exists(),
        "no Luau at {}: run `eval \"$(sh tools/build-luau.sh)\"` first",
        p.display()
    );
    p
}

fn luau_compile() -> PathBuf {
    luau_binary().with_file_name("luau-compile")
}

/// Every page of the docs, in order of path.
fn pages() -> Vec<PathBuf> {
    fn walk(dir: &Path, out: &mut Vec<PathBuf>) {
        let mut entries: Vec<PathBuf> = std::fs::read_dir(dir)
            .unwrap()
            .map(|e| e.unwrap().path())
            .collect();
        entries.sort();
        for e in entries {
            if e.is_dir() {
                walk(&e, out);
            } else if e.extension().is_some_and(|x| x == "md") && !e.ends_with("style.md") {
                out.push(e);
            }
        }
    }
    let mut out = Vec::new();
    walk(&repo().join("docs"), &mut out);
    out.push(repo().join("framework/act.md"));
    out.push(repo().join("framework/sector.md"));
    out.push(repo().join("framework/witness.md"));
    // RIVET_DOCS=tour/03 checks only the pages whose path holds it.
    if let Some(only) = std::env::var_os("RIVET_DOCS") {
        let only = only.to_string_lossy().into_owned();
        out.retain(|p| p.to_string_lossy().contains(&only));
        return out;
    }
    assert!(out.len() > 10, "the docs have their pages");
    out
}

/// One fenced block of a page.
struct Block {
    /// The words after the fence: `rivet`, then any flags.
    info: Vec<String>,
    text: String,
    /// The page's line the fence is on.
    line: usize,
}

fn blocks(page: &str) -> Vec<Block> {
    let mut out = Vec::new();
    let mut open: Option<Block> = None;
    for (i, line) in page.lines().enumerate() {
        match open.take() {
            None => {
                if let Some(info) = line.strip_prefix("```") {
                    open = Some(Block {
                        info: info
                            .split(',')
                            .map(|s| s.trim().to_string())
                            .filter(|s| !s.is_empty())
                            .collect(),
                        text: String::new(),
                        line: i + 1,
                    });
                }
            }
            Some(mut b) => {
                if line == "```" {
                    out.push(b);
                } else {
                    b.text.push_str(line);
                    b.text.push('\n');
                    open = Some(b);
                }
            }
        }
    }
    assert!(open.is_none(), "a code block is never closed");
    out
}

/// A program of a page: its files, `main.rivet` last.
#[derive(Default, Clone)]
struct Program {
    files: Vec<(String, String)>,
    /// It uses tests/cases/kits' packages, `signal` among them.
    kits: bool,
    /// The Luau of its place/ folder: (the file's path in it, the text).
    place: Vec<(String, String)>,
}

impl Program {
    fn add(&mut self, text: &str) {
        let mut lines = text.lines();
        let first = text.lines().next().unwrap_or("");
        let name = first
            .strip_prefix("-- ")
            .filter(|n| n.ends_with(".rivet") && !n.contains(' '));
        let (name, body) = match name {
            Some(n) => {
                lines.next();
                (n.to_string(), lines.map(|l| format!("{l}\n")).collect())
            }
            None => ("main.rivet".to_string(), text.to_string()),
        };
        match self.files.iter_mut().find(|(n, _)| *n == name) {
            Some((_, t)) => {
                if !t.is_empty() && !t.ends_with("\n\n") {
                    t.push('\n');
                }
                t.push_str(&body);
            }
            None => self.files.push((name, body)),
        }
        // main.rivet last, as a game runs it.
        self.files
            .sort_by_key(|(n, _)| (n == "main.rivet", n.clone()));
    }

    fn source(&self) -> SourceFile {
        let mut file = self.files();
        if self.kits {
            let kits = repo().join("tests/cases/kits");
            let installed = rivet::packages::installed(&kits).unwrap();
            file.packages = rivet::project::luau_packages(&installed).unwrap();
        }
        if !self.place.is_empty() {
            let dir = std::env::temp_dir().join(format!("rivet-docs-place-{}", std::process::id()));
            let _ = std::fs::remove_dir_all(&dir);
            self.write_place(&dir);
            file.dir = Some(dir);
        }
        file
    }

    fn write_place(&self, dir: &Path) {
        for (name, text) in &self.place {
            let path = dir.join(name);
            std::fs::create_dir_all(path.parent().unwrap()).unwrap();
            std::fs::write(path, text).unwrap();
        }
    }

    /// As a game's folder is read, so `use rivet.note` reads Rivet's
    /// framework.
    fn files(&self) -> SourceFile {
        // A page may show a file before main.rivet, which is then empty.
        let mut files = self.files.clone();
        if !files.iter().any(|(n, _)| n == "main.rivet") {
            files.push(("main.rivet".to_string(), String::new()));
        }
        // A Rivet package's files, and Luau packages, are read as
        // language.md's are, in order.
        if self.kits || files.iter().any(|(n, _)| n.starts_with("packages/")) {
            return SourceFile::join(files);
        }
        match rivet::project::load_files(files) {
            Ok(f) => f,
            Err(rivet::project::LoadError::At { file, text, diag }) => {
                panic!("{}", diag.render(&SourceFile::new(file, text)))
            }
            Err(rivet::project::LoadError::Io(e)) => panic!("{e}"),
        }
    }

    fn write_to(&self, dir: &Path) {
        let _ = std::fs::remove_dir_all(dir);
        for (name, text) in &self.files {
            let path = dir.join(name);
            std::fs::create_dir_all(path.parent().unwrap()).unwrap();
            std::fs::write(path, text).unwrap();
        }
        self.write_place(dir);
    }
}

/// What `rivet check` says of a `fails` sample, its errors, or of a `warns`
/// one, its warnings.
fn what_rivet_says(file: &SourceFile, fails: bool) -> String {
    match rivet::compile_sides(file, Level::O1) {
        Ok(_) if fails => "it compiles\n".to_string(),
        Ok(s) => rivet::diag::render_all(&s.warnings, file),
        Err(d) => rivet::diag::render_all(&d, file),
    }
}

/// Where a page's sample is, for a failure.
fn at(page: &Path, line: usize) -> String {
    format!(
        "{}:{line}",
        page.strip_prefix(repo()).unwrap_or(page).display()
    )
}

/// The page's program compiles at both levels.
fn compiles(program: &Program, page: &Path, line: usize) -> Result<(), String> {
    let file = program.source();
    for level in [Level::O0, Level::O1] {
        if let Err(d) = rivet::compile_sides(&file, level) {
            return Err(format!(
                "{}: the page's program doesn't compile at {}:\n{}",
                at(page, line),
                level.name(),
                rivet::diag::render_all(&d, &file)
            ));
        }
    }
    Ok(())
}

/// A program, whole, gives no warning but a name nothing uses, since a
/// page shows a piece of a game. Checked when it is whole: at the end of
/// the page, or where a new one starts, since a `var` set in a later
/// block warns before it.
fn clean(program: &Program, page: &Path, line: usize) -> Result<(), String> {
    if program.files.is_empty() {
        return Ok(());
    }
    let file = program.source();
    let Ok(sides) = rivet::compile_sides(&file, Level::O1) else {
        return Ok(());
    };
    let warned: Vec<_> = sides
        .warnings
        .iter()
        .filter(|d| {
            !matches!(
                d.lint,
                Some(Lint::Unused | Lint::Uncalled | Lint::UnusedUse)
            )
        })
        .cloned()
        .collect();
    if warned.is_empty() {
        return Ok(());
    }
    Err(format!(
        "{}: the program that ends here warns:\n{}",
        at(page, line),
        rivet::diag::render_all(&warned, &file)
    ))
}

/// What one of `rivet run`, `test`, `story`, `check` or `doc` prints for the program,
/// written where the command names it; or what `rivet explain` prints, which
/// needs no program.
fn command(program: &Program, said: &str, scratch: &Path) -> Result<String, String> {
    let words: Vec<&str> = said.split_whitespace().collect();
    let (verb, rest) = match words.as_slice() {
        ["$", "rivet", verb, rest @ ..] => (*verb, rest),
        _ => return Err(format!("not a rivet command: {said}")),
    };
    let target = rest.iter().find(|w| !w.starts_with('-'));
    let dir = match (verb, target) {
        ("explain", _) => None,
        ("run", Some(t)) => {
            assert!(t.ends_with("main.rivet") && program.files.len() == 1);
            Some(scratch.join(Path::new(t).parent().unwrap_or(Path::new(""))))
        }
        ("test" | "story" | "check" | "doc", Some(t)) => Some(scratch.join(t)),
        ("run" | "test" | "story" | "check" | "doc", None) => {
            return Err(format!("no file or folder in `{said}`"));
        }
        _ => {
            return Err(format!(
                "only run, test, story, check, doc and explain are checked: {said}"
            ));
        }
    };
    match dir {
        Some(dir) => program.write_to(&dir),
        None => std::fs::create_dir_all(scratch).unwrap(),
    }
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(&words[2..])
        .current_dir(scratch)
        .env("RIVET_LUAU", luau_binary())
        .output()
        .map_err(|e| e.to_string())?;
    Ok(String::from_utf8_lossy(&out.stdout).replace("\r\n", "\n")
        + &String::from_utf8_lossy(&out.stderr).replace("\r\n", "\n"))
}

fn luau_compiles(text: &str, scratch: &Path) -> Result<(), String> {
    let file = scratch.join("sample.luau");
    std::fs::create_dir_all(scratch).unwrap();
    std::fs::write(&file, text).unwrap();
    let run = Command::new(luau_compile())
        .arg("--null")
        .arg(&file)
        .output()
        .unwrap();
    if run.status.success() {
        return Ok(());
    }
    Err(format!(
        "this Luau doesn't compile:\n{}{}",
        String::from_utf8_lossy(&run.stdout),
        String::from_utf8_lossy(&run.stderr)
    ))
}

/// A `luau,beside` block touches the `rivet` block it stands beside: the
/// one before it, or else the one after.
fn has_its_rivet(all: &[Block], at: usize) -> Result<(), String> {
    let rivet = |b: Option<&Block>| {
        b.is_some_and(|b| {
            b.info.first().map(String::as_str) == Some("rivet")
                && !b.info.iter().any(|f| f == "fails" || f == "warns")
        })
    };
    if at > 0 && rivet(all.get(at - 1)) || rivet(all.get(at + 1)) {
        return Ok(());
    }
    Err("a `luau,beside` block stands right after its `rivet` block, or right before it".into())
}

/// The blocks of a page's program, each with the Luau beside it.
#[derive(Default)]
struct Pairs {
    /// The Rivet, its Luau, and the page's line of the Luau.
    blocks: Vec<(String, Option<(String, usize)>)>,
}

impl Pairs {
    fn add(&mut self, rivet: &str, luau: Option<(&str, usize)>) {
        self.blocks
            .push((rivet.into(), luau.map(|(t, line)| (t.into(), line))));
    }

    /// Each Luau block that prints something else than the Rivet it stands
    /// beside: both run as one script, with a line between blocks.
    fn differ(&self, scratch: &Path) -> Vec<(usize, String)> {
        let Some(first) = self.blocks.iter().find_map(|(_, l)| l.as_ref()) else {
            return Vec::new();
        };
        const MARK: &str = "-- the next block";
        let mut rivet = String::new();
        let mut luau = String::new();
        for (r, l) in &self.blocks {
            rivet.push_str(&format!("{r}\nprint(\"{MARK}\")\n\n"));
            let l = l.as_ref().map_or("", |(t, _)| t.as_str());
            luau.push_str(&format!("{l}\nprint(\"{MARK}\")\n"));
        }
        std::fs::create_dir_all(scratch).unwrap();
        let printed = |mut run: Command, what: &str| -> Result<Vec<String>, String> {
            let out = run
                .current_dir(scratch)
                .env("RIVET_LUAU", luau_binary())
                .output()
                .map_err(|e| e.to_string())?;
            let text = String::from_utf8_lossy(&out.stdout).replace("\r\n", "\n");
            if !out.status.success() {
                return Err(format!(
                    "the page's {what}, run as one script, stops:\n{text}{}",
                    String::from_utf8_lossy(&out.stderr)
                ));
            }
            Ok(text.split(&format!("{MARK}\n")).map(String::from).collect())
        };
        std::fs::write(scratch.join("beside.rivet"), &rivet).unwrap();
        std::fs::write(scratch.join("beside.luau"), &luau).unwrap();
        let mut run = Command::new(env!("CARGO_BIN_EXE_rivet"));
        run.args(["run", "beside.rivet"]);
        let rivet = match printed(run, "Rivet") {
            Ok(r) => r,
            Err(e) => return vec![(first.1, e)],
        };
        let mut run = Command::new(luau_binary());
        run.arg("beside.luau");
        let luau = match printed(run, "Luau") {
            Ok(l) => l,
            Err(e) => return vec![(first.1, e)],
        };
        let mut wrong = Vec::new();
        for ((_, l), (r, said)) in self.blocks.iter().zip(rivet.iter().zip(&luau)) {
            if let Some((_, line)) = l
                && !said.is_empty()
                && said != r
            {
                wrong.push((
                    *line,
                    format!("this Luau prints\n{said}and the Rivet beside it prints\n{r}"),
                ));
            }
        }
        wrong
    }
}

#[test]
fn every_sample_in_the_docs_is_true() {
    let pages = pages();
    let next = AtomicUsize::new(0);
    // Each core takes pages in turn, in a folder of its own.
    let mut read: Vec<(usize, Vec<String>, usize)> = std::thread::scope(|s| {
        let cores = std::thread::available_parallelism().map_or(1, |n| n.get());
        let (pages, next) = (&pages, &next);
        let each = |core: usize| {
            let scratch =
                std::env::temp_dir().join(format!("rivet-docs-{}-{core}", std::process::id()));
            let mut read = Vec::new();
            loop {
                let i = next.fetch_add(1, Ordering::Relaxed);
                let Some(page) = pages.get(i) else { break };
                let (wrong, blocks) = every_sample_is_true(page, &scratch);
                read.push((i, wrong, blocks));
            }
            let _ = std::fs::remove_dir_all(&scratch);
            read
        };
        let cores: Vec<_> = (0..cores).map(|c| s.spawn(move || each(c))).collect();
        cores.into_iter().flat_map(|c| c.join().unwrap()).collect()
    });
    read.sort_by_key(|(i, ..)| *i);
    assert!(
        read.iter().map(|(_, _, blocks)| blocks).sum::<usize>() > 100
            || std::env::var_os("RIVET_DOCS").is_some(),
        "the docs have their samples"
    );
    let wrong: Vec<String> = read.into_iter().flat_map(|(_, wrong, _)| wrong).collect();
    assert!(wrong.is_empty(), "{}", wrong.join("\n\n"));
}

/// What is wrong on a page, and how many `rivet` blocks it has.
fn every_sample_is_true(page: &Path, scratch: &Path) -> (Vec<String>, usize) {
    let accept = std::env::var_os("RIVET_ACCEPT").is_some();
    let mut wrong = Vec::new();
    let mut rivet_blocks = 0;
    let text = std::fs::read_to_string(page).unwrap();
    let all = blocks(&text);
    // With RIVET_ACCEPT=1, a block of what Rivet says that is wrong is
    // written again as Rivet says it: (the block's fence line, the text).
    let mut fixes: Vec<(usize, String)> = Vec::new();
    let mut program = Program::default();
    // place/ files shown before the program that reads them starts.
    let mut place: Vec<(String, String)> = Vec::new();
    // The page's Rivet beside its Luau, since its program started.
    let mut pairs = Pairs::default();
    let mut i = 0;
    while i < all.len() {
        let b = &all[i];
        let next = all.get(i + 1);
        let lang = b.info.first().map(String::as_str).unwrap_or("");
        let flags: Vec<&str> = b.info.iter().skip(1).map(String::as_str).collect();
        i += 1;
        // `rivet explain` needs no program, so it is checked anywhere.
        if lang == "text" && b.text.starts_with("$ rivet explain") {
            let (said, expected) = b.text.split_once('\n').unwrap_or((&b.text, ""));
            match command(&program, said, scratch) {
                Ok(out) if out == expected => {}
                Ok(out) if accept => fixes.push((b.line, format!("{said}\n{out}"))),
                Ok(out) => wrong.push(format!(
                    "{}: `{said}` prints\n{out}and the page says\n{expected}",
                    at(page, b.line)
                )),
                Err(e) => wrong.push(format!("{}: {e}", at(page, b.line))),
            }
            continue;
        }
        if lang == "luau" {
            if flags.contains(&"beside")
                && let Err(e) = has_its_rivet(&all, i - 1)
            {
                wrong.push(format!("{}: {e}", at(page, b.line)));
            }
            if let Err(e) = luau_compiles(&b.text, scratch) {
                wrong.push(format!("{}: {e}", at(page, b.line)));
            }
            if let Some(name) = b
                .text
                .lines()
                .next()
                .and_then(|l| l.strip_prefix("-- "))
                .filter(|n| n.starts_with("place/") && n.ends_with(".luau"))
            {
                place.push((name.to_string(), b.text.clone()));
            }
            continue;
        }
        if lang != "rivet" {
            continue;
        }
        rivet_blocks += 1;
        if !flags.contains(&"before") && rivet::syntax::parse(&b.text).is_ok() {
            match format(&b.text) {
                Ok(laid) if laid != b.text => wrong.push(format!(
                    "{}: not in rivet fmt's layout; it would be:\n{laid}",
                    at(page, b.line)
                )),
                _ => {}
            }
        }
        // What a change replaced, which Rivet may no longer read, or a line
        // that needs a file or a package the page doesn't show.
        if flags.iter().any(|f| matches!(*f, "before" | "piece")) {
            continue;
        }
        let alone = flags.iter().any(|f| matches!(*f, "fails" | "warns"));
        if alone {
            // Read as `rivet check` reads a game of one main.rivet, with
            // Rivet's framework.
            // With `kits`, their packages too.
            let loaded = if flags.contains(&"kits") {
                let mut only = Program {
                    kits: true,
                    ..Program::default()
                };
                only.add(&b.text);
                Ok(only.source())
            } else {
                let files = vec![("main.rivet".to_string(), b.text.clone())];
                rivet::project::load_files_or_mistakes(files)
            };
            let expected = match next {
                Some(n) if n.info.first().map(String::as_str) == Some("text") => {
                    i += 1;
                    n.text.clone()
                }
                _ => {
                    wrong.push(format!(
                        "{}: a `fails` or `warns` block is followed by a ```text block of what Rivet says",
                        at(page, b.line)
                    ));
                    continue;
                }
            };
            let said = match loaded {
                Err(Mistakes::In(file, diags)) => rivet::diag::render_all(&diags, &file),
                Err(Mistakes::Io(e)) => panic!("{e}"),
                Ok(file) => what_rivet_says(&file, flags.contains(&"fails")),
            };
            if said == "it compiles\n" {
                wrong.push(format!("{}: a `fails` sample compiles", at(page, b.line)));
            } else if said != expected && accept {
                fixes.push((all[i - 1].line, said));
            } else if said != expected {
                wrong.push(format!(
                    "{}: Rivet says\n{said}and the page says\n{expected}",
                    at(page, b.line)
                ));
            }
            continue;
        }
        if flags.iter().any(|f| matches!(*f, "new" | "starter"))
            && let Err(e) = clean(&program, page, b.line)
        {
            wrong.push(e);
        }
        if flags.contains(&"starter") {
            if b.text != rivet::setup::STARTS[0].files[0].1 {
                wrong.push(format!(
                    "{}: this is not the game `rivet new` writes (starters/pad/main.rivet)",
                    at(page, b.line)
                ));
            }
            program = Program::default();
        }
        if flags.contains(&"new") {
            program = Program::default();
            pairs = Pairs::default();
        }
        if flags.contains(&"kits") {
            program.kits = true;
        }
        if let Some(f) = flags
            .iter()
            .find(|f| !matches!(**f, "new" | "starter" | "fails" | "warns" | "kits"))
        {
            wrong.push(format!("{}: no flag `{f}`", at(page, b.line)));
        }
        program.place.append(&mut place);
        program.add(&b.text);
        if let Err(e) = compiles(&program, page, b.line) {
            wrong.push(e);
            continue;
        }
        // Its Luau may stand between it and the commands after it.
        let luau = all.get(i).filter(|n| n.info == ["luau", "beside"]);
        pairs.add(&b.text, luau.map(|l| (l.text.as_str(), l.line)));
        let after = i + usize::from(luau.is_some());
        if all
            .get(after)
            .is_some_and(|n| n.text.starts_with("$ rivet run "))
        {
            wrong.extend(
                pairs
                    .differ(scratch)
                    .into_iter()
                    .map(|(line, e)| format!("{}: {e}", at(page, line))),
            );
        }
        // The commands right after it, one block each, are run in turn.
        let mut beside = luau.is_some();
        while let Some(n) = all.get(i + usize::from(beside))
            && n.info.first().map(String::as_str) == Some("text")
            && [
                "$ rivet run",
                "$ rivet test",
                "$ rivet story",
                "$ rivet check",
                "$ rivet doc",
            ]
                .iter()
                .any(|c| n.text.strip_prefix(c).is_some_and(|rest| rest.starts_with([' ', '\n'])))
            // A line `...` marks an excerpt of another program's run.
            && !n.text.lines().any(|l| l == "...")
        {
            if std::mem::take(&mut beside) {
                // Checked as the loop's own turn checks it.
                if let Err(e) = luau_compiles(&all[i].text, scratch) {
                    wrong.push(format!("{}: {e}", at(page, all[i].line)));
                }
                i += 1;
            }
            i += 1;
            let (said, expected) = n.text.split_once('\n').unwrap();
            match command(&program, said, scratch) {
                Ok(out) if out == expected => {}
                Ok(out) if accept => fixes.push((n.line, format!("{said}\n{out}"))),
                Ok(out) => wrong.push(format!(
                    "{}: `{said}` prints\n{out}and the page says\n{expected}",
                    at(page, n.line)
                )),
                Err(e) => wrong.push(format!("{}: {e}", at(page, n.line))),
            }
        }
    }
    if let Err(e) = clean(&program, page, text.lines().count()) {
        wrong.push(e);
    }
    links(page, &text, &mut wrong);
    if !fixes.is_empty() {
        std::fs::write(page, fixed(&text, &fixes)).unwrap();
    }
    (wrong, rivet_blocks)
}

/// The page with each block that starts on a fix's line holding its text.
fn fixed(page: &str, fixes: &[(usize, String)]) -> String {
    let mut out = String::new();
    let mut skipping = false;
    for (i, line) in page.lines().enumerate() {
        if skipping {
            if line == "```" {
                skipping = false;
                out.push_str("```\n");
            }
            continue;
        }
        out.push_str(line);
        out.push('\n');
        if let Some((_, text)) = fixes.iter().find(|(at, _)| *at == i + 1) {
            out.push_str(text);
            skipping = true;
        }
    }
    out
}

/// A link to a file of the repository goes to one that is there.
fn links(page: &Path, text: &str, wrong: &mut Vec<String>) {
    let mut code = false;
    for (n, line) in text.lines().enumerate() {
        if line.starts_with("```") {
            code = !code;
        }
        if code {
            continue;
        }
        let mut rest = line;
        while let Some(start) = rest.find("](") {
            rest = &rest[start + 2..];
            let Some(end) = rest.find(')') else { break };
            let target = &rest[..end];
            rest = &rest[end..];
            if target.contains("://") || target.starts_with("mailto:") {
                continue;
            }
            let (path, part) = target.split_once('#').unwrap_or((target, ""));
            let there = if path.is_empty() {
                page.to_path_buf()
            } else {
                page.parent().unwrap().join(path)
            };
            if !there.exists() {
                wrong.push(format!("{}: no file {target}", at(page, n + 1)));
            } else if !part.is_empty()
                && path.ends_with(".md") | path.is_empty()
                && !headings(&std::fs::read_to_string(&there).unwrap()).contains(&part.to_string())
            {
                wrong.push(format!(
                    "{}: no heading for #{part} in {target}",
                    at(page, n + 1)
                ));
            }
        }
    }
}

/// What changed, the guides, the framework's files and the tests' folders are
/// listed nowhere by hand: each says its own line, and tools/lists.py makes the
/// lists, so two pull requests that each add one never meet.
#[test]
fn every_list_is_made_from_its_files() {
    let mut wrong = Vec::new();
    let names = |dir: &str, end: &str| -> Vec<(String, String)> {
        let mut out: Vec<(String, String)> = std::fs::read_dir(repo().join(dir))
            .unwrap()
            .map(|e| e.unwrap())
            .filter(|e| {
                let name = e.file_name().to_string_lossy().into_owned();
                name.ends_with(end) && name != "README.md" && name != "CLAUDE.md"
            })
            .map(|e| {
                let name = e.file_name().to_string_lossy().into_owned();
                let text = std::fs::read_to_string(e.path()).unwrap_or_default();
                (format!("{dir}/{name}"), text)
            })
            .collect();
        out.sort();
        out
    };
    if repo().join("docs/changed.md").exists() {
        wrong.push(
            "docs/changed.md: a change is a file of its own in docs/changed/ (docs/CLAUDE.md)"
                .to_string(),
        );
    }
    for (name, text) in names("docs/changed", "") {
        // 2026-12-24-1850-a-save-is-changed-wherever-its-player-is.md
        let file = name.rsplit('/').next().unwrap();
        let shape = "dddd-dd-dd-dddd-";
        let named = file.len() > shape.len()
            && file.ends_with(".md")
            && shape.bytes().zip(file.bytes()).all(|(s, b)| match s {
                b'd' => b.is_ascii_digit(),
                _ => b == s,
            });
        if !named {
            wrong.push(format!(
                "{name}: name it YYYY-MM-DD-HHMM-a-few-words.md, the UTC time it was written"
            ));
        }
        if !text.starts_with("# ") || text.contains("\n## ") {
            wrong.push(format!(
                "{name}: one entry, under one heading, `# What changed`"
            ));
        }
    }
    for (name, text) in names("docs/guides", ".md") {
        let top: Vec<&str> = text.lines().skip(1).take(5).collect();
        let says = matches!(top.as_slice(), ["", guide, job, luau, "-->"]
            if guide.strip_prefix("<!-- guide ").is_some_and(|n| n.parse::<u32>().is_ok())
                && job.starts_with("job: ")
                && luau.starts_with("luau: "));
        if !says {
            wrong.push(format!(
                "{name}: its line in the list goes under its title, as docs/CLAUDE.md shows"
            ));
        }
    }
    for (name, text) in names("framework", ".rivet") {
        if !text.starts_with("-- ") {
            wrong.push(format!("{name}: its first lines say what it gives"));
        }
    }
    for readme in [
        "docs/changed/README.md",
        "docs/guides/README.md",
        "framework/README.md",
        "tests/CLAUDE.md",
    ] {
        let text = std::fs::read_to_string(repo().join(readme)).unwrap();
        let lists = text.lines().filter(|l| l.ends_with("<!-- list -->"));
        if lists.count() != 1 {
            wrong.push(format!(
                "{readme}: one line ends with <!-- list -->, where tools/lists.py puts the list"
            ));
        }
    }
    for entry in std::fs::read_dir(repo().join("tests")).unwrap() {
        let path = entry.unwrap().path();
        if path.is_dir() && !path.join("README.md").exists() {
            wrong.push(format!(
                "{}: its README.md says what it holds",
                path.strip_prefix(repo()).unwrap().display()
            ));
        }
    }
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}

/// docs/today.md shows every form there is, so each part of language.md's Built
/// has its place there.
#[test]
fn every_form_has_its_place_in_what_rivet_has_today() {
    let docs = Path::new(env!("CARGO_MANIFEST_DIR")).join("../docs");
    let today = std::fs::read_to_string(docs.join("today.md")).unwrap();
    let forms = std::fs::read_to_string(docs.join("../language.md")).unwrap();
    let from = forms.find("\n## Built\n").unwrap();
    let to = forms.find("\n## Planned\n").unwrap();
    let missing: Vec<String> = headings(&forms[from..to])
        .into_iter()
        .filter(|h| h != "built" && !today.contains(&format!("(../language.md#{h})")))
        .collect();
    assert!(
        missing.is_empty(),
        "docs/today.md shows every form as a few lines of code: add an entry for each of these \
         parts of language.md, and a link to it as (../language.md#name): {missing:?}"
    );
}

/// The ids GitHub gives a page's headings, which the site gives them too:
/// lower case, the marks gone, a space a `-`, and `-1` on a second of one.
fn headings(text: &str) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    let mut code = false;
    for line in text.lines() {
        if line.starts_with("```") {
            code = !code;
        }
        let Some(words) = line.trim_start_matches('#').strip_prefix(' ') else {
            continue;
        };
        if code || !line.starts_with("##") {
            continue;
        }
        let mut plain = String::new();
        let mut rest = words;
        // A link's words stay, its address goes.
        while let Some(open) = rest.find('[') {
            match rest[open..].find("](").zip(rest[open..].find(')')) {
                Some((mid, end)) if mid < end => {
                    plain.push_str(&rest[..open]);
                    plain.push_str(&rest[open + 1..open + mid]);
                    rest = &rest[open + end + 1..];
                }
                _ => break,
            }
        }
        plain.push_str(rest);
        let id: String = plain
            .replace("**", "")
            .to_lowercase()
            .chars()
            .filter(|c| c.is_alphanumeric() || matches!(c, ' ' | '_' | '-'))
            .collect::<String>()
            .trim()
            .replace(' ', "-");
        let same = out
            .iter()
            .filter(|o| {
                **o == id
                    || o.starts_with(&format!("{id}-")) && o[id.len() + 1..].parse::<u32>().is_ok()
            })
            .count();
        out.push(if same == 0 {
            id
        } else {
            format!("{id}-{same}")
        });
    }
    out
}

/// The commands' reference has a section for every command `rivet` takes,
/// and none it doesn't.
#[test]
fn every_command_has_its_section() {
    let usage = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .output()
        .expect("rivet runs");
    let usage = String::from_utf8_lossy(&usage.stdout).into_owned()
        + &String::from_utf8_lossy(&usage.stderr);
    let mut commands: Vec<String> = usage
        .lines()
        .filter_map(|l| l.trim_start().strip_prefix("rivet "))
        .filter_map(|l| l.split_whitespace().next())
        .map(str::to_string)
        .collect();
    commands.sort();
    commands.dedup();
    assert!(commands.len() > 15, "rivet lists its commands: {usage}");
    let page = std::fs::read_to_string(repo().join("docs/reference/commands.md")).unwrap();
    let mut documented: Vec<String> = page
        .lines()
        .filter_map(|l| l.strip_prefix("### `rivet "))
        .filter_map(|l| l.split(['`', ' ']).next())
        .map(str::to_string)
        .collect();
    documented.sort();
    assert_eq!(
        documented, commands,
        "docs/reference/commands.md has a `### `rivet <command>` section for each command rivet's usage lists"
    );
}

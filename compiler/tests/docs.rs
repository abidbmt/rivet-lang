//! Anvil's documentation, `docs/`, is true: every sample compiles, in anvil
//! fmt's layout, and what a page says a sample prints, fails with or reports
//! is what Anvil prints, fails with and reports today.
//!
//! How a page's code blocks are read (docs/README.md says the same for
//! writers):
//!
//! - ```` ```anvil ```` adds to the page's program, which starts empty; every
//!   block of a page is one program, as language.md's are. A block whose
//!   first line is `-- name.av` is that file of the program; the rest is
//!   `main.av`. The program compiles at -O0 and -O1 after each block,
//!   and once whole gives no warning but a name nothing uses, since a page
//!   shows a piece of a game.
//! - ```` ```anvil,new ```` starts a new program with this block.
//! - ```` ```anvil,fails ```` is a program of its own that must fail; the
//!   ```` ```text ```` block after it is the errors, exactly.
//! - ```` ```anvil,warns ```` is a program of its own that compiles with
//!   warnings; the ```` ```text ```` block after it is the warnings, exactly.
//! - ```` ```anvil,starter ```` is the game `anvil new` writes, exactly.
//! - ```` ```anvil,kits ```` gives the program tests/cases/kits' packages,
//!   `use signal` among them.
//! - A ```` ```text ```` block right after a ```` ```anvil ```` block that
//!   starts `$ anvil run <file>`, `$ anvil test <folder>`, `$ anvil story
//!   <folder>`, `$ anvil doc <folder>` or `$ anvil check
//!   <folder>` is checked: the program, as it is after that block, is
//!   written there and the command run; the rest of the block is what it
//!   prints.
//! - A ```` ```text ```` block that starts `$ anvil explain` is checked
//!   anywhere: the rest of the block is what it prints.
//! - ```` ```luau ```` blocks compile with Luau's own compiler. One whose
//!   first line is `-- place/ReplicatedStorage/Pets.luau` is that file of
//!   the game's place/ folder, for the next ```` ```anvil ```` block's
//!   program and those after it, which read it with `use "@game/..."`.
//! - A link to a file of the repository goes to one that is there.
//!
//! `ANVIL_ACCEPT=1` writes each block of what Anvil says again as Anvil
//! says it today; read the diff. `ANVIL_DOCS=tour/03` checks only the pages
//! whose path holds it.
//!
//! docs/style.md is the style thread's, and checks its own samples.

use std::path::{Path, PathBuf};
use std::process::Command;

use anvil::lints::Lint;
use anvil::optimize::Level;
use anvil::source::SourceFile;
use anvil::syntax::format::format;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn luau_home() -> PathBuf {
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    std::env::var_os("ANVIL_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/anvil-luau")
        })
        .join(version.trim())
        .join("build")
}

fn luau_binary() -> PathBuf {
    if let Some(p) = std::env::var_os("ANVIL_LUAU") {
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
    // ANVIL_DOCS=tour/03 checks only the pages whose path holds it.
    if let Some(only) = std::env::var_os("ANVIL_DOCS") {
        let only = only.to_string_lossy().into_owned();
        out.retain(|p| p.to_string_lossy().contains(&only));
        return out;
    }
    assert!(out.len() > 10, "the docs have their pages");
    out
}

/// One fenced block of a page.
struct Block {
    /// The words after the fence: `anvil`, then any flags.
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

/// A program of a page: its files, `main.av` last.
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
            .filter(|n| n.ends_with(".av") && !n.contains(' '));
        let (name, body) = match name {
            Some(n) => {
                lines.next();
                (n.to_string(), lines.map(|l| format!("{l}\n")).collect())
            }
            None => ("main.av".to_string(), text.to_string()),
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
        // main.av last, as a game runs it.
        self.files.sort_by_key(|(n, _)| (n == "main.av", n.clone()));
    }

    fn source(&self) -> SourceFile {
        let mut file = self.files();
        if self.kits {
            let kits = repo().join("tests/cases/kits");
            let installed = anvil::packages::installed(&kits).unwrap();
            file.packages = anvil::project::luau_packages(&installed).unwrap();
        }
        if !self.place.is_empty() {
            let dir = std::env::temp_dir().join(format!("anvil-docs-place-{}", std::process::id()));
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

    /// As a game's folder is read, so `use anvil.note` reads Anvil's
    /// framework.
    fn files(&self) -> SourceFile {
        // A page may show a file before main.av, which is then empty.
        let mut files = self.files.clone();
        if !files.iter().any(|(n, _)| n == "main.av") {
            files.push(("main.av".to_string(), String::new()));
        }
        // An Anvil package's files, and Luau packages, are read as
        // language.md's are, in order.
        if self.kits || files.iter().any(|(n, _)| n.starts_with("packages/")) {
            return SourceFile::join(files);
        }
        match anvil::project::load_files(files) {
            Ok(f) => f,
            Err(anvil::project::LoadError::At { file, text, diag }) => {
                panic!("{}", diag.render(&SourceFile::new(file, text)))
            }
            Err(anvil::project::LoadError::Io(e)) => panic!("{e}"),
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

/// What `anvil check` says of a `fails` sample, its errors, or of a `warns`
/// one, its warnings.
fn what_anvil_says(file: &SourceFile, fails: bool) -> String {
    match anvil::compile_sides(file, Level::O1) {
        Ok(_) if fails => "it compiles\n".to_string(),
        Ok(s) => anvil::diag::render_all(&s.warnings, file),
        Err(d) => anvil::diag::render_all(&d, file),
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
        if let Err(d) = anvil::compile_sides(&file, level) {
            return Err(format!(
                "{}: the page's program doesn't compile at {}:\n{}",
                at(page, line),
                level.name(),
                anvil::diag::render_all(&d, &file)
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
    let Ok(sides) = anvil::compile_sides(&file, Level::O1) else {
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
        anvil::diag::render_all(&warned, &file)
    ))
}

/// What one of `anvil run`, `test`, `story`, `check` or `doc` prints for the program,
/// written where the command names it; or what `anvil explain` prints, which
/// needs no program.
fn command(program: &Program, said: &str, scratch: &Path) -> Result<String, String> {
    let words: Vec<&str> = said.split_whitespace().collect();
    let (verb, rest) = match words.as_slice() {
        ["$", "anvil", verb, rest @ ..] => (*verb, rest),
        _ => return Err(format!("not an anvil command: {said}")),
    };
    let target = rest.iter().find(|w| !w.starts_with('-'));
    let dir = match (verb, target) {
        ("explain", _) => None,
        ("run", Some(t)) => {
            assert!(t.ends_with("main.av") && program.files.len() == 1);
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
    let out = Command::new(env!("CARGO_BIN_EXE_anvil"))
        .args(&words[2..])
        .current_dir(scratch)
        .env("ANVIL_LUAU", luau_binary())
        .output()
        .map_err(|e| e.to_string())?;
    Ok(String::from_utf8_lossy(&out.stdout).replace("\r\n", "\n")
        + &String::from_utf8_lossy(&out.stderr).replace("\r\n", "\n"))
}

#[test]
fn every_sample_in_the_docs_is_true() {
    let scratch = std::env::temp_dir().join(format!("anvil-docs-{}", std::process::id()));
    let mut wrong = Vec::new();
    let mut anvil_blocks = 0;
    let accept = std::env::var_os("ANVIL_ACCEPT").is_some();
    for page in pages() {
        let text = std::fs::read_to_string(&page).unwrap();
        let all = blocks(&text);
        // With ANVIL_ACCEPT=1, a block of what Anvil says that is wrong is
        // written again as Anvil says it: (the block's fence line, the text).
        let mut fixes: Vec<(usize, String)> = Vec::new();
        let mut program = Program::default();
        // place/ files shown before the program that reads them starts.
        let mut place: Vec<(String, String)> = Vec::new();
        let mut i = 0;
        while i < all.len() {
            let b = &all[i];
            let next = all.get(i + 1);
            let lang = b.info.first().map(String::as_str).unwrap_or("");
            let flags: Vec<&str> = b.info.iter().skip(1).map(String::as_str).collect();
            i += 1;
            // `anvil explain` needs no program, so it is checked anywhere.
            if lang == "text" && b.text.starts_with("$ anvil explain") {
                let (said, expected) = b.text.split_once('\n').unwrap_or((&b.text, ""));
                match command(&program, said, &scratch) {
                    Ok(out) if out == expected => {}
                    Ok(out) if accept => fixes.push((b.line, format!("{said}\n{out}"))),
                    Ok(out) => wrong.push(format!(
                        "{}: `{said}` prints\n{out}and the page says\n{expected}",
                        at(&page, b.line)
                    )),
                    Err(e) => wrong.push(format!("{}: {e}", at(&page, b.line))),
                }
                continue;
            }
            if lang == "luau" {
                let file = scratch.join("sample.luau");
                std::fs::create_dir_all(&scratch).unwrap();
                std::fs::write(&file, &b.text).unwrap();
                let run = Command::new(luau_compile())
                    .arg("--null")
                    .arg(&file)
                    .output()
                    .unwrap();
                if !run.status.success() {
                    wrong.push(format!(
                        "{}: this Luau doesn't compile:\n{}{}",
                        at(&page, b.line),
                        String::from_utf8_lossy(&run.stdout),
                        String::from_utf8_lossy(&run.stderr)
                    ));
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
            if lang != "anvil" {
                continue;
            }
            anvil_blocks += 1;
            if anvil::syntax::parse(&b.text).is_ok() {
                match format(&b.text) {
                    Ok(laid) if laid != b.text => wrong.push(format!(
                        "{}: not in anvil fmt's layout; it would be:\n{laid}",
                        at(&page, b.line)
                    )),
                    _ => {}
                }
            }
            let alone = flags.iter().any(|f| matches!(*f, "fails" | "warns"));
            if alone {
                // Read as `anvil check` reads a game of one main.av, with
                // Anvil's framework.
                let loaded =
                    anvil::project::load_files(vec![("main.av".to_string(), b.text.clone())]);
                let expected = match next {
                    Some(n) if n.info.first().map(String::as_str) == Some("text") => {
                        i += 1;
                        n.text.clone()
                    }
                    _ => {
                        wrong.push(format!(
                            "{}: a `fails` or `warns` block is followed by a ```text block of what Anvil says",
                            at(&page, b.line)
                        ));
                        continue;
                    }
                };
                let said = match loaded {
                    Err(anvil::project::LoadError::At { file, text, diag }) => {
                        diag.render(&SourceFile::new(file, text))
                    }
                    Err(anvil::project::LoadError::Io(e)) => panic!("{e}"),
                    Ok(file) => what_anvil_says(&file, flags.contains(&"fails")),
                };
                if said == "it compiles\n" {
                    wrong.push(format!("{}: a `fails` sample compiles", at(&page, b.line)));
                } else if said != expected && accept {
                    fixes.push((all[i - 1].line, said));
                } else if said != expected {
                    wrong.push(format!(
                        "{}: Anvil says\n{said}and the page says\n{expected}",
                        at(&page, b.line)
                    ));
                }
                continue;
            }
            if flags.iter().any(|f| matches!(*f, "new" | "starter"))
                && let Err(e) = clean(&program, &page, b.line)
            {
                wrong.push(e);
            }
            if flags.contains(&"starter") {
                if b.text != anvil::setup::STARTS[0].files[0].1 {
                    wrong.push(format!(
                        "{}: this is not the game `anvil new` writes (starters/pad/main.av)",
                        at(&page, b.line)
                    ));
                }
                program = Program::default();
            }
            if flags.contains(&"new") {
                program = Program::default();
            }
            if flags.contains(&"kits") {
                program.kits = true;
            }
            if let Some(f) = flags
                .iter()
                .find(|f| !matches!(**f, "new" | "starter" | "fails" | "warns" | "kits"))
            {
                wrong.push(format!("{}: no flag `{f}`", at(&page, b.line)));
            }
            program.place.append(&mut place);
            program.add(&b.text);
            if let Err(e) = compiles(&program, &page, b.line) {
                wrong.push(e);
                continue;
            }
            // The commands right after it, one block each, are run in turn.
            while let Some(n) = all.get(i)
                && n.info.first().map(String::as_str) == Some("text")
                && [
                    "$ anvil run ",
                    "$ anvil test ",
                    "$ anvil story ",
                    "$ anvil check ",
                    "$ anvil doc ",
                ]
                    .iter()
                    .any(|c| n.text.starts_with(c))
                // A line `...` marks an excerpt of another program's run.
                && !n.text.lines().any(|l| l == "...")
            {
                i += 1;
                let (said, expected) = n.text.split_once('\n').unwrap();
                match command(&program, said, &scratch) {
                    Ok(out) if out == expected => {}
                    Ok(out) if accept => fixes.push((n.line, format!("{said}\n{out}"))),
                    Ok(out) => wrong.push(format!(
                        "{}: `{said}` prints\n{out}and the page says\n{expected}",
                        at(&page, n.line)
                    )),
                    Err(e) => wrong.push(format!("{}: {e}", at(&page, n.line))),
                }
            }
        }
        if let Err(e) = clean(&program, &page, text.lines().count()) {
            wrong.push(e);
        }
        links(&page, &text, &mut wrong);
        if !fixes.is_empty() {
            std::fs::write(&page, fixed(&text, &fixes)).unwrap();
        }
    }
    let _ = std::fs::remove_dir_all(&scratch);
    assert!(
        anvil_blocks > 100 || std::env::var_os("ANVIL_DOCS").is_some(),
        "the docs have their samples"
    );
    assert!(wrong.is_empty(), "{}", wrong.join("\n\n"));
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

/// The commands' reference has a section for every command `anvil` takes,
/// and none it doesn't.
#[test]
fn every_command_has_its_section() {
    let usage = Command::new(env!("CARGO_BIN_EXE_anvil"))
        .output()
        .expect("anvil runs");
    let usage = String::from_utf8_lossy(&usage.stdout).into_owned()
        + &String::from_utf8_lossy(&usage.stderr);
    let mut commands: Vec<String> = usage
        .lines()
        .filter_map(|l| l.trim_start().strip_prefix("anvil "))
        .filter_map(|l| l.split_whitespace().next())
        .map(str::to_string)
        .collect();
    commands.sort();
    commands.dedup();
    assert!(commands.len() > 15, "anvil lists its commands: {usage}");
    let page = std::fs::read_to_string(repo().join("docs/reference/commands.md")).unwrap();
    let mut documented: Vec<String> = page
        .lines()
        .filter_map(|l| l.strip_prefix("### `anvil "))
        .filter_map(|l| l.split(['`', ' ']).next())
        .map(str::to_string)
        .collect();
    documented.sort();
    assert_eq!(
        documented, commands,
        "docs/reference/commands.md has a `### `anvil <command>` section for each command anvil's usage lists"
    );
}

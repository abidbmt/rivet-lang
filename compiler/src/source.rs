//! Source files and spans. A span is two byte offsets into one file; lines and
//! columns are worked out only when a message is printed.

#[derive(Clone, Copy, Debug, PartialEq, Eq, Default)]
pub struct Span {
    pub start: u32,
    pub end: u32,
}

impl Span {
    pub fn new(start: usize, end: usize) -> Span {
        Span {
            start: start as u32,
            end: end as u32,
        }
    }

    pub fn to(self, other: Span) -> Span {
        Span {
            start: self.start.min(other.start),
            end: self.end.max(other.end),
        }
    }

    pub fn holds(self, other: Span) -> bool {
        self.start <= other.start && other.end <= self.end
    }
}

pub struct SourceFile {
    /// The name errors use, such as `main.rivet`; for a project of several
    /// files, the project's main file.
    pub name: String,
    /// The text of every file, one after another, in the order they run.
    pub text: String,
    line_starts: Vec<u32>,
    /// The files in `text`, in order. A single file is one part.
    pub parts: Vec<Part>,
    /// The Luau packages the game uses (`packages`), which add to Roblox's
    /// API while it compiles; none for a file alone.
    pub packages: Option<std::sync::Arc<crate::roblox::Packages>>,
    /// What the names of packages stand for in the game's files (`""`) and
    /// in each Rivet package's, by its folder; empty for a file alone.
    pub scopes: std::collections::HashMap<
        String,
        std::collections::HashMap<String, crate::packages::Named>,
    >,
    /// The ids of the game's developer products in the game products.lock
    /// names, by the name players see (`products`); empty for a file alone.
    pub products: std::collections::HashMap<String, u64>,
    /// The content id on Roblox of each file an asset struct's `@file` names,
    /// by its path in the game, from `assets.lock` (`crate::assets::ids`).
    pub assets: std::collections::HashMap<String, String>,
    /// The files those name, read, with whose each is and the game's limits
    /// (`crate::assets::found`); `None` for a file alone.
    pub found: Option<std::sync::Arc<crate::assets::found::Found>>,
    /// For `rivet dev`'s build alone, which goes to Studio: the folder under
    /// Studio's content folder that holds the game's files no `assets.lock`
    /// id is kept for yet, `rivet/<game>`. Each such `@file` is then
    /// `rbxasset://rivet/<game>/<path>`, which `rivet dev` copies there; in
    /// any other build it is empty.
    pub in_studio: Option<String>,
    /// Whether its named numbers can change while it runs, as in `rivet
    /// dev`'s build: a place made with `rivet place --sliders`.
    pub sliders: bool,
    /// The data stores the game's saves.lock names, each with the saved
    /// struct that kept its saves there (`crate::saves`); `None` for a file
    /// alone, or a game with no lock.
    pub saves: Option<Vec<(String, String)>>,
    /// The game's folder, whose `place/` holds the Luau modules a `use
    /// "@game/..." as x` reads the types of; `None` for a file alone.
    pub dir: Option<std::path::PathBuf>,
    /// Those packages and the Luau modules of the place the files use
    /// (`api`), worked out once.
    api: std::sync::OnceLock<Option<std::sync::Arc<crate::roblox::Packages>>>,
}

/// One file of a project inside a `SourceFile`'s text.
#[derive(Clone, Debug)]
pub struct Part {
    /// Its name in errors and line maps: `main.rivet`, `shared/look.rivet`.
    pub name: String,
    /// Its name after `use`: `main`, `shared.look`; for a file of a Rivet
    /// package, the package's name first: `shapes` for its `lib.rivet`,
    /// `shapes.geo` for `geo.rivet`.
    pub module: String,
    /// What the file's own `use`s start from: nothing for the game's files,
    /// `shapes.` for a file of the package `shapes`, whose `use geo` reads
    /// its own `geo.rivet`.
    pub root: String,
    /// What the names of packages stand for in this file: the game's, or
    /// its Rivet package's own (`packages::Installed::scopes`). Empty for a
    /// file alone, where names are as written.
    pub scope: std::sync::Arc<std::collections::HashMap<String, crate::packages::Named>>,
    /// Its first byte in the text.
    pub start: u32,
    /// How many lines of the text come before it.
    pub lines_before: u32,
}

/// The Rivet package a file belongs to, by its path in the game:
/// `packages/shapes/geo.rivet` is the package `shapes`'s.
pub fn package_of(name: &str) -> Option<&str> {
    let rest = name.strip_prefix("packages/")?;
    Some(rest.split('/').next().unwrap_or(rest))
}

/// Whether two files, by their paths in the game, share what is `@private`:
/// a file and itself, two of the framework, two of one package.
pub fn together(a: &str, b: &str) -> bool {
    a == b
        || crate::framework::owns(a) && crate::framework::owns(b)
        || package_of(a).is_some() && package_of(a) == package_of(b)
}

/// A file's name after `use`, by its path in the game.
pub fn module_of(name: &str) -> String {
    let plain = name.trim_end_matches(".rivet");
    match package_of(name) {
        Some(p) => {
            let rest = &plain["packages/".len() + p.len()..];
            match rest.trim_start_matches('/') {
                "lib" => p.to_string(),
                r => format!("{p}.{}", r.replace('/', ".")),
            }
        }
        None => plain.replace('/', "."),
    }
}

fn line_starts(text: &str) -> Vec<u32> {
    let ends = text.bytes().enumerate().filter(|(_, b)| *b == b'\n');
    std::iter::once(0)
        .chain(ends.map(|(i, _)| i as u32 + 1))
        .collect()
}

impl SourceFile {
    /// What adds to Roblox's API while this compiles: its Luau packages, and
    /// the Luau modules of the place its files use (`crate::modules`).
    pub fn api(&self) -> Option<std::sync::Arc<crate::roblox::Packages>> {
        self.api
            .get_or_init(|| crate::modules::api_of(self))
            .clone()
    }

    /// The text of the file at `i` of `parts`.
    pub fn text_of(&self, i: usize) -> &str {
        let end = self.parts.get(i + 1).map(|p| p.start as usize);
        &self.text[self.parts[i].start as usize..end.unwrap_or(self.text.len())]
    }

    pub fn new(name: impl Into<String>, text: impl Into<String>) -> SourceFile {
        let text = text.into();
        let line_starts = line_starts(&text);
        let name: String = name.into();
        let module = name.trim_end_matches(".rivet").replace('/', ".");
        SourceFile {
            parts: vec![Part {
                name: name.clone(),
                module,
                root: String::new(),
                scope: Default::default(),
                start: 0,
                lines_before: 0,
            }],
            name,
            text,
            line_starts,
            packages: None,
            scopes: std::collections::HashMap::new(),
            products: std::collections::HashMap::new(),
            assets: std::collections::HashMap::new(),
            found: None,
            in_studio: None,
            sliders: false,
            saves: None,
            dir: None,
            api: std::sync::OnceLock::new(),
        }
    }

    /// One file, compiled alone: with the framework's files it uses before
    /// it, those a game reads without `use` too when it names what they give
    /// (`every`, `Players.playing()`, `pad.players()`), as a game's files
    /// have them.
    pub fn alone(name: impl Into<String>, text: impl Into<String>) -> SourceFile {
        use crate::framework::{FILES, GIVEN};
        /// Puts what `text` uses into `out`, each file after those it uses.
        fn used(text: &str, seen: &mut Vec<String>, out: &mut Vec<(String, String)>) {
            for u in crate::project::uses_of(text).unwrap_or_default() {
                if let Some((f, t)) = FILES.iter().find(|(f, _)| *f == u.file)
                    && !seen.contains(&u.file)
                {
                    seen.push(u.file);
                    used(t, seen, out);
                    out.push((f.to_string(), t.to_string()));
                }
            }
        }
        let (name, text) = (name.into(), text.into());
        let mut files = Vec::new();
        used(&text, &mut Vec::new(), &mut files);
        if files.is_empty() {
            return SourceFile::new(name, text);
        }
        files.sort_by_key(|(f, _)| GIVEN.iter().position(|g| g == f).unwrap_or(GIVEN.len()));
        files.push((name, text));
        SourceFile::join(files)
    }

    /// The files of a project as one text, in the order given, which is the
    /// order they run. Each file is `(name, text)`; the first names the whole.
    pub fn join(files: Vec<(String, String)>) -> SourceFile {
        let mut text = String::new();
        let mut parts = Vec::new();
        let mut lines_before = 0;
        for (name, t) in &files {
            parts.push(Part {
                name: name.clone(),
                module: module_of(name),
                root: package_of(name)
                    .map(|p| format!("{p}."))
                    .unwrap_or_default(),
                scope: Default::default(),
                start: text.len() as u32,
                lines_before,
            });
            text.push_str(t);
            if !t.ends_with('\n') {
                text.push('\n');
                lines_before += 1;
            }
            lines_before += t.bytes().filter(|&b| b == b'\n').count() as u32;
        }
        let name = files.last().map_or(String::new(), |f| f.0.clone());
        let mut file = SourceFile::new(name, text);
        file.parts = parts;
        file
    }

    /// Puts a part's text back as it was written, where `long` bytes of one
    /// repaired stand for it (`crate::editor::repair`).
    pub fn as_written(&mut self, part: usize, long: usize, text: &str) {
        let from = self.parts[part].start as usize;
        let mut text = text.to_string();
        if text.len() < long {
            text.push('\n');
        }
        self.text.replace_range(from..from + long, &text);
        self.line_starts = line_starts(&self.text);
    }

    /// The index of the part, the file, that holds a byte offset.
    pub fn part_at(&self, offset: u32) -> usize {
        match self.parts.binary_search_by_key(&offset, |p| p.start) {
            Ok(i) => i,
            Err(i) => i.saturating_sub(1),
        }
    }

    /// The 1-based line and column of a byte offset, in its own file. Columns
    /// count characters.
    pub fn line_col(&self, offset: u32) -> (u32, u32) {
        let line = self.text_line(offset);
        let start = self.line_starts[line as usize - 1] as usize;
        let end = (offset as usize).min(self.text.len());
        let col = self.text[start..end].chars().count() as u32 + 1;
        (line - self.parts[self.part_at(offset)].lines_before, col)
    }

    /// The 1-based line of a byte offset in its own file.
    pub fn line(&self, offset: u32) -> u32 {
        self.line_col(offset).0
    }

    /// The 1-based line of a byte offset in the whole text, as line maps keep
    /// it: `LineMap` turns it back into a file and a line.
    pub fn text_line(&self, offset: u32) -> u32 {
        let line = match self.line_starts.binary_search(&offset) {
            Ok(i) => i,
            Err(i) => i - 1,
        };
        line as u32 + 1
    }

    /// The text of the line that holds a byte offset, without its line break.
    pub fn line_text_at(&self, offset: u32) -> &str {
        self.line_text(self.text_line(offset))
    }

    /// The text of a 1-based line of the whole text, without its line break.
    pub fn line_text(&self, line: u32) -> &str {
        let i = (line - 1) as usize;
        let start = self.line_starts[i] as usize;
        let end = self
            .line_starts
            .get(i + 1)
            .map_or(self.text.len(), |&e| e as usize);
        self.text[start..end].trim_end_matches(['\n', '\r'])
    }
}

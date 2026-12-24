//! What a game and Rivet's framework declare, shown as it is written:
//! defaults, each field's comment, a function's marks. It is read from the
//! text alone, so it answers in a game with an error, and for a part of the
//! framework no file uses yet.

use super::{comment_at, made, summary};
use crate::editor::analysis::lex_lenient;
use crate::editor::outline::{Item, Kind, outline};
use crate::framework;
use crate::source::module_of;

/// The guides and the framework's own pages, by their paths in Rivet's
/// repository, as comments name them (`build.rs`).
pub const PAGES: &[(&str, &str)] = include!(concat!(env!("OUT_DIR"), "/pages.rs"));

/// A line of one of our games for each struct the framework gives.
const MADE: &str = include_str!(concat!(env!("OUT_DIR"), "/made.txt"));

/// One file, and what it declares.
pub struct File {
    pub name: String,
    pub text: String,
    pub items: Vec<Item>,
}

impl File {
    pub fn new(name: String, text: String) -> File {
        let items = outline(&text, &lex_lenient(&text));
        File { name, text, items }
    }

    /// Whether it is one of the framework's.
    pub fn ours(&self) -> bool {
        framework::owns(&self.name)
    }

    /// What it declares at its top, those of a `client { }` among them. Of
    /// the framework's, all that a game can name.
    pub fn top(&self, all: bool) -> Vec<&Item> {
        let mut out = Vec::new();
        for i in &self.items {
            match i.kind {
                Kind::Namespace if i.name == "client" && i.detail.is_empty() => {
                    out.extend(&i.children)
                }
                Kind::Event => {}
                Kind::Function if i.name.starts_with("test \"") => {}
                _ => out.push(i),
            }
        }
        if !all && self.ours() {
            out.retain(|i| i.detail == "impl" || self.head(i).starts_with("pub "));
        }
        out
    }

    fn at(&self, from: usize, to: usize) -> &str {
        &self.text[from..to]
    }

    /// Where a declaration starts, its comment included.
    fn start(&self, i: &Item) -> usize {
        let mut start = self.line_start(i.span.start as usize);
        while start > 0 {
            let above = self.line_start(start - 1);
            if !self.at(above, start).trim_start().starts_with("--") {
                break;
            }
            start = above;
        }
        start
    }

    /// Where a declaration ends, a comment at the end of its line included.
    fn end(&self, i: &Item) -> usize {
        let end = i.span.end as usize;
        let line = self.text[end..].split('\n').next().unwrap_or("");
        if line.trim_start().starts_with("--") {
            end + line.len()
        } else {
            end
        }
    }

    fn line_start(&self, at: usize) -> usize {
        self.text[..at].rfind('\n').map_or(0, |i| i + 1)
    }

    fn line(&self, i: &Item) -> usize {
        self.text[..i.name_span.start as usize]
            .matches('\n')
            .count()
            + 1
    }

    /// Whether a field or a method stands under the line of its struct that
    /// says that only the struct itself uses what follows, the fields or the
    /// methods.
    pub fn own(&self, of: &Item, child: &Item) -> bool {
        self.ours() && {
            let first = of
                .children
                .iter()
                .find(|c| (c.kind == Kind::Method) == (child.kind == Kind::Method))
                .map_or(0, |c| self.start(c));
            let from = match child.kind {
                Kind::Method => first,
                _ => of.span.start as usize,
            };
            self.at(from, self.start(child).max(from)).contains(OWN)
        }
    }

    /// Its first line without its marks, up to its body:
    /// `pub fn eased(share: number) -> number`.
    pub fn head(&self, i: &Item) -> String {
        let name_end = i.name_span.end as usize;
        let mut from = i.span.start as usize;
        while self.text[from..name_end].starts_with('@') {
            match self.text[from..name_end].find('\n') {
                Some(n) => {
                    from += n;
                    from += self.text[from..].len() - self.text[from..].trim_start().len();
                }
                None => break,
            }
        }
        let to = match i.kind {
            Kind::Function | Kind::Method => {
                let rest = &self.text[name_end..];
                name_end + (rest.len() - rest.trim_start().len()) + i.detail.len()
            }
            Kind::Struct | Kind::Enum | Kind::Interface | Kind::Namespace => {
                let rest = &self.text[name_end..i.span.end as usize];
                name_end + rest.find('{').unwrap_or(rest.len())
            }
            _ => i.span.end as usize,
        };
        self.text[from..to.max(name_end)].trim_end().to_string()
    }

    pub fn doc(&self, i: &Item) -> Option<String> {
        comment_at(&self.text, i.name_span.start as usize)
    }

    /// The comment the file starts with, its `-- ` taken off.
    pub fn opening(&self) -> String {
        let mut out = String::new();
        for line in self.text.lines() {
            let Some(said) = line.strip_prefix("--") else {
                break;
            };
            out.push_str(said.strip_prefix(' ').unwrap_or(said).trim_end());
            out.push('\n');
        }
        // Right above a declaration, it is that one's.
        let after = self.text[..].lines().nth(out.lines().count());
        if !self.ours() && after.is_some_and(|l| !l.trim().is_empty()) {
            return String::new();
        }
        out
    }

    /// The first sentence of what it is for.
    pub fn purpose(&self) -> String {
        let said = self.opening();
        let first = said.split("\n\n").next().unwrap_or("").replace('\n', " ");
        summary(first.trim()).to_string()
    }
}

/// A thing found: its file, and from the file's top the way to it.
pub struct Found<'a> {
    pub file: &'a File,
    pub way: Vec<&'a Item>,
}

impl Found<'_> {
    /// Its name as `rivet doc` finds it.
    pub fn name(&self) -> String {
        let mut out = module_of(&self.file.name);
        for i in &self.way {
            out.push('.');
            out.push_str(&i.name);
        }
        out
    }
}

/// What `name` names in these files, as far as `all` lets it: the public
/// names of the framework, or every one.
pub fn find<'a>(files: &'a [File], name: &str, all: bool) -> Vec<Found<'a>> {
    let steps: Vec<&str> = name.split('.').collect();
    let mut out = Vec::new();
    for file in files {
        // `melee.Paces` and `rivet.melee.Paces`, for one of the framework's.
        let module = module_of(&file.name);
        for own in [Some(module.as_str()), module.strip_prefix("rivet.")] {
            let Some(own) = own else { continue };
            let n = own.split('.').count();
            if steps.len() > n && steps[..n].join(".") == own {
                // Its file is named, so what it keeps to itself is meant too.
                out.extend(within(file, &steps[n..], true));
            }
        }
        out.extend(within(file, &steps, all));
    }
    out
}

/// The files with this name: `rivet.melee`, `melee`, `shared.look`.
pub fn files_named<'a>(files: &'a [File], name: &str) -> Vec<&'a File> {
    let named = |f: &&File| {
        let module = module_of(&f.name);
        module == name || (f.ours() && module.strip_prefix("rivet.") == Some(name))
    };
    files.iter().filter(named).collect()
}

fn within<'a>(file: &'a File, steps: &[&str], all: bool) -> Vec<Found<'a>> {
    let mut out = Vec::new();
    for i in file.top(all) {
        if i.name != steps[0] {
            continue;
        }
        match steps {
            [_] if i.detail != "impl" => out.push(Found { file, way: vec![i] }),
            [_, member] => {
                out.extend(
                    i.children
                        .iter()
                        .filter(|c| c.name == *member)
                        .map(|c| Found {
                            file,
                            way: vec![i, c],
                        }),
                )
            }
            _ => {}
        }
    }
    out
}

/// The name nearest a wrong one: of the game, the framework or Roblox.
pub fn nearest(files: &[File], wrong: &str) -> Option<String> {
    let api = crate::roblox::api();
    let own: Vec<String> = files
        .iter()
        .flat_map(|f| {
            let names = f.top(false).into_iter().flat_map(|i| {
                let members = i.children.iter().map(|c| format!("{}.{}", i.name, c.name));
                [i.name.clone()].into_iter().chain(members)
            });
            names.chain([module_of(&f.name)]).collect::<Vec<_>>()
        })
        .collect();
    let all = own.iter().chain(api.class_index.keys()).map(String::as_str);
    let last = wrong.rsplit_once("rivet.").map_or(wrong, |(_, l)| l);
    crate::check::nearest_name(wrong, all.clone())
        .or_else(|| crate::check::nearest_name(last, all))
        .filter(|n| n != wrong)
}

/// What has a member of this name: `Fight.hurt` for `hurt`.
pub fn members<'a>(files: &'a [File], name: &str) -> Vec<Found<'a>> {
    let mut out = Vec::new();
    for file in files {
        for i in file.top(false) {
            for c in i.children.iter().filter(|c| c.name == name) {
                out.push(Found {
                    file,
                    way: vec![i, c],
                });
            }
        }
    }
    out
}

/// One thing as it was written. `source` is its code too; without it, each
/// method of a struct is a line with what it does.
pub fn show(found: &Found, game: &[File], source: bool) -> String {
    let file = found.file;
    let i = found.way[found.way.len() - 1];
    let mut out = format!("{}:{}", file.name, file.line(i));
    let top = found.way[0];
    let given = framework::GIVEN.contains(&file.name.as_str());
    if file.ours() && !given {
        if file.head(top).starts_with("pub ") {
            out.push_str(&format!(
                ", `use {}.{{{}}}`",
                module_of(&file.name),
                top.name
            ));
        } else {
            out.push_str(", which only its own file can name");
        }
    }
    if found.way.len() > 1 {
        out.push_str(&format!(", in `{}`", top.name));
    }
    out.push_str("\n\n");
    if source {
        out.push_str(&dedented(file.at(file.start(i), file.end(i))));
        out.push('\n');
        return out;
    }
    match i.kind {
        Kind::Function | Kind::Method => {
            let name_end = i.name_span.end as usize;
            let rest = &file.text[name_end..];
            let head = name_end + (rest.len() - rest.trim_start().len()) + i.detail.len();
            out.push_str(&dedented(file.at(file.start(i), head)));
        }
        _ => out.push_str(&dedented(&short(file, i))),
    }
    out.push('\n');
    if i.kind == Kind::Struct
        && let Some((place, line)) = making(file, i, game)
    {
        let line = line.replace('\n', "\n    ");
        out.push_str(&format!("\nMade in {place}:\n\n    {line}\n"));
    }
    if i.children.iter().any(|c| c.kind == Kind::Method) {
        let name = found.name();
        let first = i.children.iter().find(|c| c.kind == Kind::Method).unwrap();
        out.push_str(&format!(
            "\n`rivet doc {name}.{}` shows one whole, and `rivet doc --source {name}` the code.\n",
            first.name
        ));
    }
    out
}

/// The line in a struct of the framework under which only it uses the fields,
/// or the methods.
const OWN: &str = "    -- Its own from here on";

/// A struct, an enum or a trait with each method's body left out, and of its
/// comment all but the first sentence. What only it uses is counted.
fn short(file: &File, i: &Item) -> String {
    let (start, end) = (file.start(i), file.end(i));
    let (methods, fields): (Vec<&Item>, Vec<&Item>) =
        i.children.iter().partition(|c| c.kind == Kind::Method);
    let own = |all: &[&Item]| all.iter().filter(|c| file.own(i, c)).count();
    let counted = |n: usize, what: &str| {
        format!("    -- And {n} {what} that only it uses: `--source` shows them.\n")
    };
    let (own_fields, own_methods) = (own(&fields), own(&methods));
    if methods.is_empty() {
        return file.at(start, end).to_string();
    }
    let mut fields = String::new();
    let mut at = start;
    let mut said = String::new();
    for m in methods {
        let from = file.start(m);
        fields.push_str(file.at(at, from).trim_end());
        fields.push('\n');
        at = file.end(m);
        if file.own(i, m) {
            continue;
        }
        if let Some(d) = file.doc(m) {
            said.push_str(&format!("    -- {}\n", summary(&d)));
        }
        said.push_str(&format!("    {}\n", file.head(m)));
    }
    let rest = file.at(at, end).trim();
    let rest = rest.strip_suffix('}').unwrap_or(rest).trim_end();
    if !rest.is_empty() {
        fields.push_str(&format!("    {rest}\n"));
    }
    if own_methods > 0 {
        said.push_str(&format!("\n{}", counted(own_methods, "functions")));
    }
    if let Some(from) = fields.find(OWN).filter(|_| own_fields + own_methods > 0) {
        fields.truncate(from);
    }
    if own_fields > 0 {
        fields.push_str(&counted(own_fields, "fields"));
    }
    let between = if fields.trim_end().ends_with('{') {
        ""
    } else {
        "\n"
    };
    format!("{}\n{between}{said}}}", fields.trim_end())
}

/// A line that makes this struct: the game's own, or one of our games'.
fn making(file: &File, i: &Item, game: &[File]) -> Option<(String, String)> {
    let here = |f: &&File| !file.ours() || f.text.contains(&module_of(&file.name));
    let own = game
        .iter()
        .filter(here)
        .filter_map(|f| {
            let (line, said) = made::making(&f.text, &i.name)?;
            Some((
                made::worth(&said, &i.name)?,
                format!("{}:{line}", f.name),
                said,
            ))
        })
        .max_by_key(|(worth, place, _)| (*worth, std::cmp::Reverse(place.clone())));
    if let Some((_, place, said)) = own {
        return Some((place, said));
    }
    if !file.ours() {
        return None;
    }
    let part = module_of(&file.name);
    MADE.lines().find_map(|l| {
        let mut words = l.splitn(4, '\t');
        let ours = words.next()? == part.strip_prefix("rivet.")? && words.next()? == i.name;
        let (place, said) = (words.next()?, words.next()?);
        ours.then(|| (format!("our game {place}"), said.replace('\r', "\n")))
    })
}

/// A file: what it is for, then what it gives, a line each. `source` is all
/// of it.
pub fn show_file(file: &File, source: bool) -> String {
    if source {
        return file.text.clone();
    }
    let mut out = format!("{}\n", file.name);
    let opening = file.opening();
    if !opening.is_empty() {
        out.push_str(&format!("\n{opening}"));
    }
    let gives: Vec<String> = file
        .top(false)
        .into_iter()
        .flat_map(|i| offer(file, i))
        .collect();
    if !gives.is_empty() {
        out.push_str(&format!("\n{}\n", gives.join("\n")));
    }
    if file.ours() {
        let module = module_of(&file.name);
        out.push_str(&format!(
            "\n`rivet doc {module}.<name>` shows one whole, and `rivet doc --source {module}` the code.\n"
        ));
    }
    out
}

/// One line for a thing: its head, and the first sentence of its comment.
fn offer(file: &File, i: &Item) -> Vec<String> {
    if i.detail == "impl" {
        let member = |c: &Item| {
            let head = file.head(c).replacen("fn ", &format!("fn {}.", i.name), 1);
            line(&head, file.doc(c))
        };
        return i.children.iter().map(member).collect();
    }
    let doc = file.doc(i);
    // What the framework's files share only among themselves.
    if file.ours() && i.name.starts_with("Rivet") && doc.is_none() {
        return Vec::new();
    }
    let mut out = vec![line(&file.head(i), doc)];
    // What a file with a thing or two gives is what they do.
    if file.ours() && file.top(false).len() <= FEW {
        for m in i
            .children
            .iter()
            .filter(|c| c.kind == Kind::Method && !file.own(i, c))
        {
            if let Some(d) = file.doc(m) {
                out.push(format!("    {}", line(&file.head(m), Some(d))));
            }
        }
    }
    out
}

/// A file that gives no more things than this shows what each does.
const FEW: usize = 3;

/// The longest value of a `let` in a list.
const VALUE: usize = 100;

/// `struct Paces -- How fast somebody goes on plain legs.`
pub fn line(head: &str, doc: Option<String>) -> String {
    let head = head.strip_prefix("pub ").unwrap_or(head);
    let mut head = head.split_whitespace().collect::<Vec<_>>().join(" ");
    head = head.replace("( ", "(").replace(", )", ")");
    if !head.contains("fn ")
        && head.len() > VALUE
        && let Some(i) = head.find(" = ")
    {
        head.truncate(i);
    }
    match doc {
        Some(d) => format!("{head} -- {}", summary(&d).replace('\n', " ")),
        None => head,
    }
}

/// `rivet doc rivet`: every part of the framework, with what it is for.
pub fn parts(files: &[File]) -> String {
    let mut out = String::from("Rivet's own framework: what games share, written in Rivet.\n\n");
    for f in files
        .iter()
        .filter(|f| f.ours() && !framework::inner(&f.text))
    {
        let read = if framework::GIVEN.contains(&f.name.as_str()) {
            " Every file has it without `use`."
        } else {
            ""
        };
        out.push_str(&format!("{}: {}{read}\n", module_of(&f.name), f.purpose()));
    }
    out.push_str(
        "\n`rivet doc rivet.melee` shows what one gives, and `rivet doc \"throw a stone\"` finds one.\n",
    );
    out
}

/// What a game declares, file by file: structs, enums and functions, each
/// with the first sentence of its comment.
pub fn list(game: &[File]) -> String {
    let mut out = String::new();
    for f in game.iter().filter(|f| !f.name.starts_with("packages/")) {
        let mut said = String::new();
        for i in f.top(true) {
            if !matches!(i.kind, Kind::Struct | Kind::Enum | Kind::Function) {
                continue;
            }
            let head = f.head(i);
            let head = head.strip_prefix("pub ").unwrap_or(&head);
            said.push_str(&format!("    {head}\n"));
            if let Some(d) = f.doc(i) {
                said.push_str(&format!("        {}\n", summary(&d).replace('\n', " ")));
            }
        }
        if !said.is_empty() {
            let gap = if out.is_empty() { "" } else { "\n" };
            out.push_str(&format!("{gap}{}\n{said}", f.name));
        }
    }
    if out.is_empty() {
        out.push_str("the game declares no struct, enum or function\n");
    }
    out
}

/// A page Rivet's comments name, `docs/guides/swords.md`: its opening and its
/// sections, or with `#a-section` that one. `source` is all of it.
pub fn page(name: &str, source: bool) -> Option<String> {
    let (name, section) = match name.split_once('#') {
        Some((n, s)) => (n, Some(s)),
        None => (name, None),
    };
    let (path, text) = PAGES
        .iter()
        .find(|(p, _)| *p == name || p.rsplit('/').next() == Some(name))?;
    if source && section.is_none() {
        return Some(text.to_string());
    }
    let all = sections(text);
    if let Some(s) = section {
        let (title, body) = all.iter().find(|(t, _)| slug(t) == s)?;
        return Some(format!("{path}\n\n## {title}\n\n{}\n", body.trim()));
    }
    let mut out = format!("{path}\n\n{}\n\n", plain(all[0].1.trim()));
    for (title, _) in &all[1..] {
        out.push_str(&format!("rivet doc {path}#{}\n", slug(title)));
    }
    out.push_str(&format!("\n`rivet doc --source {path}` shows all of it.\n"));
    Some(out)
}

/// Whether the page of Rivet's forms says this word: then it isn't another
/// name misspelt.
pub fn in_the_forms(word: &str) -> bool {
    PAGES
        .iter()
        .filter(|(path, _)| *path == "language.md")
        .flat_map(|(_, text)| text.split(|c: char| !c.is_alphanumeric() && c != '_'))
        .any(|w| w == word)
}

/// A page without the lines that say its place among the guides.
fn plain(text: &str) -> String {
    match (text.find("<!--"), text.find("-->")) {
        (Some(a), Some(b)) if a < b => {
            format!("{}\n\n{}", text[..a].trim(), text[b + 3..].trim())
        }
        _ => text.to_string(),
    }
}

/// A page's sections, each with its title: first what comes before any. A
/// page of only a part or two, as language.md is, has its sections a level
/// down.
pub fn sections(text: &str) -> Vec<(&str, &str)> {
    let headings = |mark| text.lines().filter(|l| l.starts_with(mark)).count();
    let mark = if headings("## ") < 3 && headings("### ") > 2 {
        "### "
    } else {
        "## "
    };
    let mut starts = vec![0];
    let mut code = false;
    let mut at = 0;
    for line in text.split_inclusive('\n') {
        code ^= line.starts_with("```");
        if !code && line.starts_with(mark) {
            starts.push(at);
        }
        at += line.len();
    }
    starts.push(text.len());
    let mut out = Vec::new();
    for w in starts.windows(2) {
        let own = &text[w[0]..w[1]];
        match own.strip_prefix(mark).and_then(|o| o.split_once('\n')) {
            Some((title, body)) => out.push((title.trim(), body)),
            None => out.push(("", own)),
        }
    }
    out
}

/// A title as a link names it: `a-move-said-once`.
pub fn slug(title: &str) -> String {
    let said: String = title
        .to_lowercase()
        .chars()
        .filter(|c| c.is_alphanumeric() || matches!(c, ' ' | '-' | '_'))
        .collect();
    said.replace(' ', "-")
}

/// Lines moved left as far as the first one goes.
fn dedented(text: &str) -> String {
    let by = text.len() - text.trim_start_matches(' ').len();
    text.trim_end()
        .lines()
        .map(|l| l.get(by..).unwrap_or(l.trim_start()))
        .collect::<Vec<_>>()
        .join("\n")
}

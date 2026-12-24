//! Doc comments, and `rivet doc`.
//!
//! A declaration's doc comment is the `--` lines right above it, with no
//! blank line between, as Go has it: no mark of its own, so a comment
//! written above a function for a reader is already its doc. Decorators
//! between the comment and the declaration (`@limit(...)`, `@leaderboard`)
//! are passed over. A declaration with none above may have one at the end
//! of its own line, as a field or a `let` often does:
//!
//! ```text
//! -- An orb's damage: full for the first stretch, then less.
//! pub fn orb_damage(level: int, flown: number) -> int {
//!
//! laps: int = 0    -- laps run this round
//! ```

use crate::editor::analysis::{Analysis, Kind, class_member};
use crate::names::Recv;

pub mod ask;
mod made;
pub mod written;

use written::{File, Found};

/// The doc comment of the declaration whose name starts at byte `at` of
/// `text`, one file's text: its lines with `-- ` taken off, a line of `--`
/// alone a paragraph break.
pub fn comment_at(text: &str, at: usize) -> Option<String> {
    let at = at.min(text.len());
    let line_start = text[..at].rfind('\n').map_or(0, |i| i + 1);
    let mut above: Vec<&str> = Vec::new();
    let mut end = line_start;
    while end > 0 {
        let start = text[..end - 1].rfind('\n').map_or(0, |i| i + 1);
        let line = text[start..end - 1].trim();
        if let Some(words) = comment(line) {
            above.push(words);
        } else if !(line.starts_with('@') && above.is_empty()) {
            break;
        }
        end = start;
    }
    if !above.is_empty() {
        above.reverse();
        return Some(paragraphs(&above));
    }
    // At the end of its own line, after the code.
    let line_end = text[at..].find('\n').map_or(text.len(), |i| at + i);
    let line = &text[line_start..line_end];
    trailing(line).map(|c| c.to_string())
}

/// A whole line that is a comment, without its `--`.
fn comment(line: &str) -> Option<&str> {
    let rest = line.strip_prefix("--")?;
    Some(rest.strip_prefix(' ').unwrap_or(rest).trim_end())
}

/// The comment at the end of a line of code, outside any string.
fn trailing(line: &str) -> Option<&str> {
    let b = line.as_bytes();
    let mut quote = false;
    let mut i = 0;
    while i < b.len() {
        match b[i] {
            b'\\' if quote => i += 1,
            b'"' => quote = !quote,
            b'-' if !quote && b.get(i + 1) == Some(&b'-') => {
                if line[..i].trim().is_empty() {
                    return None;
                }
                let words = line[i + 2..].trim();
                return (!words.is_empty()).then_some(words);
            }
            _ => {}
        }
        i += 1;
    }
    None
}

/// Lines joined into paragraphs: a line's words run on into the next, and
/// an empty line starts a new paragraph. A line that starts with a space
/// more, or a `-` of a list, keeps its own line.
fn paragraphs(lines: &[&str]) -> String {
    let mut out = String::new();
    let mut fresh = true;
    for line in lines {
        if line.is_empty() {
            out.push_str("\n\n");
            fresh = true;
            continue;
        }
        let own_line = line.starts_with(' ') || line.starts_with("- ") || line.starts_with('|');
        if !fresh {
            out.push(if own_line { '\n' } else { ' ' });
        }
        out.push_str(line);
        fresh = false;
    }
    out.trim().to_string()
}

/// The first sentence of a doc, for a list.
pub fn summary(doc: &str) -> &str {
    let first = doc.split("\n\n").next().unwrap_or("");
    let mut code = false;
    for (i, c) in first.char_indices() {
        code ^= c == '`';
        if !code && first[i..].starts_with(". ") {
            return &first[..=i];
        }
    }
    first
}

/// `rivet doc`: with no name, the game's own declarations, file by file,
/// each with the first sentence of its doc; with a name, that one as it was
/// written, from the game or Rivet's framework, or as Rivet types it, from
/// Roblox's API or Rivet's lists, maps and sets. Words that name nothing are
/// a question. `game` is the game's files, and `source` asks for the code.
pub fn doc(
    a: &Analysis,
    game: Vec<(String, String)>,
    name: Option<&str>,
    source: bool,
) -> Result<String, String> {
    let read = |all: Vec<(String, String)>| -> Vec<File> {
        all.into_iter().map(|(n, t)| File::new(n, t)).collect()
    };
    let game = read(game);
    let Some(name) = name else {
        return Ok(written::list(&game));
    };
    let ours = read(crate::framework::texts());
    let mut said = Vec::new();
    for one in names(name) {
        let answer = named(a, &game, &ours, &one, source).or_else(|| {
            // One word that is nearly a name is that name, misspelt.
            let near = [&game, &ours]
                .iter()
                .find_map(|files| written::nearest(files, &one))
                .filter(|_| !one.contains(' ') && !written::in_the_forms(&one));
            match near {
                Some(near) => named(a, &game, &ours, &near, source).map(|said| {
                    format!("Nothing is named `{one}`. The nearest is `{near}`:\n\n{said}")
                }),
                None => ask::ask(&ours, &one)
                    .filter(|_| !source)
                    .map(|found| format!("Nothing is named `{one}`. {found}")),
            }
        });
        said.push(answer.ok_or_else(|| {
            format!(
                "no `{one}` in the game, in Rivet's framework, among Rivet's own names or in Roblox's API: `rivet doc rivet` lists the framework's parts"
            )
        })?);
    }
    Ok(said.join("\n"))
}

/// The names asked for, as a game may write them: `use rivet.melee.{Fight,
/// Paces}` is two, and a path, `../framework/melee.rivet`, is `rivet.melee`.
fn names(asked: &str) -> Vec<String> {
    let asked = asked.trim();
    let asked = asked.strip_prefix("use ").unwrap_or(asked).trim();
    if asked.contains(".md") {
        return vec![asked.trim_start_matches("../").to_string()];
    }
    if let Some((from, list)) = asked.split_once(".{") {
        let each = list.trim_end_matches('}').split(',');
        return each
            .map(|n| n.split(" as ").next().unwrap_or(n).trim())
            .filter(|n| !n.is_empty())
            .map(|n| format!("{from}.{n}"))
            .collect();
    }
    let one = asked.trim_end_matches("()");
    let one = match one.strip_suffix(".rivet") {
        Some(path) => {
            let path = path.trim_start_matches("../").trim_start_matches("./");
            match path.strip_prefix("framework/") {
                Some(part) => format!("rivet.{part}"),
                None => path.replace('/', "."),
            }
        }
        None => one.to_string(),
    };
    vec![one]
}

/// One name: the game's, then Rivet's own, the framework's and Roblox's. What
/// else has the name is said below it.
fn named(a: &Analysis, game: &[File], ours: &[File], name: &str, source: bool) -> Option<String> {
    if name == crate::framework::NAME {
        return Some(written::parts(ours));
    }
    if let Some(page) = written::page(name, source) {
        return Some(page);
    }
    let show = |f: &Found| written::show(f, game, source);
    // Each file's own, when several have one of this name.
    let own = written::find(game, name, true);
    let part = written::files_named(ours, name);
    let theirs = written::find(ours, name, false);
    let known = rivets(name)
        .map(|said| (said, "Rivet's own"))
        .or_else(|| roblox(a, name).map(|said| (said, "Roblox's")))
        .or_else(|| builtin(name).map(|said| (said, "Rivet's own")));
    let all = |found: &[Found]| found.iter().map(show).collect::<Vec<_>>().join("\n");
    if !own.is_empty() {
        return Some(all(&own));
    }
    if let Some(f) = written::files_named(game, name).first() {
        return Some(written::show_file(f, source));
    }
    let mut also: Vec<String> = theirs.iter().map(Found::name).collect();
    also.extend(part.iter().map(|f| crate::source::module_of(&f.name)));
    let more = |also: &[String]| match also {
        [] => String::new(),
        names => {
            let names: Vec<String> = names.iter().map(|n| format!("`rivet doc {n}`")).collect();
            format!(
                "\nRivet's framework has the name too: {}\n",
                names.join(", ")
            )
        }
    };
    if let Some((said, _)) = known.filter(|_| !source || theirs.is_empty() && part.is_empty()) {
        return Some(said + &more(&also));
    }
    if !theirs.is_empty() {
        return Some(all(&theirs) + &more(&also[theirs.len()..]));
    }
    if let Some(f) = part.first() {
        return Some(written::show_file(f, source));
    }
    let hidden = written::find(ours, name, true);
    if !hidden.is_empty() {
        return Some(all(&hidden));
    }
    // A member alone, or one that several have.
    if !name.contains('.') {
        let mut members = written::members(game, name);
        members.extend(written::members(ours, name));
        return match &members[..] {
            [] => None,
            [one] => Some(show(one)),
            many => {
                let each: Vec<String> = many
                    .iter()
                    .map(|f| {
                        let i = f.way[1];
                        format!(
                            "{}  {}\n",
                            f.name(),
                            written::line(&f.file.head(i), f.file.doc(i))
                        )
                    })
                    .collect();
                Some(format!("Several have a `{name}`:\n\n{}", each.concat()))
            }
        };
    }
    None
}

/// Rivet's own functions, which every file has: name, form, what it does.
const FUNCTIONS: &[(&str, &str, &str)] = &[
    (
        "print",
        "print(value)",
        "Writes any value to the output, as Rivet writes it: `[1, 2]`, `Row(name: \"Ana\", points: 3)`. On Roblox a string with values keeps them apart, so `rivet logs` groups its lines and shows the values.",
    ),
    (
        "warn",
        "warn(value)",
        "Writes any value to the output as a warning, in yellow in Studio. On Roblox a string with values keeps them apart, so the Error Report counts it once and `rivet logs` shows the values.",
    ),
    (
        "error",
        "error(message: string)",
        "Stops here, with the message and the Rivet line, as a game stops on a mistake.",
    ),
    (
        "expect",
        "expect(ok: bool)",
        "In a `test`, or a `test fn` that tests call: the test fails here unless `ok` is true. A comparison, `expect(a == b)`, shows both values when it fails.",
    ),
    (
        "assert",
        "assert(ok: bool, why?: string)",
        "Stops here unless `ok` is true, with `why` if given: for what must hold while the game runs.",
    ),
    (
        "join",
        "await join(name: string, at?: Vector3, loading?: number, locale?: string) -> Player",
        "In a `test`: a player joins, and their own client runs. `at:` is where their character stands, `loading:` the seconds they load for first, and `locale:` their Roblox's language. The same name joins again as the same player, so a save loads back.",
    ),
    (
        "leave",
        "await leave(player: Player)",
        "In a `test`: the player leaves, and the test goes on once their saves are written.",
    ),
    (
        "press",
        "press(player: Player, key: .ButtonR2 or \"Swing\", at?: Vector3 or BasePart)",
        "In a `test`: the player presses and lets go of a key or button, or what their screen shows with those words: a touch button, a button of a `ScreenGui`, or the nearest `ProximityPrompt`. A key moves each action of the game's `input struct`s bound to it, a `client input struct`'s too. `at:` is where a press of an `Aim` aims.",
    ),
    (
        "hold",
        "hold(player: Player, key: .ButtonR2 or \"Swing\", at?: Vector3 or BasePart)",
        "In a `test`: as `press`, without letting go: `release` does.",
    ),
    (
        "release",
        "release(player: Player, key: .ButtonR2 or \"Swing\")",
        "In a `test`: the player lets go of what they `hold`.",
    ),
    (
        "tilt",
        "tilt(player: Player, stick: .Thumbstick1 or .ButtonR2, to: Vector2 or number)",
        "In a `test`: the player moves a stick, or a trigger with a number from 0 to 1, and it stays there.",
    ),
    (
        "pose",
        "pose(player: Player, part: .Head, .LeftHand or .RightHand, to: CFrame)",
        "In a `test`: the player's head or hand is there in the world, as their headset would say.",
    ),
    (
        "last",
        "a_client_remote.last(player: Player) -> T?",
        "In a `test`: the value a client remote that sends one value last sent that player, or `nil`: `say.last(ana)`.",
    ),
    (
        "crash",
        "crash(after_writes?: int)",
        "In a `test`: the server's saves stop at once, as if Roblox lost the server, or just after its next so many writes to a data store.",
    ),
    (
        "outage",
        "outage(seconds: number)",
        "In a `test`: the data stores fail every request of a saved struct for that long, from now.",
    ),
    (
        "time",
        "time() -> number",
        "The seconds since the game started: the game's clock.",
    ),
    (
        "int.parse",
        "int.parse(text: string) -> int?",
        "The whole number the text writes, or nil.",
    ),
    (
        "number.parse",
        "number.parse(text: string) -> number?",
        "The number the text writes, or nil.",
    ),
];

/// Rivet's own type that no file declares.
const AIM: &str = "struct Aim {
    at: Vector3
    part: BasePart?
}

    Where a player aims, as the press of an `input struct`'s `Aim` says it: `on Throwing.throw.Pressed |player, aim|`. `at` is the point, and `part` what is there, or nil.
";

/// One of Rivet's own names: a function, `Aim`, or what every file has:
/// `game`, `workspace` and `script`.
fn rivets(name: &str) -> Option<String> {
    if name == "Aim" {
        return Some(AIM.to_string());
    }
    if let Some((_, form, what)) = FUNCTIONS.iter().find(|(n, _, _)| *n == name) {
        return Some(format!("{form}\n\n    {what}\n"));
    }
    match crate::roblox::api().globals.get(name) {
        Some(crate::roblox::Global::Value(t)) if name != "Enum" => {
            Some(format!("{name}: {}\n", crate::editor::analysis::api_ty(t)))
        }
        _ => None,
    }
}

/// docs/reference/builtins.md: every name a game has without making it, as
/// the compiler checks it. `cargo test` holds the page to it.
pub fn reference(a: &Analysis) -> String {
    let api = crate::roblox::api();
    let block = |text: String| format!("```text\n{}```\n\n", text);
    let mut out = String::from(
        "# Built-in names\n\n\
         Every name a game has without making it, as Rivet checks it: Rivet's own functions, \
         lists, maps and sets, the Luau libraries and Roblox's data types. \
         The compiler writes this page, so it is what Rivet knows today. \
         `rivet doc <name>` shows any one of them, and the editor shows the same when you hover a name.\n\n\
         Roblox's classes and enums are too many for a page: `rivet doc Part`, `rivet doc Part.Touched` \
         or `rivet doc Enum.Material` shows one, with what Rivet makes of its types.\n\n",
    );
    out.push_str(&format!(
        "Rivet knows {} classes, {} enums, {} data types and {} libraries, from {}.\n\n",
        api.classes.len(),
        api.enums.len(),
        api.datatypes.len(),
        api.libraries.len(),
        api.source.split(':').next().unwrap_or("")
    ));
    out.push_str("## Rivet's functions\n\n");
    for (name, _, _) in FUNCTIONS {
        out.push_str(&format!("### `{name}`\n\n"));
        out.push_str(&block(rivets(name).unwrap()));
    }
    out.push_str("## Rivet's types\n\n### `Aim`\n\n");
    out.push_str(&block(AIM.to_string()));
    out.push_str("## Names every file has\n\n");
    let mut globals: Vec<&String> = api
        .globals
        .iter()
        .filter(|(n, g)| matches!(g, crate::roblox::Global::Value(_)) && rivets(n).is_some())
        .map(|(n, _)| n)
        .collect();
    globals.sort();
    out.push_str(&block(globals.iter().map(|n| rivets(n).unwrap()).collect()));
    out.push_str("## Lists, maps and sets\n\n");
    for kind in ["list", "map", "set"] {
        out.push_str(&format!("### `{kind}`\n\n"));
        out.push_str(&block(builtin(kind).unwrap()));
    }
    out.push_str("## Libraries\n\n");
    let mut libraries: Vec<&str> = api.libraries.iter().map(|l| l.name.as_str()).collect();
    libraries.sort();
    for l in libraries {
        out.push_str(&format!("### `{l}`\n\n"));
        out.push_str(&block(roblox(a, l).unwrap()));
    }
    out.push_str("## Data types\n\n");
    let mut types: Vec<&str> = api.datatypes.iter().map(|d| d.name.as_str()).collect();
    types.sort();
    for d in types {
        out.push_str(&format!("### `{d}`\n\n"));
        out.push_str(&block(roblox(a, d).unwrap()));
    }
    out.trim_end().to_string() + "\n"
}

fn roblox(a: &Analysis, name: &str) -> Option<String> {
    let api = crate::roblox::api();
    let (head, rest) = match name.split_once('.') {
        Some((h, r)) => (h, Some(r)),
        None => (name, None),
    };
    let listed = |title: String, mut items: Vec<(String, Kind, String)>| -> String {
        items.sort_by(|x, y| x.0.cmp(&y.0));
        items.dedup_by(|x, y| x.0 == y.0);
        let mut out = format!("{title}\n");
        for (_, _, d) in items {
            for l in d.lines() {
                out.push_str(&format!("    {l}\n"));
            }
        }
        out
    };
    if head == "Enum" {
        let Some(rest) = rest else {
            return Some(format!(
                "Enum: Roblox's enums, {} of them, such as Enum.Material\n",
                api.enums.len()
            ));
        };
        let (e, item) = match rest.split_once('.') {
            Some((e, i)) => (e, Some(i)),
            None => (rest, None),
        };
        let ix = *api.enum_index.get(e)?;
        let en = &api.enums[ix];
        return match item {
            Some(i) => en
                .items
                .iter()
                .find(|(n, _)| n == i)
                .map(|(n, v)| format!("Enum.{e}.{n}, {v}\n")),
            None => Some(format!(
                "Enum.{e}\n{}",
                en.items
                    .iter()
                    .map(|(n, _)| format!("    .{n}\n"))
                    .collect::<String>()
            )),
        };
    }
    if let Some(&c) = api.class_index.get(head) {
        let class = &api.classes[c];
        return match rest {
            Some(m) => class_member(c, m).map(|(_, d)| format!("{d}\n")),
            None => {
                let mut title = format!("class {}", class.name);
                if let Some(sup) = class.superclass {
                    title.push_str(&format!(", a kind of {}", api.classes[sup].name));
                }
                if class.service {
                    title.push_str(", a service");
                } else if class.creatable {
                    title.push_str(&format!(": {}(Name: ...) makes one", class.name));
                }
                // Its own members; those it inherits are named by class.
                let own: Vec<(String, Kind, String)> = class
                    .members
                    .keys()
                    .filter_map(|m| class_member(c, m).map(|(k, d)| (m.clone(), k, d)))
                    .collect();
                let mut out = listed(title, own);
                let mut sup = class.superclass;
                let mut more = Vec::new();
                while let Some(s) = sup {
                    more.push(api.classes[s].name.clone());
                    sup = api.classes[s].superclass;
                }
                if !more.is_empty() {
                    let named: Vec<String> = more
                        .iter()
                        .map(|m| {
                            let an = m.starts_with(['A', 'E', 'I', 'O', 'U']);
                            format!("{} {m}", if an { "an" } else { "a" })
                        })
                        .collect();
                    out.push_str(&format!(
                        "and what it has as {}: `rivet doc {}`\n",
                        named.join(", "),
                        more[0]
                    ));
                }
                Some(out)
            }
        };
    }
    // A type of a Luau module's has the module's name in its own,
    // `types.Pet`, and is looked up before the module.
    let (head, rest) = match name.rsplit_once('.') {
        _ if api.datatype_index.contains_key(name) => (name, None),
        Some((h, r)) if h.contains('.') && api.datatype_index.contains_key(h) => (h, Some(r)),
        _ => (head, rest),
    };
    let recv = if let Some(&d) = api.datatype_index.get(head).filter(|_| head.contains('.')) {
        Recv::DataType(d)
    } else if let Some(&l) = api.library_index.get(head) {
        Recv::Library(l)
    } else if let Some(&d) = api.datatype_index.get(head) {
        Recv::DataType(d)
    } else {
        return None;
    };
    // Why a field of a Luau module's type is `any`: what Rivet can't hold.
    let why_any = |dt: &crate::roblox::DataType, field: &str| -> String {
        let (lib, ty) = dt.name.split_once('.').unwrap_or(("", &dt.name));
        api.library_index
            .get(lib)
            .and_then(|&l| api.libraries[l].left_out.get(&format!("{ty}.{field}")))
            .map(|why| format!(", {}", why.trim_start_matches("`any`: ")))
            .unwrap_or_default()
    };
    match rest {
        Some(m) => {
            // Every form of a library's function: `math.random()` and `(m, n)`.
            if let Recv::Library(l) = recv {
                // A Luau module's `export type` that is not a table.
                if let Some(t) = api.libraries[l].aliases.get(m) {
                    let why = api.libraries[l]
                        .left_out
                        .get(m)
                        .map(|why| format!(", {}", why.trim_start_matches("`any`: ")))
                        .unwrap_or_default();
                    return Some(format!(
                        "type {head}.{m} = {}{why}\n",
                        crate::editor::analysis::api_ty(t)
                    ));
                }
                let forms: String = api.libraries[l]
                    .functions
                    .iter()
                    .filter(|(n, _)| n == m)
                    .map(|(_, s)| format!("{head}.{m}{}\n", crate::editor::analysis::sig_text(s)))
                    .collect();
                if !forms.is_empty() {
                    return Some(forms);
                }
            }
            if let Some((_, d)) = a.member_roblox(recv, m) {
                return Some(format!("{d}\n"));
            }
            // A data type's own fields and methods are on its values.
            let Recv::DataType(d) = recv else { return None };
            let dt = &api.datatypes[d];
            if let Some(t) = dt.fields.get(m) {
                return Some(format!(
                    "{}.{m}: {}{}\n",
                    dt.name,
                    crate::editor::analysis::api_ty(t),
                    why_any(dt, m)
                ));
            }
            let forms = dt.methods.get(m)?;
            Some(
                forms
                    .iter()
                    .map(|s| format!("{}.{m}{}\n", dt.name, crate::editor::analysis::sig_text(s)))
                    .collect(),
            )
        }
        None => {
            let mut items = a.members_of(recv);
            let title = match recv {
                Recv::Library(l) => format!("library {}", api.libraries[l].name),
                Recv::DataType(d) => {
                    let dt = &api.datatypes[d];
                    for (m, t) in &dt.fields {
                        items.push((
                            m.clone(),
                            Kind::Property,
                            format!(
                                "{}.{m}: {}{}",
                                dt.name,
                                crate::editor::analysis::api_ty(t),
                                why_any(dt, m)
                            ),
                        ));
                    }
                    for (m, forms) in &dt.methods {
                        for s in forms {
                            items.push((
                                m.clone(),
                                Kind::Method,
                                format!("{}.{m}{}", dt.name, crate::editor::analysis::sig_text(s)),
                            ));
                        }
                    }
                    match &dt.luau {
                        Some(luau) => format!("data type {}, {luau}", dt.name),
                        None => format!("data type {}", dt.name),
                    }
                }
                _ => unreachable!(),
            };
            Some(listed(title, items))
        }
    }
}

/// Rivet's lists, maps and sets, whose methods Rivet gives.
fn builtin(name: &str) -> Option<String> {
    use crate::editor::analysis::{list_method, map_method, set_method};
    let (kind, method): (&str, Option<&str>) = match name.split_once('.') {
        Some((k, m)) => (k, Some(m)),
        None => (name, None),
    };
    type Look = fn(&str) -> Option<&'static str>;
    let (look, all): (Look, &[&str]) = match kind {
        "list" => (
            list_method,
            &[
                "len",
                "push",
                "pop",
                "first",
                "last",
                "contains",
                "any",
                "all",
                "count",
                "find",
                "least",
                "filter",
                "map",
                "clear",
                "retain",
                "sort",
                "remove",
                "join",
                "copy",
                "[a..b]",
                "enumerate",
            ],
        ),
        "map" => (map_method, &["len", "remove", "clear", "copy"]),
        "set" => (
            set_method,
            &["add", "remove", "has", "len", "clear", "copy"],
        ),
        _ => return None,
    };
    match method {
        Some(m) => look(m).map(|d| format!("{d}\n")),
        None => Some(format!(
            "{kind}\n{}",
            all.iter()
                .filter_map(|m| look(m))
                .map(|d| format!("    {d}\n"))
                .collect::<String>()
        )),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn doc(text: &str, name: &str) -> Option<String> {
        comment_at(text, text.find(name).unwrap())
    }

    #[test]
    fn the_lines_right_above() {
        let text = "-- Not this.\n\n-- An orb's damage:\n-- full, then less.\npub fn orb() {}\n";
        assert_eq!(
            doc(text, "orb()"),
            Some("An orb's damage: full, then less.".into())
        );
    }

    #[test]
    fn past_decorators() {
        let text = "-- Asks for a boost.\n@limit(per_second: 4)\nserver remote fn boost() {}\n";
        assert_eq!(doc(text, "boost()"), Some("Asks for a boost.".into()));
    }

    #[test]
    fn at_the_end_of_its_line() {
        let text =
            "struct A {\n    laps: int = 0    -- laps run\n    name: string = \"a -- b\"\n}\n";
        assert_eq!(doc(text, "laps"), Some("laps run".into()));
        assert_eq!(doc(text, "name"), None);
    }

    #[test]
    fn paragraphs_and_lists() {
        let text = "-- One\n-- two.\n--\n-- - a\n-- - b\nfn f() {}\n";
        assert_eq!(doc(text, "f()"), Some("One two.\n\n- a\n- b".into()));
        assert_eq!(summary("One two. Three.\n\nMore"), "One two.");
    }

    #[test]
    fn none() {
        assert_eq!(doc("let x = 1\nfn f() {}\n", "f()"), None);
    }
}

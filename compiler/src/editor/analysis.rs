//! What the editor asks of a program: its errors, the colour of each token,
//! where a name is declared, every place it is used, what can be typed at a
//! point, and what a name is. Everything here comes from the compiler's own
//! lexer and checker, so the editor reads Rivet exactly as the compiler does.

use std::cell::OnceCell;
use std::collections::{HashMap, HashSet};

use super::cases;
use super::repair;
use super::spot::MODIFIERS;
use crate::check::{BLOCK_AFTER, HEARD, PLACES};
use crate::diag::Diagnostic;
use crate::names::{Names, Recv, Sym, Want};
use crate::roblox::{ApiType, Member, Sig, api};
use crate::source::{SourceFile, Span};
use crate::syntax::habits::FUNCTION_VALUE;
use crate::syntax::lexer::{self, Tok};
use crate::syntax::parser::TWO_NAMES;
use crate::syntax::tree::Tree;
use crate::typed::Program;
use crate::types::{Ty, TypeId};

/// One check of a program: a file, or a project's files joined.
pub struct Analysis {
    pub file: SourceFile,
    /// The files as they were read, with `broken` left out.
    pub tree: Tree,
    pub program: Program,
    /// The same as the checker gave it, when it has no mistakes: what its Luau
    /// is written from.
    pub checked: Option<Program>,
    pub diags: Vec<Diagnostic>,
    pub names: Names,
    /// Whether the text parsed, or did once `broken` was left out. When it
    /// didn't, `program` and `names` are empty, and the editor falls back on
    /// the last analysis that did.
    pub parsed: bool,
    /// What was left out so the rest parses (`repair.rs`).
    pub broken: Vec<Span>,
    /// `names` by where each name starts, made on first use.
    index: OnceCell<Index>,
    /// Each name's colour by its text, made on first use.
    by_text: OnceCell<HashMap<String, (Kind, u32)>>,
}

/// What each name means, by the byte it starts at.
#[derive(Default)]
struct Index {
    defs: HashMap<u32, (Span, Sym)>,
    uses: HashMap<u32, (Span, Sym)>,
    members: HashMap<u32, (Span, Recv)>,
}

/// `analyze`, for a program with files that don't parse: `file` holds them
/// repaired, and `repairs` says how, each by its part. The program is what
/// the checker makes of the rest, and `Analysis::file` holds the text as it
/// was written.
pub fn analyze_broken(file: SourceFile, repairs: &[repair::InPart], at: Option<u32>) -> Analysis {
    if repairs.is_empty() {
        return analyze(file, at);
    }
    let mut a = analyzed(file, at, crate::syntax::parse_mended);
    if !a.parsed {
        return a;
    }
    let mut names = HashSet::new();
    let mut decls = Vec::new();
    let mut shaky: Vec<Span> = Vec::new();
    let mut unnamed: Vec<Span> = Vec::new();
    let mut guesses: Vec<Span> = Vec::new();
    let mut told = Vec::new();
    for (part, text, r) in repairs {
        let base = a.file.parts[*part].start;
        let by = |s: &Span| Span {
            start: s.start + base,
            end: s.end + base,
        };
        a.broken.extend(r.blanked.iter().map(by));
        a.broken.extend(r.guesses.iter().map(by));
        guesses.extend(r.guesses.iter().map(by));
        decls.extend(r.decls.iter().map(by));
        shaky.extend(r.shaky.iter().map(by));
        unnamed.extend(r.unnamed.iter().map(by));
        names.extend(r.names.iter().cloned());
        told.extend(r.diags.iter().cloned().map(|d| repair::moved(d, base)));
        a.file.as_written(*part, r.text.len(), text);
    }
    repair::only_the_name(&mut told);
    // A warning is about code that is done.
    // What a line says of a name that isn't there goes with that name.
    let mut lines = HashSet::new();
    let line = |d: &Diagnostic| a.file.text_line(d.span.start);
    let within = |all: &[Span], d: &Diagnostic| {
        all.iter()
            .any(|s| s.start <= d.span.start && d.span.start < s.end)
    };
    // A guess the checker has something to say of may not be what was meant,
    // so what its lines name isn't sure.
    let wrong = |g: &&Span| a.diags.iter().any(|d| within(&[**g], d));
    for g in guesses.iter().filter(wrong) {
        for t in lexer::lex_partial(a.text(*g)) {
            if let Tok::Name(n) = t.tok {
                names.insert(n);
            }
        }
    }
    for d in &a.diags {
        if within(&shaky, d)
            || within(&guesses, d)
            || (within(&unnamed, d) && d.message.starts_with("no name `"))
            || repair::doubtful(d, &names, within(&decls, d))
        {
            lines.insert(line(d));
        }
    }
    let kept = a
        .diags
        .iter()
        .filter(|d| !d.is_warning() && !lines.contains(&line(d)))
        .filter(|d| told.iter().all(|t| t.span != d.span))
        .cloned()
        .collect();
    a.diags = kept;
    // `door.Touched:Connect(function(hit) ... end)` is one mistake: the
    // checker says what the whole of it is.
    let part = |t: &Diagnostic| {
        t.message == FUNCTION_VALUE || t.message.starts_with("a method is called with")
    };
    let whole = |d: &Diagnostic| {
        d.message == HEARD || d.message.ends_with(BLOCK_AFTER) && d.rewrite().is_some()
    };
    for d in a.diags.iter_mut().filter(|d| whole(d)) {
        let line = a.file.text_line(d.span.start);
        let of = |t: &Diagnostic| part(t) && a.file.text_line(t.span.start) == line;
        // Its own fix is for code that reads: first comes the part's.
        if let Some(first) = told.iter().find(|t| of(t)) {
            d.take_fix(first);
        }
        told.retain(|t| !of(t));
    }
    // `for item, i in items` is one mistake too, and the checker knows that
    // `items` is a list.
    for t in told.iter_mut().filter(|t| t.message == TWO_NAMES) {
        let line = a.file.text_line(t.span.start);
        let same = |d: &Diagnostic| d.message == PLACES && a.file.text_line(d.span.start) == line;
        if let Some(i) = a.diags.iter().position(same) {
            let of = a.diags.remove(i);
            t.help = of.help;
            if let Some(fix) = t.fixes().first().cloned() {
                *t = t.clone().old_form(fix);
            }
        }
    }
    a.diags.extend(told);
    a.diags.sort_by_key(|d| d.span.start);
    a
}

/// Checks a program as `rivet build` would, all but the mistakes that show
/// only in its Luau, which the server looks for once typing stops. Keeps what
/// it found even when it finds mistakes. With `at`, notes the names in scope
/// at that byte.
pub fn analyze(file: SourceFile, at: Option<u32>) -> Analysis {
    analyzed(file, at, crate::syntax::parse)
}

fn analyzed(
    file: SourceFile,
    at: Option<u32>,
    parse: fn(&str) -> Result<Tree, Diagnostic>,
) -> Analysis {
    let tree = match parse(&file.text) {
        Ok(t) => t,
        Err(d) => {
            let mut a = Analysis::unread(file);
            a.diags = vec![d];
            return a;
        }
    };
    let (mut program, mut diags, names) = crate::assets::found::with(file.found.as_ref(), || {
        crate::check::check_names(&tree, &file.parts, at)
    });
    let mut checked = (diags.is_empty() && at.is_none()).then(|| program.clone());
    program.carry();
    if file.api().is_some_and(|p| p.plugin) {
        diags.extend(crate::plugin::mistakes(&tree));
    }
    diags.extend(crate::saves::lost(&program, &names, &file));
    cases::tell(&mut diags, &tree, &program, &names, &file);
    if !diags.is_empty() {
        checked = None;
    }
    // With no errors, the editor shows the warnings `rivet check` gives.
    let diags = if diags.is_empty() && at.is_none() {
        crate::lints::lint(&tree, &program, &names, &file)
    } else {
        diags
    };
    Analysis {
        file,
        tree,
        program,
        checked,
        diags,
        names,
        parsed: true,
        broken: Vec::new(),
        index: OnceCell::new(),
        by_text: OnceCell::new(),
    }
}

/// The colours the editor is told about, in the order of the legend the
/// server sends: each a standard semantic token type, so every theme has it.
pub const TOKEN_TYPES: &[&str] = &[
    "namespace",
    "type",
    "class",
    "enum",
    "struct",
    "typeParameter",
    "parameter",
    "variable",
    "property",
    "enumMember",
    "event",
    "function",
    "method",
    "keyword",
    "comment",
    "string",
    "number",
    "operator",
    "decorator",
];

pub const TOKEN_MODIFIERS: &[&str] = &["declaration", "readonly", "defaultLibrary"];

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    Namespace,
    Type,
    Class,
    Enum,
    Struct,
    TypeParameter,
    Parameter,
    Variable,
    Property,
    EnumMember,
    Event,
    Function,
    Method,
    Keyword,
    Comment,
    String,
    Number,
    Operator,
    Decorator,
}

impl Kind {
    pub fn name(self) -> &'static str {
        TOKEN_TYPES[self as usize]
    }
}

pub const DECLARATION: u32 = 1;
pub const READONLY: u32 = 2;
pub const LIBRARY: u32 = 4;

/// A coloured piece of one file: byte offsets in that file's own text.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Colour {
    pub start: u32,
    pub end: u32,
    pub kind: Kind,
    pub mods: u32,
}

/// What a name means, for the editor.
#[derive(Clone, Debug, PartialEq)]
pub enum Meaning {
    /// Something the program declares: it has a place, and can be renamed.
    Own(Sym),
    /// Something of Roblox or Luau, with its colour and what it is.
    Roblox(Kind, String),
}

/// Whether the name at `i` is `text` in `text Say in Spanish`, or `pub`
/// before it.
fn lines_head(tokens: &[crate::syntax::lexer::Token], i: usize) -> bool {
    let name = |j: usize| match tokens.get(j).map(|t| &t.tok) {
        Some(Tok::Name(n)) => Some(n.as_str()),
        _ => None,
    };
    let at = match name(i) {
        Some("pub") if name(i + 1) == Some("text") => i + 1,
        Some("text") => i,
        _ => return false,
    };
    name(at + 1).is_some() && matches!(tokens.get(at + 2).map(|t| &t.tok), Some(Tok::In))
}

/// Names Rivet itself gives a meaning, besides Roblox's.
pub const BUILTINS: &[&str] = &[
    "print", "warn", "error", "expect", "assert", "join", "leave", "press", "hold", "release",
    "tilt", "pose", "crash", "outage", "spawn", "after", "defer", "test", "bench", "measure",
    "story", "client", "Ok", "Err", "time", "require", "Lifetime", "Moment", "Rich",
];

impl Analysis {
    /// A file that could not be read as a program: only its tokens.
    pub fn unread(file: SourceFile) -> Analysis {
        Analysis {
            file,
            tree: Tree::default(),
            program: Program::default(),
            checked: None,
            diags: Vec::new(),
            names: Names::default(),
            parsed: false,
            broken: Vec::new(),
            index: OnceCell::new(),
            by_text: OnceCell::new(),
        }
    }

    fn index(&self) -> &Index {
        self.index.get_or_init(|| {
            let mut ix = Index::default();
            for (i, l) in self.program.locals.iter().enumerate() {
                if self.text(l.span) == l.name {
                    ix.defs.insert(l.span.start, (l.span, Sym::Local(i as u32)));
                }
            }
            let dones: HashSet<_> = self.program.dones().collect();
            for (i, f) in self.program.fns.iter().enumerate() {
                // `on strike`'s event has the span of `saved remote fn strike`.
                if self.text(f.span) == f.name && !dones.contains(&(i as u32)) {
                    ix.defs.insert(f.span.start, (f.span, Sym::Fn(i as u32)));
                }
            }
            for &(sp, s) in &self.names.defs {
                ix.defs.insert(sp.start, (sp, s));
            }
            for &(sp, s) in &self.names.uses {
                ix.uses.insert(sp.start, (sp, s));
            }
            // A name noted more than once keeps the checker's last word.
            for &(sp, r) in &self.names.members {
                ix.members.insert(sp.start, (sp, r));
            }
            ix
        })
    }

    /// The part (file) a byte of the joined text is in.
    pub fn part_of(&self, offset: u32) -> usize {
        self.file.part_at(offset)
    }

    /// The text of one part, as the file holds it.
    pub fn part_text(&self, part: usize) -> &str {
        let start = self.file.parts[part].start as usize;
        let end = self
            .file
            .parts
            .get(part + 1)
            .map_or(self.file.text.len(), |p| p.start as usize);
        &self.file.text[start..end]
    }

    pub fn text(&self, span: Span) -> &str {
        self.file
            .text
            .get(span.start as usize..span.end as usize)
            .unwrap_or("")
    }

    /// Where each thing the program declares is declared.
    pub fn def_span(&self, sym: Sym) -> Option<Span> {
        match sym {
            Sym::Local(l) => self.program.locals.get(l as usize).map(|l| l.span),
            Sym::Fn(f) => self.program.fns.get(f as usize).map(|f| f.span),
            _ => self
                .names
                .defs
                .iter()
                .find(|(_, s)| *s == sym)
                .map(|(sp, _)| *sp),
        }
    }

    /// The structs of this name, the one of the file at `at` first: a
    /// struct that isn't `pub` may be named as another file's.
    pub fn structs_named(&self, name: &str, at: Option<u32>) -> Vec<u32> {
        let mut out: Vec<u32> = (0..self.program.structs.len() as u32)
            .filter(|&s| self.program.structs[s as usize].name == name)
            .collect();
        if out.len() > 1 {
            let file = at.map(|at| self.part_of(at));
            out.sort_by_key(|&s| {
                let its = self.def_span(Sym::Struct(s));
                its.map(|sp| self.part_of(sp.start)) != file
            });
        }
        out
    }

    /// The doc comment of something the program declares (`crate::doc`).
    pub fn doc(&self, sym: Sym) -> Option<String> {
        let span = self.def_span(sym)?;
        let part = self.part_of(span.start);
        let start = self.file.parts[part].start;
        crate::doc::comment_at(self.part_text(part), (span.start - start) as usize)
    }

    /// The program's own thing a name after a `.` names, if any.
    pub fn member_sym(&self, recv: Recv, name: &str) -> Option<Sym> {
        let p = &self.program;
        let field = |s: u32| {
            p.structs[s as usize]
                .fields
                .iter()
                .position(|(n, _, _)| n == name)
                .map(|i| Sym::Field(s, i as u32))
        };
        let case = |e: u32| {
            p.enums[e as usize]
                .cases
                .iter()
                .position(|c| c.name == name)
                .map(|i| Sym::Case(e, i as u32))
        };
        let method = |s: u32| {
            p.structs[s as usize]
                .methods
                .iter()
                .find(|(n, _)| n == name)
                .map(|&(_, f)| Sym::Fn(f))
        };
        let enum_fn = |e: u32| {
            p.enums[e as usize]
                .methods
                .iter()
                .find(|(n, _)| n == name)
                .map(|&(_, f)| Sym::Fn(f))
        };
        match recv {
            Recv::Ty(t) => match p.types.get(p.types.strip_optional(t)) {
                Ty::Struct(s, _) => field(*s).or_else(|| method(*s)),
                Ty::Tag(s) | Ty::Kids(s) | Ty::Entity(s) => field(*s),
                Ty::OwnEnum(e, _) => case(*e).or_else(|| enum_fn(*e)),
                _ => None,
            },
            Recv::OwnEnum(e) => case(e).or_else(|| enum_fn(e)),
            // An input struct's actions: `Net.swing`.
            Recv::Struct(s) if p.structs[s as usize].input.is_some() => field(s),
            // An asset struct's animations and sounds: `Axe.chop`, `Axe.of(x).chop`.
            Recv::Struct(s) if p.structs[s as usize].asset => field(s),
            Recv::Struct(s) => method(s),
            _ => None,
        }
    }

    /// Whether the file at `at` may name a struct's field: one marked
    /// `@private` is for its own file or library alone.
    pub fn open_field(&self, s: u32, i: u32, at: Option<u32>) -> bool {
        let def = &self.program.structs[s as usize];
        let name = &def.fields[i as usize].0;
        let (Some(&(_, home)), Some(at)) = (def.private.iter().find(|(n, _)| n == name), at) else {
            return true;
        };
        let file = |at: u32| &self.file.parts[self.part_of(at)].name;
        crate::source::together(file(home.start), file(at))
    }

    /// A struct's functions: its methods on a struct, `self` first, or those
    /// called on its name.
    fn struct_fns(&self, s: u32, on_self: bool, out: &mut Vec<(String, Kind, String)>) {
        self.type_fns(&self.program.structs[s as usize].methods, on_self, out);
    }

    /// A struct's or enum's functions, by name.
    /// The methods `impl`s add to a Roblox class and the classes it is.
    fn class_fns(&self, class: u32, out: &mut Vec<(String, Kind, String)>) {
        let api = api();
        let mut c = Some(class as usize);
        while let Some(i) = c {
            if let Some(ms) = self.program.class_methods.get(&(i as u32)) {
                self.type_fns(ms, true, out);
            }
            c = api.classes[i].superclass;
        }
    }

    fn type_fns(
        &self,
        methods: &[(String, u32)],
        on_self: bool,
        out: &mut Vec<(String, Kind, String)>,
    ) {
        let p = &self.program;
        for (n, f) in methods {
            let f = &p.fns[*f as usize];
            let has_self = f
                .params
                .first()
                .is_some_and(|&l| p.locals[l as usize].name == "self");
            if has_self != on_self {
                continue;
            }
            let params: Vec<String> = f
                .params
                .iter()
                .skip(usize::from(has_self))
                .map(|&l| {
                    let l = &p.locals[l as usize];
                    format!("{}: {}", l.name, p.types.name(l.ty))
                })
                .collect();
            let ret = if f.ret == crate::types::UNIT {
                String::new()
            } else {
                format!(" -> {}", p.types.name(f.ret))
            };
            out.push((
                n.clone(),
                Kind::Method,
                format!("{n}({}){ret}", params.join(", ")),
            ));
        }
    }

    /// The colour and description of a Roblox or Luau name after a `.`.
    pub fn member_roblox(&self, recv: Recv, name: &str) -> Option<(Kind, String)> {
        let api = api();
        let p = &self.program;
        let class_member = |c: usize| class_member(c, name);
        match recv {
            Recv::Ty(t) => match p.types.get(p.types.strip_optional(t)) {
                Ty::Class(c)
                    if matches!(name, "PlayerGui" | "Backpack")
                        && api.is_a(*c as usize, api.class("Player")?) =>
                {
                    Some((
                        Kind::Property,
                        format!(
                            "Player.{name}: {name}?, a child Roblox makes; `await` waits for it"
                        ),
                    ))
                }
                Ty::Class(c) => class_member(*c as usize),
                Ty::Tag(s) | Ty::Kids(s) => class_member(*p.types.tag_bases.get(s)? as usize),
                Ty::Data(d, _) => {
                    let dt = &api.datatypes[*d as usize];
                    if let Some(t) = dt.fields.get(name) {
                        Some((Kind::Property, format!("{}.{name}: {}", dt.name, api_ty(t))))
                    } else {
                        dt.methods.get(name).map(|forms| {
                            let lines: Vec<String> = forms
                                .iter()
                                .map(|s| format!("{}.{name}{}", dt.name, sig_text(s)))
                                .collect();
                            (Kind::Method, lines.join("\n"))
                        })
                    }
                }
                Ty::Struct(s, _) if name == "copy" => {
                    let n = &p.structs[*s as usize].name;
                    Some((
                        Kind::Method,
                        format!("{n}.copy() -> {n}, a new {n} with the same field values"),
                    ))
                }
                Ty::List(_) => list_method(name).map(|d| (Kind::Method, d.to_string())),
                Ty::Map(..) => map_method(name).map(|d| (Kind::Method, d.to_string())),
                Ty::Set(_) => set_method(name).map(|d| (Kind::Method, d.to_string())),
                Ty::Lifetime => match name {
                    "end" => Some((
                        Kind::Method,
                        "Lifetime.end(), ends what is tied to it, last tied first".to_string(),
                    )),
                    "ended" => Some((
                        Kind::Event,
                        "Lifetime.ended: an event giving (), once it ends".to_string(),
                    )),
                    _ => None,
                },
                Ty::Enum(e) => Some((
                    Kind::EnumMember,
                    format!("Enum.{}.{name}", api.enums[*e as usize].name),
                )),
                _ => None,
            },
            Recv::Library(l) => {
                let lib = &api.libraries[l];
                if let Some((_, s)) = lib.functions.iter().find(|(n, _)| n == name) {
                    Some((
                        Kind::Function,
                        format!("{}.{name}{}", lib.name, sig_text(s)),
                    ))
                } else {
                    lib.consts.get(name).map(|t| {
                        (
                            Kind::Property,
                            format!("{}.{name}: {}", lib.name, api_ty(t)),
                        )
                    })
                }
            }
            Recv::DataType(d) => {
                let dt = &api.datatypes[d];
                if let Some((_, s)) = dt
                    .constructors
                    .iter()
                    .chain(&dt.statics)
                    .find(|(n, _)| n == name)
                {
                    Some((Kind::Function, format!("{}.{name}{}", dt.name, sig_text(s))))
                } else {
                    dt.consts
                        .get(name)
                        .map(|t| (Kind::Property, format!("{}.{name}: {}", dt.name, api_ty(t))))
                }
            }
            Recv::Enums => api
                .enum_index
                .contains_key(name)
                .then(|| (Kind::Enum, format!("Enum.{name}"))),
            Recv::Number(whole) if name == "parse" => Some((
                Kind::Function,
                if whole {
                    "int.parse(text) -> int?, the whole number the text holds".to_string()
                } else {
                    "number.parse(text) -> number?, the number the text holds".to_string()
                },
            )),
            Recv::RobloxEnum(e) => Some((
                Kind::EnumMember,
                format!("Enum.{}.{name}", api.enums[e].name),
            )),
            Recv::Struct(s) if p.structs[s as usize].input.is_some() && name == "of" => {
                let n = &p.structs[s as usize].name;
                Some((
                    Kind::Method,
                    format!("{n}.of(player): each action as the server last heard it from them"),
                ))
            }
            Recv::Struct(s) if p.structs[s as usize].asset => {
                let n = &p.structs[s as usize].name;
                match name {
                    "of" => Some((
                        Kind::Method,
                        format!("{n}.of(x): each asset loaded on x, once"),
                    )),
                    "animate" => Some((
                        Kind::Method,
                        format!("{n}.animate(rig) until owner: the rig's moves, until owner ends"),
                    )),
                    "animates" => Some((Kind::Method, format!("{n}.animates(rig) -> bool"))),
                    _ => None,
                }
            }
            Recv::Struct(s) if p.structs[s as usize].per_player => {
                let n = &p.structs[s as usize].name;
                match name {
                    "of" => Some((Kind::Method, format!("{n}.of(player) -> {n}?"))),
                    "added" => Some((Kind::Event, format!("{n}.added"))),
                    "reset" => Some((
                        Kind::Method,
                        format!("{n}.reset(): each player's {n} as they joined"),
                    )),
                    "mine" => Some((Kind::Property, format!("{n}.mine: {n}"))),
                    _ => None,
                }
            }
            Recv::Struct(s) if p.structs[s as usize].entity.is_some() => {
                let n = &p.structs[s as usize].name;
                match name {
                    "add" => Some((Kind::Method, format!("{n}.add(field: value) -> {n}"))),
                    "remove" => Some((Kind::Method, format!("{n}.remove(x)"))),
                    "has" => Some((Kind::Method, format!("{n}.has(x) -> bool"))),
                    "len" => Some((Kind::Method, format!("{n}.len() -> int"))),
                    _ => None,
                }
            }
            Recv::Struct(s) => {
                let n = &p.structs[s as usize].name;
                match name {
                    "add" => Some((Kind::Method, format!("{n}.add(instance, field: value)"))),
                    "remove" => Some((Kind::Method, format!("{n}.remove(x)"))),
                    "of" => Some((Kind::Method, format!("{n}.of(player) -> {n}?"))),
                    "trade" => Some((
                        Kind::Method,
                        format!("{n}.trade(a, b, fn({n}, {n})) -> bool"),
                    )),
                    "save" => Some((Kind::Method, format!("{n}.save(player) -> bool"))),
                    "hold" => Some((
                        Kind::Method,
                        format!("{n}.hold(player, until: body) -> {n}?"),
                    )),
                    "added" | "removed" | "not_loaded" => {
                        Some((Kind::Event, format!("{n}.{name}")))
                    }
                    "mine" => Some((Kind::Property, format!("{n}.mine: {n}"))),
                    _ => None,
                }
            }
            Recv::CaseValue(e, c) => {
                let e = &p.enums[e as usize];
                let case = e.cases.get(c as usize)?;
                let (_, t) = case.fields.iter().find(|(n, _)| n == name)?;
                Some((
                    Kind::Property,
                    format!("{}.{}'s {name}: {}", e.name, case.name, p.types.name(*t)),
                ))
            }
            Recv::Remote(f) => {
                let f = &p.fns[f as usize];
                match name {
                    "all" => Some((
                        Kind::Method,
                        format!("{}.all(...): to every player", f.name),
                    )),
                    "last" => Some((
                        Kind::Method,
                        format!("{}.last(player): what it last sent them, in a test", f.name),
                    )),
                    "buy" if f.product.is_some() => Some((
                        Kind::Method,
                        format!("{}.buy(): Roblox's purchase prompt, on a client", f.name),
                    )),
                    _ => None,
                }
            }
            Recv::OwnEnum(e) if name == "cases" && !p.enums[e as usize].has_data() => {
                let n = &p.enums[e as usize].name;
                Some((
                    Kind::Property,
                    format!("{n}.cases: [{n}], every case in the order written"),
                ))
            }
            Recv::OwnEnum(_) | Recv::Number(_) => None,
        }
    }

    /// What the name at a byte of the joined text means, and its span.
    pub fn meaning_at(&self, offset: u32) -> Option<(Span, Meaning)> {
        // The start of the name the offset is in, or just after.
        let b = self.file.text.as_bytes();
        let word = |c: u8| c.is_ascii_alphanumeric() || c == b'_';
        let mut start = (offset as usize).min(b.len());
        while start > 0 && word(b[start - 1]) {
            start -= 1;
        }
        let start = start as u32;
        let ix = self.index();
        if let Some(&(sp, s)) = ix.defs.get(&start) {
            return Some((sp, Meaning::Own(s)));
        }
        if let Some(&(sp, s)) = ix.uses.get(&start) {
            return Some((sp, Meaning::Own(s)));
        }
        if let Some(&(sp, r)) = ix.members.get(&start) {
            let name = self.text(sp);
            if let Some(s) = self.member_sym(r, name) {
                return Some((sp, Meaning::Own(s)));
            }
            return self
                .member_roblox(r, name)
                .map(|(k, d)| (sp, Meaning::Roblox(k, d)));
        }
        None
    }

    /// Every place the program names `sym`, its declaration first.
    pub fn references(&self, sym: Sym) -> Vec<Span> {
        let mut out: Vec<Span> = self.def_span(sym).into_iter().collect();
        out.extend(
            self.names
                .uses
                .iter()
                .filter(|(_, s)| *s == sym)
                .map(|(sp, _)| *sp),
        );
        for &(sp, r) in &self.names.members {
            if self.member_sym(r, self.text(sp)) == Some(sym) {
                out.push(sp);
            }
        }
        let mut seen = HashSet::new();
        out.retain(|sp| seen.insert(sp.start));
        out
    }

    /// Each place that takes a case, or one added to the enum now, without
    /// naming it (`cases.rs`); none for any other name.
    pub fn takers(&self, sym: Sym) -> Vec<cases::Place> {
        let (e, case) = match sym {
            Sym::Case(e, c) => (e, Some(c)),
            Sym::Enum(e) => (e, None),
            _ => return Vec::new(),
        };
        cases::Cases::new(&self.tree, &self.program, &self.names, &self.file).takers(e, case)
    }

    /// The colour a name of the program has, with `declaration` where it is
    /// declared.
    fn own_kind(&self, sym: Sym) -> (Kind, u32) {
        let p = &self.program;
        match sym {
            Sym::Local(l) => {
                let local = &p.locals[l as usize];
                let param = p.fns.iter().any(|f| f.params.contains(&l));
                let kind = if matches!(p.types.get(local.ty), Ty::Fn(..)) {
                    Kind::Function
                } else if param {
                    Kind::Parameter
                } else {
                    Kind::Variable
                };
                (kind, if local.mutable { 0 } else { READONLY })
            }
            Sym::Fn(f) if p.fns[f as usize].event => (Kind::Event, 0),
            Sym::Fn(_) => (Kind::Function, 0),
            Sym::Struct(_) => (Kind::Struct, 0),
            Sym::Enum(_) => (Kind::Enum, 0),
            Sym::Field(..) => (Kind::Property, 0),
            Sym::Case(..) => (Kind::EnumMember, 0),
            Sym::TypeParam(_) => (Kind::TypeParameter, 0),
            Sym::Alias(_) | Sym::Trait(_) => (Kind::Type, 0),
            Sym::TraitFn(..) => (Kind::Method, 0),
        }
    }

    /// The colour of a name nothing in the program declares: Roblox's,
    /// Luau's, or Rivet's own.
    fn global_kind(name: &str) -> Option<(Kind, u32)> {
        let api = api();
        if BUILTINS.contains(&name) {
            return Some((Kind::Function, LIBRARY));
        }
        if matches!(
            name,
            "int"
                | "number"
                | "string"
                | "bool"
                | "buffer"
                | "any"
                | "Result"
                | "Set"
                | "Character"
                | "Aim"
                | "Iterator"
                | "Moves"
                | "Image"
                | "block"
        ) {
            return Some((Kind::Type, LIBRARY));
        }
        if name == "Enum" || api.library_index.contains_key(name) {
            return Some((Kind::Namespace, LIBRARY));
        }
        if matches!(name, "workspace" | "game" | "script") {
            return Some((Kind::Variable, LIBRARY | READONLY));
        }
        if let Some(c) = api.class(name) {
            return Some((
                if api.classes[c].service {
                    Kind::Variable
                } else {
                    Kind::Class
                },
                LIBRARY,
            ));
        }
        if api.datatype_index.contains_key(name) {
            return Some((Kind::Class, LIBRARY));
        }
        None
    }

    /// The colours of one part (file) of the program, in its own offsets.
    /// `fallback` colours names by their text when this analysis could not
    /// read the program: the colours of the last analysis that could.
    pub fn colours(&self, part: usize, fallback: &HashMap<String, (Kind, u32)>) -> Vec<Colour> {
        let text = self.part_text(part);
        let base = self.file.parts[part].start;
        let tokens = lex_lenient(text);
        let ix = self.index();
        let mut out = Vec::new();
        // Inside `use a.b.{...}`, before the `{`: the file's path.
        let mut in_use = false;
        // Inside `@was(...)` or `@limit(...)`: the option's name, how many
        // brackets were open at its `(`, and whether a value came yet.
        let mut attr: Option<(String, u32, bool)> = None;
        let mut depth = 0u32;
        for (i, t) in tokens.iter().enumerate() {
            let (start, end) = (t.span.start, t.span.end);
            match t.tok {
                Tok::Use => in_use = true,
                Tok::LBrace | Tok::Newline => in_use = false,
                Tok::LParen => {
                    depth += 1;
                    if let (Some(Tok::Name(a)), Some(Tok::At)) = (
                        i.checked_sub(1).map(|j| &tokens[j].tok),
                        i.checked_sub(2).map(|j| &tokens[j].tok),
                    ) {
                        attr = Some((a.clone(), depth, false));
                    }
                }
                Tok::RParen => {
                    if attr.as_ref().is_some_and(|a| a.1 == depth) {
                        attr = None;
                    }
                    depth = depth.saturating_sub(1);
                }
                Tok::Comma => {
                    if let Some(a) = attr.as_mut() {
                        a.2 = true;
                    }
                }
                _ => {}
            }
            let mut put = |kind, mods| {
                out.push(Colour {
                    start,
                    end,
                    kind,
                    mods,
                })
            };
            match &t.tok {
                Tok::Name(name) => {
                    let at = base + start;
                    let prev = i.checked_sub(1).map(|j| &tokens[j].tok);
                    let next = tokens.get(i + 1).map(|t| &t.tok);
                    let in_attr = attr.as_ref().filter(|a| a.1 == depth);
                    let colour = if in_use {
                        Some((Kind::Namespace, 0))
                    } else if let Some((a, _, later)) = in_attr
                        && a == "was"
                        && !later
                    {
                        Some((Kind::Property, 0))
                    } else if let Some((a, _, false)) = in_attr
                        && a == "sent"
                        && name == "never"
                    {
                        Some((Kind::Keyword, 0))
                    } else if in_attr.is_some() && next == Some(&Tok::Colon) {
                        Some((Kind::Parameter, 0))
                    } else if prev == Some(&Tok::At) {
                        Some((Kind::Decorator, 0))
                    } else if matches!(prev, Some(Tok::Break | Tok::Continue))
                        || (next == Some(&Tok::Colon)
                            && matches!(
                                tokens.get(i + 2).map(|t| &t.tok),
                                Some(Tok::For | Tok::While | Tok::Loop)
                            ))
                    {
                        // A loop's name, `outer: for ...` and `break outer`.
                        Some((Kind::Variable, 0))
                    } else if lines_head(&tokens, i) {
                        // `text Say in Spanish`, and `pub` before it.
                        Some((Kind::Keyword, 0))
                    } else if MODIFIERS.contains(&name.as_str())
                        && matches!(
                            next,
                            Some(
                                Tok::Fn
                                    | Tok::Struct
                                    | Tok::Enum
                                    | Tok::Let
                                    | Tok::Var
                                    | Tok::Type
                                    | Tok::Trait
                                    | Tok::Name(_)
                            )
                        )
                        && (!matches!(next, Some(Tok::Name(n)) if !MODIFIERS.contains(&n.as_str())))
                    {
                        Some((Kind::Keyword, 0))
                    } else if let Some(&(_, s)) = ix.defs.get(&at) {
                        let (k, m) = self.own_kind(s);
                        Some((k, m | DECLARATION))
                    } else if let Some(&(_, s)) = ix.uses.get(&at) {
                        Some(self.own_kind(s))
                    } else if let Some(&(_, r)) = ix.members.get(&at) {
                        match self.member_sym(r, name) {
                            Some(s) => Some(self.own_kind(s)),
                            None => self.member_roblox(r, name).map(|(k, _)| (k, LIBRARY)),
                        }
                    } else if name == "life" && prev == Some(&Tok::Until) {
                        // A player struct's field `until life`: the player's
                        // life, which no name holds.
                        Some((Kind::Keyword, 0))
                    } else if prev == Some(&Tok::Dot)
                        && i >= 2
                        && name == "now"
                        && matches!(&tokens[i - 2].tok, Tok::Name(m) if m == "Moment")
                    {
                        // `Moment.now()`, the clock every side shares.
                        Some((Kind::Function, LIBRARY))
                    } else if prev == Some(&Tok::Dot)
                        && i >= 2
                        && matches!(&tokens[i - 2].tok, Tok::Name(e) if e == "Enum")
                        && crate::roblox::api().enum_index.contains_key(name)
                    {
                        // A Roblox enum named as a type, `m: Enum.Material`.
                        Some((Kind::Enum, LIBRARY))
                    } else if !self.parsed || self.is_broken(at) {
                        fallback
                            .get(name)
                            .copied()
                            .or_else(|| Self::global_kind(name))
                    } else if prev == Some(&Tok::Dot) || prev == Some(&Tok::QDot) {
                        None
                    } else if depth > 0 && next == Some(&Tok::Colon) {
                        // A label no function of the program declares, as in
                        // `join("Ana", at: spot)`.
                        Some((Kind::Parameter, 0))
                    } else {
                        Self::global_kind(name)
                    };
                    if let Some((k, m)) = colour {
                        put(k, m);
                    }
                }
                Tok::Number(..) => put(Kind::Number, 0),
                Tok::String(_) | Tok::StrStart(_) | Tok::StrMid(_) | Tok::StrEnd(_) => {
                    put(Kind::String, 0)
                }
                Tok::True | Tok::False | Tok::Nil | Tok::SelfKw => put(Kind::Keyword, 0),
                Tok::And | Tok::Or | Tok::Not | Tok::Is | Tok::As | Tok::AsOpt => {
                    put(Kind::Keyword, 0)
                }
                Tok::Newline | Tok::Eof => {}
                _ if lexer::keywords().any(|k| k == &text[start as usize..end as usize]) => {
                    put(Kind::Keyword, 0)
                }
                Tok::Eq
                | Tok::PlusEq
                | Tok::MinusEq
                | Tok::StarEq
                | Tok::SlashEq
                | Tok::SlashSlashEq
                | Tok::PercentEq
                | Tok::CaretEq
                | Tok::EqEq
                | Tok::Ne
                | Tok::Lt
                | Tok::Le
                | Tok::Gt
                | Tok::Ge
                | Tok::Plus
                | Tok::Minus
                | Tok::Star
                | Tok::Slash
                | Tok::SlashSlash
                | Tok::Percent
                | Tok::Caret
                | Tok::QQ
                | Tok::Arrow
                | Tok::FatArrow
                | Tok::DotDot
                | Tok::DotDotDot
                | Tok::Bang
                | Tok::Question => put(Kind::Operator, 0),
                _ => {}
            }
        }
        // Comments: `--` where no token is, to the end of the line.
        let covered: Vec<(u32, u32)> = tokens
            .iter()
            .filter(|t| !matches!(t.tok, Tok::Newline | Tok::Eof))
            .map(|t| (t.span.start, t.span.end))
            .collect();
        let bytes = text.as_bytes();
        let mut k = 0;
        let mut i = 0usize;
        while i + 1 < bytes.len() {
            while k < covered.len() && covered[k].1 as usize <= i {
                k += 1;
            }
            if k < covered.len() && covered[k].0 as usize <= i {
                i = covered[k].1 as usize;
                continue;
            }
            if bytes[i] == b'-' && bytes[i + 1] == b'-' {
                let end = text[i..].find('\n').map_or(text.len(), |e| i + e);
                let end = if text[..end].ends_with('\r') {
                    end - 1
                } else {
                    end
                };
                out.push(Colour {
                    start: i as u32,
                    end: end as u32,
                    kind: Kind::Comment,
                    mods: 0,
                });
                i = end;
                continue;
            }
            i += 1;
        }
        out.sort_by_key(|c| c.start);
        out
    }

    /// Whether a byte is in what was left out so the rest parses.
    pub fn is_broken(&self, at: u32) -> bool {
        self.broken.iter().any(|s| s.start <= at && at < s.end)
    }

    /// Each name's colour by its text, for `colours`' fallback.
    pub fn name_colours(&self) -> &HashMap<String, (Kind, u32)> {
        self.by_text.get_or_init(|| self.make_name_colours())
    }

    fn make_name_colours(&self) -> HashMap<String, (Kind, u32)> {
        let mut out = HashMap::new();
        for part in 0..self.file.parts.len() {
            let text = self.part_text(part);
            for c in self.colours(part, &HashMap::new()) {
                if matches!(
                    c.kind,
                    Kind::Keyword
                        | Kind::Comment
                        | Kind::String
                        | Kind::Number
                        | Kind::Operator
                        | Kind::Decorator
                ) {
                    continue;
                }
                let name = &text[c.start as usize..c.end as usize];
                out.insert(name.to_string(), (c.kind, c.mods & !DECLARATION));
            }
        }
        out
    }

    /// A short description of what a name means, in Rivet, for hovering.
    pub fn describe(&self, meaning: &Meaning) -> String {
        let p = &self.program;
        let ty = |t: TypeId| p.types.name(t);
        match meaning {
            Meaning::Roblox(_, d) => d.clone(),
            Meaning::Own(sym) => match *sym {
                Sym::Local(l) => {
                    let local = &p.locals[l as usize];
                    let word = if p.fns.iter().any(|f| f.params.contains(&l)) {
                        ""
                    } else if local.mutable {
                        "var "
                    } else {
                        "let "
                    };
                    let side = if p.synced.iter().any(|s| s.0 == l) {
                        "synced "
                    } else if local.side == crate::typed::Side::Client {
                        "client "
                    } else {
                        ""
                    };
                    format!("{side}{word}{}: {}", local.name, ty(local.ty))
                }
                Sym::Fn(f) => {
                    let f = &p.fns[f as usize];
                    let words = match (f.side, f.remote) {
                        _ if f.event => "event ",
                        _ if f.ruling.is_some() => "saved remote ",
                        (_, crate::typed::Remote::Server) => "server remote ",
                        (_, crate::typed::Remote::Client) => "client remote ",
                        (crate::typed::Side::Server, _) => "server ",
                        (crate::typed::Side::Client, _) => "client ",
                        _ => "",
                    };
                    let generics = if f.generics.is_empty() {
                        String::new()
                    } else {
                        format!(
                            "[{}]",
                            f.generics
                                .iter()
                                .map(|&g| ty(g))
                                .collect::<Vec<_>>()
                                .join(", ")
                        )
                    };
                    let last = f.params.len().saturating_sub(1);
                    let params: Vec<String> = f
                        .params
                        .iter()
                        .enumerate()
                        .map(|(i, &l)| {
                            let l = &p.locals[l as usize];
                            match p.types.get(l.ty) {
                                // `prices: int...`, a list inside.
                                crate::types::Ty::List(e) if f.many && i == last => {
                                    format!("{}: {}...", l.name, ty(*e))
                                }
                                _ => format!("{}: {}", l.name, ty(l.ty)),
                            }
                        })
                        .collect();
                    let ret = if f.ret == crate::types::UNIT {
                        String::new()
                    } else {
                        format!(" -> {}", ty(f.ret))
                    };
                    format!("{words}fn {}{generics}({}){ret}", f.name, params.join(", "))
                }
                Sym::Struct(s) => {
                    let d = &p.structs[s as usize];
                    let word = if d.saved {
                        "saved struct".to_string()
                    } else if d.entity == Some(crate::typed::Side::Client) {
                        "client entity struct".to_string()
                    } else if d.entity.is_some() {
                        "entity struct".to_string()
                    } else if let Some(c) = d.tag {
                        format!("tag struct {}: {}", d.name, api().classes[c as usize].name)
                    } else {
                        "struct".to_string()
                    };
                    let head = if d.tag.is_some() {
                        word
                    } else {
                        format!("{word} {}", d.name)
                    };
                    let fields: Vec<String> = d
                        .fields
                        .iter()
                        .map(|(n, t, _)| {
                            let own = d.private.iter().any(|(p, _)| p == n);
                            let mark = if own { "@private " } else { "" };
                            format!("    {mark}{n}: {}", ty(*t))
                        })
                        .collect();
                    format!("{head} {{\n{}\n}}", fields.join("\n"))
                }
                Sym::Enum(e) => {
                    let d = &p.enums[e as usize];
                    let cases: Vec<String> = d
                        .cases
                        .iter()
                        .map(|c| format!("    {}", self.case_text(c)))
                        .collect();
                    format!("enum {} {{\n{}\n}}", d.name, cases.join("\n"))
                }
                Sym::Field(s, i) => {
                    let d = &p.structs[s as usize];
                    let (n, t, _) = &d.fields[i as usize];
                    format!("{}.{n}: {}", d.name, ty(*t))
                }
                Sym::Case(e, i) => {
                    let d = &p.enums[e as usize];
                    format!("{}.{}", d.name, self.case_text(&d.cases[i as usize]))
                }
                Sym::TypeParam(t) => format!("type parameter {}", ty(t)),
                Sym::Alias(a) => {
                    let (name, t) = &p.aliases[a as usize];
                    format!("type {name} = {}", ty(*t))
                }
                Sym::Trait(t) => {
                    let (name, methods) = &p.traits[t as usize];
                    let ms: Vec<String> = methods.iter().map(|m| format!("    {m}")).collect();
                    format!("trait {name} {{\n{}\n}}", ms.join("\n"))
                }
                Sym::TraitFn(t, i) => {
                    let (name, methods) = &p.traits[t as usize];
                    format!("{name}: {}", methods[i as usize])
                }
            },
        }
    }

    fn case_text(&self, c: &crate::typed::CaseDef) -> String {
        if c.fields.is_empty() {
            return c.name.clone();
        }
        let fs: Vec<String> = c
            .fields
            .iter()
            .map(|(n, t)| {
                if n.is_empty() {
                    self.program.types.name(*t)
                } else {
                    format!("{n}: {}", self.program.types.name(*t))
                }
            })
            .collect();
        format!("{}({})", c.name, fs.join(", "))
    }

    /// What can follow a `.` on this receiver: each name, its colour, and a
    /// short description.
    pub fn members_of(&self, recv: Recv) -> Vec<(String, Kind, String)> {
        let api = api();
        let p = &self.program;
        let mut out: Vec<(String, Kind, String)> = Vec::new();
        let mut names: Vec<String> = Vec::new();
        let struct_fields = |s: u32, out: &mut Vec<_>| {
            for (n, t, _) in &p.structs[s as usize].fields {
                out.push((
                    n.to_string(),
                    Kind::Property,
                    format!("{n}: {}", p.types.name(*t)),
                ));
            }
        };
        match recv {
            Recv::Ty(t) => match p.types.get(p.types.strip_optional(t)) {
                Ty::Struct(s, _) => {
                    struct_fields(*s, &mut out);
                    self.struct_fns(*s, true, &mut out);
                    if !p.structs[*s as usize].saved {
                        names = vec!["copy".to_string()];
                    }
                }
                Ty::Entity(s) => struct_fields(*s, &mut out),
                Ty::Tag(s) | Ty::Kids(s) => {
                    struct_fields(*s, &mut out);
                    if let Some(&c) = p.types.tag_bases.get(s) {
                        self.class_fns(c, &mut out);
                        names = api
                            .member_names(c as usize)
                            .into_iter()
                            .map(String::from)
                            .collect();
                    }
                }
                Ty::Class(c) => {
                    names = api
                        .member_names(*c as usize)
                        .into_iter()
                        .map(String::from)
                        .collect();
                    self.class_fns(*c, &mut out);
                    // The framework's methods the game reads without `use`,
                    // before it names one and its file is part of it.
                    for (own, line) in crate::check::given_methods(*c) {
                        if !out.iter().any(|(n, _, _)| n == own) {
                            out.push((own.to_string(), Kind::Method, line.to_string()));
                        }
                    }
                }
                Ty::Data(d, _) => {
                    let dt = &api.datatypes[*d as usize];
                    names = dt.fields.keys().chain(dt.methods.keys()).cloned().collect();
                }
                Ty::List(_) => {
                    names = [
                        "len",
                        "push",
                        "pop",
                        "clear",
                        "retain",
                        "sort",
                        "remove",
                        "join",
                        "copy",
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
                        "enumerate",
                    ]
                    .map(String::from)
                    .to_vec()
                }
                Ty::Map(..) => {
                    names = ["len", "remove", "clear", "copy"]
                        .map(String::from)
                        .to_vec()
                }
                Ty::Set(_) => {
                    names = ["add", "remove", "has", "len", "clear", "copy"]
                        .map(String::from)
                        .to_vec()
                }
                Ty::OwnEnum(e, _) => {
                    for c in &p.enums[*e as usize].cases {
                        out.push((c.name.clone(), Kind::EnumMember, self.case_text(c)));
                    }
                    self.type_fns(&p.enums[*e as usize].methods, true, &mut out);
                }
                Ty::Enum(e) => {
                    names = api.enums[*e as usize]
                        .items
                        .iter()
                        .map(|(n, _)| n.clone())
                        .collect()
                }
                _ => {}
            },
            Recv::OwnEnum(e) => {
                for c in &p.enums[e as usize].cases {
                    out.push((c.name.clone(), Kind::EnumMember, self.case_text(c)));
                }
                self.type_fns(&p.enums[e as usize].methods, false, &mut out);
                if !p.enums[e as usize].has_data() {
                    names = vec!["cases".to_string()];
                }
            }
            Recv::Library(l) => {
                let lib = &api.libraries[l];
                names = lib
                    .functions
                    .iter()
                    .map(|(n, _)| n.clone())
                    .chain(lib.consts.keys().cloned())
                    .collect();
            }
            Recv::DataType(d) => {
                let dt = &api.datatypes[d];
                names = dt
                    .constructors
                    .iter()
                    .chain(&dt.statics)
                    .map(|(n, _)| n.clone())
                    .chain(dt.consts.keys().cloned())
                    .collect();
            }
            Recv::Enums => names = api.enums.iter().map(|e| e.name.clone()).collect(),
            Recv::RobloxEnum(e) => {
                names = api.enums[e].items.iter().map(|(n, _)| n.clone()).collect()
            }
            Recv::CaseValue(e, c) => {
                if let Some(case) = p.enums[e as usize].cases.get(c as usize) {
                    names = case
                        .fields
                        .iter()
                        .map(|(n, _)| n.clone())
                        .filter(|n| !n.is_empty())
                        .collect();
                }
            }
            Recv::Remote(f) if p.fns[f as usize].product.is_some() => {
                names = vec!["buy".to_string()]
            }
            Recv::Remote(_) => names = vec!["all".to_string(), "last".to_string()],
            Recv::Number(_) => names = vec!["parse".to_string()],
            Recv::Struct(s) => {
                let d = &p.structs[s as usize];
                names = if d.entity.is_some() {
                    ["add", "remove", "has", "len"].map(String::from).to_vec()
                } else if d.tag.is_some() {
                    ["add", "remove", "added", "removed"]
                        .map(String::from)
                        .to_vec()
                } else if d.saved {
                    ["of", "save", "hold", "trade", "added", "not_loaded", "mine"]
                        .map(String::from)
                        .to_vec()
                } else if d.per_player {
                    ["of", "added", "reset", "mine"].map(String::from).to_vec()
                } else {
                    self.struct_fns(s, false, &mut out);
                    Vec::new()
                };
            }
        }
        for n in names {
            if out.iter().any(|(m, _, _)| *m == n) {
                continue;
            }
            if let Some((k, d)) = self.member_roblox(recv, &n) {
                out.push((n, k, d));
            }
        }
        out.sort_by(|a, b| a.0.cmp(&b.0));
        out.dedup_by(|a, b| a.0 == b.0);
        out
    }

    /// The names that can be typed where the checker noted a scope, with
    /// Rivet's and Roblox's own after the program's.
    pub fn scope_names(&self) -> Vec<(String, Kind, String)> {
        let api = api();
        let mut out = Vec::new();
        let Some((want, scope)) = &self.names.scope else {
            return out;
        };
        let mut seen = HashSet::new();
        for (n, s) in scope {
            if seen.insert(n.clone()) {
                let (k, _) = self.own_kind(*s);
                out.push((n.clone(), k, self.describe(&Meaning::Own(*s))));
            }
        }
        let mut add = |n: &str, k: Kind, d: String, out: &mut Vec<_>| {
            if seen.insert(n.to_string()) {
                out.push((n.to_string(), k, d));
            }
        };
        match want {
            Want::Type => {
                for n in [
                    "int", "number", "string", "bool", "buffer", "any", "Result", "Set", "block",
                    "Moment", "Rich", "Lifetime",
                ] {
                    add(n, Kind::Type, format!("{n}, Rivet's own"), &mut out);
                }
                add(
                    "Character",
                    Kind::Type,
                    "Character, a player's character: a Model with Humanoid, HumanoidRootPart and Head?".to_string(),
                    &mut out,
                );
                add(
                    "Aim",
                    Kind::Type,
                    "Aim, an input struct's button whose press says where the player aims: at: Vector3, part: BasePart?".to_string(),
                    &mut out,
                );
                for c in &api.classes {
                    add(
                        &c.name,
                        Kind::Class,
                        format!("Roblox class {}", c.name),
                        &mut out,
                    );
                }
                for d in &api.datatypes {
                    add(
                        &d.name,
                        Kind::Class,
                        format!("Roblox data type {}", d.name),
                        &mut out,
                    );
                }
            }
            Want::Value => {
                for &b in BUILTINS {
                    add(b, Kind::Function, format!("{b}, Rivet's own"), &mut out);
                }
                for n in ["workspace", "game", "Enum"] {
                    add(n, Kind::Variable, format!("{n}, Roblox's"), &mut out);
                }
                for l in &api.libraries {
                    add(
                        &l.name,
                        Kind::Namespace,
                        format!("Luau library {}", l.name),
                        &mut out,
                    );
                }
                for d in &api.datatypes {
                    add(
                        &d.name,
                        Kind::Class,
                        format!("Roblox data type {}", d.name),
                        &mut out,
                    );
                }
                for c in api.classes.iter().filter(|c| c.service || c.creatable) {
                    let what = if c.service { "service" } else { "class" };
                    add(
                        &c.name,
                        if c.service {
                            Kind::Variable
                        } else {
                            Kind::Class
                        },
                        format!("Roblox {what} {}", c.name),
                        &mut out,
                    );
                }
                for k in lexer::keywords() {
                    add(k, Kind::Keyword, String::new(), &mut out);
                }
            }
        }
        out
    }
}

/// A file's tokens, up to its first mistake when it has one: a string left
/// open colours what came before it.
pub fn lex_lenient(text: &str) -> Vec<lexer::Token> {
    // Each bracket left open takes a cut of its own, the innermost first.
    let mut text = text;
    loop {
        let d = match lexer::lex(text) {
            Ok(tokens) => return tokens,
            Err(d) => d,
        };
        let mut cut = d.span.start as usize;
        if cut >= text.len() {
            return Vec::new();
        }
        while !text.is_char_boundary(cut) {
            cut -= 1;
        }
        text = &text[..cut];
    }
}

pub fn list_method(name: &str) -> Option<&'static str> {
    Some(match name {
        "len" => "list.len() -> int",
        "push" => "list.push(value)",
        "clear" => "list.clear()",
        "retain" => "list.retain(|value| keep)",
        "sort" => "list.sort(|a, b| a before b), keeping the order of values neither is before",
        "remove" => "list.remove(i) -> value",
        "join" => "list.join(sep) -> string",
        "copy" => "list.copy() -> list, a new list of the same items",
        "[a..b]" => "list[a..b] -> list, a new list of the items at a to b; stops past either end",
        "pop" => "list.pop() -> value?, the last one taken out, or nil",
        "first" => "list.first() -> value?, or nil when there is none",
        "last" => "list.last() -> value?, or nil when there is none",
        "contains" => "list.contains(value) -> bool",
        "any" => "list.any(|value| wanted) -> bool, whether it says yes to one",
        "all" => {
            "list.all(|value| wanted) -> bool, whether it says yes to each; yes for an empty list"
        }
        "count" => "list.count(|value| wanted) -> int, how many it says yes to",
        "find" => "list.find(|value| wanted) -> value?, the first one, or nil",
        "least" => {
            "list.least(|value| number) -> value?, the one with the least number, or nil; one given nil doesn't count"
        }
        "filter" => "list.filter(|value| keep) -> list, a new list of those kept",
        "map" => "list.map(|value| made) -> list, a new list of what each made",
        "enumerate" => {
            "for (i, value) in list.enumerate(), each value with its place, from 1; only after `for`"
        }
        _ => return None,
    })
}

pub fn map_method(name: &str) -> Option<&'static str> {
    Some(match name {
        "len" => "map.len() -> int",
        "remove" => "map.remove(key)",
        "clear" => "map.clear()",
        "copy" => "map.copy() -> map, a new map of the same entries",
        _ => return None,
    })
}

pub fn set_method(name: &str) -> Option<&'static str> {
    Some(match name {
        "add" => "set.add(value)",
        "remove" => "set.remove(value)",
        "has" => "set.has(value) -> bool",
        "len" => "set.len() -> int",
        "clear" => "set.clear()",
        "copy" => "set.copy() -> set, a new set of the same values",
        _ => return None,
    })
}

/// A Roblox type as Rivet writes it.
pub fn api_ty(t: &ApiType) -> String {
    match t {
        ApiType::Int => "int".into(),
        ApiType::Number => "number".into(),
        ApiType::String => "string".into(),
        ApiType::Bool => "bool".into(),
        ApiType::Unit => "()".into(),
        ApiType::Any => "any".into(),
        ApiType::Buffer => "buffer".into(),
        ApiType::Named(n) => n.clone(),
        ApiType::Enum(e) => format!("Enum.{e}"),
        ApiType::Optional(t) if matches!(**t, ApiType::Fn(..)) => format!("({})?", api_ty(t)),
        ApiType::Optional(t) => format!("{}?", api_ty(t)),
        ApiType::List(t) => format!("[{}]", api_ty(t)),
        ApiType::Tuple(ts) => format!("({})", ts.iter().map(api_ty).collect::<Vec<_>>().join(", ")),
        ApiType::Map(k, v) => format!("[{}: {}]", api_ty(k), api_ty(v)),
        ApiType::Fn(ps, r) => format!(
            "fn({}) -> {}",
            ps.iter().map(api_ty).collect::<Vec<_>>().join(", "),
            api_ty(r)
        ),
        ApiType::Event(ps) => format!(
            "event({})",
            ps.iter().map(api_ty).collect::<Vec<_>>().join(", ")
        ),
        ApiType::Same => "Self".into(),
        ApiType::Param(n) => n.clone(),
        ApiType::Generic(n, args) => format!(
            "{n}[{}]",
            args.iter().map(api_ty).collect::<Vec<_>>().join(", ")
        ),
    }
}

pub fn sig_text(s: &Sig) -> String {
    let mut ps: Vec<String> = s
        .params
        .iter()
        .map(|p| {
            format!(
                "{}{}: {}",
                p.name,
                if p.optional { "?" } else { "" },
                api_ty(&p.ty)
            )
        })
        .collect();
    if let Some(r) = &s.rest {
        ps.push(format!("...: {}", api_ty(r)));
    }
    let ret = if s.ret == ApiType::Unit {
        String::new()
    } else {
        format!(" -> {}{}", if s.each { "..." } else { "" }, api_ty(&s.ret))
    };
    let generics = if s.generics.is_empty() {
        String::new()
    } else {
        format!("[{}]", s.generics.join(", "))
    };
    format!(
        "{generics}({}){ret}{}",
        ps.join(", "),
        if s.yields { " (waits)" } else { "" }
    )
}

/// A member of a Roblox class, or of the classes it inherits, as Rivet
/// types it: its colour and a line saying what it is.
pub fn class_member(c: usize, name: &str) -> Option<(Kind, String)> {
    if let Some((_, line)) = crate::check::given_methods(c as u32)
        .into_iter()
        .find(|(n, _)| *n == name)
    {
        return Some((Kind::Method, line.to_string()));
    }
    let api = api();
    let (owner, m) = api.member(c, name)?;
    let owner = &api.classes[owner].name;
    Some(match m {
        Member::Prop { ty, readonly } => (
            Kind::Property,
            format!(
                "{owner}.{name}: {}{}",
                api_ty(ty),
                if *readonly { " (read only)" } else { "" }
            ),
        ),
        Member::Method(sig) | Member::Callback(sig) => {
            (Kind::Method, format!("{owner}.{name}{}", sig_text(sig)))
        }
        Member::Event(ps) => (
            Kind::Event,
            format!(
                "{owner}.{name}: an event giving ({})",
                ps.iter()
                    .map(|p| format!("{}: {}", p.name, api_ty(&p.ty)))
                    .collect::<Vec<_>>()
                    .join(", ")
            ),
        ),
    })
}

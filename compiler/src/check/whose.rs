//! Whose a type is. Each file names its own types, so two of a game's files,
//! or a file and Rivet's framework, may each have a `Way`:
//!
//! - in the Luau, which is one module, each takes a name of its own;
//! - a file that wants both calls one of them another way,
//!   `use rivet.moves.{Way as MoveWay}`;
//! - a message calls a type as the file it is in does, and one that file has
//!   no name for by where it is: `rivet.moves.Way`.
//!
//! What a save or a place knows by its name is named once in the whole game:
//! a remote, a synced name, a `saved`, `tag`, `input` or `asset` struct, and
//! a game's lines.

use super::*;
use crate::types::Named;

/// A name the whole game has once, where it is and what.
#[derive(Clone, Copy)]
pub(super) struct GameName {
    file: usize,
    at: Span,
    what: &'static str,
    lasts: bool,
}

/// A type two files may have under one name: its name, what it is, whether
/// its name is the whole game's, and its file.
pub(super) type NamedType<'a> = (&'a str, Sym, bool, usize);

impl Checker<'_> {
    /// Names apart, for the Luau, the types several files have under one
    /// name. One whose name is the whole game's keeps it, else the first of
    /// the game's own, else the first of the framework's; each of the others
    /// is named by its file too, `Way_rivet_moves`, so its name is the same
    /// in every build, whatever the other files are.
    pub(super) fn name_apart(&mut self, types: &[NamedType]) {
        let mut types = types.to_vec();
        types.sort_by_key(|&(_, _, whole, m)| (self.rivets(m), !whole));
        let mut taken: HashSet<String> = types.iter().map(|t| t.0.to_string()).collect();
        let mut seen = HashSet::default();
        for (name, sym, _, m) in types {
            if seen.insert(name) {
                continue;
            }
            let file = self.parts[m].module.replace(['.', '/', '-'], "_");
            let own = format!("{name}_{file}");
            let own = std::iter::once(own.clone())
                .chain((2..).map(|n| format!("{own}_{n}")))
                .find(|n| taken.insert(n.clone()))
                .unwrap();
            match sym {
                Sym::Struct(s) => _ = self.p.struct_again.insert(s, own),
                Sym::Enum(e) => _ = self.p.enum_again.insert(e, own),
                _ => {}
            }
        }
    }

    /// The framework's remotes a game has one of the same name of: Roblox
    /// knows the game's by its name, and the framework's by its file's too.
    pub(super) fn remotes_apart(&mut self) {
        let mut games: HashSet<&str> = HashSet::default();
        let mut rivets: Vec<(FnId, usize)> = Vec::new();
        for (f, def) in self.p.fns.iter().enumerate() {
            if def.remote == Remote::No {
                continue;
            }
            let m = self.module_of(def.span);
            if self.rivets(m) {
                rivets.push((f as FnId, m));
            } else {
                games.insert(&def.name);
            }
        }
        rivets.retain(|&(f, _)| games.contains(self.p.fns[f as usize].name.as_str()));
        for (f, m) in rivets {
            let file = self.parts[m].module.replace('.', "_");
            let own = format!("{}_{file}", self.p.fns[f as usize].name);
            self.p.fn_again.insert(f, own);
        }
    }

    /// Notes a name the whole game has once, or says who has it: `what` it
    /// is, and whether it `lasts`, known by a save or a place beyond one
    /// build of the game, so that Rivet's framework can't call its own
    /// another way.
    pub(super) fn game_name(&mut self, name: &tree::Name, what: &'static str, lasts: bool) -> bool {
        if self.parts.len() <= 1 {
            return true;
        }
        let m = self.cur;
        let rivets = self.rivets(m);
        if let Some(&theirs) = self.game_names.get(&(!rivets, name.text.clone()))
            && lasts
            && theirs.lasts
        {
            // The game's line is the one to change, whichever came first.
            let (at, file, what) = if rivets {
                (theirs.at, m, what)
            } else {
                (name.span, theirs.file, theirs.what)
            };
            let msg = format!(
                "`{}` is {what} of Rivet's own {} too, which this game uses, and saves and places know it by that name",
                name.text,
                self.file_name(file)
            );
            self.diags
                .push(Diagnostic::new(at, msg).help("give this one another name"));
            return true;
        }
        match self.game_names.get(&(rivets, name.text.clone())) {
            Some(&first) if first.file != m => {
                let msg = format!(
                    "`{}` is already {} in {}, which {} by its name, so a game has one of each name",
                    name.text,
                    first.what,
                    self.file_name(first.file),
                    match first.what {
                        "a saved struct" => "saves know",
                        "a set of lines" => "its other languages know",
                        _ => "Roblox knows",
                    }
                );
                self.diags
                    .push(Diagnostic::new(name.span, msg).help("give this one another name"));
                false
            }
            _ => {
                let given = GameName {
                    file: m,
                    at: name.span,
                    what,
                    lasts,
                };
                self.game_names.insert((rivets, name.text.clone()), given);
                true
            }
        }
    }

    /// The files that have a name this one doesn't, the `pub` ones when there
    /// are any, and how to bring in the first's.
    pub(super) fn elsewhere(&self, name: &str) -> Option<String> {
        let has = |public: bool| -> Vec<usize> {
            (0..self.declared.len())
                .filter(|&m| {
                    m != self.cur && self.declared[m].get(name).is_some_and(|d| d.1 == public)
                })
                .collect()
        };
        let (files, public) = match has(true) {
            some if !some.is_empty() => (some, true),
            _ => (has(false), false),
        };
        let first = &self.parts[*files.first()?].module;
        let mark = if public {
            ""
        } else {
            "mark it `pub` there, then "
        };
        let names: Vec<String> = files.iter().map(|&m| self.file_name(m)).collect();
        let (last, rest) = names.split_last()?;
        let names = if rest.is_empty() {
            last.clone()
        } else {
            format!("{} and {last}", rest.join(", "))
        };
        Some(format!(
            "`{name}` is in {names}: {mark}`use {first}.{{{name}}}`"
        ))
    }

    /// A `use` of a name this file has already: `msg`, and the way both fit.
    pub(super) fn taken_name(&mut self, used: &tree::Used, msg: String, file: &str, from: usize) {
        let name = &used.name.text;
        let other = other_name(name, &self.parts[from].module);
        self.diags
            .push(Diagnostic::new(used.here().span, msg).help(format!(
                "call the other another way here: `use {file}.{{{name} as {other}}}`"
            )));
    }

    /// What each file's messages call the types whose names alone would not
    /// say which is meant there, once every `use` is read.
    pub(super) fn call_types(&mut self, types: &[NamedType]) {
        let files = self.parts.len();
        let mut called: Vec<HashMap<Named, String>> = vec![HashMap::default(); files.max(1)];
        let api = api();
        // One of Roblox's, or of Rivet's own, behind a file's own name.
        let theirs = |name: &str| -> Option<&'static str> {
            if OWN_TYPES.contains(&name) {
                Some("Rivet's")
            } else if api.class(name).is_some() || api.datatype_index.contains_key(name) {
                Some("Roblox's")
            } else {
                None
            }
        };
        for (m, called) in called.iter_mut().enumerate() {
            for name in self.top_of(m).keys() {
                if let Some(whose) = theirs(name) {
                    let shown = format!("{whose} {name}");
                    called.insert(Named::Theirs(name.clone()), shown);
                }
            }
        }
        if files > 1 {
            let mut count: HashMap<&str, usize> = HashMap::default();
            for t in types {
                *count.entry(t.0).or_default() += 1;
            }
            for &(name, sym, _, home) in types {
                let Some(named) = named_of(sym) else {
                    continue;
                };
                let hidden = theirs(name).is_some();
                for (m, called) in called.iter_mut().enumerate() {
                    let here = self.top_of(m).get(name).map(|&b| sym_of(b));
                    if here != Some(sym) && (here.is_some() || count[name] > 1 || hidden) {
                        let shown = format!("{}.{name}", self.parts[home].module);
                        called.insert(named.clone(), shown);
                    }
                }
            }
            for ((m, here), (_, name)) in &self.brought {
                let Some(&b) = self.top_of(*m).get(here) else {
                    continue;
                };
                if here != name
                    && !self
                        .top_of(*m)
                        .get(name)
                        .is_some_and(|&o| sym_of(o) == sym_of(b))
                    && let Some(named) = named_of(sym_of(b))
                {
                    called[*m].insert(named, here.clone());
                }
            }
        }
        self.p.types.called = called;
    }

    /// What this file calls a distinct type, `type Coins: int`, which is made
    /// once it is first read.
    pub(super) fn call_distinct(&mut self, aid: u32, d: u32) {
        let (name, home) = {
            let a = &self.aliases[aid as usize];
            (a.name.clone(), a.module)
        };
        let others = (0..self.parts.len()).filter(|&m| self.declared[m].contains_key(&name));
        let shared = others.count() > 1;
        for m in 0..self.p.types.called.len() {
            let top = self.top_of(m);
            let here = top.get(&name).map(|&b| sym_of(b));
            if here == Some(Sym::Alias(aid)) {
                continue;
            }
            let other = top
                .iter()
                .find(|(_, b)| sym_of(**b) == Sym::Alias(aid))
                .map(|(n, _)| n.clone());
            let shown = match other {
                Some(n) => n,
                None if here.is_some() || shared => {
                    format!("{}.{name}", self.parts[home].module)
                }
                None => continue,
            };
            self.p.types.called[m].insert(Named::Distinct(d), shown);
        }
    }

    /// A struct's name as this file calls it.
    pub(super) fn struct_called(&self, s: StructId) -> String {
        self.called(Named::Struct(s))
            .unwrap_or_else(|| self.p.structs[s as usize].name.clone())
    }

    /// An enum's name as this file calls it.
    pub(super) fn enum_called(&self, e: EnumId) -> String {
        self.called(Named::Enum(e))
            .unwrap_or_else(|| self.p.enums[e as usize].name.clone())
    }

    fn called(&self, named: Named) -> Option<String> {
        self.p.types.called.get(self.cur)?.get(&named).cloned()
    }

    /// Whether `name` is this enum here: what the file calls it, or its own
    /// name where the file has nothing of that name.
    pub(super) fn names_enum(&self, name: &str, e: EnumId) -> bool {
        match self.top.get(name) {
            Some(Binding::Enum(x)) => *x == e,
            Some(Binding::Alias(a)) => {
                matches!(self.p.types.get(self.aliases[*a as usize].ty), Ty::OwnEnum(x, _) if *x == e)
            }
            Some(_) => false,
            None => self.p.enums[e as usize].name == name,
        }
    }

    /// Two types of one name in one message: what says how that is.
    pub(super) fn two_of_a_name(&self, a: TypeId, b: TypeId) -> Option<String> {
        let (a, b) = (
            self.p.types.strip_optional(a),
            self.p.types.strip_optional(b),
        );
        if a == b || self.p.types.name(a) != self.p.types.name(b) {
            return None;
        }
        let (a, b) = (self.name_of(a), self.name_of(b));
        if let Some((whose, name)) = [&a, &b].into_iter().find_map(|n| n.split_once("'s ")) {
            return Some(format!(
                "`{name}` here is this file's own, and hides {whose}'s: give it another name"
            ));
        }
        let away: Vec<&String> = [&a, &b].into_iter().filter(|n| n.contains('.')).collect();
        let (file, name) = away.first()?.rsplit_once('.')?;
        let two = "each file names its own types, so these are two";
        Some(
            if away.len() > 1 || file == "main" || file.ends_with(".main") {
                two.to_string()
            } else if self.top.contains_key(name) {
                let other = other_name(name, file);
                format!("{two}: `use {file}.{{{name} as {other}}}` brings in the other file's")
            } else {
                format!("{two}: `use {file}.{{{name}}}` brings in the other file's")
            },
        )
    }
}

/// Another name for a file's name, beside one of the same: `MovesWay` for
/// `Way` of rivet/moves.rivet, `moves_walk` for its `walk`.
fn other_name(name: &str, module: &str) -> String {
    let file = module.rsplit('.').next().unwrap_or(module);
    if !name.chars().any(char::is_lowercase) {
        return format!("{}_{name}", file.to_uppercase());
    }
    if !name.starts_with(char::is_uppercase) {
        return format!("{file}_{name}");
    }
    let mut out = String::new();
    for word in file.split(['_', '-']) {
        let mut cs = word.chars();
        out.extend(cs.next().into_iter().flat_map(char::to_uppercase));
        out.push_str(cs.as_str());
    }
    out + name
}

fn named_of(sym: Sym) -> Option<Named> {
    match sym {
        Sym::Struct(s) => Some(Named::Struct(s)),
        Sym::Enum(e) => Some(Named::Enum(e)),
        _ => None,
    }
}

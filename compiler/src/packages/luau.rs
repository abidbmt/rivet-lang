//! What a Luau package gives a Rivet game, read from its own Luau: the
//! functions and values of the table its top module gives back, and the
//! types its type annotations name, as Rivet types.
//!
//! Only what the package writes is read; nothing is guessed from how its
//! code runs. A function whose types Rivet can't say (one that gives back
//! several values, one whose type is an intersection) is left out and named,
//! so `rivet add` can say why. A generic function or type reads as a Rivet
//! generic one, and a type pack `T...` as one type parameter `T`. Where the package writes no type, the value is `any`, as Roblox's own
//! untyped values are.
//!
//! ```text
//! export type Grid = { width: number, getNode: (self: Grid, x: number, y: number) -> Node? }
//!   → a type `astar.Grid`: a field `width: number`, a method `getNode(x: number, y: number) -> astar.Node?`
//! return { Grid = require("@self/Classes/Grid").new }
//!   → a function `astar.Grid(...)`, typed from `function Grid.new(props: GridProps): Grid`
//! ```

use std::collections::HashMap;
use std::path::Path;

use crate::roblox::{ApiType, DataType, Library, Param, Sig};

use super::tree::{self, Item, Kind};

/// A package as Rivet's checker sees it.
#[derive(Debug, Clone, Default)]
pub struct Read {
    /// The package's functions and values, under the game's name for it.
    pub library: Library,
    /// Its types, each named `alias.Name`.
    pub types: Vec<DataType>,
    /// What could not be read, and why.
    pub left_out: Vec<(String, String)>,
}

/// Reads the package in `dir` for the name `alias`.
pub fn read_package(dir: &Path, alias: &str) -> Result<Read, String> {
    let tree::Package { top, left, lib } = tree::package(dir, alias)?;
    let mut read = read_tree_at(&top, &lib, alias);
    // Files the place leaves out, by name.
    for l in left {
        let (what, why) = l.split_once(": ").unwrap_or((&l, "left out"));
        read.left_out.push((what.to_string(), why.to_string()));
    }
    Ok(read)
}

/// Reads a package from its instances.
pub fn read_tree(root: &Item, alias: &str) -> Read {
    read_tree_at(root, &[], alias)
}

/// Reads a package from its instances, its code starting in the instance
/// `lib` names from the top.
pub fn read_tree_at(root: &Item, start_at: &[String], alias: &str) -> Read {
    let mut start = root;
    for n in start_at {
        start = start.child(n).unwrap_or(start);
    }
    let mut r = Reader {
        root,
        alias: alias.to_string(),
        modules: Vec::new(),
        paths: Vec::new(),
        types: Vec::new(),
        type_keys: HashMap::new(),
        left_out: Vec::new(),
        converting: Vec::new(),
        scope: Vec::new(),
        game: false,
        names: HashMap::new(),
        same: HashMap::new(),
    };
    let mut lib = Library {
        name: alias.to_string(),
        ..Library::default()
    };
    if !matches!(start.kind, Kind::Module) {
        r.left_out.push((
            alias.to_string(),
            "the package's top is not a ModuleScript".into(),
        ));
        return r.finish(lib);
    }
    let top = r.module(start, start_at.to_vec());
    let export = r.modules[top].export.clone();
    let mut v = r.value_of(top, &export, 0);
    if let V::Module(t) = v {
        let e = r.modules[t].export.clone();
        v = r.value_of(t, &e, 0);
    }
    match v {
        V::Table(fields) => {
            for (name, v) in fields {
                r.entry(&mut lib, &name, v);
            }
        }
        V::Unknown(why) => r.left_out.push((alias.to_string(), why)),
        other => r.left_out.push((
            alias.to_string(),
            format!(
                "the package gives back {}, not a table of functions",
                other.what()
            ),
        )),
    }
    r.finish(lib)
}

/// Reads the Luau modules of a game's place that its Rivet uses, each by
/// the game's name for it and its names from the place's top
/// (`["ServerScriptService", "RoundHandler"]`), from `root`, the place's
/// scripts (`tree::place_scripts`). One reader reads them all, so a type
/// two of them name is one type, named by the module that declares it:
/// `types.Round` when the game uses that module as `types`, and else by the
/// module's own name. Each gives its functions and values, the function it
/// is when it gives one back, and its exported types; a module not in the
/// place, or not a ModuleScript, gives why. The first read holds every type.
pub fn read_place(root: &Item, uses: &[(String, Vec<String>)]) -> Vec<Result<Read, String>> {
    let mut r = Reader {
        root,
        alias: String::new(),
        modules: Vec::new(),
        paths: Vec::new(),
        types: Vec::new(),
        type_keys: HashMap::new(),
        left_out: Vec::new(),
        converting: Vec::new(),
        scope: Vec::new(),
        game: true,
        names: HashMap::new(),
        same: HashMap::new(),
    };
    // Every module named first, so its types take the game's name for it
    // wherever they are met.
    let mut found = Vec::new();
    for (alias, steps) in uses {
        let path = format!("@game/{}", steps.join("/"));
        let mut item = Some(root);
        for n in steps {
            item = item.and_then(|i| i.child(n));
        }
        found.push(match item {
            None => Err(format!("`{path}` is not in the game's place/ folder")),
            Some(i) if i.kind != Kind::Module => Err(format!(
                "`{path}` is a {}, and only a ModuleScript is used",
                i.kind.class()
            )),
            Some(i) => {
                let m = r.module(i, steps.clone());
                r.names.entry(m).or_insert_with(|| alias.clone());
                Ok(m)
            }
        });
    }
    let mut out = Vec::new();
    for ((alias, steps), m) in uses.iter().zip(found) {
        let m = match m {
            Ok(m) => m,
            Err(why) => {
                out.push(Err(why));
                continue;
            }
        };
        r.alias = alias.clone();
        let mut lib = Library {
            name: alias.clone(),
            package: true,
            place: Some(format!("@game/{}", steps.join("/"))),
            ..Library::default()
        };
        let export = r.modules[m].export.clone();
        let mut v = r.value_of(m, &export, 0);
        if let V::Module(t) = v {
            let e = r.modules[t].export.clone();
            v = r.value_of(t, &e, 0);
        }
        match v {
            V::Table(fields) => {
                for (name, v) in fields {
                    r.entry_in(m, &mut lib, &name, v);
                }
            }
            V::Fn { .. } => match r.sig_of(&v) {
                Ok(sig) => lib.call = Some(sig),
                Err(why) => r.left_out.push((alias.clone(), why)),
            },
            // A module of types alone, or one that gives back nothing Rivet reads.
            _ => {}
        }
        // Its exported types, each by its name: a table is a type of its
        // own, any other names the type it stands for.
        for name in r.modules[m].exported.clone() {
            let (params, ty) = r.modules[m].types[&name].clone();
            let given = params.iter().map(|p| ApiType::Param(p.clone())).collect();
            let ctx = format!("{alias}.{name}");
            match r.alias_given(m, &name, &params, &ty, given, &ctx) {
                Ok(ApiType::Named(full)) if full == ctx => {}
                Ok(ApiType::Generic(..)) => {}
                Ok(t) if params.is_empty() => {
                    lib.aliases.insert(name, t);
                }
                Ok(_) => {}
                Err(why) => r.left_out.push((ctx, why)),
            }
        }
        lib.functions.sort_by(|a, b| a.0.cmp(&b.0));
        out.push(Ok(Read {
            library: lib,
            types: Vec::new(),
            left_out: Vec::new(),
        }));
    }
    // What Rivet can't read, with the module whose name it starts with.
    for (what, why) in std::mem::take(&mut r.left_out) {
        for read in out.iter_mut().flatten() {
            let prefix = format!("{}.", read.library.name);
            if let Some(n) = what.strip_prefix(&prefix) {
                read.library
                    .left_out
                    .entry(n.to_string())
                    .or_insert(why.clone());
            }
        }
    }
    if let Some(Ok(first)) = out.iter_mut().find(|r| r.is_ok()) {
        first.types = std::mem::take(&mut r.types);
    }
    out
}

// ---- Tokens ----------------------------------------------------------------

#[derive(Debug, Clone, PartialEq)]
enum T {
    Name(String),
    Str(String),
    Num(String),
    Sym(&'static str),
    /// A string with `{...}` in it: its value isn't read.
    Interp,
}

const SYMS: [&str; 41] = [
    "...", "//=", "..=", "::", "->", "==", "~=", "<=", ">=", "..", "//", "+=", "-=", "*=", "/=",
    "%=", "^=", "(", ")", "{", "}", "[", "]", ",", ";", ".", ":", "=", "<", ">", "+", "-", "*",
    "/", "%", "^", "#", "?", "|", "&", "@",
];

fn lex(src: &str) -> Vec<T> {
    let b = src.as_bytes();
    let mut i = 0;
    let mut out = Vec::new();
    // `[[`, `[=[`: how many `=`, if a long bracket opens at `i`.
    let long = |i: usize| -> Option<usize> {
        if b.get(i) != Some(&b'[') {
            return None;
        }
        let mut j = i + 1;
        while b.get(j) == Some(&b'=') {
            j += 1;
        }
        (b.get(j) == Some(&b'[')).then_some(j - i - 1)
    };
    let close = |from: usize, level: usize| -> (usize, usize) {
        let end = format!("]{}]", "=".repeat(level));
        match src[from..].find(&end) {
            Some(k) => (from + k, from + k + end.len()),
            None => (src.len(), src.len()),
        }
    };
    while i < b.len() {
        let c = b[i];
        if c.is_ascii_whitespace() {
            i += 1;
        } else if src[i..].starts_with("--") {
            if let Some(level) = long(i + 2) {
                i = close(i + 4 + level, level).1;
            } else {
                while i < b.len() && b[i] != b'\n' {
                    i += 1;
                }
            }
        } else if let Some(level) = long(i) {
            let (end, next) = close(i + 2 + level, level);
            let mut s = &src[i + 2 + level..end];
            if s.starts_with('\n') {
                s = &s[1..];
            }
            out.push(T::Str(s.to_string()));
            i = next;
        } else if c == b'"' || c == b'\'' {
            let mut s = String::new();
            i += 1;
            while i < b.len() && b[i] != c && b[i] != b'\n' {
                if b[i] == b'\\' && i + 1 < b.len() {
                    i += 1;
                    match b[i] {
                        b'n' => s.push('\n'),
                        b't' => s.push('\t'),
                        b'\\' | b'"' | b'\'' => s.push(b[i] as char),
                        _ => s.push(b[i] as char),
                    }
                    i += 1;
                } else {
                    let ch = src[i..].chars().next().unwrap();
                    s.push(ch);
                    i += ch.len_utf8();
                }
            }
            i += 1;
            out.push(T::Str(s));
        } else if c == b'`' {
            let mut depth = 0;
            i += 1;
            while i < b.len() {
                match b[i] {
                    b'\\' => i += 1,
                    b'{' => depth += 1,
                    b'}' => depth -= 1,
                    b'`' if depth == 0 => break,
                    _ => {}
                }
                i += 1;
            }
            i += 1;
            out.push(T::Interp);
        } else if c.is_ascii_alphabetic() || c == b'_' {
            let s = i;
            while i < b.len() && (b[i].is_ascii_alphanumeric() || b[i] == b'_') {
                i += 1;
            }
            out.push(T::Name(src[s..i].to_string()));
        } else if c.is_ascii_digit() || (c == b'.' && b.get(i + 1).is_some_and(u8::is_ascii_digit))
        {
            let s = i;
            while i < b.len()
                && (b[i].is_ascii_alphanumeric()
                    || b[i] == b'.'
                    || b[i] == b'_'
                    || ((b[i] == b'+' || b[i] == b'-') && matches!(b[i - 1], b'e' | b'E')))
            {
                i += 1;
            }
            out.push(T::Num(src[s..i].to_string()));
        } else if let Some(s) = SYMS.iter().find(|s| src[i..].starts_with(**s)) {
            out.push(T::Sym(s));
            i += s.len();
        } else {
            // A character Luau doesn't have; skip it.
            i += src[i..].chars().next().map_or(1, char::len_utf8);
        }
    }
    out
}

// ---- Types as the package writes them --------------------------------------

#[derive(Debug, Clone, PartialEq)]
enum LT {
    /// `number`, `Grid`, `Types.Grid`, `Map<K, V>`.
    Named(Vec<String>, Vec<LT>),
    /// `"a"`, `true`: a value as a type.
    Lit(&'static str),
    Table {
        fields: Vec<(String, LT)>,
        indexer: Option<Box<(LT, LT)>>,
    },
    Fn {
        generic: bool,
        params: Vec<(Option<String>, LT)>,
        rest: Option<Box<LT>>,
        ret: Vec<LT>,
    },
    Union(Vec<LT>),
    Inter(Vec<LT>),
    Opt(Box<LT>),
    /// `T...`: the values of a type pack.
    Pack(Box<LT>),
    /// `typeof(...)`, a type pack, or anything else Rivet doesn't read.
    Other(String),
}

/// Parses types from tokens.
struct P<'a> {
    t: &'a [T],
    i: usize,
}

impl P<'_> {
    fn peek(&self) -> Option<&T> {
        self.t.get(self.i)
    }
    fn is(&self, s: &str) -> bool {
        matches!(self.peek(), Some(T::Sym(x)) if *x == s)
    }
    fn is_name(&self, s: &str) -> bool {
        matches!(self.peek(), Some(T::Name(x)) if x == s)
    }
    fn eat(&mut self, s: &str) -> bool {
        if self.is(s) {
            self.i += 1;
            true
        } else {
            false
        }
    }
    fn name(&mut self) -> Option<String> {
        match self.peek() {
            Some(T::Name(n)) => {
                let n = n.clone();
                self.i += 1;
                Some(n)
            }
            _ => None,
        }
    }

    /// `<T, U...>`: a function's or a type's type parameters, by name. A
    /// default, `<T = number>`, is passed over.
    fn generic_names(&mut self) -> Vec<String> {
        let mut out = Vec::new();
        if !self.eat("<") {
            return out;
        }
        while !self.is(">") && self.peek().is_some() {
            match self.name() {
                Some(n) => out.push(n),
                None => {
                    self.i += 1;
                    continue;
                }
            }
            self.eat("...");
            if self.eat("=") {
                self.ty();
                self.eat("...");
            }
            if !self.eat(",") {
                break;
            }
        }
        self.eat(">");
        out
    }

    /// Skips a balanced run of brackets starting at an opening one.
    fn skip_group(&mut self) {
        let mut depth = 0;
        while let Some(t) = self.peek() {
            match t {
                T::Sym("(" | "{" | "[" | "<") => depth += 1,
                T::Sym(")" | "}" | "]" | ">") => depth -= 1,
                _ => {}
            }
            self.i += 1;
            if depth <= 0 {
                return;
            }
        }
    }

    fn ty(&mut self) -> LT {
        let mut parts = Vec::new();
        self.eat("|");
        loop {
            let mut inter = vec![self.postfix()];
            while self.eat("&") {
                inter.push(self.postfix());
            }
            parts.push(if inter.len() == 1 {
                inter.pop().unwrap()
            } else {
                LT::Inter(inter)
            });
            if !self.eat("|") {
                break;
            }
        }
        if parts.len() == 1 {
            parts.pop().unwrap()
        } else {
            LT::Union(parts)
        }
    }

    fn postfix(&mut self) -> LT {
        let mut t = self.atom();
        while self.eat("?") {
            t = LT::Opt(Box::new(t));
        }
        t
    }

    fn atom(&mut self) -> LT {
        match self.peek().cloned() {
            Some(T::Name(n)) if n == "nil" => {
                self.i += 1;
                LT::Named(vec!["nil".into()], vec![])
            }
            Some(T::Name(n)) if n == "true" || n == "false" => {
                self.i += 1;
                LT::Lit("boolean")
            }
            Some(T::Name(n)) if n == "typeof" => {
                self.i += 1;
                self.skip_group();
                LT::Other("`typeof(...)`".into())
            }
            Some(T::Name(_)) => {
                let mut path = vec![self.name().unwrap()];
                while self.is(".") {
                    self.i += 1;
                    match self.name() {
                        Some(n) => path.push(n),
                        None => break,
                    }
                }
                let mut args = Vec::new();
                if self.eat("<") {
                    while !self.is(">") && self.peek().is_some() {
                        if self.is("...") || self.is("(") {
                            self.skip_group();
                            args.push(LT::Other("a type pack".into()));
                        } else {
                            let t = self.ty();
                            args.push(if self.eat("...") {
                                LT::Pack(Box::new(t))
                            } else {
                                t
                            });
                        }
                        if !self.eat(",") {
                            break;
                        }
                    }
                    self.eat(">");
                }
                LT::Named(path, args)
            }
            Some(T::Str(_)) => {
                self.i += 1;
                LT::Lit("string")
            }
            Some(T::Sym("{")) => self.table(),
            Some(T::Sym("(")) => self.func(false),
            Some(T::Sym("<")) => {
                self.skip_group();
                let mut f = self.func(true);
                if let LT::Fn { generic, .. } = &mut f {
                    *generic = true;
                }
                f
            }
            Some(T::Sym("...")) => {
                self.i += 1;
                let t = self.postfix();
                LT::Other(format!("a type pack of {t:?}"))
            }
            _ => {
                self.i += 1;
                LT::Other("a type Rivet doesn't read".into())
            }
        }
    }

    fn table(&mut self) -> LT {
        self.eat("{");
        let mut fields = Vec::new();
        let mut indexer = None;
        // `{T}`: a list.
        let save = self.i;
        if !self.is("}") && !self.is("[") {
            let is_field = matches!(self.t.get(self.i), Some(T::Name(_)))
                && matches!(self.t.get(self.i + 1), Some(T::Sym(":")))
                || matches!(self.t.get(self.i), Some(T::Name(n)) if n == "read" || n == "write")
                    && matches!(self.t.get(self.i + 1), Some(T::Name(_)))
                    && matches!(self.t.get(self.i + 2), Some(T::Sym(":")));
            if !is_field {
                let item = self.ty();
                if self.eat("}") {
                    return LT::Table {
                        fields,
                        indexer: Some(Box::new((LT::Named(vec!["number".into()], vec![]), item))),
                    };
                }
                self.i = save;
            }
        }
        while !self.is("}") && self.peek().is_some() {
            if (self.is_name("read") || self.is_name("write"))
                && matches!(self.t.get(self.i + 1), Some(T::Name(_)) | Some(T::Sym("[")))
            {
                self.i += 1;
            }
            if self.eat("[") {
                let k = self.ty();
                self.eat("]");
                self.eat(":");
                let v = self.ty();
                indexer = Some(Box::new((k, v)));
            } else if let Some(n) = self.name() {
                self.eat(":");
                let t = self.ty();
                fields.push((n, t));
            } else if let Some(T::Str(s)) = self.peek().cloned() {
                self.i += 1;
                self.eat(":");
                let t = self.ty();
                fields.push((s, t));
            } else {
                self.i += 1;
            }
            if !self.eat(",") && !self.eat(";") {
                break;
            }
        }
        self.eat("}");
        LT::Table { fields, indexer }
    }

    /// `(a: A, B, ...C) -> R`, or a type in parentheses.
    fn func(&mut self, generic: bool) -> LT {
        self.eat("(");
        let mut params = Vec::new();
        let mut rest = None;
        while !self.is(")") && self.peek().is_some() {
            if self.eat("...") {
                rest = Some(Box::new(if self.is(")") || self.is(",") {
                    LT::Named(vec!["any".into()], vec![])
                } else {
                    self.ty()
                }));
            } else if matches!(self.t.get(self.i), Some(T::Name(_)))
                && matches!(self.t.get(self.i + 1), Some(T::Sym(":")))
            {
                let n = self.name();
                self.eat(":");
                let t = self.pack_or_ty();
                params.push((n, t));
            } else {
                let t = self.pack_or_ty();
                params.push((None, t));
            }
            if !self.eat(",") {
                break;
            }
        }
        self.eat(")");
        if self.eat("->") {
            let ret = self.ret();
            return LT::Fn {
                generic,
                params,
                rest,
                ret,
            };
        }
        // A type in parentheses.
        match (params.len(), rest) {
            (1, None) if params[0].0.is_none() => params.pop().unwrap().1,
            _ => LT::Other("a list of types".into()),
        }
    }

    /// What a function type gives back: nothing, one type or several.
    fn ret(&mut self) -> Vec<LT> {
        if self.is("(") {
            // `(A, B)` or `(A) -> B`: look past the brackets.
            let save = self.i;
            self.skip_group();
            let is_fn = self.is("->");
            self.i = save;
            if !is_fn {
                self.eat("(");
                let mut out = Vec::new();
                while !self.is(")") && self.peek().is_some() {
                    if self.eat("...") {
                        let t = self.ty();
                        out.push(LT::Other(format!("any number of {t:?}")));
                    } else {
                        out.push(self.pack_or_ty());
                    }
                    if !self.eat(",") {
                        break;
                    }
                }
                self.eat(")");
                return out;
            }
        }
        if self.eat("...") {
            self.ty();
            return vec![LT::Other("a type pack".into())];
        }
        vec![self.pack_or_ty()]
    }

    /// A type, or the values of a type pack: `T...`.
    fn pack_or_ty(&mut self) -> LT {
        let t = self.ty();
        if self.eat("...") {
            LT::Pack(Box::new(t))
        } else {
            t
        }
    }
}

// ---- Modules and their values ----------------------------------------------

/// A value a module holds at its top, as far as Rivet reads it.
#[derive(Debug, Clone)]
enum V {
    /// A function written in module `module`.
    Fn {
        module: usize,
        /// Its type parameters, `<T>`, by name.
        generics: Vec<String>,
        params: Vec<(String, Option<LT>)>,
        rest: Option<Option<LT>>,
        ret: Option<Vec<LT>>,
        /// It has a `return` with a value.
        gives: bool,
    },
    Num,
    Str,
    Bool,
    Table(Vec<(String, V)>),
    /// What `require(...)` gives: that module's value.
    Module(usize),
    /// `require(...)` written in a module, by its path's steps.
    Require(usize, Vec<String>),
    /// `require(x)` of an Instance a value names: `require(Shared.Types)`.
    RequireOf(Box<V>),
    /// An Instance of the place, by its names from the top: `game` is `[]`,
    /// `game:GetService("ReplicatedStorage").API` is `["ReplicatedStorage", "API"]`.
    Inst(Vec<String>),
    /// `x :: T`, written in module `usize`: a value with the type the module
    /// gives it.
    Cast(usize, Box<V>, LT),
    /// `x.y` of a value not known yet.
    Field(Box<V>, String),
    /// A local of a module, by name.
    Local(usize, String),
    Unknown(String),
}

impl V {
    fn what(&self) -> &'static str {
        match self {
            V::Fn { .. } => "a function",
            V::Num => "a number",
            V::Str => "a string",
            V::Bool => "a boolean",
            V::Table(_) => "a table",
            V::Inst(_) => "an Instance whose class the module doesn't say",
            _ => "a value Rivet doesn't read",
        }
    }
}

#[derive(Debug, Default)]
struct Module {
    /// Locals at the top, in order: later ones win.
    locals: HashMap<String, V>,
    /// `function M.f` and `M.f = ...` on a local table `M`.
    members: HashMap<String, Vec<(String, V)>>,
    /// Type aliases: name, its type parameters, and the type.
    types: HashMap<String, (Vec<String>, LT)>,
    /// The aliases written `export type`, in order.
    exported: Vec<String>,
    export: V,
}

impl Default for V {
    fn default() -> V {
        V::Unknown("the module gives back nothing Rivet reads".into())
    }
}

struct Reader<'a> {
    /// The package's top instance, which requires are walked from.
    root: &'a Item,
    alias: String,
    modules: Vec<Module>,
    /// Each module's instance, by its path of names from the package's top.
    paths: Vec<(Vec<String>, &'a Item)>,
    types: Vec<DataType>,
    /// `(module, alias)` of each table type made a Rivet type, by index.
    type_keys: HashMap<(usize, String), usize>,
    left_out: Vec<(String, String)>,
    /// Aliases being converted, so a type that names itself stops.
    converting: Vec<(usize, String)>,
    /// The type parameters in scope, by name, and what each stands for:
    /// `ApiType::Param` inside a generic function or type, or the type given
    /// for it where a generic alias is used.
    scope: Vec<(String, ApiType)>,
    /// The root is a game's place, not a package: `game` and its services
    /// are the root's, and a type Rivet can't say is `any` rather than
    /// leaving out what names it (`read_place`).
    game: bool,
    /// The game's name for each module it uses, which names its types.
    names: HashMap<usize, String>,
    /// A module with no `require`, by its source: a second file with the
    /// same text is the same module, so their types are one, as two copies
    /// of a types file are to Luau.
    same: HashMap<String, usize>,
}

/// A module's statements, read at its top level only.
fn statements(src: &str) -> Module {
    let t = lex(src);
    let mut m = Module::default();
    let mut i = 0;
    let mut depth = 0i32;
    // What an expression at `i` is, and where it ends (for the cases read).
    while i < t.len() {
        let at_top = depth == 0;
        match &t[i] {
            T::Name(n) if matches!(n.as_str(), "function" | "do" | "repeat") => {
                if at_top
                    && n == "function"
                    && let Some((name, owner, v, next)) = function_stmt(&t, i)
                {
                    match owner {
                        Some(o) => m.members.entry(o).or_default().push((name, v)),
                        None => {
                            m.locals.insert(name, v);
                        }
                    }
                    i = next;
                    continue;
                }
                depth += 1;
                i += 1;
            }
            T::Name(n) if n == "if" || n == "while" || n == "for" => {
                // `while ... do` and `for ... do` open with their `do`.
                if n == "if" && !expr_if(&t, i) {
                    depth += 1;
                }
                i += 1;
            }
            T::Name(n) if n == "end" || n == "until" => {
                depth -= 1;
                i += 1;
            }
            T::Name(n) if at_top && n == "local" => {
                if matches!(t.get(i + 1), Some(T::Name(f)) if f == "function") {
                    if let Some((name, _, v, next)) = function_stmt(&t, i + 1) {
                        m.locals.insert(name, v);
                        i = next;
                        continue;
                    }
                    i += 1;
                    continue;
                }
                // `local a: T, b = x, y`: the first name and value only.
                let mut j = i + 1;
                let Some(T::Name(name)) = t.get(j).cloned() else {
                    i += 1;
                    continue;
                };
                j += 1;
                if matches!(t.get(j), Some(T::Sym(":"))) {
                    let mut p = P { t: &t, i: j + 1 };
                    p.ty();
                    j = p.i;
                }
                if matches!(t.get(j), Some(T::Sym("="))) {
                    let (v, next) = expr(&t, j + 1);
                    m.locals.insert(name, v);
                    i = next.max(j + 1);
                } else {
                    i = j;
                }
            }
            T::Name(n) if at_top && (n == "type" || n == "export") => {
                let mut j = i;
                if n == "export" {
                    j += 1;
                }
                let is_alias = matches!(t.get(j), Some(T::Name(k)) if k == "type")
                    && matches!(t.get(j + 1), Some(T::Name(_)))
                    && matches!(t.get(j + 2), Some(T::Sym("=" | "<")));
                if !is_alias {
                    i += 1;
                    continue;
                }
                let T::Name(name) = t[j + 1].clone() else {
                    unreachable!()
                };
                let mut p = P { t: &t, i: j + 2 };
                let params = p.generic_names();
                p.eat("=");
                let ty = p.ty();
                if n == "export" && !m.exported.contains(&name) {
                    m.exported.push(name.clone());
                }
                m.types.insert(name, (params, ty));
                i = p.i;
            }
            T::Name(n) if at_top && n == "return" => {
                let (v, next) = expr(&t, i + 1);
                m.export = v;
                i = next.max(i + 1);
            }
            T::Name(owner) if at_top => {
                // `M.f = value`.
                if let (Some(T::Sym(".")), Some(T::Name(f)), Some(T::Sym("="))) =
                    (t.get(i + 1), t.get(i + 2), t.get(i + 3))
                {
                    let (v, next) = expr(&t, i + 4);
                    m.members
                        .entry(owner.clone())
                        .or_default()
                        .push((f.clone(), v));
                    i = next.max(i + 4);
                } else {
                    i += 1;
                }
            }
            _ => i += 1,
        }
    }
    m
}

/// Whether the `if` at `k` is an if-expression, `x = if a then b else c`,
/// which has no `end`: it follows an operator, a bracket or `return`, where
/// an `if` statement follows the end of the statement before it.
fn expr_if(t: &[T], k: usize) -> bool {
    match k.checked_sub(1).and_then(|p| t.get(p)) {
        // A function's type ends `boolean?` or `Map<K, V>` before its first `if`.
        Some(T::Sym(s)) => !matches!(*s, ")" | "]" | "}" | ";" | "?" | ">"),
        Some(T::Name(n)) => matches!(n.as_str(), "return" | "and" | "or" | "not" | "in"),
        _ => false,
    }
}

/// `function a.b(...)`, `function a:b(...)` or `function f(...)` at `i`:
/// its name, the table it goes in, its value, and the token after its `end`.
fn function_stmt(t: &[T], i: usize) -> Option<(String, Option<String>, V, usize)> {
    let mut j = i + 1;
    let T::Name(first) = t.get(j)? else {
        return None;
    };
    j += 1;
    let mut owner = None;
    let mut name = first.clone();
    let mut method = false;
    if let Some(T::Sym(s @ ("." | ":"))) = t.get(j) {
        let T::Name(n) = t.get(j + 1)? else {
            return None;
        };
        owner = Some(first.clone());
        method = *s == ":";
        name = n.clone();
        j += 2;
        if matches!(t.get(j), Some(T::Sym("." | ":"))) {
            return None;
        }
    }
    let (mut v, next) = function_body(t, j);
    if method && let V::Fn { params, .. } = &mut v {
        params.insert(0, ("self".into(), None));
    }
    Some((name, owner, v, next))
}

/// A function's parameters, what it gives back, and its body, from its
/// `(` or `<` at `j`.
fn function_body(t: &[T], j: usize) -> (V, usize) {
    let mut p = P { t, i: j };
    let generics = p.generic_names();
    p.eat("(");
    let mut params = Vec::new();
    let mut rest = None;
    while !p.is(")") && p.peek().is_some() {
        if p.eat("...") {
            rest = Some(if p.eat(":") { Some(p.ty()) } else { None });
        } else if let Some(n) = p.name() {
            let ty = if p.eat(":") { Some(p.ty()) } else { None };
            params.push((n, ty));
        } else {
            p.i += 1;
        }
        if !p.eat(",") {
            break;
        }
    }
    p.eat(")");
    let ret = if p.eat(":") { Some(p.ret()) } else { None };
    // The body, to its `end`, noting a `return` with a value.
    let mut depth = 1;
    let mut gives = false;
    let mut k = p.i;
    while k < t.len() && depth > 0 {
        match &t[k] {
            T::Name(n) if n == "if" && expr_if(t, k) => {}
            T::Name(n) if matches!(n.as_str(), "function" | "do" | "if" | "repeat") => depth += 1,
            T::Name(n) if n == "end" || n == "until" => depth -= 1,
            T::Name(n) if n == "return" => {
                let after = t.get(k + 1);
                let empty = matches!(after, None | Some(T::Sym(";")))
                    || matches!(after, Some(T::Name(e)) if matches!(e.as_str(), "end" | "else" | "elseif" | "until"));
                if !empty {
                    gives = true;
                }
            }
            _ => {}
        }
        k += 1;
    }
    (
        V::Fn {
            module: usize::MAX,
            generics,
            params,
            rest,
            ret,
            gives,
        },
        k,
    )
}

/// An expression at `i` as far as Rivet reads it, and the token after it
/// when it was read whole.
fn expr(t: &[T], i: usize) -> (V, usize) {
    let (mut v, mut j) = match t.get(i) {
        Some(T::Num(_)) => (V::Num, i + 1),
        Some(T::Sym("-")) if matches!(t.get(i + 1), Some(T::Num(_))) => (V::Num, i + 2),
        Some(T::Str(_)) | Some(T::Interp) => (V::Str, i + 1),
        Some(T::Name(n)) if n == "true" || n == "false" => (V::Bool, i + 1),
        Some(T::Name(n)) if n == "function" => {
            let (f, next) = function_body(t, i + 1);
            (f, next)
        }
        Some(T::Name(n)) if n == "require" => {
            let Some(T::Sym("(")) = t.get(i + 1) else {
                return (V::Unknown("a `require` Rivet doesn't read".into()), i + 1);
            };
            let mut p = P { t, i: i + 1 };
            p.skip_group();
            let path = require_path(&t[i + 2..p.i - 1]);
            match path {
                Some(path) => (V::Require(usize::MAX, path), p.i),
                None => {
                    // `require(Shared.Types)`: an Instance a value names.
                    let (inner, next) = expr(t, i + 2);
                    if next + 1 == p.i && !matches!(inner, V::Unknown(_)) {
                        (V::RequireOf(Box::new(inner)), p.i)
                    } else {
                        (V::Unknown("a `require` Rivet doesn't read".into()), p.i)
                    }
                }
            }
        }
        // `game:GetService("ReplicatedStorage")`: the service, as `game.ReplicatedStorage`.
        Some(T::Name(n))
            if n == "game"
                && matches!(t.get(i + 1), Some(T::Sym(":")))
                && matches!(t.get(i + 2), Some(T::Name(f)) if f == "GetService")
                && matches!(t.get(i + 3), Some(T::Sym("(")))
                && matches!(t.get(i + 5), Some(T::Sym(")"))) =>
        {
            let Some(T::Str(service)) = t.get(i + 4) else {
                return (V::Unknown("a service Rivet doesn't read".into()), i + 6);
            };
            (
                V::Field(
                    Box::new(V::Local(usize::MAX, "game".into())),
                    service.clone(),
                ),
                i + 6,
            )
        }
        // `table.freeze(x)` and `setmetatable(x, mt)` give `x` itself.
        Some(T::Name(n))
            if (n == "table"
                && matches!(t.get(i + 1), Some(T::Sym(".")))
                && matches!(t.get(i + 2), Some(T::Name(f)) if f == "freeze")
                && matches!(t.get(i + 3), Some(T::Sym("("))))
                || (n == "setmetatable" && matches!(t.get(i + 1), Some(T::Sym("(")))) =>
        {
            let open = if n == "table" { i + 3 } else { i + 1 };
            let (inner, next) = expr(t, open + 1);
            let mut p = P { t, i: open };
            p.skip_group();
            if next > p.i {
                return (V::Unknown("a value Rivet doesn't read".into()), p.i);
            }
            (inner, p.i)
        }
        Some(T::Name(n)) => (V::Local(usize::MAX, n.clone()), i + 1),
        Some(T::Sym("{")) => table_expr(t, i),
        _ => return (V::Unknown("a value Rivet doesn't read".into()), i),
    };
    // `.field`, a child found by name, and `::` casts, which give the value
    // the type written.
    loop {
        match (t.get(j), t.get(j + 1)) {
            (Some(T::Sym(".")), Some(T::Name(f))) => {
                v = V::Field(Box::new(v), f.clone());
                j += 2;
            }
            // `x["Name"]`.
            (Some(T::Sym("[")), Some(T::Str(f))) if matches!(t.get(j + 2), Some(T::Sym("]"))) => {
                v = V::Field(Box::new(v), f.clone());
                j += 3;
            }
            // `x:WaitForChild("Name")`, `x:FindFirstChild("Name")`.
            (Some(T::Sym(":")), Some(T::Name(f)))
                if (f == "WaitForChild" || f == "FindFirstChild")
                    && matches!(t.get(j + 2), Some(T::Sym("(")))
                    && matches!(t.get(j + 3), Some(T::Str(_))) =>
            {
                let Some(T::Str(child)) = t.get(j + 3) else {
                    unreachable!()
                };
                let child = child.clone();
                let mut p = P { t, i: j + 2 };
                p.skip_group();
                v = V::Field(Box::new(v), child);
                j = p.i;
            }
            (Some(T::Sym("::")), _) => {
                let mut p = P { t, i: j + 1 };
                let ty = p.ty();
                v = V::Cast(usize::MAX, Box::new(v), ty);
                j = p.i;
            }
            (Some(T::Sym("(" | ":" | "[" | "+" | "-" | "*" | "/" | ".." | "or" | "and")), _) => {
                return (
                    V::Unknown("a value worked out as the module runs".into()),
                    j,
                );
            }
            (Some(T::Name(n)), _) if n == "or" || n == "and" => {
                return (
                    V::Unknown("a value worked out as the module runs".into()),
                    j,
                );
            }
            _ => return (v, j),
        }
    }
}

/// `{ a = x, b = y }`.
fn table_expr(t: &[T], i: usize) -> (V, usize) {
    let mut fields = Vec::new();
    let mut j = i + 1;
    loop {
        match (t.get(j), t.get(j + 1)) {
            (Some(T::Sym("}")), _) => return (V::Table(fields), j + 1),
            (Some(T::Name(n)), Some(T::Sym("="))) => {
                let (v, next) = expr(t, j + 2);
                fields.push((n.clone(), v));
                j = next;
            }
            (Some(T::Sym("[")), Some(T::Str(s))) if matches!(t.get(j + 2), Some(T::Sym("]"))) => {
                let (v, next) = expr(t, j + 4);
                fields.push((s.clone(), v));
                j = next;
            }
            (None, _) => return (V::Table(fields), j),
            _ => {}
        }
        // To the next `,` or `;` at this depth, or the closing brace.
        let mut depth = 0;
        while let Some(tok) = t.get(j) {
            match tok {
                T::Sym("(" | "{" | "[") => depth += 1,
                T::Sym(")" | "]") => depth -= 1,
                T::Sym("}") if depth == 0 => break,
                T::Sym("}") => depth -= 1,
                T::Name(n) if n == "if" && expr_if(t, j) => {}
                T::Name(n) if n == "function" || n == "do" || n == "if" => depth += 1,
                T::Name(n) if n == "end" => depth -= 1,
                T::Sym("," | ";") if depth == 0 => {
                    j += 1;
                    break;
                }
                _ => {}
            }
            j += 1;
        }
    }
}

/// What `require(...)`'s tokens name, as a path of steps: `@self`, `.`,
/// `..` and names for a string; `script`, `Parent` and names for an
/// Instance.
fn require_path(args: &[T]) -> Option<Vec<String>> {
    match args {
        [T::Str(s)] => {
            let mut out = Vec::new();
            for (k, part) in s.split('/').enumerate() {
                match part {
                    "@self" if k == 0 => out.push("@self".into()),
                    "@game" if k == 0 => out.push("@game".into()),
                    "." if k == 0 => out.push(".".into()),
                    ".." => out.push("..".into()),
                    p if k == 0 && p.starts_with('@') => return None,
                    "" => {}
                    p => out.push(p.to_string()),
                }
            }
            Some(out)
        }
        [T::Name(s), rest @ ..] if s == "script" => {
            let mut out = vec!["script".to_string()];
            let mut k = 0;
            while k < rest.len() {
                match (&rest[k], rest.get(k + 1), rest.get(k + 2)) {
                    (T::Sym("."), Some(T::Name(n)), _) => {
                        out.push(n.clone());
                        k += 2;
                    }
                    (T::Sym(":"), Some(T::Name(f)), Some(T::Sym("(")))
                        if f == "FindFirstChild" || f == "WaitForChild" =>
                    {
                        let Some(T::Str(n)) = rest.get(k + 3) else {
                            return None;
                        };
                        out.push(n.clone());
                        k += 4;
                        while k < rest.len() && rest[k] != T::Sym(")") {
                            k += 1;
                        }
                        k += 1;
                    }
                    (T::Sym("["), Some(T::Str(n)), Some(T::Sym("]"))) => {
                        out.push(n.clone());
                        k += 3;
                    }
                    _ => return None,
                }
            }
            Some(out)
        }
        _ => None,
    }
}

impl<'a> Reader<'a> {
    /// Reads the module at `item`, once, and gives its index.
    fn module(&mut self, item: &'a Item, path: Vec<String>) -> usize {
        if let Some(i) = self.paths.iter().position(|(p, _)| *p == path) {
            return i;
        }
        let alone = !item.source.contains("require");
        if alone && let Some(&i) = self.same.get(&item.source) {
            return i;
        }
        let mut m = statements(&item.source);
        let i = self.modules.len();
        // Note each function's module.
        let fix = |v: &mut V| set_module(v, i);
        for v in m.locals.values_mut() {
            fix(v);
        }
        for list in m.members.values_mut() {
            for (_, v) in list.iter_mut() {
                fix(v);
            }
        }
        fix(&mut m.export);
        self.modules.push(m);
        self.paths.push((path, item));
        if alone {
            self.same.insert(item.source.clone(), i);
        }
        i
    }

    /// The module a `require` in module `from` names.
    fn required(&mut self, from: usize, steps: &[String], root: &'a Item) -> Option<usize> {
        let mut at: Vec<String> = self.paths[from].0.clone();
        let mut first = true;
        for s in steps {
            match s.as_str() {
                "@game" if first && self.game => at.clear(),
                "@self" | "script" if first => {}
                // `./x` is beside the module: in its parent.
                "." if first => {
                    at.pop()?;
                }
                ".." if first => {
                    at.pop()?;
                    at.pop()?;
                }
                ".." | "Parent" => {
                    at.pop()?;
                }
                name => at.push(name.to_string()),
            }
            first = false;
        }
        let mut item = root;
        for name in &at {
            item = item.child(name)?;
        }
        if item.kind != Kind::Module {
            return None;
        }
        Some(self.module(item, at))
    }

    /// A value made plain: locals, fields and requires followed.
    fn value_of(&mut self, module: usize, v: &V, depth: usize) -> V {
        if depth > 32 {
            return V::Unknown("a value that names itself".into());
        }
        let root = self.root;
        match v {
            V::Require(m, steps) => {
                let from = if *m == usize::MAX { module } else { *m };
                match self.required(from, steps, root) {
                    Some(t) => V::Module(t),
                    None => V::Unknown(format!(
                        "a `require` of something not in the {}",
                        if self.game { "place" } else { "package" }
                    )),
                }
            }
            V::RequireOf(inner) => match self.value_of(module, inner, depth + 1) {
                V::Inst(path) => {
                    let mut item = root;
                    for name in &path {
                        match item.child(name) {
                            Some(c) => item = c,
                            None => {
                                return V::Unknown(format!(
                                    "a `require` of `{}`, which is not in the {}",
                                    path.join("."),
                                    if self.game { "place" } else { "package" }
                                ));
                            }
                        }
                    }
                    if item.kind != Kind::Module {
                        return V::Unknown(format!(
                            "a `require` of `{}`, not a ModuleScript",
                            path.join(".")
                        ));
                    }
                    V::Module(self.module(item, path))
                }
                _ => V::Unknown("a `require` Rivet doesn't read".into()),
            },
            V::Inst(_) => v.clone(),
            V::Cast(m, inner, ty) => match self.value_of(module, inner, depth + 1) {
                // What the value is says more than the type it is given.
                v @ (V::Fn { .. } | V::Num | V::Str | V::Bool | V::Module(_) | V::Inst(_)) => v,
                v => V::Cast(*m, Box::new(v), ty.clone()),
            },
            V::Module(m) => {
                let export = self.modules[*m].export.clone();
                self.value_of(*m, &export, depth + 1)
            }
            V::Local(m, name) => {
                let m = if *m == usize::MAX { module } else { *m };
                let local = self.modules[m].locals.get(name).cloned();
                let members = self.modules[m].members.get(name).cloned();
                match (local, members) {
                    (Some(V::Table(mut fields)), Some(more)) => {
                        fields.extend(more);
                        V::Table(fields)
                    }
                    (Some(V::Unknown(_)) | None, Some(more)) => V::Table(more),
                    (Some(v), _) => {
                        let v = self.value_of(m, &v, depth + 1);
                        match (v, self.modules[m].members.get(name).cloned()) {
                            (V::Table(mut f), Some(more)) => {
                                f.extend(more);
                                V::Table(f)
                            }
                            (v, _) => v,
                        }
                    }
                    // The place's own Instances.
                    (None, None) if name == "script" => V::Inst(self.paths[m].0.clone()),
                    (None, None) if self.game && name == "game" => V::Inst(Vec::new()),
                    (None, None) if self.game && name == "workspace" => {
                        V::Inst(vec!["Workspace".into()])
                    }
                    (None, None) => V::Unknown(format!("`{name}`, which is not the module's own")),
                }
            }
            V::Field(o, f) => {
                let mut o = self.value_of(module, o, depth + 1);
                if let V::Inst(mut path) = o {
                    if f == "Parent" {
                        return match path.pop() {
                            Some(_) => V::Inst(path),
                            None => V::Unknown("the parent of `game`".into()),
                        };
                    }
                    path.push(f.clone());
                    return V::Inst(path);
                }
                if let V::Module(t) = o {
                    let export = self.modules[t].export.clone();
                    o = self.value_of(t, &export, depth + 1);
                }
                match o {
                    V::Table(fields) => match fields.iter().rev().find(|(n, _)| n == f) {
                        Some((_, v)) => {
                            let v = v.clone();
                            self.value_of(module, &v, depth + 1)
                        }
                        None => V::Unknown(format!("`.{f}` of a table that has none")),
                    },
                    _ => V::Unknown(format!("`.{f}` of {}", o.what())),
                }
            }
            V::Fn { .. } | V::Num | V::Str | V::Bool | V::Unknown(_) => v.clone(),
            V::Table(fields) => {
                V::Table(fields.iter().map(|(n, v)| (n.clone(), v.clone())).collect())
            }
        }
    }

    /// One field of the package's table, into the library.
    fn entry(&mut self, lib: &mut Library, name: &str, v: V) {
        self.entry_in(0, lib, name, v);
    }

    /// One field of the table module `top` gives back, into the library.
    fn entry_in(&mut self, top: usize, lib: &mut Library, name: &str, v: V) {
        let mut v = self.value_of(top, &v, 0);
        if let V::Module(t) = v {
            let export = self.modules[t].export.clone();
            v = self.value_of(t, &export, 0);
        }
        let what = format!("{}.{name}", self.alias);
        match v {
            V::Fn { .. } => match self.sig_of(&v) {
                Ok(sig) => lib.functions.push((name.to_string(), sig)),
                Err(why) => self.left_out.push((what, why)),
            },
            V::Num => {
                lib.consts.insert(name.to_string(), ApiType::Number);
            }
            V::Str => {
                lib.consts.insert(name.to_string(), ApiType::String);
            }
            V::Bool => {
                lib.consts.insert(name.to_string(), ApiType::Bool);
            }
            // A value the module gives a type: `module.Hooks = {} :: {Hook}`.
            V::Cast(m, _, ty) if self.game => match self.convert(m, &ty, &what) {
                Ok(ApiType::Fn(params, ret)) => {
                    let sig = Sig {
                        params: params
                            .into_iter()
                            .enumerate()
                            .map(|(k, ty)| Param {
                                name: format!("value{}", k + 1),
                                optional: matches!(ty, ApiType::Optional(_) | ApiType::Any),
                                ty,
                            })
                            .collect(),
                        rest: None,
                        ret: *ret,
                        each: false,
                        yields: false,
                        generics: Vec::new(),
                    };
                    lib.functions.push((name.to_string(), sig));
                }
                Ok(ty) => {
                    lib.consts.insert(name.to_string(), ty);
                }
                Err(why) => self.left_out.push((what, why)),
            },
            V::Table(_) => self.left_out.push((what, "a table of its own".into())),
            V::Unknown(why) => self.left_out.push((what, why)),
            other => self.left_out.push((what, other.what().to_string())),
        }
    }

    /// A function's Rivet signature, or why it has none.
    fn sig_of(&mut self, v: &V) -> Result<Sig, String> {
        let V::Fn { generics, .. } = v else {
            return Err("not a function".into());
        };
        let outer = std::mem::take(&mut self.scope);
        self.scope = generics
            .iter()
            .map(|g| (g.clone(), ApiType::Param(g.clone())))
            .collect();
        let out = self.sig_in_scope(v);
        self.scope = outer;
        out
    }

    fn sig_in_scope(&mut self, v: &V) -> Result<Sig, String> {
        let V::Fn {
            module,
            generics,
            params,
            rest,
            ret,
            gives,
        } = v
        else {
            return Err("not a function".into());
        };
        let mut out = Sig {
            params: Vec::new(),
            rest: None,
            ret: ApiType::Unit,
            each: false,
            yields: false,
            generics: generics.clone(),
        };
        for (n, t) in params {
            let ty = match t {
                Some(t) => self.convert(*module, t, &n.to_string())?,
                None => ApiType::Any,
            };
            out.params.push(Param {
                name: n.clone(),
                optional: matches!(ty, ApiType::Optional(_) | ApiType::Any),
                ty,
            });
        }
        // Only the last values may be left out.
        let mut seen_required = false;
        for p in out.params.iter_mut().rev() {
            if !p.optional {
                seen_required = true;
            } else if seen_required {
                p.optional = false;
            }
        }
        if let Some(r) = rest {
            out.rest = Some(match r {
                Some(t) => self.convert(*module, t, "...")?,
                None => ApiType::Any,
            });
        }
        out.ret = match ret {
            Some(ts) => self.ret_of(*module, ts)?,
            None if *gives => ApiType::Any,
            None => ApiType::Unit,
        };
        Ok(out)
    }

    fn ret_of(&mut self, module: usize, ts: &[LT]) -> Result<ApiType, String> {
        match ts {
            [] => Ok(ApiType::Unit),
            [LT::Named(n, _)] if n.len() == 1 && n[0] == "nil" => Ok(ApiType::Unit),
            [LT::Named(n, _)] if n.len() == 1 && n[0] == "()" => Ok(ApiType::Unit),
            [t] => self.convert(module, t, "what it gives back"),
            // A module of the place's several values are a tuple, as a
            // Roblox method's are.
            _ if self.game => {
                let mut parts = Vec::new();
                for t in ts {
                    parts.push(self.convert(module, t, "what it gives back")?);
                }
                Ok(ApiType::Tuple(parts))
            }
            _ => Err(format!(
                "it gives back {} values, and a Rivet call takes one",
                ts.len()
            )),
        }
    }

    /// A type as Rivet says it, read in module `m`. In a game's place, a
    /// type Rivet can't say is `any`, and named in `left_out`.
    fn convert(&mut self, m: usize, t: &LT, ctx: &str) -> Result<ApiType, String> {
        match self.convert_strict(m, t, ctx) {
            Err(why) if self.game => {
                self.left_out
                    .push((ctx.to_string(), format!("`any`: {why}")));
                Ok(ApiType::Any)
            }
            r => r,
        }
    }

    fn convert_strict(&mut self, m: usize, t: &LT, ctx: &str) -> Result<ApiType, String> {
        match t {
            LT::Lit(k) => Ok(match *k {
                "boolean" => ApiType::Bool,
                _ => ApiType::String,
            }),
            LT::Opt(inner) => Ok(match self.convert(m, inner, ctx)? {
                o @ (ApiType::Optional(_) | ApiType::Any) => o,
                t => ApiType::Optional(Box::new(t)),
            }),
            LT::Union(parts) => {
                let nil = parts
                    .iter()
                    .any(|p| matches!(p, LT::Named(n, _) if n.len() == 1 && n[0] == "nil"));
                let rest: Vec<&LT> = parts
                    .iter()
                    .filter(|p| !matches!(p, LT::Named(n, _) if n.len() == 1 && n[0] == "nil"))
                    .collect();
                let mut types = Vec::new();
                for p in &rest {
                    types.push(self.convert(m, p, ctx)?);
                }
                types.dedup();
                let one = if types.len() == 1 {
                    types.pop().unwrap()
                } else if let Some(c) = common_class(&types) {
                    // `BasePart | Model`: what both are, a PVInstance.
                    ApiType::Named(c)
                } else {
                    // A union Rivet can't say, as Roblox's own are.
                    if self.game {
                        self.left_out.push((
                            ctx.to_string(),
                            "`any`: a union of types Rivet holds apart".to_string(),
                        ));
                    }
                    ApiType::Any
                };
                Ok(match (nil, one) {
                    (true, t @ (ApiType::Optional(_) | ApiType::Any)) => t,
                    (true, t) => ApiType::Optional(Box::new(t)),
                    (false, t) => t,
                })
            }
            LT::Inter(parts) => match self.class_and_tables(m, parts) {
                Some(class) => Ok(ApiType::Named(class)),
                None => Err(format!(
                    "{ctx}: an intersection of types, which Rivet can't say"
                )),
            },
            // A type pack's values: one value, as Rivet's type parameter is.
            LT::Pack(inner) => match &**inner {
                LT::Named(p, a)
                    if p.len() == 1 && a.is_empty() && self.in_scope(&p[0]).is_some() =>
                {
                    Ok(self.in_scope(&p[0]).unwrap())
                }
                _ => Err(format!("{ctx}: a type pack")),
            },
            LT::Other(what) => Err(format!("{ctx}: {what}")),
            LT::Fn {
                generic,
                params,
                rest,
                ret,
            } => {
                if *generic {
                    return Err(format!("{ctx}: a generic function type"));
                }
                if rest.is_some() {
                    return Err(format!("{ctx}: a function type with `...`"));
                }
                let mut ps = Vec::new();
                for (_, p) in params {
                    ps.push(self.convert(m, p, ctx)?);
                }
                let r = self.ret_of(m, ret)?;
                Ok(ApiType::Fn(ps, Box::new(r)))
            }
            LT::Table { fields, indexer } => {
                if fields.is_empty() {
                    return match indexer {
                        Some(b) => {
                            let (k, v) = &**b;
                            let k = self.convert(m, k, ctx)?;
                            let v = self.convert(m, v, ctx)?;
                            Ok(if k == ApiType::Number {
                                ApiType::List(Box::new(v))
                            } else {
                                ApiType::Map(Box::new(k), Box::new(v))
                            })
                        }
                        None => Ok(ApiType::Any),
                    };
                }
                // A table type written in place: a type of its own, named
                // for where it is.
                let prefix = format!("{}.", self.prefix(m));
                let at = if self.game {
                    ctx.strip_prefix(&prefix).unwrap_or(ctx)
                } else {
                    ctx
                };
                let name = at
                    .split(|c: char| !c.is_ascii_alphanumeric() && c != '_')
                    .filter(|s| !s.is_empty())
                    .map(|s| {
                        let mut c = s.chars();
                        c.next()
                            .map(|f| f.to_ascii_uppercase().to_string() + c.as_str())
                            .unwrap_or_default()
                    })
                    .collect::<String>();
                let key = (m, format!("{{{name}}}{}", self.types.len()));
                Ok(ApiType::Named(self.table_type(key, &name, &[], fields)?))
            }
            LT::Named(path, args) => self.named(m, path, args, ctx),
        }
    }

    fn named(
        &mut self,
        m: usize,
        path: &[String],
        args: &[LT],
        ctx: &str,
    ) -> Result<ApiType, String> {
        let base = crate::roblox::base();
        if path.len() == 1 {
            let n = path[0].as_str();
            match n {
                "number" => return Ok(ApiType::Number),
                "string" => return Ok(ApiType::String),
                "boolean" => return Ok(ApiType::Bool),
                "any" | "unknown" => return Ok(ApiType::Any),
                "nil" => return Err(format!("{ctx}: `nil` alone")),
                _ => {}
            }
            if args.is_empty()
                && let Some(t) = self.in_scope(n)
            {
                return Ok(t);
            }
            if let Some((params, ty)) = self.modules[m].types.get(n).cloned() {
                return self.alias(m, n, &params, &ty, args, ctx);
            }
            if base.class(n).is_some() || base.datatype_index.contains_key(n) {
                return Ok(ApiType::Named(n.to_string()));
            }
            return Err(format!("{ctx}: `{n}`, a type Rivet can't find"));
        }
        if path.len() == 2 {
            if path[0] == "Enum" && base.enum_index.contains_key(&path[1]) {
                return Ok(ApiType::Enum(path[1].clone()));
            }
            // `Types.Grid`: a type of a required module.
            if let Some(local) = self.modules[m].locals.get(&path[0]).cloned()
                && let V::Module(t) = self.value_of(m, &local, 0)
                && let Some((params, ty)) = self.modules[t].types.get(&path[1]).cloned()
            {
                // The types given are read where they are written.
                let mut given = Vec::new();
                for a in args {
                    given.push(self.convert(m, a, ctx)?);
                }
                return self.alias_given(t, &path[1], &params, &ty, given, ctx);
            }
        }
        Err(format!(
            "{ctx}: `{}`, a type Rivet can't find",
            path.join(".")
        ))
    }

    /// The type in scope for the name `n`, if a type parameter has it.
    fn in_scope(&self, n: &str) -> Option<ApiType> {
        self.scope
            .iter()
            .rev()
            .find(|(p, _)| p == n)
            .map(|(_, t)| t.clone())
    }

    /// A type alias, `type Grid = ...` or `type Signal<T...> = ...`, in
    /// module `m`, used with the types `args` written in module `m` too.
    fn alias(
        &mut self,
        m: usize,
        name: &str,
        params: &[String],
        ty: &LT,
        args: &[LT],
        ctx: &str,
    ) -> Result<ApiType, String> {
        let mut given = Vec::new();
        for a in args {
            given.push(self.convert(m, a, ctx)?);
        }
        self.alias_given(m, name, params, ty, given, ctx)
    }

    /// A type alias in module `m`, with the types given for its parameters
    /// already read.
    fn alias_given(
        &mut self,
        m: usize,
        name: &str,
        params: &[String],
        ty: &LT,
        given: Vec<ApiType>,
        ctx: &str,
    ) -> Result<ApiType, String> {
        if given.len() != params.len() {
            return Err(format!(
                "{ctx}: `{name}` with {} types, and it takes {}",
                given.len(),
                params.len()
            ));
        }
        let named = |full: String, given: Vec<ApiType>| {
            if given.is_empty() {
                ApiType::Named(full)
            } else {
                ApiType::Generic(full, given)
            }
        };
        let key = (m, name.to_string());
        if let Some(&i) = self.type_keys.get(&key) {
            return Ok(named(self.types[i].name.clone(), given));
        }
        // A type that names itself through something other than a table.
        if self.converting.contains(&key) {
            // `type Victor = Participant | Role`, met again inside one of
            // them: what it stands for, from the tables already made.
            if let Some(t) = self.shallow(m, ty) {
                return Ok(t);
            }
            return Err(format!("{ctx}: `{name}`, a type that holds itself"));
        }
        match ty {
            LT::Table { fields, .. } if !fields.is_empty() => {
                let full = self.table_type(key, name, params, fields)?;
                Ok(named(full, given))
            }
            LT::Inter(parts) if self.class_and_tables(m, parts).is_some() => {
                // `Instance & { Static: Instance }`: an Instance whose
                // children the table names, which Rivet reads as the class.
                Ok(ApiType::Named(self.class_and_tables(m, parts).unwrap()))
            }
            LT::Inter(parts) => {
                // `A & { ... }`: every part's fields, when each is a table.
                let mut fields = Vec::new();
                for p in parts {
                    match self.resolved_table(m, p) {
                        Some(f) => fields.extend(f),
                        None => return Err(format!("{ctx}: `{name}`, an intersection of types")),
                    }
                }
                let full = self.table_type(key, name, params, &fields)?;
                Ok(named(full, given))
            }
            _ => {
                // Any other alias stands for its type, with the types given
                // in its parameters' places.
                let outer = std::mem::take(&mut self.scope);
                self.scope = params.iter().cloned().zip(given).collect();
                self.converting.push(key.clone());
                let r = self.convert(m, ty, ctx);
                self.converting.retain(|k| *k != key);
                self.scope = outer;
                r
            }
        }
    }

    /// A type made of tables already made, `nil` and classes, as Rivet says
    /// it without converting anything again: `None` for anything else.
    fn shallow(&self, m: usize, t: &LT) -> Option<ApiType> {
        match t {
            LT::Named(p, a) if p.len() == 1 && p[0] == "nil" && a.is_empty() => None,
            LT::Named(p, a) if p.len() == 1 && a.is_empty() => {
                if let Some(&i) = self.type_keys.get(&(m, p[0].clone())) {
                    return Some(ApiType::Named(self.types[i].name.clone()));
                }
                crate::roblox::base()
                    .class(&p[0])
                    .map(|_| ApiType::Named(p[0].clone()))
            }
            LT::Opt(inner) => Some(match self.shallow(m, inner)? {
                o @ (ApiType::Optional(_) | ApiType::Any) => o,
                t => ApiType::Optional(Box::new(t)),
            }),
            LT::Union(parts) => {
                let nil = |p: &LT| matches!(p, LT::Named(n, _) if n.len() == 1 && n[0] == "nil");
                let mut types = Vec::new();
                for p in parts.iter().filter(|p| !nil(p)) {
                    types.push(self.shallow(m, p)?);
                }
                types.dedup();
                let one = if types.len() == 1 {
                    types.pop().unwrap()
                } else {
                    common_class(&types)
                        .map(ApiType::Named)
                        .unwrap_or(ApiType::Any)
                };
                Some(match (parts.iter().any(nil), one) {
                    (true, t @ (ApiType::Optional(_) | ApiType::Any)) => t,
                    (true, t) => ApiType::Optional(Box::new(t)),
                    (false, t) => t,
                })
            }
            _ => None,
        }
    }

    /// `Instance & { ... }`: the one class among tables.
    fn class_and_tables(&self, m: usize, parts: &[LT]) -> Option<String> {
        let base = crate::roblox::base();
        let mut class = None;
        for p in parts {
            match p {
                LT::Named(n, a) if n.len() == 1 && a.is_empty() && base.class(&n[0]).is_some() => {
                    if class.replace(n[0].clone()).is_some() {
                        return None;
                    }
                }
                _ => {
                    self.resolved_table(m, p)?;
                }
            }
        }
        class
    }

    /// The fields of a table type, through aliases.
    fn resolved_table(&self, m: usize, t: &LT) -> Option<Vec<(String, LT)>> {
        match t {
            LT::Table { fields, .. } => Some(fields.clone()),
            LT::Named(p, a) if p.len() == 1 && a.is_empty() => {
                let (params, ty) = self.modules[m].types.get(&p[0])?;
                if !params.is_empty() {
                    return None;
                }
                self.resolved_table(m, ty)
            }
            _ => None,
        }
    }

    /// A table type made a Rivet type `alias.Name`: its function fields that
    /// take `self` first are methods, the rest fields that can be set. Its
    /// type parameters, if any, are its own: a table written in place inside
    /// a generic function names none of the function's. Gives its name.
    fn table_type(
        &mut self,
        key: (usize, String),
        name: &str,
        params: &[String],
        fields: &[(String, LT)],
    ) -> Result<String, String> {
        let outer = std::mem::take(&mut self.scope);
        self.scope = params
            .iter()
            .map(|p| (p.clone(), ApiType::Param(p.clone())))
            .collect();
        let r = self.table_fields(key, name, params, fields);
        self.scope = outer;
        r
    }

    fn table_fields(
        &mut self,
        key: (usize, String),
        name: &str,
        params: &[String],
        fields: &[(String, LT)],
    ) -> Result<String, String> {
        let m = key.0;
        let prefix = self.prefix(m);
        let mut full = format!("{prefix}.{name}");
        let mut n = 2;
        while self.types.iter().any(|t| t.name == full) {
            full = format!("{prefix}.{name}{n}");
            n += 1;
        }
        let i = self.types.len();
        let luau = self.game.then(|| {
            let file = self.paths[m]
                .1
                .file
                .as_ref()
                .map(|f| f.to_string_lossy().replace('\\', "/"))
                .and_then(|f| f.rfind("/place/").map(|at| f[at + 1..].to_string()))
                .unwrap_or_else(|| format!("place/{}.luau", self.paths[m].0.join("/")));
            let module = &self.modules[m];
            if module.exported.iter().any(|e| e == name) {
                format!("`export type {name}` in {file}")
            } else if module.types.contains_key(name) {
                format!("`type {name}` in {file}")
            } else {
                format!("a table type in {file}")
            }
        });
        self.types.push(DataType {
            name: full.clone(),
            package: true,
            params: params.to_vec(),
            luau,
            ..DataType::default()
        });
        self.type_keys.insert(key, i);
        for (f, t) in fields {
            let ctx = format!("{full}.{f}");
            match t {
                LT::Fn {
                    params,
                    generic: false,
                    rest: None,
                    ret,
                } if params.first().is_some_and(|(n, t)| {
                    n.as_deref() == Some("self")
                        // `GetHealth: (Prop) -> number`: Luau's way to say a method.
                        || matches!(t, LT::Named(p, _) if p.len() == 1 && p[0] == name)
                }) =>
                {
                    let mut sig = Sig {
                        params: Vec::new(),
                        rest: None,
                        ret: ApiType::Unit,
                        each: false,
                        yields: false,
                        generics: Vec::new(),
                    };
                    let mut ok = Ok(());
                    for (k, (pn, pt)) in params.iter().enumerate().skip(1) {
                        match self.convert(m, pt, &ctx) {
                            Ok(ty) => sig.params.push(Param {
                                name: pn.clone().unwrap_or_else(|| format!("value{k}")),
                                optional: matches!(ty, ApiType::Optional(_)),
                                ty,
                            }),
                            Err(e) => {
                                ok = Err(e);
                                break;
                            }
                        }
                    }
                    let mut seen_required = false;
                    for p in sig.params.iter_mut().rev() {
                        if !p.optional {
                            seen_required = true;
                        } else if seen_required {
                            p.optional = false;
                        }
                    }
                    match ok.and_then(|()| self.ret_of(m, ret)) {
                        Ok(r) => {
                            sig.ret = r;
                            self.types[i].methods.insert(f.clone(), vec![sig]);
                        }
                        Err(e) => self.left_out.push((ctx, e)),
                    }
                }
                _ => match self.convert(m, t, &ctx) {
                    Ok(ty) => {
                        self.types[i].fields.insert(f.clone(), ty);
                        self.types[i].settable.insert(f.clone());
                    }
                    Err(e) => self.left_out.push((ctx, e)),
                },
            }
        }
        Ok(full)
    }

    /// What names module `m`'s types: the game's name for the module, a
    /// package's own name, or else the module's.
    fn prefix(&self, m: usize) -> String {
        match self.names.get(&m) {
            Some(n) => n.clone(),
            None if self.game => self.paths[m].0.last().cloned().unwrap_or_default(),
            None => self.alias.clone(),
        }
    }

    fn finish(self, mut library: Library) -> Read {
        library.functions.sort_by(|a, b| a.0.cmp(&b.0));
        let mut left_out = self.left_out;
        left_out.sort();
        left_out.dedup();
        Read {
            library,
            types: self.types,
            left_out,
        }
    }
}

/// The nearest class every one of `types` is, when each is a class.
fn common_class(types: &[ApiType]) -> Option<String> {
    let base = crate::roblox::base();
    let chain = |t: &ApiType| -> Option<Vec<usize>> {
        let ApiType::Named(n) = t else { return None };
        let mut at = base.class(n)?;
        let mut out = vec![at];
        while let Some(up) = base.classes[at].superclass {
            out.push(up);
            at = up;
        }
        Some(out)
    };
    let mut common = chain(types.first()?)?;
    for t in &types[1..] {
        let other = chain(t)?;
        common.retain(|c| other.contains(c));
    }
    common.first().map(|&c| base.classes[c].name.clone())
}

fn set_module(v: &mut V, m: usize) {
    match v {
        V::Fn { module, .. } if *module == usize::MAX => *module = m,
        V::Local(module, _) if *module == usize::MAX => *module = m,
        V::Table(fields) => {
            for (_, f) in fields {
                set_module(f, m);
            }
        }
        V::Field(o, _) => set_module(o, m),
        V::Require(module, _) if *module == usize::MAX => *module = m,
        V::RequireOf(inner) => set_module(inner, m),
        V::Cast(module, inner, _) => {
            if *module == usize::MAX {
                *module = m;
            }
            set_module(inner, m);
        }
        _ => {}
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn pkg(files: &[(&str, &str)]) -> Item {
        // files: path with `/`, source; `init` makes a module of its folder.
        fn put(item: &mut Item, path: &[&str], src: &str) {
            if path.len() == 1 {
                if path[0] == "init" {
                    item.kind = Kind::Module;
                    item.source = src.to_string();
                } else {
                    item.children.push(Item::module(path[0], src.to_string()));
                }
                return;
            }
            if item.child(path[0]).is_none() {
                item.children.push(Item::folder(path[0], vec![]));
            }
            let c = item
                .children
                .iter_mut()
                .find(|c| c.name == path[0])
                .unwrap();
            put(c, &path[1..], src);
        }
        let mut root = Item::folder("pkg", vec![]);
        for (p, s) in files {
            let parts: Vec<&str> = p.split('/').collect();
            put(&mut root, &parts, s);
        }
        root
    }

    #[test]
    fn reads_a_typed_package() {
        let root = pkg(&[
            (
                "init",
                "local Types = require(\"@self/Types\")\nexport type Grid = Types.Grid\nreturn {\n  version = 3,\n  Grid = require(\"@self/Classes/Grid\").new,\n  spin = function<T>(x: T): T return x end,\n}\n",
            ),
            (
                "Types",
                "export type Grid = {\n  width: number,\n  getNode: (self: Grid, x: number, y: number) -> Node | nil,\n}\nexport type Node = { x: number, walkable: boolean }\nreturn {}\n",
            ),
            (
                "Classes/Grid",
                "local Types = require(\"../Types\")\ntype GridProps = { width: number, height: number? }\nlocal Grid = {}\nGrid.__index = Grid\nfunction Grid.new(props: GridProps): Types.Grid\n  local self = setmetatable({}, Grid)\n  if props then return self end\n  return self\nend\nreturn Grid\n",
            ),
        ]);
        let r = read_tree(&root, "astar");
        let names: Vec<&str> = r
            .library
            .functions
            .iter()
            .map(|(n, _)| n.as_str())
            .collect();
        assert_eq!(names, ["Grid", "spin"]);
        assert_eq!(r.library.consts.get("version"), Some(&ApiType::Number));
        let sig = &r.library.functions[0].1;
        assert_eq!(sig.ret, ApiType::Named("astar.Grid".into()));
        let props = match &sig.params[0].ty {
            ApiType::Named(n) => n.clone(),
            t => panic!("{t:?}"),
        };
        assert_eq!(props, "astar.GridProps");
        let grid = r.types.iter().find(|t| t.name == "astar.Grid").unwrap();
        assert_eq!(grid.fields.get("width"), Some(&ApiType::Number));
        let get = &grid.methods.get("getNode").unwrap()[0];
        assert_eq!(
            get.ret,
            ApiType::Optional(Box::new(ApiType::Named("astar.Node".into())))
        );
        let p = r
            .types
            .iter()
            .find(|t| t.name == "astar.GridProps")
            .unwrap();
        assert_eq!(
            p.fields.get("height"),
            Some(&ApiType::Optional(Box::new(ApiType::Number)))
        );
        // A generic function reads as a Rivet generic one.
        let spin = &r.library.functions[1].1;
        assert_eq!(spin.generics, ["T"]);
        assert_eq!(spin.params[0].ty, ApiType::Param("T".into()));
        assert_eq!(spin.ret, ApiType::Param("T".into()));
    }

    #[test]
    fn reads_generic_functions_and_types() {
        let root = pkg(&[(
            "init",
            "export type Callback<T> = (T) -> ()
             export type Connection = { Connected: boolean, Disconnect: (self: Connection) -> () }
             export type Signal<T...> = {
               Fire: (self: Signal<T...>, T...) -> (),
               Connect: (self: Signal<T...>, fn: Callback<T...>) -> Connection,
               Wait: (self: Signal<T...>) -> T...,
               Last: (self: Signal<T...>) -> Box<number>,
             }
             type Box<V> = { value: V }
             local Signal = {}
             function Signal.new<T...>(): Signal<T...>
  return nil :: any
end
             function Signal.pair<A, B>(a: A, b: B): { first: A }
  return { first = a }
end
             return { new = Signal.new, pair = Signal.pair }
",
        )]);
        let r = read_tree(&root, "sig");
        let new = &r
            .library
            .functions
            .iter()
            .find(|(n, _)| n == "new")
            .unwrap()
            .1;
        assert_eq!(new.generics, ["T"]);
        assert_eq!(
            new.ret,
            ApiType::Generic("sig.Signal".into(), vec![ApiType::Param("T".into())])
        );
        let signal = r.types.iter().find(|t| t.name == "sig.Signal").unwrap();
        assert_eq!(signal.params, ["T"]);
        let t = ApiType::Param("T".into());
        assert_eq!(signal.methods["Fire"][0].params[0].ty, t);
        assert_eq!(
            signal.methods["Connect"][0].params[0].ty,
            ApiType::Fn(vec![t.clone()], Box::new(ApiType::Unit))
        );
        assert_eq!(signal.methods["Wait"][0].ret, t);
        assert_eq!(
            signal.methods["Last"][0].ret,
            ApiType::Generic("sig.Box".into(), vec![ApiType::Number])
        );
        let boxed = r.types.iter().find(|t| t.name == "sig.Box").unwrap();
        assert_eq!(boxed.fields["value"], ApiType::Param("V".into()));
        // A table written in place names none of the function's parameters.
        assert!(
            r.left_out
                .iter()
                .any(|(w, why)| w == "sig.WhatItGivesBack.first" && why.contains("`A`")),
            "{:?}",
            r.left_out
        );
    }

    #[test]
    fn reads_instance_requires_and_members() {
        let root = pkg(&[
            (
                "init",
                "local Signal = {}\nSignal.__index = Signal\nlocal Util = require(script.Util)\nfunction Signal.new(): number return 1 end\nfunction Signal.count(list: {string}, keep: (string) -> boolean): number return #list end\nSignal.Util = Util\nreturn Signal\n",
            ),
            (
                "Util",
                "return { add = function(a: number, b: number): number return a + b end }",
            ),
        ]);
        let r = read_tree(&root, "sig");
        let names: Vec<&str> = r
            .library
            .functions
            .iter()
            .map(|(n, _)| n.as_str())
            .collect();
        assert_eq!(names, ["count", "new"]);
        let count = &r.library.functions[0].1;
        assert_eq!(count.params[0].ty, ApiType::List(Box::new(ApiType::String)));
        assert_eq!(
            count.params[1].ty,
            ApiType::Fn(vec![ApiType::String], Box::new(ApiType::Bool))
        );
        assert!(r.left_out.iter().any(|(w, _)| w == "sig.Util"));
    }
}

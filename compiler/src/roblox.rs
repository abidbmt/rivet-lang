//! Roblox's API: the classes, enums, data types, libraries and globals a game
//! script can use, read from `compiler/roblox/api.txt`, which
//! `tools/roblox-api.py` writes from Roblox's own sources (that folder's
//! README says which). The checker types Roblox code from this, so a typo in a
//! property or a wrong value is a compile error.
//!
//! Read once per run, on first use.

use crate::fast::HashMap;
use std::sync::OnceLock;

const API_TEXT: &str = include_str!("../roblox/api.txt");

/// A type as the API file writes it, in Rivet's type syntax.
#[derive(Debug, Clone, PartialEq)]
pub enum ApiType {
    Int,
    Number,
    String,
    Bool,
    Unit,
    /// A type Rivet cannot say yet, such as a union.
    Any,
    /// Luau's `buffer`.
    Buffer,
    /// A class, or a data type such as `Vector3`.
    Named(String),
    /// `Enum.PartType`.
    Enum(String),
    Optional(Box<ApiType>),
    List(Box<ApiType>),
    Tuple(Vec<ApiType>),
    /// `[K: V]`: a package's `{[K]: V}`.
    Map(Box<ApiType>, Box<ApiType>),
    /// `fn(A) -> R`: a package's function type, which a Rivet function
    /// value fits.
    Fn(Vec<ApiType>, Box<ApiType>),
    /// `event(Vector3)`: an event a method gives, with the values it fires.
    Event(Vec<ApiType>),
    /// `Self`: the class the method is called on, as `Clone` gives.
    Same,
    /// `T`: a type parameter of a package's generic function or type, by
    /// its name there.
    Param(String),
    /// `signal.Signal[T]`: a package's generic type with the types in its
    /// parameters' places.
    Generic(String, Vec<ApiType>),
}

#[derive(Debug, Clone, PartialEq)]
pub struct Param {
    pub name: String,
    pub ty: ApiType,
    /// It has a default, so a call may leave it out.
    pub optional: bool,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Sig {
    pub params: Vec<Param>,
    /// `...: T`: any number of `T` after the named ones.
    pub rest: Option<ApiType>,
    pub ret: ApiType,
    /// `-> ...T`: a `T` for each value it is given, as
    /// `CFrame.PointToObjectSpace` gives.
    pub each: bool,
    /// The method may yield: other code can run before it returns.
    pub yields: bool,
    /// A package's generic function: its type parameters, which its types
    /// name as `ApiType::Param`.
    pub generics: Vec<String>,
}

#[derive(Debug, Clone, PartialEq)]
pub enum Member {
    Prop { ty: ApiType, readonly: bool },
    Method(Sig),
    Event(Vec<Param>),
    Callback(Sig),
}

#[derive(Debug, Clone)]
pub struct Class {
    pub name: String,
    pub superclass: Option<usize>,
    pub creatable: bool,
    pub service: bool,
    pub members: HashMap<String, Member>,
    /// A method listed more than once has a form for each count of values:
    /// `members` holds the first, and this every form, in order
    /// (`WaitForChild(name)` and `WaitForChild(name, timeOut)`).
    pub forms: HashMap<String, Vec<Sig>>,
}

#[derive(Debug, Clone)]
pub struct Enum {
    pub name: String,
    pub items: Vec<(String, i64)>,
}

#[derive(Debug, Clone, Default)]
pub struct DataType {
    pub name: String,
    /// `Vector3.new`, `Color3.fromRGB`: functions that make one. Several
    /// forms of one name are kept in order.
    pub constructors: Vec<(String, Sig)>,
    pub consts: HashMap<String, ApiType>,
    pub fields: HashMap<String, ApiType>,
    /// Each method's forms, in order: `Random.NextNumber()` and
    /// `NextNumber(min, max)`.
    pub methods: HashMap<String, Vec<Sig>>,
    pub statics: Vec<(String, Sig)>,
    /// `(left, op, right) -> result`.
    pub ops: Vec<(ApiType, String, ApiType, ApiType)>,
    /// A Luau package's type (`packages::luau`): a table the package's
    /// code can change at any call, so the optimizer never keeps a field's
    /// value across one, and a method is called with `:`.
    pub package: bool,
    /// Fields a game may set: a package's, which are plain table fields.
    pub settable: crate::fast::HashSet<String>,
    /// A package's generic type: its type parameters, which its fields and
    /// methods name as `ApiType::Param`. A value of it says the types in
    /// their places: `signal.Signal[number]`.
    pub params: Vec<String>,
    /// For a Luau module's type, the Luau it is read from, for errors to
    /// say: "`types.Participant` is `export type Participant` in
    /// place/ReplicatedStorage/API/Types.luau".
    pub luau: Option<String>,
}

#[derive(Debug, Clone, Default)]
pub struct Library {
    pub name: String,
    /// A Luau package's (`with`), which the game's Luau requires.
    pub package: bool,
    /// For a Luau module of the place, `use "@game/..." as shop { ... }`,
    /// the path the game's Luau requires it by.
    pub place: Option<String>,
    pub consts: HashMap<String, ApiType>,
    /// Several forms of one name are kept in order: `math.random`.
    pub functions: Vec<(String, Sig)>,
    /// A Luau module that gives back a function, called by its name:
    /// `use "@game/.../CalculateFallDamage" as fall_damage`, then
    /// `fall_damage(velocity)`.
    pub call: Option<Sig>,
    /// A Luau module's types that are not tables of their own, by name:
    /// `export type Phase = "Waiting" | "Playing"` is `string`.
    pub aliases: HashMap<String, ApiType>,
    /// What of a Luau module's Rivet can't read, by name, and why, so an
    /// error can say it.
    pub left_out: HashMap<String, String>,
}

#[derive(Debug, Clone)]
pub enum Global {
    Value(ApiType),
    Function(Sig),
}

#[derive(Debug, Default)]
pub struct Api {
    pub classes: Vec<Class>,
    pub class_index: HashMap<String, usize>,
    pub enums: Vec<Enum>,
    pub enum_index: HashMap<String, usize>,
    pub datatypes: Vec<DataType>,
    pub datatype_index: HashMap<String, usize>,
    pub libraries: Vec<Library>,
    pub library_index: HashMap<String, usize>,
    pub globals: HashMap<String, Global>,
    /// The first line of the file that names where it came from.
    pub source: String,
}

/// Roblox's API alone, as api.txt has it, for a game's scripts.
pub fn base() -> &'static Api {
    static API: OnceLock<Api> = OnceLock::new();
    API.get_or_init(|| {
        parse(API_TEXT, false).unwrap_or_else(|e| panic!("compiler/roblox/api.txt: {e}"))
    })
}

/// Roblox's API for a Studio plugin's script: a game's, with what only a
/// plugin may use (api.txt's members marked `plugin`), `plugin` itself, and
/// properties a plugin may set that a game only reads (`plugin-set`).
pub fn plugin_base() -> &'static Api {
    static API: OnceLock<Api> = OnceLock::new();
    API.get_or_init(|| {
        parse(API_TEXT, true).unwrap_or_else(|e| panic!("compiler/roblox/api.txt: {e}"))
    })
}

/// The API a program is checked against: a plugin's or a game's.
pub fn base_for(plugin: bool) -> &'static Api {
    if plugin { plugin_base() } else { base() }
}

thread_local! {
    /// The API of the game being compiled on this thread: Roblox's, and
    /// its Luau packages' (`with`).
    static CURRENT: std::cell::Cell<Option<&'static Api>> = const { std::cell::Cell::new(None) };
}

/// What a game can use: Roblox's API, and while a game with Luau packages
/// is being compiled (`with`), each package as a library of its own and its
/// types as data types named `alias.Name`.
pub fn api() -> &'static Api {
    CURRENT.with(|c| c.get()).unwrap_or_else(base)
}

/// The Luau packages a game uses, as the checker sees them: each by the
/// game's name for it.
#[derive(Debug, Clone, Default)]
pub struct Packages {
    pub luau: Vec<crate::packages::luau::Read>,
    /// What names this set of packages: each name and the exact package it
    /// stands for, so two builds of the same game share one API.
    pub key: String,
    /// Where the packages go in the place, and beside the tests.
    pub layout: crate::packages::Layout,
    /// The program is a Studio plugin (`[plugin]` in its rivet.toml), so it
    /// is checked against `plugin_base`.
    pub plugin: bool,
}

/// Runs `f` with the API of a game that uses `packages`: Roblox's, with the
/// packages' added. The same set of packages gives the same API, made once,
/// so the editor checking a game on every change makes it once.
pub fn with<R>(packages: Option<&Packages>, f: impl FnOnce() -> R) -> R {
    let merged = packages
        .filter(|p| !p.luau.is_empty() || p.plugin)
        .map(|p| {
            use std::sync::Mutex;
            static MADE: OnceLock<Mutex<HashMap<String, &'static Api>>> = OnceLock::new();
            if p.luau.is_empty() {
                return plugin_base();
            }
            let key = format!("{}{}", if p.plugin { "plugin\n" } else { "" }, p.key);
            let made = MADE.get_or_init(|| Mutex::new(HashMap::default()));
            if let Some(&a) = made.lock().unwrap().get(&key) {
                return a;
            }
            let a: &'static Api = Box::leak(Box::new(merge(base_for(p.plugin), p)));
            made.lock().unwrap().insert(key, a);
            a
        });
    let before = CURRENT.with(|c| c.replace(merged));
    struct Restore(Option<&'static Api>);
    impl Drop for Restore {
        fn drop(&mut self) {
            let b = self.0;
            CURRENT.with(|c| c.set(b));
        }
    }
    let _restore = Restore(before);
    f()
}

/// Runs `f` on a thread of its own as this one runs it: with the same API.
#[cfg(not(target_arch = "wasm32"))]
pub fn carried<R>(f: impl FnOnce() -> R) -> impl FnOnce() -> R {
    let api = CURRENT.get();
    move || {
        CURRENT.set(api);
        f()
    }
}

/// Roblox's API with packages added after everything it holds, so every
/// index of Roblox's own stays the same.
fn merge(base: &Api, p: &Packages) -> Api {
    let mut api = Api {
        classes: base.classes.clone(),
        class_index: base.class_index.clone(),
        enums: base.enums.clone(),
        enum_index: base.enum_index.clone(),
        datatypes: base.datatypes.clone(),
        datatype_index: base.datatype_index.clone(),
        libraries: base.libraries.clone(),
        library_index: base.library_index.clone(),
        globals: base.globals.clone(),
        source: base.source.clone(),
    };
    for r in &p.luau {
        api.library_index
            .insert(r.library.name.clone(), api.libraries.len());
        api.libraries.push(Library {
            package: true,
            ..r.library.clone()
        });
        for t in &r.types {
            api.datatype_index
                .insert(t.name.clone(), api.datatypes.len());
            api.datatypes.push(t.clone());
        }
    }
    api
}

impl Library {
    /// Whether this library is a Luau package's, which the game requires.
    pub fn is_package(&self) -> bool {
        self.package
    }
}

impl Api {
    pub fn class(&self, name: &str) -> Option<usize> {
        self.class_index.get(name).copied()
    }

    /// A class's member, looked for in the class and then up its superclasses.
    /// Each form of a class's method, by the class that declares it: one,
    /// or one for each count of values.
    pub fn method_forms(&self, class: usize, name: &str) -> Vec<&Sig> {
        match self.member(class, name) {
            Some((at, Member::Method(sig))) => match self.classes[at].forms.get(name) {
                Some(forms) => forms.iter().collect(),
                None => vec![sig],
            },
            _ => Vec::new(),
        }
    }

    pub fn member(&self, class: usize, name: &str) -> Option<(usize, &Member)> {
        let mut c = Some(class);
        while let Some(i) = c {
            if let Some(m) = self.classes[i].members.get(name) {
                return Some((i, m));
            }
            c = self.classes[i].superclass;
        }
        None
    }

    /// Whether `class` is `ancestor` or inherits from it.
    pub fn is_a(&self, class: usize, ancestor: usize) -> bool {
        let mut c = Some(class);
        while let Some(i) = c {
            if i == ancestor {
                return true;
            }
            c = self.classes[i].superclass;
        }
        false
    }

    /// Every member name a class has, its own and inherited, for "did you
    /// mean" hints.
    pub fn member_names(&self, class: usize) -> Vec<&str> {
        let mut out = Vec::new();
        let mut c = Some(class);
        while let Some(i) = c {
            out.extend(self.classes[i].members.keys().map(String::as_str));
            c = self.classes[i].superclass;
        }
        out
    }
}

/// Reads api.txt. A line marked `plugin` is read only for a plugin's API, and
/// a property marked `plugin-set` is read-only in a game's.
fn parse(text: &str, plugin: bool) -> Result<Api, String> {
    let mut api = Api::default();
    let mut supers: Vec<Option<String>> = Vec::new();
    enum In {
        Nothing,
        Class,
        Enum,
        DataType,
        Library,
    }
    let mut at = In::Nothing;
    for (n, line) in text.lines().enumerate() {
        let fail = |e: String| format!("line {}: {e}", n + 1);
        if let Some(rest) = line.strip_prefix("-- ") {
            if api.source.is_empty() && rest.starts_with("Roblox ") {
                api.source = rest.to_string();
            }
            continue;
        }
        if line.trim().is_empty() {
            continue;
        }
        let line = match line.strip_suffix(" plugin") {
            Some(_) if !plugin => continue,
            Some(l) => l,
            None => line,
        };
        let line: std::borrow::Cow<str> = match line.strip_suffix(" plugin-set") {
            Some(l) if plugin => l.into(),
            Some(l) => format!("{l} readonly").into(),
            None => line.into(),
        };
        let line: &str = &line;
        let (word, rest) = line.trim().split_once(' ').unwrap_or((line.trim(), ""));
        if !line.starts_with(' ') {
            match word {
                "class" => {
                    let mut parts = rest.split(' ');
                    let name = parts.next().unwrap_or_default().to_string();
                    let sup = parts.next().unwrap_or("-");
                    let flags: Vec<&str> = parts.collect();
                    api.class_index.insert(name.clone(), api.classes.len());
                    supers.push((sup != "-").then(|| sup.to_string()));
                    api.classes.push(Class {
                        name,
                        superclass: None,
                        creatable: flags.contains(&"creatable"),
                        service: flags.contains(&"service"),
                        members: HashMap::default(),
                        forms: HashMap::default(),
                    });
                    at = In::Class;
                }
                "enum" => {
                    api.enum_index.insert(rest.to_string(), api.enums.len());
                    api.enums.push(Enum {
                        name: rest.to_string(),
                        items: Vec::new(),
                    });
                    at = In::Enum;
                }
                "datatype" => {
                    api.datatype_index
                        .insert(rest.to_string(), api.datatypes.len());
                    api.datatypes.push(DataType {
                        name: rest.to_string(),
                        ..DataType::default()
                    });
                    at = In::DataType;
                }
                "library" => {
                    api.library_index
                        .insert(rest.to_string(), api.libraries.len());
                    api.libraries.push(Library {
                        name: rest.to_string(),
                        ..Library::default()
                    });
                    at = In::Library;
                }
                "global" => {
                    if let Some(f) = rest.strip_prefix("fn ") {
                        let (name, sig) = name_and_sig(f).map_err(fail)?;
                        api.globals.insert(name, Global::Function(sig));
                    } else {
                        let (name, ty) = rest
                            .split_once(": ")
                            .ok_or_else(|| fail("no type".into()))?;
                        api.globals
                            .insert(name.to_string(), Global::Value(ty_of(ty).map_err(fail)?));
                    }
                    at = In::Nothing;
                }
                _ => return Err(fail(format!("unknown line `{line}`"))),
            }
            continue;
        }
        match at {
            In::Class => {
                let class = api.classes.last_mut().unwrap();
                let (name, member) = match word {
                    "prop" => {
                        let (name, ty) = rest
                            .split_once(": ")
                            .ok_or_else(|| fail("no type".into()))?;
                        let (ty, readonly) = match ty.strip_suffix(" readonly") {
                            Some(t) => (t, true),
                            None => (ty, false),
                        };
                        (
                            name.to_string(),
                            Member::Prop {
                                ty: ty_of(ty).map_err(fail)?,
                                readonly,
                            },
                        )
                    }
                    "fn" => {
                        let (text, yields) = match rest.strip_suffix(" yields") {
                            Some(t) => (t, true),
                            None => (rest, false),
                        };
                        let (name, mut sig) = name_and_sig(text).map_err(fail)?;
                        sig.yields = yields;
                        (name, Member::Method(sig))
                    }
                    "callback" => {
                        let (name, sig) = name_and_sig(rest).map_err(fail)?;
                        (name, Member::Callback(sig))
                    }
                    "event" => {
                        let (name, sig) = name_and_sig(&format!("{rest} -> ()")).map_err(fail)?;
                        // Any count of values after the named ones, as
                        // `BindableEvent.Event` gives: a last `...`.
                        let mut params = sig.params;
                        if let Some(ty) = sig.rest {
                            params.push(Param {
                                name: "...".to_string(),
                                ty,
                                optional: true,
                            });
                        }
                        (name, Member::Event(params))
                    }
                    _ => return Err(fail(format!("unknown member `{word}`"))),
                };
                if let (Member::Method(sig), Some(Member::Method(first))) =
                    (&member, class.members.get(&name))
                {
                    let forms = class
                        .forms
                        .entry(name)
                        .or_insert_with(|| vec![first.clone()]);
                    forms.push(sig.clone());
                    continue;
                }
                class.members.insert(name, member);
            }
            In::Enum => {
                let e = api.enums.last_mut().unwrap();
                let (name, value) = rest
                    .split_once(' ')
                    .ok_or_else(|| fail("item without value".into()))?;
                let value = value.parse().map_err(|_| fail("bad value".into()))?;
                e.items.push((name.to_string(), value));
            }
            In::DataType => {
                let d = api.datatypes.last_mut().unwrap();
                match word {
                    "new" => d.constructors.push(name_and_sig(rest).map_err(fail)?),
                    "static" => d.statics.push(name_and_sig(rest).map_err(fail)?),
                    "method" => {
                        let (n, s) = name_and_sig(rest).map_err(fail)?;
                        d.methods.entry(n).or_default().push(s);
                    }
                    "const" | "field" => {
                        let (name, ty) = rest
                            .split_once(": ")
                            .ok_or_else(|| fail("no type".into()))?;
                        let ty = ty_of(ty).map_err(fail)?;
                        if word == "const" {
                            d.consts.insert(name.to_string(), ty);
                        } else {
                            // A query's parameters are set before the query, as
                            // Roblox's docs show for both; every other data
                            // type is a value whose fields are read.
                            if matches!(d.name.as_str(), "RaycastParams" | "OverlapParams") {
                                d.settable.insert(name.to_string());
                            }
                            d.fields.insert(name.to_string(), ty);
                        }
                    }
                    "op" => {
                        // `op A + B -> R`
                        let (lhs, ret) = rest
                            .split_once(" -> ")
                            .ok_or_else(|| fail("no result".into()))?;
                        let parts: Vec<&str> = lhs.split(' ').collect();
                        let [a, op, b] = parts[..] else {
                            return Err(fail("bad op".into()));
                        };
                        d.ops.push((
                            ty_of(a).map_err(fail)?,
                            op.to_string(),
                            ty_of(b).map_err(fail)?,
                            ty_of(ret).map_err(fail)?,
                        ));
                    }
                    _ => return Err(fail(format!("unknown member `{word}`"))),
                }
            }
            In::Library => {
                let l = api.libraries.last_mut().unwrap();
                match word {
                    "static" => {
                        let (text, yields) = match rest.strip_suffix(" yields") {
                            Some(t) => (t, true),
                            None => (rest, false),
                        };
                        let (name, mut sig) = name_and_sig(text).map_err(fail)?;
                        sig.yields = yields;
                        l.functions.push((name, sig));
                    }
                    "const" => {
                        let (name, ty) = rest
                            .split_once(": ")
                            .ok_or_else(|| fail("no type".into()))?;
                        l.consts.insert(name.to_string(), ty_of(ty).map_err(fail)?);
                    }
                    _ => return Err(fail(format!("unknown member `{word}`"))),
                }
            }
            In::Nothing => return Err(fail("a member outside any class".into())),
        }
    }
    for (i, sup) in supers.into_iter().enumerate() {
        if let Some(s) = sup {
            // `Object` is the root; it has no entry of its own.
            api.classes[i].superclass = api.class_index.get(&s).copied();
        }
    }
    Ok(api)
}

/// `Name(a: T, b: U = default, ...: V) -> R`.
fn name_and_sig(text: &str) -> Result<(String, Sig), String> {
    let open = text.find('(').ok_or("no `(`")?;
    // `find[V](haystack: [V], ...)`: a generic function, as Luau types
    // `table.find`; its type parameters' names stand for `ApiType::Param`.
    let (name, generics) = match text[..open].split_once('[') {
        Some((name, gs)) => (
            name.to_string(),
            gs.strip_suffix(']')
                .ok_or("no `]`")?
                .split(", ")
                .map(str::to_string)
                .collect::<Vec<_>>(),
        ),
        None => (text[..open].to_string(), Vec::new()),
    };
    let close = matching(text, open).ok_or("no `)`")?;
    let ret = text[close + 1..].strip_prefix(" -> ").ok_or("no `->`")?;
    let (each, ret) = match ret.strip_prefix("...") {
        Some(ret) => (true, ret),
        None => (false, ret),
    };
    let mut params = Vec::new();
    let mut rest = None;
    for p in split_top(&text[open + 1..close]) {
        let (pname, ty) = p
            .split_once(": ")
            .ok_or_else(|| format!("bad parameter `{p}`"))?;
        let (ty, optional) = match ty.strip_suffix(" = default") {
            Some(t) => (t, true),
            None => (ty, false),
        };
        if pname == "..." {
            rest = Some(ty_of(ty)?);
        } else {
            params.push(Param {
                name: pname.to_string(),
                ty: ty_of(ty)?,
                optional,
            });
        }
    }
    let mut sig = Sig {
        params,
        rest,
        ret: ty_of(ret)?,
        each,
        yields: false,
        generics: Vec::new(),
    };
    if !generics.is_empty() {
        for p in &mut sig.params {
            p.ty = as_params(&p.ty, &generics);
        }
        sig.rest = sig.rest.map(|t| as_params(&t, &generics));
        sig.ret = as_params(&sig.ret, &generics);
        sig.generics = generics;
    }
    Ok((name, sig))
}

/// `ty` with each name in `generics` a type parameter.
fn as_params(ty: &ApiType, generics: &[String]) -> ApiType {
    let each = |t: &ApiType| Box::new(as_params(t, generics));
    match ty {
        ApiType::Named(n) if generics.contains(n) => ApiType::Param(n.clone()),
        ApiType::Optional(t) => ApiType::Optional(each(t)),
        ApiType::List(t) => ApiType::List(each(t)),
        ApiType::Map(k, v) => ApiType::Map(each(k), each(v)),
        ApiType::Tuple(ts) => ApiType::Tuple(ts.iter().map(|t| as_params(t, generics)).collect()),
        ApiType::Fn(ps, r) => {
            ApiType::Fn(ps.iter().map(|t| as_params(t, generics)).collect(), each(r))
        }
        ApiType::Event(ts) => ApiType::Event(ts.iter().map(|t| as_params(t, generics)).collect()),
        other => other.clone(),
    }
}

/// The index of the bracket closing the one at `open`.
fn matching(text: &str, open: usize) -> Option<usize> {
    let mut depth = 0;
    for (i, c) in text.char_indices().skip_while(|&(i, _)| i < open) {
        match c {
            '(' | '[' => depth += 1,
            ')' | ']' => {
                depth -= 1;
                if depth == 0 {
                    return Some(i);
                }
            }
            _ => {}
        }
    }
    None
}

/// `K: V` split at its first colon not inside brackets.
fn split_colon(text: &str) -> Option<(&str, &str)> {
    let mut depth = 0;
    for (i, c) in text.char_indices() {
        match c {
            '(' | '[' => depth += 1,
            ')' | ']' => depth -= 1,
            ':' if depth == 0 => return Some((&text[..i], &text[i + 1..])),
            _ => {}
        }
    }
    None
}

/// Splits at the commas not inside brackets.
fn split_top(text: &str) -> Vec<&str> {
    let mut out = Vec::new();
    let (mut depth, mut start) = (0, 0);
    for (i, c) in text.char_indices() {
        match c {
            '(' | '[' => depth += 1,
            ')' | ']' => depth -= 1,
            ',' if depth == 0 => {
                out.push(text[start..i].trim());
                start = i + 1;
            }
            _ => {}
        }
    }
    if !text[start..].trim().is_empty() {
        out.push(text[start..].trim());
    }
    out
}

pub(crate) fn ty_of(text: &str) -> Result<ApiType, String> {
    let text = text.trim();
    // `fn(A, B) -> R`: a function Roblox calls, as `UpdateAsync` takes. What
    // follows `->` is the type it gives back, `?` and all; an optional
    // function is written `(fn(A) -> R)?`.
    if let Some(open) = text.strip_prefix("fn").filter(|t| t.starts_with('(')) {
        let close = matching(open, 0).ok_or("no `)`")?;
        let ret = open[close + 1..].strip_prefix(" -> ").ok_or("no `->`")?;
        return Ok(ApiType::Fn(
            split_top(&open[1..close])
                .into_iter()
                .map(ty_of)
                .collect::<Result<_, _>>()?,
            Box::new(ty_of(ret)?),
        ));
    }
    if let Some(inner) = text.strip_suffix('?') {
        return Ok(ApiType::Optional(Box::new(ty_of(inner)?)));
    }
    if let Some(inner) = text.strip_prefix('[').and_then(|t| t.strip_suffix(']')) {
        // `[K: V]`, a map, where the colon is not inside a bracket.
        if let Some((k, v)) = split_colon(inner) {
            return Ok(ApiType::Map(Box::new(ty_of(k)?), Box::new(ty_of(v)?)));
        }
        return Ok(ApiType::List(Box::new(ty_of(inner)?)));
    }
    if text == "()" {
        return Ok(ApiType::Unit);
    }
    if let Some(inner) = text
        .strip_prefix("event(")
        .and_then(|t| t.strip_suffix(')'))
    {
        return Ok(ApiType::Event(
            split_top(inner)
                .into_iter()
                .filter(|t| !t.is_empty())
                .map(ty_of)
                .collect::<Result<_, _>>()?,
        ));
    }
    if let Some(inner) = text.strip_prefix('(').and_then(|t| t.strip_suffix(')')) {
        let parts = split_top(inner);
        // `(fn(A) -> R)?`: brackets around one type only group it.
        if let [one] = parts[..] {
            return ty_of(one);
        }
        return Ok(ApiType::Tuple(
            parts.into_iter().map(ty_of).collect::<Result<_, _>>()?,
        ));
    }
    Ok(match text {
        "int" => ApiType::Int,
        "number" => ApiType::Number,
        "string" => ApiType::String,
        "bool" => ApiType::Bool,
        "any" => ApiType::Any,
        "buffer" => ApiType::Buffer,
        "Self" => ApiType::Same,
        _ => match text.strip_prefix("Enum.") {
            Some(e) => ApiType::Enum(e.to_string()),
            None if !text.is_empty() && text.chars().all(|c| c.is_alphanumeric() || c == '_') => {
                ApiType::Named(text.to_string())
            }
            None => return Err(format!("bad type `{text}`")),
        },
    })
}

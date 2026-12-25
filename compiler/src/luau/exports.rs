//! What Luau code sees of a Rivet game (P22): beside `main`, a module for
//! each of the game's files with `pub` functions, typed, which gives them.
//!
//! `main` gives a table of each file's functions by the file's path, `{
//! ["shop"] = { price = price } }`, where it would give nil. The module
//! `shop` beside it takes its file's table from that, with the type of each
//! function, and the types of the file's `pub` structs and enums as `export
//! type`s, so Luau's type checker (Studio's, luau-analyze, luau-lsp) checks
//! a call from Luau as Rivet checks one from Rivet:
//!
//! ```luau
//! --!strict
//! export type Bag = {
//!     coins: number,
//!     items: { Item },
//! }
//!
//! local shop: {
//!     buy: (bag: Bag, item: Item) -> string,
//! } = (require("./main") :: any)["shop"]
//!
//! return shop
//! ```
//!
//! Luau has no declaration file for a module, only for globals (a definition
//! file's `declare`), so the types travel in a module of their own, which
//! costs one table read when it is required and nothing after.

use crate::fast::{HashMap, HashSet};

use crate::typed::{EnumId, Export, FnId, Program, Side, StructId};
use crate::types::{Ty, TypeId};

/// Whether a function is written into this side's module.
pub fn on_side(p: &Program, f: FnId, side: Side) -> bool {
    match side {
        Side::Client => p.client_fns.get(f as usize).copied().unwrap_or(false),
        _ => p.fns[f as usize].side != Side::Client,
    }
}

/// One file as one side's Luau sees it.
pub struct Exported<'p> {
    pub export: &'p Export,
    pub fns: Vec<(&'p str, FnId)>,
    /// Its structs and enums with a case or method here.
    pub owners: Vec<Owner<'p>>,
}

/// A struct or enum in its file's table: `shop.Color.Red`,
/// `shop.Bag.spend(bag, 5)`.
pub struct Owner<'p> {
    pub name: &'p str,
    /// The cases of an enum whose cases hold no values, each its place from
    /// 0, as Rivet's Luau writes them.
    pub cases: Vec<&'p str>,
    pub methods: Vec<(&'p str, FnId)>,
}

/// The game's files as this side's Luau sees them: each with a `pub`
/// function, struct or enum. Types and cases are on both sides, functions
/// on theirs.
pub fn exported(p: &Program, side: Side) -> Vec<Exported<'_>> {
    p.exports
        .iter()
        .map(|e| {
            let methods = |name: &str| {
                e.methods
                    .iter()
                    .find(|(owner, _)| owner == name)
                    .map(|(_, ms)| here(p, ms, side))
                    .unwrap_or_default()
            };
            let mut owners = Vec::new();
            for &s in &e.structs {
                let name = p.types.struct_names[s as usize].as_str();
                owners.push(Owner {
                    name,
                    cases: Vec::new(),
                    methods: methods(name),
                });
            }
            for &en in &e.enums {
                let def = &p.enums[en as usize];
                let name = p.types.enum_names[en as usize].as_str();
                let cases = if def.has_data() {
                    Vec::new()
                } else {
                    def.cases.iter().map(|c| c.name.as_str()).collect()
                };
                owners.push(Owner {
                    name,
                    cases,
                    methods: methods(name),
                });
            }
            owners.retain(|o| !o.cases.is_empty() || !o.methods.is_empty());
            Exported {
                export: e,
                fns: here(p, &e.fns, side),
                owners,
            }
        })
        .collect()
}

/// Those of `list` on this side.
fn here<'p>(p: &Program, list: &'p [(String, FnId)], side: Side) -> Vec<(&'p str, FnId)> {
    list.iter()
        .filter(|(_, f)| on_side(p, *f, side))
        .map(|(n, f)| (n.as_str(), *f))
        .collect()
}

/// The typed module of each file with a function on this side, by its path
/// in the side's `Rivet` folder (`shop`, `shared/money`), beside the side's
/// module, `module` (`main` or `client`).
///
/// In a game that has no Luau of its own, as far as Rivet can see, each is
/// closed: it stops whoever requires it, and says what to write.
pub fn modules(p: &Program, side: Side, module: &str) -> Vec<(String, String)> {
    let closed = p.closed.iter().map(|path| (path.clone(), closed(path)));
    exported(p, side)
        .into_iter()
        .map(|x| (x.export.path.clone(), typed_module(p, &x, module)))
        .chain(closed)
        .collect()
}

/// The module of a file that is closed to Luau. A script that only Studio
/// holds may still require it, and is told the line that opens it.
fn closed(path: &str) -> String {
    format!(
        r#"--!strict
local closed: any = error([[
{path}.rivet is closed to Luau, because Rivet found no script in this game's place/ folder.
A script in Studio requires it, so add these two lines to rivet.toml and build again:

[place]
luau = true
]], 0)

return closed
"#
    )
}

/// What one file's typed module calls each type it names: the file's own by
/// their names, and another file's of the same name by the Luau's.
struct Names {
    structs: HashMap<StructId, String>,
    enums: HashMap<EnumId, String>,
}

fn names(p: &Program, e: &Export, structs: &[StructId], enums: &[EnumId]) -> Names {
    let mut out = Names {
        structs: HashMap::default(),
        enums: HashMap::default(),
    };
    let mut taken: HashSet<String> = HashSet::default();
    for &s in &e.structs {
        let name = p.types.struct_names[s as usize].clone();
        taken.insert(name.clone());
        out.structs.insert(s, name);
    }
    for &en in &e.enums {
        let name = p.types.enum_names[en as usize].clone();
        taken.insert(name.clone());
        out.enums.insert(en, name);
    }
    // Another file's `Way` beside its own is `Way_moves`.
    let mut free = |name: &str, home: Option<&Export>| {
        let file = home.map_or("2".to_string(), |h| h.path.replace(['/', '-'], "_"));
        std::iter::once(name.to_string())
            .chain(std::iter::once(format!("{name}_{file}")))
            .chain((2..).map(|n| format!("{name}_{file}_{n}")))
            .find(|n| taken.insert(n.clone()))
            .unwrap()
    };
    for &s in structs {
        out.structs.entry(s).or_insert_with(|| {
            let home = p.exports.iter().find(|x| x.structs.contains(&s));
            free(&p.structs[s as usize].name, home)
        });
    }
    for &en in enums {
        out.enums.entry(en).or_insert_with(|| {
            let home = p.exports.iter().find(|x| x.enums.contains(&en));
            free(&p.enums[en as usize].name, home)
        });
    }
    out
}

fn typed_module(p: &Program, x: &Exported, module: &str) -> String {
    let e = x.export;
    let mut out = String::new();
    out.push_str("--!strict\n");
    out.push_str(&format!(
        "-- Written by Rivet from {}.rivet: what Luau code can use of it, typed. Edit the Rivet file, not this one.\n",
        e.path
    ));
    // Every struct and enum the functions name, at any depth; the file's
    // own `pub` ones are exported, the rest are named here only.
    let mut structs: Vec<StructId> = Vec::new();
    let mut enums: Vec<EnumId> = Vec::new();
    let all = x
        .fns
        .iter()
        .chain(x.owners.iter().flat_map(|o| o.methods.iter()));
    for &(_, f) in all {
        let def = &p.fns[f as usize];
        for &l in &def.params {
            named(p, p.locals[l as usize].ty, &mut structs, &mut enums);
        }
        named(p, def.ret, &mut structs, &mut enums);
    }
    for &s in &e.structs {
        if !structs.contains(&s) {
            structs.push(s);
        }
    }
    for &en in &e.enums {
        if !enums.contains(&en) {
            enums.push(en);
        }
    }
    let mut i = 0;
    while i < structs.len() {
        for (_, ty, _) in &p.structs[structs[i] as usize].fields {
            named(p, *ty, &mut structs, &mut enums);
        }
        i += 1;
    }
    let names = names(p, e, &structs, &enums);
    for &s in &structs {
        let name = &names.structs[&s];
        let def = &p.structs[s as usize];
        let export = if e.structs.contains(&s) {
            "export "
        } else {
            ""
        };
        out.push('\n');
        if def.fields.is_empty() {
            out.push_str(&format!("{export}type {name} = {{}}\n"));
            continue;
        }
        out.push_str(&format!("{export}type {name} = {{\n"));
        for (field, ty, _) in &def.fields {
            let ty = luau_type(p, &names, *ty);
            out.push_str(&format!("\t{}: {ty},\n", key(field)));
        }
        out.push_str("}\n");
    }
    for &en in &enums {
        let def = &p.enums[en as usize];
        let export = if e.enums.contains(&en) { "export " } else { "" };
        // A case with no values is its place among the cases, from 0, when
        // no case has values; otherwise each case is a table, its name first
        // and its values after.
        let ty = if def.has_data() { "{ any }" } else { "number" };
        out.push_str(&format!("\n{export}type {} = {ty}\n", names.enums[&en]));
    }
    let name = e.path.rsplit('/').next().unwrap_or(&e.path);
    let up = "../".repeat(e.path.matches('/').count());
    let from = if up.is_empty() {
        format!("./{module}")
    } else {
        format!("{up}{module}")
    };
    out.push_str(&format!("\nlocal {}: {{\n", local_name(name)));
    for &(n, f) in &x.fns {
        out.push_str(&format!("\t{}: {},\n", key(n), signature(p, &names, f)));
    }
    for o in &x.owners {
        out.push_str(&format!("\t{}: {{\n", key(o.name)));
        for c in &o.cases {
            out.push_str(&format!("\t\t{}: {},\n", key(c), o.name));
        }
        for &(n, f) in &o.methods {
            out.push_str(&format!("\t\t{}: {},\n", key(n), signature(p, &names, f)));
        }
        out.push_str("\t},\n");
    }
    let mut path = String::new();
    super::string(&mut path, &e.path);
    out.push_str(&format!(
        "}} = (require(\"{from}\") :: any)[{path}]\n\nreturn {}\n",
        local_name(name)
    ));
    out
}

/// A function's type, its parameters named: `(bag: Bag, n: number) -> boolean`.
fn signature(p: &Program, names: &Names, f: FnId) -> String {
    let def = &p.fns[f as usize];
    let params: Vec<String> = def
        .params
        .iter()
        .map(|&l| {
            let local = &p.locals[l as usize];
            format!(
                "{}: {}",
                local_name(&local.name),
                luau_type(p, names, local.ty)
            )
        })
        .collect();
    format!("({}) -> {}", params.join(", "), result(p, names, def.ret))
}

/// A function's result as Luau writes it after `->`: `()` for none, a
/// tuple's values in brackets.
fn result(p: &Program, names: &Names, ty: TypeId) -> String {
    match p.types.get(ty) {
        Ty::Unit | Ty::Never => "()".into(),
        Ty::Tuple(ts) => {
            let ts: Vec<String> = ts.iter().map(|&t| luau_type(p, names, t)).collect();
            format!("({})", ts.join(", "))
        }
        _ => luau_type(p, names, ty),
    }
}

/// The Luau type of a Rivet type, as the value is in Rivet's Luau; `any`
/// where Luau has no name for it.
fn luau_type(p: &Program, names: &Names, ty: TypeId) -> String {
    let api = crate::roblox::api();
    match p.types.get(ty) {
        Ty::Int | Ty::Number | Ty::Moment | Ty::Entity(_) => "number".into(),
        Ty::Bool => "boolean".into(),
        Ty::String | Ty::Rich => "string".into(),
        Ty::Buffer => "buffer".into(),
        Ty::Unit | Ty::Nil => "nil".into(),
        Ty::Optional(t) => {
            let inner = luau_type(p, names, *t);
            if inner == "any" || inner == "nil" || inner.ends_with('?') {
                inner
            } else if inner.starts_with('(') {
                format!("({inner})?")
            } else {
                format!("{inner}?")
            }
        }
        Ty::List(t) => format!("{{ {} }}", luau_type(p, names, *t)),
        Ty::Map(k, v) => format!(
            "{{ [{}]: {} }}",
            luau_type(p, names, *k),
            luau_type(p, names, *v)
        ),
        Ty::Set(t) => format!("{{ [{}]: true }}", luau_type(p, names, *t)),
        Ty::Fn(params, ret) => {
            let ps: Vec<String> = params.iter().map(|&t| luau_type(p, names, t)).collect();
            format!("({}) -> {}", ps.join(", "), result(p, names, *ret))
        }
        Ty::Struct(s, args) if args.is_empty() && plain(p, *s) => names.structs[s].clone(),
        Ty::OwnEnum(e, args) if args.is_empty() => names.enums[e].clone(),
        Ty::Class(k) => api.classes[*k as usize].name.clone(),
        Ty::Tag(_) | Ty::Kids(_) => "Instance".into(),
        Ty::Data(d, _) => {
            let data = &api.datatypes[*d as usize];
            if data.package {
                "any".into()
            } else {
                data.name.clone()
            }
        }
        Ty::Enum(e) => format!("Enum.{}", api.enums[*e as usize].name),
        Ty::Signal(..) => "RBXScriptSignal".into(),
        _ => "any".into(),
    }
}

/// A struct whose values are tables of its fields by name: no saved,
/// player, tag, entity or generic one.
fn plain(p: &Program, s: StructId) -> bool {
    let def = &p.structs[s as usize];
    !def.saved
        && !def.per_player
        && def.tag.is_none()
        && def.children.is_none()
        && def.entity.is_none()
        && def.params.is_empty()
}

/// The plain structs and enums a type names, in the order met.
fn named(p: &Program, ty: TypeId, structs: &mut Vec<StructId>, enums: &mut Vec<EnumId>) {
    let mut seen = HashSet::default();
    walk(p, ty, structs, enums, &mut seen);
}

fn walk(
    p: &Program,
    ty: TypeId,
    structs: &mut Vec<StructId>,
    enums: &mut Vec<EnumId>,
    seen: &mut HashSet<TypeId>,
) {
    if !seen.insert(ty) {
        return;
    }
    match p.types.get(ty) {
        Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => walk(p, *t, structs, enums, seen),
        Ty::Map(k, v) => {
            walk(p, *k, structs, enums, seen);
            walk(p, *v, structs, enums, seen);
        }
        Ty::Tuple(ts) => {
            for &t in ts {
                walk(p, t, structs, enums, seen);
            }
        }
        Ty::Fn(ps, r) => {
            for &t in ps {
                walk(p, t, structs, enums, seen);
            }
            walk(p, *r, structs, enums, seen);
        }
        Ty::Struct(s, args) if args.is_empty() && plain(p, *s) && !structs.contains(s) => {
            structs.push(*s);
        }
        Ty::OwnEnum(e, args) if args.is_empty() && !enums.contains(e) => {
            enums.push(*e);
        }
        _ => {}
    }
}

/// A field's name as a key of a table type: `name`, or `["name"]`.
fn key(name: &str) -> String {
    if !super::is_luau_name(name) {
        format!("[\"{name}\"]")
    } else {
        name.to_string()
    }
}

/// A name as a Luau local: itself, or with `_` after a keyword.
fn local_name(name: &str) -> String {
    if super::is_keyword(name) {
        format!("{name}_")
    } else {
        name.to_string()
    }
}

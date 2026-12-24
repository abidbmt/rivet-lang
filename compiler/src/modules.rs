//! Luau modules of the place a game uses: `use "@game/ServerScriptService/Shop"
//! as shop { fn init() }`. Each is a library of the game's API, as a Luau
//! package is (`roblox::with`), with the functions and values its block
//! declares, typed as written there; the game's Luau requires it by its path.
//! The checker turns away a block it can't type (`check.rs` `luau_module`).
//! With no block, `use "@game/..." as x` reads the module's own Luau types
//! from the game's `place/` folder (`packages::luau::read_place`).

use std::sync::Arc;

use crate::packages::luau::Read;
use crate::roblox::{self, ApiType, Library, Packages, Param, Sig};
use crate::source::SourceFile;
use crate::syntax::print::print_type;
use crate::syntax::tree::{DeclKind, FnDecl, LuauItem, StmtKind, Tree};

/// The packages a file's API has: its Luau packages, and each Luau module of
/// the place its files use.
pub fn api_of(file: &SourceFile) -> Option<Arc<Packages>> {
    let base = file.packages.clone();
    if !file.text.contains("use \"") {
        return base;
    }
    let Ok(tree) = crate::syntax::parse_mended(&file.text) else {
        return base;
    };
    let mut reads: Vec<Read> = Vec::new();
    let mut key = String::new();
    // `use "@game/..." as x` with no block: read with the module's own types.
    let mut typed: Vec<(String, Vec<String>)> = Vec::new();
    for &s in &tree.top {
        let StmtKind::Decl {
            decl: DeclKind::UseLuau { path, name, items },
            ..
        } = &tree.stmt(s).kind
        else {
            continue;
        };
        if roblox::base().library_index.contains_key(&name.text) {
            continue;
        }
        if items.is_empty() {
            if let Some(rest) = path.strip_prefix("@game/")
                && !typed.iter().any(|(n, _)| *n == name.text)
            {
                let steps = rest
                    .split('/')
                    .filter(|s| !s.is_empty())
                    .map(String::from)
                    .collect();
                typed.push((name.text.clone(), steps));
            }
            continue;
        }
        let at = match reads.iter().position(|r| r.library.name == name.text) {
            Some(i) if reads[i].library.place.as_deref() == Some(path) => i,
            Some(_) => continue,
            None => {
                reads.push(Read {
                    library: Library {
                        name: name.text.clone(),
                        package: true,
                        place: Some(path.clone()),
                        ..Library::default()
                    },
                    types: Vec::new(),
                    left_out: Vec::new(),
                });
                reads.len() - 1
            }
        };
        let lib = &mut reads[at].library;
        for item in items {
            match item {
                LuauItem::Fn(f) => {
                    if lib.functions.iter().any(|(n, _)| *n == f.name.text) {
                        continue;
                    }
                    if let Some(sig) = sig_of(&tree, f) {
                        lib.functions.push((f.name.text.clone(), sig));
                    }
                }
                LuauItem::Let(n, t) => {
                    if let Ok(ty) = roblox::ty_of(&print_type(&tree, *t)) {
                        lib.consts.entry(n.text.clone()).or_insert(ty);
                    }
                }
            }
        }
    }
    for r in &reads {
        key.push_str(&format!("place:{:?}\n", r.library));
    }
    if !typed.is_empty() {
        read_typed(file, &typed, &mut reads, &mut key);
    }
    if reads.is_empty() {
        return base;
    }
    let mut packages = base.as_deref().cloned().unwrap_or_default();
    packages.key.push_str(&key);
    packages.luau.extend(reads);
    Some(Arc::new(packages))
}

/// The Luau modules of the game's place that its files use by name alone,
/// read with their own types (`packages::luau::read_place`). One that isn't
/// there is a library that says why, for the checker to report.
fn read_typed(
    file: &SourceFile,
    typed: &[(String, Vec<String>)],
    reads: &mut Vec<Read>,
    key: &mut String,
) {
    use std::hash::{Hash, Hasher};
    let root = file
        .dir
        .as_deref()
        .and_then(crate::packages::tree::place_scripts);
    let results = match &root {
        Some(root) => crate::packages::luau::read_place(root, typed),
        None => typed
            .iter()
            .map(|(_, steps)| {
                Err(format!(
                    "`@game/{}` is not in the game's place/ folder, which this game has none of",
                    steps.join("/")
                ))
            })
            .collect(),
    };
    // The same scripts read the same: the key is what was read from.
    let mut h = std::collections::hash_map::DefaultHasher::new();
    fn sources(item: &crate::packages::tree::Item, h: &mut impl Hasher) {
        item.name.hash(h);
        item.source.hash(h);
        for c in &item.children {
            sources(c, h);
        }
    }
    if let Some(root) = &root {
        sources(root, &mut h);
    }
    for ((name, steps), r) in typed.iter().zip(results) {
        let path = format!("@game/{}", steps.join("/"));
        key.push_str(&format!("typed:{name}={path}\n"));
        match r {
            Ok(read) => reads.push(read),
            Err(why) => {
                let mut library = Library {
                    name: name.clone(),
                    package: true,
                    place: Some(path),
                    ..Library::default()
                };
                library.left_out.insert(String::new(), why);
                reads.push(Read {
                    library,
                    types: Vec::new(),
                    left_out: Vec::new(),
                });
            }
        }
    }
    key.push_str(&format!("scripts:{:x}\n", h.finish()));
}

/// A declared function's signature, as the API keeps one: `None` when a
/// type can't be one of the API's, which the checker reports.
pub fn sig_of(tree: &Tree, f: &FnDecl) -> Option<Sig> {
    let mut params = Vec::new();
    for p in &f.params {
        let ty = roblox::ty_of(&print_type(tree, p.ty?)).ok()?;
        params.push(Param {
            name: p.name.text.clone(),
            ty,
            optional: false,
        });
    }
    let ret = match f.ret {
        Some(t) => roblox::ty_of(&print_type(tree, t)).ok()?,
        None => ApiType::Unit,
    };
    Some(Sig {
        params,
        rest: None,
        ret,
        each: false,
        yields: false,
        generics: Vec::new(),
    })
}

//! Luau modules of the place a game uses: `use "@game/ServerScriptService/Shop"
//! as shop { fn init() }`. Each is a library of the game's API, as a Luau
//! package is (`roblox::with`), with the functions and values its block
//! declares, typed as written there; the game's Luau requires it by its path.
//! The checker turns away a block it can't type (`check.rs` `luau_module`).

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
    let Ok(tree) = crate::syntax::parse(&file.text) else {
        return base;
    };
    let mut reads: Vec<Read> = Vec::new();
    let mut key = String::new();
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
    if reads.is_empty() {
        return base;
    }
    let mut packages = base.as_deref().cloned().unwrap_or_default();
    for r in &reads {
        key.push_str(&format!("place:{:?}\n", r.library));
    }
    packages.key.push_str(&key);
    packages.luau.extend(reads);
    Some(Arc::new(packages))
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
        yields: false,
        generics: Vec::new(),
    })
}

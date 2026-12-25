//! What a player's side of a game asks of Roblox, by name: each method, event,
//! function and value with where it stands, so the stand-in can say which it
//! lacks before any test runs (`sides_api.lacks` in players.luau). What the
//! server asks and the stand-in lacks sets its test aside, with the line.

use std::collections::BTreeMap;

use crate::roblox::{Member, api};
use crate::source::Span;
use crate::typed::{Program, TExprId, TExprKind, TStmt};
use crate::types::Ty;

/// One thing asked of Roblox.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord)]
pub enum Ask {
    /// `CFrame.lookAlong`, `Vector3.zero`.
    Static(String),
    /// A method or field of a data type's value: `CFrame`, `Orthonormalize`.
    Of(String, String),
    /// A method of a class: `ContentProvider`, `PreloadAsync`.
    Method(String, String),
    /// An event of a class: `GuiButton`, `SelectionGained`.
    Event(String, String),
}

impl Ask {
    /// Its kind, what it is asked of, and its name, as `S.lacks` reads it.
    pub fn parts(&self) -> (&'static str, &str, &str) {
        match self {
            Ask::Static(path) => {
                let (of, name) = path.split_once('.').unwrap_or((path, ""));
                ("static", of, name)
            }
            Ask::Of(of, name) => ("of", of, name),
            Ask::Method(of, name) => ("method", of, name),
            Ask::Event(of, name) => ("event", of, name),
        }
    }
}

impl std::fmt::Display for Ask {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        let (_, of, name) = self.parts();
        write!(f, "`{of}.{name}`")
    }
}

/// Everything a player's side asks of Roblox, with where it is asked first,
/// where `written` says the game's own code is: Rivet's framework knows what
/// it runs on.
pub fn uses(p: &Program, written: &dyn Fn(Span) -> bool) -> BTreeMap<Ask, Span> {
    let mut out = BTreeMap::new();
    for s in &p.body.stmts {
        let runs = match s {
            TStmt::Fn { f, .. } => p.client_fns.get(*f as usize).copied().unwrap_or(false),
            TStmt::Client { .. } => true,
            _ => false,
        };
        if runs {
            p.each_expr_in_stmt(s, &mut |e| {
                let span = p.expr(e).span;
                if let Some(ask) = ask_of(p, e).filter(|_| written(span)) {
                    out.entry(ask).or_insert(span);
                }
            });
        }
    }
    out
}

fn ask_of(p: &Program, e: TExprId) -> Option<Ask> {
    let api = api();
    match &p.expr(e).kind {
        TExprKind::Static(path, _) | TExprKind::Global(path) if path.contains('.') => {
            let first = path.split('.').next().unwrap();
            let luaus = api
                .library_index
                .get(first)
                .is_some_and(|&l| api.libraries[l].package);
            (!luaus).then(|| Ask::Static(path.clone()))
        }
        TExprKind::Method(o, name, _) => ask_member(p, *o, name),
        TExprKind::Field(o, name) => ask_member(p, *o, name),
        _ => None,
    }
}

/// What a read of `name` of `o`, or a call of it, asks of the stand-in.
fn ask_member(p: &Program, o: TExprId, name: &str) -> Option<Ask> {
    let api = api();
    let ty = p.types.strip_optional(p.expr(o).ty);
    if let Ty::Data(d, _) = p.types.get(ty) {
        // Past Roblox's are what the game's packages and Rivet name.
        let data = api.datatypes.get(*d as usize)?;
        return (!data.package).then(|| Ask::Of(data.name.clone(), name.to_string()));
    }
    let class = p.types.class_of(ty)? as usize;
    let (of, called) = (api.classes[class].name.clone(), name.to_string());
    match api.member(class, name)?.1 {
        Member::Method(_) => Some(Ask::Method(of, called)),
        Member::Event(_) => Some(Ask::Event(of, called)),
        _ => None,
    }
}

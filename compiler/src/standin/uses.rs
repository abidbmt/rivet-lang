//! What a program asks of Roblox, by name: each method, event, function and
//! value with where it stands, so the stand-in can say which it lacks before
//! any test runs (`S.lacks` in players.luau).

use std::collections::BTreeMap;

use crate::roblox::{Member, api};
use crate::source::Span;
use crate::tests::Reach;
use crate::typed::{Program, Side, TExprId, TExprKind, TStmt};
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

/// Where a thing is asked first, on the server and on a player's side.
#[derive(Debug, Clone, Copy, Default)]
pub struct Asked {
    pub server: Option<Span>,
    pub side: Option<Span>,
}

/// Everything the game and its tests on Roblox ask of it, where `written`
/// says the game's own code is: Rivet's framework knows what it runs on.
pub fn uses(p: &Program, reach: &Reach, written: &dyn Fn(Span) -> bool) -> BTreeMap<Ask, Asked> {
    let mut out: BTreeMap<Ask, Asked> = BTreeMap::new();
    let mut add = |e: TExprId, server: bool, side: bool| {
        let span = p.expr(e).span;
        let Some(ask) = ask_of(p, e).filter(|_| written(span)) else {
            return;
        };
        let at = out.entry(ask).or_default();
        if server {
            at.server.get_or_insert(span);
        }
        if side {
            at.side.get_or_insert(span);
        }
    };
    let on = |list: &[bool], f: u32| list.get(f as usize).copied().unwrap_or(false);
    for s in &p.body.stmts {
        let (server, side) = match s {
            TStmt::Fn { f, .. } if p.fns[*f as usize].test.is_some() => {
                (reach.roblox.iter().any(|(g, _)| g == f), false)
            }
            // What both may run is asked on a player's side, which has all the
            // server has and an input's events besides.
            TStmt::Fn { f, .. } if on(&p.client_fns, *f) => (false, true),
            TStmt::Fn { f, .. } => (
                p.fns[*f as usize].side != Side::Client && !on(&p.server_skips, *f),
                false,
            ),
            TStmt::Client { .. } => (false, true),
            _ => (true, false),
        };
        if server || side {
            p.each_expr_in_stmt(s, &mut |e| add(e, server, side));
        }
    }
    // What a test's own players, remotes and stores answer themselves.
    for (ask, at) in &mut out {
        let (_, of, name) = ask.parts();
        if matches!(
            of,
            "Player" | "Players" | "RemoteEvent" | "UnreliableRemoteEvent"
        ) && crate::runtime::PLAY.contains(name)
            || of == "DataStore"
            // `FilterStringAsync` gives none to a test's player on Roblox either.
            || of == "TextFilterResult"
        {
            at.server = None;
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
        TExprKind::Method(o, name, _) | TExprKind::Field(o, name) => {
            let ty = p.types.strip_optional(p.expr(*o).ty);
            if let Ty::Data(d, _) = p.types.get(ty) {
                // Past Roblox's are what the game's packages and Rivet name.
                let data = api.datatypes.get(*d as usize)?;
                return (!data.package).then(|| Ask::Of(data.name.clone(), name.clone()));
            }
            let class = p.types.class_of(ty)? as usize;
            match api.member(class, name)?.1 {
                Member::Method(_) => {
                    Some(Ask::Method(api.classes[class].name.clone(), name.clone()))
                }
                Member::Event(_) => Some(Ask::Event(api.classes[class].name.clone(), name.clone())),
                _ => None,
            }
        }
        _ => None,
    }
}

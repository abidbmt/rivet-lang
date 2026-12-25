//! What a game sends, for hovering: of a remote and of state the server
//! tells its players, to whom it goes, how many bytes, and when; and where a
//! thing's state changes.
//!
//! The bytes are what `luau/wire.rs` packs them in, asked of its own shapes.

use std::collections::{HashMap, HashSet};

use super::analysis::Analysis;
use super::sides;
use crate::luau::wire::{INT_USUAL, Shape, Shapes, Size};
use crate::names::{Recv, Sym};
use crate::ranges::int_fields;
use crate::source::Span;
use crate::syntax::tree::{Cond, ExprId, ExprKind, StmtKind};
use crate::typed::{FnId, LocalId, Program, Remote, Side, StructId, TExprKind, TStmt};
use crate::types::Ty;

/// How many places a hover lists before it only counts the rest.
const SHOWN: usize = 5;

/// The bytes a value takes, in words: `12`, `1 to 8`, `1 or more`.
fn text(size: Size) -> String {
    match size.most {
        Some(m) if m == size.least => format!("{m}"),
        Some(m) => format!("{} to {m}", size.least),
        None => format!("{} or more", size.least),
    }
}

/// What a value takes, in words: `12`, `1, and 14 for each item`.
fn words(shapes: &Shapes, shape: &Shape) -> String {
    let of = |s: &Shape| shapes.size(s, INT_USUAL, &mut Vec::new());
    match shape {
        Shape::Str(_) => "1, and its length".to_string(),
        Shape::List(t, _) => format!("1, and {} for each item", text(of(t))),
        Shape::Map(k, v, _) => format!("1, and {} for each item", text(of(k).and(of(v)))),
        Shape::Beside(ty)
            if matches!(
                shapes.p.types.get(*ty),
                Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_)
            ) =>
        {
            "an Instance".to_string()
        }
        _ => text(of(shape)),
    }
}

/// The values a remote carries, past a server remote's player.
fn carried(p: &Program, f: FnId) -> &[LocalId] {
    let func = &p.fns[f as usize];
    match func.remote {
        Remote::Server => func.params.get(1..).unwrap_or(&[]),
        _ => &func.params,
    }
}

/// "**20 bytes** a call: `aim` 12, `at` 8".
fn weight(p: &Program, f: FnId) -> String {
    let bounds = int_fields(p);
    let shapes = Shapes { p, bounds: &bounds };
    let values: Vec<(&str, Shape)> = carried(p, f)
        .iter()
        .map(|&l| &p.locals[l as usize])
        .map(|l| (l.name.as_str(), shapes.shape(l.ty, None)))
        .collect();
    let total = values.iter().fold(Size::just(0), |sum, (_, s)| {
        sum.and(shapes.size(s, INT_USUAL, &mut Vec::new()))
    });
    let word = if total == Size::just(1) {
        "byte"
    } else {
        "bytes"
    };
    match (&values[..], total.most) {
        ([], _) => "no values".to_string(),
        ([(_, s)], None) => format!("bytes: **{}**", words(&shapes, s)),
        ([_], Some(_)) => format!("**{} {word}**", text(total)),
        _ => {
            let parts: Vec<String> = values
                .iter()
                .map(|(name, s)| format!("`{name}` {}", words(&shapes, s)))
                .collect();
            format!("**{} {word}**: {}", text(total), parts.join("; "))
        }
    }
}

/// Where in the game's files a byte is, as a hover names it.
pub type Link<'a> = &'a dyn Fn(Span) -> String;

/// What there is to know of a name beyond what it is: where a function runs,
/// what a remote or a told name sends, and where state changes.
pub fn about(a: &Analysis, sym: Sym, link: Link) -> Option<String> {
    let p = &a.program;
    let mut out: Vec<String> = Vec::new();
    match sym {
        Sym::Fn(f) => {
            let func = p.fns.get(f as usize)?;
            match func.remote {
                Remote::No => {
                    if func.event {
                        return Some(places(a, "Fired", &calls(a, sym), true, link));
                    }
                    if func.ruling.is_some() {
                        out.push(
                            "Runs on the server that has the save, wherever that is.".to_string(),
                        );
                        out.push(places(a, "Called", &calls(a, sym), true, link));
                        return Some(out.join("\n\n"));
                    }
                    // A mark says so too, but only where it is declared.
                    if func.side == Side::Both && func.test.is_none() {
                        out.push(match sides::side_of(&sides::reach(p), f)? {
                            Side::Both => "Runs on both the server and each client.".to_string(),
                            side => format!("Runs on {}.", side.name()),
                        });
                    }
                }
                Remote::Server => {
                    out.push(format!("A client sends the server {}.", weight(p, f)));
                    if let Some(n) = func.limit {
                        out.push(format!("Each player may send it {n} times a second."));
                    }
                    out.push(places(a, "Sent", &calls(a, sym), true, link));
                }
                Remote::Client => {
                    out.push(format!("The server sends a client {}.", weight(p, f)));
                    if func.latest {
                        out.push(
                            "Unreliable: a call may be lost, and only the newest counts."
                                .to_string(),
                        );
                    }
                    out.push(places(a, "Sent", &calls(a, sym), true, link));
                }
            }
        }
        Sym::Local(l) => {
            let local = p.locals.get(l as usize)?;
            if let Some(&(_, f)) = p.synced.iter().find(|s| s.0 == l) {
                out.push(format!(
                    "The server sends every client {}, whole, each time it changed, and once to a player who joins.",
                    weight(p, f)
                ));
            }
            let top = p
                .body
                .stmts
                .iter()
                .any(|s| matches!(s, TStmt::Let { local, .. } if *local == l));
            if top && local.mutable {
                out.push(places(a, "Changed", &changes(a, sym), false, link));
            }
        }
        Sym::Struct(s) => {
            let def = p.structs.get(s as usize)?;
            if def.per_player || def.saved {
                let sent = told(p, s);
                let names: Vec<&str> = sent.iter().map(|f| f.as_str()).collect();
                out.push(if sent.is_empty() {
                    "It stays on the server: no client code reads its `.mine`.".to_string()
                } else if sent.len() == def.fields.len() {
                    "The server sends each player's client its own, when it changed.".to_string()
                } else {
                    format!(
                        "The server sends each player's client what its code reads of its own, when it changed: `{}`.",
                        names.join("`, `")
                    )
                });
            }
        }
        Sym::Field(s, i) => {
            let def = p.structs.get(s as usize)?;
            let name = &def.fields.get(i as usize)?.0;
            if def.per_player || def.saved {
                out.push(if told(p, s).contains(name) {
                    "The server sends it to its own player's client when it changed.".to_string()
                } else {
                    "It stays on the server: no client code reads it.".to_string()
                });
            }
            let at = changes(a, sym);
            if !at.is_empty() {
                out.push(places(a, "Changed", &at, false, link));
            }
        }
        _ => {}
    }
    out.retain(|s| !s.is_empty());
    (!out.is_empty()).then(|| out.join("\n\n"))
}

/// The fields of a saved or player struct its own player's client is sent.
fn told(p: &Program, s: StructId) -> Vec<crate::name::Name> {
    let read = p
        .exprs
        .iter()
        .any(|e| matches!(e.kind, TExprKind::SavedMine(t) if t == s));
    if read { p.mirror_fields(s) } else { Vec::new() }
}

/// "Sent from:" and each place, with when it runs.
fn places(a: &Analysis, word: &str, at: &[Span], when: bool, link: Link) -> String {
    let line = |s: &Span| match when.then(|| moment(a, *s, 0)).flatten() {
        Some(w) => format!("{}, {w}", link(*s)),
        None => link(*s),
    };
    match at {
        [] => format!("{word} nowhere."),
        [one] => format!("{word} at {}.", line(one)),
        _ => {
            let mut out = format!("{word} at:");
            for s in at.iter().take(SHOWN) {
                out.push_str(&format!("\n- {}", line(s)));
            }
            if at.len() > SHOWN {
                out.push_str(&format!("\n- and {} more", at.len() - SHOWN));
            }
            out
        }
    }
}

/// Each place that calls a function, by its name there.
fn calls(a: &Analysis, sym: Sym) -> Vec<Span> {
    let here = a.def_span(sym).map(|s| s.start);
    let named: HashSet<u32> = a
        .references(sym)
        .iter()
        .map(|s| s.start)
        .filter(|&s| Some(s) != here)
        .collect();
    let mut out: Vec<Span> = Vec::new();
    for e in &a.tree.exprs {
        // `fire(x)`, and `show.all(x)` for every client.
        let ExprKind::Call(mut f, _) = e.kind else {
            continue;
        };
        if let ExprKind::Field(o, _) = a.tree.expr(f).kind {
            f = o;
        }
        let span = a.tree.expr(f).span;
        if named.contains(&span.start) {
            out.push(span);
        }
    }
    sorted(out)
}

fn sorted(mut out: Vec<Span>) -> Vec<Span> {
    out.sort_by_key(|s| s.start);
    out.dedup_by_key(|s| s.start);
    out
}

/// The calls that change the list, map or set they are called on.
fn mutates(name: &str) -> bool {
    matches!(
        name,
        "push" | "clear" | "retain" | "sort" | "remove" | "pop" | "add"
    )
}

/// Each place a name's or a field's state changes: it, or something it holds, is set, or a list, map or set in
/// it is changed by a call.
fn changes(a: &Analysis, sym: Sym) -> Vec<Span> {
    let named: HashMap<u32, Span> = a.references(sym).iter().map(|s| (s.start, *s)).collect();
    let mut set: Vec<ExprId> = Vec::new();
    for s in &a.tree.stmts {
        if let StmtKind::Assign(_, to, _) = s.kind {
            set.push(to);
        }
    }
    for e in &a.tree.exprs {
        if let ExprKind::Call(f, _) = e.kind
            && let ExprKind::Field(o, m) = &a.tree.expr(f).kind
            && mutates(&m.text)
            && a.names.members.iter().any(|(s, r)| {
                s.start == m.span.start
                    && matches!(r, Recv::Ty(t) if matches!(
                        a.program.types.get(*t),
                        Ty::List(_) | Ty::Map(..) | Ty::Set(_)
                    ))
            })
        {
            set.push(*o);
        }
    }
    // Every name on the way to what is set: `round.scores[x] = 1` changes
    // the scores, and the round that holds them.
    let mut out = Vec::new();
    for mut e in set {
        loop {
            let x = a.tree.expr(e);
            let at = match &x.kind {
                ExprKind::Name(_) => x.span.start,
                ExprKind::Field(_, n) | ExprKind::OptField(_, n) => n.span.start,
                _ => u32::MAX,
            };
            out.extend(named.get(&at));
            match x.kind {
                ExprKind::Field(o, _)
                | ExprKind::OptField(o, _)
                | ExprKind::Index(o, _)
                | ExprKind::Unwrap(o) => e = o,
                _ => break,
            }
        }
    }
    sorted(out)
}

/// When a line runs, from what it is written in: "in `on
/// RunService.Heartbeat`, every frame". A plain function called from one
/// place runs when that does.
fn moment(a: &Analysis, at: Span, deep: u32) -> Option<String> {
    let holds = |s: Span| s.start <= at.start && at.end <= s.end;
    let text = |s: Span| {
        let t = a
            .file
            .text
            .get(s.start as usize..s.end as usize)
            .unwrap_or("");
        t.split_whitespace().collect::<Vec<_>>().join(" ")
    };
    // What the line is in, innermost first.
    let mut around: Vec<(Span, String, bool)> = Vec::new();
    for s in &a.tree.stmts {
        if !holds(s.span) {
            continue;
        }
        let (head, ends) = match &s.kind {
            StmtKind::On { signal, block, .. } if holds(block.span) => {
                let t = text(a.tree.expr(*signal).span);
                let frame = [
                    "Heartbeat",
                    "PreSimulation",
                    "PostSimulation",
                    "Stepped",
                    "PreRender",
                    "PreAnimation",
                    "RenderStepped",
                ]
                .iter()
                .any(|f| t.ends_with(&format!("RunService.{f}")));
                let every = if frame { ", every frame" } else { "" };
                (format!("in `on {t}`{every}"), true)
            }
            StmtKind::Passed { callee, block, .. } if holds(block.span) => {
                let t = text(a.tree.expr(*callee).span);
                match t.as_str() {
                    // Where they start is what matters.
                    "spawn" | "defer" | "client" => continue,
                    _ => (format!("in `{t}`"), !t.starts_with("after(")),
                }
            }
            StmtKind::While(Cond::Expr(c), block) if holds(block.span) => {
                (format!("while `{}`", text(a.tree.expr(*c).span)), false)
            }
            StmtKind::Loop(block) if holds(block.span) => ("in a `loop`".to_string(), false),
            StmtKind::For(pat, list, block) if holds(block.span) => (
                format!(
                    "for each `{} in {}`",
                    text(a.tree.pat(*pat).span),
                    text(a.tree.expr(*list).span)
                ),
                false,
            ),
            _ => continue,
        };
        around.push((s.span, head, ends));
    }
    // A function value runs when what takes it says.
    let mut stop: Option<Span> = None;
    for e in &a.tree.exprs {
        if matches!(e.kind, ExprKind::Closure { .. })
            && holds(e.span)
            && stop.is_none_or(|s| s.start < e.span.start)
        {
            stop = Some(e.span);
        }
    }
    around.sort_by_key(|(s, ..)| std::cmp::Reverse(s.start));
    let mut out: Vec<String> = Vec::new();
    for (s, head, ends) in around {
        if stop.is_some_and(|c| s.start < c.start) {
            break;
        }
        out.push(head);
        if ends {
            return Some(out.join(", "));
        }
    }
    if let Some(c) = stop {
        let taker = a.tree.exprs.iter().find_map(|e| match &e.kind {
            ExprKind::Call(f, args) => args
                .iter()
                .any(|x| a.tree.expr(x.value).span == c)
                .then(|| text(a.tree.expr(*f).span)),
            _ => None,
        });
        if let Some(f) = taker {
            out.push(format!("in a function given to `{f}`"));
        }
        return (!out.is_empty()).then(|| out.join(", "));
    }
    // The function it is in, and where that is called from.
    let within = sides::declared(&a.tree)
        .into_iter()
        .find(|(_, all)| holds(*all));
    match within {
        Some((name, _)) => {
            let f = a.program.fns.iter().position(|f| f.span == name)?;
            let func = &a.program.fns[f];
            match func.remote {
                Remote::Server => out.push(format!("when a client sends `{}`", func.name)),
                Remote::Client => out.push(format!("when the server sends `{}`", func.name)),
                Remote::No if func.ruling.is_some() => {
                    out.push(format!("when a server calls `{}`", func.name));
                }
                Remote::No => {
                    out.push(format!("in `{}`", func.name));
                    let from = calls(a, Sym::Fn(f as FnId));
                    if let [one] = from[..]
                        && deep < 4
                        && let Some(w) = moment(a, one, deep + 1)
                    {
                        out.push(w);
                    }
                }
            }
        }
        None => {
            let mine = a.program.body.stmts.iter().find(|s| holds(s.span()));
            out.push(match mine {
                Some(TStmt::Client { .. }) => "as each client starts".to_string(),
                _ => "as the server starts".to_string(),
            });
        }
    }
    Some(out.join(", "))
}

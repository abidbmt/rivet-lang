//! Screens that follow the game: after checking, before the optimizer.
//!
//! A property written where an Instance is made follows what its value reads:
//! `TextLabel(Text: "{coins} coins")` shows `coins` now, and again after every
//! change to `coins`. An `if` or `match` among an Instance's children is made
//! again when its head gives another answer, and a `for` makes the rows whose
//! items are new. The compiler works out what each reads, through the functions it calls, so nothing is wrapped at
//! run time: a `var` is a plain Luau local, and only the code that changes it
//! says so, with a call that runs what follows it.
//!
//! What a property follows is a `var`, changed by an assignment to it, by a
//! change through its name (`stats.coins += 1`, `board.push(x)`), or through
//! any other name for what it holds (`for row in rows { row.coins += 1 }`),
//! which `held` finds; and on a client, its player's saved struct, read as `Progress.mine`. The server
//! sends that whenever server code changes it, and the client copies it into
//! the same tables, so a name held for it, or for a list in it, stays good.
//! What `.mine` holds is told apart by type, as in `crate::effects`: a
//! property that reads any Progress's `coins` follows `Progress.mine.coins`.

use std::cell::RefCell;
use std::collections::BTreeSet;
use std::rc::Rc;
use std::sync::Arc;

mod after;
mod built;
mod facts;
mod fresh;
mod heard;
mod held;
mod itself;
mod lets;
pub use lets::blocks;
mod made;
mod making;
mod parts;
mod plain;

use crate::both;
use crate::diag::Diagnostic;
use crate::effects::{reaching, with_reached};
use crate::fast::{HashMap, HashSet};
use crate::source::Span;
use crate::typed::*;
use crate::types::{Ty, TypeId};
use facts::Facts;
use held::Held;
use itself::Hold;

/// What a piece of code reads or changes that a property can follow, and the
/// functions it calls.
#[derive(Default, Clone)]
struct Touch {
    keys: BTreeSet<ShowKey>,
    calls: HashSet<FnId>,
    /// Sends a remote, or calls a function value nobody can name.
    other: bool,
}

pub fn follow(p: &mut Program) -> Vec<Diagnostic> {
    // The program stays as it is until the last round.
    let ((screens, mut lets), made) = both(
        || {
            let facts = Facts::new(p);
            let screens = lets::of_screens(p, &facts);
            let lets = lets::followed(p, &facts, &screens);
            (screens, lets)
        },
        || Arc::new(made::Made::new(p)),
    );
    let mut round = 0;
    loop {
        match follow_into(p, &screens, &made, lets, round) {
            Ok(diags) => return diags,
            Err((more, next)) => (lets, round) = (more, next),
        }
    }
}

/// With `lets`, the names followed into. What a screen reads may be found
/// only once it is known what it follows: a round that finds more names
/// changes nothing, and gives them back with the round to go on from.
fn follow_into(
    p: &mut Program,
    screens: &HashMap<LocalId, TExprId>,
    made: &Arc<made::Made>,
    lets: HashSet<LocalId>,
    round: usize,
) -> Result<Vec<Diagnostic>, (HashSet<LocalId>, usize)> {
    let mut diags = Vec::new();
    let facts = &Facts::new(p);
    let mirrored: Vec<StructId> = {
        let mut m: Vec<StructId> = p
            .exprs
            .iter()
            .filter_map(|e| match e.kind {
                TExprKind::SavedMine(s) => Some(s),
                _ => None,
            })
            .collect();
        m.sort();
        m.dedup();
        m
    };
    // What each mirrored struct holds, as keys: a change to any is sent.
    let held: Vec<(StructId, BTreeSet<ShowKey>)> =
        mirrored.iter().map(|&s| (s, mirror_keys(p, s))).collect();
    // Each synced name, and what it holds, by type: a change to any is sent,
    // through whatever name holds it.
    let synced: Vec<(LocalId, BTreeSet<ShowKey>)> = p
        .synced
        .iter()
        .map(|&(l, _)| {
            let mut keys = (*facts.held(l)).clone();
            keys.insert(ShowKey::Local(l));
            (l, keys)
        })
        .collect();

    let mut mk: BTreeSet<ShowKey> = held.iter().flat_map(|(_, k)| k.iter().cloned()).collect();
    for (_, keys) in &synced {
        mk.extend(
            keys.iter()
                .filter(|k| !matches!(k, ShowKey::Local(_)))
                .cloned(),
        );
    }
    // A player's own state, saved or not, is the server's to change: a
    // property that reads it follows it, as one that reads a `var` does.
    for (s, def) in p.structs.iter().enumerate() {
        if (def.saved || def.per_player)
            && let Some(ty) = p.types.find(&Ty::Struct(s as StructId, Vec::new()))
        {
            mk.extend(type_keys(p, ty));
        }
    }
    let mk = &Sent::new(p, facts, mk, lets, made);

    // What each function changes and reads, through what it calls. A
    // function's own names are new on each call, so a caller follows none of
    // them: only the top level's names, and what `.mine` holds.
    let top: HashSet<LocalId> = p
        .body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Let { local, .. } => Some(*local),
            _ => None,
        })
        .collect();
    let outside = |mut t: Touch| {
        t.keys
            .retain(|k| !matches!(k, ShowKey::Local(l) if !top.contains(l)));
        t
    };
    // Everything any code changes; a mirrored struct is changed by the server.
    let touched = || {
        let mut written: BTreeSet<ShowKey> = writes_block(p, mk, &p.body).keys;
        let writes = |f: &Function| {
            let t = writes_block(p, mk, &f.body);
            written.extend(t.keys.iter().cloned());
            outside(t)
        };
        let fn_writes = through_calls(p.fns.iter().map(writes).collect());
        let reads = |f: &Function| outside(reads_block(p, mk, &f.body));
        let fn_reads = through_calls(p.fns.iter().map(reads).collect());
        (written, fn_writes, fn_reads)
    };
    let ((mut written, fn_writes, fn_reads), built) =
        both(touched, || built::Built::new(p, mk, &top));
    let (fn_writes, fn_reads) = (&fn_writes, &fn_reads);
    for (_, keys) in &held {
        written.extend(keys.iter().cloned());
    }
    for (s, def) in p.structs.iter().enumerate() {
        if def.tag.is_some() {
            let s = s as StructId;
            written.insert(ShowKey::Tagged(s));
            written.extend((0..def.fields.len() as u32).map(|i| ShowKey::Attr(s, i)));
        }
    }

    // Each property made with an Instance, and each block to remake, with
    // what each follows; through a `let` it reads, and into a function
    // that is given a value that follows something. What a `var` holds may
    // change through another name too (`held`).
    let by_name = written.clone();
    let holds = held::holders(p, facts, mk);
    written.extend(holds.keys().map(|&l| ShowKey::Local(l)));
    let mut found = through(facts, mk, &written, fn_reads, fn_writes, &built, screens);
    for round in round..3 {
        let blocks = || lets::bound(p, &mut found.remakes.iter().map(|(e, _)| *e));
        let mut more = match round {
            // A screen's own `let`s that follow nothing, so they are never
            // worked out again.
            0 => facts.holding().clone(),
            1 => {
                let given = found.given.iter().map(|(a, _)| *a).collect();
                lets::params(p, facts, &given, &blocks())
            }
            _ => &lets::given_names(p, facts) - &blocks(),
        };
        more.retain(|l| found.read.contains(l) && !found.again.contains_key(l));
        more.retain(|&l| !facts.held(l).is_subset(&mk.keys));
        if !more.is_subset(&mk.lets) {
            more.extend(&mk.lets);
            return Err((more, round + 1));
        }
    }
    let own = plain::own_lines(p, mk, &holds, &found);
    let holding = itself::holds(p, &found);
    let asks = parts::asks(p, &found, &holds, &own, &holding);
    let others = found
        .follows(|k| matches!(k, ShowKey::Local(l) if holds.contains_key(l)))
        .then(|| Held::new(p, facts, &holds, &top, &found, &asks, made.clone()));
    written.retain(|k| {
        let read = |l| others.as_ref().is_some_and(|h| h.read.contains_key(l));
        by_name.contains(k) || matches!(k, ShowKey::Local(l) if read(l))
    });
    if !found.warnings.is_empty()
        || found.follows(|k| matches!(k, ShowKey::Local(_)) && !written.contains(k))
    {
        found = through(facts, mk, &written, fn_reads, fn_writes, &built, screens);
    }
    // After which lines each name is told, while the program is as it was.
    let told = others.as_ref().map(|h| h.told(p, facts));
    // What a `let` holds is followed where it is read and code changes it;
    // what the code of each frame changes many times over, and what any code
    // may change of a name of a function, is read once a frame.
    if let Some(h) = &others {
        let props = found.props.iter_mut().map(|(e, j, k)| ((*e, Some(*j)), k));
        let blocks = found.remakes.iter_mut().map(|(e, k)| ((*e, None), k));
        let given = found.given.iter_mut().map(|(a, k)| ((*a, None), k));
        for (at, keys) in props.chain(blocks).chain(given) {
            h.keys(p, at, keys);
        }
        found.props.retain(|(_, _, k)| !k.is_empty());
        found.remakes.retain(|(_, k)| !k.is_empty());
        found.given.retain(|(_, k)| !k.is_empty());
        parts::wait(p, &mut found);
        p.changing = h.fields();
    }
    let props = found.props;
    let mut remakes = found.remakes;

    // The keys something follows, each a set the writer names.
    let mut live: BTreeSet<ShowKey> = BTreeSet::new();
    for (_, _, k) in &props {
        live.extend(heard::sets(k));
    }
    for (_, k) in &remakes {
        live.extend(heard::sets(k));
    }
    for (_, k) in &found.given {
        live.extend(heard::sets(k));
    }
    let index: HashMap<ShowKey, u32> = live
        .iter()
        .enumerate()
        .map(|(i, k)| (*k, i as u32))
        .collect();
    p.shows = live.iter().cloned().collect();
    let idx = |keys: &BTreeSet<ShowKey>| -> Vec<u32> {
        let sets = heard::sets(keys);
        sets.iter().filter_map(|k| index.get(k).copied()).collect()
    };
    let told: HashMap<TExprId, Vec<u32>> = told
        .unwrap_or_default()
        .into_iter()
        .map(|(at, vars)| (at, idx(&vars.into_iter().map(ShowKey::Local).collect())))
        .collect();

    // A following property is worked out again and again: it can't change
    // anything or wait, or it would run itself in circles.
    for (e, j, keys) in &props {
        let TExprKind::NewInstance(_, list) = &p.expr(*e).kind else {
            continue;
        };
        let (name, v) = list[*j];
        let mut t = Touch::default();
        writes_expr(p, mk, v, &mut t);
        let t = resolve(&t, fn_writes);
        let what = names(p, keys);
        if !t.keys.is_empty() || t.other {
            diags.push(
                Diagnostic::new(
                    p.expr(v).span,
                    format!("`{name}` follows {what}, so it is worked out again each time that changes, and working it out must change nothing"),
                )
                .help("work the value out without changing anything; change things in a handler or function"),
            );
        }
        if has_await(p, v) {
            diags.push(Diagnostic::new(
                p.expr(v).span,
                format!("`{name}` follows {what}, so it is worked out again each time that changes, and can't wait"),
            ));
        }
        if let Some(at) = jump_from(p, v, 0) {
            diags.push(
                Diagnostic::new(
                    at,
                    format!("`{name}` follows {what}, so it is worked out again each time that changes, and nothing in it can leave the lines around it"),
                )
                .help("give the property a value here, or leave with `return`, `break` or `continue` before the Instance is made"),
            );
        }
    }
    // A block that would be made again every frame, but for rows, which are
    // looked at once it is known which are kept.
    let parted = |p: &Program, e: TExprId| {
        parts::is_rows(p, e)
            || parts::splits(p, e)
            || asks.contains(&e) && parts::names_entities(p, e)
    };
    let mut frames = parts::Frames::new(p, &found.heads);
    frames.check(p, &mut remakes, &mut found.given, &parted);
    remakes.retain(|(_, keys)| !keys.is_empty());
    diags.append(&mut frames.errors);
    for (e, keys) in &remakes {
        let TExprKind::Remake { body, .. } = &p.expr(*e).kind else {
            continue;
        };
        let what = names(p, keys);
        let Some(b) = closure_body(p, *body) else {
            continue;
        };
        if let Some(at) = jump_out(p, b, 0) {
            diags.push(
                Diagnostic::new(
                    at,
                    format!("this block is made again when {what} changes, so nothing in it can leave the lines around it"),
                )
                .help("leave with `return`, `break` or `continue` outside the Instance's block"),
            );
        }
        let w = resolve(&writes_block(p, mk, b), fn_writes);
        if !w.keys.is_disjoint(keys) && !making::changes(p, mk, b).is_disjoint(keys) {
            diags.push(Diagnostic::new(
                p.expr(*e).span,
                format!("this block is made again when {what} changes, and it changes that itself"),
            ));
        }
    }

    // A client changes no saved struct or player struct: the server's copy
    // wins.
    for b in client_blocks(p) {
        each_write(p, b, &mut |place_root, span| {
            if let Some(s) = saved_root(p, place_root, |s| {
                p.structs[s as usize].saved || p.structs[s as usize].per_player
            }) {
                let name = &p.structs[s as usize].name;
                diags.push(
                    Diagnostic::new(
                        span,
                        format!("`{name}` is the server's, sent to this client: a change here would be lost"),
                    )
                    .help("change it on the server, from a server remote"),
                );
            }
        });
    }
    // A client changes no synced name: the server's next send would undo it.
    let made: HashSet<FnId> = p.synced.iter().map(|&(_, f)| f).collect();
    let mut roots: Vec<&Block> = Vec::new();
    for s in &p.body.stmts {
        if let TStmt::Client { body, .. } = s {
            roots.push(body);
        }
    }
    for (i, f) in p.fns.iter().enumerate() {
        let on_client = f.side == Side::Client
            || (f.side == Side::Both && p.client_fns.get(i).copied().unwrap_or(false));
        // A story sets what its screen shows, made up for it.
        if on_client && !made.contains(&(i as FnId)) && !p.stories.contains(&(i as FnId)) {
            roots.push(&f.body);
        }
    }
    let synced_root = |mut e: TExprId| -> Option<LocalId> {
        loop {
            match &p.expr(e).kind {
                TExprKind::Local(l) if p.synced.iter().any(|(s, _)| s == l) => return Some(*l),
                TExprKind::Field(o, _) | TExprKind::Index(o, _) | TExprKind::ListIndex(o, _) => {
                    e = *o
                }
                _ => return None,
            }
        }
    };
    for r in roots {
        for b in crate::effects::blocks_within(p, r) {
            let mut found: Vec<(LocalId, Span)> = Vec::new();
            each_write(p, b, &mut |root, span| {
                if let Some(l) = synced_root(root) {
                    found.push((l, span));
                }
            });
            for st in &b.stmts {
                if let TStmt::Assign {
                    place: Place::Local(l),
                    span,
                    ..
                } = st
                    && p.synced.iter().any(|(s, _)| s == l)
                {
                    found.push((*l, *span));
                }
            }
            for (l, span) in found {
                let name = &p.locals[l as usize].name;
                diags.push(
                    Diagnostic::new(
                        span,
                        format!("`{name}` is synced from the server to every client: a change here would be lost at its next send"),
                    )
                    .help("change it on the server, from a server remote"),
                );
            }
        }
    }
    if !diags.is_empty() {
        // A line inside two remade blocks is named once.
        diags.sort_by_key(|d| (d.span.start, d.span.end));
        diags.dedup_by(|a, b| a.span == b.span && a.message == b.message);
        return Ok(diags);
    }

    // What reads an Instance's property says which, where a screen listens.
    let hears = |keys: &BTreeSet<ShowKey>| heard::sets(keys).contains(&ShowKey::Heard);
    let mut said: Vec<TExprId> = Vec::new();
    for (e, j, keys) in &props {
        if let TExprKind::NewInstance(_, list) = &p.expr(*e).kind
            && hears(keys)
        {
            said.push(list[*j].1);
        }
    }
    for (e, keys) in &remakes {
        if let TExprKind::Remake { body, .. } = &p.expr(*e).kind
            && hears(keys)
        {
            said.extend(remake_heads(p, *body));
        }
    }
    said.extend(
        found
            .given
            .iter()
            .filter(|(_, k)| hears(k))
            .map(|(a, _)| *a),
    );
    said.extend(
        (found.again.iter())
            .filter(|(l, _)| found.extra.get(l).is_some_and(hears))
            .map(|(_, &v)| v),
    );
    if !said.is_empty() {
        said.sort();
        heard::say(p, said);
    }

    // Each function value worked out again works out again first the
    // parameters and `let`s it reads that follow something.
    let again_names: HashSet<LocalId> = found.extra.keys().copied().collect();
    let rebind = |p: &Program, f: TExprId| -> Vec<LocalId> {
        let inner = crate::share::declared_in_expr(p, f);
        let mut out: Vec<LocalId> = Vec::new();
        p.each_expr(f, &mut |x| {
            if let TExprKind::Local(l) = p.expr(x).kind
                && again_names.contains(&l)
                && !inner.contains(&l)
                && !out.contains(&l)
            {
                out.push(l);
            }
        });
        out.sort();
        out
    };
    // A value given to a parameter a screen follows, and a `let` a screen
    // reads, become function values worked out again; the expression keeps
    // its place, so what holds it holds the new one.
    let again_fn = |p: &mut Program, at: TExprId, kind: &dyn Fn(TExprId) -> TExprKind| {
        let ty = p.expr(at).ty;
        let span = p.expr(at).span;
        let old = std::mem::replace(&mut p.exprs[at as usize].kind, TExprKind::Error);
        let inner = p.add(old, ty, span);
        let fty = p.types.add(Ty::Fn(Vec::new(), ty));
        let closure = p.add(
            TExprKind::Closure {
                params: Vec::new(),
                body: Block {
                    stmts: Vec::new(),
                    tail: Some(inner),
                },
            },
            fty,
            span,
        );
        p.exprs[at as usize].kind = kind(closure);
        let r = rebind(p, closure);
        if !r.is_empty() {
            p.rebinds.insert(closure, r);
        }
    };
    for (a, keys) in &found.given {
        let shows = idx(keys);
        again_fn(p, *a, &|c| TExprKind::Given(shows.clone(), c));
    }
    let mut again: Vec<(&LocalId, &TExprId)> = found.again.iter().collect();
    again.sort();
    for (_, &v) in again {
        again_fn(p, v, &|c| TExprKind::Again(c));
    }
    p.lazy = found.lazy;
    p.again = found.again.keys().copied().collect();

    // Wrap each following property, and give each block its sets.
    for (e, j, keys) in props {
        let v = match &p.expr(e).kind {
            TExprKind::NewInstance(_, list) => list[j].1,
            _ => continue,
        };
        let vty = p.expr(v).ty;
        let span = p.expr(v).span;
        let fty = p.types.add(Ty::Fn(Vec::new(), vty));
        let closure = p.add(
            TExprKind::Closure {
                params: Vec::new(),
                body: Block {
                    stmts: Vec::new(),
                    tail: Some(v),
                },
            },
            fty,
            span,
        );
        let r = rebind(p, closure);
        if !r.is_empty() {
            p.rebinds.insert(closure, r);
        }
        let f = p.add(TExprKind::Follow(idx(&keys), closure), vty, span);
        if let TExprKind::NewInstance(_, list) = &mut p.exprs[e as usize].kind {
            list[j].1 = f;
        }
    }
    // What a client's own code changes: what the server changes reaches it
    // only as a mirrored struct, a synced name or a tag's attributes, each
    // set whole, so a row on a client that reads a struct the server also
    // changes in place is still kept.
    let mut client_roots: Vec<&Block> = Vec::new();
    for s in &p.body.stmts {
        if let TStmt::Client { body, .. } = s {
            client_roots.push(body);
        }
    }
    for (i, f) in p.fns.iter().enumerate() {
        if f.side == Side::Client
            || (f.side == Side::Both && p.client_fns.get(i).copied().unwrap_or(false))
        {
            client_roots.push(&f.body);
        }
    }
    let mut on_client: HashSet<TExprId> = HashSet::default();
    let mut client_written: BTreeSet<ShowKey> = BTreeSet::new();
    for b in &client_roots {
        p.each_expr_in_block(b, &mut |e| {
            on_client.insert(e);
        });
        client_written.extend(writes_block(p, mk, b).keys);
    }
    for (_, keys) in &held {
        client_written.extend(keys.iter().cloned());
    }
    client_written.extend(
        others
            .iter()
            .flat_map(|h| h.read.keys().map(|&l| ShowKey::Local(l))),
    );
    client_written.extend(p.synced.iter().map(|&(l, _)| ShowKey::Local(l)));
    client_written.extend(
        written
            .iter()
            .filter(|k| matches!(k, ShowKey::Tagged(_) | ShowKey::Attr(..)))
            .cloned(),
    );

    // A `for x in list` whose rows read nothing that changes, besides `x`
    // and what follows by itself, keeps each row while its item stays.
    let mut keyed: HashSet<TExprId> = HashSet::default();
    let mut anew: HashSet<TExprId> = HashSet::default();
    for (e, keys) in &remakes {
        let TExprKind::Remake { body, .. } = &p.expr(*e).kind else {
            continue;
        };
        let Some(b) = closure_body(p, *body) else {
            continue;
        };
        // `for i in a..b` keeps each row while its `i` stays in the range,
        // and `for (i, x) in list.enumerate()` while its item stays at its
        // place.
        let row = match b.stmts.as_slice() {
            [
                TStmt::Each {
                    key,
                    var: Some(_),
                    list,
                    body: row,
                    ..
                },
            ] if key.is_none() || p.walks_list(*list) => row,
            [
                TStmt::Range {
                    var: Some(_),
                    body: row,
                    ..
                },
            ] => row,
            _ => continue,
        };
        // A row is made by a function of its own, which a `break` or
        // `continue` can't leave.
        if b.tail.is_some() || jump_out(p, row, 0).is_some() {
            continue;
        }
        let changed = if on_client.contains(e) {
            &client_written
        } else {
            &written
        };
        // An Instance's property read as a row is made stays as it was then,
        // and so does what is a function's own.
        let again = |k: &ShowKey| match k {
            ShowKey::Of(..) | ShowKey::Given(_) => false,
            ShowKey::Local(l) => top.contains(l) && changes(changed, k),
            ShowKey::Field(..) | ShowKey::List(_) | ShowKey::Map(_) => {
                mk.contains(k) && changes(changed, k)
            }
            _ => changes(changed, k),
        };
        if !own.get(e).into_iter().flatten().any(again) && holding.get(e) != Some(&Hold::Inside) {
            keyed.insert(*e);
            // A row's own lines read what is in its entity, which changes.
            let told = |k: &ShowKey| parts::told(&holds, keys, k);
            if parts::rows_of_entities(p, *e) && own.get(e).into_iter().flatten().any(told) {
                anew.insert(*e);
            }
        }
    }
    // Rows that would all be made again every frame.
    let kept = |p: &Program, e: TExprId| {
        !parts::is_rows(p, e) || keyed.contains(&e) && !anew.contains(&e) && !parts::loops(p, e)
    };
    frames.check(p, &mut remakes, &mut found.given, &kept);
    remakes.retain(|(_, keys)| !keys.is_empty());
    keyed.retain(|e| remakes.iter().any(|(r, _)| r == e));
    if !frames.errors.is_empty() {
        return Ok(frames.errors);
    }
    for (a, keys) in &found.given {
        let sets = idx(keys);
        if let TExprKind::Given(shows, _) = &mut p.exprs[*a as usize].kind {
            *shows = sets;
        }
    }
    p.follow_warnings = found.warnings;
    p.follow_warnings.append(&mut frames.warnings);
    // A kept row's properties that read its item only through fields it
    // reads nowhere else are set again by themselves when one item's field
    // changes; the row stays.
    let mut patched: HashMap<TExprId, Vec<Name>> = HashMap::default();
    let following: HashSet<TExprId> = remakes.iter().map(|(e, _)| *e).collect();
    let mut wraps: Vec<(TExprId, usize, LocalId, Vec<Name>)> = Vec::new();
    for &e in &keyed {
        let TExprKind::Remake { body, .. } = &p.expr(e).kind else {
            continue;
        };
        let Some(b) = closure_body(p, *body) else {
            continue;
        };
        let [
            TStmt::Each {
                var: Some(v),
                body: row,
                ..
            },
        ] = b.stmts.as_slice()
        else {
            continue;
        };
        let Ty::Struct(s, _) = p.types.get(p.locals[*v as usize].ty) else {
            continue;
        };
        let pure = |x: TExprId| {
            let mut t = Touch::default();
            writes_expr(p, mk, x, &mut t);
            let t = resolve(&t, fn_writes);
            t.keys.is_empty() && !t.other && !has_await(p, x)
        };
        let mut r = RowReads {
            p,
            item: *v,
            pure: &pure,
            follows: &following,
            later: 0,
            fixed: HashSet::default(),
            whole: false,
            props: Vec::new(),
        };
        r.block(row, &mut None);
        if r.whole {
            continue;
        }
        let fields: Vec<Name> = p.structs[*s as usize]
            .fields
            .iter()
            .map(|f| f.0)
            .filter(|f| !r.fixed.contains(f))
            .collect();
        if fields.is_empty() {
            continue;
        }
        for (inst, j, fs) in r.props {
            if fs.iter().all(|f| fields.contains(f)) {
                wraps.push((inst, j, *v, fs.into_iter().collect()));
            }
        }
        patched.insert(e, fields);
    }
    for (inst, j, item, fs) in wraps {
        let v = match &p.expr(inst).kind {
            TExprKind::NewInstance(_, list) => list[j].1,
            _ => continue,
        };
        let vty = p.expr(v).ty;
        let span = p.expr(v).span;
        let ity = p.locals[item as usize].ty;
        let fty = p.types.add(Ty::Fn(vec![ity], vty));
        let closure = p.add(
            TExprKind::Closure {
                params: vec![item],
                body: Block {
                    stmts: Vec::new(),
                    tail: Some(v),
                },
            },
            fty,
            span,
        );
        let f = p.add(TExprKind::RowField(fs, closure), vty, span);
        if let TExprKind::NewInstance(_, list) = &mut p.exprs[inst as usize].kind {
            list[j].1 = f;
        }
    }
    // Each set a kept row joins, with the fields its rows set by themselves.
    let mut patch_fields: HashSet<(u32, Name)> = HashSet::default();
    for (e, keys) in remakes {
        let shows = idx(&keys);
        let fields = patched.remove(&e).unwrap_or_default();
        if asks.contains(&e) || !parts::is_rows(p, e) && frames.has(&keys) {
            parts::split(p, e);
        }
        if let TExprKind::Remake { body, part, .. } = p.expr(e).kind {
            let part = part.and_then(|a| p.children(a).first().copied());
            for f in [Some(body), part].into_iter().flatten() {
                let r = rebind(p, f);
                if !r.is_empty() {
                    p.rebinds.insert(f, r);
                }
            }
        }
        for &i in &shows {
            patch_fields.extend(fields.iter().map(|f| (i, *f)));
        }
        if let TExprKind::Remake {
            shows: s,
            keyed: k,
            itself: i,
            anew: a,
            fields: f,
            ..
        } = &mut p.exprs[e as usize].kind
        {
            *s = shows;
            *k = keyed.contains(&e);
            *i = holding.get(&e) == Some(&Hold::Itself);
            *a = anew.contains(&e);
            *f = fields;
        }
    }
    p.mine_shows = held.iter().map(|(s, keys)| (*s, idx(keys))).collect();

    // After each change something follows, run what follows it; after each
    // change on the server to a mirrored struct, send it.
    let mut ctx = Mark {
        index: &index,
        held: &held,
        synced: &synced,
        mk,
        patch_fields: &patch_fields,
        told: &told,
    };
    let mut body = std::mem::take(&mut p.body);
    ctx.block(p, &mut body);
    p.body = body;
    for f in 0..p.fns.len() {
        let mut body = std::mem::take(&mut p.fns[f].body);
        ctx.block(p, &mut body);
        p.fns[f].body = body;
    }
    let n = p.exprs.len();
    for i in 0..n {
        let mut kind = std::mem::replace(&mut p.exprs[i].kind, TExprKind::Error);
        match &mut kind {
            TExprKind::If { then, els, .. } => {
                ctx.block(p, then);
                if let Some(b) = els {
                    ctx.block(p, b);
                }
            }
            TExprKind::Match { arms, .. } => {
                for a in arms {
                    ctx.block(p, &mut a.body);
                }
            }
            TExprKind::Closure { body, .. } => ctx.block(p, body),
            _ => {}
        }
        p.exprs[i].kind = kind;
    }
    crate::order::number(p);
    Ok(diags)
}

/// How a kept row reads its item (`item`): the fields it reads outside its
/// Instances' properties, or the item whole; and each property that reads the
/// item only through its fields, with them.
struct RowReads<'a> {
    p: &'a Program,
    item: LocalId,
    /// Whether a property's value changes nothing and can't wait.
    pure: &'a dyn Fn(TExprId) -> bool,
    /// The blocks made again when what they follow changes.
    follows: &'a HashSet<TExprId>,
    /// How many function values deep the walk is: what is made there may be
    /// made later, outside the row's making.
    later: u32,
    fixed: HashSet<Name>,
    whole: bool,
    props: Vec<(TExprId, usize, BTreeSet<Name>)>,
}

impl RowReads<'_> {
    /// `prop`, inside a property that may be set again: the fields it reads.
    fn expr(&mut self, e: TExprId, prop: &mut Option<BTreeSet<Name>>) {
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::Field(o, f) if p.expr(*o).kind == TExprKind::Local(self.item) => {
                match prop {
                    Some(fs) => fs.insert(*f),
                    None => self.fixed.insert(*f),
                };
                return;
            }
            TExprKind::Local(l) if *l == self.item => {
                self.whole = true;
                return;
            }
            // A block among children made once, as the row is made.
            TExprKind::Remake { owner, body, .. } if !self.follows.contains(&e) => {
                self.expr(*owner, prop);
                if let TExprKind::Closure { body, .. } = &p.expr(*body).kind {
                    self.block(body, prop);
                }
                return;
            }
            // Run later, or again: what it reads stays as made.
            TExprKind::Closure { body, .. } => {
                self.later += 1;
                self.block(body, &mut None);
                self.later -= 1;
                return;
            }
            TExprKind::NewInstance(_, list) if prop.is_none() && self.later == 0 => {
                for (j, (name, v)) in list.iter().enumerate() {
                    let simple = name != "Parent"
                        && !matches!(p.expr(*v).kind, TExprKind::Follow(..))
                        && (self.pure)(*v)
                        && !self.makes(*v);
                    if simple {
                        let mut fs = Some(BTreeSet::new());
                        self.expr(*v, &mut fs);
                        let fs = fs.unwrap_or_default();
                        if !fs.is_empty() {
                            self.props.push((e, j, fs));
                        }
                    } else {
                        self.expr(*v, &mut None);
                    }
                }
                return;
            }
            _ => {}
        }
        for c in p.children(e) {
            self.expr(c, prop);
        }
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for a in arms {
                for pat in &a.pats {
                    if let Pattern::Value(v) = pat {
                        self.expr(*v, prop);
                    }
                }
                if let Some(g) = a.guard {
                    self.expr(g, prop);
                }
            }
        }
        for b in p.inner_blocks(e) {
            self.block(b, prop);
        }
    }

    /// Whether a value makes an Instance or a function value.
    fn makes(&self, v: TExprId) -> bool {
        let mut found = false;
        self.p.each_expr(v, &mut |x| {
            found |= matches!(
                self.p.expr(x).kind,
                TExprKind::NewInstance(..) | TExprKind::Closure { .. } | TExprKind::Remake { .. }
            );
        });
        found
    }

    fn block(&mut self, b: &Block, prop: &mut Option<BTreeSet<Name>>) {
        for s in &b.stmts {
            match s {
                // A function made in the row may read the item later.
                TStmt::Fn { .. } => self.whole = true,
                TStmt::Assign { place, .. } => {
                    let mut o = match place {
                        Place::Local(l) => {
                            self.whole |= *l == self.item;
                            None
                        }
                        Place::Field(o, _) | Place::Index(o, _) | Place::ListIndex(o, _) => {
                            Some(*o)
                        }
                    };
                    while let Some(x) = o {
                        o = match &self.p.expr(x).kind {
                            TExprKind::Local(l) => {
                                self.whole |= *l == self.item;
                                None
                            }
                            TExprKind::Field(y, _)
                            | TExprKind::Index(y, _)
                            | TExprKind::ListIndex(y, _) => Some(*y),
                            _ => None,
                        };
                    }
                }
                _ => {}
            }
            for e in crate::effects::stmt_roots(s) {
                self.expr(e, prop);
            }
            if let Some(inner) = stmt_block(s) {
                match s {
                    TStmt::On { .. }
                    | TStmt::After { .. }
                    | TStmt::Spawn { .. }
                    | TStmt::Client { .. }
                    | TStmt::Defer { .. } => self.block(inner, &mut None),
                    _ => self.block(inner, prop),
                }
            }
        }
        if let Some(e) = b.tail {
            self.expr(e, prop);
        }
    }
}

fn merge(a: &mut Touch, b: &Touch) {
    a.keys.extend(b.keys.iter().cloned());
    a.calls.extend(b.calls.iter().copied());
    a.other |= b.other;
}

/// What each function touches, with what those it calls do.
type ByFn = Vec<Arc<Touch>>;

/// Adds to what each function touches itself what those it calls do.
fn through_calls(own: Vec<Touch>) -> ByFn {
    let calls = |t: &Touch| t.calls.iter().map(|&g| g as usize).collect();
    let calls: Vec<Vec<usize>> = own.iter().map(calls).collect();
    with_reached(own, &calls, merge)
}

/// Every key a client's `.mine` holds: its fields, and the fields, lists and
/// maps of what they hold; of a player struct, only the fields it sends.
fn mirror_keys(p: &Program, s: StructId) -> BTreeSet<ShowKey> {
    let ty = p
        .types
        .find(&Ty::Struct(s, Vec::new()))
        .expect("a mirrored struct's type is made where `.mine` is read");
    if !p.structs[s as usize].per_player {
        return type_keys(p, ty);
    }
    let sent = p.mirror_fields(s);
    let mut out = BTreeSet::new();
    for (name, t, _) in &p.structs[s as usize].fields {
        if sent.contains(name) {
            out.insert(ShowKey::Field(s, *name));
            out.extend(type_keys(p, *t));
        }
    }
    out
}

/// What a value of this type holds, as keys: its structs' fields and the
/// items of its lists and maps, at any depth, in an enum's cases too.
fn type_keys(p: &Program, ty: TypeId) -> BTreeSet<ShowKey> {
    fn ty_keys(p: &Program, ty: TypeId, seen: &mut Vec<TypeId>, out: &mut BTreeSet<ShowKey>) {
        match p.types.get(ty) {
            Ty::Struct(..) | Ty::Entity(_) | Ty::OwnEnum(..) if seen.contains(&ty) => {}
            Ty::Struct(s, _) | Ty::Entity(s) => {
                seen.push(ty);
                for (name, t, _) in &p.structs[*s as usize].fields {
                    out.insert(ShowKey::Field(*s, *name));
                    ty_keys(p, *t, seen, out);
                }
            }
            Ty::List(t) => {
                out.insert(ShowKey::List(ty));
                ty_keys(p, *t, seen, out);
            }
            Ty::Map(k, v) => {
                out.insert(ShowKey::Map(ty));
                ty_keys(p, *k, seen, out);
                ty_keys(p, *v, seen, out);
            }
            Ty::Set(t) => {
                out.insert(ShowKey::Map(ty));
                ty_keys(p, *t, seen, out);
            }
            Ty::Optional(t) => ty_keys(p, *t, seen, out),
            Ty::OwnEnum(e, _) => {
                seen.push(ty);
                for case in &p.enums[*e as usize].cases {
                    for (_, t) in &case.fields {
                        ty_keys(p, *t, seen, out);
                    }
                }
            }
            _ => {}
        }
    }
    let mut out = BTreeSet::new();
    ty_keys(p, ty, &mut Vec::new(), &mut out);
    out
}

/// Whether code, Roblox or a player changes what a key names: a service's
/// property and an action's state change whenever Roblox says.
fn changes(written: &BTreeSet<ShowKey>, k: &ShowKey) -> bool {
    matches!(
        k,
        ShowKey::Prop(..) | ShowKey::Of(..) | ShowKey::Input(..) | ShowKey::Clock
    ) || written.contains(k)
}

pub(crate) fn holds_instance(p: &Program, ty: TypeId) -> bool {
    match p.types.get(ty) {
        Ty::Class(..) => true,
        Ty::Optional(t) => holds_instance(p, *t),
        _ => false,
    }
}

/// What a property's message calls what it follows.
fn names(p: &Program, keys: &BTreeSet<ShowKey>) -> String {
    let named: Vec<String> = keys
        .iter()
        .filter(|k| !matches!(k, ShowKey::Often(l) if keys.contains(&ShowKey::Local(*l))))
        .map(|k| match k {
            ShowKey::Local(l) | ShowKey::Often(l) => {
                format!("`{}`", p.locals[*l as usize].name)
            }
            ShowKey::Field(s, f) => format!("`{}.{f}`", p.structs[*s as usize].name),
            ShowKey::List(_) => "a list".into(),
            ShowKey::Map(_) => "a map".into(),
            ShowKey::Attr(s, i) => {
                let def = &p.structs[*s as usize];
                format!("`{}.{}`", def.name, def.fields[*i as usize].0)
            }
            ShowKey::Tagged(s) => format!("which Instances are `{}`s", p.structs[*s as usize].name),
            ShowKey::Prop(class, prop) | ShowKey::Of(class, prop) => format!("`{class}.{prop}`"),
            ShowKey::Input(s, i) => {
                let def = &p.structs[*s as usize];
                format!("`{}.{}`", def.name, def.fields[*i as usize].0)
            }
            ShowKey::Clock => "the clock".into(),
            ShowKey::Heard => "what Roblox changes".into(),
            ShowKey::Given(l) => format!("what `{}` is given", p.locals[*l as usize].name),
        })
        .collect();
    match named.len() {
        1 => named[0].clone(),
        2 => format!("{} and {}", named[0], named[1]),
        _ => format!("{} and more", named[..2].join(", ")),
    }
}

/// What a piece of code touches, with what the functions it calls do.
fn resolve(t: &Touch, by_fn: &[Arc<Touch>]) -> Touch {
    let mut out = t.clone();
    for &g in &t.calls {
        merge(&mut out, &by_fn[g as usize]);
    }
    out
}

/// What players are sent, and what each player has: the keys whose changes
/// are told.
struct Sent {
    keys: BTreeSet<ShowKey>,
    /// The same, to ask whether one is there.
    set: HashSet<ShowKey>,
    /// Each list, map or set some code changes that is surely none of these,
    /// though it may have the type of one.
    others: HashSet<TExprId>,
    /// Each `let` a screen follows into, as it does a `var`. What changes
    /// in one is told by what it is (`held`), not by its name.
    lets: HashSet<LocalId>,
    /// The named functions' parameters: what a call through one changes is
    /// counted at each call of its function, where the value given is
    /// written.
    params: HashSet<LocalId>,
}

impl Sent {
    /// These keys, told apart by type alone.
    fn by_type(p: &Program, keys: BTreeSet<ShowKey>, lets: HashSet<LocalId>) -> Sent {
        Sent {
            set: keys.iter().copied().collect(),
            keys,
            others: HashSet::default(),
            lets,
            params: p.fns.iter().flat_map(|f| &f.params).copied().collect(),
        }
    }

    fn new(
        p: &Program,
        facts: &Facts,
        keys: BTreeSet<ShowKey>,
        mut lets: HashSet<LocalId>,
        made: &made::Made,
    ) -> Sent {
        // What a name holds that is sent, or a player's own, is told already.
        lets.retain(|&l| !facts.held(l).is_subset(&keys));
        let table = |k: &ShowKey| matches!(k, ShowKey::List(_) | ShowKey::Map(_));
        if !keys.iter().any(table) {
            return Sent::by_type(p, keys, lets);
        }
        let mut held: BTreeSet<TExprId> = made.cases().collect();
        for &(l, _) in &p.synced {
            held.extend(made.local(l));
        }
        for k in &keys {
            if let ShowKey::Field(s, f) = k {
                held.extend(made.field(*s, f));
            }
        }
        Sent {
            others: made.spared(&held),
            ..Sent::by_type(p, keys, lets)
        }
    }

    /// Whether a screen follows this name: a `var`, or a `let` that holds
    /// what may change.
    fn follows(&self, p: &Program, l: LocalId) -> bool {
        let local = &p.locals[l as usize];
        local.made == Made::No && (local.mutable || self.lets.contains(&l))
    }

    fn contains(&self, k: &ShowKey) -> bool {
        self.set.contains(k)
    }
}

/// The keys a change in the list, map or set `table` changes.
fn table_keys(p: &Program, mk: &Sent, table: TExprId) -> Vec<ShowKey> {
    if mk.others.contains(&table) {
        return Vec::new();
    }
    if is_table(p, table) {
        return known(p, mk, table_key(p, table));
    }
    // An `any` may be a list, a map or a set of any type.
    let is_of = |k: &&ShowKey| matches!(k, ShowKey::List(_) | ShowKey::Map(_));
    mk.keys.iter().filter(is_of).cloned().collect()
}

/// The keys followed that a read of `k` is of: a list, map or set also under
/// the other types it may be known by, as in a generic function.
fn known(p: &Program, mk: &Sent, k: ShowKey) -> Vec<ShowKey> {
    let there = |k: &ShowKey| mk.contains(k);
    match k {
        ShowKey::List(ty) => {
            let all = p.types.known_by(ty).map(ShowKey::List);
            all.filter(there).collect()
        }
        ShowKey::Map(ty) => {
            let all = p.types.known_by(ty).map(ShowKey::Map);
            all.filter(there).collect()
        }
        k => Some(k).filter(there).into_iter().collect(),
    }
}

/// The keys a name, field, list or map read gives, if a write can change it.
fn read_keys(p: &Program, mk: &Sent, e: TExprId) -> Vec<ShowKey> {
    let k = match &p.expr(e).kind {
        TExprKind::Local(l) => {
            let key = mk.follows(p, *l).then_some(ShowKey::Local(*l));
            return key.into_iter().collect();
        }
        TExprKind::Field(o, f) => match p.types.get(p.expr(*o).ty) {
            Ty::Struct(s, _) | Ty::Entity(s) => ShowKey::Field(*s, *f),
            _ => match &p.expr(*o).kind {
                TExprKind::Service(service) if !holds_instance(p, p.expr(e).ty) => {
                    return vec![ShowKey::Prop(service.into(), *f)];
                }
                _ => return heard::key(p, *o, *f).into_iter().collect(),
            },
        },
        TExprKind::ListIndex(t, _)
        | TExprKind::ListLen(t)
        | TExprKind::Join(t, _)
        | TExprKind::ListFn(_, t, _)
        | TExprKind::Contains(t, _)
        | TExprKind::NewSet(t)
        | TExprKind::Index(t, _)
        | TExprKind::MapLen(t)
        | TExprKind::MapEmpty(t, _) => table_key(p, *t),
        // Any side, or Studio, may change these: each is seen through its
        // signal.
        TExprKind::Attr(_, s, i) | TExprKind::AttrWait(_, s, i) => {
            return vec![ShowKey::Attr(*s, *i)];
        }
        TExprKind::Tagged(s) => return vec![ShowKey::Tagged(*s)],
        // Roblox changes these, and says so through a signal.
        TExprKind::InputState(s, i) => return vec![ShowKey::Input(*s, *i)],
        // The clock moves every frame.
        TExprKind::Static(path, _) if path == "rivet_now" => return vec![ShowKey::Clock],
        // `sub`, `table.concat` and Roblox read what they are given.
        TExprKind::Static(_, args)
        | TExprKind::Method(_, _, args)
        | TExprKind::Builtin(_, args) => {
            let tables = args.iter().filter(|&&a| is_table(p, a));
            return tables
                .flat_map(|&a| known(p, mk, table_key(p, a)))
                .collect();
        }
        _ => return Vec::new(),
    };
    known(p, mk, k)
}

/// Whether a read counts: the key it gives, and where.
type Counts<'a> = &'a dyn Fn(&ShowKey, TExprId) -> bool;

fn reads_expr(p: &Program, mk: &Sent, e: TExprId, t: &mut Touch) {
    reads_of(p, mk, &|_, _| true, e, t);
}

fn reads_of(p: &Program, mk: &Sent, counts: Counts, e: TExprId, t: &mut Touch) {
    let keys = read_keys(p, mk, e);
    t.keys.extend(keys.into_iter().filter(|k| counts(k, e)));
    if let TExprKind::Fn(g) = p.expr(e).kind {
        t.calls.insert(g);
    }
    for c in p.children(e) {
        reads_of(p, mk, counts, c, t);
    }
    if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
        for a in arms {
            for pat in &a.pats {
                if let Pattern::Value(v) = pat {
                    reads_of(p, mk, counts, *v, t);
                }
            }
            if let Some(g) = a.guard {
                reads_of(p, mk, counts, g, t);
            }
        }
    }
    for b in p.inner_blocks(e) {
        reads_in(p, mk, counts, b, t);
    }
}

/// What a `for` reads as it goes: a list's items, or a map's entries.
fn each_keys(p: &Program, mk: &Sent, list: TExprId) -> Vec<ShowKey> {
    // Nothing changes what a pattern's matches hold.
    if p.walks_matches(list) {
        return Vec::new();
    }
    known(p, mk, table_key(p, list))
}

fn is_table(p: &Program, e: TExprId) -> bool {
    let ty = p.types.get(p.expr(e).ty);
    matches!(ty, Ty::List(_) | Ty::Map(..) | Ty::Set(_))
}

/// The key of what is in a list, map or set.
fn table_key(p: &Program, table: TExprId) -> ShowKey {
    let ty = p.expr(table).ty;
    match p.types.get(ty) {
        Ty::Map(..) | Ty::Set(_) => ShowKey::Map(ty),
        _ => ShowKey::List(ty),
    }
}

fn reads_block(p: &Program, mk: &Sent, b: &Block) -> Touch {
    let mut t = Touch::default();
    reads_in(p, mk, &|_, _| true, b, &mut t);
    t
}

fn reads_in(p: &Program, mk: &Sent, counts: Counts, b: &Block, t: &mut Touch) {
    for s in &b.stmts {
        for e in crate::effects::stmt_roots(s) {
            reads_of(p, mk, counts, e, t);
        }
        if let TStmt::Each { list, .. } = s {
            let keys = each_keys(p, mk, *list);
            t.keys.extend(keys.into_iter().filter(|k| counts(k, *list)));
        }
        if let Some(inner) = stmt_block(s) {
            reads_in(p, mk, counts, inner, t);
        }
    }
    if let Some(e) = b.tail {
        reads_of(p, mk, counts, e, t);
    }
}

/// The block a statement holds, but not a declared function's body.
fn stmt_block(s: &TStmt) -> Option<&Block> {
    match s {
        TStmt::While { body, .. }
        | TStmt::Range { body, .. }
        | TStmt::Each { body, .. }
        | TStmt::On { body, .. }
        | TStmt::After { body, .. }
        | TStmt::Spawn { body, .. }
        | TStmt::Client { body, .. }
        | TStmt::Defer { body, .. } => Some(body),
        TStmt::Fn { .. } | TStmt::Let { .. } | TStmt::Expr { .. } | TStmt::Assign { .. } => None,
    }
}

/// The name a chain of fields and items starts at: `stats.coins`,
/// `board[1].name`.
fn root(p: &Program, mut e: TExprId) -> Option<LocalId> {
    loop {
        match &p.expr(e).kind {
            TExprKind::Local(l) => return Some(*l),
            TExprKind::Field(o, _) | TExprKind::Index(o, _) | TExprKind::ListIndex(o, _) => e = *o,
            _ => return None,
        }
    }
}

/// What a write into `target` changes besides its own key: the `var` it is
/// reached from.
fn with_chain(p: &Program, own: Vec<ShowKey>, target: TExprId) -> Vec<ShowKey> {
    let mut out = own;
    if let Some(l) = root(p, target)
        && p.locals[l as usize].mutable
        && p.locals[l as usize].made == Made::No
    {
        out.push(ShowKey::Local(l));
    }
    out
}

/// The keys an assignment changes, and the object it writes into.
fn place_keys(p: &Program, mk: &Sent, place: &Place) -> (Vec<ShowKey>, Option<TExprId>) {
    match place {
        Place::Local(l) => {
            let local = &p.locals[*l as usize];
            let k = (local.made == Made::No).then_some(ShowKey::Local(*l));
            (k.into_iter().collect(), None)
        }
        Place::Field(o, f) => {
            let own = match p.types.get(p.expr(*o).ty) {
                Ty::Struct(s, _) | Ty::Entity(s) => known(p, mk, ShowKey::Field(*s, *f)),
                // An Instance tells itself.
                _ if p.types.class_of(p.expr(*o).ty).is_some() => return (Vec::new(), None),
                _ => Vec::new(),
            };
            (with_chain(p, own, *o), Some(*o))
        }
        Place::Index(m, _) => (with_chain(p, table_keys(p, mk, *m), *m), Some(*m)),
        Place::ListIndex(l, _) => (with_chain(p, table_keys(p, mk, *l), *l), Some(*l)),
    }
}

/// The lists, maps and sets an expression changes: the one it is a change of,
/// and each one a Luau package's code is given.
fn changed(p: &Program, e: TExprId) -> Vec<TExprId> {
    let may = |t: &TExprId| {
        is_table(p, *t) || matches!(p.types.get(p.expr(*t).ty), Ty::Any | Ty::Param(_))
    };
    let tables = |given: &[TExprId]| given.iter().copied().filter(may).collect();
    match &p.expr(e).kind {
        TExprKind::Push(l, _)
        | TExprKind::Clear(l)
        | TExprKind::Retain(l, _)
        | TExprKind::Sort(l, _)
        | TExprKind::ListRemove(l, _)
        | TExprKind::Pop(l)
        | TExprKind::Remove(l, _)
        | TExprKind::SetAdd(l, _) => vec![*l],
        TExprKind::Static(_, args) | TExprKind::Method(_, _, args)
            if crate::effects::in_package(p, e) =>
        {
            tables(args)
        }
        _ => tables(crate::effects::changes_given(p, e).as_slice()),
    }
}

/// The keys a list or map change changes, and the lists or maps.
fn change_keys(p: &Program, mk: &Sent, e: TExprId) -> (Vec<ShowKey>, Vec<TExprId>) {
    let targets = changed(p, e);
    let keys = targets
        .iter()
        .flat_map(|&t| with_chain(p, table_keys(p, mk, t), t))
        .collect();
    (keys, targets)
}

/// What `Ready.reset()` changes: every field of every player's.
fn reset_keys(p: &Program, s: StructId) -> Vec<ShowKey> {
    p.structs[s as usize]
        .fields
        .iter()
        .map(|(f, _, _)| ShowKey::Field(s, *f))
        .collect()
}

/// The keys a life's end sets back: a player struct's `@life` fields.
fn life_keys(p: &Program, s: StructId) -> Vec<ShowKey> {
    p.structs[s as usize]
        .life
        .iter()
        .map(|f| ShowKey::Field(s, *f))
        .collect()
}

/// What an expression itself changes and calls, without what is in it.
fn writes_here(p: &Program, mk: &Sent, e: TExprId, t: &mut Touch) {
    t.keys.extend(change_keys(p, mk, e).0);
    match &p.expr(e).kind {
        TExprKind::Call(f, _) => match p.expr(*f).kind {
            TExprKind::Fn(g) if p.fns[g as usize].remote == Remote::No => {
                t.calls.insert(g);
            }
            // A function given to a named function, `best(bucket, |c| c.weight)`:
            // what it changes is counted where it is given, as a function
            // value written there or a named function given by name.
            TExprKind::Local(l) if mk.params.contains(&l) => {}
            _ => t.other = true,
        },
        // A named function given as a value may be called by whoever gets it.
        TExprKind::Fn(g) if p.fns[*g as usize].remote == Remote::No => {
            t.calls.insert(*g);
        }
        TExprKind::FireAll(..) => t.other = true,
        TExprKind::SetAttr(_, s, i, _) => {
            t.keys.insert(ShowKey::Attr(*s, *i));
        }
        TExprKind::TagAdd(s, _, values) => {
            t.keys.insert(ShowKey::Tagged(*s));
            t.keys
                .extend(values.iter().map(|(i, _)| ShowKey::Attr(*s, *i)));
        }
        TExprKind::TagRemove(s, _) => {
            t.keys.insert(ShowKey::Tagged(*s));
        }
        TExprKind::PlayerReset(s) => t.keys.extend(reset_keys(p, *s)),
        TExprKind::PlayerLifeReset(s, _) => t.keys.extend(life_keys(p, *s)),
        // The list or map each changes is `changed`'s, above.
        TExprKind::Remove(..)
        | TExprKind::Push(..)
        | TExprKind::Clear(_)
        | TExprKind::Retain(..)
        | TExprKind::Sort(..)
        | TExprKind::ListRemove(..)
        | TExprKind::Pop(_)
        | TExprKind::SetAdd(..) => {}
        gives_kinds!() | asks_kinds!() => {}
        TExprKind::NewMap(_)
        | TExprKind::NewSet(_)
        | TExprKind::Field(..)
        | TExprKind::Child(..)
        | TExprKind::AsKidsSure(..)
        | TExprKind::Binary(..)
        | TExprKind::Neg(_)
        | TExprKind::ListIndex(..)
        | TExprKind::Entities(_)
        | TExprKind::Return(_)
        | TExprKind::Break(_)
        | TExprKind::Continue
        | TExprKind::Try(_)
        | TExprKind::TryCall(_)
        | TExprKind::Catch(_)
        | TExprKind::ListFn(..)
        | TExprKind::Error => {}
        // What these change is Roblox's or the runtime's, which no screen
        // follows, or is counted by `changed` or where the function they run
        // is written; what handlers change while they wait, in the handlers.
        TExprKind::Method(..)
        | TExprKind::Static(..)
        | TExprKind::Builtin(..)
        | TExprKind::NewInstance(..)
        | TExprKind::EntityAdd(..)
        | TExprKind::EntityRemove(..)
        | TExprKind::AssetOf(..)
        | TExprKind::Animate(..)
        | TExprKind::SavedTrade(..)
        | TExprKind::SavedSave(..)
        | TExprKind::SavedHold(..)
        | TExprKind::SavedAsk(..)
        | TExprKind::AttrWait(..)
        | TExprKind::AsKidsWait(..)
        | TExprKind::ChildWait(..)
        | TExprKind::EventWait(_)
        | TExprKind::Play(..) => {}
        // Written by this pass itself.
        TExprKind::Follow(..)
        | TExprKind::RowField(..)
        | TExprKind::Given(..)
        | TExprKind::Again(_)
        | TExprKind::Show(_)
        | TExprKind::ShowItem(..)
        | TExprKind::Remake { .. }
        | TExprKind::Dirty(..)
        | TExprKind::Synced(_) => {}
    }
}

fn writes_expr(p: &Program, mk: &Sent, e: TExprId, t: &mut Touch) {
    writes_here(p, mk, e, t);
    for c in p.children(e) {
        writes_expr(p, mk, c, t);
    }
    if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
        for a in arms {
            if let Some(g) = a.guard {
                writes_expr(p, mk, g, t);
            }
        }
    }
    for b in p.inner_blocks(e) {
        writes_in(p, mk, b, t);
    }
}

fn writes_block(p: &Program, mk: &Sent, b: &Block) -> Touch {
    let mut t = Touch::default();
    writes_in(p, mk, b, &mut t);
    t
}

fn writes_in(p: &Program, mk: &Sent, b: &Block, t: &mut Touch) {
    for s in &b.stmts {
        for e in crate::effects::stmt_roots(s) {
            writes_expr(p, mk, e, t);
        }
        if let TStmt::Assign { place, .. } = s {
            t.keys.extend(place_keys(p, mk, place).0);
        }
        if let Some(inner) = stmt_block(s) {
            writes_in(p, mk, inner, t);
        }
    }
    if let Some(e) = b.tail {
        writes_expr(p, mk, e, t);
    }
}

fn has_await(p: &Program, e: TExprId) -> bool {
    let mut found = false;
    p.each_expr(e, &mut |x| {
        if matches!(p.expr(x).kind, TExprKind::Await(_)) {
            found = true;
        }
    });
    found
}

fn closure_body(p: &Program, f: TExprId) -> Option<&Block> {
    match &p.expr(f).kind {
        TExprKind::Closure { body, .. } => Some(body),
        _ => None,
    }
}

/// The expressions a remade block's head reads: a `for`'s list or range, an
/// `if`'s conditions, a `match`'s value and guards.
fn remake_heads(p: &Program, body: TExprId) -> Vec<TExprId> {
    let Some(b) = closure_body(p, body) else {
        return Vec::new();
    };
    if b.stmts.len() != 1 || b.tail.is_some() {
        return Vec::new();
    }
    fn if_heads(p: &Program, e: TExprId, out: &mut Vec<TExprId>) {
        match &p.expr(e).kind {
            TExprKind::If { cond, els, .. } => {
                out.push(*cond);
                if let Some(b) = els {
                    for s in &b.stmts {
                        if let TStmt::Expr { expr, .. } = s {
                            if_heads(p, *expr, out);
                        }
                    }
                    if let Some(t) = b.tail {
                        if_heads(p, t, out);
                    }
                }
            }
            TExprKind::Match { scrutinee, arms } => {
                out.push(*scrutinee);
                for a in arms {
                    out.extend(a.guard);
                    for pat in &a.pats {
                        if let Pattern::Value(v) = pat {
                            out.push(*v);
                        }
                    }
                }
            }
            _ => {}
        }
    }
    let mut out = Vec::new();
    match &b.stmts[0] {
        TStmt::Each { list, .. } => out.push(*list),
        TStmt::Range { from, to, .. } => out.extend([*from, *to]),
        TStmt::Expr { expr, .. } => if_heads(p, *expr, &mut out),
        _ => {}
    }
    out
}

/// A `return`, `break` or `continue` that would leave a remade block, with
/// `loops` loops of its own around it.
fn jump_out(p: &Program, b: &Block, loops: u32) -> Option<Span> {
    for s in &b.stmts {
        for e in crate::effects::stmt_roots(s) {
            if let Some(at) = jump_from(p, e, loops) {
                return Some(at);
            }
        }
        let found = match s {
            TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
                jump_out(p, body, loops + 1)
            }
            _ => None,
        };
        if found.is_some() {
            return found;
        }
    }
    b.tail.and_then(|t| jump_from(p, t, loops))
}

/// `jump_out` in one expression.
fn jump_from(p: &Program, e: TExprId, loops: u32) -> Option<Span> {
    let x = p.expr(e);
    // A block among children is written in place, unless it follows
    // something, and then it is checked as a block of its own too.
    if let TExprKind::Remake { body, .. } = &x.kind {
        return closure_body(p, *body).and_then(|b| jump_out(p, b, loops));
    }
    match &x.kind {
        TExprKind::Return(_) | TExprKind::Try(_) | TExprKind::TryCall(_) => {
            return Some(x.span);
        }
        TExprKind::Break(_) | TExprKind::Continue if loops == 0 => return Some(x.span),
        TExprKind::Closure { .. } => return None,
        _ => {}
    }
    for c in p.children(e) {
        if let Some(s) = jump_from(p, c, loops) {
            return Some(s);
        }
    }
    for b in p.inner_blocks(e) {
        if let Some(s) = jump_out(p, b, loops) {
            return Some(s);
        }
    }
    None
}

/// The blocks that run only on a client: `client { }` and client functions,
/// with the blocks inside them. A story is left out: it sets what its
/// screen shows, made up for it.
fn client_blocks(p: &Program) -> Vec<&Block> {
    let mut roots: Vec<&Block> = Vec::new();
    for s in &p.body.stmts {
        if let TStmt::Client { body, .. } = s {
            roots.push(body);
        }
    }
    for (i, f) in p.fns.iter().enumerate() {
        if f.side == Side::Client && !p.stories.contains(&(i as FnId)) {
            roots.push(&f.body);
        }
    }
    let mut out = Vec::new();
    for r in roots {
        out.extend(crate::effects::blocks_within(p, r));
    }
    out
}

/// Calls `f` with what each change in a block's own lines writes into: the
/// object an assignment's place is in, or the list or map changed.
fn each_write(p: &Program, b: &Block, f: &mut dyn FnMut(TExprId, Span)) {
    for s in &b.stmts {
        match s {
            TStmt::Assign { place, span, .. } => match place {
                Place::Local(_) => {}
                Place::Field(o, _) | Place::Index(o, _) | Place::ListIndex(o, _) => f(*o, *span),
            },
            TStmt::Expr { expr, span } => {
                for target in changed(p, *expr) {
                    f(target, *span);
                }
            }
            _ => {}
        }
    }
}

/// The struct, of those `pick` takes, that a write into `e` changes: the
/// first along `e`'s chain of fields and items whose type is one.
fn saved_root(p: &Program, mut e: TExprId, pick: impl Fn(StructId) -> bool) -> Option<StructId> {
    loop {
        if let Ty::Struct(s, _) = p.types.get(p.expr(e).ty)
            && pick(*s)
        {
            return Some(*s);
        }
        match &p.expr(e).kind {
            TExprKind::Field(o, _) | TExprKind::Index(o, _) | TExprKind::ListIndex(o, _) => e = *o,
            _ => return None,
        }
    }
}

/// Puts a `Show` after each change something follows, and a `Dirty` after
/// each change to a mirrored struct.
/// `list[i].field = value`, with a named list, an index that is a name or a
/// number, and a value that calls and changes nothing: after it, `list[i]` is
/// the item that changed.
fn one_item(p: &Program, s: &TStmt) -> Option<(TExprId, TExprId, Name)> {
    let TStmt::Assign {
        place: Place::Field(o, field),
        value,
        ..
    } = s
    else {
        return None;
    };
    let TExprKind::ListIndex(list, index) = p.expr(*o).kind else {
        return None;
    };
    let named = matches!(p.expr(list).kind, TExprKind::Local(_))
        && matches!(
            p.expr(index).kind,
            TExprKind::Local(_) | TExprKind::Number(_)
        );
    let mut quiet = true;
    p.each_expr(*value, &mut |x| {
        quiet &= matches!(
            p.expr(x).kind,
            TExprKind::Number(_)
                | TExprKind::String(_)
                | TExprKind::Bool(_)
                | TExprKind::Nil
                | TExprKind::Local(_)
                | TExprKind::Binary(..)
                | TExprKind::Neg(_)
                | TExprKind::Not(_)
                | TExprKind::Field(..)
                | TExprKind::Index(..)
                | TExprKind::ListIndex(..)
                | TExprKind::ListLen(_)
                | TExprKind::IsCase(..)
                | TExprKind::Interp(_)
        );
    });
    (named && quiet).then_some((list, index, *field))
}

struct Mark<'a> {
    index: &'a HashMap<ShowKey, u32>,
    held: &'a [(StructId, BTreeSet<ShowKey>)],
    synced: &'a [(LocalId, BTreeSet<ShowKey>)],
    mk: &'a Sent,
    /// Each set a kept row joins, with each field its rows set by themselves.
    patch_fields: &'a HashSet<(u32, Name)>,
    /// The `var`s a statement, loop or last line changes through another
    /// name, by [`held::id_of`].
    told: &'a HashMap<TExprId, Vec<u32>>,
}

/// What some code changes that a screen follows or a client is sent.
#[derive(Default)]
struct Changed {
    keys: Vec<ShowKey>,
    /// The object, list or map changed, when it is only one.
    target: Option<TExprId>,
    /// The sets of what follows a `var` changed through another name.
    told: Vec<u32>,
}

impl Mark<'_> {
    fn block(&mut self, p: &mut Program, b: &mut Block) {
        let stmts = std::mem::take(&mut b.stmts);
        let mut out = Vec::with_capacity(stmts.len());
        for mut s in stmts {
            match &mut s {
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. }
                | TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } => self.block(p, body),
                _ => {}
            }
            let told = held::id_of(&s).and_then(|e| self.told.get(&e));
            let mut told = told.cloned().unwrap_or_default();
            let span = s.span();
            // The part a statement works out first, and what follows its
            // changes, before the rest leaves or waits.
            match &mut s {
                TStmt::Let { value, .. }
                | TStmt::Assign {
                    place: Place::Local(_),
                    value,
                    ..
                } => self.first(p, value, &mut told, &mut out),
                TStmt::Expr { expr, .. } => self.first(p, expr, &mut told, &mut out),
                TStmt::Each { list, .. } => self.kept(p, list, Vec::new(), &mut out),
                TStmt::Range { from, to, .. } => {
                    self.kept(p, from, Vec::new(), &mut out);
                    self.kept(p, to, Vec::new(), &mut out);
                }
                TStmt::While { cond, body, .. } => {
                    let mut c = self.nested(p, *cond);
                    c.told = told.clone();
                    if self.any(&c) && (jump_out(p, body, 1).is_some() || waits(p, body)) {
                        let mut first = Vec::new();
                        self.tell(p, &c, None, span, &mut first);
                        body.stmts.splice(0..0, first);
                    }
                }
                _ => {}
            }
            let mut c = Changed::default();
            for e in crate::effects::stmt_roots(&s) {
                c.add(self.nested(p, e));
            }
            match &s {
                TStmt::Assign { place, .. } => {
                    let (keys, target) = place_keys(p, self.mk, place);
                    let first = c.keys.is_empty();
                    c.keys.extend(keys);
                    c.target = target.filter(|_| first);
                }
                TStmt::Expr { expr, .. } => match p.expr(*expr).kind {
                    TExprKind::PlayerReset(sid) => c.keys.extend(reset_keys(p, sid)),
                    // One player's: the record is the one that changed.
                    TExprKind::PlayerLifeReset(sid, record) => {
                        c.keys.extend(life_keys(p, sid));
                        c.target = Some(record);
                    }
                    _ => {}
                },
                _ => {}
            }
            c.told = told;
            let item = one_item(p, &s);
            out.push(s);
            self.tell(p, &c, item, span, &mut out);
        }
        // A last line that gives the block's value: the value, what follows
        // the change, then the value given.
        if let Some(mut t) = b.tail {
            let mut told = self.told.get(&t).cloned().unwrap_or_default();
            self.first(p, &mut t, &mut told, &mut out);
            b.tail = Some(t);
            let mut c = self.nested(p, t);
            c.told = told;
            if self.any(&c) {
                let span = p.expr(t).span;
                b.tail = kept_value(p, t, &mut out);
                self.tell(p, &c, None, span, &mut out);
            }
        }
        b.stmts = out;
    }

    /// What an expression changes itself, as it is worked out: all but what
    /// the lines of its blocks change, which are told there.
    fn nested(&self, p: &Program, e: TExprId) -> Changed {
        let mut c = Changed::default();
        let (keys, targets) = change_keys(p, self.mk, e);
        c.keys = keys;
        c.target = <[TExprId; 1]>::try_from(targets).ok().map(|[t]| t);
        if let TExprKind::Closure { .. } = p.expr(e).kind {
            return c;
        }
        for x in p.children(e) {
            c.add(self.nested(p, x));
        }
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            for g in arms.iter().filter_map(|a| a.guard) {
                c.add(self.nested(p, g));
            }
        }
        c
    }

    /// Whether anything follows what changes.
    fn any(&self, c: &Changed) -> bool {
        !c.told.is_empty()
            || c.keys.iter().any(|k| {
                self.index.contains_key(k)
                    || self.held.iter().any(|(_, held)| held.contains(k))
                    || self.synced.iter().any(|(_, held)| held.contains(k))
            })
    }

    /// `if list.pop() == nil { return }`, `next(list.pop()) ?? return`, and
    /// `return list.pop()`: what is worked out first is, on a line of its
    /// own, and what follows its changes, before the rest leaves or waits.
    fn first(&self, p: &mut Program, e: &mut TExprId, told: &mut Vec<u32>, out: &mut Vec<TStmt>) {
        if !leaves(p, *e) || !self.any(&self.nested(p, *e)) && told.is_empty() {
            return;
        }
        let kind = p.expr(*e).kind.clone();
        let mut kind = match kind {
            TExprKind::Return(None) => return,
            kind => kind,
        };
        match &mut kind {
            TExprKind::If { cond: v, .. }
            | TExprKind::Match { scrutinee: v, .. }
            | TExprKind::Coalesce(v, _)
            | TExprKind::OrElse(v, _)
            | TExprKind::Try(v) => {
                self.first(p, v, told, out);
                self.kept(p, v, std::mem::take(told), out);
            }
            TExprKind::Return(value) => {
                let mut v = value.unwrap();
                self.first(p, &mut v, told, out);
                let mut c = self.nested(p, v);
                c.told = std::mem::take(told);
                if self.any(&c) {
                    let span = p.expr(v).span;
                    *value = kept_value(p, v, out);
                    self.tell(p, &c, None, span, out);
                } else {
                    *value = Some(v);
                }
            }
            _ => return,
        }
        p.exprs[*e as usize].kind = kind;
    }

    /// Works `e` out on a line of its own, when something follows what it
    /// changes, and what follows that after it.
    fn kept(&self, p: &mut Program, e: &mut TExprId, told: Vec<u32>, out: &mut Vec<TStmt>) {
        let mut c = self.nested(p, *e);
        c.told = told;
        if !self.any(&c) {
            return;
        }
        let span = p.expr(*e).span;
        if let Some(v) = kept_value(p, *e, out) {
            *e = v;
        }
        self.tell(p, &c, None, span, out);
    }

    /// Runs what follows a change, and says what to send, after the last
    /// statement of `out`. `item`: the list item it sets a field of.
    fn tell(
        &self,
        p: &mut Program,
        c: &Changed,
        item: Option<(TExprId, TExprId, Name)>,
        span: Span,
        out: &mut Vec<TStmt>,
    ) {
        let mut shows: Vec<u32> = Vec::new();
        for i in c
            .keys
            .iter()
            .filter_map(|k| self.index.get(k))
            .chain(&c.told)
        {
            if !shows.contains(i) {
                shows.push(*i);
            }
        }
        if !shows.is_empty() {
            // `first = top` then `last = bottom`: one show after both, so
            // nothing that follows them is made with one new and one old.
            // Only when the second's value can't see the screen.
            let n = out.len();
            if n >= 2
                && let TStmt::Assign {
                    place: Place::Local(_),
                    value,
                    ..
                } = &out[n - 1]
                && !p.has_effects(*value)
                && let TStmt::Expr { expr: prev, .. } = &out[n - 2]
                && let TExprKind::Show(before) = &p.expr(*prev).kind
            {
                let mut all = before.clone();
                all.extend(shows);
                all.sort();
                all.dedup();
                shows = all;
                out.remove(n - 2);
            }
            let kind = match item {
                Some((list, index, field))
                    if shows
                        .iter()
                        .any(|&i| self.patch_fields.contains(&(i, field))) =>
                {
                    let (lt, it) = (p.expr(list).ty, p.expr(index).ty);
                    let (lk, ik) = (p.expr(list).kind.clone(), p.expr(index).kind.clone());
                    let list = p.add(lk, lt, span);
                    let index = p.add(ik, it, span);
                    TExprKind::ShowItem(shows, list, index, field)
                }
                _ => TExprKind::Show(shows),
            };
            let e = p.add(kind, crate::types::UNIT, span);
            out.push(TStmt::Expr { expr: e, span });
        }
        for (s, held) in self.held {
            if !c.keys.iter().any(|k| held.contains(k)) {
                continue;
            }
            let root = c.target.and_then(|t| {
                let mut e = t;
                loop {
                    if let Ty::Struct(r, _) = p.types.get(p.expr(e).ty)
                        && r == s
                    {
                        return Some(e);
                    }
                    match &p.expr(e).kind {
                        TExprKind::Field(o, _)
                        | TExprKind::Index(o, _)
                        | TExprKind::ListIndex(o, _) => e = *o,
                        _ => return None,
                    }
                }
            });
            // The record itself when a name holds it; else every record
            // of the kind.
            let record = root.and_then(|r| match p.expr(r).kind {
                TExprKind::Local(l) => {
                    let ty = p.expr(r).ty;
                    Some(p.add(TExprKind::Local(l), ty, span))
                }
                _ => None,
            });
            let e = p.add(TExprKind::Dirty(*s, record), crate::types::UNIT, span);
            out.push(TStmt::Expr { expr: e, span });
        }
        for (l, held) in self.synced {
            if c.keys.iter().any(|k| held.contains(k)) {
                // `race.left = 29` then `race.leader = name`: one mark
                // after both, when nothing between can stop. It only
                // says to send once the code running now is done.
                let n = out.len();
                if n >= 2
                    && let TStmt::Assign { value, .. } = &out[n - 1]
                    && !p.has_effects(*value)
                    && let TStmt::Expr { expr: prev, .. } = &out[n - 2]
                    && p.expr(*prev).kind == TExprKind::Synced(*l)
                {
                    out.remove(n - 2);
                }
                let e = p.add(TExprKind::Synced(*l), crate::types::UNIT, span);
                out.push(TStmt::Expr { expr: e, span });
            }
        }
    }
}

impl Changed {
    fn add(&mut self, other: Changed) {
        if self.keys.is_empty() {
            self.target = other.target;
        } else if !other.keys.is_empty() {
            self.target = None;
        }
        self.keys.extend(other.keys);
        self.told.extend(other.told);
    }
}

/// Whether working `e` out may leave the lines around it, or wait.
fn leaves(p: &Program, e: TExprId) -> bool {
    let mut wait = false;
    p.walk_expr(e, &mut |at| {
        let At::Expr(x) = at else {
            return !wait;
        };
        wait |= matches!(p.expr(x).kind, TExprKind::Await(_));
        !wait && !matches!(p.expr(x).kind, TExprKind::Closure { .. })
    });
    wait || jump_from(p, e, 0).is_some()
}

/// Whether a block waits.
fn waits(p: &Program, b: &Block) -> bool {
    let mut found = false;
    p.walk_block(b, &mut |at| {
        found |= matches!(at, At::Expr(e) if matches!(p.expr(e).kind, TExprKind::Await(_)));
        !found
    });
    found
}

/// `value`, worked out on a line of its own: the name that holds it, or
/// nothing when it gives nothing.
fn kept_value(p: &mut Program, value: TExprId, out: &mut Vec<TStmt>) -> Option<TExprId> {
    let (ty, span) = (p.expr(value).ty, p.expr(value).span);
    if ty == crate::types::UNIT {
        out.push(TStmt::Expr { expr: value, span });
        return None;
    }
    let local = p.locals.len() as LocalId;
    p.locals.push(Local {
        name: "given".into(),
        ty,
        mutable: false,
        span,
        side: Side::Both,
        made: Made::Read,
    });
    out.push(TStmt::Let { local, value, span });
    Some(p.add(TExprKind::Local(local), ty, span))
}

/// What screens follow through names: each property and remade block with
/// the keys it follows, a function's parameters a screen in it follows, the
/// values given to them that follow something, and the `let`s a screen
/// reads whose values follow something.
struct Through {
    props: Vec<(TExprId, usize, BTreeSet<ShowKey>)>,
    remakes: Vec<(TExprId, BTreeSet<ShowKey>)>,
    /// Each value given to a parameter in `lazy`, with what it follows.
    given: Vec<(TExprId, BTreeSet<ShowKey>)>,
    lazy: HashMap<FnId, Vec<LocalId>>,
    /// Each `let` worked out again, with its value.
    again: HashMap<LocalId, TExprId>,
    /// What reading each name of `lazy` or `again` follows.
    extra: HashMap<LocalId, BTreeSet<ShowKey>>,
    /// Each value in `given` that reaches a block's head, and the function.
    heads: Vec<(TExprId, FnId, BTreeSet<ShowKey>)>,
    warnings: Vec<Diagnostic>,
    /// Each name a property or a block's head reads, or a value given to one.
    read: HashSet<LocalId>,
}

impl Through {
    /// Whether something here follows a key `is` says yes to.
    fn follows(&self, is: impl Fn(&ShowKey) -> bool) -> bool {
        let keys = self.props.iter().map(|(_, _, k)| k);
        let keys = keys.chain(self.remakes.iter().map(|(_, k)| k));
        keys.chain(self.given.iter().map(|(_, k)| k))
            .any(|k| k.iter().any(&is))
    }
}

/// A property or a block's head that calls a function value, `text()` where
/// `text: fn() -> string`, is set once, whatever that function reads; and one
/// in a function value that makes an Instance, `|text| TextLabel(Text: text)`,
/// is set once from what it is given. Only a function with a name of its own
/// is followed through.
fn through_values(
    p: &Program,
    facts: &Facts,
    spots: &[(Spot, Seen)],
    built: &built::Built,
    see: &dyn Fn(TExprId) -> Seen,
    spot_prop: &dyn Fn(Spot) -> String,
) -> Vec<Diagnostic> {
    let warning = |at: Span, message: String, help: String| {
        Diagnostic::warning(crate::lints::Lint::SetOnce, at, message).help(help)
    };
    // Each function value kept in a `let`, and each its parameters.
    let mut kept: HashMap<LocalId, &[LocalId]> = HashMap::default();
    for s in facts.blocks().iter().flat_map(|b| &b.stmts) {
        if let TStmt::Let { local, value, .. } = s
            && let TExprKind::Closure { params, .. } = &p.expr(*value).kind
            && !p.locals[*local as usize].mutable
        {
            kept.insert(*local, params);
        }
    }
    let mut out = Vec::new();
    // Each name a property or a head reads, with which.
    let mut read: HashMap<LocalId, String> = HashMap::default();
    for (spot, _) in spots {
        if matches!(spot, Spot::Prop(e, _) | Spot::Remake(e) if built.has(*e)) {
            continue;
        }
        let values = match *spot {
            Spot::Prop(e, j) => match &p.expr(e).kind {
                TExprKind::NewInstance(_, list) => vec![list[j].1],
                _ => Vec::new(),
            },
            Spot::Remake(e) => match &p.expr(e).kind {
                TExprKind::Remake { body, .. } => remake_heads(p, *body),
                _ => Vec::new(),
            },
        };
        let mut called = Vec::new();
        for v in values {
            p.each_expr(v, &mut |x| match p.expr(x).kind {
                TExprKind::Local(l) => {
                    read.entry(l).or_insert_with(|| spot_prop(*spot));
                }
                TExprKind::Call(f, _) => {
                    if let TExprKind::Local(l) = p.expr(f).kind {
                        called.push((x, l));
                    }
                }
                _ => {}
            });
        }
        for (call, l) in called {
            let ty = p.locals[l as usize].ty;
            let keys = p.exprs.iter().enumerate().find_map(|(i, x)| {
                let function = matches!(x.kind, TExprKind::Closure { .. } | TExprKind::Fn(_));
                if x.ty != ty || !function {
                    return None;
                }
                let keys = see(i as TExprId).keys;
                (!keys.is_empty()).then_some(keys)
            });
            if let Some(keys) = keys {
                let name = &p.locals[l as usize].name;
                let help = if kept.contains_key(&l) {
                    format!(
                        "make `{name}` a function of the file, outside this one: a screen follows what that reads"
                    )
                } else {
                    format!(
                        "take the value itself as `{name}`, not a function that works it out, in a function of the file: a screen in that follows what it is given"
                    )
                };
                out.push(warning(
                    p.expr(call).span,
                    format!(
                        "{} calls `{name}`, a function value, so it is set once and won't follow {}",
                        spot_prop(*spot),
                        names(p, &keys)
                    ),
                    help,
                ));
            }
        }
    }
    for x in &p.exprs {
        let TExprKind::Call(f, args) = &x.kind else {
            continue;
        };
        let TExprKind::Local(l) = p.expr(*f).kind else {
            continue;
        };
        for (param, &a) in kept.get(&l).into_iter().flat_map(|k| k.iter()).zip(args) {
            let keys = see(a).keys;
            if let Some(prop) = read.get(param)
                && !keys.is_empty()
            {
                let name = &p.locals[l as usize].name;
                out.push(warning(
                    p.expr(a).span,
                    format!(
                        "`{name}` is a function value, so {prop} in it is set once and won't follow {}",
                        names(p, &keys)
                    ),
                    format!("make `{name}` a function of the file, outside this one: a screen in that follows what it is given"),
                ));
            }
        }
    }
    out
}

/// What an expression reads that a screen can follow: the keys some code
/// changes, through the functions it calls, and each parameter and `let` it
/// reads by name, where.
#[derive(Default, Clone)]
struct Seen {
    keys: BTreeSet<ShowKey>,
    names: Vec<(LocalId, Span)>,
}

/// Where a screen works a value out again: a property, or a remade block's
/// head.
#[derive(Clone, Copy)]
enum Spot {
    Prop(TExprId, usize),
    Remake(TExprId),
}

/// A property or a block's head follows what a `let` it reads was worked out
/// from, and what a function's parameter was given: `label("{round}")` sets
/// the label's text again when `round` changes. The `let` is worked out
/// again where the screen reads it, and the call gives its value with a
/// function that works it out again and what it follows.
fn through(
    facts: &Facts,
    mk: &Sent,
    written: &BTreeSet<ShowKey>,
    fn_reads: &[Arc<Touch>],
    fn_writes: &[Arc<Touch>],
    built: &built::Built,
    lets: &HashMap<LocalId, TExprId>,
) -> Through {
    let p = facts.p;
    // Every parameter, by its function and place.
    let mut param_of: HashMap<LocalId, (FnId, usize)> = HashMap::default();
    for (f, func) in p.fns.iter().enumerate() {
        for (i, &l) in func.params.iter().enumerate() {
            param_of.insert(l, (f as FnId, i));
        }
    }
    // The functions that make an Instance, themselves or through a call.
    let (mut makes_one, mut named) = (Vec::new(), Vec::new());
    for func in &p.fns {
        let (mut makes, mut fns) = (false, Vec::new());
        p.each_expr_in_block(&func.body, &mut |x| match &p.expr(x).kind {
            TExprKind::NewInstance(..) | TExprKind::Remake { .. } => makes = true,
            TExprKind::Fn(g) => fns.push(*g as usize),
            _ => {}
        });
        makes_one.push(makes);
        named.push(fns);
    }
    let makes_fn = reaching(&named, |f| makes_one[f]);
    // Whether working a value out makes an Instance: what it makes follows
    // what it reads itself.
    let makes = |e: TExprId| -> bool {
        let mut found = false;
        p.each_expr(e, &mut |x| {
            found |= match &p.expr(x).kind {
                TExprKind::NewInstance(..) | TExprKind::Remake { .. } => true,
                TExprKind::Fn(g) => makes_fn[*g as usize],
                _ => false,
            };
        });
        found
    };
    // A function that gives an Instance: a part of a screen.
    let screen_fn = |f: FnId| holds_instance(p, p.fns[f as usize].ret);
    // A parameter its calls can give again: a screen function's, not a
    // remote's, an event's or a test's, nor one that takes many values, a
    // life, a function or a thing.
    let can_give = |l: LocalId| -> bool {
        let Some(&(f, i)) = param_of.get(&l) else {
            return false;
        };
        let func = &p.fns[f as usize];
        let last = i + 1 == func.params.len();
        screen_fn(f)
            && func.remote == Remote::No
            && func.ruling.is_none()
            && !func.event
            && !func.tests()
            && !(func.many && last)
            && !(func.until && last)
            && !matches!(
                p.types.get(p.locals[l as usize].ty),
                Ty::Fn(..) | Ty::Block(_) | Ty::Entity(_)
            )
    };
    // A `Moment` is a moment kept: `let opened = Moment.now()` stays when
    // it was opened.
    let kept = |e: TExprId, keys: &mut BTreeSet<ShowKey>| {
        if matches!(p.types.get(p.expr(e).ty), Ty::Moment) {
            keys.remove(&ShowKey::Clock);
        }
    };
    let see = |e: TExprId| -> Seen {
        let mut t = Touch::default();
        reads_expr(p, mk, e, &mut t);
        let t = resolve(&t, fn_reads);
        let keys = t.keys.into_iter().filter(|k| changes(written, k)).collect();
        let mut names = Vec::new();
        p.each_expr(e, &mut |x| {
            if let TExprKind::Local(l) = p.expr(x).kind {
                names.push((l, p.expr(x).span));
            }
        });
        let own = crate::share::declared_in_expr(p, e);
        names.retain(|(l, _)| !own.contains(l));
        Seen { keys, names }
    };
    // A value worked out again and again changes nothing, can't wait, can't
    // leave the lines around it, and makes nothing.
    let pure = |e: TExprId| -> bool {
        let mut t = Touch::default();
        writes_expr(p, mk, e, &mut t);
        let t = resolve(&t, fn_writes);
        let block = Block {
            stmts: Vec::new(),
            tail: Some(e),
        };
        t.keys.is_empty()
            && !t.other
            && !has_await(p, e)
            && jump_out(p, &block, 0).is_none()
            && !makes(e)
    };
    // A `let` that can be worked out again where a screen reads it, `true`;
    // one that can't, as it changes something, `false`. One that makes an
    // Instance or holds a function is neither: it is never worked out again,
    // and nothing warns.
    let mut able: HashMap<LocalId, bool> = HashMap::default();
    let mut let_seen: HashMap<LocalId, Seen> = HashMap::default();
    for (&l, &v) in lets {
        let mut s = see(v);
        kept(v, &mut s.keys);
        let_seen.insert(l, s);
        if makes(v)
            || matches!(
                p.types.get(p.locals[l as usize].ty),
                Ty::Fn(..) | Ty::Block(_)
            )
        {
            continue;
        }
        able.insert(l, pure(v) && !mk.lets.contains(&l));
    }

    // What is built in the world stays as it was built.
    let see_built = |values: &[TExprId]| -> Seen {
        let keys = values.iter().flat_map(|&v| built.reads(v));
        Seen {
            keys: keys.filter(|k| changes(written, k)).collect(),
            names: Vec::new(),
        }
    };
    let see_heads = |e: TExprId, body: TExprId| -> Seen {
        let heads = remake_heads(p, body);
        if built.has(e) {
            return see_built(&heads);
        }
        let mut s = Seen::default();
        for h in heads {
            let h = see(h);
            s.keys.extend(h.keys);
            s.names.extend(h.names);
        }
        s
    };
    // An entity that a block's head names is the one it named while the block
    // stays, and what is in it changes: what reads it follows the head.
    let mut ones: HashSet<LocalId> = HashSet::default();
    for (i, x) in p.exprs.iter().enumerate() {
        let id = i as TExprId;
        if let TExprKind::Remake { body, .. } = x.kind {
            for l in parts::entities(p, id) {
                let s = see_heads(id, body);
                let_seen.insert(l, s);
                able.insert(l, true);
                ones.insert(l);
            }
        }
    }

    // Each place a screen works a value out again, with what it reads.
    let mut spots: Vec<(Spot, Seen)> = Vec::new();
    for i in 0..p.exprs.len() {
        let id = i as TExprId;
        match &p.exprs[i].kind {
            TExprKind::NewInstance(_, list) => {
                for (j, (name, v)) in list.iter().enumerate() {
                    if name == "Parent" && matches!(p.expr(*v).kind, TExprKind::Local(_)) {
                        continue;
                    }
                    if built.has(id) {
                        spots.push((Spot::Prop(id, j), see_built(&[*v])));
                        continue;
                    }
                    if name == "Parent" {
                        // What an Instance goes in follows what it reads
                        // itself, never through a name.
                        let mut s = see(*v);
                        s.names.clear();
                        spots.push((Spot::Prop(id, j), s));
                        continue;
                    }
                    let mut s = see(*v);
                    let keeps = |l: LocalId| mk.lets.contains(&l) && built.keeps(id, l);
                    s.keys
                        .retain(|k| !matches!(k, ShowKey::Local(l) if keeps(*l)));
                    s.names.retain(|&(l, _)| {
                        !built.keeps(id, l) || lets.contains_key(&l) || param_of.contains_key(&l)
                    });
                    spots.push((Spot::Prop(id, j), s));
                }
            }
            TExprKind::Remake { body, .. } => {
                spots.push((Spot::Remake(id), see_heads(id, *body)));
            }
            _ => {}
        }
    }
    // Each call of a named function, with its values.
    let mut calls: Vec<(FnId, Vec<TExprId>)> = Vec::new();
    for x in &p.exprs {
        if let TExprKind::Call(c, args) = &x.kind
            && let TExprKind::Fn(g) = p.expr(*c).kind
            && p.fns[g as usize].remote == Remote::No
            && !p.fns[g as usize].event
        {
            calls.push((g, args.clone()));
        }
    }
    // What a value given reads, and whether it is pure: asked of the few that
    // a screen reads.
    let args_seen: RefCell<HashMap<TExprId, Rc<Seen>>> = RefCell::default();
    let arg_seen = |a: TExprId| -> Rc<Seen> {
        let mut all = args_seen.borrow_mut();
        let seen = all.entry(a).or_insert_with(|| {
            let mut s = see(a);
            kept(a, &mut s.keys);
            Rc::new(s)
        });
        seen.clone()
    };
    let pure_args: RefCell<HashMap<TExprId, bool>> = RefCell::default();
    let pure_arg = |a: TExprId| *pure_args.borrow_mut().entry(a).or_insert_with(|| pure(a));

    // The parameters a screen reads, through `let`s and calls, each with a
    // property that reads it, for a warning.
    fn params_in(
        s: &Seen,
        let_seen: &HashMap<LocalId, Seen>,
        param_of: &HashMap<LocalId, (FnId, usize)>,
        out: &mut Vec<LocalId>,
        seen: &mut HashSet<LocalId>,
    ) {
        for &(l, _) in &s.names {
            if !seen.insert(l) {
                continue;
            }
            if param_of.contains_key(&l) {
                out.push(l);
            } else if let Some(inner) = let_seen.get(&l) {
                params_in(inner, let_seen, param_of, out, seen);
            }
        }
    }
    let spot_prop = |spot: Spot| -> String {
        match spot {
            Spot::Prop(e, j) => match &p.expr(e).kind {
                TExprKind::NewInstance(_, list) => format!("`{}`", list[j].0),
                _ => "a property".into(),
            },
            _ => "a block's head".into(),
        }
    };
    let reach = |heads: bool| -> HashMap<LocalId, String> {
        let mut reached: HashMap<LocalId, String> = HashMap::default();
        for (spot, s) in &spots {
            if heads && !matches!(spot, Spot::Remake(_)) {
                continue;
            }
            let mut ps = Vec::new();
            params_in(s, &let_seen, &param_of, &mut ps, &mut HashSet::default());
            for l in ps {
                reached.entry(l).or_insert_with(|| spot_prop(*spot));
            }
        }
        loop {
            let mut more = false;
            for (g, args) in &calls {
                for (&y, &a) in p.fns[*g as usize].params.iter().zip(args) {
                    let Some(prop) = reached.get(&y).cloned() else {
                        continue;
                    };
                    let mut ps = Vec::new();
                    params_in(
                        &arg_seen(a),
                        &let_seen,
                        &param_of,
                        &mut ps,
                        &mut HashSet::default(),
                    );
                    for l in ps {
                        if let std::collections::hash_map::Entry::Vacant(v) = reached.entry(l) {
                            v.insert(prop.clone());
                            more = true;
                        }
                    }
                }
            }
            if !more {
                break;
            }
        }
        reached
    };
    let reached = reach(false);
    let heads = reach(true);

    // What reading a name follows: a parameter given again, its `Given`; a
    // `let` that can be worked out again, what its value follows.
    fn full(
        s: &Seen,
        lazy: &HashSet<LocalId>,
        let_seen: &HashMap<LocalId, Seen>,
        able: &HashMap<LocalId, bool>,
        memo: &mut HashMap<LocalId, BTreeSet<ShowKey>>,
    ) -> BTreeSet<ShowKey> {
        let mut out = s.keys.clone();
        for &(l, _) in &s.names {
            if lazy.contains(&l) {
                out.insert(ShowKey::Given(l));
            } else if able.get(&l) == Some(&true) {
                out.extend(let_full(l, lazy, let_seen, able, memo));
            }
        }
        out
    }
    fn let_full(
        l: LocalId,
        lazy: &HashSet<LocalId>,
        let_seen: &HashMap<LocalId, Seen>,
        able: &HashMap<LocalId, bool>,
        memo: &mut HashMap<LocalId, BTreeSet<ShowKey>>,
    ) -> BTreeSet<ShowKey> {
        if let Some(k) = memo.get(&l) {
            return k.clone();
        }
        // A `let` read inside its own value never is; this only ends a walk.
        memo.insert(l, BTreeSet::new());
        let k = full(&let_seen[&l], lazy, let_seen, able, memo);
        memo.insert(l, k.clone());
        k
    }
    let mut lazy: HashSet<LocalId> = HashSet::default();
    loop {
        let mut memo = HashMap::default();
        let mut more = false;
        for (g, args) in &calls {
            for (&y, &a) in p.fns[*g as usize].params.iter().zip(args) {
                if lazy.contains(&y) || !reached.contains_key(&y) || !can_give(y) || !pure_arg(a) {
                    continue;
                }
                if !full(&arg_seen(a), &lazy, &let_seen, &able, &mut memo).is_empty() {
                    lazy.insert(y);
                    more = true;
                }
            }
        }
        if !more {
            break;
        }
    }

    let mut memo = HashMap::default();
    let mut out = Through {
        props: Vec::new(),
        remakes: Vec::new(),
        given: Vec::new(),
        lazy: HashMap::default(),
        again: HashMap::default(),
        extra: HashMap::default(),
        warnings: Vec::new(),
        heads: Vec::new(),
        read: HashSet::default(),
    };
    // The `let`s worked out again: those a screen reads whose values follow
    // something, and those their values read.
    let mut needed: Vec<LocalId> = Vec::new();
    let mut want = |s: &Seen, memo: &mut HashMap<LocalId, BTreeSet<ShowKey>>| {
        for &(l, _) in &s.names {
            if able.get(&l) == Some(&true)
                && !ones.contains(&l)
                && !let_full(l, &lazy, &let_seen, &able, memo).is_empty()
            {
                needed.push(l);
            }
        }
    };
    // What a `let` that can't be worked out again would have followed: a
    // screen that reads it is set once.
    let would = |l: LocalId, memo: &mut HashMap<LocalId, BTreeSet<ShowKey>>| {
        let mut all = able.clone();
        all.insert(l, true);
        let mut m = memo.clone();
        m.remove(&l);
        let_full(l, &lazy, &let_seen, &all, &mut m)
    };
    let mut warnings: Vec<Diagnostic> = Vec::new();
    warnings.extend(through_values(p, facts, &spots, built, &see, &spot_prop));
    for (spot, s) in &spots {
        let mut keys = full(s, &lazy, &let_seen, &able, &mut memo);
        let value = match *spot {
            Spot::Prop(e, j) => match &p.expr(e).kind {
                TExprKind::NewInstance(_, list) => Some(list[j].1),
                _ => None,
            },
            _ => None,
        };
        // A property whose value changes something follows only what it
        // reads itself, as before: an error says why it can't follow that.
        if value.is_some_and(|v| !pure(v)) {
            keys = s.keys.clone();
        } else {
            want(s, &mut memo);
        }
        for &(l, at) in &s.names {
            if able.get(&l) == Some(&false) && !param_of.contains_key(&l) {
                let k = would(l, &mut memo);
                if !k.is_empty() {
                    let name = &p.locals[l as usize].name;
                    let (why, help) = if mk.lets.contains(&l) {
                        (
                            "made once since code changes what is in it",
                            format!(
                                "read what changes here, not through `{name}`, or set it in `{name}` when it changes"
                            ),
                        )
                    } else {
                        (
                            "worked out once since working it out changes something",
                            format!(
                                "work `{name}` out without changing anything; change things in a handler or function"
                            ),
                        )
                    };
                    let message = format!(
                        "{} reads `{name}`, {why}, so it won't follow {}",
                        spot_prop(*spot),
                        names(p, &k)
                    );
                    let warning =
                        Diagnostic::warning(crate::lints::Lint::SetOnce, at, message).help(help);
                    warnings.push(warning);
                }
            }
        }
        if keys.is_empty() {
            continue;
        }
        match *spot {
            Spot::Prop(e, j) => out.props.push((e, j, keys)),
            Spot::Remake(e) => out.remakes.push((e, keys)),
        }
    }
    for (g, args) in &calls {
        let func = &p.fns[*g as usize];
        if !screen_fn(*g) {
            continue;
        }
        for (&y, &a) in func.params.iter().zip(args) {
            let Some(prop) = reached.get(&y) else {
                continue;
            };
            if makes(a) {
                continue;
            }
            let keys = full(&arg_seen(a), &lazy, &let_seen, &able, &mut memo);
            if keys.is_empty() {
                continue;
            }
            if lazy.contains(&y) && pure_arg(a) {
                want(&arg_seen(a), &mut memo);
                if heads.contains_key(&y) {
                    out.heads.push((a, *g, keys.clone()));
                }
                out.given.push((a, keys));
                continue;
            }
            // The block that names the entity it reads is made again then.
            let mut others = able.clone();
            others.retain(|l, _| !ones.contains(l));
            if !ones.is_empty()
                && full(
                    &arg_seen(a),
                    &lazy,
                    &let_seen,
                    &others,
                    &mut HashMap::default(),
                )
                .is_empty()
            {
                continue;
            }
            let param = &p.locals[y as usize].name;
            let last = p.fns[*g as usize].params.last() == Some(&y);
            let (why, help) = if !pure_arg(a) {
                (
                    "worked out once since working it out changes something".to_string(),
                    "work the value out without changing anything; change things in a handler or function".to_string(),
                )
            } else if func.many && last {
                (
                    "which takes many values and is set once".to_string(),
                    format!("give {prop} its own parameter, or set it here"),
                )
            } else {
                (
                    format!("which `{}` can't be given again", func.name),
                    format!("set {prop} here, where it can follow what it reads"),
                )
            };
            // Many values come as one list: the first that follows something.
            let mut at = p.expr(a).span;
            if let TExprKind::NewList(items) = &p.expr(a).kind
                && let Some(&item) = items
                    .iter()
                    .find(|&&i| !full(&see(i), &lazy, &let_seen, &able, &mut memo).is_empty())
            {
                at = p.expr(item).span;
            }
            warnings.push(
                Diagnostic::warning(
                    crate::lints::Lint::SetOnce,
                    at,
                    format!(
                        "`{}` sets {prop} from `{param}`, {why}, so it won't follow {}",
                        func.name,
                        names(p, &keys)
                    ),
                )
                .help(help),
            );
        }
    }
    let reads = after::Reads {
        keys: &mut |e| {
            let mut s = see(e);
            kept(e, &mut s.keys);
            full(&s, &lazy, &let_seen, &able, &mut memo)
        },
        params: &|e| {
            let mut out = Vec::new();
            params_in(
                &see(e),
                &let_seen,
                &param_of,
                &mut out,
                &mut HashSet::default(),
            );
            out
        },
    };
    warnings.extend(after::warnings(p, facts, built, lets, reads));
    let mut seen_lets: HashSet<LocalId> = HashSet::default();
    while let Some(l) = needed.pop() {
        if !seen_lets.insert(l) {
            continue;
        }
        out.extra
            .insert(l, let_full(l, &lazy, &let_seen, &able, &mut memo));
        for &(inner, _) in &let_seen[&l].names {
            if able.get(&inner) == Some(&true)
                && !ones.contains(&inner)
                && !let_full(inner, &lazy, &let_seen, &able, &mut memo).is_empty()
            {
                needed.push(inner);
            }
        }
    }
    out.again = seen_lets.iter().map(|&l| (l, lets[&l])).collect();
    let mut by_fn: HashMap<FnId, Vec<(usize, LocalId)>> = HashMap::default();
    for &l in &lazy {
        out.extra.insert(l, BTreeSet::from([ShowKey::Given(l)]));
        let (f, i) = param_of[&l];
        by_fn.entry(f).or_default().push((i, l));
    }
    out.lazy = by_fn
        .into_iter()
        .map(|(f, mut ps)| {
            ps.sort();
            (f, ps.into_iter().map(|(_, l)| l).collect())
        })
        .collect();
    let given = calls.iter().flat_map(|(g, args)| {
        let to = p.fns[*g as usize].params.iter().zip(args);
        let to = to.filter(|(y, _)| reached.contains_key(y));
        to.map(|(_, a)| arg_seen(*a))
    });
    let given: Vec<Rc<Seen>> = given.collect();
    let given = given.iter().map(|s| &**s);
    let mut next: Vec<&Seen> = spots.iter().map(|(_, s)| s).chain(given).collect();
    while let Some(s) = next.pop() {
        for &(l, _) in &s.names {
            if out.read.insert(l) {
                next.extend(let_seen.get(&l));
            }
        }
    }
    out.warnings = warnings;
    out
}

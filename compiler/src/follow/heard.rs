//! What a screen reads of Roblox's own Instances: `humanoid.Health`.
//!
//! Roblox and other scripts change these, and most tell: their changed signal
//! comes. Which Instance is read is known only as the value is worked out,
//! `me.Character?.Humanoid.Health`, so each read there says so
//! (`rivet_see(humanoid, "Health").Health`), and what follows listens to
//! exactly what it read last. `roblox/tells.txt` lists the properties that
//! change without a signal, which are worked out again every frame, as the
//! clock is, and those that never change.

use crate::fast::{HashMap, HashSet};
use std::collections::BTreeSet;
use std::sync::OnceLock;

use crate::roblox::{Member, api};
use crate::typed::*;

const TELLS: &str = include_str!("../../roblox/tells.txt");

/// Each class's properties listed in `tells.txt`: `true` for one that changes
/// without its signal, `false` for one that never changes.
fn listed(class: &str, prop: &str) -> Option<bool> {
    static LISTED: OnceLock<HashMap<(&str, &str), bool>> = OnceLock::new();
    let listed = LISTED.get_or_init(|| {
        let mut out = HashMap::default();
        for line in TELLS.lines().filter(|l| !l.starts_with("--")) {
            let mut words = line.split(' ');
            let silent = words.next() == Some("silent");
            if let Some(class) = words.next() {
                out.extend(words.map(|prop| ((class, prop), silent)));
            }
        }
        out
    });
    let api = api();
    let mut at = api.class(class);
    while let Some(c) = at {
        if let Some(&silent) = listed.get(&(api.classes[c].name.as_str(), prop)) {
            return Some(silent);
        }
        at = api.classes[c].superclass;
    }
    None
}

/// The key an Instance's property gives, unless it never changes.
pub(super) fn key(p: &Program, object: TExprId, prop: &str) -> Option<ShowKey> {
    let api = api();
    let class = p.types.class_of(p.expr(object).ty)? as usize;
    let (_, Member::Prop { .. }) = api.member(class, prop)? else {
        return None;
    };
    let name = &api.classes[class].name;
    (api.is_a(class, api.class("Object")?) && listed(name, prop) != Some(false))
        .then(|| ShowKey::Of(name.clone(), prop.into()))
}

/// Whether what a key names changes without telling.
pub(super) fn silent(k: &ShowKey) -> bool {
    matches!(k, ShowKey::Of(class, prop) | ShowKey::Prop(class, prop) if listed(class, prop) == Some(true))
}

/// The sets that follow these keys: what tells is listened to, and with
/// something that doesn't, or that changes many times a frame, all is worked
/// out again every frame.
pub(super) fn sets(keys: &BTreeSet<ShowKey>) -> BTreeSet<ShowKey> {
    let mut out: BTreeSet<ShowKey> = BTreeSet::new();
    for k in keys {
        out.insert(match k {
            ShowKey::Often(_) => ShowKey::Clock,
            k if silent(k) => ShowKey::Clock,
            ShowKey::Of(..) => ShowKey::Heard,
            k => k.clone(),
        });
    }
    if out.contains(&ShowKey::Clock) {
        out.remove(&ShowKey::Heard);
    }
    out
}

/// Has each read of an Instance's property say so, in these values and in
/// the functions they call.
pub(super) fn say(p: &mut Program, roots: Vec<TExprId>) {
    let mut reads: Vec<TExprId> = Vec::new();
    let mut fns: HashSet<FnId> = HashSet::default();
    let mut seen: HashSet<TExprId> = HashSet::default();
    let mut next: Vec<FnId> = Vec::new();
    let mut note = |e: TExprId, next: &mut Vec<FnId>| {
        if !seen.insert(e) {
            return;
        }
        match &p.expr(e).kind {
            TExprKind::Fn(f) => next.push(*f),
            TExprKind::Field(o, prop) if key(p, *o, prop).is_some_and(|k| !silent(&k)) => {
                reads.push(e);
            }
            _ => {}
        }
    };
    for r in roots {
        p.each_expr(r, &mut |e| note(e, &mut next));
    }
    while let Some(f) = next.pop() {
        if fns.insert(f) {
            p.each_expr_in_block(&p.fns[f as usize].body, &mut |e| note(e, &mut next));
        }
    }
    for e in reads {
        let TExprKind::Field(o, prop) = p.expr(e).kind.clone() else {
            continue;
        };
        let (ty, span) = (p.expr(o).ty, p.expr(o).span);
        let name = p.add(
            TExprKind::String(prop.to_string()),
            crate::types::STRING,
            span,
        );
        let said = p.add(
            TExprKind::Static("rivet_see".into(), vec![o, name]),
            ty,
            span,
        );
        p.exprs[e as usize].kind = TExprKind::Field(said, prop);
    }
}

//! Remotes a Luau game makes by hand, written as Rivet's own: a
//! RemoteFunction whose `OnServerInvoke` the server sets to one of its
//! functions is that function as a `server remote fn`, and each client's
//! `InvokeServer` on it, found by its path in the place, is a call of it.
//!
//! ```luau
//! local buyEvent = Instance.new("RemoteFunction")    -- server
//! buyEvent.Name = "BuyItem"
//! buyEvent.Parent = ReplicatedStorage
//! buyEvent.OnServerInvoke = ShopManager.processPurchase
//!
//! local buy = ReplicatedStorage:WaitForChild("BuyItem")   -- client
//! local ok, message = buy:InvokeServer("Speed")
//! ```
//!
//! ```rivet
//! pub server remote fn process_purchase(player: Player, item_id: string) -> (bool, string) { ... }
//!
//! let (ok, message) = await process_purchase("Speed")
//! ```
//!
//! The function's values and results flow to and from each call, so the
//! client's results are typed as the server gives them. A remote whose
//! function is read anywhere else, or whose holder is used for anything but
//! these, stays as Luau wrote it, and the checker names Rivet's form.

use std::collections::{HashMap, HashSet};

use super::infer::{Ty, Types, Unit};
use super::luau::*;
use super::write::{for_each_child_block, for_each_expr, for_each_sub};

/// A RemoteFunction the game makes, or finds, and answers by hand.
#[derive(Debug, Clone)]
pub struct HandRemote {
    /// Its path in the place: `ReplicatedStorage/BuyItem`.
    pub path: Vec<String>,
    /// The unit whose function answers it.
    pub unit: usize,
    /// That function's definition, by its `Func` id, and how it is named.
    pub func_id: u32,
    pub name: FnName,
    /// The variables that hold the remote, on either side: their `local`s
    /// and the properties set on them go.
    pub vars: HashSet<usize>,
    /// The `OnServerInvoke` set, by its target's id.
    pub set: u32,
    /// The units that call it.
    pub callers: HashSet<usize>,
}

/// How the answering function is named in the Luau.
#[derive(Debug, Clone, PartialEq)]
pub enum FnName {
    /// `function M.f(...)`: a field of a module's table.
    Field(usize, String),
    /// `local function f(...)`.
    Var(usize),
}

/// Finds each remote made by hand and links its function to every call.
pub fn link(t: &mut Types, units: &[Unit]) {
    let mut found: Vec<HandRemote> = Vec::new();
    for (u, unit) in units.iter().enumerate() {
        walk_stmts(&unit.chunk.body, &mut |s| {
            let StmtKind::Assign { targets, values } = &s.kind else {
                return;
            };
            if targets.len() != 1 || values.len() != 1 {
                return;
            }
            let ExprKind::Field(obj, field) = &targets[0].kind else {
                return;
            };
            if field != "OnServerInvoke" {
                return;
            }
            let Some((path, holder)) = remote_of(t, units, u, obj) else {
                return;
            };
            let Some((func_id, name)) = answering(t, units, u, &values[0]) else {
                return;
            };
            found.push(HandRemote {
                path,
                unit: u,
                func_id,
                name,
                vars: holder.into_iter().collect(),
                set: targets[0].id,
                callers: HashSet::new(),
            });
        });
    }
    // Two remotes at one path, or one answered twice, stay as written.
    let mut seen: HashMap<Vec<String>, usize> = HashMap::new();
    for r in &found {
        *seen.entry(r.path.clone()).or_default() += 1;
    }
    found.retain(|r| seen[&r.path] == 1);
    if found.is_empty() {
        return;
    }
    // Each client's call, by the remote's path.
    let mut invokes: HashMap<u32, usize> = HashMap::new();
    let mut calls: Vec<(usize, Vec<u32>, u32)> = Vec::new();
    for (u, unit) in units.iter().enumerate() {
        walk_all(&unit.chunk.body, &mut |e| {
            let ExprKind::Method(obj, m, args) = &e.kind else {
                return;
            };
            if m != "InvokeServer" {
                return;
            }
            let Some((path, holder)) = remote_of(t, units, u, obj) else {
                return;
            };
            let Some(r) = found.iter().position(|r| r.path == path) else {
                return;
            };
            invokes.insert(e.id, r);
            found[r].callers.insert(u);
            calls.push((r, args.iter().map(|a| a.id).collect(), e.id));
            if let Some(v) = holder {
                found[r].vars.insert(v);
            }
        });
    }
    // A holder read for anything else keeps its remote as written: what
    // each read of a holder is part of.
    let mut ok = vec![true; found.len()];
    let sets: HashSet<u32> = found.iter().map(|r| r.set).collect();
    for unit in units {
        let mut reads: HashSet<u32> = HashSet::new();
        // A holder's own property sets, and the calls, read it rightly.
        walk_stmts(&unit.chunk.body, &mut |s| {
            if let StmtKind::Assign { targets, .. } = &s.kind
                && let [target] = targets.as_slice()
                && let ExprKind::Field(obj, field) = &target.kind
                && (matches!(field.as_str(), "Name" | "Parent") || sets.contains(&target.id))
            {
                walk_expr_ids(obj, &mut reads);
            }
        });
        walk_all(&unit.chunk.body, &mut |e| {
            if invokes.contains_key(&e.id)
                && let ExprKind::Method(obj, _, _) = &e.kind
            {
                walk_expr_ids(obj, &mut reads);
            }
        });
        walk_all(&unit.chunk.body, &mut |e| {
            let ExprKind::Name(_) = &e.kind else { return };
            let Some(&v) = t.expr_var.get(&e.id) else {
                return;
            };
            let v = root(t, v);
            for (i, r) in found.iter().enumerate() {
                if r.vars.contains(&v) && !reads.contains(&e.id) {
                    ok[i] = false;
                }
            }
        });
    }
    let keep: Vec<usize> = (0..found.len()).filter(|&i| ok[i]).collect();
    let remap: HashMap<usize, usize> = keep.iter().enumerate().map(|(n, &o)| (o, n)).collect();
    // The function's values and results flow to and from each call.
    let player = t.node();
    let class = crate::roblox::api().class("Player").unwrap();
    t.add(player, Ty::Class(class));
    for (r, args, call) in &calls {
        let Some(&r) = remap.get(r) else { continue };
        let Some(f) = t.func_of.get(&found[keep[r]].func_id).copied() else {
            continue;
        };
        let mut given = vec![player];
        given.extend(args.iter().filter_map(|a| t.expr_node.get(a).copied()));
        let mut rets: Vec<usize> = t.expr_node.get(call).copied().into_iter().collect();
        rets.extend(t.extra.get(call).cloned().unwrap_or_default());
        t.flow_call(f, &given, &rets);
    }
    t.invokes = invokes
        .into_iter()
        .filter_map(|(id, r)| remap.get(&r).map(|&n| (id, n)))
        .collect();
    t.remotes = keep.into_iter().map(|i| found[i].clone()).collect();
    for (i, r) in t.remotes.clone().iter().enumerate() {
        for &v in &r.vars {
            t.remote_vars.insert(v, i);
        }
        t.remote_sets.insert(r.set, i);
    }
}

/// The path of the remote `e` names, and the variable that holds it, if
/// one does: a `local` made by `Instance.new("RemoteFunction")` whose
/// `Name` and `Parent` are set, or one that names it by its path.
fn remote_of(
    t: &Types,
    units: &[Unit],
    u: usize,
    e: &Expr,
) -> Option<(Vec<String>, Option<usize>)> {
    match &e.kind {
        ExprKind::Paren(x) | ExprKind::Cast(x, _) => remote_of(t, units, u, x),
        ExprKind::Name(_) => {
            let v = root(t, *t.expr_var.get(&e.id)?);
            if t.vars[v].sets > 0 {
                return None;
            }
            let def = local_value(&units[u].chunk.body, t, v)?;
            if is_new_remote(&def) {
                let (mut name, mut parent) = (None, None);
                walk_stmts(&units[u].chunk.body, &mut |s| {
                    if let StmtKind::Assign { targets, values } = &s.kind
                        && let ([target], [value]) = (targets.as_slice(), values.as_slice())
                        && let ExprKind::Field(obj, field) = &target.kind
                        && let ExprKind::Name(_) = &obj.kind
                        && t.expr_var.get(&obj.id).map(|&x| root(t, x)) == Some(v)
                    {
                        match (field.as_str(), &value.kind) {
                            ("Name", ExprKind::Str(s)) => {
                                name = Some(String::from_utf8_lossy(s).into_owned())
                            }
                            ("Parent", _) => parent = Some(value.clone()),
                            _ => {}
                        }
                    }
                });
                let mut path = path_of(t, units, u, &parent?)?;
                path.push(name?);
                return Some((path, Some(v)));
            }
            Some((path_of(t, units, u, &def)?, Some(v)))
        }
        _ => Some((path_of(t, units, u, e)?, None)),
    }
}

fn is_new_remote(e: &Expr) -> bool {
    let ExprKind::Call(f, args) = &e.kind else {
        return false;
    };
    matches!(&f.kind, ExprKind::Field(o, n) if n == "new" && matches!(&o.kind, ExprKind::Name(i) if i == "Instance"))
        && matches!(args.as_slice(), [a] if matches!(&a.kind, ExprKind::Str(s) if s.as_slice() == b"RemoteFunction"))
}

/// An expression that names an Instance by its path in the place, through
/// the `local`s that hold one: `ReplicatedStorage:WaitForChild("BuyItem")`.
fn path_of(t: &Types, units: &[Unit], u: usize, e: &Expr) -> Option<Vec<String>> {
    match &e.kind {
        ExprKind::Paren(x) | ExprKind::Cast(x, _) => path_of(t, units, u, x),
        ExprKind::Name(n) => match t.expr_var.get(&e.id) {
            Some(&v) => {
                let v = root(t, v);
                if t.vars[v].sets > 0 {
                    return None;
                }
                let def = local_value(&units[u].chunk.body, t, v)?;
                path_of(t, units, u, &def)
            }
            None if n == "script" => Some(units[u].path.clone()),
            None if n == "workspace" => Some(vec!["Workspace".into()]),
            None if n == "game" => Some(Vec::new()),
            None => None,
        },
        ExprKind::Field(obj, name) => {
            let mut p = path_of(t, units, u, obj)?;
            if name == "Parent" {
                p.pop()?;
            } else {
                p.push(name.clone());
            }
            Some(p)
        }
        ExprKind::Index(obj, k) => {
            let mut p = path_of(t, units, u, obj)?;
            let ExprKind::Str(s) = &k.kind else {
                return None;
            };
            p.push(String::from_utf8_lossy(s).into_owned());
            Some(p)
        }
        ExprKind::Method(obj, m, args) => {
            let mut p = path_of(t, units, u, obj)?;
            let Some(ExprKind::Str(s)) = args.first().map(|a| &a.kind) else {
                return None;
            };
            let arg = String::from_utf8_lossy(s).into_owned();
            match m.as_str() {
                "GetService" if p.is_empty() => Some(vec![arg]),
                "WaitForChild" | "FindFirstChild" => {
                    p.push(arg);
                    Some(p)
                }
                _ => None,
            }
        }
        _ => None,
    }
}

/// The function `e` names, when it is one a file defines at its top level
/// and reads nowhere else: `ShopManager.processPurchase`, or a top-level
/// `local function`.
fn answering(t: &Types, units: &[Unit], u: usize, e: &Expr) -> Option<(u32, FnName)> {
    let node = *t.expr_node.get(&e.id)?;
    let Ty::Func(f) = t.final_ty(node).strip() else {
        return None;
    };
    let func_id = t.funcs[t.func_root(f)].id?;
    let name = match &e.kind {
        ExprKind::Field(obj, field) => {
            let on = *t.expr_node.get(&obj.id)?;
            let Ty::Table(table) = t.final_ty(on).strip() else {
                return None;
            };
            FnName::Field(t.table_root(table), field.clone())
        }
        ExprKind::Name(_) => FnName::Var(root(t, *t.expr_var.get(&e.id)?)),
        _ => return None,
    };
    // Defined at a file's top level, as Rivet's remotes are.
    let top = units.iter().any(|unit| {
        unit.chunk.body.stmts.iter().any(|s| {
            matches!(&s.kind, StmtKind::Function { func, method: None, .. } | StmtKind::LocalFunction { func, .. } if func.id == func_id)
        })
    });
    if !top {
        return None;
    }
    // Read nowhere but here: a remote can't be called on the server.
    let mut reads = 0;
    for unit in units {
        walk_all(&unit.chunk.body, &mut |x| {
            let names_it = match (&name, &x.kind) {
                (FnName::Field(table, field), ExprKind::Field(obj, f2) | ExprKind::Method(obj, f2, _)) => {
                    f2 == field
                        && t.expr_node.get(&obj.id).is_some_and(|&n| {
                            matches!(t.final_ty(n).strip(), Ty::Table(x) if t.table_root(x) == *table)
                        })
                }
                (FnName::Var(v), ExprKind::Name(_)) => {
                    t.expr_var.get(&x.id).map(|&y| root(t, y)) == Some(*v)
                }
                _ => false,
            };
            if names_it {
                reads += 1;
            }
        });
    }
    let _ = u;
    (reads == 1).then_some((func_id, name))
}

fn root(t: &Types, mut v: usize) -> usize {
    while let Some((of, _)) = t.vars[v].narrows {
        v = of;
    }
    v
}

/// The value a `local` was declared with, wherever in the file it is.
fn local_value(b: &Block, t: &Types, v: usize) -> Option<Expr> {
    let mut out = None;
    walk_stmts(b, &mut |s| {
        if let StmtKind::Local { names, values, .. } = &s.kind {
            for (i, n) in names.iter().enumerate() {
                if t.binding_var.get(&n.id) == Some(&v) && names.len() == values.len() {
                    out = values.get(i).cloned();
                }
            }
        }
    });
    out
}

/// Every statement of a block, inside its functions too.
fn walk_stmts(b: &Block, f: &mut dyn FnMut(&Stmt)) {
    for s in &b.stmts {
        f(s);
        if let StmtKind::LocalFunction { func, .. } | StmtKind::Function { func, .. } = &s.kind {
            walk_stmts(&func.body, f);
        }
        for_each_child_block(s, &mut |b| walk_stmts(b, f));
        for_each_expr(s, &mut |e| walk_expr_funcs(e, f));
    }
}

fn walk_expr_funcs(e: &Expr, f: &mut dyn FnMut(&Stmt)) {
    if let ExprKind::Function(func) = &e.kind {
        walk_stmts(&func.body, f);
        return;
    }
    for_each_sub(e, &mut |x| walk_expr_funcs(x, f));
}

/// Every expression of a block, inside its functions too.
fn walk_all(b: &Block, f: &mut dyn FnMut(&Expr)) {
    fn ex(e: &Expr, f: &mut dyn FnMut(&Expr)) {
        f(e);
        if let ExprKind::Function(func) = &e.kind {
            walk_all(&func.body, f);
            return;
        }
        for_each_sub(e, &mut |x| ex(x, f));
    }
    for s in &b.stmts {
        if let StmtKind::LocalFunction { func, .. } | StmtKind::Function { func, .. } = &s.kind {
            walk_all(&func.body, f);
        }
        for_each_expr(s, &mut |e| ex(e, f));
        for_each_child_block(s, &mut |b| walk_all(b, f));
    }
}

/// The ids of `e` and everything inside it.
fn walk_expr_ids(e: &Expr, out: &mut HashSet<u32>) {
    out.insert(e.id);
    for_each_sub(e, &mut |x| walk_expr_ids(x, out));
}

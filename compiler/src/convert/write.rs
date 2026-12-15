//! The Rivet written from each Luau file, once its types are known.
//!
//! Each Luau form becomes the Rivet form a person porting it would write
//! (docs/style.md): a module's table becomes its file's names, a class its
//! struct, `Instance.new` and the properties set after it one call, a
//! `:Connect` an `on`, `pcall` around a Roblox call `catch`, `..` a string
//! with its values in it. What can't be written in Rivet is named, with its
//! line, and the file is kept as Luau (`mod.rs`).

use std::collections::{BTreeSet, HashMap, HashSet};
use std::fmt::Write as _;

use super::infer::{self, Filter, Kind, N, Ty, Types, Unit, UnitKind, VarKind};
use super::luau::*;
use crate::roblox::{self, Member};

/// What a table is in Rivet.
#[derive(Debug, Clone, PartialEq)]
pub enum Role {
    /// A module's table of functions and values: its file's names.
    Namespace(usize),
    /// A class: its objects' struct, with its functions inside.
    Class(String),
    Struct(String),
    List,
    Map,
    /// A table whose keys go where Luau takes any value, as a save does:
    /// `[string: any]`, its keys as written.
    AnyMap,
    Mixed,
}

/// Something in the Luau that the Rivet can't say, or says differently.
#[derive(Debug, Clone, PartialEq)]
pub struct Note {
    pub unit: usize,
    pub line: u32,
    pub text: String,
    /// The file can't be written in Rivet because of it.
    pub blocks: bool,
}

/// A struct the writer makes: its table, its name, and each field's Luau
/// name, Rivet name and node.
pub type Struct = (usize, String, Vec<(String, String, N)>);

pub struct Game<'a> {
    pub units: &'a [Unit],
    pub t: &'a Types,
    pub roles: HashMap<usize, Role>,
    /// Each variable's Rivet name.
    names: HashMap<usize, String>,
    /// Each unit's Rivet file, without `.rivet`.
    pub files: Vec<String>,
    /// The functions that wait, by their function record.
    yields: HashSet<usize>,
    /// A namespace's field, by the table and name: its Rivet name and unit.
    flat: HashMap<(usize, String), (String, usize)>,
    /// Each struct's fields: the table, and each field's Luau name, Rivet
    /// name and node.
    structs: Vec<Struct>,
    /// Units that are kept as Luau.
    pub kept: HashSet<usize>,
    /// Where each unit runs.
    pub sides: Vec<Side>,
    /// Names made from a Roblox value that may be `nil` and used as if it
    /// never is: `let store = DataStoreService.GetDataStore(name)!`.
    pub forced: HashSet<usize>,
    /// A module's fields first set inside a function, never where the
    /// module starts, by its table and the field's Luau name: a `var` at
    /// the top of its file. Whether any code reads it.
    pub state: HashMap<(usize, String), bool>,
    /// Each unit's first expression id, for `unit_of_expr`.
    first_ids: Vec<Option<u32>>,
    /// The first expression that makes each table root, for `table_unit`.
    made_first: HashMap<usize, u32>,
    /// Each table constructor's named fields, in Rivet's names, by its
    /// expression, for `constructor_has`.
    constructors: HashMap<u32, Vec<String>>,
    /// Each table constructor's `name = value` fields, in Luau's names.
    named_fields: HashMap<u32, Vec<String>>,
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Side {
    Server,
    Client,
    Both,
}

const RIVET_WORDS: &[&str] = &[
    "let",
    "var",
    "fn",
    "struct",
    "enum",
    "trait",
    "impl",
    "type",
    "use",
    "if",
    "else",
    "match",
    "while",
    "loop",
    "for",
    "in",
    "break",
    "continue",
    "return",
    "on",
    "until",
    "and",
    "or",
    "not",
    "true",
    "false",
    "nil",
    "as",
    "is",
    "self",
    "await",
    "try",
    "catch",
    "pub",
    "client",
    "server",
    "remote",
    "spawn",
    "after",
    "defer",
    "test",
    "expect",
    "saved",
    "synced",
    "every",
    "print",
    "warn",
    "error",
    "int",
    "number",
    "string",
    "bool",
    "any",
    "buffer",
    "Ok",
    "Err",
    "Result",
    "Set",
    "Lifetime",
    "join",
    "leave",
    "press",
    "hold",
    "release",
    "tilt",
    "crash",
    "time",
    "require",
    "workspace",
    "game",
];

pub fn snake(name: &str) -> String {
    let mut out = String::new();
    let chars: Vec<char> = name.chars().collect();
    for (i, &c) in chars.iter().enumerate() {
        if c.is_uppercase() {
            let prev_lower =
                i > 0 && (chars[i - 1].is_lowercase() || chars[i - 1].is_ascii_digit());
            let next_lower = chars.get(i + 1).is_some_and(|n| n.is_lowercase());
            let prev_upper = i > 0 && chars[i - 1].is_uppercase();
            if i > 0 && (prev_lower || (prev_upper && next_lower)) && !out.ends_with('_') {
                out.push('_');
            }
            out.extend(c.to_lowercase());
        } else {
            out.push(c);
        }
    }
    let out = out.trim_start_matches('_').to_string();
    let out = if out.is_empty() {
        "value".to_string()
    } else {
        out
    };
    if RIVET_WORDS.contains(&out.as_str()) || out.chars().next().is_some_and(|c| c.is_ascii_digit())
    {
        format!("{out}_")
    } else {
        out
    }
}

/// A module's name, short, before a name of its: `ShopManager` is `shop`.
fn short_module(name: &str) -> String {
    let s = snake(name);
    for end in [
        "_manager",
        "_service",
        "_controller",
        "_handler",
        "_module",
        "_system",
        "_util",
        "_utils",
    ] {
        if let Some(x) = s.strip_suffix(end)
            && !x.is_empty()
        {
            return x.to_string();
        }
    }
    s
}

/// A name for one of what `name` holds: `SHOP_ITEMS` gives `SHOP_ITEM`.
fn singular(name: &str) -> String {
    let lower = name.to_ascii_lowercase();
    for (end, keep) in [
        ("ies", "y"),
        ("sses", "ss"),
        ("ches", "ch"),
        ("shes", "sh"),
        ("xes", "x"),
        ("s", ""),
    ] {
        if lower.ends_with(end) && lower.len() > end.len() + 1 && !lower.ends_with("ss") {
            let cut = name.len() - end.len();
            let keep = if name[cut..].chars().all(|c| c.is_uppercase()) {
                keep.to_uppercase()
            } else {
                keep.to_string()
            };
            return format!("{}{keep}", &name[..cut]);
        }
    }
    format!("{name}Item")
}

pub fn pascal(name: &str) -> String {
    let mut out = String::new();
    let mut up = true;
    for c in name.chars() {
        if c == '_' || c == '-' || c == ' ' || c == '.' {
            up = true;
            continue;
        }
        if up {
            out.extend(c.to_uppercase());
            up = false;
        } else {
            out.push(c);
        }
    }
    if out.is_empty() || out.chars().next().is_some_and(|c| c.is_ascii_digit()) {
        out.insert(0, 'T');
    }
    out
}

impl<'a> Game<'a> {
    pub fn new(units: &'a [Unit], t: &'a Types, kept: HashSet<usize>) -> Game<'a> {
        let mut g = Game {
            units,
            t,
            roles: HashMap::new(),
            names: HashMap::new(),
            files: Vec::new(),
            yields: HashSet::new(),
            flat: HashMap::new(),
            structs: Vec::new(),
            kept,
            sides: Vec::new(),
            forced: HashSet::new(),
            state: HashMap::new(),
            first_ids: units.iter().map(|u| first_id(&u.chunk.body)).collect(),
            made_first: HashMap::new(),
            constructors: HashMap::new(),
            named_fields: HashMap::new(),
        };
        for u in units {
            walk_all(&u.chunk.body, &mut |e| {
                if let ExprKind::Table(fields) = &e.kind {
                    let names = fields
                        .iter()
                        .filter_map(|f| match f {
                            Field::Named(n, _) => Some(snake(n)),
                            Field::Keyed(k, _) => match &k.kind {
                                ExprKind::Str(s) => Some(snake(&String::from_utf8_lossy(s))),
                                _ => None,
                            },
                            _ => None,
                        })
                        .collect();
                    g.constructors.insert(e.id, names);
                    let named = fields
                        .iter()
                        .filter_map(|f| match f {
                            Field::Named(n, _) => Some(n.clone()),
                            _ => None,
                        })
                        .collect();
                    g.named_fields.insert(e.id, named);
                }
            });
        }
        for (i, x) in t.tables.iter().enumerate() {
            let r = t.table_root(i);
            for &m in &x.made_at {
                g.made_first
                    .entry(r)
                    .and_modify(|v| *v = (*v).min(m))
                    .or_insert(m);
            }
        }
        g.file_names();
        g.sides();
        g.roles();
        g.var_names();
        g.unique_flat_names();
        g.find_yields();
        g.find_forced();
        g.find_state();
        g
    }

    /// Each module field set only inside functions: its file's `var`.
    fn find_state(&mut self) {
        let t = self.t;
        let of_table = |o: &Expr| -> Option<usize> {
            let n = *t.expr_node.get(&o.id)?;
            match t.final_ty(n).strip() {
                Ty::Table(x) => Some(t.table_root(x)),
                _ => None,
            }
        };
        // Where each field is set: at a module's start, or in a function.
        let mut at_start: HashSet<(usize, String)> = HashSet::new();
        let mut in_fn: HashSet<(usize, String)> = HashSet::new();
        let mut read: HashSet<(usize, String)> = HashSet::new();
        for unit in self.units {
            for s in &unit.chunk.body.stmts {
                if let StmtKind::Assign { targets, .. } = &s.kind {
                    for target in targets {
                        if let ExprKind::Field(o, f) = &target.kind
                            && let Some(r) = of_table(o)
                        {
                            at_start.insert((r, f.clone()));
                        }
                    }
                }
            }
            walk_stmts(&unit.chunk.body, &mut |s| {
                let targets: Vec<&Expr> = match &s.kind {
                    StmtKind::Assign { targets, .. } => targets.iter().collect(),
                    StmtKind::Compound { target, .. } => vec![target],
                    _ => Vec::new(),
                };
                for target in targets {
                    if let ExprKind::Field(o, f) = &target.kind
                        && let Some(r) = of_table(o)
                    {
                        in_fn.insert((r, f.clone()));
                    }
                }
            });
            walk_all(&unit.chunk.body, &mut |e| {
                if let ExprKind::Field(o, f) = &e.kind
                    && let Some(r) = of_table(o)
                {
                    read.insert((r, f.clone()));
                }
            });
        }
        // A field read is also the target of a set: a read is one that is
        // not only set. Compound sets read it too.
        let mut only_set: HashMap<(usize, String), usize> = HashMap::new();
        for unit in self.units {
            walk_stmts(&unit.chunk.body, &mut |s| {
                if let StmtKind::Assign { targets, .. } = &s.kind {
                    for target in targets {
                        if let ExprKind::Field(o, f) = &target.kind
                            && let Some(r) = of_table(o)
                        {
                            *only_set.entry((r, f.clone())).or_default() += 1;
                        }
                    }
                }
            });
        }
        let mut reads: HashMap<(usize, String), usize> = HashMap::new();
        for unit in self.units {
            walk_all(&unit.chunk.body, &mut |e| {
                if let ExprKind::Field(o, f) = &e.kind
                    && let Some(r) = of_table(o)
                {
                    *reads.entry((r, f.clone())).or_default() += 1;
                }
            });
        }
        for key in &in_fn {
            let (r, f) = key;
            if at_start.contains(key)
                || !matches!(self.roles.get(r), Some(Role::Namespace(_)))
                || self
                    .flat
                    .get(key)
                    .is_none_or(|(_, u)| self.kept.contains(u))
            {
                continue;
            }
            // Made with the table, or a function: not state.
            let made = t.tables[*r].made_at.iter().any(|&id| {
                self.named_fields
                    .get(&id)
                    .is_some_and(|names| names.iter().any(|n| n == f))
            });
            let is_fn = t
                .field_of(*r, f)
                .is_some_and(|n| matches!(t.final_ty(n).strip(), Ty::Func(_)));
            if made || is_fn {
                continue;
            }
            let read_count = reads.get(key).copied().unwrap_or(0);
            let set_count = only_set.get(key).copied().unwrap_or(0);
            let _ = &read;
            self.state.insert(key.clone(), read_count > set_count);
        }
    }

    /// A module's field that is state: whether any code reads it.
    pub fn state_of(&self, t: &Ty, field: &str) -> Option<bool> {
        let (r, Role::Namespace(_)) = self.role_of(t)? else {
            return None;
        };
        self.state.get(&(r, field.to_string())).copied()
    }

    fn find_forced(&mut self) {
        let t = self.t;
        // The names Luau tests for `nil`, or reads with a default.
        let mut tested: HashSet<usize> = HashSet::new();
        for (i, v) in t.vars.iter().enumerate() {
            if v.narrows.is_some() {
                tested.insert(root_var(t, i));
            }
        }
        let var_of = |e: &Expr| -> Option<usize> {
            let e = match &e.kind {
                ExprKind::Paren(x) => x,
                _ => e,
            };
            match &e.kind {
                ExprKind::Name(_) => t.expr_var.get(&e.id).map(|&v| root_var(t, v)),
                _ => None,
            }
        };
        for u in self.units {
            walk_all(&u.chunk.body, &mut |e| match &e.kind {
                ExprKind::Binary(BinOp::Eq | BinOp::Ne | BinOp::And | BinOp::Or, a, b) => {
                    tested.extend(var_of(a));
                    tested.extend(var_of(b));
                }
                ExprKind::Unary(UnOp::Not, x) => tested.extend(var_of(x)),
                ExprKind::IfElse(arms, _) => {
                    for (c, _) in arms {
                        tested.extend(var_of(c));
                    }
                }
                _ => {}
            });
            walk_stmts(&u.chunk.body, &mut |st| match &st.kind {
                StmtKind::If { arms, .. } => {
                    for (c, _) in arms {
                        tested.extend(var_of(c));
                    }
                }
                StmtKind::While { cond, .. } | StmtKind::Repeat { cond, .. } => {
                    tested.extend(var_of(cond))
                }
                _ => {}
            });
        }
        for u in self.units {
            walk_stmts(&u.chunk.body, &mut |st| {
                let StmtKind::Local { names, values, .. } = &st.kind else {
                    return;
                };
                if names.len() != 1 || values.len() != 1 {
                    return;
                }
                if !matches!(
                    values[0].kind,
                    ExprKind::Method(..)
                        | ExprKind::Call(..)
                        | ExprKind::Field(..)
                        | ExprKind::Index(..)
                ) {
                    return;
                }
                let Some(&v) = t.binding_var.get(&names[0].id) else {
                    return;
                };
                let ty = t.final_ty(t.vars[v].node);
                if t.vars[v].sets == 0
                    && ty.is_opt()
                    && ty != Ty::Nil
                    && ty.strip() != Ty::Bool
                    && !tested.contains(&v)
                {
                    self.forced.insert(v);
                }
            });
        }
    }

    /// Rivet's `use` brings a file's names in as they are, so a module's
    /// name that another file has too takes its module's name first:
    /// `ShopManager.init` and `GameLogic.init` are `shop_init` and
    /// `game_logic_init`.
    fn unique_flat_names(&mut self) {
        let mut by_name: HashMap<String, HashSet<usize>> = HashMap::new();
        for (n, u) in self.flat.values() {
            if !self.kept.contains(u) {
                by_name.entry(n.clone()).or_default().insert(*u);
            }
        }
        for (i, v) in self.t.vars.iter().enumerate() {
            if !v.top || v.narrows.is_some() || self.kept.contains(&v.unit) {
                continue;
            }
            let ty = self.t.final_ty(v.node);
            if matches!(self.role_of(&ty), Some((_, Role::Namespace(_))))
                || matches!(ty.strip(), Ty::Space(_))
            {
                continue;
            }
            if let Some(n) = self.names.get(&i)
                && let Some(units) = by_name.get_mut(n)
            {
                units.insert(v.unit);
            }
        }
        let keys: Vec<(usize, String)> = self.flat.keys().cloned().collect();
        for k in keys {
            let (n, u) = self.flat[&k].clone();
            if by_name.get(&n).is_some_and(|us| us.len() > 1) {
                let module =
                    short_module(self.units[u].path.last().map(String::as_str).unwrap_or("m"));
                self.flat.insert(k, (format!("{module}_{n}"), u));
            }
        }
    }

    /// Each unit's file. Rivet runs a game's files each after those it
    /// uses, the rest in the order of their names, `main.rivet` last: so
    /// the last server script, in the place's order, is `main.rivet`, and
    /// the others keep the place's order. A module takes its plain name,
    /// a script `_server` or `_client` after it when a module has it.
    fn file_names(&mut self) {
        let mut used = HashSet::new();
        used.insert("main".to_string());
        let main = (0..self.units.len())
            .rev()
            .find(|&i| self.units[i].kind == UnitKind::Server);
        self.files = vec![String::new(); self.units.len()];
        let modules_first = (0..self.units.len())
            .filter(|&i| self.units[i].kind == UnitKind::Module)
            .chain((0..self.units.len()).filter(|&i| self.units[i].kind != UnitKind::Module));
        for i in modules_first {
            let u = &self.units[i];
            if Some(i) == main {
                self.files[i] = "main".into();
                continue;
            }
            let mut base = snake(u.path.last().map(String::as_str).unwrap_or("game"));
            if base == "init" {
                base = "start".into();
            }
            if RIVET_WORDS.contains(&base.as_str()) {
                base.push('_');
            }
            let suffix = match u.kind {
                UnitKind::Server => "_server",
                UnitKind::Client => "_client",
                UnitKind::Module => "_module",
            };
            let mut name = base.clone();
            if used.contains(&name) {
                name = format!("{base}{suffix}");
            }
            let mut k = 2;
            while used.contains(&name) {
                name = format!("{base}{suffix}{k}");
                k += 1;
            }
            used.insert(name.clone());
            self.files[i] = name;
        }
    }

    /// Where each unit runs: a script by its kind, a module where the
    /// scripts that require it run.
    fn sides(&mut self) {
        let n = self.units.len();
        let mut server = vec![false; n];
        let mut client = vec![false; n];
        for (i, u) in self.units.iter().enumerate() {
            match u.kind {
                UnitKind::Server => server[i] = true,
                UnitKind::Client => client[i] = true,
                UnitKind::Module => {}
            }
        }
        let mut req: Vec<Vec<usize>> = vec![Vec::new(); n];
        for (&e, &u) in &self.t.requires {
            if let Some(from) = self.unit_of_expr(e) {
                req[from].push(u);
            }
        }
        let mut changed = true;
        while changed {
            changed = false;
            for i in 0..n {
                for &j in &req[i].clone() {
                    if server[i] && !server[j] {
                        server[j] = true;
                        changed = true;
                    }
                    if client[i] && !client[j] {
                        client[j] = true;
                        changed = true;
                    }
                }
            }
        }
        self.sides = (0..n)
            .map(|i| match (server[i], client[i]) {
                (true, true) => Side::Both,
                (false, true) => Side::Client,
                _ => {
                    // A module of StarterPlayer or StarterGui runs on clients.
                    let p = &self.units[i].path;
                    if p.first().is_some_and(|f| {
                        f == "StarterPlayer" || f == "StarterGui" || f == "StarterPack"
                    }) && !server[i]
                    {
                        Side::Client
                    } else {
                        Side::Server
                    }
                }
            })
            .collect();
    }

    /// The unit an expression is in, by the id ranges each unit's
    /// expressions were read with.
    fn unit_of_expr(&self, e: u32) -> Option<usize> {
        // Expression ids grow across units in order.
        let mut found = None;
        for (i, f) in self.first_ids.iter().enumerate() {
            if f.is_some_and(|f| f <= e) {
                found = Some(i);
            }
        }
        found
    }

    fn roles(&mut self) {
        let t = self.t;
        let mut used_names: HashSet<String> = HashSet::new();
        // Namespaces: what modules give back, and tables of functions in
        // them.
        let mut namespaces: HashMap<usize, usize> = HashMap::new();
        for (u, unit) in self.units.iter().enumerate() {
            if unit.kind != UnitKind::Module {
                continue;
            }
            if let Some(v) = t.unit_value[u]
                && let Ty::Table(tb) = t.final_ty(v).strip()
            {
                let root = t.table_root(tb);
                if !t.tables[root].is_class
                    && t.tables[root].items.is_none()
                    && !t.tables[root].dynamic_keys
                {
                    namespaces.insert(root, u);
                }
            }
        }
        // Tables of functions held by a namespace.
        let mut more = Vec::new();
        for (&ns, &u) in &namespaces {
            for (_, n) in &t.tables[ns].fields {
                if let Ty::Table(inner) = t.final_ty(*n).strip() {
                    let r = t.table_root(inner);
                    let tab = &t.tables[r];
                    let only_fns = !tab.fields.is_empty()
                        && tab
                            .fields
                            .iter()
                            .all(|(_, f)| matches!(t.final_ty(*f).strip(), Ty::Func(_)))
                        && !tab.is_class
                        && tab.meta.is_none();
                    if only_fns {
                        more.push((r, u));
                    }
                }
            }
        }
        namespaces.extend(more);
        for (&r, &u) in &namespaces {
            self.roles.insert(r, Role::Namespace(u));
        }
        // Classes, then every other table.
        let roots: Vec<usize> = (0..t.tables.len())
            .filter(|&i| t.table_root(i) == i)
            .collect();
        for &r in &roots {
            if self.roles.contains_key(&r) {
                continue;
            }
            let tab = &t.tables[r];
            if tab.is_class {
                let name = self.unique_type(
                    &tab.names.first().cloned().unwrap_or("Object".into()),
                    &mut used_names,
                );
                self.roles.insert(r, Role::Class(name));
            }
        }
        // A list's or a map's items are named after it: `SHOP_ITEMS` holds
        // `ShopItem`s.
        let mut item_names: HashMap<usize, String> = HashMap::new();
        for &r in &roots {
            let tab = &t.tables[r];
            let Some(name) = tab.names.iter().find(|n| *n != "self") else {
                continue;
            };
            for slot in [tab.items, tab.vals] {
                let Some(n) = slot else { continue };
                if let Ty::Table(e) = t.final_ty(n).strip() {
                    let e = t.table_root(e);
                    item_names.entry(e).or_insert_with(|| singular(name));
                }
            }
            if tab.dynamic_keys && tab.items.is_none() {
                for (_, f) in &tab.fields {
                    if let Ty::Table(e) = t.final_ty(*f).strip() {
                        item_names
                            .entry(t.table_root(e))
                            .or_insert_with(|| singular(name));
                    }
                }
            }
        }
        for &r in &roots {
            if self.roles.contains_key(&r) {
                continue;
            }
            let tab = &t.tables[r];
            let role = if let Some(m) = tab.meta {
                let m = t.table_root(m);
                match self.roles.get(&m) {
                    Some(Role::Class(n)) => Role::Class(n.clone()),
                    _ => Role::Mixed,
                }
            } else if tab.items.is_some() && (tab.keys.is_some() || !tab.fields.is_empty()) {
                if tab.fields.is_empty() {
                    Role::Map
                } else {
                    Role::Mixed
                }
            } else if tab.items.is_some() {
                Role::List
            } else if tab.dynamic_keys || tab.keys.is_some() {
                Role::Map
            } else if tab.to_any {
                Role::AnyMap
            } else {
                let base = tab
                    .alias
                    .clone()
                    .or_else(|| item_names.get(&r).cloned())
                    .or_else(|| tab.names.iter().find(|n| *n != "self").cloned())
                    .unwrap_or_else(|| "Record".to_string());
                let name = self.unique_type(&base, &mut used_names);
                Role::Struct(name)
            };
            self.roles.insert(r, role);
        }
        // Each struct's fields, and a class's object fields.
        let mut by_name: HashMap<String, Vec<usize>> = HashMap::new();
        for (&r, role) in &self.roles {
            if let Role::Struct(n) | Role::Class(n) = role {
                by_name.entry(n.clone()).or_default().push(r);
            }
        }
        let mut names: Vec<&String> = by_name.keys().collect();
        names.sort();
        for name in names {
            let mut fields: Vec<(String, String, N)> = Vec::new();
            let mut tables = by_name[name].clone();
            tables.sort();
            for &r in &tables {
                if t.tables[r].is_class {
                    continue;
                }
                for (f, n) in &t.tables[r].fields {
                    if !fields.iter().any(|(x, _, _)| x == f) {
                        fields.push((f.clone(), snake(f), *n));
                    }
                }
            }
            self.structs.push((tables[0], name.clone(), fields));
        }
        // A namespace's fields become top-level names of its file.
        let mut flat_used: HashMap<usize, HashSet<String>> = HashMap::new();
        let mut ns: Vec<(usize, usize)> = namespaces.iter().map(|(&r, &u)| (r, u)).collect();
        ns.sort();
        for (r, u) in ns {
            for (f, _) in &t.tables[r].fields {
                let used = flat_used.entry(u).or_default();
                let mut name = snake(f);
                if f.chars()
                    .all(|c| c.is_uppercase() || c == '_' || c.is_ascii_digit())
                {
                    name = f.clone();
                }
                while used.contains(&name) {
                    name = format!("{name}_");
                }
                used.insert(name.clone());
                self.flat.insert((r, f.clone()), (name, u));
            }
        }
    }

    fn unique_type(&self, base: &str, used: &mut HashSet<String>) -> String {
        let mut name = pascal(base);
        if roblox::api().class(&name).is_some() || roblox::api().datatype_index.contains_key(&name)
        {
            name = format!("{name}Info");
        }
        let mut k = 2;
        let first = name.clone();
        while used.contains(&name) {
            name = format!("{first}{k}");
            k += 1;
        }
        used.insert(name.clone());
        name
    }

    fn var_names(&mut self) {
        for (i, v) in self.t.vars.iter().enumerate() {
            let name = if v.kind == VarKind::Const
                || (v.top
                    && v.name
                        .chars()
                        .all(|c| c.is_uppercase() || c == '_' || c.is_ascii_digit()))
            {
                v.name.clone()
            } else if v.name == "self" {
                "self".to_string()
            } else {
                snake(&v.name)
            };
            self.names.insert(i, name);
        }
        // `local Players = game:GetService("Players")`: Rivet's `Players`.
        for u in self.units {
            walk_stmts(&u.chunk.body, &mut |st| {
                let StmtKind::Local { names, values, .. } = &st.kind else {
                    return;
                };
                if names.len() != 1 || values.len() != 1 {
                    return;
                }
                let Some(&v) = self.t.binding_var.get(&names[0].id) else {
                    return;
                };
                if self.t.vars[v].sets > 0 {
                    return;
                }
                if let Some(service) = service_of(&values[0]) {
                    self.names.insert(v, service);
                }
            });
        }
    }

    /// The functions that wait: a Roblox call that yields, `task.wait`, or
    /// a call of a function that waits, anywhere in their own lines.
    fn find_yields(&mut self) {
        let mut bodies: Vec<(usize, &Func)> = Vec::new();
        // A module kept as Luau is called as Rivet calls Luau's: as if it
        // never waits.
        for (i, u) in self.units.iter().enumerate() {
            if !self.kept.contains(&i) {
                collect_funcs(&u.chunk.body, &mut bodies, self.t);
            }
        }
        let mut changed = true;
        while changed {
            changed = false;
            for (f, func) in &bodies {
                if self.yields.contains(f) {
                    continue;
                }
                if self.block_yields(&func.body) {
                    self.yields.insert(*f);
                    changed = true;
                }
            }
        }
    }

    fn block_yields(&self, b: &Block) -> bool {
        let mut found = false;
        walk_block(b, &mut |e| {
            if self.call_yields(e) {
                found = true;
            }
        });
        found
    }

    /// A call that waits, by itself.
    pub fn call_yields(&self, e: &Expr) -> bool {
        match &e.kind {
            ExprKind::Call(f, args) => {
                if let ExprKind::Name(n) = &f.kind
                    && !self.t.expr_var.contains_key(&f.id)
                    && (n == "wait")
                {
                    return true;
                }
                if let ExprKind::Field(o, n) = &f.kind
                    && matches!(&o.kind, ExprKind::Name(t) if t == "task")
                    && n == "wait"
                {
                    return true;
                }
                if self.t.api_call.get(&e.id) == Some(&infer::ApiCall::Yields) {
                    return true;
                }
                // `pcall(function() ... end)` runs its function there.
                if let (ExprKind::Name(n), Some(a)) = (&f.kind, args.first())
                    && (n == "pcall" || n == "xpcall")
                    && !self.t.expr_var.contains_key(&f.id)
                {
                    if let ExprKind::Function(func) = &a.kind {
                        return self.block_yields(&func.body);
                    }
                    if let Some(&an) = self.t.expr_node.get(&a.id)
                        && let Ty::Func(fid) = self.t.final_ty(an).strip()
                    {
                        return self.yields.contains(&self.t.func_root(fid));
                    }
                }
                if let Some(&n) = self.t.expr_node.get(&f.id)
                    && let Ty::Func(fid) = self.t.final_ty(n).strip()
                {
                    return self.yields.contains(&self.t.func_root(fid));
                }
                false
            }
            ExprKind::Method(o, m, _) => {
                if self.t.api_call.get(&e.id) == Some(&infer::ApiCall::Yields) {
                    return true;
                }
                if let Some(&n) = self.t.expr_node.get(&o.id)
                    && let Ty::Table(tb) = self.t.final_ty(n).strip()
                {
                    let r = self.t.table_root(tb);
                    let f = self
                        .t
                        .field_of(r, m)
                        .or_else(|| self.t.tables[r].meta.and_then(|mt| self.t.field_of(mt, m)));
                    if let Some(f) = f
                        && let Ty::Func(fid) = self.t.final_ty(f).strip()
                    {
                        return self.yields.contains(&self.t.func_root(fid));
                    }
                }
                false
            }
            _ => false,
        }
    }

    pub fn ty_text(&self, t: &Ty) -> String {
        self.ty_text_in(t, &mut Vec::new())
    }

    /// A type's text, `seen` holding the tables and functions it is inside:
    /// a table that holds itself, as a tree's node holds its children, is
    /// `any` where it comes again.
    fn ty_text_in(&self, t: &Ty, seen: &mut Vec<(bool, usize)>) -> String {
        match t {
            Ty::Never | Ty::Dyn | Ty::Any | Ty::Nil => "any".into(),
            Ty::Bool => "bool".into(),
            Ty::NumHint | Ty::Number => "number".into(),
            Ty::Int => "int".into(),
            Ty::Str => "string".into(),
            Ty::Class(k) => roblox::api().classes[*k].name.clone(),
            Ty::Data(d) if d == "RBXScriptConnection" => "Lifetime".into(),
            Ty::Data(d) => d.clone(),
            Ty::REnum(e) => format!("Enum.{e}"),
            Ty::Event(_) | Ty::Space(_) => "any".into(),
            Ty::Opt(inner) => {
                let s = self.ty_text_in(inner, seen);
                if s == "any" || s.ends_with('?') {
                    s
                } else if s.starts_with("fn(") {
                    format!("({s})?")
                } else {
                    format!("{s}?")
                }
            }
            Ty::Table(tb) => {
                let r = self.t.table_root(*tb);
                if matches!(self.roles.get(&r), Some(Role::List | Role::Map)) {
                    if seen.contains(&(false, r)) {
                        return "any".into();
                    }
                    seen.push((false, r));
                }
                match self.roles.get(&r) {
                    Some(Role::Struct(n) | Role::Class(n)) => n.clone(),
                    Some(Role::List) => {
                        let items = self.t.tables[r].items.unwrap();
                        let inner = self.ty_text_in(&self.t.final_ty(items).strip(), seen);
                        seen.pop();
                        format!("[{inner}]")
                    }
                    Some(Role::Map) => {
                        let tab = &self.t.tables[r];
                        let k = tab
                            .keys
                            .map(|k| self.t.final_ty(k).strip())
                            .unwrap_or(Ty::Str);
                        let k = if tab.items.is_some() && tab.keys.is_none() {
                            Ty::Int
                        } else {
                            k
                        };
                        let mut v = tab
                            .vals
                            .map(|v| self.t.final_ty(v).strip())
                            .unwrap_or(Ty::Never);
                        for (_, f) in &tab.fields {
                            v = join_simple(&v, &self.t.final_ty(*f).strip());
                        }
                        if let Some(i) = tab.items {
                            v = join_simple(&v, &self.t.final_ty(i).strip());
                        }
                        let ks = self.ty_text_in(&k, seen);
                        let ks = if ks == "number" {
                            "int".to_string()
                        } else {
                            ks
                        };
                        let vs = self.ty_text_in(&v, seen);
                        seen.pop();
                        format!("[{ks}: {vs}]")
                    }
                    _ => "[string: any]".into(),
                }
            }
            Ty::Func(f) => {
                let root = self.t.func_root(*f);
                if seen.contains(&(true, root)) {
                    return "any".into();
                }
                seen.push((true, root));
                let f = &self.t.funcs[root];
                let ps: Vec<String> = f
                    .params
                    .iter()
                    .map(|p| self.ty_text_in(&self.t.final_ty(*p), seen))
                    .collect();
                let ret = self.ret_text_in(f, seen);
                seen.pop();
                match ret {
                    Some(r) => format!("fn({}) -> {}", ps.join(", "), r),
                    None => format!("fn({})", ps.join(", ")),
                }
            }
        }
    }

    /// A type as a Luau module of the place gives it: Roblox's types and
    /// Luau's own, any table `any`.
    pub fn luau_ty_text(&self, t: &Ty) -> String {
        match t {
            Ty::Table(_) | Ty::Func(_) => "any".into(),
            Ty::Data(d) => d.clone(),
            Ty::Opt(inner) => {
                let s = self.luau_ty_text(inner);
                if s == "any" || s.ends_with('?') {
                    s
                } else {
                    format!("{s}?")
                }
            }
            _ => self.ty_text(t),
        }
    }

    /// The name a module kept as Luau is used by: `shop_manager`.
    pub fn luau_alias(&self, unit: usize) -> String {
        let base = snake(
            self.units[unit]
                .path
                .last()
                .map(String::as_str)
                .unwrap_or("module"),
        );
        if RIVET_WORDS.contains(&base.as_str()) {
            format!("{base}_")
        } else {
            base
        }
    }

    fn ret_text(&self, f: &infer::FnInfo) -> Option<String> {
        self.ret_text_in(f, &mut Vec::new())
    }

    fn ret_text_in(&self, f: &infer::FnInfo, seen: &mut Vec<(bool, usize)>) -> Option<String> {
        let rets: Vec<String> = f
            .rets
            .iter()
            .map(|r| self.ty_text_in(&self.t.final_ty(*r), seen))
            .collect();
        match rets.len() {
            0 => None,
            1 if rets[0] == "any" && self.t.final_ty(f.rets[0]) == Ty::Nil => None,
            1 => Some(rets[0].clone()),
            _ => {
                let any_opt = f.rets.iter().any(|r| self.t.final_ty(*r).is_opt());
                let stripped: Vec<String> = f
                    .rets
                    .iter()
                    .map(|r| self.ty_text_in(&self.t.final_ty(*r).strip(), seen))
                    .collect();
                if any_opt && f.some_paths_bare {
                    Some(format!("({})?", stripped.join(", ")))
                } else {
                    Some(format!("({})", rets.join(", ")))
                }
            }
        }
    }

    pub fn role_of(&self, t: &Ty) -> Option<(usize, Role)> {
        if let Ty::Table(tb) = t.strip() {
            let r = self.t.table_root(tb);
            return self.roles.get(&r).map(|x| (r, x.clone()));
        }
        None
    }

    /// Every struct, by its table, name and fields.
    pub fn structs(&self) -> &[Struct] {
        &self.structs
    }

    pub fn struct_fields(&self, name: &str) -> Option<&Vec<(String, String, N)>> {
        self.structs
            .iter()
            .find(|(_, n, _)| n == name)
            .map(|(_, _, f)| f)
    }

    pub fn flat_name(&self, table: usize, field: &str) -> Option<&(String, usize)> {
        self.flat
            .get(&(self.t.table_root(table), field.to_string()))
    }

    pub fn var_name(&self, v: usize) -> String {
        // A narrowed name keeps the name it narrows.
        let mut v = v;
        while let Some((of, _)) = self.t.vars[v].narrows {
            v = of;
        }
        self.names
            .get(&v)
            .cloned()
            .unwrap_or_else(|| self.t.vars[v].name.clone())
    }

    /// Whether a remote made by hand is written as Rivet's: its function's
    /// file and every file that calls it are Rivet.
    pub fn remote_live(&self, r: usize) -> bool {
        let remote = &self.t.remotes[r];
        !self.kept.contains(&remote.unit) && remote.callers.iter().all(|u| !self.kept.contains(u))
    }

    /// The remote made by hand a variable holds, when it is written as Rivet's.
    fn remote_var(&self, v: usize) -> Option<usize> {
        let r = *self.t.remote_vars.get(&v)?;
        self.remote_live(r).then_some(r)
    }

    pub fn func_yields(&self, f: usize) -> bool {
        self.yields.contains(&self.t.func_root(f))
    }
}

fn join_simple(a: &Ty, b: &Ty) -> Ty {
    match (a, b) {
        (Ty::Never, x) | (x, Ty::Never) => x.clone(),
        (x, y) if x == y => x.clone(),
        (Ty::Int | Ty::NumHint, Ty::Number) | (Ty::Number, Ty::Int | Ty::NumHint) => Ty::Number,
        _ => Ty::Any,
    }
}

fn first_id(b: &Block) -> Option<u32> {
    let mut min: Option<u32> = None;
    walk_block(b, &mut |e| {
        min = Some(min.map_or(e.id, |m| m.min(e.id)));
    });
    min
}

/// Every function in a block, with its record.
fn collect_funcs<'b>(b: &'b Block, out: &mut Vec<(usize, &'b Func)>, t: &Types) {
    fn stmt<'b>(s: &'b Stmt, out: &mut Vec<(usize, &'b Func)>, t: &Types) {
        match &s.kind {
            StmtKind::LocalFunction { func, .. } | StmtKind::Function { func, .. } => {
                if let Some(&f) = t.func_of.get(&func.id) {
                    out.push((t.func_root(f), func));
                }
                collect_funcs(&func.body, out, t);
            }
            _ => {}
        }
        for_each_child_block(s, &mut |b| collect_funcs(b, out, t));
        for_each_expr(s, &mut |e| expr_funcs(e, out, t));
    }
    fn expr_funcs<'b>(e: &'b Expr, out: &mut Vec<(usize, &'b Func)>, t: &Types) {
        if let ExprKind::Function(func) = &e.kind {
            if let Some(&f) = t.func_of.get(&func.id) {
                out.push((t.func_root(f), func));
            }
            collect_funcs(&func.body, out, t);
            return;
        }
        for_each_sub(e, &mut |x| expr_funcs(x, out, t));
    }
    for s in &b.stmts {
        stmt(s, out, t);
    }
}

pub fn for_each_child_block<'b>(s: &'b Stmt, f: &mut dyn FnMut(&'b Block)) {
    match &s.kind {
        StmtKind::Do(b) | StmtKind::While { body: b, .. } | StmtKind::Repeat { body: b, .. } => {
            f(b)
        }
        StmtKind::NumFor { body, .. } | StmtKind::GenFor { body, .. } => f(body),
        StmtKind::If { arms, otherwise } => {
            for (_, b) in arms {
                f(b);
            }
            if let Some(b) = otherwise {
                f(b);
            }
        }
        _ => {}
    }
}

/// The expressions a statement holds directly, not inside its blocks.
pub fn for_each_expr<'b>(s: &'b Stmt, f: &mut dyn FnMut(&'b Expr)) {
    match &s.kind {
        StmtKind::Local { values, .. } => values.iter().for_each(&mut *f),
        StmtKind::Assign { targets, values } => {
            targets.iter().for_each(&mut *f);
            values.iter().for_each(&mut *f);
        }
        StmtKind::Compound { target, value, .. } => {
            f(target);
            f(value);
        }
        StmtKind::Call(e) => f(e),
        StmtKind::While { cond, .. } | StmtKind::Repeat { cond, .. } => f(cond),
        StmtKind::If { arms, .. } => arms.iter().for_each(|(c, _)| f(c)),
        StmtKind::NumFor {
            start, end, step, ..
        } => {
            f(start);
            f(end);
            if let Some(s) = step {
                f(s);
            }
        }
        StmtKind::GenFor { exprs, .. } => exprs.iter().for_each(&mut *f),
        StmtKind::Return(v) => v.iter().for_each(&mut *f),
        _ => {}
    }
}

pub fn for_each_sub<'b>(e: &'b Expr, f: &mut dyn FnMut(&'b Expr)) {
    match &e.kind {
        ExprKind::Interp(_, es) => es.iter().for_each(&mut *f),
        ExprKind::Table(fields) => {
            for fl in fields {
                match fl {
                    Field::Item(x) | Field::Named(_, x) => f(x),
                    Field::Keyed(k, x) => {
                        f(k);
                        f(x);
                    }
                }
            }
        }
        ExprKind::Paren(x)
        | ExprKind::Field(x, _)
        | ExprKind::Unary(_, x)
        | ExprKind::Cast(x, _) => f(x),
        ExprKind::Index(a, b) | ExprKind::Binary(_, a, b) => {
            f(a);
            f(b);
        }
        ExprKind::Call(c, args) => {
            f(c);
            args.iter().for_each(&mut *f);
        }
        ExprKind::Method(o, _, args) => {
            f(o);
            args.iter().for_each(&mut *f);
        }
        ExprKind::IfElse(arms, o) => {
            for (c, v) in arms {
                f(c);
                f(v);
            }
            f(o);
        }
        _ => {}
    }
}

/// Every expression in a block, not inside the functions it makes.
pub fn walk_block(b: &Block, f: &mut dyn FnMut(&Expr)) {
    fn ex(e: &Expr, f: &mut dyn FnMut(&Expr)) {
        f(e);
        if matches!(e.kind, ExprKind::Function(_)) {
            return;
        }
        for_each_sub(e, &mut |x| ex(x, f));
    }
    for s in &b.stmts {
        if matches!(
            s.kind,
            StmtKind::LocalFunction { .. } | StmtKind::Function { .. }
        ) {
            continue;
        }
        for_each_expr(s, &mut |e| ex(e, f));
        for_each_child_block(s, &mut |b| walk_block(b, f));
    }
}

// ---- Writing a unit.

/// How tightly each kind of Rivet expression binds, as `syntax/print.rs`.
const L_ANY: u8 = 0;
const L_COALESCE: u8 = 1;
const L_OR: u8 = 2;
const L_AND: u8 = 3;
const L_NOT: u8 = 4;
const L_CMP: u8 = 5;
const L_ADD: u8 = 7;
const L_MUL: u8 = 8;
const L_CAST: u8 = 9;
const L_UNARY: u8 = 10;
const L_POW: u8 = 11;
const L_POSTFIX: u8 = 12;

/// A Rivet expression's text and how tightly it binds.
#[derive(Debug, Clone)]
pub struct R {
    pub text: String,
    pub level: u8,
}

impl R {
    fn new(text: impl Into<String>, level: u8) -> R {
        R {
            text: text.into(),
            level,
        }
    }

    fn at(&self, level: u8) -> String {
        if self.level >= level {
            self.text.clone()
        } else {
            format!("({})", self.text)
        }
    }
}

pub struct Writer<'g, 'a> {
    g: &'g Game<'a>,
    unit: usize,
    out: String,
    indent: usize,
    comments: Vec<Comment>,
    next_comment: usize,
    pub notes: Vec<Note>,
    /// Names this file uses from other files: the file and the names.
    uses: BTreeSet<(String, String)>,
    /// Narrowed names written as their own `let`, so a read needs no `!`.
    shadowed: HashSet<usize>,
    /// While a `pcall`'s `else` is written as `Err(e) =>`: its value's
    /// variable, which there holds the error, and the error's name.
    error_of: Option<(usize, String)>,
    /// Fields narrowed by an `if let`: the name's root variable and the
    /// field, and the name the `if let` gives it.
    paths: Vec<((usize, String), String)>,
    /// Those the `if` just read will narrow, for its body.
    pending_paths: Vec<((usize, String), String)>,
    /// Inside a function value, which can't wait.
    in_closure: u32,
    /// The current function's results, and whether it waits.
    ret_stack: Vec<(Option<usize>, bool)>,
    /// The loops around, each with `ret_stack`'s length inside it and
    /// whether `continue` goes to its next pass (not a `repeat`'s).
    loops: Vec<(usize, bool)>,
    /// Names given to temporaries.
    temp: u32,
    /// Luau modules of the place this file uses, kept as Luau: by unit,
    /// each name it reads and its declaration.
    luau_uses: std::collections::BTreeMap<usize, std::collections::BTreeMap<String, String>>,
    /// Luau modules of the place kept as Luau that this server file
    /// requires at its top level for what they do, in order: `use "@game/..."`.
    luau_runs: Vec<usize>,
    /// Untyped names given a shape where they are made: `[any]` or
    /// `[string: any]`, by their root variable.
    cast_vars: HashMap<usize, &'static str>,
    /// The last line of the Luau written so far, for its blank lines.
    last: u32,
    /// The next statement is the last of a function's body: a `return v`
    /// there is `v`.
    tail: bool,
    /// A `local` folded into the `if let` after it: its root variable and
    /// its value as Rivet.
    fold: Option<(usize, String)>,
    pub client_unit: bool,
}

impl<'g, 'a> Writer<'g, 'a> {
    pub fn new(g: &'g Game<'a>, unit: usize) -> Writer<'g, 'a> {
        Writer {
            g,
            unit,
            out: String::new(),
            indent: 0,
            comments: g.units[unit].chunk.comments.clone(),
            next_comment: 0,
            notes: Vec::new(),
            uses: BTreeSet::new(),
            shadowed: HashSet::new(),
            error_of: None,
            paths: Vec::new(),
            pending_paths: Vec::new(),
            in_closure: 0,
            ret_stack: Vec::new(),
            loops: Vec::new(),
            temp: 0,
            luau_uses: Default::default(),
            luau_runs: Vec::new(),
            cast_vars: HashMap::new(),
            last: 0,
            tail: false,
            fold: None,
            client_unit: g.sides[unit] == Side::Client,
        }
    }

    fn note(&mut self, line: u32, text: impl Into<String>, blocks: bool) {
        let note = Note {
            unit: self.unit,
            line,
            text: text.into(),
            blocks,
        };
        if !self.notes.contains(&note) {
            self.notes.push(note);
        }
    }

    fn line(&mut self, text: &str) {
        for _ in 0..self.indent {
            self.out.push_str("    ");
        }
        self.out.push_str(text);
        self.out.push('\n');
    }

    /// Comments that come before `line`, each on its own line.
    /// A blank line where the Luau has one before `line`.
    fn gap(&mut self, line: u32) {
        if self.last > 0
            && line > self.last + 1
            && !self.out.is_empty()
            && !self.out.ends_with("{\n")
            && !self.out.ends_with("\n\n")
        {
            self.out.push('\n');
        }
    }

    fn comments_before(&mut self, line: u32) {
        while let Some(c) = self.comments.get(self.next_comment) {
            if c.line >= line {
                break;
            }
            let c = c.clone();
            self.next_comment += 1;
            self.gap(c.line);
            self.last = c.end_line;
            for t in &c.text {
                let t = t.trim_end();
                if t.trim().is_empty() {
                    self.line("--");
                } else if t.starts_with(' ') || t.starts_with('-') {
                    self.line(&format!("--{t}"));
                } else {
                    self.line(&format!("-- {t}"));
                }
            }
        }
    }

    /// A comment after code on `line`, put after the last line written.
    fn trailing(&mut self, line: u32) {
        while let Some(c) = self.comments.get(self.next_comment) {
            if c.line != line || !c.trailing {
                break;
            }
            let c = c.clone();
            self.next_comment += 1;
            if self.out.ends_with('\n') {
                self.out.pop();
                let t = c.text.join(" ");
                let t = t.trim_end();
                if t.starts_with(' ') {
                    let _ = write!(self.out, " --{t}");
                } else {
                    let _ = write!(self.out, " -- {t}");
                }
                self.out.push('\n');
            }
        }
    }

    fn ty(&self, e: &Expr) -> Ty {
        // A name narrowed where the narrowing isn't written reads as the
        // name it narrows.
        if let Some(&v) = self.g.t.expr_var.get(&e.id) {
            if let Some((of, _)) = &self.error_of
                && root_var(self.g.t, v) == *of
            {
                return Ty::Str;
            }
            let mut v = v;
            loop {
                let var = &self.g.t.vars[v];
                match var.narrows {
                    Some((of, _)) if !self.shadowed.contains(&v) => v = of,
                    _ => break,
                }
            }
            let t = self.g.t.final_ty(self.g.t.vars[v].node);
            if self.g.forced.contains(&v) {
                return t.strip();
            }
            return t;
        }
        let t = match self.g.t.expr_node.get(&e.id) {
            Some(&n) => self.g.t.final_ty(n),
            None => Ty::Dyn,
        };
        // A map's entry, read by name, may be missing in Rivet.
        if let ExprKind::Field(obj, _) = &e.kind
            && matches!(
                self.g.role_of(&self.ty(obj)),
                Some((_, Role::Map | Role::AnyMap))
            )
            && !t.is_opt()
        {
            return Ty::Opt(Box::new(t));
        }
        // A module's field set inside a function is `nil` until then,
        // unless it holds a plain value, which starts at its zero; one an
        // `if let` narrowed isn't.
        if let ExprKind::Field(obj, f) = &e.kind
            && self.g.state_of(&self.ty(obj), f).is_some()
            && !t.is_opt()
            && !matches!(t, Ty::Int | Ty::Number | Ty::NumHint | Ty::Str | Ty::Bool)
            && !self.path_narrowed(obj, f)
        {
            return Ty::Opt(Box::new(t));
        }
        t
    }

    /// Whether an `if let` or a `?? return` narrowed `obj.f` here.
    fn path_narrowed(&self, obj: &Expr, f: &str) -> bool {
        let ExprKind::Name(_) = &obj.kind else {
            return false;
        };
        let Some(&v) = self.g.t.expr_var.get(&obj.id) else {
            return false;
        };
        let key = (root_var(self.g.t, v), f.to_string());
        self.paths.iter().any(|(k, _)| *k == key)
    }

    fn node_ty(&self, n: N) -> Ty {
        self.g.t.final_ty(n)
    }

    /// Writes the unit, its uses first.
    pub fn write(mut self) -> (String, Vec<Note>) {
        let unit = &self.g.units[self.unit];
        let body = unit.chunk.body.clone();
        // The structs whose first table this unit makes.
        let structs: Vec<Struct> = self
            .g
            .structs()
            .iter()
            .filter(|(t, _, _)| self.table_unit(*t) == Some(self.unit))
            .cloned()
            .collect();
        for (t, name, fields) in &structs {
            self.struct_def(*t, name, fields, &body);
        }
        self.state_vars();
        match unit.kind {
            UnitKind::Client => {
                self.line("client {");
                self.indent += 1;
                self.block_body(&body.stmts, body.end_line, true);
                self.indent -= 1;
                self.line("}");
            }
            _ => {
                if self.client_unit {
                    self.client_module(&body);
                } else {
                    self.block_body(&body.stmts, body.end_line, true);
                }
            }
        }
        self.comments_before(u32::MAX);
        let mut head = String::new();
        let mut by_file: Vec<(String, Vec<String>)> = Vec::new();
        for (f, n) in &self.uses {
            match by_file.last_mut() {
                Some((lf, names)) if lf == f => names.push(n.clone()),
                _ => by_file.push((f.clone(), vec![n.clone()])),
            }
        }
        for (f, names) in by_file {
            let _ = writeln!(head, "use {}.{{{}}}", f, names.join(", "));
        }
        for u in std::mem::take(&mut self.luau_runs) {
            let _ = writeln!(head, "use \"@game/{}\"", self.g.units[u].path.join("/"));
        }
        for (u, decls) in std::mem::take(&mut self.luau_uses) {
            let _ = writeln!(
                head,
                "use \"@game/{}\" as {} {{",
                self.g.units[u].path.join("/"),
                self.g.luau_alias(u)
            );
            for d in decls.values() {
                let _ = writeln!(head, "    {d}");
            }
            head.push_str("}\n");
        }
        if !head.is_empty() {
            head.push('\n');
        }
        (head + &self.out, self.notes)
    }

    /// Each field of this file's module first set inside a function: a
    /// `var` here, `nil` until it is set, or a plain value's zero.
    fn state_vars(&mut self) {
        let mut fields: Vec<(String, (usize, String))> = Vec::new();
        for ((r, f), &read) in &self.g.state {
            if !read {
                continue;
            }
            if let Some((name, u)) = self.g.flat_name(*r, f)
                && *u == self.unit
            {
                fields.push((name.clone(), (*r, f.clone())));
            }
        }
        fields.sort();
        for (name, (r, f)) in fields {
            let Some(n) = self.g.t.field_of(r, &f) else {
                continue;
            };
            let ty = self.node_ty(n).strip();
            let (ty_text, value) = match &ty {
                Ty::Int => (None, "0".to_string()),
                Ty::Number | Ty::NumHint => (Some("number".to_string()), "0".into()),
                Ty::Str => (None, "\"\"".into()),
                Ty::Bool => (None, "false".into()),
                t => (Some(format!("{}?", self.g.ty_text(t))), "nil".into()),
            };
            if value != "nil" {
                let line = self.first_set_line(r, &f);
                self.note(
                    line,
                    format!("`{f}` is first set inside a function: Rivet's `var {name}` starts at `{value}`, where Luau's field starts as `nil`"),
                    false,
                );
            }
            // Another file reads it.
            let public = self.g.units.iter().enumerate().any(|(u, unit)| {
                if u == self.unit {
                    return false;
                }
                let mut found = false;
                walk_all(&unit.chunk.body, &mut |e| {
                    if let ExprKind::Field(o, f2) = &e.kind
                        && *f2 == f
                        && matches!(self.g.role_of(&self.ty(o)), Some((x, _)) if x == r)
                    {
                        found = true;
                    }
                });
                found
            });
            let p = if public { "pub " } else { "" };
            let side = if self.client_unit { "client " } else { "" };
            let typed = ty_text.map(|t| format!(": {t}")).unwrap_or_default();
            self.line(&format!("{p}{side}var {name}{typed} = {value}"));
        }
        if !self.out.is_empty() && !self.out.ends_with("\n\n") {
            self.line("");
        }
    }

    /// The line of the first set of a module's field in this file.
    fn first_set_line(&self, r: usize, f: &str) -> u32 {
        let mut line = u32::MAX;
        walk_stmts(&self.g.units[self.unit].chunk.body, &mut |s| {
            let targets: Vec<&Expr> = match &s.kind {
                StmtKind::Assign { targets, .. } => targets.iter().collect(),
                StmtKind::Compound { target, .. } => vec![target],
                _ => Vec::new(),
            };
            for t in targets {
                if let ExprKind::Field(o, f2) = &t.kind
                    && f2 == f
                    && matches!(self.g.role_of(&self.ty(o)), Some((x, _)) if x == r)
                {
                    line = line.min(s.line);
                }
            }
        });
        if line == u32::MAX { 1 } else { line }
    }

    fn table_unit(&self, t: usize) -> Option<usize> {
        let tab = &self.g.t.tables[t];
        if let Some(a) = &tab.alias {
            for (u, unit) in self.g.units.iter().enumerate() {
                if unit
                    .chunk
                    .body
                    .stmts
                    .iter()
                    .any(|s| matches!(&s.kind, StmtKind::TypeAlias { name, .. } if name == a))
                {
                    return Some(u);
                }
            }
        }
        let made = *self.g.made_first.get(&self.g.t.table_root(t))?;
        self.g.unit_of_expr(made)
    }

    fn struct_def(&mut self, t: usize, name: &str, fields: &[(String, String, N)], _body: &Block) {
        let role = self.g.roles.get(&self.g.t.table_root(t)).cloned();
        let public = if self.g.units[self.unit].kind == UnitKind::Module {
            "pub "
        } else {
            ""
        };
        self.line(&format!("{public}struct {name} {{"));
        self.indent += 1;
        for (_, rname, n) in fields {
            let ty = self.node_ty(*n);
            if matches!(ty.strip(), Ty::Func(_)) && matches!(role, Some(Role::Class(_))) {
                continue;
            }
            let text = self.g.ty_text(&ty);
            let default = self.field_default(name, rname, &ty);
            match default {
                Some(d) => self.line(&format!("{rname}: {text} = {d}")),
                None => self.line(&format!("{rname}: {text}")),
            }
        }
        // A class's functions.
        if let Some(Role::Class(_)) = role {
            let class_table = self
                .g
                .t
                .tables
                .iter()
                .enumerate()
                .find(|(i, tab)| {
                    tab.is_class
                        && self.g.roles.get(&self.g.t.table_root(*i))
                            == Some(&Role::Class(name.to_string()))
                })
                .map(|(i, _)| self.g.t.table_root(i));
            if let Some(ct) = class_table {
                self.class_methods(ct, name);
            }
        }
        self.indent -= 1;
        self.line("}");
        self.line("");
    }

    /// A field's default: `nil` for one that may be missing, and the
    /// zero of its type for a class's object, whose fields are set after it
    /// is made.
    fn field_default(&self, sname: &str, field: &str, ty: &Ty) -> Option<String> {
        if ty.is_opt() || matches!(ty, Ty::Never) {
            return Some("nil".into());
        }
        // Fields every constructor of the struct sets need no default.
        let set_everywhere = self.made_everywhere(sname, field);
        if set_everywhere {
            return None;
        }
        Some(match ty {
            Ty::Int => "0".into(),
            Ty::Number | Ty::NumHint => "0.0".into(),
            Ty::Str => "\"\"".into(),
            Ty::Bool => "false".into(),
            Ty::Table(_) => match self.g.role_of(ty).map(|x| x.1) {
                Some(Role::List) => "[]".into(),
                Some(Role::Map | Role::AnyMap) => "[:]".into(),
                _ => return None,
            },
            _ => return None,
        })
    }

    fn made_everywhere(&self, sname: &str, field: &str) -> bool {
        let t = self.g.t;
        let mut any = false;
        for (i, tab) in t.tables.iter().enumerate() {
            let r = t.table_root(i);
            if !matches!(self.g.roles.get(&r), Some(Role::Struct(n)) if n == sname) {
                continue;
            }
            for &m in &tab.made_at {
                any = true;
                if !self.constructor_has(m, field) {
                    return false;
                }
            }
        }
        any
    }

    fn constructor_has(&self, expr_id: u32, field: &str) -> bool {
        self.g
            .constructors
            .get(&expr_id)
            .is_some_and(|names| names.iter().any(|n| n == field))
    }

    fn class_methods(&mut self, ct: usize, _name: &str) {
        let fields = self.g.t.tables[ct].fields.clone();
        for (fname, n) in fields {
            if fname == "__index" {
                continue;
            }
            let Ty::Func(f) = self.node_ty(n).strip() else {
                continue;
            };
            let froot = self.g.t.func_root(f);
            let Some(id) = self.g.t.funcs[froot].id else {
                continue;
            };
            let Some((func, method)) = self.find_function(id) else {
                continue;
            };
            self.line("");
            self.function_def(&snake(&fname), &func, method, false);
        }
    }

    /// How a name of a module kept as Luau is declared where Rivet uses
    /// it: a function with its types, or a value's type, each in Luau's
    /// own values.
    fn luau_decl(&self, table: usize, name: &str) -> String {
        let Some(n) = self.g.t.tables[table]
            .fields
            .iter()
            .find(|(f, _)| f == name)
            .map(|(_, n)| *n)
        else {
            return format!("let {name}: any");
        };
        let ty = self.g.t.final_ty(n);
        if let Ty::Func(f) = ty.strip() {
            let info = &self.g.t.funcs[self.g.t.func_root(f)];
            let names: Vec<String> = info
                .id
                .and_then(|id| self.find_function(id))
                .map(|(func, method)| {
                    let mut ps: Vec<String> = func.params.iter().map(|b| snake(&b.name)).collect();
                    if method {
                        ps.insert(0, "self_".into());
                    }
                    ps
                })
                .unwrap_or_default();
            let ps: Vec<String> = info
                .params
                .iter()
                .enumerate()
                .map(|(i, p)| {
                    let pn = names
                        .get(i)
                        .cloned()
                        .unwrap_or_else(|| format!("p{}", i + 1));
                    format!("{pn}: {}", self.g.luau_ty_text(&self.g.t.final_ty(*p)))
                })
                .collect();
            let rets: Vec<String> = info
                .rets
                .iter()
                .map(|r| self.g.luau_ty_text(&self.g.t.final_ty(*r)))
                .collect();
            let ret = match rets.len() {
                0 => String::new(),
                1 if self.g.t.final_ty(info.rets[0]) == Ty::Nil => String::new(),
                1 => format!(" -> {}", rets[0]),
                _ => format!(" -> ({})", rets.join(", ")),
            };
            return format!("fn {name}({}){ret}", ps.join(", "));
        }
        format!("let {name}: {}", self.g.luau_ty_text(&ty))
    }

    fn find_function(&self, id: u32) -> Option<(Func, bool)> {
        for u in self.g.units {
            let mut found = None;
            find_func(&u.chunk.body, id, &mut found);
            if let Some(x) = found {
                return Some(x);
            }
        }
        None
    }

    /// A module that runs only on clients: its lines in `client { }`, its
    /// functions `client fn`.
    fn client_module(&mut self, body: &Block) {
        self.block_body(&body.stmts, body.end_line, true);
    }

    fn block_body(&mut self, stmts: &[Stmt], end_line: u32, top: bool) {
        let mut i = 0;
        let tail = std::mem::take(&mut self.tail);
        while i < stmts.len() {
            let s = &stmts[i];
            self.comments_before(s.line);
            self.gap(s.line);
            self.tail = tail && i + 1 == stmts.len() && matches!(s.kind, StmtKind::Return(_));
            let used = self.stmt(stmts, i, top);
            self.tail = false;
            if stmts[i].line == stmts[i + used - 1].end_line {
                self.trailing(s.line);
            }
            self.last = self.last.max(stmts[i + used - 1].end_line);
            i += used;
        }
        self.comments_before(end_line);
    }

    fn block(&mut self, b: &Block) {
        let paths = self.paths.len();
        self.block_inner(b);
        self.paths.truncate(paths);
    }

    fn block_inner(&mut self, b: &Block) {
        self.indent += 1;
        self.block_body(&b.stmts, b.end_line, false);
        self.indent -= 1;
    }

    /// Writes the statement at `i`, and gives how many statements it took.
    fn stmt(&mut self, stmts: &[Stmt], i: usize, top: bool) -> usize {
        let s = &stmts[i];
        match &s.kind {
            StmtKind::Local {
                names,
                values,
                is_const,
            } => {
                // A remote made by hand, or found, is Rivet's own.
                if let [b] = names.as_slice()
                    && let Some(&v) = self.g.t.binding_var.get(&b.id)
                    && self.g.remote_var(v).is_some()
                {
                    return 1;
                }
                if let Some(n) = self.lifetime_local(stmts, i) {
                    return n;
                }
                if let Some(n) = self.instance_tree(stmts, i) {
                    return n;
                }
                if let Some(n) = self.instance_new(stmts, i) {
                    return n;
                }
                if let Some(n) = self.pcall_local(stmts, i) {
                    return n;
                }
                if let Some(n) = self.if_let_local(stmts, i, top) {
                    return n;
                }
                // `local x = f()` then `if not x then return end`.
                if names.len() == 1
                    && values.len() == 1
                    && let Some(next) = stmts.get(i + 1)
                    && let StmtKind::If {
                        arms,
                        otherwise: None,
                    } = &next.kind
                {
                    let bound = self.g.t.binding_var.get(&names[0].id).copied();
                    let narrows_it =
                        self.exit_var(&arms[0].0).map(|v| root_var(self.g.t, v)) == bound;
                    if arms.len() == 1
                        && bound.is_some()
                        && narrows_it
                        && infer::ends_early(&arms[0].1)
                        && !self.is_dropped_local(&values[0], bound)
                        && self
                            .early_exit(next, &arms[0].0, &arms[0].1, Some(&values[0]))
                            .is_some()
                    {
                        return 2;
                    }
                }
                self.local(s, names, values, *is_const, top);
                1
            }
            StmtKind::LocalFunction { name, func } => {
                let b = self.g.t.binding_var.get(&func.id).copied();
                let rname = b.map(|v| self.g.var_name(v)).unwrap_or_else(|| snake(name));
                let public = top && self.is_exported_var(b);
                self.function_def(&rname, func, false, public);
                1
            }
            StmtKind::Function { path, method, func } => {
                self.function_stmt(s, path, method.as_deref(), func, top);
                1
            }
            StmtKind::Assign { targets, values } => {
                self.assign(s, targets, values);
                1
            }
            StmtKind::Compound { target, op, value } => {
                let t = self.place(target);
                let v = self.expr(value, L_ANY);
                if *op == BinOp::Concat {
                    let cur = self.expr(target, L_POSTFIX);
                    let joined = format!("\"{{{}}}{{{}}}\"", cur.text, v.text);
                    self.line(&format!("{t} = {joined}"));
                } else {
                    let sym = match op {
                        BinOp::Add => "+=",
                        BinOp::Sub => "-=",
                        BinOp::Mul => "*=",
                        BinOp::Div => "/=",
                        BinOp::IDiv => "//=",
                        BinOp::Mod => "%=",
                        BinOp::Pow => "^=",
                        _ => "+=",
                    };
                    let rhs = self.value(value, &v);
                    // A number that changes an int, as Roblox's int
                    // properties take one: its whole part.
                    let rhs = if matches!(self.target_ty(target).strip(), Ty::Int)
                        && matches!(self.ty(value).strip(), Ty::Number)
                        && matches!(op, BinOp::Add | BinOp::Sub | BinOp::Mul)
                    {
                        format!("math.floor({rhs})")
                    } else {
                        rhs
                    };
                    self.line(&format!("{t} {sym} {rhs}"));
                }
                1
            }
            StmtKind::Call(e) => {
                if top && let Some(u) = self.required_for_itself(e) {
                    // A module required for what it does: a Rivet file runs
                    // with the game, and one kept as Luau runs from `use`.
                    if self.g.kept.contains(&u) && !self.luau_runs.contains(&u) {
                        self.luau_runs.push(u);
                    }
                    return 1;
                }
                self.call_stmt(s, e);
                1
            }
            StmtKind::Do(b) => {
                // A block of its own: its names stay inside.
                self.line("if true {");
                self.block(b);
                self.line("}");
                1
            }
            StmtKind::While { cond, body } => {
                if matches!(cond.kind, ExprKind::True) {
                    self.line("loop {");
                } else {
                    let c = self.cond(cond);
                    self.line(&format!("while {c} {{"));
                }
                self.loops.push((self.ret_stack.len(), true));
                self.block(body);
                self.loops.pop();
                self.line("}");
                1
            }
            StmtKind::Repeat { body, cond } => {
                self.line("loop {");
                self.indent += 1;
                self.loops.push((self.ret_stack.len(), false));
                self.block_body(&body.stmts, body.end_line, false);
                self.loops.pop();
                let c = self.cond(cond);
                self.line(&format!("if {c} {{"));
                self.line("    break");
                self.line("}");
                self.indent -= 1;
                self.line("}");
                1
            }
            StmtKind::If { arms, otherwise } => {
                self.if_stmt(s, arms, otherwise.as_ref());
                1
            }
            StmtKind::NumFor {
                var,
                start,
                end,
                step,
                body,
            } => {
                self.num_for(var, start, end, step.as_ref(), body);
                1
            }
            StmtKind::GenFor { vars, exprs, body } => {
                self.gen_for(s, vars, exprs, body);
                1
            }
            StmtKind::Return(values) => {
                if self.ret_stack.is_empty() {
                    // A module's value: its names are the file's own.
                    if self.g.units[self.unit].kind == UnitKind::Module {
                        self.module_return(s, values);
                        return 1;
                    }
                }
                if values.is_empty() {
                    if !self.tail {
                        self.line("return");
                    }
                } else {
                    let vs = self.ret_values(values);
                    if self.tail {
                        self.line(&vs);
                    } else {
                        self.line(&format!("return {vs}"));
                    }
                }
                1
            }
            StmtKind::Break => {
                self.line("break");
                1
            }
            StmtKind::Continue => {
                self.line("continue");
                1
            }
            StmtKind::TypeAlias { .. } => 1,
            StmtKind::TypeFunction { name } => {
                self.note(
                    s.line,
                    format!("the type function `{name}` has no Rivet form"),
                    false,
                );
                1
            }
        }
    }

    fn is_exported_var(&self, v: Option<usize>) -> bool {
        let Some(v) = v else { return false };
        // A name another file reads through the module's table is
        // exported where that table is written.
        let _ = v;
        false
    }

    fn ret_values(&mut self, values: &[Expr]) -> String {
        let vs: Vec<String> = values.iter().map(|v| self.value_expr(v)).collect();
        if vs.len() == 1 {
            // `return f()` of a function giving several gives them all.
            vs[0].clone()
        } else {
            format!("({})", vs.join(", "))
        }
    }

    fn module_return(&mut self, s: &Stmt, values: &[Expr]) {
        let Some(v) = values.first() else { return };
        let t = self.ty(v);
        match self.g.role_of(&t) {
            Some((_, Role::Namespace(_) | Role::Class(_))) => {}
            _ => {
                if let ExprKind::Function(_) = &v.kind {
                    self.note(s.line, "a module that gives back a function", true);
                } else if let ExprKind::Name(_) = &v.kind {
                    if matches!(t.strip(), Ty::Func(_)) {
                        // A module that is its function: callers call it.
                    } else {
                        let e = self.value_expr(v);
                        self.line(&format!("pub let value = {e}"));
                    }
                } else {
                    let e = self.value_expr(v);
                    self.line(&format!("pub let value = {e}"));
                }
            }
        }
    }

    // ---- Locals.

    fn local(&mut self, s: &Stmt, names: &[Binding], values: &[Expr], is_const: bool, top: bool) {
        let vars: Vec<Option<usize>> = names
            .iter()
            .map(|b| self.g.t.binding_var.get(&b.id).copied())
            .collect();
        // `local Players = game:GetService("Players")` and `require`s are
        // names Rivet has already.
        if names.len() == 1 && values.len() == 1 && self.is_dropped_local(&values[0], vars[0]) {
            return;
        }
        // A module's own table, `local M = {}`.
        if names.len() == 1
            && let Some(v) = vars[0]
        {
            let ty = self.node_ty(self.g.t.vars[v].node);
            if let Some((_, Role::Namespace(_) | Role::Class(_))) = self.g.role_of(&ty)
                && values.len() == 1
                && matches!(values[0].kind, ExprKind::Table(ref f) if f.is_empty() || f.iter().all(|x| matches!(x, Field::Named(_, e) if matches!(e.kind, ExprKind::Function(_)))))
            {
                if let ExprKind::Table(fields) = &values[0].kind {
                    for f in fields {
                        if let Field::Named(n, e) = f
                            && let ExprKind::Function(func) = &e.kind
                        {
                            let fname = self.flat_field(&ty, n).unwrap_or_else(|| snake(n));
                            self.function_def(&fname, func, false, true);
                        }
                    }
                }
                return;
            }
        }
        let side = if top && self.client_unit && self.g.units[self.unit].kind == UnitKind::Module {
            "client "
        } else {
            ""
        };
        // Several names from one call that gives several values.
        if names.len() > 1 && values.len() == 1 {
            let set = vars
                .iter()
                .any(|v| v.is_some_and(|v| self.g.t.vars[v].sets > 0));
            let kw = if set { "var" } else { "let" };
            let ns: Vec<String> = vars
                .iter()
                .map(|v| match v {
                    Some(v) if self.is_read(*v) => self.g.var_name(*v),
                    _ => "_".into(),
                })
                .collect();
            let e = self.expr(&values[0], L_ANY);
            self.line(&format!("{side}{kw} ({}) = {}", ns.join(", "), e.text));
            return;
        }
        for (i, b) in names.iter().enumerate() {
            let Some(v) = vars[i] else { continue };
            let var = &self.g.t.vars[v];
            let ty = self.node_ty(var.node);
            let name = self.g.var_name(v);
            let kw = if var.sets > 0 && !is_const {
                "var"
            } else {
                "let"
            };
            match values.get(i) {
                Some(e) if self.g.forced.contains(&v) => {
                    let r = self.expr(e, L_POSTFIX);
                    self.line(&format!("{side}{kw} {name} = {}!", r.at(L_POSTFIX)));
                }
                Some(e) if self.dyn_shape(var.node).is_some() && var.sets == 0 => {
                    let shape = self.dyn_shape(var.node).unwrap();
                    let r = self.expr(e, L_CAST);
                    let empty = if shape == "[any]" { "[]" } else { "[:]" };
                    self.cast_vars.insert(v, shape);
                    self.line(&format!(
                        "{side}{kw} {name} = {} as? {shape} ?? {empty}",
                        r.at(L_CAST)
                    ));
                }
                Some(e) => {
                    let et = self.ty(e);
                    let mut text = self.value_into(e, &ty);
                    let needs_type = self.needs_annotation(e, &et, &ty);
                    if needs_type
                        && matches!(ty.strip(), Ty::Number | Ty::NumHint)
                        && let ExprKind::Number(v, raw) = &e.kind
                        && v.fract() == 0.0
                        && !raw.contains('.')
                        && !raw.contains(['e', 'E', 'x', 'b'])
                    {
                        text = format!("{raw}.0");
                        self.line(&format!("{side}{kw} {name} = {text}"));
                        continue;
                    }
                    if needs_type {
                        let tt = self.g.ty_text(&ty);
                        self.line(&format!("{side}{kw} {name}: {tt} = {text}"));
                    } else {
                        self.line(&format!("{side}{kw} {name} = {text}"));
                    }
                }
                None => {
                    let tt = self.g.ty_text(&ty);
                    let tt = if tt.ends_with('?') || tt == "any" {
                        tt
                    } else {
                        format!("{tt}?")
                    };
                    self.line(&format!("{side}var {name}: {tt} = nil"));
                }
            }
            let _ = (s, b);
        }
    }

    /// The table an untyped value is used as: a list, counted with `#`
    /// or walked with `ipairs`, or a table read by field names that no
    /// Roblox class has.
    fn dyn_shape(&self, n: N) -> Option<&'static str> {
        if !matches!(self.g.t.final_ty(n), Ty::Dyn) {
            return None;
        }
        let wants = &self.g.t.nodes[n].wants;
        if wants.contains(&infer::Want::List) {
            return Some("[any]");
        }
        let table_like = wants.iter().any(|w| match w {
            infer::Want::Member(m) => m.chars().next().is_some_and(|c| c.is_lowercase()),
            _ => false,
        });
        table_like.then_some("[string: any]")
    }

    /// The shape an expression's name was given where it was made.
    fn cast_of(&self, e: &Expr) -> Option<&'static str> {
        let mut v = *self.g.t.expr_var.get(&e.id)?;
        loop {
            if let Some(&c) = self.cast_vars.get(&v) {
                return Some(c);
            }
            v = self.g.t.vars[v].narrows?.0;
        }
    }

    fn is_read(&self, v: usize) -> bool {
        self.g.t.expr_var.iter().any(|(_, &x)| {
            let mut x = x;
            loop {
                if x == v {
                    return true;
                }
                match self.g.t.vars[x].narrows {
                    Some((of, _)) => x = of,
                    None => return false,
                }
            }
        })
    }

    /// Whether `let x = e` needs its type written: Rivet would give it
    /// another.
    fn needs_annotation(&self, e: &Expr, et: &Ty, ty: &Ty) -> bool {
        match &e.kind {
            ExprKind::Nil => return true,
            ExprKind::Table(f) if f.is_empty() => return true,
            _ => {}
        }
        let (a, b) = (self.g.ty_text(et), self.g.ty_text(ty));
        a != b && b != "any"
    }

    /// Locals Rivet has no need of: services, `require`s, `script`.
    fn is_dropped_local(&self, e: &Expr, v: Option<usize>) -> bool {
        match &e.kind {
            ExprKind::Method(o, m, args) if m == "GetService" && args.len() == 1 => {
                matches!(&o.kind, ExprKind::Name(n) if n == "game")
            }
            ExprKind::Call(f, _) if matches!(&f.kind, ExprKind::Name(n) if n == "require") => {
                self.g.t.requires.contains_key(&e.id) || v.is_some()
            }
            ExprKind::Field(o, n) if matches!(&o.kind, ExprKind::Name(g) if g == "game") => {
                roblox::api()
                    .class(n)
                    .is_some_and(|k| roblox::api().classes[k].service)
            }
            ExprKind::Name(n) if n == "workspace" => true,
            _ => {
                // A local that only names a folder to require from.
                let Some(v) = v else { return false };
                let ty = self.node_ty(self.g.t.vars[v].node);
                if matches!(ty.strip(), Ty::Class(k) if matches!(roblox::api().classes[k].name.as_str(), "LuaSourceContainer"))
                {
                    return true;
                }
                self.only_in_requires(v)
            }
        }
    }

    /// Whether every read of `v` is in the path of a `require`, or in the
    /// value of a `local` that is: `local modules = script.Parent.Modules`,
    /// then `local m = modules.Coins` and `require(m)`.
    fn only_in_requires(&self, v: usize) -> bool {
        let body = &self.g.units[self.unit].chunk.body;
        let mut inside: HashSet<u32> = HashSet::new();
        walk_all(body, &mut |e| {
            if let ExprKind::Call(f, args) = &e.kind
                && matches!(&f.kind, ExprKind::Name(n) if n == "require")
            {
                for a in args {
                    walk_expr(a, &mut |x| {
                        inside.insert(x.id);
                    });
                }
            }
        });
        let reads_of = |x: usize| -> Vec<u32> {
            self.g
                .t
                .expr_var
                .iter()
                .filter(|(_, y)| root_var(self.g.t, **y) == x)
                .map(|(&id, _)| id)
                .collect()
        };
        // The top-level `local`s that only lead to a `require`, found until
        // no more are.
        let mut leads: HashSet<usize> = HashSet::new();
        loop {
            let mut more = false;
            for s in &body.stmts {
                let StmtKind::Local { names, values, .. } = &s.kind else {
                    continue;
                };
                let ([b], [value]) = (names.as_slice(), values.as_slice()) else {
                    continue;
                };
                let Some(&x) = self.g.t.binding_var.get(&b.id) else {
                    continue;
                };
                let reads = reads_of(x);
                if leads.contains(&x)
                    || reads.is_empty()
                    || !reads.iter().all(|id| inside.contains(id))
                {
                    continue;
                }
                leads.insert(x);
                walk_expr(value, &mut |e| {
                    inside.insert(e.id);
                });
                more = true;
            }
            if !more {
                break;
            }
        }
        let reads = reads_of(v);
        !reads.is_empty() && reads.iter().all(|id| inside.contains(id))
    }

    fn flat_field(&self, ty: &Ty, name: &str) -> Option<String> {
        let (r, _) = self.g.role_of(ty)?;
        self.g.flat_name(r, name).map(|(n, _)| n.clone())
    }

    // ---- Lifetimes.

    /// `local t = Trove.new()`, with `t:AttachToInstance(x)` right after
    /// it, and `local c = event:Connect(f)`: Rivet's lifetimes. A
    /// connection added to a trove and read nowhere else is `until t`.
    fn lifetime_local(&mut self, stmts: &[Stmt], i: usize) -> Option<usize> {
        let StmtKind::Local { names, values, .. } = &stmts[i].kind else {
            return None;
        };
        if names.len() != 1 || values.len() != 1 {
            return None;
        }
        let v = *self.g.t.binding_var.get(&names[0].id)?;
        let name = self.g.var_name(v);
        // A list of connections.
        if self.g.t.lifetime_vars.contains(&v) {
            self.line(&format!("let {name} = Lifetime()"));
            return Some(1);
        }
        if self.is_trove_new(&values[0]) {
            if let Some(Stmt {
                kind: StmtKind::Call(c),
                line,
                ..
            }) = stmts.get(i + 1)
                && let ExprKind::Method(o, m, args) = &c.kind
            {
                let on_it = self.g.t.expr_var.get(&o.id).map(|&x| root_var(self.g.t, x)) == Some(v);
                if m == "AttachToInstance" && args.len() == 1 && on_it {
                    let owner = self.value_expr(&args[0]);
                    self.line(&format!("let {name} = Lifetime(within: {owner})"));
                    self.trailing(*line);
                    return Some(2);
                }
            }
            self.line(&format!("let {name} = Lifetime()"));
            return Some(1);
        }
        let ExprKind::Method(sig, m, args) = &values[0].kind else {
            return None;
        };
        if !(m == "Connect" || m == "Once")
            || args.len() != 1
            || !matches!(self.ty(sig).strip(), Ty::Event(_))
        {
            return None;
        }
        let reads = self.reads_of(v);
        let adds = self.lifetime_adds(v);
        let until = if adds.len() == 1 && reads == 1 {
            self.g.var_name(adds[0])
        } else {
            let within = adds
                .first()
                .map(|t| format!("within: {}", self.g.var_name(*t)))
                .unwrap_or_default();
            self.line(&format!("let {name} = Lifetime({within})"));
            name.clone()
        };
        self.on(&stmts[i], sig, &args[0], m == "Once", Some(until));
        Some(1)
    }

    /// `table.insert(conns, event:Connect(f))` of a list of connections:
    /// its variable, the event, `Connect` or `Once`, and `f`.
    fn lifetime_insert<'e>(&self, e: &'e Expr) -> Option<(usize, &'e Expr, &'e str, &'e Expr)> {
        let ExprKind::Call(f, args) = &e.kind else {
            return None;
        };
        let ExprKind::Field(lib, insert) = &f.kind else {
            return None;
        };
        if !matches!(&lib.kind, ExprKind::Name(n) if n == "table") || insert != "insert" {
            return None;
        }
        let [list, c] = args.as_slice() else {
            return None;
        };
        let v = root_var(self.g.t, *self.g.t.expr_var.get(&list.id)?);
        if !self.g.t.lifetime_vars.contains(&v) {
            return None;
        }
        let ExprKind::Method(sig, m, fs) = &c.kind else {
            return None;
        };
        let [f] = fs.as_slice() else {
            return None;
        };
        Some((v, sig, m.as_str(), f))
    }

    /// `for _, c in conns do c:Disconnect() end` of a list of connections,
    /// or of one a function gave back: its name.
    fn lifetime_loop(&mut self, vars: &[Binding], exprs: &[Expr], body: &Block) -> Option<String> {
        let [e] = exprs else {
            return None;
        };
        let list = match &e.kind {
            ExprKind::Call(f, args)
                if matches!(&f.kind, ExprKind::Name(n) if n == "pairs" || n == "ipairs")
                    && args.len() == 1 =>
            {
                &args[0]
            }
            _ => e,
        };
        let v = root_var(self.g.t, *self.g.t.expr_var.get(&list.id)?);
        if self.g.t.lifetime_vars.contains(&v) {
            return Some(self.g.var_name(v));
        }
        let [_, item] = vars else {
            return None;
        };
        let disconnects = matches!(body.stmts.as_slice(), [Stmt { kind: StmtKind::Call(c), .. }]
            if matches!(&c.kind, ExprKind::Method(o, m, args)
                if m == "Disconnect" && args.is_empty() && matches!(&o.kind, ExprKind::Name(n) if *n == item.name)));
        let lifetime = matches!(self.ty(list), Ty::Data(ref d) if d == "RBXScriptConnection");
        (disconnects && lifetime).then(|| self.expr(list, L_POSTFIX).at(L_POSTFIX))
    }

    /// How many times a name is read.
    fn reads_of(&self, v: usize) -> usize {
        self.g
            .t
            .expr_var
            .values()
            .filter(|&&x| root_var(self.g.t, x) == v)
            .count()
    }

    /// The lifetimes a connection is added to: `trove:Add(c)`.
    fn lifetime_adds(&self, v: usize) -> Vec<usize> {
        let mut out = Vec::new();
        walk_stmts(&self.g.units[self.unit].chunk.body, &mut |st| {
            if let Some((t, c)) = self.lifetime_add(st)
                && c == v
            {
                out.push(t);
            }
        });
        out
    }

    /// `t:Add(c)` of a lifetime `t` and a name `c`: their variables.
    fn lifetime_add(&self, st: &Stmt) -> Option<(usize, usize)> {
        let StmtKind::Call(e) = &st.kind else {
            return None;
        };
        let ExprKind::Method(o, m, args) = &e.kind else {
            return None;
        };
        if m != "Add"
            || args.len() != 1
            || !matches!(self.ty(o).strip(), Ty::Data(ref d) if d == "Lifetime")
        {
            return None;
        }
        let t = root_var(self.g.t, *self.g.t.expr_var.get(&o.id)?);
        let c = root_var(self.g.t, *self.g.t.expr_var.get(&args[0].id)?);
        Some((t, c))
    }

    // ---- Instances.

    /// `local x = Instance.new("C")` and the properties set right after it,
    /// as one call.
    fn instance_new(&mut self, stmts: &[Stmt], i: usize) -> Option<usize> {
        let StmtKind::Local { names, values, .. } = &stmts[i].kind else {
            return None;
        };
        if names.len() != 1 || values.len() != 1 {
            return None;
        }
        let (class, parent_arg) = instance_class(&values[0])?;
        let api = roblox::api();
        let k = api.class(&class)?;
        let v = *self.g.t.binding_var.get(&names[0].id)?;
        let name = &names[0].name;
        let mut props: Vec<(String, String)> = Vec::new();
        if let Some(p) = parent_arg {
            let pt = self.value_expr(p);
            props.push(("Parent".into(), pt));
        }
        let mut j = i + 1;
        while j < stmts.len() && parent_arg.is_none() {
            let StmtKind::Assign { targets, values } = &stmts[j].kind else {
                break;
            };
            if targets.len() != 1 || values.len() != 1 {
                break;
            }
            let ExprKind::Field(obj, prop) = &targets[0].kind else {
                break;
            };
            if !matches!(&obj.kind, ExprKind::Name(n) if n == name) {
                break;
            }
            if !matches!(api.member(k, prop), Some((_, Member::Prop { .. }))) {
                break;
            }
            if mentions(&values[0], name) {
                break;
            }
            // Comments between stay before the call, with no blank line
            // where a line set a property.
            self.last = self.last.max(stmts[j - 1].end_line);
            self.comments_before(stmts[j].line);
            let pt = api.member(k, prop).map(|(_, m)| m.clone());
            let target = match pt {
                Some(Member::Prop { ty, .. }) => infer::api_ty(&ty),
                _ => Ty::Dyn,
            };
            let text = self.value_into(&values[0], &target);
            props.push((prop.clone(), text));
            j += 1;
            if prop == "Parent" {
                break;
            }
        }
        let var = &self.g.t.vars[v];
        let kw = if var.sets > 0 { "var" } else { "let" };
        let rname = self.g.var_name(v);
        let ty = self.node_ty(var.node);
        // Read nowhere but where its properties were set: the call alone.
        let mut set_on: HashSet<u32> = HashSet::new();
        for st in &stmts[i + 1..j] {
            if let StmtKind::Assign { targets, .. } = &st.kind
                && let ExprKind::Field(obj, _) = &targets[0].kind
            {
                set_on.insert(obj.id);
            }
        }
        let read = self
            .g
            .t
            .expr_var
            .iter()
            .any(|(id, x)| root_var(self.g.t, *x) == v && !set_on.contains(id));
        if !read && var.sets == 0 {
            if props.is_empty() {
                self.line(&format!("{class}()"));
            } else {
                self.line(&format!("{class}("));
                self.indent += 1;
                for (p, v) in &props {
                    self.line(&format!("{p}: {v},"));
                }
                self.indent -= 1;
                self.line(")");
            }
            return Some(j - i);
        }
        let typed = match ty.strip() {
            Ty::Class(c) if c != k => format!(": {}", self.g.ty_text(&ty)),
            _ if ty.is_opt() => format!(": {}", self.g.ty_text(&ty)),
            _ => String::new(),
        };
        let side = if self.client_unit
            && self.indent == 0
            && self.g.units[self.unit].kind == UnitKind::Module
        {
            "client "
        } else {
            ""
        };
        if props.is_empty() {
            self.line(&format!("{side}{kw} {rname}{typed} = {class}()"));
        } else if props.len() <= 2
            && props
                .iter()
                .map(|(a, b)| a.len() + b.len() + 2)
                .sum::<usize>()
                < 60
        {
            let ps: Vec<String> = props.iter().map(|(p, v)| format!("{p}: {v}")).collect();
            self.line(&format!(
                "{side}{kw} {rname}{typed} = {class}({})",
                ps.join(", ")
            ));
        } else {
            self.line(&format!("{side}{kw} {rname}{typed} = {class}("));
            self.indent += 1;
            for (p, v) in &props {
                self.line(&format!("{p}: {v},"));
            }
            self.indent -= 1;
            self.line(")");
        }
        Some(j - i)
    }

    /// `local x = Instance.new("C")`, its properties set, its children put
    /// in it, then `x.Parent = p`: a tree built by hand, written as one
    /// tree, `C(..., Parent: p) { ... }`, its children in its block.
    fn instance_tree(&mut self, stmts: &[Stmt], i: usize) -> Option<usize> {
        let tree = self.tree_at(stmts, i, None)?;
        if !tree.items.iter().any(|it| matches!(it, Item::Child(_))) {
            return None;
        }
        // Rivet gives the parent after the children, as the Luau does,
        // so it may read anything but the tree's own names.
        let (_, parent) = tree.put?;
        let mut names = Vec::new();
        tree.names(stmts, &mut names);
        if names.iter().any(|n| mentions(parent, n)) {
            return None;
        }
        let gone: HashSet<u32> = tree.gone.iter().copied().collect();
        self.write_tree(stmts, &tree, &gone, true);
        Some(tree.end - i)
    }

    /// The Instance made at `stmts[i]` and what is put in it after, when
    /// every line until it is put in its parent builds it. `into` is the
    /// local of the Instance it goes in, for a child; a child is made with
    /// that parent, `Instance.new("C", p)`, or with none and put in it last.
    fn tree_at<'s>(&self, stmts: &'s [Stmt], i: usize, into: Option<usize>) -> Option<Tree<'s>> {
        let api = roblox::api();
        let is_into = |e: &Expr| into.is_some_and(|p| self.is_local(e, p));
        let (names, values) = match &stmts[i].kind {
            StmtKind::Local { names, values, .. } => (names, values),
            // `Instance.new("C", p).Prop = v`, a child set once.
            StmtKind::Assign { targets, values } if targets.len() == 1 && values.len() == 1 => {
                let ExprKind::Field(made, prop) = &targets[0].kind else {
                    return None;
                };
                let (class, Some(p)) = instance_class(made)? else {
                    return None;
                };
                let k = api.class(&class)?;
                if !is_into(p) || !matches!(api.member(k, prop), Some((_, Member::Prop { .. }))) {
                    return None;
                }
                return Some(Tree {
                    class,
                    var: None,
                    at: i,
                    props: vec![(i, prop.as_str(), &values[0])],
                    items: Vec::new(),
                    put: None,
                    gone: vec![p.id],
                    end: i + 1,
                });
            }
            // `Instance.new("C", p)` alone.
            StmtKind::Call(e) => {
                let (class, Some(p)) = instance_class(e)? else {
                    return None;
                };
                api.class(&class)?;
                if !is_into(p) {
                    return None;
                }
                return Some(Tree {
                    class,
                    var: None,
                    at: i,
                    props: Vec::new(),
                    items: Vec::new(),
                    put: None,
                    gone: vec![p.id],
                    end: i + 1,
                });
            }
            _ => return None,
        };
        if names.len() != 1 || values.len() != 1 {
            return None;
        }
        let (class, made_in) = instance_class(&values[0])?;
        let k = api.class(&class)?;
        let v = *self.g.t.binding_var.get(&names[0].id)?;
        if self.g.t.vars[v].sets > 0 || self.g.remote_var(v).is_some() {
            return None;
        }
        let mut gone = Vec::new();
        match (into, made_in) {
            (None, None) | (Some(_), None) => {}
            (Some(_), Some(p)) if is_into(p) => gone.push(p.id),
            _ => return None,
        }
        let name = names[0].name.as_str();
        let mut props = Vec::new();
        let mut items = Vec::new();
        let mut put = None;
        let mut j = i + 1;
        while let Some(st) = stmts.get(j) {
            if let StmtKind::Assign { targets, values } = &st.kind
                && targets.len() == 1
                && values.len() == 1
                && let ExprKind::Field(obj, prop) = &targets[0].kind
                && self.is_local(obj, v)
            {
                let value = &values[0];
                if prop == "Parent" {
                    // Put in its parent: the tree's last line.
                    if made_in.is_none() && (into.is_none() || is_into(value)) {
                        gone.push(obj.id);
                        if into.is_some() {
                            gone.push(value.id);
                        }
                        put = Some((j, value));
                        j += 1;
                    }
                    break;
                }
                if !matches!(api.member(k, prop), Some((_, Member::Prop { .. }))) {
                    break;
                }
                // Set before its first child, it is set as it is made;
                // after, a line of its block.
                if items.is_empty() && !mentions(value, name) {
                    gone.push(obj.id);
                    props.push((j, prop.as_str(), value));
                } else {
                    items.push(Item::Own(j));
                }
                j += 1;
                continue;
            }
            let Some(child) = self.tree_at(stmts, j, Some(v)) else {
                break;
            };
            j = child.end;
            gone.extend(child.gone.iter().copied());
            items.push(Item::Child(child));
        }
        if made_in.is_none() && put.is_none() {
            return None;
        }
        Some(Tree {
            class,
            var: Some(v),
            at: i,
            props,
            items,
            put,
            gone,
            end: j,
        })
    }

    /// Whether `e` is the local `v`, by name.
    fn is_local(&self, e: &Expr, v: usize) -> bool {
        matches!(e.kind, ExprKind::Name(_))
            && self
                .g
                .t
                .expr_var
                .get(&e.id)
                .is_some_and(|&x| root_var(self.g.t, x) == v)
    }

    /// Writes a tree: the Instance, then its block, whose lines are its
    /// children and the lines that set its own properties after them.
    /// `gone` are the reads of its locals that building it by hand took.
    fn write_tree(&mut self, stmts: &[Stmt], tree: &Tree, gone: &HashSet<u32>, root: bool) {
        let api = roblox::api();
        let k = api.class(&tree.class).expect("a tree's class is Roblox's");
        let mut props: Vec<(String, String)> = Vec::new();
        for &(at, prop, value) in &tree.props {
            // Comments between stay before the call, with no blank line
            // where a line set a property.
            if at != tree.at {
                self.last = self.last.max(stmts[at - 1].end_line);
                self.comments_before(stmts[at].line);
            }
            let target = match api.member(k, prop) {
                Some((_, Member::Prop { ty, .. })) => infer::api_ty(ty),
                _ => Ty::Dyn,
            };
            let text = self.value_into(value, &target);
            props.push((prop.to_string(), text));
        }
        // A comment after the last of them too.
        if let Some(&(at, _, _)) = tree.props.last()
            && at != tree.at
        {
            self.last = self.last.max(stmts[at].line - 1);
            self.comments_before(stmts[at].end_line + 1);
        }
        // Only the tree's root is given its parent; a child goes in the
        // Instance whose block it is in.
        if root && let Some((_, p)) = tree.put {
            let text = self.value_expr(p);
            props.push(("Parent".into(), text));
        }
        let head = match tree.var {
            Some(v)
                if self
                    .g
                    .t
                    .expr_var
                    .iter()
                    .any(|(id, x)| root_var(self.g.t, *x) == v && !gone.contains(id)) =>
            {
                let ty = self.node_ty(self.g.t.vars[v].node);
                let typed = match ty.strip() {
                    Ty::Class(c) if c != k => format!(": {}", self.g.ty_text(&ty)),
                    _ if ty.is_opt() => format!(": {}", self.g.ty_text(&ty)),
                    _ => String::new(),
                };
                let side = if self.client_unit
                    && self.indent == 0
                    && self.g.units[self.unit].kind == UnitKind::Module
                {
                    "client "
                } else {
                    ""
                };
                format!("{side}let {}{typed} = ", self.g.var_name(v))
            }
            _ => String::new(),
        };
        let tail = if tree.items.is_empty() { "" } else { " {" };
        let class = &tree.class;
        if props.is_empty() {
            self.line(&format!("{head}{class}(){tail}"));
        } else if props.len() <= 2
            && props
                .iter()
                .map(|(a, b)| a.len() + b.len() + 2)
                .sum::<usize>()
                < 60
        {
            let ps: Vec<String> = props.iter().map(|(p, v)| format!("{p}: {v}")).collect();
            self.line(&format!("{head}{class}({}){tail}", ps.join(", ")));
        } else {
            self.line(&format!("{head}{class}("));
            self.indent += 1;
            for (p, v) in &props {
                self.line(&format!("{p}: {v},"));
            }
            self.indent -= 1;
            self.line(&format!("){tail}"));
        }
        if tree.items.is_empty() {
            return;
        }
        self.indent += 1;
        for item in &tree.items {
            let (first, last) = match item {
                Item::Own(j) => (&stmts[*j], &stmts[*j]),
                Item::Child(c) => (&stmts[c.at], &stmts[c.end - 1]),
            };
            self.comments_before(first.line);
            self.gap(first.line);
            match item {
                Item::Own(j) => {
                    self.stmt(stmts, *j, false);
                }
                Item::Child(c) => self.write_tree(stmts, c, gone, false),
            }
            if first.line == last.end_line {
                self.trailing(first.line);
            }
            self.last = self.last.max(last.end_line);
        }
        if let Some((j, _)) = tree.put {
            self.comments_before(stmts[j].line);
        }
        self.indent -= 1;
        self.line("}");
    }

    // ---- Functions.

    fn function_stmt(
        &mut self,
        s: &Stmt,
        path: &[String],
        method: Option<&str>,
        func: &Func,
        top: bool,
    ) {
        if path.len() == 1 && method.is_none() {
            let v = self
                .g
                .t
                .expr_var
                .get(&func.id)
                .copied()
                .or_else(|| self.g.t.binding_var.get(&func.id).copied());
            let name = v
                .map(|v| self.g.var_name(v))
                .unwrap_or_else(|| snake(&path[0]));
            self.function_def(
                &name,
                func,
                false,
                top && self.g.units[self.unit].kind == UnitKind::Module,
            );
            return;
        }
        // `function M.f()` of a module's table: a name of the file.
        let owner = self.path_table(
            &path[..if method.is_some() {
                path.len()
            } else {
                path.len() - 1
            }],
        );
        let fname = method
            .map(String::from)
            .unwrap_or_else(|| path.last().unwrap().clone());
        if let Some(r) = owner {
            if let Some((name, _)) = self.g.flat_name(r, &fname) {
                let name = name.clone();
                let public = self.g.units[self.unit].kind == UnitKind::Module;
                self.function_def(&name, func, method.is_some(), public);
                return;
            }
            if let Some(Role::Class(_)) = self.g.roles.get(&r) {
                // Written inside the struct.
                return;
            }
        }
        let _ = top;
        self.note(
            s.line,
            format!("a function put in a table, `{}`", path.join(".")),
            true,
        );
    }

    fn path_table(&self, path: &[String]) -> Option<usize> {
        let v = self.lookup_top(&path[0])?;
        let mut ty = self.node_ty(self.g.t.vars[v].node);
        for p in &path[1..] {
            let Ty::Table(tb) = ty.strip() else {
                return None;
            };
            let f = self.g.t.field_of(tb, p)?;
            ty = self.node_ty(f);
        }
        match ty.strip() {
            Ty::Table(tb) => Some(self.g.t.table_root(tb)),
            _ => None,
        }
    }

    fn lookup_top(&self, name: &str) -> Option<usize> {
        self.g
            .t
            .vars
            .iter()
            .position(|v| v.unit == self.unit && v.top && v.name == name && v.narrows.is_none())
    }

    fn function_def(&mut self, name: &str, func: &Func, method: bool, public: bool) {
        let Some(&f) = self.g.t.func_of.get(&func.id) else {
            return;
        };
        let froot = self.g.t.func_root(f);
        let info = self.g.t.funcs[froot].clone();
        let mut ps = Vec::new();
        let params: Vec<usize> = func
            .params
            .iter()
            .filter_map(|p| self.g.t.binding_var.get(&p.id).copied())
            .collect();
        if method {
            ps.push("self".to_string());
        }
        for (i, v) in params.iter().enumerate() {
            let pn = info
                .params
                .get(i + method as usize)
                .copied()
                .unwrap_or(self.g.t.vars[*v].node);
            let ty = self.node_ty(pn);
            let mut pname = self.g.var_name(*v);
            if !self.is_read(*v) && !pname.starts_with('_') {
                pname = format!("_{pname}");
            }
            ps.push(format!("{pname}: {}", self.g.ty_text(&ty)));
        }
        if func.vararg.is_some() {
            self.note(
                func.line,
                format!("`{name}` takes any number of values (`...`)"),
                true,
            );
        }
        let ret = self
            .g
            .ret_text(&info)
            .map(|r| format!(" -> {r}"))
            .unwrap_or_default();
        let side = if self.client_unit && self.indent == 0 {
            "client "
        } else {
            ""
        };
        let public = if public { "pub " } else { "" };
        // The function a remote made by hand answers with: Rivet's remote.
        let side = match self.g.t.remotes.iter().position(|r| r.func_id == func.id) {
            Some(r) if self.g.remote_live(r) => "server remote ",
            _ => side,
        };
        self.line(&format!(
            "{public}{side}fn {name}({}){ret} {{",
            ps.join(", ")
        ));
        self.ret_stack
            .push((Some(froot), self.g.func_yields(froot)));
        let saved = self.in_closure;
        self.in_closure = 0;
        self.tail = true;
        self.block(&func.body);
        self.in_closure = saved;
        self.ret_stack.pop();
        self.line("}");
        self.line("");
    }

    /// A function value: `|a, b| { ... }`.
    fn closure(&mut self, func: &Func) -> String {
        let Some(&f) = self.g.t.func_of.get(&func.id) else {
            return "nil".into();
        };
        let froot = self.g.t.func_root(f);
        if self.g.func_yields(froot) {
            self.note(
                func.line,
                "a function value that waits, which Rivet's `|x|` can't",
                true,
            );
        }
        let params: Vec<String> = func
            .params
            .iter()
            .filter_map(|p| self.g.t.binding_var.get(&p.id).copied())
            .map(|v| {
                let ty = self.node_ty(self.g.t.vars[v].node);
                let n = self.g.var_name(v);
                let n = if self.is_read(v) { n } else { format!("_{n}") };
                format!("{n}: {}", self.g.ty_text(&ty))
            })
            .collect();
        let info = self.g.t.funcs[froot].clone();
        let ret = self
            .g
            .ret_text(&info)
            .map(|r| format!(" -> {r}"))
            .unwrap_or_default();
        // A body that is one `return v`: `|x| v`.
        if func.body.stmts.len() == 1
            && let StmtKind::Return(vs) = &func.body.stmts[0].kind
            && vs.len() == 1
            && ret.is_empty()
        {
            self.ret_stack.push((Some(froot), false));
            let v = self.value_expr(&vs[0]);
            self.ret_stack.pop();
            return format!("|{}| {v}", params.join(", "));
        }
        let mut w = self.sub();
        w.ret_stack.push((Some(froot), false));
        w.in_closure += 1;
        w.indent = self.indent + 1;
        w.block_body(&func.body.stmts, func.body.end_line, false);
        let body = std::mem::take(&mut w.out);
        self.absorb(w);
        let mut s = format!("|{}|{ret} {{\n", params.join(", "));
        s.push_str(&body);
        for _ in 0..self.indent {
            s.push_str("    ");
        }
        s.push('}');
        s
    }

    /// A writer for a nested block, sharing what this one knows.
    fn sub(&mut self) -> Writer<'g, 'a> {
        let mut w = Writer::new(self.g, self.unit);
        w.comments = std::mem::take(&mut self.comments);
        w.next_comment = self.next_comment;
        w.shadowed = std::mem::take(&mut self.shadowed);
        w.paths = self.paths.clone();
        w.ret_stack = self.ret_stack.clone();
        w.loops = self.loops.clone();
        w.temp = self.temp;
        w.last = self.last;
        w.cast_vars = self.cast_vars.clone();
        w.client_unit = self.client_unit;
        w
    }

    fn absorb(&mut self, w: Writer<'g, 'a>) {
        self.comments = w.comments;
        self.next_comment = w.next_comment;
        self.shadowed = w.shadowed;
        self.temp = w.temp;
        self.notes.extend(w.notes);
        self.uses.extend(w.uses);
        self.last = w.last;
        for (u, d) in w.luau_uses {
            self.luau_uses.entry(u).or_default().extend(d);
        }
    }

    // ---- Assignments.

    fn assign(&mut self, s: &Stmt, targets: &[Expr], values: &[Expr]) {
        if targets.len() == 1 && values.len() == 1 {
            let target = &targets[0];
            // A remote made by hand: its name, parent and `OnServerInvoke`
            // are Rivet's own.
            if let Some(&r) = self.g.t.remote_sets.get(&target.id)
                && self.g.remote_live(r)
            {
                return;
            }
            if let ExprKind::Field(obj, _) = &target.kind
                && let ExprKind::Name(_) = &obj.kind
                && let Some(&v) = self.g.t.expr_var.get(&obj.id)
                && self.g.remote_var(root_var(self.g.t, v)).is_some()
            {
                return;
            }
            // A module's field nothing reads, set inside a function: what
            // its value does, as a line of its own.
            if let ExprKind::Field(obj, name) = &target.kind
                && self.g.state_of(&self.ty(obj), name) == Some(false)
            {
                if matches!(values[0].kind, ExprKind::Call(..) | ExprKind::Method(..)) {
                    self.call_stmt(s, &values[0]);
                }
                return;
            }
            // `M.f = function() end` and `M.x = v` of a module's table.
            if let ExprKind::Field(obj, name) = &target.kind {
                let ot = self.ty(obj);
                if let Some((r, role)) = self.g.role_of(&ot) {
                    if let Role::Namespace(_) = role
                        && let Some((fname, _)) = self.g.flat_name(r, name).cloned()
                    {
                        let public = self.g.units[self.unit].kind == UnitKind::Module;
                        if let ExprKind::Function(func) = &values[0].kind {
                            self.function_def(&fname, func, false, public);
                            return;
                        }
                        if matches!(values[0].kind, ExprKind::Table(ref f) if f.is_empty())
                            && matches!(
                                self.g.role_of(&self.ty(&values[0])),
                                Some((_, Role::Namespace(_)))
                            )
                        {
                            return;
                        }
                        if self.ret_stack.is_empty() && self.indent == 0 {
                            let ft = self.node_ty(self.g.t.field_of(r, name).unwrap());
                            let set_again = self.field_set_again(r, name);
                            let kw = if set_again { "var" } else { "let" };
                            let v = self.value_into(&values[0], &ft);
                            let p = if public { "pub " } else { "" };
                            let typed =
                                if self.needs_annotation(&values[0], &self.ty(&values[0]), &ft) {
                                    format!(": {}", self.g.ty_text(&ft))
                                } else {
                                    String::new()
                                };
                            // A client module's names live on the client.
                            let side = if self.client_unit { "client " } else { "" };
                            self.line(&format!("{p}{side}{kw} {fname}{typed} = {v}"));
                            return;
                        }
                    }
                    if let Role::Class(_) = role
                        && name == "__index"
                    {
                        return;
                    }
                }
                if name == "__index" {
                    return;
                }
            }
            // `t[#t + 1] = v`.
            if let ExprKind::Index(obj, key) = &target.kind {
                if let ExprKind::Binary(BinOp::Add, l, one) = &key.kind
                    && matches!(&l.kind, ExprKind::Unary(UnOp::Len, x) if same_expr(x, obj))
                    && matches!(&one.kind, ExprKind::Number(v, _) if *v == 1.0)
                {
                    let o = self.expr(obj, L_POSTFIX);
                    let v = self.value_expr(&values[0]);
                    self.line(&format!("{}.push({v})", o.text));
                    return;
                }
                // `t[k] = nil` takes a key out of a map.
                if matches!(values[0].kind, ExprKind::Nil) {
                    let ot = self.ty(obj);
                    if matches!(self.g.role_of(&ot), Some((_, Role::Map | Role::AnyMap))) {
                        let o = self.expr(obj, L_POSTFIX);
                        let k = self.value_expr(key);
                        self.line(&format!("{}.remove({k})", o.text));
                        return;
                    }
                }
            }
            let t = self.place(target);
            let tt = self.target_ty(target);
            let v = self.value_into(&values[0], &tt);
            self.line(&format!("{t} = {v}"));
            return;
        }
        if values.len() == 1 && targets.len() > 1 {
            // `a, b = f()`.
            let tmp: Vec<String> = (0..targets.len()).map(|_| self.temp_name()).collect();
            let e = self.expr(&values[0], L_ANY);
            self.line(&format!("let ({}) = {}", tmp.join(", "), e.text));
            for (t, n) in targets.iter().zip(&tmp) {
                let p = self.place(t);
                self.line(&format!("{p} = {n}"));
            }
            return;
        }
        // `a, b = b, a`: every value first, then every set.
        let tmp: Vec<String> = values.iter().map(|_| self.temp_name()).collect();
        for (v, n) in values.iter().zip(&tmp) {
            let e = self.value_expr(v);
            self.line(&format!("let {n} = {e}"));
        }
        for (t, n) in targets.iter().zip(&tmp) {
            let p = self.place(t);
            self.line(&format!("{p} = {n}"));
        }
        let _ = s;
    }

    fn field_set_again(&self, r: usize, name: &str) -> bool {
        let mut count = 0;
        for u in self.g.units {
            walk_stmts(&u.chunk.body, &mut |s| {
                let targets: Vec<&Expr> = match &s.kind {
                    StmtKind::Assign { targets, .. } => targets.iter().collect(),
                    StmtKind::Compound { target, .. } => vec![target],
                    _ => Vec::new(),
                };
                for t in targets {
                    if let ExprKind::Field(o, n) = &t.kind
                        && n == name
                        && let Some(&on) = self.g.t.expr_node.get(&o.id)
                        && let Ty::Table(tb) = self.g.t.final_ty(on).strip()
                        && self.g.t.table_root(tb) == r
                    {
                        count += 1;
                    }
                }
            });
        }
        count > 1
    }

    fn temp_name(&mut self) -> String {
        self.temp += 1;
        format!("temp_{}", self.temp)
    }

    fn target_ty(&self, target: &Expr) -> Ty {
        match &target.kind {
            ExprKind::Name(_) => match self.g.t.expr_var.get(&target.id) {
                Some(&v) => {
                    let mut v = v;
                    while let Some((of, _)) = self.g.t.vars[v].narrows {
                        v = of;
                    }
                    self.node_ty(self.g.t.vars[v].node)
                }
                None => Ty::Dyn,
            },
            _ => self.ty(target),
        }
    }

    /// Where a value is set: a name, a field, an index.
    fn place(&mut self, target: &Expr) -> String {
        match &target.kind {
            ExprKind::Name(n) => match self.g.t.expr_var.get(&target.id) {
                Some(&v) => self.g.var_name(v),
                None => {
                    self.note(target.line, format!("`{n}` is set as a global"), true);
                    snake(n)
                }
            },
            ExprKind::Field(obj, name) => {
                let ot = self.ty(obj);
                if let Some((r, Role::Namespace(_))) = self.g.role_of(&ot)
                    && let Some((n, u)) = self.g.flat_name(r, name).cloned()
                    && !self.g.kept.contains(&u)
                {
                    if u != self.unit {
                        let file = self.g.files[u].clone();
                        self.uses.insert((file, n.clone()));
                    }
                    return n;
                }
                let o = self.expr_needed(obj, L_POSTFIX);
                match self.g.role_of(&ot) {
                    Some((_, Role::Map | Role::AnyMap)) => {
                        format!("{o}[{}]", quote(name.as_bytes()))
                    }
                    Some((_, Role::Struct(_) | Role::Class(_))) => format!("{o}.{}", snake(name)),
                    _ => format!("{o}.{name}"),
                }
            }
            ExprKind::Index(obj, key) => {
                let ot = self.ty(obj);
                let o = self.expr_needed(obj, L_POSTFIX);
                if let (ExprKind::Str(s), Some((_, Role::Struct(_) | Role::Class(_)))) =
                    (&key.kind, self.g.role_of(&ot))
                {
                    return format!("{o}.{}", snake(&String::from_utf8_lossy(s)));
                }
                let k = self.value_expr(key);
                format!("{o}[{k}]")
            }
            _ => {
                self.note(target.line, "a value set where Rivet can't set one", true);
                "_".into()
            }
        }
    }

    // ---- Calls as statements.

    /// The module a server file's `require(x)` names, its value unused:
    /// required only for what it does as it starts.
    fn required_for_itself(&self, e: &Expr) -> Option<usize> {
        let ExprKind::Call(f, _) = &e.kind else {
            return None;
        };
        if !matches!(&f.kind, ExprKind::Name(n) if n == "require")
            || self.g.sides[self.unit] != Side::Server
        {
            return None;
        }
        self.g.t.requires.get(&e.id).copied()
    }

    fn call_stmt(&mut self, s: &Stmt, e: &Expr) {
        // `x.Event:Connect(function(a) ... end)`.
        if let ExprKind::Method(sig, m, args) = &e.kind
            && (m == "Connect" || m == "Once")
            && args.len() == 1
            && matches!(self.ty(sig).strip(), Ty::Event(_))
        {
            self.on(s, sig, &args[0], m == "Once", None);
            return;
        }
        // `table.insert(conns, event:Connect(f))` of a list of
        // connections: `on event until conns`.
        if let Some((list, sig, m, f)) = self.lifetime_insert(e) {
            if matches!(self.ty(sig).strip(), Ty::Event(_)) {
                let name = self.g.var_name(list);
                self.on(s, sig, f, m == "Once", Some(name));
            } else {
                self.note(
                    s.line,
                    "a connection to a signal whose values Rivet doesn't know",
                    true,
                );
            }
            return;
        }
        // `trove:Add(x)`: a connection is tied to it where it is made; an
        // Instance is destroyed when it ends.
        if let Some((t, c)) = self.lifetime_add(s) {
            let ct = self.node_ty(self.g.t.vars[c].node);
            match ct.strip() {
                Ty::Data(d) if d == "RBXScriptConnection" => {}
                Ty::Class(_) => {
                    let (tn, cn) = (self.g.var_name(t), self.g.var_name(c));
                    self.line(&format!("on {tn}.ended {{"));
                    self.line(&format!("    {cn}.Destroy()"));
                    self.line("}");
                }
                _ => self.note(s.line, "a Trove given what a `Lifetime` can't end", true),
            }
            return;
        }
        if let ExprKind::Call(f, args) = &e.kind {
            let global = match &f.kind {
                ExprKind::Name(n) if !self.g.t.expr_var.contains_key(&f.id) => Some(n.as_str()),
                _ => None,
            };
            let lib = match &f.kind {
                ExprKind::Field(o, n) => match &o.kind {
                    ExprKind::Name(l) if !self.g.t.expr_var.contains_key(&o.id) => {
                        Some((l.as_str(), n.as_str()))
                    }
                    _ => None,
                },
                _ => None,
            };
            match (global, lib) {
                (_, Some(("task", "spawn" | "defer"))) | (Some("spawn"), _) => {
                    if let Some(f0) = args.first() {
                        self.spawn_block("spawn", f0, &args[1..]);
                        return;
                    }
                }
                (_, Some(("task", "delay"))) | (Some("delay"), _) if args.len() >= 2 => {
                    let n = self.value_expr(&args[0]);
                    self.spawn_block(&format!("after({n})"), &args[1], &args[2..]);
                    return;
                }
                (Some("pcall"), _) if !args.is_empty() => {
                    self.pcall_stmt(s, args);
                    return;
                }
                (Some("assert"), _) if !args.is_empty() => {
                    let c = self.cond(&args[0]);
                    let msg = match args.get(1) {
                        Some(m) => self.value_expr(m),
                        None => "\"assertion failed!\"".into(),
                    };
                    self.line(&format!("if not ({c}) {{"));
                    self.line(&format!("    error({msg})"));
                    self.line("}");
                    return;
                }
                _ => {}
            }
        }
        let call = self.expr(e, L_ANY);
        // A call whose value nobody keeps, of a function that gives one.
        self.line(&call.text);
    }

    /// `on event |a, b| { ... }` from `event:Connect(f)`.
    fn on(&mut self, s: &Stmt, sig: &Expr, f: &Expr, once: bool, until: Option<String>) {
        let mut event = self.event_text(sig);
        let Ty::Event(ps) = self.ty(sig).strip() else {
            return;
        };
        // Inside a function, a handler on an event that never ends, a
        // service's or `workspace`'s, must say how long it lasts: as long
        // as the game, as Luau's connection does.
        let until = until.or_else(|| {
            let ExprKind::Field(obj, _) = &sig.kind else {
                return None;
            };
            let forever = match self.ty(obj).strip() {
                Ty::Class(k) => {
                    let c = &roblox::api().classes[k];
                    c.service || c.name == "Workspace"
                }
                _ => false,
            };
            (forever && !self.ret_stack.is_empty()).then(|| "workspace".to_string())
        });
        if let Some(u) = &until {
            event = format!("{event} until {u}");
        }
        match &f.kind {
            ExprKind::Function(func) => {
                let names: Vec<String> = func
                    .params
                    .iter()
                    .filter_map(|p| self.g.t.binding_var.get(&p.id).copied())
                    .map(|v| {
                        let n = self.g.var_name(v);
                        if self.is_read(v) { n } else { format!("_{n}") }
                    })
                    .collect();
                let mut names = names;
                while names.last().is_some_and(|n| n.starts_with('_')) {
                    names.pop();
                }
                let bars = if names.is_empty() {
                    String::new()
                } else {
                    format!(" |{}|", names.join(", "))
                };
                self.line(&format!("on {event}{bars} {{"));
                let froot = self
                    .g
                    .t
                    .func_of
                    .get(&func.id)
                    .map(|&f| self.g.t.func_root(f));
                self.ret_stack.push((froot, true));
                self.indent += 1;
                self.block_body(&func.body.stmts, func.body.end_line, false);
                if once {
                    self.note(
                        s.line,
                        "`:Once` is written as `on`, which runs each time",
                        false,
                    );
                }
                self.indent -= 1;
                self.ret_stack.pop();
                self.line("}");
            }
            _ => {
                // The values are named as the function names them.
                let declared: Vec<String> = match self.ty(f).strip() {
                    Ty::Func(fid) => self.g.t.funcs[self.g.t.func_root(fid)]
                        .id
                        .and_then(|id| self.find_function(id))
                        .map(|(func, _)| func.params.iter().map(|b| snake(&b.name)).collect())
                        .unwrap_or_default(),
                    _ => Vec::new(),
                };
                let names: Vec<String> = (0..ps.len().min(declared.len().max(1)))
                    .map(|i| {
                        declared.get(i).cloned().unwrap_or_else(|| {
                            ["a", "b", "c", "d", "e"].get(i).unwrap_or(&"x").to_string()
                        })
                    })
                    .collect();
                let names = if ps.is_empty() { Vec::new() } else { names };
                let callee = self.expr(f, L_POSTFIX);
                let ft = self.ty(f);
                let wait = matches!(ft.strip(), Ty::Func(fid) if self.g.func_yields(fid));
                let aw = if wait { "await " } else { "" };
                let bars = if names.is_empty() {
                    String::new()
                } else {
                    format!(" |{}|", names.join(", "))
                };
                self.line(&format!("on {event}{bars} {{"));
                self.line(&format!("    {aw}{}({})", callee.text, names.join(", ")));
                self.line("}");
            }
        }
    }

    fn event_text(&mut self, sig: &Expr) -> String {
        self.expr(sig, L_POSTFIX).text
    }

    /// `spawn { ... }` or `after(n) { ... }` from a function and its values.
    fn spawn_block(&mut self, head: &str, f: &Expr, args: &[Expr]) {
        self.line(&format!("{head} {{"));
        match &f.kind {
            ExprKind::Function(func) if args.is_empty() => {
                let froot = self
                    .g
                    .t
                    .func_of
                    .get(&func.id)
                    .map(|&f| self.g.t.func_root(f));
                self.ret_stack.push((froot, true));
                self.indent += 1;
                self.block_body(&func.body.stmts, func.body.end_line, false);
                self.indent -= 1;
                self.ret_stack.pop();
            }
            _ => {
                let callee = self.expr(f, L_POSTFIX);
                let vs: Vec<String> = args.iter().map(|a| self.value_expr(a)).collect();
                let ft = self.ty(f);
                let wait = matches!(ft.strip(), Ty::Func(fid) if self.g.func_yields(fid));
                let aw = if wait { "await " } else { "" };
                self.line(&format!("    {aw}{}({})", callee.text, vs.join(", ")));
            }
        }
        self.line("}");
    }

    /// The one Roblox call a function given to `pcall` makes: its body is
    /// `call` or `return call`. Gives the call and what is done with its
    /// value: nothing, or a name set.
    fn pcall_body<'e>(&self, f: &'e Expr) -> Option<(&'e Expr, Option<&'e Expr>)> {
        let ExprKind::Function(func) = &f.kind else {
            return None;
        };
        if func.body.stmts.len() != 1 || !func.params.is_empty() {
            return None;
        }
        let (call, set) = match &func.body.stmts[0].kind {
            StmtKind::Call(c) => (c, None),
            StmtKind::Return(v) if v.len() == 1 => (&v[0], None),
            StmtKind::Assign { targets, values } if targets.len() == 1 && values.len() == 1 => {
                (&values[0], Some(&targets[0]))
            }
            _ => return None,
        };
        if !matches!(call.kind, ExprKind::Method(..) | ExprKind::Call(..)) {
            return None;
        }
        self.g.t.api_call.get(&call.id)?;
        Some((call, set))
    }

    fn pcall_stmt(&mut self, s: &Stmt, args: &[Expr]) {
        if args.len() == 1
            && let Some((call, set)) = self.pcall_body(&args[0])
        {
            let c = self.call_text(call);
            match set {
                None => self.line(&format!("let _ = catch {c}")),
                Some(target) => {
                    let p = self.place(target);
                    self.line(&format!("{p} = catch {c} ?? {p}"));
                }
            }
            return;
        }
        // Rivet catches a stop only in a Roblox call: the lines run as they
        // are.
        self.note(
            s.line,
            "`pcall` of Luau's own code: Rivet runs it without catching its errors",
            false,
        );
        match &args[0].kind {
            ExprKind::Function(func) if args.len() == 1 => {
                self.line("if true {");
                let froot = self
                    .g
                    .t
                    .func_of
                    .get(&func.id)
                    .map(|&f| self.g.t.func_root(f));
                self.ret_stack.push((froot, true));
                self.block(&func.body);
                self.ret_stack.pop();
                self.line("}");
            }
            _ => {
                let callee = self.expr(&args[0], L_POSTFIX);
                let vs: Vec<String> = args[1..].iter().map(|a| self.value_expr(a)).collect();
                self.line(&format!("{}({})", callee.text, vs.join(", ")));
            }
        }
    }

    /// `local ok, v = pcall(function() return call end)`, then `if ok`.
    fn pcall_local(&mut self, stmts: &[Stmt], i: usize) -> Option<usize> {
        let StmtKind::Local { names, values, .. } = &stmts[i].kind else {
            return None;
        };
        if names.len() != 2 || values.len() != 1 {
            return None;
        }
        let ExprKind::Call(f, args) = &values[0].kind else {
            return None;
        };
        if !matches!(&f.kind, ExprKind::Name(n) if n == "pcall") || args.len() != 1 {
            return None;
        }
        let (call, None) = self.pcall_body(&args[0])? else {
            return None;
        };
        let ok_var = *self.g.t.binding_var.get(&names[0].id)?;
        let val_var = *self.g.t.binding_var.get(&names[1].id)?;
        let c = self.call_text(call);
        let val_name = self.g.var_name(val_var);
        let ok_name = self.g.var_name(ok_var);
        // `if ok and v then A else B end` right after.
        if let Some(StmtKind::If { arms, otherwise }) = stmts.get(i + 1).map(|s| &s.kind)
            && arms.len() == 1
            && !self.read_after(&stmts[i + 2..], &[ok_var, val_var])
        {
            let (cond, body) = &arms[0];
            let mut conds = Vec::new();
            flatten_and(cond, &mut conds);
            let names_ok = conds.iter().all(|c| {
                matches!(&c.kind, ExprKind::Name(_))
                    && self.g.t.expr_var.get(&c.id).is_some_and(|&v| {
                        root_var(self.g.t, v) == ok_var || root_var(self.g.t, v) == val_var
                    })
            });
            let tests_ok = conds.iter().any(|c| {
                self.g
                    .t
                    .expr_var
                    .get(&c.id)
                    .is_some_and(|&v| root_var(self.g.t, v) == ok_var)
            });
            if names_ok && tests_ok {
                let ok_used = self.read_in(body, ok_var);
                // `else` reads the value, which there is the error, when
                // the call failed: `match`, with the error by its name.
                let error_read = otherwise
                    .as_ref()
                    .is_some_and(|o| self.read_in(o, val_var) && !self.read_in(o, ok_var));
                if !ok_used && error_read && self.tuple_len(call) == 1 {
                    let o = otherwise.as_ref().unwrap();
                    let cond_val = conds.iter().any(|c| {
                        self.g
                            .t
                            .expr_var
                            .get(&c.id)
                            .is_some_and(|&v| root_var(self.g.t, v) == val_var)
                    });
                    let opt = cond_val && self.g.t.final_ty(self.g.t.vars[val_var].node).is_opt();
                    self.line(&format!("match catch {c} {{"));
                    self.indent += 1;
                    self.line(&format!("Ok({val_name}) => {{"));
                    if opt {
                        // `if ok and v`: a call that gave nil goes to
                        // `else` too, where Luau's `tostring` says nil.
                        self.indent += 1;
                        self.line(&format!("if let {val_name} = {val_name} {{"));
                        self.mark_shadowed_in(body, val_var);
                        self.block(body);
                        self.line("} else {");
                        let saved = self.error_of.replace((val_var, "\"nil\"".into()));
                        self.block(o);
                        self.error_of = saved;
                        self.line("}");
                        self.indent -= 1;
                    } else {
                        self.mark_shadowed_in(body, val_var);
                        self.block(body);
                    }
                    self.line("}");
                    let error = if val_name == "message" {
                        "error".to_string()
                    } else {
                        "message".to_string()
                    };
                    self.line(&format!("Err({error}) => {{"));
                    let saved = self.error_of.replace((val_var, error));
                    self.block(o);
                    self.error_of = saved;
                    self.line("}");
                    self.indent -= 1;
                    self.line("}");
                    return Some(2);
                }
                if !ok_used {
                    // A Roblox call that gives several values gives a
                    // tuple: its first is the value.
                    let n = self.tuple_len(call);
                    if n > 1 {
                        let rest = vec!["_"; n - 1].join(", ");
                        let nils = vec!["nil"; n].join(", ");
                        self.line(&format!("let ({val_name}, {rest}) = catch {c} ?? ({nils})"));
                    } else {
                        self.line(&format!("let {val_name} = catch {c} ?? nil"));
                    }
                    self.line(&format!("if let {val_name} = {val_name} {{"));
                    self.mark_shadowed_in(body, val_var);
                    self.block(body);
                    if let Some(o) = otherwise {
                        self.line("} else {");
                        self.block(o);
                    }
                    self.line("}");
                    return Some(2);
                }
            }
        }
        // Otherwise: the Result and a bool for `ok`.
        let tmp = self.temp_name();
        self.line(&format!("let {tmp} = catch {c}"));
        self.line(&format!("let {ok_name} = match {tmp} {{"));
        self.line("    Ok(_) => true");
        self.line("    Err(_) => false");
        self.line("}");
        self.line(&format!("let {val_name} = {tmp} ?? nil"));
        Some(1)
    }

    /// How many values a Roblox method gives: a tuple's, else one.
    fn tuple_len(&self, call: &Expr) -> usize {
        let ExprKind::Method(o, m, _) = &call.kind else {
            return 1;
        };
        let api = roblox::api();
        let sig = match self.ty(o).strip() {
            Ty::Class(k) => match api.member(k, m) {
                Some((_, Member::Method(sig))) => Some(sig.clone()),
                _ => None,
            },
            _ => None,
        };
        match sig.map(|s| s.ret) {
            Some(roblox::ApiType::Tuple(ts)) => ts.len(),
            _ => 1,
        }
    }

    fn read_after(&self, stmts: &[Stmt], vars: &[usize]) -> bool {
        let b = Block {
            stmts: stmts.to_vec(),
            end_line: 0,
        };
        vars.iter().any(|&v| self.read_in(&b, v))
    }

    fn read_in(&self, b: &Block, v: usize) -> bool {
        let mut found = false;
        walk_all(b, &mut |e| {
            if let Some(&x) = self.g.t.expr_var.get(&e.id)
                && root_var(self.g.t, x) == v
            {
                found = true;
            }
        });
        found
    }

    /// Reads of `v` narrowed inside `b` read the `if let`'s name.
    fn mark_shadowed_in(&mut self, b: &Block, v: usize) {
        let mut found = Vec::new();
        walk_all(b, &mut |e| {
            if let Some(&x) = self.g.t.expr_var.get(&e.id)
                && x != v
                && root_var(self.g.t, x) == v
            {
                found.push(x);
            }
        });
        self.shadowed.extend(found);
    }

    /// A call as Rivet writes it, with `await` where it waits.
    fn call_text(&mut self, call: &Expr) -> String {
        self.expr(call, L_ANY).text
    }

    // ---- Control flow.

    /// `local x = f()` then `if x then` (or `if x and x:IsA("C") then`),
    /// where only that arm reads `x`: `if let x = f() {`.
    fn if_let_local(&mut self, stmts: &[Stmt], i: usize, top: bool) -> Option<usize> {
        let StmtKind::Local { names, values, .. } = &stmts[i].kind else {
            return None;
        };
        if names.len() != 1 || values.len() != 1 {
            return None;
        }
        let StmtKind::If { arms, .. } = &stmts.get(i + 1)?.kind else {
            return None;
        };
        let v = root_var(self.g.t, *self.g.t.binding_var.get(&names[0].id)?);
        if self.g.forced.contains(&v)
            || self.g.t.vars[v].sets > 0
            || self.is_dropped_local(&values[0], Some(v))
        {
            return None;
        }
        let (cond, body) = &arms[0];
        let mut parts = Vec::new();
        flatten_and(cond, &mut parts);
        // The test that binds it comes first, so the value is still made
        // before anything else is tested.
        let (first, Filter::NotNil | Filter::IsA(_)) = self.narrowing(parts[0])? else {
            return None;
        };
        if root_var(self.g.t, first) != v {
            return None;
        }
        let mut cast = false;
        for p in &parts {
            if let Some((x, f)) = self.narrowing(p)
                && root_var(self.g.t, x) == v
            {
                match f {
                    Filter::IsA(_) => cast = true,
                    Filter::Kind(_) => return None,
                    Filter::NotNil | Filter::Plain => {}
                }
            }
        }
        // Without a class, the test binds a name only when the arm reads
        // it (`if_heads`).
        let vt = self.node_ty(self.g.t.vars[first].node);
        if !cast
            && (!vt.is_opt()
                || matches!(vt.strip(), Ty::Bool)
                || self.narrowed_var_in(body, first).is_empty())
        {
            return None;
        }
        // Read nowhere else.
        let mut inside = 0;
        let mut count = |e: &Expr| {
            if let Some(&x) = self.g.t.expr_var.get(&e.id)
                && root_var(self.g.t, x) == v
            {
                inside += 1;
            }
        };
        walk_expr(cond, &mut count);
        walk_all(body, &mut count);
        if inside != self.reads_of(v) {
            return None;
        }
        let level = if cast { L_CAST } else { L_ANY };
        let text = self.expr(&values[0], level).at(level);
        self.fold = Some((v, text));
        let n = self.stmt(stmts, i + 1, top);
        self.fold = None;
        Some(1 + n)
    }

    fn if_stmt(&mut self, s: &Stmt, arms: &[(Expr, Block)], otherwise: Option<&Block>) {
        // `if not x then return end`: `let x = x ?? return`.
        if arms.len() == 1
            && otherwise.is_none()
            && infer::ends_early(&arms[0].1)
            && let Some(()) = self.early_exit(s, &arms[0].0, &arms[0].1, None)
        {
            return;
        }
        // `if not M.x then return end` of a module's field: `let x = x ?? return`.
        if arms.len() == 1
            && otherwise.is_none()
            && let ExprKind::Unary(UnOp::Not, x) = &arms[0].0.kind
            && let ExprKind::Field(obj, f) = &x.kind
            && let ExprKind::Name(_) = &obj.kind
            && let Some(&v) = self.g.t.expr_var.get(&obj.id)
            && self.ty(x).is_opt()
            && !matches!(self.ty(x).strip(), Ty::Bool)
            && self.g.state_of(&self.ty(obj), f).is_some()
            && let [
                Stmt {
                    kind: StmtKind::Return(vs),
                    ..
                },
            ] = arms[0].1.stmts.as_slice()
        {
            let leave = if vs.is_empty() {
                "return".to_string()
            } else {
                format!("return {}", self.ret_values(vs))
            };
            let source = self.expr(x, L_COALESCE + 1).at(L_COALESCE + 1);
            if !source.chars().all(|c| c.is_alphanumeric() || c == '_') {
                self.if_chain(arms, otherwise, false);
                return;
            }
            let name = source.clone();
            self.line(&format!("let {name} = {source} ?? {leave}"));
            self.paths.push(((root_var(self.g.t, v), f.clone()), name));
            return;
        }
        self.if_chain(arms, otherwise, false);
    }

    /// `if`, `else if` and `else`. Rivet's `if let` binds one name and
    /// tests nothing else, so a Luau test that narrows a name and tests
    /// more is an `if let` with an `if` inside, each with the `else`.
    fn if_chain(&mut self, arms: &[(Expr, Block)], otherwise: Option<&Block>, chained: bool) {
        let (cond, body) = &arms[0];
        let (heads, narrowed) = self.if_heads(cond, body);
        let paths = std::mem::take(&mut self.pending_paths);
        self.fold = None;
        // A test of what is always there, or never: `if data.part` of a
        // field never `nil`, `if not x` of a name that is never `nil`.
        if let [head] = heads.as_slice()
            && (head == "true" || head == "false")
            && narrowed.is_empty()
            && paths.is_empty()
        {
            let rest = &arms[1..];
            let runs = if head == "true" {
                Some(body)
            } else if !rest.is_empty() {
                self.if_chain(rest, otherwise, chained);
                return;
            } else {
                otherwise
            };
            match (runs, chained) {
                (Some(b), true) => {
                    self.line("} else {");
                    self.block(b);
                    self.line("}");
                }
                (None, true) => self.line("}"),
                (Some(b), false) => self.always(b),
                (None, false) => {}
            }
            return;
        }
        if chained {
            self.line(&format!("}} else if {} {{", heads[0]));
        } else {
            self.line(&format!("if {} {{", heads[0]));
        }
        for h in &heads[1..] {
            self.indent += 1;
            self.line(&format!("if {h} {{"));
        }
        self.shadowed.extend(narrowed);
        let before = self.paths.len();
        self.paths.extend(paths);
        self.block(body);
        self.paths.truncate(before);
        let rest = &arms[1..];
        // The `else` of each `if` inside, innermost first.
        for _ in &heads[1..] {
            self.else_part(rest, otherwise);
            self.line("}");
            self.indent -= 1;
        }
        if rest.is_empty() {
            if let Some(b) = otherwise {
                self.line("} else {");
                self.block(b);
            }
            self.line("}");
        } else if heads.len() == 1 && self.if_heads_len(&rest[0].0, &rest[0].1) == 1 {
            self.if_chain(rest, otherwise, true);
        } else {
            self.line("} else {");
            self.indent += 1;
            self.if_chain(rest, otherwise, false);
            self.indent -= 1;
            self.line("}");
        }
    }

    /// A block that always runs, as the lines around it; in a block of its
    /// own when it makes names, so they stay inside.
    fn always(&mut self, b: &Block) {
        let names = b.stmts.iter().any(|s| {
            matches!(
                s.kind,
                StmtKind::Local { .. } | StmtKind::LocalFunction { .. }
            )
        });
        if names {
            self.line("if true {");
            self.block(b);
            self.line("}");
        } else {
            let paths = self.paths.len();
            self.block_body(&b.stmts, b.end_line, false);
            self.paths.truncate(paths);
        }
    }

    /// The `else` of an `if` written inside another: the arms after it.
    fn else_part(&mut self, rest: &[(Expr, Block)], otherwise: Option<&Block>) {
        if rest.is_empty() {
            if let Some(b) = otherwise {
                self.line("} else {");
                self.block(b);
            }
            return;
        }
        self.line("} else {");
        self.indent += 1;
        self.if_chain(rest, otherwise, false);
        self.indent -= 1;
    }

    fn if_heads_len(&mut self, cond: &Expr, body: &Block) -> usize {
        let saved = (self.out.len(), self.notes.len(), self.uses.clone());
        let n = self.if_heads(cond, body).0.len();
        self.pending_paths.clear();
        self.out.truncate(saved.0);
        self.notes.truncate(saved.1);
        self.uses = saved.2;
        n
    }

    /// The heads of an `if`: `let x = x` for each name the test narrows
    /// and the body reads, then the rest of the test as one `bool`; and the
    /// narrowed names, which the body reads without `!`.
    fn if_heads(&mut self, cond: &Expr, body: &Block) -> (Vec<String>, Vec<usize>) {
        let mut parts = Vec::new();
        flatten_and(cond, &mut parts);
        let mut lets: Vec<(usize, String)> = Vec::new();
        let mut tests: Vec<String> = Vec::new();
        let mut narrowed: Vec<usize> = Vec::new();
        for p in &parts {
            // `x` or `x ~= nil` of an optional name read in the body.
            if let Some((v, filter)) = self.narrowing(p) {
                let inner = self.narrowed_var_in(body, v);
                let vt = self.node_ty(self.g.t.vars[v].node);
                let name = self.g.var_name(v);
                let base = root_var(self.g.t, v);
                let settable = self.g.t.vars[v].sets > 0 && self.assigned_in(body, v);
                // The value of a `local` folded in, or the name.
                let source = match &self.fold {
                    Some((f, text)) if *f == base => text.clone(),
                    _ => name.clone(),
                };
                let head = match filter {
                    // A name the body reads: `if let`; else a test.
                    Filter::NotNil
                        if vt.is_opt()
                            && !settable
                            && !matches!(vt.strip(), Ty::Bool)
                            && !inner.is_empty() =>
                    {
                        Some(format!("let {name} = {source}"))
                    }
                    Filter::IsA(k) if !settable => {
                        let class = &roblox::api().classes[k].name;
                        Some(format!("let {name} = {source} as? {class}"))
                    }
                    Filter::Kind(kind)
                        if !settable && matches!(vt.strip(), Ty::Dyn | Ty::Never | Ty::Any) =>
                    {
                        if kind == Kind::Table {
                            for &x in &inner {
                                self.cast_vars.insert(x, "[string: any]");
                            }
                        }
                        let t = match kind {
                            Kind::Number => {
                                let inner_t = self.narrowed_ty(body, v);
                                let wants_int = inner.iter().any(|&x| {
                                    self.g.t.nodes[self.g.t.vars[x].node]
                                        .wants
                                        .contains(&infer::Want::Int)
                                });
                                if matches!(inner_t, Ty::Int) || wants_int {
                                    "int"
                                } else {
                                    "number"
                                }
                            }
                            Kind::String => "string",
                            Kind::Bool => "bool",
                            Kind::Table => "[string: any]",
                        };
                        Some(format!("let {name} = {name} as? {t}"))
                    }
                    _ => None,
                };
                if let Some(head) = head {
                    // `x and x:IsA("C")`: one `let x = x as? C`.
                    if let Some(at) = lets.iter().position(|(b, _)| *b == base) {
                        if matches!(filter, Filter::IsA(_) | Filter::Kind(_)) {
                            lets[at].1 = head;
                        }
                    } else {
                        lets.push((base, head));
                    }
                    narrowed.extend(inner);
                    continue;
                }
            }
            // `x.f` of a field never set after it is made, which the body
            // reads: `if let f = x.f`.
            if let Some((key, name)) = self.field_narrowing(p, body)
                && !self.pending_paths.iter().any(|(k, _)| *k == key)
            {
                let text = self.expr(p_field(p), L_ANY).text;
                lets.push((usize::MAX - lets.len(), format!("let {name} = {text}")));
                self.pending_paths.push((key, name));
                continue;
            }
            let t = self.truth(p, true).at(L_AND + 1);
            // A value that is always there tests nothing.
            if t != "true" {
                tests.push(t);
            }
        }
        if lets.is_empty() {
            if tests.is_empty() {
                return (vec!["true".into()], narrowed);
            }
            return (vec![tests.join(" and ")], narrowed);
        }
        let mut heads: Vec<String> = lets.into_iter().map(|(_, h)| h).collect();
        if !tests.is_empty() {
            // The tests read the names the `let`s bind.
            let saved = std::mem::take(&mut self.shadowed);
            self.shadowed.extend(narrowed.iter().copied());
            let bases: Vec<usize> = parts
                .iter()
                .filter_map(|p| self.narrowing(p).map(|(v, _)| root_var(self.g.t, v)))
                .collect();
            for p in &parts {
                let mut found = Vec::new();
                walk_expr(p, &mut |e| {
                    if let Some(&x) = self.g.t.expr_var.get(&e.id)
                        && bases.contains(&root_var(self.g.t, x))
                    {
                        found.push(x);
                    }
                });
                self.shadowed.extend(found);
            }
            let mut again = Vec::new();
            for p in &parts {
                if self.narrowing(p).is_none() {
                    let t = self.truth(p, true).at(L_AND + 1);
                    if t != "true" {
                        again.push(t);
                    }
                }
            }
            self.shadowed = saved;
            if !again.is_empty() {
                heads.push(again.join(" and "));
            }
        }
        (heads, narrowed)
    }

    fn narrowed_ty(&self, body: &Block, v: usize) -> Ty {
        let inner = self.narrowed_var_in(body, v);
        inner
            .first()
            .map(|&x| self.node_ty(self.g.t.vars[x].node))
            .unwrap_or(Ty::Number)
    }

    /// `x.f` or `x.f ~= nil` where `x` is a name of a struct whose field
    /// `f` may be `nil`, is never set after the struct is made, and is read
    /// in `body`: the name's root variable and the field, and the name an
    /// `if let` gives it.
    fn field_narrowing(&self, p: &Expr, body: &Block) -> Option<((usize, String), String)> {
        let f = p_field(p);
        let ExprKind::Field(obj, field) = &f.kind else {
            return None;
        };
        let ExprKind::Name(_) = &obj.kind else {
            return None;
        };
        let v = root_var(self.g.t, *self.g.t.expr_var.get(&obj.id)?);
        let ft = self.ty(f);
        if !ft.is_opt() || matches!(ft.strip(), Ty::Bool) {
            return None;
        }
        let ot = self.ty(obj);
        let Some((table, Role::Struct(sname) | Role::Class(sname))) = self.g.role_of(&ot) else {
            return None;
        };
        let name = self
            .g
            .struct_fields(&sname)
            .and_then(|fs| fs.iter().find(|(l, _, _)| l == field))
            .map_or_else(|| snake(field), |(_, r, _)| r.clone());
        // Set nowhere once made, in any file, and the name is set nowhere
        // in the body.
        let mut set = self.assigned_in(body, v);
        for unit in self.g.units {
            walk_stmts(&unit.chunk.body, &mut |s| {
                let targets: Vec<&Expr> = match &s.kind {
                    StmtKind::Assign { targets, .. } => targets.iter().collect(),
                    StmtKind::Compound { target, .. } => vec![target],
                    _ => Vec::new(),
                };
                for t in targets {
                    if let ExprKind::Field(o, f2) = &t.kind
                        && f2 == field
                        && matches!(self.g.role_of(&self.ty(o)), Some((r, _)) if r == table)
                    {
                        set = true;
                    }
                }
            });
        }
        if set {
            return None;
        }
        let mut reads = 0;
        walk_all(body, &mut |e| {
            if let ExprKind::Field(o, f2) = &e.kind
                && f2 == field
                && let ExprKind::Name(_) = &o.kind
                && self.g.t.expr_var.get(&o.id).map(|&x| root_var(self.g.t, x)) == Some(v)
            {
                reads += 1;
            }
        });
        // A name the file already has stays as it was.
        let taken = self
            .g
            .t
            .vars
            .iter()
            .enumerate()
            .any(|(i, x)| x.unit == self.unit && self.g.var_name(i) == name);
        (reads > 0 && !taken).then_some(((v, field.clone()), name))
    }

    fn narrowing(&self, p: &Expr) -> Option<(usize, Filter)> {
        match &p.kind {
            ExprKind::Name(_) => {
                let v = *self.g.t.expr_var.get(&p.id)?;
                Some((v, Filter::NotNil))
            }
            ExprKind::Binary(BinOp::Ne, a, b) if matches!(b.kind, ExprKind::Nil) => {
                if let ExprKind::Name(_) = &a.kind {
                    let v = *self.g.t.expr_var.get(&a.id)?;
                    return Some((v, Filter::NotNil));
                }
                None
            }
            ExprKind::Method(o, m, args) if m == "IsA" && args.len() == 1 => {
                let ExprKind::Name(_) = &o.kind else {
                    return None;
                };
                let ExprKind::Str(s) = &args[0].kind else {
                    return None;
                };
                let k = roblox::api().class(&String::from_utf8_lossy(s))?;
                let v = *self.g.t.expr_var.get(&o.id)?;
                Some((v, Filter::IsA(k)))
            }
            ExprKind::Binary(BinOp::Eq, a, b) => {
                let ExprKind::Call(f, args) = &a.kind else {
                    return None;
                };
                if !matches!(&f.kind, ExprKind::Name(n) if n == "type" || n == "typeof")
                    || args.len() != 1
                {
                    return None;
                }
                let ExprKind::Name(_) = &args[0].kind else {
                    return None;
                };
                let ExprKind::Str(s) = &b.kind else {
                    return None;
                };
                let k = match s.as_slice() {
                    b"number" => Kind::Number,
                    b"string" => Kind::String,
                    b"boolean" => Kind::Bool,
                    b"table" => Kind::Table,
                    _ => return None,
                };
                let v = *self.g.t.expr_var.get(&args[0].id)?;
                Some((v, Filter::Kind(k)))
            }
            _ => None,
        }
    }

    /// The narrowed variables of `v` read inside `b`.
    fn narrowed_var_in(&self, b: &Block, v: usize) -> Vec<usize> {
        let base = root_var(self.g.t, v);
        let mut out = Vec::new();
        walk_all(b, &mut |e| {
            if let Some(&x) = self.g.t.expr_var.get(&e.id)
                && x != base
                && root_var(self.g.t, x) == base
                && !out.contains(&x)
            {
                out.push(x);
            }
        });
        out
    }

    fn assigned_in(&self, b: &Block, v: usize) -> bool {
        let base = root_var(self.g.t, v);
        let mut found = false;
        walk_stmts(b, &mut |s| {
            let targets: Vec<&Expr> = match &s.kind {
                StmtKind::Assign { targets, .. } => targets.iter().collect(),
                StmtKind::Compound { target, .. } => vec![target],
                _ => Vec::new(),
            };
            for t in targets {
                if let Some(&x) = self.g.t.expr_var.get(&t.id)
                    && root_var(self.g.t, x) == base
                {
                    found = true;
                }
            }
        });
        found
    }

    /// The class Roblox's methods take a name as, where it is given to
    /// one: `GetPlayerFromCharacter(character)` takes a `Model`.
    fn wanted_class(&self, v: usize) -> Option<usize> {
        let api = roblox::api();
        let mut found = None;
        walk_all(&self.g.units[self.unit].chunk.body, &mut |e| {
            let ExprKind::Method(o, m, args) = &e.kind else {
                return;
            };
            let Ty::Class(k) = self.ty(o).strip() else {
                return;
            };
            let Some((_, Member::Method(sig))) = api.member(k, m) else {
                return;
            };
            for (i, a) in args.iter().enumerate() {
                if self.g.t.expr_var.get(&a.id).map(|&x| root_var(self.g.t, x)) != Some(v) {
                    continue;
                }
                if let Some(roblox::ApiType::Named(n)) = sig.params.get(i).map(|p| &p.ty)
                    && let Some(c) = api.class(n)
                {
                    found = Some(c);
                }
            }
        });
        found
    }

    /// The name an early exit's test is about: `x` in `not x`.
    fn exit_var(&self, cond: &Expr) -> Option<usize> {
        match &cond.kind {
            ExprKind::Unary(UnOp::Not, x) => self.narrowing(x).map(|(v, _)| v),
            ExprKind::Binary(BinOp::Or, a, _) => match &a.kind {
                ExprKind::Unary(UnOp::Not, x) => self.narrowing(x).map(|(v, _)| v),
                _ => None,
            },
            ExprKind::Binary(BinOp::Eq, a, b) if matches!(b.kind, ExprKind::Nil) => {
                self.g.t.expr_var.get(&a.id).copied()
            }
            _ => None,
        }
    }

    /// `if not x then return end` after `local x = value`: `let x = value
    /// ?? return`, with `value` given when the `local` is folded in.
    fn early_exit(
        &mut self,
        s: &Stmt,
        cond: &Expr,
        body: &Block,
        value: Option<&Expr>,
    ) -> Option<()> {
        // `if not x then return ... end` or `if x == nil then ... end`.
        let (v, filter) = match &cond.kind {
            ExprKind::Unary(UnOp::Not, x) => self.narrowing(x)?,
            // `not x or not x:IsA("C")`.
            ExprKind::Binary(BinOp::Or, a, b) => {
                let (ExprKind::Unary(UnOp::Not, a), ExprKind::Unary(UnOp::Not, b)) =
                    (&a.kind, &b.kind)
                else {
                    return None;
                };
                let (va, fa) = self.narrowing(a)?;
                let (vb, fb) = self.narrowing(b)?;
                if root_var(self.g.t, va) != root_var(self.g.t, vb) || fa != Filter::NotNil {
                    return None;
                }
                (va, fb)
            }
            ExprKind::Binary(BinOp::Eq, a, b) if matches!(b.kind, ExprKind::Nil) => {
                let ExprKind::Name(_) = &a.kind else {
                    return None;
                };
                (*self.g.t.expr_var.get(&a.id)?, Filter::NotNil)
            }
            _ => return None,
        };
        let vt = self.node_ty(self.g.t.vars[v].node);
        let base = root_var(self.g.t, v);
        if self.g.t.vars[base].sets > 0 {
            return None;
        }
        // A test that never holds: a name already of the class.
        if let Filter::IsA(k) = filter
            && value.is_none()
            && !vt.is_opt()
            && matches!(vt.strip(), Ty::Class(j) if roblox::api().is_a(j, k))
        {
            return Some(());
        }
        // The narrowed name after the `if`.
        let after: Vec<usize> = self
            .g
            .t
            .vars
            .iter()
            .enumerate()
            .filter(|(i, x)| {
                *i != v
                    && x.narrows.is_some()
                    && root_var(self.g.t, *i) == base
                    && x.line == self.g.t.vars[base].line
            })
            .map(|(i, _)| i)
            .collect();
        let name = self.g.var_name(v);
        let leave = match body.stmts.as_slice() {
            [
                Stmt {
                    kind: StmtKind::Return(vs),
                    ..
                },
            ] => {
                if vs.is_empty() {
                    Some("return".to_string())
                } else {
                    let r = self.ret_values(vs);
                    Some(format!("return {r}"))
                }
            }
            [
                Stmt {
                    kind: StmtKind::Break,
                    ..
                },
            ] => Some("break".into()),
            [
                Stmt {
                    kind: StmtKind::Continue,
                    ..
                },
            ] => Some("continue".into()),
            _ => None,
        };
        let source = match value {
            Some(e) => {
                let level = if matches!(filter, Filter::IsA(_)) {
                    L_CAST
                } else {
                    L_COALESCE + 1
                };
                self.expr(e, level).at(level)
            }
            None => name.clone(),
        };
        // A name Roblox's calls take as a narrower class: cast where made.
        let filter = match (filter, value.is_some(), vt.strip()) {
            (Filter::NotNil, true, Ty::Class(j)) => match self.wanted_class(base) {
                Some(k) if k != j && roblox::api().is_a(k, j) => Filter::IsA(k),
                _ => filter,
            },
            _ => filter,
        };
        let rhs = match filter {
            Filter::NotNil if vt.is_opt() && !matches!(vt.strip(), Ty::Bool) => source,
            Filter::IsA(k) => format!("{source} as? {}", roblox::api().classes[k].name),
            _ => return None,
        };
        let _ = s;
        match leave {
            Some(l) => self.line(&format!("let {name} = {rhs} ?? {l}")),
            None => {
                if value.is_some() || matches!(filter, Filter::IsA(_)) {
                    self.line(&format!("let {name} = {rhs}"));
                }
                self.line(&format!("if {name} == nil {{"));
                self.block(body);
                self.line("}");
                self.line("");
                self.line(&format!("let {name} = {name}!"));
            }
        }
        self.shadowed.extend(after);
        Some(())
    }

    fn num_for(
        &mut self,
        var: &Binding,
        start: &Expr,
        end: &Expr,
        step: Option<&Expr>,
        body: &Block,
    ) {
        let v = self.g.t.binding_var.get(&var.id).copied();
        let name = v
            .map(|v| {
                if self.is_read(v) {
                    self.g.var_name(v)
                } else {
                    "_".into()
                }
            })
            .unwrap_or_else(|| "_".into());
        let a = self.int_expr(start);
        let b = self.int_expr(end);
        match step {
            None => self.line(&format!("for {name} in {a}..{b} {{")),
            Some(st) if matches!(&st.kind, ExprKind::Number(x, _) if *x == 1.0) => {
                self.line(&format!("for {name} in {a}..{b} {{"))
            }
            Some(st) => {
                let stp = self.int_expr(st);
                let k = self.temp_name();
                self.line(&format!("for {k} in 0..({b} - {a}) // {stp} {{"));
                self.line(&format!("    let {name} = {a} + {k} * {stp}"));
            }
        }
        self.loops.push((self.ret_stack.len(), true));
        self.block(body);
        self.loops.pop();
        self.line("}");
    }

    fn int_expr(&mut self, e: &Expr) -> String {
        let t = self.ty(e);
        let r = self.expr_needed(e, L_ADD);
        match t.strip() {
            Ty::Int => r,
            Ty::Number | Ty::NumHint => format!("math.floor({r})"),
            _ => r,
        }
    }

    fn gen_for(&mut self, s: &Stmt, vars: &[Binding], exprs: &[Expr], body: &Block) {
        // Each connection of a list of them disconnected: its end.
        if let Some(name) = self.lifetime_loop(vars, exprs, body) {
            self.line(&format!("{name}.end()"));
            return;
        }
        let vs: Vec<Option<usize>> = vars
            .iter()
            .map(|b| self.g.t.binding_var.get(&b.id).copied())
            .collect();
        let name = |w: &Self, v: Option<usize>| match v {
            Some(v) if w.is_read(v) => w.g.var_name(v),
            _ => "_".to_string(),
        };
        let (iter, kind) = match exprs.first().map(|e| &e.kind) {
            Some(ExprKind::Call(f, args))
                if args.len() == 1
                    && matches!(&f.kind, ExprKind::Name(n) if (n == "ipairs" || n == "pairs") && !self.g.t.expr_var.contains_key(&f.id)) =>
            {
                let ExprKind::Name(n) = &f.kind else {
                    unreachable!()
                };
                (&args[0], n.as_str())
            }
            Some(_) if exprs.len() == 1 => (&exprs[0], "pairs"),
            _ => {
                self.note(s.line, "a `for` over an iterator function", true);
                return;
            }
        };
        let it = self.ty(iter);
        let role = self.g.role_of(&it).map(|x| x.1);
        let is_list =
            matches!(role, Some(Role::List)) || matches!(it.strip(), Ty::Dyn) && kind == "ipairs";
        let src = if matches!(it, Ty::Dyn)
            && self.cast_of(iter).is_none()
            && !matches!(iter.kind, ExprKind::Method(..))
        {
            let (shape, empty) = if kind == "ipairs" {
                ("[any]", "[]")
            } else {
                ("[string: any]", "[:]")
            };
            let o = self.expr(iter, L_CAST);
            format!("({} as? {shape} ?? {empty})", o.at(L_CAST))
        } else {
            self.expr_needed(iter, L_POSTFIX)
        };
        // An untyped item used as a table: given its shape first.
        let item = vs.get(1).copied().flatten();
        let item_shape = item.and_then(|v| self.dyn_shape(self.g.t.vars[v].node));
        let k = name(self, vs.first().copied().flatten());
        let v = name(self, vs.get(1).copied().flatten());
        // Roblox's methods that give lists: `GetChildren`, `GetPlayers`.
        let api_list = matches!(iter.kind, ExprKind::Method(..)) && matches!(it.strip(), Ty::Dyn);
        if is_list || api_list || (kind == "ipairs") {
            if k == "_" {
                self.line(&format!("for {v} in {src} {{"));
            } else if v == "_" {
                self.line(&format!("for {k} in 1..{src}.len() {{"));
            } else {
                let tmp = if matches!(iter.kind, ExprKind::Name(_) | ExprKind::Field(..)) {
                    src.clone()
                } else {
                    let t = self.temp_name();
                    self.line(&format!("let {t} = {src}"));
                    t
                };
                self.line(&format!("for {k} in 1..{tmp}.len() {{"));
                match item_shape {
                    Some(shape) => {
                        self.line(&format!("    let {v} = {tmp}[{k}] as? {shape} ?? continue"));
                    }
                    None => self.line(&format!("    let {v} = {tmp}[{k}]!")),
                }
            }
            if let (Some(shape), Some(iv)) = (item_shape, item) {
                self.cast_vars.insert(iv, shape);
                if k == "_" {
                    self.line(&format!("    let {v} = {v} as? {shape} ?? continue"));
                }
            }
        } else if matches!(role, Some(Role::Map | Role::AnyMap) | Some(Role::Struct(_)))
            || matches!(it.strip(), Ty::Dyn)
        {
            if matches!(role, Some(Role::Struct(_))) {
                self.note(s.line, "a `for` over a struct's fields", true);
            }
            self.line(&format!("for ({k}, {v}) in {src} {{"));
        } else {
            self.line(&format!("for ({k}, {v}) in {src} {{"));
        }
        self.loops.push((self.ret_stack.len(), true));
        self.block(body);
        self.loops.pop();
        self.line("}");
    }

    // ---- Conditions.

    /// A test as a `bool`: Luau's truth (anything but `nil` and `false`)
    /// said in Rivet.
    fn cond(&mut self, e: &Expr) -> String {
        self.truth(e, true).at(L_ANY)
    }

    fn truth(&mut self, e: &Expr, holds: bool) -> R {
        match &e.kind {
            ExprKind::Paren(x) => self.truth(x, holds),
            ExprKind::Unary(UnOp::Not, x) => self.truth(x, !holds),
            ExprKind::Binary(op @ (BinOp::And | BinOp::Or), a, b)
                if self.is_test(a) && self.is_test(b) =>
            {
                // `not (a and b)` is `not a or not b`.
                let (op, level) = match (op, holds) {
                    (BinOp::And, true) | (BinOp::Or, false) => ("and", L_AND),
                    _ => ("or", L_OR),
                };
                let l = self.truth(a, holds);
                let r = self.truth(b, holds);
                R::new(format!("{} {op} {}", l.at(level), r.at(level + 1)), level)
            }
            ExprKind::True => R::new(if holds { "true" } else { "false" }, L_POSTFIX),
            ExprKind::False | ExprKind::Nil => {
                R::new(if holds { "false" } else { "true" }, L_POSTFIX)
            }
            _ => {
                let t = self.ty(e);
                let comparison = matches!(
                    &e.kind,
                    ExprKind::Binary(
                        BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge,
                        ..
                    )
                );
                match t {
                    Ty::Bool => {
                        let r = self.expr(e, if holds { L_ANY } else { L_NOT });
                        if holds {
                            r
                        } else {
                            R::new(format!("not {}", r.at(L_NOT)), L_NOT)
                        }
                    }
                    _ if comparison => {
                        let r = self.expr(e, L_CMP);
                        if holds {
                            r
                        } else {
                            R::new(format!("not {}", r.at(L_NOT)), L_NOT)
                        }
                    }
                    Ty::Opt(inner) if *inner == Ty::Bool => {
                        let r = self.expr(e, L_CMP);
                        R::new(
                            format!(
                                "{} {} true",
                                r.at(L_CMP + 1),
                                if holds { "==" } else { "!=" }
                            ),
                            L_CMP,
                        )
                    }
                    t if t.is_opt() || matches!(t, Ty::Dyn | Ty::Any) => {
                        let r = self.expr(e, L_CMP);
                        R::new(
                            format!(
                                "{} {} nil",
                                r.at(L_CMP + 1),
                                if holds { "!=" } else { "==" }
                            ),
                            L_CMP,
                        )
                    }
                    _ => {
                        // Anything else is always there.
                        R::new(if holds { "true" } else { "false" }, L_POSTFIX)
                    }
                }
            }
        }
    }

    fn is_test(&self, e: &Expr) -> bool {
        match &e.kind {
            ExprKind::Paren(x) | ExprKind::Unary(UnOp::Not, x) => self.is_test(x),
            ExprKind::Binary(BinOp::And | BinOp::Or, a, b) => self.is_test(a) && self.is_test(b),
            _ => {
                let t = self.ty(e);
                matches!(t, Ty::Bool)
                    || t.is_opt()
                    || matches!(
                        e.kind,
                        ExprKind::Binary(
                            BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge,
                            ..
                        )
                    )
            }
        }
    }

    // ---- Values.

    /// A value where Rivet needs one: an optional is taken out with `!`,
    /// as Luau would stop where it used a `nil`.
    fn value_expr(&mut self, e: &Expr) -> String {
        self.expr(e, L_ANY).text
    }

    fn value(&mut self, e: &Expr, r: &R) -> String {
        let _ = e;
        r.text.clone()
    }

    /// A value going where a type is wanted: `as?` for an untyped value,
    /// `!` for an optional going where none is.
    fn value_into(&mut self, e: &Expr, target: &Ty) -> String {
        let et = self.ty(e);
        // A table going where its type is known.
        if let ExprKind::Table(_) = &e.kind {
            return self.table_into(e, target);
        }
        let dyn_source = matches!(et, Ty::Dyn) || self.is_dyn_call(e);
        if dyn_source && !matches!(target.strip(), Ty::Dyn | Ty::Any | Ty::Never) {
            let r = self.expr(e, L_CAST);
            let tt = self.g.ty_text(&target.strip());
            if tt == "any" {
                return r.text;
            }
            let cast = format!("{} as? {tt}", r.at(L_CAST));
            if target.is_opt() {
                return cast;
            }
            return format!("({cast})!");
        }
        let r = self.expr(e, L_ANY);
        if et.is_opt() && !target.is_opt() && !matches!(target, Ty::Dyn | Ty::Any | Ty::Never) {
            return format!("{}!", r.at(L_POSTFIX));
        }
        r.text
    }

    fn is_dyn_call(&self, _e: &Expr) -> bool {
        false
    }

    /// An expression whose value is used: `x!` for an optional.
    fn expr_needed(&mut self, e: &Expr, level: u8) -> String {
        let t = self.ty(e);
        let r = self.expr(e, level);
        if t.is_opt() && !matches!(t, Ty::Nil) {
            format!("{}!", r.at(L_POSTFIX))
        } else {
            r.at(level)
        }
    }

    fn table_into(&mut self, e: &Expr, target: &Ty) -> String {
        let ExprKind::Table(fields) = &e.kind else {
            unreachable!()
        };
        // An empty list of connections given back.
        if self.g.t.empty_lifetimes.contains(&e.id) {
            return "Lifetime()".into();
        }
        let et = self.ty(e);
        let t = if matches!(target.strip(), Ty::Table(_)) {
            target.strip()
        } else {
            et.strip()
        };
        let role = self.g.role_of(&t).map(|x| x.1);
        match role {
            Some(Role::List) => {
                let items: Vec<String> = fields
                    .iter()
                    .filter_map(|f| match f {
                        Field::Item(x) => Some(self.value_expr(x)),
                        _ => None,
                    })
                    .collect();
                format!("[{}]", items.join(", "))
            }
            Some(Role::Map) | Some(Role::AnyMap) => {
                if fields.is_empty() {
                    return "[:]".into();
                }
                let mut entries = Vec::new();
                for f in fields {
                    match f {
                        Field::Named(n, x) => {
                            let v = self.value_expr(x);
                            entries.push(format!("{}: {v}", quote(n.as_bytes())));
                        }
                        Field::Keyed(k, x) => {
                            let kt = self.value_expr(k);
                            let v = self.value_expr(x);
                            entries.push(format!("{kt}: {v}"));
                        }
                        Field::Item(x) => {
                            let v = self.value_expr(x);
                            entries.push(format!("{}: {v}", entries.len() + 1));
                        }
                    }
                }
                self.multi("[", &entries, "]")
            }
            Some(Role::Struct(name)) | Some(Role::Class(name)) => {
                let mut args = Vec::new();
                let fields_of = self.g.struct_fields(&name).cloned().unwrap_or_default();
                for f in fields {
                    match f {
                        Field::Named(n, x) => {
                            let fnode = fields_of
                                .iter()
                                .find(|(l, _, _)| l == n)
                                .map(|(_, _, n)| *n);
                            let ft = fnode.map(|n| self.node_ty(n)).unwrap_or(Ty::Dyn);
                            let v = self.value_into(x, &ft);
                            args.push(format!("{}: {v}", snake(n)));
                        }
                        Field::Keyed(k, x) => {
                            if let ExprKind::Str(s) = &k.kind {
                                let n = String::from_utf8_lossy(s).into_owned();
                                let v = self.value_expr(x);
                                args.push(format!("{}: {v}", snake(&n)));
                            }
                        }
                        Field::Item(_) => {}
                    }
                }
                self.multi(&format!("{name}("), &args, ")")
            }
            Some(Role::Namespace(_)) => "nil".into(),
            _ => {
                self.note(
                    e.line,
                    "a table that holds both a list and named fields",
                    true,
                );
                "nil".into()
            }
        }
    }

    fn multi(&self, open: &str, items: &[String], close: &str) -> String {
        let one = format!("{open}{}{close}", items.join(", "));
        if one.len() + self.indent * 4 < 90 && !one.contains('\n') {
            return one;
        }
        let pad = "    ".repeat(self.indent + 1);
        let end = "    ".repeat(self.indent);
        let mut s = format!("{open}\n");
        for i in items {
            let _ = writeln!(s, "{pad}{i},");
        }
        s.push_str(&end);
        s.push_str(close);
        s
    }

    /// An expression, in parentheses unless it binds at least as tightly
    /// as `level`.
    pub fn expr(&mut self, e: &Expr, level: u8) -> R {
        let r = self.expr_inner(e);
        if r.level >= level {
            r
        } else {
            R::new(format!("({})", r.text), L_POSTFIX)
        }
    }

    fn expr_inner(&mut self, e: &Expr) -> R {
        match &e.kind {
            ExprKind::Nil => R::new("nil", L_POSTFIX),
            ExprKind::True => R::new("true", L_POSTFIX),
            ExprKind::False => R::new("false", L_POSTFIX),
            ExprKind::Number(v, raw) => R::new(number(*v, raw), L_POSTFIX),
            ExprKind::Str(s) => {
                if std::str::from_utf8(s).is_err() {
                    self.note(e.line, "a string that is not UTF-8 text", true);
                }
                R::new(quote(s), L_POSTFIX)
            }
            ExprKind::Interp(parts, es) => {
                let mut s = String::from("\"");
                for (i, p) in parts.iter().enumerate() {
                    s.push_str(&quote_inner(p));
                    if let Some(x) = es.get(i) {
                        let v = self.interp_value(x);
                        let _ = write!(s, "{{{v}}}");
                    }
                }
                s.push('"');
                R::new(s, L_POSTFIX)
            }
            ExprKind::Vararg => {
                self.note(e.line, "`...`, any number of values", true);
                R::new("nil", L_POSTFIX)
            }
            ExprKind::Function(f) => {
                let c = self.closure(f);
                R::new(c, L_ANY)
            }
            ExprKind::Table(_) => {
                let t = self.ty(e);
                R::new(self.table_into(e, &t), L_POSTFIX)
            }
            ExprKind::Name(n) => self.name(e, n),
            ExprKind::Paren(x) => self.expr_inner(x),
            ExprKind::Field(obj, name) => self.field(e, obj, name),
            ExprKind::Index(obj, key) => self.index(e, obj, key),
            ExprKind::Call(f, args) => self.call(e, f, args),
            ExprKind::Method(obj, m, args) => self.method(e, obj, m, args),
            ExprKind::Unary(op, x) => match op {
                UnOp::Not => self.truth(x, false),
                UnOp::Neg => {
                    let r = self.expr_needed(x, L_UNARY);
                    R::new(format!("-{r}"), L_UNARY)
                }
                UnOp::Len => {
                    let t = self.ty(x);
                    let r = self.expr_needed(x, L_POSTFIX);
                    if matches!(t.strip(), Ty::Str) {
                        R::new(format!("string.len({r})"), L_POSTFIX)
                    } else {
                        R::new(format!("{r}.len()"), L_POSTFIX)
                    }
                }
            },
            ExprKind::Binary(op, a, b) => self.binary(e, *op, a, b),
            ExprKind::IfElse(arms, otherwise) => {
                let mut s = String::new();
                for (k, (c, v)) in arms.iter().enumerate() {
                    let ct = self.cond(c);
                    let vt = self.value_expr(v);
                    if k == 0 {
                        let _ = write!(s, "if {ct} {{ {vt} }}");
                    } else {
                        let _ = write!(s, " else if {ct} {{ {vt} }}");
                    }
                }
                let o = self.value_expr(otherwise);
                let _ = write!(s, " else {{ {o} }}");
                R::new(s, L_ANY)
            }
            ExprKind::Cast(x, _) => {
                let t = self.ty(e);
                let xt = self.ty(x);
                let checked = match (t.strip(), xt.strip()) {
                    (Ty::Class(k), Ty::Class(j)) if k != j && roblox::api().is_a(k, j) => Some(k),
                    (Ty::Class(k), Ty::Dyn | Ty::Never) => Some(k),
                    _ => None,
                };
                let Some(k) = checked else {
                    // Already one, or `nil` only.
                    if !t.is_opt() && xt.is_opt() && matches!(t.strip(), Ty::Class(_)) {
                        let r = self.expr(x, L_COALESCE + 1);
                        return self.checked(r.at(L_COALESCE + 1));
                    }
                    return self.expr_inner(x);
                };
                let r = self.expr(x, L_CAST);
                let class = &roblox::api().classes[k].name;
                let cast = format!("{} as? {class}", r.at(L_CAST));
                if t.is_opt() {
                    R::new(cast, L_CAST)
                } else {
                    self.checked(cast)
                }
            }
        }
    }

    /// Luau's `x :: C`, said to be one, checked once: `x as? C ?? return`
    /// in a function that gives back nothing, `?? continue` in a loop's
    /// pass; elsewhere a stop that names the line, `(x as? C)!`.
    fn checked(&mut self, opt: String) -> R {
        match self.leave() {
            Some(l) => R::new(format!("{opt} ?? {l}"), L_COALESCE),
            None => R::new(format!("({opt})!"), L_POSTFIX),
        }
    }

    /// How the code here leaves its pass or its function, if it can.
    fn leave(&self) -> Option<&'static str> {
        if let Some(&(depth, next)) = self.loops.last()
            && depth == self.ret_stack.len()
        {
            return next.then_some("continue");
        }
        let (froot, _) = self.ret_stack.last()?;
        let info = &self.g.t.funcs[(*froot)?];
        self.g.ret_text(info).is_none().then_some("return")
    }

    fn interp_value(&mut self, x: &Expr) -> String {
        // `tostring(x)` inside a string is `x`.
        if let ExprKind::Call(f, args) = &x.kind
            && matches!(&f.kind, ExprKind::Name(n) if n == "tostring")
            && args.len() == 1
        {
            return self.interp_value(&args[0]);
        }
        let t = self.ty(x);
        match t.strip() {
            Ty::Class(_) => {
                let r = self.expr_needed(x, L_POSTFIX);
                format!("{r}.Name")
            }
            Ty::Dyn | Ty::Any => {
                // What a save or a page holds is most often a number.
                let wants_str = self
                    .g
                    .t
                    .expr_node
                    .get(&x.id)
                    .is_some_and(|&n| self.g.t.nodes[n].wants.contains(&infer::Want::Str));
                let r = self.expr(x, L_CAST);
                if wants_str {
                    format!("{} as? string ?? \"nil\"", r.at(L_CAST))
                } else {
                    format!("{} as? number ?? 0", r.at(L_CAST))
                }
            }
            Ty::REnum(_) | Ty::Data(_) => {
                let r = self.expr_needed(x, L_POSTFIX);
                self.note(x.line, "a Roblox value shown in a string", false);
                format!("{r}.Name")
            }
            _ => self.expr_needed(x, L_ANY),
        }
    }

    fn name(&mut self, e: &Expr, n: &str) -> R {
        match self.g.t.expr_var.get(&e.id) {
            Some(&v) => {
                if let Some((of, name)) = &self.error_of
                    && root_var(self.g.t, v) == *of
                {
                    return R::new(name.clone(), L_POSTFIX);
                }
                // A paths narrowed by `if let`.
                let name = self.g.var_name(v);
                R::new(name, L_POSTFIX)
            }
            None => {
                let api = roblox::api();
                match n {
                    "game" => R::new("game", L_POSTFIX),
                    "workspace" => R::new("workspace", L_POSTFIX),
                    "script" => {
                        self.note(
                            e.line,
                            "`script`: Rivet's code is not a script of the place",
                            true,
                        );
                        R::new("script", L_POSTFIX)
                    }
                    "_G" | "shared" | "getfenv" | "setfenv" | "loadstring" | "rawget"
                    | "rawset" | "rawequal" | "getmetatable" | "newproxy" | "select" | "unpack" => {
                        self.note(e.line, format!("`{n}`, which Rivet has no form for"), true);
                        R::new(n, L_POSTFIX)
                    }
                    _ if api.library_index.contains_key(n)
                        || api.datatype_index.contains_key(n)
                        || n == "Enum"
                        || n == "Instance" =>
                    {
                        R::new(n, L_POSTFIX)
                    }
                    _ => {
                        self.note(
                            e.line,
                            format!("`{n}`, a global this game doesn't declare"),
                            true,
                        );
                        R::new(n, L_POSTFIX)
                    }
                }
            }
        }
    }

    fn field(&mut self, e: &Expr, obj: &Expr, name: &str) -> R {
        // A field an `if let` narrowed: its name.
        if let ExprKind::Name(_) = &obj.kind
            && let Some(&v) = self.g.t.expr_var.get(&obj.id)
        {
            let key = (root_var(self.g.t, v), name.to_string());
            if let Some((_, n)) = self.paths.iter().rev().find(|(k, _)| *k == key) {
                return R::new(n.clone(), L_POSTFIX);
            }
        }
        let ot = self.ty(obj);
        // `game.Players` and `game.Workspace`.
        if matches!(&obj.kind, ExprKind::Name(g) if g == "game" && !self.g.t.expr_var.contains_key(&obj.id))
        {
            if name == "Workspace" {
                return R::new("workspace", L_POSTFIX);
            }
            if roblox::api()
                .class(name)
                .is_some_and(|k| roblox::api().classes[k].service)
            {
                return R::new(name, L_POSTFIX);
            }
        }
        match self.g.role_of(&ot) {
            Some((r, Role::Namespace(u))) => {
                if let Some((n, fu)) = self.g.flat_name(r, name).cloned() {
                    if self.g.kept.contains(&fu) {
                        let decl = self.luau_decl(r, name);
                        self.luau_uses
                            .entry(fu)
                            .or_default()
                            .insert(name.to_string(), decl);
                        return R::new(format!("{}.{name}", self.g.luau_alias(fu)), L_POSTFIX);
                    }
                    if fu != self.unit {
                        let file = self.g.files[fu].clone();
                        self.uses.insert((file, n.clone()));
                    }
                    let _ = u;
                    return R::new(n, L_POSTFIX);
                }
                self.note(
                    e.line,
                    format!("`{name}` is read from a module that doesn't set it"),
                    true,
                );
                return R::new(snake(name), L_POSTFIX);
            }
            Some((_, Role::Class(n))) if self.is_class_table(&ot) => {
                return R::new(format!("{n}.{}", snake(name)), L_POSTFIX);
            }
            Some((_, Role::Struct(_) | Role::Class(_))) => {
                let o = self.expr_needed(obj, L_POSTFIX);
                return R::new(format!("{o}.{}", snake(name)), L_POSTFIX);
            }
            Some((_, Role::Map | Role::AnyMap)) => {
                let o = self.expr_needed(obj, L_POSTFIX);
                return R::new(format!("{o}[{}]", quote(name.as_bytes())), L_POSTFIX);
            }
            _ => {}
        }
        match ot.strip() {
            Ty::Class(k) => {
                let api = roblox::api();
                let o = self.expr_needed(obj, L_POSTFIX);
                if api.member(k, name).is_some() {
                    return R::new(format!("{o}.{name}"), L_POSTFIX);
                }
                // A property of one class under this one, as `Shape` of a
                // `Part` read on a `BasePart`: as Luau would, stop if it
                // isn't one.
                let under: Vec<usize> = (0..api.classes.len())
                    .filter(|&c| {
                        c != k
                            && api.is_a(c, k)
                            && matches!(api.classes[c].members.get(name), Some(Member::Prop { .. }))
                    })
                    .collect();
                if let [c] = under.as_slice() {
                    return R::new(
                        format!("({o} as? {})!.{name}", api.classes[*c].name),
                        L_POSTFIX,
                    );
                }
                // A child by its name: as Luau would, stop if it is missing.
                let et = self.ty(e);
                let class = match et.strip() {
                    Ty::Class(c) => api.classes[c].name.clone(),
                    _ => "Instance".into(),
                };
                if class == "Instance" {
                    return R::new(
                        format!("{o}.FindFirstChild({})!", quote(name.as_bytes())),
                        L_POSTFIX,
                    );
                }
                R::new(
                    format!(
                        "({}.FindFirstChild({}) as? {class})!",
                        o,
                        quote(name.as_bytes())
                    ),
                    L_POSTFIX,
                )
            }
            Ty::Dyn => {
                if self.cast_of(obj).is_some() {
                    let o = self.expr(obj, L_POSTFIX);
                    return R::new(
                        format!("{}[{}]", o.at(L_POSTFIX), quote(name.as_bytes())),
                        L_POSTFIX,
                    );
                }
                let o = self.expr(obj, L_CAST);
                R::new(
                    format!(
                        "({} as? [string: any] ?? [:])[{}]",
                        o.at(L_CAST),
                        quote(name.as_bytes())
                    ),
                    L_POSTFIX,
                )
            }
            _ => {
                let o = self.expr_needed(obj, L_POSTFIX);
                R::new(format!("{o}.{name}"), L_POSTFIX)
            }
        }
    }

    fn is_class_table(&self, t: &Ty) -> bool {
        match t.strip() {
            Ty::Table(tb) => self.g.t.tables[self.g.t.table_root(tb)].is_class,
            _ => false,
        }
    }

    fn index(&mut self, _e: &Expr, obj: &Expr, key: &Expr) -> R {
        let ot = self.ty(obj);
        if let ExprKind::Str(s) = &key.kind {
            let name = String::from_utf8_lossy(s).into_owned();
            if matches!(
                self.g.role_of(&ot),
                Some((_, Role::Struct(_) | Role::Class(_) | Role::Namespace(_)))
            ) {
                return self.field(_e, obj, &name);
            }
        }
        if matches!(ot, Ty::Dyn) && self.cast_of(obj).is_none() {
            let int_key = matches!(self.ty(key).strip(), Ty::Int | Ty::NumHint);
            let (shape, empty) = if int_key {
                ("[any]", "[]")
            } else {
                ("[string: any]", "[:]")
            };
            let o = self.expr(obj, L_CAST);
            let k = self.value_expr(key);
            return R::new(
                format!("({} as? {shape} ?? {empty})[{k}]", o.at(L_CAST)),
                L_POSTFIX,
            );
        }
        let o = self.expr_needed(obj, L_POSTFIX);
        let k = self.value_expr(key);
        R::new(format!("{o}[{k}]"), L_POSTFIX)
    }

    fn binary(&mut self, e: &Expr, op: BinOp, a: &Expr, b: &Expr) -> R {
        match op {
            BinOp::Concat => {
                let mut parts = Vec::new();
                flatten_concat(e, &mut parts);
                let mut s = String::from("\"");
                for p in parts {
                    match &p.kind {
                        ExprKind::Str(bytes) => s.push_str(&quote_inner(bytes)),
                        _ => {
                            let v = self.interp_value(p);
                            let _ = write!(s, "{{{v}}}");
                        }
                    }
                }
                s.push('"');
                R::new(s, L_POSTFIX)
            }
            BinOp::And => {
                // A value that is always there: the right side.
                let at = self.ty(a);
                if !at.is_opt() && !matches!(at.strip(), Ty::Bool | Ty::Dyn | Ty::Any | Ty::Never) {
                    return self.expr(b, L_ANY);
                }
                // `x and x.y`: `x?.y`.
                if let Some(r) = self.and_chain(e, a, b) {
                    return r;
                }
                if matches!(self.ty(e).strip(), Ty::Bool) && matches!(self.ty(a).strip(), Ty::Bool)
                {
                    if self.is_test(a) && self.is_test(b) {
                        return self.truth(e, true);
                    }
                    let l = self.expr(a, L_AND);
                    let r = self.expr(b, L_AND + 1);
                    return R::new(format!("{} and {}", l.at(L_AND), r.at(L_AND + 1)), L_AND);
                }
                let c = self.cond(a);
                let v = self.value_expr(b);
                R::new(format!("if {c} {{ {v} }} else {{ nil }}"), L_ANY)
            }
            BinOp::Or => {
                // `c and x or y`: `if c { x } else { y }`.
                if let ExprKind::Binary(BinOp::And, c, x) = &a.kind {
                    let xt = self.ty(x);
                    if !xt.is_opt() && xt != Ty::Bool {
                        let ct = self.cond(c);
                        let target = self.ty(e).strip();
                        let xv = self.value_into(x, &target);
                        let yv = self.value_into(b, &target);
                        return R::new(format!("if {ct} {{ {xv} }} else {{ {yv} }}"), L_ANY);
                    }
                }
                let at = self.ty(a);
                if matches!(at, Ty::Bool) && matches!(self.ty(b).strip(), Ty::Bool) {
                    if self.is_test(a) && self.is_test(b) {
                        return self.truth(e, true);
                    }
                    let l = self.expr(a, L_OR);
                    let r = self.expr(b, L_OR + 1);
                    return R::new(format!("{} or {}", l.at(L_OR), r.at(L_OR + 1)), L_OR);
                }
                if at.is_opt() {
                    let l = self.expr(a, L_COALESCE + 1);
                    let target = self.ty(e).strip();
                    let r = self.value_into(
                        b,
                        &if self.ty(e).is_opt() {
                            self.ty(e)
                        } else {
                            target
                        },
                    );
                    return R::new(format!("{} ?? {}", l.at(L_COALESCE + 1), r), L_COALESCE);
                }
                if matches!(at, Ty::Dyn | Ty::Any) {
                    let et = self.ty(e).strip();
                    let tt = self.g.ty_text(&et);
                    let l = self.expr(a, L_CAST);
                    let r = self.value_into(b, &et);
                    if tt == "any" {
                        return R::new(format!("{} ?? {r}", l.at(L_COALESCE + 1)), L_COALESCE);
                    }
                    return R::new(format!("{} as? {tt} ?? {r}", l.at(L_CAST)), L_COALESCE);
                }
                // Anything else is always there: the right side never runs.
                self.expr(a, L_ANY)
            }
            BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge => {
                let sym = match op {
                    BinOp::Eq => "==",
                    BinOp::Ne => "!=",
                    BinOp::Lt => "<",
                    BinOp::Le => "<=",
                    BinOp::Gt => ">",
                    _ => ">=",
                };
                let (at, bt) = (self.ty(a), self.ty(b));
                // An id beside a plain number: `game.PlaceId == HUB`.
                let (ka, kb) = (self.api_kind(a), self.api_kind(b));
                if ka != kb {
                    let side = |w: &mut Self, x: &Expr, kind: &Option<String>| match kind {
                        Some(k) if w.api_kind(x).is_none() && w.needs_as(x, k) => {
                            format!("{} as {k}", w.expr(x, L_CAST).at(L_CAST))
                        }
                        _ => w.expr_needed(x, L_CMP + 1),
                    };
                    let l = side(self, a, &kb);
                    let r = side(self, b, &ka);
                    return R::new(format!("{l} {sym} {r}"), L_CMP);
                }
                let order = !matches!(op, BinOp::Eq | BinOp::Ne);
                let l = if order {
                    self.expr_needed(a, L_CMP + 1)
                } else {
                    self.cmp_side(a, &bt)
                };
                let r = if order {
                    self.expr_needed(b, L_CMP + 1)
                } else {
                    self.cmp_side(b, &at)
                };
                R::new(format!("{l} {sym} {r}"), L_CMP)
            }
            _ => {
                let (sym, level, right) = match op {
                    BinOp::Add => ("+", L_ADD, L_ADD + 1),
                    BinOp::Sub => ("-", L_ADD, L_ADD + 1),
                    BinOp::Mul => ("*", L_MUL, L_MUL + 1),
                    BinOp::Div => ("/", L_MUL, L_MUL + 1),
                    BinOp::IDiv => ("//", L_MUL, L_MUL + 1),
                    BinOp::Mod => ("%", L_MUL, L_MUL + 1),
                    _ => ("^", L_POW, L_UNARY),
                };
                let (left_level, right_level) = if op == BinOp::Pow {
                    (L_POW + 1, right)
                } else {
                    (level, right)
                };
                let l = self.num_operand(a, left_level);
                let r = self.num_operand(b, right_level);
                R::new(format!("{l} {sym} {r}"), level)
            }
        }
    }

    fn num_operand(&mut self, x: &Expr, level: u8) -> String {
        let t = self.ty(x);
        if matches!(t, Ty::Dyn | Ty::Any) {
            let r = self.expr(x, L_CAST);
            return format!("({} as? number)!", r.at(L_CAST));
        }
        self.expr_needed(x, level)
    }

    fn cmp_side(&mut self, x: &Expr, other: &Ty) -> String {
        let t = self.ty(x);
        if matches!(t, Ty::Dyn) && !matches!(other.strip(), Ty::Dyn | Ty::Nil | Ty::Never) {
            let tt = self.g.ty_text(&other.strip());
            let r = self.expr(x, L_CAST);
            return format!("{} as? {tt}", r.at(L_CAST));
        }
        self.expr(x, L_CMP + 1).at(L_CMP + 1)
    }

    /// `x and x.y` and `x and x:m()`: the read through `?.`.
    fn and_chain(&mut self, _e: &Expr, a: &Expr, b: &Expr) -> Option<R> {
        let at = self.ty(a);
        if !at.is_opt() {
            return None;
        }
        let (obj, rest) = match &b.kind {
            ExprKind::Field(o, n) => (o, format!(".{n}")),
            ExprKind::Cast(inner, _) => {
                if let ExprKind::Method(o, m, args) = &inner.kind
                    && same_expr(o, a)
                {
                    let r = self.and_method(a, m, args)?;
                    let t = self.ty(b);
                    if let Ty::Class(k) = t.strip() {
                        let class = &roblox::api().classes[k].name;
                        return Some(R::new(format!("{} as? {class}", r), L_CAST));
                    }
                    return Some(R::new(r, L_POSTFIX));
                }
                return None;
            }
            ExprKind::Method(o, m, args) => {
                if !same_expr(o, a) {
                    return None;
                }
                let r = self.and_method(a, m, args)?;
                return Some(R::new(r, L_POSTFIX));
            }
            _ => return None,
        };
        if !same_expr(obj, a) {
            return None;
        }
        let l = self.expr(a, L_POSTFIX);
        let ot = at.strip();
        match ot {
            Ty::Class(_) => Some(R::new(format!("{}?{rest}", l.text), L_POSTFIX)),
            _ => {
                let ExprKind::Field(_, n) = &b.kind else {
                    return None;
                };
                match self.g.role_of(&ot) {
                    Some((_, Role::Struct(_) | Role::Class(_))) => {
                        Some(R::new(format!("{}?.{}", l.text, snake(n)), L_POSTFIX))
                    }
                    _ => None,
                }
            }
        }
    }

    fn and_method(&mut self, a: &Expr, m: &str, args: &[Expr]) -> Option<String> {
        let at = self.ty(a).strip();
        if !matches!(at, Ty::Class(_)) {
            return None;
        }
        let l = self.expr(a, L_POSTFIX);
        let vs: Vec<String> = args.iter().map(|x| self.value_expr(x)).collect();
        Some(format!("{}?.{m}({})", l.text, vs.join(", ")))
    }

    fn call(&mut self, e: &Expr, f: &Expr, args: &[Expr]) -> R {
        let global = match &f.kind {
            ExprKind::Name(n) if !self.g.t.expr_var.contains_key(&f.id) => Some(n.as_str()),
            _ => None,
        };
        if let Some(g) = global
            && let Some(r) = self.global_call(e, g, args)
        {
            return r;
        }
        if let ExprKind::Field(obj, name) = &f.kind
            && let ExprKind::Name(lib) = &obj.kind
            && !self.g.t.expr_var.contains_key(&obj.id)
            && let Some(r) = self.lib_call(e, lib, name, args)
        {
            return r;
        }
        let callee = self.expr(f, L_POSTFIX);
        let ft = self.ty(f);
        let params: Vec<Ty> = match ft.strip() {
            Ty::Func(fid) => {
                let fr = self.g.t.func_root(fid);
                self.g.t.funcs[fr]
                    .params
                    .iter()
                    .map(|p| self.node_ty(*p))
                    .collect()
            }
            _ => Vec::new(),
        };
        let vs: Vec<String> = args
            .iter()
            .enumerate()
            .map(|(i, a)| match params.get(i) {
                Some(t) => {
                    let t = t.clone();
                    self.value_into(a, &t)
                }
                None => self.value_expr(a),
            })
            .collect();
        let wait = self.g.call_yields(e) && self.in_closure == 0;
        if self.g.call_yields(e) && self.in_closure > 0 {
            self.note(e.line, "a call that waits inside a function value", true);
        }
        let aw = if wait { "await " } else { "" };
        R::new(
            format!("{aw}{}({})", callee.text, vs.join(", ")),
            if wait { L_UNARY } else { L_POSTFIX },
        )
    }

    fn global_call(&mut self, e: &Expr, g: &str, args: &[Expr]) -> Option<R> {
        Some(match g {
            "print" | "warn" => {
                let text = if args.len() == 1
                    && matches!(
                        self.ty(&args[0]).strip(),
                        Ty::Str | Ty::Int | Ty::Number | Ty::NumHint | Ty::Bool
                    )
                    && !self.ty(&args[0]).is_opt()
                {
                    self.value_expr(&args[0])
                } else {
                    // Roblox prints several values with a space between
                    // (`print("in:", "Dummy", 3)` on Roblox through Open Cloud,
                    // 2026-12-15: `in: Dummy 3`).
                    let vs: Vec<String> = args
                        .iter()
                        .map(|a| format!("{{{}}}", self.interp_value(a)))
                        .collect();
                    format!("\"{}\"", vs.join(" "))
                };
                R::new(format!("{g}({text})"), L_POSTFIX)
            }
            "error" => {
                let m = args
                    .first()
                    .map(|a| self.value_expr(a))
                    .unwrap_or_else(|| "\"error\"".into());
                R::new(format!("error({m})"), L_POSTFIX)
            }
            "tostring" if args.len() == 1 => {
                let v = self.interp_value(&args[0]);
                R::new(format!("\"{{{v}}}\""), L_POSTFIX)
            }
            "tonumber" if args.len() == 1 => {
                let wants_int = self
                    .g
                    .t
                    .expr_node
                    .get(&e.id)
                    .is_some_and(|&n| self.g.t.nodes[n].wants.contains(&infer::Want::Int));
                let t = if wants_int {
                    Ty::Int
                } else {
                    self.ty(e).strip()
                };
                let v = if matches!(self.ty(&args[0]), Ty::Dyn) {
                    let r = self.expr(&args[0], L_CAST);
                    format!("{} as? string ?? \"\"", r.at(L_CAST))
                } else {
                    self.value_expr(&args[0])
                };
                if matches!(t, Ty::Int) {
                    R::new(format!("int.parse({v})"), L_POSTFIX)
                } else {
                    R::new(format!("number.parse({v})"), L_POSTFIX)
                }
            }
            "wait" => {
                let v = args.first().map(|a| self.value_expr(a)).unwrap_or_default();
                R::new(format!("await task.wait({v})"), L_UNARY)
            }
            "tick" => R::new("os.clock()", L_POSTFIX),
            "type" | "typeof" if args.len() == 1 => {
                self.note(e.line, format!("`{g}(...)` read as a value"), true);
                R::new("\"\"", L_POSTFIX)
            }
            "setmetatable" if args.len() == 2 && !matches!(args[0].kind, ExprKind::Table(_)) => {
                self.note(
                    e.line,
                    "`setmetatable` of a table made before it: an object Rivet writes as a struct made whole",
                    true,
                );
                R::new("nil", L_POSTFIX)
            }
            "setmetatable" if args.len() == 2 => {
                let t = self.ty(&args[0]);
                return Some(R::new(self.table_into(&args[0], &t), L_POSTFIX));
            }
            "require" => {
                if !self.g.t.requires.contains_key(&e.id) {
                    self.note(
                        e.line,
                        "a `require` of a module this game doesn't hold",
                        true,
                    );
                }
                R::new("nil", L_POSTFIX)
            }
            "pcall" | "xpcall" => {
                self.note(e.line, format!("`{g}` read as a value"), true);
                R::new("nil", L_POSTFIX)
            }
            "assert" if !args.is_empty() => {
                let v = self.expr(&args[0], L_COALESCE + 1);
                let msg = args
                    .get(1)
                    .map(|m| self.value_expr(m))
                    .unwrap_or_else(|| "\"assertion failed!\"".into());
                R::new(
                    format!("{} ?? error({msg})", v.at(L_COALESCE + 1)),
                    L_COALESCE,
                )
            }
            "ipairs" | "pairs" | "next" => {
                self.note(e.line, format!("`{g}` outside a `for`"), true);
                R::new("nil", L_POSTFIX)
            }
            _ => return None,
        })
    }

    fn lib_call(&mut self, e: &Expr, lib: &str, name: &str, args: &[Expr]) -> Option<R> {
        let first = |w: &mut Self| w.expr_needed(&args[0], L_POSTFIX);
        Some(match (lib, name) {
            ("table", "insert") if args.len() == 2 => {
                let t = first(self);
                let v = self.value_expr(&args[1]);
                R::new(format!("{t}.push({v})"), L_POSTFIX)
            }
            ("table", "insert") if args.len() == 3 => {
                self.note(e.line, "`table.insert` at a place in a list", true);
                R::new("nil", L_POSTFIX)
            }
            ("table", "remove") if args.len() == 1 => {
                let t = first(self);
                R::new(format!("{t}.remove({t}.len())"), L_POSTFIX)
            }
            ("table", "remove") if args.len() == 2 => {
                let t = first(self);
                let i = self.value_expr(&args[1]);
                R::new(format!("{t}.remove({i})"), L_POSTFIX)
            }
            ("table", "sort") => {
                let t = first(self);
                let f = match args.get(1) {
                    Some(f) => self.value_expr(f),
                    None => "|a, b| a < b".into(),
                };
                R::new(format!("{t}.sort({f})"), L_POSTFIX)
            }
            ("table", "concat") => {
                let t = first(self);
                let sep = args
                    .get(1)
                    .map(|s| self.value_expr(s))
                    .unwrap_or_else(|| "\"\"".into());
                R::new(format!("{t}.join({sep})"), L_POSTFIX)
            }
            ("table", "clear") => {
                let t = first(self);
                R::new(format!("{t}.clear()"), L_POSTFIX)
            }
            ("table", "clone") => {
                let t = first(self);
                R::new(format!("{t}.copy()"), L_POSTFIX)
            }
            ("table", "freeze") => return Some(self.expr(&args[0], L_ANY)),
            ("table", "find") => {
                self.note(
                    e.line,
                    "`table.find`, which Rivet's lists don't have yet (plan step 20)",
                    true,
                );
                R::new("nil", L_POSTFIX)
            }
            ("table", _) | ("coroutine", _) | ("debug", _) | ("getfenv", _) => {
                self.note(
                    e.line,
                    format!("`{lib}.{name}`, which Rivet has no form for"),
                    true,
                );
                R::new("nil", L_POSTFIX)
            }
            ("task", "wait") => {
                let v = args.first().map(|a| self.value_expr(a)).unwrap_or_default();
                if self.in_closure > 0 {
                    self.note(e.line, "a wait inside a function value", true);
                }
                R::new(format!("await task.wait({v})"), L_UNARY)
            }
            ("task", "spawn" | "defer" | "delay") => {
                self.note(e.line, format!("`task.{name}` read as a value"), true);
                R::new("nil", L_POSTFIX)
            }
            ("Instance", "new") => {
                if let Some((class, parent)) = instance_class(e)
                    && roblox::api().class(&class).is_some()
                {
                    return Some(match parent {
                        Some(p) => {
                            let pv = self.value_expr(p);
                            R::new(format!("{class}(Parent: {pv})"), L_POSTFIX)
                        }
                        None => R::new(format!("{class}()"), L_POSTFIX),
                    });
                }
                self.note(e.line, "`Instance.new` of a class not written out", true);
                R::new("nil", L_POSTFIX)
            }
            ("math", "pow") if args.len() == 2 => {
                let a = self.num_operand(&args[0], L_POW + 1);
                let b = self.num_operand(&args[1], L_UNARY);
                R::new(format!("{a} ^ {b}"), L_POW)
            }
            ("string", _)
            | ("math", _)
            | ("os", _)
            | ("utf8", _)
            | ("bit32", _)
            | ("buffer", _)
            | ("vector", _) => {
                let vs: Vec<String> = args
                    .iter()
                    .map(|a| {
                        let t = self.ty(a);
                        if matches!(t, Ty::Dyn) {
                            let r = self.expr(a, L_CAST);
                            format!("({} as? number)!", r.at(L_CAST))
                        } else {
                            self.expr_needed(a, L_ANY)
                        }
                    })
                    .collect();
                R::new(format!("{lib}.{name}({})", vs.join(", ")), L_POSTFIX)
            }
            _ => {
                let api = roblox::api();
                if api.datatype_index.contains_key(lib) {
                    let vs: Vec<String> = args.iter().map(|a| self.expr_needed(a, L_ANY)).collect();
                    // `Vector3.new(x, y, z)` is `Vector3(x, y, z)`.
                    if name == "new" {
                        return Some(R::new(format!("{lib}({})", vs.join(", ")), L_POSTFIX));
                    }
                    return Some(R::new(
                        format!("{lib}.{name}({})", vs.join(", ")),
                        L_POSTFIX,
                    ));
                }
                return None;
            }
        })
    }

    fn method(&mut self, e: &Expr, obj: &Expr, m: &str, args: &[Expr]) -> R {
        let ot = self.ty(obj);
        // `game:GetService("Players")`.
        if m == "GetService"
            && let Some(ExprKind::Str(s)) = args.first().map(|a| &a.kind)
        {
            let n = String::from_utf8_lossy(s).into_owned();
            if n == "Workspace" {
                return R::new("workspace", L_POSTFIX);
            }
            return R::new(n, L_POSTFIX);
        }
        if m == "IsA"
            && args.len() == 1
            && let ExprKind::Str(s) = &args[0].kind
        {
            let o = self.expr_needed(obj, L_CMP + 1);
            return R::new(format!("{o} is {}", String::from_utf8_lossy(s)), L_CMP);
        }
        if m == "Disconnect" && matches!(ot.strip(), Ty::Data(ref d) if d == "RBXScriptConnection")
        {
            let o = self.expr_needed(obj, L_POSTFIX);
            return R::new(format!("{o}.end()"), L_POSTFIX);
        }
        let wait = self.g.call_yields(e);
        if wait && self.in_closure > 0 {
            self.note(e.line, "a call that waits inside a function value", true);
        }
        let aw = if wait && self.in_closure == 0 {
            "await "
        } else {
            ""
        };
        // A client's call of a remote made by hand: a call of the server's
        // `server remote fn`.
        if let Some(&r) = self.g.t.invokes.get(&e.id)
            && self.g.remote_live(r)
        {
            let remote = &self.g.t.remotes[r];
            let (name, unit) = match &remote.name {
                super::remotes::FnName::Field(table, field) => {
                    match self.g.flat_name(*table, field) {
                        Some((n, u)) => (n.clone(), *u),
                        None => (snake(field), remote.unit),
                    }
                }
                super::remotes::FnName::Var(v) => (self.g.var_name(*v), remote.unit),
            };
            if unit != self.unit {
                let file = self.g.files[unit].clone();
                self.uses.insert((file, name.clone()));
            }
            let vs: Vec<String> = args.iter().map(|a| self.value_expr(a)).collect();
            return R::new(
                format!("{aw}{name}({})", vs.join(", ")),
                if wait { L_UNARY } else { L_POSTFIX },
            );
        }
        match ot.strip() {
            Ty::Str => {
                let o = self.expr_needed(obj, L_ANY);
                let mut vs = vec![o];
                vs.extend(args.iter().map(|a| self.value_expr(a)));
                R::new(format!("string.{m}({})", vs.join(", ")), L_POSTFIX)
            }
            Ty::Table(_) => {
                let role = self.g.role_of(&ot).map(|x| x.1);
                let vs: Vec<String> = args.iter().map(|a| self.value_expr(a)).collect();
                match role {
                    Some(Role::Namespace(_)) => {
                        let f = self.field(e, obj, m);
                        R::new(
                            format!("{aw}{}({})", f.text, vs.join(", ")),
                            if wait { L_UNARY } else { L_POSTFIX },
                        )
                    }
                    _ => {
                        let o = self.expr_needed(obj, L_POSTFIX);
                        R::new(
                            format!("{aw}{o}.{}({})", snake(m), vs.join(", ")),
                            if wait { L_UNARY } else { L_POSTFIX },
                        )
                    }
                }
            }
            Ty::Data(d) if d == "Lifetime" => {
                let o = self.expr_needed(obj, L_POSTFIX);
                match m {
                    "Clean" | "Destroy" => R::new(format!("{o}.end()"), L_POSTFIX),
                    _ => {
                        self.note(
                            e.line,
                            format!("a Trove's `{m}`, which a `Lifetime` doesn't have"),
                            true,
                        );
                        R::new(format!("{o}.{m}()"), L_POSTFIX)
                    }
                }
            }
            _ => {
                let o = self.expr_needed(obj, L_POSTFIX);
                let params: Vec<roblox::ApiType> = match ot.strip() {
                    Ty::Class(k) => {
                        let forms = roblox::api().method_forms(k, m);
                        match forms.iter().find(|f| f.params.len() >= args.len()) {
                            Some(sig) => sig.params.iter().map(|p| p.ty.clone()).collect(),
                            None => Vec::new(),
                        }
                    }
                    _ => Vec::new(),
                };
                let mut vs: Vec<String> = Vec::new();
                for (i, a) in args.iter().enumerate() {
                    let kind = match params.get(i) {
                        Some(roblox::ApiType::Named(n)) => Some(n.as_str()),
                        _ => None,
                    };
                    // A user's id where Roblox now takes a `User`.
                    if kind == Some("User") && self.ty(a).is_num() {
                        let v = self.kind_arg(a, "UserId");
                        vs.push(format!("User.fromId({v})"));
                    } else if let Some(kind) = kind {
                        vs.push(self.kind_arg(a, kind));
                    } else {
                        vs.push(self.api_arg(a));
                    }
                }
                R::new(
                    format!("{aw}{o}.{m}({})", vs.join(", ")),
                    if !aw.is_empty() { L_UNARY } else { L_POSTFIX },
                )
            }
        }
    }

    /// `Trove.new()`, Rivet's `Lifetime()`.
    fn is_trove_new(&self, e: &Expr) -> bool {
        let ExprKind::Call(f, args) = &e.kind else {
            return false;
        };
        args.is_empty()
            && matches!(self.ty(f).strip(), Ty::Space(infer::Space::Lib(ref l)) if l == "Trove.new")
    }

    fn api_arg(&mut self, a: &Expr) -> String {
        if let ExprKind::Function(f) = &a.kind {
            return self.closure(f);
        }
        self.value_expr(a)
    }

    /// A number going where Roblox takes an id of its own kind, `PlaceId`:
    /// said to be one with `as`, unless it is written out or already is.
    fn kind_arg(&mut self, a: &Expr, kind: &str) -> String {
        if !self.needs_as(a, kind) {
            return self.api_arg(a);
        }
        let r = self.expr(a, L_CAST);
        format!("{} as {kind}", r.at(L_CAST))
    }

    /// Whether a number needs `as` to go where an id of `kind` is wanted.
    fn needs_as(&self, a: &Expr, kind: &str) -> bool {
        strict_kind(kind)
            && self.ty(a).is_num()
            && !written_number(a)
            && self.api_kind(a).as_deref() != Some(kind)
    }

    /// The id kind a value read from Roblox is, `UserId` for
    /// `player.UserId`, as Roblox's API types it.
    fn api_kind(&self, e: &Expr) -> Option<String> {
        let kind = |t: &roblox::ApiType| match t {
            roblox::ApiType::Named(n) if strict_kind(n) => Some(n.clone()),
            _ => None,
        };
        match &e.kind {
            ExprKind::Paren(x) => self.api_kind(x),
            ExprKind::Field(obj, name) => match self.ty(obj).strip() {
                Ty::Class(k) => match roblox::api().member(k, name) {
                    Some((_, Member::Prop { ty, .. })) => kind(ty),
                    _ => None,
                },
                _ => None,
            },
            ExprKind::Method(obj, m, args) => match self.ty(obj).strip() {
                Ty::Class(k) => {
                    let forms = roblox::api().method_forms(k, m);
                    let sig = forms.iter().find(|f| f.params.len() >= args.len())?;
                    kind(&sig.ret)
                }
                _ => None,
            },
            _ => None,
        }
    }
}

/// Whether a name is a kind built into Rivet that a plain number doesn't
/// fit: an id.
fn strict_kind(name: &str) -> bool {
    crate::types::BUILT_IN_KINDS
        .iter()
        .any(|k| k.0 == name && !k.2)
}

/// A number written out, `5` or `-5`, which fits any kind of number.
fn written_number(e: &Expr) -> bool {
    match &e.kind {
        ExprKind::Number(..) => true,
        ExprKind::Unary(_, x) | ExprKind::Paren(x) => written_number(x),
        _ => false,
    }
}

/// The field `x.f ~= nil` tests, or the test itself.
fn p_field(p: &Expr) -> &Expr {
    match &p.kind {
        ExprKind::Binary(BinOp::Ne, a, b) if matches!(b.kind, ExprKind::Nil) => a,
        _ => p,
    }
}

fn root_var(t: &Types, v: usize) -> usize {
    let mut v = v;
    while let Some((of, _)) = t.vars[v].narrows {
        v = of;
    }
    v
}

fn flatten_and<'e>(e: &'e Expr, out: &mut Vec<&'e Expr>) {
    match &e.kind {
        ExprKind::Binary(BinOp::And, a, b) => {
            flatten_and(a, out);
            flatten_and(b, out);
        }
        ExprKind::Paren(x) => flatten_and(x, out),
        _ => out.push(e),
    }
}

fn flatten_concat<'e>(e: &'e Expr, out: &mut Vec<&'e Expr>) {
    match &e.kind {
        ExprKind::Binary(BinOp::Concat, a, b) => {
            flatten_concat(a, out);
            flatten_concat(b, out);
        }
        _ => out.push(e),
    }
}

/// An Instance built by hand in the Luau, read as one tree: made, its
/// properties set, its children put in it, then it put in its parent.
struct Tree<'s> {
    class: String,
    /// Its local, when it has one.
    var: Option<usize>,
    /// The statement that makes it.
    at: usize,
    /// Each property set as it is made: the statement, the property and
    /// its value.
    props: Vec<(usize, &'s str, &'s Expr)>,
    /// Its block's lines, in order.
    items: Vec<Item<'s>>,
    /// The statement that puts it in its parent, and the parent: the
    /// root's, and a child's made with no parent.
    put: Option<(usize, &'s Expr)>,
    /// The reads of the tree's locals that building it by hand took: a
    /// property set, a child's parent. None of them is written.
    gone: Vec<u32>,
    /// One past its last statement.
    end: usize,
}

enum Item<'s> {
    Child(Tree<'s>),
    /// `x.Prop = v`, set after a child is put in it.
    Own(usize),
}

impl Tree<'_> {
    /// The Luau names of the tree's locals.
    fn names(&self, stmts: &[Stmt], out: &mut Vec<String>) {
        if let StmtKind::Local { names, .. } = &stmts[self.at].kind {
            out.extend(names.iter().map(|b| b.name.clone()));
        }
        for item in &self.items {
            if let Item::Child(c) = item {
                c.names(stmts, out);
            }
        }
    }
}

/// `Instance.new("Part")` or `Instance.new("Part", parent)`.
fn instance_class(e: &Expr) -> Option<(String, Option<&Expr>)> {
    let ExprKind::Call(f, args) = &e.kind else {
        return None;
    };
    let ExprKind::Field(o, n) = &f.kind else {
        return None;
    };
    if n != "new" || !matches!(&o.kind, ExprKind::Name(i) if i == "Instance") {
        return None;
    }
    let ExprKind::Str(s) = &args.first()?.kind else {
        return None;
    };
    Some((String::from_utf8_lossy(s).into_owned(), args.get(1)))
}

fn mentions(e: &Expr, name: &str) -> bool {
    let mut found = false;
    fn go(e: &Expr, name: &str, found: &mut bool) {
        if let ExprKind::Name(n) = &e.kind
            && n == name
        {
            *found = true;
        }
        if let ExprKind::Function(_) = &e.kind {
            *found = true;
            return;
        }
        for_each_sub(e, &mut |x| go(x, name, found));
    }
    go(e, name, &mut found);
    found
}

pub fn same_expr(a: &Expr, b: &Expr) -> bool {
    match (&a.kind, &b.kind) {
        (ExprKind::Name(x), ExprKind::Name(y)) => x == y,
        (ExprKind::Field(o1, n1), ExprKind::Field(o2, n2)) => n1 == n2 && same_expr(o1, o2),
        (ExprKind::Paren(x), _) => same_expr(x, b),
        (_, ExprKind::Paren(y)) => same_expr(a, y),
        _ => false,
    }
}

fn walk_stmts(b: &Block, f: &mut dyn FnMut(&Stmt)) {
    for s in &b.stmts {
        f(s);
        match &s.kind {
            StmtKind::LocalFunction { func, .. } | StmtKind::Function { func, .. } => {
                walk_stmts(&func.body, f)
            }
            _ => {}
        }
        for_each_child_block(s, &mut |b| walk_stmts(b, f));
        for_each_expr(s, &mut |e| walk_expr_funcs(e, f));
    }
}

/// `e` and every expression inside it, but not inside its functions.
fn walk_expr<'e>(e: &'e Expr, f: &mut dyn FnMut(&'e Expr)) {
    f(e);
    if let ExprKind::Function(_) = &e.kind {
        return;
    }
    for_each_sub(e, &mut |x| walk_expr(x, f));
}

fn walk_expr_funcs(e: &Expr, f: &mut dyn FnMut(&Stmt)) {
    if let ExprKind::Function(func) = &e.kind {
        walk_stmts(&func.body, f);
        return;
    }
    for_each_sub(e, &mut |x| walk_expr_funcs(x, f));
}

/// Every expression in a block, functions inside it too.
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
        match &s.kind {
            StmtKind::LocalFunction { func, .. } | StmtKind::Function { func, .. } => {
                walk_all(&func.body, f)
            }
            _ => {}
        }
        for_each_expr(s, &mut |e| ex(e, f));
        for_each_child_block(s, &mut |b| walk_all(b, f));
    }
}

fn find_func(b: &Block, id: u32, out: &mut Option<(Func, bool)>) {
    walk_stmts(b, &mut |s| match &s.kind {
        StmtKind::Function { func, method, .. } if func.id == id => {
            *out = Some((func.clone(), method.is_some()))
        }
        StmtKind::LocalFunction { func, .. } if func.id == id => *out = Some((func.clone(), false)),
        _ => {}
    });
    if out.is_none() {
        walk_all(b, &mut |e| {
            if let ExprKind::Function(f) = &e.kind
                && f.id == id
            {
                *out = Some(((**f).clone(), false));
            }
        });
    }
}

/// The service an expression names, as Rivet names it: `Players` for
/// `game:GetService("Players")` and `game.Players`, `workspace` for the
/// Workspace.
fn service_of(e: &Expr) -> Option<String> {
    let name = match &e.kind {
        ExprKind::Method(o, m, args) if m == "GetService" && args.len() == 1 => {
            if !matches!(&o.kind, ExprKind::Name(n) if n == "game") {
                return None;
            }
            match &args[0].kind {
                ExprKind::Str(b) => String::from_utf8_lossy(b).into_owned(),
                _ => return None,
            }
        }
        ExprKind::Field(o, n) if matches!(&o.kind, ExprKind::Name(g) if g == "game") => n.clone(),
        ExprKind::Name(n) if n == "workspace" => "Workspace".into(),
        _ => return None,
    };
    if name == "Workspace" {
        return Some("workspace".into());
    }
    let api = roblox::api();
    api.class(&name)
        .filter(|&k| api.classes[k].service)
        .map(|_| name)
}

/// A Luau string as a Rivet one.
pub fn quote(s: &[u8]) -> String {
    format!("\"{}\"", quote_inner(s))
}

fn quote_inner(s: &[u8]) -> String {
    let text = String::from_utf8_lossy(s);
    let mut out = String::new();
    for c in text.chars() {
        match c {
            '\\' => out.push_str("\\\\"),
            '"' => out.push_str("\\\""),
            '{' => out.push_str("\\{"),
            '}' => out.push_str("\\}"),
            '\n' => out.push_str("\\n"),
            '\t' => out.push_str("\\t"),
            '\r' => out.push_str("\\r"),
            c => out.push(c),
        }
    }
    out
}

fn number(v: f64, raw: &str) -> String {
    let raw = raw.replace('_', "");
    if raw.starts_with('.') {
        return format!("0{raw}");
    }
    if raw.ends_with('.') {
        return format!("{raw}0");
    }
    if raw.starts_with("0x")
        || raw.starts_with("0X")
        || raw.starts_with("0b")
        || raw.starts_with("0B")
    {
        return raw.to_lowercase();
    }
    let _ = v;
    raw
}

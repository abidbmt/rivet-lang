//! What each Luau value holds, worked out over the whole game at once, so the
//! Rivet written from it can say each type.
//!
//! Each binding, expression, table field and function value is a node; a
//! value that flows from one place to another is an edge between their
//! nodes, and a node's type is the join of every type that reaches it
//! (`join`): an int and a number meet at `number`, a value and `nil` at an
//! optional, two Instances at the nearest class both are. Tables and
//! functions are shared by reference in Luau, so two that meet are merged
//! into one, as one struct or list in Rivet. A Luau value Rivet can't type,
//! such as what `GetAttribute` gives back, is `Dyn`: it takes the type the
//! code reads it as, and the Rivet asks for that type with `as?` where the
//! value comes from (`wants`, which flow back along the edges).

use std::collections::{BTreeSet, HashMap, HashSet};

use super::luau::*;
use crate::roblox::{self, ApiType, Member};

pub type N = usize;

#[derive(Debug, Clone, PartialEq, Default)]
pub enum Ty {
    #[default]
    Never,
    Nil,
    Bool,
    /// A number written as `number` in an annotation: an int, unless a
    /// value that isn't whole reaches it.
    NumHint,
    Int,
    Number,
    Str,
    Class(usize),
    /// A Roblox data type: `Vector3`, `RBXScriptConnection`.
    Data(String),
    /// An item of `Enum.Material`.
    REnum(String),
    /// An event: its values' types.
    Event(Vec<Ty>),
    Table(usize),
    Func(usize),
    /// A library or a namespace used as a value: `math`, `Vector3`,
    /// `Enum`, `Enum.Material`, `Instance`, a converted module.
    Space(Space),
    /// What Luau gives as `any`: typed by how it is read.
    Dyn,
    /// Values of types that can't meet.
    Any,
    Opt(Box<Ty>),
}

#[derive(Debug, Clone, PartialEq)]
pub enum Space {
    Lib(String),
    DataType(String),
    Enums,
    Enum(String),
    Instance,
}

impl Ty {
    pub fn strip(&self) -> Ty {
        match self {
            Ty::Opt(t) => (**t).clone(),
            Ty::Nil => Ty::Never,
            t => t.clone(),
        }
    }

    pub fn is_opt(&self) -> bool {
        matches!(self, Ty::Opt(_) | Ty::Nil)
    }

    pub fn is_num(&self) -> bool {
        matches!(self.strip(), Ty::Int | Ty::Number | Ty::NumHint)
    }
}

fn opt(t: Ty) -> Ty {
    match t {
        Ty::Opt(_) | Ty::Nil => t,
        Ty::Never => Ty::Nil,
        t => Ty::Opt(Box::new(t)),
    }
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Filter {
    Plain,
    /// Narrowed: never `nil` here.
    NotNil,
    /// Narrowed by `IsA`: of this class here.
    IsA(usize),
    /// Narrowed by `type(x) == "..."`.
    Kind(Kind),
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Kind {
    Number,
    String,
    Bool,
    Table,
}

/// What code does with a value that needs a type there: flows back to
/// where an untyped value comes from.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord)]
pub enum Want {
    Member(String),
    Num,
    Str,
    /// Counted with `#`, walked with `ipairs` or read by a number.
    List,
    /// Given where Roblox takes a whole number, as a user's id.
    Int,
}

/// `string.gmatch(text, pattern)` or `text:gmatch(pattern)`, whose matches a
/// `for` walks: the text and the pattern.
pub fn matches_of(e: &Expr) -> Option<(&Expr, &Expr)> {
    match &e.kind {
        ExprKind::Call(f, args) => match (&f.kind, args.as_slice()) {
            (ExprKind::Field(lib, name), [text, pattern])
                if name == "gmatch" && matches!(&lib.kind, ExprKind::Name(n) if n == "string") =>
            {
                Some((text, pattern))
            }
            _ => None,
        },
        ExprKind::Method(text, name, args) if name == "gmatch" => match args.as_slice() {
            [pattern] => Some((text, pattern)),
            _ => None,
        },
        _ => None,
    }
}

/// What each match of a pattern gives, one value for each capture; `None`
/// when the pattern isn't written there.
pub fn match_gives(pattern: &Expr) -> Option<Vec<Ty>> {
    let ExprKind::Str(text) = &pattern.kind else {
        return None;
    };
    let caps = crate::check::captures(&String::from_utf8_lossy(text));
    let ty = |at: bool| if at { Ty::Int } else { Ty::Str };
    Some(match caps.is_empty() {
        true => vec![Ty::Str],
        false => caps.into_iter().map(ty).collect(),
    })
}

#[derive(Debug, Default, Clone)]
pub struct Node {
    pub ty: Ty,
    out: Vec<(N, Filter)>,
    back: Vec<(N, Filter)>,
    deps: Vec<usize>,
    pub wants: BTreeSet<Want>,
}

#[derive(Debug, Default, Clone)]
pub struct TableInfo {
    parent: usize,
    pub fields: Vec<(String, N)>,
    /// The array part: positional items, `table.insert`, `t[#t + 1]`.
    pub items: Option<N>,
    /// Keys and values written or read with `t[k]`.
    pub keys: Option<N>,
    pub vals: Option<N>,
    /// The table whose `__index` this one reads: an object of a class.
    pub meta: Option<usize>,
    /// `T.__index = T`: a class.
    pub is_class: bool,
    /// The name the code gives it, for the struct's name.
    pub names: Vec<String>,
    /// The table constructors and `{}`s that make one.
    pub made_at: Vec<u32>,
    /// Constraints that read it.
    deps: Vec<usize>,
    /// It goes where Luau takes any value, as a save does: its keys must
    /// stay as written.
    pub to_any: bool,
    /// A field was read or written by a key worked out at run time.
    pub dynamic_keys: bool,
    /// The type alias that names it.
    pub alias: Option<String>,
}

#[derive(Debug, Default, Clone)]
pub struct FnInfo {
    parent: usize,
    pub params: Vec<N>,
    pub vararg: Option<N>,
    pub rets: Vec<N>,
    /// A function value that may give back nothing on some path.
    pub some_paths_bare: bool,
    pub id: Option<u32>,
    deps: Vec<usize>,
}

#[derive(Debug, Clone)]
enum Constraint {
    /// `r = a op b`, an arithmetic one.
    Arith(BinOp, N, N, N),
    /// `r = obj.name`.
    Field(N, String, N),
    /// `obj.name = v`.
    SetField(N, String, N),
    /// `r = obj[key]`.
    Index(N, N, N),
    /// `obj[key] = v`.
    SetIndex(N, N, N),
    /// A call: the callee, its values, its results; for `obj:m(...)`, the
    /// object and the method.
    Call {
        callee: N,
        args: Vec<N>,
        rets: Vec<N>,
        method: Option<String>,
        expr: u32,
    },
    /// `for a, b in exprs`.
    Iter(Vec<N>, Vec<N>),
    /// `setmetatable(t, meta)`.
    SetMeta(N, N),
    /// `T.__index = v`.
    Index__(N, N),
    /// `#x`.
    Len(N),
}

#[derive(Debug, Clone)]
pub struct Var {
    pub name: String,
    pub unit: usize,
    pub top: bool,
    pub kind: VarKind,
    /// How often it is set after its declaration.
    pub sets: u32,
    pub node: N,
    pub line: u32,
    /// The variable this one narrows, and how.
    pub narrows: Option<(usize, Filter)>,
    /// Read inside a function other than the one that declares it.
    pub captured: bool,
    pub func_depth: u32,
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum VarKind {
    Local,
    Const,
    Param,
    For,
    Function,
}

/// One Luau file of the game.
#[derive(Debug, Clone)]
pub struct Unit {
    /// Where it is in the place: `ServerScriptService/Modules/CoinManager`.
    pub path: Vec<String>,
    pub kind: UnitKind,
    pub chunk: Chunk,
    pub file: String,
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum UnitKind {
    Module,
    Server,
    Client,
}

/// The last name of a `require`'s path: `Trove` for
/// `require(ReplicatedStorage.Packages.Trove)`.
pub fn require_name(e: &Expr) -> Option<&str> {
    match &e.kind {
        ExprKind::Field(_, n) => Some(n),
        ExprKind::Method(_, m, args) if m == "WaitForChild" || m == "FindFirstChild" => {
            match args.first().map(|a| &a.kind) {
                Some(ExprKind::Str(s)) => std::str::from_utf8(s).ok(),
                _ => None,
            }
        }
        ExprKind::Cast(x, _) | ExprKind::Paren(x) => require_name(x),
        _ => None,
    }
}

/// Everything worked out.
#[derive(Debug, Default)]
pub struct Types {
    pub nodes: Vec<Node>,
    pub tables: Vec<TableInfo>,
    pub funcs: Vec<FnInfo>,
    constraints: Vec<Constraint>,
    pub vars: Vec<Var>,
    /// Each name expression's variable.
    pub expr_var: HashMap<u32, usize>,
    /// Each binding's variable.
    pub binding_var: HashMap<u32, usize>,
    /// Each expression's node; a call's first result.
    pub expr_node: HashMap<u32, N>,
    /// A call's results after the first.
    pub extra: HashMap<u32, Vec<N>>,
    /// Each function value's.
    pub func_of: HashMap<u32, usize>,
    /// Each unit's value: what it gives back.
    pub unit_value: Vec<Option<N>>,
    /// Each `require`'s unit.
    pub requires: HashMap<u32, usize>,
    /// What each expression flows into, where that has a type to meet: a
    /// node, or the type a Roblox call takes there.
    pub target: HashMap<u32, Target>,
    /// Each unit's type aliases' tables.
    aliases: Vec<HashMap<String, (Vec<String>, Type)>>,
    alias_table: HashMap<(usize, String), usize>,
    /// The aliases being worked out that aren't tables: one whose type
    /// reads itself, through a `typeof` of a call that gives it, is `Dyn`.
    alias_open: HashSet<(usize, String)>,
    work: Vec<N>,
    queued: Vec<bool>,
    /// Calls of Roblox's methods and functions, resolved: the member.
    pub api_call: HashMap<u32, ApiCall>,
    /// Problems found on the way, by unit and line.
    pub problems: Vec<(usize, u32, String)>,
    /// The tables Roblox's calls give, by the call and its value.
    api_tables: HashMap<(u32, usize), usize>,
    /// RemoteFunctions the game answers by hand, Rivet's `server remote
    /// fn`s (`remotes.rs`).
    pub remotes: Vec<super::remotes::HandRemote>,
    /// Each client's `InvokeServer` on one of them, by the call's id.
    pub invokes: HashMap<u32, usize>,
    /// The variables that hold one, which go.
    pub remote_vars: HashMap<usize, usize>,
    /// Each `OnServerInvoke` set, by its target's id, which goes.
    pub remote_sets: HashMap<u32, usize>,
    /// Lists of connections, Rivet's `Lifetime`s (`connections.rs`): their
    /// bindings' ids, then their variables.
    lifetime_bindings: HashSet<u32>,
    pub lifetime_vars: HashSet<usize>,
    /// Each `{}` given back as an empty one, by its id.
    pub empty_lifetimes: HashSet<u32>,
}

#[derive(Debug, Clone)]
pub enum Target {
    Node(N),
    Api(Ty),
}

#[derive(Debug, Clone, PartialEq)]
pub enum ApiCall {
    /// A Roblox method that may yield.
    Yields,
    Plain,
}

impl Types {
    pub fn node(&mut self) -> N {
        self.nodes.push(Node::default());
        self.queued.push(false);
        self.nodes.len() - 1
    }

    fn node_of(&mut self, t: Ty) -> N {
        let n = self.node();
        self.add(n, t);
        n
    }

    pub fn table_root(&self, mut t: usize) -> usize {
        while self.tables[t].parent != t {
            t = self.tables[t].parent;
        }
        t
    }

    pub fn func_root(&self, mut f: usize) -> usize {
        while self.funcs[f].parent != f {
            f = self.funcs[f].parent;
        }
        f
    }

    pub fn new_table(&mut self) -> usize {
        let t = self.tables.len();
        self.tables.push(TableInfo {
            parent: t,
            ..TableInfo::default()
        });
        t
    }

    fn new_func(&mut self, params: usize, rets: usize) -> usize {
        let f = self.funcs.len();
        let params = (0..params).map(|_| self.node()).collect();
        let rets = (0..rets).map(|_| self.node()).collect();
        self.funcs.push(FnInfo {
            parent: f,
            params,
            rets,
            ..FnInfo::default()
        });
        f
    }

    /// The node of a table's field, made when first asked for.
    pub fn field(&mut self, t: usize, name: &str) -> N {
        let t = self.table_root(t);
        if let Some((_, n)) = self.tables[t].fields.iter().find(|(f, _)| f == name) {
            return *n;
        }
        let n = self.node();
        self.tables[t].fields.push((name.to_string(), n));
        let deps = self.tables[t].deps.clone();
        for c in deps {
            self.run(c);
        }
        n
    }

    pub fn field_of(&self, t: usize, name: &str) -> Option<N> {
        let t = self.table_root(t);
        self.tables[t]
            .fields
            .iter()
            .find(|(f, _)| f == name)
            .map(|(_, n)| *n)
    }

    fn part(&mut self, t: usize, which: u8) -> N {
        let t = self.table_root(t);
        let slot = match which {
            0 => self.tables[t].items,
            1 => self.tables[t].keys,
            _ => self.tables[t].vals,
        };
        if let Some(n) = slot {
            return n;
        }
        let n = self.node();
        match which {
            0 => self.tables[t].items = Some(n),
            1 => self.tables[t].keys = Some(n),
            _ => self.tables[t].vals = Some(n),
        }
        n
    }

    pub fn edge(&mut self, from: N, to: N, f: Filter) {
        if from == to {
            return;
        }
        if self.nodes[from].out.contains(&(to, f)) {
            return;
        }
        self.nodes[from].out.push((to, f));
        self.nodes[to].back.push((from, f));
        let t = self.nodes[from].ty.clone();
        if t != Ty::Never {
            let t = filter(&t, f);
            self.add(to, t);
        }
        let wants = self.nodes[to].wants.clone();
        for w in wants {
            self.want(from, w);
        }
    }

    /// Both ways: the two hold the same values.
    pub fn same(&mut self, a: N, b: N) {
        self.edge(a, b, Filter::Plain);
        self.edge(b, a, Filter::Plain);
    }

    pub fn add(&mut self, n: N, t: Ty) {
        let old = self.nodes[n].ty.clone();
        let new = self.join(&old, &t);
        if new != old {
            self.nodes[n].ty = new;
            if !self.queued[n] {
                self.queued[n] = true;
                self.work.push(n);
            }
        }
    }

    pub fn want(&mut self, n: N, w: Want) {
        if !self.nodes[n].wants.insert(w.clone()) {
            return;
        }
        let back = self.nodes[n].back.clone();
        for (m, f) in back {
            // A narrowing to a class already has what the class has.
            if let (Filter::IsA(c), Want::Member(name)) = (f, &w)
                && roblox::api().member(c, name).is_some()
            {
                continue;
            }
            self.want(m, w.clone());
        }
    }

    fn join(&mut self, a: &Ty, b: &Ty) -> Ty {
        use Ty::*;
        match (a, b) {
            (Never, x) | (x, Never) => x.clone(),
            (Opt(x), y) => opt(self.join(x, &y.strip())),
            (x, Opt(y)) => opt(self.join(&x.strip(), y)),
            (Nil, Nil) => Nil,
            (Nil, x) | (x, Nil) => opt(x.clone()),
            (x, y) if x == y => x.clone(),
            (NumHint, Int) | (Int, NumHint) => Int,
            (NumHint | Int, Number) | (Number, NumHint | Int) => Number,
            (Class(x), Class(y)) => Class(lca(*x, *y)),
            (Table(x), Table(y)) => Table(self.merge_tables(*x, *y)),
            (Func(x), Func(y)) => Func(self.merge_funcs(*x, *y)),
            (Dyn, x) | (x, Dyn) => x.clone(),
            (Event(x), Event(y)) if x.len() == y.len() => Event(x.clone()),
            _ => Any,
        }
    }

    pub fn merge_tables(&mut self, a: usize, b: usize) -> usize {
        let (a, b) = (self.table_root(a), self.table_root(b));
        if a == b {
            return a;
        }
        let (keep, gone) = if a < b { (a, b) } else { (b, a) };
        // Two tables made by literals: a field one of them lacks may be
        // `nil`.
        if !self.tables[keep].made_at.is_empty() && !self.tables[gone].made_at.is_empty() {
            let names = |t: &TableInfo| t.fields.iter().map(|(n, _)| n.clone()).collect::<Vec<_>>();
            let (kn, gn) = (names(&self.tables[keep]), names(&self.tables[gone]));
            let only: Vec<N> = self.tables[keep]
                .fields
                .iter()
                .filter(|(n, _)| !gn.contains(n))
                .chain(
                    self.tables[gone]
                        .fields
                        .iter()
                        .filter(|(n, _)| !kn.contains(n)),
                )
                .map(|(_, f)| *f)
                .collect();
            for f in only {
                self.add(f, Ty::Nil);
            }
        }
        self.tables[gone].parent = keep;
        let g = std::mem::take(&mut self.tables[gone]);
        self.tables[gone].parent = keep;
        for (name, n) in g.fields {
            let m = self.field(keep, &name);
            self.same(m, n);
        }
        for (which, slot) in [(0u8, g.items), (1, g.keys), (2, g.vals)] {
            if let Some(n) = slot {
                let m = self.part(keep, which);
                self.same(m, n);
            }
        }
        let k = &mut self.tables[keep];
        k.is_class |= g.is_class;
        k.to_any |= g.to_any;
        k.dynamic_keys |= g.dynamic_keys;
        k.names.extend(g.names);
        k.made_at.extend(g.made_at);
        if k.alias.is_none() {
            k.alias = g.alias;
        }
        let meta = match (k.meta, g.meta) {
            (Some(x), Some(y)) => Some((x, y)),
            (None, m) => {
                k.meta = m;
                None
            }
            _ => None,
        };
        k.deps.extend(g.deps.iter().copied());
        if let Some((x, y)) = meta {
            self.merge_tables(x, y);
        }
        let deps = self.tables[keep].deps.clone();
        for c in deps {
            self.run(c);
        }
        keep
    }

    fn merge_funcs(&mut self, a: usize, b: usize) -> usize {
        let (a, b) = (self.func_root(a), self.func_root(b));
        if a == b {
            return a;
        }
        let (keep, gone) = if a < b { (a, b) } else { (b, a) };
        self.funcs[gone].parent = keep;
        let g = self.funcs[gone].clone();
        let n = g.params.len().max(self.funcs[keep].params.len());
        while self.funcs[keep].params.len() < n {
            let p = self.node_of(Ty::Nil);
            self.funcs[keep].params.push(p);
        }
        for (i, p) in g.params.iter().enumerate() {
            let k = self.funcs[keep].params[i];
            self.same(k, *p);
        }
        let n = g.rets.len().max(self.funcs[keep].rets.len());
        while self.funcs[keep].rets.len() < n {
            let r = self.node_of(Ty::Nil);
            self.funcs[keep].rets.push(r);
        }
        for (i, r) in g.rets.iter().enumerate() {
            let k = self.funcs[keep].rets[i];
            self.same(k, *r);
        }
        self.funcs[keep].deps.extend(g.deps.iter().copied());
        let deps = self.funcs[keep].deps.clone();
        for c in deps {
            self.run(c);
        }
        keep
    }

    fn constrain(&mut self, c: Constraint, watch: &[N]) -> usize {
        let id = self.constraints.len();
        self.constraints.push(c);
        for &n in watch {
            self.nodes[n].deps.push(id);
        }
        self.run(id);
        id
    }

    fn solve(&mut self) {
        while let Some(n) = self.work.pop() {
            self.queued[n] = false;
            let t = self.nodes[n].ty.clone();
            let out = self.nodes[n].out.clone();
            for (m, f) in out {
                let t = filter(&t, f);
                self.add(m, t);
            }
            let deps = self.nodes[n].deps.clone();
            for c in deps {
                self.run(c);
            }
        }
    }

    fn ty(&self, n: N) -> Ty {
        self.nodes[n].ty.clone()
    }

    /// The type of a node, with its table and function merged.
    pub fn final_ty(&self, n: N) -> Ty {
        self.root_ty(&self.nodes[n].ty)
    }

    pub fn root_ty(&self, t: &Ty) -> Ty {
        match t {
            Ty::Table(x) => Ty::Table(self.table_root(*x)),
            Ty::Func(x) => Ty::Func(self.func_root(*x)),
            Ty::Opt(x) => opt(self.root_ty(x)),
            t => t.clone(),
        }
    }

    fn watch_table(&mut self, t: usize, c: usize) {
        let t = self.table_root(t);
        if !self.tables[t].deps.contains(&c) {
            self.tables[t].deps.push(c);
        }
    }

    fn watch_func(&mut self, f: usize, c: usize) {
        let f = self.func_root(f);
        if !self.funcs[f].deps.contains(&c) {
            self.funcs[f].deps.push(c);
        }
    }

    fn run(&mut self, c: usize) {
        let con = self.constraints[c].clone();
        match con {
            Constraint::Arith(op, a, b, r) => {
                let (ta, tb) = (self.ty(a).strip(), self.ty(b).strip());
                let whole = |t: &Ty| matches!(t, Ty::Int | Ty::NumHint | Ty::Never);
                let t = match op {
                    BinOp::Div | BinOp::Pow => Ty::Number,
                    _ if ta == Ty::Never && tb == Ty::Never => return,
                    _ if whole(&ta) && whole(&tb) => Ty::Int,
                    _ if matches!(ta, Ty::Data(_)) => ta.clone(),
                    _ if matches!(tb, Ty::Data(_)) => tb.clone(),
                    _ => Ty::Number,
                };
                if matches!(ta, Ty::Dyn) {
                    self.want(a, Want::Num);
                }
                if matches!(tb, Ty::Dyn) {
                    self.want(b, Want::Num);
                }
                self.add(r, t);
            }
            Constraint::Len(a) => match self.ty(a).strip() {
                Ty::Table(t) => {
                    let items = self.part(t, 0);
                    let _ = items;
                }
                Ty::Dyn => self.want(a, Want::List),
                _ => {}
            },
            Constraint::Field(obj, name, r) => self.read_field(obj, &name, r, c),
            Constraint::SetField(obj, name, v) => match self.ty(obj).strip() {
                Ty::Table(t) => {
                    self.watch_table(t, c);
                    let f = self.field(t, &name);
                    self.edge(v, f, Filter::Plain);
                }
                Ty::Class(k) => {
                    // A whole number goes into an `int` property.
                    if let Some((
                        _,
                        roblox::Member::Prop {
                            ty: ApiType::Int, ..
                        },
                    )) = roblox::api().member(k, &name)
                    {
                        self.want(v, Want::Int);
                    }
                    self.want(obj, Want::Member(name));
                }
                Ty::Dyn => self.want(obj, Want::Member(name)),
                _ => {}
            },
            Constraint::Index(obj, key, r) => match self.ty(obj).strip() {
                Ty::Table(t) => {
                    self.watch_table(t, c);
                    match self.ty(key).strip() {
                        Ty::Int | Ty::NumHint => {
                            let items = self.part(t, 0);
                            self.edge(items, r, Filter::Plain);
                        }
                        Ty::Never => {}
                        _ => {
                            let root = self.table_root(t);
                            self.tables[root].dynamic_keys = true;
                            let (k, v) = (self.part(t, 1), self.part(t, 2));
                            self.edge(key, k, Filter::Plain);
                            self.edge(v, r, Filter::Plain);
                            self.add(r, Ty::Nil);
                            // Read by any key, its fields are its values,
                            // all of one type.
                            let fields: Vec<N> =
                                self.tables[root].fields.iter().map(|(_, f)| *f).collect();
                            for f in fields {
                                self.edge(f, v, Filter::NotNil);
                            }
                        }
                    }
                }
                Ty::Dyn => {
                    self.add(r, Ty::Dyn);
                    if matches!(self.ty(key).strip(), Ty::Int | Ty::NumHint) {
                        self.want(obj, Want::List);
                    }
                }
                _ => {}
            },
            Constraint::SetIndex(obj, key, v) => {
                if let Ty::Table(t) = self.ty(obj).strip() {
                    self.watch_table(t, c);
                    match self.ty(key).strip() {
                        Ty::Int | Ty::NumHint => {
                            let items = self.part(t, 0);
                            self.edge(v, items, Filter::NotNil);
                        }
                        Ty::Never => {}
                        _ => {
                            let root = self.table_root(t);
                            self.tables[root].dynamic_keys = true;
                            let (k, vals) = (self.part(t, 1), self.part(t, 2));
                            self.edge(key, k, Filter::Plain);
                            self.edge(v, vals, Filter::NotNil);
                        }
                    }
                }
            }
            Constraint::SetMeta(t, meta) => {
                if let (Ty::Table(t), Ty::Table(m)) = (self.ty(t).strip(), self.ty(meta).strip()) {
                    let (t, m) = (self.table_root(t), self.table_root(m));
                    if t == m {
                        return;
                    }
                    match self.tables[t].meta {
                        Some(old) if self.table_root(old) != m => {
                            self.merge_tables(old, m);
                        }
                        Some(_) => {}
                        None => {
                            self.tables[t].meta = Some(m);
                            let deps = self.tables[t].deps.clone();
                            for c in deps {
                                self.run(c);
                            }
                        }
                    }
                }
            }
            Constraint::Index__(t, v) => {
                if let (Ty::Table(t), Ty::Table(v)) = (self.ty(t).strip(), self.ty(v).strip())
                    && self.table_root(t) == self.table_root(v)
                {
                    let r = self.table_root(t);
                    self.tables[r].is_class = true;
                }
            }
            Constraint::Iter(exprs, vars) => self.iter(&exprs, &vars, c),
            Constraint::Call {
                callee,
                args,
                rets,
                method,
                expr,
            } => self.call(callee, &args, &rets, method.as_deref(), expr, c),
        }
    }

    fn read_field(&mut self, obj: N, name: &str, r: N, c: usize) {
        let api = roblox::api();
        match self.ty(obj).strip() {
            Ty::Table(t) => {
                self.watch_table(t, c);
                let t = self.table_root(t);
                if self.field_of(t, name).is_none() {
                    // A method of the class an object reads.
                    if let Some(m) = self.tables[t].meta {
                        self.watch_table(m, c);
                        if let Some(f) = self.field_of(m, name) {
                            self.edge(f, r, Filter::Plain);
                            return;
                        }
                    }
                }
                let f = self.field(t, name);
                self.edge(f, r, Filter::Plain);
            }
            Ty::Class(k) => match api.member(k, name) {
                Some((_, Member::Prop { ty, .. })) => {
                    let t = api_ty(ty);
                    self.add(r, t);
                }
                Some((_, Member::Event(params))) => {
                    let ts = params.iter().map(|p| api_ty(&p.ty)).collect();
                    self.add(r, Ty::Event(ts));
                }
                Some(_) => {}
                None => {
                    // A child by its name.
                    if name.chars().next().is_some_and(|c| c.is_uppercase())
                        || !matches!(api.classes[k].name.as_str(), "Model" | "Folder")
                    {
                        self.want(obj, Want::Member(name.to_string()));
                    }
                }
            },
            Ty::Data(d) => {
                if let Some(&i) = api.datatype_index.get(&d)
                    && let Some(t) = api.datatypes[i].fields.get(name)
                {
                    self.add(r, api_ty(t));
                }
            }
            Ty::Space(Space::Enums) => self.add(r, Ty::Space(Space::Enum(name.to_string()))),
            Ty::Space(Space::Enum(e)) => self.add(r, Ty::REnum(e)),
            Ty::Space(Space::Lib(l)) if l == "Trove" => {
                if name == "new" {
                    self.add(r, Ty::Space(Space::Lib("Trove.new".into())));
                }
            }
            Ty::Space(Space::Lib(l)) => {
                if let Some(&i) = api.library_index.get(&l)
                    && let Some(t) = api.libraries[i].consts.get(name)
                {
                    self.add(r, api_ty(t));
                }
            }
            Ty::Space(Space::DataType(d)) => {
                if let Some(&i) = api.datatype_index.get(&d)
                    && let Some(t) = api.datatypes[i].consts.get(name)
                {
                    self.add(r, api_ty(t));
                }
            }
            Ty::Dyn => {
                self.want(obj, Want::Member(name.to_string()));
                self.add(r, Ty::Dyn);
            }
            _ => {}
        }
    }

    fn iter(&mut self, exprs: &[N], vars: &[N], c: usize) {
        let Some(&first) = exprs.first() else { return };
        let t = self.ty(first).strip();
        match t {
            // `for k, v in t` and `pairs(t)`/`ipairs(t)`, which the call
            // gives as the table itself.
            Ty::Table(tb) => {
                self.watch_table(tb, c);
                let root = self.table_root(tb);
                let tab = self.tables[root].clone();
                let only_fields =
                    tab.items.is_none() && tab.keys.is_none() && !tab.fields.is_empty();
                if only_fields {
                    // Every field, as a map's values.
                    let (k, v) = (self.part(tb, 1), self.part(tb, 2));
                    self.add(k, Ty::Str);
                    for (_, f) in tab.fields {
                        self.edge(f, v, Filter::Plain);
                    }
                    if let Some(&kv) = vars.first() {
                        self.edge(k, kv, Filter::NotNil);
                    }
                    if let Some(&vv) = vars.get(1) {
                        self.edge(v, vv, Filter::NotNil);
                    }
                } else if tab.keys.is_some() {
                    let (k, v) = (self.part(tb, 1), self.part(tb, 2));
                    if let Some(&kv) = vars.first() {
                        self.edge(k, kv, Filter::NotNil);
                    }
                    if let Some(&vv) = vars.get(1) {
                        self.edge(v, vv, Filter::NotNil);
                    }
                } else {
                    let items = self.part(tb, 0);
                    if let Some(&kv) = vars.first() {
                        self.add(kv, Ty::Int);
                    }
                    if let Some(&vv) = vars.get(1) {
                        self.edge(items, vv, Filter::NotNil);
                    }
                }
            }
            Ty::Func(f) => {
                self.watch_func(f, c);
                let rets = self.funcs[self.func_root(f)].rets.clone();
                for (i, &v) in vars.iter().enumerate() {
                    if let Some(&r) = rets.get(i) {
                        self.edge(r, v, Filter::NotNil);
                    }
                }
            }
            Ty::Dyn => {
                // `ipairs`, which gave the key its `int`.
                if vars.first().is_some_and(|&k| self.ty(k).strip() == Ty::Int) {
                    self.want(first, Want::List);
                }
                for &v in vars {
                    self.add(v, Ty::Dyn);
                }
            }
            _ => {}
        }
    }

    fn call(
        &mut self,
        callee: N,
        args: &[N],
        rets: &[N],
        method: Option<&str>,
        expr: u32,
        c: usize,
    ) {
        let api = roblox::api();
        let ct = self.ty(callee).strip();
        if method.is_none() && ct == Ty::Space(Space::Lib("Trove.new".into())) {
            if let Some(&r) = rets.first() {
                self.add(r, Ty::Data("Lifetime".into()));
            }
            return;
        }
        if let Some(m) = method {
            // `obj:m(...)`: the callee node is the object.
            match ct {
                Ty::Class(k) => {
                    let Some((_, member)) = api.member(k, m) else {
                        self.want(callee, Want::Member(m.to_string()));
                        return;
                    };
                    if let Member::Method(_) = member {
                        let forms: Vec<roblox::Sig> =
                            api.method_forms(k, m).into_iter().cloned().collect();
                        let sig = pick(&forms, args.len());
                        self.api_sig(sig, args, rets, expr, Some(k));
                    }
                }
                Ty::Data(d) => {
                    if let Some(&i) = api.datatype_index.get(&d)
                        && let Some(sigs) = api.datatypes[i].methods.get(m)
                    {
                        let sig = pick(sigs, args.len());
                        self.api_sig(sig, args, rets, expr, None);
                    }
                    if d == "RBXScriptSignal" && m == "Connect" {
                        // A signal with no types known.
                    }
                }
                Ty::Event(ps) => {
                    if matches!(m, "Connect" | "Once" | "ConnectParallel") {
                        if let Some(&f) = args.first()
                            && let Ty::Func(fid) = self.ty(f).strip()
                        {
                            self.watch_func(fid, c);
                            let params = self.funcs[self.func_root(fid)].params.clone();
                            for (p, t) in params.iter().zip(ps.iter()) {
                                self.add(*p, t.clone());
                            }
                        }
                        if let Some(&r) = rets.first() {
                            self.add(r, Ty::Data("RBXScriptConnection".into()));
                        }
                    } else if m == "Wait" {
                        for (r, t) in rets.iter().zip(ps.iter()) {
                            self.add(*r, t.clone());
                        }
                        self.api_call.insert(expr, ApiCall::Yields);
                    }
                }
                Ty::Table(t) => {
                    self.watch_table(t, c);
                    let root = self.table_root(t);
                    let f = match self.field_of(root, m) {
                        Some(f) => Some(f),
                        None => match self.tables[root].meta {
                            Some(meta) => {
                                self.watch_table(meta, c);
                                Some(self.field(meta, m))
                            }
                            None => Some(self.field(root, m)),
                        },
                    };
                    if let Some(f) = f {
                        if !self.nodes[f].deps.contains(&c) {
                            self.nodes[f].deps.push(c);
                        }
                        if let Ty::Func(fid) = self.ty(f).strip() {
                            self.watch_func(fid, c);
                            let mut all = vec![callee];
                            all.extend_from_slice(args);
                            self.flow_call(fid, &all, rets);
                        }
                    }
                }
                Ty::Str => {
                    // `s:upper()`: the string library.
                    if let Some(&i) = api.library_index.get("string")
                        && let Some((_, sig)) =
                            api.libraries[i].functions.iter().find(|(n, _)| n == m)
                    {
                        let mut all = vec![callee];
                        all.extend_from_slice(args);
                        let sig = sig.clone();
                        self.api_sig(&sig, &all, rets, expr, None);
                    }
                }
                Ty::Dyn => self.want(callee, Want::Member(m.to_string())),
                _ => {}
            }
            return;
        }
        match ct {
            Ty::Func(f) => {
                self.watch_func(f, c);
                self.flow_call(f, args, rets);
            }
            Ty::Event(_) => {}
            _ => {}
        }
    }

    pub fn flow_call(&mut self, f: usize, args: &[N], rets: &[N]) {
        let f = self.func_root(f);
        let func = self.funcs[f].clone();
        for (i, &a) in args.iter().enumerate() {
            match func.params.get(i) {
                Some(&p) => self.edge(a, p, Filter::Plain),
                None => {
                    if let Some(v) = func.vararg {
                        self.edge(a, v, Filter::Plain);
                    }
                }
            }
        }
        for &p in func.params.iter().skip(args.len()) {
            self.add(p, Ty::Nil);
        }
        for (i, &r) in rets.iter().enumerate() {
            match func.rets.get(i) {
                Some(&fr) => self.edge(fr, r, Filter::Plain),
                None => self.add(r, Ty::Nil),
            }
        }
    }

    /// What a Roblox call gives: `api_ty`, with its lists as tables of
    /// their own, one for each call and value.
    fn api_value(&mut self, t: &ApiType, at: (u32, usize)) -> Ty {
        match t {
            ApiType::List(item) => {
                let tb = match self.api_tables.get(&at) {
                    Some(&tb) => tb,
                    None => {
                        let tb = self.new_table();
                        self.api_tables.insert(at, tb);
                        let items = self.part(tb, 0);
                        let it = api_ty(item);
                        self.add(items, it);
                        tb
                    }
                };
                Ty::Table(tb)
            }
            ApiType::Optional(inner) if matches!(**inner, ApiType::List(_)) => {
                let t = self.api_value(inner, at);
                opt(t)
            }
            _ => api_ty(t),
        }
    }

    pub fn api_sig(
        &mut self,
        sig: &roblox::Sig,
        args: &[N],
        rets: &[N],
        expr: u32,
        class: Option<usize>,
    ) {
        if sig.yields {
            self.api_call.insert(expr, ApiCall::Yields);
        } else {
            self.api_call.entry(expr).or_insert(ApiCall::Plain);
        }
        for (i, &a) in args.iter().enumerate() {
            let pt = match sig.params.get(i) {
                Some(p) => &p.ty,
                None => match &sig.rest {
                    Some(t) => t,
                    None => continue,
                },
            };
            // A function value given to Roblox: its values' types.
            if let ApiType::Fn(ps, r) = pt
                && let Ty::Func(f) = self.ty(a).strip()
            {
                let fr = self.func_root(f);
                let params = self.funcs[fr].params.clone();
                for (p, t) in params.iter().zip(ps.iter()) {
                    self.add(*p, api_ty(t));
                }
                let _ = r;
            }
            // A user's id where Roblox now takes a `User`: an `int`.
            if matches!(pt, ApiType::Named(n) if n == "User") {
                self.want(a, Want::Int);
            }
            if matches!(pt, ApiType::Any)
                && let Ty::Table(t) = self.ty(a).strip()
            {
                let t = self.table_root(t);
                self.tables[t].to_any = true;
            }
        }
        let ret = match &sig.ret {
            ApiType::Same => class.map(Ty::Class).map(opt).unwrap_or(Ty::Dyn),
            t => self.api_value(t, (expr, 0)),
        };
        match &sig.ret {
            t if sig.each => {
                for (i, r) in rets.iter().enumerate() {
                    let ty = self.api_value(t, (expr, i));
                    self.add(*r, ty);
                }
            }
            ApiType::Tuple(ts) => {
                for (i, (r, t)) in rets.iter().zip(ts.iter()).enumerate() {
                    let ty = self.api_value(t, (expr, i));
                    self.add(*r, ty);
                }
            }
            ApiType::Optional(inner) if matches!(**inner, ApiType::Tuple(_)) => {
                if let ApiType::Tuple(ts) = &**inner {
                    for (r, t) in rets.iter().zip(ts.iter()) {
                        self.add(*r, opt(api_ty(t)));
                    }
                }
            }
            _ => {
                if let Some(&r) = rets.first() {
                    self.add(r, ret);
                }
            }
        }
    }
}

/// Of a method's forms, the one that takes this many values.
fn pick(sigs: &[roblox::Sig], n: usize) -> &roblox::Sig {
    sigs.iter()
        .find(|s| {
            s.params.len() == n || (s.params.len() > n && s.params[n..].iter().all(|p| p.optional))
        })
        .unwrap_or(&sigs[0])
}

fn filter(t: &Ty, f: Filter) -> Ty {
    match f {
        Filter::Plain => t.clone(),
        Filter::NotNil => t.strip(),
        Filter::IsA(c) => match t.strip() {
            Ty::Class(k) if roblox::api().is_a(k, c) => Ty::Class(k),
            Ty::Class(_) | Ty::Dyn | Ty::Never => Ty::Class(c),
            other => other,
        },
        Filter::Kind(k) => match (k, t.strip()) {
            (Kind::Number, Ty::Dyn) => Ty::Number,
            (Kind::String, Ty::Dyn) => Ty::Str,
            (Kind::Bool, Ty::Dyn) => Ty::Bool,
            (_, other) => other,
        },
    }
}

/// The nearest class both are.
pub fn lca(a: usize, b: usize) -> usize {
    let api = roblox::api();
    let mut x = Some(a);
    while let Some(i) = x {
        if api.is_a(b, i) {
            return i;
        }
        x = api.classes[i].superclass;
    }
    api.class("Instance").unwrap_or(a)
}

/// A type from Roblox's API.
pub fn api_ty(t: &ApiType) -> Ty {
    let api = roblox::api();
    match t {
        ApiType::Int => Ty::Int,
        ApiType::Number => Ty::Number,
        ApiType::String => Ty::Str,
        ApiType::Bool => Ty::Bool,
        ApiType::Unit => Ty::Nil,
        ApiType::Any => Ty::Dyn,
        ApiType::Buffer => Ty::Data("buffer".into()),
        // Rich text is a string in Luau.
        ApiType::Named(n) if n == "Rich" => Ty::Str,
        ApiType::Named(n) => match api.class(n) {
            Some(k) => Ty::Class(k),
            None => Ty::Data(n.clone()),
        },
        ApiType::Enum(e) => Ty::REnum(e.clone()),
        ApiType::Optional(t) => opt(api_ty(t)),
        ApiType::List(_) | ApiType::Map(..) => Ty::Dyn,
        ApiType::Event(ts) => Ty::Event(ts.iter().map(api_ty).collect()),
        _ => Ty::Dyn,
    }
}

// ---- Walking the game: names, and the flows between them.

struct Scope {
    names: HashMap<String, usize>,
}

struct Walker<'a> {
    t: &'a mut Types,
    unit: usize,
    scopes: Vec<Scope>,
    /// The function being walked: its node of results, and depth.
    funcs: Vec<usize>,
    units: &'a [Unit],
}

/// Works out the types of a whole game.
pub fn infer(units: &[Unit]) -> Types {
    let mut t = Types {
        unit_value: vec![None; units.len()],
        aliases: units
            .iter()
            .map(|u| collect_aliases(&u.chunk.body))
            .collect(),
        ..Default::default()
    };
    // Modules first, so each `require` finds its module's value.
    for (i, u) in units.iter().enumerate() {
        let n = t.node();
        t.unit_value[i] = Some(n);
        let lists = super::connections::find(&u.chunk.body);
        t.lifetime_bindings.extend(lists.bindings);
        t.empty_lifetimes.extend(lists.empty);
    }
    for (i, u) in units.iter().enumerate() {
        let mut w = Walker {
            t: &mut t,
            unit: i,
            scopes: vec![Scope {
                names: HashMap::new(),
            }],
            funcs: Vec::new(),
            units,
        };
        w.stmts(&u.chunk.body.stmts);
        w.t.solve();
    }
    t.solve();
    super::remotes::link(&mut t, units);
    t.solve();
    t
}

fn collect_aliases(b: &Block) -> HashMap<String, (Vec<String>, Type)> {
    let mut out = HashMap::new();
    for s in &b.stmts {
        if let StmtKind::TypeAlias {
            name, generics, ty, ..
        } = &s.kind
        {
            out.insert(name.clone(), (generics.clone(), ty.clone()));
        }
    }
    out
}

impl Walker<'_> {
    fn lookup(&self, name: &str) -> Option<usize> {
        self.scopes
            .iter()
            .rev()
            .find_map(|s| s.names.get(name).copied())
    }

    fn declare(&mut self, b: &Binding, kind: VarKind) -> usize {
        let at = self.scopes.len() - 1;
        self.declare_in(at, b, kind)
    }

    fn declare_in(&mut self, scope: usize, b: &Binding, kind: VarKind) -> usize {
        let node = self.t.node();
        let v = self.t.vars.len();
        self.t.vars.push(Var {
            name: b.name.clone(),
            unit: self.unit,
            top: self.funcs.is_empty() && scope == 0,
            kind,
            sets: 0,
            node,
            line: b.line,
            narrows: None,
            captured: false,
            func_depth: self.funcs.len() as u32,
        });
        self.t.binding_var.insert(b.id, v);
        self.scopes[scope].names.insert(b.name.clone(), v);
        if let Some(ty) = &b.ty {
            let t = self.annotation(ty, &b.name);
            if t != Ty::Never {
                self.t.add(node, t);
            }
        }
        v
    }

    fn narrow(&mut self, of: usize, f: Filter) -> usize {
        let var = self.t.vars[of].clone();
        let node = self.t.node();
        self.t.edge(var.node, node, f);
        let v = self.t.vars.len();
        self.t.vars.push(Var {
            narrows: Some((of, f)),
            node,
            sets: 0,
            ..var.clone()
        });
        self.scopes.last_mut().unwrap().names.insert(var.name, v);
        v
    }

    /// A type annotation as a type; a table type makes a table.
    fn annotation(&mut self, ty: &Type, hint: &str) -> Ty {
        let api = roblox::api();
        match ty {
            Type::Name(None, n, args) => match n.as_str() {
                "number" => Ty::NumHint,
                "string" => Ty::Str,
                "boolean" => Ty::Bool,
                "nil" => Ty::Nil,
                "any" | "unknown" => Ty::Dyn,
                "buffer" => Ty::Data("buffer".into()),
                "thread" => Ty::Any,
                _ => {
                    if let Some(k) = api.class(n) {
                        return Ty::Class(k);
                    }
                    if api.datatype_index.contains_key(n) {
                        return Ty::Data(n.clone());
                    }
                    if let Some(t) = self.alias(self.unit, n) {
                        return t;
                    }
                    let _ = args;
                    Ty::Dyn
                }
            },
            Type::Name(Some(p), n, _) if p == "Enum" => Ty::REnum(n.clone()),
            Type::Name(Some(p), n, _) => {
                // A type of a required module: `Module.Type`.
                let found = self.lookup(p).and_then(|v| {
                    let node = self.t.vars[v].node;
                    self.t.requires_of_node(node)
                });
                match found.and_then(|u| self.alias(u, n)) {
                    Some(t) => t,
                    None => Ty::Dyn,
                }
            }
            Type::Optional(t) => opt(self.annotation(t, hint)),
            Type::Nil => Ty::Nil,
            Type::Union(ts) => {
                let mut out = Ty::Never;
                for t in ts {
                    let a = self.annotation(t, hint);
                    out = self.t.join(&out, &a);
                }
                out
            }
            Type::StrLit(_) => Ty::Str,
            Type::BoolLit(_) => Ty::Bool,
            Type::Array(t) => {
                let tb = self.t.new_table();
                let items = self.t.part(tb, 0);
                let it = self.annotation(t, hint);
                self.t.add(items, it);
                Ty::Table(tb)
            }
            Type::Table { props, indexer } => {
                let tb = self.t.new_table();
                if !hint.is_empty() {
                    self.t.tables[tb].names.push(hint.to_string());
                }
                for (name, t) in props {
                    let f = self.t.field(tb, name);
                    let ft = self.annotation(t, name);
                    self.t.add(f, ft);
                }
                if let Some((k, v)) = indexer {
                    let kt = self.annotation(k, "");
                    let vt = self.annotation(v, "");
                    if matches!(kt, Ty::NumHint | Ty::Int) && props.is_empty() {
                        let items = self.t.part(tb, 0);
                        self.t.add(items, vt);
                    } else {
                        let (kn, vn) = (self.t.part(tb, 1), self.t.part(tb, 2));
                        self.t.add(kn, kt);
                        self.t.add(vn, vt);
                        self.t.tables[tb].dynamic_keys = true;
                    }
                }
                Ty::Table(tb)
            }
            Type::Func { params, ret, .. } => {
                let f = self.t.new_func(params.len(), ret.len());
                let ps = self.t.funcs[f].params.clone();
                for (p, (_, t)) in ps.iter().zip(params) {
                    let a = self.annotation(t, "");
                    self.t.add(*p, a);
                }
                let rs = self.t.funcs[f].rets.clone();
                for (r, t) in rs.iter().zip(ret) {
                    let a = self.annotation(t, "");
                    self.t.add(*r, a);
                }
                Ty::Func(f)
            }
            Type::Typeof(e) => {
                let n = self.expr(e);
                self.t.ty(n)
            }
            _ => Ty::Dyn,
        }
    }

    /// A type alias of a unit, as the one table every use of it shares.
    fn alias(&mut self, unit: usize, name: &str) -> Option<Ty> {
        let (_, ty) = self.t.aliases[unit].get(name)?.clone();
        if let Some(&tb) = self.t.alias_table.get(&(unit, name.to_string())) {
            return Some(Ty::Table(tb));
        }
        if let Type::Table { .. } = ty {
            let tb = self.t.new_table();
            self.t.alias_table.insert((unit, name.to_string()), tb);
            self.t.tables[tb].alias = Some(name.to_string());
            let at = self.annotation(&ty, "");
            if let Ty::Table(made) = at {
                self.t.merge_tables(tb, made);
            }
            let root = self.t.table_root(tb);
            self.t.tables[root].alias = Some(name.to_string());
            return Some(Ty::Table(root));
        }
        let key = (unit, name.to_string());
        if !self.t.alias_open.insert(key.clone()) {
            return Some(Ty::Dyn);
        }
        let saved = self.unit;
        self.unit = unit;
        let t = self.annotation(&ty, name);
        self.unit = saved;
        self.t.alias_open.remove(&key);
        Some(t)
    }

    fn block(&mut self, b: &Block) {
        self.scopes.push(Scope {
            names: HashMap::new(),
        });
        self.stmts(&b.stmts);
        self.scopes.pop();
    }

    fn stmts(&mut self, stmts: &[Stmt]) {
        for s in stmts {
            self.stmt(s);
            // `if not x then return end`: x is there from here on.
            if let StmtKind::If {
                arms,
                otherwise: None,
            } = &s.kind
                && arms.len() == 1
                && ends_early(&arms[0].1)
            {
                for (v, f) in self.facts(&arms[0].0, false) {
                    self.narrow(v, f);
                }
            }
        }
    }

    fn stmt(&mut self, s: &Stmt) {
        match &s.kind {
            StmtKind::Local {
                names,
                values,
                is_const,
            } => {
                let vals = self.values(values, names.len());
                let kind = if *is_const {
                    VarKind::Const
                } else {
                    VarKind::Local
                };
                for (i, b) in names.iter().enumerate() {
                    let v = self.declare(b, kind);
                    let node = self.t.vars[v].node;
                    // A list of connections is a `Lifetime`.
                    if self.t.lifetime_bindings.contains(&b.id) {
                        self.t.lifetime_vars.insert(v);
                        self.t.add(node, Ty::Data("RBXScriptConnection".into()));
                        continue;
                    }
                    match vals.get(i) {
                        Some(&n) => {
                            self.t.edge(n, node, Filter::Plain);
                            if let Some(e) = values.get(i) {
                                self.t.target.insert(e.id, Target::Node(node));
                                self.name_hint(e, &b.name);
                            }
                        }
                        None => self.t.add(node, Ty::Nil),
                    }
                }
            }
            StmtKind::LocalFunction { name, func } => {
                let b = Binding {
                    name: name.clone(),
                    ty: None,
                    line: s.line,
                    id: func.id,
                };
                let v = self.declare(&b, VarKind::Function);
                let node = self.t.vars[v].node;
                let f = self.function(func, None);
                self.t.add(node, Ty::Func(f));
            }
            StmtKind::Function { path, method, func } => {
                let target = self.path_node(path);
                let f = self.function(func, method.as_ref().map(|_| target));
                let fn_node = self.t.node_of(Ty::Func(f));
                match (path.len(), method) {
                    (1, None) => {
                        if let Some(v) = self.lookup(&path[0]) {
                            self.t.vars[v].sets += 1;
                            let node = self.t.vars[v].node;
                            self.t.edge(fn_node, node, Filter::Plain);
                        } else {
                            // A global function: a name of the file.
                            let b = Binding {
                                name: path[0].clone(),
                                ty: None,
                                line: s.line,
                                id: func.id,
                            };
                            let v = self.declare_in(0, &b, VarKind::Function);
                            let node = self.t.vars[v].node;
                            self.t.edge(fn_node, node, Filter::Plain);
                        }
                    }
                    _ => {
                        let name = method
                            .clone()
                            .unwrap_or_else(|| path.last().unwrap().clone());
                        let obj = if method.is_some() {
                            target
                        } else {
                            self.path_node(&path[..path.len() - 1])
                        };
                        let c = Constraint::SetField(obj, name, fn_node);
                        self.t.constrain(c, &[obj]);
                    }
                }
            }
            StmtKind::Assign { targets, values } => {
                let vals = self.values(values, targets.len());
                for (i, target) in targets.iter().enumerate() {
                    let v = vals
                        .get(i)
                        .copied()
                        .unwrap_or_else(|| self.t.node_of(Ty::Nil));
                    self.assign(target, v);
                    if let (Some(e), ExprKind::Name(n)) = (values.get(i), &target.kind) {
                        self.name_hint(e, n);
                    }
                    if let (Some(e), ExprKind::Field(_, n)) = (values.get(i), &target.kind) {
                        self.name_hint(e, n);
                    }
                }
            }
            StmtKind::Compound { target, op, value } => {
                let cur = self.expr(target);
                let v = self.expr(value);
                let r = self.t.node();
                if *op == BinOp::Concat {
                    self.t.add(r, Ty::Str);
                } else {
                    self.t
                        .constrain(Constraint::Arith(*op, cur, v, r), &[cur, v]);
                }
                self.assign(target, r);
            }
            StmtKind::Call(e) => {
                // `table.insert(conns, c)` of a list of connections: `c`
                // is tied to it.
                if let ExprKind::Call(f, args) = &e.kind
                    && let ExprKind::Field(lib, insert) = &f.kind
                    && matches!(&lib.kind, ExprKind::Name(n) if n == "table" && self.lookup(n).is_none())
                    && insert == "insert"
                    && let [list, c] = args.as_slice()
                    && let ExprKind::Name(n) = &list.kind
                    && self
                        .lookup(n)
                        .is_some_and(|v| self.t.lifetime_vars.contains(&v))
                {
                    self.expr(list);
                    self.expr(c);
                    return;
                }
                self.expr(e);
            }
            StmtKind::Do(b) => self.block(b),
            StmtKind::While { cond, body } => {
                self.expr(cond);
                self.scopes.push(Scope {
                    names: HashMap::new(),
                });
                for (v, f) in self.facts(cond, true) {
                    self.narrow(v, f);
                }
                self.block(body);
                self.scopes.pop();
            }
            StmtKind::Repeat { body, cond } => {
                self.scopes.push(Scope {
                    names: HashMap::new(),
                });
                self.stmts(&body.stmts);
                self.expr(cond);
                self.scopes.pop();
            }
            StmtKind::If { arms, otherwise } => {
                for (cond, body) in arms {
                    self.expr(cond);
                    self.scopes.push(Scope {
                        names: HashMap::new(),
                    });
                    for (v, f) in self.facts(cond, true) {
                        self.narrow(v, f);
                    }
                    self.block(body);
                    self.scopes.pop();
                }
                if let Some(b) = otherwise {
                    if arms.len() == 1 {
                        self.scopes.push(Scope {
                            names: HashMap::new(),
                        });
                        for (v, f) in self.facts(&arms[0].0, false) {
                            self.narrow(v, f);
                        }
                        self.block(b);
                        self.scopes.pop();
                    } else {
                        self.block(b);
                    }
                }
            }
            StmtKind::NumFor {
                var,
                start,
                end,
                step,
                body,
            } => {
                let a = self.expr(start);
                let b = self.expr(end);
                let st = step.as_ref().map(|s| self.expr(s));
                self.scopes.push(Scope {
                    names: HashMap::new(),
                });
                let v = self.declare(var, VarKind::For);
                let node = self.t.vars[v].node;
                self.t.edge(a, node, Filter::Plain);
                self.t.edge(b, node, Filter::Plain);
                if let Some(st) = st {
                    self.t.edge(st, node, Filter::Plain);
                }
                self.block(body);
                self.scopes.pop();
            }
            StmtKind::GenFor { vars, exprs, body } => {
                // `for _, c in conns do c:Disconnect() end` of a list of
                // connections: its end.
                if let [e] = exprs.as_slice() {
                    let list = match &e.kind {
                        ExprKind::Call(f, args)
                            if matches!(&f.kind, ExprKind::Name(n) if (n == "pairs" || n == "ipairs") && self.lookup(n).is_none())
                                && args.len() == 1 =>
                        {
                            &args[0]
                        }
                        _ => e,
                    };
                    if let ExprKind::Name(n) = &list.kind
                        && self
                            .lookup(n)
                            .is_some_and(|v| self.t.lifetime_vars.contains(&v))
                    {
                        self.expr(list);
                        self.scopes.push(Scope {
                            names: HashMap::new(),
                        });
                        for b in vars {
                            let v = self.declare(b, VarKind::For);
                            let node = self.t.vars[v].node;
                            self.t.add(node, Ty::Data("RBXScriptConnection".into()));
                        }
                        self.block(body);
                        self.scopes.pop();
                        return;
                    }
                }
                let ns: Vec<N> = exprs.iter().map(|e| self.expr(e)).collect();
                let ns = match exprs.first().map(|e| &e.kind) {
                    // `pairs(t)`, `ipairs(t)`: the table itself.
                    Some(ExprKind::Call(f, args))
                        if matches!(&f.kind, ExprKind::Name(n) if (n == "pairs" || n == "ipairs") && self.lookup(n).is_none())
                            && args.len() == 1 =>
                    {
                        vec![self.t.expr_node[&args[0].id]]
                    }
                    _ => ns,
                };
                self.scopes.push(Scope {
                    names: HashMap::new(),
                });
                let vs: Vec<N> = vars
                    .iter()
                    .map(|b| {
                        let v = self.declare(b, VarKind::For);
                        self.t.vars[v].node
                    })
                    .collect();
                // `ipairs` counts from 1, whatever it walks.
                if matches!(exprs.first().map(|e| &e.kind), Some(ExprKind::Call(f, _)) if matches!(&f.kind, ExprKind::Name(n) if n == "ipairs" && self.lookup(n).is_none()))
                    && let Some(&k) = vs.first()
                {
                    self.t.add(k, Ty::Int);
                }
                match exprs.first().and_then(matches_of) {
                    // `string.gmatch`: what each match gives.
                    Some((text, pattern)) if self.lookup("string").is_none() => {
                        if let Some(&text) = self.t.expr_node.get(&text.id) {
                            self.t.want(text, Want::Str);
                        }
                        let gives = match_gives(pattern).unwrap_or(vec![Ty::Str]);
                        let gives = gives.into_iter().chain(std::iter::repeat(Ty::Nil));
                        for (&v, t) in vs.iter().zip(gives) {
                            self.t.add(v, t);
                        }
                    }
                    _ => {
                        let mut watch = ns.clone();
                        watch.truncate(1);
                        self.t.constrain(Constraint::Iter(ns, vs), &watch);
                    }
                }
                self.block(body);
                self.scopes.pop();
            }
            StmtKind::Return(values) => {
                let vals = self.values(values, usize::MAX);
                match self.funcs.last() {
                    Some(&f) => {
                        let f = self.t.func_root(f);
                        if values.is_empty() {
                            self.t.funcs[f].some_paths_bare = true;
                        }
                        while self.t.funcs[f].rets.len() < vals.len() {
                            let r = self.t.node();
                            if self.t.funcs[f].some_paths_bare {
                                self.t.add(r, Ty::Nil);
                            }
                            self.t.funcs[f].rets.push(r);
                        }
                        let rets = self.t.funcs[f].rets.clone();
                        for (i, r) in rets.iter().enumerate() {
                            match vals.get(i) {
                                Some(&v) => {
                                    self.t.edge(v, *r, Filter::Plain);
                                    if let Some(e) = values.get(i) {
                                        self.t.target.insert(e.id, Target::Node(*r));
                                    }
                                }
                                None => self.t.add(*r, Ty::Nil),
                            }
                        }
                    }
                    None => {
                        if let (Some(&v), Some(u)) = (vals.first(), self.t.unit_value[self.unit]) {
                            self.t.edge(v, u, Filter::Plain);
                        }
                    }
                }
            }
            StmtKind::Break | StmtKind::Continue | StmtKind::TypeFunction { .. } => {}
            StmtKind::TypeAlias { .. } => {}
        }
    }

    /// Records the name a table or function is given, for the struct's name.
    fn name_hint(&mut self, e: &Expr, name: &str) {
        if let Some(&n) = self.t.expr_node.get(&e.id)
            && let Ty::Table(t) = self.t.ty(n).strip()
        {
            let t = self.t.table_root(t);
            self.t.tables[t].names.push(name.to_string());
        }
    }

    fn path_node(&mut self, path: &[String]) -> N {
        let mut n = match self.lookup(&path[0]) {
            Some(v) => self.t.vars[v].node,
            None => self.t.node_of(Ty::Dyn),
        };
        for p in &path[1..] {
            let r = self.t.node();
            self.t.constrain(Constraint::Field(n, p.clone(), r), &[n]);
            n = r;
        }
        n
    }

    fn assign(&mut self, target: &Expr, v: N) {
        match &target.kind {
            ExprKind::Name(name) => match self.lookup(name) {
                Some(var) => {
                    self.t.expr_var.insert(target.id, var);
                    let mut var = var;
                    // Setting a narrowed name sets the name it narrows.
                    while let Some((of, _)) = self.t.vars[var].narrows {
                        self.t.vars[var].sets += 1;
                        var = of;
                    }
                    self.t.vars[var].sets += 1;
                    self.mark_captured(var);
                    let node = self.t.vars[var].node;
                    self.t.edge(v, node, Filter::Plain);
                    let tn = self.t.node();
                    self.t.expr_node.insert(target.id, tn);
                    self.t.target.insert(target.id, Target::Node(node));
                }
                None => {
                    let n = self.t.node();
                    self.t.expr_node.insert(target.id, n);
                }
            },
            ExprKind::Field(obj, name) => {
                let o = self.expr(obj);
                let n = self.t.node();
                self.t.expr_node.insert(target.id, n);
                if name == "__index" {
                    self.t.constrain(Constraint::Index__(o, v), &[o, v]);
                    return;
                }
                self.t
                    .constrain(Constraint::SetField(o, name.clone(), v), &[o]);
                // A property's type, for the value set.
                let c = Constraint::Field(o, name.clone(), n);
                self.t.constrain(c, &[o]);
            }
            ExprKind::Index(obj, key) => {
                let o = self.expr(obj);
                let k = self.expr(key);
                let n = self.t.node();
                self.t.expr_node.insert(target.id, n);
                if let ExprKind::Str(s) = &key.kind {
                    let name = String::from_utf8_lossy(s).into_owned();
                    self.t.constrain(Constraint::SetField(o, name, v), &[o]);
                } else {
                    self.t.constrain(Constraint::SetIndex(o, k, v), &[o, k]);
                }
            }
            _ => {}
        }
    }

    fn mark_captured(&mut self, var: usize) {
        if self.t.vars[var].func_depth < self.funcs.len() as u32 {
            self.t.vars[var].captured = true;
        }
    }

    /// The nodes of a list of values, the last one's extra results counting
    /// as more.
    fn values(&mut self, values: &[Expr], want: usize) -> Vec<N> {
        let mut out = Vec::new();
        for (i, e) in values.iter().enumerate() {
            let n = self.expr(e);
            out.push(n);
            if i + 1 == values.len()
                && out.len() < want
                && let Some(extra) = self.t.extra.get(&e.id)
            {
                out.extend(extra.iter().copied());
            }
        }
        out
    }

    /// What a condition proves about names when it holds (or fails).
    fn facts(&mut self, cond: &Expr, holds: bool) -> Vec<(usize, Filter)> {
        let mut out = Vec::new();
        self.facts_into(cond, holds, &mut out);
        out
    }

    fn facts_into(&mut self, cond: &Expr, holds: bool, out: &mut Vec<(usize, Filter)>) {
        match &cond.kind {
            ExprKind::Paren(e) => self.facts_into(e, holds, out),
            ExprKind::Name(n) if holds => {
                if let Some(v) = self.lookup(n) {
                    out.push((v, Filter::NotNil));
                }
            }
            ExprKind::Unary(UnOp::Not, e) => self.facts_into(e, !holds, out),
            ExprKind::Binary(BinOp::And, a, b) if holds => {
                self.facts_into(a, true, out);
                self.facts_into(b, true, out);
            }
            ExprKind::Binary(BinOp::Or, a, b) if !holds => {
                self.facts_into(a, false, out);
                self.facts_into(b, false, out);
            }
            ExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b) => {
                let eq = (*op == BinOp::Eq) == holds;
                if let (ExprKind::Name(n), ExprKind::Nil) | (ExprKind::Nil, ExprKind::Name(n)) =
                    (&a.kind, &b.kind)
                    && !eq
                    && let Some(v) = self.lookup(n)
                {
                    out.push((v, Filter::NotNil));
                }
                // `type(x) == "number"`.
                if eq
                    && let (ExprKind::Call(f, args), ExprKind::Str(s)) = (&a.kind, &b.kind)
                    && matches!(&f.kind, ExprKind::Name(t) if t == "type" || t == "typeof")
                    && args.len() == 1
                    && let ExprKind::Name(n) = &args[0].kind
                {
                    let k = match s.as_slice() {
                        b"number" => Some(Kind::Number),
                        b"string" => Some(Kind::String),
                        b"boolean" => Some(Kind::Bool),
                        b"table" => Some(Kind::Table),
                        _ => None,
                    };
                    if let (Some(k), Some(v)) = (k, self.lookup(n)) {
                        out.push((v, Filter::Kind(k)));
                    }
                }
            }
            ExprKind::Method(obj, m, args) if holds && m == "IsA" && args.len() == 1 => {
                if let (ExprKind::Name(n), ExprKind::Str(s)) = (&obj.kind, &args[0].kind) {
                    let class = String::from_utf8_lossy(s);
                    if let (Some(v), Some(k)) = (self.lookup(n), roblox::api().class(&class)) {
                        out.push((v, Filter::IsA(k)));
                    }
                }
            }
            _ => {}
        }
    }

    fn function(&mut self, func: &Func, self_node: Option<N>) -> usize {
        let has_self = self_node.is_some();
        let n_params = func.params.len() + has_self as usize;
        let f = self.t.new_func(0, 0);
        self.t.funcs[f].id = Some(func.id);
        self.t.func_of.insert(func.id, f);
        self.funcs.push(f);
        self.scopes.push(Scope {
            names: HashMap::new(),
        });
        let mut params = Vec::new();
        if let Some(sn) = self_node {
            let b = Binding {
                name: "self".into(),
                ty: None,
                line: func.line,
                id: func.id + 1_000_000_000,
            };
            let v = self.declare(&b, VarKind::Param);
            let node = self.t.vars[v].node;
            // `self` is an object whose class is the table the method is on.
            let obj = self.t.node();
            self.t.constrain(Constraint::SetMeta(obj, sn), &[obj, sn]);
            let tb = self.t.new_table();
            self.t.add(obj, Ty::Table(tb));
            self.t.edge(obj, node, Filter::Plain);
            params.push(node);
        }
        for p in &func.params {
            let v = self.declare(p, VarKind::Param);
            params.push(self.t.vars[v].node);
        }
        let _ = n_params;
        self.t.funcs[f].params = params;
        if func.vararg.is_some() {
            let v = self.t.node();
            self.t.funcs[f].vararg = Some(v);
        }
        if let Some(rs) = &func.ret {
            for r in rs {
                let t = self.annotation(r, "");
                let n = self.t.node_of(t);
                self.t.funcs[f].rets.push(n);
            }
        }
        self.stmts(&func.body.stmts);
        if !ends_early(&func.body) {
            // Falling off the end gives back nothing.
            let rets = self.t.funcs[f].rets.clone();
            if !rets.is_empty() {
                for r in rets {
                    self.t.add(r, Ty::Nil);
                }
            }
            self.t.funcs[f].some_paths_bare = true;
        }
        self.scopes.pop();
        self.funcs.pop();
        f
    }

    fn expr(&mut self, e: &Expr) -> N {
        let n = self.expr_kind(e);
        self.t.expr_node.insert(e.id, n);
        n
    }

    fn expr_kind(&mut self, e: &Expr) -> N {
        let api = roblox::api();
        match &e.kind {
            ExprKind::Nil => self.t.node_of(Ty::Nil),
            ExprKind::True | ExprKind::False => self.t.node_of(Ty::Bool),
            ExprKind::Number(v, raw) => {
                let whole = v.fract() == 0.0 && !raw.contains(['.', 'e', 'E'])
                    || raw.starts_with("0x")
                    || raw.starts_with("0b");
                self.t.node_of(if whole && v.abs() < 9.0e15 {
                    Ty::Int
                } else {
                    Ty::Number
                })
            }
            ExprKind::Str(_) => self.t.node_of(Ty::Str),
            ExprKind::Interp(_, es) => {
                for x in es {
                    self.expr(x);
                }
                self.t.node_of(Ty::Str)
            }
            ExprKind::Vararg => match self.funcs.last() {
                Some(&f) => match self.t.funcs[self.t.func_root(f)].vararg {
                    Some(v) => v,
                    None => self.t.node_of(Ty::Dyn),
                },
                None => self.t.node_of(Ty::Dyn),
            },
            ExprKind::Function(f) => {
                let fid = self.function(f, None);
                self.t.node_of(Ty::Func(fid))
            }
            // An empty list of connections given back.
            ExprKind::Table(_) if self.t.empty_lifetimes.contains(&e.id) => {
                self.t.node_of(Ty::Data("RBXScriptConnection".into()))
            }
            ExprKind::Table(fields) => {
                let tb = self.t.new_table();
                self.t.tables[tb].made_at.push(e.id);
                let mut item = 0;
                for f in fields {
                    match f {
                        Field::Item(x) => {
                            let n = self.expr(x);
                            let items = self.t.part(tb, 0);
                            self.t.edge(n, items, Filter::NotNil);
                            item += 1;
                        }
                        Field::Named(name, x) => {
                            let n = self.expr(x);
                            let fl = self.t.field(tb, name);
                            self.t.edge(n, fl, Filter::Plain);
                            self.t.target.insert(x.id, Target::Node(fl));
                            if let Ty::Table(inner) = self.t.ty(n).strip() {
                                let inner = self.t.table_root(inner);
                                self.t.tables[inner].names.push(name.clone());
                            }
                        }
                        Field::Keyed(k, x) => {
                            let kn = self.expr(k);
                            let n = self.expr(x);
                            if let ExprKind::Str(s) = &k.kind {
                                let name = String::from_utf8_lossy(s).into_owned();
                                let fl = self.t.field(tb, &name);
                                self.t.edge(n, fl, Filter::Plain);
                            } else {
                                self.t.tables[tb].dynamic_keys = true;
                                let (kk, vv) = (self.t.part(tb, 1), self.t.part(tb, 2));
                                self.t.edge(kn, kk, Filter::Plain);
                                self.t.edge(n, vv, Filter::NotNil);
                            }
                        }
                    }
                }
                let _ = item;
                self.t.node_of(Ty::Table(tb))
            }
            ExprKind::Name(name) => match self.lookup(name) {
                Some(v) => {
                    self.t.expr_var.insert(e.id, v);
                    self.mark_captured(v);
                    self.t.vars[v].node
                }
                None => {
                    let t = match name.as_str() {
                        "game" => Ty::Class(api.class("DataModel").unwrap()),
                        "workspace" => Ty::Class(api.class("Workspace").unwrap()),
                        "script" => Ty::Class(api.class("LuaSourceContainer").unwrap_or(0)),
                        "Enum" => Ty::Space(Space::Enums),
                        "Instance" => Ty::Space(Space::Instance),
                        n if api.library_index.contains_key(n) => Ty::Space(Space::Lib(n.into())),
                        n if api.datatype_index.contains_key(n) => {
                            Ty::Space(Space::DataType(n.into()))
                        }
                        _ => Ty::Dyn,
                    };
                    self.t.node_of(t)
                }
            },
            ExprKind::Paren(x) => {
                let n = self.expr(x);
                // `(f())` is one value.
                n
            }
            ExprKind::Field(obj, name) => {
                let o = self.expr(obj);
                let r = self.t.node();
                self.t
                    .constrain(Constraint::Field(o, name.clone(), r), &[o]);
                r
            }
            ExprKind::Index(obj, key) => {
                let o = self.expr(obj);
                let k = self.expr(key);
                let r = self.t.node();
                if let ExprKind::Str(s) = &key.kind {
                    let name = String::from_utf8_lossy(s).into_owned();
                    self.t.constrain(Constraint::Field(o, name, r), &[o]);
                } else {
                    self.t.constrain(Constraint::Index(o, k, r), &[o, k]);
                }
                r
            }
            ExprKind::Call(f, args) => self.call_expr(e, f, args),
            ExprKind::Method(obj, m, args) => {
                let o = self.expr(obj);
                let ns: Vec<N> = args.iter().map(|a| self.expr(a)).collect();
                let r = self.t.node();
                let extra: Vec<N> = (0..3).map(|_| self.t.node()).collect();
                let mut rets = vec![r];
                rets.extend(extra.iter().copied());
                self.t.extra.insert(e.id, extra);
                // `:GetService("Players")`, `:FindFirstChild(...)` with a
                // written class: typed by the name.
                if m == "GetService"
                    && let Some(ExprKind::Str(s)) = args.first().map(|a| &a.kind)
                    && let Some(k) = api.class(&String::from_utf8_lossy(s))
                {
                    self.t.add(r, Ty::Class(k));
                    return r;
                }
                let mut watch = vec![o];
                watch.extend(ns.iter().copied());
                self.t.constrain(
                    Constraint::Call {
                        callee: o,
                        args: ns,
                        rets,
                        method: Some(m.clone()),
                        expr: e.id,
                    },
                    &watch,
                );
                r
            }
            ExprKind::Unary(op, x) => {
                let n = self.expr(x);
                match op {
                    UnOp::Not => self.t.node_of(Ty::Bool),
                    UnOp::Len => {
                        self.t.constrain(Constraint::Len(n), &[n]);
                        self.t.node_of(Ty::Int)
                    }
                    UnOp::Neg => {
                        let zero = self.t.node_of(Ty::Int);
                        let r = self.t.node();
                        self.t
                            .constrain(Constraint::Arith(BinOp::Sub, zero, n, r), &[n]);
                        r
                    }
                }
            }
            ExprKind::Binary(op, a, b) => {
                let x = self.expr(a);
                match op {
                    BinOp::And => {
                        // `a and b`: b where a holds.
                        self.scopes.push(Scope {
                            names: HashMap::new(),
                        });
                        for (v, f) in self.facts(a, true) {
                            self.narrow(v, f);
                        }
                        let y = self.expr(b);
                        self.scopes.pop();
                        let r = self.t.node();
                        self.t.edge(y, r, Filter::Plain);
                        if self.t.ty(x).strip() != Ty::Bool {
                            self.t.add(r, Ty::Nil);
                        }
                        r
                    }
                    BinOp::Or => {
                        self.scopes.push(Scope {
                            names: HashMap::new(),
                        });
                        for (v, f) in self.facts(a, false) {
                            self.narrow(v, f);
                        }
                        let y = self.expr(b);
                        self.scopes.pop();
                        let r = self.t.node();
                        self.t.edge(x, r, Filter::NotNil);
                        self.t.edge(y, r, Filter::Plain);
                        // `cond and v or w`: the `nil` the `and` adds is not
                        // there.
                        if let ExprKind::Binary(BinOp::And, _, v) = &a.kind
                            && let Some(&vn) = self.t.expr_node.get(&v.id)
                        {
                            self.t.edge(vn, r, Filter::NotNil);
                        }
                        r
                    }
                    BinOp::Concat => {
                        self.expr(b);
                        self.t.node_of(Ty::Str)
                    }
                    BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge => {
                        let y = self.expr(b);
                        // Two sides compared hold the same kind of value.
                        if matches!(self.t.ty(x).strip(), Ty::Dyn) {
                            let t = self.t.ty(y).strip();
                            if t.is_num() {
                                self.t.want(x, Want::Num);
                            }
                        }
                        self.t.node_of(Ty::Bool)
                    }
                    _ => {
                        let y = self.expr(b);
                        let r = self.t.node();
                        self.t.constrain(Constraint::Arith(*op, x, y, r), &[x, y]);
                        r
                    }
                }
            }
            ExprKind::IfElse(arms, otherwise) => {
                let r = self.t.node();
                for (c, v) in arms {
                    self.expr(c);
                    self.scopes.push(Scope {
                        names: HashMap::new(),
                    });
                    for (var, f) in self.facts(c, true) {
                        self.narrow(var, f);
                    }
                    let n = self.expr(v);
                    self.scopes.pop();
                    self.t.edge(n, r, Filter::Plain);
                }
                let n = self.expr(otherwise);
                self.t.edge(n, r, Filter::Plain);
                r
            }
            ExprKind::Cast(x, ty) => {
                let n = self.expr(x);
                let t = self.annotation(ty, "");
                let r = self.t.node();
                // A cast to a class says it is one: Rivet checks it once,
                // `as? C ?? return`, and it is one after.
                match t.strip() {
                    Ty::Class(k) => {
                        self.t.edge(n, r, Filter::IsA(k));
                        self.t.add(r, Ty::Class(k));
                    }
                    _ => {
                        self.t.edge(n, r, Filter::Plain);
                        if t != Ty::Dyn {
                            self.t.add(r, t);
                        }
                    }
                }
                r
            }
        }
    }

    fn call_expr(&mut self, e: &Expr, f: &Expr, args: &[Expr]) -> N {
        let api = roblox::api();
        let r = self.t.node();
        let extra: Vec<N> = (0..3).map(|_| self.t.node()).collect();
        self.t.extra.insert(e.id, extra.clone());
        let global = match &f.kind {
            ExprKind::Name(n) if self.lookup(n).is_none() => Some(n.as_str()),
            _ => None,
        };
        // Calls whose types depend on their written values.
        match global {
            Some("require") if args.len() == 1 => {
                let ns: Vec<N> = args.iter().map(|a| self.expr(a)).collect();
                let _ = ns;
                if let Some(u) = self.resolve_require(&args[0]) {
                    self.t.requires.insert(e.id, u);
                    if let Some(v) = self.t.unit_value[u] {
                        self.t.edge(v, r, Filter::Plain);
                    }
                } else if require_name(&args[0]).is_some_and(|n| n.eq_ignore_ascii_case("trove")) {
                    // Trove (sleitnick/trove), whose troves are Rivet's
                    // lifetimes.
                    self.t.add(r, Ty::Space(Space::Lib("Trove".into())));
                } else {
                    self.t.add(r, Ty::Dyn);
                }
                self.expr(f);
                return r;
            }
            Some("setmetatable") if args.len() == 2 => {
                let t = self.expr(&args[0]);
                let m = self.expr(&args[1]);
                self.t.constrain(Constraint::SetMeta(t, m), &[t, m]);
                self.t.edge(t, r, Filter::Plain);
                self.expr(f);
                return r;
            }
            Some("pcall") if !args.is_empty() => {
                let ns: Vec<N> = args.iter().map(|a| self.expr(a)).collect();
                self.t.add(r, Ty::Bool);
                // Its results after `ok`: the function's, or an error.
                if let Ty::Func(fid) = self.t.ty(ns[0]).strip() {
                    let fr = self.t.func_root(fid);
                    let rets = self.t.funcs[fr].rets.clone();
                    for (x, fr) in extra.iter().zip(rets.iter()) {
                        self.t.edge(*fr, *x, Filter::Plain);
                        self.t.add(*x, Ty::Nil);
                    }
                    let params = self.t.funcs[fr].params.clone();
                    for (p, a) in params.iter().zip(ns[1..].iter()) {
                        self.t.edge(*a, *p, Filter::Plain);
                    }
                }
                self.expr(f);
                return r;
            }
            Some("tostring") => {
                for a in args {
                    self.expr(a);
                }
                self.expr(f);
                self.t.add(r, Ty::Str);
                return r;
            }
            Some("tonumber") => {
                for a in args {
                    self.expr(a);
                }
                self.expr(f);
                self.t.add(r, Ty::Opt(Box::new(Ty::NumHint)));
                return r;
            }
            Some("type" | "typeof") => {
                for a in args {
                    self.expr(a);
                }
                self.expr(f);
                self.t.add(r, Ty::Str);
                return r;
            }
            Some("ipairs" | "pairs") if args.len() == 1 => {
                let n = self.expr(&args[0]);
                self.expr(f);
                self.t.edge(n, r, Filter::Plain);
                return r;
            }
            Some("print" | "warn" | "error" | "assert") => {
                for a in args {
                    self.expr(a);
                }
                self.expr(f);
                if global == Some("assert")
                    && let Some(a) = args.first()
                {
                    let n = self.t.expr_node[&a.id];
                    self.t.edge(n, r, Filter::NotNil);
                }
                return r;
            }
            _ => {}
        }
        let fn_node = self.expr(f);
        let ns: Vec<N> = args.iter().map(|a| self.expr(a)).collect();
        // `Instance.new("Part")`.
        if let ExprKind::Field(obj, name) = &f.kind {
            if matches!(&obj.kind, ExprKind::Name(n) if n == "Instance" && self.lookup(n).is_none())
                && name == "new"
                && let Some(ExprKind::Str(s)) = args.first().map(|a| &a.kind)
                && let Some(k) = api.class(&String::from_utf8_lossy(s))
            {
                self.t.add(r, Ty::Class(k));
                return r;
            }
            // Roblox's libraries and data types.
            if let ExprKind::Name(lib) = &obj.kind
                && self.lookup(lib).is_none()
            {
                if let Some(&i) = api.library_index.get(lib.as_str()) {
                    let sigs: Vec<roblox::Sig> = api.libraries[i]
                        .functions
                        .iter()
                        .filter(|(n, _)| n == name)
                        .map(|(_, s)| s.clone())
                        .collect();
                    if !sigs.is_empty() {
                        let sig = pick(&sigs, args.len()).clone();
                        let mut rets = vec![r];
                        rets.extend(extra.iter().copied());
                        self.lib_call(lib, name, &sig, &ns, &rets, e.id);
                        return r;
                    }
                }
                if let Some(&i) = api.datatype_index.get(lib.as_str()) {
                    let dt = &api.datatypes[i];
                    let sigs: Vec<roblox::Sig> = dt
                        .constructors
                        .iter()
                        .chain(dt.statics.iter())
                        .filter(|(n, _)| n == name)
                        .map(|(_, s)| s.clone())
                        .collect();
                    if !sigs.is_empty() {
                        let sig = pick(&sigs, args.len()).clone();
                        let mut rets = vec![r];
                        rets.extend(extra.iter().copied());
                        self.t.api_sig(&sig, &ns, &rets, e.id, None);
                        return r;
                    }
                }
            }
        }
        if let Some(g) = global
            && let Some(roblox::Global::Function(sig)) = api.globals.get(g)
        {
            let mut rets = vec![r];
            rets.extend(extra.iter().copied());
            let sig = sig.clone();
            self.t.api_sig(&sig, &ns, &rets, e.id, None);
            return r;
        }
        let mut rets = vec![r];
        rets.extend(extra.iter().copied());
        let mut watch = vec![fn_node];
        watch.extend(ns.iter().copied());
        self.t.constrain(
            Constraint::Call {
                callee: fn_node,
                args: ns,
                rets,
                method: None,
                expr: e.id,
            },
            &watch,
        );
        r
    }

    /// A call of one of Luau's libraries, with what Rivet knows beyond its
    /// written types.
    fn lib_call(
        &mut self,
        lib: &str,
        name: &str,
        sig: &roblox::Sig,
        args: &[N],
        rets: &[N],
        expr: u32,
    ) {
        let r = rets[0];
        match (lib, name) {
            ("table", "insert") => {
                if let Some(&t) = args.first() {
                    if let Ty::Table(tb) = self.t.ty(t).strip() {
                        let items = self.t.part(tb, 0);
                        if let Some(&v) = args.last() {
                            self.t.edge(v, items, Filter::NotNil);
                        }
                    } else {
                        let tb = self.t.new_table();
                        self.t.add(t, Ty::Table(tb));
                        let items = self.t.part(tb, 0);
                        if let Some(&v) = args.last() {
                            self.t.edge(v, items, Filter::NotNil);
                        }
                    }
                }
                return;
            }
            ("table", "remove") => {
                if let Some(&t) = args.first() {
                    let tb = match self.t.ty(t).strip() {
                        Ty::Table(tb) => tb,
                        _ => {
                            let tb = self.t.new_table();
                            self.t.add(t, Ty::Table(tb));
                            tb
                        }
                    };
                    let items = self.t.part(tb, 0);
                    self.t.edge(items, r, Filter::Plain);
                }
                return;
            }
            ("table", "find") => {
                self.t.add(r, opt(Ty::Int));
                return;
            }
            ("table", "clone") => {
                if let Some(&t) = args.first() {
                    self.t.edge(t, r, Filter::Plain);
                }
                return;
            }
            ("table", "sort" | "clear" | "concat" | "freeze") => {
                if name == "concat" {
                    self.t.add(r, Ty::Str);
                }
                if name == "freeze"
                    && let Some(&t) = args.first()
                {
                    self.t.edge(t, r, Filter::Plain);
                }
                return;
            }
            ("math", "max" | "min" | "abs" | "clamp" | "sign") => {
                let all_int = args
                    .iter()
                    .all(|&a| matches!(self.t.ty(a).strip(), Ty::Int));
                let n = self.t.node();
                for &a in args {
                    self.t.edge(a, n, Filter::NotNil);
                }
                self.t.edge(n, r, Filter::Plain);
                if !all_int {
                    self.t.add(r, Ty::NumHint);
                }
                return;
            }
            ("task", "spawn" | "defer" | "delay") => {
                self.t.api_call.insert(expr, ApiCall::Plain);
                return;
            }
            _ => {}
        }
        self.t.api_sig(sig, args, rets, expr, None);
    }

    /// The unit a `require(...)` names, read from its written path.
    fn resolve_require(&mut self, arg: &Expr) -> Option<usize> {
        let path = self.instance_path(arg)?;
        self.units.iter().position(|u| u.path == path)
    }

    /// An expression that names an Instance by its path in the place:
    /// `script.Parent.Coins`, `game:GetService("ReplicatedStorage").Shared`,
    /// `ReplicatedStorage:WaitForChild("Shared")`.
    pub fn instance_path(&self, e: &Expr) -> Option<Vec<String>> {
        match &e.kind {
            ExprKind::Paren(x) => self.instance_path(x),
            ExprKind::Cast(x, _) => self.instance_path(x),
            ExprKind::Name(n) => match self.lookup(n) {
                Some(v) => {
                    // A local holding a path.
                    let var = &self.t.vars[v];
                    let def = self.var_def(var.unit, v)?;
                    self.instance_path(def)
                }
                None if n == "script" => Some(self.units[self.unit].path.clone()),
                None if n == "workspace" => Some(vec!["Workspace".into()]),
                None if n == "game" => Some(Vec::new()),
                None => None,
            },
            ExprKind::Field(obj, name) => {
                let mut p = self.instance_path(obj)?;
                if name == "Parent" {
                    p.pop()?;
                } else {
                    p.push(name.clone());
                }
                Some(p)
            }
            ExprKind::Index(obj, k) => {
                let mut p = self.instance_path(obj)?;
                if let ExprKind::Str(s) = &k.kind {
                    p.push(String::from_utf8_lossy(s).into_owned());
                    return Some(p);
                }
                None
            }
            ExprKind::Method(obj, m, args) => {
                let mut p = self.instance_path(obj)?;
                let arg = match args.first().map(|a| &a.kind) {
                    Some(ExprKind::Str(s)) => String::from_utf8_lossy(s).into_owned(),
                    _ => return None,
                };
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

    /// The value a `local` that is never set again was given.
    fn var_def(&self, unit: usize, v: usize) -> Option<&Expr> {
        let var = &self.t.vars[v];
        if var.sets > 0 {
            return None;
        }
        find_local_value(&self.units[unit].chunk.body, &self.t.binding_var, v)
    }
}

impl Types {
    /// The unit whose value a node holds, through a `require`.
    fn requires_of_node(&self, n: N) -> Option<usize> {
        self.unit_value.iter().position(|v| {
            v.is_some_and(|u| self.nodes[u].out.iter().any(|(m, _)| *m == n) || u == n)
        })
    }
}

fn find_local_value<'a>(b: &'a Block, bv: &HashMap<u32, usize>, v: usize) -> Option<&'a Expr> {
    for s in &b.stmts {
        if let StmtKind::Local { names, values, .. } = &s.kind {
            for (i, n) in names.iter().enumerate() {
                if bv.get(&n.id) == Some(&v) {
                    return values.get(i);
                }
            }
        }
    }
    None
}

/// The block ends in `return`, `break`, `continue` or `error(...)`.
pub fn ends_early(b: &Block) -> bool {
    match b.stmts.last().map(|s| &s.kind) {
        Some(StmtKind::Return(_) | StmtKind::Break | StmtKind::Continue) => true,
        Some(StmtKind::Call(e)) => {
            matches!(&e.kind, ExprKind::Call(f, _) if matches!(&f.kind, ExprKind::Name(n) if n == "error"))
        }
        Some(StmtKind::If {
            arms,
            otherwise: Some(o),
        }) => arms.iter().all(|(_, b)| ends_early(b)) && ends_early(o),
        _ => false,
    }
}

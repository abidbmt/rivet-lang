//! The Luau writer: typed program to Luau text, and the line map beside it.
//!
//! The Luau is laid out for speed, not to look like the Rivet: an optimization
//! may move, merge or drop lines. The line map is what keeps errors pointing at
//! the Rivet line (hard limit 1 in plan.md).
//!
//! Rivet is made of expressions where Luau has statements: an `if` gives a
//! value, `x ?? return` leaves a function, an Instance is made with its
//! properties in one expression. Such an expression is written as statements
//! before the line that uses it, with its value in a local. Anything that
//! line works out before it, and that the statements could change, is put in
//! a local first, so everything still runs in the order written.

use std::collections::HashSet;
use std::fmt::Write as _;

use crate::linemap::LineMap;
use crate::source::SourceFile;
use crate::typed::*;
use crate::types::{NEVER, Ty};

pub struct Luau {
    pub text: String,
    pub map: LineMap,
    /// It uses Roblox, so it runs only there, not on Luau's command line.
    pub roblox: bool,
}

/// Luau's reserved words, which no Luau local may be named.
const LUAU_KEYWORDS: &[&str] = &[
    "and", "break", "continue", "do", "else", "elseif", "end", "false", "for", "function", "if",
    "in", "local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while",
];

/// Globals the written Luau may name besides the ones the program reads. A
/// Rivet name that matches one is renamed, so the global is never hidden.
const LUAU_GLOBALS_USED: &[&str] = &[
    "print",
    "error",
    "require",
    "game",
    "script",
    "math",
    "string",
    "table",
    "task",
    "Instance",
    "Enum",
    "workspace",
    "typeof",
];

pub fn write(program: &Program, file: &SourceFile, header: &str) -> Luau {
    let reserved = reserved_names(program);
    let fn_names: Vec<String> = program
        .fns
        .iter()
        .map(|f| free_name(&f.name, &reserved, &HashSet::new()))
        .collect();
    // A local never takes a function's name: the functions are named at the
    // top, and a local of the same name would hide one.
    let mut for_locals = reserved.clone();
    for_locals.extend(fn_names.iter().cloned());
    let names = local_names(program, &for_locals);
    let mut w = Writer {
        p: program,
        names,
        fn_names,
        file,
        text: String::new(),
        map: LineMap::new(&file.name),
        indent: 0,
        temps: 0,
        at: 0,
    };
    w.line(header);
    let services = services(program);
    for s in &services {
        w.line(&format!("local {s} = game:GetService(\"{s}\")"));
    }
    let top_fns: Vec<String> = program
        .body
        .stmts
        .iter()
        .filter_map(|s| match s {
            TStmt::Fn { f, .. } => Some(w.fn_names[*f as usize].clone()),
            _ => None,
        })
        .collect();
    if !top_fns.is_empty() {
        // Named first, so the file's functions can call each other in any order.
        w.line(&format!("local {}", top_fns.join(", ")));
    }
    w.block(&program.body, &Tail::Discard);
    // A ModuleScript must give exactly one value.
    w.at = 0;
    w.line("return nil");
    Luau {
        text: w.text,
        map: w.map,
        roblox: uses_roblox(program),
    }
}

/// Whether the program needs Roblox to run: an Instance, a service, an
/// event, a Roblox global, data type or enum.
fn uses_roblox(p: &Program) -> bool {
    const LUAU_LIBRARIES: &[&str] = &[
        "math",
        "string",
        "table",
        "bit32",
        "utf8",
        "os",
        "coroutine",
        "buffer",
        "vector",
    ];
    p.exprs.iter().any(|e| match &e.kind {
        TExprKind::Service(_)
        | TExprKind::NewInstance(..)
        | TExprKind::EnumItem(..)
        | TExprKind::Method(..)
        | TExprKind::AsClass(..) => true,
        TExprKind::Global(path) | TExprKind::Static(path, _) => {
            !LUAU_LIBRARIES.contains(&path.split('.').next().unwrap())
        }
        _ => false,
    }) || has_roblox_stmt(&p.body)
        || p.fns.iter().any(|f| has_roblox_stmt(&f.body))
}

fn has_roblox_stmt(b: &Block) -> bool {
    b.stmts.iter().any(|s| match s {
        TStmt::On { .. } | TStmt::After { .. } => true,
        TStmt::While { body, .. } | TStmt::Range { body, .. } | TStmt::Each { body, .. } => {
            has_roblox_stmt(body)
        }
        _ => false,
    })
}

/// Every name a Rivet local must not take in the Luau: keywords, and the
/// globals the written Luau reads.
fn reserved_names(p: &Program) -> HashSet<String> {
    let mut r: HashSet<String> = LUAU_KEYWORDS
        .iter()
        .chain(LUAU_GLOBALS_USED)
        .map(|s| s.to_string())
        .collect();
    for e in &p.exprs {
        match &e.kind {
            TExprKind::Global(path) | TExprKind::Static(path, _) => {
                r.insert(path.split('.').next().unwrap().to_string());
            }
            TExprKind::Service(s) => {
                r.insert(s.clone());
            }
            _ => {}
        }
    }
    r
}

/// `name`, or `name_`, `name__`... until it is neither reserved nor another
/// Rivet name, nor the shape of a temporary.
fn free_name(name: &str, reserved: &HashSet<String>, rivet: &HashSet<&str>) -> String {
    let is_temp =
        |n: &str| n.len() > 1 && n.starts_with('_') && n[1..].bytes().all(|b| b.is_ascii_digit());
    if !reserved.contains(name) && !is_temp(name) {
        return name.to_string();
    }
    let mut n = format!("{name}_");
    while reserved.contains(&n) || rivet.contains(n.as_str()) {
        n.push('_');
    }
    n
}

fn local_names(p: &Program, reserved: &HashSet<String>) -> Vec<String> {
    let rivet: HashSet<&str> = p
        .locals
        .iter()
        .map(|l| l.name.as_str())
        .chain(p.fns.iter().map(|f| f.name.as_str()))
        .collect();
    p.locals
        .iter()
        .map(|l| {
            if l.name == "_" {
                "_".to_string()
            } else {
                free_name(&l.name, reserved, &rivet)
            }
        })
        .collect()
}

/// The services the program uses, in the order of first use.
fn services(p: &Program) -> Vec<String> {
    let mut seen = Vec::new();
    for e in &p.exprs {
        if let TExprKind::Service(s) = &e.kind
            && !seen.contains(s)
        {
            seen.push(s.clone());
        }
    }
    seen
}

/// What a block's last value is for.
enum Tail {
    /// Nothing: it runs for its effects.
    Discard,
    /// `return` it.
    Return,
    /// Put it in this local.
    Assign(String),
}

/// Luau's operator levels, loosest first.
const P_OR: u8 = 1;
const P_AND: u8 = 2;
const P_CMP: u8 = 3;
const P_CONCAT: u8 = 4;
const P_ADD: u8 = 5;
const P_MUL: u8 = 6;
const P_UNARY: u8 = 7;
const P_POW: u8 = 8;
const P_ATOM: u8 = 9;

fn op_info(op: BinOp) -> (&'static str, u8) {
    match op {
        BinOp::Or => ("or", P_OR),
        BinOp::And => ("and", P_AND),
        BinOp::Eq => ("==", P_CMP),
        BinOp::Ne => ("~=", P_CMP),
        BinOp::Lt => ("<", P_CMP),
        BinOp::Le => ("<=", P_CMP),
        BinOp::Gt => (">", P_CMP),
        BinOp::Ge => (">=", P_CMP),
        BinOp::Join => ("..", P_CONCAT),
        BinOp::Add => ("+", P_ADD),
        BinOp::Sub => ("-", P_ADD),
        BinOp::Mul => ("*", P_MUL),
        BinOp::Div => ("/", P_MUL),
        BinOp::FloorDiv => ("//", P_MUL),
        BinOp::Mod => ("%", P_MUL),
        BinOp::Pow => ("^", P_POW),
    }
}

/// A Luau expression and how tightly it binds.
struct Val {
    text: String,
    prec: u8,
}

impl Val {
    fn atom(text: String) -> Val {
        Val { text, prec: P_ATOM }
    }

    /// The text, in parentheses if it binds looser than `min`.
    fn at(self, min: u8) -> String {
        if self.prec < min {
            format!("({})", self.text)
        } else {
            self.text
        }
    }
}

struct Writer<'a> {
    p: &'a Program,
    names: Vec<String>,
    fn_names: Vec<String>,
    file: &'a SourceFile,
    text: String,
    map: LineMap,
    indent: usize,
    temps: u32,
    /// The Rivet line the lines being written come from.
    at: u32,
}

impl Writer<'_> {
    fn line(&mut self, text: &str) {
        for _ in 0..self.indent {
            self.text.push('\t');
        }
        self.text.push_str(text);
        self.text.push('\n');
        self.map.push(self.at);
    }

    fn rivet_line(&self, e: TExprId) -> u32 {
        self.file.line(self.p.expr(e).span.start)
    }

    fn temp(&mut self) -> String {
        self.temps += 1;
        format!("_{}", self.temps)
    }

    // ---- What needs statements ----

    /// Whether writing `e` takes statements before the line that uses it.
    fn needs_stmts(&self, e: TExprId) -> bool {
        let x = self.p.expr(e);
        match &x.kind {
            TExprKind::NewInstance(..)
            | TExprKind::Return(_)
            | TExprKind::Break
            | TExprKind::Continue => true,
            TExprKind::If { cond, then, els } => {
                self.needs_stmts(*cond)
                    || !self.simple_branch(then)
                    || !els.as_ref().is_some_and(|b| self.simple_branch(b))
            }
            TExprKind::Coalesce(..) if self.or_form(e) => false,
            TExprKind::Coalesce(a, b) => {
                !self.stable(*a)
                    || self.needs_stmts(*b)
                    || self.p.expr(*b).ty == NEVER
                    || self.needs_stmts(*a)
            }
            TExprKind::AsClass(v, _) => !self.stable(*v),
            TExprKind::Binary(BinOp::And | BinOp::Or, a, b) => {
                self.needs_stmts(*a) || self.needs_stmts(*b)
            }
            _ => self.p.children(e).into_iter().any(|c| self.needs_stmts(c)),
        }
    }

    /// A branch that is one value and nothing else, which a Luau
    /// `if ... then ... else` expression can hold.
    fn simple_branch(&self, b: &Block) -> bool {
        b.stmts.is_empty()
            && b.tail
                .is_some_and(|t| !self.needs_stmts(t) && self.p.expr(t).ty != NEVER)
    }

    /// `x = x + v` that Luau's `x += v` writes exactly, as the operator and
    /// `v`. Luau reads a field's value before `v`, as Rivet does, and a
    /// local's after it, so a local's `v` must not be able to change it.
    fn compound(&self, place: &Place, value: TExprId) -> Option<(&'static str, TExprId)> {
        let TExprKind::Binary(op, current, rhs) = &self.p.expr(value).kind else {
            return None;
        };
        let op = match op {
            BinOp::Add => "+",
            BinOp::Sub => "-",
            BinOp::Mul => "*",
            BinOp::Div => "/",
            BinOp::FloorDiv => "//",
            BinOp::Mod => "%",
            BinOp::Pow => "^",
            BinOp::Join => "..",
            _ => return None,
        };
        if self.needs_stmts(*rhs) {
            return None;
        }
        let same = match (place, &self.p.expr(*current).kind) {
            (Place::Local(l), TExprKind::Local(m)) => l == m && !self.p.has_effects(*rhs),
            (Place::Field(o, f), TExprKind::Field(p, g)) => o == p && f == g,
            _ => false,
        };
        same.then_some((op, *rhs))
    }

    fn place_name(&self, place: &Place) -> String {
        match place {
            Place::Local(l) => self.names[*l as usize].clone(),
            _ => unreachable!("only a local has a name"),
        }
    }

    /// `a ?? b` that Luau's `a or b` writes exactly: `a` can never be
    /// `false`, and neither side takes statements.
    fn or_form(&self, e: TExprId) -> bool {
        let TExprKind::Coalesce(a, b) = &self.p.expr(e).kind else {
            return false;
        };
        let inner = self.p.types.strip_optional(self.p.expr(*a).ty);
        let may_be_false = matches!(
            self.p.types.get(inner),
            Ty::Bool | Ty::Any | Ty::Error | Ty::Never | Ty::Unit
        );
        !may_be_false
            && !self.needs_stmts(*a)
            && !self.needs_stmts(*b)
            && self.p.expr(*b).ty != NEVER
    }

    /// An expression whose value statements written before it cannot change,
    /// and which is cheap to read twice.
    fn stable(&self, e: TExprId) -> bool {
        match &self.p.expr(e).kind {
            TExprKind::Number(_)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::Nil
            | TExprKind::Fn(_)
            | TExprKind::Service(_)
            | TExprKind::EnumItem(..) => true,
            TExprKind::Global(g) => !g.contains('.') || g.starts_with("math."),
            TExprKind::Local(l) => !self.p.locals[*l as usize].mutable,
            _ => false,
        }
    }

    /// Writes several values that run in order. If a later one needs
    /// statements, the earlier ones go into locals first.
    fn values(&mut self, es: &[TExprId]) -> Vec<Val> {
        let last = es.iter().rposition(|&e| self.needs_stmts(e));
        let mut out = Vec::new();
        for (i, &e) in es.iter().enumerate() {
            let v = self.value(e);
            if last.is_some_and(|l| i < l) && !self.stable(e) {
                let t = self.temp();
                self.line(&format!("local {t} = {}", v.text));
                out.push(Val::atom(t));
            } else {
                out.push(v);
            }
        }
        out
    }

    // ---- Blocks and statements ----

    fn block(&mut self, b: &Block, tail: &Tail) {
        let n = b.stmts.len();
        for (i, s) in b.stmts.iter().enumerate() {
            let last = i + 1 == n && b.tail.is_none();
            self.stmt(s, last);
        }
        if let Some(t) = b.tail {
            self.tail(t, tail);
        }
    }

    /// The last value of a block, put where `tail` says.
    fn tail(&mut self, e: TExprId, tail: &Tail) {
        let saved = self.at;
        self.at = self.rivet_line(e);
        let x = self.p.expr(e);
        if x.ty == NEVER {
            self.jump_or_value(e, true);
        } else if let TExprKind::If { cond, then, els } = &x.kind
            && (self.needs_stmts(e) || !matches!(tail, Tail::Return))
        {
            self.if_stmt(*cond, then, els.as_ref(), tail);
        } else {
            match tail {
                Tail::Discard => self.expr_stmt(e, true),
                Tail::Return => {
                    let v = self.value(e);
                    self.line(&format!("return {}", v.text));
                }
                Tail::Assign(name) => {
                    let v = self.value(e);
                    self.line(&format!("{name} = {}", v.text));
                }
            }
        }
        self.at = saved;
    }

    fn stmt(&mut self, s: &TStmt, last: bool) {
        self.at = self.file.line(s.span().start);
        match s {
            TStmt::Let { local, value, .. } => self.let_(*local, *value),
            TStmt::Expr { expr, .. } => self.expr_stmt(*expr, last),
            TStmt::Assign { place, value, .. } => {
                if let Some((op, rhs)) = self.compound(place, *value) {
                    let target = match place {
                        Place::Field(o, f) => {
                            format!("{}{}", self.value(*o).at(P_ATOM), field_access(f))
                        }
                        _ => self.place_name(place),
                    };
                    let v = self.value(rhs);
                    self.line(&format!("{target} {op}= {}", v.text));
                    return;
                }
                let (target, v) = match place {
                    Place::Local(l) => (self.names[*l as usize].clone(), self.value(*value)),
                    Place::Field(o, f) => {
                        let mut vs = self.values(&[*o, *value]);
                        let v = vs.pop().unwrap();
                        let o = vs.pop().unwrap();
                        (format!("{}{}", o.at(P_ATOM), field_access(f)), v)
                    }
                    Place::Index(o, k) => {
                        let mut vs = self.values(&[*o, *k, *value]);
                        let v = vs.pop().unwrap();
                        let k = vs.pop().unwrap();
                        let o = vs.pop().unwrap();
                        (format!("{}[{}]", o.at(P_ATOM), k.text), v)
                    }
                };
                self.line(&format!("{target} = {}", v.text));
            }
            TStmt::While { cond, body, .. } => {
                if self.needs_stmts(*cond) {
                    self.line("while true do");
                    self.indent += 1;
                    let c = self.value(*cond);
                    self.line(&format!("if not {} then break end", c.at(P_UNARY)));
                } else {
                    let c = self.value(*cond);
                    self.line(&format!("while {} do", c.text));
                    self.indent += 1;
                }
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end");
            }
            TStmt::Range {
                var,
                from,
                to,
                body,
                ..
            } => {
                let vs = self.values(&[*from, *to]);
                let name = var.map_or("_".to_string(), |l| self.names[l as usize].clone());
                self.line(&format!("for {name} = {}, {} do", vs[0].text, vs[1].text));
                self.indent += 1;
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end");
            }
            TStmt::Each {
                var, list, body, ..
            } => {
                let l = self.value(*list);
                let name = var.map_or("_".to_string(), |v| self.names[v as usize].clone());
                self.line(&format!("for _, {name} in {} do", l.text));
                self.indent += 1;
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end");
            }
            TStmt::Fn { f, .. } => {
                let func = &self.p.fns[*f as usize];
                let params: Vec<&str> = func
                    .params
                    .iter()
                    .map(|&l| self.names[l as usize].as_str())
                    .collect();
                let head = format!(
                    "function {}({})",
                    self.fn_names[*f as usize],
                    params.join(", ")
                );
                self.line(&head);
                self.indent += 1;
                let tail = if func.ret == crate::types::UNIT {
                    Tail::Discard
                } else {
                    Tail::Return
                };
                self.block(&func.body, &tail);
                self.indent -= 1;
                self.line("end");
            }
            TStmt::On {
                signal,
                params,
                body,
                ..
            } => {
                let s = self.value(*signal);
                let params: Vec<&str> = params
                    .iter()
                    .map(|&l| self.names[l as usize].as_str())
                    .collect();
                let head = format!("{}:Connect(function({})", s.at(P_ATOM), params.join(", "));
                self.line(&head);
                self.indent += 1;
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end)");
            }
            TStmt::After { delay, body, .. } => {
                let d = self.value(*delay);
                self.line(&format!("task.delay({}, function()", d.text));
                self.indent += 1;
                self.block(body, &Tail::Discard);
                self.indent -= 1;
                self.line("end)");
            }
        }
    }

    fn let_(&mut self, local: LocalId, value: TExprId) {
        let name = self.names[local as usize].clone();
        if self.mentions(value, &name, local) {
            // The value reads an outer local of the same Luau name, which the
            // new local would hide while its value is worked out.
            let v = self.value(value);
            self.line(&format!("local {name} = {}", v.text));
        } else {
            self.bind(&name, value, true);
        }
    }

    /// Whether `e` reads a local other than `own` whose Luau name is `name`.
    fn mentions(&self, e: TExprId, name: &str, own: LocalId) -> bool {
        let mut found = false;
        self.p.each_expr(e, &mut |x| {
            if let TExprKind::Local(l) = self.p.expr(x).kind
                && l != own
                && self.names[l as usize] == name
            {
                found = true;
            }
        });
        found
    }

    /// Puts `value` in the local `name`, declaring it first if `declare`.
    /// Values that take statements are written straight into the local.
    fn bind(&mut self, name: &str, value: TExprId, declare: bool) {
        let lhs = if declare {
            format!("local {name}")
        } else {
            name.to_string()
        };
        let x = self.p.expr(value);
        match &x.kind {
            TExprKind::NewInstance(class, props) => self.new_instance(&lhs, name, class, props),
            TExprKind::Coalesce(a, b) if !self.or_form(value) => {
                let b = *b;
                self.bind(name, *a, declare);
                self.line(&format!("if {name} == nil then"));
                self.indent += 1;
                self.tail(b, &Tail::Assign(name.to_string()));
                self.indent -= 1;
                self.line("end");
            }
            TExprKind::AsClass(v, class) => {
                let optional = self.p.types.is_optional(self.p.expr(*v).ty);
                let class = class.clone();
                self.bind(name, *v, declare);
                let test = if optional {
                    format!("if {name} ~= nil and not {name}:IsA(\"{class}\") then")
                } else {
                    format!("if not {name}:IsA(\"{class}\") then")
                };
                self.line(&test);
                self.indent += 1;
                self.line(&format!("{name} = nil"));
                self.indent -= 1;
                self.line("end");
            }
            TExprKind::If { cond, then, els } if self.needs_stmts(value) => {
                if declare {
                    self.line(&lhs);
                }
                self.if_stmt(*cond, then, els.as_ref(), &Tail::Assign(name.to_string()));
            }
            _ => {
                let v = self.value(value);
                self.line(&format!("{lhs} = {}", v.text));
            }
        }
    }

    /// `Instance.new`, then each property in the order written, `Parent` last.
    fn new_instance(&mut self, decl: &str, name: &str, class: &str, props: &[(String, TExprId)]) {
        self.line(&format!("{decl} = Instance.new(\"{class}\")"));
        let saved = self.at;
        let mut parent = None;
        for (prop, v) in props {
            if prop == "Parent" {
                parent = Some(*v);
                continue;
            }
            self.at = self.rivet_line(*v);
            let val = self.value(*v);
            self.line(&format!("{name}{} = {}", field_access(prop), val.text));
        }
        if let Some(v) = parent {
            self.at = self.rivet_line(v);
            let val = self.value(v);
            self.line(&format!("{name}.Parent = {}", val.text));
        }
        self.at = saved;
    }

    /// An expression on its own line, run for what it does.
    fn expr_stmt(&mut self, e: TExprId, last: bool) {
        let x = self.p.expr(e);
        match &x.kind {
            TExprKind::Return(_) | TExprKind::Break | TExprKind::Continue => {
                self.jump_or_value(e, last);
            }
            TExprKind::If { cond, then, els } => {
                self.if_stmt(*cond, then, els.as_ref(), &Tail::Discard)
            }
            TExprKind::NewInstance(class, props) => {
                self.line("do");
                self.indent += 1;
                let t = self.temp();
                self.new_instance(&format!("local {t}"), &t, class, props);
                self.indent -= 1;
                self.line("end");
            }
            TExprKind::Coalesce(a, b) => {
                let a = *a;
                let b = *b;
                let v = if self.stable(a) {
                    self.value(a)
                } else {
                    let t = self.temp();
                    let v = self.value(a);
                    self.line(&format!("local {t} = {}", v.text));
                    Val::atom(t)
                };
                self.line(&format!("if {} == nil then", v.at(P_CMP + 1)));
                self.indent += 1;
                self.tail(b, &Tail::Discard);
                self.indent -= 1;
                self.line("end");
            }
            TExprKind::Remove(m, k) => {
                let vs = self.values(&[*m, *k]);
                self.line(&format!("{}[{}] = nil", vs[0].text, vs[1].text));
            }
            TExprKind::Call(..)
            | TExprKind::Method(..)
            | TExprKind::Static(..)
            | TExprKind::Builtin(..) => {
                let v = self.value(e);
                self.line(&v.text);
            }
            _ => {
                // A value nothing reads: only its effects are kept.
                let mut parts = Vec::new();
                for c in self.p.children(e) {
                    if self.p.has_effects(c) {
                        parts.push(c);
                    }
                }
                for c in parts {
                    self.expr_stmt(c, false);
                }
            }
        }
    }

    /// `return`, `break` or `continue`. Luau wants each last in its block,
    /// so one that is not gets a `do ... end` of its own.
    fn jump_or_value(&mut self, e: TExprId, last: bool) {
        let text = match &self.p.expr(e).kind {
            TExprKind::Return(None) => "return".to_string(),
            TExprKind::Return(Some(v)) => {
                let v = self.value(*v);
                format!("return {}", v.text)
            }
            TExprKind::Break => "break".to_string(),
            TExprKind::Continue => "continue".to_string(),
            _ => {
                // Something that never gives a value, such as `x ?? return`.
                self.expr_stmt(e, last);
                return;
            }
        };
        if last {
            self.line(&text);
        } else {
            self.line(&format!("do {text} end"));
        }
    }

    fn if_stmt(&mut self, cond: TExprId, then: &Block, els: Option<&Block>, tail: &Tail) {
        let c = self.value(cond);
        self.line(&format!("if {} then", c.text));
        self.if_rest(then, els, tail);
    }

    fn if_rest(&mut self, then: &Block, els: Option<&Block>, tail: &Tail) {
        self.indent += 1;
        self.block(then, tail);
        self.indent -= 1;
        match els {
            None => self.line("end"),
            Some(b) => {
                // `else if` becomes `elseif` when the condition needs nothing first.
                if b.stmts.is_empty()
                    && let Some(t) = b.tail
                    && let TExprKind::If {
                        cond,
                        then: then2,
                        els: els2,
                    } = &self.p.expr(t).kind
                    && !self.needs_stmts(*cond)
                {
                    let c = self.value(*cond);
                    self.line(&format!("elseif {} then", c.text));
                    self.if_rest(then2, els2.as_ref(), tail);
                    return;
                }
                self.line("else");
                self.indent += 1;
                self.block(b, tail);
                self.indent -= 1;
                self.line("end");
            }
        }
    }

    // ---- Expressions ----

    /// Writes `e` as a Luau expression, writing first any statements it needs.
    fn value(&mut self, e: TExprId) -> Val {
        let x = self.p.expr(e);
        match &x.kind {
            TExprKind::Number(n) => {
                let s = number(*n);
                if s.starts_with('-') {
                    Val {
                        text: s,
                        prec: P_UNARY,
                    }
                } else {
                    Val::atom(s)
                }
            }
            TExprKind::String(s) => {
                let mut out = String::new();
                string(&mut out, s);
                Val::atom(out)
            }
            TExprKind::Bool(b) => Val::atom(b.to_string()),
            TExprKind::Nil => Val::atom("nil".into()),
            TExprKind::Local(l) => Val::atom(self.names[*l as usize].clone()),
            TExprKind::Fn(f) => Val::atom(self.fn_names[*f as usize].clone()),
            TExprKind::Global(g) | TExprKind::Service(g) => Val::atom(g.clone()),
            TExprKind::EnumItem(en, item) => Val::atom(format!("Enum.{en}.{item}")),
            TExprKind::NewMap => Val::atom("{}".into()),
            TExprKind::Binary(op @ (BinOp::And | BinOp::Or), a, b) if self.needs_stmts(*b) => {
                // `b` runs only when `a` lets it.
                let (op, a, b) = (*op, *a, *b);
                let t = self.temp();
                let av = self.value(a);
                self.line(&format!("local {t} = {}", av.text));
                let test = if op == BinOp::And {
                    t.clone()
                } else {
                    format!("not {t}")
                };
                self.line(&format!("if {test} then"));
                self.indent += 1;
                self.tail(b, &Tail::Assign(t.clone()));
                self.indent -= 1;
                self.line("end");
                Val::atom(t)
            }
            TExprKind::Binary(op, a, b) => {
                let (sym, prec) = op_info(*op);
                let vs = self.values(&[*a, *b]);
                let mut vs = vs.into_iter();
                let (va, vb) = (vs.next().unwrap(), vs.next().unwrap());
                // Left-associative, but for `..` and `^`, which Luau reads from
                // the right: then the left side needs the parentheses.
                let (la, lb) = match op {
                    BinOp::Pow => (prec + 1, prec),
                    // Joining strings gives the same text either way round.
                    BinOp::Join => (prec, prec),
                    _ => (prec, prec + 1),
                };
                Val {
                    text: format!("{} {sym} {}", va.at(la), vb.at(lb)),
                    prec,
                }
            }
            TExprKind::Not(a) => {
                let v = self.value(*a);
                Val {
                    text: format!("not {}", v.at(P_UNARY)),
                    prec: P_UNARY,
                }
            }
            TExprKind::Neg(a) => {
                let inner = self.value(*a).at(P_UNARY);
                // `--` starts a comment in Luau.
                let text = if inner.starts_with('-') {
                    format!("- {inner}")
                } else {
                    format!("-{inner}")
                };
                Val {
                    text,
                    prec: P_UNARY,
                }
            }
            TExprKind::Call(f, args) => {
                let mut all = vec![*f];
                all.extend(args);
                let vs = self.values(&all);
                let mut it = vs.into_iter();
                let f = it.next().unwrap().at(P_ATOM);
                let args: Vec<String> = it.map(|v| v.text).collect();
                Val::atom(format!("{f}({})", args.join(", ")))
            }
            TExprKind::Method(o, name, args) => {
                let mut all = vec![*o];
                all.extend(args);
                let vs = self.values(&all);
                let mut it = vs.into_iter();
                let o = it.next().unwrap().at(P_ATOM);
                let args: Vec<String> = it.map(|v| v.text).collect();
                Val::atom(format!("{o}:{name}({})", args.join(", ")))
            }
            TExprKind::Static(path, args) => {
                let vs = self.values(args);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("{path}({})", args.join(", ")))
            }
            TExprKind::Builtin(b, args) => {
                let vs = self.values(args);
                let args: Vec<String> = vs.into_iter().map(|v| v.text).collect();
                Val::atom(format!("{}({})", b.name(), args.join(", ")))
            }
            TExprKind::Field(o, f) => {
                let o = self.value(*o).at(P_ATOM);
                Val::atom(format!("{o}{}", field_access(f)))
            }
            TExprKind::Index(o, k) => {
                let vs = self.values(&[*o, *k]);
                Val::atom(format!("{}[{}]", vs[0].text.clone(), vs[1].text))
            }
            TExprKind::Remove(..) => {
                self.expr_stmt(e, false);
                Val::atom("nil".into())
            }
            TExprKind::NewStruct(_, fields) => {
                let es: Vec<TExprId> = fields.iter().map(|(_, v)| *v).collect();
                let vs = self.values(&es);
                let parts: Vec<String> = fields
                    .iter()
                    .zip(vs)
                    .map(|((n, _), v)| {
                        if is_luau_name(n) {
                            format!("{n} = {}", v.text)
                        } else {
                            format!("[\"{n}\"] = {}", v.text)
                        }
                    })
                    .collect();
                Val::atom(format!("{{{}}}", parts.join(", ")))
            }
            TExprKind::NewInstance(class, props) => {
                let t = self.temp();
                self.new_instance(&format!("local {t}"), &t, class, props);
                Val::atom(t)
            }
            TExprKind::If { cond, then, els } => {
                if self.needs_stmts(e) {
                    let t = self.temp();
                    self.line(&format!("local {t}"));
                    self.if_stmt(*cond, then, els.as_ref(), &Tail::Assign(t.clone()));
                    Val::atom(t)
                } else {
                    let c = self.value(*cond);
                    let a = self.value(then.tail.unwrap());
                    let b = self.value(els.as_ref().unwrap().tail.unwrap());
                    Val {
                        text: format!("if {} then {} else {}", c.text, a.text, b.text),
                        prec: 0,
                    }
                }
            }
            TExprKind::Coalesce(a, b) if self.or_form(e) => {
                let (a, b) = (*a, *b);
                let a = self.value(a).at(P_OR);
                let b = self.value(b).at(P_OR + 1);
                Val {
                    text: format!("{a} or {b}"),
                    prec: P_OR,
                }
            }
            TExprKind::Coalesce(a, b) => {
                if self.needs_stmts(e) {
                    let (a, b) = (*a, *b);
                    let t = self.temp();
                    let av = self.value(a);
                    self.line(&format!("local {t} = {}", av.text));
                    self.line(&format!("if {t} == nil then"));
                    self.indent += 1;
                    self.tail(b, &Tail::Assign(t.clone()));
                    self.indent -= 1;
                    self.line("end");
                    Val::atom(t)
                } else {
                    let a = self.value(*a).text;
                    let b = self.value(*b).text;
                    Val {
                        text: format!("if {a} ~= nil then {a} else {b}"),
                        prec: 0,
                    }
                }
            }
            TExprKind::AsClass(v, class) => {
                let operand_optional = self.p.types.is_optional(self.p.expr(*v).ty);
                if self.needs_stmts(e) {
                    let t = self.temp();
                    let vv = self.value(*v);
                    self.line(&format!("local {t} = {}", vv.text));
                    let test = if operand_optional {
                        format!("if {t} ~= nil and not {t}:IsA(\"{class}\") then {t} = nil end")
                    } else {
                        format!("if not {t}:IsA(\"{class}\") then {t} = nil end")
                    };
                    self.line(&test);
                    Val::atom(t)
                } else {
                    let v = self.value(*v).text;
                    let test = if operand_optional {
                        format!("{v} ~= nil and {v}:IsA(\"{class}\")")
                    } else {
                        format!("{v}:IsA(\"{class}\")")
                    };
                    Val {
                        text: format!("if {test} then {v} else nil"),
                        prec: 0,
                    }
                }
            }
            TExprKind::Return(_) | TExprKind::Break | TExprKind::Continue => {
                self.jump_or_value(e, false);
                Val::atom("nil".into())
            }
            TExprKind::Error => unreachable!("the checker lets no mistake through"),
        }
    }
}

/// `.name`, or `["name"]` where the name is a Luau keyword.
fn field_access(name: &str) -> String {
    if is_luau_name(name) {
        format!(".{name}")
    } else {
        format!("[\"{name}\"]")
    }
}

fn is_luau_name(name: &str) -> bool {
    !LUAU_KEYWORDS.contains(&name)
}

/// A number as Luau source that reads back to the same bits. Only finite
/// numbers reach here: the parser reads none other, and the optimizer folds
/// to none other.
pub fn number(n: f64) -> String {
    debug_assert!(n.is_finite());
    if n == n.trunc() && n.abs() < 1e21 {
        // Whole: all its digits, and `-0` keeps its sign.
        if n == 0.0 && n.is_sign_negative() {
            return "-0".into();
        }
        return format!("{n:.0}");
    }
    let s = format!("{n:?}");
    match s.strip_suffix(".0") {
        Some(whole) => whole.to_string(),
        None => s,
    }
}

fn string(out: &mut String, s: &str) {
    out.push('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 || c as u32 == 0x7f => {
                let _ = write!(out, "\\{:03}", c as u32);
            }
            c => out.push(c),
        }
    }
    out.push('"');
}

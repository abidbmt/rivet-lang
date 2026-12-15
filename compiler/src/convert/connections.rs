//! Luau's list of connections, Rivet's `Lifetime`. A `local conns = {}`
//! whose every use is `table.insert(conns, signal:Connect(f))`, a `return
//! conns`, or a loop that disconnects each, `for _, c in conns do
//! c:Disconnect() end`, is one: each handler is `on signal until conns`, and
//! the loop `conns.end()`. A `return {}` of the function that gives one back
//! is an empty one, `Lifetime()`.

use std::collections::HashSet;

use super::luau::{Block, Expr, ExprKind, Func, Stmt, StmtKind};
use super::write::{for_each_child_block, for_each_expr, for_each_sub};

#[derive(Debug, Default)]
pub struct Lists {
    /// The `local`s that hold one, by their binding's id.
    pub bindings: HashSet<u32>,
    /// Each `{}` that makes one, or is given back where the same function
    /// gives one back, by the table's id.
    pub empty: HashSet<u32>,
}

/// The lists of connections in a file.
pub fn find(body: &Block) -> Lists {
    let mut out = Lists::default();
    in_body(body, false, &mut out);
    out
}

/// The lists made in a function's body, and those of the functions inside
/// it. `func` is false for a file's own body, whose `return` gives the
/// module.
fn in_body(body: &Block, func: bool, out: &mut Lists) {
    let mut returned = false;
    lists_in(body, out, &mut returned);
    if func && returned {
        empties(body, out);
    }
    for f in funcs_in(body) {
        in_body(&f.body, true, out);
    }
}

/// The lists made in `b` and the blocks inside it, not in its functions;
/// `returned` says whether this function gives one back.
fn lists_in(b: &Block, out: &mut Lists, returned: &mut bool) {
    for (i, s) in b.stmts.iter().enumerate() {
        if let StmtKind::Local { names, values, .. } = &s.kind
            && let ([name], [value]) = (names.as_slice(), values.as_slice())
            && matches!(&value.kind, ExprKind::Table(fields) if fields.is_empty())
        {
            let mut uses = Uses::default();
            if b.stmts[i + 1..].iter().all(|s| uses.stmt(s, &name.name)) && uses.inserts > 0 {
                out.bindings.insert(name.id);
                out.empty.insert(value.id);
                *returned |= uses.returned;
            }
        }
        for_each_child_block(s, &mut |c| lists_in(c, out, returned));
    }
}

/// Each `return {}` of one value in a function's own blocks.
fn empties(b: &Block, out: &mut Lists) {
    for s in &b.stmts {
        if let StmtKind::Return(vs) = &s.kind
            && let [v] = vs.as_slice()
            && matches!(&v.kind, ExprKind::Table(fields) if fields.is_empty())
        {
            out.empty.insert(v.id);
        }
        for_each_child_block(s, &mut |c| empties(c, out));
    }
}

/// The functions a block makes, not those inside them.
fn funcs_in(b: &Block) -> Vec<&Func> {
    fn ex<'b>(e: &'b Expr, out: &mut Vec<&'b Func>) {
        if let ExprKind::Function(f) = &e.kind {
            out.push(f);
            return;
        }
        for_each_sub(e, &mut |x| ex(x, out));
    }
    fn block<'b>(b: &'b Block, out: &mut Vec<&'b Func>) {
        for s in &b.stmts {
            match &s.kind {
                StmtKind::LocalFunction { func, .. } | StmtKind::Function { func, .. } => {
                    out.push(func)
                }
                _ => {}
            }
            for_each_expr(s, &mut |e| ex(e, out));
            for_each_child_block(s, &mut |c| block(c, out));
        }
    }
    let mut out = Vec::new();
    block(b, &mut out);
    out
}

#[derive(Default)]
struct Uses {
    inserts: usize,
    returned: bool,
}

impl Uses {
    /// Whether every use of `name` in `s` is one a list of connections
    /// has. A name made again by the same name is never one.
    fn stmt(&mut self, s: &Stmt, name: &str) -> bool {
        match &s.kind {
            StmtKind::Call(e) if is_insert(e, name) => {
                let ExprKind::Call(_, args) = &e.kind else {
                    return false;
                };
                let ExprKind::Method(signal, _, f) = &args[1].kind else {
                    return false;
                };
                self.inserts += 1;
                !mentions(signal, name) && self.funcs_ok(f, name)
            }
            StmtKind::Return(vs) if vs.iter().any(|v| is_name(v, name)) => {
                self.returned = true;
                vs.iter().all(|v| is_name(v, name) || self.expr_ok(v, name))
            }
            StmtKind::GenFor { vars, exprs, body } if disconnects(vars, exprs, body, name) => true,
            StmtKind::Local { names, values, .. } => {
                !names.iter().any(|b| b.name == name)
                    && values.iter().all(|v| self.expr_ok(v, name))
            }
            StmtKind::LocalFunction { name: n, func } => n != name && self.func_ok(func, name),
            StmtKind::Function { func, .. } => self.func_ok(func, name),
            StmtKind::NumFor { var, .. } if var.name == name => false,
            StmtKind::GenFor { vars, .. } if vars.iter().any(|b| b.name == name) => false,
            _ => {
                let mut ok = true;
                for_each_expr(s, &mut |e| ok &= self.expr_ok(e, name));
                for_each_child_block(s, &mut |b| {
                    ok &= b.stmts.iter().all(|s| self.stmt(s, name));
                });
                ok
            }
        }
    }

    /// An expression that reads `name` only inside the functions it makes,
    /// and there only as a list of connections.
    fn expr_ok(&mut self, e: &Expr, name: &str) -> bool {
        match &e.kind {
            ExprKind::Name(n) => n != name,
            ExprKind::Function(f) => self.func_ok(f, name),
            _ => {
                let mut ok = true;
                for_each_sub(e, &mut |x| ok &= self.expr_ok(x, name));
                ok
            }
        }
    }

    fn funcs_ok(&mut self, es: &[Expr], name: &str) -> bool {
        es.iter().all(|e| self.expr_ok(e, name))
    }

    fn func_ok(&mut self, f: &Func, name: &str) -> bool {
        !f.params.iter().any(|p| p.name == name) && f.body.stmts.iter().all(|s| self.stmt(s, name))
    }
}

/// `table.insert(name, signal:Connect(f))`, or `:Once(f)`.
fn is_insert(e: &Expr, name: &str) -> bool {
    let ExprKind::Call(f, args) = &e.kind else {
        return false;
    };
    let ExprKind::Field(lib, insert) = &f.kind else {
        return false;
    };
    matches!(&lib.kind, ExprKind::Name(n) if n == "table")
        && insert == "insert"
        && args.len() == 2
        && is_name(&args[0], name)
        && matches!(&args[1].kind, ExprKind::Method(_, m, fs) if (m == "Connect" || m == "Once") && fs.len() == 1)
}

/// `for _, c in name do c:Disconnect() end`, over `ipairs(name)` or
/// `pairs(name)` too.
fn disconnects(vars: &[super::luau::Binding], exprs: &[Expr], body: &Block, name: &str) -> bool {
    let over = match exprs {
        [e] if is_name(e, name) => true,
        [e] => matches!(&e.kind, ExprKind::Call(f, args)
            if matches!(&f.kind, ExprKind::Name(n) if n == "ipairs" || n == "pairs")
                && args.len() == 1
                && is_name(&args[0], name)),
        _ => false,
    };
    let [_, item] = vars else {
        return false;
    };
    over && item.name != name
        && matches!(body.stmts.as_slice(), [Stmt { kind: StmtKind::Call(c), .. }]
            if matches!(&c.kind, ExprKind::Method(o, m, args)
                if m == "Disconnect" && args.is_empty() && is_name(o, &item.name)))
}

fn is_name(e: &Expr, name: &str) -> bool {
    matches!(&e.kind, ExprKind::Name(n) if n == name)
}

/// Whether `e` reads `name` anywhere, in the functions it makes too.
fn mentions(e: &Expr, name: &str) -> bool {
    let mut u = Uses::default();
    !u.expr_ok(e, name)
}

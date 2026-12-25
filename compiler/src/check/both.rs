//! A top-level `let` that each side works out for itself, though a function
//! makes it: `let field = farm()`. The client that reads it runs `farm()`
//! too, and has a field of its own, as it has of a list written out.
//!
//! Only where it comes out the same: nothing it runs reads what one side
//! has, a clock, chance or an Instance (`Alone`), and nothing it runs changes
//! what was there before (`crate::again::SameAgain`). Whatever this can't
//! follow, such as a Luau package, stays the server's.

use super::*;
use crate::again::SameAgain;

/// What working out one value runs.
struct Alone<'a> {
    c: &'a Checker<'a>,
    /// Each top-level name, and whether it is a `let`, with its value.
    tops: &'a HashMap<LocalId, Option<TExprId>>,
    /// Those found to be on both sides so far.
    both: &'a HashSet<LocalId>,
    fns: HashSet<FnId>,
    lets: HashSet<LocalId>,
    /// The function values made on the way, which run only where a function
    /// value is called.
    values: Vec<TExprId>,
    /// Whether one is.
    calls: bool,
    todo: Vec<Todo>,
    /// What it does that one side alone can, where that is short to say.
    why: Option<String>,
}

enum Todo {
    Value(TExprId),
    Fn(FnId),
    Closure(TExprId),
}

impl Alone<'_> {
    /// `Err` where working `value` out needs what one side alone has.
    fn ask(mut self, value: TExprId) -> Result<(), Option<String>> {
        self.todo.push(Todo::Value(value));
        loop {
            while let Some(next) = self.todo.pop() {
                if !self.fine(next) {
                    return Err(self.why);
                }
            }
            if !self.calls || self.values.is_empty() {
                return Ok(());
            }
            for v in std::mem::take(&mut self.values) {
                self.todo.push(match self.c.p.expr(v).kind {
                    TExprKind::Fn(f) => Todo::Fn(f),
                    _ => Todo::Closure(v),
                });
            }
        }
    }

    fn fine(&mut self, next: Todo) -> bool {
        let p = &self.c.p;
        let mut fine = true;
        let mut look = |at: At| {
            let more = match at {
                At::Expr(e) => self.expr(e),
                At::Stmt(s) => self.stmt(s),
            };
            fine &= more.is_some();
            fine && more == Some(true)
        };
        match next {
            Todo::Value(e) => p.walk_expr(e, &mut look),
            Todo::Fn(f) => p.walk_block(&p.fns[f as usize].body, &mut look),
            Todo::Closure(e) => {
                for b in p.inner_blocks(e) {
                    p.walk_block(b, &mut look);
                }
            }
        }
        fine
    }

    /// `None` for what one side alone can run, else whether to look inside.
    fn stmt(&mut self, s: &TStmt) -> Option<bool> {
        match s {
            TStmt::Let { .. }
            | TStmt::Expr { .. }
            | TStmt::Assign { .. }
            | TStmt::While { .. }
            | TStmt::Range { .. }
            | TStmt::Each { .. } => Some(true),
            // It runs where it is called.
            TStmt::Fn { .. } => Some(false),
            TStmt::On { .. }
            | TStmt::After { .. }
            | TStmt::Spawn { .. }
            | TStmt::Client { .. }
            | TStmt::Defer { .. } => None,
        }
    }

    /// `None` for what one side alone can run, else whether to look inside.
    fn expr(&mut self, e: TExprId) -> Option<bool> {
        let p = &self.c.p;
        let api = api();
        // What an Instance or a Luau package says is not known here.
        let known = |o: TExprId| {
            let ty = p.types.strip_optional(p.expr(o).ty);
            p.types.class_of(ty).is_none()
                && !matches!(p.types.get(ty), Ty::Data(d, _) if api.datatypes[*d as usize].package)
        };
        match &p.expr(e).kind {
            TExprKind::Number(_)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::Nil
            | TExprKind::EnumItem(..)
            | TExprKind::NewCase(..)
            | TExprKind::IsCase(..)
            | TExprKind::Binary(..)
            | TExprKind::Neg(_)
            | TExprKind::Not(_)
            | TExprKind::Interp(_)
            | TExprKind::NewList(_)
            | TExprKind::NewMap(_)
            | TExprKind::NewSet(_)
            | TExprKind::Tuple(_)
            | TExprKind::TupleGet(..)
            | TExprKind::Index(..)
            | TExprKind::ListIndex(..)
            | TExprKind::ListLen(_)
            | TExprKind::MapLen(_)
            | TExprKind::MapEmpty(..)
            | TExprKind::Contains(..)
            | TExprKind::Join(..)
            | TExprKind::Push(..)
            | TExprKind::Clear(_)
            | TExprKind::ListRemove(..)
            | TExprKind::Pop(_)
            | TExprKind::Remove(..)
            | TExprKind::SetAdd(..)
            | TExprKind::If { .. }
            | TExprKind::Match { .. }
            | TExprKind::Coalesce(..)
            | TExprKind::OrElse(..)
            | TExprKind::MakeOk(_)
            | TExprKind::MakeErr(_)
            | TExprKind::Try(_)
            | TExprKind::Return(_)
            | TExprKind::Break(_)
            | TExprKind::Continue => Some(true),
            TExprKind::Closure { .. } => {
                self.values.push(e);
                Some(false)
            }
            TExprKind::Fn(f) => {
                if self.fns.insert(*f) {
                    self.values.push(e);
                }
                self.plain(*f).then_some(false)
            }
            // The list's own function runs on each of its items.
            TExprKind::ListFn(..) | TExprKind::Retain(..) | TExprKind::Sort(..) => {
                self.calls = true;
                Some(true)
            }
            TExprKind::Call(f, args) => {
                let TExprKind::Fn(g) = p.expr(*f).kind else {
                    self.calls = true;
                    return Some(true);
                };
                if !self.plain(g) {
                    return None;
                }
                if self.fns.insert(g) {
                    self.todo.push(Todo::Fn(g));
                }
                self.todo.extend(args.iter().map(|&a| Todo::Value(a)));
                Some(false)
            }
            // What the struct's fields hold where nothing is given.
            TExprKind::NewStruct(s, given) => {
                let def = &p.structs[*s as usize];
                let left = def
                    .fields
                    .iter()
                    .filter(|(name, ..)| !given.iter().any(|(n, _)| n == name));
                self.todo
                    .extend(left.filter_map(|(_, _, d)| *d).map(Todo::Value));
                Some(true)
            }
            TExprKind::Local(l) => match self.tops.get(l) {
                None => Some(true),
                Some(Some(value))
                    if p.locals[*l as usize].side == Side::Both || self.both.contains(l) =>
                {
                    if self.lets.insert(*l) {
                        self.todo.push(Todo::Value(*value));
                    }
                    Some(true)
                }
                Some(_) => {
                    let l = &p.locals[*l as usize];
                    self.why = match l.side {
                        Side::Client => Some(format!("reads `{}`, a client's own", l.name)),
                        Side::Server => Some(format!("reads `{}`, the server's", l.name)),
                        Side::Both => None,
                    };
                    None
                }
            },
            TExprKind::Field(o, _) | TExprKind::Method(o, ..) => known(*o).then_some(true),
            TExprKind::Global(name) | TExprKind::Static(name, _) => {
                let lib = name.split('.').next().unwrap_or_default();
                let same = matches!(
                    lib,
                    "math" | "string" | "table" | "bit32" | "utf8" | "buffer"
                ) || api.datatype_index.get(lib).is_some_and(|&d| {
                    !api.datatypes[d].package
                        && !matches!(lib, "DateTime" | "Instance")
                        && name != "BrickColor.random"
                });
                if matches!(lib, "os" | "time" | "tick" | "DateTime" | "rivet_now") {
                    self.why = Some("reads a clock".to_string());
                }
                same.then_some(true)
            }
            TExprKind::Builtin(b, _) => matches!(
                b,
                Builtin::Error
                    | Builtin::ParseInt
                    | Builtin::ParseNumber
                    | Builtin::Quote
                    | Builtin::SubList
                    | Builtin::Go
                    | Builtin::Escape
                    | Builtin::Hex
            )
            .then_some(true),
            TExprKind::NewInstance(class, _) => {
                self.why = Some(format!("makes a `{class}`"));
                None
            }
            _ => None,
        }
    }

    /// A function that runs on the side that calls it.
    fn plain(&self, f: FnId) -> bool {
        let f = &self.c.p.fns[f as usize];
        f.side == Side::Both && f.remote == Remote::No && !f.event && !f.until && !f.tests()
    }
}

impl Checker<'_> {
    /// Puts each `let` of the top level that a function makes on both sides,
    /// where each side would make the same.
    pub(super) fn made_on_both(&mut self) {
        let mut tops: HashMap<LocalId, Option<TExprId>> = HashMap::default();
        let mut asked: Vec<(LocalId, TExprId)> = Vec::new();
        for s in &self.p.body.stmts {
            let TStmt::Let { local, value, .. } = s else {
                continue;
            };
            let l = &self.p.locals[*local as usize];
            tops.insert(*local, (!l.mutable).then_some(*value));
            if !l.mutable && l.side == Side::Server && l.name != "_" && self.each_its_own(l.ty) {
                asked.push((*local, *value));
            }
        }
        if asked.is_empty() {
            return;
        }
        let same = SameAgain::new(&self.p, self.parts);
        let mut both: HashSet<LocalId> = HashSet::default();
        for (l, value) in asked {
            let alone = Alone {
                c: self,
                tops: &tops,
                both: &both,
                fns: HashSet::default(),
                lets: HashSet::default(),
                values: Vec::new(),
                calls: false,
                todo: Vec::new(),
                why: None,
            };
            match alone.ask(value).and_then(|()| same.ask(value)) {
                Ok(()) => {
                    both.insert(l);
                }
                Err(why) => self.not_same.extend(why.map(|w| (l, w))),
            }
        }
        for l in both {
            self.p.locals[l as usize].side = Side::Both;
        }
    }

    /// Whether a name of this type may be on both sides, each its own.
    pub(super) fn each_its_own(&self, ty: TypeId) -> bool {
        match self.p.types.get(self.p.types.base(ty)) {
            Ty::Int
            | Ty::Number
            | Ty::String
            | Ty::Rich
            | Ty::Bool
            | Ty::Data(..)
            | Ty::Enum(_)
            | Ty::OwnEnum(..)
            | Ty::List(_)
            | Ty::Map(..)
            | Ty::Set(_) => true,
            Ty::Struct(s, _) => {
                let def = &self.p.structs[*s as usize];
                !def.saved
                    && !def.per_player
                    && def.tag.is_none()
                    && def.children.is_none()
                    && def.entity.is_none()
            }
            _ => false,
        }
    }
}

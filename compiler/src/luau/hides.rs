//! The `if let` names that would hide another in the Luau.
//!
//! `if let box = box { ... }` is `local box = box` and then an `if`, so in
//! the Luau the name goes on after the `if`, to the end of the block, where
//! in Rivet it has ended:
//!
//! ```text
//! if let box = box { print(box.n) }     local box = box
//!                                       if box ~= nil then ... end
//! box = Box(n: 1)                       box = {n = 1}    -- the wrong one
//! ```
//!
//! Such an `if let` keeps its value in a temporary, and makes its name inside
//! the `if` (`Writer::if_stmt`). This finds them: each whose name is also
//! another local's that the rest of its statement, its `else` or a later
//! line of its block reads or sets.

use crate::fast::{HashMap, HashSet};

use crate::typed::*;

/// Every such name's local, by the names the Luau gives them all.
pub(super) fn hides(p: &Program, names: &[String]) -> HashSet<LocalId> {
    let mut many: HashMap<&str, u32> = HashMap::default();
    for n in names {
        *many.entry(n).or_default() += 1;
    }
    let mut finder = Finder {
        p,
        names,
        many,
        made: HashSet::default(),
        out: HashSet::default(),
    };
    finder.block(&p.body);
    for f in &p.fns {
        finder.made.extend(&f.params);
        finder.block(&f.body);
    }
    finder.out
}

/// The local a node of the program reads or sets, or declares.
pub(super) fn local_at(p: &Program, at: At) -> Option<LocalId> {
    match at {
        At::Expr(e) => match p.expr(e).kind {
            TExprKind::Local(l) | TExprKind::Synced(l) => Some(l),
            _ => None,
        },
        At::Stmt(TStmt::Assign {
            place: Place::Local(l),
            ..
        }) => Some(*l),
        At::Stmt(_) => None,
    }
}

struct Finder<'a> {
    p: &'a Program,
    names: &'a [String],
    many: HashMap<&'a str, u32>,
    /// The locals that the lines looked at so far make: these can be hidden,
    /// and those numbered before the name, as locals are when the program
    /// makes them. One that a later line makes has its own place.
    made: HashSet<LocalId>,
    out: HashSet<LocalId>,
}

impl Finder<'_> {
    fn block(&mut self, b: &Block) {
        for (i, s) in b.stmts.iter().enumerate() {
            // A function's body is looked at by itself.
            if matches!(s, TStmt::Fn { .. }) {
                continue;
            }
            let (exprs, blocks) = self.p.held_by(s);
            for e in exprs {
                self.expr(e, Some(s), &b.stmts[i + 1..], b.tail);
            }
            match s {
                TStmt::Let { local, .. } => self.made.extend([local]),
                TStmt::Range { var, .. } => self.made.extend(var),
                TStmt::Each { key, var, .. } => self.made.extend(key.iter().chain(var)),
                TStmt::On { params, .. } => self.made.extend(params),
                _ => {}
            }
            if let Some(b) = blocks {
                self.block(b);
            }
        }
        if let Some(t) = b.tail {
            self.expr(t, None, &[], Some(t));
        }
    }

    /// Looks at each `if let` of `e`, whose lines go before the statement
    /// `s`, and `later` and `tail` after it; then at the blocks inside.
    fn expr(&mut self, e: TExprId, s: Option<&TStmt>, later: &[TStmt], tail: Option<TExprId>) {
        let p = self.p;
        if let TExprKind::If {
            bind: Some(l),
            then,
            els,
            ..
        } = &p.expr(e).kind
        {
            for own in std::iter::once(*l).chain(self.parts(*l, then)) {
                if self.many[self.names[own as usize].as_str()] < 2 {
                    continue;
                }
                // `let box = if let box = ...`: the value goes in the name the
                // statement makes.
                let mut found = matches!(s, Some(TStmt::Let { local, .. })
                    if self.names[*local as usize] == self.names[own as usize]);
                let mut look = |at: At| {
                    if matches!(at, At::Expr(x) if x == e) {
                        return false;
                    }
                    found |= local_at(p, at).is_some_and(|l| {
                        l != own
                            && (l < own || self.made.contains(&l))
                            && self.names[l as usize] == self.names[own as usize]
                    });
                    !found
                };
                if let Some(s) = s {
                    p.walk_stmt(s, &mut look);
                }
                for s in later {
                    p.walk_stmt(s, &mut look);
                }
                if let Some(t) = tail {
                    p.walk_expr(t, &mut look);
                }
                if let Some(b) = els {
                    p.walk_block(b, &mut look);
                }
                if found {
                    self.out.insert(*l);
                }
            }
        }
        for c in p.children(e) {
            self.expr(c, s, later, tail);
        }
        match &p.expr(e).kind {
            TExprKind::Match { arms, .. } => {
                for a in arms {
                    for pat in &a.pats {
                        if let Pattern::Case(_, values) = pat {
                            self.made.extend(values.iter().flatten());
                        }
                    }
                    if let Some(g) = a.guard {
                        self.expr(g, s, later, tail);
                    }
                }
            }
            TExprKind::If { bind, .. } => self.made.extend(bind),
            TExprKind::Closure { params, .. } => self.made.extend(params),
            _ => {}
        }
        for b in p.inner_blocks(e) {
            self.block(b);
        }
    }

    /// The names `if let (a, b) = f()` may make beside its `if`
    /// (`Writer::parts_if`).
    fn parts(&self, whole: LocalId, then: &Block) -> Vec<LocalId> {
        if self.p.locals[whole as usize].made != Made::Parts {
            return Vec::new();
        }
        then.stmts
            .iter()
            .map_while(|s| match s {
                TStmt::Let { local, value, .. }
                    if matches!(self.p.expr(*value).kind, TExprKind::TupleGet(..)) =>
                {
                    Some(*local)
                }
                _ => None,
            })
            .collect()
    }
}

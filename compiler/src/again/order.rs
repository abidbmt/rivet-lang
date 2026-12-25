//! What a loop over a map or a set leaves behind, where that depends on the
//! order it goes in.
//!
//! A map is gone through in no set order: the same keys come one way on the
//! server and another way on a player's machine. So a function that runs again
//! may go through one only for what comes out the same in any order: to change
//! each item by itself, to add up, to keep the most or the least, or to fill a
//! list that it sorts. What it can't tell is let through.

use crate::fast::HashSet;
use std::rc::Rc;

use super::{Code, Frame, Known, Source, Walk, find, names_in, stmt_blocks};
use crate::roblox::api;
use crate::typed::*;
use crate::types::Ty;

/// Where something is, seen from the loop.
#[derive(Clone, PartialEq, Debug)]
enum Where {
    /// Made in the loop, or nobody can tell.
    New,
    /// The item the loop is at, or something kept for that item alone.
    Item,
    /// From before the loop: a name, and the fields from there.
    Before(LocalId, Vec<String>),
}

impl Where {
    fn into(self, step: &str) -> Where {
        match self {
            Where::Before(l, mut fields) => {
                fields.push(step.to_string());
                Where::Before(l, fields)
            }
            w => w,
        }
    }

    /// Whether the two are one place, or one holds the other.
    fn meets(&self, other: &Where) -> bool {
        match (self, other) {
            (Where::Before(a, f), Where::Before(b, g)) => {
                a == b && f.iter().zip(g).all(|(x, y)| x == y)
            }
            _ => false,
        }
    }
}

/// A step into a list's item, a map's entry or a case's value.
const ITEM: &str = "[]";

/// How a place from before the loop is changed. Changes of one kind give the
/// same in any order; two kinds don't.
#[derive(Clone, Copy, PartialEq, Debug)]
enum How {
    /// `left -= hit`, also `hp = math.max(hp - hit, 0)`.
    Adds,
    /// `speed *= 0.5`.
    Scales,
    Least,
    Most,
    /// `any = any or near`, and `and`.
    Any,
    All,
    /// To this, alike for every item.
    Same(TExprId),
    /// `if far < best { best = far }`.
    Picks,
}

struct Picks {
    best: Where,
    sets: Vec<Where>,
    sure: bool,
}

struct Order<'w, 'a> {
    w: &'w Walk<'a>,
    /// The function the loop is in, and those called from the loop.
    at: Rc<Frame>,
    called: Vec<(Code, Rc<Frame>)>,
    /// The loop's key and value.
    items: Vec<LocalId>,
    /// The names its block declares.
    own: HashSet<LocalId>,
    /// What it changes from before the loop, right in any order by itself.
    writes: Vec<(Where, How)>,
    /// The single values from before the loop that it reads.
    reads: Vec<Where>,
    /// Whether it leaves early, and whether it changes the items.
    leaves: bool,
    changes: bool,
    /// Loops inside the loop, which a `break` leaves, and function values,
    /// which a `return` leaves.
    inner: u32,
    values: u32,
    /// What depends on the order, as the message says it.
    found: Option<String>,
}

impl Walk<'_> {
    /// What the loop leaves that another order would leave another way, in
    /// words, or `None`.
    pub(super) fn by_order(
        &self,
        names: &[Option<LocalId>; 2],
        body: &Block,
        frame: &Rc<Frame>,
    ) -> Option<String> {
        let mut own = Default::default();
        names_in(self.p, body, &mut own);
        let mut o = Order {
            w: self,
            at: frame.clone(),
            called: Vec::new(),
            items: names.iter().flatten().copied().collect(),
            own: own.into_keys().collect(),
            writes: Vec::new(),
            reads: Vec::new(),
            leaves: false,
            changes: false,
            inner: 0,
            values: 0,
            found: None,
        };
        o.block(body, frame);
        if o.found.is_some() {
            return o.found;
        }
        let read = |w: &Where| o.reads.iter().any(|r| r.meets(w));
        if let Some((w, _)) = o.writes.iter().find(|(w, _)| read(w)) {
            let place = o.words(w);
            return Some(format!("{place} may be another for each item"));
        }
        let more = |(_, how): &(Where, How)| !matches!(how, How::Same(_));
        if o.leaves && (o.changes || o.writes.iter().any(more)) {
            return Some("it may stop at another item".to_string());
        }
        None
    }
}

impl Order<'_, '_> {
    fn p(&self) -> &Program {
        self.w.p
    }

    fn words(&self, w: &Where) -> String {
        match w {
            Where::Before(l, fields) => {
                let name = self.p().locals[*l as usize].name.clone();
                let fields = fields.iter().take_while(|f| *f != ITEM);
                let path = fields.fold(name, |path, f| format!("{path}.{f}"));
                format!("`{path}`")
            }
            _ => "what it changes".to_string(),
        }
    }

    fn tell(&mut self, w: &Where) {
        if self.found.is_none() {
            self.found = Some(format!("{} may end as something else", self.words(w)));
        }
    }

    fn is_called(&self, at: &Rc<Frame>) -> bool {
        self.called.iter().any(|(_, f)| Rc::ptr_eq(f, at))
    }

    // ---- Where something is ----

    fn place_of(&mut self, e: TExprId, frame: &Rc<Frame>) -> Where {
        self.place(e, frame, 0)
    }

    fn place(&mut self, e: TExprId, frame: &Rc<Frame>, deep: u32) -> Where {
        if deep > 24 {
            return Where::New;
        }
        match self.p().expr(e).kind.clone() {
            TExprKind::Local(l) => self.name(l, frame, deep),
            TExprKind::Field(o, _) if self.w.instance(o).is_some() => Where::New,
            TExprKind::Field(o, f) => self.place(o, frame, deep + 1).into(&f),
            TExprKind::TupleGet(o, i) => self.place(o, frame, deep + 1).into(&i.to_string()),
            TExprKind::Index(o, k) | TExprKind::ListIndex(o, k) => self.entry(o, k, frame, deep),
            // `x ?? return` and `x!` are `x`.
            TExprKind::Coalesce(a, _) | TExprKind::AsClass(a, _) => self.place(a, frame, deep + 1),
            _ => Where::New,
        }
    }

    /// The entry of a map or a list: the item's own when its key is.
    fn entry(&mut self, o: TExprId, k: TExprId, frame: &Rc<Frame>, deep: u32) -> Where {
        match self.place(o, frame, deep + 1) {
            Where::Before(..) if self.varies(k, frame) => Where::Item,
            w => w.into(ITEM),
        }
    }

    fn name(&mut self, l: LocalId, frame: &Rc<Frame>, deep: u32) -> Where {
        if self.items.contains(&l) {
            return Where::Item;
        }
        let before = Where::Before(l, Vec::new());
        let Some((sources, at)) = find(frame, l) else {
            return before;
        };
        let called = self.is_called(&at);
        // A name for a thing is that thing; one for a number is its own place.
        let thing = self.w.can_change(self.p().locals[l as usize].ty);
        let made = called || self.own.contains(&l);
        if !thing {
            return if made { Where::New } else { before };
        }
        if !made && !Rc::ptr_eq(&at, &self.at) {
            return before;
        }
        let first = match sources {
            [Source::Value(v)] => self.place(*v, &at, deep + 1),
            [Source::ItemOf(v)] => self.place(*v, &at, deep + 1).into(ITEM),
            [Source::CaseOf(v, ..)] => self.place(*v, &at, deep + 1).into(ITEM),
            [Source::Param(i)] if called => match &at.given {
                Some((args, caller)) if *i < args.len() => self.place(args[*i], caller, deep + 1),
                _ => Where::New,
            },
            _ => Where::New,
        };
        if made || matches!(first, Where::Before(..)) {
            first
        } else {
            before
        }
    }

    /// Whether `e` may be another value for each item.
    fn varies(&self, e: TExprId, frame: &Rc<Frame>) -> bool {
        self.differs(e, frame, &mut HashSet::default())
    }

    fn differs(&self, e: TExprId, frame: &Rc<Frame>, seen: &mut HashSet<LocalId>) -> bool {
        if let TExprKind::Local(l) = self.p().expr(e).kind {
            if self.items.contains(&l) {
                return true;
            }
            let Some((sources, at)) = find(frame, l) else {
                return false;
            };
            if !self.own.contains(&l) && !self.is_called(&at) || !seen.insert(l) {
                return false;
            }
            return sources.is_empty()
                || sources.iter().any(|s| match s {
                    Source::Value(v) | Source::ItemOf(v) | Source::CaseOf(v, ..) => {
                        self.differs(*v, &at, seen)
                    }
                    Source::Param(i) => match &at.given {
                        Some((args, caller)) if *i < args.len() => {
                            self.differs(args[*i], caller, seen)
                        }
                        _ => true,
                    },
                });
        }
        let p = self.p();
        let mut inside = p.children(e).to_vec();
        for b in p.inner_blocks(e) {
            inside.extend(b.stmts.iter().flat_map(crate::effects::stmt_roots));
            inside.extend(b.tail);
        }
        inside.into_iter().any(|e| self.differs(e, frame, seen))
    }

    // ---- What the loop does ----

    fn block(&mut self, b: &Block, frame: &Rc<Frame>) {
        for s in &b.stmts {
            self.stmt(s, frame);
        }
        if let Some(t) = b.tail {
            self.expr(t, frame);
        }
    }

    fn stmt(&mut self, s: &TStmt, frame: &Rc<Frame>) {
        match s {
            // Told by the walk.
            TStmt::On { .. } | TStmt::After { .. } | TStmt::Client { .. } | TStmt::Fn { .. } => {
                return;
            }
            TStmt::Assign { place, value, .. } => return self.assign(place, *value, frame),
            _ => {}
        }
        for e in crate::effects::stmt_roots(s) {
            self.expr(e, frame);
        }
        if let Some(b) = stmt_blocks(s) {
            let deeper = matches!(
                s,
                TStmt::While { .. } | TStmt::Range { .. } | TStmt::Each { .. }
            );
            self.inner += u32::from(deeper);
            self.block(b, frame);
            self.inner -= u32::from(deeper);
        }
    }

    fn assign(&mut self, place: &Place, value: TExprId, frame: &Rc<Frame>) {
        let to = match place {
            Place::Local(l) => self.name_set(*l, frame),
            Place::Field(o, _) if self.w.instance(*o).is_some() => Where::New,
            Place::Field(o, f) => self.place_of(*o, frame).into(f),
            Place::Index(o, k) | Place::ListIndex(o, k) => {
                self.expr(*k, frame);
                self.entry(*o, *k, frame, 0)
            }
        };
        match to {
            Where::New => self.expr(value, frame),
            Where::Item => {
                self.changes = true;
                self.expr(value, frame);
            }
            Where::Before(..) => {
                if let Some((how, rest)) = self.adds(&to, value, frame) {
                    self.sets(to, how);
                    for e in rest {
                        self.expr(e, frame);
                    }
                    return;
                }
                self.expr(value, frame);
                if self.varies(value, frame) {
                    return self.tell(&to);
                }
                self.sets(to, How::Same(value));
            }
        }
    }

    fn sets(&mut self, to: Where, how: How) {
        let as_before = |(w, was): &(Where, How)| {
            !w.meets(&to)
                || match (*was, how) {
                    (How::Same(a), How::Same(b)) => self.alike(a, b),
                    (a, b) => a == b,
                }
        };
        if self.writes.iter().all(as_before) {
            self.writes.push((to, how));
        } else {
            self.tell(&to);
        }
    }

    /// A name that is set is its own place, whatever it held.
    fn name_set(&self, l: LocalId, frame: &Rc<Frame>) -> Where {
        let made = self.own.contains(&l) || self.items.contains(&l);
        if made || find(frame, l).is_some_and(|(_, at)| self.is_called(&at)) {
            Where::New
        } else {
            Where::Before(l, Vec::new())
        }
    }

    /// How `to` goes on from what it was, when each change does so alike, and
    /// the other values in it.
    fn adds(
        &mut self,
        to: &Where,
        value: TExprId,
        frame: &Rc<Frame>,
    ) -> Option<(How, Vec<TExprId>)> {
        let kind = self.p().expr(value).kind.clone();
        let (how, args) = match kind {
            TExprKind::Binary(op, a, b) => {
                let how = match op {
                    BinOp::Add => How::Adds,
                    BinOp::Mul if self.scales(value) => How::Scales,
                    BinOp::Sub if self.place_of(a, frame) == *to => How::Adds,
                    BinOp::Div if self.place_of(a, frame) == *to => How::Scales,
                    BinOp::Or => How::Any,
                    BinOp::And => How::All,
                    _ => return None,
                };
                (how, vec![a, b])
            }
            TExprKind::Static(path, args) => match path.as_str() {
                "math.min" => (How::Least, args),
                "math.max" => (How::Most, args),
                "math.clamp" => (How::Adds, args),
                _ => return None,
            },
            _ => return None,
        };
        let rest = |out: TExprId| args.iter().copied().filter(|&a| a != out).collect();
        if let Some(&a) = args.iter().find(|&&a| self.place_of(a, frame) == *to) {
            return (how != How::Adds || args.len() == 2).then(|| (how, rest(a)));
        }
        // `math.max(hp - hit, 0)`: a sum that stops at an end.
        if !matches!(self.p().expr(value).kind, TExprKind::Static(..)) {
            return None;
        }
        for &a in &args {
            if let Some((How::Adds, inside)) = self.adds(to, a, frame) {
                let ends: Vec<TExprId> = rest(a);
                if ends.iter().all(|&e| !self.varies(e, frame)) {
                    return Some((How::Adds, inside.into_iter().chain(ends).collect()));
                }
            }
        }
        None
    }

    /// A CFrame turned twice is another when turned the other way round.
    fn scales(&self, e: TExprId) -> bool {
        match self.p().types.get(self.p().expr(e).ty) {
            Ty::Data(d, _) => api().datatypes[*d as usize].name != "CFrame",
            _ => true,
        }
    }

    fn alike(&self, a: TExprId, b: TExprId) -> bool {
        let p = self.p();
        match (&p.expr(a).kind, &p.expr(b).kind) {
            (TExprKind::NewCase(s, c, v), TExprKind::NewCase(t, d, w)) => {
                s == t && c == d && v.is_empty() && w.is_empty()
            }
            (
                x @ (TExprKind::Number(_)
                | TExprKind::String(_)
                | TExprKind::Bool(_)
                | TExprKind::Nil
                | TExprKind::EnumItem(..)),
                y,
            ) => x == y,
            _ => false,
        }
    }

    /// `if far < best { best = far; nearest = foe }`: `best`, what `then` sets,
    /// and whether it is sure which one: two numbers are never equal but by
    /// chance, and two whole numbers often are, so the question then asks a
    /// second thing, `hp < least or hp == least and id < weakest`.
    fn picks(&mut self, cond: TExprId, then: &Block, frame: &Rc<Frame>) -> Option<Picks> {
        let mut sets = Vec::new();
        for s in &then.stmts {
            sets.push(match s {
                TStmt::Assign { place, .. } => match place {
                    Place::Local(l) => self.name_set(*l, frame),
                    Place::Field(o, f) => self.place_of(*o, frame).into(f),
                    _ => Where::New,
                },
                _ => Where::New,
            });
        }
        let mut picks: Option<Picks> = None;
        let mut asked = vec![cond];
        while let Some(e) = asked.pop() {
            match self.p().expr(e).kind.clone() {
                TExprKind::Binary(BinOp::And | BinOp::Or, a, b) => asked.extend([a, b]),
                TExprKind::Binary(BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge, a, b) => {
                    for (best, one) in [(a, b), (b, a)] {
                        let best = self.place_of(best, frame);
                        if !matches!(best, Where::Before(..)) || !sets.contains(&best) {
                            continue;
                        }
                        if let Some(first) = &mut picks {
                            first.sure |= first.best != best;
                        } else {
                            let sure = *self.p().types.get(self.p().expr(one).ty) == Ty::Number;
                            let sets = sets.clone();
                            picks = Some(Picks { best, sets, sure });
                        }
                    }
                }
                _ => {}
            }
        }
        picks
    }

    /// The block of `picks`: what it sets is the pick's.
    fn pick(&mut self, picks: Picks, then: &Block, frame: &Rc<Frame>) {
        for (s, to) in then.stmts.iter().zip(picks.sets) {
            let (TStmt::Assign { value, .. }, Where::Before(..)) = (s, &to) else {
                self.stmt(s, frame);
                continue;
            };
            self.expr(*value, frame);
            if !picks.sure && to != picks.best && self.varies(*value, frame) {
                self.tell(&to);
            }
            self.sets(to, How::Picks);
        }
    }

    fn expr(&mut self, e: TExprId, frame: &Rc<Frame>) {
        if self.found.is_some() {
            return;
        }
        let kind = self.p().expr(e).kind.clone();
        match kind {
            TExprKind::If {
                cond, then, els, ..
            } => {
                let picked = self.picks(cond, &then, frame);
                let (yes, no) = self.w.once(cond, frame);
                let read = self.reads.len();
                self.expr(cond, frame);
                if let Some(picked) = picked {
                    // The question it asks of them doesn't count.
                    let asked = self.reads.split_off(read);
                    let others = asked.into_iter().filter(|r| !picked.sets.contains(r));
                    self.reads.extend(others);
                    self.pick(picked, &then, frame);
                } else if !yes {
                    self.block(&then, frame);
                }
                if let Some(b) = els
                    && !no
                {
                    self.block(&b, frame);
                }
                return;
            }
            TExprKind::Binary(op @ (BinOp::And | BinOp::Or), a, b) => {
                self.expr(a, frame);
                let (yes, no) = self.w.once(a, frame);
                if !(if op == BinOp::And { yes } else { no }) {
                    self.expr(b, frame);
                }
                return;
            }
            TExprKind::Match { scrutinee, arms } => {
                self.expr(scrutinee, frame);
                for arm in arms {
                    if let Some(g) = arm.guard {
                        self.expr(g, frame);
                        if self.w.once(g, frame).0 {
                            continue;
                        }
                    }
                    self.block(&arm.body, frame);
                }
                return;
            }
            TExprKind::Closure { body, .. } => {
                // What it leaves is itself.
                self.inner += 1;
                self.values += 1;
                self.block(&body, frame);
                self.values -= 1;
                self.inner -= 1;
                return;
            }
            TExprKind::Local(_) | TExprKind::Field(..) => {
                if !self.w.can_change(self.p().expr(e).ty)
                    && let w @ Where::Before(..) = self.place_of(e, frame)
                {
                    self.reads.push(w);
                    return;
                }
            }
            TExprKind::Push(o, _) => {
                let w = self.place_of(o, frame);
                self.item(&w);
                if let Where::Before(l, _) = &w
                    && !self.w.known.sorted.contains(l)
                {
                    self.tell(&w);
                }
            }
            TExprKind::Pop(o) | TExprKind::ListRemove(o, _) => {
                let w = self.place_of(o, frame);
                self.item(&w);
                if matches!(w, Where::Before(..)) {
                    self.tell(&w);
                }
            }
            // `table.insert(list, 1, item)` puts each before the last one.
            TExprKind::Static(ref path, ref args)
                if let Some(o) = crate::effects::library_changes(path, args)
                    && !matches!(path.as_str(), "table.clear" | "table.sort")
                    && path.starts_with("table.") =>
            {
                let w = self.place_of(o, frame);
                self.item(&w);
                if matches!(w, Where::Before(..)) {
                    self.tell(&w);
                }
            }
            TExprKind::Remove(o, _)
            | TExprKind::SetAdd(o, _)
            | TExprKind::Clear(o)
            | TExprKind::Retain(o, _)
            | TExprKind::Sort(o, _) => {
                let w = self.place_of(o, frame);
                self.item(&w);
                if matches!(w, Where::Before(..)) {
                    self.changes = true;
                }
            }
            // Each item gets the next number.
            TExprKind::Method(o, name, _) if name.starts_with("Next") => {
                let w = self.place_of(o, frame);
                if matches!(w, Where::Before(..))
                    && self.w.instance(o).is_none()
                    && self.found.is_none()
                {
                    let random = self.words(&w);
                    self.found = Some(format!("each item may get another number from {random}"));
                }
            }
            TExprKind::Return(v) if self.called.is_empty() && self.values == 0 => {
                if v.is_some_and(|v| self.varies(v, frame)) && self.found.is_none() {
                    self.found = Some("it may give back another item".to_string());
                }
                self.leaves = true;
            }
            TExprKind::Break(_) if self.called.is_empty() && self.inner == 0 => self.leaves = true,
            TExprKind::Call(f, args) => self.call(f, &args, frame),
            _ => {}
        }
        for c in self.p().children(e) {
            self.expr(c, frame);
        }
    }

    fn item(&mut self, w: &Where) {
        self.changes |= *w == Where::Item;
    }

    /// The game's own functions; what the framework's do in which order is
    /// theirs to answer for.
    fn call(&mut self, f: TExprId, args: &[TExprId], frame: &Rc<Frame>) {
        let Some((code, around)) = self.w.callee(f, frame) else {
            return;
        };
        let body = code.body(self.w.p);
        let line = body.tail.map(|t| self.p().expr(t).span);
        let line = body.stmts.first().map(|s| s.span()).or(line);
        let running = self.called.len() > 8 || self.called.iter().any(|(c, _)| *c == code);
        if running || !line.is_some_and(|s| self.w.own(&s)) {
            return;
        }
        let given = Some((args.to_vec(), frame.clone()));
        let inner = Frame::new(self.w.p, code, given, around);
        self.called.push((code, inner.clone()));
        self.block(body, &inner);
        self.called.pop();
    }
}

/// The names of the lists that something sorts.
pub(super) fn sorted(p: &Program, known: &mut Known) {
    for e in &p.exprs {
        let list = match &e.kind {
            TExprKind::Sort(o, _) => *o,
            TExprKind::Static(path, args) if path == "table.sort" && !args.is_empty() => args[0],
            _ => continue,
        };
        if let TExprKind::Local(l) = p.expr(list).kind {
            known.sorted.insert(l);
        }
    }
}

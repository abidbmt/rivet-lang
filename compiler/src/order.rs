//! The children a list lays out, shown in the order written, after a change
//! too.
//!
//! A `UIListLayout` or `UIGridLayout` shows children of the same
//! `LayoutOrder` in the order they were put in (`new_instance` in check.rs
//! asks for that order). A block made again puts its children in last, and a
//! kept row stays where it is while its list goes into another order, so the
//! lines of such a tree are numbered here, once `crate::follow` has said what
//! is made again. What comes before the first such block keeps Roblox's 0.
//! A kept row's number is its place, which the runtime sets (`rivet_rows`).
//!
//! Code that gives any of the children a `LayoutOrder` orders them itself:
//! nothing is numbered there.

use std::collections::{HashMap, HashSet};

use crate::roblox::api;
use crate::typed::{BinOp, Block, FnId, Local, LocalId, Made, Place, Program, Side};
use crate::typed::{TExprId, TExprKind, TStmt};
use crate::types::{INT, Ty};

/// The numbers a `for` takes for its rows, and one that has such a `for`
/// inside it, for each turn's; `LayoutOrder` holds 31 bits.
const ROWS: i64 = 10_000;
const TURNS: i64 = 1_000;
const LAST: i64 = i32::MAX as i64;

/// The lines of a tree that put something in its Instance.
enum Line {
    /// An Instance a list lays out: made with its `Parent`, or given it on
    /// the line.
    Child(TExprId),
    /// An `if` or `match`: each of its blocks.
    Branch(Vec<Vec<Line>>),
    /// Made once, or, when it `follows`, again after a change; `kept` when a
    /// row stays while its item does.
    Block {
        id: TExprId,
        follows: bool,
        kept: bool,
        lines: Vec<Line>,
    },
    /// A loop, by its head: the list, the range's start or the condition.
    Loop { head: TExprId, lines: Vec<Line> },
}

/// A number: `at`, and for each loop around it, its turn times the numbers
/// one turn takes.
#[derive(Clone, Default)]
struct Number {
    at: i64,
    turns: Vec<(LocalId, i64)>,
}

#[derive(Default)]
struct Edits {
    /// An Instance and its number.
    children: HashMap<TExprId, Number>,
    /// Kept rows, and the number before the first one's.
    rows: Vec<(TExprId, Number)>,
    /// Loops whose turn is counted, by their head, with the name that holds it.
    turns: HashMap<TExprId, LocalId>,
    /// Rows of a range that hold a block made again: made again with it.
    unkept: Vec<TExprId>,
}

/// What a tree's Instance or a child of it was made by, through names and
/// functions.
struct Trees<'a> {
    p: &'a Program,
    /// Each `let`'s value, and the block it is in.
    made: HashMap<LocalId, (TExprId, &'a Block)>,
    /// The names whose `LayoutOrder` some code sets.
    ordered: HashSet<LocalId>,
}

pub fn number(p: &mut Program) {
    let layouts = ["UIGridStyleLayout"].map(|n| api().class(n));
    if !p.exprs.iter().any(|x| {
        matches!(&x.kind, TExprKind::NewInstance(c, _)
            if is_a(api().class(c), layouts[0]))
    }) {
        return;
    }
    let mut locals: Vec<Local> = Vec::new();
    let mut edits = Edits::default();
    let trees = Trees::new(p);
    let mut owners: Vec<LocalId> = trees.made.keys().copied().collect();
    owners.sort();
    for owner in owners {
        let Ty::Class(c) = p.types.get(p.locals[owner as usize].ty) else {
            continue;
        };
        if !is_a(Some(*c as usize), api().class("GuiBase2d")) {
            continue;
        }
        let lines = trees.lines(trees.made[&owner].1, owner);
        if !needs(&lines, &mut false) || !trees.laid_out(owner, 0) || trees.gives_order(owner, 0) {
            continue;
        }
        if width(&lines) >= LAST {
            continue;
        }
        let mut n = Counter {
            p,
            locals: &mut locals,
            edits: &mut edits,
            on: false,
            shared: false,
            next: Number::default(),
        };
        n.lines(&lines);
    }
    p.locals.extend(locals);
    Writer { p, edits: &edits }.run();
}

fn is_a(class: Option<usize>, ancestor: Option<usize>) -> bool {
    matches!((class, ancestor), (Some(c), Some(a)) if api().is_a(c, a))
}

/// Whether some child would show out of the order written: a kept row, or a
/// block made again with a child after it. `after` says whether a block that
/// is made again came before.
fn needs(lines: &[Line], after: &mut bool) -> bool {
    lines.iter().any(|l| match l {
        Line::Child(_) => *after,
        Line::Branch(blocks) => {
            let before = *after;
            blocks.iter().any(|b| {
                let mut a = before;
                let out = needs(b, &mut a);
                *after |= a;
                out
            })
        }
        Line::Block {
            follows,
            kept,
            lines,
            ..
        } => {
            if !has_child(lines) {
                return false;
            }
            let out = *kept || *after || needs(lines, after);
            *after |= *follows;
            out
        }
        Line::Loop { lines, .. } => needs(lines, after) || made_again(lines) && has_child(lines),
    })
}

fn has_child(lines: &[Line]) -> bool {
    lines.iter().any(|l| match l {
        Line::Child(_) => true,
        Line::Branch(blocks) => blocks.iter().any(|b| has_child(b)),
        Line::Block { lines, .. } | Line::Loop { lines, .. } => has_child(lines),
    })
}

/// Whether some block of these is made again after a change.
fn made_again(lines: &[Line]) -> bool {
    lines.iter().any(|l| match l {
        Line::Child(_) => false,
        Line::Branch(blocks) => blocks.iter().any(|b| made_again(b)),
        Line::Block { follows, lines, .. } => *follows || made_again(lines),
        Line::Loop { lines, .. } => made_again(lines),
    })
}

/// The numbers these lines take.
fn width(lines: &[Line]) -> i64 {
    lines.iter().fold(0, |n: i64, l| {
        n.saturating_add(match l {
            Line::Child(_) => 1,
            Line::Branch(blocks) => blocks.iter().map(|b| width(b)).sum(),
            Line::Block { kept, lines, .. } => match lines.as_slice() {
                [Line::Loop { lines, .. }] if *kept && !made_again(lines) => ROWS,
                _ => width(lines),
            },
            Line::Loop { lines, .. } if made_again(lines) => turn_width(lines).1,
            Line::Loop { .. } => 1,
        })
    })
}

/// The numbers one turn of a loop takes, and all of them.
fn turn_width(lines: &[Line]) -> (i64, i64) {
    let one = width(lines);
    let turns = if one < ROWS { ROWS } else { TURNS };
    (one, one.saturating_mul(turns))
}

impl<'a> Trees<'a> {
    fn new(p: &'a Program) -> Self {
        let mut made = HashMap::new();
        let mut ordered = HashSet::new();
        for b in crate::effects::all_blocks(p) {
            for s in &b.stmts {
                match s {
                    TStmt::Let { local, value, .. } if !p.locals[*local as usize].mutable => {
                        made.insert(*local, (*value, b));
                    }
                    TStmt::Assign {
                        place: Place::Field(o, f),
                        ..
                    } if f == "LayoutOrder" => {
                        if let TExprKind::Local(l) = p.expr(*o).kind {
                            ordered.insert(l);
                        }
                    }
                    _ => {}
                }
            }
        }
        Trees { p, made, ordered }
    }

    /// The lines of a block, and of the blocks in it that run with it, that
    /// put something in `owner`.
    fn lines(&self, b: &Block, owner: LocalId) -> Vec<Line> {
        let mut out = Vec::new();
        for s in &b.stmts {
            match s {
                TStmt::Let { value, .. } => {
                    if matches!(self.p.expr(*value).kind, TExprKind::NewInstance(..)) {
                        self.line(*value, owner, &mut out);
                    }
                }
                TStmt::Expr { expr, .. } => self.line(*expr, owner, &mut out),
                TStmt::Assign {
                    place: Place::Field(x, f),
                    value,
                    ..
                } if f == "Parent" && self.p.expr(*value).kind == TExprKind::Local(owner) => {
                    self.child(*x, &mut out);
                }
                TStmt::Range { from, body, .. } => self.turn(*from, body, owner, &mut out),
                TStmt::Each { list, body, .. } => self.turn(*list, body, owner, &mut out),
                TStmt::While { cond, body, .. } => self.turn(*cond, body, owner, &mut out),
                TStmt::Client { body, .. } => out.extend(self.lines(body, owner)),
                _ => {}
            }
        }
        if let Some(t) = b.tail {
            self.line(t, owner, &mut out);
        }
        out
    }

    fn turn(&self, head: TExprId, body: &Block, owner: LocalId, out: &mut Vec<Line>) {
        let lines = self.lines(body, owner);
        if !lines.is_empty() {
            out.push(Line::Loop { head, lines });
        }
    }

    fn line(&self, e: TExprId, owner: LocalId, out: &mut Vec<Line>) {
        match &self.p.expr(e).kind {
            TExprKind::NewInstance(_, props) => {
                let here = |v: TExprId| self.p.expr(v).kind == TExprKind::Local(owner);
                if props.iter().any(|(n, v)| n == "Parent" && here(*v)) {
                    self.child(e, out);
                }
            }
            TExprKind::Remake {
                owner: o,
                shows,
                body,
                keyed,
                ..
            } if self.p.expr(*o).kind == TExprKind::Local(owner) => {
                if let TExprKind::Closure { body, .. } = &self.p.expr(*body).kind {
                    let lines = self.lines(body, owner);
                    if !lines.is_empty() {
                        out.push(Line::Block {
                            id: e,
                            follows: !shows.is_empty(),
                            kept: *keyed && !shows.is_empty(),
                            lines,
                        });
                    }
                }
            }
            TExprKind::If { .. } | TExprKind::Match { .. } => {
                let blocks: Vec<Vec<Line>> = self
                    .p
                    .inner_blocks(e)
                    .into_iter()
                    .map(|b| self.lines(b, owner))
                    .collect();
                if blocks.iter().any(|b| !b.is_empty()) {
                    out.push(Line::Branch(blocks));
                }
            }
            _ => {}
        }
    }

    /// A child, when it is one a list lays out.
    fn child(&self, e: TExprId, out: &mut Vec<Line>) {
        let ty = self.p.types.get(self.p.expr(e).ty);
        if let Ty::Class(c) = ty
            && is_a(Some(*c as usize), api().class("GuiObject"))
        {
            out.push(Line::Child(e));
        }
    }

    /// The Instance made for `e`, through the names and functions that give
    /// it, with the names on the way.
    fn made_by(&self, e: TExprId, depth: usize, names: &mut Vec<LocalId>) -> Option<TExprId> {
        if depth > 16 {
            return None;
        }
        match &self.p.expr(e).kind {
            TExprKind::NewInstance(..) => Some(e),
            TExprKind::Local(l) => {
                names.push(*l);
                self.made_by(self.made.get(l)?.0, depth + 1, names)
            }
            TExprKind::Call(f, _) => match self.p.expr(*f).kind {
                TExprKind::Fn(f) => self.made_by(self.given(f)?, depth + 1, names),
                _ => None,
            },
            TExprKind::Return(Some(v)) => self.made_by(*v, depth + 1, names),
            _ => None,
        }
    }

    /// What a function gives back on its last line.
    fn given(&self, f: FnId) -> Option<TExprId> {
        let body = &self.p.fns[f as usize].body;
        body.tail.or_else(|| match body.stmts.last() {
            Some(TStmt::Expr { expr, .. }) => Some(*expr),
            _ => None,
        })
    }

    /// The tree of a function that gives `owner`'s Instance, when a function
    /// call does.
    fn inner(&self, owner: LocalId) -> Option<LocalId> {
        let (value, _) = *self.made.get(&owner)?;
        let TExprKind::Call(f, _) = &self.p.expr(value).kind else {
            return None;
        };
        let TExprKind::Fn(f) = self.p.expr(*f).kind else {
            return None;
        };
        match self.p.expr(self.given(f)?).kind {
            TExprKind::Local(l) => Some(l),
            _ => None,
        }
    }

    /// Each Instance put in `owner`, in any way its lines or those of the
    /// function that made it do.
    fn put_in(&self, owner: LocalId, f: &mut dyn FnMut(TExprId)) {
        let (_, block) = self.made[&owner];
        let mut put = |b: &Block| {
            for s in &b.stmts {
                if let TStmt::Assign {
                    place: Place::Field(x, name),
                    value,
                    ..
                } = s
                    && name == "Parent"
                    && self.p.expr(*value).kind == TExprKind::Local(owner)
                {
                    f(*x);
                }
            }
        };
        for b in crate::effects::blocks_within(self.p, block) {
            put(b);
        }
        self.p.each_expr_in_block(block, &mut |e| {
            if let TExprKind::NewInstance(_, props) = &self.p.expr(e).kind
                && props
                    .iter()
                    .any(|(n, v)| n == "Parent" && self.p.expr(*v).kind == TExprKind::Local(owner))
            {
                f(e);
            }
        });
    }

    /// Whether a list or grid lays out `owner`'s children by `LayoutOrder`.
    fn laid_out(&self, owner: LocalId, depth: usize) -> bool {
        let mut found = false;
        self.put_in(owner, &mut |e| {
            if let Some(made) = self.made_by(e, 0, &mut Vec::new())
                && let TExprKind::NewInstance(class, props) = &self.p.expr(made).kind
                && is_a(api().class(class), api().class("UIGridStyleLayout"))
            {
                found |= props.iter().any(|(n, v)| {
                    n == "SortOrder"
                        && matches!(&self.p.expr(*v).kind,
                            TExprKind::EnumItem(_, item) if item == "LayoutOrder")
                });
            }
        });
        found
            || depth < 16
                && self
                    .inner(owner)
                    .is_some_and(|l| self.laid_out(l, depth + 1))
    }

    /// Whether the code gives some child of `owner` its `LayoutOrder`.
    fn gives_order(&self, owner: LocalId, depth: usize) -> bool {
        let mut found = false;
        self.put_in(owner, &mut |e| {
            let mut names = Vec::new();
            if let Some(made) = self.made_by(e, 0, &mut names)
                && let TExprKind::NewInstance(_, props) = &self.p.expr(made).kind
            {
                found |= props.iter().any(|(n, _)| n == "LayoutOrder");
            }
            found |= names.iter().any(|l| self.ordered.contains(l));
        });
        found
            || depth < 16
                && self
                    .inner(owner)
                    .is_some_and(|l| self.gives_order(l, depth + 1))
    }
}

/// Goes down a tree's lines and gives each its number.
struct Counter<'a> {
    p: &'a Program,
    locals: &'a mut Vec<Local>,
    edits: &'a mut Edits,
    /// Whether a block that is made again has come.
    on: bool,
    /// Inside a loop whose children all take one number: they are put in
    /// together, in order.
    shared: bool,
    next: Number,
}

impl Counter<'_> {
    fn lines(&mut self, lines: &[Line]) {
        for l in lines {
            self.line(l);
        }
    }

    fn line(&mut self, l: &Line) {
        match l {
            Line::Child(e) => {
                if self.on {
                    self.edits.children.insert(*e, self.next.clone());
                    self.next.at += i64::from(!self.shared);
                }
            }
            Line::Branch(blocks) => blocks.iter().for_each(|b| self.lines(b)),
            Line::Block {
                id,
                follows,
                kept,
                lines,
            } => {
                if *follows && has_child(lines) {
                    self.start();
                }
                if let [Line::Loop { head, lines: row }] = lines.as_slice()
                    && *kept
                    && has_child(row)
                {
                    if !made_again(row) {
                        let mut before = self.next.clone();
                        before.at -= 1;
                        self.edits.rows.push((*id, before));
                        self.next.at += ROWS;
                        return;
                    }
                    if !self.p.walks_list(*head) {
                        self.edits.unkept.push(*id);
                    }
                }
                self.lines(lines);
            }
            Line::Loop { head, lines } => {
                if !has_child(lines) {
                    return;
                }
                if !made_again(lines) {
                    let outer = std::mem::replace(&mut self.shared, true);
                    self.lines(lines);
                    self.shared = outer;
                    self.next.at += i64::from(self.on && !outer);
                    return;
                }
                self.start();
                let (one, all) = turn_width(lines);
                let turn = self.turn(*head);
                let mut next = self.next.clone();
                next.at -= one;
                next.turns.push((turn, one));
                let outer = std::mem::replace(&mut self.next, next);
                self.lines(lines);
                self.next = outer;
                self.next.at += all;
            }
        }
    }

    /// The first block made again: numbers start here.
    fn start(&mut self) {
        if !self.on {
            self.on = true;
            self.next.at = 1;
        }
    }

    /// The name that holds a loop's turn.
    fn turn(&mut self, head: TExprId) -> LocalId {
        let l = (self.p.locals.len() + self.locals.len()) as LocalId;
        self.locals.push(Local {
            name: "turn".into(),
            ty: INT,
            mutable: false,
            span: self.p.expr(head).span,
            side: Side::Both,
            made: Made::Read,
        });
        self.edits.turns.insert(head, l);
        l
    }
}

/// Writes the numbers into the program.
struct Writer<'a> {
    p: &'a mut Program,
    edits: &'a Edits,
}

impl Writer<'_> {
    fn run(&mut self) {
        let edits = self.edits;
        for id in &edits.unkept {
            if let TExprKind::Remake { keyed, .. } = &mut self.p.exprs[*id as usize].kind {
                *keyed = false;
            }
        }
        for (id, before) in &edits.rows {
            let n = self.number(before, *id);
            if let TExprKind::Remake { order, .. } = &mut self.p.exprs[*id as usize].kind {
                *order = Some(n);
            }
        }
        if edits.children.is_empty() {
            return;
        }
        let made: Vec<TExprId> = edits.children.keys().copied().collect();
        for e in made {
            if matches!(self.p.expr(e).kind, TExprKind::NewInstance(..)) {
                let n = self.number(&edits.children[&e], e);
                if let TExprKind::NewInstance(_, props) = &mut self.p.exprs[e as usize].kind {
                    let at = props.iter().position(|(n, _)| n == "Parent");
                    props.insert(at.unwrap_or(props.len()), ("LayoutOrder".into(), n));
                }
            }
        }
        let mut body = std::mem::take(&mut self.p.body);
        self.block(&mut body);
        self.p.body = body;
        for f in 0..self.p.fns.len() {
            let mut body = std::mem::take(&mut self.p.fns[f].body);
            self.block(&mut body);
            self.p.fns[f].body = body;
        }
        for i in 0..self.p.exprs.len() {
            let mut kind = std::mem::replace(&mut self.p.exprs[i].kind, TExprKind::Error);
            match &mut kind {
                TExprKind::If { then, els, .. } => {
                    self.block(then);
                    if let Some(b) = els {
                        self.block(b);
                    }
                }
                TExprKind::Match { arms, .. } => {
                    for a in arms {
                        self.block(&mut a.body);
                    }
                }
                TExprKind::Closure { body, .. } => self.block(body),
                _ => {}
            }
            self.p.exprs[i].kind = kind;
        }
    }

    /// `turn * 3 + 7`, written where `at` is.
    fn number(&mut self, n: &Number, at: TExprId) -> TExprId {
        let span = self.p.expr(at).span;
        let mut out: Option<TExprId> = None;
        for &(turn, one) in &n.turns {
            let mut part = self.p.add(TExprKind::Local(turn), INT, span);
            if one != 1 {
                let one = self.p.add(TExprKind::Number(one as f64), INT, span);
                part = self
                    .p
                    .add(TExprKind::Binary(BinOp::Mul, part, one), INT, span);
            }
            out = Some(match out {
                Some(sum) => self
                    .p
                    .add(TExprKind::Binary(BinOp::Add, sum, part), INT, span),
                None => part,
            });
        }
        if let Some(sum) = out
            && n.at == 0
        {
            return sum;
        }
        let size = self.p.add(TExprKind::Number(n.at.abs() as f64), INT, span);
        match out {
            Some(sum) => {
                let op = if n.at < 0 { BinOp::Sub } else { BinOp::Add };
                self.p.add(TExprKind::Binary(op, sum, size), INT, span)
            }
            None => size,
        }
    }

    fn block(&mut self, b: &mut Block) {
        let stmts = std::mem::take(&mut b.stmts);
        for mut s in stmts {
            match &mut s {
                TStmt::While { body, .. }
                | TStmt::Range { body, .. }
                | TStmt::Each { body, .. }
                | TStmt::On { body, .. }
                | TStmt::After { body, .. }
                | TStmt::Spawn { body, .. }
                | TStmt::Client { body, .. }
                | TStmt::Defer { body, .. } => self.block(body),
                _ => {}
            }
            match s {
                TStmt::Assign {
                    place: Place::Field(x, name),
                    value,
                    span,
                } if name == "Parent" && self.edits.children.contains_key(&x) => {
                    let ty = self.p.expr(x).ty;
                    let l = match self.p.expr(x).kind {
                        TExprKind::Local(l) => l,
                        _ => {
                            let l = self.p.locals.len() as LocalId;
                            self.p.locals.push(Local {
                                name: "child".into(),
                                ty,
                                mutable: false,
                                span,
                                side: Side::Both,
                                made: Made::Read,
                            });
                            b.stmts.push(TStmt::Let {
                                local: l,
                                value: x,
                                span,
                            });
                            l
                        }
                    };
                    let n = self.number(&self.edits.children[&x], x);
                    for (name, value) in [("LayoutOrder", n), (&name, value)] {
                        let held = self.p.add(TExprKind::Local(l), ty, span);
                        b.stmts.push(TStmt::Assign {
                            place: Place::Field(held, name.into()),
                            value,
                            span,
                        });
                    }
                }
                TStmt::Each { ref list, .. }
                | TStmt::Range { from: ref list, .. }
                | TStmt::While { cond: ref list, .. }
                    if self.edits.turns.contains_key(list) =>
                {
                    let turn = self.edits.turns[list];
                    self.count(s, turn, &mut b.stmts);
                }
                s => b.stmts.push(s),
            }
        }
    }

    /// A loop with its turn in `turn`: a list's own place, or counted.
    fn count(&mut self, mut s: TStmt, turn: LocalId, out: &mut Vec<TStmt>) {
        if let TStmt::Each {
            key,
            list,
            body,
            span,
            ..
        } = &mut s
            && self.p.walks_list(*list)
        {
            if let Some(k) = *key {
                let value = self.p.add(TExprKind::Local(k), INT, *span);
                let same = TStmt::Let {
                    local: turn,
                    value,
                    span: *span,
                };
                body.stmts.insert(0, same);
            } else {
                *key = Some(turn);
            }
            out.push(s);
            return;
        }
        let span = s.span();
        let turns = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name: "turns".into(),
            ty: INT,
            mutable: true,
            span,
            side: Side::Both,
            made: Made::Read,
        });
        let value = self.p.add(TExprKind::Number(0.0), INT, span);
        out.push(TStmt::Let {
            local: turns,
            value,
            span,
        });
        let held = self.p.add(TExprKind::Local(turns), INT, span);
        let one = self.p.add(TExprKind::Number(1.0), INT, span);
        let next = self
            .p
            .add(TExprKind::Binary(BinOp::Add, held, one), INT, span);
        let now = self.p.add(TExprKind::Local(turns), INT, span);
        if let TStmt::Each { body, .. } | TStmt::Range { body, .. } | TStmt::While { body, .. } =
            &mut s
        {
            let first = [
                TStmt::Assign {
                    place: Place::Local(turns),
                    value: next,
                    span,
                },
                TStmt::Let {
                    local: turn,
                    value: now,
                    span,
                },
            ];
            body.stmts.splice(0..0, first);
        }
        out.push(s);
    }
}

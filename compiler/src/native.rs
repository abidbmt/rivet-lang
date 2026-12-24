//! What the Luau marks `@native`: Roblox runs only that as native code, on its
//! servers, Android and Studio (platform/luau.md).
//!
//! What a step reaches comes first: all that a handler of each frame calls, and
//! all that calls in turn, also through a function value kept in a struct's
//! field, a list or a name. Of that, what runs inside the most loops leads.
//! Then what else has a loop, or is called in one. Last what only the start of
//! the game runs.
//!
//! Luau puts a script's native code in one block, and drops all of it, without a
//! word, when the block is full. So the writer counts what it wrote (`sizes`),
//! and leaves out from the end of that order until there is room (`Native::trim`).

use std::collections::{BTreeSet, HashMap, HashSet, VecDeque};

use crate::luau::has_loop;
use crate::typed::{
    At, Block, FnId, LocalId, Place, Program, Remote, ShowKey, StructId, TExprId, TExprKind, TStmt,
};
use crate::types::{Ty, TypeId};

/// The most native code a script may have, in bytes as `sizes` counts them.
/// Luau's block holds 4 MB: a script of 1,150 functions, 3.6 MB, ran native, and
/// one of 1,200 ran as bytecode, three times as slow (Luau 0.751, x64).
pub const MOST: usize = 3_400_000;

/// Bytes of native code for each word and sign of a function's Luau: 31 to 36 in
/// the servers and clients of five games, on x64.
const EACH: usize = 34;

/// How many loops around a function are told apart.
const MOST_LOOPS: u32 = 6;

/// A function, or a function value by where it is written.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum Code {
    Fn(FnId),
    Value(TExprId),
}

/// The functions written `@native`, those that matter most first.
pub struct Native {
    order: Vec<Code>,
    kept: HashSet<Code>,
}

impl Native {
    /// Of the module that `written` picks the top-level lines and functions of:
    /// what only the other side runs would take the room of what this one does.
    pub fn of(p: &Program, written: impl Fn(&TStmt) -> bool) -> Native {
        let here = Here::of(p, written);
        let values = Values::of(p);
        let step = values.reached(&here, &here.frames);
        let later = values.reached(&here, &here.handlers);
        let looped = values.looped(&here);
        let first: HashSet<Code> = step.iter().copied().collect();
        let after: HashSet<Code> = later.into_iter().collect();
        let rest = looped.iter().filter(|c| !first.contains(c));
        let (rest, start): (Vec<Code>, Vec<Code>) = rest.partition(|c| after.contains(c));
        let order: Vec<Code> = [step, rest, start].concat();
        let kept = order.iter().copied().collect();
        Native { order, kept }
    }

    pub fn runs(&self, f: FnId) -> bool {
        self.kept.contains(&Code::Fn(f))
    }

    pub fn value(&self, e: TExprId) -> bool {
        self.kept.contains(&Code::Value(e))
    }

    pub fn fns(&self) -> impl Iterator<Item = FnId> + '_ {
        self.kept.iter().filter_map(|c| match c {
            Code::Fn(f) => Some(*f),
            Code::Value(_) => None,
        })
    }

    /// Leaves out the last of the order, until so many bytes are gone. Gives
    /// whether any was left out.
    pub fn trim(&mut self, sizes: &HashMap<String, usize>, names: &[String], over: usize) -> bool {
        let mut gone = 0;
        let mut any = false;
        while gone < over
            && let Some(c) = self.order.pop()
        {
            self.kept.remove(&c);
            any = true;
            if let Code::Fn(f) = c {
                gone += sizes.get(&names[f as usize]).copied().unwrap_or(0);
            }
        }
        any
    }
}

/// How large each native function of a script becomes, by its name, and all of
/// them together. `functions` are the script's, each with the lines of its
/// `function` and its `end`; the first is the script itself.
pub fn sizes(
    text: &str,
    functions: &[crate::luau::limits::Function],
) -> (HashMap<String, usize>, usize) {
    let mut starts: HashMap<usize, Vec<usize>> = HashMap::new();
    for (i, f) in functions.iter().enumerate().skip(1) {
        starts.entry(f.line as usize).or_default().push(i);
    }
    let mut words = vec![0; functions.len()];
    let mut native = vec![false; functions.len()];
    // The functions a line is inside, the innermost last.
    let mut inside: Vec<usize> = Vec::new();
    for (n, line) in text.lines().enumerate().map(|(n, l)| (n + 1, l)) {
        while let Some(&i) = inside.last()
            && (functions[i].end as usize) < n
        {
            inside.pop();
        }
        for &i in starts.get(&n).into_iter().flatten() {
            native[i] = line.contains("@native ");
            inside.push(i);
        }
        if let Some(&i) = inside.last() {
            words[i] += words_in(line);
        }
    }
    let mut each = HashMap::new();
    let mut all = 0;
    for (i, f) in functions.iter().enumerate() {
        if native[i] {
            let size = words[i] * EACH;
            all += size;
            if let Some(name) = &f.name {
                *each.entry(name.clone()).or_default() += size;
            }
        }
    }
    (each, all)
}

/// The words, numbers, texts and signs of a line of Luau, without its comment.
fn words_in(line: &str) -> usize {
    let mut count = 0;
    let mut chars = line.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            _ if c.is_whitespace() => {}
            '-' if chars.peek() == Some(&'-') => break,
            '"' | '`' => {
                count += 1;
                while let Some(d) = chars.next() {
                    match d {
                        '\\' => {
                            chars.next();
                        }
                        _ if d == c => break,
                        _ => {}
                    }
                }
            }
            _ if c.is_alphanumeric() || c == '_' => {
                count += 1;
                while chars
                    .next_if(|d| d.is_alphanumeric() || *d == '_' || *d == '.' && c.is_numeric())
                    .is_some()
                {}
            }
            _ => count += 1,
        }
    }
    count
}

/// Whether Roblox fires an event in each frame.
pub fn each_frame(p: &Program, signal: TExprId) -> bool {
    let TExprKind::Field(o, name) = &p.expr(signal).kind else {
        return false;
    };
    matches!(&p.expr(*o).kind, TExprKind::Service(s) if s == "RunService")
        && matches!(
            name.as_str(),
            "Heartbeat"
                | "Stepped"
                | "RenderStepped"
                | "PreSimulation"
                | "PostSimulation"
                | "PreAnimation"
                | "PreRender"
        )
}

/// Whether an event brings what each player sends in each frame: an
/// UnreliableRemoteEvent's.
fn each_message(p: &Program, signal: TExprId) -> bool {
    let TExprKind::Field(o, _) = &p.expr(signal).kind else {
        return false;
    };
    let class = p.types.class_of(p.expr(*o).ty);
    class.is_some_and(|c| crate::roblox::api().classes[c as usize].name == "UnreliableRemoteEvent")
}

/// Whether a loop goes round about once a frame: `await task.wait()`, or of up to
/// a quarter of a second.
fn waits_a_frame(p: &Program, body: &Block) -> bool {
    let mut found = false;
    p.walk_block(body, &mut |at| {
        if let At::Expr(e) = at {
            match &p.expr(e).kind {
                TExprKind::Closure { .. } => return false,
                TExprKind::Static(path, args) if path == "task.wait" => {
                    found |= match args.first().map(|&a| &p.expr(a).kind) {
                        None => true,
                        Some(TExprKind::Number(n)) => *n <= 0.25,
                        Some(_) => false,
                    }
                }
                TExprKind::EventWait(signal) => found |= each_frame(p, *signal),
                _ => {}
            }
        }
        !matches!(at, At::Stmt(TStmt::Fn { .. }))
    });
    found
}

/// Where a walk through what runs begins.
enum Root<'a> {
    Block(&'a Block),
    Value(TExprId),
    Code(Code),
}

/// What one side's module holds.
#[derive(Default)]
struct Here<'a> {
    codes: BTreeSet<Code>,
    /// What runs in each frame, or more often.
    frames: Vec<Root<'a>>,
    /// What runs once the game has begun: handlers, timers, messages, screens
    /// and tests.
    handlers: Vec<Root<'a>>,
}

impl<'a> Here<'a> {
    fn of(p: &'a Program, written: impl Fn(&TStmt) -> bool) -> Here<'a> {
        let clock = p.shows.iter().position(|k| matches!(k, ShowKey::Clock));
        let mut here = Here::default();
        for s in p.body.stmts.iter().filter(|s| written(s)) {
            p.walk_stmt(s, &mut |at| {
                match at {
                    At::Stmt(TStmt::Fn { f, .. }) => {
                        let code = Code::Fn(*f);
                        let f = &p.fns[*f as usize];
                        here.codes.insert(code);
                        if f.latest {
                            here.frames.push(Root::Code(code));
                        }
                        if f.remote != Remote::No || f.ruling.is_some() || f.test.is_some() {
                            here.handlers.push(Root::Code(code));
                        }
                    }
                    At::Stmt(TStmt::On { signal, body, .. }) => {
                        if each_frame(p, *signal) || each_message(p, *signal) {
                            here.frames.push(Root::Block(body));
                        }
                        here.handlers.push(Root::Block(body));
                    }
                    At::Stmt(TStmt::After { body, .. }) => here.handlers.push(Root::Block(body)),
                    At::Stmt(TStmt::While { body, .. }) if waits_a_frame(p, body) => {
                        here.frames.push(Root::Block(body))
                    }
                    At::Stmt(_) => {}
                    At::Expr(e) => {
                        match &p.expr(e).kind {
                            TExprKind::Closure { .. } => {
                                here.codes.insert(Code::Value(e));
                            }
                            // What a property that follows the clock works out.
                            TExprKind::Follow(shows, f)
                                if clock.is_some_and(|c| shows.contains(&(c as u32))) =>
                            {
                                here.frames.push(Root::Value(*f))
                            }
                            _ => {}
                        }
                        if p.blocks.contains_key(&e) {
                            here.handlers.push(Root::Value(e));
                        }
                    }
                }
                true
            });
        }
        here
    }
}

/// A place that keeps a function: a name, a field of a struct, whichever struct
/// it is, or what a function gives. A list's or a map's functions are counted as
/// kept where the list is.
#[derive(Clone, PartialEq, Eq, Hash)]
enum Spot {
    Local(LocalId),
    Field(StructId, String),
    Gives(FnId),
}

/// Which functions each place may keep.
struct Values<'a> {
    p: &'a Program,
    held: HashMap<Spot, BTreeSet<Code>>,
}

impl<'a> Values<'a> {
    fn of(p: &'a Program) -> Values<'a> {
        let mut values = Values {
            p,
            held: HashMap::new(),
        };
        let mut into: Vec<(Spot, TExprId)> = Vec::new();
        // Calls of a function value that are given function values.
        let mut calls: Vec<(TExprId, &[TExprId])> = Vec::new();
        for (s, def) in p.structs.iter().enumerate() {
            for (name, ty, default) in &def.fields {
                if let Some(e) = default
                    && values.holds_fn(*ty)
                {
                    into.push((Spot::Field(s as StructId, name.clone()), *e));
                }
            }
        }
        for b in crate::effects::all_blocks(p) {
            for s in &b.stmts {
                match s {
                    TStmt::Let { local, value, .. } => into.push((Spot::Local(*local), *value)),
                    TStmt::Assign { place, value, .. } => {
                        let spot = match place {
                            Place::Local(l) => Some(Spot::Local(*l)),
                            Place::Field(o, name) => values.field(*o, name),
                            Place::Index(o, _) | Place::ListIndex(o, _) => values.spot(*o),
                        };
                        into.extend(spot.map(|s| (s, *value)));
                    }
                    TStmt::Each { var, list, .. } => {
                        into.extend(var.map(|l| (Spot::Local(l), *list)));
                    }
                    _ => {}
                }
            }
        }
        for x in &p.exprs {
            match &x.kind {
                TExprKind::Call(f, args) => match p.expr(*f).kind {
                    TExprKind::Fn(g) => {
                        let params = &p.fns[g as usize].params;
                        into.extend(params.iter().map(|&l| Spot::Local(l)).zip(args.clone()));
                    }
                    _ => calls.push((*f, args)),
                },
                TExprKind::NewStruct(s, fields) => {
                    let fields = fields.iter();
                    into.extend(fields.map(|(n, v)| (Spot::Field(*s, n.clone()), *v)));
                }
                TExprKind::Push(list, v) => into.extend(values.spot(*list).map(|s| (s, *v))),
                TExprKind::If {
                    cond,
                    bind: Some(l),
                    ..
                } => into.push((Spot::Local(*l), *cond)),
                _ => {}
            }
        }
        for (f, func) in p.fns.iter().enumerate() {
            if values.holds_fn(func.ret) {
                let gives = given_back(p, &func.body);
                into.extend(gives.into_iter().map(|e| (Spot::Gives(f as FnId), e)));
            }
        }
        into.retain(|(_, e)| values.holds_fn(p.expr(*e).ty));
        calls.retain(|(_, args)| args.iter().any(|&a| values.holds_fn(p.expr(a).ty)));
        loop {
            let mut grew = false;
            for (spot, e) in &into {
                grew |= values.keep(spot.clone(), *e);
            }
            for (f, args) in &calls {
                for code in values.codes(*f) {
                    let params = match code {
                        Code::Fn(g) => &p.fns[g as usize].params,
                        Code::Value(c) => match &p.expr(c).kind {
                            TExprKind::Closure { params, .. } => params,
                            _ => continue,
                        },
                    };
                    for (&l, &a) in params.iter().zip(*args) {
                        grew |= values.keep(Spot::Local(l), a);
                    }
                }
            }
            if !grew {
                return values;
            }
        }
    }

    /// Whether a value of a type may be a function, or hold some at once.
    fn holds_fn(&self, ty: TypeId) -> bool {
        match self.p.types.get(ty) {
            Ty::Fn(..) | Ty::Block(_) => true,
            Ty::Optional(t) | Ty::List(t) | Ty::Map(_, t) | Ty::Set(t) => self.holds_fn(*t),
            Ty::Tuple(ts) => ts.iter().any(|&t| self.holds_fn(t)),
            _ => false,
        }
    }

    fn field(&self, o: TExprId, name: &str) -> Option<Spot> {
        let ty = self.p.types.strip_optional(self.p.expr(o).ty);
        match self.p.types.get(ty) {
            Ty::Struct(s, _) => Some(Spot::Field(*s, name.to_string())),
            _ => None,
        }
    }

    /// The place an expression names.
    fn spot(&self, e: TExprId) -> Option<Spot> {
        match &self.p.expr(e).kind {
            TExprKind::Local(l) => Some(Spot::Local(*l)),
            TExprKind::Field(o, name) => self.field(*o, name),
            TExprKind::Index(o, _) | TExprKind::ListIndex(o, _) => self.spot(*o),
            _ => None,
        }
    }

    fn keep(&mut self, spot: Spot, e: TExprId) -> bool {
        let codes = self.codes(e);
        if codes.is_empty() {
            return false;
        }
        let held = self.held.entry(spot).or_default();
        let before = held.len();
        held.extend(codes);
        held.len() > before
    }

    /// The functions a value may be, or hold.
    fn codes(&self, e: TExprId) -> BTreeSet<Code> {
        let mut out = BTreeSet::new();
        self.collect(e, &mut out);
        out
    }

    fn collect(&self, e: TExprId, out: &mut BTreeSet<Code>) {
        let p = self.p;
        let held = |s: Spot, out: &mut BTreeSet<Code>| {
            out.extend(self.held.get(&s).into_iter().flatten().copied());
        };
        match &p.expr(e).kind {
            TExprKind::Fn(f) if p.fns[*f as usize].remote == Remote::No => {
                out.insert(Code::Fn(*f));
            }
            TExprKind::Closure { .. } => {
                out.insert(Code::Value(e));
            }
            TExprKind::Local(l) => held(Spot::Local(*l), out),
            TExprKind::Field(o, name) => {
                if let Some(s) = self.field(*o, name) {
                    held(s, out);
                }
            }
            TExprKind::Call(f, _) => {
                if let TExprKind::Fn(g) = p.expr(*f).kind {
                    held(Spot::Gives(g), out);
                }
            }
            TExprKind::If { .. } | TExprKind::Match { .. } => {
                for tail in p.inner_blocks(e).into_iter().filter_map(|b| b.tail) {
                    self.collect(tail, out);
                }
            }
            _ => {
                for c in p.children(e) {
                    if self.holds_fn(p.expr(c).ty) {
                        self.collect(c, out);
                    }
                }
            }
        }
    }

    /// What the lines of a block call or run, those of the function values
    /// written in it included, in the order they are written, each with the
    /// loops of the block it is inside. A handler or a timer begun in it runs by
    /// itself.
    fn called_in(&self, b: &Block, loops: u32, out: &mut Vec<(Code, u32)>) {
        self.p.walk_block(b, &mut |at| {
            match at {
                At::Stmt(TStmt::On { .. } | TStmt::After { .. } | TStmt::Fn { .. }) => {
                    return false;
                }
                At::Stmt(
                    TStmt::While { body, .. }
                    | TStmt::Range { body, .. }
                    | TStmt::Each { body, .. },
                ) => self.called_in(body, loops + 1, out),
                At::Stmt(_) => {}
                At::Expr(e) => self.called_by(e, loops, out),
            }
            true
        });
    }

    /// What one expression calls or runs, what is inside it aside.
    fn called_by(&self, e: TExprId, loops: u32, out: &mut Vec<(Code, u32)>) {
        let (codes, loops) = match &self.p.expr(e).kind {
            TExprKind::Call(f, _) => (self.codes(*f), loops),
            TExprKind::Retain(_, f) | TExprKind::Sort(_, f) | TExprKind::ListFn(_, _, f) => {
                (self.codes(*f), loops + 1)
            }
            TExprKind::Static(_, args) | TExprKind::Method(_, _, args) => {
                let given = args.iter().filter(|&&a| self.holds_fn(self.p.expr(a).ty));
                (given.flat_map(|&a| self.codes(a)).collect(), loops)
            }
            TExprKind::Closure { .. } => (BTreeSet::from([Code::Value(e)]), loops),
            _ => return,
        };
        out.extend(codes.into_iter().map(|c| (c, loops)));
    }

    fn body(&self, c: Code) -> Option<&'a Block> {
        match c {
            Code::Fn(f) => Some(&self.p.fns[f as usize].body),
            Code::Value(e) => match &self.p.expr(e).kind {
                TExprKind::Closure { body, .. } => Some(body),
                _ => None,
            },
        }
    }

    /// All that runs from some places on: first what runs most often, which is
    /// what the most loops are around on its way there, and of those the nearest.
    fn reached(&self, here: &Here, roots: &[Root<'a>]) -> Vec<Code> {
        let mut order = Vec::new();
        let mut loops: HashMap<Code, u32> = HashMap::new();
        let mut next: VecDeque<Code> = VecDeque::new();
        let mut called = Vec::new();
        for r in roots {
            match r {
                Root::Block(b) => self.called_in(b, 0, &mut called),
                Root::Value(e) => called.extend(self.codes(*e).into_iter().map(|c| (c, 0))),
                Root::Code(c) => called.push((*c, 0)),
            }
        }
        loop {
            for (c, n) in called.drain(..) {
                // A function that calls itself in a loop would have more each time.
                let n = n.min(MOST_LOOPS);
                let before = loops.get(&c);
                if here.codes.contains(&c) && before.is_none_or(|&b| b < n) {
                    if before.is_none() {
                        order.push(c);
                    }
                    loops.insert(c, n);
                    next.push_back(c);
                }
            }
            let Some(c) = next.pop_front() else {
                break;
            };
            if let Some(b) = self.body(c) {
                self.called_in(b, loops[&c], &mut called);
            }
        }
        // A loop of its own counts as one around it: most of its work is in there.
        let own = |c| self.body(c).is_some_and(|b| has_loop(self.p, b)) as u32;
        order.sort_by_cached_key(|&c| std::cmp::Reverse(loops[&c] + own(c)));
        order
    }

    /// Each function with a loop of its own, and each called inside such a
    /// loop, and inside those, in the order of the program.
    fn looped(&self, here: &Here) -> BTreeSet<Code> {
        let p = self.p;
        let own = here.codes.iter().copied();
        let mut all: BTreeSet<Code> = own
            .filter(|&c| self.body(c).is_some_and(|b| has_loop(p, b)))
            .collect();
        let mut next: Vec<Code> = all.iter().copied().collect();
        while let Some(c) = next.pop() {
            let Some(body) = self.body(c) else {
                continue;
            };
            let mut called = Vec::new();
            for b in crate::effects::blocks_within(p, body) {
                for s in &b.stmts {
                    if let TStmt::While { body, .. }
                    | TStmt::Range { body, .. }
                    | TStmt::Each { body, .. } = s
                    {
                        self.called_in(body, 0, &mut called);
                    }
                }
            }
            p.each_expr_in_block(body, &mut |e| {
                if let Some(each) = p.in_place_fn(e) {
                    self.called_in(each, 0, &mut called);
                }
            });
            let called = called.into_iter().map(|(c, _)| c);
            next.extend(called.filter(|&c| here.codes.contains(&c) && all.insert(c)));
        }
        all
    }
}

/// The values a function gives back: its last, and each `return`'s.
fn given_back(p: &Program, body: &Block) -> Vec<TExprId> {
    let mut out: Vec<TExprId> = body.tail.into_iter().collect();
    p.walk_block(body, &mut |at| match at {
        At::Expr(e) => match &p.expr(e).kind {
            TExprKind::Closure { .. } => false,
            TExprKind::Return(v) => {
                out.extend(*v);
                true
            }
            _ => true,
        },
        At::Stmt(s) => !matches!(s, TStmt::Fn { .. }),
    });
    out
}

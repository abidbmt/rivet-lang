//! Checks proven never to fire (hard limit 2): an int's `//` or `%` by a
//! value that is never 0, and a list's place whose index is always one of
//! the list's places, are written without their test.
//!
//! A walk over each body, in the order it runs, keeps what is known of the
//! ints it reads, each by its key ([`crate::share`]'s): the least and the
//! most it can be, whether it is never 0, whether it is surely a number, not
//! NaN, and at most which list's length plus how much. It learns from:
//!
//! - numbers written out, and a list's length, which is at least 0;
//! - `for i in a..b`, whose `i` is from `a` to `b`: in `for i in
//!   1..xs.len()`, `i` is at most `xs.len()` while the loop cannot change
//!   that length;
//! - a test: after `if n == 0 { return }`, `n` is never 0, and inside `if
//!   xs.len() > 0 { ... }` the length is at least 1;
//! - `+`, `-` and `*` of what it knows, `%` by a value at least 1, and
//!   `math.min` and `math.max`;
//! - a function whose every value given back is known, such as one that
//!   gives 3, 2 or 1 from a `match`.
//!
//! What it knows of a key dies when code that could change the key runs, as
//! a shared read does ([`crate::effects`] says what). After branches, it
//! knows what every way that goes on knows: an `if` whose branch ends in
//! `return`, `break`, `continue` or `error` leaves what the other way knows.
//! A handler, a timer, a `spawn` block or a function value starts knowing
//! nothing.
//!
//! An int may be NaN or an infinity after a product too big for it, and a
//! test that is false says nothing of a NaN. So a place's index must surely
//! be a number, and `%` gives a known range only for a value within 2^53,
//! where Luau's `a - floor(a / b) * b` is exact.

use crate::fast::HashMap;

use crate::effects::{Analysis, Effects};
use crate::share::{Key, key};
use crate::typed::*;
use crate::types::INT;

/// Past this either way, an int's sums lose their last digits.
const WHOLE: f64 = 9007199254740992.0;

/// What is known of an int. The bounds hold when it is a number: NaN is
/// within no bounds.
#[derive(Clone, Debug, PartialEq)]
struct Known {
    lo: f64,
    hi: f64,
    /// At most a list's length (its key) plus this.
    len: Option<(Key, f64)>,
    /// Never 0, NaN included.
    nonzero: bool,
    /// Surely a number, not NaN.
    number: bool,
    /// The same value as this key, while the key lives: `let n = xs.len()`.
    same: Option<Key>,
}

impl Known {
    fn any() -> Known {
        Known {
            lo: f64::NEG_INFINITY,
            hi: f64::INFINITY,
            len: None,
            nonzero: false,
            number: false,
            same: None,
        }
    }

    fn exact(n: f64) -> Known {
        Known {
            lo: n,
            hi: n,
            len: None,
            nonzero: n != 0.0,
            number: !n.is_nan(),
            same: None,
        }
    }

    /// A list's length.
    fn length(k: &Key) -> Known {
        Known {
            lo: 0.0,
            len: Some((k.clone(), 0.0)),
            number: true,
            ..Known::any()
        }
    }

    fn never_zero(&self) -> bool {
        self.nonzero || self.lo > 0.0 || self.hi < 0.0
    }

    /// Surely a number, and never an infinity.
    fn finite(&self) -> bool {
        self.number
            && self.lo > f64::NEG_INFINITY
            && (self.hi < f64::INFINITY || self.len.is_some())
    }

    /// One of two values, as after two branches: what is known of both.
    fn join(&self, o: &Known) -> Known {
        Known {
            lo: self.lo.min(o.lo),
            hi: self.hi.max(o.hi),
            len: match (&self.len, &o.len) {
                (Some((a, x)), Some((b, y))) if a == b => Some((a.clone(), x.max(*y))),
                _ => None,
            },
            nonzero: self.never_zero() && o.never_zero(),
            number: self.number && o.number,
            same: if self.same == o.same {
                self.same.clone()
            } else {
                None
            },
        }
    }

    /// Both are known of one value.
    fn and(&self, o: &Known) -> Known {
        Known {
            lo: self.lo.max(o.lo),
            hi: self.hi.min(o.hi),
            len: match (&self.len, &o.len) {
                (Some((a, x)), Some((b, y))) if a == b => Some((a.clone(), x.min(*y))),
                (Some(l), _) | (None, Some(l)) => Some(l.clone()),
                (None, None) => None,
            },
            nonzero: self.nonzero || o.nonzero,
            number: self.number || o.number,
            same: self.same.clone().or_else(|| o.same.clone()),
        }
    }

    fn neg(&self) -> Known {
        Known {
            lo: -self.hi,
            hi: -self.lo,
            len: None,
            nonzero: self.never_zero(),
            number: self.number,
            same: None,
        }
    }

    fn add(&self, o: &Known) -> Known {
        // An infinity of each sign gives NaN: no bound then.
        let lo = self.lo + o.lo;
        let hi = self.hi + o.hi;
        let shift = |l: &Option<(Key, f64)>, by: f64| {
            l.as_ref()
                .filter(|_| by.is_finite())
                .map(|(k, d)| (k.clone(), d + by))
        };
        Known {
            lo: if lo.is_nan() { f64::NEG_INFINITY } else { lo },
            hi: if hi.is_nan() { f64::INFINITY } else { hi },
            len: shift(&self.len, o.hi).or_else(|| shift(&o.len, self.hi)),
            nonzero: false,
            number: self.number && o.number && (self.finite() || o.finite()),
            same: None,
        }
    }

    fn mul(&self, o: &Known) -> Known {
        let bounded = [self.lo, self.hi, o.lo, o.hi].iter().all(|b| b.is_finite());
        let (lo, hi) = if bounded {
            let ps = [
                self.lo * o.lo,
                self.lo * o.hi,
                self.hi * o.lo,
                self.hi * o.hi,
            ];
            (
                ps.iter().copied().fold(f64::INFINITY, f64::min),
                ps.iter().copied().fold(f64::NEG_INFINITY, f64::max),
            )
        } else {
            (f64::NEG_INFINITY, f64::INFINITY)
        };
        Known {
            lo,
            hi,
            len: None,
            // Two whole numbers that are not 0 are each at least 1 across.
            nonzero: self.never_zero() && o.never_zero(),
            number: self.finite() && o.finite(),
            same: None,
        }
    }

    /// `a % n`: Luau's `a - floor(a / n) * n`, from 0 to `n - 1` for an `n`
    /// at least 1 and an `a` within 2^53.
    fn modulo(&self, n: &Known) -> Known {
        let exact = self.number && self.lo >= -WHOLE && self.hi <= WHOLE;
        if !(exact && n.number && n.lo >= 1.0 && (n.hi <= WHOLE || n.len.is_some())) {
            return Known::any();
        }
        Known {
            lo: 0.0,
            hi: n.hi - 1.0,
            len: n.len.as_ref().map(|(k, d)| (k.clone(), d - 1.0)),
            nonzero: false,
            number: true,
            same: None,
        }
    }
}

/// What is known where the walk is: by key.
#[derive(Clone, Default)]
struct Env {
    known: HashMap<Key, Known>,
}

impl Env {
    /// Forgets what code with these effects could change.
    fn kill(&mut self, e: &Effects) {
        self.known.retain(|k, _| !k.killed_by(e));
        for v in self.known.values_mut() {
            if v.len.as_ref().is_some_and(|(l, _)| l.killed_by(e)) {
                v.len = None;
            }
            if v.same.as_ref().is_some_and(|s| s.killed_by(e)) {
                v.same = None;
            }
        }
    }

    /// After two ways that both go on: what both know.
    fn meet(&self, o: &Env) -> Env {
        Env {
            known: self
                .known
                .iter()
                .filter_map(|(k, a)| o.known.get(k).map(|b| (k.clone(), a.join(b))))
                .collect(),
        }
    }

    fn learn(&mut self, k: Key, f: Known) {
        let v = match self.known.get(&k) {
            Some(old) => old.and(&f),
            None => f,
        };
        self.known.insert(k, v);
    }
}

struct Walk<'a> {
    p: &'a Program,
    a: &'a Analysis,
    /// What each function gives back, when known.
    gives: &'a [Option<Known>],
    /// Whether to note the checks proven.
    mark: bool,
    proven: Proven,
    /// The values given back by `return` in the function walked.
    returned: Vec<Known>,
}

/// Finds the checks that never fire, into `p.proven`. Gives what the code
/// changes, which that took.
pub fn prove(p: &mut Program) -> Analysis {
    let a = Analysis::new(p);
    let prog: &Program = p;
    // What each function gives back: known once every function it calls is,
    // so a few rounds; each round's answer holds, so stopping early is safe.
    let mut gives: Vec<Option<Known>> = vec![None; prog.fns.len()];
    for _ in 0..16 {
        let mut next = gives.clone();
        for (f, func) in prog.fns.iter().enumerate() {
            if func.ret != INT || func.remote != Remote::No {
                continue;
            }
            let mut w = Walk {
                p: prog,
                a: &a,
                gives: &gives,
                mark: false,
                proven: Proven::default(),
                returned: Vec::new(),
            };
            // Bounds only: a length or a key names the function's own values.
            next[f] = w.function(&func.body).map(|k| Known {
                len: None,
                same: None,
                ..k
            });
        }
        if next == gives {
            break;
        }
        gives = next;
    }
    let mut w = Walk {
        p: prog,
        a: &a,
        gives: &gives,
        mark: true,
        proven: Proven::default(),
        returned: Vec::new(),
    };
    w.block(&mut Env::default(), &prog.body);
    for func in &prog.fns {
        w.function(&func.body);
    }
    let proven = w.proven;
    p.proven = proven;
    a
}

impl Walk<'_> {
    /// A body that runs on its own, knowing nothing at its start: what it
    /// gives back, when every value it can give is known.
    fn function(&mut self, body: &Block) -> Option<Known> {
        let outer = std::mem::take(&mut self.returned);
        let tail = self.block(&mut Env::default(), body);
        let mut all = std::mem::replace(&mut self.returned, outer);
        all.extend(tail);
        let first = all.first()?.clone();
        Some(all[1..].iter().fold(first, |a, b| a.join(b)))
    }

    /// A block's value, or `None` when it never goes on past its end.
    fn block(&mut self, env: &mut Env, b: &Block) -> Option<Known> {
        for s in &b.stmts {
            if !self.stmt(env, s) {
                return None;
            }
        }
        match b.tail {
            Some(t) => self.expr(env, t),
            None => Some(Known::any()),
        }
    }

    fn kill(&self, env: &mut Env, e: &Effects) {
        if !env.known.is_empty() {
            env.kill(e);
        }
    }

    /// Whether the walk goes on past it.
    fn stmt(&mut self, env: &mut Env, s: &TStmt) -> bool {
        let p = self.p;
        let a = self.a;
        match s {
            TStmt::Let { local, value, .. } => {
                let Some(mut v) = self.expr(env, *value) else {
                    return false;
                };
                let l = &p.locals[*local as usize];
                if l.ty == INT {
                    v.same = None;
                    if !l.mutable {
                        v.same = key(p, *value).filter(|k| !matches!(k, Key::Num(_)));
                    }
                    env.known.insert(Key::Local(*local), v);
                }
                true
            }
            TStmt::Expr { expr, .. } => self.expr(env, *expr).is_some(),
            TStmt::Assign { place, value, .. } => {
                let (list, index) = match place {
                    Place::Local(_) => (None, None),
                    Place::Field(o, _) => {
                        if self.expr(env, *o).is_none() {
                            return false;
                        }
                        (None, None)
                    }
                    Place::Index(o, k) => {
                        if self.expr(env, *o).is_none() || self.expr(env, *k).is_none() {
                            return false;
                        }
                        (None, None)
                    }
                    Place::ListIndex(o, k) => {
                        if self.expr(env, *o).is_none() {
                            return false;
                        }
                        let Some(rk) = self.expr(env, *k) else {
                            return false;
                        };
                        (Some(*o), Some((*k, rk)))
                    }
                };
                let Some(v) = self.expr(env, *value) else {
                    return false;
                };
                // The place is tested after the value is worked out.
                if let (Some(o), Some((k, rk))) = (list, index)
                    && self.mark
                    && self.in_range(env, o, k, &rk, Some(*value))
                {
                    self.proven.in_range_set.insert(k);
                }
                let w = a.write(p, place);
                self.kill(env, &w);
                if let Place::Local(l) = place
                    && p.locals[*l as usize].ty == INT
                {
                    env.known.insert(Key::Local(*l), Known { same: None, ..v });
                }
                true
            }
            TStmt::While { cond, body, .. } => {
                let mut eff = a.expr(p, *cond);
                eff.add(&a.block(p, body));
                self.kill(env, &eff);
                let mut inner = env.clone();
                if self.expr(&mut inner, *cond).is_none() {
                    return false;
                }
                self.learn(&mut inner, *cond, true);
                self.block(&mut inner, body);
                true
            }
            TStmt::Range {
                var,
                from,
                to,
                body,
                ..
            } => {
                let Some(rf) = self.expr(env, *from) else {
                    return false;
                };
                let Some(rt) = self.expr(env, *to) else {
                    return false;
                };
                let eff = a.block(p, body);
                self.kill(env, &eff);
                let mut inner = env.clone();
                if let Some(v) = var {
                    // From `a` up to `b` by 1, always a number: a NaN end runs
                    // no turn.
                    let i = Known {
                        lo: rf.lo,
                        hi: rt.hi,
                        len: rt.len.filter(|(l, _)| !l.killed_by(&eff)),
                        nonzero: false,
                        number: true,
                        same: None,
                    };
                    inner.known.insert(Key::Local(*v), i);
                }
                self.block(&mut inner, body);
                true
            }
            TStmt::Each {
                key, list, body, ..
            } => {
                if self.expr(env, *list).is_none() {
                    return false;
                }
                let eff = a.block(p, body);
                self.kill(env, &eff);
                let mut inner = env.clone();
                // Over `enumerate()`, each place counts up from 1.
                if let Some(k) = key
                    && p.walks_list(*list)
                {
                    let i = Known {
                        lo: 1.0,
                        hi: f64::INFINITY,
                        len: None,
                        nonzero: true,
                        number: true,
                        same: None,
                    };
                    inner.known.insert(Key::Local(*k), i);
                }
                self.block(&mut inner, body);
                true
            }
            TStmt::On {
                signal,
                until,
                body,
                ..
            } => {
                if self.expr(env, *signal).is_none() {
                    return false;
                }
                if let Some(u) = until
                    && self.expr(env, *u).is_none()
                {
                    return false;
                }
                // It may run at once, for what is there already.
                let eff = a.stmt(p, s);
                self.kill(env, &eff);
                self.function(body);
                true
            }
            TStmt::After {
                delay, until, body, ..
            } => {
                if self.expr(env, *delay).is_none() {
                    return false;
                }
                if let Some(u) = until
                    && self.expr(env, *u).is_none()
                {
                    return false;
                }
                self.function(body);
                true
            }
            TStmt::Spawn { until, body, .. } => {
                if let Some(u) = until
                    && self.expr(env, *u).is_none()
                {
                    return false;
                }
                let eff = a.stmt(p, s);
                self.kill(env, &eff);
                self.function(body);
                true
            }
            // Runs when the block ends; what it changes is forgotten here
            // already, as a shared read does.
            TStmt::Defer { body, .. } => {
                let eff = a.stmt(p, s);
                self.kill(env, &eff);
                self.function(body);
                true
            }
            TStmt::Client { body, .. } => {
                self.function(body);
                true
            }
            TStmt::Fn { .. } => true,
        }
    }

    /// What is known of a key's value here.
    fn of_key(&self, env: &Env, k: &Key) -> Known {
        let mut v = match k {
            Key::Len(..) => Known::length(k),
            Key::Num(n) => Known::exact(f64::from_bits(*n)),
            _ => Known::any(),
        };
        if let Some(f) = env.known.get(k) {
            v = v.and(f);
            if let Some(s) = &f.same {
                let mut of_same = match s {
                    Key::Len(..) => Known::length(s),
                    _ => Known::any(),
                };
                if let Some(g) = env.known.get(s) {
                    of_same = of_same.and(g);
                }
                v = v.and(&Known {
                    same: None,
                    ..of_same
                });
            }
        }
        v
    }

    /// Whether `list[index]` is always one of the list's places, with the
    /// index known as `ri`: at least 1, at most the length, and a number.
    /// The length is the one when the place is read, after the index and,
    /// for a write, the value are worked out.
    fn in_range(
        &self,
        env: &Env,
        list: TExprId,
        index: TExprId,
        ri: &Known,
        value: Option<TExprId>,
    ) -> bool {
        if !ri.number || ri.lo < 1.0 {
            return false;
        }
        let p = self.p;
        let Some(lk) = key(p, list) else {
            return false;
        };
        let len = Key::Len(Box::new(lk), p.expr(list).ty);
        // The list read first may not be the list its name holds after.
        if len.killed_by(&self.a.expr(p, index))
            || value.is_some_and(|v| len.killed_by(&self.a.expr(p, v)))
        {
            return false;
        }
        if let Some((k, d)) = &ri.len
            && *k == len
            && *d <= 0.0
        {
            return true;
        }
        ri.hi <= self.of_key(env, &len).lo
    }

    /// Learns what `cond` being `truth` says.
    fn learn(&self, env: &mut Env, cond: TExprId, truth: bool) {
        let p = self.p;
        match &p.expr(cond).kind {
            TExprKind::Not(c) => self.learn(env, *c, !truth),
            TExprKind::Binary(BinOp::And, a, b) if truth => {
                self.learn(env, *a, true);
                let eff = self.a.expr(p, *b);
                self.kill(env, &eff);
                self.learn(env, *b, true);
            }
            TExprKind::Binary(BinOp::Or, a, b) if !truth => {
                self.learn(env, *a, false);
                let eff = self.a.expr(p, *b);
                self.kill(env, &eff);
                self.learn(env, *b, false);
            }
            TExprKind::Binary(
                op @ (BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge),
                a,
                b,
            ) => {
                let (side, op, n) = match (&p.expr(*a).kind, &p.expr(*b).kind) {
                    (_, TExprKind::Number(n)) => (*a, *op, *n),
                    (TExprKind::Number(n), _) => (*b, flip(*op), *n),
                    _ => return,
                };
                if p.expr(side).ty != INT || !n.is_finite() {
                    return;
                }
                let Some(k) = key(p, side) else {
                    return;
                };
                // A comparison that holds says its values are numbers; one
                // that fails may have failed on NaN, but for `!=`.
                let number = if truth {
                    op != BinOp::Ne
                } else {
                    op == BinOp::Ne
                };
                let op = if truth { op } else { negate(op) };
                let now = self.of_key(env, &k);
                let mut f = Known {
                    number,
                    ..Known::any()
                };
                match op {
                    BinOp::Eq => {
                        f.lo = n;
                        f.hi = n;
                        f.nonzero = n != 0.0;
                    }
                    BinOp::Ne => {
                        f.nonzero = n == 0.0;
                        // An int is whole: past a bound that it is not.
                        if now.lo == n {
                            f.lo = n + 1.0;
                        }
                        if now.hi == n {
                            f.hi = n - 1.0;
                        }
                    }
                    BinOp::Lt => f.hi = n.ceil() - 1.0,
                    BinOp::Le => f.hi = n.floor(),
                    BinOp::Gt => f.lo = n.floor() + 1.0,
                    BinOp::Ge => f.lo = n.ceil(),
                    _ => unreachable!(),
                }
                if let Some(s) = env.known.get(&k).and_then(|v| v.same.clone()) {
                    env.learn(s, f.clone());
                }
                env.learn(k, f);
            }
            _ => {}
        }
    }

    /// Walks an expression: what is known of its value, or `None` when it
    /// never gives one (`return`, `break`, `continue`, `error`).
    fn expr(&mut self, env: &mut Env, e: TExprId) -> Option<Known> {
        let p = self.p;
        let a = self.a;
        let x = p.expr(e);
        let int = x.ty == INT;
        match &x.kind {
            TExprKind::Number(n) => Some(Known::exact(*n)),
            TExprKind::Return(v) => {
                let r = match v {
                    Some(v) => self.expr(env, *v)?,
                    None => Known::any(),
                };
                self.returned.push(r);
                None
            }
            TExprKind::Break(_) | TExprKind::Continue => None,
            TExprKind::Builtin(Builtin::Error, args) => {
                for v in args {
                    self.expr(env, *v)?;
                }
                None
            }
            TExprKind::If {
                cond,
                bind,
                then,
                els,
            } => {
                self.expr(env, *cond)?;
                let mut yes = env.clone();
                let mut no = env.clone();
                if bind.is_none() {
                    self.learn(&mut yes, *cond, true);
                    self.learn(&mut no, *cond, false);
                }
                let ty = self.block(&mut yes, then);
                let tn = match els {
                    Some(b) => self.block(&mut no, b),
                    None => Some(Known::any()),
                };
                match (ty, tn) {
                    (None, None) => None,
                    (Some(t), None) => {
                        *env = yes;
                        Some(t)
                    }
                    (None, Some(t)) => {
                        *env = no;
                        Some(t)
                    }
                    (Some(t), Some(u)) => {
                        *env = yes.meet(&no);
                        Some(t.join(&u))
                    }
                }
            }
            TExprKind::Match { scrutinee, arms } => {
                self.expr(env, *scrutinee)?;
                // Guards run in turn until an arm fits.
                let mut tried = env.clone();
                let mut out: Option<(Env, Known)> = None;
                for arm in arms {
                    let mut here = tried.clone();
                    if let Some(g) = arm.guard {
                        if self.expr(&mut here, g).is_none() {
                            break;
                        }
                        tried = here.clone();
                        self.learn(&mut here, g, true);
                    }
                    if let Some(t) = self.block(&mut here, &arm.body) {
                        out = Some(match out {
                            None => (here, t),
                            Some((before, k)) => (before.meet(&here), k.join(&t)),
                        });
                    }
                }
                let (after, k) = out?;
                *env = after;
                Some(k)
            }
            TExprKind::Binary(op @ (BinOp::And | BinOp::Or), l, r) => {
                let and = *op == BinOp::And;
                self.expr(env, *l)?;
                let mut other = env.clone();
                self.learn(&mut other, *l, and);
                match self.expr(&mut other, *r) {
                    Some(_) => *env = env.meet(&other),
                    // The right side never gives a value: the left decided.
                    None => self.learn(env, *l, !and),
                }
                Some(Known::any())
            }
            TExprKind::Coalesce(l, r) | TExprKind::OrElse(l, r) => {
                self.expr(env, *l)?;
                let mut other = env.clone();
                if self.expr(&mut other, *r).is_some() {
                    *env = env.meet(&other);
                }
                Some(Known::any())
            }
            TExprKind::Closure { body, .. } => {
                self.function(body);
                Some(Known::any())
            }
            TExprKind::Retain(l, keep)
            | TExprKind::Sort(l, keep)
            | TExprKind::ListFn(_, l, keep) => {
                self.expr(env, *l)?;
                match &p.expr(*keep).kind {
                    TExprKind::Closure { body, .. } => {
                        self.function(body);
                    }
                    _ => {
                        self.expr(env, *keep)?;
                    }
                }
                let eff = a.node(p, e);
                self.kill(env, &eff);
                Some(Known::any())
            }
            TExprKind::ListIndex(l, i) => {
                self.expr(env, *l)?;
                let ri = self.expr(env, *i)?;
                if self.mark && self.in_range(env, *l, *i, &ri, None) {
                    self.proven.in_range.insert(e);
                }
                Some(Known::any())
            }
            TExprKind::Binary(op, l, r) if int => {
                let rl = self.expr(env, *l)?;
                let rr = self.expr(env, *r)?;
                Some(match op {
                    BinOp::FloorDiv | BinOp::Mod => {
                        if self.mark && rr.never_zero() {
                            self.proven.nonzero.insert(e);
                        }
                        if *op == BinOp::Mod {
                            rl.modulo(&rr)
                        } else {
                            Known::any()
                        }
                    }
                    BinOp::Add => rl.add(&rr),
                    BinOp::Sub => rl.add(&rr.neg()),
                    BinOp::Mul => rl.mul(&rr),
                    _ => Known::any(),
                })
            }
            TExprKind::Neg(v) if int => Some(self.expr(env, *v)?.neg()),
            TExprKind::Static(path, args)
                if int && matches!(path.as_str(), "math.min" | "math.max") =>
            {
                let mut known = Vec::new();
                for v in args {
                    known.push(self.expr(env, *v)?);
                }
                let first = known.first()?.clone();
                let min = path == "math.min";
                Some(known[1..].iter().fold(first, |a, b| {
                    let mut j = a.join(b);
                    j.nonzero = false;
                    if min {
                        // At most each value: any value's length bound holds.
                        j.lo = a.lo.min(b.lo);
                        j.hi = a.hi.min(b.hi);
                        j.len = a.len.clone().or_else(|| b.len.clone());
                    } else {
                        j.lo = a.lo.max(b.lo);
                        j.hi = a.hi.max(b.hi);
                    }
                    j
                }))
            }
            TExprKind::Call(f, _) => {
                for c in p.children(e) {
                    self.expr(env, c)?;
                }
                let eff = a.node(p, e);
                self.kill(env, &eff);
                let gives = match p.expr(*f).kind {
                    TExprKind::Fn(g) if p.fns[g as usize].remote == Remote::No => {
                        self.gives[g as usize].clone()
                    }
                    _ => None,
                };
                Some(gives.filter(|_| int).unwrap_or_else(Known::any))
            }
            // A following property's value, and a remade block, run now.
            TExprKind::Follow(..) | TExprKind::RowField(..) | TExprKind::Remake { .. } => {
                for c in p.children(e) {
                    self.expr(env, c)?;
                }
                let eff = a.expr(p, e);
                self.kill(env, &eff);
                Some(Known::any())
            }
            _ => {
                for c in p.children(e) {
                    self.expr(env, c)?;
                }
                let eff = a.node(p, e);
                self.kill(env, &eff);
                if int && let Some(k) = key(p, e) {
                    return Some(self.of_key(env, &k));
                }
                Some(Known::any())
            }
        }
    }
}

/// `a op b` as `b op' a`.
fn flip(op: BinOp) -> BinOp {
    match op {
        BinOp::Lt => BinOp::Gt,
        BinOp::Le => BinOp::Ge,
        BinOp::Gt => BinOp::Lt,
        BinOp::Ge => BinOp::Le,
        other => other,
    }
}

/// The comparison that holds when `op` does not, for numbers.
fn negate(op: BinOp) -> BinOp {
    match op {
        BinOp::Eq => BinOp::Ne,
        BinOp::Ne => BinOp::Eq,
        BinOp::Lt => BinOp::Ge,
        BinOp::Le => BinOp::Gt,
        BinOp::Gt => BinOp::Le,
        BinOp::Ge => BinOp::Lt,
        other => other,
    }
}

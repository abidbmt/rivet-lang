//! The ints a struct's field can hold: the bounds of every value the program
//! gives it, when each one's bounds are known.
//!
//! A remote packs such a field in as few whole bytes as its bounds need, or
//! as a digit of one number with the fields beside it (luau/wire.rs), where
//! an int of unknown size takes a count of 7 bits a byte. Every way a field
//! gets a value is read: each `Struct(field: v)`, each default, each
//! `x.field = v`; `x.field += v` reads the field, so its bounds are unknown.
//! A field read back from a remote holds what its bounds allow: the server
//! drops a client's call with one outside them, so it packs again the same
//! way. A struct a
//! data store keeps is left out, since a save may hold anything, and so are
//! entity, tag and children structs, which no remote carries.
//!
//! The bounds of a value are known for a whole number written as is, `a % n`
//! with `n` at least 1 (Luau's `%` gives the sign of `n`), `math.clamp` of
//! known bounds, a `+`, `-`, `*` or `//` of values whose bounds are known, a
//! `for i in a..b`'s `i`, a name a `let` makes whose every value has
//! known bounds, and a call of a named function whose last line and every
//! `return` have known bounds. Anything else may be any int. `x.field = v`
//! on an entity, tag or children struct gives only that struct's field a
//! value; on a value of no known struct, every field of that name.

use crate::fast::{HashMap, HashSet};
use std::cell::RefCell;

use crate::typed::*;
use crate::types::{INT, Ty};

/// The least and most an int can be, both whole.
#[derive(Clone, Copy, PartialEq, Debug)]
pub struct Bounds {
    pub lo: f64,
    pub hi: f64,
}

/// Past this either way, an int's sums lose their last digits.
const LIMIT: f64 = 9007199254740992.0;

impl Bounds {
    fn new(lo: f64, hi: f64) -> Option<Bounds> {
        (lo <= hi && lo >= -LIMIT && hi <= LIMIT).then_some(Bounds { lo, hi })
    }

    fn join(self, o: Bounds) -> Bounds {
        Bounds {
            lo: self.lo.min(o.lo),
            hi: self.hi.max(o.hi),
        }
    }
}

/// Each int field's bounds, by struct and the field's place, when known.
pub fn int_fields(p: &Program) -> HashMap<(StructId, usize), Bounds> {
    let mut w = Walk::of(p);
    for e in &p.exprs {
        if let TExprKind::NewStruct(s, given) = &e.kind {
            let def = &p.structs[*s as usize];
            for (i, (name, _, default)) in def.fields.iter().enumerate() {
                let v = given.iter().find(|(n, _)| n == name).map(|(_, v)| *v);
                w.field_values
                    .entry((*s, i))
                    .or_default()
                    .push(v.or(*default));
            }
        }
    }
    let kept = p.kept();
    let mut out = HashMap::default();
    for (s, def) in p.structs.iter().enumerate() {
        let s = s as StructId;
        if kept[s as usize] || def.entity.is_some() || def.tag.is_some() || def.children.is_some() {
            continue;
        }
        for (i, (_, ty, default)) in def.fields.iter().enumerate() {
            if *ty != INT {
                continue;
            }
            let all = w.field_values.get(&(s, i)).cloned().unwrap_or_default();
            if all.is_empty() && default.is_none() {
                continue;
            }
            let all = all.into_iter().chain(default.map(Some));
            let mut found: Option<Bounds> = None;
            let mut known = true;
            for v in all {
                match v.and_then(|v| w.bounds(v, &mut HashSet::default())) {
                    Some(b) => found = Some(found.map_or(b, |f| f.join(b))),
                    None => {
                        known = false;
                        break;
                    }
                }
            }
            if known && let Some(b) = found {
                out.insert((s, i), b);
            }
        }
    }
    out
}

/// The bounds of the program's int values, read from every block once.
pub struct Ranges<'p>(Walk<'p>);

impl<'p> Ranges<'p> {
    pub fn of(p: &'p Program) -> Ranges<'p> {
        Ranges(Walk::of(p))
    }

    /// The least and most an int value can be, when known.
    pub fn bounds(&self, e: TExprId) -> Option<Bounds> {
        self.0.bounds(e, &mut HashSet::default())
    }
}

struct Walk<'p> {
    p: &'p Program,
    /// Each `let`'s value, by its name.
    lets: HashMap<LocalId, TExprId>,
    /// Each name's values given later, `name = v`.
    sets: HashMap<LocalId, Vec<TExprId>>,
    /// A `for i in a..b`'s `i`, with `a` and `b`.
    spans: HashMap<LocalId, (TExprId, TExprId)>,
    /// Each field's values, by struct and place; `None` for one unknown.
    field_values: HashMap<(StructId, usize), Vec<Option<TExprId>>>,
    /// The functions whose bounds are being worked out, so one that calls
    /// itself is unknown.
    calling: RefCell<HashSet<FnId>>,
}

impl<'p> Walk<'p> {
    fn of(p: &'p Program) -> Walk<'p> {
        let mut w = Walk {
            p,
            lets: HashMap::default(),
            sets: HashMap::default(),
            spans: HashMap::default(),
            field_values: HashMap::default(),
            calling: RefCell::new(HashSet::default()),
        };
        let mut roots: Vec<&Block> = vec![&p.body];
        roots.extend(p.fns.iter().map(|f| &f.body));
        for id in 0..p.exprs.len() as TExprId {
            roots.extend(p.inner_blocks(id));
        }
        for b in roots {
            w.block(b);
        }
        w
    }

    fn block(&mut self, b: &Block) {
        for s in &b.stmts {
            self.stmt(s);
        }
    }

    fn stmt(&mut self, s: &TStmt) {
        match s {
            TStmt::Let { local, value, .. } => {
                self.lets.insert(*local, *value);
            }
            TStmt::Assign { place, value, .. } => match place {
                Place::Local(l) => self.sets.entry(*l).or_default().push(*value),
                Place::Field(o, name) => {
                    let p = self.p;
                    if let Ty::Struct(st, _) | Ty::Entity(st) | Ty::Tag(st) | Ty::Kids(st) =
                        p.types.get(p.expr(*o).ty)
                    {
                        if let Some(i) = p.structs[*st as usize].field_index(name) {
                            self.field_values
                                .entry((*st, i as usize))
                                .or_default()
                                .push(Some(*value));
                        }
                    } else {
                        // Whichever struct it is, a field of that name may
                        // now hold anything.
                        for (st, def) in p.structs.iter().enumerate() {
                            if let Some(i) = def.field_index(name) {
                                self.field_values
                                    .entry((st as StructId, i as usize))
                                    .or_default()
                                    .push(None);
                            }
                        }
                    }
                }
                Place::Index(..) | Place::ListIndex(..) => {}
            },
            TStmt::Range {
                var,
                from,
                to,
                body,
                ..
            } => {
                if let Some(v) = var {
                    self.spans.insert(*v, (*from, *to));
                }
                self.block(body);
            }
            TStmt::While { body, .. }
            | TStmt::Each { body, .. }
            | TStmt::On { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. }
            | TStmt::Client { body, .. }
            | TStmt::Defer { body, .. } => self.block(body),
            TStmt::Expr { .. } | TStmt::Fn { .. } => {}
        }
    }

    /// The bounds of an int value, when known. `seen` holds the names being
    /// worked out, so a name given its own value back is unknown.
    fn bounds(&self, e: TExprId, seen: &mut HashSet<LocalId>) -> Option<Bounds> {
        let p = self.p;
        match &p.expr(e).kind {
            TExprKind::Number(n) if n.fract() == 0.0 => Bounds::new(*n, *n),
            TExprKind::Binary(op, a, b) if p.expr(e).ty == INT => {
                let y = self.bounds(*b, seen)?;
                if *op == BinOp::Mod {
                    // Luau's `%` gives the sign of the right side.
                    return (y.lo >= 1.0)
                        .then(|| Bounds::new(0.0, y.hi - 1.0))
                        .flatten();
                }
                let x = self.bounds(*a, seen)?;
                match op {
                    BinOp::Add => Bounds::new(x.lo + y.lo, x.hi + y.hi),
                    BinOp::Sub => Bounds::new(x.lo - y.hi, x.hi - y.lo),
                    BinOp::Mul => {
                        let all = [x.lo * y.lo, x.lo * y.hi, x.hi * y.lo, x.hi * y.hi];
                        Bounds::new(
                            all.iter().copied().fold(f64::INFINITY, f64::min),
                            all.iter().copied().fold(f64::NEG_INFINITY, f64::max),
                        )
                    }
                    BinOp::FloorDiv if y.lo >= 1.0 => {
                        let all = [
                            (x.lo / y.lo).floor(),
                            (x.lo / y.hi).floor(),
                            (x.hi / y.lo).floor(),
                            (x.hi / y.hi).floor(),
                        ];
                        Bounds::new(
                            all.iter().copied().fold(f64::INFINITY, f64::min),
                            all.iter().copied().fold(f64::NEG_INFINITY, f64::max),
                        )
                    }
                    _ => None,
                }
            }
            TExprKind::Neg(a) => {
                let x = self.bounds(*a, seen)?;
                Bounds::new(-x.hi, -x.lo)
            }
            TExprKind::Static(f, args) if f == "math.clamp" && args.len() == 3 => {
                let lo = self.bounds(args[1], seen)?;
                let hi = self.bounds(args[2], seen)?;
                Bounds::new(lo.lo, hi.hi)
            }
            TExprKind::Call(f, _) if p.expr(e).ty == INT => match p.expr(*f).kind {
                TExprKind::Fn(id) => self.gives(id, seen),
                _ => None,
            },
            TExprKind::Local(l) => {
                if !seen.insert(*l) {
                    return None;
                }
                let sets = self.sets.get(l).map_or(&[][..], |v| &v[..]);
                let found = if let Some((from, to)) = self.spans.get(l) {
                    let a = self.bounds(*from, seen);
                    let b = self.bounds(*to, seen);
                    a.zip(b)
                        .and_then(|(a, b)| Bounds::new(a.lo, b.hi))
                        .filter(|_| sets.is_empty())
                } else if let Some(&first) = self.lets.get(l) {
                    // A name a `let` makes: its first value and every later
                    // one. Parameters, loop names and the like may hold
                    // anything.
                    let mut found = self.bounds(first, seen);
                    for &v in sets {
                        found = found.zip(self.bounds(v, seen)).map(|(f, b)| f.join(b));
                    }
                    found
                } else {
                    None
                };
                seen.remove(l);
                found
            }
            _ => None,
        }
    }

    /// The bounds of what a function gives: its last line and every
    /// `return`'s value, each known. A `return` in a function value inside
    /// it counts too, which only widens them.
    fn gives(&self, id: FnId, seen: &mut HashSet<LocalId>) -> Option<Bounds> {
        let p = self.p;
        if !self.calling.borrow_mut().insert(id) {
            return None;
        }
        let body = &p.fns[id as usize].body;
        let mut values: Vec<Option<TExprId>> = body.tail.into_iter().map(Some).collect();
        p.each_expr_in_block(body, &mut |x| {
            if let TExprKind::Return(v) = &p.expr(x).kind {
                values.push(*v);
            }
        });
        let mut found: Option<Bounds> = None;
        for v in values {
            let b = v.and_then(|v| self.bounds(v, seen));
            found = match (found, b) {
                (_, None) => {
                    found = None;
                    break;
                }
                (None, Some(b)) => Some(b),
                (Some(f), Some(b)) => Some(f.join(b)),
            };
        }
        self.calling.borrow_mut().remove(&id);
        found
    }
}

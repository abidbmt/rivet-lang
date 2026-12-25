//! What `rivet.act` does to a whole value of a type, written out for it: a
//! copy, its clocks set, and what it was between two others. Each is a
//! function the checker makes here from the type's own fields, as it makes
//! those that show a value (`show.rs`), so the optimizer and the Luau writer
//! see plain Rivet, and a field added to a struct is in every one of them.
//!
//! `framework/walks.rivet` says what each does, and holds the functions for one
//! value: a number, a place, a turn, and a value whose type nobody wrote.

use super::show::slug;
use super::*;

/// What a function does to a value of a type, by the name of the field of
/// `RivetWalks` or `RivetBlends` that holds it.
#[derive(Clone, Copy, PartialEq, Eq, Hash)]
pub(super) enum Walk {
    Copy,
    Wind,
    Blend,
}

/// What a walk's function was given besides the value: a clock and a step, or
/// how far on its way the value is.
#[derive(Clone, Copy)]
struct Given {
    /// `wind`'s clock, or `blend`'s part of the way.
    by: LocalId,
    /// `wind`'s step.
    tick: LocalId,
    /// It holds so much that a name for each part is too many for one Luau
    /// function: its structs and numbers are walked by calls.
    much: bool,
    span: Span,
}

/// What a type holds, as a walk meets it.
enum Holds {
    /// One value, or a table nothing changes: it stays the same one.
    One,
    /// A struct with a clock, `Since`.
    Since(Vec<(String, TypeId)>),
    Struct(Vec<(String, TypeId)>),
    Enum(EnumId),
    Optional(TypeId),
    List(TypeId),
    Map(TypeId, TypeId),
    Set,
    Tuple(Vec<TypeId>),
    /// What only a run knows: `any`, a type parameter, a `Result`.
    Open,
}

/// A struct of no more fields than this, those of the structs in it counted,
/// is written where it is held, and not as a call.
const WRITTEN_THERE: usize = 24;

/// A struct of more fields than this, counted so, holds `much`.
const MUCH: usize = 80;

/// A `Since` that began before this step isn't in a thing yet: `NO_STEP` in
/// `framework/act.rivet`.
const NO_STEP: f64 = -549_755_813_888.0;

impl Checker<'_> {
    /// `RivetWalks[T]` or `RivetBlends[T]`: the functions written for `of`.
    pub(super) fn new_walks(&mut self, s: StructId, of: TypeId, span: Span) -> TExprId {
        let ty = self.p.types.add(Ty::Struct(s, vec![of]));
        let fields = self.p.structs[s as usize].fields.clone();
        let mut given = Vec::new();
        for (name, fty, _) in fields {
            let walk = match name.as_str() {
                "copy" => Walk::Copy,
                "wind" => Walk::Wind,
                _ => Walk::Blend,
            };
            let f = self.walk_fn(walk, of, span);
            let fty = self.of_args(ty, fty);
            given.push((name, self.p.add(TExprKind::Fn(f), fty, span)));
        }
        self.p.add(TExprKind::NewStruct(s, given), ty, span)
    }

    /// What each of a player's hands holds, the `hands` of `rivet.act`'s
    /// `Rules`, by its name: they are sent by it, also one that is `nil` at
    /// first, which the table the hands are in Luau doesn't show.
    pub(super) fn hands_hold(&mut self, hands: TypeId, span: Span) -> TExprId {
        let mut found = Vec::new();
        self.hands_in(hands, None, span, &mut found);
        let ty = self.p.types.add(Ty::Map(STRING, STRING));
        let mut entries = Vec::new();
        for (name, holds) in found {
            let name = self.p.add(TExprKind::String(name), STRING, span);
            let holds = self.p.add(TExprKind::String(holds), STRING, span);
            entries.push((name, holds));
        }
        self.p.add(TExprKind::NewMap(entries), ty, span)
    }

    /// Those of one struct, which is `under` a name in the hands. One that
    /// can't be sent is an error where it is written.
    fn hands_in(
        &mut self,
        ty: TypeId,
        under: Option<&str>,
        span: Span,
        found: &mut Vec<(String, String)>,
    ) {
        let &Ty::Struct(s, _) = self.p.types.get(ty) else {
            if ty != ERROR {
                let msg = format!(
                    "`{}` can't be sent: a player's hands are a struct",
                    self.name_of(ty)
                );
                self.error(span, msg);
            }
            return;
        };
        for (i, ty) in self.p.held(ty).into_iter().enumerate() {
            let field = self.p.structs[s as usize].fields[i].0.clone();
            let name = under.map_or(field.clone(), |u| format!("{u}.{field}"));
            let (inner, maybe) = match self.p.types.get(self.p.types.base(ty)) {
                Ty::Optional(t) => (self.p.types.base(*t), true),
                _ => (self.p.types.base(ty), false),
            };
            let holds = match self.p.types.get(inner).clone() {
                Ty::Error => continue,
                Ty::Bool => "bool",
                Ty::Int => "int",
                Ty::Number | Ty::Moment => "number",
                Ty::Data(d, _) => match api().datatypes[d as usize].name.as_str() {
                    name @ ("Vector2" | "Vector3") => name,
                    _ => "",
                },
                Ty::Struct(held, _) if self.press == Some(held) && !maybe => "Press",
                Ty::Struct(..) if under.is_none() && !maybe => {
                    self.hands_in(inner, Some(&field), span, found);
                    continue;
                }
                _ => "",
            };
            if !holds.is_empty() {
                let maybe = if maybe { "?" } else { "" };
                found.push((name, format!("{holds}{maybe}")));
                continue;
            }
            let named = Sym::Field(s, i as u32);
            let at = self.names.defs.iter().find(|(_, sym)| *sym == named);
            let at = at.map_or(span, |(at, _)| *at);
            if self.diags.iter().any(|d| d.span == at) {
                continue;
            }
            let of = self.name_of(inner);
            let (why, help) = match self.p.types.get(inner) {
                Ty::Struct(..) if maybe => (
                    format!("a `{of}` in a player's hands is always there"),
                    format!("`{field}: {of} = {of}()`"),
                ),
                Ty::Struct(..) if under.is_some() => (
                    "a struct in a player's hands holds no other".to_string(),
                    "write what it holds into this one".to_string(),
                ),
                _ => (
                    format!("a player's hands hold no `{of}`"),
                    "they hold `Press`es, bools, numbers, Vector2s, Vector3s and structs of these"
                        .to_string(),
                ),
            };
            let in_struct = &self.p.structs[s as usize].name;
            let msg = format!("`{in_struct}.{field}` can't be sent: {why}");
            self.diags.push(Diagnostic::new(at, msg).help(help));
        }
    }

    /// The function that walks a type, made the first time it is asked for.
    fn walk_fn(&mut self, walk: Walk, ty: TypeId, span: Span) -> FnId {
        if let Some(&f) = self.walk_fns.get(&(walk, ty)) {
            return f;
        }
        let word = match walk {
            Walk::Copy => "copy",
            Walk::Wind => "wind",
            Walk::Blend => "blend",
        };
        let name = format!("rivet_{word} {}", slug(&self.name_of(ty)));
        let value = self.made_local("value", ty, false, span);
        let clock = self
            .p
            .types
            .add(Ty::Struct(self.walked.unwrap(), Vec::new()));
        let (params, ret) = match walk {
            Walk::Copy => (vec![value], ty),
            Walk::Wind => {
                let clock = self.made_local("clock", clock, false, span);
                let tick = self.made_local("tick", INT, false, span);
                (vec![value, clock, tick], UNIT)
            }
            Walk::Blend => {
                let next = self.made_local("next", ty, false, span);
                let t = self.made_local("t", NUMBER, false, span);
                (vec![value, next, t], ty)
            }
        };
        let fid = self.p.fns.len() as FnId;
        self.p.fns.push(Function {
            name,
            generics: Vec::new(),
            params: params.clone(),
            many: false,
            defaults: Vec::new(),
            ret,
            until: false,
            body: Block::default(),
            span,
            side: Side::Both,
            remote: Remote::No,
            limit: None,
            caps: Vec::new(),
            product: None,
            latest: false,
            event: false,
            ruling: None,
            test: None,
            helper: None,
            empty: false,
        });
        self.walk_fns.insert((walk, ty), fid);
        self.show_order.push(fid);
        let names = std::mem::take(&mut self.walk_names);
        let much = self.fields_in(ty, &mut Vec::new()) > MUCH;
        let mut stmts = Vec::new();
        let me = self.read(value, span);
        let tail = match walk {
            Walk::Copy => {
                let g = Given {
                    by: value,
                    tick: value,
                    much,
                    span,
                };
                Some(self.copy_in(&mut stmts, me, ty, g, true))
            }
            Walk::Wind => {
                let g = Given {
                    by: params[1],
                    tick: params[2],
                    much,
                    span,
                };
                self.wound(&mut stmts, me, ty, g, true);
                None
            }
            Walk::Blend => {
                let g = Given {
                    by: params[2],
                    tick: value,
                    much,
                    span,
                };
                // The same thing twice, as two steps that nothing changed in hold.
                if matches!(self.holds(ty), Holds::Struct(_)) && self.blends(ty, &mut Vec::new()) {
                    let next = self.read(params[1], span);
                    let same = self
                        .p
                        .add(TExprKind::Binary(BinOp::Eq, me, next), BOOL, span);
                    let me = self.read(value, span);
                    let copy = self.walk_fn(Walk::Copy, ty, span);
                    let copy = self.walk_call(copy, vec![me], ty, span);
                    let give = self.p.add(TExprKind::Return(Some(copy)), NEVER, span);
                    let same = self.p.add(
                        TExprKind::If {
                            cond: same,
                            bind: None,
                            then: Block {
                                stmts: vec![TStmt::Expr { expr: give, span }],
                                tail: None,
                            },
                            els: None,
                        },
                        UNIT,
                        span,
                    );
                    stmts.push(TStmt::Expr { expr: same, span });
                }
                let (me, next) = (self.read(value, span), self.read(params[1], span));
                Some(self.blended(&mut stmts, me, next, ty, g, true))
            }
        };
        self.p.fns[fid as usize].body = Block { stmts, tail };
        self.walk_names = names;
        fid
    }

    fn holds(&mut self, ty: TypeId) -> Holds {
        let base = self.p.types.base(ty);
        match self.p.types.get(base).clone() {
            Ty::Optional(t) => Holds::Optional(t),
            Ty::List(t) => Holds::List(t),
            Ty::Map(k, v) => Holds::Map(k, v),
            Ty::Set(_) => Holds::Set,
            Ty::Tuple(ts) => Holds::Tuple(ts),
            Ty::Any | Ty::Param(_) | Ty::Result(..) | Ty::Lifetime => Holds::Open,
            Ty::OwnEnum(e, _) if self.p.enums[e as usize].has_data() => Holds::Enum(e),
            Ty::Struct(s, _) => {
                let def = &self.p.structs[s as usize];
                if def.value {
                    return Holds::One;
                }
                if def.saved || def.per_player || def.input.is_some() || def.asset {
                    return Holds::Open;
                }
                let names: Vec<String> = def.fields.iter().map(|f| f.0.clone()).collect();
                let fields: Vec<_> = names.into_iter().zip(self.p.held(base)).collect();
                if fields.iter().any(|&(_, t)| self.is_clock(t)) {
                    Holds::Since(fields)
                } else {
                    Holds::Struct(fields)
                }
            }
            _ => Holds::One,
        }
    }

    /// Whether a field holds the clock its struct runs on, which is the
    /// thing's and not the struct's: it is never copied.
    fn is_clock(&self, ty: TypeId) -> bool {
        let within = self.p.types.strip_optional(ty);
        within != ty
            && matches!(self.p.types.get(within), &Ty::Struct(s, _) if Some(s) == self.walked)
    }

    /// Whether a value is one a copy shares: nothing in it ever changes.
    fn shared(&mut self, ty: TypeId, seen: &mut Vec<TypeId>) -> bool {
        match self.holds(ty) {
            Holds::One => true,
            Holds::Optional(t) => self.shared(t, seen),
            Holds::Tuple(ts) => ts.into_iter().all(|t| self.shared(t, seen)),
            Holds::Enum(_) => {
                if seen.contains(&ty) {
                    return true;
                }
                seen.push(ty);
                let base = self.p.types.base(ty);
                self.p.held(base).into_iter().all(|t| self.shared(t, seen))
            }
            _ => false,
        }
    }

    /// Whether a value holds a clock, or may.
    fn winds(&mut self, ty: TypeId, seen: &mut Vec<TypeId>) -> bool {
        self.any_in(ty, seen, &|h| matches!(h, Holds::Since(_)), &|_| false)
    }

    /// Whether a value is another between two steps: it holds a number or a
    /// place.
    fn blends(&mut self, ty: TypeId, seen: &mut Vec<TypeId>) -> bool {
        self.any_in(ty, seen, &|_| false, &|what| what.is_some())
    }

    /// Whether `is` says so of the type or of anything in it, or `one` of a
    /// single value's function between two steps. An open one may hold both.
    fn any_in(
        &mut self,
        ty: TypeId,
        seen: &mut Vec<TypeId>,
        is: &dyn Fn(&Holds) -> bool,
        one: &dyn Fn(Option<&str>) -> bool,
    ) -> bool {
        if seen.contains(&ty) {
            return false;
        }
        let holds = self.holds(ty);
        if is(&holds) {
            return true;
        }
        seen.push(ty);
        match holds {
            Holds::One => {
                let between = self.between(ty);
                one(between)
            }
            Holds::Open => {
                let base = self.p.types.base(ty);
                *self.p.types.get(base) != Ty::Lifetime
            }
            Holds::Since(_) | Holds::Set => false,
            Holds::Optional(t) | Holds::List(t) | Holds::Map(_, t) => self.any_in(t, seen, is, one),
            Holds::Tuple(ts) => ts.into_iter().any(|t| self.any_in(t, seen, is, one)),
            Holds::Struct(fields) => fields
                .into_iter()
                .any(|(_, t)| self.any_in(t, seen, is, one)),
            Holds::Enum(_) => {
                let base = self.p.types.base(ty);
                let held = self.p.held(base);
                held.into_iter().any(|t| self.any_in(t, seen, is, one))
            }
        }
    }

    /// The function of `walks.rivet` that finds a value between two.
    fn between(&self, ty: TypeId) -> Option<&'static str> {
        match self.p.types.get(self.p.types.base(ty)) {
            Ty::Number | Ty::Moment => Some("between"),
            Ty::Data(d, _) => match api().datatypes[*d as usize].name.as_str() {
                "Vector3" => Some("place_between"),
                "CFrame" => Some("frame_between"),
                _ => None,
            },
            _ => None,
        }
    }

    /// How many fields a struct has, those of the structs in it counted; more
    /// than fit where it holds itself.
    fn fields_in(&mut self, ty: TypeId, within: &mut Vec<TypeId>) -> usize {
        match self.holds(ty) {
            Holds::Struct(_) if within.contains(&ty) => WRITTEN_THERE + 1,
            Holds::Struct(fields) => {
                within.push(ty);
                let n = fields.len();
                let more: usize = fields
                    .into_iter()
                    .map(|(_, t)| self.fields_in(t, within))
                    .sum();
                within.pop();
                n + more
            }
            Holds::Since(fields) => fields.len(),
            Holds::Optional(t) | Holds::List(t) | Holds::Map(_, t) => self.fields_in(t, within),
            _ => 0,
        }
    }

    /// Whether a value inside another is walked by a function of its own.
    fn apart(&mut self, ty: TypeId, much: bool) -> bool {
        match self.holds(ty) {
            Holds::Struct(_) => much || self.fields_in(ty, &mut Vec::new()) > WRITTEN_THERE,
            Holds::Enum(_) => true,
            _ => false,
        }
    }

    /// A call of one of `walks.rivet`'s functions, or of one made here.
    fn walk_call(&mut self, f: FnId, args: Vec<TExprId>, ret: TypeId, span: Span) -> TExprId {
        let params = args.iter().map(|&a| self.p.expr(a).ty).collect();
        let fty = self.p.types.add(Ty::Fn(params, ret));
        let callee = self.p.add(TExprKind::Fn(f), fty, span);
        self.p.add(TExprKind::Call(callee, args), ret, span)
    }

    /// The function of `walks.rivet` by its name.
    fn walks_own(&self, name: &str) -> FnId {
        self.framework_fn(crate::framework::WALKS, name)
    }

    fn framework_fn(&self, file: &str, name: &str) -> FnId {
        let there =
            |f: &Function| f.name == name && self.parts[self.module_of(f.span)].name == file;
        let found = self.p.fns.iter().position(there);
        found.expect("the framework has it") as FnId
    }

    /// A name no other in the function has: many are read past the next one.
    fn walk_local(&mut self, base: &str, ty: TypeId, span: Span) -> LocalId {
        self.walk_names += 1;
        let name = format!("{base}{}", self.walk_names);
        self.made_local(&name, ty, false, span)
    }

    /// A name for a value that is read more than once.
    fn hold(&mut self, out: &mut Vec<TStmt>, v: TExprId, name: &str, span: Span) -> LocalId {
        if let TExprKind::Local(l) = self.p.expr(v).kind {
            return l;
        }
        let local = self.walk_local(name, self.p.expr(v).ty, span);
        out.push(TStmt::Let {
            local,
            value: v,
            span,
        });
        local
    }

    fn field_of(&mut self, of: LocalId, name: &str, ty: TypeId, span: Span) -> TExprId {
        let me = self.read(of, span);
        self.p.add(TExprKind::Field(me, name.to_string()), ty, span)
    }

    /// `if let held = v { some } else { nil }`, or without the `else` where
    /// `some` gives nothing.
    fn if_there(
        &mut self,
        v: TExprId,
        ty: TypeId,
        span: Span,
        some: impl FnOnce(&mut Self, &mut Vec<TStmt>, LocalId) -> Option<TExprId>,
        none: Option<Block>,
    ) -> TExprId {
        let within = self.p.types.strip_optional(ty);
        let held = self.walk_local("held", within, span);
        let mut stmts = Vec::new();
        let tail = some(self, &mut stmts, held);
        let gives = tail.map_or(UNIT, |_| ty);
        self.p.add(
            TExprKind::If {
                cond: v,
                bind: Some(held),
                then: Block { stmts, tail },
                els: none,
            },
            gives,
            span,
        )
    }

    fn nothing(&mut self, span: Span) -> Block {
        Block {
            stmts: Vec::new(),
            tail: Some(self.p.add(TExprKind::Nil, NIL, span)),
        }
    }

    /// `v` as another value that shares nothing that changes. `here` in the
    /// type's own function.
    fn copy_in(
        &mut self,
        out: &mut Vec<TStmt>,
        v: TExprId,
        ty: TypeId,
        g: Given,
        here: bool,
    ) -> TExprId {
        let span = g.span;
        if self.shared(ty, &mut Vec::new()) {
            return v;
        }
        if !here && self.apart(ty, g.much) {
            let f = self.walk_fn(Walk::Copy, ty, span);
            return self.walk_call(f, vec![v], ty, span);
        }
        match self.holds(ty) {
            Holds::One => v,
            Holds::Open => {
                let f = self.walks_own("copied");
                self.walk_call(f, vec![v], ty, span)
            }
            Holds::Set => self
                .p
                .add(TExprKind::Static("table.clone".into(), vec![v]), ty, span),
            Holds::Optional(t) => {
                let none = self.nothing(span);
                let copy = |c: &mut Self, out: &mut Vec<TStmt>, held| {
                    let me = c.read(held, span);
                    Some(c.copy_in(out, me, t, g, false))
                };
                self.if_there(v, ty, span, copy, Some(none))
            }
            Holds::Since(fields) | Holds::Struct(fields) => {
                let me = self.hold(out, v, "from", span);
                let mut given = Vec::new();
                for (name, fty) in fields {
                    let value = if self.is_clock(fty) {
                        self.p.add(TExprKind::Nil, NIL, span)
                    } else {
                        let value = self.field_of(me, &name, fty, span);
                        self.copy_in(out, value, fty, g, false)
                    };
                    given.push((name, value));
                }
                self.new_of(ty, given, span)
            }
            Holds::List(t) if self.shared(t, &mut Vec::new()) => {
                self.p
                    .add(TExprKind::Static("table.clone".into(), vec![v]), ty, span)
            }
            Holds::Map(_, t) if self.shared(t, &mut Vec::new()) => {
                self.p
                    .add(TExprKind::Static("table.clone".into(), vec![v]), ty, span)
            }
            Holds::List(t) => {
                let copy = |c: &mut Self, out: &mut Vec<TStmt>, _, x| {
                    let me = c.read(x, span);
                    c.copy_in(out, me, t, g, false)
                };
                self.each_new(out, v, ty, t, span, copy)
            }
            Holds::Map(k, t) => {
                let copy = |c: &mut Self, out: &mut Vec<TStmt>, _, x| {
                    let me = c.read(x, span);
                    c.copy_in(out, me, t, g, false)
                };
                self.each_kept(out, v, ty, (k, t), span, copy)
            }
            Holds::Tuple(ts) => {
                let me = self.hold(out, v, "from", span);
                let mut all = Vec::new();
                for (i, t) in ts.into_iter().enumerate() {
                    let of = self.read(me, span);
                    let part = self.p.add(TExprKind::TupleGet(of, i as u32), t, span);
                    all.push(self.copy_in(out, part, t, g, false));
                }
                self.p.add(TExprKind::Tuple(all), ty, span)
            }
            Holds::Enum(e) => {
                let me = self.hold(out, v, "from", span);
                let copy = |c: &mut Self,
                            out: &mut Vec<TStmt>,
                            i: u32,
                            binds: &[LocalId],
                            ts: &[TypeId]| {
                    let mut values = Vec::new();
                    for (&b, &t) in binds.iter().zip(ts) {
                        let one = c.read(b, span);
                        values.push(c.copy_in(out, one, t, g, false));
                    }
                    Some(c.p.add(TExprKind::NewCase(e, i, values), ty, span))
                };
                let changes = |c: &mut Self, t: TypeId| !c.shared(t, &mut Vec::new());
                self.each_case(me, ty, ty, span, changes, copy)
            }
        }
    }

    fn new_of(&mut self, ty: TypeId, given: Vec<(String, TExprId)>, span: Span) -> TExprId {
        let base = self.p.types.base(ty);
        let &Ty::Struct(s, _) = self.p.types.get(base) else {
            unreachable!("only a struct has fields")
        };
        self.p.add(TExprKind::NewStruct(s, given), ty, span)
    }

    /// `[made(x), ...]`, for each item `x` of a list and its place.
    fn each_new(
        &mut self,
        out: &mut Vec<TStmt>,
        v: TExprId,
        ty: TypeId,
        item: TypeId,
        span: Span,
        made: impl FnOnce(&mut Self, &mut Vec<TStmt>, LocalId, LocalId) -> TExprId,
    ) -> TExprId {
        let none = self.p.add(TExprKind::NewList(Vec::new()), ty, span);
        let to = self.walk_local("to", ty, span);
        out.push(TStmt::Let {
            local: to,
            value: none,
            span,
        });
        let i = self.walk_local("i", INT, span);
        let x = self.walk_local("x", item, span);
        let mut stmts = Vec::new();
        let value = made(self, &mut stmts, i, x);
        let list = self.read(to, span);
        let push = self.p.add(TExprKind::Push(list, value), UNIT, span);
        stmts.push(TStmt::Expr { expr: push, span });
        out.push(TStmt::Each {
            key: Some(i),
            var: Some(x),
            list: v,
            body: Block { stmts, tail: None },
            span,
        });
        self.read(to, span)
    }

    /// A map of `made(x)` for each value `x` of a map, by the same keys.
    fn each_kept(
        &mut self,
        out: &mut Vec<TStmt>,
        v: TExprId,
        ty: TypeId,
        (key, item): (TypeId, TypeId),
        span: Span,
        made: impl FnOnce(&mut Self, &mut Vec<TStmt>, LocalId, LocalId) -> TExprId,
    ) -> TExprId {
        let none = self.p.add(TExprKind::NewMap(Vec::new()), ty, span);
        let to = self.walk_local("to", ty, span);
        out.push(TStmt::Let {
            local: to,
            value: none,
            span,
        });
        let k = self.walk_local("key", key, span);
        let x = self.walk_local("x", item, span);
        let mut stmts = Vec::new();
        let value = made(self, &mut stmts, k, x);
        let (map, at) = (self.read(to, span), self.read(k, span));
        stmts.push(TStmt::Assign {
            place: Place::Index(map, at),
            value,
            span,
        });
        out.push(TStmt::Each {
            key: Some(k),
            var: Some(x),
            list: v,
            body: Block { stmts, tail: None },
            span,
        });
        self.read(to, span)
    }

    /// A `match` on `me` with an arm for each case that holds something
    /// `acts` says yes to; any other gives `me` as it is, or nothing where the
    /// `match` gives nothing.
    fn each_case(
        &mut self,
        me: LocalId,
        ty: TypeId,
        gives: TypeId,
        span: Span,
        mut acts: impl FnMut(&mut Self, TypeId) -> bool,
        mut arm: impl FnMut(&mut Self, &mut Vec<TStmt>, u32, &[LocalId], &[TypeId]) -> Option<TExprId>,
    ) -> TExprId {
        let base = self.p.types.base(ty);
        let &Ty::OwnEnum(e, _) = self.p.types.get(base) else {
            unreachable!("only an enum has cases")
        };
        let cases = self.p.enums[e as usize].cases.clone();
        let mut held = self.p.held(base).into_iter();
        let mut arms = Vec::new();
        let mut left = false;
        for (i, case) in cases.iter().enumerate() {
            let ts: Vec<TypeId> = held.by_ref().take(case.fields.len()).collect();
            if !ts.iter().any(|&t| acts(self, t)) {
                left = true;
                continue;
            }
            let binds: Vec<LocalId> = ts
                .iter()
                .map(|&t| self.walk_local("part", t, span))
                .collect();
            let mut stmts = Vec::new();
            let tail = arm(self, &mut stmts, i as u32, &binds, &ts);
            arms.push(Arm {
                pats: vec![Pattern::Case(
                    i as u32,
                    binds.into_iter().map(Some).collect(),
                )],
                guard: None,
                body: Block { stmts, tail },
                within: None,
            });
        }
        if left {
            let same = (gives != UNIT).then(|| self.read(me, span));
            arms.push(Arm {
                pats: vec![Pattern::Any],
                guard: None,
                body: Block {
                    stmts: Vec::new(),
                    tail: same,
                },
                within: None,
            });
        }
        let scrutinee = self.read(me, span);
        self.p
            .add(TExprKind::Match { scrutinee, arms }, gives, span)
    }

    /// Lines that give each clock in `v` the one it runs on.
    fn wound(&mut self, out: &mut Vec<TStmt>, v: TExprId, ty: TypeId, g: Given, here: bool) {
        let span = g.span;
        if !self.winds(ty, &mut Vec::new()) {
            return;
        }
        let expr = if !here && self.apart(ty, g.much) {
            let f = self.walk_fn(Walk::Wind, ty, span);
            let (clock, tick) = (self.read(g.by, span), self.read(g.tick, span));
            self.walk_call(f, vec![v, clock, tick], UNIT, span)
        } else {
            match self.holds(ty) {
                Holds::One | Holds::Set => return,
                Holds::Open => {
                    let f = self.walks_own("wound");
                    let (clock, tick) = (self.read(g.by, span), self.read(g.tick, span));
                    self.walk_call(f, vec![v, clock, tick], UNIT, span)
                }
                Holds::Since(fields) => {
                    let me = self.hold(out, v, "since", span);
                    let (name, _) = fields
                        .iter()
                        .find(|&&(_, t)| self.is_clock(t))
                        .expect("it holds a clock");
                    let (of, clock) = (self.read(me, span), self.read(g.by, span));
                    out.push(TStmt::Assign {
                        place: Place::Field(of, name.clone()),
                        value: clock,
                        span,
                    });
                    let began = self.field_of(me, "began", INT, span);
                    let never = self.p.add(TExprKind::Number(NO_STEP), INT, span);
                    let cond = self
                        .p
                        .add(TExprKind::Binary(BinOp::Lt, began, never), BOOL, span);
                    let (of, tick) = (self.read(me, span), self.read(g.tick, span));
                    let put = self.framework_fn(crate::framework::ACT, "put");
                    let expr = self.walk_call(put, vec![of, tick], UNIT, span);
                    let begin = TStmt::Expr { expr, span };
                    self.p.add(
                        TExprKind::If {
                            cond,
                            bind: None,
                            then: Block {
                                stmts: vec![begin],
                                tail: None,
                            },
                            els: None,
                        },
                        UNIT,
                        span,
                    )
                }
                Holds::Struct(fields) => {
                    let me = self.hold(out, v, "of", span);
                    for (name, fty) in fields {
                        if self.winds(fty, &mut Vec::new()) {
                            let value = self.field_of(me, &name, fty, span);
                            self.wound(out, value, fty, g, false);
                        }
                    }
                    return;
                }
                Holds::Tuple(ts) => {
                    let me = self.hold(out, v, "of", span);
                    for (i, t) in ts.into_iter().enumerate() {
                        if self.winds(t, &mut Vec::new()) {
                            let of = self.read(me, span);
                            let part = self.p.add(TExprKind::TupleGet(of, i as u32), t, span);
                            self.wound(out, part, t, g, false);
                        }
                    }
                    return;
                }
                Holds::Optional(t) => {
                    let wind = |c: &mut Self, out: &mut Vec<TStmt>, held| {
                        let me = c.read(held, span);
                        c.wound(out, me, t, g, false);
                        None
                    };
                    self.if_there(v, ty, span, wind, None)
                }
                Holds::List(t) | Holds::Map(_, t) => {
                    let x = self.walk_local("x", t, span);
                    let mut stmts = Vec::new();
                    let me = self.read(x, span);
                    self.wound(&mut stmts, me, t, g, false);
                    out.push(TStmt::Each {
                        key: None,
                        var: Some(x),
                        list: v,
                        body: Block { stmts, tail: None },
                        span,
                    });
                    return;
                }
                Holds::Enum(_) => {
                    let me = self.hold(out, v, "of", span);
                    let wind = |c: &mut Self,
                                out: &mut Vec<TStmt>,
                                _,
                                binds: &[LocalId],
                                ts: &[TypeId]| {
                        for (&b, &t) in binds.iter().zip(ts) {
                            let one = c.read(b, span);
                            c.wound(out, one, t, g, false);
                        }
                        None
                    };
                    let acts = |c: &mut Self, t: TypeId| c.winds(t, &mut Vec::new());
                    self.each_case(me, ty, UNIT, span, acts, wind)
                }
            }
        };
        out.push(TStmt::Expr { expr, span });
    }

    /// `v` on its way to `next`.
    fn blended(
        &mut self,
        out: &mut Vec<TStmt>,
        v: TExprId,
        next: TExprId,
        ty: TypeId,
        g: Given,
        here: bool,
    ) -> TExprId {
        let span = g.span;
        if !self.blends(ty, &mut Vec::new()) {
            return self.copy_in(out, v, ty, g, false);
        }
        if !here && self.apart(ty, g.much) {
            let f = self.walk_fn(Walk::Blend, ty, span);
            let t = self.read(g.by, span);
            return self.walk_call(f, vec![v, next, t], ty, span);
        }
        match self.holds(ty) {
            Holds::One => {
                let f = self.walks_own(self.between(ty).expect("it blends"));
                if g.much || self.between(ty) != Some("between") {
                    let t = self.read(g.by, span);
                    return self.walk_call(f, vec![v, next, t], ty, span);
                }
                // Most numbers of a thing don't change in a step.
                let (x, y) = (
                    self.hold(out, v, "x", span),
                    self.hold(out, next, "y", span),
                );
                let (a, b) = (self.read(x, span), self.read(y, span));
                let cond = self.p.add(TExprKind::Binary(BinOp::Eq, a, b), BOOL, span);
                let args = vec![
                    self.read(x, span),
                    self.read(y, span),
                    self.read(g.by, span),
                ];
                let way = self.walk_call(f, args, ty, span);
                let same = self.read(x, span);
                let block = |tail| Block {
                    stmts: Vec::new(),
                    tail: Some(tail),
                };
                self.p.add(
                    TExprKind::If {
                        cond,
                        bind: None,
                        then: block(same),
                        els: Some(block(way)),
                    },
                    ty,
                    span,
                )
            }
            Holds::Open => {
                let f = self.walks_own("blended");
                let t = self.read(g.by, span);
                self.walk_call(f, vec![v, next, t], ty, span)
            }
            Holds::Since(_) | Holds::Set => self.copy_in(out, v, ty, g, false),
            Holds::Struct(fields) => {
                let (x, y) = (
                    self.hold(out, v, "from", span),
                    self.hold(out, next, "to", span),
                );
                let mut given = Vec::new();
                for (name, fty) in fields {
                    let a = self.field_of(x, &name, fty, span);
                    let value = if self.blends(fty, &mut Vec::new()) {
                        let b = self.field_of(y, &name, fty, span);
                        self.blended(out, a, b, fty, g, false)
                    } else {
                        self.copy_in(out, a, fty, g, false)
                    };
                    given.push((name, value));
                }
                self.new_of(ty, given, span)
            }
            Holds::Optional(t) => {
                let y = self.hold(out, next, "to", span);
                let none = self.nothing(span);
                let blend = |c: &mut Self, _: &mut Vec<TStmt>, x| {
                    let to = c.read(y, span);
                    Some(c.blended_to(x, to, t, g))
                };
                self.if_there(v, ty, span, blend, Some(none))
            }
            Holds::List(t) => {
                let y = self.hold(out, next, "to", span);
                let blend = |c: &mut Self, _: &mut Vec<TStmt>, i, x| {
                    // The same place in the other, `nil` past its end.
                    let (list, at) = (c.read(y, span), c.read(i, span));
                    let maybe = c.p.types.optional(t);
                    let to = c.p.add(TExprKind::Index(list, at), maybe, span);
                    c.blended_to(x, to, t, g)
                };
                self.each_new(out, v, ty, t, span, blend)
            }
            Holds::Map(k, t) => {
                let y = self.hold(out, next, "to", span);
                let blend = |c: &mut Self, _: &mut Vec<TStmt>, key, x| {
                    let (map, at) = (c.read(y, span), c.read(key, span));
                    let maybe = c.p.types.optional(t);
                    let to = c.p.add(TExprKind::Index(map, at), maybe, span);
                    c.blended_to(x, to, t, g)
                };
                self.each_kept(out, v, ty, (k, t), span, blend)
            }
            Holds::Tuple(ts) => {
                let (x, y) = (
                    self.hold(out, v, "from", span),
                    self.hold(out, next, "to", span),
                );
                let mut all = Vec::new();
                for (i, t) in ts.into_iter().enumerate() {
                    let (a, b) = (self.read(x, span), self.read(y, span));
                    let a = self.p.add(TExprKind::TupleGet(a, i as u32), t, span);
                    let b = self.p.add(TExprKind::TupleGet(b, i as u32), t, span);
                    all.push(self.blended(out, a, b, t, g, false));
                }
                self.p.add(TExprKind::Tuple(all), ty, span)
            }
            // A case goes only to the same case with other values.
            Holds::Enum(e) => {
                let (x, y) = (
                    self.hold(out, v, "from", span),
                    self.hold(out, next, "to", span),
                );
                let copy = |c: &mut Self, ty: TypeId| {
                    let mut stmts = Vec::new();
                    let me = c.read(x, span);
                    let tail = c.copy_in(&mut stmts, me, ty, g, false);
                    Block {
                        stmts,
                        tail: Some(tail),
                    }
                };
                let blend = |c: &mut Self,
                             _: &mut Vec<TStmt>,
                             i: u32,
                             binds: &[LocalId],
                             ts: &[TypeId]| {
                    let theirs: Vec<LocalId> =
                        ts.iter().map(|&t| c.walk_local("other", t, span)).collect();
                    let mut stmts = Vec::new();
                    let mut values = Vec::new();
                    for ((&a, &b), &t) in binds.iter().zip(&theirs).zip(ts) {
                        let (a, b) = (c.read(a, span), c.read(b, span));
                        values.push(c.blended(&mut stmts, a, b, t, g, false));
                    }
                    let made = c.p.add(TExprKind::NewCase(e, i, values), ty, span);
                    let arms = vec![
                        Arm {
                            pats: vec![Pattern::Case(i, theirs.into_iter().map(Some).collect())],
                            guard: None,
                            body: Block {
                                stmts,
                                tail: Some(made),
                            },
                            within: None,
                        },
                        Arm {
                            pats: vec![Pattern::Any],
                            guard: None,
                            body: copy(c, ty),
                            within: None,
                        },
                    ];
                    let scrutinee = c.read(y, span);
                    Some(c.p.add(TExprKind::Match { scrutinee, arms }, ty, span))
                };
                // One that holds a list and no number is copied whole.
                let acts = |c: &mut Self, t: TypeId| {
                    c.blends(t, &mut Vec::new()) || !c.shared(t, &mut Vec::new())
                };
                self.each_case(x, ty, ty, span, acts, blend)
            }
        }
    }

    /// `x` on its way to `to`, which may be `nil`: then a copy of it.
    fn blended_to(&mut self, x: LocalId, to: TExprId, ty: TypeId, g: Given) -> TExprId {
        let span = g.span;
        let mut stmts = Vec::new();
        let me = self.read(x, span);
        let tail = self.copy_in(&mut stmts, me, ty, g, false);
        let copy = Block {
            stmts,
            tail: Some(tail),
        };
        let blend = |c: &mut Self, out: &mut Vec<TStmt>, y| {
            let (a, b) = (c.read(x, span), c.read(y, span));
            Some(c.blended(out, a, b, ty, g, false))
        };
        let maybe = self.p.types.optional(ty);
        let made = self.if_there(to, maybe, span, blend, Some(copy));
        self.p.exprs[made as usize].ty = ty;
        made
    }
}

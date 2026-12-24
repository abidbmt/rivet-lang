//! Any value as text, as Rivet writes it: `print(x)` and `"{x}"` for a list,
//! a map, a set, a tuple, a struct, an enum or a Result. Each type shown gets
//! one function, `rivet_text_<type>`, made here from the typed program's own
//! parts, so the optimizer and the Luau writer see plain Rivet and read each
//! value as they read it anywhere: a case kept in a struct's fields, an enum
//! that is its case's number.
//!
//! A string inside another value is written in quotes, with Rivet's escapes;
//! a map's entries and a set's values are in order, by number where they are
//! numbers and by their text otherwise, so the same value always prints the
//! same. Numbers, bools and Roblox's values are Luau's own `tostring`.

use super::*;

impl Checker<'_> {
    /// Whether Luau's `tostring` writes a value of this type as Rivet does,
    /// so `print` and `{}` take it as it is.
    pub(super) fn plain_shown(&self, ty: TypeId) -> bool {
        matches!(
            self.p.types.get(self.p.types.base(ty)),
            Ty::Int
                | Ty::Number
                | Ty::Moment
                | Ty::String
                | Ty::Rich
                | Ty::Bool
                | Ty::Error
                | Ty::Never
                | Ty::Any
                | Ty::Class(_)
                | Ty::Tag(_)
                | Ty::Kids(_)
                | Ty::Data(..)
                | Ty::Enum(_)
        )
    }

    /// Whether a value of this type can be shown: every type but a generic
    /// function's own type parameter, whose type is known only where it is
    /// called.
    pub(super) fn showable(&self, ty: TypeId) -> bool {
        !self.p.types.has_param(ty)
    }

    /// The text of `v`: a string itself, a number, bool or Roblox value as
    /// Luau writes it, and anything else through its type's function.
    pub(super) fn shown_text(&mut self, v: TExprId) -> TExprId {
        let x = self.p.expr(v);
        let (ty, span) = (x.ty, x.span);
        match self.p.types.get(self.p.types.base(ty)) {
            Ty::String | Ty::Rich => v,
            _ if self.plain_shown(ty) => {
                self.p
                    .add(TExprKind::Interp(vec![Piece::Value(v)]), STRING, span)
            }
            _ => self.show_call(v),
        }
    }

    /// The text of a value inside another: a string in quotes.
    fn inner_text(&mut self, v: TExprId) -> TExprId {
        let x = self.p.expr(v);
        if matches!(
            self.p.types.get(self.p.types.base(x.ty)),
            Ty::String | Ty::Rich
        ) {
            let span = x.span;
            return self
                .p
                .add(TExprKind::Builtin(Builtin::Quote, vec![v]), STRING, span);
        }
        self.shown_text(v)
    }

    /// A value inside another's text, as a piece of an interpolation: a
    /// number, bool or Roblox value as it is, which Luau's `{}` writes.
    fn inner_piece(&mut self, v: TExprId) -> Piece {
        let ty = self.p.expr(v).ty;
        if !matches!(
            self.p.types.get(self.p.types.base(ty)),
            Ty::String | Ty::Rich
        ) && self.plain_shown(ty)
        {
            return Piece::Value(v);
        }
        Piece::Value(self.inner_text(v))
    }

    /// A call of the function that shows `v`'s type.
    fn show_call(&mut self, v: TExprId) -> TExprId {
        let x = self.p.expr(v);
        let (ty, span) = (x.ty, x.span);
        let f = self.show_fn(ty, span);
        let fty = self.p.types.add(Ty::Fn(vec![ty], STRING));
        let callee = self.p.add(TExprKind::Fn(f), fty, span);
        self.p.add(TExprKind::Call(callee, vec![v]), STRING, span)
    }

    /// The function that shows a type, made the first time it is needed.
    fn show_fn(&mut self, ty: TypeId, span: Span) -> FnId {
        if let Some(&f) = self.show_fns.get(&ty) {
            return f;
        }
        let fid = self.p.fns.len() as FnId;
        // The space keeps it apart from every name a game can write.
        let name = format!("rivet_text {}", slug(&self.name_of(ty)));
        let param = self.made_local("value", ty, false, span);
        self.p.fns.push(Function {
            name,
            generics: Vec::new(),
            params: vec![param],
            many: false,
            defaults: Vec::new(),
            ret: STRING,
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
        self.show_fns.insert(ty, fid);
        self.show_order.push(fid);
        let body = self.show_body(param, ty, span);
        self.p.fns[fid as usize].body = body;
        fid
    }

    /// A local the checker makes, which no Rivet name reaches.
    pub(super) fn made_local(
        &mut self,
        name: &str,
        ty: TypeId,
        mutable: bool,
        span: Span,
    ) -> LocalId {
        let id = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name: name.to_string(),
            ty,
            mutable,
            // No width, so no tool takes it for a name the source declares.
            span: Span {
                start: span.start,
                end: span.start,
            },
            side: Side::Both,
            made: Made::No,
        });
        id
    }

    pub(super) fn read(&mut self, l: LocalId, span: Span) -> TExprId {
        let ty = self.p.locals[l as usize].ty;
        self.p.add(TExprKind::Local(l), ty, span)
    }

    fn text(&mut self, s: &str, span: Span) -> TExprId {
        self.p.add(TExprKind::String(s.to_string()), STRING, span)
    }

    /// `"before" + a + "between" + b + ... + "after"`, as one string.
    fn joined(&mut self, parts: Vec<Piece>, span: Span) -> TExprId {
        self.p.add(TExprKind::Interp(parts), STRING, span)
    }

    /// The body of the function that shows `ty`, given its value in `v`.
    fn show_body(&mut self, v: LocalId, ty: TypeId, span: Span) -> Block {
        let tail = |e: TExprId| Block {
            stmts: Vec::new(),
            tail: Some(e),
        };
        match self.p.types.get(ty).clone() {
            Ty::Struct(sid, _) => {
                let def = self.p.structs[sid as usize].clone();
                let mut parts = vec![Piece::Text(format!("{}(", def.name))];
                for (i, (name, fty, _)) in def.fields.iter().enumerate() {
                    let fty = self.of_args(ty, *fty);
                    let me = self.read(v, span);
                    let field = self.p.add(TExprKind::Field(me, name.clone()), fty, span);
                    let shown = self.inner_piece(field);
                    let sep = if i == 0 { "" } else { ", " };
                    parts.push(Piece::Text(format!("{sep}{name}: ")));
                    parts.push(shown);
                }
                parts.push(Piece::Text(")".to_string()));
                tail(self.joined(parts, span))
            }
            Ty::OwnEnum(eid, _) => {
                let def = self.p.enums[eid as usize].clone();
                let mut arms = Vec::new();
                for (ci, case) in def.cases.iter().enumerate() {
                    if case.fields.is_empty() {
                        let t = self.text(&case.name, span);
                        arms.push(Arm {
                            pats: vec![Pattern::Case(ci as u32, Vec::new())],
                            guard: None,
                            body: tail(t),
                            within: None,
                        });
                        continue;
                    }
                    let mut binds = Vec::new();
                    let mut parts = vec![Piece::Text(format!("{}(", case.name))];
                    for (i, (name, fty)) in case.fields.iter().enumerate() {
                        let fty = self.of_args(ty, *fty);
                        let b = self.made_local(
                            if name.is_empty() { "part" } else { name },
                            fty,
                            false,
                            span,
                        );
                        binds.push(Some(b));
                        let r = self.read(b, span);
                        let shown = self.inner_piece(r);
                        let sep = if i == 0 { "" } else { ", " };
                        let label = if name.is_empty() {
                            String::new()
                        } else {
                            format!("{name}: ")
                        };
                        parts.push(Piece::Text(format!("{sep}{label}")));
                        parts.push(shown);
                    }
                    parts.push(Piece::Text(")".to_string()));
                    let t = self.joined(parts, span);
                    arms.push(Arm {
                        pats: vec![Pattern::Case(ci as u32, binds)],
                        guard: None,
                        body: tail(t),
                        within: None,
                    });
                }
                let scrutinee = self.read(v, span);
                tail(
                    self.p
                        .add(TExprKind::Match { scrutinee, arms }, STRING, span),
                )
            }
            Ty::Result(t, e) => {
                let mut arms = Vec::new();
                for (ci, (word, inner)) in [("Ok", t), ("Err", e)].into_iter().enumerate() {
                    if inner == UNIT {
                        let text = self.text(&format!("{word}()"), span);
                        arms.push(Arm {
                            pats: vec![Pattern::Case(ci as u32, vec![None])],
                            guard: None,
                            body: tail(text),
                            within: None,
                        });
                        continue;
                    }
                    let b = self.made_local("held", inner, false, span);
                    let r = self.read(b, span);
                    let shown = self.inner_piece(r);
                    let parts = vec![
                        Piece::Text(format!("{word}(")),
                        shown,
                        Piece::Text(")".to_string()),
                    ];
                    let text = self.joined(parts, span);
                    arms.push(Arm {
                        pats: vec![Pattern::Case(ci as u32, vec![Some(b)])],
                        guard: None,
                        body: tail(text),
                        within: None,
                    });
                }
                let scrutinee = self.read(v, span);
                tail(
                    self.p
                        .add(TExprKind::Match { scrutinee, arms }, STRING, span),
                )
            }
            Ty::Optional(inner) => {
                let held = self.made_local("held", inner, false, span);
                let r = self.read(held, span);
                let shown = self.inner_text(r);
                let none = self.text("nil", span);
                let cond = self.read(v, span);
                tail(self.p.add(
                    TExprKind::If {
                        cond,
                        bind: Some(held),
                        then: tail(shown),
                        els: Some(tail(none)),
                    },
                    STRING,
                    span,
                ))
            }
            Ty::Tuple(ts) => {
                let mut parts = vec![Piece::Text("(".to_string())];
                for (i, t) in ts.iter().enumerate() {
                    let me = self.read(v, span);
                    let part = self.p.add(TExprKind::TupleGet(me, i as u32), *t, span);
                    let shown = self.inner_piece(part);
                    if i > 0 {
                        parts.push(Piece::Text(", ".to_string()));
                    }
                    parts.push(shown);
                }
                parts.push(Piece::Text(")".to_string()));
                tail(self.joined(parts, span))
            }
            Ty::List(t) => {
                let (stmts, parts) = self.each_shown(v, t, None, span);
                self.bracketed(stmts, parts, "[", "]", span)
            }
            Ty::Set(t) => {
                let (stmts, parts) = self.each_shown(v, t, None, span);
                self.bracketed(stmts, parts, "Set([", "])", span)
            }
            Ty::Map(k, val) => {
                let (stmts, parts) = self.each_shown(v, k, Some(val), span);
                let mut b = self.bracketed(stmts, parts, "[", "]", span);
                // An empty map is written `[:]`.
                let me = self.read(v, span);
                let len = self.p.add(TExprKind::MapLen(me), INT, span);
                let zero = self.p.add(TExprKind::Number(0.0), INT, span);
                let empty = self
                    .p
                    .add(TExprKind::Binary(BinOp::Eq, len, zero), BOOL, span);
                let colon = self.text("[:]", span);
                let full = b.tail.take().unwrap();
                b.tail = Some(self.p.add(
                    TExprKind::If {
                        cond: empty,
                        bind: None,
                        then: tail(colon),
                        els: Some(tail(full)),
                    },
                    STRING,
                    span,
                ));
                b
            }
            Ty::Entity(sid) => {
                let name = self.p.structs[sid as usize].name.clone();
                let me = self.read(v, span);
                let parts = vec![
                    Piece::Text(format!("{name}(")),
                    Piece::Value(me),
                    Piece::Text(")".to_string()),
                ];
                tail(self.joined(parts, span))
            }
            Ty::Buffer => {
                let me = self.read(v, span);
                let len = self.p.add(
                    TExprKind::Static("buffer.len".to_string(), vec![me]),
                    INT,
                    span,
                );
                let parts = vec![
                    Piece::Text("buffer(".to_string()),
                    Piece::Value(len),
                    Piece::Text(" bytes)".to_string()),
                ];
                tail(self.joined(parts, span))
            }
            Ty::Unit => tail(self.text("()", span)),
            Ty::Nil => tail(self.text("nil", span)),
            _ => {
                let name = self.name_of(ty);
                tail(self.text(&name, span))
            }
        }
    }

    /// The text of each item of a list or set, or each `key: value` of a
    /// map, in a list of strings: a list in its order, a set's values and a
    /// map's keys by number when they are numbers, else by their text.
    fn each_shown(
        &mut self,
        v: LocalId,
        item: TypeId,
        value: Option<TypeId>,
        span: Span,
    ) -> (Vec<TStmt>, LocalId) {
        let strings = self.p.types.add(Ty::List(STRING));
        let parts = self.made_local("parts", strings, false, span);
        let empty = self.p.add(TExprKind::NewList(Vec::new()), strings, span);
        let mut stmts = vec![TStmt::Let {
            local: parts,
            value: empty,
            span,
        }];
        let list = matches!(self.p.types.get(self.p.locals[v as usize].ty), Ty::List(_));
        let numbers = !list && matches!(self.p.types.get(item), Ty::Int | Ty::Number);
        if numbers {
            // The keys first, put in order, then each shown.
            let keys_ty = self.p.types.add(Ty::List(item));
            let keys = self.made_local("keys", keys_ty, false, span);
            let none = self.p.add(TExprKind::NewList(Vec::new()), keys_ty, span);
            stmts.push(TStmt::Let {
                local: keys,
                value: none,
                span,
            });
            let k = self.made_local("key", item, false, span);
            let to = self.read(keys, span);
            let kr = self.read(k, span);
            let push = self.p.add(TExprKind::Push(to, kr), UNIT, span);
            let list_e = self.read(v, span);
            // A set's values and a map's keys are the keys of its table.
            let (key, var) = (Some(k), None);
            stmts.push(TStmt::Each {
                key,
                var,
                list: list_e,
                body: Block {
                    stmts: vec![TStmt::Expr { expr: push, span }],
                    tail: None,
                },
                span,
            });
            let sorted = self.read(keys, span);
            let before = self.before(item, span);
            let sort = self.p.add(TExprKind::Sort(sorted, before), UNIT, span);
            stmts.push(TStmt::Expr { expr: sort, span });
            let k2 = self.made_local("key", item, false, span);
            let mut body = Vec::new();
            let shown = match value {
                None => {
                    let r = self.read(k2, span);
                    self.inner_text(r)
                }
                Some(vt) => {
                    let held = self.made_local("held", vt, false, span);
                    let r = self.read(k2, span);
                    let ks = self.inner_piece(r);
                    let h = self.read(held, span);
                    let vs = self.inner_piece(h);
                    let entry = self.joined(vec![ks, Piece::Text(": ".to_string()), vs], span);
                    let to = self.read(parts, span);
                    let push = self.p.add(TExprKind::Push(to, entry), UNIT, span);
                    let m = self.read(v, span);
                    let kr = self.read(k2, span);
                    let opt = self.p.types.optional(vt);
                    let at = self.p.add(TExprKind::Index(m, kr), opt, span);
                    let found = self.p.add(
                        TExprKind::If {
                            cond: at,
                            bind: Some(held),
                            then: Block {
                                stmts: vec![TStmt::Expr { expr: push, span }],
                                tail: None,
                            },
                            els: None,
                        },
                        UNIT,
                        span,
                    );
                    body.push(TStmt::Expr { expr: found, span });
                    let keys_e = self.read(keys, span);
                    stmts.push(TStmt::Each {
                        key: None,
                        var: Some(k2),
                        list: keys_e,
                        body: Block {
                            stmts: body,
                            tail: None,
                        },
                        span,
                    });
                    return (stmts, parts);
                }
            };
            let to = self.read(parts, span);
            let push = self.p.add(TExprKind::Push(to, shown), UNIT, span);
            body.push(TStmt::Expr { expr: push, span });
            let keys_e = self.read(keys, span);
            stmts.push(TStmt::Each {
                key: None,
                var: Some(k2),
                list: keys_e,
                body: Block {
                    stmts: body,
                    tail: None,
                },
                span,
            });
            return (stmts, parts);
        }
        // Each shown as it comes, then the texts put in order, but a list's.
        let k = self.made_local("item", item, false, span);
        let r = self.read(k, span);
        let (key, var, shown) = match value {
            None if list => (None, Some(k), self.inner_text(r)),
            None => (Some(k), None, self.inner_text(r)),
            Some(vt) => {
                let ks = self.inner_piece(r);
                let held = self.made_local("held", vt, false, span);
                let h = self.read(held, span);
                let vs = self.inner_piece(h);
                let entry = self.joined(vec![ks, Piece::Text(": ".to_string()), vs], span);
                (Some(k), Some(held), entry)
            }
        };
        let to = self.read(parts, span);
        let push = self.p.add(TExprKind::Push(to, shown), UNIT, span);
        let list_e = self.read(v, span);
        stmts.push(TStmt::Each {
            key,
            var,
            list: list_e,
            body: Block {
                stmts: vec![TStmt::Expr { expr: push, span }],
                tail: None,
            },
            span,
        });
        if !list {
            let sorted = self.read(parts, span);
            let before = self.before(STRING, span);
            let sort = self.p.add(TExprKind::Sort(sorted, before), UNIT, span);
            stmts.push(TStmt::Expr { expr: sort, span });
        }
        (stmts, parts)
    }

    /// `|a, b| a < b`.
    fn before(&mut self, ty: TypeId, span: Span) -> TExprId {
        let a = self.made_local("a", ty, false, span);
        let b = self.made_local("b", ty, false, span);
        let ra = self.read(a, span);
        let rb = self.read(b, span);
        let lt = self.p.add(TExprKind::Binary(BinOp::Lt, ra, rb), BOOL, span);
        let fty = self.p.types.add(Ty::Fn(vec![ty, ty], BOOL));
        self.p.add(
            TExprKind::Closure {
                params: vec![a, b],
                body: Block {
                    stmts: Vec::new(),
                    tail: Some(lt),
                },
            },
            fty,
            span,
        )
    }

    /// `open + parts.join(", ") + close`, after the lines that made `parts`.
    fn bracketed(
        &mut self,
        stmts: Vec<TStmt>,
        parts: LocalId,
        open: &str,
        close: &str,
        span: Span,
    ) -> Block {
        let list = self.read(parts, span);
        let sep = self.text(", ", span);
        let joined = self.p.add(TExprKind::Join(list, sep), STRING, span);
        let tail = self.joined(
            vec![
                Piece::Text(open.to_string()),
                Piece::Value(joined),
                Piece::Text(close.to_string()),
            ],
            span,
        );
        Block {
            stmts,
            tail: Some(tail),
        }
    }
}

/// A type's name as a Luau name: `[Row]` is `list_Row`.
pub(super) fn slug(name: &str) -> String {
    let mut out = String::new();
    let mut gap = false;
    for c in name.chars() {
        if c.is_ascii_alphanumeric() {
            if gap && !out.is_empty() {
                out.push('_');
            }
            gap = false;
            out.push(c);
        } else {
            gap = true;
        }
    }
    if name.starts_with('[') && !out.is_empty() {
        out = format!("list_{out}");
    }
    out.truncate(40);
    out
}

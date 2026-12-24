//! Traits: `trait Priced { fn price(self) -> int }` names methods; a struct
//! that says it is one, `struct Item: Priced`, has each of them, its own or
//! the trait's default; a type parameter bound by one, `fn cheapest[T:
//! Priced]`, calls them.
//!
//! A generic function is one Luau function for every type, so a bound's
//! methods come in as values after the function's own: each call gives the
//! functions of the type it is called with, `cheapest(stock, Item_price)`,
//! and the body calls `T_price(item)`. A method a struct takes from a
//! trait's default is a function of the struct's own, `Item.label`, that
//! calls the default, a generic function of the trait's `Self`, with the
//! struct's methods.

use super::*;

/// `trait Priced { ... }`.
pub(super) struct TraitDef {
    pub name: String,
    /// `Self` inside it: a `Ty::Param` bound by the trait itself.
    pub me: TypeId,
    pub methods: Vec<TraitFn>,
}

/// A method a trait names.
pub(super) struct TraitFn {
    pub name: String,
    pub span: Span,
    /// Its values after `self`, and their names, with `Self` in them.
    pub params: Vec<TypeId>,
    pub names: Vec<String>,
    pub ret: TypeId,
    /// A method written with a body: a generic function of `Self`, which a
    /// struct that writes no method of its own calls.
    pub default: Option<FnId>,
}

impl Checker<'_> {
    /// `trait Priced`'s name, before any type is read.
    pub(super) fn declare_trait(
        &mut self,
        name: &tree::Name,
        generics: &[tree::Generic],
        own: bool,
    ) -> Option<u32> {
        if self.top.contains_key(&name.text) {
            self.error(name.span, format!("`{}` is already declared", name.text));
            return None;
        }
        if self.named_type_exists(&name.text) {
            self.error(name.span, format!("`{}` is already a type", name.text));
            return None;
        }
        if let Some(g) = generics.first() {
            self.planned(g.name.span, "a trait with type parameters");
            return None;
        }
        if !own && !self.game_name(name, "a trait") {
            return None;
        }
        let tid = self.traits.len() as u32;
        let me = self.p.types.param("Self");
        self.bounds.insert(me, vec![tid]);
        self.traits.push(TraitDef {
            name: name.text.clone(),
            me,
            methods: Vec::new(),
        });
        self.top.insert(name.text.clone(), Binding::Trait(tid));
        self.names.defs.push((name.span, Sym::Trait(tid)));
        Some(tid)
    }

    /// A trait's methods, once every type is known. A method with a body is
    /// a function of its own, generic in `Self`; its body is checked where
    /// the trait is declared.
    pub(super) fn trait_methods(&mut self, tid: u32, methods: &[tree::Method]) {
        let me = self.traits[tid as usize].me;
        let tname = self.traits[tid as usize].name.clone();
        for m in methods {
            let f = &m.f;
            if let Some(a) = m.attrs.first() {
                self.planned(a.span, "an attribute on a method");
                continue;
            }
            if let Some(w) = m.mods.first() {
                self.planned(w.span, "a word before a method's `fn`");
                continue;
            }
            if let Some(g) = f.generics.first() {
                self.planned(g.name.span, "a generic method");
                continue;
            }
            if super::is_operator(&f.name.text) || f.name.text == "<" {
                self.planned(f.name.span, "a trait's operator");
                continue;
            }
            if self.traits[tid as usize]
                .methods
                .iter()
                .any(|t| t.name == f.name.text)
            {
                let msg = format!("`{}` is already a method of `{tname}`", f.name.text);
                self.error(f.name.span, msg);
                continue;
            }
            if !f.params.first().is_some_and(|p| p.is_self) {
                self.diags.push(
                    Diagnostic::new(
                        f.name.span,
                        format!(
                            "a trait's method takes `self` first: `fn {}(self)`",
                            f.name.text
                        ),
                    )
                    .help(format!(
                        "`{tname}` names what a value of each type that is `{tname}` does"
                    )),
                );
                continue;
            }
            let body = f.body.is_some();
            self.type_params = HashMap::from([("Self".to_string(), me)]);
            let mut locals = vec![self.trait_local("self", me, f.params[0].name.span, body)];
            let mut params = Vec::new();
            let mut names = Vec::new();
            for p in &f.params[1..] {
                if p.is_self {
                    self.error(p.name.span, "`self` is a method's first value");
                    continue;
                }
                if let Some(d) = p.default {
                    let at = self.tree.expr(d).span;
                    self.planned(at, "a default value in a trait's method");
                }
                if p.many {
                    self.planned(
                        p.name.span,
                        "a trait's method that takes any number of values",
                    );
                }
                let ty = match p.ty {
                    Some(t) => self.ty(t),
                    None => {
                        self.error(
                            p.name.span,
                            format!("`{}` needs a type: `{}: int`", p.name.text, p.name.text),
                        );
                        ERROR
                    }
                };
                params.push(ty);
                names.push(p.name.text.clone());
                locals.push(self.trait_local(&p.name.text, ty, p.name.span, body));
            }
            if let Some(t) = f.params[0].ty {
                let at = self.tree.ty(t).span;
                self.error(
                    at,
                    "`self` is the value the method is called on: leave out its type",
                );
            }
            let ret = f.ret.map_or(UNIT, |r| self.ty(r));
            self.type_params.clear();
            let j = self.traits[tid as usize].methods.len() as u32;
            let default = if body {
                let fid = self.p.fns.len() as FnId;
                self.p.fns.push(Function {
                    name: format!("{tname}.{}", f.name.text),
                    generics: vec![me],
                    params: locals,
                    many: false,
                    defaults: Vec::new(),
                    ret,
                    until: false,
                    body: Block::default(),
                    span: f.name.span,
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
                self.names.defs.push((f.name.span, Sym::Fn(fid)));
                Some(fid)
            } else {
                self.names.defs.push((f.name.span, Sym::TraitFn(tid, j)));
                None
            };
            self.traits[tid as usize].methods.push(TraitFn {
                name: f.name.text.clone(),
                span: f.name.span,
                params,
                names,
                ret,
                default,
            });
        }
    }

    /// A value of a trait's method. One with no body has no function to
    /// read it, so its local is named only for the editor.
    fn trait_local(&mut self, name: &str, ty: TypeId, at: Span, body: bool) -> LocalId {
        let l = self.p.locals.len() as LocalId;
        let span = if body {
            at
        } else {
            Span {
                start: at.start,
                end: at.start,
            }
        };
        self.p.locals.push(Local {
            name: name.to_string(),
            ty,
            mutable: false,
            span,
            side: Side::Both,
            made: Made::No,
        });
        if !body && name != "self" {
            self.names.defs.push((at, Sym::Local(l)));
        }
        l
    }

    /// `Iterator`, Rivet's own trait, unless the game names a trait so.
    fn iterator_named(&self, t: tree::TypeId) -> bool {
        matches!(&self.tree.ty(t).kind, TypeKind::Path(path, args)
            if path.len() == 1
                && args.is_empty()
                && path[0].text == "Iterator"
                && !self.top.contains_key("Iterator"))
    }

    /// `struct Walk: Iterator`: `for` walks it through its `fn next(self)
    /// -> T?`, which gives each value, then `nil` when there are no more.
    /// It is Rivet's own, since what `next` gives is the struct's to say.
    fn iterator(&mut self, sid: StructId, s: tree::TypeId, at: Span) {
        if !self.iterators.insert(sid) {
            let span = self.tree.ty(s).span;
            self.error(span, "`Iterator` is already named here".to_string());
            return;
        }
        if self.walk_next(sid).is_some() {
            return;
        }
        let def = &self.p.structs[sid as usize];
        let name = def.name.clone();
        let own = def
            .methods
            .iter()
            .find(|(n, _)| n == "next")
            .map(|&(_, f)| self.p.fns[f as usize].span);
        let msg = match own {
            Some(_) => format!("`{name}.next` is not the method `Iterator` names"),
            None => format!("`{name}` is an `Iterator`, and has no `next`"),
        };
        self.diags.push(
            Diagnostic::new(own.unwrap_or(at), msg).help(
                "`Iterator` names `fn next(self) -> T?`: it gives each value, then nil when there are no more",
            ),
        );
    }

    /// The trait a bound or a struct's `: Priced` names.
    fn trait_named(&mut self, t: tree::TypeId, bound: bool) -> Option<u32> {
        let written = self.tree.ty(t);
        let span = written.span;
        let mut name = None;
        if let TypeKind::Path(path, args) = &written.kind
            && path.len() == 1
            && args.is_empty()
        {
            let n = path[0].text.clone();
            if let Some(&Binding::Trait(tid)) = self.top.get(&n) {
                self.names.uses.push((path[0].span, Sym::Trait(tid)));
                return Some(tid);
            }
            if !bound && api().class(&n).is_some() {
                self.diags.push(
                    Diagnostic::new(
                        span,
                        format!("`{n}` is a Roblox class, and only a `tag struct` is one"),
                    )
                    .help(format!(
                        "`tag struct Lamp: {n}` gives each {n} tagged `Lamp` its fields"
                    )),
                );
                return None;
            }
            name = Some(n);
        }
        if !bound && name.as_deref() == Some("Moves") {
            self.diags.push(
                Diagnostic::new(span, "`Moves` is a character's moves, which an asset struct names".to_string())
                    .help("`asset struct Heavy: Moves`, each field an `Animation` named for a move: `walk`, `run`, `idle`"),
            );
            return None;
        }
        if bound && name.as_deref() == Some("Iterator") {
            self.diags.push(
                Diagnostic::new(
                    span,
                    "`Iterator` can't bound a type parameter yet".to_string(),
                )
                .help("`for` walks the struct itself: take it as its own type"),
            );
            return None;
        }
        let what = name.map_or("this".to_string(), |n| format!("`{n}`"));
        let msg = if bound {
            format!("{what} is not a trait: a bound names one, as in `[T: Priced]`")
        } else {
            format!(
                "{what} is not a trait: a struct names the traits it is, as in `struct Item: Priced`"
            )
        };
        self.error(span, msg);
        None
    }

    /// A function's type parameters, each bound by the traits written after
    /// its `:`.
    pub(super) fn fn_type_params(&mut self, generics: &[tree::Generic]) -> Vec<TypeId> {
        let bare: Vec<tree::Generic> = generics
            .iter()
            .map(|g| tree::Generic {
                name: g.name.clone(),
                bounds: Vec::new(),
            })
            .collect();
        let params = self.type_params_of(&bare);
        for g in generics {
            let Some(&t) = params
                .iter()
                .find(|&&t| self.p.types.name(t) == g.name.text)
            else {
                continue;
            };
            let mut traits: Vec<u32> = Vec::new();
            for &b in &g.bounds {
                let Some(tid) = self.trait_named(b, true) else {
                    continue;
                };
                if traits.contains(&tid) {
                    let at = self.tree.ty(b).span;
                    let msg = format!(
                        "`{}` is already a bound here",
                        self.traits[tid as usize].name
                    );
                    self.error(at, msg);
                } else {
                    traits.push(tid);
                }
            }
            if !traits.is_empty() {
                self.bounds.insert(t, traits);
            }
        }
        params
    }

    /// `struct Item: Priced`, or `enum Ore: Priced`: it has each method the
    /// trait names, as the trait names it, or takes the trait's default.
    pub(super) fn conform(&mut self, owner: Owner, supers: &[tree::TypeId], at: Span) {
        let mut seen: Vec<u32> = Vec::new();
        for &s in supers {
            if self.iterator_named(s) {
                match owner {
                    Owner::Struct(sid) => self.iterator(sid, s, at),
                    Owner::Enum(_) | Owner::Class(_) => {
                        let span = self.tree.ty(s).span;
                        self.diags.push(
                            Diagnostic::new(span, "an enum can't be an `Iterator`".to_string())
                                .help("`for` walks a struct that holds where it is, through its `fn next(self) -> T?`"),
                        );
                    }
                }
                continue;
            }
            let Some(tid) = self.trait_named(s, false) else {
                continue;
            };
            let tname = self.traits[tid as usize].name.clone();
            if seen.contains(&tid) {
                let span = self.tree.ty(s).span;
                self.error(span, format!("`{tname}` is already named here"));
                continue;
            }
            seen.push(tid);
            let (sname, _) = self.owner_name(owner);
            let me = self.owner_type(owner);
            let mut fns = Vec::new();
            for j in 0..self.traits[tid as usize].methods.len() as u32 {
                let m = &self.traits[tid as usize].methods[j as usize];
                let (mname, default) = (m.name.clone(), m.default);
                let want = self.trait_fn_ty(tid, j, me);
                let own = self
                    .owner_methods(owner)
                    .iter()
                    .find(|(n, _)| *n == mname)
                    .map(|&(_, f)| f);
                let field = match owner {
                    Owner::Struct(sid) => self.p.structs[sid as usize]
                        .fields
                        .iter()
                        .any(|(n, _, _)| *n == mname)
                        .then_some("field"),
                    Owner::Enum(eid) => self.p.enums[eid as usize]
                        .cases
                        .iter()
                        .any(|c| c.name == mname)
                        .then_some("case"),
                    Owner::Class(_) => None,
                };
                if let Some(f) = own {
                    let func = &self.p.fns[f as usize];
                    let has_self = func
                        .params
                        .first()
                        .is_some_and(|&l| self.p.locals[l as usize].name == "self");
                    let ps: Vec<TypeId> = func
                        .params
                        .iter()
                        .map(|&l| self.p.locals[l as usize].ty)
                        .collect();
                    let (ret, span) = (func.ret, func.span);
                    let have = self.p.types.add(Ty::Fn(ps, ret));
                    if !has_self || have != want {
                        let shown = self.trait_fn_text(tid, j);
                        self.diags.push(
                            Diagnostic::new(
                                span,
                                format!("`{sname}.{mname}` is not the method `{tname}` names"),
                            )
                            .help(format!("`{tname}` names `{shown}`")),
                        );
                        continue;
                    }
                    fns.push(f);
                } else if let Some(what) = field {
                    self.error(
                        at,
                        format!("`{mname}` is a {what} of `{sname}`, and `{tname}` names a method `{mname}`"),
                    );
                } else if default.is_some() {
                    fns.push(self.default_wrapper(owner, tid, j, me));
                } else {
                    let shown = self.trait_fn_text(tid, j);
                    self.diags.push(
                        Diagnostic::new(
                            at,
                            format!("`{sname}` is `{tname}`, and has no `{mname}`"),
                        )
                        .help(format!("write `{shown} {{ ... }}` inside `{sname}`")),
                    );
                }
            }
            self.conforms.insert((owner, tid), fns);
        }
    }

    /// The type of a trait's method on `me`: `fn(Item) -> int`.
    fn trait_fn_ty(&mut self, tid: u32, j: u32, me: TypeId) -> TypeId {
        let t = &self.traits[tid as usize];
        let m = &t.methods[j as usize];
        let map = HashMap::from([(t.me, me)]);
        let (params, ret) = (m.params.clone(), m.ret);
        let mut ps = vec![me];
        ps.extend(params.iter().map(|&p| self.p.types.subst(p, &map)));
        let ret = self.p.types.subst(ret, &map);
        self.p.types.add(Ty::Fn(ps, ret))
    }

    /// A trait's method as it is written: `fn price(self) -> int`.
    fn trait_fn_text(&self, tid: u32, j: u32) -> String {
        let m = &self.traits[tid as usize].methods[j as usize];
        let mut parts = vec!["self".to_string()];
        for (n, &t) in m.names.iter().zip(&m.params) {
            parts.push(format!("{n}: {}", self.name_of(t)));
        }
        let ret = if m.ret == UNIT {
            String::new()
        } else {
            format!(" -> {}", self.name_of(m.ret))
        };
        format!("fn {}({}){ret}", m.name, parts.join(", "))
    }

    /// `Item.label` for a struct that takes `label` from a trait's default:
    /// its body, made by `default_bodies`, calls the default with the
    /// struct's methods.
    fn default_wrapper(&mut self, owner: Owner, tid: u32, j: u32, me: TypeId) -> FnId {
        let t = &self.traits[tid as usize];
        let m = &t.methods[j as usize];
        let map = HashMap::from([(t.me, me)]);
        let (mname, span, names, params, ret) = (
            m.name.clone(),
            m.span,
            m.names.clone(),
            m.params.clone(),
            m.ret,
        );
        let at = Span {
            start: span.start,
            end: span.start,
        };
        let mut locals = Vec::new();
        let mut add = |c: &mut Self, name: &str, ty: TypeId| {
            let l = c.p.locals.len() as LocalId;
            c.p.locals.push(Local {
                name: name.to_string(),
                ty,
                mutable: false,
                span: at,
                side: Side::Both,
                made: Made::No,
            });
            locals.push(l);
        };
        add(self, "self", me);
        for (n, &p) in names.iter().zip(&params) {
            let p = self.p.types.subst(p, &map);
            add(self, n, p);
        }
        let ret = self.p.types.subst(ret, &map);
        let (oname, oparams) = self.owner_name(owner);
        let fid = self.p.fns.len() as FnId;
        self.p.fns.push(Function {
            name: format!("{oname}.{mname}"),
            generics: oparams,
            params: locals,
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
        self.owner_methods_mut(owner).push((mname, fid));
        self.defaulted.push((owner, tid, j, fid));
        fid
    }

    /// The body of each method a struct takes from a default: the default,
    /// called with the struct's methods.
    pub(super) fn default_bodies(&mut self) {
        for (_, tid, j, w) in self.defaulted.clone() {
            let Some(default) = self.traits[tid as usize].methods[j as usize].default else {
                continue;
            };
            let func = &self.p.fns[w as usize];
            let (params, ret, span) = (func.params.clone(), func.ret, func.span);
            let me = self.p.locals[params[0] as usize].ty;
            let mut args: Vec<TExprId> = params
                .iter()
                .map(|&l| {
                    let ty = self.p.locals[l as usize].ty;
                    self.p.add(TExprKind::Local(l), ty, span)
                })
                .collect();
            let Some(vs) = self.witness_values(me, tid, span) else {
                continue;
            };
            args.extend(vs);
            let tys = args.iter().map(|&a| self.p.expr(a).ty).collect();
            let fty = self.p.types.add(Ty::Fn(tys, ret));
            let fe = self.p.add(TExprKind::Fn(default), fty, span);
            let call = self.p.add(TExprKind::Call(fe, args), ret, span);
            self.p.fns[w as usize].body = if ret == UNIT {
                Block {
                    stmts: vec![TStmt::Expr { expr: call, span }],
                    tail: None,
                }
            } else {
                Block {
                    stmts: Vec::new(),
                    tail: Some(call),
                }
            };
        }
    }

    /// The value a function bound by a trait is given for one of its
    /// methods, `T_price`, made the first time it is asked for.
    fn witness(&mut self, p: TypeId, tid: u32, j: u32) -> LocalId {
        if let Some(&l) = self.witnesses.get(&(p, tid, j)) {
            return l;
        }
        let ty = self.trait_fn_ty(tid, j, p);
        let m = &self.traits[tid as usize].methods[j as usize];
        let name = format!("{}_{}", self.p.types.name(p), m.name);
        let at = m.span.start;
        let l = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name,
            ty,
            mutable: false,
            span: Span { start: at, end: at },
            side: Side::Both,
            made: Made::No,
        });
        self.witnesses.insert((p, tid, j), l);
        l
    }

    /// The functions a call gives for a trait's methods, for the type `u`
    /// a type parameter is there: a struct's own, or the ones the function
    /// making the call was given. `None` when `u` is not the trait's.
    pub(super) fn witness_values(
        &mut self,
        u: TypeId,
        tid: u32,
        span: Span,
    ) -> Option<Vec<TExprId>> {
        let n = self.traits[tid as usize].methods.len() as u32;
        match self.p.types.get(u).clone() {
            Ty::Error => Some(Vec::new()),
            Ty::Struct(_, _) | Ty::OwnEnum(_, _) => {
                let owner = match self.p.types.get(u) {
                    Ty::Struct(sid, _) => Owner::Struct(*sid),
                    Ty::OwnEnum(eid, _) => Owner::Enum(*eid),
                    _ => unreachable!(),
                };
                let fns = self.conforms.get(&(owner, tid))?.clone();
                if fns.len() != n as usize {
                    // Told where the struct is declared.
                    return Some(Vec::new());
                }
                Some(
                    fns.iter()
                        .enumerate()
                        .map(|(j, &f)| {
                            let ty = self.trait_fn_ty(tid, j as u32, u);
                            self.p.add(TExprKind::Fn(f), ty, span)
                        })
                        .collect(),
                )
            }
            Ty::Param(_) if self.bounds.get(&u).is_some_and(|b| b.contains(&tid)) => Some(
                (0..n)
                    .map(|j| {
                        let l = self.witness(u, tid, j);
                        let ty = self.p.locals[l as usize].ty;
                        self.p.add(TExprKind::Local(l), ty, span)
                    })
                    .collect(),
            ),
            _ => None,
        }
    }

    /// A call whose type parameter is a type that is not its bound's.
    pub(super) fn unbound(&mut self, fname: &str, t: TypeId, u: TypeId, tid: u32, span: Span) {
        let tname = self.traits[tid as usize].name.clone();
        let (pname, uname) = (self.name_of(t), self.name_of(u));
        let msg = format!("`{fname}` takes a `{pname}` that is `{tname}`, and {uname} is not");
        let help = match self.p.types.get(u) {
            Ty::Struct(sid, _) => {
                let sname = self.p.structs[*sid as usize].name.clone();
                format!(
                    "say so where it is declared, `struct {sname}: {tname}`, and give it what `{tname}` names"
                )
            }
            Ty::OwnEnum(eid, _) => {
                let ename = self.p.enums[*eid as usize].name.clone();
                format!(
                    "say so where it is declared, `enum {ename}: {tname}`, and give it what `{tname}` names"
                )
            }
            Ty::Param(_) => format!("bind it by `{tname}` too: `[{uname}: {tname}]`"),
            _ => {
                format!("a struct or an enum is `{tname}` when it says so: `struct Item: {tname}`")
            }
        };
        self.diags.push(Diagnostic::new(span, msg).help(help));
    }

    /// `item.price()` on a value of a type parameter: a method of a trait
    /// it is bound by, called through the function the call was given.
    pub(super) fn bound_method(
        &mut self,
        o: TExprId,
        name: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> TExprId {
        let p = self.p.expr(o).ty;
        let traits = self.bounds.get(&p).cloned().unwrap_or_default();
        let hit = traits.iter().find_map(|&tid| {
            self.traits[tid as usize]
                .methods
                .iter()
                .position(|m| m.name == name.text)
                .map(|j| (tid, j as u32))
        });
        let Some((tid, j)) = hit else {
            let pname = self.name_of(p);
            let mut d = Diagnostic::new(
                name.span,
                format!("`{pname}` has no method `{}`", name.text),
            );
            let has = self
                .traits
                .iter()
                .find(|t| t.methods.iter().any(|m| m.name == name.text))
                .map(|t| t.name.clone());
            d = match has {
                Some(t) => d.help(format!("a bound gives it `{t}`'s methods: `[{pname}: {t}]`")),
                None => d.help(
                    "a type parameter has the methods of the traits that bind it, as in `[T: Priced]`",
                ),
            };
            self.diags.push(d);
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        };
        let m = &self.traits[tid as usize].methods[j as usize];
        let sym = match m.default {
            Some(f) => Sym::Fn(f),
            None => Sym::TraitFn(tid, j),
        };
        self.names.uses.push((name.span, sym));
        let fty = self.trait_fn_ty(tid, j, p);
        let Ty::Fn(ps, ret) = self.p.types.get(fty).clone() else {
            unreachable!()
        };
        if let Some(a) = args.iter().find_map(|a| a.name.as_ref()) {
            self.error(
                a.span,
                "a trait's method takes its values in order, without names",
            );
        }
        if args.len() + 1 != ps.len() {
            let n = ps.len() - 1;
            let msg = format!(
                "`{}` takes {n} value{}, and is given {}",
                name.text,
                if n == 1 { "" } else { "s" },
                args.len()
            );
            self.error(span, msg);
        }
        let mut values = vec![o];
        for (a, &t) in args
            .iter()
            .zip(ps[1..].iter().chain(std::iter::repeat(&ERROR)))
        {
            values.push(self.expr_to(a.value, t));
        }
        let l = self.witness(p, tid, j);
        let fe = self.p.add(TExprKind::Local(l), fty, name.span);
        self.p.add(TExprKind::Call(fe, values), ret, span)
    }

    /// The values a function bound by a trait is given, after its own, for
    /// each method of each trait of each of its type parameters.
    pub(super) fn hidden_params(&mut self) {
        for f in 0..self.p.fns.len() {
            let generics = self.p.fns[f].generics.clone();
            let mut hidden = Vec::new();
            for g in generics {
                for tid in self.bounds.get(&g).cloned().unwrap_or_default() {
                    for j in 0..self.traits[tid as usize].methods.len() as u32 {
                        hidden.push(self.witness(g, tid, j));
                    }
                }
            }
            if hidden.is_empty() {
                continue;
            }
            let func = &mut self.p.fns[f];
            if !func.defaults.is_empty() {
                func.defaults.resize(func.params.len() + hidden.len(), None);
            }
            func.params.extend(hidden);
        }
        self.p.traits = (0..self.traits.len())
            .map(|t| {
                let methods = (0..self.traits[t].methods.len() as u32)
                    .map(|j| self.trait_fn_text(t as u32, j))
                    .collect();
                (self.traits[t].name.clone(), methods)
            })
            .collect();
    }
}

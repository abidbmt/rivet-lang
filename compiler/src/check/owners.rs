//! What structs and enums share: methods, `ore.worth()`, and functions
//! called on the type's name, `Coin.gold(5)`. An enum's method is a function
//! whose first value is the enum, as a struct's is the struct, so it is
//! written as the free function a game would write by hand.

use super::*;

impl Checker<'_> {
    /// A struct's or enum's name and type parameters.
    pub(super) fn owner_name(&self, owner: Owner) -> (String, Vec<TypeId>) {
        match owner {
            Owner::Struct(s) => {
                let d = &self.p.structs[s as usize];
                (d.name.clone(), d.params.clone())
            }
            Owner::Enum(e) => {
                let d = &self.p.enums[e as usize];
                (d.name.clone(), d.params.clone())
            }
            Owner::Class(c) => (api().classes[c as usize].name.clone(), Vec::new()),
        }
    }

    /// The type `self` is in a method: `Item`, `Box[T]`, `Ore`.
    pub(super) fn owner_type(&mut self, owner: Owner) -> TypeId {
        let (_, params) = self.owner_name(owner);
        let t = match owner {
            Owner::Struct(s) => Ty::Struct(s, params),
            Owner::Enum(e) => Ty::OwnEnum(e, params),
            Owner::Class(c) => Ty::Class(c),
        };
        self.p.types.add(t)
    }

    pub(super) fn owner_methods(&self, owner: Owner) -> &[(String, FnId)] {
        match owner {
            Owner::Struct(s) => &self.p.structs[s as usize].methods,
            Owner::Enum(e) => &self.p.enums[e as usize].methods,
            Owner::Class(c) => self.p.class_methods.get(&c).map_or(&[], |v| v.as_slice()),
        }
    }

    pub(super) fn owner_methods_mut(&mut self, owner: Owner) -> &mut Vec<(String, FnId)> {
        match owner {
            Owner::Struct(s) => &mut self.p.structs[s as usize].methods,
            Owner::Enum(e) => &mut self.p.enums[e as usize].methods,
            Owner::Class(c) => self.p.class_methods.entry(c).or_default(),
        }
    }

    /// `ore.worth()`: a method of an enum, with the enum's types put in.
    pub(super) fn enum_method(
        &mut self,
        o: TExprId,
        eid: EnumId,
        name: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> TExprId {
        let def = &self.p.enums[eid as usize];
        let ename = def.name.clone();
        if let Some(&(_, fid)) = def.methods.iter().find(|(n, _)| *n == name.text) {
            self.names.uses.push((name.span, Sym::Fn(fid)));
            let func = &self.p.fns[fid as usize];
            if !func
                .params
                .first()
                .is_some_and(|&l| self.p.locals[l as usize].name == "self")
            {
                let msg = format!(
                    "`{}` has no `self`, so it is called on the enum's name: `{ename}.{}(...)`",
                    name.text, name.text
                );
                self.error(name.span, msg);
                for a in args {
                    self.expr(a.value, None);
                }
                return self.err_expr(span);
            }
            return self.fn_call(fid, Some(o), name.span, args, None, span);
        }
        let near = Self::nearest(&name.text, def.methods.iter().map(|(n, _)| n.as_str()));
        let mut d = Diagnostic::new(
            name.span,
            format!("`{ename}` has no method `{}`", name.text),
        );
        d = match near {
            Some(near) => d.help(format!("did you mean `{near}`?")),
            None => d.help(format!(
                "a method goes inside the enum, after its cases: `fn {}(self) {{ match self {{ ... }} }}`",
                name.text
            )),
        };
        self.diags.push(d);
        for a in args {
            self.expr(a.value, None);
        }
        self.err_expr(span)
    }

    /// `Ore.all()`: a function inside an enum with no `self`, called on the
    /// enum's name.
    pub(super) fn enum_fn(
        &mut self,
        eid: EnumId,
        callee: ExprId,
        name: &tree::Name,
        args: &[Arg],
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let def = &self.p.enums[eid as usize];
        let ename = def.name.clone();
        let fid = def
            .methods
            .iter()
            .find(|(n, _)| *n == name.text)
            .map(|&(_, f)| f)
            .unwrap();
        self.member(name.span, Recv::OwnEnum(eid));
        self.names.uses.push((name.span, Sym::Fn(fid)));
        let func = &self.p.fns[fid as usize];
        if func
            .params
            .first()
            .is_some_and(|&l| self.p.locals[l as usize].name == "self")
        {
            let lower = ename.to_lowercase();
            let msg = format!(
                "`{}` is called on a value of `{ename}`: `{lower}.{}(...)`",
                name.text, name.text
            );
            self.error(name.span, msg);
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        // `Ore.all()`, a function that writes every case again.
        if self.every_case_fns.contains(&fid) {
            for a in args {
                self.expr(a.value, None);
            }
            let whole = format!("{ename}.cases");
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!(
                        "`{ename}.{}` writes every case of `{ename}` again: `{whole}` is that list",
                        name.text
                    ),
                )
                .old_form(Fix::Replace {
                    title: format!("Write `{whole}`"),
                    span,
                    text: whole.clone(),
                })
                .help(format!("write `{whole}`")),
            );
            // What the function gave, so nothing after it errs as well.
            return self.every_case_value(eid, hint, span);
        }
        let cspan = self.tree.expr(callee).span;
        self.fn_call(fid, None, cspan, args, hint, span)
    }
}

impl Checker<'_> {
    /// The Roblox class an `impl` adds methods to. An `impl` of a struct or
    /// enum is an error: its methods go inside it.
    pub(super) fn impl_class(&mut self, ty: tree::TypeId) -> Option<u32> {
        let t = self.ty(ty);
        let span = self.tree.ty(ty).span;
        match self.p.types.get(t).clone() {
            Ty::Class(c) => Some(c),
            Ty::Struct(..) | Ty::OwnEnum(..) => {
                let name = self.name_of(t);
                self.diags.push(
                    Diagnostic::new(span, format!("`{name}` is the game's own: its methods go inside it"))
                    .help(format!("write them inside `{name}`'s braces; an `impl` adds methods to a Roblox class, `impl BasePart {{ }}`")),
                );
                None
            }
            Ty::Error => None,
            _ => {
                let name = self.name_of(t);
                self.diags.push(
                    Diagnostic::new(
                        span,
                        format!("an `impl` adds methods to a Roblox class, and `{name}` is none"),
                    )
                    .help("`impl BasePart { fn players(self) -> [Player] { ... } }`"),
                );
                None
            }
        }
    }

    /// Whether a method an `impl` adds to a Roblox class may take its
    /// name: never one Roblox's class has, and always in lower case, so it
    /// can't be one Roblox adds later.
    pub(super) fn class_method_name(&mut self, class: u32, f: &tree::FnDecl) -> bool {
        let api = api();
        let cname = &api.classes[class as usize].name;
        if api.member(class as usize, &f.name.text).is_some() {
            self.diags.push(
                Diagnostic::new(
                    f.name.span,
                    format!("`{}` is Roblox's own member of `{cname}`", f.name.text),
                )
                .help("name this method another way, in lower case as Rivet's are"),
            );
            return false;
        }
        if !f.name.text.starts_with(|c: char| c.is_ascii_lowercase()) {
            self.diags.push(
                Diagnostic::new(
                    f.name.span,
                    format!(
                        "a method an `impl` adds to `{cname}` starts with a lower case letter: Roblox's start with a capital, and may add `{}` one day",
                        f.name.text
                    ),
                )
                .help(format!("`{}`", snake(&f.name.text))),
            );
            return false;
        }
        if !f.params.first().is_some_and(|p| p.is_self) {
            self.diags.push(Diagnostic::new(
                f.name.span,
                format!(
                    "`{}` is called on {} `{cname}`, so it takes `self` first",
                    f.name.text,
                    if cname.starts_with(['A', 'E', 'I', 'O', 'U']) {
                        "an"
                    } else {
                        "a"
                    }
                ),
            ));
            return false;
        }
        true
    }

    /// The Roblox class an `impl` adds a method of this name to, when one
    /// does: `BasePart` for `entered`.
    pub(super) fn method_owner(&self, name: &str) -> Option<String> {
        let mut owners: Vec<u32> = self
            .p
            .class_methods
            .iter()
            .filter(|(_, ms)| ms.iter().any(|(n, _)| n == name))
            .map(|(c, _)| *c)
            .collect();
        owners.sort();
        owners
            .first()
            .map(|&c| api().classes[c as usize].name.clone())
    }

    /// The method an `impl` added to the class, or to a class it is: the
    /// nearest, `BasePart`'s before `Instance`'s.
    pub(super) fn class_method(&self, class: u32, name: &str) -> Option<FnId> {
        let api = api();
        let mut c = Some(class as usize);
        while let Some(i) = c {
            if let Some(ms) = self.p.class_methods.get(&(i as u32))
                && let Some(&(_, f)) = ms.iter().find(|(n, _)| n == name)
            {
                return Some(f);
            }
            c = api.classes[i].superclass;
        }
        None
    }
}

/// A capitalised name in lower case with underscores: `Players` as
/// `players`, `IsHome` as `is_home`.
fn snake(name: &str) -> String {
    let mut out = String::new();
    for (i, ch) in name.chars().enumerate() {
        if ch.is_ascii_uppercase() {
            if i > 0 {
                out.push('_');
            }
            out.push(ch.to_ascii_lowercase());
        } else {
            out.push(ch);
        }
    }
    out
}

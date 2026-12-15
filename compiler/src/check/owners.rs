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
        }
    }

    /// The type `self` is in a method: `Item`, `Box[T]`, `Ore`.
    pub(super) fn owner_type(&mut self, owner: Owner) -> TypeId {
        let (_, params) = self.owner_name(owner);
        let t = match owner {
            Owner::Struct(s) => Ty::Struct(s, params),
            Owner::Enum(e) => Ty::OwnEnum(e, params),
        };
        self.p.types.add(t)
    }

    pub(super) fn owner_methods(&self, owner: Owner) -> &[(String, FnId)] {
        match owner {
            Owner::Struct(s) => &self.p.structs[s as usize].methods,
            Owner::Enum(e) => &self.p.enums[e as usize].methods,
        }
    }

    pub(super) fn owner_methods_mut(&mut self, owner: Owner) -> &mut Vec<(String, FnId)> {
        match owner {
            Owner::Struct(s) => &mut self.p.structs[s as usize].methods,
            Owner::Enum(e) => &mut self.p.enums[e as usize].methods,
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

//! What to write for a name read on the side it doesn't live on: a function
//! both sides call, a `synced var`, or a name of that side's own.

use super::*;

impl Checker<'_> {
    /// What a top-level name read on `here` could be instead, by what it
    /// holds and what its value is worked out from.
    pub(super) fn other_side_help(&mut self, l: LocalId, here: Side) -> Option<String> {
        let value = self.p.body.stmts.iter().find_map(|s| match s {
            TStmt::Let { local, value, .. } if *local == l => Some(*value),
            _ => None,
        })?;
        let local = &self.p.locals[l as usize];
        let (name, ty, mutable) = (local.name.clone(), local.ty, local.mutable);
        let written = self.top_let(&name, local.span)?;
        let text = self.text_of(written.1);
        let is_pub = if written.0 { "pub " } else { "" };
        let short = text.len() <= 60 && !text.contains('\n');
        let both = !mutable && self.either_side(value, 0);
        if both && here == Side::Server && self.pure(value) {
            let line = if short { text } else { "...".into() };
            return Some(format!(
                "take `client` away: a `let` of a plain value is on both sides, `{is_pub}let {name} = {line}`"
            ));
        }
        // A list or struct made anew by each call is no one thing to change.
        if both && short && self.plain_type(ty) {
            let call = name.to_lowercase();
            return Some(format!(
                "a `let` that code works out is on one side; a function is on both: `{is_pub}fn {call}() -> {} {{ {text} }}`",
                self.name_of(ty)
            ));
        }
        if here == Side::Server {
            return self.plain_type(ty).then(|| {
                "only that client has it, so it tells the server in a `server remote fn`, which checks it"
                    .to_string()
            });
        }
        if self.synced_can_hold(ty) && self.not_both(value, &mut Vec::new()).is_none() {
            let ty = match written.2 {
                Some(t) => format!(": {t}"),
                None => String::new(),
            };
            let line = if short { text } else { "...".into() };
            return Some(format!(
                "a `synced var` is sent to every client each time it changes: `{is_pub}synced var {name}{ty} = {line}`"
            ));
        }
        let instance = matches!(
            self.p.types.get(self.p.types.strip_optional(ty)),
            Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_)
        );
        (instance && short).then(|| {
            format!(
                "each client finds its own, under another name: `client let own_{name} = {text}`"
            )
        })
    }

    /// The top-level `let` or `var` that makes the name at `at`: whether it
    /// is `pub`, its value, and its type as written.
    fn top_let(&self, name: &str, at: Span) -> Option<(bool, ExprId, Option<String>)> {
        self.tree.top.iter().find_map(|&s| {
            let StmtKind::Decl { decl, mods, .. } = &self.tree.stmt(s).kind else {
                return None;
            };
            let (here, ty, value) = match decl {
                DeclKind::Let { pat, ty, value, .. } => {
                    let pat = self.tree.pat(*pat);
                    let named = matches!(&pat.kind, PatKind::Name(n) if n == name);
                    (named && pat.span == at, ty, value)
                }
                DeclKind::Var {
                    name: n,
                    ty,
                    value: Some(value),
                } => (n.text == name && n.span == at, ty, value),
                _ => return None,
            };
            here.then(|| {
                let ty = ty.map(|t| crate::syntax::print::print_type(self.tree, t));
                (mods.iter().any(|m| m.text == "pub"), *value, ty)
            })
        })
    }

    /// Whether each side can work `v` out for itself and get the same: it
    /// reads only what both have, through functions that do too.
    fn either_side(&self, v: TExprId, depth: u32) -> bool {
        let here = match &self.p.expr(v).kind {
            TExprKind::ListLen(_)
            | TExprKind::MapLen(_)
            | TExprKind::ListIndex(..)
            | TExprKind::Index(..)
            | TExprKind::Contains(..)
            | TExprKind::Join(..)
            | TExprKind::Coalesce(..)
            | TExprKind::Tuple(_)
            | TExprKind::TupleGet(..) => true,
            TExprKind::Field(o, _) => !matches!(
                self.p.types.get(self.p.expr(*o).ty),
                Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_)
            ),
            TExprKind::Global(g) | TExprKind::Static(g, _)
                if g.starts_with("math.") || g.starts_with("string.") =>
            {
                !g.contains("random")
            }
            // A function of the game's: its own lines too.
            TExprKind::Fn(f) => {
                let func = &self.p.fns[*f as usize];
                func.side == Side::Both
                    && func.remote == Remote::No
                    && depth < 4
                    && match (func.body.stmts.as_slice(), func.body.tail) {
                        ([], Some(tail)) => self.either_side(tail, depth + 1),
                        _ => false,
                    }
            }
            TExprKind::Call(..) => true,
            _ => self.pure_here(v),
        };
        here && self
            .p
            .children(v)
            .into_iter()
            .all(|c| self.either_side(c, depth))
    }

    fn plain_type(&self, ty: TypeId) -> bool {
        matches!(
            self.p.types.get(self.p.types.base(ty)),
            Ty::Int | Ty::Number | Ty::String | Ty::Bool | Ty::Data(..) | Ty::Enum(_)
        )
    }

    fn synced_can_hold(&mut self, ty: TypeId) -> bool {
        self.sendable_to_client(ty, &mut Vec::new())
            && self.needs_instance(ty, &mut Vec::new()).is_none()
    }
}

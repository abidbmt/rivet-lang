//! A game's lines, `text Say in English { ... }`, shown where a `Rich` is
//! wanted: in the language of the player who reads them.
//!
//! On a client a line is `line.text(language_here())`, the client's own
//! player's language. In a client remote's values on the server it is
//! `line.text(language_of(player))`, the language of the player it goes to.
//! Anywhere else on the server no one reads it yet, which the sides pass
//! says (`shown_lines`).

use super::*;

/// Whose language a line in a client remote's values is shown in.
#[derive(Clone, Copy)]
pub(super) enum Reader {
    /// The player the remote goes to, a value read twice without harm.
    Player(TExprId),
    /// `tell.all(line)`: every player, each in their own language.
    All,
    /// A player worked out by a call, which a line would run again.
    Unnamed,
    /// A language's lines, where a line is shown in that language: a case of
    /// the framework's `Language`.
    In(EnumId, u32),
}

impl Checker<'_> {
    /// The game's lines a value of `ty` is, if it is one of them.
    pub(super) fn lines_of(&self, ty: TypeId) -> Option<EnumId> {
        match *self.p.types.get(self.p.types.strip_optional(ty)) {
            Ty::OwnEnum(e, _) if self.p.texts.contains(&e) => Some(e),
            _ => None,
        }
    }

    /// A function of Anvil's framework file `anvil.text`.
    fn text_fn(&self, name: &str) -> Option<FnId> {
        self.p
            .fns
            .iter()
            .position(|f| {
                f.name == name
                    && self
                        .parts
                        .get(self.module_of(f.span))
                        .is_some_and(|p| p.module == "anvil.text")
            })
            .map(|f| f as FnId)
    }

    /// A call of the framework's `name` with `values`.
    fn text_call(&mut self, name: &str, values: Vec<TExprId>, span: Span) -> Option<TExprId> {
        let f = self.text_fn(name)?;
        let func = &self.p.fns[f as usize];
        let params = func
            .params
            .iter()
            .map(|&l| self.p.locals[l as usize].ty)
            .collect();
        let ret = func.ret;
        let fty = self.p.types.add(Ty::Fn(params, ret));
        let fe = self.p.add(TExprKind::Fn(f), fty, span);
        if name == "language_here" {
            self.shown_lines.insert(fe);
        }
        Some(self.p.add(TExprKind::Call(fe, values), ret, span))
    }

    /// A line where a `Rich` is wanted, shown in its reader's language; `None`
    /// when `v` is not a line.
    pub(super) fn shown_line(&mut self, v: TExprId) -> Option<TExprId> {
        let ty = self.p.expr(v).ty;
        let e = self.lines_of(ty)?;
        if ty != self.p.types.strip_optional(ty) {
            return None;
        }
        let span = self.p.expr(v).span;
        let show = self.p.enums[e as usize]
            .methods
            .iter()
            .find(|(n, _)| n == crate::text::SHOW)
            .map(|(_, f)| *f)?;
        let language = match self.line_reader {
            None => self.text_call("language_here", Vec::new(), span)?,
            Some(Reader::In(language, case)) => {
                let ty = self.p.types.add(Ty::OwnEnum(language, Vec::new()));
                self.p
                    .add(TExprKind::NewCase(language, case, Vec::new()), ty, span)
            }
            Some(Reader::Player(p)) => {
                let p = self.copied(p);
                self.text_call("language_of", vec![p], span)?
            }
            Some(Reader::All) => {
                let name = self.p.enums[e as usize].name.clone();
                self.diags.push(
                    Diagnostic::new(
                        span,
                        format!("a line is shown in its reader's language, and `.all` sends every player the same `{name}` text"),
                    )
                    .help("send it to each player: `for player in Players.GetPlayers() { tell(player, line) }`"),
                );
                return Some(self.err_expr(span));
            }
            Some(Reader::Unnamed) => {
                self.diags.push(
                    Diagnostic::new(
                        span,
                        "a line is shown in its reader's language: name the player it goes to with a `let` first",
                    )
                    .help("`let player = ...`, then `tell(player, line)`"),
                );
                return Some(self.err_expr(span));
            }
        };
        Some(self.op_call(show, vec![v, language], span))
    }

    /// The reader of a language's lines: that case of `Language`.
    pub(super) fn language_case(&self, name: &str) -> Option<Reader> {
        let e = self.p.enums.iter().position(|e| e.name == "Language")?;
        let case = self.p.enums[e].cases.iter().position(|c| c.name == name)?;
        Some(Reader::In(e as EnumId, case as u32))
    }

    /// Whose language a client remote's lines are shown in: the player it
    /// goes to, when reading them again changes nothing.
    pub(super) fn reader(&self, player: TExprId) -> Reader {
        if self.plain_read(player) {
            Reader::Player(player)
        } else {
            Reader::Unnamed
        }
    }

    /// A local or a field of one, which reads the same twice.
    fn plain_read(&self, e: TExprId) -> bool {
        match &self.p.expr(e).kind {
            TExprKind::Local(_) => true,
            TExprKind::Field(inner, _) => self.plain_read(*inner),
            _ => false,
        }
    }

    /// A second node for a plain read, so each place has its own.
    fn copied(&mut self, e: TExprId) -> TExprId {
        let x = self.p.expr(e).clone();
        let kind = match x.kind {
            TExprKind::Field(inner, name) => TExprKind::Field(self.copied(inner), name),
            k => k,
        };
        self.p.add(kind, x.ty, x.span)
    }
}

//! What to say to a slip a beginner makes: each was made by somebody writing
//! Rivet for the first time, and the message they got then didn't lead them
//! to the line it should be. The rules are the checker's; these are the words.

use super::*;

/// A word that runs the block after it, and how it is written.
const BLOCK_WORDS: &[(&str, &str)] = &[
    ("after", "after(3) { ... }"),
    ("every", "every(3) { ... }"),
    ("spawn", "spawn { ... }"),
    ("defer", "defer { ... }"),
    ("client", "client { ... }"),
    ("test", "test(\"what it checks\") { ... }"),
    ("bench", "bench(\"what it times\") { ... }"),
    ("story", "story(\"what it shows\") { ... }"),
];

/// `TextLabel` as a name: `text_label`.
pub(super) fn snake(class: &str) -> String {
    let mut out = String::new();
    for c in class.chars() {
        if c.is_uppercase() && !out.is_empty() {
            out.push('_');
        }
        out.extend(c.to_lowercase());
    }
    out
}

/// What is told of a word whose block is given as a value.
pub(crate) const BLOCK_AFTER: &str = "runs the block written after it";

/// What a `.Connect(...)` is told: `editor::analysis` knows it.
pub(crate) const HEARD: &str = "an event is heard with `on` in Rivet";

/// What `for (i, item) in items` is told, which `editor::analysis` knows too.
pub(crate) const PLACES: &str =
    "a list gives its items alone in Rivet, and each with its place through `enumerate`";

impl Checker<'_> {
    /// `after(3, go)`: the word is Rivet's, and a block follows it.
    pub(super) fn block_word(&self, name: &str, span: Span) -> Option<Diagnostic> {
        let (_, form) = BLOCK_WORDS.iter().find(|(w, _)| *w == name)?;
        let d = Diagnostic::new(span, format!("`{name}` runs the block written after it"));
        Some(self.block_after(d.help(format!("`{form}`")), name, span))
    }

    /// `task.spawn { ... }` and `task.delay(3) { ... }`, which are Rivet's
    /// `spawn` and `after`.
    pub(super) fn task_block(&self, callee: ExprId, block: &tree::Block) -> Option<Diagnostic> {
        let c = self.tree.expr(callee);
        let (f, args) = match &c.kind {
            ExprKind::Call(f, args) => (*f, args.as_slice()),
            _ => (callee, &[][..]),
        };
        let ExprKind::Field(of, name) = &self.tree.expr(f).kind else {
            return None;
        };
        if !matches!(&self.tree.expr(*of).kind, ExprKind::Name(n) if n == "task") {
            return None;
        }
        let was = format!("task.{}", name.text);
        let (now, sure) = match name.text.as_str() {
            "spawn" | "defer" => ("spawn".to_string(), args.is_empty()),
            "delay" => match args {
                [seconds] => (format!("after({})", self.text_of(seconds.value)), true),
                _ => ("after(3)".to_string(), false),
            },
            _ => return None,
        };
        let d = Diagnostic::new(
            c.span,
            format!("`{was}` with a block is `{now} {{ ... }}` in Rivet"),
        );
        // From the callee to the block, so `()` before it goes too.
        let whole = Span {
            start: c.span.start,
            end: block.span.start,
        };
        Some(if sure {
            d.old_form(Fix::Replace {
                title: format!("Write `{now}`"),
                span: whole,
                text: format!("{now} "),
            })
        } else {
            d.help(format!("`{now} {{ ... }}`"))
        })
    }

    /// An Instance whose event `name` is, to write in an example: the name it
    /// could have, and its class.
    fn hearing(name: &str) -> Option<(String, String)> {
        let api = api();
        let has = |class: &str| {
            let c = api.class(class)?;
            matches!(api.member(c, name), Some((_, Member::Event(_)))).then_some(())
        };
        for (class, called) in [
            ("Part", "part"),
            ("TextButton", "button"),
            ("TextBox", "box"),
            ("ClickDetector", "detector"),
            ("ProximityPrompt", "prompt"),
            ("Humanoid", "humanoid"),
            ("Sound", "sound"),
        ] {
            if has(class).is_some() {
                return Some((called.to_string(), class.to_string()));
            }
        }
        let class = api
            .classes
            .iter()
            .filter(|c| c.creatable)
            .map(|c| c.name.as_str())
            .filter(|c| has(c).is_some())
            .min()?;
        Some((class.to_lowercase(), class.to_string()))
    }

    /// `on Activated { ... }`: an event's name with no Instance before it.
    pub(super) fn bare_event(&self, signal: ExprId) -> Option<Diagnostic> {
        let e = self.tree.expr(signal);
        let ExprKind::Name(name) = &e.kind else {
            return None;
        };
        if self.lookup(name).is_some() {
            return None;
        }
        let (called, class) = Self::hearing(name)?;
        Some(
            Diagnostic::new(
                e.span,
                format!("`on` says whose event it hears: `on {called}.{name}`"),
            )
            .help(format!(
                "give it a name, `let {called} = {class}(...)`, and on a line after that one `on {called}.{name} {{ ... }}`"
            )),
        )
    }

    /// `TextButton(Activated: || buy())` and `button.Activated = buy`: an
    /// event given a value. `on_what` is the Instance, when it has a name.
    pub(super) fn event_as_property(
        &self,
        class: usize,
        name: &tree::Name,
        value: Option<ExprId>,
        on_what: Option<String>,
    ) -> Diagnostic {
        let api = api();
        if !matches!(api.member(class, &name.text), Some((_, Member::Event(_)))) {
            return Diagnostic::new(name.span, format!("`{}` is not a property", name.text));
        }
        // What the function given does, as the block it will be.
        let lines = value
            .and_then(|v| match &self.tree.expr(v).kind {
                ExprKind::Closure {
                    params,
                    body: tree::ClosureBody::Expr(e),
                    ..
                } if params.is_empty() => Some(self.text_of(*e)),
                _ => None,
            })
            .filter(|t| t.len() <= 48 && !t.contains('\n'))
            .unwrap_or("...".to_string());
        let d = Diagnostic::new(
            name.span,
            format!("`{}` is an event, not a property: `on` hears it", name.text),
        );
        d.help(match on_what {
            Some(what) => format!("`on {what}.{} {{ {lines} }}`", name.text),
            None => {
                let class = &api.classes[class].name;
                let called = match class.as_str() {
                    "TextButton" | "ImageButton" => "button".to_string(),
                    c => c.to_lowercase(),
                };
                format!(
                    "give it a name, `let {called} = {class}(...)`, and on a line after that one `on {called}.{} {{ {lines} }}`",
                    name.text
                )
            }
        })
    }

    /// `part.Touched.Connect(f)` and `tween.Completed.Wait()`.
    pub(super) fn event_method(&self, event: ExprId, name: &tree::Name) -> Option<Diagnostic> {
        let text = self.text_of(event);
        let text = if text.len() <= 48 {
            text
        } else {
            "part.Touched".into()
        };
        match name.text.as_str() {
            "Connect" | "connect" | "Once" | "once" | "ConnectParallel" => {
                let d = Diagnostic::new(name.span, HEARD);
                Some(self.heard_by_on(event, name, &text, d))
            }
            "Wait" | "wait" => Some(self.waits_for(name.span, &text)),
            "Fire" | "fire" => {
                let d = Diagnostic::new(
                    name.span,
                    format!("only Roblox fires `{text}`, so it has no `{}`", name.text),
                )
                .coded("event");
                Some(match self.does_in_test(&name.text) {
                    Some(help) => d.help(help),
                    None => d.help("call the function its `on` calls; an event of the game's own is a `fn hit(damage: int) -> event`"),
                })
            }
            _ => None,
        }
    }

    /// `part.Touched.Connect(|hit| { ... })` as `on part.Touched |hit| { ... }`.
    fn heard_by_on(
        &self,
        event: ExprId,
        name: &tree::Name,
        text: &str,
        d: Diagnostic,
    ) -> Diagnostic {
        let either =
            format!("`on {text} {{ ... }}`, or `on {text} |value| {{ ... }}` with what it gives");
        let call = self.tree.exprs.iter().enumerate().find_map(|(i, e)| {
            let ExprKind::Call(f, args) = &e.kind else {
                return None;
            };
            let of =
                matches!(&self.tree.expr(*f).kind, ExprKind::Field(_, n) if n.span == name.span);
            of.then_some((i as ExprId, args))
        });
        let Some((call, args)) = call else {
            return d.help(either);
        };
        let [handler] = args.as_slice() else {
            return d.help(either);
        };
        let given = self.tree.expr(handler.value);
        let whole = self.tree.expr(call).span;
        let from = Span {
            end: whole.start,
            ..whole
        };
        let alone = name.text != "Once"
            && self
                .tree
                .stmts
                .iter()
                .any(|s| matches!(s.kind, StmtKind::Expr(e) if e == call));
        let (head, edits) = match &given.kind {
            ExprKind::Closure { body, .. } => {
                let shown = self.text_of(handler.value);
                let bars = shown.split('|').nth(1).unwrap_or("").to_string();
                let bars = if bars.is_empty() {
                    String::new()
                } else {
                    format!(" |{bars}|")
                };
                let body = match body {
                    tree::ClosureBody::Block(b) => b.span,
                    tree::ClosureBody::Expr(_) => {
                        return d.help(format!("`on {text}{bars} {{ ... }}`"));
                    }
                };
                let gap = Span {
                    start: self.tree.expr(event).span.end,
                    end: body.start,
                };
                let last = Span {
                    start: body.end,
                    end: whole.end,
                };
                let head = format!("`on {text}{bars} {{ ... }}`");
                (
                    head,
                    vec![
                        (from, "on ".into()),
                        (gap, format!("{bars} ")),
                        (last, String::new()),
                    ],
                )
            }
            // `part.Touched.Connect(on_touched)`, a function of the game.
            ExprKind::Name(f) => {
                let takes = match self.lookup(f) {
                    Some(Binding::Fn(id)) => self.p.fns[id as usize]
                        .params
                        .iter()
                        .map(|&l| self.p.locals[l as usize].name.clone())
                        .collect::<Vec<_>>()
                        .join(", "),
                    _ => "value".to_string(),
                };
                let bars = if takes.is_empty() {
                    String::new()
                } else {
                    format!(" |{takes}|")
                };
                let end = Span {
                    start: self.tree.expr(event).span.end,
                    end: whole.end,
                };
                let head = format!("{bars} {{ {f}({takes}) }}");
                (
                    format!("`on {text}{head}`"),
                    vec![(from, "on ".into()), (end, head)],
                )
            }
            _ => return d.help(either),
        };
        let d = d.help(head);
        if alone {
            d.old_form(Fix::Several {
                title: format!("Write `on {text}`"),
                edits,
            })
        } else {
            d
        }
    }

    /// `await tween.Completed`: nothing waits for an event of Roblox's.
    pub(super) fn waits_for(&self, span: Span, event: &str) -> Diagnostic {
        Diagnostic::new(
            span,
            "a Roblox event is heard with `on` in Rivet, not waited for",
        )
        .help(format!(
            "put the lines that come after it in `on {event} {{ ... }}`; where it takes a known time, `await task.wait(seconds)`"
        ))
    }

    /// `ready and unit.task?.watch ?? false`: `??` takes all before it, whose
    /// last value alone may be nil, so it is told to have brackets. Gives
    /// that value's type without its nil. `before` is how many errors and
    /// expressions there were before `from` was checked.
    pub(super) fn nil_at_the_end(
        &mut self,
        from: ExprId,
        b: ExprId,
        before: (usize, usize),
        span: Span,
    ) -> Option<TypeId> {
        let loose = |e: ExprId| self.tree.unbracketed.contains(&e);
        let mut last = from;
        while loose(last) {
            last = match self.tree.expr(last).kind {
                ExprKind::Binary(op, _, right) if op != tree::BinOp::Coalesce => right,
                ExprKind::Prefix(PrefixOp::Not | PrefixOp::Neg, x) => x,
                _ => return None,
            };
        }
        if last == from {
            return None;
        }
        let at = self.tree.expr(last).span;
        let ty = self.p.exprs[before.1..]
            .iter()
            .find(|x| x.span == at && self.p.types.is_optional(x.ty))?
            .ty;
        // What was said of its nil, or of the operator that met it.
        let mut n = 0;
        self.diags.retain(|d| {
            n += 1;
            n <= before.0 || !(d.span.start <= at.start && at.end <= d.span.end)
        });
        let wrapped = |e: ExprId| {
            let two = matches!(
                self.tree.expr(e).kind,
                ExprKind::Binary(..) | ExprKind::Is(..) | ExprKind::IsCase(..)
            );
            let text = self.text_of(e);
            if two { format!("({text})") } else { text }
        };
        let new = format!("({} ?? {})", wrapped(last), wrapped(b));
        let text = self.text_of(from);
        let whole = text
            .strip_suffix(&wrapped(last))
            .map(|first| format!("{first}{new}"))
            .filter(|line| line.len() <= 100 && !line.contains('\n'));
        let d = Diagnostic::new(
            span,
            format!("`??` takes all that stands before it, so write its brackets: `{new}`"),
        );
        let d = match whole {
            Some(line) => d.help(format!("`{line}`")),
            None => d,
        };
        self.diags.push(d.old_form(Fix::Replace {
            title: format!("Write `{new}`"),
            span: Span {
                start: at.start,
                end: span.end,
            },
            text: new,
        }));
        Some(self.p.types.strip_optional(ty))
    }

    /// `xs[0]` and `xs[-1]`, which always stop: a list's places start at 1,
    /// as Luau's do. Whether it was told.
    pub(super) fn before_first(
        &mut self,
        list: ExprId,
        place: ExprId,
        whole: Span,
        sets: bool,
    ) -> bool {
        let written = self.text_of(place).parse::<i64>().ok();
        let Some(n) = written.filter(|&n| n < 1) else {
            return false;
        };
        let at = self.tree.expr(place).span;
        // `xs[0] ?? 0` asks for one that may be missing, as `first()` gives.
        let asked = self.tree.exprs.iter().any(|e| {
            matches!(e.kind, ExprKind::Binary(tree::BinOp::Coalesce, a, _) if self.tree.expr(a).span == whole)
        });
        let list = self.text_of(list);
        let named = list.len() <= 40 && !list.contains('\n');
        let list = if named { list } else { "list".into() };
        let (now, help) = match n {
            0 if asked => {
                let now = format!("{list}.first()");
                let help = format!("`{now}` is the first, or nil when there is none");
                (now, help)
            }
            0 if sets => (format!("{list}[1]"), format!("`{list}[1]` is the first")),
            0 => (
                format!("{list}[1]"),
                format!("`{list}[1]` is the first, and `{list}.first()` is nil when there is none"),
            ),
            -1 if sets => {
                let now = format!("{list}[{list}.len()]");
                let help = format!("`{now}` is the last");
                (now, help)
            }
            -1 => {
                let now = format!("{list}.last()");
                let help = format!("`{now}` is the last, or nil when there is none");
                (now, help)
            }
            _ => {
                let now = format!("{list}[{list}.len() - {}]", -(n + 1));
                let help = format!("`{now}` counts from the end");
                (now, help)
            }
        };
        let mut d = Diagnostic::new(
            at,
            format!("a list's places start at 1, so there is no `[{n}]`"),
        )
        .help(help);
        if named {
            d = d.fix(Fix::Replace {
                title: format!("Write `{now}`"),
                span: whole,
                text: now,
            });
        }
        self.diags.push(d);
        true
    }

    /// `body.Humanoid ?? return`, `x!` and `x?.y` where `x` is never nil:
    /// `op` goes, and what is left is `text`, in place of `span`.
    pub(super) fn never_nil(
        &mut self,
        op: &str,
        x: TExprId,
        from: ExprId,
        span: Span,
        text: String,
    ) {
        let at = self.p.expr(x).span;
        let ty = self.p.expr(x).ty;
        let what = self.name_of(ty);
        let tested = match self.p.expr(x).kind {
            TExprKind::Local(l) => self.is_sure(l),
            _ => false,
        };
        let why = if tested {
            format!("`{}` isn't: it was tested before this", self.text_of(from))
        } else {
            format!("this {what} never is")
        };
        let d = Diagnostic::new(
            at,
            format!("`{op}` is for a value that may be nil, and {why}"),
        );
        // A place in a list stops past the end, which the `??` was to catch.
        // One without a `!` does what the `!` was written for.
        if op != "!"
            && let ExprKind::Index(list, items) = &self.tree.expr(from).kind
            && let [i] = items.as_slice()
        {
            let plain = matches!(
                self.tree.expr(*i).kind,
                ExprKind::Name(_) | ExprKind::Field(..) | ExprKind::Number(..)
            );
            let (list, i) = (self.text_of(*list), self.text_of(*i));
            self.diags.push(d.help(if plain && list.len() <= 40 {
                format!(
                    "a list's `[ ]` counts from 1 and stops past the end: ask first, `if {i} <= {list}.len() {{ ... }}`"
                )
            } else {
                "a list's `[ ]` counts from 1 and stops past the end: ask first how many it holds, with `list.len()`".into()
            }));
            return;
        }
        let d = if op == "?." {
            d.help("write a plain `.` here, with no `?`")
        } else if text.len() <= 60 && !text.contains('\n') {
            d.help(match op {
                "??" => format!("write `{text}`, with nothing after it"),
                _ => format!("write `{text}`, with no `{op}`"),
            })
        } else {
            d.help(format!("take the `{op}` away"))
        };
        // After a name, only what follows it goes.
        let name = self.tree.expr(from).span;
        let alone = matches!(self.tree.expr(from).kind, ExprKind::Name(_));
        let (span, text) = if op != "?." && alone && name.start == span.start {
            let after = Span {
                start: name.end,
                end: span.end,
            };
            (after, String::new())
        } else {
            (span, text)
        };
        self.diags.push(d.old_form(Fix::Replace {
            title: format!("Take the `{op}` away"),
            span,
            text,
        }));
    }

    /// `until stay.ended`: the thing itself is what ends the lines.
    pub(super) fn until_event(&self, d: Diagnostic, owner: ExprId, ty: TypeId) -> Diagnostic {
        if let Ty::Signal(..) = self.p.types.get(ty)
            && let ExprKind::Field(of, _) = &self.tree.expr(owner).kind
        {
            return d.help(format!("write `until {}`", self.text_of(*of)));
        }
        d
    }

    /// `match bed.seed`, which may be nil: with a name that is sure.
    pub(super) fn match_maybe(&self, value: ExprId) -> String {
        let text = self.text_of(value);
        let name = self.name_for(value);
        if text.len() <= 40 && !text.contains('\n') {
            format!(
                "it may be nil: `if let {name} = {text} {{ match {name} {{ ... }} }} else {{ ... }}`"
            )
        } else {
            "it may be nil: handle that with `??` or `if let` first".into()
        }
    }

    /// `a.time < b.time` where either may be nil.
    pub(super) fn compared_maybe(
        &self,
        d: Diagnostic,
        op: &str,
        a: (ExprId, TypeId),
        b: (ExprId, TypeId),
    ) -> Diagnostic {
        let of = |(_, t): (ExprId, TypeId)| self.p.types.strip_optional(t);
        let maybe = |(_, t): (ExprId, TypeId)| self.p.types.is_optional(t);
        let number = |t: TypeId| matches!(self.p.types.get(t), Ty::Int | Ty::Number);
        if !(maybe(a) || maybe(b)) || !number(of(a)) || !number(of(b)) {
            return d;
        }
        let side = |x: (ExprId, TypeId)| {
            let text = self.text_of(x.0);
            let bracketed = matches!(self.tree.expr(x.0).kind, ExprKind::Binary(..))
                && !self.tree.unbracketed.contains(&x.0);
            if maybe(x) {
                format!("({text} ?? 0)")
            } else if bracketed {
                format!("({text})")
            } else {
                text
            }
        };
        let line = format!("{} {op} {}", side(a), side(b));
        if line.len() > 90 || line.contains('\n') {
            return d.help("one that may be nil needs a number in its place first: `(best ?? 0)`");
        }
        d.help(format!(
            "one that may be nil needs a number in its place first: `{line}`"
        ))
    }

    /// `thing as BasePart`: an Instance is asked whether it is one.
    pub(super) fn as_class(&self, value: ExprId, target: TypeId, span: Span) -> Diagnostic {
        let kind = self.name_of(target);
        Diagnostic::new(
            span,
            format!("whether an Instance is a `{kind}` is asked with `as?`, not `as`"),
        )
        .help(format!("`{}`", self.asked_as(Some(value), &kind)))
    }

    /// `.Built` on a line of its own goes on with the line above it, so it
    /// is no case.
    pub(super) fn went_on(&mut self, obj: ExprId, field: &tree::Name) -> Option<Diagnostic> {
        // `Tool.Built` has only the `.` between.
        if field.span.start <= self.tree.expr(obj).span.end + 1 {
            return None;
        }
        let enums = self.case_enums(&field.text, false);
        let whole = match enums.as_slice() {
            [] => return None,
            [one] => format!("`{one}.{}`", field.text),
            [first, ..] => format!(
                "the enum's name before it, such as `{first}.{}`",
                field.text
            ),
        };
        // An `if` above it seemed to give a value because of the `.`.
        let above = self.tree.expr(obj).span;
        self.diags.retain(|d| {
            !(above.start <= d.span.start
                && d.span.end <= above.end
                && d.message == "an `if` that gives a value needs an `else`")
        });
        Some(
            Diagnostic::new(
                field.span,
                "a line that begins with `.` goes on with the line above it",
            )
            .help(format!("write {whole}")),
        )
    }

    /// An Instance of a class with no `name`, where classes under it have
    /// one: `humanoid.Health` of what `FindFirstChildOfClass` gave.
    /// `value` is the Instance's own code.
    pub(super) fn narrower(
        &self,
        class: usize,
        name: &str,
        value: Option<ExprId>,
    ) -> Option<String> {
        let api = api();
        let mut owners: Vec<usize> = (0..api.classes.len())
            .filter(|&c| {
                c != class && api.is_a(c, class) && api.classes[c].members.contains_key(name)
            })
            .collect();
        // `x.FindFirstChildWhichIsA("TextLabel")` says which it wants.
        let named = value.and_then(|v| self.named_in(v));
        let rank = |c: usize| {
            let class = &api.classes[c].name;
            if named.as_deref() == Some(class.as_str()) {
                return 0;
            }
            1 + [
                "BasePart",
                "Humanoid",
                "GuiObject",
                "Model",
                "TextLabel",
                "ImageLabel",
                "Sound",
                "Light",
            ]
            .iter()
            .position(|n| n == class)
            .unwrap_or(9)
        };
        owners.sort_by_key(|&c| (rank(c), api.classes[c].name.clone()));
        let of = &api.classes[*owners.first()?].name;
        let asks = self.asked_as(value, of);
        Some(if named.as_ref() == Some(of) {
            format!("the call gives a plain Instance: say which kind it is, `{asks}`")
        } else if owners.len() > 1 {
            format!(
                "a `{of}` has it, and not every Instance does: ask for the kind it is, `{asks}`"
            )
        } else {
            format!("only a `{of}` has it: ask for one, `{asks}`")
        })
    }

    /// The text written in the call that makes `value`, itself or where its
    /// `let` is: a class's name, or a child's.
    fn named_in(&self, value: ExprId) -> Option<String> {
        match &self.tree.expr(value).kind {
            ExprKind::Unwrap(e) => self.named_in(*e),
            ExprKind::Binary(tree::BinOp::Coalesce, a, _) => self.named_in(*a),
            ExprKind::Call(_, args) => match &self.tree.expr(args.first()?.value).kind {
                ExprKind::String(s) => Some(s.clone()),
                _ => None,
            },
            _ => self.named_in(self.made_of(value)?),
        }
    }

    /// What the `let` of a name gives it.
    fn made_of(&self, value: ExprId) -> Option<ExprId> {
        let ExprKind::Name(n) = &self.tree.expr(value).kind else {
            return None;
        };
        match self.lookup(n) {
            Some(Binding::Local(l)) => self.made_by.get(&l).map(|&(made, _)| made),
            _ => None,
        }
    }

    /// The line that names `value`, which may be nil, with the way out of its
    /// nil: `!` in a test, which a nil must fail, and which a `return` would
    /// end with nothing checked.
    pub(super) fn sure_line(&self, name: &str, value: &str) -> String {
        Self::handled(name, value, !value.contains(' '), self.leave_here())
    }

    /// What to say of a value that may be nil where a plain one is wanted,
    /// when one of its kind stands for a nil: `false` for a bool, and `0` for
    /// what a function gives back. A Luau writer asks `if door` of anything.
    pub(super) fn for_a_nil(
        &mut self,
        e: TExprId,
        from: Option<ExprId>,
        want: TypeId,
    ) -> Option<String> {
        let ty = self.p.expr(e).ty;
        if !self.p.types.is_optional(ty) {
            return None;
        }
        let inner = self.p.types.strip_optional(ty);
        let tree = from.or_else(|| self.written_at(self.p.expr(e).span))?;
        let text = self.text_of(tree);
        if text.len() > 60 || text.contains('\n') {
            return None;
        }
        if want == BOOL && inner != BOOL {
            let denied = self
                .tree
                .exprs
                .iter()
                .any(|x| matches!(x.kind, ExprKind::Prefix(PrefixOp::Not, a) if a == tree));
            if denied {
                return Some(format!(
                    "ask whether there is none: `{text} == nil`, with no `not`"
                ));
            }
            return (!matches!(self.p.types.get(inner), Ty::Error)).then(|| {
                let name = self.name_for(tree);
                format!("ask whether it is there: `{text} != nil`, or `if let {name} = {text} {{ ... }}`")
            });
        }
        if !self.p.types.fits(inner, want) || self.was_asked(&text) {
            return None;
        }
        let other = match self.p.types.get(self.p.types.base(inner)) {
            Ty::Bool => "false",
            // A number that a call wants has no such answer.
            Ty::Int | Ty::Number if from.is_none() => "0",
            Ty::String if from.is_none() => "\"\"",
            _ if from.is_none() => "other",
            _ => return None,
        };
        let new = format!("{text} ?? {other}");
        let new = if self.beside_operator(tree) {
            format!("({new})")
        } else {
            new
        };
        Some(format!("say what it is for a nil: `{new}`"))
    }

    /// `label.Text` of an `Instance?`: the line that asks for one that has it.
    pub(super) fn asked_for(
        &self,
        o: TExprId,
        tree_o: Option<ExprId>,
        member: &str,
    ) -> Option<String> {
        let inner = self.p.types.strip_optional(self.p.expr(o).ty);
        let class = self.p.types.class_of(inner)? as usize;
        let member = member.trim_end_matches("(...)");
        if api().member_names(class).contains(&member) {
            return None;
        }
        self.narrower(class, member, tree_o)
    }

    /// Whether a test says `expect(name != nil)` between the `let` that gave
    /// the name `made` and `here`.
    pub(super) fn expected_there(&self, name: &str, made: ExprId, here: Span) -> bool {
        let made = self.tree.expr(made).span;
        let named = |e: ExprId| matches!(&self.tree.expr(e).kind, ExprKind::Name(n) if n == name);
        self.in_test
            && self.tree.exprs.iter().any(|x| {
                if x.span.start < made.end || here.start < x.span.end {
                    return false;
                }
                let ExprKind::Call(f, args) = &x.kind else {
                    return false;
                };
                let expect = matches!(&self.tree.expr(*f).kind, ExprKind::Name(n) if n == "expect");
                let [asked] = args.as_slice() else {
                    return false;
                };
                expect
                    && matches!(&self.tree.expr(asked.value).kind, ExprKind::Binary(tree::BinOp::Ne, a, b)
                        if named(*a) && matches!(self.tree.expr(*b).kind, ExprKind::Nil))
            })
    }

    /// The code whose text `span` is, when only its checked form is at hand.
    pub(super) fn written_at(&self, span: Span) -> Option<ExprId> {
        let found = self.tree.exprs.iter().rposition(|e| e.span == span)?;
        Some(found as ExprId)
    }

    /// Whether `e` is a side of an operator, where a `??` needs brackets.
    pub(super) fn beside_operator(&self, e: ExprId) -> bool {
        self.tree.exprs.iter().any(|x| match &x.kind {
            ExprKind::Binary(_, a, b) => *a == e || *b == e,
            ExprKind::Prefix(_, a) => *a == e,
            _ => false,
        })
    }

    /// The line that makes `value` a `kind`: where its `let` is, or itself.
    fn asked_as(&self, value: Option<ExprId>, kind: &str) -> String {
        let Some(value) = value else {
            return self.sure_line(&snake(kind), &format!("x as? {kind}"));
        };
        let short = |line: &String| line.len() <= 90 && !line.contains('\n');
        if let ExprKind::Name(n) = &self.tree.expr(value).kind {
            let again = format!("{n} as? {kind}");
            let Some(made) = self.made_of(value) else {
                // An item of a loop: the others are passed over, in a test too.
                let item = self.fns.last().is_some_and(|f| f.loops > 0);
                return if item {
                    format!("let {n} = {again} ?? continue")
                } else {
                    self.sure_line(n, &again)
                };
            };
            let line = match &self.tree.expr(made).kind {
                ExprKind::Binary(tree::BinOp::Coalesce, a, b) => {
                    let (a, b) = (self.text_of(*a), self.text_of(*b));
                    format!("let {n} = {a} as? {kind} ?? {b}")
                }
                ExprKind::Unwrap(e) => {
                    let value = format!("{} as? {kind}", self.text_of(*e));
                    self.sure_line(n, &value)
                }
                _ if self.postfix(made) => {
                    let value = format!("{} as? {kind}", self.text_of(made));
                    self.sure_line(n, &value)
                }
                _ => self.sure_line(n, &again),
            };
            return if short(&line) {
                line
            } else {
                self.sure_line(n, &again)
            };
        }
        let text = match &self.tree.expr(value).kind {
            ExprKind::Unwrap(e) => self.text_of(*e),
            _ => self.text_of(value),
        };
        let line = self.sure_line(&snake(kind), &format!("{text} as? {kind}"));
        if short(&line) {
            line
        } else {
            self.sure_line(&snake(kind), &format!("x as? {kind}"))
        }
    }

    /// `saved player struct`: a saved struct is each player's already.
    pub(super) fn saved_player(mods: &[tree::Name]) -> Option<Diagnostic> {
        let word = |w: &str| mods.iter().find(|m| m.text == w);
        let (saved, player) = (word("saved")?, word("player")?);
        // The word and the space after it.
        let mut gone = player.span;
        gone.end += 1;
        Some(
            Diagnostic::new(
                saved.span.to(player.span),
                "a `saved struct` is each player's own already, so it has no `player`",
            )
            .help("write `saved struct`")
            .old_form(Fix::Replace {
                title: "Write `saved struct`".to_string(),
                span: gone,
                text: String::new(),
            }),
        )
    }

    /// `entity struct Mote`, which is a plain struct in a list now.
    pub(super) fn old_entity(mods: &[tree::Name], decl: &DeclKind) -> Option<Diagnostic> {
        let word = mods.iter().find(|m| m.text == "entity")?;
        let DeclKind::Struct { name, .. } = decl else {
            return None;
        };
        let client = if mods.iter().any(|m| m.text == "client") {
            "client "
        } else {
            ""
        };
        let (n, one) = (&name.text, snake(&name.text));
        Some(
            Diagnostic::new(
                word.span,
                "`entity struct` is gone: what comes by the thousand is a plain struct in a list",
            )
            .help(format!(
                "write `struct {n}` and `{client}let {one}s: [{n}] = []`: `{one}s.push({n}(...))` adds one, and `{one}s.retain(|{one}| ...)` goes over them and keeps those it gives `true` for"
            )),
        )
    }

    /// The names of declarations with words that aren't built: a use of one
    /// says nothing more.
    pub(super) fn unbuilt(&mut self) {
        for &id in &self.tree.top {
            let StmtKind::Decl { decl, mods, .. } = &self.tree.stmt(id).kind else {
                continue;
            };
            if mods_built(split_pub(mods).0, decl) {
                continue;
            }
            let name = match decl {
                DeclKind::Struct { name, .. } | DeclKind::Enum { name, .. } => name.text.clone(),
                _ => continue,
            };
            for m in 0..self.parts.len() {
                self.use_near.insert((m, name.clone()));
            }
        }
    }

    /// Whether an `await` for nothing may come only from a mistake in the
    /// function it calls: `await move_to(3)`, whose wait is the broken line.
    pub(super) fn wait_unsure(&self, d: &Diagnostic) -> bool {
        let Some(name) = self.tree.exprs.iter().find_map(|e| match &e.kind {
            ExprKind::Prefix(PrefixOp::Await, inner) if e.span == d.span => {
                match &self.tree.expr(*inner).kind {
                    ExprKind::Call(f, _) => match &self.tree.expr(*f).kind {
                        ExprKind::Name(n) => Some(n),
                        ExprKind::Field(_, n) => Some(&n.text),
                        _ => None,
                    },
                    _ => None,
                }
            }
            _ => None,
        }) else {
            return false;
        };
        self.tree.stmts.iter().any(|s| {
            matches!(&s.kind, StmtKind::Decl { decl: DeclKind::Fn(f), .. } if f.name.text == *name)
                && self
                    .diags
                    .iter()
                    .any(|e| s.span.start <= e.span.start && e.span.end <= s.span.end)
        })
    }
}

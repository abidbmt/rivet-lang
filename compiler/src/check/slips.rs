//! What to say to a slip a beginner makes: each was made by somebody writing
//! Rivet for the first time, and the message they got then didn't lead them
//! to the line it should be. The rules are the checker's; these are the words.

use super::*;

/// A word that runs the block after it, and how it is written.
const BLOCK_WORDS: &[(&str, &str)] = &[
    ("after", "after(3) { ... }"),
    ("spawn", "spawn { ... }"),
    ("defer", "defer { ... }"),
    ("client", "client { ... }"),
    ("test", "test(\"what it checks\") { ... }"),
    ("bench", "bench(\"what it times\") { ... }"),
    ("story", "story(\"what it shows\") { ... }"),
];

/// What a list is asked for in other languages, and Rivet's form for it.
const LIST_HABITS: &[(&[&str], &str)] = &[
    (
        &["clone", "duplicate", "to_vec"],
        "`list.copy()` makes a new list of the same items",
    ),
    (
        &["get", "at", "nth"],
        "`list[i]` gives the item at `i`, from 1, and stops past the end",
    ),
    (&["head"], "`list.first()` gives the first item, or nil"),
    (&["tail"], "`list.last()` gives the last item, or nil"),
    (&["length", "size"], "`list.len()` is how many it holds"),
    (
        &["is_empty", "isEmpty", "empty"],
        "`list.len() == 0` asks whether it is empty",
    ),
    (
        &["add", "append", "insert", "push_back", "push_front"],
        "`list.push(item)` puts an item at the end",
    ),
    (
        &["has", "includes", "include", "some", "exists"],
        "`list.contains(item)` asks for one item, and `list.any(|item| ...)` for one that fits",
    ),
    (&["every"], "`list.all(|item| ...)` asks whether each fits"),
    (
        &[
            "min", "min_by", "minBy", "smallest", "lowest", "nearest", "closest",
        ],
        "`list.least(|item| number)` gives the item with the least number",
    ),
    (
        &[
            "max", "max_by", "maxBy", "most", "largest", "biggest", "highest", "greatest",
            "furthest",
        ],
        "`list.least(|item| -number)` gives the item with the greatest number: the least, with the number turned round",
    ),
    (
        &["find_index", "findIndex", "index_of", "indexOf", "position"],
        "`list.find(|item| ...)` gives the item; for its place, walk them with `for (i, item) in list.enumerate()`",
    ),
    (
        &["take", "slice", "sub", "first_n", "truncate"],
        "`list[1..math.min(5, list.len())]` is a new list of at most the first 5",
    ),
    (
        &["skip", "drop"],
        "`list[3..list.len()]` is a new list from the third on",
    ),
    (
        &["for_each", "forEach", "each"],
        "`for item in list { ... }` runs lines on each",
    ),
    (
        &["reduce", "fold", "sum"],
        "add them up in a `var`: `for item in list { total += item }`",
    ),
    (
        &["sort_by", "sortBy", "sorted", "sort_by_key"],
        "`list.sort(|a, b| a.score > b.score)` sorts the list itself",
    ),
    (
        &["shift", "remove_at", "pop_front", "dequeue"],
        "`list.remove(1)` takes the first item out and gives it",
    ),
    (
        &["random", "choose", "sample", "pick"],
        "one at random is `list[math.random(1, list.len())]`",
    ),
    (
        &["concat", "extend", "push_all"],
        "`for item in more { list.push(item) }` puts another list's items at the end",
    ),
];

/// The same for a map.
const MAP_HABITS: &[(&[&str], &str)] = &[
    (
        &["has", "contains", "contains_key", "containsKey", "exists"],
        "`map[key] != nil` asks whether a key is there",
    ),
    (
        &["get", "get_or"],
        "`map[key] ?? other` gives its value, or `other` without one",
    ),
    (
        &["set", "insert", "add", "put"],
        "`map[key] = value` puts one in",
    ),
    (
        &["keys", "values", "entries", "items"],
        "`for (key, value) in map { ... }` goes over them",
    ),
    (
        &["delete", "erase", "pop"],
        "`map.remove(key)` takes one out",
    ),
    (
        &["size", "length", "count"],
        "`map.len()` is how many it holds",
    ),
    (
        &["clone"],
        "`map.copy()` makes a new map of the same entries",
    ),
];

/// The same for a string, whose methods are Luau's functions.
const STRING_HABITS: &[(&[&str], &str)] = &[
    (
        &["contains", "includes", "has"],
        "`string.find(text, \"word\") != nil` asks whether a word is in it",
    ),
    (
        &["starts_with", "startsWith"],
        "`string.sub(text, 1, 3) == \"abc\"` asks what it begins with",
    ),
    (
        &["length", "size", "count"],
        "`string.len(text)` is how long it is",
    ),
    (
        &["to_upper", "uppercase", "toUpperCase"],
        "`string.upper(text)`",
    ),
    (
        &["to_lower", "lowercase", "toLowerCase"],
        "`string.lower(text)`",
    ),
    (&["replace"], "`string.gsub(text, \"old\", \"new\")`"),
];

fn habit(all: &[(&[&str], &'static str)], name: &str) -> Option<&'static str> {
    all.iter()
        .find(|(names, _)| names.contains(&name))
        .map(|(_, help)| *help)
}

/// `TextLabel` as a name: `text_label`.
fn snake(class: &str) -> String {
    let mut out = String::new();
    for c in class.chars() {
        if c.is_uppercase() && !out.is_empty() {
            out.push('_');
        }
        out.extend(c.to_lowercase());
    }
    out
}

impl Checker<'_> {
    /// `after(3, go)`: the word is Rivet's, and a block follows it.
    pub(super) fn block_word(&self, name: &str, span: Span) -> Option<Diagnostic> {
        let (_, form) = BLOCK_WORDS.iter().find(|(w, _)| *w == name)?;
        Some(
            Diagnostic::new(span, format!("`{name}` runs the block written after it"))
                .help(format!("`{form}`")),
        )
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
            "Connect" | "connect" | "Once" | "once" | "ConnectParallel" => Some(
                Diagnostic::new(name.span, "an event is heard with `on` in Rivet").help(format!(
                    "`on {text} {{ ... }}`, or `on {text} |value| {{ ... }}` with what it gives"
                )),
            ),
            "Wait" | "wait" => Some(self.waits_for(name.span, &text)),
            _ => None,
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
            if maybe(x) {
                format!("({text} ?? 0)")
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

    /// What does the job of a method that a string or a function hasn't.
    pub(super) fn no_such_method(
        &self,
        d: Diagnostic,
        obj: ExprId,
        ty: TypeId,
        name: &tree::Name,
        args: &[Arg],
    ) -> Diagnostic {
        match self.p.types.get(ty) {
            Ty::String => match habit(STRING_HABITS, &name.text) {
                Some(help) => d.help(help),
                None => d,
            },
            // `buy.as(ana)` in a test, where the player goes in first.
            Ty::Fn(takes, _) if self.in_test && !takes.is_empty() && !args.is_empty() => {
                let given: Vec<String> = args.iter().map(|a| self.text_of(a.value)).collect();
                d.help(format!(
                    "a function is called by its name alone, the player who asks first: `{}({})`",
                    self.text_of(obj),
                    given.join(", ")
                ))
            }
            _ => d,
        }
    }

    /// A list has no method `name`: what does the job.
    pub(super) fn no_list_method(&mut self, name: &tree::Name, near: Option<String>) {
        let d = Diagnostic::new(name.span, format!("a list has no method `{}`", name.text));
        let d = match (habit(LIST_HABITS, &name.text), near) {
            (Some(help), _) => d.help(help),
            (None, Some(near)) => d.did_you_mean(near),
            (None, None) => d.help(
                "it has `len`, `push`, `pop`, `remove`, `clear`, `first`, `last`, `contains`, `find`, `any`, `all`, `count`, `least`, `filter`, `map`, `sort`, `retain`, `join` and `copy`",
            ),
        };
        self.diags.push(d);
    }

    /// The same for a map.
    pub(super) fn no_map_method(&mut self, name: &tree::Name) {
        let d = Diagnostic::new(name.span, format!("a map has no method `{}`", name.text));
        self.diags.push(d.help(
            habit(MAP_HABITS, &name.text).unwrap_or("it has `len`, `remove`, `clear` and `copy`"),
        ));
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

    /// `value`, which may be nil, with the way out of its nil: `!` in a
    /// test, which a nil must fail, and which a `return` would end with
    /// nothing checked.
    pub(super) fn sure_of(&self, value: &str) -> String {
        match self.leave_here() {
            Leave::Stop if value.contains(' ') => format!("({value})!"),
            Leave::Stop => format!("{value}!"),
            Leave::Or(how) => format!("{value} ?? {how}"),
            Leave::IfLet => format!("{value} ?? return"),
        }
    }

    /// The line that makes `value` a `kind`: where its `let` is, or itself.
    fn asked_as(&self, value: Option<ExprId>, kind: &str) -> String {
        let Some(value) = value else {
            return self.sure_of(&format!("x as? {kind}"));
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
                    format!("let {n} = {}", self.sure_of(&again))
                };
            };
            let line = match &self.tree.expr(made).kind {
                ExprKind::Binary(tree::BinOp::Coalesce, a, b) => {
                    let (a, b) = (self.text_of(*a), self.text_of(*b));
                    format!("let {n} = {a} as? {kind} ?? {b}")
                }
                ExprKind::Unwrap(e) => {
                    let value = format!("{} as? {kind}", self.text_of(*e));
                    format!("let {n} = {}", self.sure_of(&value))
                }
                _ if self.postfix(made) => {
                    let value = format!("{} as? {kind}", self.text_of(made));
                    format!("let {n} = {}", self.sure_of(&value))
                }
                _ => format!("let {n} = {}", self.sure_of(&again)),
            };
            return if short(&line) {
                line
            } else {
                format!("let {n} = {}", self.sure_of(&again))
            };
        }
        let text = match &self.tree.expr(value).kind {
            ExprKind::Unwrap(e) => self.text_of(*e),
            _ => self.text_of(value),
        };
        let line = self.sure_of(&format!("{text} as? {kind}"));
        if !short(&line) {
            self.sure_of(&format!("x as? {kind}"))
        } else if self.in_test {
            line
        } else {
            format!("let {} = {line}", snake(kind))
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

//! Names and types of other languages, where the game has none so called:
//! `null`, `len(xs)`, `console.log(x)`, `boolean`, `export`. Each says what
//! Rivet writes for it, in the code's own words, and `rivet fix` writes it
//! where nothing is left to choose. How a line is put together,
//! `ready ? 1 : 2`, is in `syntax/habits.rs`.

use super::*;
use crate::syntax::habits::as_type;
use crate::syntax::parser::place_last;
use crate::syntax::tree::{ClosureBody, PatId};

/// A name for a value every language has, and Rivet's.
const SAME: &[(&[&str], &str)] = &[
    (
        &["null", "undefined", "None", "NULL", "nullptr", "Nil", "NIL"],
        "nil",
    ),
    (&["True", "TRUE"], "true"),
    (&["False", "FALSE"], "false"),
    (&["this", "Me"], "self"),
    (&["Math"], "math"),
    (
        &["println", "printf", "echo", "puts", "log", "printn"],
        "print",
    ),
    (&["it"], "test"),
];

/// What a name is for in another language, and Rivet's form for the job.
const FOR: &[(&[&str], &str, &str)] = &[
    (
        &["random", "Rand", "rand"],
        "a number by chance is `math.random(1, 6)` in Rivet, from 1 to 6",
        "an item by chance is `items[math.random(1, items.len())]`",
    ),
    (
        &["time"],
        "`await task.wait(2)` waits, and `os.clock()` is the time in seconds",
        "`after(2) { ... }` runs a block 2 seconds later, and `every(2) { ... }` each 2 seconds",
    ),
    (
        &["JSON", "json"],
        "Roblox's `HttpService` reads and writes JSON",
        "`HttpService.JSONEncode(value)` gives the text, and `HttpService.JSONDecode(text)` the value",
    ),
    (
        &["Object"],
        "a map or a struct has its own methods in Rivet",
        "`prices.keys()`, `prices.values()` and `prices.len()`, and `for (name, price) in prices` walks it",
    ),
    (
        &["Array"],
        "a list is written `[1, 2]` in Rivet, and an empty one `[]`",
        "its type says what it holds: `let names: [string] = []`",
    ),
    (
        &["setTimeout", "delay"],
        "`after(seconds) { ... }` runs a block later in Rivet",
        "it counts seconds, not thousandths: `after(1.5) { ... }`",
    ),
    (
        &["setInterval"],
        "`every(seconds) { ... }` runs a block again and again in Rivet",
        "it counts seconds, not thousandths; `every(1) until round { ... }` ends with `round`",
    ),
    (
        &["map", "filter", "sorted", "reversed", "zip"],
        "a list's own methods do this in Rivet",
        "`list.map(|item| ...)`, `list.filter(|item| ...)` and `list.sort(|a, b| a < b)`",
    ),
    (
        &["end"],
        "a block ends with `}` in Rivet, not with `end`",
        "",
    ),
    (
        &["describe"],
        "a file's tests stand one under another in Rivet, with nothing round them",
        "`test(\"a coin is worth 5\") { expect(coin.worth == 5) }`",
    ),
    (
        &["assert_eq", "assertEqual", "assert_equal", "assertEquals"],
        "a test says what holds with `expect` in Rivet, and shows both sides when it doesn't",
        "`expect(coins == 5)`",
    ),
    (
        &["pass"],
        "a block may be empty in Rivet: `{ }`",
        "take the `pass` away",
    ),
    (
        &["finally", "catch", "except"],
        "`catch` goes before one call in Rivet, not before a block",
        "`match catch await store.GetAsync(key) { Ok(value) => ..., Err(error) => ... }`",
    ),
];

/// A word before a declaration in another language that Rivet does without.
const BEFORE: &[(&[&str], &str)] = &[
    (
        &["private", "protected", "internal", "local"],
        "a name is its own file's unless it says `pub`",
    ),
    (
        &["static"],
        "a function in a struct without a `self` is the struct's own: `Dog.stray()`",
    ),
    (
        &["async"],
        "a call that can wait has `await` before it, and the function says nothing",
    ),
    (
        &["const", "final", "readonly", "immutable"],
        "a `let` never changes",
    ),
    (
        &["inline", "override", "abstract", "virtual", "default"],
        "a declaration needs no such word",
    ),
];

impl<'a> Checker<'a> {
    /// What a call of `name` at `span` gives it.
    fn given_to(&self, span: Span) -> Option<(ExprId, &'a [Arg])> {
        let callee = self.written_at(span)?;
        self.tree
            .exprs
            .iter()
            .enumerate()
            .find_map(|(i, e)| match &e.kind {
                ExprKind::Call(f, args) if *f == callee => Some((i as ExprId, args.as_slice())),
                _ => None,
            })
    }

    fn is_in_rivet(&self, span: Span, was: &str, now: &str) -> Diagnostic {
        self.instead(
            Diagnostic::new(span, format!("`{was}` is `{now}` in Rivet")),
            span,
            now.to_string(),
        )
    }

    fn instead(&self, d: Diagnostic, span: Span, text: String) -> Diagnostic {
        // Not a `Replace`, which puts a name in place of a name alone.
        d.old_form(Fix::Several {
            title: if text.is_empty() {
                "Take it away".to_string()
            } else {
                format!("Write `{text}`")
            },
            edits: vec![(span, text)],
        })
    }

    /// A name nothing here has, which another language gives a meaning.
    pub(super) fn other_name(&self, name: &str, span: Span) -> Option<Diagnostic> {
        if let Some(help) = self.does_in_test(name) {
            return Some(Diagnostic::new(span, format!("no name `{name}` here")).help(help));
        }
        if name != "Instance" && LUAU_HABITS.iter().any(|(n, ..)| *n == name) {
            return None;
        }
        let call = self.given_to(span);
        let whole = call.map(|(id, _)| self.tree.expr(id).span);
        let args = call.map_or(&[][..], |(_, args)| args);
        let plain = args.iter().all(|a| a.name.is_none() && !a.spread);
        let codes: Vec<String> = args.iter().map(|a| self.text_of(a.value)).collect();
        let short = codes
            .iter()
            .all(|c| c.len() <= 48 && !c.contains(['\n', '"']));
        // `println!("hi")` and `vec![1, 2]`, read as a value that may be nil.
        let bang = self.tree.exprs.iter().find_map(|e| match e.kind {
            ExprKind::Unwrap(of) if self.tree.expr(of).span == span => Some(e.span),
            _ => None,
        });
        if let Some((_, now)) = SAME.iter().find(|(names, _)| names.contains(&name)) {
            let was = if bang.is_some() { "!" } else { "" };
            return Some(self.is_in_rivet(bang.unwrap_or(span), &format!("{name}{was}"), now));
        }
        if let Some(bang) = bang.filter(|_| name == "vec") {
            let d = Diagnostic::new(span, "a list is `[1, 2]` in Rivet, with nothing before it");
            return Some(self.instead(d, bang, String::new()));
        }
        if name == "console" {
            let field = self.tree.exprs.iter().find(
                |e| matches!(&e.kind, ExprKind::Field(of, _) if self.tree.expr(*of).span == span),
            );
            let warns = field.is_some_and(|f| {
                matches!(&f.kind, ExprKind::Field(_, n) if matches!(n.text.as_str(), "warn" | "error"))
            });
            let now = if warns { "warn" } else { "print" };
            let d = Diagnostic::new(span, format!("`console.log(x)` is `{now}(x)` in Rivet"));
            return Some(match field {
                Some(f) => self.instead(d, f.span, now.to_string()),
                None => d,
            });
        }
        if name == "Instance"
            && let Some(d) = self.instance_new(span)
        {
            return Some(d);
        }
        let first = codes.first().map_or("x", String::as_str);
        let sized = |text: String| (whole, text);
        // The whole call, as Rivet writes it: only when `plain` and `short`.
        let (says, help, now, sure) = match (name, args.len()) {
            ("len", 1) => (
                "how many a list, a map or a set holds is `x.len()` in Rivet",
                format!("`{first}.len()`, and a string's is `string.len({first})`"),
                sized(format!("{first}.len()")),
                false,
            ),
            ("str" | "String" | "repr", 1) => (
                "a string's `{ }` shows any value in Rivet",
                format!("`\"{{{first}}}\"`"),
                sized(format!("\"{{{first}}}\"")),
                true,
            ),
            ("int" | "parseInt" | "Int", 1 | 2) => (
                "`int.parse(text)` reads a whole number from a text in Rivet",
                "it gives `nil` when the text holds none; `math.floor(x)` makes a number whole"
                    .into(),
                sized(format!("int.parse({first})")),
                false,
            ),
            ("float" | "parseFloat" | "Number", 1) => (
                "`number.parse(text)` reads a number from a text in Rivet",
                "it gives `nil` when the text holds none".into(),
                sized(format!("number.parse({first})")),
                false,
            ),
            ("range", 1..=3) => {
                let whole_number = |s: &String| s.parse::<i64>().ok();
                let (from, to) = match codes.as_slice() {
                    [to] => ("0".to_string(), to),
                    [from, to, ..] => (from.clone(), to),
                    _ => return None,
                };
                let last = match whole_number(to) {
                    Some(n) => (n - 1).to_string(),
                    None => format!("{to} - 1"),
                };
                let new = format!("{from}..{last}");
                (
                    "a `for` counts over `1..10` in Rivet, its last number too",
                    if args.len() == 3 {
                        "for other steps, count with a `var` and a `while`".into()
                    } else {
                        format!("`for i in {new}`; a list's places are `1..list.len()`")
                    },
                    (whole.filter(|_| args.len() < 3), new),
                    false,
                )
            }
            ("enumerate", 1) => (
                "each item after its place is `list.enumerate()` in Rivet",
                format!("`for (i, item) in {first}.enumerate()`, and the first is at 1"),
                sized(format!("{first}.enumerate()")),
                false,
            ),
            ("isinstance", 2) => (
                "`isinstance(x, T)` is `x is T` in Rivet",
                String::new(),
                sized(format!("{first} is {}", codes[1])),
                true,
            ),
            ("Some", 1) => (
                "a value that may be nil is written as it is in Rivet, with no `Some`",
                format!("`{first}` fits an `int?` as an `int` does, and `nil` is none"),
                sized(first.to_string()),
                true,
            ),
            ("sleep" | "usleep", 1) => {
                let awaited = self.tree.exprs.iter().any(|e| {
                    matches!(e.kind, ExprKind::Prefix(PrefixOp::Await, of) if call.is_some_and(|c| c.0 == of))
                });
                let word = if awaited { "" } else { "await " };
                (
                    "`sleep(n)` is `await task.wait(n)` in Rivet",
                    "`after(n) { ... }` runs a block `n` seconds later, without waiting".into(),
                    sized(format!("{word}task.wait({first})")),
                    true,
                )
            }
            ("sum", 1) => (
                "a sum is counted up with a `for` in Rivet",
                format!("`var total = 0`, then `for item in {first} {{ total += item }}`"),
                (None, String::new()),
                false,
            ),
            _ => {
                if let Some((_, says, help)) = FOR.iter().find(|(names, ..)| names.contains(&name))
                {
                    let d = Diagnostic::new(span, *says);
                    return Some(if help.is_empty() { d } else { d.help(*help) });
                }
                return self.in_library(name, span, call.is_some());
            }
        };
        let mut d = Diagnostic::new(span, says);
        if !help.is_empty() {
            d = d.help(help);
        }
        Some(match now {
            (Some(whole), text) if plain && short && sure => self.instead(d, whole, text),
            (Some(whole), text) if plain && short => d.fix(Fix::Replace {
                title: format!("Write `{text}`"),
                span: whole,
                text,
            }),
            _ => d,
        })
    }

    /// `floor(x)`, which is a function of one of Luau's libraries.
    fn in_library(&self, name: &str, span: Span, called: bool) -> Option<Diagnostic> {
        let lib = ["math", "string", "table", "task", "os"]
            .into_iter()
            .find(|lib| {
                let l = api().library_index.get(*lib).map(|&l| &api().libraries[l]);
                l.is_some_and(|l| l.functions.iter().any(|(n, _)| n == name))
            })?;
        if !called {
            return None;
        }
        let now = format!("{lib}.{name}");
        Some(self.is_in_rivet(span, name, &now))
    }

    /// `Instance.new("Folder")`: the class's name, called.
    fn instance_new(&self, span: Span) -> Option<Diagnostic> {
        let new = self.tree.exprs.iter().find(|e| {
            matches!(&e.kind, ExprKind::Field(of, n)
                if n.text == "new" && self.tree.expr(*of).span == span)
        })?;
        let (id, args) = self.given_to(new.span)?;
        let (class, parent) = match args {
            [class] => (class, None),
            [class, parent] => (class, Some(parent)),
            _ => return None,
        };
        let ExprKind::String(class) = &self.tree.expr(class.value).kind else {
            return None;
        };
        let c = api().class(class)?;
        if !api().classes[c].creatable {
            return None;
        }
        let new = match parent {
            Some(p) => format!("{class}(Parent: {})", self.text_of(p.value)),
            None => format!("{class}()"),
        };
        let d = Diagnostic::new(
            span,
            format!("an Instance is made by its class's name in Rivet: `{class}(...)`, not `Instance.new(\"{class}\")`"),
        )
        .help(format!(
            "its properties go in the `( )`: `{class}(Name: \"First\", Parent: workspace)`"
        ));
        Some(self.instead(d, self.tree.expr(id).span, new))
    }

    /// A type the game doesn't have, which another language calls so, and the
    /// type it is.
    pub(super) fn other_type(&mut self, id: tree::TypeId) -> Option<TypeId> {
        let t = self.tree.ty(id);
        let TypeKind::Path(path, args) = &t.kind else {
            return None;
        };
        let [name] = path.as_slice() else {
            return None;
        };
        if self.named_type_exists(&name.text)
            || self.type_params.contains_key(&name.text)
            || self.elsewhere(&name.text).is_some()
        {
            return None;
        }
        let span = t.span;
        let was = crate::syntax::print::print_type(self.tree, id);
        if let Some(now) = as_type(&was)
            && now != was
        {
            let ty = match now.as_str() {
                "bool" => BOOL,
                "string" => STRING,
                "number" => NUMBER,
                "int" => INT,
                _ => ERROR,
            };
            let d = self.is_in_rivet(span, &was, &now).coded("no-name");
            self.diags.push(d);
            return Some(ty);
        }
        let (says, help, ty) = match name.text.as_str() {
            "list" | "List" | "Array" | "array" | "Vec" | "vector" | "tuple" if args.is_empty() => {
                (
                    "a list's type says what it holds in Rivet: `[int]`",
                    "`[string]` holds strings, and `[Player]` players",
                    ERROR,
                )
            }
            "dict" | "Dict" | "Map" | "map" | "Dictionary" | "HashMap" | "Record" | "table"
            | "object" | "Object"
                if args.is_empty() =>
            {
                (
                    "a map's type says what it holds in Rivet: `[string: int]`",
                    "names that are always the same are a struct's fields: `struct Item { name: string, price: int }`",
                    ERROR,
                )
            }
            "void" | "None" | "null" | "undefined" | "unit" | "Unit" | "Void" | "Nothing" => (
                "a function that gives nothing back says no type in Rivet",
                "take the `->` away with it: `fn open(door: Door) { ... }`",
                UNIT,
            ),
            "Function" | "Callable" | "func" | "function" => (
                "a function's type says what it takes and gives in Rivet: `fn(int) -> bool`",
                "`fn()` takes and gives nothing",
                ERROR,
            ),
            "Self" => (
                "a struct's own type is its name in Rivet, inside it too",
                "`struct Dog { fn pup(self) -> Dog { ... } }`",
                ERROR,
            ),
            _ => return None,
        };
        let d = Diagnostic::new(span, says).coded("no-name");
        self.diags.push(d.help(help));
        Some(ty)
    }

    /// Words before a declaration no game form has: `export`, `private`.
    pub(super) fn other_word(&self, mods: &[tree::Name]) -> Option<Diagnostic> {
        let word = mods.iter().find(|m| {
            let m = m.text.as_str();
            matches!(m, "export" | "public") || BEFORE.iter().any(|(words, _)| words.contains(&m))
        })?;
        let w = word.text.as_str();
        if matches!(w, "export" | "public") {
            return Some(self.is_in_rivet(word.span, w, "pub").coded("syntax"));
        }
        let (_, help) = BEFORE.iter().find(|(words, _)| words.contains(&w))?;
        let d = Diagnostic::new(word.span, format!("`{w}` isn't written in Rivet"))
            .coded("syntax")
            .help(*help);
        // The space after it goes too.
        let span = Span {
            end: word.span.end + 1,
            ..word.span
        };
        Some(self.instead(d, span, String::new()))
    }

    /// Two or more values as one string: `"{name} has {coins}"`.
    pub(super) fn as_one_string(&self, parts: &[ExprId]) -> Option<String> {
        let mut out = String::new();
        for &p in parts {
            // `tostring(x)` is `x` inside a string.
            let shown = match &self.tree.expr(p).kind {
                ExprKind::Call(f, args)
                    if args.len() == 1
                        && matches!(&self.tree.expr(*f).kind, ExprKind::Name(n) if n == "tostring" || n == "str") =>
                {
                    args[0].value
                }
                _ => p,
            };
            let code = self.text_of(shown);
            match &self.tree.expr(shown).kind {
                ExprKind::String(_) | ExprKind::Interp(_) => {
                    out.push_str(code.strip_prefix('"')?.strip_suffix('"')?);
                }
                _ if code.contains(['"', '\n']) => return None,
                _ => out.push_str(&format!("{{{code}}}")),
            }
        }
        (out.len() <= 90).then(|| format!("\"{out}\""))
    }

    /// `"Hi " .. name`, which joins in Luau.
    pub(super) fn luau_join(&self, a: ExprId, b: ExprId, span: Span) -> Option<Diagnostic> {
        let text = |e: ExprId| {
            matches!(
                self.tree.expr(e).kind,
                ExprKind::String(_) | ExprKind::Interp(_)
            ) || matches!(&self.tree.expr(e).kind, ExprKind::Call(f, _)
                if matches!(&self.tree.expr(*f).kind, ExprKind::Name(n) if n == "tostring"))
        };
        if !text(a) && !text(b) {
            return None;
        }
        Some(self.joined_by_dots(&[a, b], span))
    }

    pub(super) fn joined_by_dots(&self, parts: &[ExprId], span: Span) -> Diagnostic {
        let d = Diagnostic::new(
            span,
            "`..` joins no strings in Rivet: a string shows a value in its `{ }`",
        )
        .coded("wrong-type");
        match self.as_one_string(parts) {
            Some(one) => self.instead(d.help(format!("`{one}`")), span, one),
            None => d.help("`\"{name} has {coins} coins\"`"),
        }
    }

    /// `print(a, b)`, a string for both.
    pub(super) fn one_value(
        &self,
        d: Diagnostic,
        name: &str,
        args: &[Arg],
        span: Span,
    ) -> Diagnostic {
        if args.is_empty() {
            return d.help(format!("`{name}(\"\")` shows an empty line"));
        }
        if args.iter().any(|a| a.name.is_some() || a.spread) {
            return d;
        }
        let parts: Option<Vec<String>> = args
            .iter()
            .map(|a| {
                let one = self.as_one_string(&[a.value])?;
                Some(one[1..one.len() - 1].to_string())
            })
            .collect();
        match parts {
            Some(parts) if name != "expect" => {
                let new = format!("{name}(\"{}\")", parts.join(" "));
                let d = d.help(format!("a string shows them all: `{new}`"));
                self.instead(d, span, new)
            }
            _ if name == "expect" && args.len() == 2 => self.both_sides(d, args, span),
            _ => d,
        }
    }

    /// `expect(coins, 5)`, and `expect(coins == 5, "five coins")`.
    fn both_sides(&self, d: Diagnostic, args: &[Arg], span: Span) -> Diagnostic {
        let first = self.text_of(args[0].value);
        let (new, why) = match &self.tree.expr(args[1].value).kind {
            ExprKind::String(_) | ExprKind::Interp(_) if !self.is_text(args[0].value) => (
                format!("expect({first})"),
                "when it doesn't hold, a test shows both sides itself",
            ),
            _ => (
                format!("expect({first} == {})", self.text_of(args[1].value)),
                "it is one thing that holds",
            ),
        };
        self.instead(d.help(format!("{why}: `{new}`")), span, new)
    }

    fn is_text(&self, e: ExprId) -> bool {
        matches!(
            self.tree.expr(e).kind,
            ExprKind::String(_) | ExprKind::Interp(_)
        )
    }

    /// `expect(coins).toBe(5)` and `expect(coins).to.equal(5)`, given the
    /// call of `expect` at `span`.
    pub(super) fn expected_to_be(&self, args: &[Arg], span: Span) -> Option<Diagnostic> {
        let first = self.text_of(args.first()?.value);
        let mut whole = self.tree.exprs.iter().position(|e| e.span == span)? as ExprId;
        let mut said = Vec::new();
        let mut value = None;
        // Out to the call that ends it, each step naming the last.
        while let Some((i, e)) = self.tree.exprs.iter().enumerate().find(
            |(_, e)| matches!(e.kind, ExprKind::Field(f, _) | ExprKind::Call(f, _) if f == whole),
        ) {
            whole = i as ExprId;
            match &e.kind {
                ExprKind::Field(_, name) => said.push(name.text.as_str()),
                ExprKind::Call(_, args) => value = args.first().map(|a| self.text_of(a.value)),
                _ => {}
            }
        }
        let last = said.last()?.to_lowercase();
        let last = last
            .strip_prefix("tobe")
            .filter(|l| !l.is_empty())
            .unwrap_or(&last);
        let not = said.iter().any(|w| matches!(*w, "never" | "not"));
        let op = match last {
            "tobe" | "toequal" | "tostrictequal" | "equal" | "equals" | "eq" | "is" => {
                if not {
                    "!="
                } else {
                    "=="
                }
            }
            "greaterthan" | "above" if !not => ">",
            "lessthan" | "below" if !not => "<",
            _ => "",
        };
        let at = self.tree.expr(whole).span;
        let d = Diagnostic::new(
            at,
            "`expect` takes what holds itself in Rivet, with nothing after it",
        )
        .coded("test");
        Some(match value {
            Some(value) if !op.is_empty() => {
                let new = format!("expect({first} {op} {value})");
                self.instead(d.help(format!("`{new}`")), at, new)
            }
            _ => {
                let op = match last {
                    "truthy" | "ok" | "exist" | "defined" | "notnull" if !not => "!= nil",
                    "falsy" | "nil" | "null" | "undefined" if !not => "== nil",
                    _ => return Some(d.help(format!("`expect({first} == ...)`"))),
                };
                let new = format!("expect({first} {op})");
                self.instead(d.help(format!("`{new}`")), at, new)
            }
        })
    }

    /// `print(name:upper())`: with no space, a method as Luau calls one, not
    /// a value with a name.
    pub(super) fn method_by_colon(&self, args: &[Arg]) -> Option<Diagnostic> {
        args.iter().find_map(|a| {
            let n = a.name.as_ref()?;
            let value = self.tree.expr(a.value);
            if n.span.end + 1 != value.span.start || self.lookup(&n.text).is_none() {
                return None;
            }
            let mut called = &value.kind;
            let method = loop {
                match called {
                    ExprKind::Call(f, _) | ExprKind::Field(f, _) => {
                        called = &self.tree.expr(*f).kind;
                    }
                    ExprKind::Name(m) => break m,
                    _ => return None,
                }
            };
            if self.lookup(method).is_some() || api().class(method).is_some() {
                return None;
            }
            let at = Span {
                start: n.span.end,
                end: value.span.start,
            };
            let d = Diagnostic::new(
                at,
                format!("a method is called with `.` in Rivet: `.{method}(...)`"),
            );
            Some(self.instead(d.coded("syntax"), at, ".".to_string()))
        })
    }

    /// What a value that isn't a bool is asked, where one is wanted; and one
    /// value of two.
    pub(super) fn fits_when(&self, ty: TypeId, want: TypeId, from: ExprId) -> Option<String> {
        let text = self.text_of(from);
        if let (BOOL, ExprKind::Number(n, _)) = (want, &self.tree.expr(from).kind) {
            return Some(format!("a bool is written `{}`", *n != 0.0));
        }
        let loose =
            !self.postfix(from) && !matches!(self.tree.expr(from).kind, ExprKind::String(_));
        let of = if loose {
            format!("({text})")
        } else {
            text.clone()
        };
        if want == BOOL {
            return match self.p.types.get(ty) {
                Ty::Int | Ty::Number => {
                    Some(format!("ask something of it, such as `{of} > 0`"))
                }
                Ty::String => Some(format!("`{of} != \"\"` asks whether it holds any text")),
                Ty::List(_) | Ty::Map(..) | Ty::Set(_) => {
                    Some(format!("`{of}.len() > 0` asks whether it holds any"))
                }
                Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_) | Ty::Struct(..) => Some(
                    "it is always there, so there is nothing to ask: only a value that may be nil is asked, `found != nil`"
                        .to_string(),
                ),
                _ => None,
            };
        }
        match (self.p.types.get(ty), self.p.types.get(want)) {
            (Ty::Tuple(items), _) if items.first() == Some(&want) => {
                let rest = vec!["_"; items.len() - 1].join(", ");
                Some(format!(
                    "it gives {} values: take the first with `let (first, {rest}) = {text}`",
                    items.len()
                ))
            }
            (Ty::Int | Ty::Number, Ty::Data(d, _))
                if api().datatypes[*d as usize].name == "User" =>
            {
                Some(format!(
                    "a `User` is made from its id: `User.fromId({text})`"
                ))
            }
            (Ty::Data(d, _), Ty::Int | Ty::Number)
                if api().datatypes[*d as usize].name == "User" =>
            {
                Some(format!("a `User`'s id is `{of}.Id`"))
            }
            (Ty::Class(_), Ty::Kids(_)) => {
                let kind = self.name_of(want);
                Some(format!(
                    "a `{kind}` is one whose children were looked for: `{}`",
                    self.sure_line(&slips::snake(&kind), &format!("{of} as? {kind}"))
                ))
            }
            (Ty::Int | Ty::Number | Ty::Bool, Ty::String) if !text.contains('"') => Some(format!(
                "a string shows it in its `{{ }}`: `\"{{{text}}}\"`"
            )),
            _ => None,
        }
    }

    /// `ready and "yes" or "no"` and `name or "none"`, which pick a value in
    /// Luau: their mistakes, told after `before`, are one.
    pub(super) fn picks_a_value(
        &mut self,
        before: usize,
        op: tree::BinOp,
        (a, b): (ExprId, ExprId),
        span: Span,
    ) -> bool {
        use tree::BinOp as B;
        const BETWEEN: &str = "is between two conditions in Rivet";
        let at = |e: ExprId| self.tree.expr(e).span;
        let no_bool = |d: &Diagnostic, e: ExprId| {
            d.span == at(e) && d.message.starts_with("expected bool, and this is ")
        };
        let new = &self.diags[before..];
        if !new.iter().any(|d| no_bool(d, b)) {
            return false;
        }
        let maybe = |e: ExprId| {
            new.iter()
                .any(|d| no_bool(d, e) && d.message.ends_with('?'))
        };
        let (left, right) = (self.text_of(a), self.text_of(b));
        let picked = match self.tree.expr(a).kind {
            ExprKind::Binary(B::And, x, y) if op == B::Or => Some((x, y)),
            _ => None,
        };
        let same = picked.is_some_and(|(x, y)| self.text_of(x) == self.text_of(y));
        let (says, now) = match (op, picked) {
            (B::Or, Some((x, _))) if same => {
                let now = format!("{} ?? {right}", self.text_of(x));
                let was = format!("{left} or {right}");
                (format!("`{was}` is `{now}` in Rivet"), now)
            }
            (B::Or, Some((x, y))) => {
                let (cond, yes) = (self.text_of(x), self.text_of(y));
                let now = match yes.strip_prefix(&cond) {
                    Some(rest) if rest.starts_with('.') && maybe(x) => {
                        format!("{cond}?{rest} ?? {right}")
                    }
                    _ if maybe(x) => format!("if {cond} != nil {{ {yes} }} else {{ {right} }}"),
                    _ => format!("if {cond} {{ {yes} }} else {{ {right} }}"),
                };
                (
                    "`and` and `or` pick no value in Rivet: an `if` does".to_string(),
                    now,
                )
            }
            (B::Or, None) if maybe(a) || left.starts_with("tonumber(") => (
                format!("`or` {BETWEEN}, and `??` gives a value for a nil"),
                format!("{left} ?? {right}"),
            ),
            (B::Or, None) => (
                format!("`or` {BETWEEN}, and this is a value"),
                String::new(),
            ),
            _ => (
                format!("`and` {BETWEEN}, and an `if` gives a value or runs a line"),
                format!("if {left} {{ {right} }}"),
            ),
        };
        let spans: Vec<Span> = [Some(a), Some(b), picked.map(|p| p.0), picked.map(|p| p.1)]
            .into_iter()
            .flatten()
            .map(at)
            .collect();
        let gone = |d: &Diagnostic| {
            spans.contains(&d.span)
                && (d.message.starts_with("expected bool, and this is ")
                    || d.message.contains(BETWEEN))
        };
        let kept: Vec<Diagnostic> = self
            .diags
            .split_off(before)
            .into_iter()
            .filter(|d| !gone(d))
            .collect();
        self.diags.extend(kept);
        let mut d = Diagnostic::new(span, says).coded("wrong-type");
        let short = now.len() <= 90 && !now.contains('\n');
        if short && !now.is_empty() {
            d = d.help(format!("`{now}`"));
            let id = self.written_at(span);
            if op == B::Or && id.is_none_or(|id| !self.beside_operator(id)) {
                d = self.instead(d, span, now);
            }
        }
        self.diags.push(d);
        true
    }

    /// A struct's fields given by their place, `Dog("Rex", 3)`.
    pub(super) fn by_names(
        &self,
        name: &str,
        fields: &[String],
        args: &[Arg],
        span: Span,
    ) -> Diagnostic {
        let d = Diagnostic::new(span, "a struct's fields are given by their names").coded("values");
        let plain = args.iter().all(|a| a.name.is_none() && !a.spread);
        if !plain || args.len() > fields.len() {
            return d.help(format!(
                "name each: `{name}({}: value)`",
                fields.first().map_or("field", String::as_str)
            ));
        }
        let given: Vec<String> = args
            .iter()
            .zip(fields)
            .map(|(a, f)| format!("{f}: {}", self.text_of(a.value)))
            .collect();
        let new = format!("{name}({})", given.join(", "));
        if new.len() > 90 || new.contains('\n') {
            return d.help(format!("name each: `{name}({}: value)`", fields[0]));
        }
        let d = d.help(format!("`{new}`"));
        self.instead(d, span, new)
    }

    /// What a function takes, as it is made: `heal(amount: int)`.
    pub(super) fn takes(&self, f: FnId, skip: usize, end: usize) -> String {
        let func = &self.p.fns[f as usize];
        let values: Vec<String> = (skip..end)
            .map(|i| {
                let l = &self.p.locals[func.params[i] as usize];
                let ty = self.name_of(l.ty);
                let more = if func.defaults.get(i).copied().flatten().is_some() {
                    " = ..."
                } else {
                    ""
                };
                format!("{}: {ty}{more}", l.name)
            })
            .collect();
        format!("it is `{}({})`", func.name, values.join(", "))
    }

    /// `every(3, go)`, whose last value is `of` where a block is wanted.
    pub(super) fn given_block(&self, of: ExprId) -> Option<Diagnostic> {
        let (callee, args) = self.tree.exprs.iter().find_map(|e| match &e.kind {
            ExprKind::Call(f, args) if args.last().is_some_and(|a| a.value == of) => {
                Some((self.tree.expr(*f), args.as_slice()))
            }
            _ => None,
        })?;
        let ExprKind::Name(name) = &callee.kind else {
            return None;
        };
        let before = &args[..args.len() - 1];
        let codes: Vec<String> = before.iter().map(|a| self.text_of(a.value)).collect();
        let head = if codes.is_empty() {
            name.to_string()
        } else {
            format!("{name}({})", codes.join(", "))
        };
        let d = Diagnostic::new(
            callee.span,
            format!("`{name}` runs the block written after it"),
        )
        .help(format!("`{head} {{ ... }}`"));
        Some(self.block_after(d, name, callee.span))
    }

    /// `after(3, || { ... })` and `after(3, go)`, with the block after it.
    pub(super) fn block_after(&self, d: Diagnostic, name: &str, span: Span) -> Diagnostic {
        let Some((call, args)) = self.given_to(span) else {
            return d;
        };
        let Some((last, before)) = args.split_last().filter(|(l, _)| l.name.is_none()) else {
            return d;
        };
        let call = self.tree.expr(call).span;
        let given = before.last().map(|a| self.tree.expr(a.value).span.end);
        // `spawn { ... }` has no `( )`.
        let (from, close) = match given {
            Some(end) => (end, ") "),
            None => (span.end, " "),
        };
        let last = self.tree.expr(last.value);
        let edits = match &last.kind {
            ExprKind::Closure {
                params,
                body: ClosureBody::Block(block),
                ..
            } if params.is_empty() => {
                let to = block.span.start;
                let rest = Span {
                    start: block.span.end,
                    end: call.end,
                };
                vec![
                    (
                        Span {
                            start: from,
                            end: to,
                        },
                        close.to_string(),
                    ),
                    (rest, String::new()),
                ]
            }
            ExprKind::Name(f) => {
                let at = Span {
                    start: from,
                    end: call.end,
                };
                // One that takes values is given them in the block.
                if let Some(Binding::Fn(id)) = self.lookup(f)
                    && !self.p.fns[id as usize].params.is_empty()
                {
                    let head: Vec<String> = before.iter().map(|a| self.text_of(a.value)).collect();
                    let head = if head.is_empty() {
                        name.to_string()
                    } else {
                        format!("{name}({})", head.join(", "))
                    };
                    return d.help(format!(
                        "`{head} {{ {f}(...) }}`, with what `{f}` takes in its `( )`"
                    ));
                }
                vec![(at, format!("{close}{{ {f}() }}"))]
            }
            _ => return d,
        };
        d.old_form(Fix::Several {
            title: format!("Write the block after `{name}`"),
            edits,
        })
    }

    /// `on hit { |damage| hurt(damage) }`, whose names go before the `{`.
    /// They read as a function's, with the block's first line in it.
    pub(super) fn names_inside(&mut self, signal: ExprId, block: &tree::Block) -> bool {
        let Some((first, rest)) = block.stmts.split_first() else {
            return false;
        };
        let StmtKind::Expr(e) = self.tree.stmt(*first).kind else {
            return false;
        };
        let ExprKind::Closure { params, body, .. } = &self.tree.expr(e).kind else {
            return false;
        };
        let names: Vec<&str> = params.iter().map(|p| p.name.text.as_str()).collect();
        let names = format!("|{}|", names.join(", "));
        let span = |start: u32, end: u32| Span { start, end };
        let start = block.span.start;
        let edits = match body {
            ClosureBody::Expr(e) => {
                // The line after the names, or the same.
                let line = self.tree.expr(*e).span.start;
                let gap = ((line - start) as usize).saturating_sub("{ ".len() + names.len());
                let gap = match gap {
                    0 | 1 => " ".to_string(),
                    n => format!("\n{}", " ".repeat(n - 1)),
                };
                vec![(span(start, line), format!("{names} {{{gap}"))]
            }
            ClosureBody::Block(b) => vec![
                (span(start, b.span.start), format!("{names} ")),
                (span(b.span.end, block.span.end), String::new()),
            ],
        };
        let d = Diagnostic::new(
            span(start, start + 1),
            "what an event gives is named before its block in Rivet",
        )
        .coded("event")
        .help(format!("`on {} {names} {{ ... }}`", self.text_of(signal)));
        let plain = params.iter().all(|p| p.ty.is_none());
        let whole = rest.is_empty() || matches!(body, ClosureBody::Expr(_));
        self.diags.push(if plain && whole {
            d.old_form(Fix::Several {
                title: "Write it as Rivet does".to_string(),
                edits,
            })
        } else {
            d
        });
        true
    }

    /// `use Lighting`: Roblox's own are in every file.
    pub(super) fn always_there(d: Diagnostic, module: &str, line: Span) -> Diagnostic {
        // A class's own name, or a library's.
        let ours = matches!(
            module,
            "math" | "string" | "table" | "task" | "os" | "bit32"
        );
        if !ours && api().class(module).is_none() {
            return d;
        }
        d.help(format!("`{module}` is there without a `use`"))
            .old_form(Fix::RemoveLine {
                title: "Take the line out".to_string(),
                span: line,
            })
    }

    /// `self` read in a method that doesn't take it, or outside any.
    pub(super) fn no_self(&self, d: Diagnostic) -> Diagnostic {
        let name = self
            .fns
            .last()
            .and_then(|c| c.id)
            .map(|f| self.p.fns[f as usize].name.as_str());
        match name.and_then(|n| n.split_once('.')) {
            Some((of, name)) => d.help(format!(
                "`fn {name}(self)` is called on one, `{}.{name}()`",
                slips::snake(of)
            )),
            None => d.help("a function outside a struct names what it takes: `fn bark(dog: Dog)`"),
        }
    }

    /// Whether an int is the place in `for (item, i) in items.enumerate()`,
    /// read as the item: how the two go.
    pub(super) fn places_turned(&self, int: ExprId) -> Option<String> {
        let ExprKind::Name(name) = &self.tree.expr(int).kind else {
            return None;
        };
        self.tree.stmts.iter().find_map(|s| {
            let StmtKind::For(pat, list, _) = &s.kind else {
                return None;
            };
            let PatKind::Tuple(names) = &self.tree.pat(*pat).kind else {
                return None;
            };
            let [PatKind::Name(a), PatKind::Name(b)] =
                [&self.tree.pat(*names.first()?).kind, &self.tree.pat(*names.get(1)?).kind]
            else {
                return None;
            };
            let list = self.text_of(*list);
            let theirs = a == name && place_last(a, b) && list.ends_with(".enumerate()");
            theirs.then(|| {
                format!("`enumerate` gives each place first, and then its item: `for ({b}, {a}) in {list}`")
            })
        })
    }

    /// `for (i, item) in items`, over a list whose items are no tuples: its
    /// places come with `enumerate`. Names both, so nothing more is told.
    pub(super) fn wants_places(&mut self, pat: PatId, item: TypeId, list: ExprId) -> bool {
        let PatKind::Tuple(names) = &self.tree.pat(pat).kind else {
            return false;
        };
        let names: Vec<(String, Span)> = names
            .iter()
            .filter_map(|&q| match &self.tree.pat(q).kind {
                PatKind::Name(n) => Some((n.clone(), self.tree.pat(q).span)),
                _ => None,
            })
            .collect();
        if names.len() != 2 || matches!(self.p.types.get(item), Ty::Tuple(_) | Ty::Error) {
            return false;
        }
        let (a, b) = (&names[0].0, &names[1].0);
        let turned = place_last(a, b);
        let (place, of) = if turned { (b, a) } else { (a, b) };
        let new = format!("({place}, {of}) in {}.enumerate()", self.text_of(list));
        let all = self.tree.pat(pat).span.to(self.tree.expr(list).span);
        let d = Diagnostic::new(self.tree.pat(pat).span, PLACES)
            .coded("flow")
            .help(format!("`for {new}`"))
            .old_form(Fix::Replace {
                title: format!("Write `for {new}`"),
                span: all,
                text: new,
            });
        self.diags.push(d);
        let types = if turned { [item, INT] } else { [INT, item] };
        for ((name, span), ty) in names.iter().zip(types) {
            self.new_local(name, ty, false, *span);
        }
        true
    }

    /// `3 as number`, `x as int` and `n as string`.
    pub(super) fn as_plain(
        &self,
        value: ExprId,
        have: TypeId,
        want: TypeId,
        span: Span,
    ) -> Diagnostic {
        let text = self.text_of(value);
        let (is, wants) = (self.name_of(have), self.name_of(want));
        let d = Diagnostic::new(
            span,
            format!("`as` makes no {wants} of a value that is {is}"),
        )
        .coded("wrong-type");
        let whole = |new: String, d: Diagnostic| self.instead(d, span, new);
        match (self.p.types.get(have), self.p.types.get(want)) {
            _ if have == want || self.p.types.fits(have, want) => {
                let d = Diagnostic::new(span, format!("{is} needs no `as` to be {wants}"))
                    .coded("wrong-type");
                whole(text.clone(), d.help(format!("take it away: `{text}`")))
            }
            (Ty::Number, Ty::Int) => d.help(format!(
                "`math.round({text})` is the nearest whole number, and `math.floor({text})` the one below"
            )),
            (Ty::String, Ty::Int | Ty::Number) => d.help(format!(
                "`{wants}.parse({text})` reads one from a text, and gives nil when it holds none"
            )),
            (_, Ty::String) => {
                let new = self
                    .as_one_string(&[value])
                    .unwrap_or_else(|| "\"{value}\"".to_string());
                whole(new.clone(), d.help(format!("a string shows any value: `{new}`")))
            }
            (Ty::Any, _) => d.help(format!("ask whether it is one: `{text} as? {wants}`")),
            _ => d,
        }
    }

    /// Whether an arm's name for a case no enum of its name has is meant to
    /// take what is left: `default`, or a name as a value is named.
    pub(super) fn takes_the_rest(&self, e: EnumId, name: &str) -> bool {
        let cases = &self.p.enums[e as usize].cases;
        let small = name.starts_with(|c: char| c.is_ascii_lowercase());
        small
            && cases.iter().all(|c| c.name != name)
            && nearest_name(name, cases.iter().map(|c| c.name.as_str())).is_none()
    }

    /// `other => print(other)`, an arm that names what is left.
    pub(super) fn rest_arm(&mut self, pat: PatId, name: &str, span: Span) {
        let arm = self.tree.exprs.iter().find_map(|e| match &e.kind {
            ExprKind::Match { scrutinee, arms } => arms
                .iter()
                .find(|a| a.pats.contains(&pat))
                .map(|a| (*scrutinee, self.tree.stmt(a.body).span)),
            _ => None,
        });
        let d = Diagnostic::new(
            span,
            format!("what is left has the arm `_ => ...` in Rivet, not `{name}`"),
        )
        .coded("match");
        let mut edits = vec![(span, "_".to_string())];
        let mut d = d;
        if let Some((of, body)) = arm {
            let value = self.text_of(of);
            let reads = self.tree.exprs.iter().filter(|e| {
                matches!(&e.kind, ExprKind::Name(n) if n == name)
                    && body.start <= e.span.start
                    && e.span.end <= body.end
            });
            let before = edits.len();
            edits.extend(reads.map(|e| (e.span, value.clone())));
            if edits.len() > before {
                let simple = matches!(self.tree.expr(of).kind, ExprKind::Name(_));
                d = d.help(if simple {
                    format!("the value has the name it had: `{value}`")
                } else {
                    format!("name the value first: `let {name} = {value}`")
                });
                if !simple {
                    edits.clear();
                }
            }
        }
        if !edits.is_empty() {
            d = d.old_form(Fix::Several {
                title: "Write `_`".to_string(),
                edits,
            });
        }
        self.diags.push(d);
        self.new_local(name, ERROR, false, span);
    }

    /// `workspace.Chest` and `soil.ClickDetector`: a child, which no class has.
    pub(super) fn a_child(&self, of: ExprId, name: &str) -> Option<String> {
        let of = self.text_of(of);
        if of.contains(' ') || !name.starts_with(|c: char| c.is_ascii_uppercase()) {
            return None;
        }
        Some(if api().class(name).is_some() {
            format!(
                "a child of that class is `{of}.FindFirstChildOfClass(\"{name}\")`, nil when there is none"
            )
        } else {
            format!(
                "a child of that name is `{of}.FindFirstChild(\"{name}\")`, nil when there is none; one still to come, `await {of}.WaitForChild(\"{name}\")`"
            )
        })
    }

    /// `press(ana, .E, hold: 1.5)`: a key held for a time.
    pub(super) fn held_for(&self, d: Diagnostic, verb: InputVerb, args: &[Arg]) -> Diagnostic {
        let named = args.iter().find(|a| {
            a.name
                .as_ref()
                .is_some_and(|n| matches!(n.text.as_str(), "hold" | "seconds" | "time" | "for"))
        });
        let (Some(time), [who, key, ..]) = (named, args) else {
            return d;
        };
        if verb == InputVerb::Tilt {
            return d;
        }
        let (who, key) = (self.text_of(who.value), self.text_of(key.value));
        d.help(format!(
            "a key held for a time is three lines: `hold({who}, {key})`, `await task.wait({})` and `release({who}, {key})`",
            self.text_of(time.value)
        ))
    }

    /// `press(ana, prompt)`: what is on the player's screen goes by its words.
    pub(super) fn used_by_words(&self, d: Diagnostic, ty: TypeId) -> Diagnostic {
        let ty = self.p.types.strip_optional(ty);
        let Ty::Class(c) = *self.p.types.get(ty) else {
            return d;
        };
        match api().classes[c as usize].name.as_str() {
            "ProximityPrompt" => d.help(
                "a prompt is used by its `ActionText`, `press(ana, \"Open\")`, by a player who stands near it; that holds it for its `HoldDuration` too",
            ),
            _ if d.message.starts_with("`hold` takes the player") => {
                d.help("a key is held by its name: `hold(ana, .E)`, and `release(ana, .E)` lets it go")
            }
            "ClickDetector" => d.help(
                "a test can't use a `ClickDetector`: call the function its `on` calls",
            ),
            "TextButton" | "ImageButton" => {
                d.help("a button is pressed by the words on it: `press(ana, \"Open\")`")
            }
            _ => d,
        }
    }

    /// `ana.click(part)` and `prompt.Triggered.Fire(ana)`, in a test.
    pub(super) fn does_in_test(&self, name: &str) -> Option<&'static str> {
        let does = matches!(
            name,
            "click"
                | "click_on"
                | "tap"
                | "press"
                | "trigger"
                | "activate"
                | "interact"
                | "use_prompt"
                | "fire"
                | "Fire"
                | "hold"
                | "press_key"
                | "walk_to"
                | "simulate"
        );
        (self.in_test && does).then_some(
            "a test's player uses a button or a prompt by its words, `press(ana, \"Open\")`, and a key by its name, `press(ana, .E)`; for a `ClickDetector` or a touch, call the function its `on` calls",
        )
    }

    /// What Rust asks of a value that may be nil: `found.unwrap()`.
    pub(super) fn asked_of_nil(
        &self,
        obj: ExprId,
        name: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> Option<Diagnostic> {
        let text = self.text_of(obj);
        let (new, why) = match (name.text.as_str(), args) {
            ("unwrap" | "expect", _) => (
                format!("{text}!"),
                "which stops the game when there is none; `if let` asks first",
            ),
            ("unwrap_or" | "value_or" | "or", [a]) => (
                format!("{text} ?? {}", self.text_of(a.value)),
                "the value, or that one",
            ),
            ("is_some" | "has_value", []) => (format!("{text} != nil"), "whether it is there"),
            ("is_none", []) => (format!("{text} == nil"), "whether there is none"),
            _ => return None,
        };
        let d = Diagnostic::new(
            name.span,
            format!("a value that may be nil has no `{}` in Rivet", name.text),
        )
        .coded("maybe-nil")
        .help(format!("`{new}`: {why}"));
        Some(self.instead(d, span, new))
    }

    /// `score = 3` for a name nothing made.
    pub(super) fn never_made(
        &self,
        d: Diagnostic,
        name: &str,
        op: AssignOp,
        value: ExprId,
        span: Span,
    ) -> Diagnostic {
        let text = self.text_of(value);
        if op != AssignOp::Set || d.help.is_some() || text.len() > 60 || text.contains('\n') {
            return d;
        }
        let at = Span {
            end: span.start,
            ..span
        };
        d.help(format!(
            "make it with `let {name} = {text}`, or with `var` when it changes"
        ))
        .fix(Fix::Replace {
            title: format!("Write `let {name} = {text}`"),
            span: at,
            text: "let ".to_string(),
        })
    }

    /// `string.format`, for Python's `"n: %d" % n`.
    pub(super) fn formatted(&self, a: ExprId, b: ExprId, span: Span) -> Option<Diagnostic> {
        let ExprKind::String(_) = self.tree.expr(a).kind else {
            return None;
        };
        let values = match &self.tree.expr(b).kind {
            ExprKind::Tuple(items) => items
                .iter()
                .map(|&i| self.text_of(i))
                .collect::<Vec<_>>()
                .join(", "),
            _ => self.text_of(b),
        };
        let new = format!("string.format({}, {values})", self.text_of(a));
        let d = Diagnostic::new(span, "`%` puts no values into a string in Rivet")
            .coded("wrong-type")
            .help(format!("`{new}`"));
        Some(self.instead(d, span, new))
    }

    /// How a function that says what it gives back, and ends in a line that
    /// gives nothing, would give it.
    pub(super) fn last_line(&self, d: Diagnostic, stmts: &[tree::StmtId]) -> Diagnostic {
        let last = stmts.last().map(|&s| &self.tree.stmt(s).kind);
        let made = match last {
            Some(StmtKind::Decl { decl, .. }) => declared_name(decl, self.tree).map(|(n, _)| n),
            Some(StmtKind::Assign(_, target, _)) => Some(self.text_of(*target)),
            _ => None,
        };
        d.help(match made {
            Some(name) => format!("its last line is what it gives: write `{name}` alone on a line after this one"),
            None => "its last line is what it gives: write the value there, as in `coins * 2`, or `return coins` before it".to_string(),
        })
    }

    /// `if big { 2 }` where a value goes.
    pub(super) fn no_else(&self, span: Span) -> Diagnostic {
        let d = Diagnostic::new(span, "an `if` that gives a value needs an `else`");
        let text = self
            .written_at(span)
            .map(|e| self.text_of(e))
            .filter(|t| t.len() <= 70 && !t.contains('\n'));
        d.help(match text {
            Some(t) => {
                format!("`{t} else {{ ... }}`, with the value for when it isn't so, or `nil`")
            }
            None => "`else { ... }` has the value for when it isn't so, or `nil`".to_string(),
        })
    }

    /// `text[1]`, which Rivet reads by its functions.
    pub(super) fn by_place_in(
        &self,
        d: Diagnostic,
        obj: ExprId,
        keys: &[ExprId],
        ty: TypeId,
        span: Span,
    ) -> Diagnostic {
        match (self.p.types.get(ty), keys) {
            (Ty::String, [key]) => {
                let key = self.text_of(*key);
                let new = format!("string.sub({}, {key}, {key})", self.text_of(obj));
                self.instead(d.help(format!("`{new}` is the letter there")), span, new)
            }
            (Ty::Struct(..) | Ty::Class(_), [key]) => match &self.tree.expr(*key).kind {
                ExprKind::String(name) if self.postfix(obj) => d.help(format!(
                    "what is inside it is read by its name: `{}.{name}`",
                    self.text_of(obj)
                )),
                _ => d,
            },
            _ => d,
        }
    }

    /// `for letter in text`.
    pub(super) fn walks_text(&self, d: Diagnostic, over: ExprId, ty: TypeId) -> Diagnostic {
        let text = self.text_of(over);
        match self.p.types.get(ty) {
            Ty::String => {
                let new = format!("string.split({text}, \"\")");
                let at = self.tree.expr(over).span;
                self.instead(d.help(format!("each letter: `{new}`")), at, new)
            }
            Ty::Int => {
                let new = format!("1..{text}");
                d.help(format!("to count up to it: `{new}`"))
            }
            Ty::Class(_) => d.help(format!("what is inside it: `{text}.GetChildren()`")),
            _ => d,
        }
    }

    /// `game.Players`, a service, and `Players.PlayerAdded(player)`, an event.
    pub(super) fn by_its_name(
        &self,
        class: usize,
        field: &tree::Name,
        of: Option<ExprId>,
    ) -> Option<Diagnostic> {
        let service = api()
            .class(&field.text)
            .filter(|&c| api().classes[c].service)?;
        if api().classes[class].name != "DataModel" {
            return None;
        }
        let name = &api().classes[service].name;
        let d = Diagnostic::new(
            field.span,
            format!("a service is read by its name alone in Rivet: `{name}`"),
        )
        .coded("no-member");
        Some(match of {
            Some(of) => {
                let whole = Span {
                    start: self.tree.expr(of).span.start,
                    end: field.span.end,
                };
                self.instead(d, whole, name.clone())
            }
            None => d,
        })
    }

    /// `door.Touched(hit)` and `part.Name()`: what a Roblox class has that is
    /// no method.
    pub(super) fn no_call(
        &self,
        obj: ExprId,
        name: &tree::Name,
        args: &[Arg],
        member: &roblox::Member,
    ) -> Diagnostic {
        let d = Diagnostic::new(name.span, format!("`{}` is not a method", name.text));
        let of = format!("{}.{}", self.text_of(obj), name.text);
        match member {
            roblox::Member::Event(..) => {
                let names: Vec<String> = args.iter().map(|a| self.text_of(a.value)).collect();
                let plain = names
                    .iter()
                    .all(|n| n.chars().all(|c| c.is_alphanumeric() || c == '_'));
                let heard = if names.is_empty() || !plain {
                    String::new()
                } else {
                    format!(" |{}|", names.join(", "))
                };
                d.help(format!(
                    "it is an event, heard with `on {of}{heard} {{ ... }}`"
                ))
            }
            _ => d.help(format!("it is read without `( )`: `{of}`")),
        }
    }

    /// `items + [2]`: a list grows by its own method.
    pub(super) fn adds_to(&self, d: Diagnostic, a: TypeId, left: Option<ExprId>) -> Diagnostic {
        let Ty::List(item) = self.p.types.get(a) else {
            return d;
        };
        let item = self.name_of(*item);
        let list = left.map_or("list".to_string(), |l| self.text_of(l));
        d.help(format!(
            "`{list}.push(item)` puts {} {item} at its end; each of another list: `for item in more {{ {list}.push(item) }}`",
            if item.starts_with(['a', 'e', 'i', 'o', 'u']) { "an" } else { "a" }
        ))
    }
}

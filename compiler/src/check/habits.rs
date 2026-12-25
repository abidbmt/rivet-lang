//! A list, a map or a string asked for what another language has: the words
//! that do it in Rivet, written out where the compiler can.

use super::*;

/// A method another language has under this name, with the same values, and
/// what Rivet calls it: `rivet fix` writes it.
const LIST_SAME: &[(&[&str], &str)] = &[
    (&["append", "add", "push_back", "insert"], "push"),
    (&["has", "includes", "include"], "contains"),
    (&["length", "size", "Length", "Size"], "len"),
    (&["clone", "duplicate", "to_vec"], "copy"),
    (&["head"], "first"),
    (&["every"], "all"),
];

const MAP_SAME: &[(&[&str], &str)] = &[
    (&["length", "size", "count"], "len"),
    (&["delete", "erase"], "remove"),
    (&["clone"], "copy"),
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
    (
        &["length", "size", "Length", "Size"],
        "`list.len()` is how many it holds",
    ),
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

fn habit(all: &[(&[&str], &'static str)], name: &str) -> Option<&'static str> {
    all.iter()
        .find(|(names, _)| names.contains(&name))
        .map(|(_, help)| *help)
}

impl Checker<'_> {
    /// `d`, whose words stand for a method Rivet has under another name.
    fn same_as(
        d: Diagnostic,
        name: &tree::Name,
        all: &[(&[&str], &str)],
        called: bool,
    ) -> Diagnostic {
        let Some((_, new)) = all
            .iter()
            .find(|(names, _)| names.contains(&name.text.as_str()))
        else {
            return d;
        };
        // `xs.length` is `xs.len()`; of the others, none is asked for without its call.
        let text = match (called, *new) {
            (true, new) => new.to_string(),
            (false, "len") => "len()".to_string(),
            (false, _) => return d,
        };
        d.old_form(Fix::Replace {
            title: format!("Write `{text}`"),
            span: name.span,
            text,
        })
    }

    /// A list has no method `name`: what does the job.
    pub(super) fn no_list_method(
        &mut self,
        obj: ExprId,
        name: &tree::Name,
        args: &[Arg],
        near: Option<String>,
    ) {
        let d = Diagnostic::new(name.span, format!("a list has no method `{}`", name.text));
        // `xs.iter().map(...).collect()`, where the list does it all.
        if matches!(
            name.text.as_str(),
            "iter" | "into_iter" | "iter_mut" | "collect" | "to_list" | "stream"
        ) && args.is_empty()
        {
            let from = self.tree.expr(obj).span.end;
            let call = Span {
                start: from,
                end: name.span.end + 2,
            };
            let d = d
                .help("a list is walked as it is, and its `map` and `filter` give lists")
                .old_form(Fix::Several {
                    title: format!("Take `.{}()` away", name.text),
                    edits: vec![(call, String::new())],
                });
            self.diags.push(d);
            return;
        }
        let d = match (habit(LIST_HABITS, &name.text), near) {
            // `xs.insert(1, x)` says where it goes, which `push` can't.
            (Some(_), _) if name.text == "insert" && args.len() == 2 => d.help(format!(
                "`table.insert({})` puts it at a place, counted from 1",
                self.with(obj, args)
            )),
            (Some(help), _) => Self::same_as(d.help(help), name, LIST_SAME, true),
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
        let d = d.help(
            habit(MAP_HABITS, &name.text).unwrap_or("it has `len`, `remove`, `clear` and `copy`"),
        );
        self.diags.push(Self::same_as(d, name, MAP_SAME, true));
    }

    /// What does the job of a method that a string or a function hasn't.
    /// `span` is the whole call.
    pub(super) fn no_such_method(
        &self,
        d: Diagnostic,
        obj: ExprId,
        ty: TypeId,
        name: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> Diagnostic {
        match self.p.types.get(ty) {
            Ty::String => self.string_method(d, obj, name, args, span),
            // `buy.as(ana)` in a test, where the player goes in first.
            Ty::Fn(takes, _) if self.in_test && !takes.is_empty() && !args.is_empty() => {
                let given: Vec<String> = args.iter().map(|a| self.text_of(a.value)).collect();
                d.help(format!(
                    "a function is called by its name alone, the player who asks first: `{}({})`",
                    self.text_of(obj),
                    given.join(", ")
                ))
            }
            Ty::Int | Ty::Number | Ty::Bool
                if matches!(name.text.as_str(), "to_string" | "toString" | "str") =>
            {
                let text = format!("\"{{{}}}\"", self.text_of(obj));
                d.help(format!("a value goes into a string as it is: `{text}`"))
                    .old_form(Fix::Replace {
                        title: format!("Write `{text}`"),
                        span,
                        text,
                    })
            }
            Ty::Int | Ty::Number => match name.text.as_str() {
                "abs" | "floor" | "ceil" | "round" | "sqrt" | "min" | "max" | "clamp" | "pow" => {
                    let new = match name.text.as_str() {
                        "pow" => format!("{} ^ 2", self.text_of(obj)),
                        same => format!("math.{same}({})", self.with(obj, args)),
                    };
                    d.help(format!(
                        "numbers are worked on by Luau's functions: `{new}`"
                    ))
                }
                _ => d,
            },
            _ => d,
        }
    }

    /// `obj` and the values of a call on it, as a function takes them.
    fn with(&self, obj: ExprId, args: &[Arg]) -> String {
        let mut all = vec![self.text_of(obj)];
        all.extend(args.iter().map(|a| self.text_of(a.value)));
        all.join(", ")
    }

    /// `text.upper()`: a string has no methods, and Luau's functions take it
    /// first, `string.upper(text)`.
    fn string_method(
        &self,
        d: Diagnostic,
        obj: ExprId,
        name: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> Diagnostic {
        let text = self.text_of(obj);
        let all = self.with(obj, args);
        let written = match args {
            [a] => match &self.tree.expr(a.value).kind {
                ExprKind::String(s) => Some(s.as_str()),
                _ => None,
            },
            _ => None,
        };
        // Whether the call that stands in its place is sure, and does the same.
        let (new, sure) = match (name.text.as_str(), args.len()) {
            ("find", 1) if written.is_some_and(broken_pattern) => {
                (format!("string.find({all}, 1, true)"), true)
            }
            (
                same @ ("byte" | "find" | "format" | "gmatch" | "gsub" | "match" | "rep" | "split"
                | "sub"),
                1..,
            )
            | (same @ ("byte" | "len" | "lower" | "reverse" | "split" | "upper"), 0) => {
                (format!("string.{same}({all})"), true)
            }
            ("contains" | "includes" | "has" | "include", 1) => {
                let plain = written.is_none_or(|w| w.contains(MAGIC));
                let rest = if plain { ", 1, true" } else { "" };
                (format!("string.find({all}{rest}) != nil"), false)
            }
            ("starts_with" | "startsWith" | "startswith", 1) => (
                match written {
                    Some(w) => format!(
                        "string.sub({text}, 1, {}) == {}",
                        w.len(),
                        self.text_of(args[0].value)
                    ),
                    None => format!("string.find({all}, 1, true) == 1"),
                },
                false,
            ),
            ("ends_with" | "endsWith" | "endswith", 1) => (
                match written {
                    Some(w) => format!(
                        "string.sub({text}, -{}) == {}",
                        w.len(),
                        self.text_of(args[0].value)
                    ),
                    None => {
                        let end = self.text_of(args[0].value);
                        format!("string.sub({text}, -string.len({end})) == {end}")
                    }
                },
                false,
            ),
            ("length" | "size" | "count", 0) => (format!("string.len({text})"), true),
            ("to_upper" | "uppercase" | "toUpperCase", 0) => {
                (format!("string.upper({text})"), true)
            }
            ("to_lower" | "lowercase" | "toLowerCase", 0) => {
                (format!("string.lower({text})"), true)
            }
            ("trim" | "strip", 0) => (format!("string.match({text}, \"^%s*(.-)%s*$\")"), true),
            ("replace" | "replaceAll" | "replace_all", 2) => {
                return d.help(format!(
                    "`let (new, count) = string.gsub({all})` gives the new text, and how many it changed"
                ));
            }
            ("is_empty" | "isEmpty", 0) => {
                return d.help(format!("`{text} == \"\"` asks whether it is empty"));
            }
            ("repeat", 1) => (format!("string.rep({all})"), true),
            ("slice" | "substring" | "substr" | "charAt" | "char_at" | "at", _) => {
                return d.help(format!(
                    "`string.sub({text}, 1, 3)` gives its first three letters: places count from 1, and the last is in it"
                ));
            }
            ("parse" | "to_int" | "toInt" | "to_number" | "parse_int", _) => {
                return d.help(format!(
                    "`int.parse({text})` or `number.parse({text})` reads one, or gives nil"
                ));
            }
            ("to_string" | "toString" | "str", 0) => {
                return d.help("it is a string already");
            }
            ("push" | "append" | "concat" | "push_str", 1) => {
                return d.help("strings are put together inside one: `\"{first}{second}\"`");
            }
            _ => {
                return d.help(
                    "Luau's functions take a string first: `string.upper(text)`, `string.find(text, \"word\")`",
                );
            }
        };
        let d = if new.len() <= 90 {
            d.help(format!("Luau's functions take the string first: `{new}`"))
        } else {
            let call = new.split('(').next().unwrap_or_default();
            d.help(format!(
                "Luau's functions take the string first: `{call}(text, ...)`"
            ))
        };
        if !sure {
            return d;
        }
        d.old_form(Fix::Replace {
            title: format!(
                "Write `string.{}(...)`",
                new[7..].split('(').next().unwrap()
            ),
            span,
            text: new,
        })
    }

    /// A field a list, a map or a string hasn't, `names.length`: what does the job.
    pub(super) fn no_such_field(
        &self,
        d: Diagnostic,
        obj: ExprId,
        ty: TypeId,
        name: &tree::Name,
        span: Span,
    ) -> Diagnostic {
        let word = name.text.as_str();
        match self.p.types.get(ty) {
            Ty::String if matches!(word, "length" | "len" | "size" | "count") => {
                let new = format!("string.len({})", self.text_of(obj));
                d.help(format!("`{new}` is how long it is")).old_form(Fix::Replace {
                    title: format!("Write `{new}`"),
                    span,
                    text: new,
                })
            }
            Ty::List(_) | Ty::Map(..) | Ty::Set(_)
                if matches!(word, "length" | "len" | "size" | "count" | "Length" | "Size" | "Count") =>
            {
                let text = self.text_of(obj);
                d.help(format!("`{text}.len()` is how many it holds")).old_form(Fix::Replace {
                    title: "Write `len()`".into(),
                    span: name.span,
                    text: "len()".into(),
                })
            }
            Ty::List(_) => match habit(LIST_HABITS, word) {
                Some(help) => d.help(help),
                None => d.help(format!("it is a list: read one of its items, `for item in {} {{ ... }}`, or `[1]` for the first", self.text_of(obj))),
            },
            // `prices.rope` of a map keyed by strings.
            Ty::Map(k, _) => match (habit(MAP_HABITS, word), self.p.types.get(*k)) {
                (Some(help), _) => d.help(help),
                (None, Ty::String) => {
                    let new = format!("{}[{word:?}]", self.text_of(obj));
                    d.help(format!("a map is read by its key: `{new}`, which may be nil"))
                }
                (None, _) => d.help(format!("a map is read by its key, `{}[key]`, which may be nil", self.text_of(obj))),
            },
            Ty::Int => match self.places_turned(obj) {
                Some(help) => d.help(help),
                None => d,
            },
            _ => d,
        }
    }
}

/// What Luau's patterns read as more than itself.
const MAGIC: [char; 12] = ['^', '$', '(', ')', '%', '.', '[', ']', '*', '+', '-', '?'];

/// Whether Luau stops on this pattern: one that ends in a `%`, or in a `[`
/// never closed. So it was meant as the text itself.
fn broken_pattern(p: &str) -> bool {
    let mut chars = p.chars();
    let mut set = false;
    while let Some(c) = chars.next() {
        match c {
            '%' if chars.next().is_none() => return true,
            '[' if !set => set = true,
            ']' => set = false,
            _ => {}
        }
    }
    set
}

//! What a form that is planned, not built yet, is written as today. Every
//! one says so: `INSTEAD` holds each by what `Checker::planned` calls it,
//! where `*` is any text.

use super::*;
use crate::codes::fits;

const INSTEAD: &[(&str, &str)] = &[
    (
        "`()`",
        "leave it out: what gives nothing has no value to write",
    ),
    (
        "a generic function of a Luau module",
        "name the type your game gives it: `fn first(list: [Item]) -> Item?`",
    ),
    (
        "Roblox's callback `*`",
        "set it in a Luau module of the `place/` folder, which `use \"@game/ServerScriptService/Chat\"` starts",
    ),
    (
        "a saved value struct",
        "save a plain struct with the same fields: write its `struct` without `value`",
    ),
    (
        "a saved field's old value read through a function",
        "`@was(old_name)` takes the old name alone: keep the old field, and set the new one from it as the player joins",
    ),
    (
        "a bound on a type parameter, *",
        "take what is asked of a `T` as a function: `fn total[T](items: [T], price: fn(T) -> int) -> int`",
    ),
    (
        "an attribute on a method",
        "write it before a function outside the struct, which takes the struct as a value",
    ),
    (
        "a word before a method's `fn`",
        "take it away: a method runs on the side that calls it, and any file that has the struct may call it",
    ),
    (
        "a method of a tag or entity struct",
        "write it outside, with what it is for as its first value: `fn dim(lamp: Lamp) { ... }`",
    ),
    (
        "a generic method",
        "write it outside the struct, with the struct as its first value: `fn pick[T](bag: Bag, items: [T]) -> T`",
    ),
    (
        "comparing a struct or enum with `<`",
        "compare a field: `a.price < b.price`, and `items.sort(|a, b| a.price < b.price)`",
    ),
    (
        "a default value for an event's parameter",
        "take it away, and give the value each time the event is sent",
    ),
    (
        "an event that takes any number of values",
        "give it a list: `fn scored(points: [int]) -> event`",
    ),
    (
        "* that takes any number of values",
        "take a list, `points: [int]`, and give it one: `[1, 2]`",
    ),
    (
        "a default value for a remote's parameter",
        "take it away, and give the value at each call; or let it be nil, `count: int?`, and write `count ?? 1` inside",
    ),
    (
        "a generic function that lasts `until`",
        "write it for the one type it is used with",
    ),
    (
        "`pub` before *",
        "take the `pub` away, and give other files a `pub fn` that does it",
    ),
    (
        "a game form or `@` option before a declaration",
        "take it away: language.md, \"Game forms\", has the words a declaration may have before it",
    ),
    (
        "a block on its own",
        "write its lines without the `{ }`, or in a function of their own",
    ),
    (
        "a name on this loop",
        "leave the loops from a function of their own, with `return`",
    ),
    (
        "a function inside a block",
        "write it at the top level, above what calls it",
    ),
    ("a generic * struct", "write one for each type it holds"),
    (
        "a trait on a * struct",
        "take the trait away, and write a function that takes one: `fn price(car: Car) -> int`",
    ),
    (
        "* inside a block",
        "write it at the top level, above this function",
    ),
    (
        "a generic type with children",
        "write one for each type it is used with",
    ),
    (
        "a pattern after `let`",
        "`let` takes a tuple apart, `let (a, b) = pair`, or a struct, `let Tile(x, y) = tile`; `if let` or `match` asks for a case",
    ),
    (
        "`var` without a value",
        "give it one to start with, or let it be nil: `var best: int? = nil`",
    ),
    (
        "this pattern inside *",
        "give that part a name, and take the name apart on the next line",
    ),
    (
        "a function held in a name",
        "a function value calls it: `let f = |n: int| double(n)`",
    ),
    (
        "`is` other than from one Roblox class to another",
        "`shape is .Flat` asks for a case, `x != nil` whether it is there, and `match` goes over an enum's cases",
    ),
    (
        "* other than from one Roblox class to another",
        "`as?` asks which class an Instance is: `found as? BasePart`; `match` goes over an enum's cases",
    ),
    (
        "a default value in a function inside a block",
        "write the function at the top level, or give the value at each call",
    ),
    (
        "this call followed by a block",
        "take the block away, or give the function its lines as a value: `each(3, || { ... })`",
    ),
    (
        "this pattern after `for`",
        "give the item a name, and ask inside: `for item in items { if item == 1 { ... } }`",
    ),
    (
        "a case after `for`",
        "give the item a name, and `match` it inside: `for step in steps { match step { ... } }`",
    ),
    (
        "writing a generic function's types at its call",
        "leave them out: the values given say them, or the name it goes to, `let best: int? = first([])`",
    ),
    (
        "this pattern after `if let`",
        "`if let` names what is there, `if let n = found`; whether it is one value is `if found == 3`",
    ),
    (
        "`as` between types that aren't a type of their own",
        "an int goes where a number is wanted as it is, `math.round(x)` makes a number whole, and `\"{x}\"` is any value's text",
    ),
    (
        "a named value in a call to a Rivet function",
        "a function value takes its values in order, without their names",
    ),
    (
        "testing a struct's fields with `match`",
        "ask with an `if`: `if coin.worth == 5 { ... } else { ... }`",
    ),
    (
        "an `if` on an arm that takes a tuple apart",
        "ask inside the arm: `Moved((x, y)) => if x > y { ... }`",
    ),
    (
        "a name that takes any value in a `match`",
        "what is left has the arm `_ => ...`, and the value keeps the name it had before the `match`",
    ),
    (
        "`nil` in a pattern",
        "ask for it first: `if let found = found { match found { ... } } else { ... }`",
    ),
    (
        "this pattern",
        "an arm has a case, a number, a string, a bool, or `_` for the rest; a tuple is taken apart before: `let (a, b) = pair`",
    ),
    ("names in a pattern with `|`", "write an arm for each case"),
    (
        "a case's values named inside another case's values",
        "name the inner value, and `match` that inside the arm: `Hit(what) => match what { ... }`",
    ),
    (
        "this pattern among a case's values",
        "name the value, and ask inside the arm: `Hit(damage) => if damage > 5 { ... }`",
    ),
    (
        "a case that holds values, among values that may be nil",
        "ask for the nil first: `if let step = step { match step { ... } }`",
    ),
    ("`|` between two cases, *", "write an arm for each case"),
    (
        "a trait with type parameters",
        "write a trait for each type it is used with",
    ),
    (
        "a trait's operator",
        "give it a name: `fn plus(self, other: Self) -> Self`",
    ),
    (
        "a default value in a trait's method",
        "take it away, and give the value at each call",
    ),
];

impl Checker<'_> {
    pub(super) fn planned(&mut self, span: Span, what: &str) {
        let d = Diagnostic::new(span, format!("{what} is planned, not built yet"));
        let now = INSTEAD.iter().find(|(form, _)| fits(form, what));
        self.diags.push(match now {
            Some((_, now)) => d.help(format!("until then: {now}")),
            None => d,
        });
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Each form the checker calls planned says what to write until it's built.
    #[test]
    fn each_says_what_to_write_today() {
        for source in [include_str!("../check.rs"), include_str!("traits.rs")] {
            for call in source.split("self.planned(").skip(1) {
                let Some((_, rest)) = call.split_once(',') else {
                    continue;
                };
                let rest = rest
                    .trim_start()
                    .trim_start_matches("&format!(")
                    .trim_start();
                let Some(what) = rest.strip_prefix('"').and_then(|r| r.split('"').next()) else {
                    continue;
                };
                let known = INSTEAD.iter().any(|(form, _)| fits(form, what));
                assert!(known, "`INSTEAD` has nothing for {what:?}");
            }
        }
    }
}

//! `rivet uses`, and what an editor lists for a case: every place that takes
//! it without its name. A list that misses one is worse than none, so what
//! the syntax tree gives (`editor/cases.rs`) is held against a second count,
//! made from the typed program, on every game.

use std::collections::BTreeSet;
use std::path::{Path, PathBuf};

use rivet::editor::analysis::{Analysis, analyze};
use rivet::editor::cases::Kind;
use rivet::names::Sym;
use rivet::source::SourceFile;
use rivet::typed::{BinOp, EnumId, Pattern, TExprKind};
use rivet::types::Ty;

fn read<T: Send>(file: SourceFile, f: impl FnOnce(&Analysis) -> T + Send) -> T {
    let api = file.api();
    rivet::deep(|| rivet::roblox::with(api.as_deref(), || f(&analyze(file, None))))
}

fn said(text: &str, name: &str) -> String {
    read(SourceFile::alone("main.rivet", text), |a| {
        rivet::uses::uses(a, name).unwrap_or_else(|e| e)
    })
}

/// The games and ports: each folder with a main.rivet.
fn games() -> Vec<PathBuf> {
    let mut out = Vec::new();
    for folder in ["../examples", "../ports"] {
        for d in std::fs::read_dir(folder).unwrap() {
            let d = d.unwrap().path();
            if d.join("main.rivet").is_file() {
                out.push(d);
            }
        }
    }
    out.sort();
    out
}

/// For one enum, by the typed program: where each `match` over it that ends
/// in `_` is, and each question about one of its cases: `==`, `is` or an
/// `if let`, which the checker makes a `match` that ends in `_`.
fn counted(a: &Analysis, e: EnumId) -> (BTreeSet<u32>, BTreeSet<u32>) {
    let p = &a.program;
    let mine = |at: u32| {
        let part = &a.file.parts[a.part_of(at)];
        part.root.is_empty() && !part.name.starts_with("rivet/")
    };
    let of_mine = |ty| {
        let own = p.types.strip_optional(ty);
        matches!(p.types.get(own), Ty::OwnEnum(i, _) if *i == e)
    };
    let (mut matches, mut tests) = (BTreeSet::new(), BTreeSet::new());
    for x in &p.exprs {
        if !mine(x.span.start) {
            continue;
        }
        match &x.kind {
            TExprKind::Match { scrutinee, arms } => {
                let s = p.expr(*scrutinee);
                let over = of_mine(s.ty);
                // One the checker made for a case among a case's values
                // stands where the pattern does.
                if over && s.span != x.span && arms.iter().any(|a| a.pats.contains(&Pattern::Any)) {
                    let at = x.span.start;
                    let text = &a.file.text[at as usize..];
                    match ["if let ", "while let "]
                        .iter()
                        .find(|w| text.starts_with(*w))
                    {
                        Some(w) => tests.insert(at + w.len() as u32 - 4),
                        None => matches.insert(at),
                    };
                }
            }
            TExprKind::IsCase(v, ..) => {
                if of_mine(p.expr(*v).ty) {
                    tests.insert(x.span.start);
                }
            }
            TExprKind::Binary(BinOp::Eq | BinOp::Ne, l, r) => {
                let case = |i| matches!(p.expr(i).kind, TExprKind::NewCase(i, ..) if i == e);
                if case(*l) != case(*r) && p.expr(*l).span != p.expr(*r).span {
                    tests.insert(x.span.start);
                }
            }
            _ => {}
        }
    }
    (matches, tests)
}

#[test]
fn every_game_lists_what_a_second_count_finds() {
    let (mut rests, mut tests) = (0, 0);
    let games = games();
    let found: Vec<(usize, usize, Vec<String>)> = std::thread::scope(|s| {
        let work = |part: Vec<&PathBuf>| part.into_iter().map(|g| compared(g)).collect::<Vec<_>>();
        let n = games.len().div_ceil(4);
        let all: Vec<_> = games
            .chunks(n)
            .map(|c| c.iter().collect())
            .map(|c| s.spawn(move || work(c)))
            .collect();
        all.into_iter().flat_map(|t| t.join().unwrap()).collect()
    });
    let mut wrong = Vec::new();
    for (r, t, w) in found {
        rests += r;
        tests += t;
        wrong.extend(w);
    }
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
    println!("{rests} `_` and {tests} tests in {} games", games.len());
    assert!(rests > 90 && tests > 45, "{rests} {tests}");
}

/// How many `_` and tests of one game both counts give, and where they
/// differ.
fn compared(game: &Path) -> (usize, usize, Vec<String>) {
    let file = rivet::project::load(game).unwrap();
    read(file, |a| {
        let mut wrong = Vec::new();
        let (mut rests, mut tests) = (0, 0);
        for e in 0..a.program.enums.len() as EnumId {
            let (matches, compared) = counted(a, e);
            let takers = a.takers(Sym::Enum(e));
            let mine: BTreeSet<u32> = takers
                .iter()
                .filter(|p| p.top)
                .flat_map(|p| p.tests.iter().map(|t| t.start))
                .collect();
            let of: BTreeSet<u32> = takers
                .iter()
                .filter(|p| p.kind == Kind::Rest && p.top)
                .map(|p| p.whole.start)
                .collect();
            rests += of.len();
            tests += mine.len();
            for (what, at) in matches
                .symmetric_difference(&of)
                .map(|a| ("`_`", a))
                .chain(compared.symmetric_difference(&mine).map(|a| ("test", a)))
            {
                let part = &a.file.parts[a.part_of(*at)].name;
                let line = a.file.line(*at);
                let name = &a.program.enums[e as usize].name;
                wrong.push(format!(
                    "{}/{part}:{line}: {what} of {name}",
                    game.display()
                ));
            }
        }
        (rests, tests, wrong)
    })
}

const GAME: &str = r#"enum Verb {
    Go
    Hold
    Back(steps: int)
}

enum Wish {
    Give(verb: Verb, loud: bool)
    Nothing
}

struct Order {
    verb: Verb
}

-- Names each case: the compiler says when one is added.
fn word(verb: Verb) -> string {
    match verb {
        Go => "go"
        Hold => "hold"
        Back(_) => "back"
    }
}

fn runs(verb: Verb, near: bool) -> int {
    match verb {
        Go if near => 1
        Hold => 2
        _ => 3
    }
}

fn loud(wish: Wish) -> int {
    match wish {
        Give(Go, _) => 1
        Give(verb: Hold, loud: _) => 2
        Give(_, _) => 3
        Nothing => 4
    }
}

fn quiet(wish: Wish) -> int {
    match wish {
        Give(Go, _) => 1
        _ => 0
    }
}

fn color(order: Order, near: bool) -> string {
    if order.verb is .Go {
        "blue"
    } else if near {
        "grey"
    } else {
        "red"
    }
}

fn stops(order: Order, near: bool) -> int {
    var n = 0

    if order.verb is not .Go {
        n += 1
    }

    if order.verb is .Go and near {
        n += 2
    }

    if order.verb is not .Go and near {
        n += 4
    }

    if order.verb is .Go or order.verb is .Hold {
        n += 8
    }

    n
}

fn waits(order: Order) -> bool {
    not (order.verb is .Go)
}

let calm = [Verb.Hold, Verb.Go]
let cost = [Verb.Hold: 1, Verb.Go: 2]
let first = [Verb.Go]
print("{word(.Go)} {runs(.Go, true)} {loud(.Give(.Go, true))} {quiet(.Nothing)}")
print("{color(Order(verb: .Go), true)} {stops(Order(verb: .Hold), true)} {waits(Order(verb: .Go))}")
print("{calm} {cost} {first} {Verb.Back(2)}")

fn steps(order: Order) -> int {
    if let Back(steps) = order.verb { steps } else { 0 }
}

fn shouts(wish: Wish) -> bool {
    if let Give(Go, loud) = wish {
        loud
    } else if let Give(Hold, loud) = wish {
        not loud
    } else {
        false
    }
}

fn walk(order: Order) {
    while let Back(steps) = order.verb {
        order.verb = if steps > 1 { .Back(steps - 1) } else { .Hold }
    }
}
"#;

/// The lines after a heading of what `rivet uses` prints, without columns.
fn under(said: &str, head: &str) -> Vec<String> {
    said.lines()
        .skip_while(|l| !l.starts_with(head))
        .skip(1)
        .take_while(|l| !l.is_empty())
        .map(|l| {
            let (at, text) = l.trim().split_once("  ").unwrap();
            let line = at.split(':').nth(1).unwrap();
            format!("{line} {}", text.trim())
        })
        .collect()
}

#[test]
fn a_new_case_is_followed_to_each_place_that_takes_it() {
    let out = said(GAME, "Verb");
    let mut all = vec![
        "29 `_` of `match verb`",
        "37 `_` of `match wish`",
        "45 `_` of `match wish`",
        "54 `else` of `if order.verb is .Go`",
        "62 the block of `if order.verb is not .Go`",
        "66 `if order.verb is .Go and near` is false for it, with no `else`",
        "70 `if order.verb is not .Go and near`, which doesn't name it",
        "74 `if order.verb is .Go or order.verb is .Hold` is false for it, with no `else`",
        "82 `not (order.verb is .Go)` is true for it",
        "93 `else` of `if let Back(steps) = order.verb`",
        "101 `else` of `if let Give(Hold, loud) = wish`",
        "107 `let Back(steps) = order.verb` is false for it",
    ];
    assert_eq!(
        under(&out, "A new case would be taken without a word at 12"),
        all,
        "{out}"
    );
    let lists = [
        "85 the list `[Verb.Hold, Verb.Go]`",
        "86 the map `[Verb.Hold: 1, Verb.Go: 2]`",
    ];
    assert_eq!(under(&out, "Lists and maps of some"), lists, "{out}");

    // `Back` is there: the same places but the two that take what it holds,
    // and those that name it.
    let out = said(GAME, "Verb.Back");
    let others: Vec<&str> = (all.iter().copied())
        .filter(|l| !l.contains("Back(steps)"))
        .collect();
    assert_eq!(under(&out, "Taken without its name at 10"), others, "{out}");
    assert_eq!(
        under(&out, "Named at 5 places"),
        [
            "21 Back(_) => \"back\"",
            "90 print(\"{calm} {cost} {first} {Verb.Back(2)}\")",
            "93 if let Back(steps) = order.verb { steps } else { 0 }",
            "107 while let Back(steps) = order.verb {",
            "108 order.verb = if steps > 1 { .Back(steps - 1) } else { .Hold }",
        ]
    );

    // `Hold` is named in one more `if`, an `else if let` and two `match`es.
    all.retain(|l| !["29", "37", "74", "10"].contains(&&l[..2]) || l.starts_with("107"));
    let out = said(GAME, "Verb.Hold");
    assert_eq!(under(&out, "Taken without its name at 8"), all, "{out}");

    // `Go` has an arm there, whose `if` may say no.
    let out = said(GAME, "Verb.Go");
    assert_eq!(
        under(&out, "Taken without its name at 3 places"),
        [
            "29 `_` of `match verb`, when no arm that names it does",
            "93 `else` of `if let Back(steps) = order.verb`",
            "107 `let Back(steps) = order.verb` is false for it",
        ],
        "{out}"
    );
}

#[test]
fn a_new_case_is_said_once_by_the_first_match_it_breaks() {
    let text = GAME
        .replace("    Hold\n    Back", "    Hold\n    Wait\n    Back")
        .replace(
            "fn quiet",
            "fn long(verb: Verb) -> int {\n    match verb {\n        Go | Hold => 1\n        Back(_) => 2\n    }\n}\n\nfn quiet",
        );
    let out = said(&text, "Verb.Wait");
    assert_eq!(
        under(&out, "Missed, an error"),
        [
            "19 no arm of `match verb`, which is an error",
            "44 no arm of `match verb`, which is an error"
        ],
        "{out}"
    );
    let errors = rivet::warnings(&SourceFile::alone("main.rivet", &text)).unwrap_err();
    let helps: Vec<&str> = errors.iter().map(|d| d.help.as_deref().unwrap()).collect();
    assert_eq!(
        helps,
        [
            "add `Wait => ...`, or `_ => ...` for the rest. 12 places take `Wait` without naming it, and `rivet uses Verb.Wait` lists them",
            "add `Wait => ...`, or `_ => ...` for the rest",
        ]
    );

    // A case some `match` has an arm for isn't new, and nothing is said.
    let text = text.replace(
        "        Go | Hold => 1\n",
        "        Go | Hold | Wait => 1\n",
    );
    let errors = rivet::warnings(&SourceFile::alone("main.rivet", &text)).unwrap_err();
    assert_eq!(errors.len(), 1);
    assert_eq!(
        errors[0].help.as_deref(),
        Some("add `Wait => ...`, or `_ => ...` for the rest")
    );
}

#[test]
fn other_names_and_wrong_ones() {
    let out = said(GAME, "Order.verb");
    assert!(
        out.starts_with("Order.verb: Verb, main.rivet:13:5\n\nNamed at 13 places:\n"),
        "{out}"
    );
    let out = said(GAME, "word");
    assert_eq!(under(&out, "Named at 1 place").len(), 1, "{out}");
    let out = said(GAME, "calm");
    assert_eq!(under(&out, "Named at 1 place").len(), 1, "{out}");
    assert_eq!(
        said(GAME, "Verb.Rest"),
        "`Verb` has no case `Rest`, only Go, Hold, Back. `rivet uses Verb` lists what would take a new one"
    );
    assert!(said(GAME, "wrod").starts_with("the game makes no `wrod`"));
}

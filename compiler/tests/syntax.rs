//! How Rivet text is read, checked three ways (plan.md, step 3):
//!
//! - The grammar, compiler/grammar/rivet.y, builds in bison with no conflict,
//!   so it has no ambiguity.
//! - Bison's recognizer and the compiler's parser accept exactly the same
//!   programs: every file we have, every language.md sample, every generated
//!   nesting program, and every program one token away from one of those.
//! - Every form inside every other, printed and read back, gives the same
//!   tree.
//!
//! The grammar test takes minutes on every core, so `cargo test` leaves it out:
//! `cargo test --test syntax -- --ignored` runs it, which a change to the
//! grammar, the lexer or the parser needs. It wants bison 3.8 and a C compiler
//! on the path. `.github/workflows/grammar.yml` runs it for such a change, and
//! once a day.

use std::io::Write as _;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::atomic::{AtomicUsize, Ordering};

use rivet::source::Span;
use rivet::syntax::lexer::{Tok, Token, lex};
use rivet::syntax::parser::parse_tokens;
use rivet::syntax::print::print;
use rivet::syntax::{parse, tree::Tree};

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

/// A program to read, and whether it must read without an error.
struct Program {
    label: String,
    text: String,
    must_parse: bool,
}

fn files(dir: &str, must_parse: bool) -> Vec<Program> {
    let mut paths: Vec<PathBuf> = std::fs::read_dir(repo().join(dir))
        .unwrap()
        .map(|e| e.unwrap().path())
        .filter(|p| p.extension().is_some_and(|e| e == "rivet"))
        .collect();
    paths.sort();
    paths
        .into_iter()
        .map(|p| Program {
            label: p.strip_prefix(repo()).unwrap().display().to_string(),
            text: std::fs::read_to_string(&p).unwrap(),
            must_parse,
        })
        .collect()
}

/// Every ```rivet block in language.md, built and planned.
fn language_md() -> Vec<Program> {
    let sheet = std::fs::read_to_string(repo().join("language.md")).unwrap();
    let mut out = Vec::new();
    let mut block: Option<(usize, String)> = None;
    for (i, line) in sheet.lines().enumerate() {
        match &mut block {
            None if line == "```rivet" => block = Some((i + 2, String::new())),
            Some((start, text)) if line == "```" => {
                out.push(Program {
                    label: format!("language.md:{start}"),
                    text: std::mem::take(text),
                    must_parse: true,
                });
                block = None;
            }
            Some((_, text)) => {
                text.push_str(line);
                text.push('\n');
            }
            None => {}
        }
    }
    assert!(out.len() > 10, "language.md has its samples");
    out
}

fn corpus() -> Vec<Program> {
    let mut all = Vec::new();
    all.extend(files("tests/cases", false));
    for e in std::fs::read_dir(repo().join("examples")).unwrap() {
        let dir = e.unwrap().path();
        if !dir.is_dir() {
            continue;
        }
        all.extend(files(
            dir.strip_prefix(repo()).unwrap().to_str().unwrap(),
            true,
        ));
    }
    all.extend(files("syntax-map/real", true));
    all.extend(language_md());
    all
}

// ---- Generated nesting ----

/// Every expression form, each alone.
const EXPRS: &[&str] = &[
    "1",
    "2.5",
    "\"text\"",
    "\"a {b} c\"",
    "\"\"\"\n    two\n    lines\n    \"\"\"",
    "true",
    "nil",
    "x",
    "self",
    "()",
    "(a, b)",
    "[]",
    "[a, b]",
    "[:]",
    "[\"k\": v]",
    ".Walking",
    "if a { b } else { c }",
    "if a { b }",
    "if let x = a { b } else if c { d } else { e }",
    "match a { 1 => b, _ if c => d }",
    "match a {}",
    "|x| x",
    "|| x",
    "|x: int, y| -> int { x }",
    "|a| { a }",
    "return",
    "return a",
    "break",
    "continue",
    "a ?? b",
    "a ?? return",
    "a or b",
    "a and b",
    "not a",
    "a == b",
    "a != b",
    "a < b",
    "a <= b",
    "a > b",
    "a >= b",
    "a is T",
    "a..b",
    "a + b",
    "a - b",
    "a * b",
    "a / b",
    "a // b",
    "a % b",
    "a as T",
    "a as? T",
    "-a",
    "await a",
    "try a",
    "catch a",
    "a ^ b",
    "f(a, k: b)",
    "f()",
    "a[b]",
    "a[b, c]",
    "a.b",
    "a?.b",
    "a!",
];

/// Every place an expression can go, with `HOLE` for the hole. Each is a
/// whole program; the hole is filled with `(form)`.
const EXPR_PLACES: &[&str] = &[
    "HOLE",
    "HOLE + b",
    "a + HOLE",
    "HOLE - b",
    "a - HOLE",
    "HOLE * b",
    "a * HOLE",
    "HOLE ?? b",
    "a ?? HOLE",
    "a ?? return HOLE",
    "HOLE or b",
    "a or HOLE",
    "HOLE and b",
    "a and HOLE",
    "not HOLE",
    "HOLE == b",
    "a == HOLE",
    "HOLE < b",
    "HOLE is T",
    "HOLE..b",
    "a..HOLE",
    "HOLE as T",
    "HOLE as? T",
    "-HOLE",
    "await HOLE",
    "try HOLE",
    "catch HOLE",
    "HOLE ^ b",
    "a ^ HOLE",
    "f(HOLE)",
    "f(k: HOLE)",
    "HOLE(a)",
    "HOLE[a]",
    "a[HOLE]",
    "HOLE.b",
    "HOLE?.b",
    "HOLE!",
    "(HOLE, b)",
    "[HOLE]",
    "[HOLE: b]",
    "[a: HOLE]",
    "\"x {HOLE} y\"",
    "if HOLE { b }",
    "if a { HOLE } else { c }",
    "if a { b } else { HOLE }",
    "if let x = HOLE { b }",
    "match HOLE { _ => b }",
    "match a { _ if HOLE => b }",
    "match a { _ => HOLE }",
    "|x| HOLE",
    "|x| { HOLE }",
    "return HOLE",
    "let x = HOLE",
    "let x: int = HOLE",
    "let x = HOLE { f() }",
    "var x = HOLE",
    "HOLE = 1",
    "a = HOLE",
    "HOLE += 1",
    "a.b -= HOLE",
    "HOLE { f() }",
    "HOLE |x| { f(x) }",
    "on HOLE { f() }",
    "on HOLE |p| { f(p) }",
    "while HOLE { f() }",
    "while let x = HOLE { f(x) }",
    "for x in HOLE { f(x) }",
    "fn f(x: int = HOLE) { }",
    "fn f() -> int { HOLE }",
    "struct S { x: int = HOLE }",
    "@limit(HOLE) server fn f() { }",
];

/// Every statement form, each alone.
const STMTS: &[&str] = &[
    "let x = 1",
    "let (a, b) = pair",
    "var y: int",
    "var y = 0",
    "x = 1",
    "x.y += 1",
    "f(1)",
    "after(5) { f() }",
    "every_frame |dt| { f(dt) }",
    "on s |p| { f(p) }",
    "while a { break }",
    "for (k, v) in m { continue }",
    "loop { break }",
    "{ f() }",
    "fn g[T: Thing](t: T) -> T? { t }",
    "struct P: BasePart { x: int, fn m(self) { } }",
    "enum E { A, B(x: int), C(int, string) }",
    "trait T { fn f(self) -> int }",
    "impl T for P { fn f(self) -> int { 1 } }",
    "impl P { fn g(self) { } }",
    "type A[T] = [T: int]",
    "use a.b",
    "use a.b as c",
    "use a.{X, Y}",
    "use \"@game/Packages/Trove\" as Trove",
    "@native fn h() { }",
    "@version(2) saved struct S { coins: int = 0 }",
    "server remote fn buy(p: Player, item: string) { }",
    "client let panel = Frame(Name: \"P\") { TextLabel(Text: \"x\") }",
    "let x: Frame = f() { g() }",
    "return 1",
    ".Walking",
    "if a { b }",
    "match a { Walking => f() }",
];

/// Every place a statement can go.
const STMT_PLACES: &[&str] = &[
    "HOLE",
    "f()\nS\ng()",
    "fn f() { HOLE }",
    "if a { HOLE }",
    "if a { } else { HOLE }",
    "while a { HOLE }",
    "for x in a { HOLE }",
    "loop { HOLE }",
    "{ HOLE }",
    "on s { HOLE }",
    "after(1) { HOLE }",
    "let f = |x| { HOLE }",
    "match a { _ => { HOLE } }",
    "struct P { fn m() { HOLE } }",
    "enum E { A, fn m() { HOLE } }",
    "impl T for P { fn m() { HOLE } }",
    "trait T { fn m() { HOLE } }",
    "print(\"{ |x| { HOLE } }\")",
];

const TYPES: &[&str] = &[
    "int",
    "a.B",
    "Set[int]",
    "[int]",
    "[string: int]",
    "()",
    "(int, string)",
    "fn(int) -> int",
    "fn()",
    "int?",
    "(fn() -> int)?",
    "[int]?",
];

const TYPE_PLACES: &[&str] = &[
    "let x: HOLE = 1",
    "let x: [HOLE] = 1",
    "let x: [HOLE: int] = 1",
    "let x: [int: HOLE] = 1",
    "let x: Set[HOLE, int] = 1",
    "let x: (HOLE, int) = 1",
    "let x: fn(HOLE) -> int = 1",
    "let x: fn(int) -> HOLE = 1",
    "let x: HOLE? = 1",
    "fn f(a: HOLE) -> HOLE { }",
    "a as HOLE",
    "a is HOLE",
    "struct S[T: HOLE] { x: HOLE }",
];

const PATS: &[&str] = &[
    "x",
    "_",
    "Walking",
    "Walking(a)",
    "Goal.Walking",
    "Goal.Hit(a, b)",
    "(a, b)",
    "n is number",
    "1",
    "-1",
    "\"s\"",
    "true",
    "nil",
    "1..9",
];

const PAT_PLACES: &[&str] = &[
    "match v { HOLE => 1 }",
    "match v { HOLE | 2 => 1 }",
    "match v { Hit(HOLE) => 1 }",
    "match v { G.Hit(HOLE, b) => 1 }",
    "match v { (HOLE, b) => 1 }",
    "let HOLE = v",
    "for HOLE in v { }",
    "if let HOLE = v { }",
];

fn nesting() -> Vec<Program> {
    let mut out = Vec::new();
    let mut add = |places: &[&str], forms: &[&str], paren: bool| {
        for place in places {
            for form in forms {
                let fill = if paren {
                    format!("({form})")
                } else {
                    form.to_string()
                };
                out.push(Program {
                    label: format!("nesting: {place:?} with {form:?}"),
                    text: place.replace("HOLE", &fill) + "\n",
                    must_parse: true,
                });
            }
        }
    };
    add(EXPR_PLACES, EXPRS, true);
    add(STMT_PLACES, STMTS, false);
    add(TYPE_PLACES, TYPES, true);
    add(PAT_PLACES, PATS, false);
    out
}

/// Every form alone parses, so a hole that fails is the place's fault.
#[test]
fn every_form_reads_alone() {
    for form in EXPRS.iter().chain(STMTS) {
        if let Err(d) = parse(form) {
            panic!("{form:?}: {}", d.message);
        }
    }
}

// ---- Printing and reading back ----

fn round_trip(label: &str, tree: &Tree) {
    let printed = print(tree);
    let again = parse(&printed).unwrap_or_else(|d| {
        panic!(
            "{label}: the printed text does not read back: {}\n{printed}",
            d.message
        )
    });
    assert_eq!(
        tree.sexp(),
        again.sexp(),
        "{label}: the printed text reads back as another tree:\n{printed}"
    );
    assert_eq!(
        printed,
        print(&again),
        "{label}: printing is not stable:\n{printed}"
    );
}

#[test]
fn every_form_inside_every_other_prints_and_reads_back() {
    let programs = nesting();
    for p in &programs {
        let tree =
            parse(&p.text).unwrap_or_else(|d| panic!("{}: {}\n{}", p.label, d.message, p.text));
        round_trip(&p.label, &tree);
    }
    assert!(programs.len() > 4000, "{} programs", programs.len());
}

#[test]
fn every_file_and_sample_prints_and_reads_back() {
    for p in corpus() {
        match parse(&p.text) {
            Ok(tree) => round_trip(&p.label, &tree),
            Err(d) if p.must_parse => panic!("{}: {}", p.label, d.message),
            Err(_) => {}
        }
    }
}

// ---- The grammar ----

/// Builds the recognizer from rivet.y, failing on any conflict or warning.
fn recognizer() -> PathBuf {
    let dir = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("grammar");
    std::fs::create_dir_all(&dir).unwrap();
    let c = dir.join("rivet.tab.c");
    let bin = dir.join("rivet-recognize");
    let out = Command::new("bison")
        .args(["-Wall", "-Werror", "-o"])
        .arg(&c)
        .arg(repo().join("compiler/grammar/rivet.y"))
        .output()
        .expect("the grammar test needs bison 3.8 on the path (apt-get install bison)");
    assert!(
        out.status.success() && out.stderr.is_empty(),
        "bison finds a problem in rivet.y:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let out = Command::new("cc")
        .args(["-O1", "-o"])
        .arg(&bin)
        .arg(&c)
        .output()
        .expect("the grammar test needs a C compiler, `cc`, on the path");
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    bin
}

/// Runs the recognizer on many token lists at once. For each: `None` if it
/// accepts, else the index of the token it stops at.
fn recognize(bin: &Path, programs: &[Vec<Token>]) -> Vec<Option<usize>> {
    let mut input = String::new();
    for toks in programs {
        for t in toks {
            input.push_str(t.tok.grammar_name());
            input.push('\n');
        }
    }
    let mut child = Command::new(bin)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .unwrap();
    let mut stdin = child.stdin.take().unwrap();
    let writer = std::thread::spawn(move || stdin.write_all(input.as_bytes()).unwrap());
    let out = child.wait_with_output().unwrap();
    writer.join().unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let verdicts: Vec<Option<usize>> = String::from_utf8(out.stdout)
        .unwrap()
        .lines()
        .zip(programs)
        .map(|(line, toks)| {
            let rest = line.strip_prefix("reject token ")?;
            if rest.contains("unexpected end of file") {
                return Some(toks.len() - 1);
            }
            let read: usize = rest.split(':').next().unwrap().parse().unwrap();
            Some(read - 1)
        })
        .collect();
    assert_eq!(verdicts.len(), programs.len());
    verdicts
}

/// The token lists one step from `toks`: each token dropped, doubled, swapped
/// with the next, or with a line break before it.
fn neighbours(toks: &[Token]) -> impl Iterator<Item = Vec<Token>> + '_ {
    // Made one at a time as they are read: held all at once, a file of
    // 5,000 tokens is 20,000 lists of 5,000, past 10 GB.
    let n = toks.len() - 1; // the last is Eof, kept
    (0..n).flat_map(move |i| {
        (0..4).filter_map(move |change| {
            let mut v = toks.to_vec();
            match change {
                0 => {
                    v.remove(i);
                }
                1 => v.insert(i, toks[i].clone()),
                2 if i + 1 < n => v.swap(i, i + 1),
                3 if toks[i].tok != Tok::Newline => v.insert(
                    i,
                    Token {
                        tok: Tok::Newline,
                        span: toks[i].span,
                    },
                ),
                _ => return None,
            }
            Some(v)
        })
    })
}

/// The grammar has no ambiguity, and the parser reads exactly its language:
/// on every program, and every program one token away, the two accept the
/// same ones and stop at the same token on the rest.
#[test]
#[ignore = "minutes long: for a change to the grammar or the parser, with -- --ignored"]
fn grammar_has_no_conflict_and_agrees_with_the_parser() {
    let bin = recognizer();
    let mut programs = corpus();
    // The limits cases repeat one line hundreds of times, to pass Luau's
    // limits: their lists one token away would add a fifth to this test's
    // time, and no form the other files lack.
    programs.retain(|p| !p.label.contains("tests/cases/limits-"));
    // A program's lists one token away grow with the square of its length: a
    // 2,800-line file took 45 minutes and all a runner's memory. A long one is
    // read in pieces of whole top-level parts, each a program of its own.
    programs = programs.into_iter().flat_map(pieces).collect();
    programs.extend(nesting());
    // Every core takes the next program, longest first, and reads it with a
    // recognizer of its own: on one core this took three minutes.
    programs.sort_by_key(|p| std::cmp::Reverse(p.text.len()));
    // CI shares the programs out among jobs too: RIVET_GRAMMAR_SHARD=2/3
    // reads the second of every three. Unset, every program is read.
    if let Ok(shard) = std::env::var("RIVET_GRAMMAR_SHARD") {
        let (k, n) = shard
            .split_once('/')
            .and_then(|(k, n)| Some((k.parse::<usize>().ok()?, n.parse::<usize>().ok()?)))
            .filter(|&(k, n)| k >= 1 && k <= n)
            .expect("RIVET_GRAMMAR_SHARD is k/n, such as 2/3");
        programs = programs
            .into_iter()
            .enumerate()
            .filter(|(i, _)| i % n == k - 1)
            .map(|(_, p)| p)
            .collect();
    }
    let next = AtomicUsize::new(0);
    let cores = std::thread::available_parallelism().map_or(1, |n| n.get());
    let (wrong, total) = std::thread::scope(|s| {
        let shares: Vec<_> = (0..cores)
            .map(|_| s.spawn(|| agree(&bin, &programs, &next)))
            .collect();
        let mut wrong = Vec::new();
        let mut total = 0;
        for share in shares {
            let (w, t) = share.join().unwrap();
            wrong.extend(w);
            total += t;
        }
        (wrong, total)
    });
    assert!(
        wrong.is_empty(),
        "{} of {} token lists read differently:\n{}",
        wrong.len(),
        total,
        wrong
            .iter()
            .take(20)
            .cloned()
            .collect::<Vec<_>>()
            .join("\n")
    );
}

/// A program over `LONG` lines, cut before a part that starts a line after a
/// blank one, into pieces of at most about `LONG` lines; a shorter one whole.
fn pieces(p: Program) -> Vec<Program> {
    const LONG: usize = 400;
    let lines: Vec<&str> = p.text.lines().collect();
    if lines.len() <= LONG {
        return vec![p];
    }
    let starts_part = |i: usize| {
        i > 0
            && lines[i - 1].is_empty()
            && lines[i]
                .chars()
                .next()
                .is_some_and(|c| !c.is_whitespace() && !"}])".contains(c))
    };
    let mut out = Vec::new();
    let mut from = 0;
    for i in 1..=lines.len() {
        if i == lines.len()
            || (i - from >= LONG / 2 && starts_part(i) && {
                // The next part's end, to keep a piece under LONG when it can.
                let next = (i + 1..lines.len())
                    .find(|&j| starts_part(j))
                    .unwrap_or(lines.len());
                next - from > LONG
            })
        {
            out.push(Program {
                label: format!("{}:{}", p.label, from + 1),
                text: lines[from..i].join("\n") + "\n",
                must_parse: p.must_parse,
            });
            from = i;
        }
    }
    out
}

/// Reads each program and every program one token away with both the
/// recognizer and the parser: what they disagree on, and how many lists.
fn agree(bin: &Path, programs: &[Program], next: &AtomicUsize) -> (Vec<String>, usize) {
    // The lists one token away grow with the square of a program's length,
    // so they are read a batch at a time, never all held at once.
    const BATCH: usize = 500_000; // tokens
    let mut held = 0;
    let mut wrong = Vec::new();
    let mut total = 0;
    let mut lists = Vec::new();
    let mut labels = Vec::new();
    let mut check = |lists: &mut Vec<Vec<Token>>, labels: &mut Vec<(&Program, usize)>| {
        let bison = recognize(bin, lists);
        for ((p, i), (toks, theirs)) in labels.iter().zip(lists.drain(..).zip(bison)) {
            let names: Vec<&str> = toks.iter().map(|t| t.tok.grammar_name()).collect();
            let ours = parse_tokens(toks)
                .err()
                .map(|d| (d.span.start / 2) as usize);
            if ours != theirs {
                let say = |v: Option<usize>| match v {
                    None => "accepts".to_string(),
                    Some(n) => format!("stops at token {n}"),
                };
                wrong.push(format!(
                    "{} (change {i}): the parser {} and bison {}:\n  {}",
                    p.label,
                    say(ours),
                    say(theirs),
                    names.join(" ")
                ));
            }
        }
        labels.clear();
    };
    while let Some(p) = programs.get(next.fetch_add(1, Ordering::Relaxed)) {
        let Ok(toks) = lex(&p.text) else { continue };
        for (i, mut v) in std::iter::once(toks.clone())
            .chain(neighbours(&toks))
            .enumerate()
        {
            // Each token's place says its index, so an error names the token.
            for (n, t) in v.iter_mut().enumerate() {
                let n = n as u32 * 2;
                t.span = Span {
                    start: n,
                    end: n + 1,
                };
            }
            held += v.len();
            labels.push((p, i));
            lists.push(v);
            total += 1;
            if held >= BATCH {
                check(&mut lists, &mut labels);
                held = 0;
            }
        }
    }
    if !lists.is_empty() {
        check(&mut lists, &mut labels);
    }
    (wrong, total)
}

/// Windows' editors and git end a line with `\r\n`. A string over several lines holds the same text all the same: a map
/// drawn in one had a `\r` at the end of each row, and a game its walls in the wrong place.
#[test]
fn a_file_from_windows_reads_the_same() {
    let text = "let map = \"\"\"\n    ##.\n\n    #{1 + 1}#\n    ...\n    \"\"\"\n\nprint(map)\n";
    let toks = |text: &str| -> Vec<Tok> { lex(text).unwrap().into_iter().map(|t| t.tok).collect() };
    let read = toks(text);
    assert!(read.contains(&Tok::StrStart("##.\n\n#".into())));
    assert_eq!(read, toks(&text.replace('\n', "\r\n")));
}

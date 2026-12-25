//! Who takes a case of an enum without a word: each `_` of a `match`, each
//! `else` after a test for another case, and each list or map that names
//! other cases. A `match` with an arm for every case says when one is added,
//! and these don't, so hovering a case, "find references" and `rivet uses`
//! list them.
//!
//! Read from the syntax tree, where each `_` and `else` has its place, and
//! from what the checker says each case's name is. A case not there yet is
//! `None`: what would take one added now.

use crate::fast::{HashMap, HashSet};

use super::analysis::Analysis;
use super::sent::Link;
use crate::diag::{Diagnostic, Fix};
use crate::names::{Names, Recv, Sym};
use crate::source::{SourceFile, Span};
use crate::syntax::tree::PrefixOp;
use crate::syntax::tree::{
    Arm, BinOp, Cond, Else, ExprId, ExprKind, PatId, PatKind, StmtKind, Tree,
};
use crate::typed::{EnumId, Program};

/// How many places a hover lists before it only counts the rest.
const SHOWN: usize = 8;

/// Ends what `Cases::tests` calls a value that a case holds.
const INSIDE: &str = " inside";

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Kind {
    /// A `match` with neither an arm for the case nor a `_`: an error.
    Missed,
    /// `_ => ...`, or `Err(why) => ...`, in a `match` that names others.
    Rest,
    /// A test for another case, and the `else` or the block it leads to.
    Test,
    /// A list or a map's keys that name others.
    Among,
}

/// A place that takes a case without naming it.
#[derive(Clone, Debug)]
pub struct Place {
    pub at: Span,
    pub kind: Kind,
    /// What takes it there, in words: "`_` of `match task.order`".
    pub said: String,
    /// The whole `match`, list or `if` it is in.
    pub whole: Span,
    /// For `Kind::Rest`, whether it takes what the `match` goes over, and
    /// not a value that one of its cases holds.
    pub top: bool,
    /// The tests it was read from, `verb == .Go`, for `Kind::Test`. That of
    /// an `if let` is from its `let` on.
    pub tests: Vec<Span>,
}

/// A program, with what each case's name in it means.
pub struct Cases<'a> {
    tree: &'a Tree,
    program: &'a Program,
    file: &'a SourceFile,
    /// The enum and the case named at a byte.
    named: HashMap<u32, (EnumId, u32)>,
    /// The `and`, `or` or `not` each value is part of.
    part_of: HashMap<ExprId, ExprId>,
    /// The `if` each test is of, and the `if` each `else if` belongs to.
    test_of: HashMap<ExprId, ExprId>,
    else_of: HashMap<ExprId, ExprId>,
    /// The pattern each value of an `if let` or `while let` is asked for.
    let_of: HashMap<ExprId, PatId>,
}

/// A question about one case: `order.verb == .Go`, `man.doing is .Down`, or
/// the pattern of `if let Down(ends) = man.doing`, whose `id` is the value's.
struct Test {
    id: ExprId,
    /// The case.
    case: u32,
    /// `==` or `is`, not `!=` or `is not`.
    equal: bool,
}

/// A pattern of a `match` at one place among the values, and whether an `if`
/// of its arm may still say no.
type Spot = (PatId, bool);

impl<'a> Cases<'a> {
    pub fn new(tree: &'a Tree, program: &'a Program, names: &Names, file: &'a SourceFile) -> Self {
        let mut named = HashMap::default();
        for &(span, recv) in &names.members {
            if let Recv::OwnEnum(e) = recv
                && let Some(text) = file.text.get(span.start as usize..span.end as usize)
                && let Some(c) = program.enums[e as usize]
                    .cases
                    .iter()
                    .position(|c| c.name == text)
            {
                named.insert(span.start, (e, c as u32));
            }
        }
        let mut c = Cases {
            tree,
            program,
            file,
            named,
            part_of: HashMap::default(),
            test_of: HashMap::default(),
            else_of: HashMap::default(),
            let_of: HashMap::default(),
        };
        for s in &tree.stmts {
            if let StmtKind::While(Cond::Let(pat, value), _) = &s.kind {
                c.let_of.insert(*value, *pat);
            }
        }
        for (id, e) in (0..).zip(&tree.exprs) {
            match &e.kind {
                ExprKind::Binary(BinOp::And | BinOp::Or, a, b) => {
                    c.part_of.insert(*a, id);
                    c.part_of.insert(*b, id);
                }
                ExprKind::Prefix(PrefixOp::Not, a) => {
                    c.part_of.insert(*a, id);
                }
                ExprKind::If { cond, els, .. } => {
                    match cond {
                        Cond::Expr(t) => {
                            c.test_of.insert(*t, id);
                        }
                        Cond::Let(pat, value) => {
                            c.test_of.insert(*value, id);
                            c.let_of.insert(*value, *pat);
                        }
                    }
                    if let Some(Else::If(next)) = els {
                        c.else_of.insert(*next, id);
                    }
                }
                _ => {}
            }
        }
        c
    }

    /// Each place in the game's own files that takes case `case` of enum `e`
    /// without naming it, in order.
    pub fn takers(&self, e: EnumId, case: Option<u32>) -> Vec<Place> {
        let mut out = Vec::new();
        for x in &self.tree.exprs {
            match &x.kind {
                ExprKind::Match { scrutinee, arms } => {
                    let head = format!("match {}", self.short(self.span(*scrutinee), 50));
                    self.arms(&top(arms), &[], e, case, x.span, &head, true, &mut out);
                }
                ExprKind::List(items) => self.among(items, "list", e, case, x.span, &mut out),
                ExprKind::Map(items) => {
                    let keys: Vec<ExprId> = items.iter().map(|(k, _)| *k).collect();
                    self.among(&keys, "map", e, case, x.span, &mut out);
                }
                _ => {}
            }
        }
        self.tests(e, case, &mut out);
        out.retain(|p| {
            let part = &self.file.parts[self.file.part_at(p.at.start)];
            part.root.is_empty() && !crate::framework::owns(&part.name)
        });
        out.sort_by_key(|p| (p.at.start, p.kind));
        // Two values asked in one `if` lead to one place.
        out.dedup_by(|b, a| {
            let same = (b.at.start, b.kind) == (a.at.start, a.kind);
            if same {
                a.tests.append(&mut b.tests);
            }
            same
        });
        out
    }

    fn span(&self, e: ExprId) -> Span {
        self.tree.expr(e).span
    }

    /// Where a test is written: for the value of an `if let`, from its `let`
    /// on.
    fn asked_at(&self, e: ExprId) -> Span {
        let at = self.span(e);
        let word = self.let_of.get(&e).and_then(|p| self.tree.lets.get(p));
        word.map_or(at, |w| w.to(at))
    }

    /// Code on one line, cut to `most` characters.
    fn short(&self, span: Span, most: usize) -> String {
        let text = &self.file.text[span.start as usize..span.end as usize];
        let line = text.split_whitespace().collect::<Vec<_>>().join(" ");
        if line.chars().count() <= most {
            return line;
        }
        let cut: String = line.chars().take(most - 3).collect();
        format!("{}...", cut.trim_end())
    }

    // ---- `match` ----

    /// The name of the case a pattern is, `Ok` and `Err` among them, where
    /// that name is, and the patterns of its values. `None` for `_`, a name
    /// that takes any value, and what is no case.
    fn case_pat(&self, p: PatId) -> Option<(&'a str, u32, &'a [PatId])> {
        let pat = self.tree.pat(p);
        match &pat.kind {
            PatKind::Name(n) => (self.named.contains_key(&pat.span.start)
                || n == "Ok"
                || n == "Err")
                .then_some((n.as_str(), pat.span.start, &[][..])),
            PatKind::Case { path, args } => {
                let last = path.last()?;
                let args = args.as_deref().unwrap_or(&[]);
                Some((last.text.as_str(), last.span.start, args))
            }
            _ => None,
        }
    }

    /// What takes the case among the patterns at one place of a `match`, and
    /// among their values. `outer` holds the patterns around them that take
    /// what these leave.
    #[allow(clippy::too_many_arguments)]
    fn arms(
        &self,
        here: &[Spot],
        outer: &[Spot],
        e: EnumId,
        case: Option<u32>,
        whole: Span,
        head: &str,
        top: bool,
        out: &mut Vec<Place>,
    ) {
        let rest: Vec<Spot> = here
            .iter()
            .filter(|(p, _)| self.case_pat(*p).is_none())
            .copied()
            .collect();
        // Those that take what is left: up to the first with no `if`.
        let mut left: Vec<Spot> = Vec::new();
        for &r in rest.iter().chain(outer) {
            left.push(r);
            if !r.1 {
                break;
            }
        }
        let cases: Vec<(&str, u32, &[PatId], bool)> = here
            .iter()
            .filter_map(|&(p, g)| self.case_pat(p).map(|(n, at, args)| (n, at, args, g)))
            .collect();
        let of = cases.iter().find_map(|c| self.named.get(&c.1).map(|n| n.0));
        if of == Some(e) {
            let mine: Vec<bool> = cases
                .iter()
                .filter(|c| self.named.get(&c.1).map(|n| Some(n.1)) == Some(case) && case.is_some())
                // An arm that names a case among its values takes only that.
                .map(|c| c.3 || c.2.iter().any(|&a| self.narrows(a)))
                .collect();
            let sure = mine.contains(&false);
            if !sure {
                let when = if mine.is_empty() {
                    ""
                } else {
                    ", when no arm that names it does"
                };
                for &(p, _) in &left {
                    let pat = self.tree.pat(p);
                    let by = self.short(pat.span, 30);
                    out.push(Place {
                        at: pat.span,
                        kind: Kind::Rest,
                        said: format!("`{by}` of `{head}`{when}"),
                        whole,
                        top,
                        tests: Vec::new(),
                    });
                }
                if mine.is_empty() && case.is_some() && left.iter().all(|r| r.1) {
                    out.push(Place {
                        at: whole,
                        kind: Kind::Missed,
                        said: format!("no arm of `{head}`, which is an error"),
                        whole,
                        top,
                        tests: Vec::new(),
                    });
                }
            }
        }
        // The values of each case, value by value.
        let mut seen = HashSet::default();
        for &(name, at, ..) in &cases {
            if !seen.insert(name) {
                continue;
            }
            let mut values: Vec<Vec<Spot>> = Vec::new();
            for (_, _, args, guard) in cases.iter().filter(|c| c.0 == name) {
                for (i, &arg) in args.iter().enumerate() {
                    let (i, a) = match &self.tree.pat(arg).kind {
                        PatKind::Named(n, p) => (self.value_at(at, &n.text), *p),
                        _ => (i, arg),
                    };
                    if values.len() <= i {
                        values.resize(i + 1, Vec::new());
                    }
                    // A case named in another value may still say no.
                    let more = args.iter().any(|&b| b != arg && self.narrows(b));
                    values[i].push((a, *guard || more));
                }
            }
            // `Err => ...` alone takes every value too.
            let bare = here.iter().filter(|(p, _)| {
                self.case_pat(*p)
                    .is_some_and(|(n, _, args)| n == name && args.is_empty())
            });
            let around: Vec<Spot> = bare.chain(&left).copied().collect();
            for v in &values {
                self.arms(v, &around, e, case, whole, head, false, out);
            }
        }
    }

    /// Which of a case's values has this name; `at` is the case's name.
    fn value_at(&self, at: u32, name: &str) -> usize {
        let Some(&(e, c)) = self.named.get(&at) else {
            return 0;
        };
        let fields = &self.program.enums[e as usize].cases[c as usize].fields;
        fields.iter().position(|(f, _)| f == name).unwrap_or(0)
    }

    /// Whether a pattern among a case's values takes only some of them.
    fn narrows(&self, p: PatId) -> bool {
        match &self.tree.pat(p).kind {
            PatKind::Named(_, q) => self.narrows(*q),
            PatKind::Name(_) => self.case_pat(p).is_some(),
            PatKind::Case { .. } => self
                .case_pat(p)
                .is_some_and(|c| self.named.contains_key(&c.1)),
            _ => false,
        }
    }

    // ---- `==`, `is` and `if let` ----

    /// The case a value written out is: `.Go`, `Verb.Go`, `.Put(sign)`.
    fn case_expr(&self, e: ExprId) -> Option<(EnumId, u32)> {
        match &self.tree.expr(e).kind {
            ExprKind::Case(n) | ExprKind::Field(_, n) => self.named.get(&n.span.start).copied(),
            ExprKind::Call(f, _) => self.case_expr(*f),
            _ => None,
        }
    }

    fn tests(&self, e: EnumId, case: Option<u32>, out: &mut Vec<Place>) {
        // The tests of one value within one line of `if`s, or one `and` and
        // `or`: together they say what happens to a case none of them names.
        let mut asked: Vec<((ExprId, String), Vec<Test>)> = Vec::new();
        let mut at: HashMap<(ExprId, String), usize> = HashMap::default();
        let mut ask = |of: String, test: Test| {
            let key = (self.head(test.id), of);
            let i = *at.entry(key.clone()).or_insert_with(|| {
                asked.push((key, Vec::new()));
                asked.len() - 1
            });
            asked[i].1.push(test);
        };
        let whole = |x: ExprId| self.short(self.span(x), usize::MAX);
        for (id, x) in (0..).zip(&self.tree.exprs) {
            let (of, (en, case), equal) = match &x.kind {
                ExprKind::Binary(op @ (BinOp::Eq | BinOp::Ne), a, b) => {
                    match (self.case_expr(*a), self.case_expr(*b)) {
                        (None, Some(c)) => (*a, c, *op == BinOp::Eq),
                        (Some(c), None) => (*b, c, *op == BinOp::Eq),
                        _ => continue,
                    }
                }
                ExprKind::IsCase(a, not, n) => match self.named.get(&n.span.start) {
                    Some(&c) => (*a, c, !not),
                    None => continue,
                },
                _ => continue,
            };
            if en == e {
                ask(whole(of), Test { id, case, equal });
            }
        }
        let mut lets: Vec<(ExprId, PatId)> = self.let_of.iter().map(|(&v, &p)| (v, p)).collect();
        lets.sort();
        for (id, pat) in lets {
            let mut named = Vec::new();
            self.named_in(pat, e, whole(id), &mut named);
            for (of, case) in named {
                let equal = true;
                ask(of, Test { id, case, equal });
            }
        }
        for ((head, of), tests) in &asked {
            if case.is_some() && tests.iter().any(|t| Some(t.case) == case) {
                continue;
            }
            let (at, said) = self.led(*head, tests);
            out.push(Place {
                at,
                kind: Kind::Test,
                said,
                whole: self.span(*head),
                top: !of.ends_with(INSIDE),
                tests: tests.iter().map(|t| self.asked_at(t.id)).collect(),
            });
        }
    }

    /// The cases of `e` that the pattern of an `if let` names, each with what
    /// is asked: the value `of`, or one that a case of it holds.
    fn named_in(&self, p: PatId, e: EnumId, of: String, out: &mut Vec<(String, u32)>) {
        if let PatKind::Named(_, q) = &self.tree.pat(p).kind {
            return self.named_in(*q, e, of, out);
        }
        let Some((name, at, args)) = self.case_pat(p) else {
            return;
        };
        if let Some(&(en, c)) = self.named.get(&at)
            && en == e
        {
            out.push((of.clone(), c));
        }
        for (i, &a) in args.iter().enumerate() {
            let i = match &self.tree.pat(a).kind {
                PatKind::Named(n, _) => self.value_at(at, &n.text),
                _ => i,
            };
            self.named_in(a, e, format!("{of} {name} {i}{INSIDE}"), out);
        }
    }

    /// The whole a test is part of: its `and`s and `or`s, then the first
    /// `if` of the chain they are the test of.
    fn head(&self, mut e: ExprId) -> ExprId {
        while let Some(&up) = self.part_of.get(&e) {
            e = up;
        }
        if let Some(&i) = self.test_of.get(&e) {
            e = i;
            while let Some(&up) = self.else_of.get(&e) {
                e = up;
            }
        }
        e
    }

    /// Where tests that don't name the case lead it, and that in words.
    fn led(&self, head: ExprId, tests: &[Test]) -> (Span, String) {
        let first = self.asked_at(tests[0].id);
        let mut last = None;
        let mut e = head;
        loop {
            let ExprKind::If { cond, then, els } = &self.tree.expr(e).kind else {
                let text = self.short(self.asked_at(e), 70);
                let is = match self.says(e, tests) {
                    Some(true) => "is true for it",
                    Some(false) => "is false for it",
                    None => "doesn't name it",
                };
                return (first, format!("`{text}` {is}"));
            };
            let (Cond::Expr(c) | Cond::Let(_, c)) = cond;
            if tests.iter().any(|t| self.within(t.id, *c)) {
                let text = self.short(self.asked_at(*c), 60);
                match self.says(*c, tests) {
                    Some(true) => return (then.span, format!("the block of `if {text}`")),
                    // `if verb != .Go and near`: what else is asked decides.
                    None => {
                        let said = format!("`if {text}`, which doesn't name it");
                        return (self.asked_at(*c), said);
                    }
                    Some(false) => last = Some((self.asked_at(*c), text)),
                }
            }
            match els {
                Some(Else::If(next)) => e = *next,
                Some(Else::Block(b)) => {
                    let text = last.map(|l| l.1).unwrap_or_default();
                    return (b.span, format!("`else` of `if {text}`"));
                }
                None => {
                    let (at, text) = last.unwrap_or((first, String::new()));
                    return (at, format!("`if {text}` is false for it, with no `else`"));
                }
            }
        }
    }

    fn within(&self, mut e: ExprId, whole: ExprId) -> bool {
        while e != whole {
            match self.part_of.get(&e) {
                Some(&up) => e = up,
                None => return false,
            }
        }
        true
    }

    /// What a test says of a case none of `tests` names, when they alone
    /// settle it.
    fn says(&self, e: ExprId, tests: &[Test]) -> Option<bool> {
        if let Some(t) = tests.iter().find(|t| t.id == e) {
            return Some(!t.equal);
        }
        match &self.tree.expr(e).kind {
            ExprKind::Bool(b) => Some(*b),
            ExprKind::Prefix(PrefixOp::Not, a) => self.says(*a, tests).map(|b| !b),
            ExprKind::Binary(op @ (BinOp::And | BinOp::Or), a, b) => {
                // `false and x` is false, and `true or x` true.
                let settles = *op == BinOp::Or;
                match (self.says(*a, tests), self.says(*b, tests)) {
                    (Some(x), _) | (_, Some(x)) if x == settles => Some(x),
                    (Some(_), Some(_)) => Some(!settles),
                    _ => None,
                }
            }
            _ => None,
        }
    }

    // ---- Lists and maps ----

    /// Two cases or more written out as a list, or as a map's keys. One
    /// alone is a value like any other.
    fn among(
        &self,
        items: &[ExprId],
        word: &str,
        e: EnumId,
        case: Option<u32>,
        at: Span,
        out: &mut Vec<Place>,
    ) {
        let cases: Vec<u32> = items
            .iter()
            .filter_map(|&i| self.case_expr(i))
            .filter(|c| c.0 == e)
            .map(|c| c.1)
            .collect();
        if cases.len() < 2 || case.is_some_and(|c| cases.contains(&c)) {
            return;
        }
        out.push(Place {
            at,
            kind: Kind::Among,
            said: format!("the {word} `{}`", self.short(at, 60)),
            whole: at,
            top: true,
            tests: Vec::new(),
        });
    }

    // ---- A case just added ----

    /// How many places take a case without a word, for a message; `None`
    /// when none does.
    pub fn unnamed(&self, e: EnumId, case: u32) -> Option<String> {
        let places = self.takers(e, Some(case));
        let n = places.iter().filter(|p| silent(p)).count();
        let def = &self.program.enums[e as usize];
        let name = &def.cases[case as usize].name;
        (n > 0).then(|| {
            format!(
                "{n} place{} `{name}` without naming it, and `rivet uses {}.{name}` lists {}",
                if n == 1 { " takes" } else { "s take" },
                def.name,
                if n == 1 { "it" } else { "them" }
            )
        })
    }

    /// The cases an error's `match` misses, for its patterns at the top.
    fn missed(&self, at: Span) -> Option<(EnumId, Vec<u32>)> {
        let arms = self.tree.exprs.iter().find_map(|x| match &x.kind {
            ExprKind::Match { arms, .. } if x.span == at => Some(arms),
            _ => None,
        })?;
        let named: Vec<(EnumId, u32)> = top(arms)
            .iter()
            .filter_map(|(p, _)| self.named.get(&self.case_pat(*p)?.1).copied())
            .collect();
        let e = named.first()?.0;
        let all = 0..self.program.enums[e as usize].cases.len() as u32;
        Some((e, all.filter(|c| !named.contains(&(e, *c))).collect()))
    }

    /// The cases some `match` has an arm for.
    fn in_arms(&self) -> HashSet<(EnumId, u32)> {
        let pats = self.tree.exprs.iter().filter_map(|x| match &x.kind {
            ExprKind::Match { arms, .. } => Some(top(arms)),
            _ => None,
        });
        pats.flatten()
            .filter_map(|(p, _)| self.named.get(&self.case_pat(p)?.1).copied())
            .collect()
    }
}

/// Every arm's patterns, each with whether the arm has an `if`.
fn top(arms: &[Arm]) -> Vec<Spot> {
    arms.iter()
        .flat_map(|a| a.pats.iter().map(|&p| (p, a.guard.is_some())))
        .collect()
}

/// Says once, on the first `match` a new case breaks, how many places took
/// it without a word. A case is new when no `match` has an arm for it yet.
pub fn tell(
    diags: &mut [Diagnostic],
    tree: &Tree,
    program: &Program,
    names: &Names,
    file: &SourceFile,
) {
    let missing = |d: &Diagnostic| d.fixes().iter().any(|f| matches!(f, Fix::Arms(_)));
    if !diags.iter().any(missing) {
        return;
    }
    let cases = Cases::new(tree, program, names, file);
    let known = cases.in_arms();
    let mut told = HashSet::default();
    for d in diags.iter_mut().filter(|d| missing(d)) {
        let Some((e, missed)) = cases.missed(d.span) else {
            continue;
        };
        for c in missed {
            if known.contains(&(e, c)) || !told.insert((e, c)) {
                continue;
            }
            let Some(more) = cases.unnamed(e, c) else {
                continue;
            };
            d.help = Some(match d.help.take() {
                Some(h) => format!("{h}. {more}"),
                None => more,
            });
        }
    }
}

/// For hovering a case: each place that takes it without naming it.
pub fn about(a: &Analysis, sym: Sym, link: Link) -> Option<String> {
    let Sym::Case(..) = sym else {
        return None;
    };
    let places = a.takers(sym);
    if places.is_empty() {
        return Some("No `_` or `else` takes it.".to_string());
    }
    let mut out = "Taken without its name at:".to_string();
    for p in places.iter().take(SHOWN) {
        out.push_str(&format!("\n- {}, {}", link(p.at), p.said));
    }
    if places.len() > SHOWN {
        let more = places.len() - SHOWN;
        out.push_str(&format!("\n- and {more} more, which its references list"));
    }
    Some(out)
}

/// Whether code runs there for the case and nothing says so: a `_`, or a
/// test for another.
pub fn silent(p: &Place) -> bool {
    matches!(p.kind, Kind::Rest | Kind::Test)
}

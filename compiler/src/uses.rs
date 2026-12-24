//! `rivet uses`: every place a game uses a name, one a line, as an editor's
//! "find references" gives them. For a case of an enum, also each place that
//! takes it without its name (`editor/cases.rs`); for the enum, each place
//! that would take a case added now.

use crate::editor::analysis::{Analysis, Meaning};
use crate::editor::cases::Kind;
use crate::names::Sym;
use crate::source::Span;
use crate::typed::TStmt;

/// What `rivet uses <name>` prints.
pub fn uses(a: &Analysis, name: &str) -> Result<String, String> {
    if !a.parsed {
        return Err(crate::diag::render_all(&a.diags, &a.file));
    }
    let found = find(a, name);
    if found.is_empty() {
        return Err(unknown(a, name));
    }
    let mut out: Vec<String> = found.iter().map(|&s| one(a, s)).collect();
    let errors = a.diags.iter().filter(|d| !d.is_warning()).count();
    if errors > 0 {
        out.push(format!(
            "The game has {}, and code with an error may use it in more places: `rivet check` lists them.\n",
            count(errors, "error")
        ));
    }
    Ok(out.join("\n"))
}

/// Everything of the game with this name: `Verb`, `Verb.Hold`, `Unit.hurt`,
/// `Unit.health`, `spawn_wave`, `round`.
fn find(a: &Analysis, name: &str) -> Vec<Sym> {
    let p = &a.program;
    let mut out: Vec<Sym> = Vec::new();
    out.extend((0..).zip(&p.fns).filter_map(|(i, f)| {
        (f.name == name && f.test.is_none() && f.span.start < f.span.end).then_some(Sym::Fn(i))
    }));
    out.extend(a.structs_named(name, None).into_iter().map(Sym::Struct));
    out.extend(
        (0..)
            .zip(&p.enums)
            .filter_map(|(i, e)| (e.name == name).then_some(Sym::Enum(i))),
    );
    for s in &p.body.stmts {
        if let TStmt::Let { local, .. } = s
            && p.locals[*local as usize].name == name
        {
            out.push(Sym::Local(*local));
        }
    }
    if let Some((owner, member)) = name.rsplit_once('.') {
        for (i, s) in (0..).zip(&p.structs).filter(|(_, s)| s.name == owner) {
            let field = s.fields.iter().position(|(n, _, _)| n == member);
            out.extend(field.map(|f| Sym::Field(i, f as u32)));
        }
        for (i, e) in (0..).zip(&p.enums).filter(|(_, e)| e.name == owner) {
            let case = e.cases.iter().position(|c| c.name == member);
            out.extend(case.map(|c| Sym::Case(i, c as u32)));
        }
    }
    out.retain(|&s| a.def_span(s).is_some());
    out
}

fn unknown(a: &Analysis, name: &str) -> String {
    if let Some((owner, member)) = name.rsplit_once('.')
        && let Some(e) = a.program.enums.iter().find(|e| e.name == owner)
    {
        let cases: Vec<&str> = e.cases.iter().map(|c| c.name.as_str()).collect();
        return format!(
            "`{owner}` has no case `{member}`, only {}. `rivet uses {owner}` lists what would take a new one",
            cases.join(", ")
        );
    }
    format!(
        "the game makes no `{name}`: write a function, a struct, an enum or a top-level name as it is declared, and a field, a case or a method after its type, `Verb.Hold`"
    )
}

fn count(n: usize, what: &str) -> String {
    format!("{n} {what}{}", if n == 1 { "" } else { "s" })
}

fn one(a: &Analysis, sym: Sym) -> String {
    let what = a.describe(&Meaning::Own(sym));
    let head = what.lines().next().unwrap_or("").trim_end_matches(" {");
    let declared = a.def_span(sym).unwrap_or_default();
    let mut out = format!("{head}, {}\n", place(a, declared));
    let mut named: Vec<Span> = a
        .references(sym)
        .into_iter()
        .filter(|s| s.start != declared.start)
        .collect();
    named.sort_by_key(|s| s.start);
    let line = |s: Span| a.file.line_text_at(s.start).trim().to_string();
    list(
        &mut out,
        &format!("Named {}", times(named.len())),
        named.iter().map(|&s| (place(a, s), line(s))).collect(),
    );
    let new = matches!(sym, Sym::Enum(_));
    if !new && !matches!(sym, Sym::Case(..)) {
        return out;
    }
    let takers = a.takers(sym);
    let of = |kinds: &[Kind]| -> Vec<(String, String)> {
        takers
            .iter()
            .filter(|p| kinds.contains(&p.kind))
            .map(|p| (place(a, p.at), p.said.clone()))
            .collect()
    };
    let missed = of(&[Kind::Missed]);
    if !missed.is_empty() {
        list(&mut out, "Missed, an error of `rivet check`", missed);
    }
    let silent = of(&[Kind::Rest, Kind::Test]);
    let head = match (new, silent.is_empty()) {
        (false, false) => format!("Taken without its name {}", times(silent.len())),
        (false, true) => "Taken without its name nowhere: no `_` or `else` takes it".into(),
        (true, false) => format!(
            "A new case would be taken without a word {}",
            times(silent.len())
        ),
        (true, true) => "A new case would be taken without a word nowhere".into(),
    };
    list(&mut out, &head, silent);
    let among = of(&[Kind::Among]);
    if !among.is_empty() {
        let head = if new {
            "Lists and maps of some cases, which a new one may belong in"
        } else {
            "Lists and maps of other cases, without it"
        };
        list(&mut out, head, among);
    }
    out
}

fn times(n: usize) -> String {
    match n {
        0 => "nowhere else".to_string(),
        n => format!("at {}", count(n, "place")),
    }
}

/// `map.rivet:250:40`.
fn place(a: &Analysis, s: Span) -> String {
    let (line, col) = a.file.line_col(s.start);
    let part = &a.file.parts[a.part_of(s.start)];
    format!("{}:{line}:{col}", part.name)
}

fn list(out: &mut String, head: &str, places: Vec<(String, String)>) {
    let end = if places.is_empty() { "." } else { ":" };
    out.push_str(&format!("\n{head}{end}\n"));
    let wide = places.iter().map(|p| p.0.len()).max().unwrap_or(0);
    for (at, text) in places {
        out.push_str(&format!("  {at:<wide$}  {text}\n"));
    }
}

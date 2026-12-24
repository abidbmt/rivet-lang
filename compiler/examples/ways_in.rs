//! Lists every way a client's machine has into a game: each remote it may
//! call, each hand it sends for `rivet.act`, and what the server has checked
//! of it before the game's own lines run. `tests/cheat/README.md` says how it
//! is read:
//!
//! ```sh
//! cargo run --release --example ways_in -- ../examples/farm ../examples/depot
//! ```

use std::collections::HashSet;
use std::path::Path;

use rivet::typed::{FnId, Program, Remote, StructId, TExprKind, TStmt};
use rivet::types::{Ty, TypeId};

/// Every function the game itself runs, and with `tests` those that only its
/// tests do.
fn reached(p: &Program, tests: bool) -> HashSet<FnId> {
    let mut seen = HashSet::new();
    let mut work: Vec<FnId> = Vec::new();
    for s in &p.body.stmts {
        match s {
            TStmt::Fn { f, .. } => {
                if tests && p.fns[*f as usize].test.is_some() {
                    work.push(*f);
                }
            }
            _ => p.each_expr_in_stmt(s, &mut |e| {
                if let TExprKind::Fn(f) = p.expr(e).kind {
                    work.push(f);
                }
            }),
        }
    }
    while let Some(f) = work.pop() {
        if seen.insert(f) {
            p.each_expr_in_block(&p.fns[f as usize].body, &mut |e| {
                if let TExprKind::Fn(g) = p.expr(e).kind {
                    work.push(g);
                }
            });
        }
    }
    seen
}

/// What the server has checked of a value a client sent.
fn checked(p: &Program, ty: TypeId, cap: u32) -> String {
    match p.types.get(ty) {
        Ty::Bool => "true or false".into(),
        Ty::Int => "a whole number, any".into(),
        Ty::Number => "a real number, any".into(),
        Ty::String => format!("a text of at most {cap} characters"),
        Ty::Optional(t) => format!("nothing, or {}", checked(p, *t, cap)),
        Ty::List(t) => format!("at most {cap}, each {}", checked(p, *t, 200)),
        Ty::Map(k, v) => format!(
            "at most {cap}, each {} with {}",
            checked(p, *k, 200),
            checked(p, *v, 200)
        ),
        Ty::OwnEnum(e, _) => {
            let def = &p.enums[*e as usize];
            let cases: Vec<String> = def
                .cases
                .iter()
                .map(|c| {
                    let held: Vec<String> = c
                        .fields
                        .iter()
                        .map(|(name, t)| format!("{name}: {}", checked(p, *t, 200)))
                        .collect();
                    if held.is_empty() {
                        c.name.clone()
                    } else {
                        format!("{}({})", c.name, held.join(", "))
                    }
                })
                .collect();
            format!("one of {}", cases.join(", "))
        }
        Ty::Struct(s, _) => format!("a {}, each field by its type", p.structs[*s as usize].name),
        Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_) => format!("any {} there is", p.types.name(ty)),
        _ => format!("a {} of real numbers, any", p.types.name(ty)),
    }
}

/// A thing's hands, one deep, as `rivet.act` reads them.
fn hands(p: &Program, s: StructId, before: &str) {
    for (name, ty, _) in &p.structs[s as usize].fields {
        let said = match p.types.get(*ty) {
            Ty::Struct(inner, _) if p.structs[*inner as usize].name.ends_with("Press") => {
                "a count of presses, and how long ago".into()
            }
            Ty::Struct(inner, _) => {
                hands(p, *inner, &format!("{before}{name}."));
                continue;
            }
            _ => checked(p, *ty, 0),
        };
        println!("| `{before}{name}` | {said} |");
    }
}

fn main() {
    for dir in std::env::args().skip(1) {
        let game = Path::new(&dir).file_name().unwrap().to_string_lossy();
        let file = rivet::project::load(Path::new(&dir)).unwrap_or_else(|e| panic!("{e}"));
        let p = rivet::typed_program(&file).unwrap_or_else(|d| {
            panic!("{}", rivet::diag::render_all(&d, &file));
        });
        println!("## {game}\n");
        println!("| Remote | A second | What a client sends | Checked before it runs |");
        println!("|---|---|---|---|");
        let live = reached(&p, false);
        let mut left: Vec<&str> = Vec::new();
        for (i, f) in p.fns.iter().enumerate() {
            if f.remote != Remote::Server {
                continue;
            }
            if !live.contains(&(i as FnId)) {
                left.push(&f.name);
                continue;
            }
            let limit = f.limit.map_or("no limit".into(), |n| n.to_string());
            let mut rows = f.params.iter().skip(1).map(|&l| {
                let local = &p.locals[l as usize];
                let cap = f.caps.iter().find(|(c, _)| *c == l).map_or(200, |c| c.1);
                (
                    format!("`{}: {}`", local.name, p.types.name(local.ty)),
                    checked(&p, local.ty, cap),
                )
            });
            let (what, check) = rows.next().unwrap_or(("nothing".into(), "".into()));
            println!("| `{}` | {limit} | {what} | {check} |", f.name);
            for (what, check) in rows {
                println!("| | | {what} | {check} |");
            }
        }
        if !left.is_empty() {
            println!(
                "\nOnly its tests call these, so the live game is without them: `{}`.",
                left.join("`, `")
            );
        }
        // The hands of each `host`, by the types of its `Host`.
        let mut known = HashSet::new();
        for e in &p.exprs {
            let Ty::Struct(s, args) = p.types.get(e.ty) else {
                continue;
            };
            if !p.structs[*s as usize].name.ends_with("Host") || args.len() != 5 {
                continue;
            }
            if let Ty::Struct(h, _) = p.types.get(args[3])
                && known.insert(*h)
                && !p.structs[*h as usize].fields.is_empty()
            {
                println!("\n| Hand, 60 times a second | Checked before the step |");
                println!("|---|---|");
                hands(&p, *h, "");
            }
        }
        println!();
    }
}

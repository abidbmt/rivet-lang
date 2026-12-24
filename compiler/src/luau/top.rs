//! A module's own names past the 200 locals Luau keeps (pain 9).
//!
//! Everything a big game names at its top level wants a local there: its
//! `let`s and functions, its structs' fields, its remotes, its saves, the
//! runtime's functions, Roblox's services. This reads the module once it is
//! written, and where there are more of them than Luau keeps, moves those
//! read least into tables, whatever each of them is for:
//!
//! ```text
//! local rivet_top = {}
//!
//! local Rock_added = rivet_event()    -->    rivet_top.Rock_added = rivet_event()
//! local function greet(name)          -->    function rivet_top.greet(name)
//! greet("Ana")                        -->    rivet_top.greet("Ana")
//! ```
//!
//! Every name stays on its line, so the line map and all else that counts
//! lines hold. A read from a table takes about twice as long as one of a
//! local, so what decides is how often each name is read, as far as the text
//! tells (`runs`).

use std::collections::HashSet;

use super::limits::{Ex, Limits, Read, St};

/// The table's name; the ones after the first are `rivet_top_2` and on.
pub const TABLE: &str = "rivet_top";

/// The most names one table holds. Luau remembers where a read found its
/// field only among a table's first 256 places, and a read past them takes
/// about three times as long (Luau 0.750: `nodemask8` in `lvmexecute.cpp`).
const FIELDS: usize = 250;

/// How many times a loop is counted to go round.
const ROUND: f64 = 8.0;

/// The most any place is counted to run, where functions call each other in
/// loops.
const MOST: f64 = (1u64 << 24) as f64;

/// Names that stay where they are: the table, and the line a story's or a
/// test's number is put in place of (`crate::standin::stories`).
const STAY: &[&str] = &[TABLE, "rivet_pick", "rivet_n"];

/// Marks the names of `read` that go into tables so that the module's own
/// code keeps within `room`, and every function too in the outer locals it
/// reads. Whether any does.
pub fn choose(read: &mut Read, room: Limits) -> bool {
    let functions = read.ast.funcs.len();
    if read.too_deep()
        || read.count(0, room).is_empty()
            && (1..functions).all(|f| read.upvalues(f).0.len() as u32 <= room.upvalues)
    {
        return false;
    }
    let groups = groups(read);
    let names: usize = groups.iter().map(Vec::len).sum();
    // The tables take places too.
    let tables = (names / FIELDS + 1) as u32;
    let room = Limits {
        locals: room.locals.saturating_sub(tables),
        registers: room.registers.saturating_sub(tables),
        upvalues: room.upvalues.saturating_sub(tables),
    };
    // The fewest that leave the module's own code room, those read least
    // first.
    let (mut low, mut high) = (0, groups.len());
    while low < high {
        let middle = (low + high) / 2;
        for (n, group) in groups.iter().enumerate() {
            for &l in group {
                read.moved[l] = n < middle;
            }
        }
        if read.count(0, room).is_empty() {
            high = middle;
        } else {
            low = middle + 1;
        }
    }
    for (n, group) in groups.iter().enumerate() {
        for &l in group {
            read.moved[l] = n < low;
        }
    }
    // A function that reads more of those left than it may.
    for f in 1..functions {
        let past = (read.upvalues(f).0.len() as u32).saturating_sub(room.upvalues);
        if past == 0 {
            continue;
        }
        let its: HashSet<usize> = read.upvalues(f).0.into_iter().collect();
        let more: Vec<usize> = groups[low..]
            .iter()
            .filter(|g| g.iter().any(|l| its.contains(l)))
            .take(past as usize)
            .flatten()
            .copied()
            .collect();
        for l in more {
            read.moved[l] = true;
        }
    }
    read.moved.iter().any(|&m| m)
}

/// The module's own names that can move, those read least first and a later
/// one first among equals: each alone, or with those its `local` gives
/// values together. One that holds a constant takes no place.
fn groups(read: &Read) -> Vec<Vec<usize>> {
    let ast = &read.ast;
    let reads = reads(read);
    let mut all: Vec<(f64, Vec<usize>)> = Vec::new();
    for s in &ast.blocks[ast.funcs[0].body].stmts {
        let groups = match &s.st {
            St::LocalFn(l) => vec![vec![*l]],
            St::Local(ls, values, _) if values.is_empty() => ls.iter().map(|&l| vec![l]).collect(),
            St::Local(ls, ..) => vec![ls.clone()],
            _ => continue,
        };
        for g in groups {
            let stays =
                |&l: &usize| ast.const_local(l) || STAY.contains(&ast.locals[l].name.as_str());
            if !g.iter().any(stays) {
                all.push((g.iter().map(|&l| reads[l]).sum(), g));
            }
        }
    }
    all.reverse();
    all.sort_by(|a, b| a.0.total_cmp(&b.0));
    all.into_iter().map(|(_, g)| g).collect()
}

/// How often each local is read: at each place that names it, how often its
/// function runs, times the loops around it there. A call counts twice, since
/// Luau inlines no function it reads from a table. One that only stops the
/// program, as at a wrong index, counts for nothing.
fn reads(read: &Read) -> Vec<f64> {
    let ast = &read.ast;
    // The functions that end in `error(...)`, and never before it.
    let mut stops = vec![false; ast.locals.len()];
    for f in &ast.funcs {
        if let Some(l) = f.named
            && !f.returns
            && let Some(last) = ast.blocks[f.body].stmts.last()
            && let St::Expr(e) = last.st
            && let Ex::Call(callee, false, _) = ast.ex(e)
            && matches!(ast.ex(*callee), Ex::Global(g) if g == "error")
        {
            stops[l] = true;
        }
    }
    let runs = runs(read, &stops);
    let mut out = vec![0.0; ast.locals.len()];
    let stopping: HashSet<u32> = ast
        .calls
        .iter()
        .filter(|u| stops[u.local])
        .map(|u| u.tok)
        .collect();
    for u in ast.uses.iter().filter(|u| !stopping.contains(&u.tok)) {
        out[u.local] += runs[u.func] * ROUND.powi(u.loops as i32);
    }
    for u in ast.calls.iter().filter(|u| !stopping.contains(&u.tok)) {
        out[u.local] += runs[u.func] * ROUND.powi(u.loops as i32);
    }
    out
}

/// How often each function runs, as far as the text tells: one an event of
/// every frame calls, a round of rounds; any other, once; and as often as the
/// place that calls it or makes it, if that is more. The module's own code
/// runs once for the game, which is next to nothing.
fn runs(read: &Read, stops: &[bool]) -> Vec<f64> {
    let ast = &read.ast;
    let mut out: Vec<f64> = ast
        .funcs
        .iter()
        .map(|f| match f.named {
            Some(l) if stops[l] => 0.0,
            _ if f.every_frame => ROUND * ROUND,
            _ => 1.0,
        })
        .collect();
    out[0] = 0.01;
    let mut named = vec![None; ast.locals.len()];
    for (i, f) in ast.funcs.iter().enumerate() {
        if let Some(l) = f.named {
            named[l] = Some(i);
        }
    }
    // A few times over: what a function runs, runs what it calls.
    for _ in 0..8 {
        let mut more = false;
        let mut at_least = |out: &mut Vec<f64>, f: usize, by: usize, loops: u32| {
            let n = (out[by] * ROUND.powi(loops as i32)).min(MOST);
            if f != by && out[f] != 0.0 && n > out[f] {
                out[f] = n;
                more = true;
            }
        };
        for (i, f) in ast.funcs.iter().enumerate().skip(1) {
            at_least(&mut out, i, f.parent, f.loops);
        }
        for c in &ast.calls {
            if let Some(f) = named[c.local] {
                at_least(&mut out, f, c.func, c.loops);
            }
        }
        if !more {
            break;
        }
    }
    out
}

/// `text`, which `read` holds, with the names marked in their tables.
pub fn write(text: &str, read: &Read) -> String {
    let ast = &read.ast;
    let place = |l: usize| read.tokens[ast.locals[l].tok as usize].clone();
    // Each its own field: two at the top may have one name.
    let mut taken: HashSet<String> = HashSet::new();
    let mut names = vec![String::new(); ast.locals.len()];
    let mut n = 0;
    for l in 0..ast.locals.len() {
        if !read.moved[l] {
            continue;
        }
        let name = &ast.locals[l].name;
        let mut field = name.clone();
        let mut k = 2;
        while !taken.insert(field.clone()) {
            field = format!("{name}_{k}");
            k += 1;
        }
        names[l] = format!("{}.{field}", table(n / FIELDS));
        n += 1;
    }
    // (from, to, what goes there), each once.
    let mut edits: Vec<(u32, u32, String)> = Vec::new();
    for u in ast.uses.iter().filter(|u| read.moved[u.local]) {
        let t = &read.tokens[u.tok as usize];
        edits.push((t.at, t.end, names[u.local].clone()));
    }
    for s in &ast.blocks[ast.funcs[0].body].stmts {
        let from = read.tokens[s.pos as usize].at;
        match &s.st {
            St::LocalFn(l) if read.moved[*l] => {
                edits.push((from, read.tokens[s.pos as usize + 1].at, String::new()));
                let t = place(*l);
                edits.push((t.at, t.end, names[*l].clone()));
            }
            St::Local(ls, values, after) if ls.iter().any(|&l| read.moved[l]) => {
                let after = *after as usize;
                if values.is_empty() {
                    // Those left, each with its type.
                    let left: Vec<&str> = ls
                        .iter()
                        .enumerate()
                        .filter(|&(_, &l)| !read.moved[l])
                        .map(|(k, &l)| {
                            let end = match ls.get(k + 1) {
                                Some(&next) => ast.locals[next].tok as usize - 1,
                                None => after,
                            };
                            &text[place(l).at as usize..read.tokens[end - 1].end as usize]
                        })
                        .collect();
                    let line = match left.is_empty() {
                        true => String::new(),
                        false => format!("local {}", left.join(", ")),
                    };
                    edits.push((from, read.tokens[after - 1].end, line));
                } else {
                    let all: Vec<&str> = ls.iter().map(|&l| names[l].as_str()).collect();
                    let line = format!("{} ", all.join(", "));
                    edits.push((from, read.tokens[after].at, line));
                }
            }
            St::Local(ls, _, after) if n > 0 && ast.locals[ls[0]].name == TABLE => {
                let tables: Vec<String> = (0..n.div_ceil(FIELDS)).map(table).collect();
                let line = format!(
                    "local {} = {}",
                    tables.join(", "),
                    vec!["{}"; tables.len()].join(", ")
                );
                // `= {}`, three tokens.
                edits.push((from, read.tokens[*after as usize + 2].end, line));
            }
            _ => {}
        }
    }
    edits.sort();
    let mut out = String::with_capacity(text.len() + edits.len() * (TABLE.len() + 1));
    let mut at = 0;
    for (from, to, what) in edits {
        out.push_str(&text[at..from as usize]);
        out.push_str(&what);
        at = to as usize;
    }
    out.push_str(&text[at..]);
    out
}

/// The name of table `k`.
fn table(k: usize) -> String {
    match k {
        0 => TABLE.to_string(),
        _ => format!("{TABLE}_{}", k + 1),
    }
}

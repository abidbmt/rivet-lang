//! Puts one mistake into code that checks, over and over, and counts the
//! errors `rivet check` then tells: one mistake is to give one error
//! (`compiler/src/editor/mend.rs`). `cargo test --test slip` tries 1,500 in
//! the cases; `SLIPS=6000 SLIPS_IN=../examples/lobby SLIPS_SHOW=2` tries
//! more, elsewhere, and shows each that gave 2 errors or more.
//!
//! The mistakes: a bracket, a comma or a quote left out, a bracket too many,
//! and a name that is a word of Rivet's own, everywhere it is read.

use std::collections::BTreeMap;
use std::path::{Path, PathBuf};
use std::sync::Mutex;
use std::sync::atomic::{AtomicUsize, Ordering};

use rivet::diag::Diagnostic;
use rivet::editor::analysis::analyze;
use rivet::names::Sym;
use rivet::project::{Mistakes, load_files_or_mistakes};
use rivet::source::SourceFile;
use rivet::syntax::lexer::{Tok, lex};

/// Files of one program, by name.
type Files = Vec<(String, String)>;

/// One mistake: what it is, the file, and its text with the mistake.
struct Slip {
    what: &'static str,
    program: usize,
    file: usize,
    text: String,
    line: u32,
}

fn programs(path: &Path, out: &mut Vec<Files>) {
    let read = |p: &Path| std::fs::read_to_string(p).unwrap_or_default();
    let name = |p: &Path| p.file_name().unwrap().to_string_lossy().into_owned();
    if path.join("main.rivet").is_file() {
        let mut files: Files = std::fs::read_dir(path)
            .unwrap()
            .flatten()
            .map(|e| e.path())
            .filter(|p| p.extension().is_some_and(|x| x == "rivet"))
            .map(|p| (name(&p), read(&p)))
            .collect();
        files.sort();
        out.push(files);
    } else if path.is_dir() {
        let mut all: Vec<PathBuf> = std::fs::read_dir(path)
            .unwrap()
            .flatten()
            .map(|e| e.path())
            .collect();
        all.sort();
        for p in all {
            programs(&p, out);
        }
    } else if path.extension().is_some_and(|x| x == "rivet") {
        out.push(vec![("main.rivet".to_string(), read(path))]);
    }
}

fn mistakes(files: Files) -> Result<Vec<Diagnostic>, String> {
    let file = match load_files_or_mistakes(files) {
        Ok(f) => f,
        Err(Mistakes::In(_, diags)) => return Ok(diags),
        Err(Mistakes::Io(e)) => return Err(e),
    };
    Ok(rivet::warnings(&file).err().unwrap_or_default())
}

/// The words a name could have been by mistake, each likely in a game.
const WORDS: &[&str] = &[
    "on", "type", "in", "is", "match", "use", "until", "loop", "as",
];

fn slips_of(
    program: usize,
    files: &Files,
    random: &mut impl FnMut(usize) -> usize,
) -> Option<Slip> {
    let file = random(files.len());
    let text = &files[file].1;
    let tokens = lex(text).ok()?;
    let cut = |what, from: u32, to: u32, with: &str| {
        let mut t = text.clone();
        t.replace_range(from as usize..to as usize, with);
        Slip {
            what,
            program,
            file,
            line: text[..from as usize].matches('\n').count() as u32 + 1,
            text: t,
        }
    };
    let pick = |want: &[Tok], random: &mut dyn FnMut(usize) -> usize| {
        let all: Vec<_> = tokens.iter().filter(|t| want.contains(&t.tok)).collect();
        (!all.is_empty()).then(|| all[random(all.len())].span)
    };
    Some(match random(12) {
        0 => {
            let s = pick(&[Tok::RParen], random)?;
            cut("no )", s.start, s.end, "")
        }
        1 => {
            let s = pick(&[Tok::LParen], random)?;
            cut("no (", s.start, s.end, " ")
        }
        2 => {
            let s = pick(&[Tok::RBracket], random)?;
            cut("no ]", s.start, s.end, "")
        }
        3 | 4 => {
            let s = pick(&[Tok::RBrace], random)?;
            cut("no }", s.start, s.end, "")
        }
        5 => {
            let s = pick(&[Tok::LBrace], random)?;
            cut("no {", s.start, s.end, "")
        }
        6 => {
            let s = pick(&[Tok::Comma], random)?;
            cut("no ,", s.start, s.end, "")
        }
        7 => {
            let s = pick(&[Tok::RParen], random)?;
            cut("one ) more", s.start, s.end, "))")
        }
        8 => {
            let s = pick(&[Tok::RBrace], random)?;
            cut("one } more", s.start, s.end, "}}")
        }
        _ => {
            // Every place a name of this file is read, as another word.
            let whole = match load_files_or_mistakes(files.clone()) {
                Ok(f) => f,
                Err(_) => return None,
            };
            let part = whole.parts.iter().position(|p| p.name == files[file].0)?;
            let base = whole.parts[part].start;
            let a = analyze(whole, None);
            let defs: Vec<Sym> = a
                .names
                .uses
                .iter()
                .filter(|(s, y)| {
                    a.file.part_at(s.start) == part && matches!(y, Sym::Local(_) | Sym::Fn(_))
                })
                .map(|u| u.1)
                .collect();
            let sym = *defs.get(random(defs.len().max(1)))?;
            if a.def_span(sym)
                .is_none_or(|s| a.file.part_at(s.start) != part)
            {
                return None;
            }
            let mut at = a.references(sym);
            at.retain(|s| a.file.part_at(s.start) == part);
            at.sort_by_key(|s| s.start);
            at.dedup();
            if at.is_empty() {
                return None;
            }
            let was = a.text(at[0]).to_string();
            if at.iter().any(|&s| a.text(s) != was) || was == "self" {
                return None;
            }
            let word = WORDS[random(WORDS.len())];
            let mut t = text.clone();
            for s in at.iter().rev() {
                t.replace_range((s.start - base) as usize..(s.end - base) as usize, word);
            }
            Slip {
                what: "a word as a name",
                program,
                file,
                line: text[..(at[0].start - base) as usize].matches('\n').count() as u32 + 1,
                text: t,
            }
        }
    })
}

/// Of a hundred mistakes, how many must give one error alone.
const ALONE: usize = 97;

#[test]
fn one_mistake_gives_one_error() {
    let var = |name: &str| std::env::var(name).ok();
    let count: usize = var("SLIPS").map_or(1500, |n| n.parse().expect("SLIPS is a number"));
    let show: Option<usize> = var("SLIPS_SHOW").map(|n| n.parse().expect("a number"));
    let mut all = Vec::new();
    for p in var("SLIPS_IN")
        .unwrap_or("../tests/cases".into())
        .split(' ')
    {
        programs(Path::new(p), &mut all);
    }
    // Only what checks as it is.
    all.retain(|f| mistakes(f.clone()).is_ok_and(|d| d.is_empty()));
    let mut seed = 298u64;
    let mut random = move |n: usize| {
        seed ^= seed << 13;
        seed ^= seed >> 7;
        seed ^= seed << 17;
        (seed % n as u64) as usize
    };
    let mut slips = Vec::new();
    while slips.len() < count {
        let p = random(all.len());
        slips.extend(slips_of(p, &all[p], &mut random));
    }
    let next = AtomicUsize::new(0);
    let told: Mutex<BTreeMap<&str, [usize; 7]>> = Mutex::new(BTreeMap::new());
    let shown = Mutex::new(Vec::new());
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(4, |n| n.get()) {
            s.spawn(|| {
                while let Some((i, slip)) = {
                    let i = next.fetch_add(1, Ordering::Relaxed);
                    slips.get(i).map(|s| (i, s))
                } {
                    let mut files = all[slip.program].clone();
                    files[slip.file].1 = slip.text.clone();
                    let name = files[slip.file].0.clone();
                    let Ok(diags) = mistakes(files.clone()) else {
                        continue;
                    };
                    let n = diags.len();
                    told.lock().unwrap().entry(slip.what).or_default()[n.min(6)] += 1;
                    if show.is_some_and(|least| n >= least) {
                        let file = match load_files_or_mistakes(files) {
                            Ok(f) => f,
                            Err(Mistakes::In(f, _)) => *f,
                            Err(_) => SourceFile::new(name.clone(), slip.text.clone()),
                        };
                        let text: String = diags.iter().take(8).map(|d| d.render(&file)).collect();
                        let head = format!("{} at {name}:{} gives {n}", slip.what, slip.line);
                        shown
                            .lock()
                            .unwrap()
                            .push((i, format!("== {head}\n{text}")));
                    }
                }
            });
        }
    });
    let mut shown = shown.into_inner().unwrap();
    shown.sort();
    for (_, s) in shown {
        println!("{s}");
    }
    let told = told.into_inner().unwrap();
    let mut table = format!(
        "{:<18}{:>7}{:>7}{:>7}{:>7}{:>7}{:>7}{:>7}\n",
        "errors", 0, 1, 2, 3, 4, 5, "6+"
    );
    for (what, n) in &told {
        table.push_str(&format!("{what:<18}"));
        table.extend(n.iter().map(|n| format!("{n:>7}")));
        table.push('\n');
    }
    println!("{table}");
    let one: usize = told.values().map(|n| n[1]).sum();
    let more: usize = told.values().map(|n| n[2..].iter().sum::<usize>()).sum();
    assert!(
        one * 100 >= (one + more) * ALONE,
        "one mistake in {} gave more than one error; SLIPS_SHOW=2 shows them\n{table}",
        (one + more) / more.max(1)
    );
}

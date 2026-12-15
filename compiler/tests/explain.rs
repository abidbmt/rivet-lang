//! Every error has a code, and every code a page: `rivet explain <code>`
//! prints docs/errors.md's part for it, which shows code that gives it.

use std::path::Path;

use rivet::codes;

#[test]
fn every_code_has_a_page_that_shows_it() {
    let mut wrong = Vec::new();
    for (code, _) in codes::CODES {
        let Some(page) = codes::page(code) else {
            wrong.push(format!(
                "`{code}` has no `## `{code}`: ...` part in docs/errors.md"
            ));
            continue;
        };
        // Luau's own limits are past any code a page can show.
        if *code != "limits" && !page.contains(&format!("error[{code}]")) {
            wrong.push(format!(
                "`{code}`'s page shows no code that gives `error[{code}]`"
            ));
        }
    }
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}

#[test]
fn every_part_of_the_page_is_a_code() {
    let pages = std::fs::read_to_string(repo().join("docs/errors.md")).unwrap();
    for line in pages.lines().filter(|l| l.starts_with("## `")) {
        let code = line[4..].split('`').next().unwrap();
        assert!(
            codes::CODES.iter().any(|(c, _)| *c == code),
            "docs/errors.md has a part for `{code}`, which is no code in compiler/src/codes.rs"
        );
    }
}

/// Every error the case tests expect has a code: a message no pattern of
/// compiler/src/codes.rs fits is shown as `error:` alone.
#[test]
fn every_error_the_cases_give_has_a_code() {
    let mut wrong = Vec::new();
    let mut seen = 0;
    walk(&repo().join("tests/cases"), &mut |path| {
        if path.extension().is_some_and(|e| e == "err") {
            let text = std::fs::read_to_string(path).unwrap();
            for line in text.lines() {
                if line.contains(": error: ") {
                    wrong.push(format!("{}: {line}", path.display()));
                }
                seen += line.contains(": error[") as usize;
            }
        }
    });
    assert!(seen > 300, "the cases have their errors: {seen}");
    assert!(
        wrong.is_empty(),
        "errors with no code:\n{}",
        wrong.join("\n")
    );
}

/// Every error the compiler's code can give has a code: each message
/// written where it is given, `self.error(span, "...")` or
/// `Diagnostic::error(span, format!("..."))`, with what `{}` fills in read
/// as a name, fits a pattern. A new message no pattern fits fails here.
#[test]
fn every_message_in_the_compiler_has_a_code() {
    let mut wrong = Vec::new();
    let mut seen = 0;
    walk(&repo().join("compiler/src"), &mut |path| {
        let name = path.to_string_lossy();
        // The JSON reader's and the wire's are Luau's and data's, not a
        // game's; the lints give warnings, which have no code.
        if path.extension().is_none_or(|e| e != "rs")
            || ["codes.rs", "json.rs", "wire.rs", "lints"]
                .iter()
                .any(|n| name.contains(n))
        {
            return;
        }
        let text = std::fs::read_to_string(path).unwrap();
        for message in messages(&text) {
            seen += 1;
            if rivet::codes::of(&message).is_none() {
                wrong.push(format!("{}: {message}", path.display()));
            }
        }
    });
    assert!(seen > 150, "the compiler has its messages: {seen}");
    assert!(
        wrong.is_empty(),
        "messages no pattern of compiler/src/codes.rs fits:\n{}",
        wrong.join("\n")
    );
}

/// The messages a file gives errors with, `{...}` read as `x`.
fn messages(text: &str) -> Vec<String> {
    let mut out = Vec::new();
    for start in [".error(", "Diagnostic::error(", "Diagnostic::new("] {
        for (at, _) in text.match_indices(start) {
            let rest = &text[at + start.len()..];
            // Past the span, the first value: to the first `,` outside brackets.
            let mut depth = 0;
            let Some(comma) = rest.char_indices().find_map(|(i, c)| {
                match c {
                    '(' | '[' => depth += 1,
                    ')' | ']' if depth == 0 => return Some(None),
                    ')' | ']' => depth -= 1,
                    ',' if depth == 0 => return Some(Some(i)),
                    _ => {}
                }
                None
            }) else {
                continue;
            };
            let Some(comma) = comma else { continue };
            let value = rest[comma + 1..].trim_start();
            let value = value
                .strip_prefix("format!(")
                .map_or(value, str::trim_start);
            let Some(lit) = value.strip_prefix('"') else {
                continue;
            };
            let mut message = String::new();
            let mut chars = lit.chars();
            let mut fill = 0;
            while let Some(c) = chars.next() {
                match c {
                    '"' if fill == 0 => break,
                    '\\' => {
                        if let Some(n) = chars.next() {
                            message.push(n);
                        }
                    }
                    '{' if fill == 0 => {
                        fill += 1;
                        message.push('x');
                    }
                    '}' if fill > 0 => fill -= 1,
                    _ if fill > 0 => {}
                    _ => message.push(c),
                }
            }
            out.push(message);
        }
    }
    out
}

#[test]
fn explain_prints_the_page() {
    let out = std::process::Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["explain", "error[no-name]"])
        .output()
        .unwrap();
    let text = String::from_utf8(out.stdout).unwrap();
    assert!(out.status.success());
    assert!(text.starts_with("## `no-name`: "), "{text}");
    assert!(
        text.contains("    main.rivet:2:7: error[no-name]: no name `coin` here"),
        "{text}"
    );
    let out = std::process::Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["explain", "no-such"])
        .output()
        .unwrap();
    assert!(!out.status.success());
}

fn walk(dir: &Path, f: &mut impl FnMut(&Path)) {
    for entry in std::fs::read_dir(dir).unwrap() {
        let path = entry.unwrap().path();
        if path.is_dir() {
            walk(&path, f);
        } else {
            f(&path);
        }
    }
}

fn repo() -> &'static Path {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap()
}

/// docs/reference/builtins.md is what the compiler knows: every built-in
/// name, written by `rivet::doc::reference`. `RIVET_ACCEPT=1` writes it again.
#[test]
fn the_builtins_page_is_the_compilers() {
    let made = rivet::deep(|| {
        let a = rivet::editor::analysis::analyze(
            rivet::source::SourceFile::new("main.rivet", String::new()),
            None,
        );
        rivet::doc::reference(&a)
    });
    let path = repo().join("docs/reference/builtins.md");
    let page = std::fs::read_to_string(&path).unwrap_or_default();
    if page != made && std::env::var_os("RIVET_ACCEPT").is_some() {
        std::fs::write(&path, &made).unwrap();
        return;
    }
    assert!(
        page == made,
        "docs/reference/builtins.md is not what the compiler knows: RIVET_ACCEPT=1 cargo test --test explain, and read the diff"
    );
}

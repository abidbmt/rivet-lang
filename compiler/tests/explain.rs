//! Every error has a code, and every code a page: `rivet explain <code>`
//! prints docs/errors.md's part for it, which shows code that gives it.

use std::path::Path;

use rivet::codes;

#[test]
fn every_code_has_a_page_that_shows_it() {
    let mut wrong = Vec::new();
    for (code, _) in codes::CODES {
        let Some(page) = codes::page(code) else {
            wrong.push(format!("`{code}` has no `## `{code}`: ...` part in docs/errors.md"));
            continue;
        };
        // Luau's own limits are past any code a page can show.
        if *code != "limits" && !page.contains(&format!("error[{code}]")) {
            wrong.push(format!("`{code}`'s page shows no code that gives `error[{code}]`"));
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
    assert!(wrong.is_empty(), "errors with no code:\n{}", wrong.join("\n"));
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
    assert!(text.contains("    main.rivet:2:7: error[no-name]: no name `coin` here"), "{text}");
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

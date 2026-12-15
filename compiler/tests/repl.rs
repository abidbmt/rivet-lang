//! `rivet repl`, driven as a person types: each `tests/repl/x.in` is fed to
//! it line by line, and what it says must be `x.out`. `RIVET_ACCEPT=1`
//! writes the `.out` files from what it says now.

use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};

fn luau_binary() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return p.into();
    }
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("..");
    let version = std::fs::read_to_string(root.join("tools/luau-version")).unwrap();
    PathBuf::from(std::env::var_os("HOME").unwrap())
        .join(".cache/rivet-luau")
        .join(version.trim())
        .join("build/luau")
}

#[test]
fn the_repl_keeps_what_was_typed() {
    let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/repl");
    let mut failures = Vec::new();
    let mut ran = 0;
    for entry in std::fs::read_dir(&dir).unwrap() {
        let path = entry.unwrap().path();
        if path.extension().is_none_or(|e| e != "in") {
            continue;
        }
        let input = std::fs::read_to_string(&path).unwrap();
        let mut child = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("repl")
            .env("RIVET_LUAU", luau_binary())
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .spawn()
            .unwrap();
        child
            .stdin
            .take()
            .unwrap()
            .write_all(input.as_bytes())
            .unwrap();
        let out = child.wait_with_output().unwrap();
        assert!(
            out.status.success(),
            "{}",
            String::from_utf8_lossy(&out.stderr)
        );
        let said = String::from_utf8_lossy(&out.stdout).replace("\r\n", "\n");
        let expected = path.with_extension("out");
        if std::env::var_os("RIVET_ACCEPT").is_some() {
            std::fs::write(&expected, &said).unwrap();
        } else if std::fs::read_to_string(&expected).unwrap_or_default() != said {
            failures.push(format!(
                "{}: the REPL said\n{said}\nnot what {} holds",
                path.display(),
                expected.display()
            ));
        }
        ran += 1;
    }
    assert!(ran > 0, "no REPL session in tests/repl");
    assert!(failures.is_empty(), "{}", failures.join("\n\n"));
}

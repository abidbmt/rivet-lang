//! The decisions: decisions.md is closed, and every entry since is a file of
//! its own in decisions/, named by when it was written, so two pull requests
//! never write the same lines (decisions/README.md).

use std::path::{Path, PathBuf};

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

/// The last day decisions.md takes entries: pull requests open when it
/// closed wrote theirs there.
const CLOSED: &str = "2026-12-15";

/// `2026-12-15` at the start of `s`, if it is a date.
fn date(s: &str) -> Option<&str> {
    let d = s.get(..10)?;
    let shape = d.bytes().enumerate().all(|(i, b)| {
        if i == 4 || i == 7 {
            b == b'-'
        } else {
            b.is_ascii_digit()
        }
    });
    shape.then_some(d)
}

/// An entry's title line: its date, two spaces, and words.
fn title(line: &str) -> Option<&str> {
    let d = date(line)?;
    let rest = line[10..].strip_prefix("  ")?;
    (!rest.trim().is_empty() && !rest.starts_with(' ')).then_some(d)
}

#[test]
fn decisions_md_takes_no_new_entries() {
    let text = std::fs::read_to_string(repo().join("decisions.md")).unwrap();
    let late: Vec<&str> = text
        .lines()
        .filter(|l| title(l).is_some_and(|d| d > CLOSED))
        .collect();
    assert!(
        late.is_empty(),
        "decisions.md is closed; an entry goes in decisions/ as a file of its own \
         (decisions/README.md), and `python3 tools/catch-up.py` moves these:\n{}",
        late.join("\n")
    );
}

#[test]
fn every_decision_is_a_file_named_by_when_it_was_written() {
    let dir = repo().join("decisions");
    let mut wrong = Vec::new();
    let mut seen = 0;
    for entry in std::fs::read_dir(&dir).unwrap() {
        let path = entry.unwrap().path();
        let name = path.file_name().unwrap().to_string_lossy().to_string();
        if name == "README.md" {
            continue;
        }
        seen += 1;
        // 2026-12-15-0421-one-file-per-decision.md
        let words = name.strip_suffix(".md").and_then(|n| n.get(16..));
        let named = date(&name).is_some()
            && name.as_bytes().get(10) == Some(&b'-')
            && name.get(11..15).is_some_and(|t| {
                t.bytes().all(|b| b.is_ascii_digit()) && &t[..2] < "24" && &t[2..] < "60"
            })
            && name.as_bytes().get(15) == Some(&b'-')
            && words.is_some_and(|w| {
                !w.is_empty()
                    && w.split('-').all(|p| {
                        !p.is_empty()
                            && p.bytes()
                                .all(|b| b.is_ascii_lowercase() || b.is_ascii_digit())
                    })
            });
        if !named {
            wrong.push(format!(
                "{name}: name it `YYYY-MM-DD-HHMM-a-few-words.md`, the UTC time it was written"
            ));
            continue;
        }
        let text = std::fs::read_to_string(&path).unwrap();
        let mut lines = text.lines();
        let first = lines.next().unwrap_or("");
        match title(first) {
            Some(d) if d == &name[..10] => {}
            Some(_) => wrong.push(format!("{name}: its title line's date is not its name's")),
            None => wrong.push(format!(
                "{name}: the first line is the date, two spaces and the title"
            )),
        }
        let keys: Vec<&str> = lines
            .filter_map(|l| {
                let l = l.strip_prefix("  ")?;
                ["before:", "after:", "why:", "undo:"]
                    .into_iter()
                    .find(|k| l.starts_with(k))
            })
            .collect();
        if keys != ["before:", "after:", "why:", "undo:"] {
            wrong.push(format!(
                "{name}: an entry has `  before:`, `  after:`, `  why:` and `  undo:`, in that order, once each"
            ));
        }
        if text.lines().filter(|l| title(l).is_some()).count() > 1 {
            wrong.push(format!("{name}: one entry a file"));
        }
    }
    assert!(seen > 0, "decisions/ holds no entry");
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}

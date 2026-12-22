//! `anvil fix` rewrites each form Anvil changed as Anvil writes it now, and
//! once the game checks, each warning whose fix is sure: tests/fix/game
//! holds every old form that has a fix and every such warning, across two
//! files, and tests/fix/fixed what `anvil fix` makes of it, which checks
//! with no error and no warning; game.out is what it prints.
//! `ANVIL_ACCEPT=1` writes fixed/ and game.out again.

use std::path::{Path, PathBuf};
use std::process::Command;

fn here() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("../tests/fix")
}

/// A fresh copy of the game in a folder of its own, named `game` there.
fn copy(tag: &str) -> PathBuf {
    let base = std::env::temp_dir().join(format!("anvil-fix-{tag}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&base);
    std::fs::create_dir_all(base.join("game")).unwrap();
    for name in names(&here().join("game")) {
        std::fs::copy(
            here().join("game").join(&name),
            base.join("game").join(&name),
        )
        .unwrap();
    }
    base
}

/// The files of a folder, by name, sorted.
fn names(dir: &Path) -> Vec<String> {
    let mut out: Vec<String> = std::fs::read_dir(dir)
        .unwrap()
        .map(|e| e.unwrap().file_name().to_string_lossy().into_owned())
        .collect();
    out.sort();
    out
}

/// `anvil <args>` run in `base`: whether it passed, and what it printed.
fn anvil(base: &Path, args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_anvil"))
        .args(args)
        .current_dir(base)
        .output()
        .unwrap();
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    (out.status.success(), text.replace('\\', "/"))
}

fn read(path: &Path) -> String {
    std::fs::read_to_string(path).unwrap_or_default()
}

/// What a file should hold: written there under `ANVIL_ACCEPT`.
fn expect(path: &Path, have: &str) {
    if std::env::var("ANVIL_ACCEPT").is_ok() {
        std::fs::create_dir_all(path.parent().unwrap()).unwrap();
        std::fs::write(path, have).unwrap();
    }
    assert_eq!(
        read(path),
        have,
        "{}: ANVIL_ACCEPT=1 cargo test --test fix",
        path.display()
    );
}

#[test]
fn every_old_form_is_rewritten() {
    let base = copy("game");
    let (ok, out) = anvil(&base, &["check", "game"]);
    assert!(!ok, "the old forms are errors:\n{out}");

    let (ok, out) = anvil(&base, &["fix", "game"]);
    assert!(ok, "{out}");
    expect(&here().join("game.out"), &out);
    // The files named as Rivet named them have Anvil's names.
    let fixed = names(&base.join("game"));
    assert_eq!(fixed, ["anvil.toml", "main.av", "moves.av", "older.av"]);
    for name in &fixed {
        expect(
            &here().join("fixed").join(name),
            &read(&base.join("game").join(name)),
        );
    }

    // What it wrote checks, in Anvil's layout, and has no old form left.
    let (ok, out) = anvil(&base, &["check", "game"]);
    assert!(ok, "{out}");
    let (ok, out) = anvil(&base, &["fmt", "--check", "game"]);
    assert!(ok, "{out}");
    let (ok, out) = anvil(&base, &["fix", "game"]);
    assert!(ok, "{out}");
    assert_eq!(out, "nothing to rewrite\n");
    let _ = std::fs::remove_dir_all(&base);
}

/// One file of a game is read with the game, and only it is written: the
/// errors left are the other file's, so its warnings' fixes wait until the
/// game checks.
#[test]
fn one_file_of_a_game() {
    let base = copy("one");
    // Only a whole game's fix renames its files.
    let (ok, out) = anvil(&base, &["fix", "game/main.av"]);
    assert!(!ok, "{out}");
    assert!(
        out.starts_with(
            "older.rivet:1:1: error[files]: Rivet is Anvil now: `older.rivet` is `older.av`"
        ),
        "{out}"
    );
    std::fs::rename(base.join("game/older.rivet"), base.join("game/older.av")).unwrap();
    std::fs::remove_file(base.join("game/rivet.toml")).unwrap();
    let (ok, out) = anvil(&base, &["fix", "game/main.av"]);
    assert!(!ok, "{out}");
    assert!(
        out.starts_with(
            "game/main.av:2:5: Write `anvil`\n\
             game/main.av:8:11: Write `on Garden.added`\n\
             game/main.av:32:22: Write `coin_pack.buy()`\n\
             game/main.av:55:13: Write `Step.cases`\n"
        ),
        "{out}"
    );
    assert!(out.contains("error[asset]: `Heavy.animate`"), "{out}");
    assert!(out.contains("error[flow]: `for` walks a struct"), "{out}");
    assert!(
        out.contains("error[twice]: `Step.all` writes every case"),
        "{out}"
    );
    assert!(out.ends_with("rewrote 4 old forms in 1 file\n"), "{out}");
    assert_eq!(
        read(&base.join("game/main.av")),
        read(&here().join("fixed/main.av"))
            .replace("a > b", "a >= b")
            .replace("math.lerp(low, high, 0.5)", "low + (high - low) * 0.5")
            .replace("[Step] = Step.cases", "[Step] = [.Walk, .Run, .Leap]")
    );
    assert_eq!(
        read(&base.join("game/moves.av")),
        read(&here().join("game/moves.av"))
    );
    let _ = std::fs::remove_dir_all(&base);
}

/// A file that is no game's, alone, and a folder of such files.
#[test]
fn a_file_alone() {
    let base = std::env::temp_dir().join(format!("anvil-fix-alone-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&base);
    std::fs::create_dir_all(base.join("walks")).unwrap();
    let old = "struct Countdown {\n    left: int\n\n    fn next(self) -> int? {\n        if self.left == 0 {\n            return nil\n        }\n\n        self.left -= 1\n        self.left + 1\n    }\n}\n\nfor n in Countdown(left: 3) {\n    print(n)\n}\n";
    std::fs::write(base.join("walks/countdown.av"), old).unwrap();
    let (ok, out) = anvil(&base, &["fix", "walks"]);
    assert!(ok, "{out}");
    assert_eq!(
        out,
        "walks/countdown.av:1:17: Say `struct Countdown: Iterator`\n\
         rewrote 1 old form in 1 file\n"
    );
    assert_eq!(
        read(&base.join("walks/countdown.av")),
        old.replacen("Countdown {", "Countdown: Iterator {", 1)
    );
    let (ok, out) = anvil(&base, &["check", "walks/countdown.av"]);
    assert!(ok, "{out}");
    let _ = std::fs::remove_dir_all(&base);
}

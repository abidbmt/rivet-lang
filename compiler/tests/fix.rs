//! `rivet fix` rewrites each form Rivet changed as Rivet writes it now, and
//! once the game checks, each warning whose fix is sure: tests/fix/game
//! holds every old form that has a fix, every such warning, and in
//! habits.rivet what other languages write and Rivet writes in one way, and tests/fix/fixed what `rivet fix` makes of it, which checks
//! with no error and no warning; game.out is what it prints.
//! `RIVET_ACCEPT=1` writes fixed/ and game.out again.

use std::path::{Path, PathBuf};
use std::process::Command;

fn here() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("../tests/fix")
}

/// A fresh copy of the game in a folder of its own, named `game` there.
fn copy(tag: &str) -> PathBuf {
    let base = std::env::temp_dir().join(format!("rivet-fix-{tag}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&base);
    std::fs::create_dir_all(base.join("game")).unwrap();
    for name in ["habits.rivet", "main.rivet", "moves.rivet"] {
        std::fs::copy(here().join("game").join(name), base.join("game").join(name)).unwrap();
    }
    base
}

/// `rivet <args>` run in `base`: whether it passed, and what it printed.
fn rivet(base: &Path, args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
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

/// What a file should hold: written there under `RIVET_ACCEPT`.
fn expect(path: &Path, have: &str) {
    if std::env::var("RIVET_ACCEPT").is_ok() {
        std::fs::create_dir_all(path.parent().unwrap()).unwrap();
        std::fs::write(path, have).unwrap();
    }
    assert_eq!(
        read(path),
        have,
        "{}: RIVET_ACCEPT=1 cargo test --test fix",
        path.display()
    );
}

#[test]
fn every_old_form_is_rewritten() {
    let base = copy("game");
    let (ok, out) = rivet(&base, &["check", "game"]);
    assert!(!ok, "the old forms are errors:\n{out}");

    let (ok, out) = rivet(&base, &["fix", "game"]);
    assert!(ok, "{out}");
    expect(&here().join("game.out"), &out);
    for name in ["habits.rivet", "main.rivet", "moves.rivet"] {
        expect(
            &here().join("fixed").join(name),
            &read(&base.join("game").join(name)),
        );
    }

    // What it wrote checks, in Rivet's layout, and has no old form left.
    let (ok, out) = rivet(&base, &["check", "game"]);
    assert!(ok, "{out}");
    let (ok, out) = rivet(&base, &["fmt", "--check", "game"]);
    assert!(ok, "{out}");
    let (ok, out) = rivet(&base, &["fix", "game"]);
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
    // A file that can't be read is told before what is wrong in the rest.
    std::fs::copy(
        here().join("fixed/habits.rivet"),
        base.join("game/habits.rivet"),
    )
    .unwrap();
    let (ok, out) = rivet(&base, &["fix", "game/main.rivet"]);
    assert!(!ok, "{out}");
    assert!(
        out.starts_with(
            "game/main.rivet:7:11: Write `on Garden.added`\n\
             game/main.rivet:30:22: Write `coin_pack.buy()`\n\
             game/main.rivet:67:13: Write `Step.cases`\n"
        ),
        "{out}"
    );
    assert!(out.contains("error[asset]: `Heavy.animate`"), "{out}");
    assert!(out.contains("error[flow]: `for` walks a struct"), "{out}");
    assert!(
        out.contains("error[twice]: `Step.all` writes every case"),
        "{out}"
    );
    assert!(out.ends_with("rewrote 6 old forms in 1 file\n"), "{out}");
    assert_eq!(
        read(&base.join("game/main.rivet")),
        read(&here().join("fixed/main.rivet"))
            .replace("a > b", "a >= b")
            .replace("(night and calls == 0)", "night and calls == 0")
            .replace("math.lerp(low, high, 0.5)", "low + (high - low) * 0.5")
            .replace("at = math.lerp(at, goal, 0.5)", "at += (goal - at) * 0.5")
            .replace("[Step] = Step.cases", "[Step] = [.Walk, .Run, .Leap]")
    );
    assert_eq!(
        read(&base.join("game/moves.rivet")),
        read(&here().join("game/moves.rivet"))
    );
    let _ = std::fs::remove_dir_all(&base);
}

/// A file that is no game's, alone, and a folder of such files.
#[test]
fn a_file_alone() {
    let base = std::env::temp_dir().join(format!("rivet-fix-alone-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&base);
    std::fs::create_dir_all(base.join("walks")).unwrap();
    let old = "struct Countdown {\n    left: int\n\n    fn next(self) -> int? {\n        if self.left == 0 {\n            return nil\n        }\n\n        self.left -= 1\n        self.left + 1\n    }\n}\n\nfor n in Countdown(left: 3) {\n    print(n)\n}\n";
    std::fs::write(base.join("walks/countdown.rivet"), old).unwrap();
    let (ok, out) = rivet(&base, &["fix", "walks"]);
    assert!(ok, "{out}");
    assert_eq!(
        out,
        "walks/countdown.rivet:1:17: Say `struct Countdown: Iterator`\n\
         rewrote 1 old form in 1 file\n"
    );
    assert_eq!(
        read(&base.join("walks/countdown.rivet")),
        old.replacen("Countdown {", "Countdown: Iterator {", 1)
    );
    let (ok, out) = rivet(&base, &["check", "walks/countdown.rivet"]);
    assert!(ok, "{out}");
    let _ = std::fs::remove_dir_all(&base);
}

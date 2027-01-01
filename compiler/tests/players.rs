//! Every player's side in a test: `rivet test` runs the client's program for
//! each player who joins, with a network between them and the server.
//!
//! `tests/players/` holds mistakes only a player's side shows, a program
//! each, with what `rivet test` says of it in `x.out`: on a perfect network,
//! and at a ping of 150 ms with 2% lost. `right/x.rivet` does the same job
//! without the mistake, and passes on both.
//!
//! | The mistake | The program |
//! |---|---|
//! | A client changes a part, and the server is to see it | `own-change` |
//! | A client reads what it was never sent | `never-sent` |
//! | A file's variable, read on both sides | `both-sides`, which doesn't compile |
//! | A Luau package's variable, on both sides | `package` |
//! | A client's variable, for two players | `two-players` |
//! | What was sent first arrives second | `order` |
//! | A player joins after it was sent | `late` |
//! | A player leaves with it on its way | `leaves` |
//!
//! `RIVET_ACCEPT=1` writes each `x.out` again; then read the diff.

use std::path::{Path, PathBuf};
use std::process::Command;
use std::time::Duration;

use rivet::optimize::Level;
use rivet::source::SourceFile;
use rivet::standin::{Sides, UNFINISHED, run_with};

const NETWORKS: [&[&str]; 2] = [&[], &["--ping", "150", "--loss", "2"]];

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn luau_binary() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return p.into();
    }
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    home.join(version.trim()).join("build/luau")
}

/// Runs `rivet test <args> <program>` in the repository: whether it passed,
/// and all it said.
fn rivet_test(args: &[&str], program: &str) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("test")
        .args(args)
        .arg(program)
        .current_dir(repo())
        .env("RIVET_LUAU", luau_binary())
        .output()
        .unwrap();
    let said = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stderr),
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(
        !said.contains("where it fails itself"),
        "the stand-in server has a fault of its own:\n{said}"
    );
    (out.status.success(), said.replace("\r\n", "\n"))
}

/// What each network makes of a program, as its `x.out` holds it.
fn on_each_network(program: &str) -> String {
    let mut said = String::new();
    for network in NETWORKS {
        let (_, text) = rivet_test(network, program);
        let mut asked = network.join(" ");
        if !asked.is_empty() {
            asked.push(' ');
        }
        said.push_str(&format!("$ rivet test {asked}{program}\n{text}\n"));
    }
    said
}

#[test]
fn each_mistake_is_caught() {
    let accept = std::env::var_os("RIVET_ACCEPT").is_some();
    let mut wrong = Vec::new();
    for name in [
        "own-change",
        "never-sent",
        "both-sides",
        "package",
        "two-players",
        "order",
        "late",
        "leaves",
    ] {
        let program = if name == "package" {
            format!("tests/players/{name}")
        } else {
            format!("tests/players/{name}.rivet")
        };
        let said = on_each_network(&program);
        let (caught, _) = rivet_test(NETWORKS[1], &program);
        assert!(!caught, "{name}: its test passed at 150 ms:\n{said}");
        let path = repo().join(format!("tests/players/{name}.out"));
        if accept {
            std::fs::write(&path, &said).unwrap();
        } else if std::env::var_os("RIVET_LUCK").is_some() {
            // How often a mistake shows, and so what is printed, is luck too.
        } else if std::fs::read_to_string(&path)
            .unwrap()
            .replace("\r\n", "\n")
            != said
        {
            wrong.push(format!("{name}.out differs; Rivet says:\n{said}"));
        }
    }
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}

#[test]
fn without_the_mistake_it_passes() {
    for file in std::fs::read_dir(repo().join("tests/players/right")).unwrap() {
        let name = file.unwrap().file_name().into_string().unwrap();
        for network in NETWORKS {
            let (passed, said) = rivet_test(network, &format!("tests/players/right/{name}"));
            assert!(passed, "right/{name} with {network:?}:\n{said}");
        }
    }
}

/// What the real app answered on 31 December 2026 (`tests/player/`), our own player's side answers too, but for what
/// `otherwise.txt` names with its reason.
#[cfg(unix)]
#[test]
fn a_players_side_answers_as_the_app_did() {
    let out = Command::new("python3")
        .args(["tests/player/ask.py", "held"])
        .current_dir(repo())
        .env("RIVET", env!("CARGO_BIN_EXE_rivet"))
        .env("RIVET_LUAU", luau_binary())
        // The app was asked once, on a line that carried everything at once. A bad one only brings some of it later.
        .env_remove("RIVET_LUCK")
        .output()
        .expect("python3 runs it");
    assert!(
        out.status.success(),
        "`python3 tests/player/ask.py held` asks it alone:\n{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
}

/// `coin-field`'s players' sides hold what Roblox shows them and play what
/// they are told; Fray's draw its fights. `--verbose` counts
/// what crossed the network, so a run that went another way would show.
#[test]
fn games_play_the_same_twice_on_a_bad_network() {
    for game in ["coin-field", "fray"] {
        let args = ["--verbose", "--ping", "150", "--loss", "2"];
        let program = format!("examples/{game}");
        let (first, second) = std::thread::scope(|s| {
            let first = s.spawn(|| rivet_test(&args, &program));
            let second = rivet_test(&args, &program);
            (first.join().unwrap(), second)
        });
        assert!(first.0, "{game}:\n{}", first.1);
        assert!(first.1.contains("'s side: "), "{game}:\n{}", first.1);
        assert_eq!(first.1, second.1, "{game} went two ways");
    }
}

/// `--pause 300`: now and then nothing arrives for 0.3 seconds, on either
/// end, and then all of it, in order. Without it no silence is longer than a
/// frame.
#[test]
fn a_line_stops_now_and_then() {
    let program = "tests/players/stops.rivet";
    for (args, silences) in [
        (&["--verbose"][..], "0 silences, the longest 0.02 s"),
        (
            &["--verbose", "--pause", "300"],
            "3 silences, the longest 0.32 s",
        ),
    ] {
        let (passed, said) = rivet_test(args, program);
        assert!(passed, "{args:?}:\n{said}");
        for who in ["she", "the server"] {
            let line = format!("{who}: 1800 heard, in order: true; {silences}");
            assert!(said.contains(&line), "no `{line}` in:\n{said}");
        }
        let told = said.contains("its line stopped 3 times");
        assert_eq!(told, args.len() > 1, "{said}");
    }
    let (_, said) = rivet_test(&["--pause", "5000"], program);
    assert!(said.contains("as in `--pause 300`"), "{said}");
}

/// Roblox stops a script that goes on for seconds without a wait. Here that
/// takes minutes, since a whole war in one test may, but it ends too, and says
/// where.
#[test]
fn a_loop_without_an_end_is_stopped() {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(["test", "tests/players/endless.rivet"])
        .current_dir(repo())
        .env("RIVET_LUAU", luau_binary())
        .env("RIVET_PATIENCE", "2")
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&out.stdout) + String::from_utf8_lossy(&out.stderr);
    assert!(!out.status.success(), "{said}");
    for line in [
        "endless.rivet:5: exhausted allowed execution time",
        "2 tests: 1 passed, 1 failed",
    ] {
        assert!(said.contains(line), "no `{line}` in:\n{said}");
    }
}

#[test]
fn coverage_counts_the_players_side() {
    let (_, said) = rivet_test(&["--coverage"], "tests/players/two-players.rivet");
    assert!(
        said.contains("on the players' sides, coverage: 3 of 3 lines ran"),
        "{said}"
    );
    // The server's lines are counted too, without the test's own.
    assert!(said.contains("\ncoverage: 3 of 3 lines ran"), "{said}");
}

/// One test alone, or with its lines counted, packs what it sends as both
/// sides read it: its server and its players come from one compile.
#[test]
fn one_test_alone_passes_as_it_does_among_all() {
    let program = "tests/players/right/packed.rivet";
    for args in [
        &["--only", "near"][..],
        &["--only", "farther"],
        &["--coverage"],
    ] {
        let (passed, said) = rivet_test(args, program);
        assert!(passed, "{args:?}: {said}");
        // `twice` ran, and so did its line.
        let all = "on the players' sides, coverage: 8 of 8 lines ran";
        assert!(args.len() == 2 || said.contains(all), "{said}");
    }
}

#[test]
fn a_network_is_a_ping_and_a_loss() {
    for (args, why) in [
        (["--ping", "fast"], "--ping"),
        (["--loss", "100"], "--loss"),
        (["--ping", "-1"], "--ping"),
    ] {
        let (passed, said) = rivet_test(&args, "tests/players/right/late.rivet");
        assert!(!passed && said.contains(why), "{args:?}: {said}");
    }
}

/// What a passing test printed is said to be there, and shown when asked.
#[test]
fn a_passing_tests_prints_are_told() {
    let text = r#"fn greet(name: string) {
    print("hello, {name}")
}

test("off Roblox") {
    greet("nobody")
}

test("with a player") {
    let ana = await join("Ana")
    greet(ana.Name)
}

test("in silence") {
    expect(1 + 1 == 2)
}
"#;
    let dir = std::env::temp_dir().join(format!("rivet-prints-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let game = dir.join("prints.rivet");
    std::fs::write(&game, text).unwrap();
    let game = game.to_str().unwrap();
    let (passed, said) = rivet_test(&[], game);
    assert!(passed && !said.contains("hello"), "{said}");
    assert!(
        said.ends_with("2 tests printed something: --verbose shows it\n"),
        "{said}"
    );
    let (_, said) = rivet_test(&["--verbose"], game);
    assert!(
        said.contains("hello, Ana") && said.contains("hello, nobody"),
        "{said}"
    );
    assert!(!said.contains("printed something"), "{said}");
    std::fs::remove_dir_all(&dir).unwrap();
}

/// A test that outlasts `Sides::patience` is given up, which is no failure,
/// and the tests beside it say what they always do.
#[test]
fn a_test_can_be_given_up() {
    let text = r#"test("short") {
    let ana = await join("Ana")
    expect(ana.Name == "Ana")
}

test("wrong") {
    let ana = await join("Ana")
    expect(ana.Name == "Ben")
}

test("endless") {
    let ana = await join("Ana")
    var steps = 0
    while steps >= 0 { steps += 1 }
    expect(ana.Name == "Ana")
}
"#;
    let file = SourceFile::alone("patience.rivet", text);
    let plan = rivet::plan_tests(&file, Level::O1, false)
        .unwrap_or_else(|d| panic!("{}", rivet::diag::render_all(&d, &file)))
        .unwrap();
    let (module, names) = plan.roblox.unwrap();
    let sides = Sides {
        patience: Some(Duration::from_secs(3)),
        ..Default::default()
    };
    let (outcomes, _) = run_with(&module, Some(&sides), &names, &luau_binary()).unwrap();
    let went: Vec<_> = outcomes
        .iter()
        .map(|o| (o.name.as_str(), o.passed, o.detail == UNFINISHED))
        .collect();
    assert_eq!(
        went,
        [
            ("short", true, false),
            ("wrong", false, false),
            ("endless", true, true)
        ]
    );
}

/// `tools/watch.py` writes down what a player sees for the pictures and films,
/// by changing the test server's own text: a small game is played in each way
/// that it can be watched. It stands in for Luau with a shell's script, which
/// Windows doesn't run.
#[cfg(unix)]
#[test]
fn a_player_can_be_watched_in_every_way() {
    let watch = Path::new(env!("CARGO_MANIFEST_DIR")).join("../tools/watch.py");
    let out = Command::new("python3")
        .arg(watch)
        .arg("--tries")
        .env("RIVET", env!("CARGO_BIN_EXE_rivet"))
        .output()
        .expect("python3 runs tools/watch.py");
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
}

//! The numbers of a play build, the one `rivet dev` sends to Studio, changed
//! while `tests/numbers/`'s match runs: on the server and on a player's side,
//! at one step on both, on a perfect network and on a bad one. Its tests ask
//! for a change as Rivet's plugin does, with the names this puts places for.
//! Then the plugin itself plays it, in the server and in each client, with a
//! made-up `rivet dev` (`studio/match.luau`).

use std::path::{Path, PathBuf};

use rivet::numbers::{Number, When};
use rivet::optimize::Level;
use rivet::standin::{Network, Sides};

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

/// `tests/numbers/` as `rivet dev` builds it.
fn game() -> rivet::source::SourceFile {
    let mut file = rivet::project::load(&repo().join("tests/numbers")).unwrap();
    file.in_studio = Some("rivet/numbers".into());
    file
}

/// The test's `change("SPEED=12;...")` as what the plugin asks for: every
/// number's value, in their order.
fn asked(module: &str, numbers: &[Number]) -> String {
    let mut out = String::new();
    for line in module.lines() {
        let Some((before, rest)) = line.split_once("change(\"") else {
            out.push_str(line);
            out.push('\n');
            continue;
        };
        let end = rest.rfind("\")").unwrap();
        let mut values: Vec<f64> = numbers.iter().map(|n| n.value).collect();
        for one in rest[..end].replace("\\\"", "\"").split(';') {
            let (name, value) = one.rsplit_once('=').unwrap();
            let at = numbers.iter().position(|n| n.name == name);
            values[at.unwrap_or_else(|| panic!("no number `{name}`"))] = value.parse().unwrap();
        }
        let list: Vec<String> = values.iter().map(|v| v.to_string()).collect();
        out.push_str(&format!(
            "{before}change(\"{}\\n{}\"){}\n",
            rivet::numbers::CODE,
            list.join(" "),
            &rest[end + 2..]
        ));
    }
    out
}

fn plays(network: Network) {
    match_of(&game(), network, 3, |_, _, _| {});
}

/// Plays a game's tests, each with its players' sides; `with` may first change
/// the server's and the client's Luau.
fn match_of(
    file: &rivet::source::SourceFile,
    network: Network,
    tests: usize,
    with: impl Fn(&mut String, &mut String, &[Number]),
) {
    let sides = rivet::compile_test_sides(file, Level::O1)
        .unwrap_or_else(|d| panic!("{}", rivet::diag::render_all(&d, file)));
    let mut client = sides.client.unwrap();
    client.text = client.text.replace(&sides.code, rivet::numbers::CODE);
    let plan = rivet::plan_tests(file, Level::O1, false)
        .unwrap_or_else(|d| panic!("{}", rivet::diag::render_all(&d, file)))
        .unwrap();
    let (mut module, names) = plan.roblox.unwrap();
    module.text = asked(&module.text, &sides.numbers);
    with(&mut module.text, &mut client.text, &sides.numbers);
    let sides = Sides {
        client: Some(&client),
        network,
        ..Default::default()
    };
    let (outcomes, _) =
        rivet::standin::run_with(&module, Some(&sides), &names, &luau_binary()).unwrap();
    assert_eq!(outcomes.len(), tests);
    assert!(
        outcomes.iter().all(|o| o.passed && !o.skipped),
        "{}",
        rivet::tests::report(&outcomes)
    );
}

#[test]
fn numbers_change_in_a_match() {
    plays(Network::default());
}

#[test]
fn numbers_change_at_one_step_on_a_bad_network() {
    for ping in [50.0, 150.0, 400.0] {
        plays(Network { ping, loss: 0.0 });
    }
}

/// The same tests, and one more, with the numbers going the whole way:
/// `rivet dev`, the plugin in the server, the match, and the plugin in the
/// client with the panel on the player's screen.
#[test]
fn the_plugin_takes_numbers_to_a_match_and_back() {
    let read = |path: &str| std::fs::read_to_string(repo().join(path)).unwrap();
    let text = format!(
        "{}\n{}",
        read("tests/numbers/main.rivet"),
        read("compiler/tests/studio/match.rivet")
    );
    let mut file = rivet::project::load_files(vec![("main.rivet".to_string(), text)])
        .unwrap_or_else(|_| panic!("the game doesn't load"));
    file.in_studio = Some("rivet/numbers".into());
    let root = std::env::temp_dir();
    for ping in [0.0, 150.0] {
        match_of(
            &file,
            Network { ping, loss: 0.0 },
            4,
            |server, client, numbers| {
                let mut tune = rivet::tune::Tune::new(&root, &root.join("rivet-no-build"));
                tune.built(rivet::tune::Build {
                    file: &file,
                    numbers,
                    code: rivet::numbers::CODE,
                    rest: "",
                    kept: "",
                });
                let studio = read("compiler/tests/studio/match.luau")
                    .replace("RIVET_SAID", &tune.json(0).write())
                    .replace("RIVET_PANEL", rivet::sync::PANEL_SOURCE);
                let plugin = format!(
                    "do (function()\n{studio}\n{}\nend)() end\n",
                    rivet::sync::PLUGIN_SOURCE
                );
                let ask = "FindFirstChild(\"RivetNumbersAsk\")";
                assert!(server.contains(ask), "`change` asks otherwise");
                *server = format!("{plugin}{}", server.replace(ask, "FindFirstChild(\"Dev\")"));
                *client = format!("{plugin}{client}");
            },
        );
    }
}

#[test]
fn each_number_says_when_it_shows() {
    let file = game();
    let numbers = rivet::compile_test_sides(&file, Level::O1)
        .unwrap_or_else(|d| panic!("{}", rivet::diag::render_all(&d, &file)))
        .numbers;
    let when = |name: &str| {
        let n = numbers.iter().find(|n| n.name == name);
        n.unwrap_or_else(|| panic!("no number `{name}`")).when
    };
    assert_eq!(when("SPEED"), When::Now);
    assert_eq!(when("COINS"), When::Start);
    assert_eq!(when("Coin.worth"), When::New);
    assert_eq!(when("GUNS[1].damage"), When::Now);
    assert_eq!(when("Handling.back"), When::Now);
    // `Press()` is made of the framework's own defaults, which aren't the game's.
    for n in &numbers {
        let part = &file.parts[file.part_at(n.span.start)].name;
        assert_eq!(part, "main.rivet", "{}", n.name);
    }
    // Written as in the file, and in its order.
    let back = numbers.iter().find(|n| n.name == "Handling.back").unwrap();
    assert_eq!(
        &file.text[back.span.start as usize..back.span.end as usize],
        "-0.25"
    );
    assert!(
        numbers
            .windows(2)
            .all(|w| w[0].span.start < w[1].span.start)
    );
}

/// Only a build for Studio opens its numbers, and only their table tells two
/// builds with other numbers apart.
#[test]
fn only_the_table_tells_other_numbers_apart() {
    let mut file = game();
    let sides = |f: &rivet::source::SourceFile| {
        rivet::compile_test_sides(f, Level::O1)
            .unwrap_or_else(|d| panic!("{}", rivet::diag::render_all(&d, f)))
    };
    let first = sides(&file);
    file.text = file.text.replace("let SPEED = 10", "let SPEED = 99");
    file.text = file
        .text
        .replace("back: number = -0.25", "back: number = -0.75");
    let second = sides(&file);
    assert_eq!(first.code, second.code);
    assert_ne!(first.server.text, second.server.text);
    file.text = file.text.replace("SPEED / 60", "SPEED / 61");
    assert_ne!(first.code, sides(&file).code);

    file.in_studio = None;
    let published = sides(&file);
    assert!(published.numbers.is_empty());
    for text in [published.server.text, published.client.unwrap().text] {
        for word in ["rivet_n[", "rivet_tune", "numbers_at", "RivetCode"] {
            assert!(!text.contains(word), "a published game holds `{word}`");
        }
    }
}

/// A step may change every number, so what a loop of steps read out of a
/// struct before one is read again after it.
#[test]
fn a_loop_of_steps_reads_its_numbers_again() {
    let mut file = rivet::project::load_files(vec![(
        "main.rivet".to_string(),
        "use rivet.numbers.{numbers_at}

struct Gun {
    damage: int = 30
}

let GUN = Gun()
var total = 0

fn steps() {
    for i in 1..100 {
        numbers_at(\"walk\", i)
        total += GUN.damage
    }
}

steps()
print(\"{total}\")
"
        .to_string(),
    )])
    .unwrap_or_else(|_| panic!("the program doesn't load"));
    let steps = |file: &rivet::source::SourceFile| {
        let text = rivet::compile_test_sides(file, Level::O1)
            .unwrap_or_else(|d| panic!("{}", rivet::diag::render_all(&d, file)))
            .server
            .text;
        let from = text.find("for i = 1, 100 do").expect(&text);
        let until = from + text[from..].find("end").unwrap();
        text[from..until].to_string()
    };
    assert!(!steps(&file).contains("GUN.damage"), "read once, before");
    file.in_studio = Some("rivet/check".into());
    let text = steps(&file);
    assert!(text.contains("GUN.damage"), "{text}");
}

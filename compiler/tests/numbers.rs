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
        plays(Network {
            ping,
            ..Default::default()
        });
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
            Network {
                ping,
                ..Default::default()
            },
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

/// A place made with `rivet place --sliders`: the panel in the match, with
/// the few numbers the game chose, no `rivet dev`, and a line in the output
/// for each number let go.
#[test]
fn a_place_has_sliders_of_its_own() {
    let read = |path: &str| std::fs::read_to_string(repo().join(path)).unwrap();
    let dir = sliders_game("match", CHOSEN);
    let text = format!(
        "{}\n{}",
        read("tests/numbers/main.rivet"),
        read("compiler/tests/studio/sliders.rivet")
    );
    std::fs::write(dir.join("main.rivet"), text).unwrap();
    let mut file = rivet::project::load(&dir).unwrap();
    file.sliders = true;
    for ping in [0.0, 150.0] {
        match_of(
            &file,
            Network {
                ping,
                ..Default::default()
            },
            4,
            |server, client, numbers| {
                let code = rivet::numbers::CODE;
                let (on_server, on_client) =
                    rivet::tune::sliders::scripts(&dir, "numbers", &file, numbers, code).unwrap();
                let studio = read("compiler/tests/studio/match.luau")
                    .replace(
                        "RIVET_SAID",
                        "{\"values\":\"0\",\"seq\":1,\"listed\":1,\"code\":\"\"}",
                    )
                    .replace("RIVET_PANEL", rivet::sync::PANEL_SOURCE);
                // The scripts of a place start beside the game's own.
                let with = |script: &str| {
                    format!(
                        "do (function()\n{studio}\ntask.spawn(function()\n{script}\nend)\nend)() end\n"
                    )
                };
                *server = format!("{}{server}", with(&on_server[0].source));
                *client = format!("{}{client}", with(&on_client[0].source));
            },
        );
    }
}

const CHOSEN: &str = "[sliders]
\"GUNS[1].damage\" = \"What the rifle takes\"
SPEED = \"How fast you go\"
\"Coin.worth\" = \"What a coin is worth, 1 to 9\"
";

/// A copy of `tests/numbers/` with a `rivet.toml` of its own.
fn sliders_game(name: &str, toml: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("rivet-sliders-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let from = repo().join("tests/numbers/main.rivet");
    std::fs::copy(from, dir.join("main.rivet")).unwrap();
    std::fs::write(dir.join("rivet.toml"), toml).unwrap();
    dir
}

/// The scripts of sliders are in the place that asked for them alone: every
/// other is the same to the byte.
#[test]
fn only_a_place_that_asks_has_sliders() {
    use rivet::project::{For, place, place_for, read_place, script_source};
    let dir = sliders_game("place", "");
    let build = |who| {
        let out = match who {
            For::Players => place(&dir, Level::O1, None, false),
            who => place_for(&dir, Level::O1, None, false, who),
        };
        std::fs::read(out.unwrap_or_else(|e| panic!("{e}")).place).unwrap()
    };
    let plain = build(For::Players);
    std::fs::write(dir.join("rivet.toml"), CHOSEN).unwrap();
    let sliders = build(For::Trying);
    assert!(plain == build(For::Players), "a place for players changed");

    let server = ["ServerScriptService", "Rivet", "Rivet sliders"];
    let client = [
        "StarterPlayer",
        "StarterPlayerScripts",
        "Rivet",
        "Rivet sliders",
    ];
    let main = ["ServerScriptService", "Rivet", "main"];
    let (plain, sliders) = (read_place(&plain).unwrap(), read_place(&sliders).unwrap());
    for path in [&server[..], &client[..]] {
        assert!(script_source(&plain, path).is_none());
        let source = script_source(&sliders, path).unwrap();
        assert!(source.contains("IsStudio()"), "{source}");
        assert!(!source.contains("RIVET_SAID"));
    }
    let panel = script_source(&sliders, &client).unwrap();
    for part in [
        r#""rank":3,"says":"What a coin is worth","fixed":true"#,
        r#""low":1,"high":9"#,
    ] {
        assert!(panel.contains(part), "no {part} in {panel}");
    }
    assert!(!script_source(&plain, &main).unwrap().contains("rivet_n["));
    assert!(script_source(&sliders, &main).unwrap().contains("rivet_n["));
}

/// A number `[sliders]` can't show is an error that names its line.
#[test]
fn sliders_name_numbers_that_can_be_turned() {
    use rivet::project::{For, place_for};
    let said = |name: &str, toml: &str| {
        let dir = sliders_game(name, toml);
        let Err(e) = place_for(&dir, Level::O1, None, false, For::Trying) else {
            panic!("built with {toml}");
        };
        e
    };
    let e = said("gone", "[sliders]\n\"Pistol.damage\" = \"x\"\n");
    assert!(
        e.contains("line 2: no number is called `Pistol.damage`"),
        "{e}"
    );
    assert!(e.contains("there is `GUNS[1].damage`"), "{e}");
    let e = said("start", "[sliders]\nCOINS = \"How many coins\"\n");
    assert!(
        e.contains("line 2: `COINS` is read only as the match starts"),
        "{e}"
    );
    let e = said("ends", "[sliders]\nSPEED = \"How fast, 20 to 30\"\n");
    assert!(
        e.contains("line 2: `SPEED` is 10, which is not from 20 to 30"),
        "{e}"
    );
    let nine: String = (1..=9).map(|i| format!("a{i} = \"x\"\n")).collect();
    let e = said("nine", &format!("[sliders]\n{nine}"));
    assert!(e.contains("names 9 numbers, and at most 8"), "{e}");
}

/// Every game's `[sliders]` still names its numbers: a renamed one is found
/// here, not when a place is built for someone to play.
#[test]
fn every_game_with_sliders_has_its_numbers() {
    let mut games = Vec::new();
    for game in std::fs::read_dir(repo().join("examples")).unwrap() {
        let dir = game.unwrap().path();
        if std::fs::read_to_string(dir.join("rivet.toml")).is_ok_and(|t| t.contains("[sliders]")) {
            games.push(dir);
        }
    }
    assert!(games.len() >= 3, "{games:?}");
    std::thread::scope(|s| {
        for dir in &games {
            s.spawn(move || {
                let mut file = rivet::project::load(dir).unwrap();
                file.sliders = true;
                let sides = rivet::compile_test_sides(&file, Level::O1)
                    .unwrap_or_else(|_| panic!("{} doesn't compile", dir.display()));
                let chosen = rivet::tune::sliders::chosen(dir, &file, &sides.numbers)
                    .unwrap_or_else(|e| panic!("{e}"));
                assert!(!chosen.is_empty());
            });
        }
    });
}

/// An int goes by whole steps, unless the game writes an end with a point.
#[test]
fn an_end_with_a_point_gives_the_steps_between() {
    let toml = "[sliders]\nSPEED = \"How fast, 0 to 30\"\n\"Coin.worth\" = \"What it is worth, 0 to 9.0\"\n";
    let dir = sliders_game("steps", toml);
    let mut file = rivet::project::load(&dir).unwrap();
    file.sliders = true;
    let sides = rivet::compile_test_sides(&file, Level::O1).unwrap_or_else(|_| panic!("no"));
    let chosen = rivet::tune::sliders::chosen(&dir, &file, &sides.numbers).unwrap();
    assert_eq!(
        chosen.iter().map(|c| c.whole).collect::<Vec<_>>(),
        [sides.numbers[chosen[0].at].whole, false]
    );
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
    assert!(!steps(&file).contains("GUN[1]"), "read once, before");
    file.in_studio = Some("rivet/check".into());
    let text = steps(&file);
    assert!(text.contains("GUN[1]"), "{text}");
}

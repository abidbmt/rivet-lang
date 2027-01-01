//! The `rivet` command.

use std::path::{Path, PathBuf};
use std::process::{Command, ExitCode};

use rivet::optimize::Level;
use rivet::source::SourceFile;

const USAGE: &str = "\
usage:
  rivet setup                       put rivet, and the luau beside it, on your PATH, and
                                    install the VS Code extension beside it and Rivet's
                                    Studio plugin
  rivet update                      install the newest build from GitHub: rivet, luau, the
                                    VS Code extension and the Studio plugin, as `rivet setup` does
  rivet --version                   the numbered release this rivet is
  rivet new <folder> [<start>]      make a game to start from, with a GitHub workflow that
                                    checks and tests it: pad (the smallest), obby, round, or
                                    lobby, a lobby and a match, two places sharing code
  rivet dev [<project>] [-O0|-O1]   build and test the game, then again on every save;
                                    Rivet's Studio plugin puts each build in the open place
                                    by itself. Makes build/place.rbxl when there is none
  rivet play [<project>] [-O0|-O1]  `rivet dev`, then a playtest in Studio: in the Studio
                                    that has the game's place open, or in one it opens on
                                    build/place.rbxl. Studio's output follows, each line of
                                    the game's Luau named by its Rivet line. With a
                                    `rivet dev` of the game running, asks it instead
  rivet build <project> [-O0|-O1]   write the project's build folder
  rivet place <project> [-O0|-O1] [--template <place>] [--archive] [--sliders]
                                    build, then make build/place.rbxl and build/rivet.rbxm;
                                    with a template, a place file or a Roblox Archive, the
                                    place is it with Rivet's scripts put in; with --archive
                                    or an archive as the template, the place is
                                    build/place.rbx, an archive; with --sliders, whoever plays
                                    it in Studio turns the game's numbers on a panel, key I
  rivet publish <project> <place id> [--live] [--restart] [-O0|-O1]
                                    build into the place as it is on Roblox and upload it
                                    through Open Cloud: a saved version, or with --live a
                                    published one; --restart then moves players on older
                                    versions to it. The key is $ROBLOX_API_KEY
  rivet publish <package>           check a Rivet package and put this version of it in the
                                    registry its rivet.toml names, where games add it as
                                    `rivet:scope/name`
  rivet products <project> <place id>
                                    make the game's developer products, each `@product`, in
                                    the place's game through Open Cloud, or change them to
                                    match the code, and write their ids into rivet.lock,
                                    which every build reads. `rivet publish` does it first
  rivet errors <project> [<versions>]
                                    the live errors and crashed servers of the last versions
                                    published from here
                                    (3 unless given), from server and client logs, named by
                                    the Rivet lines each version was built from
  rivet logs <project> [<versions>]  the live prints and warnings of the same versions, each
                                    kind once by its template, with how many, the latest
                                    values and the Rivet line that writes it
  rivet assets <project>            what each file an asset struct names with @file costs a
                                    phone, whose it is and where it stands: a model's
                                    triangles, a picture's memory, and the fullest view
  rivet assets <project> <place id>  upload each file an asset struct names with @file that
                                    isn't on Roblox yet, or changed, as the owner of the
                                    place's game, and keep its id in assets.lock; `rivet
                                    publish` does it first
  rivet assets <project> --look     lay out each picture that would go up, also those inside
                                    a model, as Roblox judges them; nothing goes up before
                                    somebody has looked and said the word under them:
                                    rivet assets <project> --seen <word>
  rivet assets <project> --check    ask Roblox about every file in assets.lock again, since
                                    it can refuse one later
  rivet data <project> <place id> <saved struct> <user id> [<field> = <value>] [--studio]
                                    a player's save, as the game in that place keeps it, read
                                    through Open Cloud and shown as Rivet writes it; with a
                                    field and a value, change it, unless the player is in a
                                    server of the game, which would save over the change;
                                    with --studio, the save Studio's playtests keep instead
  rivet add [<project>] <package> [as <name>]
                                    add a package to the game: Wally's `scope/name`, with
                                    `@1.2` for a version, for a Luau package; for a Rivet
                                    one, `rivet:scope/name` from the game's registry, a
                                    folder, or a git address (`#tag` for a tag). Its code
                                    then writes `use <name>`, by default the package's own
                                    name. rivet.toml asks for it, rivet.lock pins it
  rivet remove [<project>] <name>   take a package out of the game
  rivet outdated [<project>] [<name>...] [--update | --latest]
                                    each package behind: the version rivet.lock holds, the
                                    newest its requirement fits and the latest; --update
                                    moves each to what fits, --latest to the latest, raising
                                    its requirement in rivet.toml
  rivet convert <luau game> <folder> [--keep <path>]...
                                    write a Luau game, laid out as Rojo lays it or a place
                                    file (.rbxl), again in Rivet, in a new folder; a file
                                    that can't be written in Rivet stays Luau under
                                    <folder>/place/, used from the Rivet by its path, as
                                    --keep keeps one by its path in the place
                                    (ServerScriptService/Modules/Shop); a place file's
                                    world is kept there too
  rivet run <file.rivet> [-O0|-O1]  compile and run off Roblox, on Luau's own runtime
  rivet test <project|file.rivet> [-O0|-O1] [--only <words|file.rivet>] [--verbose]
             [--coverage|--roblox [--next|--switches]] [--ping <ms>] [--loss <%>] [--pause <ms>]
                                    run the program's tests off Roblox, or those with the
                                    words in their name, or of one file, each on its own,
                                    those that reach Roblox on Rivet's stand-in server;
                                    each player who joins has their client's program run
                                    for them, --ping <ms> away with --loss <%> of what is
                                    sent lost, or next to the server; with --pause <ms>
                                    their line stops for so long about every ten seconds;
                                    with --coverage, list the lines no test ran; with
                                    --roblox, the tests that reach Roblox on a real server
                                    of the test place too, through Open Cloud, where the
                                    stand-in must give the same outcome, and the Roblox
                                    they ran on; --next runs them with each switch the
                                    place leaves at Default turned on, saved as a version
                                    of the scratch place (or of the test place, then saved
                                    back), and names the switch a failure needs;
                                    --switches runs them in eight places, in which each
                                    two switches meet both on, both off and one of each,
                                    and names those a failure needs; --verbose
                                    shows what each test printed and the bytes the server
                                    sent each player, and with --roblox the place's
                                    switches for changes Roblox rolls out
  rivet test --random [<time>] <project|file.rivet> [--play <n>|--from <n>] [--players <n>]
             [--ping <ms>] [--loss <%>] [--at-once <n>]
                                    the game plays itself for a minute, or 10m or 8h:
                                    players join, act and leave at random, up to 200 or
                                    --players, and each fault found is cut down to a test
                                    that shows it; --play <n> plays one again by its number
  rivet test --random --minutes <n> <project|file.rivet> [--players <n>] [--ping <ms>] [--loss <%>]
                                    one play that lasts <n> of the game's minutes, with one
                                    player here to its end: a line for each of what is held
                                    then, and from 45 minutes on what never stops growing
  rivet repl                        type Rivet, see what it gives: each entry is checked and
                                    run with those kept before it, on Rivet's stand-in
                                    server; a value on its own is shown with its type.
                                    :list, :drop, :clear, :save <file>, :quit
  rivet story <project|file.rivet> [<name>] [--pictures <folder>] [-O0|-O1]
                                    show the program's stories, or the one named, on Rivet's
                                    stand-in server: each Instance of its screen a line,
                                    with its text, place and size
  rivet bench <project|file.rivet> [-O0|-O1] [--only <words|file.rivet>] [--seconds <n>]
                                    time the program's benches off Roblox, each on Luau's
                                    interpreter and with native code, as a Roblox server
                                    runs @native functions: <n> seconds each way, 1 unless
                                    given. `rivet test` runs each bench once
  rivet standin <file.luau>         run Luau on Rivet's stand-in server, as a Luau execution
                                    task runs on a real one
  rivet profile <project|file.rivet> [<profile>] [-O0|-O1]
                                    where the time went, by Rivet's names and lines: of a
                                    Script Profiler export (.json) from Studio, or of a
                                    luau --profile dump; with none, run the program off
                                    Roblox under luau --profile
  rivet fmt [--check] <path>...      put .rivet files, or every one in a folder, in Rivet's
                                    one layout; with --check, list the ones it would change
  rivet fix <path>...               rewrite each form Rivet has changed as Rivet writes it
                                    now, and each warning whose fix is sure, in a game, a
                                    file, or every game and file in a folder; then list the
                                    errors left, as `rivet check` does
  rivet luau <file.rivet> [-O0|-O1] print the Luau Rivet writes
  rivet check <project|file.rivet>  check the game as a build does, writing nothing, and list
                                    its errors, or else its warnings: code that checks and
                                    is likely a mistake. Fails on either, for CI
  rivet doc [<project>] [--source] [<name>|<question>]
                                    the game's structs, enums and functions with their doc
                                    comments; with a name, that one as it was written: the
                                    game's, Rivet's framework's (`rivet.melee`, `Paces`,
                                    `Fight.step`), Roblox's (`Part`, `Part.Touched`,
                                    `math.floor`, `Enum.Material`) or Rivet's (`list.sort`);
                                    --source shows its code; `rivet doc rivet` lists the
                                    framework, and `rivet doc throw a stone` finds what
                                    does that
  rivet uses [<project>] <name>     every place the game uses a name, `spawn_wave` or
                                    `Unit.health`, one a line; for a case, `Verb.Hold`, also
                                    each `_` and `else` that takes it without its name; for
                                    an enum, `Verb`, those that would take a new case
  rivet explain [<code>]            what an error's code means, the code that gives it, and
                                    the fix: `rivet explain no-name`; with none, every code
  rivet lsp                         Rivet's language server, for an editor, on stdin and stdout
  rivet debug                       Rivet's debugger, for an editor, on stdin and stdout: a
                                    program's tests stop at breakpoints on Rivet lines
  rivet tree <file.rivet>           print the syntax tree, without places
  rivet tokens <file.rivet>         print the tokens by their names in
                                    compiler/grammar/rivet.y, one a line

The level is -O1 unless given. `rivet run`, `rivet test` and `rivet dev` find Luau through $RIVET_LUAU,
which `eval \"$(sh tools/build-luau.sh)\"` sets, then beside rivet, then on the PATH.";

fn main() -> ExitCode {
    // Code nested deep is read by recursion: room for it.
    rivet::deep(command)
}

fn command() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let mut level = Level::O1;
    let mut rest = Vec::new();
    for a in &args {
        match Level::parse(a) {
            Some(l) => level = l,
            None => rest.push(a.as_str()),
        }
    }
    if let Some(code) = each_place(&rest, level) {
        return code;
    }
    dispatch(&rest, level)
}

/// `build`, `place`, `check` and `test` of a game of several places: the
/// command for each place, after a line naming it. Fails when one fails.
fn each_place(rest: &[&str], level: Level) -> Option<ExitCode> {
    let ["build" | "place" | "check" | "test", args @ ..] = rest else {
        return None;
    };
    let at = args.iter().position(|a| !a.starts_with("--"))?;
    let dir = Path::new(args[at]);
    let places = match rivet::project::places(dir) {
        Ok(Some(p)) => p,
        Ok(None) => return None,
        Err(e) => {
            eprintln!("{e}");
            return Some(ExitCode::FAILURE);
        }
    };
    let mut failed = false;
    for place in places {
        let path = dir.join(&place).to_string_lossy().into_owned();
        let mut again: Vec<&str> = rest.to_vec();
        again[1 + at] = &path;
        // `check` names each place itself.
        if rest[0] != "check" {
            println!("{}:", shown(Path::new(&path)));
        }
        if dispatch(&again, level) != ExitCode::SUCCESS {
            failed = true;
        }
    }
    Some(if failed {
        ExitCode::FAILURE
    } else {
        ExitCode::SUCCESS
    })
}

/// One command, with the level taken out of its words.
fn dispatch(rest: &[&str], level: Level) -> ExitCode {
    let result = match rest {
        ["build", dir] => rivet::project::build(Path::new(dir), level).map(|b| {
            eprint!("{}", b.warnings);
            println!("built {}", shown(&b.build))
        }),
        ["place", dir, flags @ ..] => match place_flags(flags) {
            Some((template, archive, who)) => {
                let began = std::time::Instant::now();
                rivet::project::place_for(Path::new(dir), level, template, archive, who).map(|o| {
                    let took = began.elapsed();
                    eprint!("{}", o.warnings);
                    eprint!(
                        "{}",
                        rivet::traps::told(Path::new(dir), &luau_binary(), took)
                    );
                    if o.place == o.model {
                        println!("built {}", shown(&o.place))
                    } else {
                        println!("built {}\nbuilt {}", shown(&o.place), shown(&o.model))
                    }
                })
            }
            None => Err(USAGE.to_string()),
        },
        ["publish", dir] => {
            rivet::packages::registry::publish(Path::new(dir), &mut log).map(|r| println!("{r}"))
        }
        ["publish", dir, place, flags @ ..] => publish(dir, place, flags, level),
        ["products", dir, place] => products(dir, place),
        ["add", args @ ..] => add(args),
        ["outdated", args @ ..] => outdated(args),
        ["remove", name] => {
            rivet::packages::remove(Path::new("."), name, &mut log).map(|r| println!("{r}"))
        }
        ["remove", dir, name] => {
            rivet::packages::remove(Path::new(dir), name, &mut log).map(|r| println!("{r}"))
        }
        ["errors", dir] => rivet::project::game_of(Path::new(dir))
            .and_then(|_| rivet::publish::errors(Path::new(dir), 3))
            .map(|r| print!("{r}")),
        ["errors", dir, n] => match n.parse() {
            Ok(n) if n > 0 => rivet::publish::errors(Path::new(dir), n).map(|r| print!("{r}")),
            _ => Err(USAGE.to_string()),
        },
        ["logs", dir] => rivet::project::game_of(Path::new(dir))
            .and_then(|_| rivet::publish::logs(Path::new(dir), 3))
            .map(|r| print!("{r}")),
        ["logs", dir, n] => match n.parse() {
            Ok(n) if n > 0 => rivet::publish::logs(Path::new(dir), n).map(|r| print!("{r}")),
            _ => Err(USAGE.to_string()),
        },
        ["convert", from, to, flags @ ..] => convert(from, to, flags),
        ["data", dir, place, name, user, change @ ..] => match (place.parse(), user.parse()) {
            (Ok(place), Ok(user)) => {
                let studio = change.contains(&"--studio");
                let change: Vec<&str> = change
                    .iter()
                    .copied()
                    .filter(|w| *w != "--studio")
                    .collect();
                let change = change.join(" ");
                rivet::data::data(
                    Path::new(dir),
                    place,
                    name,
                    user,
                    (!change.is_empty()).then_some(change.as_str()),
                    studio,
                )
                .map(|r| print!("{r}"))
            }
            _ => Err(USAGE.to_string()),
        },
        ["assets", dir] => rivet::assets::report(Path::new(dir)).map(|r| {
            print!("{r}");
            print!(
                "{}",
                rivet::traps::told_of_blocks(Path::new(dir), &luau_binary())
            );
        }),
        ["assets", dir, "--check"] | ["assets", "--check", dir] => {
            rivet::assets::check(Path::new(dir)).map(|r| print!("{r}"))
        }
        ["assets", dir, "--look"] | ["assets", "--look", dir] => {
            rivet::assets::seen::look(Path::new(dir)).map(|r| print!("{r}"))
        }
        ["assets", dir, "--seen", word] => {
            rivet::assets::seen::say(Path::new(dir), word).map(|r| print!("{r}"))
        }
        ["assets", dir, place] => match place.parse() {
            Ok(place) => rivet::assets::upload(Path::new(dir), place).map(|r| print!("{r}")),
            _ => Err(USAGE.to_string()),
        },
        ["setup"] => rivet::setup::setup().map(|r| print!("{r}")),
        ["update"] => rivet::update::update().map(|r| print!("{r}")),
        ["--version"] | ["version"] => {
            print!("{}", rivet::version::describe());
            Ok(())
        }
        ["new", dir] => rivet::setup::new_game(Path::new(dir), None).map(|r| print!("{r}")),
        ["new", dir, start] => {
            rivet::setup::new_game(Path::new(dir), Some(start)).map(|r| print!("{r}"))
        }
        ["dev"] => dev(Path::new("."), level, false),
        ["dev", dir] => dev(Path::new(dir), level, false),
        ["play"] => dev(Path::new("."), level, true),
        ["play", dir] => dev(Path::new(dir), level, true),
        ["run", file] => return run(Path::new(file), level),
        ["standin", file] => std::fs::read_to_string(file)
            .map_err(|e| format!("{file}: {e}"))
            .and_then(|text| rivet::standin::ask_file(&text, &luau_binary()))
            .map(|out| print!("{out}")),
        ["lsp"] => rivet::editor::server::run(),
        ["debug"] => rivet::debug::serve(luau_binary()),
        ["check", path] => return check(Path::new(path), level),
        ["explain"] => rivet::codes::explain(None).map(|r| print!("{r}")),
        ["explain", code] => rivet::codes::explain(Some(code)).map(|r| print!("{r}")),
        ["help"] => {
            println!("{USAGE}");
            return ExitCode::SUCCESS;
        }
        ["doc", words @ ..] => return doc(words),
        ["uses", name] => uses(Path::new("."), name),
        ["uses", dir, name] => uses(Path::new(dir), name),
        ["fmt", paths @ ..] if !paths.is_empty() => return fmt(paths),
        ["fix", paths @ ..] if !paths.is_empty() => return fix(paths),
        ["profile", path] => return profile(Path::new(path), None, level),
        ["profile", path, dump] => return profile(Path::new(path), Some(Path::new(dump)), level),
        ["repl"] => return repl(),
        ["story", path, more @ ..] if more.len() < 4 => {
            let (only, pictures) = match more {
                [] => (None, None),
                [name] => (Some(*name), None),
                ["--pictures", folder] => (None, Some(Path::new(*folder))),
                [name, "--pictures", folder] => (Some(*name), Some(Path::new(*folder))),
                _ => {
                    eprint!("{USAGE}");
                    return ExitCode::from(2);
                }
            };
            return story(Path::new(path), only, pictures, level);
        }
        ["bench", path, rest @ ..] => {
            let mut seconds = Some(1.0);
            let mut only = None;
            let mut known = true;
            for pair in rest.chunks(2) {
                match *pair {
                    ["--seconds", n] => {
                        seconds = n.parse().ok().filter(|n: &f64| *n > 0.0 && n.is_finite());
                    }
                    ["--only", name] => only = Some(name),
                    _ => known = false,
                }
            }
            match seconds.filter(|_| known) {
                Some(n) => return bench(Path::new(path), level, n, only),
                None => Err(USAGE.to_string()),
            }
        }
        ["test", rest @ ..] if rest.contains(&"--random") => return random(rest, level),
        ["test", path] => return test(Path::new(path), level, TestRun::default()),
        ["test", rest @ ..] if !rest.is_empty() => {
            let mut run = TestRun::default();
            let mut paths = Vec::new();
            let mut rest = rest.iter();
            while let Some(a) = rest.next() {
                match *a {
                    "--ping" | "--loss" | "--pause" => {
                        let n = rest.next().and_then(|n| n.parse::<f64>().ok());
                        let (into, most, what, such) = match *a {
                            "--ping" => (
                                &mut run.network.ping,
                                5000.0,
                                "the milliseconds there and back,",
                                150,
                            ),
                            "--loss" => (
                                &mut run.network.loss,
                                90.0,
                                "how many of a hundred sends are lost,",
                                2,
                            ),
                            _ => (
                                &mut run.network.pause,
                                4000.0,
                                "the milliseconds the line stops for, about every ten seconds,",
                                300,
                            ),
                        };
                        let Some(n) = n.filter(|n| (0.0..=most).contains(n)) else {
                            eprintln!("{a} takes {what} from 0 to {most}, as in `{a} {such}`");
                            return ExitCode::FAILURE;
                        };
                        *into = n;
                    }
                    "--only" => match rest.next() {
                        Some(name) => run.only = Some((*name).to_string()),
                        None => {
                            eprintln!(
                                "--only takes words of a test's name, or a file: \
                                 `--only \"a cart\"`, `--only battle.rivet`"
                            );
                            return ExitCode::FAILURE;
                        }
                    },
                    "--coverage" => run.coverage = true,
                    "--roblox" => run.roblox = true,
                    "--next" => run.next = true,
                    "--switches" => run.switches = true,
                    "--verbose" => run.verbose = true,
                    a if !a.starts_with("--") => paths.push(a),
                    _ => paths.clear(),
                }
            }
            match paths[..] {
                [path]
                    if !(run.coverage && run.roblox)
                        && (run.roblox || !(run.next || run.switches))
                        && !(run.next && run.switches)
                        && (!run.roblox || run.network == rivet::standin::Network::default()) =>
                {
                    rivet::tests::WEIGH.store(run.verbose, std::sync::atomic::Ordering::Relaxed);
                    return test(Path::new(path), level, run);
                }
                _ => Err(USAGE.to_string()),
            }
        }
        ["luau", file] => read(Path::new(file)).and_then(|f| {
            rivet::compile_sides(&f, level)
                .map(|s| {
                    eprint!("{}", rivet::diag::render_all(&s.warnings, &f));
                    print!("{}", s.server.text);
                    if let Some(c) = s.client {
                        print!("\n-- ---- each player's client ----\n\n{}", c.text);
                    }
                })
                .map_err(|d| rivet::diag::render_all(&d, &f))
        }),
        ["tree", file] => read(Path::new(file)).and_then(|f| {
            rivet::syntax::parse(&f.text)
                .map(|t| print!("{}", t.sexp()))
                .map_err(|d| d.render(&f))
        }),
        ["tokens", file] => read(Path::new(file)).and_then(|f| {
            rivet::syntax::lexer::lex(&f.text)
                .map(|toks| {
                    for t in toks {
                        println!("{}", t.tok.grammar_name());
                    }
                })
                .map_err(|d| d.render(&f))
        }),
        _ => Err(USAGE.to_string()),
    };
    match result {
        Ok(()) => ExitCode::SUCCESS,
        Err(e) => {
            eprint!("{e}");
            if !e.ends_with('\n') {
                eprintln!();
            }
            ExitCode::FAILURE
        }
    }
}

/// A path as a person types it: Windows' canonical paths start with `\\?\`.
fn shown(path: &Path) -> String {
    path.display()
        .to_string()
        .trim_start_matches(r"\\?\")
        .to_string()
}

/// `rivet dev`, once the folder holds a game.
fn dev(dir: &Path, level: Level, play: bool) -> Result<(), String> {
    if !rivet::project::is_game(dir) {
        let here = if dir == Path::new(".") {
            "this folder".to_string()
        } else {
            dir.display().to_string()
        };
        return Err(format!(
            "no game in {here}: a game is a folder with main.rivet. `rivet new <folder>` makes one"
        ));
    }
    if play && let Some(port) = rivet::studio::running_dev(&rivet::dev::game_name(dir), dir) {
        rivet::studio::play_through(port);
    }
    rivet::dev::run_with(dir, level, &luau_binary(), play)
}

/// `rivet convert <luau game> <folder> [--keep <path>]...`.
fn convert(from: &str, to: &str, flags: &[&str]) -> Result<(), String> {
    let mut keep = Vec::new();
    let mut it = flags.iter();
    while let Some(f) = it.next() {
        match (*f, it.next()) {
            ("--keep", Some(p)) => keep.push(p.to_string()),
            _ => return Err(USAGE.to_string()),
        }
    }
    let to = Path::new(to);
    if to.exists() && std::fs::read_dir(to).map_or(true, |mut d| d.next().is_some()) {
        return Err(format!(
            "{}: not empty; rivet convert writes a new folder",
            to.display()
        ));
    }
    let scratch = std::env::temp_dir().join(format!("rivet-convert-{}", std::process::id()));
    let out = rivet::convert::convert(Path::new(from), &keep, &scratch);
    let _ = std::fs::remove_dir_all(&scratch);
    let out = out?;
    let write = |name: &str, text: &str| {
        let p = to.join(name);
        if let Some(d) = p.parent() {
            std::fs::create_dir_all(d).map_err(|e| format!("{}: {e}", d.display()))?;
        }
        std::fs::write(&p, text).map_err(|e| format!("{}: {e}", p.display()))
    };
    for (name, text) in &out.files {
        write(name, text)?;
    }
    for (name, text, _) in &out.kept {
        write(name, text)?;
    }
    for (name, bytes) in &out.world {
        let p = to.join(name);
        if let Some(d) = p.parent() {
            std::fs::create_dir_all(d).map_err(|e| format!("{}: {e}", d.display()))?;
        }
        std::fs::write(&p, bytes).map_err(|e| format!("{}: {e}", p.display()))?;
    }
    print!("{}", rivet::convert::report(&out));
    Ok(())
}

/// What `rivet add` and a build say as they fetch packages.
fn log(line: &str) {
    eprintln!("{line}");
}

/// `rivet add [<project>] <package> [as <name>]`.
fn add(args: &[&str]) -> Result<(), String> {
    let (dir, rest) = match args {
        [first, rest @ ..] if !rest.is_empty() && rivet::project::is_game(Path::new(first)) => {
            (Path::new(*first), rest)
        }
        _ => (Path::new("."), args),
    };
    let (spec, alias) = match rest {
        [spec] => (*spec, None),
        [spec, "as", name] => (*spec, Some(*name)),
        _ => return Err(USAGE.to_string()),
    };
    rivet::packages::add(dir, spec, alias, &mut log).map(|r| println!("{r}"))
}

/// `rivet outdated [<project>] [<name>...] [--update | --latest]`.
fn outdated(args: &[&str]) -> Result<(), String> {
    let update = args.contains(&"--update");
    let latest = args.contains(&"--latest");
    let rest: Vec<&str> = args
        .iter()
        .copied()
        .filter(|a| *a != "--update" && *a != "--latest")
        .collect();
    if let Some(flag) = rest.iter().find(|a| a.starts_with("--")) {
        return Err(format!(
            "`{flag}` is not a flag of `rivet outdated`\n\n{USAGE}"
        ));
    }
    let (dir, names) = match rest.as_slice() {
        [first, names @ ..] if rivet::project::is_game(Path::new(first)) => {
            (Path::new(*first), names)
        }
        names => (Path::new("."), names),
    };
    let names: Vec<String> = names.iter().map(|n| n.to_string()).collect();
    if update || latest {
        rivet::packages::outdated::update(dir, &names, latest, &mut log).map(|r| println!("{r}"))
    } else {
        rivet::packages::outdated::outdated(dir, &names, &mut log).map(|r| println!("{r}"))
    }
}

/// A place id, as `rivet publish` and `rivet products` take it.
fn place_id(place: &str) -> Result<u64, String> {
    place.parse().map_err(|_| {
        format!(
            "`{place}` is not a place id: copy it from the place's page on Creator Hub\n\n{USAGE}"
        )
    })
}

/// `rivet products`: the game's developer products, made in the place's
/// game.
fn products(dir: &str, place: &str) -> Result<(), String> {
    let place = place_id(place)?;
    let dir = Path::new(dir);
    // A game of several places makes its products place by place.
    rivet::project::game_of(dir)?;
    let universe = rivet::cloud::universe_of(place)?;
    let mut said = false;
    rivet::products::sync(dir, universe, &mut |line| {
        said = true;
        println!("{line}")
    })?;
    if !said {
        println!("the products of game {universe} already match the code");
    }
    Ok(())
}

/// `rivet publish`: the place, then `--live` and `--restart`.
fn publish(dir: &str, place: &str, flags: &[&str], level: Level) -> Result<(), String> {
    // A game of several places is published place by place.
    rivet::project::game_of(Path::new(dir))?;
    let place = place_id(place)?;
    let (mut live, mut restart) = (false, false);
    for flag in flags {
        match *flag {
            "--live" if !live => live = true,
            "--restart" if !restart => restart = true,
            _ => return Err(USAGE.to_string()),
        }
    }
    // The files its asset structs name go up first, so their ids are in.
    let uploaded = rivet::assets::upload(Path::new(dir), place)?;
    if !uploaded.ends_with(rivet::assets::ALREADY) {
        print!("{uploaded}");
    }
    let p = rivet::publish::publish(Path::new(dir), level, place, live, restart)?;
    eprint!("{}", p.warnings);
    println!(
        "{} version {} of place {} (game {})",
        if p.live { "published" } else { "saved" },
        p.version,
        p.place,
        p.universe
    );
    if let Some((servers, players)) = p.restarted {
        println!("restarting {servers} servers on older versions, with {players} players");
    }
    Ok(())
}

/// `rivet place`'s flags after the project: `--template <place>`,
/// `--archive` and `--sliders`, each at most once, in any order.
fn place_flags<'a>(flags: &[&'a str]) -> Option<(Option<&'a Path>, bool, rivet::project::For)> {
    use rivet::project::For;
    let (mut template, mut archive, mut who) = (None, false, For::Players);
    let mut rest = flags.iter();
    while let Some(flag) = rest.next() {
        match *flag {
            "--template" if template.is_none() => template = Some(Path::new(*rest.next()?)),
            "--archive" if !archive => archive = true,
            "--sliders" if who == For::Players => who = For::Trying,
            _ => return None,
        }
    }
    Some((template, archive, who))
}

/// `rivet fmt`: each file in its layout, written back, or with `--check`
/// listed when it would change.
fn fmt(args: &[&str]) -> ExitCode {
    let check = args.contains(&"--check");
    let mut files = Vec::new();
    for a in args.iter().filter(|a| **a != "--check") {
        rivet_files(Path::new(a), &mut files);
    }
    let mut failed = false;
    for path in files {
        let text = match std::fs::read_to_string(&path) {
            Ok(t) => t,
            Err(e) => {
                eprintln!("{}: {e}", path.display());
                failed = true;
                continue;
            }
        };
        match rivet::syntax::format::format(&text) {
            Ok(out) if out == text => {}
            Ok(_) if check => {
                println!(
                    "{} is not in Rivet's layout: rivet fmt {}",
                    path.display(),
                    path.display()
                );
                failed = true;
            }
            Ok(out) => {
                if let Err(e) = std::fs::write(&path, out) {
                    eprintln!("{}: {e}", path.display());
                    failed = true;
                } else {
                    println!("formatted {}", path.display());
                }
            }
            Err(d) => {
                let name = path.to_string_lossy().into_owned();
                eprint!("{}", d.render(&SourceFile::new(name, text)));
                failed = true;
            }
        }
    }
    if failed {
        ExitCode::FAILURE
    } else {
        ExitCode::SUCCESS
    }
}

/// `rivet fix <path>...`: each rewrite, then the errors left.
fn fix(paths: &[&str]) -> ExitCode {
    let mut fixed = Vec::new();
    let mut failed = false;
    for p in paths {
        match rivet::fix::fix(Path::new(p), &mut log) {
            Ok(r) => {
                for f in &r.fixed {
                    println!("{}:{}:{}: {}", shown(&f.path), f.line, f.col, f.what);
                }
                fixed.extend(r.fixed);
                if !r.errors.is_empty() {
                    print!("{}", r.errors);
                    failed = true;
                }
            }
            Err(e) => {
                eprintln!("{}", e.trim_end());
                failed = true;
            }
        }
    }
    let mut files: Vec<&Path> = fixed.iter().map(|f| f.path.as_path()).collect();
    files.sort();
    files.dedup();
    let count = |n: usize, what: &str| format!("{n} {what}{}", if n == 1 { "" } else { "s" });
    let warnings = fixed.iter().filter(|f| f.warning).count();
    let what = match (fixed.len() - warnings, warnings) {
        (0, 0) => String::new(),
        (n, 0) => count(n, "old form"),
        (0, w) => count(w, "warning"),
        (n, w) => format!("{} and {}", count(n, "old form"), count(w, "warning")),
    };
    if what.is_empty() {
        println!("nothing to rewrite");
    } else {
        println!("rewrote {what} in {}", count(files.len(), "file"));
    }
    if failed {
        ExitCode::FAILURE
    } else {
        ExitCode::SUCCESS
    }
}

/// A `.rivet` file, or every one in a folder and the folders in it, in order.
fn rivet_files(path: &Path, out: &mut Vec<PathBuf>) {
    if path.is_dir() {
        let mut entries: Vec<PathBuf> = std::fs::read_dir(path)
            .map(|d| d.filter_map(|e| e.ok().map(|e| e.path())).collect())
            .unwrap_or_default();
        entries.sort();
        for e in entries {
            if e.is_dir() && e.file_name().is_some_and(|n| n == "build") {
                continue;
            }
            if e.is_dir() || e.extension().is_some_and(|x| x == "rivet") {
                rivet_files(&e, out);
            }
        }
    } else {
        out.push(path.to_path_buf());
    }
}

/// A file, or for `main.rivet`, its project: it and the files it uses.
fn read(path: &Path) -> Result<SourceFile, String> {
    if path.file_name().is_some_and(|n| n == "main.rivet") {
        let dir = path.parent().filter(|d| !d.as_os_str().is_empty());
        return rivet::project::load(dir.unwrap_or(Path::new(".")));
    }
    let text = std::fs::read_to_string(path).map_err(|e| format!("{}: {e}", path.display()))?;
    let name = path
        .file_name()
        .map_or("main.rivet".into(), |n| n.to_string_lossy().into_owned());
    Ok(SourceFile::alone(name, text))
}

/// `rivet doc`: a game's own declarations, or one name, as `rivet::doc`
/// says. With no game in the folder, a name is looked up in Rivet's framework,
/// Roblox's API and Rivet's own alone. Several words are one question.
fn doc(words: &[&str]) -> ExitCode {
    let mut words = words.to_vec();
    let asked = words.len();
    words.retain(|w| *w != "--source");
    let source = words.len() < asked;
    if let Some(flag) = words.iter().find(|w| w.starts_with("--")) {
        eprintln!("rivet doc has no `{flag}`, only `--source`");
        return ExitCode::from(2);
    }
    let has_game = |d: &Path| d.join("main.rivet").is_file();
    let dir = match words.first() {
        Some(x) if has_game(Path::new(x)) || (words.len() > 1 && Path::new(x).is_dir()) => {
            Path::new(words.remove(0))
        }
        _ => Path::new("."),
    };
    let name = (!words.is_empty()).then(|| words.join(" "));
    if name.is_none() && !has_game(dir) {
        eprintln!("{}: no main.rivet here", dir.display());
        return ExitCode::FAILURE;
    }
    let mut game = Vec::new();
    // Its packages and the Luau modules it reads are part of the API it
    // names. A game with a mistake in it has its own names still.
    let mut packages = None;
    if has_game(dir) {
        let _ = rivet::packages::install(dir, &mut log);
        game = match rivet::project::texts(dir) {
            Ok(files) => files,
            Err(e) => {
                eprintln!("{e}");
                return ExitCode::FAILURE;
            }
        };
        packages = rivet::project::load(dir).ok().and_then(|f| f.api());
    }
    let said = rivet::deep(|| {
        rivet::roblox::with(packages.as_deref(), || {
            let file = SourceFile::new("main.rivet", String::new());
            let a = rivet::editor::analysis::analyze(file, None);
            rivet::doc::doc(&a, game, name.as_deref(), source)
        })
    });
    match said {
        Ok(text) => {
            print!("{text}");
            ExitCode::SUCCESS
        }
        Err(e) => {
            eprintln!("{e}");
            ExitCode::FAILURE
        }
    }
}

/// `rivet uses`: every place a game, or each place of one, uses a name.
fn uses(path: &Path, name: &str) -> Result<(), String> {
    let one = |path: &Path| -> Result<String, String> {
        let file = if path.is_dir() {
            let root = rivet::project::root_of(path)?;
            rivet::packages::install(&root, &mut log)?;
            rivet::project::load(path)?
        } else {
            read(path)?
        };
        let packages = file.api();
        rivet::deep(|| {
            rivet::roblox::with(packages.as_deref(), || {
                rivet::uses::uses(&rivet::editor::analysis::analyze(file, None), name)
            })
        })
    };
    let Some(places) = rivet::project::places(path)? else {
        print!("{}", one(path)?);
        return Ok(());
    };
    // A name may be in some of a game's places only.
    let mut missing = None;
    let mut found = false;
    for place in places {
        match one(&path.join(&place)) {
            Ok(said) => {
                println!("{}{place}:\n\n{said}", if found { "\n" } else { "" });
                found = true;
            }
            Err(e) => missing = Some(e),
        }
    }
    match missing {
        Some(e) if !found => Err(e),
        _ => Ok(()),
    }
}

/// `rivet check`: all that would stop a build, or else the game's warnings, and
/// a failure on either, for CI.
fn check(path: &Path, level: Level) -> ExitCode {
    let file = if path.is_dir() {
        rivet::project::root_of(path)
            .and_then(|root| rivet::packages::install(&root, &mut log))
            .and_then(|_| rivet::project::load(path))
    } else {
        read(path)
    };
    let file = match file {
        Ok(f) => f,
        Err(e) => {
            eprint!("{e}");
            if !e.ends_with('\n') {
                eprintln!();
            }
            return ExitCode::FAILURE;
        }
    };
    // The Luau is written too: some mistakes show only there, such as a call
    // with more values than Luau takes. What a build reads of the game's
    // `place/` after that is read here as well.
    let checked = rivet::compile_sides(&file, level).map(|s| s.warnings);
    if checked.is_ok()
        && path.is_dir()
        && let Err(e) = rivet::project::place_parts(path)
    {
        eprintln!("{}", e.trim_end());
        return ExitCode::FAILURE;
    }
    match checked {
        Ok(w) if w.is_empty() => {
            println!("{}: no errors, no warnings", path.display());
            ExitCode::SUCCESS
        }
        Ok(w) => {
            print!("{}", rivet::diag::render_all(&w, &file));
            let n = w.len();
            println!("{n} warning{}", if n == 1 { "" } else { "s" });
            ExitCode::FAILURE
        }
        Err(d) => {
            print!("{}", rivet::diag::render_all(&d, &file));
            ExitCode::FAILURE
        }
    }
}

/// One file's server module; its warnings go to stderr, before what it does.
fn compile(file: &SourceFile, level: Level) -> Result<rivet::luau::Luau, String> {
    let sides = rivet::compile_sides(file, level).map_err(|d| rivet::diag::render_all(&d, file))?;
    eprint!("{}", rivet::diag::render_all(&sides.warnings, file));
    Ok(sides.server)
}

/// Compiles one file and runs it with Luau's command line, printing what it
/// prints, with Luau's line numbers turned into Rivet's.
fn run(path: &Path, level: Level) -> ExitCode {
    let out = read(path)
        .and_then(|f| compile(&f, level))
        .and_then(|luau| {
            let dir = std::env::temp_dir().join(format!("rivet-run-{}", std::process::id()));
            std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
            let stem = path
                .file_stem()
                .map_or("main".into(), |s| s.to_string_lossy().into_owned());
            let file = dir.join(format!("{stem}.luau"));
            // Luau's own runtime has no `warn`: it prints, marked, on the
            // header comment's line, so that no line moves.
            let text = luau.text.replacen(
                "-- Written by Rivet",
                "local function warn(...) print(\"warning:\", ...) end -- Written by Rivet",
                1,
            );
            std::fs::write(&file, &text).map_err(|e| e.to_string())?;
            let result = Command::new(luau_binary()).arg(&file).output();
            let _ = std::fs::remove_dir_all(&dir);
            let out = result.map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"))?;
            let chunk = file.to_string_lossy();
            print!(
                "{}",
                luau.map
                    .translate(&String::from_utf8_lossy(&out.stdout), &chunk)
            );
            eprint!(
                "{}",
                luau.map
                    .translate(&String::from_utf8_lossy(&out.stderr), &chunk)
            );
            Ok(out.status.success())
        });
    match out {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => ExitCode::FAILURE,
        Err(e) => {
            eprint!("{e}");
            ExitCode::FAILURE
        }
    }
}

/// `rivet profile`: a profile in Rivet's names. With no profile given, the
/// server's module runs off Roblox under `luau --profile`, with Luau's vector
/// standing in for Vector3, as in the bench, on the header comment's line so
/// that no line moves and the `--!` lines stay first.
fn profile(path: &Path, dump: Option<&Path>, level: Level) -> ExitCode {
    let file = if path.is_dir() {
        rivet::project::load(path)
    } else {
        read(path)
    };
    let out = file.and_then(|f| {
        let sides = rivet::compile_sides(&f, level).map_err(|d| rivet::diag::render_all(&d, &f))?;
        let text = match dump {
            Some(d) => std::fs::read_to_string(d).map_err(|e| format!("{}: {e}", d.display()))?,
            None => {
                let dir =
                    std::env::temp_dir().join(format!("rivet-profile-{}", std::process::id()));
                std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
                let mut lines: Vec<&str> = sides.server.text.lines().collect();
                let header = lines
                    .iter()
                    .position(|l| l.starts_with("-- Written by Rivet"))
                    .unwrap_or(0);
                let stand_in = format!(
                    "local Vector3 = {{ new = vector.create }} {}",
                    lines[header]
                );
                lines[header] = &stand_in;
                let file = dir.join("main.luau");
                std::fs::write(&file, lines.join("\n") + "\n").map_err(|e| e.to_string())?;
                let ran = Command::new(luau_binary())
                    .arg("--profile")
                    .arg(&file)
                    .current_dir(&dir)
                    .output()
                    .map_err(|e| format!("could not run Luau ({e}); set $RIVET_LUAU"));
                let dumped = std::fs::read_to_string(dir.join("profile.out"));
                let _ = std::fs::remove_dir_all(&dir);
                let ran = ran?;
                let chunk = file.to_string_lossy();
                let printed = String::from_utf8_lossy(&ran.stdout);
                for line in printed
                    .lines()
                    .filter(|l| !l.starts_with("Profiler dump written"))
                {
                    println!("{}", sides.server.map.translate(line, &chunk));
                }
                eprint!(
                    "{}",
                    sides
                        .server
                        .map
                        .translate(&String::from_utf8_lossy(&ran.stderr), &chunk)
                );
                dumped.map_err(|e| format!("luau --profile wrote no profile ({e})"))?
            }
        };
        let p = rivet::profile::read(&text)?;
        let mut modules = vec![rivet::profile::Module {
            luau: &sides.server,
            ends: &[".Rivet.main", "main.luau"],
        }];
        if let Some(c) = &sides.client {
            modules.push(rivet::profile::Module {
                luau: c,
                ends: &[".Rivet.client", "client.luau"],
            });
        }
        print!("{}", rivet::profile::report(&p, &modules));
        Ok(())
    });
    match out {
        Ok(()) => ExitCode::SUCCESS,
        Err(e) => {
            eprint!("{e}");
            if !e.ends_with('\n') {
                eprintln!();
            }
            ExitCode::FAILURE
        }
    }
}

/// How `rivet test` runs: `--coverage`, `--roblox`, `--next`, `--verbose`,
/// and the network to each player's side, `--ping`, `--loss` and `--pause`.
#[derive(Default, Clone)]
struct TestRun {
    /// The tests to run: those with this in their name, or of this file.
    only: Option<String>,
    coverage: bool,
    roblox: bool,
    next: bool,
    switches: bool,
    verbose: bool,
    network: rivet::standin::Network,
}

/// Compiles a program's tests and runs each off Roblox, and with `roblox`
/// those that reach Roblox on it, printing how each went. Fails when one
/// fails, or when there are none.
fn test(path: &Path, level: Level, run: TestRun) -> ExitCode {
    let TestRun {
        coverage, roblox, ..
    } = run;
    let file = if path.is_dir() {
        rivet::project::root_of(path)
            .and_then(|root| rivet::packages::install(&root, &mut log))
            .and_then(|_| rivet::project::load(path))
    } else {
        read(path)
    };
    let out = file.and_then(|f| {
        let checked = rivet::Checked::new(&f).map_err(|d| rivet::diag::render_all(&d, &f))?;
        // Each story is shown once, so one that stops fails like a test.
        let only = run.only.as_deref();
        let show_stories = || -> Result<Vec<rivet::tests::Outcome>, String> {
            let compiled = checked
                .stories(level, only)
                .map_err(|d| rivet::diag::render_all(&d, &f))?;
            let Some((module, names)) = compiled else {
                return Ok(Vec::new());
            };
            let shown = rivet::standin::stories(&module, &names, &luau_binary(), false)?;
            let outcome = |s: rivet::standin::Shown| rivet::tests::Outcome {
                name: format!("story \"{}\"", s.name),
                passed: s.passed,
                detail: if s.passed { String::new() } else { s.fails() },
                on_roblox: false,
                skipped: false,
                unchecked: false,
                part: false,
                hides: false,
                said: Vec::new(),
            };
            Ok(shown.into_iter().map(outcome).collect())
        };
        // The stories are written and shown beside the tests: one test of a big
        // game waited for them.
        let (stories, plan) = std::thread::scope(|s| {
            let stories = s.spawn(show_stories);
            let plan = checked.tests(level, coverage, only);
            (stories.join().expect("the compiler doesn't panic"), plan)
        });
        let stories = stories?;
        let Some(mut plan) = plan.map_err(|d| rivet::diag::render_all(&d, &f))? else {
            if stories.is_empty()
                && let Some(only) = &run.only
            {
                return Err(format!(
                    "no test of {} has \"{only}\" in its name, and none is in a file `{only}`",
                    path.display()
                ));
            }
            if stories.is_empty() {
                return Err(format!(
                    "{} has no tests: write one as `test(\"what it checks\") {{ ... }}`",
                    path.display()
                ));
            }
            print!("{}", rivet::tests::report(&stories));
            return Ok(stories.iter().all(|o| o.passed));
        };
        eprint!("{}", rivet::diag::render_all(&plan.warnings, &f));
        // What the game keeps of its place is in the world its tests on
        // Roblox start in, as in the place it builds.
        if path.is_dir() {
            plan.keep(path)?;
        }
        let (off, mut lines) = match &plan.off {
            Some(module) => rivet::tests::run_counting(module, &luau_binary(), coverage)?,
            None => (Vec::new(), None),
        };
        // Tests that reach Roblox run on the stand-in server off Roblox,
        // and with --roblox on a real server too, where the two must agree.
        // There Roblox is asked about each asset id too.
        let mut server = None;
        let mut turned_on = None;
        let mut side_lines = None;
        let assets = if roblox && !run.next {
            rivet::tests::asset_ids(&plan.program)
        } else {
            Vec::new()
        };
        let asks: Vec<u64> = assets.iter().map(|a| a.id).collect();
        let place = || {
            let dir = if path.is_dir() {
                path
            } else {
                path.parent().unwrap_or(path)
            };
            rivet::tests::test_place(dir).or_else(|_| rivet::tests::test_place(Path::new(".")))
        };
        let on = match &plan.roblox {
            Some((module, names)) => {
                // Each player who joins has the client's program running too.
                let sides = rivet::standin::Sides {
                    client: plan.client.as_ref(),
                    network: run.network,
                    coverage,
                    ..Default::default()
                };
                // A test that presses what only a client hears runs on the
                // stand-in server alone: a test server has no client.
                let clients = if roblox {
                    rivet::tests::on_clients(&plan.program)
                } else {
                    Default::default()
                };
                let picks: Vec<usize> = (0..names.len())
                    .filter(|&i| !clients.contains_key(&names[i]))
                    .collect();
                // Roblox plays its tests while the stand-in plays its own.
                let real_place = if roblox { Some(place()?) } else { None };
                let (stand_in, real, lacks) = std::thread::scope(|s| {
                    // What a player's side lacks here is said before any
                    // outcome: one that stops there could leave every test
                    // passing.
                    let lacks = s.spawn(|| {
                        rivet::standin::lacks(&plan.program, module, &f, &luau_binary())
                            .map(|lacks| eprint!("{lacks}"))
                    });
                    let real = real_place.filter(|_| !run.next && !run.switches).map(|at| {
                        let (picks, asks) = (&picks, &asks);
                        s.spawn(move || {
                            rivet::tests::run_picked(module, names, picks, at, None, asks)
                        })
                    });
                    let stand_in =
                        rivet::standin::run_with(module, Some(&sides), names, &luau_binary());
                    let real = real.map(|r| r.join().expect("the run on Roblox doesn't panic"));
                    let lacks = lacks.join().expect("asking the stand-in doesn't panic");
                    (stand_in, real, lacks)
                });
                lacks?;
                let (stand_in, counted) = stand_in?;
                side_lines = counted.client.zip(plan.client.as_ref().map(|c| &c.map));
                // Lines are the program's in both, so they are one count.
                lines = match (lines, counted.server) {
                    (Some(a), Some(b)) => Some(a.with(b)),
                    (a, b) => a.or(b),
                };
                if let Some(place) = real_place {
                    let dir = if path.is_dir() {
                        path
                    } else {
                        path.parent().unwrap_or(path)
                    };
                    let (mut here, stand_in): (Vec<_>, Vec<_>) = stand_in
                        .into_iter()
                        .partition(|s| clients.contains_key(&s.name));
                    for s in &mut here {
                        let action = &clients[&s.name];
                        if s.skipped {
                            // Neither server can run it.
                            s.detail = s.detail.replacen("runs on Roblox, with --roblox: ", "", 1);
                        }
                        s.detail.push_str(&format!(
                            "{}on the stand-in server alone: only the player's own client hears \
                             {action}, and a test server has none",
                            if s.detail.is_empty() { "" } else { "\n" }
                        ));
                    }
                    let mut real = if let Some(real) = real {
                        let (real, met) = real?;
                        server = met;
                        // With no test to run there, no task asked.
                        if picks.is_empty() && !asks.is_empty() {
                            server = rivet::tests::ask_assets(&asks, place)?;
                        }
                        rivet::standin::compare(real, &stand_in)
                    } else {
                        let scratch = rivet::tests::scratch_place(dir)
                            .or_else(|| rivet::tests::scratch_place(Path::new(".")));
                        let (real, met, how) = if run.switches {
                            test_switches(module, names, &picks, place, scratch)?
                        } else {
                            test_next(module, names, &picks, place, scratch)?
                        };
                        server = met;
                        turned_on = Some(how);
                        // The stand-in is today's Roblox: a test that
                        // fails only on the next is the news, not a fault.
                        real
                    };
                    real.extend(here);
                    Some(real)
                } else {
                    Some(stand_in)
                }
            }
            None => {
                if !asks.is_empty() {
                    server = rivet::tests::ask_assets(&asks, place()?)?;
                }
                None
            }
        };
        let mut outcomes = rivet::tests::merge(&plan.program, &plan.reach, off, on);
        if !assets.is_empty() {
            let said = server.as_ref().map_or(&[][..], |s| &s.assets[..]);
            outcomes.push(rivet::tests::asset_outcome(&assets, said));
        }
        outcomes.extend(stories);
        print!(
            "{}",
            rivet::tests::report_on(
                &outcomes,
                server.as_ref(),
                turned_on.as_deref(),
                run.verbose
            )
        );
        print!("{}", rivet::tests::hidden(&outcomes));
        let on = plan.roblox.as_ref().map(|(module, _)| module);
        if let (Some(lines), Some(module)) = (lines, plan.off.as_ref().or(on)) {
            print!("{}", rivet::tests::coverage_report(&lines, &f, &module.map));
        }
        if let Some((lines, map)) = side_lines {
            print!(
                "on the players' sides, {}",
                rivet::tests::coverage_report(&lines, &f, map)
            );
        }
        Ok(outcomes.iter().all(|o| o.passed))
    });
    match out {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => ExitCode::FAILURE,
        Err(e) => {
            eprint!("{e}");
            if !e.ends_with('\n') {
                eprintln!();
            }
            ExitCode::FAILURE
        }
    }
}

/// `rivet test --random 10m <game>`: the game plays itself (`rivet::random`).
fn random(args: &[&str], level: Level) -> ExitCode {
    let mut run = rivet::random::Run::default();
    let mut path = None;
    let mut args = args.iter().peekable();
    let wrong = |what: &str| {
        eprintln!("{what}, as in `rivet test --random 10m my-game`");
        ExitCode::FAILURE
    };
    while let Some(a) = args.next() {
        let mut number = |what: &str| {
            args.next()
                .and_then(|n| n.parse::<f64>().ok())
                .filter(|n| *n >= 0.0 && n.is_finite())
                .ok_or(format!("{a} takes {what}"))
        };
        let got = match *a {
            "--random" => {
                // A time may follow: 90, 90s, 10m, 8h.
                if let Some(s) = args.peek().and_then(|t| seconds(t)) {
                    run.seconds = s;
                    args.next();
                }
                Ok(())
            }
            "--play" => args
                .next()
                .filter(|n| n.split('.').all(|n| n.parse::<u64>().is_ok()))
                .map(|n| run.only = Some(n.to_string()))
                .ok_or("--play takes a play's number".to_string()),
            "--from" => number("the first play's number").map(|n| run.from = n as u64),
            "--players" => number("how many players at most").map(|n| run.players = n as u32),
            "--ping" => number("milliseconds there and back").map(|n| run.ping = Some(n)),
            "--loss" => number("how many of a hundred sends are lost").map(|n| run.loss = Some(n)),
            "--at-once" => number("how many plays at once").map(|n| run.at_once = n as usize),
            "--minutes" => {
                number("how long one play lasts").map(|n| run.minutes = Some((n as u32).max(1)))
            }
            a if !a.starts_with("--") && path.is_none() => {
                path = Some(Path::new(a));
                Ok(())
            }
            a => Err(format!("random play has no {a}")),
        };
        if let Err(what) = got {
            return wrong(&what);
        }
    }
    let Some(path) = path else {
        return wrong("random play needs a game");
    };
    let file = if path.is_dir() {
        rivet::project::root_of(path)
            .and_then(|root| rivet::packages::install(&root, &mut log))
            .and_then(|_| rivet::project::load(path))
    } else {
        read(path)
    };
    let game = path.is_dir().then_some(path);
    match file.and_then(|f| rivet::random::run(&f, game, level, &luau_binary(), &run)) {
        Ok((report, clean)) => {
            print!("{report}");
            if clean {
                ExitCode::SUCCESS
            } else {
                ExitCode::FAILURE
            }
        }
        Err(e) => {
            eprintln!("{}", e.trim_end());
            ExitCode::FAILURE
        }
    }
}

/// A length of time as it is typed: `90`, `90s`, `10m`, `8h`.
fn seconds(text: &str) -> Option<f64> {
    let (n, by) = match text.char_indices().last()? {
        (i, 's') => (&text[..i], 1.0),
        (i, 'm') => (&text[..i], 60.0),
        (i, 'h') => (&text[..i], 3600.0),
        _ => (text, 1.0),
    };
    n.parse::<f64>().ok().filter(|n| *n > 0.0).map(|n| n * by)
}

/// `rivet test --roblox --next`: the tests on Roblox with every switch the
/// test place leaves at `Default` turned on, and each that fails there run
/// again with each of those switches on alone, to name what it needs.
/// Gives the outcomes, the Roblox they met and how many switches were on.
fn test_next(
    module: &rivet::luau::Luau,
    names: &[String],
    picks: &[usize],
    test: (u64, u64),
    scratch: Option<u64>,
) -> Result<
    (
        Vec<rivet::tests::Outcome>,
        Option<rivet::tests::Server>,
        String,
    ),
    String,
> {
    let trial = rivet::next::Trial::start(test, scratch)?;
    let left = trial.left.clone();
    type Ran = (Vec<rivet::tests::Outcome>, Option<rivet::tests::Server>);
    let tried = (|| -> Result<Ran, String> {
        let version = trial.save_with(&left)?;
        let named: Vec<String> = left.iter().map(|s| s.to_string()).collect();
        eprintln!(
            "the test place with {} switch{} turned on ({}), saved as version {version} of place {}",
            left.len(),
            if left.len() == 1 { "" } else { "es" },
            named.join(", "),
            trial.place.1
        );
        let (mut outcomes, server) =
            rivet::tests::run_picked(module, names, picks, trial.place, Some(version), &[])?;
        let failed: Vec<usize> = (0..outcomes.len())
            .filter(|&k| !outcomes[k].passed && !outcomes[k].skipped)
            .collect();
        if failed.is_empty() {
            return Ok((outcomes, server));
        }
        // Each failure again, with one switch on at a time.
        let again: Vec<usize> = failed.iter().map(|&k| picks[k]).collect();
        let mut needs: Vec<Vec<String>> = vec![Vec::new(); failed.len()];
        for switch in &left {
            let version = trial.save_with(std::slice::from_ref(switch))?;
            let (alone, _) =
                rivet::tests::run_picked(module, names, &again, trial.place, Some(version), &[])?;
            for (n, o) in alone.iter().enumerate() {
                if !o.passed && !o.skipped {
                    needs[n].push(switch.to_string());
                }
            }
        }
        for (n, &k) in failed.iter().enumerate() {
            let o = &mut outcomes[k];
            let said = match needs[n].as_slice() {
                [] => "it passes with each switch on alone: it fails only with several on".into(),
                [one] => format!("it fails with {one} turned on alone"),
                many => format!(
                    "it fails with each of these turned on alone: {}",
                    many.join(", ")
                ),
            };
            o.detail = format!("{said}\n{}", o.detail);
        }
        Ok((outcomes, server))
    })();
    // The test place ends as it began, whatever happened.
    let finished = trial.finish();
    if let Ok(Some(v)) = &finished {
        eprintln!("the test place as it was, saved back as version {v}");
    }
    let (outcomes, server) = tried?;
    finished?;
    let how = format!(
        "with {} switch{} turned on early",
        left.len(),
        if left.len() == 1 { "" } else { "es" }
    );
    Ok((outcomes, server, how))
}

/// `rivet test --roblox --switches`: the tests in eight places, in which
/// each two settings of a place meet in all four ways. A test that fails says
/// which of them it fails with. One that fails is run there once more, since
/// a test that hangs on luck would name a setting that has no part in it.
fn test_switches(
    module: &rivet::luau::Luau,
    names: &[String],
    picks: &[usize],
    test: (u64, u64),
    scratch: Option<u64>,
) -> Result<
    (
        Vec<rivet::tests::Outcome>,
        Option<rivet::tests::Server>,
        String,
    ),
    String,
> {
    use rivet::next::{PLACES, blamed, mixed, settings, told};
    let trial = rivet::next::Trial::start(test, scratch)?;
    let all = settings();
    let sets = mixed(all.len());
    let mut outcomes: Vec<rivet::tests::Outcome> = Vec::new();
    let mut met = None;
    let mut failed = vec![[false; PLACES]; picks.len()];
    let mut said = vec![vec![Vec::new(); PLACES]; picks.len()];
    let tried = (0..PLACES).try_for_each(|p| -> Result<(), String> {
        let version = trial.save_mixed(&all, &sets, p)?;
        let run = |picks: &[usize]| {
            rivet::tests::run_picked(module, names, picks, trial.place, Some(version), &[])
        };
        let (mut here, server) = run(picks)?;
        let bad: Vec<usize> = (0..here.len())
            .filter(|&k| !here[k].passed && !here[k].skipped)
            .collect();
        let again: Vec<usize> = bad.iter().map(|&k| picks[k]).collect();
        for (&k, o) in bad.iter().zip(run(&again)?.0) {
            here[k] = o;
        }
        for (k, o) in here.iter().enumerate() {
            failed[k][p] = !o.passed && !o.skipped;
            said[k][p] = o.said.clone();
        }
        eprintln!(
            "place {} of {PLACES}, version {version}: {} of {} tests failed",
            p + 1,
            failed.iter().filter(|f| f[p]).count(),
            picks.len()
        );
        met = met.take().or(server);
        if outcomes.is_empty() {
            outcomes = here;
        } else {
            for (kept, new) in outcomes.iter_mut().zip(here) {
                if kept.passed && !new.passed || kept.skipped {
                    *kept = new;
                }
            }
        }
        Ok(())
    });
    let finished = trial.finish();
    if let Ok(Some(v)) = &finished {
        eprintln!("the test place as it was, saved back as version {v}");
    }
    tried?;
    finished?;
    for ((o, failed), said) in outcomes.iter_mut().zip(failed).zip(said) {
        // What a test that stopped somewhere printed ends where it stopped.
        if !failed.contains(&true) {
            for what in told(&all, &sets, &said) {
                println!("{}: {what}", o.name);
            }
        }
        if failed.iter().any(|f| *f) {
            let count = failed.iter().filter(|f| **f).count();
            let why = blamed(&all, &sets, failed);
            let said = match why.as_slice() {
                [] if count == PLACES => "it fails however the switches are set".into(),
                [] => format!(
                    "it fails in {count} of {PLACES} places, and no one or two switches say why"
                ),
                [one] => format!("it fails where {one}"),
                many => format!(
                    "it fails in {count} of {PLACES} places, where one of these holds: {}",
                    many.join("; ")
                ),
            };
            o.detail = format!("{said}\n{}", o.detail);
        }
    }
    let how = format!("in {PLACES} places, {} settings on and off", all.len());
    Ok((outcomes, met, how))
}

/// `rivet repl`: reads entries from the terminal, or any input, and says
/// what each gives. An entry with a bracket left open reads on.
fn repl() -> ExitCode {
    use std::io::{BufRead, IsTerminal, Write};
    let stdin = std::io::stdin();
    let terminal = stdin.is_terminal();
    let luau = luau_binary();
    let mut session = rivet::repl::Session::new();
    if terminal {
        println!("Rivet. Type a line to run it; :help lists the rest.");
    }
    let mut entry = String::new();
    let mut lines = stdin.lock().lines();
    loop {
        if terminal {
            print!("{}", if entry.is_empty() { "> " } else { ". " });
            let _ = std::io::stdout().flush();
        }
        let Some(Ok(line)) = lines.next() else {
            break;
        };
        if entry.is_empty() {
            let command = line.trim();
            if let Some(rest) = command.strip_prefix(':') {
                let mut words = rest.split_whitespace();
                match (words.next(), words.next()) {
                    (Some("quit" | "q"), _) => break,
                    (Some("list"), _) => print!("{}", session.list()),
                    (Some("drop"), _) => println!(
                        "{}",
                        if session.drop_last() {
                            "dropped the last entry"
                        } else {
                            "nothing to drop"
                        }
                    ),
                    (Some("clear"), _) => {
                        session.clear();
                        println!("cleared");
                    }
                    (Some("save"), Some(file)) => match std::fs::write(file, session.text()) {
                        Ok(()) => println!("saved {file}"),
                        Err(e) => println!("could not save {file}: {e}"),
                    },
                    _ => println!(
                        ":list   what is kept, numbered as errors number it\n\
                         :drop   forget the last entry\n\
                         :clear  forget them all\n\
                         :save <file>  write what is kept as a Rivet file\n\
                         :quit   leave (or end the input)"
                    ),
                }
                continue;
            }
        }
        entry.push_str(&line);
        entry.push('\n');
        if rivet::repl::incomplete(&entry) {
            continue;
        }
        print!("{}", session.enter(&entry, &luau));
        let _ = std::io::stdout().flush();
        entry.clear();
    }
    if !entry.trim().is_empty() {
        print!("{}", session.enter(&entry, &luau));
    }
    ExitCode::SUCCESS
}

/// `rivet story`: each story's screen, as the stand-in server made it, and
/// what is wrong with it on a phone, a tablet, a computer and a TV; with
/// `--pictures`, a picture of each in that folder.
fn story(path: &Path, only: Option<&str>, pictures: Option<&Path>, level: Level) -> ExitCode {
    let file = if path.is_dir() {
        rivet::packages::install(path, &mut log).and_then(|_| rivet::project::load(path))
    } else {
        read(path)
    };
    let out = file.and_then(|f| {
        let (module, names) = rivet::compile_stories(&f, level, None)
            .map_err(|d| rivet::diag::render_all(&d, &f))?
            .ok_or_else(|| {
                format!(
                    "{} has no stories: write one as `story(\"what it shows\") {{ ... }}`",
                    path.display()
                )
            })?;
        let mut shown =
            rivet::standin::stories(&module, &names, &luau_binary(), pictures.is_some())?;
        if let Some(name) = only {
            shown.retain(|s| s.name == name);
            if shown.is_empty() {
                return Err(format!(
                    "no story is named \"{name}\": {}",
                    names.join(", ")
                ));
            }
        }
        print!("{}", rivet::standin::stories_report(&shown));
        if let Some(folder) = pictures {
            rivet::standin::write_pictures(&shown, folder)?;
            println!("pictures: {}", folder.join("index.html").display());
        }
        Ok(shown.iter().all(|s| s.passed))
    });
    match out {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => ExitCode::FAILURE,
        Err(e) => {
            eprint!("{e}");
            if !e.ends_with('\n') {
                eprintln!();
            }
            ExitCode::FAILURE
        }
    }
}

fn bench(path: &Path, level: Level, budget: f64, only: Option<&str>) -> ExitCode {
    let file = if path.is_dir() {
        rivet::packages::install(path, &mut log).and_then(|_| rivet::project::load(path))
    } else {
        read(path)
    };
    let out = file.and_then(|f| {
        let plan = rivet::plan_tests_of(&f, level, false, only)
            .map_err(|d| rivet::diag::render_all(&d, &f))?
            .filter(|p| !p.program.benches.is_empty())
            .ok_or_else(|| match only {
                Some(only) => format!(
                    "no bench of {} has \"{only}\" in its name, and none is in a file `{only}`",
                    path.display()
                ),
                None => format!(
                    "{} has no benches: write one as `bench(\"what it times\") {{ ... }}`",
                    path.display()
                ),
            })?;
        eprint!("{}", rivet::diag::render_all(&plan.warnings, &f));
        let p = &plan.program;
        let mut off = Vec::new();
        let mut timings = Vec::new();
        for &b in &p.benches {
            let name = p.fns[b as usize].test.clone().unwrap();
            match plan.reach.roblox.iter().find(|(g, _)| *g == b) {
                Some((_, why)) => timings.push(rivet::tests::Timing {
                    name,
                    ways: Vec::new(),
                    detail: format!("not timed: it reaches Roblox, {why}"),
                    passed: true,
                }),
                None => off.push(name),
            }
        }
        if let Some(module) = &plan.off
            && !off.is_empty()
        {
            timings.extend(rivet::tests::bench(module, &luau_binary(), &off, budget)?);
            // In the order they are written.
            timings.sort_by_key(|t| {
                p.benches
                    .iter()
                    .position(|&b| p.fns[b as usize].test.as_deref() == Some(&t.name))
            });
        }
        print!("{}", rivet::tests::bench_report(&timings));
        Ok(timings.iter().all(|t| t.passed))
    });
    match out {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => ExitCode::FAILURE,
        Err(e) => {
            eprint!("{e}");
            if !e.ends_with('\n') {
                eprintln!();
            }
            ExitCode::FAILURE
        }
    }
}

/// Luau: $RIVET_LUAU, then the one beside rivet, as `rivet setup` puts it,
/// then the PATH's.
fn luau_binary() -> PathBuf {
    if let Some(set) = std::env::var_os("RIVET_LUAU") {
        return PathBuf::from(set);
    }
    let beside = std::env::current_exe().ok().and_then(|me| {
        Some(
            me.parent()?
                .join(format!("luau{}", std::env::consts::EXE_SUFFIX)),
        )
    });
    match beside {
        Some(p) if p.is_file() => p,
        _ => PathBuf::from("luau"),
    }
}

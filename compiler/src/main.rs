//! The `anvil` command.

use std::path::{Path, PathBuf};
use std::process::{Command, ExitCode};

use anvil::optimize::Level;
use anvil::source::SourceFile;

const USAGE: &str = "\
usage:
  anvil setup                       put anvil, and the luau beside it, on your PATH, and
                                    install the VS Code extension beside it and Anvil's
                                    Studio plugin
  anvil update                      install the newest build from GitHub: anvil, luau, the
                                    VS Code extension and the Studio plugin, as `anvil setup` does
  anvil --version                   the numbered release this anvil is
  anvil new <folder> [<start>]      make a game to start from, with a GitHub workflow that
                                    checks and tests it: pad (the smallest), obby, round, or
                                    lobby, a lobby and a match, two places sharing code
  anvil dev [<project>] [-O0|-O1]   build and test the game, then again on every save;
                                    Anvil's Studio plugin puts each build in the open place
                                    by itself. Makes build/place.rbxl when there is none
  anvil play [<project>] [-O0|-O1]  `anvil dev`, then a playtest in Studio: in the Studio
                                    that has the game's place open, or in one it opens on
                                    build/place.rbxl. Studio's output follows, each line of
                                    the game's Luau named by its Anvil line. With a
                                    `anvil dev` of the game running, asks it instead
  anvil build <project> [-O0|-O1]   write the project's build folder
  anvil place <project> [-O0|-O1] [--template <place>] [--archive]
                                    build, then make build/place.rbxl and build/anvil.rbxm;
                                    with a template, a place file or a Roblox Archive, the
                                    place is it with Anvil's scripts put in; with --archive
                                    or an archive as the template, the place is
                                    build/place.rbx, an archive
  anvil publish <project> <place id> [--live] [--restart] [-O0|-O1]
                                    build into the place as it is on Roblox and upload it
                                    through Open Cloud: a saved version, or with --live a
                                    published one; --restart then moves players on older
                                    versions to it. The key is $ROBLOX_API_KEY
  anvil publish <package>           check an Anvil package and put this version of it in the
                                    registry its anvil.toml names, where games add it as
                                    `anvil:scope/name`
  anvil products <project> <place id>
                                    make the game's developer products, each `@product`, in
                                    the place's game through Open Cloud, or change them to
                                    match the code, and write their ids into anvil.lock,
                                    which every build reads. `anvil publish` does it first
  anvil errors <project> [<versions>]
                                    the live errors of the last versions published from here
                                    (3 unless given), from server and client logs, named by
                                    the Anvil lines each version was built from
  anvil logs <project> [<versions>]  the live prints and warnings of the same versions, each
                                    kind once by its template, with how many, the latest
                                    values and the Anvil line that writes it
  anvil assets <project> <place id>  upload each file an asset struct names with @file that
                                    isn't on Roblox yet, or changed, as the owner of the
                                    place's game, and keep its id in assets.lock; `anvil
                                    publish` does it first
  anvil data <project> <place id> <saved struct> <user id> [<field> = <value>] [--studio]
                                    a player's save, as the game in that place keeps it, read
                                    through Open Cloud and shown as Anvil writes it; with a
                                    field and a value, change it, unless the player is in a
                                    server of the game, which would save over the change;
                                    with --studio, the save Studio's playtests keep instead
  anvil add [<project>] <package> [as <name>]
                                    add a package to the game: Wally's `scope/name`, with
                                    `@1.2` for a version, for a Luau package; for an Anvil
                                    one, `anvil:scope/name` from the game's registry, a
                                    folder, or a git address (`#tag` for a tag). Its code
                                    then writes `use <name>`, by default the package's own
                                    name. anvil.toml asks for it, anvil.lock pins it
  anvil remove [<project>] <name>   take a package out of the game
  anvil outdated [<project>] [<name>...] [--update | --latest]
                                    each package behind: the version anvil.lock holds, the
                                    newest its requirement fits and the latest; --update
                                    moves each to what fits, --latest to the latest, raising
                                    its requirement in anvil.toml
  anvil convert <luau game> <folder> [--keep <path>]...
                                    write a Luau game, laid out as Rojo lays it or a place
                                    file (.rbxl), again in Anvil, in a new folder; a file
                                    that can't be written in Anvil stays Luau under
                                    <folder>/place/, used from the Anvil by its path, as
                                    --keep keeps one by its path in the place
                                    (ServerScriptService/Modules/Shop); a place file's
                                    world is kept there too
  anvil run <file.av> [-O0|-O1]     compile and run off Roblox, on Luau's own runtime
  anvil test <project|file.av> [-O0|-O1] [--coverage|--roblox [--next]] [--verbose]
                                    run the program's tests off Roblox, each on its own,
                                    those that reach Roblox on Anvil's stand-in server;
                                    with --coverage, list the lines no test ran; with
                                    --roblox, the tests that reach Roblox on a real server
                                    of the test place too, through Open Cloud, where the
                                    stand-in must give the same outcome, and the Roblox
                                    they ran on; --next runs them with each switch the
                                    place leaves at Default turned on, saved as a version
                                    of the scratch place (or of the test place, then saved
                                    back), and names the switch a failure needs; --verbose
                                    shows what each test printed and the bytes the server
                                    sent each player, and with --roblox the place's
                                    switches for changes Roblox rolls out
  anvil repl                        type Anvil, see what it gives: each entry is checked and
                                    run with those kept before it, on Anvil's stand-in
                                    server; a value on its own is shown with its type.
                                    :list, :drop, :clear, :save <file>, :quit
  anvil story <project|file.av> [<name>] [-O0|-O1]
                                    show the program's stories, or the one named, on Anvil's
                                    stand-in server: each Instance of its screen a line,
                                    with its text, place and size
  anvil bench <project|file.av> [-O0|-O1] [--seconds <n>]
                                    time the program's benches off Roblox, each on Luau's
                                    interpreter and with native code, as a Roblox server
                                    runs @native functions: <n> seconds each way, 1 unless
                                    given. `anvil test` runs each bench once
  anvil standin <file.luau>         run Luau on Anvil's stand-in server, as a Luau execution
                                    task runs on a real one
  anvil profile <project|file.av> [<profile>] [-O0|-O1]
                                    where the time went, by Anvil's names and lines: of a
                                    Script Profiler export (.json) from Studio, or of a
                                    luau --profile dump; with none, run the program off
                                    Roblox under luau --profile
  anvil fmt [--check] <path>...     put .av files, or every one in a folder, in Anvil's
                                    one layout; with --check, list the ones it would change
  anvil fix <path>...               rewrite each form Anvil has changed as Anvil writes it
                                    now, and each warning whose fix is sure, in a game, a
                                    file, or every game and file in a folder; then list the
                                    errors left, as `anvil check` does
  anvil luau <file.av> [-O0|-O1]    print the Luau Anvil writes
  anvil check <project|file.av>     check the game as a build does, writing nothing, and list
                                    its errors, or else its warnings: code that checks and
                                    is likely a mistake. Fails on either, for CI
  anvil doc [<project>] [<name>]    the game's structs, enums and functions with their doc
                                    comments; with a name, that one whole: the game's, Roblox's
                                    (`Part`, `Part.Touched`, `math.floor`, `Enum.Material`) or
                                    Anvil's (`list.sort`)
  anvil explain [<code>]            what an error's code means, the code that gives it, and
                                    the fix: `anvil explain no-name`; with none, every code
  anvil lsp                         Anvil's language server, for an editor, on stdin and stdout
  anvil debug                       Anvil's debugger, for an editor, on stdin and stdout: a
                                    program's tests stop at breakpoints on Anvil lines
  anvil tree <file.av>              print the syntax tree, without places
  anvil tokens <file.av>            print the tokens by their names in
                                    compiler/grammar/anvil.y, one a line

The level is -O1 unless given. `anvil run`, `anvil test` and `anvil dev` find Luau through $ANVIL_LUAU,
which `eval \"$(sh tools/build-luau.sh)\"` sets, then beside anvil, then on the PATH.";

fn main() -> ExitCode {
    // Code nested deep is read by recursion: room for it.
    anvil::deep(command)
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
    let places = match anvil::project::places(dir) {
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
        ["build", dir] => anvil::project::build(Path::new(dir), level).map(|b| {
            eprint!("{}", b.warnings);
            println!("built {}", shown(&b.build))
        }),
        ["place", dir, flags @ ..] => match place_flags(flags) {
            Some((template, archive)) => {
                anvil::project::place(Path::new(dir), level, template, archive).map(|o| {
                    eprint!("{}", o.warnings);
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
            anvil::packages::registry::publish(Path::new(dir), &mut log).map(|r| println!("{r}"))
        }
        ["publish", dir, place, flags @ ..] => publish(dir, place, flags, level),
        ["products", dir, place] => products(dir, place),
        ["add", args @ ..] => add(args),
        ["outdated", args @ ..] => outdated(args),
        ["remove", name] => {
            anvil::packages::remove(Path::new("."), name, &mut log).map(|r| println!("{r}"))
        }
        ["remove", dir, name] => {
            anvil::packages::remove(Path::new(dir), name, &mut log).map(|r| println!("{r}"))
        }
        ["errors", dir] => anvil::project::game_of(Path::new(dir))
            .and_then(|_| anvil::publish::errors(Path::new(dir), 3))
            .map(|r| print!("{r}")),
        ["errors", dir, n] => match n.parse() {
            Ok(n) if n > 0 => anvil::publish::errors(Path::new(dir), n).map(|r| print!("{r}")),
            _ => Err(USAGE.to_string()),
        },
        ["logs", dir] => anvil::project::game_of(Path::new(dir))
            .and_then(|_| anvil::publish::logs(Path::new(dir), 3))
            .map(|r| print!("{r}")),
        ["logs", dir, n] => match n.parse() {
            Ok(n) if n > 0 => anvil::publish::logs(Path::new(dir), n).map(|r| print!("{r}")),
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
                anvil::data::data(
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
        ["assets", dir, place] => match place.parse() {
            Ok(place) => anvil::assets::upload(Path::new(dir), place).map(|r| print!("{r}")),
            _ => Err(USAGE.to_string()),
        },
        ["setup"] => anvil::setup::setup().map(|r| print!("{r}")),
        ["update"] => anvil::update::update().map(|r| print!("{r}")),
        ["--version"] | ["version"] => {
            print!("{}", anvil::version::describe());
            Ok(())
        }
        ["new", dir] => anvil::setup::new_game(Path::new(dir), None).map(|r| print!("{r}")),
        ["new", dir, start] => {
            anvil::setup::new_game(Path::new(dir), Some(start)).map(|r| print!("{r}"))
        }
        ["dev"] => dev(Path::new("."), level, false),
        ["dev", dir] => dev(Path::new(dir), level, false),
        ["play"] => dev(Path::new("."), level, true),
        ["play", dir] => dev(Path::new(dir), level, true),
        ["run", file] => return run(Path::new(file), level),
        ["standin", file] => std::fs::read_to_string(file)
            .map_err(|e| format!("{file}: {e}"))
            .and_then(|text| anvil::standin::run_file(&text, &luau_binary()))
            .map(|out| print!("{out}")),
        ["lsp"] => anvil::editor::server::run(),
        ["debug"] => anvil::debug::serve(luau_binary()),
        ["check", path] => return check(Path::new(path)),
        ["explain"] => anvil::codes::explain(None).map(|r| print!("{r}")),
        ["explain", code] => anvil::codes::explain(Some(code)).map(|r| print!("{r}")),
        ["doc"] => return doc(Path::new("."), None),
        ["doc", x] if Path::new(x).join("main.av").is_file() => return doc(Path::new(x), None),
        ["doc", name] => return doc(Path::new("."), Some(name)),
        ["doc", dir, name] => return doc(Path::new(dir), Some(name)),
        ["fmt", paths @ ..] if !paths.is_empty() => return fmt(paths),
        ["fix", paths @ ..] if !paths.is_empty() => return fix(paths),
        ["profile", path] => return profile(Path::new(path), None, level),
        ["profile", path, dump] => return profile(Path::new(path), Some(Path::new(dump)), level),
        ["repl"] => return repl(),
        ["story", path] => return story(Path::new(path), None, level),
        ["story", path, name] => return story(Path::new(path), Some(name), level),
        ["bench", path] => return bench(Path::new(path), level, 1.0),
        ["bench", path, "--seconds", n] => match n.parse::<f64>() {
            Ok(n) if n > 0.0 && n.is_finite() => return bench(Path::new(path), level, n),
            _ => Err(USAGE.to_string()),
        },
        ["test", path] => return test(Path::new(path), level, TestRun::default()),
        ["test", rest @ ..] if !rest.is_empty() => {
            let mut run = TestRun::default();
            let mut paths = Vec::new();
            for a in rest {
                match *a {
                    "--coverage" => run.coverage = true,
                    "--roblox" => run.roblox = true,
                    "--next" => run.next = true,
                    "--verbose" => run.verbose = true,
                    a if !a.starts_with("--") => paths.push(a),
                    _ => paths.clear(),
                }
            }
            match paths[..] {
                [path] if !(run.coverage && run.roblox) && (run.roblox || !run.next) => {
                    anvil::tests::WEIGH.store(run.verbose, std::sync::atomic::Ordering::Relaxed);
                    return test(Path::new(path), level, run);
                }
                _ => Err(USAGE.to_string()),
            }
        }
        ["luau", file] => read(Path::new(file)).and_then(|f| {
            anvil::compile_sides(&f, level)
                .map(|s| {
                    eprint!("{}", anvil::diag::render_all(&s.warnings, &f));
                    print!("{}", s.server.text);
                    if let Some(c) = s.client {
                        print!("\n-- ---- each player's client ----\n\n{}", c.text);
                    }
                })
                .map_err(|d| anvil::diag::render_all(&d, &f))
        }),
        ["tree", file] => read(Path::new(file)).and_then(|f| {
            anvil::syntax::parse(&f.text)
                .map(|t| print!("{}", t.sexp()))
                .map_err(|d| d.render(&f))
        }),
        ["tokens", file] => read(Path::new(file)).and_then(|f| {
            anvil::syntax::lexer::lex(&f.text)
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

/// `anvil dev`, once the folder holds a game.
fn dev(dir: &Path, level: Level, play: bool) -> Result<(), String> {
    if !anvil::project::is_game(dir) {
        let here = if dir == Path::new(".") {
            "this folder".to_string()
        } else {
            dir.display().to_string()
        };
        return Err(format!(
            "no game in {here}: a game is a folder with main.av. `anvil new <folder>` makes one"
        ));
    }
    if play && let Some(port) = anvil::studio::running_dev(&anvil::dev::game_name(dir), dir) {
        anvil::studio::play_through(port);
    }
    anvil::dev::run_with(dir, level, &luau_binary(), play)
}

/// `anvil convert <luau game> <folder> [--keep <path>]...`.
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
            "{}: not empty; anvil convert writes a new folder",
            to.display()
        ));
    }
    let scratch = std::env::temp_dir().join(format!("anvil-convert-{}", std::process::id()));
    let out = anvil::convert::convert(Path::new(from), &keep, &scratch);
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
    print!("{}", anvil::convert::report(&out));
    Ok(())
}

/// What `anvil add` and a build say as they fetch packages.
fn log(line: &str) {
    eprintln!("{line}");
}

/// `anvil add [<project>] <package> [as <name>]`.
fn add(args: &[&str]) -> Result<(), String> {
    let (dir, rest) = match args {
        [first, rest @ ..] if !rest.is_empty() && anvil::project::is_game(Path::new(first)) => {
            (Path::new(*first), rest)
        }
        _ => (Path::new("."), args),
    };
    let (spec, alias) = match rest {
        [spec] => (*spec, None),
        [spec, "as", name] => (*spec, Some(*name)),
        _ => return Err(USAGE.to_string()),
    };
    anvil::packages::add(dir, spec, alias, &mut log).map(|r| println!("{r}"))
}

/// `anvil outdated [<project>] [<name>...] [--update | --latest]`.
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
            "`{flag}` is not a flag of `anvil outdated`\n\n{USAGE}"
        ));
    }
    let (dir, names) = match rest.as_slice() {
        [first, names @ ..] if anvil::project::is_game(Path::new(first)) => {
            (Path::new(*first), names)
        }
        names => (Path::new("."), names),
    };
    let names: Vec<String> = names.iter().map(|n| n.to_string()).collect();
    if update || latest {
        anvil::packages::outdated::update(dir, &names, latest, &mut log).map(|r| println!("{r}"))
    } else {
        anvil::packages::outdated::outdated(dir, &names, &mut log).map(|r| println!("{r}"))
    }
}

/// A place id, as `anvil publish` and `anvil products` take it.
fn place_id(place: &str) -> Result<u64, String> {
    place.parse().map_err(|_| {
        format!(
            "`{place}` is not a place id: copy it from the place's page on Creator Hub\n\n{USAGE}"
        )
    })
}

/// `anvil products`: the game's developer products, made in the place's
/// game.
fn products(dir: &str, place: &str) -> Result<(), String> {
    let place = place_id(place)?;
    let dir = Path::new(dir);
    // A game of several places makes its products place by place.
    anvil::project::game_of(dir)?;
    let universe = anvil::cloud::universe_of(place)?;
    let mut said = false;
    anvil::products::sync(dir, universe, &mut |line| {
        said = true;
        println!("{line}")
    })?;
    if !said {
        println!("the products of game {universe} already match the code");
    }
    Ok(())
}

/// `anvil publish`: the place, then `--live` and `--restart`.
fn publish(dir: &str, place: &str, flags: &[&str], level: Level) -> Result<(), String> {
    // A game of several places is published place by place.
    anvil::project::game_of(Path::new(dir))?;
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
    let uploaded = anvil::assets::upload(Path::new(dir), place)?;
    if uploaded.starts_with("uploaded") {
        print!("{uploaded}");
    }
    let p = anvil::publish::publish(Path::new(dir), level, place, live, restart)?;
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

/// `anvil place`'s flags after the project: `--template <place>` and
/// `--archive`, each at most once, in either order.
fn place_flags<'a>(flags: &[&'a str]) -> Option<(Option<&'a Path>, bool)> {
    let (mut template, mut archive) = (None, false);
    let mut rest = flags.iter();
    while let Some(flag) = rest.next() {
        match *flag {
            "--template" if template.is_none() => template = Some(Path::new(*rest.next()?)),
            "--archive" if !archive => archive = true,
            _ => return None,
        }
    }
    Some((template, archive))
}

/// `anvil fmt`: each file in its layout, written back, or with `--check`
/// listed when it would change.
fn fmt(args: &[&str]) -> ExitCode {
    let check = args.contains(&"--check");
    let mut files = Vec::new();
    for a in args.iter().filter(|a| **a != "--check") {
        anvil_files(Path::new(a), &mut files);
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
        match anvil::syntax::format::format(&text) {
            Ok(out) if out == text => {}
            Ok(_) if check => {
                println!(
                    "{} is not in Anvil's layout: anvil fmt {}",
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

/// `anvil fix <path>...`: each rewrite, then the errors left.
fn fix(paths: &[&str]) -> ExitCode {
    let mut fixed = Vec::new();
    let mut failed = false;
    for p in paths {
        match anvil::fix::fix(Path::new(p), &mut log) {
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

/// An `.av` file, or every one in a folder and the folders in it, in order.
fn anvil_files(path: &Path, out: &mut Vec<PathBuf>) {
    if path.is_dir() {
        let mut entries: Vec<PathBuf> = std::fs::read_dir(path)
            .map(|d| d.filter_map(|e| e.ok().map(|e| e.path())).collect())
            .unwrap_or_default();
        entries.sort();
        for e in entries {
            if e.is_dir() && e.file_name().is_some_and(|n| n == "build") {
                continue;
            }
            if e.is_dir() || e.extension().is_some_and(|x| x == "av") {
                anvil_files(&e, out);
            }
        }
    } else {
        out.push(path.to_path_buf());
    }
}

/// A file, or for `main.av`, its project: it and the files it uses.
fn read(path: &Path) -> Result<SourceFile, String> {
    if path.file_name().is_some_and(|n| n == "main.av") {
        let dir = path.parent().filter(|d| !d.as_os_str().is_empty());
        return anvil::project::load(dir.unwrap_or(Path::new(".")));
    }
    let text = std::fs::read_to_string(path).map_err(|e| format!("{}: {e}", path.display()))?;
    let name = path
        .file_name()
        .map_or("main.av".into(), |n| n.to_string_lossy().into_owned());
    Ok(SourceFile::alone(name, text))
}

/// `anvil check`: the game's errors, or else its warnings, and a failure on
/// either, for CI.
/// `anvil doc`: a game's own declarations, or one name, as `anvil::doc`
/// says. With no game in the folder, a name is looked up in Roblox's API
/// and Anvil's own alone.
fn doc(dir: &Path, name: Option<&str>) -> ExitCode {
    let file = if dir.join("main.av").is_file() {
        match anvil::packages::install(dir, &mut log).and_then(|_| anvil::project::load(dir)) {
            Ok(f) => f,
            Err(e) => {
                eprint!("{e}");
                return ExitCode::FAILURE;
            }
        }
    } else if name.is_some() {
        SourceFile::new("main.av", String::new())
    } else {
        eprintln!("{}: no main.av here", dir.display());
        return ExitCode::FAILURE;
    };
    // Its packages and the Luau modules it reads are part of the API it names.
    let packages = file.api();
    let said = anvil::deep(|| {
        anvil::roblox::with(packages.as_deref(), || {
            let a = anvil::editor::analysis::analyze(file, None);
            anvil::doc::doc(&a, name)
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

fn check(path: &Path) -> ExitCode {
    let file = if path.is_dir() {
        anvil::project::root_of(path)
            .and_then(|root| anvil::packages::install(&root, &mut log))
            .and_then(|_| anvil::project::load(path))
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
    match anvil::warnings(&file) {
        Ok(w) if w.is_empty() => {
            println!("{}: no errors, no warnings", path.display());
            ExitCode::SUCCESS
        }
        Ok(w) => {
            print!("{}", anvil::diag::render_all(&w, &file));
            let n = w.len();
            println!("{n} warning{}", if n == 1 { "" } else { "s" });
            ExitCode::FAILURE
        }
        Err(d) => {
            print!("{}", anvil::diag::render_all(&d, &file));
            ExitCode::FAILURE
        }
    }
}

/// One file's server module; its warnings go to stderr, before what it does.
fn compile(file: &SourceFile, level: Level) -> Result<anvil::luau::Luau, String> {
    let sides = anvil::compile_sides(file, level).map_err(|d| anvil::diag::render_all(&d, file))?;
    eprint!("{}", anvil::diag::render_all(&sides.warnings, file));
    Ok(sides.server)
}

/// Compiles one file and runs it with Luau's command line, printing what it
/// prints, with Luau's line numbers turned into Anvil's.
fn run(path: &Path, level: Level) -> ExitCode {
    let out = read(path)
        .and_then(|f| compile(&f, level))
        .and_then(|luau| {
            let dir = std::env::temp_dir().join(format!("anvil-run-{}", std::process::id()));
            std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
            let stem = path
                .file_stem()
                .map_or("main".into(), |s| s.to_string_lossy().into_owned());
            let file = dir.join(format!("{stem}.luau"));
            // Luau's own runtime has no `warn`: it prints, marked, on the
            // header comment's line, so that no line moves.
            let text = luau.text.replacen(
                "-- Written by Anvil",
                "local function warn(...) print(\"warning:\", ...) end -- Written by Anvil",
                1,
            );
            std::fs::write(&file, &text).map_err(|e| e.to_string())?;
            let result = Command::new(luau_binary()).arg(&file).output();
            let _ = std::fs::remove_dir_all(&dir);
            let out = result.map_err(|e| format!("could not run Luau ({e}); set $ANVIL_LUAU"))?;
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

/// `anvil profile`: a profile in Anvil's names. With no profile given, the
/// server's module runs off Roblox under `luau --profile`, with Luau's vector
/// standing in for Vector3, as in the bench, on the header comment's line so
/// that no line moves and the `--!` lines stay first.
fn profile(path: &Path, dump: Option<&Path>, level: Level) -> ExitCode {
    let file = if path.is_dir() {
        anvil::project::load(path)
    } else {
        read(path)
    };
    let out = file.and_then(|f| {
        let sides = anvil::compile_sides(&f, level).map_err(|d| anvil::diag::render_all(&d, &f))?;
        let text = match dump {
            Some(d) => std::fs::read_to_string(d).map_err(|e| format!("{}: {e}", d.display()))?,
            None => {
                let dir =
                    std::env::temp_dir().join(format!("anvil-profile-{}", std::process::id()));
                std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
                let mut lines: Vec<&str> = sides.server.text.lines().collect();
                let header = lines
                    .iter()
                    .position(|l| l.starts_with("-- Written by Anvil"))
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
                    .map_err(|e| format!("could not run Luau ({e}); set $ANVIL_LUAU"));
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
        let p = anvil::profile::read(&text)?;
        let mut modules = vec![anvil::profile::Module {
            luau: &sides.server,
            ends: &[".Anvil.main", "main.luau"],
        }];
        if let Some(c) = &sides.client {
            modules.push(anvil::profile::Module {
                luau: c,
                ends: &[".Anvil.client", "client.luau"],
            });
        }
        print!("{}", anvil::profile::report(&p, &modules));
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

/// How `anvil test` runs: `--coverage`, `--roblox`, `--next`, `--verbose`.
#[derive(Default, Clone, Copy)]
struct TestRun {
    coverage: bool,
    roblox: bool,
    next: bool,
    verbose: bool,
}

/// Compiles a program's tests and runs each off Roblox, and with `roblox`
/// those that reach Roblox on it, printing how each went. Fails when one
/// fails, or when there are none.
fn test(path: &Path, level: Level, run: TestRun) -> ExitCode {
    let TestRun {
        coverage, roblox, ..
    } = run;
    let file = if path.is_dir() {
        anvil::project::root_of(path)
            .and_then(|root| anvil::packages::install(&root, &mut log))
            .and_then(|_| anvil::project::load(path))
    } else {
        read(path)
    };
    let out = file.and_then(|f| {
        // Each story is shown once, so one that stops fails like a test.
        let stories =
            match anvil::compile_stories(&f, level).map_err(|d| anvil::diag::render_all(&d, &f))? {
                Some((module, names)) => anvil::standin::stories(&module, &names, &luau_binary())?
                    .into_iter()
                    .map(|s| anvil::tests::Outcome {
                        name: format!("story \"{}\"", s.name),
                        passed: s.passed,
                        detail: if s.passed { String::new() } else { s.detail },
                        on_roblox: false,
                        skipped: false,
                        physics: false,
                    })
                    .collect(),
                None => Vec::new(),
            };
        let Some(mut plan) =
            anvil::plan_tests(&f, level, coverage).map_err(|d| anvil::diag::render_all(&d, &f))?
        else {
            if stories.is_empty() {
                return Err(format!(
                    "{} has no tests: write one as `test(\"what it checks\") {{ ... }}`",
                    path.display()
                ));
            }
            print!("{}", anvil::tests::report(&stories));
            return Ok(stories.iter().all(|o| o.passed));
        };
        eprint!("{}", anvil::diag::render_all(&plan.warnings, &f));
        // What the game keeps of its place is in the world its tests on
        // Roblox start in, as in the place it builds.
        if path.is_dir() {
            plan.keep(path)?;
        }
        let (off, lines) = match &plan.off {
            Some(module) => anvil::tests::run_counting(module, &luau_binary(), coverage)?,
            None => (Vec::new(), None),
        };
        // Tests that reach Roblox run on the stand-in server off Roblox,
        // and with --roblox on a real server too, where the two must agree.
        // There Roblox is asked about each asset id too.
        let mut server = None;
        let mut turned_on = None;
        let assets = if roblox && !run.next {
            anvil::tests::asset_ids(&plan.program)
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
            anvil::tests::test_place(dir).or_else(|_| anvil::tests::test_place(Path::new(".")))
        };
        let on = match &plan.roblox {
            Some((module, names)) => {
                let stand_in = anvil::standin::run(module, names, &luau_binary())?;
                if roblox {
                    let dir = if path.is_dir() {
                        path
                    } else {
                        path.parent().unwrap_or(path)
                    };
                    let place = place()?;
                    // A test that needs physics needs it there too, since a
                    // Luau execution task runs none: it stays skipped.
                    let (physics, stand_in): (Vec<_>, Vec<_>) =
                        stand_in.into_iter().partition(|s| s.physics);
                    let picks: Vec<usize> = (0..names.len())
                        .filter(|&i| !physics.iter().any(|s| s.name == names[i]))
                        .collect();
                    let mut real = if run.next {
                        let scratch = anvil::tests::scratch_place(dir)
                            .or_else(|| anvil::tests::scratch_place(Path::new(".")));
                        let (real, met, n) = test_next(module, names, &picks, place, scratch)?;
                        server = met;
                        turned_on = Some(n);
                        // The stand-in is today's Roblox: a test that
                        // fails only on the next is the news, not a fault.
                        real
                    } else {
                        let (real, met) =
                            anvil::tests::run_picked(module, names, &picks, place, None, &asks)?;
                        server = met;
                        // With every test needing physics, no task asked.
                        if picks.is_empty() && !asks.is_empty() {
                            server = anvil::tests::ask_assets(&asks, place)?;
                        }
                        anvil::standin::compare(real, &stand_in)
                    };
                    real.extend(physics);
                    Some(real)
                } else {
                    Some(stand_in)
                }
            }
            None => {
                if !asks.is_empty() {
                    server = anvil::tests::ask_assets(&asks, place()?)?;
                }
                None
            }
        };
        let mut outcomes = anvil::tests::merge(&plan.program, &plan.reach, off, on);
        if !assets.is_empty() {
            let said = server.as_ref().map_or(&[][..], |s| &s.assets[..]);
            outcomes.push(anvil::tests::asset_outcome(&assets, said));
        }
        outcomes.extend(stories);
        print!(
            "{}",
            anvil::tests::report_on(&outcomes, server.as_ref(), turned_on, run.verbose)
        );
        if let (Some(lines), Some(module)) = (lines, &plan.off) {
            print!("{}", anvil::tests::coverage_report(&lines, &f, &module.map));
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

/// `anvil test --roblox --next`: the tests on Roblox with every switch the
/// test place leaves at `Default` turned on, and each that fails there run
/// again with each of those switches on alone, to name what it needs.
/// Gives the outcomes, the Roblox they met and how many switches were on.
fn test_next(
    module: &anvil::luau::Luau,
    names: &[String],
    picks: &[usize],
    test: (u64, u64),
    scratch: Option<u64>,
) -> Result<
    (
        Vec<anvil::tests::Outcome>,
        Option<anvil::tests::Server>,
        usize,
    ),
    String,
> {
    let trial = anvil::next::Trial::start(test, scratch)?;
    let left = trial.left.clone();
    type Ran = (Vec<anvil::tests::Outcome>, Option<anvil::tests::Server>);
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
            anvil::tests::run_picked(module, names, picks, trial.place, Some(version), &[])?;
        let failed: Vec<usize> = (0..outcomes.len())
            .filter(|&k| !outcomes[k].passed)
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
                anvil::tests::run_picked(module, names, &again, trial.place, Some(version), &[])?;
            for (n, o) in alone.iter().enumerate() {
                if !o.passed {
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
    Ok((outcomes, server, left.len()))
}

/// `anvil repl`: reads entries from the terminal, or any input, and says
/// what each gives. An entry with a bracket left open reads on.
fn repl() -> ExitCode {
    use std::io::{BufRead, IsTerminal, Write};
    let stdin = std::io::stdin();
    let terminal = stdin.is_terminal();
    let luau = luau_binary();
    let mut session = anvil::repl::Session::new();
    if terminal {
        println!("Anvil. Type a line to run it; :help lists the rest.");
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
                         :save <file>  write what is kept as an Anvil file\n\
                         :quit   leave (or end the input)"
                    ),
                }
                continue;
            }
        }
        entry.push_str(&line);
        entry.push('\n');
        if anvil::repl::incomplete(&entry) {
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

/// `anvil story`: each story's screen, as the stand-in server made it.
fn story(path: &Path, only: Option<&str>, level: Level) -> ExitCode {
    let file = if path.is_dir() {
        anvil::packages::install(path, &mut log).and_then(|_| anvil::project::load(path))
    } else {
        read(path)
    };
    let out = file.and_then(|f| {
        let (module, names) = anvil::compile_stories(&f, level)
            .map_err(|d| anvil::diag::render_all(&d, &f))?
            .ok_or_else(|| {
                format!(
                    "{} has no stories: write one as `story(\"what it shows\") {{ ... }}`",
                    path.display()
                )
            })?;
        let mut shown = anvil::standin::stories(&module, &names, &luau_binary())?;
        if let Some(name) = only {
            shown.retain(|s| s.name == name);
            if shown.is_empty() {
                return Err(format!(
                    "no story is named \"{name}\": {}",
                    names.join(", ")
                ));
            }
        }
        print!("{}", anvil::standin::stories_report(&shown));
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

fn bench(path: &Path, level: Level, budget: f64) -> ExitCode {
    let file = if path.is_dir() {
        anvil::packages::install(path, &mut log).and_then(|_| anvil::project::load(path))
    } else {
        read(path)
    };
    let out = file.and_then(|f| {
        let plan = anvil::plan_tests(&f, level, false)
            .map_err(|d| anvil::diag::render_all(&d, &f))?
            .filter(|p| !p.program.benches.is_empty())
            .ok_or_else(|| {
                format!(
                    "{} has no benches: write one as `bench(\"what it times\") {{ ... }}`",
                    path.display()
                )
            })?;
        eprint!("{}", anvil::diag::render_all(&plan.warnings, &f));
        let p = &plan.program;
        let mut off = Vec::new();
        let mut timings = Vec::new();
        for &b in &p.benches {
            let name = p.fns[b as usize].test.clone().unwrap();
            match plan.reach.roblox.iter().find(|(g, _)| *g == b) {
                Some((_, why)) => timings.push(anvil::tests::Timing {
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
            timings.extend(anvil::tests::bench(module, &luau_binary(), &off, budget)?);
            // In the order they are written.
            timings.sort_by_key(|t| {
                p.benches
                    .iter()
                    .position(|&b| p.fns[b as usize].test.as_deref() == Some(&t.name))
            });
        }
        print!("{}", anvil::tests::bench_report(&timings));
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

/// Luau: $ANVIL_LUAU, then the one beside anvil, as `anvil setup` puts it,
/// then the PATH's.
fn luau_binary() -> PathBuf {
    if let Some(set) = std::env::var_os("ANVIL_LUAU") {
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

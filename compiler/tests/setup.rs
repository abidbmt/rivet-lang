//! `anvil new` and `anvil setup`, run as the owner runs them.

use std::path::{Path, PathBuf};
use std::process::Command;

fn scratch(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("anvil-setup-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

fn anvil(args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_anvil"))
        .args(args)
        .output()
        .unwrap();
    let text =
        String::from_utf8_lossy(&out.stdout).to_string() + &String::from_utf8_lossy(&out.stderr);
    (out.status.success(), text)
}

#[test]
fn new_makes_a_game_that_builds_and_passes_its_test() {
    let top = scratch("new");
    let game = top.join("my-game");
    let g = game.to_str().unwrap();
    let (ok, said) = anvil(&["new", g]);
    assert!(ok, "{said}");
    assert!(said.contains("next: anvil dev"), "{said}");
    let (ok, said) = anvil(&["place", g]);
    assert!(ok, "{said}");
    assert!(game.join("build/place.rbxl").is_file());
    // A build after it leaves the place, which may be open in Studio.
    let (ok, said) = anvil(&["build", g]);
    assert!(ok, "{said}");
    assert!(game.join("build/place.rbxl").is_file());
    assert!(game.join("build/anvil.rbxm").is_file());
    let (ok, said) = anvil(&["fmt", "--check", g]);
    assert!(ok && said.is_empty(), "{said}");
    if std::env::var_os("ANVIL_LUAU").is_some() {
        let (ok, said) = anvil(&["test", g]);
        assert!(ok && said.contains("1 passed"), "{said}");
    }
    let (ok, said) = anvil(&["new", g]);
    assert!(!ok && said.contains("already there"), "{said}");
    let missing = game.join("my-game");
    let (ok, said) = anvil(&["dev", missing.to_str().unwrap()]);
    assert!(!ok && said.contains("no game in"), "{said}");
    std::fs::remove_dir_all(&top).unwrap();
}

#[cfg(not(windows))]
#[test]
fn setup_copies_anvil_and_says_how_to_reach_it() {
    let home = scratch("home");
    let out = Command::new(env!("CARGO_BIN_EXE_anvil"))
        .arg("setup")
        .env("HOME", &home)
        .env("PATH", "/usr/bin:/bin")
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&out.stdout);
    assert!(out.status.success(), "{said}");
    let bin = home.join(".anvil/bin");
    assert!(bin.join("anvil").is_file(), "{said}");
    assert!(
        said.contains(&format!("copied anvil to {}", bin.display())),
        "{said}"
    );
    assert!(said.contains("export PATH="), "{said}");
    assert!(
        said.contains(&format!("no {} beside anvil", anvil::setup::extension())),
        "{said}"
    );
    // Run again from where it was put: nothing to copy.
    let again = Command::new(bin.join("anvil"))
        .arg("setup")
        .env("HOME", &home)
        .env("PATH", format!("{}:/usr/bin:/bin", bin.display()))
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&again.stdout);
    assert!(said.contains("anvil is already in"), "{said}");
    assert!(said.contains("is on the PATH"), "{said}");
    assert!(said.contains("Roblox Studio isn't installed"), "{said}");
    std::fs::remove_dir_all(&home).unwrap();
}

/// `anvil setup` puts Anvil's Studio plugin in Studio's plugins folder, here
/// one `$ANVIL_PLUGINS_DIR` names, once: run again, it is already there.
#[cfg(not(windows))]
#[test]
fn setup_puts_the_studio_plugin_in() {
    let home = scratch("plugin");
    let plugins = home.join("Roblox").join("Plugins");
    let run = || {
        let out = Command::new(env!("CARGO_BIN_EXE_anvil"))
            .arg("setup")
            .env("HOME", &home)
            .env("LOCALAPPDATA", &home)
            .env("ANVIL_PLUGINS_DIR", &plugins)
            .output()
            .unwrap();
        assert!(out.status.success());
        String::from_utf8_lossy(&out.stdout).to_string()
    };
    let said = run();
    let file = plugins.join(anvil::sync::PLUGIN_FILE);
    assert!(said.contains("put Anvil's Studio plugin in"), "{said}");
    assert_eq!(
        std::fs::read(&file).unwrap(),
        anvil::sync::plugin_model().unwrap()
    );
    let said = run();
    assert!(
        said.contains("Anvil's Studio plugin is already in"),
        "{said}"
    );
    std::fs::remove_dir_all(&home).unwrap();
}

/// `anvil setup` on a computer that had Rivet, Anvil's old name: Rivet's
/// programs, its Studio plugin and its Neovim plugin are taken out.
#[cfg(not(windows))]
#[test]
fn setup_takes_rivet_out() {
    let home = scratch("rivet");
    let plugins = home.join("Roblox").join("Plugins");
    let neovim = home.join(".local/share/nvim/site/pack/rivet/start/rivet/plugin");
    for dir in [&home.join(".rivet/bin"), &plugins, &neovim] {
        std::fs::create_dir_all(dir).unwrap();
    }
    std::fs::write(home.join(".rivet/bin/rivet"), "old").unwrap();
    std::fs::write(plugins.join("Rivet.rbxm"), "old").unwrap();
    std::fs::write(neovim.join("rivet.lua"), "old").unwrap();
    let out = Command::new(env!("CARGO_BIN_EXE_anvil"))
        .arg("setup")
        .env("HOME", &home)
        .env("PATH", "/usr/bin:/bin")
        .env("ANVIL_PLUGINS_DIR", &plugins)
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&out.stdout);
    assert!(out.status.success(), "{said}");
    assert!(
        said.contains("took out Rivet, Anvil's old name, from"),
        "{said}"
    );
    assert!(said.contains("took Rivet's Studio plugin out of"), "{said}");
    assert!(said.contains("took Rivet's Neovim plugin out of"), "{said}");
    assert!(!home.join(".rivet").exists());
    assert!(!plugins.join("Rivet.rbxm").exists());
    assert!(plugins.join(anvil::sync::PLUGIN_FILE).is_file());
    assert!(!home.join(".local/share/nvim/site/pack/rivet").exists());
    assert!(home.join(".anvil/bin/anvil").is_file(), "{said}");
    std::fs::remove_dir_all(&home).unwrap();
}

/// Each starting point, made by `anvil new` as the owner makes it: every
/// place builds, nothing is wrong or warned about, it is in `anvil fmt`'s
/// layout, its tests pass at each level, and its workflow is the one
/// `tools/check.sh` runs through `tools/run-workflow.py`.
#[test]
fn every_starting_point_builds_and_passes_its_tests() {
    let top = scratch("starts");
    for start in anvil::setup::STARTS {
        let game = top.join(start.name);
        let g = game.to_str().unwrap();
        let (ok, said) = anvil(&["new", g, start.name]);
        assert!(ok, "{said}");
        assert_eq!(
            std::fs::read_to_string(game.join(".github/workflows/anvil.yml")).unwrap(),
            anvil::setup::WORKFLOW
        );
        for (path, text) in start.files {
            let kept = Path::new(env!("CARGO_MANIFEST_DIR"))
                .join("../starters")
                .join(start.name)
                .join(path);
            assert_eq!(std::fs::read_to_string(kept).unwrap(), *text, "{path}");
        }
        let (ok, said) = anvil(&["place", g]);
        assert!(ok, "{}: {said}", start.name);
        for place in anvil::project::targets(&game).unwrap() {
            assert!(
                place.join("build/place.rbxl").is_file(),
                "{}",
                place.display()
            );
        }
        let (ok, said) = anvil(&["check", g]);
        assert!(ok, "{}: {said}", start.name);
        let (ok, said) = anvil(&["fmt", "--check", g]);
        assert!(ok && said.is_empty(), "{}: {said}", start.name);
        if std::env::var_os("ANVIL_LUAU").is_some() {
            for level in ["-O0", "-O1"] {
                let (ok, said) = anvil(&["test", g, level]);
                assert!(
                    ok && said.contains(" 0 failed"),
                    "{} {level}: {said}",
                    start.name
                );
                assert!(!said.contains("skip"), "{} {level}: {said}", start.name);
            }
        }
    }
    let (ok, said) = anvil(&["new", top.join("x").to_str().unwrap(), "tycoon"]);
    assert!(
        !ok && said.contains("`tycoon` is not a starting point"),
        "{said}"
    );
    std::fs::remove_dir_all(&top).unwrap();
}

/// A game of several places: each builds into its own place, named for
/// the game and the place, and a mistake in how it is laid out says what
/// to do.
#[test]
fn a_game_of_several_places() {
    let top = scratch("places");
    let game = top.join("hill");
    let g = game.to_str().unwrap();
    assert!(anvil(&["new", g, "lobby"]).0);
    let built = anvil::project::build(&game.join("match"), anvil::optimize::Level::O1).unwrap();
    assert_eq!(built.layout.name, "hill/match");
    assert_eq!(
        built.build,
        game.join("match/build").canonicalize().unwrap()
    );
    let place = anvil::project::place(&game.join("lobby"), anvil::optimize::Level::O1, None, false)
        .unwrap();
    let bytes = std::fs::read(place.place).unwrap();
    let dom = anvil::project::read_place(&bytes).unwrap();
    let sss = dom.child(None, "ServerScriptService").unwrap();
    let folder = dom.child(Some(sss), "Anvil").unwrap();
    assert_eq!(
        dom.instances[folder].get("AttributesSerialize"),
        Some(&anvil::place::Value::String(anvil::project::attributes(&[
            (anvil::project::GAME_ATTRIBUTE, "hill/lobby")
        ])))
    );

    // A whole game is no one place.
    let (ok, said) = anvil(&["publish", g, "123"]);
    assert!(
        !ok && said.contains("is a game of several places, lobby and match: name one"),
        "{said}"
    );

    // A file in a place and among the shared ones.
    std::fs::copy(game.join("record.av"), game.join("lobby/record.av")).unwrap();
    let (ok, said) = anvil(&["build", g]);
    assert!(
        !ok && said.contains("record.av is in lobby/ and among the game's shared files"),
        "{said}"
    );
    std::fs::remove_file(game.join("lobby/record.av")).unwrap();

    // A place's own anvil.toml sets only how its place is set up.
    std::fs::write(
        game.join("match/anvil.toml"),
        "[place]\nauthority = \"server\"\n",
    )
    .unwrap();
    assert!(anvil::project::place_settings(&game.join("match")).unwrap());
    assert!(!anvil::project::place_settings(&game.join("lobby")).unwrap());
    assert!(anvil(&["build", g]).0);
    std::fs::write(game.join("match/anvil.toml"), "[packages]\nx = \"../x\"\n").unwrap();
    let (ok, said) = anvil(&["build", g]);
    assert!(
        !ok && said.contains("a place's own anvil.toml holds only `[place]`"),
        "{said}"
    );
    std::fs::remove_file(game.join("match/anvil.toml")).unwrap();

    // A place with no folder, and a main.av beside the places.
    std::fs::write(game.join("anvil.toml"), "places = [\"lobby\", \"arena\"]\n").unwrap();
    let (ok, said) = anvil(&["build", g]);
    assert!(!ok && said.contains("the place `arena` is"), "{said}");
    std::fs::write(game.join("anvil.toml"), "places = [\"lobby\", \"match\"]\n").unwrap();
    std::fs::write(game.join("main.av"), "print(1)\n").unwrap();
    let (ok, said) = anvil(&["build", g]);
    assert!(!ok && said.contains("has no main.av of its own"), "{said}");
    std::fs::remove_dir_all(&top).unwrap();
}

/// With Neovim used on this computer, `anvil setup` puts Anvil's plugin in
/// its packages, once.
#[cfg(not(windows))]
#[test]
fn setup_puts_the_neovim_plugin_in() {
    let home = scratch("neovim");
    std::fs::create_dir_all(home.join(".config/nvim")).unwrap();
    let run = || {
        let out = Command::new(env!("CARGO_BIN_EXE_anvil"))
            .arg("setup")
            .env("HOME", &home)
            .env_remove("XDG_CONFIG_HOME")
            .env_remove("XDG_DATA_HOME")
            .env("PATH", "/usr/bin:/bin")
            .output()
            .unwrap();
        String::from_utf8_lossy(&out.stdout).to_string()
    };
    let dir = home.join(".local/share/nvim/site/pack/anvil/start/anvil");
    let said = run();
    assert!(
        said.contains(&format!("put Anvil's Neovim plugin in {}", dir.display())),
        "{said}"
    );
    for (name, text) in anvil::setup::NEOVIM {
        assert_eq!(&std::fs::read_to_string(dir.join(name)).unwrap(), text);
    }
    assert!(run().contains("Anvil's Neovim plugin is already in"));
    std::fs::remove_dir_all(&home).unwrap();
}

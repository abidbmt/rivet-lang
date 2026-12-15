//! `rivet new` and `rivet setup`, run as the owner runs them.

use std::path::PathBuf;
use std::process::Command;

fn scratch(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("rivet-setup-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

fn rivet(args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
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
    let (ok, said) = rivet(&["new", g]);
    assert!(ok, "{said}");
    assert!(said.contains("next: rivet dev"), "{said}");
    let (ok, said) = rivet(&["place", g]);
    assert!(ok, "{said}");
    assert!(game.join("build/place.rbxl").is_file());
    // A build after it leaves the place, which may be open in Studio.
    let (ok, said) = rivet(&["build", g]);
    assert!(ok, "{said}");
    assert!(game.join("build/place.rbxl").is_file());
    assert!(game.join("build/rivet.rbxm").is_file());
    let (ok, said) = rivet(&["fmt", "--check", g]);
    assert!(ok && said.is_empty(), "{said}");
    if std::env::var_os("RIVET_LUAU").is_some() {
        let (ok, said) = rivet(&["test", g]);
        assert!(ok && said.contains("1 passed"), "{said}");
    }
    let (ok, said) = rivet(&["new", g]);
    assert!(!ok && said.contains("already there"), "{said}");
    let missing = game.join("my-game");
    let (ok, said) = rivet(&["dev", missing.to_str().unwrap()]);
    assert!(!ok && said.contains("no game in"), "{said}");
    std::fs::remove_dir_all(&top).unwrap();
}

#[cfg(not(windows))]
#[test]
fn setup_copies_rivet_and_says_how_to_reach_it() {
    let home = scratch("home");
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .arg("setup")
        .env("HOME", &home)
        .env("PATH", "/usr/bin:/bin")
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&out.stdout);
    assert!(out.status.success(), "{said}");
    let bin = home.join(".rivet/bin");
    assert!(bin.join("rivet").is_file(), "{said}");
    assert!(
        said.contains(&format!("copied rivet to {}", bin.display())),
        "{said}"
    );
    assert!(said.contains("export PATH="), "{said}");
    assert!(
        said.contains(&format!("no {} beside rivet", rivet::setup::extension())),
        "{said}"
    );
    // Run again from where it was put: nothing to copy.
    let again = Command::new(bin.join("rivet"))
        .arg("setup")
        .env("HOME", &home)
        .env("PATH", format!("{}:/usr/bin:/bin", bin.display()))
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&again.stdout);
    assert!(said.contains("rivet is already in"), "{said}");
    assert!(said.contains("is on the PATH"), "{said}");
    assert!(said.contains("Roblox Studio isn't installed"), "{said}");
    std::fs::remove_dir_all(&home).unwrap();
}

/// `rivet setup` puts Rivet's Studio plugin in Studio's plugins folder, here
/// one `$RIVET_PLUGINS_DIR` names, once: run again, it is already there.
#[cfg(not(windows))]
#[test]
fn setup_puts_the_studio_plugin_in() {
    let home = scratch("plugin");
    let plugins = home.join("Roblox").join("Plugins");
    let run = || {
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("setup")
            .env("HOME", &home)
            .env("LOCALAPPDATA", &home)
            .env("RIVET_PLUGINS_DIR", &plugins)
            .output()
            .unwrap();
        assert!(out.status.success());
        String::from_utf8_lossy(&out.stdout).to_string()
    };
    let said = run();
    let file = plugins.join(rivet::sync::PLUGIN_FILE);
    assert!(said.contains("put Rivet's Studio plugin in"), "{said}");
    assert_eq!(
        std::fs::read(&file).unwrap(),
        rivet::sync::plugin_model().unwrap()
    );
    let said = run();
    assert!(
        said.contains("Rivet's Studio plugin is already in"),
        "{said}"
    );
    std::fs::remove_dir_all(&home).unwrap();
}

/// With Neovim used on this computer, `rivet setup` puts Rivet's plugin in
/// its packages, once.
#[cfg(not(windows))]
#[test]
fn setup_puts_the_neovim_plugin_in() {
    let home = scratch("neovim");
    std::fs::create_dir_all(home.join(".config/nvim")).unwrap();
    let run = || {
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("setup")
            .env("HOME", &home)
            .env_remove("XDG_CONFIG_HOME")
            .env_remove("XDG_DATA_HOME")
            .env("PATH", "/usr/bin:/bin")
            .output()
            .unwrap();
        String::from_utf8_lossy(&out.stdout).to_string()
    };
    let dir = home.join(".local/share/nvim/site/pack/rivet/start/rivet");
    let said = run();
    assert!(
        said.contains(&format!("put Rivet's Neovim plugin in {}", dir.display())),
        "{said}"
    );
    for (name, text) in rivet::setup::NEOVIM {
        assert_eq!(&std::fs::read_to_string(dir.join(name)).unwrap(), text);
    }
    assert!(run().contains("Rivet's Neovim plugin is already in"));
    std::fs::remove_dir_all(&home).unwrap();
}

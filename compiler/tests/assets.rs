//! The assets a game has as files (`crate::assets`): their names, what they
//! cost, whose they are, and that each of five slips stops the build with a
//! message that says what to do. `tests/art` is the game; `cargo run -- test
//! ../tests/art --roblox` holds the same files to real Roblox.

use std::path::{Path, PathBuf};
use std::process::Command;

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

fn copy(from: &Path, to: &Path) {
    std::fs::create_dir_all(to).unwrap();
    for e in std::fs::read_dir(from).unwrap().flatten() {
        let name = e.file_name();
        if name == "build" {
            continue;
        }
        if e.path().is_dir() {
            copy(&e.path(), &to.join(name));
        } else {
            std::fs::copy(e.path(), to.join(name)).unwrap();
        }
    }
}

/// What rivet said, with the folder a test works in as `name`. macOS keeps its
/// temporary folder behind a link, and Windows writes it in short names, so
/// rivet, which says a folder by its real path, may name it another way.
fn plain(said: Vec<u8>, folder: &Path, name: &str) -> String {
    let real = folder.canonicalize().unwrap();
    let real = real.to_str().unwrap();
    let said = String::from_utf8(said)
        .unwrap()
        .replace(real.strip_prefix(r"\\?\").unwrap_or(real), name)
        .replace(folder.to_str().unwrap(), name);
    if cfg!(windows) {
        said.replace('\\', "/")
    } else {
        said
    }
}

/// `tests/art`, copied, so a test can spoil it.
struct Game(PathBuf);

impl Game {
    fn new(name: &str) -> Game {
        let dir = std::env::temp_dir().join(format!("rivet-art-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        copy(&root().join("tests/art"), &dir);
        Game(dir)
    }

    fn change(&self, file: &str, from: &str, to: &str) {
        let path = self.0.join(file);
        let text = std::fs::read_to_string(&path).unwrap();
        assert!(text.contains(from), "{file} has no {from}");
        std::fs::write(path, text.replace(from, to)).unwrap();
    }

    fn rivet(&self, command: &str) -> (bool, String) {
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg(command)
            .arg(&self.0)
            .output()
            .unwrap();
        let said = [out.stdout, out.stderr].concat();
        (out.status.success(), plain(said, &self.0, "<game>"))
    }

    /// The build stops, and this is all it says.
    #[track_caller]
    fn stops(&self, said: &str) {
        let (ok, out) = self.rivet("build");
        assert!(!ok, "it built:\n{out}");
        assert_eq!(out.trim_end(), said.trim());
        assert!(!self.0.join("build").exists(), "it wrote a build");
    }
}

impl Drop for Game {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

#[test]
fn a_game_whose_files_are_whole_builds() {
    let game = Game::new("whole");
    let (ok, out) = game.rivet("build");
    assert!(ok, "{out}");
    assert_eq!(out, "built <game>/build\n");
}

#[test]
fn a_point_the_file_has_not() {
    let game = Game::new("point");
    game.change("main.rivet", "Body.Muzzle.World", "Body.Muzle.World");
    game.stops(
        r#"
main.rivet:32:30: error[asset]: `Rifle.gun.Carbine.Body` has no `Muzle` in `art/carbine.glb`
  32 |     expect((gun.Carbine.Body.Muzle.WorldPosition - Vector3(0, 1.5, 3.5)).Magnitude < 0.01)
     |                              ^^^^^
    help: did you mean `Muzzle`?
"#,
    );
    game.change("main.rivet", "Body.Muzle.World", "Muzzle.World");
    game.stops(
        r#"
main.rivet:32:25: error[asset]: `Rifle.gun.Carbine` has no `Muzzle` in `art/carbine.glb`
  32 |     expect((gun.Carbine.Muzzle.WorldPosition - Vector3(0, 1.5, 3.5)).Magnitude < 0.01)
     |                         ^^^^^^
    help: `Muzzle` is in `Rifle.gun.Carbine.Body`: `Rifle.gun.Carbine.Body.Muzzle`
"#,
    );
}

#[test]
fn a_file_nobody_credits() {
    let game = Game::new("credit");
    game.change("credits.toml", "\"art/\"", "\"art/carbine.glb\"");
    game.stops(r#"
main.rivet:7:5: error[asset]: nobody says whose `art/reload.glb` and `art/wave.glb` are, so nobody knows if the game may use them
  7 |     @file("art/reload.glb")
    |     ^^^^^^^^^^^^^^^^^^^^^^^
   help: write it in credits.toml, beside rivet.toml, as:

[[credit]]
files = [
    "art/reload.glb",
    "art/wave.glb",
]
maker = "who made it"
source = "the page it is from, or how you made it"
license = "CC0, or CC BY 4.0, or ours"
taken = "the day you took it, 2026-12-24"

nothing is built while players would get this
"#);
}

#[test]
fn a_license_no_game_can_use() {
    let game = Game::new("license");
    game.change(
        "credits.toml",
        "license = \"ours\"\ntaken = \"2026-12-15\"",
        "license = \"CC BY-NC 4.0\"\ntaken = \"2026-12-15\"",
    );
    game.stops(r#"
main.rivet:10:5: error[asset]: `sounds/chime.wav` can't be in the game: its credit, credits.toml:9, says `CC BY-NC 4.0`, which forbids a game that earns anything
  10 |     @file("sounds/chime.wav", volume: 0.5)
     |     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    help: find out and write it there, or use another file
nothing is built while players would get this
"#);
}

#[test]
fn too_many_triangles() {
    let game = Game::new("triangles");
    game.change(
        "rivet.toml",
        "model_triangles = 1000",
        "model_triangles = 40",
    );
    game.stops(r#"
main.rivet:4:5: error[asset]: `art/carbine.glb` has 48 triangles, and a model of this game may have 40
  4 |     @file("art/carbine.glb")
    |     ^^^^^^^^^^^^^^^^^^^^^^^^
   help: the limit is this game's own, `model_triangles` under `[limits]` in rivet.toml: raise it if the model is worth it, or take triangles away in Blender with the Decimate modifier
nothing is built while players would get this
"#);
}

#[test]
fn too_many_triangles_in_one_view() {
    let game = Game::new("view");
    game.change("rivet.toml", "view_triangles = 5000", "view_triangles = 30");
    game.stops(r#"
rivet.toml: error: one view of `art/carbine.glb` holds 48 triangles, and a view of this game may hold 30
  most of it: 1 `Body` with 12, 1 `Magazine` with 12, 1 `WallA` with 12
  help: the limit is this game's own, `view_triangles` under `[limits]` in rivet.toml: raise it if the game is meant to show more, or make those plainer or fewer
nothing is built while players would get this
"#);
}

#[test]
fn a_sound_renamed() {
    let game = Game::new("renamed");
    let sounds = game.0.join("sounds");
    std::fs::rename(sounds.join("chime.wav"), sounds.join("bell.wav")).unwrap();
    game.stops(
        r#"
main.rivet:10:11: error[asset]: there is no file `sounds/chime.wav` in the game's folder
  10 |     @file("sounds/chime.wav", volume: 0.5)
     |           ^^^^^^^^^^^^^^^^^^
    help: the same file is `sounds/bell.wav` now
"#,
    );
}

#[test]
fn a_file_changed_since_its_upload() {
    let game = Game::new("changed");
    let wave = game.0.join("art/wave.glb");
    let mut bytes = std::fs::read(&wave).unwrap();
    // One corner of the arms, moved.
    let json = u32::from_le_bytes(bytes[12..16].try_into().unwrap()) as usize;
    let first = 20 + json + 8;
    bytes[first..first + 4].copy_from_slice(&(-0.9f32).to_le_bytes());
    std::fs::write(&wave, bytes).unwrap();
    game.stops(r#"
main.rivet:15:5: error[asset]: `art/wave.glb` changed since it was uploaded, so players would get the old one
  15 |     @file("art/wave.glb")
     |     ^^^^^^^^^^^^^^^^^^^^^
    help: `rivet assets <game> <place id>` uploads it again; `rivet publish` does too
nothing is built while players would get this
"#);
    // While the game is being made, it says so and goes on.
    let (_, out) = game.rivet("check");
    assert!(out.contains(": warning: `art/wave.glb` changed"), "{out}");
}

#[test]
fn what_each_file_costs() {
    let game = Game::new("costs");
    let (ok, out) = game.rivet("assets");
    assert!(ok, "{out}");
    assert_eq!(
        out.trim_end(),
        r#"art/carbine.glb   model      48 triangles  0.0 MB  Rivet, ours  on Roblox
art/reload.glb    animation                        Rivet, ours  stays in the game
sounds/chime.wav  sound                            Rivet, ours  on Roblox
art/wave.glb      model      24 triangles          Rivet, ours  on Roblox

pictures: 0.0 MB of a phone's memory, of 64 MB
the fullest view, of `art/carbine.glb`: 48 triangles, of 5,000
  1 `Body`: 12
  1 `Magazine`: 12
  1 `WallA`: 12"#
    );
}

/// Runs `rivet`, and gives whether it went well and all it said, with the
/// folder the test works in as `<here>`.
fn rivet(here: &Path, args: &[&str]) -> (bool, String) {
    let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
        .args(args)
        .current_dir(here)
        .output()
        .unwrap();
    let said = [out.stdout, out.stderr].concat();
    (out.status.success(), plain(said, here, "<here>"))
}

/// A folder with `kit`, a package that holds `tests/art`'s files, and `one`,
/// a game that uses it.
fn beside_a_kit(name: &str) -> Game {
    let dir = std::env::temp_dir().join(format!("rivet-kit-{name}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    let kit = dir.join("kit");
    copy(&root().join("tests/art"), &kit);
    std::fs::remove_file(kit.join("main.rivet")).unwrap();
    std::fs::write(
        kit.join("rivet.toml"),
        "[package]\nname = \"ours/kit\"\nversion = \"0.1.0\"\n\n[registry]\nrivet = \"../registry\"\n",
    )
    .unwrap();
    std::fs::write(
        kit.join("lib.rivet"),
        "pub asset struct Rifle {\n    @file(\"art/carbine.glb\")\n    gun: Model\n\n    @file(\"sounds/chime.wav\", volume: 0.5)\n    shot: Sound\n}\n",
    )
    .unwrap();
    material(&kit, "Bricks", 848);
    game(&dir, "one", "../kit");
    Game(dir)
}

fn material(folder: &Path, name: &str, base: u32) {
    let at = folder.join("place/MaterialService");
    std::fs::create_dir_all(&at).unwrap();
    std::fs::write(
        at.join(format!("{name}.rbxmx")),
        format!(
            "<roblox version=\"4\"><Item class=\"MaterialVariant\" referent=\"0\"><Properties><string name=\"Name\">{name}</string><token name=\"BaseMaterial\">{base}</token></Properties></Item></roblox>"
        ),
    )
    .unwrap();
}

fn game(dir: &Path, name: &str, kit: &str) {
    let at = dir.join(name);
    std::fs::create_dir_all(&at).unwrap();
    std::fs::write(
        at.join("main.rivet"),
        "use kit.{Rifle}\nuse rivet.credits.{credits}\n\nlet gun = Rifle.gun.Clone()\n\ntest(\"the kit is here\") {\n    expect(gun.Carbine.Body.Muzzle.Name == \"Muzzle\")\n    expect(credits.any(|c| c.name == \"Chime\"))\n}\n",
    )
    .unwrap();
    std::fs::write(
        at.join("rivet.toml"),
        format!("[registry]\nrivet = \"../registry\"\n\n[packages]\nkit = \"{kit}\"\n"),
    )
    .unwrap();
}

/// Two games on one kit: its models, their ids, whose they are and its
/// materials are read where they lie, so neither game holds any of them.
#[test]
fn a_package_brings_its_own_files() {
    let here = beside_a_kit("two");
    game(&here.0, "two", "../kit/../kit");
    let lock = std::fs::read_to_string(here.0.join("kit/assets.lock")).unwrap();
    for g in ["one", "two"] {
        for (command, said) in [
            ("check", "no errors, no warnings"),
            ("test", "1 passed"),
            ("build", &format!("built <here>/{g}/build\n")),
        ] {
            let (ok, out) = rivet(&here.0, &[command, g]);
            assert!(ok && out.contains(said), "{command}: {out}");
            assert!(!out.contains("warning:"), "{command}: {out}");
        }
        let (ok, out) = rivet(&here.0, &["place", g]);
        assert!(ok, "{out}");
        let place = std::fs::read(here.0.join(g).join("build/place.rbxl")).unwrap();
        let model = rivet::project::read_place(&place).unwrap();
        let named = |n: &str| model.instances.iter().any(|i| i.name() == n);
        assert!(named("Muzzle") && named("Bricks"));
        let luau = std::fs::read_to_string(here.0.join(g).join("build/luau/main.luau")).unwrap();
        assert!(luau.contains("rbxassetid://75946704103621"), "{luau}");
        assert!(!here.0.join(g).join("packages/kit/art").exists());
        assert!(!here.0.join(g).join("assets.lock").exists());
    }
    let (_, out) = rivet(&here.0, &["assets", "one"]);
    assert!(
        out.contains("../kit/art/carbine.glb   model  48 triangles")
            && out.contains("Rivet, ours  on Roblox"),
        "{out}"
    );
    assert_eq!(
        std::fs::read_to_string(here.0.join("kit/assets.lock")).unwrap(),
        lock
    );
}

/// What is wrong with a package's file says so from the package's folder.
#[test]
fn a_package_s_file_is_wrong() {
    let here = beside_a_kit("wrong");
    here.change("kit/lib.rivet", "chime.wav", "chimes.wav");
    let (ok, out) = rivet(&here.0, &["check", "one"]);
    assert!(!ok);
    assert_eq!(
        out.trim_end(),
        r#"
packages/kit/lib.rivet:5:11: error[asset]: there is no file `sounds/chimes.wav` in the folder of the package `kit`, ../kit
  5 |     @file("sounds/chimes.wav", volume: 0.5)
    |           ^^^^^^^^^^^^^^^^^^^
   help: did you mean `sounds/chime.wav`?
"#
        .trim()
    );
    here.change("kit/lib.rivet", "chimes.wav", "chime.wav");
    here.change("kit/credits.toml", "\"art/\"", "\"arts/\"");
    let (ok, out) = rivet(&here.0, &["build", "one"]);
    assert!(!ok);
    assert_eq!(
        out.trim_end(),
        r#"
packages/kit/lib.rivet:2:5: error[asset]: nobody says whose `../kit/art/carbine.glb` is, so nobody knows if the game may use it
  2 |     @file("art/carbine.glb")
    |     ^^^^^^^^^^^^^^^^^^^^^^^^
   help: write it in ../kit/credits.toml, the package's own, as:

[[credit]]
files = ["art/carbine.glb"]
maker = "who made it"
source = "the page it is from, or how you made it"
license = "CC0, or CC BY 4.0, or ours"
taken = "the day you took it, 2026-12-24"

nothing is built while players would get this
"#
        .trim()
    );
}

/// The game's own material wins, and two packages can't both have theirs.
#[test]
fn materials_of_one_name() {
    let here = beside_a_kit("materials");
    copy(&here.0.join("kit"), &here.0.join("town"));
    here.change("town/lib.rivet", "Rifle", "Pistol");
    material(&here.0.join("town"), "Bricks", 816);
    here.change("one/rivet.toml", "kit = ", "town = \"../town\"\nkit = ");
    let (ok, out) = rivet(&here.0, &["build", "one"]);
    assert!(!ok);
    assert_eq!(
        out.trim_end(),
        r#"
../town and ../kit each have a material called `Bricks`: keep the one you mean in the game's own place/MaterialService/
"#
        .trim()
    );
    material(&here.0.join("one"), "Bricks", 1040);
    let (ok, out) = rivet(&here.0, &["build", "one"]);
    assert!(ok, "{out}");
}

/// A published package takes its files along, since nobody else has its
/// folder.
#[test]
fn a_published_package_brings_its_files() {
    let here = beside_a_kit("published");
    std::fs::create_dir_all(here.0.join("registry")).unwrap();
    let (ok, out) = rivet(&here.0, &["publish", "kit"]);
    assert!(ok, "{out}");
    game(&here.0, "far", "rivet:ours/kit@0.1.0");
    std::fs::rename(here.0.join("kit"), here.0.join("elsewhere")).unwrap();
    let (ok, out) = rivet(&here.0, &["build", "far"]);
    assert!(ok && !out.contains("warning:"), "{out}");
    let kit = here.0.join("far/packages/kit");
    for f in [
        "art/carbine.glb",
        "art/carbine.glb.rbxm",
        "sounds/chime.wav",
        "assets.lock",
        "credits.toml",
        "place/MaterialService/Bricks.rbxmx",
    ] {
        assert!(kit.join(f).is_file(), "{f}");
    }
    assert!(!kit.join("art/wave.glb").exists());
}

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
        (
            out.status.success(),
            String::from_utf8(said)
                .unwrap()
                .replace(self.0.to_str().unwrap(), "<game>"),
        )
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
   help: make it plainer: in Blender, the Decimate modifier takes triangles away; or raise `model_triangles` under `[limits]` in rivet.toml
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
  help: make those plainer or fewer, or raise `view_triangles` under `[limits]` in rivet.toml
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

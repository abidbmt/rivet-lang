//! Rivet's own framework: what the games each wrote again, written once in
//! Rivet. Its files are the repository's `framework/` folder, built into the
//! compiler. A game reads one as it reads its own files, `use rivet.note.
//! {tell}`, and only the ones a game uses are part of it.

use std::borrow::Cow;
use std::collections::HashMap;

/// Each file, by its path in a game: those a game reads without `use`
/// first, in the order they run (`GIVEN`), then the rest.
pub const FILES: &[(&str, &str)] = &[
    (
        "rivet/prelude.rivet",
        include_str!("../../framework/prelude.rivet"),
    ),
    (
        "rivet/players.rivet",
        include_str!("../../framework/players.rivet"),
    ),
    (
        "rivet/lives.rivet",
        include_str!("../../framework/lives.rivet"),
    ),
    (
        "rivet/parts.rivet",
        include_str!("../../framework/parts.rivet"),
    ),
    // Before all that reckon in metres.
    (
        "rivet/metre.rivet",
        include_str!("../../framework/metre.rivet"),
    ),
    // Before all that falls or takes time.
    (
        "rivet/laws.rivet",
        include_str!("../../framework/laws.rivet"),
    ),
    // Before `act`, which reads its numbers.
    (
        "rivet/motion.rivet",
        include_str!("../../framework/motion.rivet"),
    ),
    ("rivet/act.rivet", include_str!("../../framework/act.rivet")),
    (
        "rivet/dials.rivet",
        include_str!("../../framework/dials.rivet"),
    ),
    (
        "rivet/driveline.rivet",
        include_str!("../../framework/driveline.rivet"),
    ),
    (
        "rivet/effect.rivet",
        include_str!("../../framework/effect.rivet"),
    ),
    (
        "rivet/gaze.rivet",
        include_str!("../../framework/gaze.rivet"),
    ),
    (
        "rivet/hits.rivet",
        include_str!("../../framework/hits.rivet"),
    ),
    (
        "rivet/holds.rivet",
        include_str!("../../framework/holds.rivet"),
    ),
    (
        "rivet/language.rivet",
        include_str!("../../framework/language.rivet"),
    ),
    (
        "rivet/causes.rivet",
        include_str!("../../framework/causes.rivet"),
    ),
    // Before `car`, which steps it.
    (
        "rivet/engine.rivet",
        include_str!("../../framework/engine.rivet"),
    ),
    ("rivet/car.rivet", include_str!("../../framework/car.rivet")),
    (
        "rivet/credits.rivet",
        include_str!("../../framework/credits.rivet"),
    ),
    (
        "rivet/crowd.rivet",
        include_str!("../../framework/crowd.rivet"),
    ),
    (
        "rivet/each.rivet",
        include_str!("../../framework/each.rivet"),
    ),
    (
        "rivet/steer.rivet",
        include_str!("../../framework/steer.rivet"),
    ),
    (
        "rivet/seen.rivet",
        include_str!("../../framework/seen.rivet"),
    ),
    // After `seen`, whose clock it holds.
    (
        "rivet/loading.rivet",
        include_str!("../../framework/loading.rivet"),
    ),
    (
        "rivet/mesh.rivet",
        include_str!("../../framework/mesh.rivet"),
    ),
    (
        "rivet/note.rivet",
        include_str!("../../framework/note.rivet"),
    ),
    (
        "rivet/numbers.rivet",
        include_str!("../../framework/numbers.rivet"),
    ),
    (
        "rivet/random.rivet",
        include_str!("../../framework/random.rivet"),
    ),
    (
        "rivet/round.rivet",
        include_str!("../../framework/round.rivet"),
    ),
    // Before `sector` and `worlds`, which read it.
    (
        "rivet/stored.rivet",
        include_str!("../../framework/stored.rivet"),
    ),
    (
        "rivet/sector.rivet",
        include_str!("../../framework/sector.rivet"),
    ),
    (
        "rivet/sending.rivet",
        include_str!("../../framework/sending.rivet"),
    ),
    (
        "rivet/skyline.rivet",
        include_str!("../../framework/skyline.rivet"),
    ),
    (
        "rivet/sound.rivet",
        include_str!("../../framework/sound.rivet"),
    ),
    // After `sound`, which both read.
    (
        "rivet/motor.rivet",
        include_str!("../../framework/motor.rivet"),
    ),
    (
        "rivet/music.rivet",
        include_str!("../../framework/music.rivet"),
    ),
    (
        "rivet/spring.rivet",
        include_str!("../../framework/spring.rivet"),
    ),
    // After `spring`, which it reads.
    (
        "rivet/camera.rivet",
        include_str!("../../framework/camera.rivet"),
    ),
    (
        "rivet/text.rivet",
        include_str!("../../framework/text.rivet"),
    ),
    (
        "rivet/typed.rivet",
        include_str!("../../framework/typed.rivet"),
    ),
    (
        "rivet/time.rivet",
        include_str!("../../framework/time.rivet"),
    ),
    ("rivet/sky.rivet", include_str!("../../framework/sky.rivet")),
    (
        "rivet/daylight.rivet",
        include_str!("../../framework/daylight.rivet"),
    ),
    (
        "rivet/boxes.rivet",
        include_str!("../../framework/boxes.rivet"),
    ),
    (
        "rivet/bullet.rivet",
        include_str!("../../framework/bullet.rivet"),
    ),
    // Before `figure` and `walk`, which read its numbers.
    (
        "rivet/upper.rivet",
        include_str!("../../framework/upper.rivet"),
    ),
    (
        "rivet/rifle.rivet",
        include_str!("../../framework/rifle.rivet"),
    ),
    (
        "rivet/scope.rivet",
        include_str!("../../framework/scope.rivet"),
    ),
    (
        "rivet/person.rivet",
        include_str!("../../framework/person.rivet"),
    ),
    (
        "rivet/skeleton.rivet",
        include_str!("../../framework/skeleton.rivet"),
    ),
    (
        "rivet/swings.rivet",
        include_str!("../../framework/swings.rivet"),
    ),
    (
        "rivet/steps.rivet",
        include_str!("../../framework/steps.rivet"),
    ),
    (
        "rivet/by_hand_loops.rivet",
        include_str!("../../framework/by_hand_loops.rivet"),
    ),
    (
        "rivet/by_hand_moves.rivet",
        include_str!("../../framework/by_hand_moves.rivet"),
    ),
    (
        "rivet/by_hand.rivet",
        include_str!("../../framework/by_hand.rivet"),
    ),
    (
        "rivet/feet.rivet",
        include_str!("../../framework/feet.rivet"),
    ),
    (
        "rivet/reload.rivet",
        include_str!("../../framework/reload.rivet"),
    ),
    (
        "rivet/fall.rivet",
        include_str!("../../framework/fall.rivet"),
    ),
    (
        "rivet/figure.rivet",
        include_str!("../../framework/figure.rivet"),
    ),
    (
        "rivet/prone.rivet",
        include_str!("../../framework/prone.rivet"),
    ),
    (
        "rivet/shapes.rivet",
        include_str!("../../framework/shapes.rivet"),
    ),
    (
        "rivet/gaits.rivet",
        include_str!("../../framework/gaits.rivet"),
    ),
    // Before `figures`, which asks it how large somebody is.
    ("rivet/eye.rivet", include_str!("../../framework/eye.rivet")),
    (
        "rivet/figures.rivet",
        include_str!("../../framework/figures.rivet"),
    ),
    (
        "rivet/worn.rivet",
        include_str!("../../framework/worn.rivet"),
    ),
    (
        "rivet/others.rivet",
        include_str!("../../framework/others.rivet"),
    ),
    (
        "rivet/walk.rivet",
        include_str!("../../framework/walk.rivet"),
    ),
    (
        "rivet/walks.rivet",
        include_str!("../../framework/walks.rivet"),
    ),
    (
        "rivet/moves.rivet",
        include_str!("../../framework/moves.rivet"),
    ),
    (
        "rivet/melee.rivet",
        include_str!("../../framework/melee.rivet"),
    ),
    (
        "rivet/turns.rivet",
        include_str!("../../framework/turns.rivet"),
    ),
    (
        "rivet/ways.rivet",
        include_str!("../../framework/ways.rivet"),
    ),
    (
        "rivet/window.rivet",
        include_str!("../../framework/window.rivet"),
    ),
    // It draws with window's `fit`.
    (
        "rivet/keycap.rivet",
        include_str!("../../framework/keycap.rivet"),
    ),
    // It draws keys with `keycap`, in a `window`, and `gaze` and `seen` stand above.
    (
        "rivet/settings.rivet",
        include_str!("../../framework/settings.rivet"),
    ),
    (
        "rivet/thumb.rivet",
        include_str!("../../framework/thumb.rivet"),
    ),
    (
        "rivet/wardens.rivet",
        include_str!("../../framework/wardens.rivet"),
    ),
    (
        "rivet/goals.rivet",
        include_str!("../../framework/goals.rivet"),
    ),
    (
        "rivet/witness.rivet",
        include_str!("../../framework/witness.rivet"),
    ),
    // Reads what the witness has.
    (
        "rivet/here.rivet",
        include_str!("../../framework/here.rivet"),
    ),
    (
        "rivet/reopened.rivet",
        include_str!("../../framework/reopened.rivet"),
    ),
    (
        "rivet/worlds.rivet",
        include_str!("../../framework/worlds.rivet"),
    ),
    // They use the figure and the clothes on it.
    (
        "rivet/hands.rivet",
        include_str!("../../framework/hands.rivet"),
    ),
    (
        "rivet/own_body.rivet",
        include_str!("../../framework/own_body.rivet"),
    ),
];

/// The prelude: the file whose `pub` functions every file of a game sees
/// without `use`, as its own names unless it declares the same. It is part of
/// a game that names one of them.
pub const PRELUDE: &str = "rivet/prelude.rivet";

/// The names the prelude gives.
pub const PRELUDE_NAMES: &[&str] = &["every"];

/// The file whose `impl BasePart` adds `entered` and `players` to every
/// part: part of a game that calls one, `on pad.entered |player, stay|`.
pub const PARTS: &str = "rivet/parts.rivet";

/// The methods `parts` adds to `BasePart`.
pub const PARTS_MEMBERS: &[&str] = &["entered", "players"];

/// The file whose `impl Players` adds `entered` and `playing`: part of a
/// game that names one, `on Players.entered |player, stay|`.
pub const PLAYERS: &str = "rivet/players.rivet";

/// The methods `players` adds to `Players`.
pub const PLAYERS_MEMBERS: &[&str] = &["entered", "playing"];

/// The file whose `impl Players` and `impl Player` add `spawned` and `life`:
/// part of a game that names one, `on Players.spawned |player, body, life|`.
pub const LIVES: &str = "rivet/lives.rivet";

/// The file with which the framework tells a play build's numbers which step
/// runs (`crate::numbers`); no game reads it.
pub const NUMBERS: &str = "rivet/numbers.rivet";

/// The file whose `Sending[T]` Rivet itself makes for each type
/// (`luau/sending.rs`).
pub const SENDING: &str = "rivet/sending.rivet";

/// The file whose `RivetClock` a `Since` runs on.
pub const ACT: &str = "rivet/act.rivet";

/// The file whose `RivetWalks[T]` and `RivetBlends[T]` the checker makes for
/// each type (`check/walks.rs`).
pub const WALKS: &str = "rivet/walks.rivet";

/// The file whose `Language` a game's lines are read in (`crate::text`).
pub const LANGUAGE: &str = "rivet/language.rivet";

/// The files a game reads without `use`, each part of a game that names
/// what it gives. They run before the game's own files, in this order.
pub const GIVEN: &[&str] = &[PRELUDE, PLAYERS, LIVES, PARTS];

/// The framework's name, which a game's file or folder can't take.
pub const NAME: &str = "rivet";

/// Whether a path in a game is the framework's.
pub fn owns(path: &str) -> bool {
    path == "rivet.rivet" || path.starts_with("rivet/")
}

/// The file a `use rivet.x` reads.
pub fn file(path: &[String]) -> String {
    match path {
        [_] => format!("{NAME}.rivet"),
        _ => format!("{NAME}/{}.rivet", path[1..].join("/")),
    }
}

/// Whether a file is for the framework itself: its first lines say that a
/// game doesn't read it.
pub fn inner(text: &str) -> bool {
    text.lines()
        .take_while(|l| l.starts_with("--"))
        .any(|l| l.contains("A game doesn't read it itself."))
}

/// What a `use` of a file the framework doesn't have hears.
pub fn missing(file: &str) -> String {
    let wrong = crate::source::module_of(file);
    let last = |m: &str| m.rsplit('.').next().unwrap_or("").to_string();
    let have: Vec<String> = FILES
        .iter()
        .filter(|(f, text)| !GIVEN.contains(f) && !inner(text))
        .map(|(f, _)| last(&crate::source::module_of(f)))
        .collect();
    let near = crate::check::nearest_name(&last(&wrong), have.iter().map(String::as_str))
        .map(|n| format!(", and the nearest is `{NAME}.{n}`"))
        .unwrap_or_default();
    format!("Rivet's framework has no `{wrong}`{near}. `rivet doc {NAME}` lists what it has")
}

/// Adds the framework's files to a game's texts. A game's own file named
/// as one of them is an error. A file in the folder `RIVET_FRAMEWORK` names
/// takes the place of the one built in, so the framework's own tests try
/// another without building Rivet again.
pub fn add(all: &[String], texts: &mut HashMap<String, String>) -> Result<(), String> {
    if let Some(mine) = all.iter().find(|f| owns(f)) {
        return Err(format!(
            "{mine}: `{NAME}` is the name of Rivet's own framework: name the file or folder another way"
        ));
    }
    texts.extend(self::texts());
    Ok(())
}

/// A file's text by its path in a game: the one built in, or that of the
/// folder `RIVET_FRAMEWORK` names. Nothing when the framework has no such
/// file.
pub fn text(name: &str) -> Option<Cow<'static, str>> {
    let (_, built_in) = FILES.iter().find(|(f, _)| *f == name)?;
    let theirs = std::env::var_os("RIVET_FRAMEWORK").and_then(|other| {
        let other = std::path::PathBuf::from(other);
        std::fs::read_to_string(other.join(name.trim_start_matches("rivet/"))).ok()
    });
    Some(theirs.map_or(Cow::Borrowed(built_in), Cow::Owned))
}

/// Each file's text (`text`) by its path in a game.
pub fn texts() -> Vec<(String, String)> {
    let one = |(name, _): &(&str, &str)| Some((name.to_string(), text(name)?.into_owned()));
    FILES.iter().filter_map(one).collect()
}

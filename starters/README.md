# Starting points

What `rivet new <folder> <start>` writes, besides a GitHub workflow that checks and tests the game (`compiler/src/starter/rivet.yml`) and a `.gitignore`. The compiler holds them (`compiler/src/setup.rs`, `STARTS`), so `rivet new` needs nothing else.

| Start | What it is | Shows |
|---|---|---|
| [pad](pad/main.rivet) | The smallest game, and the default: a pad that changes colour as you step on it | Instances, a touch, a test |
| [obby](obby/main.rivet) | An obstacle course; your checkpoint is kept between visits | `saved struct`, `@leaderboard`, `on X.loaded`, building a course in a loop |
| [round](round/main.rivet) | Rounds: wait for players, count down, take the most coins; wins kept | `rivet.round`, `rivet.note`, `player struct`, `synced var`, a screen, tests that play players |
| [lobby](lobby/) | A lobby that sends its players to a match, and the match that sends them back | A game of several places: `rivet.toml`'s `places`, shared files, teleporting between places |

Each builds, has no errors or warnings, is in `rivet fmt`'s layout and passes its tests at every level in `cargo test` (`compiler/tests/setup.rs`), and its workflow runs on GitHub in the windows check.

The lobby's places travel once both are published and their ids are in `places.rivet`; Roblox moves players between places only then, never in Studio.

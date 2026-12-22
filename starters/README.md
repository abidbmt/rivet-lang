# Starting points

What `anvil new <folder> <start>` writes, besides a GitHub workflow that checks and tests the game (`compiler/src/starter/anvil.yml`) and a `.gitignore`. The compiler holds them (`compiler/src/setup.rs`, `STARTS`), so `anvil new` needs nothing else.

| Start | What it is | Shows |
|---|---|---|
| [pad](pad/main.av) | The smallest game, and the default: a pad that changes colour as you step on it | Instances, a touch, a test |
| [obby](obby/main.av) | An obstacle course; your checkpoint is kept between visits | `saved struct`, `@leaderboard`, `on X.added`, building a course in a loop |
| [round](round/main.av) | Rounds: wait for players, count down, take the most coins; wins kept | `anvil.round`, `anvil.note`, `player struct`, `synced var`, a screen, tests that play players |
| [lobby](lobby/) | A lobby that sends its players to a match, and the match that sends them back | A game of several places: `anvil.toml`'s `places`, shared files, teleporting between places |

Each builds, has no errors or warnings, is in `anvil fmt`'s layout and passes its tests at every level in `cargo test` (`compiler/tests/setup.rs`), and its workflow runs on GitHub in the windows check.

The lobby's places travel once both are published and their ids are in `places.av`; Roblox moves players between places only then, never in Studio.

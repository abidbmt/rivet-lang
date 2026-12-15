2026-12-15  `rivet new` takes a starting point, writes a GitHub workflow, and a game may hold several places that share code
  before:  rivet new my-game          -- one game: a pad that changes colour
           -- a lobby and a match were two games, two folders, each with its own copy of
           -- the saved struct, the travel code and the screen
           lobby/main.rivet           saved struct Record { ... }
           match/main.rivet           saved struct Record { ... }   -- the same, written again
  after:   rivet new my-game obby     -- pad (the default), obby, round or lobby;
                                      -- `rivet new my-game` lists the others
           my-game/.github/workflows/rivet.yml   -- installs Rivet, then rivet fmt --check, check and test
           my-game/rivet.toml                    -- rivet = "0.2.n", the Rivet that made it
           my-game/.gitignore                    -- build/

           -- rivet new hill lobby: one game of two places
           hill/rivet.toml            places = ["lobby", "match"]
           hill/record.rivet          pub saved struct Record { ... }   -- shared, written once
           hill/places.rivet          pub fn send(players: [Player], to: Place) { ... }
           hill/lobby/main.rivet      use places.{send}
           hill/match/main.rivet      use places.{send}
                                      use record.{Record}

           rivet test hill            -- each place's tests, the shared files' in each
           rivet place hill           -- hill/lobby/build/place.rbxl and hill/match/build/place.rbxl
  why:     plan step 16, research/product P6, P29 and P26. Starting points, as Gleam's `new --template` and roblox-ts's
           templates give (research/product/sources.md): four that each show a different part of Rivet, from the
           smallest game to two places, and pass `rivet check` with no warning. Several places: Cargo's root
           `[workspace] members = [...]` and Dart's root `workspace:` list the members by folder, with one lock for
           all (doc.rust-lang.org/cargo/reference/workspaces.html and dart.dev/tools/pub/workspaces, read 2026-12-15),
           so rivet.toml names the places too, with one rivet.lock, rather than taking any folder with main.rivet,
           which would make `examples/` one game. Shared
           files are the game's other files, read by a place as its own, so `use record.{Record}` is the same line in a
           place as in a game of one; a place's own file of the same name is an error, since `use` couldn't tell them
           apart. Files are named by their path in the game (`lobby/main.rivet`, `record.rivet`), so errors, line maps
           and the editor point at the real file. Each place keeps its own `build/` and `rivet dev` server, named
           `hill/lobby`, so Rivet's Studio plugin, unchanged, syncs each open place with its own build. Place ids stay
           in shared Rivet (`places.rivet`), not in rivet.toml: only teleporting reads them, and `rivet publish` already
           takes the id. The workflow runs on Linux, where GitHub's minutes cost least, on pushes to main and pull
           requests, and installs Rivet with step 15's one line (install.sh) through a RIVET_TOKEN secret while
           Rivet is private. Since GitHub Actions no longer runs here (PR 138), `tools/check.sh` runs each starting
           point's workflow in the thread's container through tools/run-workflow.py, with the rivet it built.
  undo:    medium: project.rs `places`, `game_of` and `load_using`; main.rs `each_place`; dev.rs `Watched`; setup.rs `STARTS`

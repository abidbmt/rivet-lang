2026-12-15  `anvil new` takes a starting point, writes a GitHub workflow, and a game may hold several places that share code
  before:  anvil new my-game          -- one game: a pad that changes colour
           -- a lobby and a match were two games, two folders, each with its own copy of
           -- the saved struct, the travel code and the screen
           lobby/main.av           saved struct Record { ... }
           match/main.av           saved struct Record { ... }   -- the same, written again
  after:   anvil new my-game obby     -- pad (the default), obby, round or lobby;
                                      -- `anvil new my-game` lists the others
           my-game/.github/workflows/anvil.yml   -- installs Anvil, then anvil fmt --check, check and test
           my-game/anvil.toml                    -- anvil = "0.2.n", the Anvil that made it
           my-game/.gitignore                    -- build/

           -- anvil new hill lobby: one game of two places
           hill/anvil.toml            places = ["lobby", "match"]
           hill/record.av          pub saved struct Record { ... }   -- shared, written once
           hill/places.av          pub fn send(players: [Player], to: Place) { ... }
           hill/lobby/main.av      use places.{send}
           hill/match/main.av      use places.{send}
                                      use record.{Record}

           anvil test hill            -- each place's tests, the shared files' in each
           anvil place hill           -- hill/lobby/build/place.rbxl and hill/match/build/place.rbxl
  why:     plan step 16, research/product P6, P29 and P26. Starting points, as Gleam's `new --template` and roblox-ts's
           templates give (research/product/sources.md): four that each show a different part of Anvil, from the
           smallest game to two places, and pass `anvil check` with no warning. Several places: Cargo's root
           `[workspace] members = [...]` and Dart's root `workspace:` list the members by folder, with one lock for
           all (doc.rust-lang.org/cargo/reference/workspaces.html and dart.dev/tools/pub/workspaces, read 2026-12-15),
           so anvil.toml names the places too, with one anvil.lock, rather than taking any folder with main.av,
           which would make `examples/` one game. Shared
           files are the game's other files, read by a place as its own, so `use record.{Record}` is the same line in a
           place as in a game of one; a place's own file of the same name is an error, since `use` couldn't tell them
           apart. Files are named by their path in the game (`lobby/main.av`, `record.av`), so errors, line maps
           and the editor point at the real file. Each place keeps its own `build/` and `anvil dev` server, named
           `hill/lobby`, so Anvil's Studio plugin, unchanged, syncs each open place with its own build. Place ids stay
           in shared Anvil (`places.av`), not in anvil.toml: only teleporting reads them, and `anvil publish` already
           takes the id. The workflow runs on Linux, where GitHub's minutes cost least, on pushes to main and pull
           requests, and installs Anvil with step 15's one line (install.sh) through an ANVIL_TOKEN secret while
           Anvil is private. Since GitHub Actions no longer runs here (PR 138), `tools/check.sh` runs each starting
           point's workflow in the thread's container through tools/run-workflow.py, with the anvil it built.
  undo:    medium: project.rs `places`, `game_of` and `load_using`; main.rs `each_place`; dev.rs `Watched`; setup.rs `STARTS`

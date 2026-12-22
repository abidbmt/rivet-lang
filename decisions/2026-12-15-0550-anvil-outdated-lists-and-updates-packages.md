2026-12-15  `anvil outdated` lists the packages that are behind; `--update` and `--latest` move them
  before:  -- no command said a package had a newer version; moving one meant
           -- editing anvil.toml and anvil.lock by hand, or removing and adding it
  after:   $ anvil outdated my-game
           package  from                    locked  fits   latest
           signal   sleitnick/signal@2.0.0  2.0.0   2.0.3  3.0.0
           dice     anvil:you/dice@0.1.0    0.1.0   0.1.0  0.2.0

           2 of 3 are behind: `anvil outdated my-game --update` takes what each requirement fits, and `--latest` the latest, raising the requirement in anvil.toml

           $ anvil outdated my-game --update
           updated
           sleitnick/signal 2.0.0 → 2.0.3

           $ anvil outdated my-game dice --latest
           updated
           dice = "anvil:you/dice@0.2.0" in anvil.toml, which was "anvil:you/dice@0.1.0"
           dice 0.1.0 → 0.2.0
  why:     P24, plan step 21. Every package manager in the collection was read at its commit. Wally (009558b) has `wally update [packages]`, which resolves again within the manifest and prints each change, "Updated x from v1 to v2" (src/commands/update.rs, commands/utils.rs#L105-L113), and no list. pesde (1141567) has `pesde outdated`, by default past the requirement and with `--strict` within it, printing `alias current → new` (crates/pesde/src/cli/ui/command/outdated.rs), and `pesde update`. ember (da1268b) lists Current, Wanted and Latest, only the rows behind, and says to move with `embr install --update` or raise with `embr add` (src/commands/outdated.rs). crater (59680b8) lists Installed, Wanted and Latest, and updates in place or interactively, a git package to its newest commit (src/Crater/Core/UpdatePlanner.cs, README.md#L474). Deno (cce5534), the rival outside Roblox, puts both on one command, `deno outdated [filters] --update --latest` (libs/cli_parser/src/defs.rs#L2507-L2535), as Anvil does: `anvil update` already updates Anvil itself, as `deno upgrade` does Deno. So: the three columns ember, crater and Deno share, under plain words (`locked`, `fits`, `latest`), only the rows behind; `--update` within the requirement, as Wally's update; `--latest` past it, raising the requirement in anvil.toml as `anvil add` writes one, the caret of the latest; names pick packages. A git package is behind when its branch or tag names a newer commit, or a newer version tag is out; `--latest` moves its `#tag`. A folder's package is copied on every build, so it is never behind. Proof: compiler/tests/packages.rs lists a Wally, an Anvil registry and a git package behind, moves the first two within their lines, raises the git one alone by name, then all, and the game's tests pass; `anvil outdated` on examples/hedge and tests/cases/kits read Wally's and pesde's real indexes on 2026-12-15 and found both up to date. Left: an interactive pick, as crater's `update -i`; `--json`, as ember's and crater's.
  undo:    easy: packages/outdated.rs, `install_from`, the `outdated` arm in main.rs

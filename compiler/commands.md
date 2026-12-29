# Working on the compiler

[README.md](README.md) lays out the stages, and says which file holds what.

Every command, from this folder:

```sh
eval "$(sh tools/build-luau.sh)"     # Luau for the tests, once a session
cd compiler
cargo fmt && cargo clippy --all-targets -- -D warnings
cargo test                            # every case, at -O0 and at -O1, and every program's tests, a game's for five seconds each; RIVET_LONG=1 plays them whole at -O1, RIVET_LONG=farm the farm's, RIVET_LONG=every at every level; RIVET_QUICK=1 runs the games' at -O1 alone
cargo test --test syntax -- --ignored # the grammar test, minutes long: after a change to the grammar or the parser
cargo run -- test ../examples/beacons # a program's tests, off Roblox; --coverage lists the lines none ran
cargo run -- test --random 1m ../examples/bazaar # a game plays itself and says what broke; --play 12 plays one again
cargo run -- bench ../examples/hedge  # time its benches, interpreted and native; `rivet test` runs each once
python3 ../tools/luau-diff.py beacons # what this checkout does to a game's or a case's Luau, against main; no name lists every one that changes
cargo run -- repl                     # type Rivet, see what it gives, on the stand-in server; :help
cargo run -- story ../tests/cases/story.rivet   # each `story`'s screen, an Instance a line; `rivet test` shows each once
cargo run -- test ../examples/orchard            # those that reach Roblox too, on Rivet's stand-in server off Roblox
RIVET_LUCK=2 cargo run -- test ../examples/road  # with another seed for `Random()` and up to a second later, each number its own way
cargo run -- test ../examples/orchard --roblox   # and those on the test place, one after another (a long game's on up to three servers at once), where both must agree; RIVET_ORDER=7 shuffles them, RIVET_ORDER=alone gives each its own server
cargo run -- test ../tests/roblox/next --roblox --next   # on the coming Roblox: each switch left at Default turned on, a failure's switch named
cargo run -- test ../tests/roblox/next --roblox --switches   # in eight places, the place's settings on and off so that each two meet in all four ways
RIVET_FRAMEWORK=../framework cargo run -- test ../tests/act-at-once/edges   # with the framework's files in that folder, without building Rivet again
cargo run -- standin ../tests/standin/probe.luau # Luau on the stand-in server; python3 ../tests/standin/check.py asks Roblox the same
cargo run -- profile ../examples/wave-defense export.json   # a Script Profiler export from Studio, in Rivet's names
cargo run --release --example ways_in -- ../examples/depot   # every remote and hand a client can send that game, and what is checked of each
cargo run -- fmt ../examples/beacons  # the one layout; every Rivet file is in it, and cargo test checks
cargo run -- fix ../examples          # each form Rivet changed, rewritten as Rivet writes it now
cargo run -- check ../examples/beacons   # errors, or else warnings; a game gives none, and cargo test checks
cargo run -- doc ../examples/beacons     # the game's names, each with its doc comment; `doc ../examples/beacons Part.Touched` looks one up
cargo run -- explain flow                # an error code's page, from docs/errors.md
cargo run -- dev ../examples/beacons  # build and test on every save; Rivet's Studio plugin puts each build in the open place
cargo run -- play ../examples/beacons # `rivet dev`, then Studio opened on the place and a playtest; its output here in Rivet lines
cargo run -- lsp                      # the language server an editor starts; editors/vscode is the extension
cargo run -- debug                    # the debugger an editor starts: a program's tests stopped at breakpoints on Rivet lines
cargo run -- add ../examples/hedge daemon6109/astar-pathfinding as astar   # a Wally package, or a Rivet one from a folder, git or a Rivet registry (`rivet:scope/name`, which `rivet publish <package>` fills); `remove` takes it out
cargo run -- outdated ../examples/hedge   # each package behind: locked, what fits, the latest; --update moves to what fits, --latest past it
cargo run -- convert ../tests/convert/simple-game /tmp/simple   # a Luau game into Rivet; what Rivet can't write stays Luau in place/
cargo run -- place ../examples/hello  # place.rbxl and rivet.rbxm, written by Rivet itself
python3 ../tools/roblox-template.py ~/.cache/rivet/template   # the owner's test place, as saved: template.rbxl, or .rbx once Roblox sends archives
cargo run -- place ../examples/hello --template ~/.cache/rivet/template   # the place the owner gets; --archive makes it build/place.rbx
python3 ../tools/roblox-run.py ../examples/hello   # run it on real Roblox
cargo run -- publish ../tests/roblox/oops 126266032320624   # save a version of the check place; --live publishes it
cargo run -- errors ../tests/roblox/oops   # its live errors, in Rivet lines
sh ../tools/check.sh                  # every check a pull request needs, here
python3 ../tools/land.py 217          # merge pull request 217 once its checks pass; then main's checks
cargo run -- data ../examples/garden 126266032320624 Garden 9101   # a player's save; `coins = 12` after it changes it
cargo run -- assets ../tests/roblox/assets 126266032320624   # upload what its asset structs name with @file; ids in assets.lock
```

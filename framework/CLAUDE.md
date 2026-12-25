# Working on the framework

What several games need, written once in Rivet. [README.md](README.md) says how a file here must begin and what it may name; read it first, it is short. `python3 ../tools/lists.py framework` lists the parts, and `rivet doc rivet.crowd` shows one.

- **A part comes out of games, not before them.** Take it from the code that at least two games have, and put it back into them in the same work, told to their threads first. It stays only if the games' code gets shorter and reads better.
- **Library first.** An idea becomes language only when a game's code is worse without it. That goes to the thread that holds the core.
- **A game can replace any part.** It gives what a game sets in numbers and functions, with defaults that are right for a start.
- **Write it as [docs/style.md](../docs/style.md) says.** If you haven't written Rivet in this thread yet, read all of it as code first, 250 lines: `sed -n '/^## How Rivet looks/,/^## The framework/p' /mnt/project-files/rivet/state.md`.
- **Read every rival first:** what Roblox's libraries, other engines and our own games do for the same job, and why somebody gave one up.

## The loop

```sh
eval "$(sh ../tools/build-luau.sh)"               # Luau for the tests, once in each shell
rivet=../compiler/target/release/rivet
RIVET_FRAMEWORK=. $rivet test ../tests/ways       # with the files in this folder, without building Rivet again
RIVET_FRAMEWORK=. $rivet test ../examples/crypt   # each game that uses it
(cd ../compiler && cargo test --test doc --test docs)   # the lines at its top, and its guide
```

`grep -rl 'use rivet.crowd' ../examples` says which games use it. Run their checks on real Roblox too, `rivet test <game> --roblox`, once at the end.

## Done when

- `tests/<name>/` tries it with a delay and lost messages, if two sides have it: `--ping 150 --loss 2`.
- A guide in `docs/guides/` starts from the job, with something to play, and [docs/CLAUDE.md](../docs/CLAUDE.md) says how. [docs/style.md](../docs/style.md) has its line under the job.
- It costs no more than the same written by hand: a `bench` or a step on a real server says so.
- The state file's part "The framework" has its line.

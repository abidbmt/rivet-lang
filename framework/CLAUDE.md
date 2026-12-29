# Working on the framework

What several games need, written once in Rivet. [README.md](README.md) says how a file here must begin and what it may name; read it first, it is short. `python3 ../tools/lists.py framework` lists the parts, and `rivet doc rivet.crowd` shows one.

- **A part comes out of a game that needed it, not before it.** The game that leads uses it at once, and its old copy goes. The resting games get it when they lead; meanwhile they build and pass their tests as they are. It stays only if the game's code gets shorter and reads better. What only one thing has stays with that thing.
- **Library first.** An idea becomes language only when a game's code is worse without it. That goes on the leading game's list for the compiler.
- **A game can replace any part.** It gives what a game sets in numbers and functions, with defaults that are right for a start.
- **Write it as [docs/style.md](../docs/style.md) says.** If you haven't written Rivet in this thread yet, read [Rivet in one read](../docs/in-one-read.md) first, nearly every form as one program.
- **Read every rival first:** what Roblox's libraries, other engines and our own games do for the same job, and why somebody gave one up. What Roblox does itself runs beside ours in the same scene, and the better one stays. [against-roblox.md](against-roblox.md) keeps what came out, and a part that stands there as "not yet" is only repaired until it ran.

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
- Somebody new tried to break it, with a bench of their own: longer, shorter, slower, two things at once. A mend of what they found that works in a new way gets such a look too, at that part alone.
- A test in which something is late or lost by chance tries several orders (`Random.new(seed)`), and its limit is what is still good, not what the first one gave. On 29 December 2026 six tests failed that had passed by luck.

# Random programs

`run.py` writes small valid Rivet programs at random and looks for one the compiler gets wrong. It asks two things of each program:

- It prints the same at -O0 and at -O1, and at -O1 in native code, as Roblox's servers run it.
- It prints the same as its **twin**, the program written another way: a value moved into a `let`, a function written out in place, a block wrapped in a function, two independent lines swapped, every name changed, the types in another order, an inner name that takes the name of something outside it, what every program shares moved into a file of its own. A bug that both levels share only shows here.

A program with players asks a third thing itself, at its end: does each player have what the server has? It prints `WRONG` when one doesn't.

Luau that Luau refuses, and a compiler that crashes or takes over 20 seconds, are findings too. Each finding is cut down to a short program that still fails.

```sh
(cd compiler && cargo build --release)
eval "$(sh tools/build-luau.sh)"
python3 tools/random/run.py                             # a minute of new programs
python3 tools/random/run.py --seconds 3600 --keep /tmp/found   # an hour, each finding a file
python3 tools/random/run.py --programs 1 --seed 7010    # one program again
python3 tools/random/run.py --check                     # the 120 programs `cargo test --test random` runs
```

`.github/workflows/random.yml` runs it for 50 minutes each night and keeps what it finds.

## When it finds something

1. Run the seed again, with `--whole` for the program before it was cut.
2. Say from [language.md](../../language.md) what the short program must print. When the levels differ, one of them is wrong. When a twin differs, first ask whether the twin really is the same program: a wrong twin is a bug in `twins.py`.
3. Fix the compiler, with the short program as a case in `tests/cases/`.

## Bugs already known

[known.txt](known.txt) names the kinds of code left out while a bug in them is open, so that a run finds new ones. **Fixing the bug deletes its line.** `--all` leaves nothing out.

## The files

| File | What it holds |
|---|---|
| `programs.py` | The programs. Every one has the same types and functions at the top; a `Maker` writes the rest, one `(name, weight, make)` a kind of code. Every fourth has players, saves, tags, trades and synced values, and runs as a `test` on the stand-in server, with lines of its own on each player's side (`Side`). |
| `twins.py` | The ways to write a program again. |
| `cut.py` | Cuts a failing program down. |
| `tree.py` | The tree a program is made of. |
| `run.py` | Runs them, side by side, and reports. |

To cover a new form of Rivet, add a line for it to the list of its type in `Maker`, or a function that uses it to `COMMON`. Then run a minute: the end of the report counts the programs Rivet refused, by error, which shows a form written wrong. More than one in twenty refused fails the run, a pull request's too: a form that Rivet dropped is still written here.

What it can't write yet, so nothing here has looked for a bug in it:

- `impl`, more than two files, and files that use each other in a circle
- a screen, input, a tween, an area or a sound: on a player's side it writes only values, lists, structs, entities, waits and remotes
- `number`s with a fraction but in one name, and `Vector3` and `CFrame` but for one line
- `every`, a generic function or struct but those every program has, and a trait but `Scored`
- a loop over entities that depends on their order, since they have none, or that adds some without passing them by
- a save that fails, moves to another server or is read by a newer version of its struct

What it can't see: a mistake that both levels and the twin share, such as a wrong function in the runtime, since nothing here knows the right answer by itself. It never runs on real Roblox.

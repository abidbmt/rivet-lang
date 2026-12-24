# Cheaters in our own games

What does a player gain whose machine says what isn't so? Each game's file here plays that player beside an honest one, on our own stand-in server or test place, and prints both.

```sh
python3 tests/cheat/run.py                             # every game
python3 tests/cheat/run.py crypt --verbose             # one, and all that it printed
python3 tests/cheat/run.py farm --only late            # the tests with "late" in their name
python3 tests/cheat/run.py farm --runs 8 --ping 200 --loss 5
cargo run --release --example ways_in -- ../examples/farm   # in compiler/: every way in that a game leaves
```

| Game | What the cheater does |
|---|---|
| `farm` | aims and fires without a fault; says that its screen is up to a second behind |
| `crypt` | jumps over each blow; leaves the game when a visit goes wrong |
| `depot` | orders what isn't its own, what it doesn't see and what is off the map; floods the server with orders |
| `evening` | falls silent when shot, so as to live; trades places; helps, lifts and orders from afar |
| `road` | aims without a fault; says that its screen is behind; drives away while the road puts it back |

Each game but the depot also counts what a player's machine is told of enemies that nobody could see.

**How it is played.** The game is copied, its own tests are taken out, and the file goes in as `cheat.rivet`: so it uses the game's own names, and a change to a game may have to mend its cheats. A lie is what the machine sends: `screen.read` runs before the hands go out, and what it sets `screen.shown` to is what the server hears. Where a game's own client has to keep quiet, `LIES` in `run.py` changes that line.

**What fails.** Only what a game or Rivet does stop has an `expect`. The rest is numbers, to be read beside the honest player's. `cargo test --test cheat` plays the crypt and the depot always, and the others when a pull request changes them, and on main.

A line that begins with `+` is added up over `--runs`, each with another `RUN`, the game's dice.

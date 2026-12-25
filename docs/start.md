# Get started

In ten minutes: Rivet installed, a game of your own made, open in Roblox Studio, and changing there each time you save.

You need Windows, Roblox Studio, and a terminal. VS Code is optional but worth it: Rivet's extension shows mistakes as you type.

## Install

Rivet is one program, `rivet.exe`. When Rivet has changed, it is built again once a day, with Luau and the VS Code extension, as the [newest release](https://github.com/abidbmt/rivet-lang/releases/latest).

1. Download `rivet-windows.zip` from that release, and unzip it anywhere.
2. Open a terminal in the unzipped folder and run:

```text
$ .\rivet.exe setup
```

`setup` copies `rivet.exe` and `luau.exe` into `%LOCALAPPDATA%\Rivet\bin`, puts that folder on your PATH, installs the VS Code extension when VS Code is there, and puts Rivet's plugin in Studio's plugins folder. Each step says what it did:

```text
copied rivet.exe to C:\Users\you\AppData\Local\Rivet\bin
copied luau.exe to C:\Users\you\AppData\Local\Rivet\bin
added C:\Users\you\AppData\Local\Rivet\bin to your PATH
installed the VS Code extension; reload any open VS Code window
put Rivet's Studio plugin in C:\Users\you\AppData\Local\Roblox\Plugins\Rivet.rbxm: if Studio is open, restart it, and if Studio asks to let Rivet reach localhost, allow it

Open a new terminal, then: rivet new my-game
```

Open a new terminal, so it reads the new PATH, and check that `rivet` is there: run `rivet` alone, and it lists its commands.

Not on Windows? Build it from the repository: `cargo build --release` in `compiler/` makes `target/release/rivet`, and `eval "$(sh tools/build-luau.sh)"` builds the Luau that `rivet test` runs. Then `rivet setup` copies both into `~/.rivet/bin` and tells you the line that puts it on your PATH.

## Make a game

```text
$ rivet new my-game
made my-game, from the starting point `pad`: the smallest game: a pad that changes colour as you step on it
next: rivet dev my-game, which makes my-game/build/place.rbxl: open it in Studio
.github/workflows/rivet.yml checks and tests the game on GitHub on every push and pull request
other starting points, as `rivet new <folder> <start>`:
  obby   an obstacle course whose checkpoints are kept between visits
  round  rounds: wait for players, count down, take the most coins, wins kept
  lobby  a lobby and a match, two places of one game sharing code
```

A game is a folder with a `main.rivet` in it. Here is the one `rivet new` writes:

```rivet,starter
let GOAL = 10

SpawnLocation(
    Size: Vector3(6, 1, 6),
    Position: Vector3(0, 0.5, 0),
    Anchored: true,
    Parent: workspace,
)

let pad = Part(
    Name: "Pad",
    Size: Vector3(8, 1, 8),
    Position: Vector3(0, 0.5, 16),
    Color: Color3.fromRGB(80, 160, 255),
    Material: .Neon,
    Anchored: true,
    Parent: workspace,
)

-- How far along the bar is, from 0 to 1.
fn progress(steps: int) -> number {
    math.min(steps / GOAL, 1)
}

var steps = 0

on pad.entered {
    steps += 1
    pad.Color = Color3.fromRGB(80, 160, 255).Lerp(Color3.fromRGB(255, 200, 40), progress(steps))
}

print("Hello from Rivet! Step on the blue pad.")

test("the bar fills up and stops at the goal") {
    expect(progress(0) == 0)
    expect(progress(5) == 0.5)
    expect(progress(GOAL * 2) == 1)
}
```

Read it top to bottom, since that is how it runs:

- `SpawnLocation(...)` and `Part(...)` make Instances, with their properties named. `Parent` is set last, whatever order you write it in, so the part is whole before it enters the world.
- `let` names a value that never changes; `var` one that does.
- `fn progress` is a function. Its last line is its value.
- `on pad.entered` runs each time a player steps onto the pad, once until they step off.
- `test(...)` is a test. The game never runs it; `rivet test` does.

The [tour](tour/README.md) takes each of these in turn.

## Run its test

`rivet test` runs the game's tests:

```text
$ rivet test my-game
ok    the bar fills up and stops at the goal
1 test: 1 passed, 0 failed
```

The test ran off Roblox, on Luau, in a moment. No Studio needed.

## Open it in Studio, and change it as you save

```text
$ rivet dev my-game
```

`rivet dev` builds the game and runs its tests, then does both again each time you save a `.rivet` file. Leave it running. Rivet's plugin in Studio finds it by itself and puts each build into the open place: there is nothing to connect or press.

```text
built my-game in 36 ms: main changed
tests: all 1 passed
made C:\Users\you\my-game\build\place.rbxl
syncing with Studio on 127.0.0.1:34890: open C:\Users\you\my-game\build\place.rbxl in Studio, and Rivet's plugin syncs it by itself
watching my-game (Ctrl+C stops)
```

With the place open, Studio's output says so:

```text
[Rivet] syncing my-game with rivet dev in C:\Users\you\my-game
```

Now change `GOAL = 10` to `GOAL = 3` and save. The terminal builds and tests again, and the script in Studio changes with it, in a fraction of a second:

```text
[Rivet] build 2: 1 script changed (0 ms)
```

Press Play and step on the blue pad.

Change `GOAL` again while the playtest runs, and save. A number goes into the match as you play ([more on that](guides/tuning.md)):

```text
[Rivet] build 3: GOAL (main.rivet:1) is now 5, and the match goes on (0 ms)
```

Change anything else, and the game starts again in the playtest with the new code. You stay in it, where you stood:

```text
[Rivet] build 4: the game restarted, players kept: main.rivet:12 changes more than a number (1 ms)
```

What the game made, its parts and screens, is made again; what the place holds stays.

Rivet's scripts are in a folder named `Rivet` in `ServerScriptService`, and, once your game has code for players' screens, another in `StarterPlayer.StarterPlayerScripts`. Rivet owns those folders and nothing else in the place. `rivet place my-game` makes the place again on its own, without watching.

A mistake builds nothing: the terminal shows the error, Studio's output says the place keeps the last build that compiled, and the game in Studio runs on. A script changed in Studio by hand is put back, and named, since the `.rivet` files are the game.

## Your editor

`rivet setup` installed Rivet's extension for VS Code. Open the game's folder (File, Open Folder, `my-game`), and you get:

- errors under the code as you type, before you save, each mistake in the file at once
- colours from how Rivet reads the code
- completion that starts with what fits: after `Part(`, a part's properties; after `is .`, the enum's cases; a name from another file brings its `use`
- a mark in the margin for where each line runs: `S` the server, `C` each player's client, `SC` both
- go to definition, find every use, and rename across files
- hover for a name's type; for a remote, how many bytes a call sends and when; for state, where it changes; for an enum's case, each `_` and `else` that takes it without naming it; for a word such as `until`, what these docs say of it
- `rivet fmt`'s layout on every save

The setting `rivet.marks` turns the marks off.

Another editor can start the same language server with `rivet lsp`.

## Update

```text
$ rivet update
downloaded rivet 0.2.417 (this is 0.2.402)
```

It installs the newest build as `setup` did: `rivet`, `luau`, the extension and the Studio plugin, even while an old `rivet dev` is running. Reload VS Code after, and restart Studio. `rivet --version` says which build you have.

When `rivet update` fails, this line in PowerShell installs the newest Rivet over the one you have:

```text
irm https://raw.githubusercontent.com/abidbmt/rivet-lang/main/install.ps1 | iex
```

Rivet is not stable yet, so a new version can change how a form is written. When one does, the old form is an error that names the new one, and `rivet fix` rewrites it in every file of the game:

```text
$ rivet fix my-game
my-game/main.rivet:7:11: Write `on Garden.added`
my-game/shop.rivet:30:22: Write `coin_pack.buy()`
rewrote 2 old forms in 2 files
```

[language.md](../language.md) and [decisions](../decisions/README.md) show each form before and after.

## Next

- Take [the tour](tour/README.md), from a first script to a whole game.
- Coming from Luau? Keep [Coming from Luau](from-luau.md) open beside it.
- Every command is in [the commands' reference](reference/commands.md).

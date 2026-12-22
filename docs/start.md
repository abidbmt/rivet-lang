# Get started

In ten minutes: Anvil installed, a game of your own made, open in Roblox Studio, and changing there each time you save.

You need Windows, Roblox Studio, and a terminal. VS Code is optional but worth it: Anvil's extension shows mistakes as you type.

## Install

Anvil is one program, `anvil.exe`. Every change to Anvil builds it again, with Luau and the VS Code extension, on the release [latest](https://github.com/abidbmt/rivet-lang/releases/tag/latest).

1. Download `anvil-windows.zip` from that release, and unzip it anywhere.
2. Open a terminal in the unzipped folder and run:

```text
$ .\anvil.exe setup
```

`setup` copies `anvil.exe` and `luau.exe` into `%LOCALAPPDATA%\Anvil\bin`, puts that folder on your PATH, installs the VS Code extension when VS Code is there, and puts Anvil's plugin in Studio's plugins folder. Each step says what it did:

```text
copied anvil.exe to C:\Users\you\AppData\Local\Anvil\bin
copied luau.exe to C:\Users\you\AppData\Local\Anvil\bin
added C:\Users\you\AppData\Local\Anvil\bin to your PATH
installed the VS Code extension; reload any open VS Code window
put Anvil's Studio plugin in C:\Users\you\AppData\Local\Roblox\Plugins\Anvil.rbxm: if Studio is open, restart it, and if Studio asks to let Anvil reach 127.0.0.1, allow it

Open a new terminal, then: anvil new my-game
```

Open a new terminal, so it reads the new PATH, and check that `anvil` is there: run `anvil` alone, and it lists its commands.

Not on Windows? Build it from the repository: `cargo build --release` in `compiler/` makes `target/release/anvil`, and `eval "$(sh tools/build-luau.sh)"` builds the Luau that `anvil test` runs. Then `anvil setup` copies both into `~/.anvil/bin` and tells you the line that puts it on your PATH.

## Make a game

```text
$ anvil new my-game
made my-game, from the starting point `pad`: the smallest game: a pad that changes colour as you step on it
next: anvil dev my-game, which makes my-game/build/place.rbxl: open it in Studio
.github/workflows/anvil.yml checks and tests the game on GitHub on every push and pull request
other starting points, as `anvil new <folder> <start>`:
  obby   an obstacle course whose checkpoints are kept between visits
  round  rounds: wait for players, count down, take the most coins, wins kept
  lobby  a lobby and a match, two places of one game sharing code
```

A game is a folder with a `main.av` in it. Here is the one `anvil new` writes:

```anvil,starter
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

print("Hello from Anvil! Step on the blue pad.")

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
- `test(...)` is a test. The game never runs it; `anvil test` does.

The [tour](tour/README.md) takes each of these in turn.

## Run its test

`anvil test` runs the game's tests:

```text
$ anvil test my-game
ok    the bar fills up and stops at the goal
1 test: 1 passed, 0 failed
```

The test ran off Roblox, on Luau, in a moment. No Studio needed.

## Open it in Studio, and change it as you save

```text
$ anvil dev my-game
```

`anvil dev` builds the game and runs its tests, then does both again each time you save an `.av` file. Leave it running. Anvil's plugin in Studio finds it by itself and puts each build into the open place: there is nothing to connect or press.

```text
built my-game in 36 ms: main changed
tests: all 1 passed
made C:\Users\you\my-game\build\place.rbxl
syncing with Studio on 127.0.0.1:34890: open C:\Users\you\my-game\build\place.rbxl in Studio, and Anvil's plugin syncs it by itself
watching my-game (Ctrl+C stops)
```

With the place open, Studio's output says so:

```text
[Anvil] syncing my-game with anvil dev in C:\Users\you\my-game
```

Now change `GOAL = 10` to `GOAL = 3` and save. The terminal builds and tests again, and the script in Studio changes with it, in a fraction of a second:

```text
[Anvil] build 2: 1 script changed (0 ms)
```

Press Play and step on the blue pad.

Change `GOAL` again while the playtest runs, and save. The game starts again in the playtest with the new code, and you stay in it, where you stood:

```text
[Anvil] build 3: the game restarted, players kept (1 ms)
```

What the game made, its parts and screens, is made again; what the place holds stays.

Anvil's scripts are in a folder named `Anvil` in `ServerScriptService`, and, once your game has code for players' screens, another in `StarterPlayer.StarterPlayerScripts`. Anvil owns those folders and nothing else in the place. `anvil place my-game` makes the place again on its own, without watching.

A mistake builds nothing: the terminal shows the error, Studio's output says the place keeps the last build that compiled, and the game in Studio runs on. A script changed in Studio by hand is put back, and named, since the `.av` files are the game.

## Your editor

`anvil setup` installed Anvil's extension for VS Code. Open the game's folder (File, Open Folder, `my-game`), and you get:

- errors under the code as you type, before you save
- colours from how Anvil reads the code
- completion after `.`, and of every name in scope
- go to definition, find every use, and rename across files
- hover for a name's type
- `anvil fmt`'s layout on every save

Another editor can start the same language server with `anvil lsp`.

## Update

```text
$ anvil update
downloaded the build of main at 7a935885bcd3
```

It installs the newest build as `setup` did: `anvil`, `luau`, the extension and the Studio plugin, even while an old `anvil dev` is running. Reload VS Code after, and restart Studio. `anvil --version` says which build you have.

Anvil is not stable yet, so a new version can change how a form is written. When one does, the old form is an error that names the new one, and `anvil fix` rewrites it in every file of the game:

```text
$ anvil fix my-game
my-game/main.av:7:11: Write `on Garden.added`
my-game/shop.av:30:22: Write `coin_pack.buy()`
rewrote 2 old forms in 2 files
```

[language.md](../language.md) and [decisions](../decisions/README.md) show each form before and after.

## Next

- Take [the tour](tour/README.md), from a first script to a whole game.
- Coming from Luau? Keep [Coming from Luau](from-luau.md) open beside it.
- Every command is in [the commands' reference](reference/commands.md).

# Get started

In ten minutes: Rivet installed, a game of your own made, open in Roblox Studio, and changing there each time you save.

You need Windows, Roblox Studio, and a terminal. VS Code is optional but worth it: Rivet's extension shows mistakes as you type.

## Install

Rivet is one program, `rivet.exe`. Every change to Rivet builds it again, with Luau and the VS Code extension, on the release [latest](https://github.com/abidbmt/rivet-lang/releases/tag/latest).

1. Download `rivet-windows.zip` from that release, and unzip it anywhere.
2. Open a terminal in the unzipped folder and run:

```text
$ .\rivet.exe setup
```

`setup` copies `rivet.exe` and `luau.exe` into `%LOCALAPPDATA%\Rivet\bin`, puts that folder on your PATH, and installs the VS Code extension when VS Code is there. Each step says what it did:

```text
copied rivet.exe to C:\Users\you\AppData\Local\Rivet\bin
copied luau.exe to C:\Users\you\AppData\Local\Rivet\bin
added C:\Users\you\AppData\Local\Rivet\bin to your PATH
installed the VS Code extension; reload any open VS Code window

Open a new terminal, then: rivet new my-game
```

Open a new terminal, so it reads the new PATH, and check that `rivet` is there: run `rivet` alone, and it lists its commands.

Not on Windows? Build it from the repository: `cargo build --release` in `compiler/` makes `target/release/rivet`, and `eval "$(sh tools/build-luau.sh)"` builds the Luau that `rivet test` runs. Then `rivet setup` copies both into `~/.rivet/bin` and tells you the line that puts it on your PATH.

## Make a game

```text
$ rivet new my-game
made my-game/main.rivet
next: rivet place my-game, open my-game/build/place.rbxl in Studio, then rivet dev my-game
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

on pad.Touched |hit| {
    let character = hit.Parent as? Model ?? return
    Players.GetPlayerFromCharacter(character) ?? return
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
- `on pad.Touched |hit|` runs each time something touches the pad. `?? return` leaves the handler when the toucher is not a player's character, so the lines after it know they have one.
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

## Open it in Studio

```text
$ rivet place my-game
built C:\Users\you\my-game\build\place.rbxl
built C:\Users\you\my-game\build\rivet.rbxm
```

Open `my-game/build/place.rbxl` in Studio and press Play. Step on the blue pad.

Rivet's scripts are in a folder named `Rivet` in `ServerScriptService`, and, once your game has code for players' screens, another in `StarterPlayer.StarterPlayerScripts`. Rivet owns those folders and nothing else in the place.

## Change it as you save

```text
$ rivet dev my-game
```

`rivet dev` builds the game and runs its tests, then does both again each time you save a `.rivet` file. Leave it running.

The first time, connect Studio to the build with its own Script Sync. `rivet dev` says how:

```text
built my-game in 36 ms: no script changed
tests: all 1 passed
In Studio, sync each Rivet folder once: right-click it in the Explorer, then
Script Sync > Sync with Directory, and pick its folder ("Keep Disk" if asked):
  ServerScriptService.Rivet                 C:\Users\you\my-game\build\studio\server
Studio remembers the sync, so this is once per place. No Rivet folder yet? `rivet place` makes build/place.rbxl with them: open it in Studio.
watching my-game (Ctrl+C stops)
```

Now change `GOAL = 10` to `GOAL = 3` and save. The terminal builds and tests again, and the script in Studio changes with it. Press Play again to try it.

A mistake builds nothing: the terminal shows the error, and Studio keeps the last build that compiled.

## Your editor

`rivet setup` installed Rivet's extension for VS Code. Open the game's folder (File, Open Folder, `my-game`), and you get:

- errors under the code as you type, before you save
- colours from how Rivet reads the code
- completion after `.`, and of every name in scope
- go to definition, find every use, and rename across files
- hover for a name's type
- `rivet fmt`'s layout on every save

Another editor can start the same language server with `rivet lsp`.

## Update

Download `rivet-windows.zip` from [latest](https://github.com/abidbmt/rivet-lang/releases/tag/latest) again and run `.\rivet.exe setup` from it. It replaces `rivet`, `luau` and the extension, even while an old `rivet dev` is running; reload VS Code after.

Rivet is not stable yet, so a new version can change how a form is written. When one does, `rivet check my-game` lists each line to change, and [language.md](../language.md) and [decisions.md](../decisions.md) show the form before and after.

## Next

- Take [the tour](tour/README.md), from a first script to a whole game.
- Coming from Luau? Keep [Coming from Luau](from-luau.md) open beside it.
- Every command is in [the commands' reference](reference/commands.md).

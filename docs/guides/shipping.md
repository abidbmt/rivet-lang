# Shipping

From a game on your machine to a live one: building into your own place, publishing it, reading its live errors by Rivet line, and finding where the time goes.

## Building into your own place

`rivet place my-game` makes `build/place.rbxl`, a whole place with a baseplate. A real game has a map, lighting and settings made in Studio. Build into that place instead, and Rivet puts its two folders into it and changes nothing else:

```text
$ rivet place my-game --template my-place.rbxl
```

`my-place.rbxl` is your place, saved from Studio as a file. Rivet's scripts go into `ServerScriptService.Rivet` and `StarterPlayer.StarterPlayerScripts.Rivet`, replacing any that were there; everything else stays as it was saved.

Roblox is moving places to a new format, Roblox Archives (`.rbx`). A template saved as an archive gives `build/place.rbx`, with every record of the archive kept, and `--archive` writes an archive without a template.

### Server Authority

A game can run under Roblox's Server Authority: the server runs every character, and a client that moves faster or further than the server allows is put back, with no game code. It changes how a game behaves, so a game asks for it in `rivet.toml`:

```toml
[place]
authority = "server"
```

`rivet place` then sets it, and the settings it needs, in the place.

## Publishing

```text
$ rivet publish my-game 126266032320624
```

`rivet publish` downloads the place as it is on Roblox, builds into it as `--template` does, and uploads it through Open Cloud as a saved version. `--live` publishes it, so new servers run it; `--restart` then moves players on older versions to it. It downloads the new version back to check that Roblox kept this build, and keeps the build's line maps in `build/published/`, for `rivet errors`.

It needs an Open Cloud API key for the place's game, in `$ROBLOX_API_KEY`.

## Live errors, by Rivet line

```text
$ rivet errors my-game
```

`rivet errors` reads the logs of the servers that ran each of the last three versions published from here, and the client logs of each play session on them. It keeps the errors, and names each Luau line by its Rivet line, through that version's line map. Give a number for more or fewer versions: `rivet errors my-game 5`.

A stop in a game already names its Rivet lines, and where its thread started:

```text
rules.rivet:129: an int // by 0
  at rules.rivet:129, in share
  at market.rivet:27, in share_chest
  in the `spawn` at market.rivet:73
```

On the server, a stop in a remote, or in a handler of a player's [press](input.md#when-a-handler-stops), names the call and who sent it, and lists the last calls the server heard, so a bug that took two players can be played again:

```text
digging.rivet:7: the body is gone
  at digging.rivet:7, in near
  at digging.rivet:18, in strike
  in the remote `strike`, sent by Cy (9943): strike(Workspace.Quarry.Rock)
  the last calls the server heard, oldest first:
    Bo (9942): pay(Workspace.Quarry.Iron Gate), 3.1 s before
    Ava (9941): sell(Workspace.Quarry.Cart), 2.2 s before
    Cy (9943): strike(Workspace.Quarry.Rock), 0.0 s before
```

On Roblox the error is the first line alone, so the Error Report counts each stop's repeats together; the rest is in the warning just before it.

## Slow code

A handler, timer, `spawn` block or remote that runs past 4 ms in one go is reported as a warning, at most once in 30 seconds, and shows in the MicroProfiler under the same name:

```text
slow: the remote `crunch` ran 17.6 ms in one go (a frame has 16.7 ms)
```

`rivet profile` reads a profile in Rivet's names and lines: an export from Studio's Script Profiler, or, with none given, the game run off Roblox under `luau --profile`:

```text
$ rivet profile my-game wave-defense.json
1.20 s profiled by Studio's Script Profiler
   all   self
 83.3%  16.7%  the `on` at main.rivet:379
 66.7%  66.7%  step, main.rivet:190
  8.3%   8.3%  the `on` at main.rivet:396
         1.1%  Luau's collector, freeing what the game no longer holds
```

## Fast by default

Rivet writes Luau for speed, so the habits that make Luau fast by hand are not yours to keep: locals cached by hand, one list per field, no closures in hot loops, `--!native` and `--!optimize 2`. `-O1`, the default, is what a game is built with; `-O0` writes the Rivet as it is, and every test must print the same at both. The speed bars Rivet is held to, and how it does against them, are in [bench/targets](../../bench/targets/README.md).

To see the Luau for any file, run `rivet luau my-game/main.rivet`, or open it in the playground on [Rivet's site](https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5), where each Rivet line shows the Luau it became.

## Where it is in the reference

[Every command](../reference/commands.md), and [a game's files](../reference/project.md).

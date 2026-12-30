# Shipping

<!-- guide 330
job: your own place, publishing, live errors, profiling
luau: Studio by hand, the Error Report in Luau lines
-->

From a game on your machine to a live one: building into your own place, publishing it, reading its live errors by Rivet line, and finding where the time goes.

## Building into your own place

`rivet place my-game` makes `build/place.rbxl`, a whole place with a baseplate, a sun and a sky, and the settings that a new place has in Studio, but with streaming off. A real game has a map, lighting and settings made in Studio. Build into that place instead, and Rivet puts its two folders into it and changes nothing else:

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

## Before strangers play

A game is yours and your invited friends' alone until you open it, on the Creator Dashboard under Publish settings, Manage Audience. Go through this first, since some of it takes days:

- **Who can come in.** Roblox lets a new public game in front of [players of 16 and over](https://create.roblox.com/docs/production/publishing/publish-games-and-places) whose age was checked. For it your account is at least two days old, your own age is checked, and you have answered whether the game is for adults alone. Younger players need more: two-step sign-in, your ID if you are 18 or over, all the questions about the content, two months of Roblox Plus or Premium or a fee, and Roblox's look at the game. For ten friends of your age the Playtest tab does, and nothing is public. The Friends option lets in all of your friends and nobody else.
- **What it shows.** Answer the [questions about the content](https://create.roblox.com/docs/production/promotion/content-maturity) by what the game draws and not from memory: a wrong answer can cost the game and the account. Search the code for blood first. What `rivet.hands` draws where a bullet strikes somebody, `wounds`, is dust and dark red.
- **What players type.** A name, a sign or a wish goes [through Roblox's filter](text.md#what-a-player-typed), or Roblox takes the game down.
- **Whose work is in it.** `rivet assets my-game --check` asks Roblox about every file, and [the Credits page](settings.md) names the makers.
- **A slow machine.** The first picture [stands whole](loading.md) on a phone too, and somebody has tried it on one.
- **More players than fit.** Join as one more than the server takes, and see where they land.
- **Saves.** From now on [other people's progress](saving.md) hangs on each build. Put it up with `--restart` when a save changed, and keep the build before it.
- **Afterwards.** Read `rivet errors` the same evening. To close the game again, take the public access away in the same place.

## Sending somebody away

When others play your game, you want to be able to throw out who spoils it, from inside the game. One line on the server:

```rivet
-- main.rivet
use rivet.wardens.{wardens}

wardens()
```

Whoever made the game is a warden then. Name others by the number in the address of their Roblox profile: `wardens([66818151])`. Once Roblox [gives each player another number in each game](https://devforum.roblox.com/t/4677155), which has no date yet, that holds only for who has been in the game before. A warden has a button at the top of the screen for the first minute, on a phone all the time, and **F7**, or up on a gamepad's cross. The menu lists who is here, and sends one away for three minutes or for the evening, which is until that server ends. "Let everybody back in" takes it all back.

Nobody else has the menu, and a call from a changed machine does nothing, since the server asks each time who called. No warden can send another away, and nothing is saved. For a ban that lasts, on every server, use Roblox's own: on the Creator Hub, under your game's Moderation, or `Players.BanAsync`.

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

A server that crashed, or ran out of memory, leaves no error. `rivet errors` lists it before the errors, from the status Roblox gives each server of the version, with how long it ran and when it ended:

```text
$ rivet errors my-game
place 126266032320624, version 12: 1 error on 4 servers, 3 play sessions, 1 crash

the server ran out of memory after 26 h 3 min
  at 2026-12-15T17:43:00+00:00, engine 0.751.0.7511598, job 3f2c…
  crash dump 9b1e…

main.rivet:14: the server stops
  1 time on the server, last at 2026-12-15T10:40:05Z
```

The crash dump comes from Open Cloud's crash dumps, which need `universe.crash-dump:read` on the key. Without it, crashed servers still show, without their dumps, and one line at the end says what the key lacks.

## Live prints and warnings, grouped

On Roblox, a `print` or `warn` of a string with values keeps the string and the values apart, as Roblox's structured logging does. The text is the same; the Error Report counts a warning once however its values change, and the server logs keep the values, each under its text as written:

```rivet
fn refuse(item: string, coins: int, price: int) {
    warn("could not buy {item}: {coins} coins, needs {price}")
}
```

```text
$ rivet logs my-game
place 126266032320624, version 12: 44 lines on 2 servers, 3 play sessions

warning  41  could not buy {item}: {coins} coins, needs {price}
             shop.rivet:2, on the server, last at 2026-12-15T10:42:07Z
             item = "sword", coins = 5, price = 9

warning   3  {player.Name} left mid-round
             round.rivet:40, on the client, last at 2026-12-15T10:41:30Z
             player.Name = "Bo"
```

`rivet logs` reads the same logs as `rivet errors`, and every line but the stops: each kind once, by its string as written, with how many, the latest values, and the Rivet line that writes it. Roblox's logs keep warnings and errors: a `print` shows in Studio's Output and the Developer Console, and not here. Lines Roblox skipped as repeats count, and are named; lines over its rate limit are counted for the version.

## Slow code

A handler, timer, `spawn` block or remote that runs past 4 ms in one go is reported as a warning, at most once in 30 seconds, or sooner when it runs twice as long, and shows in the MicroProfiler under the same name. The memory each one holds shows under that name too, in the Developer Console's Luau heap:

```text
slow: the remote `crunch` ran 17.6 ms in one go (a frame has 16.7 ms)
```

What a client's screens read once a frame is timed together, and reported when it takes over 1 ms in nearly every one of 120 frames: a little in each frame costs more than much in one.

```text
slow: the screens take 2.9 ms of every frame (a frame has 16.7 ms), most of it the `for` at map.rivet:181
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

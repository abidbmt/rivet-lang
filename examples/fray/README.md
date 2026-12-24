# Large game: Fray

Melee and action, the kind of Chivalry 2, Mount & Blade and Deepwoken (plan.md, step 22). Two
sides, the Stags and the Boars, 40 fighters each, fight across a field of ruins with a hill in
the middle. Players join a side and the rest are bots. Pick a sword, a greataxe, a spear or a pair
of daggers. Swing light blows in a combo of three or four, wind up a heavy blow that breaks a
block, block, parry just before a blow lands and riposte, feint, and dodge. Each side has 200
reinforcements: each fall costs one. A side with none left and nobody standing loses; after ten
minutes, more left wins. Fallen players come back in waves every 8 seconds.

Written, not ported: no licensed melee game is in the collection. What its makers struggled with
and its features came first, in [research/melee.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/melee.md), before any Rivet.

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Light blow, the next in the combo | Left click | Right trigger | Strike |
| Heavy blow | E | Right bumper | Heavy |
| Block, held; parry when raised just in time; feint during a wind-up | Right click | Left trigger | Block |
| Dodge | Q | B | Dodge |
| The board | Tab | Select | |
| Pick a weapon while waiting | 1 to 4 | D-pad | The pick's buttons |

About 3,300 lines of Rivet, in ten files:

| File | What it holds |
|---|---|
| [moves.rivet](moves.rivet) | Every weapon's moves as data: wind-up, swing, recovery, the blade's arc, reach, damage. The sweep of an arc, blocks and parries, the pose a move draws. 13 tests off Roblox |
| [field.rivet](field.rivet) | The field, the ruins' walls and the hill, a line walled or not, where each side musters |
| [look.rivet](look.rivet) | Colours |
| [fighters.rivet](fighters.rivet) | `Fighter`, an `entity struct` for players and bots alike; its stance, a state machine; what the server tells clients; the look-back; the grid |
| [combat.rivet](combat.rivet) | Acting, swinging, landing a blow, blocking, staggering, falling: one step of a fighter |
| [bots.rivet](bots.rivet) | Bots choose a foe, close in, wait their turn, circle, swing, block and dodge, a few times a second |
| [battle.rivet](battle.rivet) | Sides, waves, the battle, players' fighters, the saved record, the remotes; 5 tests with players |
| [draw.rivet](draw.rivet) | Each client draws every fighter from what the server sends: bodies, blades, sparks, sounds |
| [screen.rivet](screen.rivet) | The controls and the screen: health, stamina, combo, the clock, the feed, the board, the pick |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/fray            # 22 tests, 5 with players on the stand-in server
cargo run -- test ../examples/fray --roblox   # and those on a real server, where both must agree
cargo run -- place ../examples/fray           # build/place.rbxl: open it in Studio and press Play
python3 ../tools/roblox-run.py ../examples/fray 90   # 90 seconds of a battle of 80 bots on real Roblox
```

## The pains it meets

46. **Where a player is, as the attacker saw it.** The server keeps each fighter's last 16 places
    and judges a player's swing against where its targets stood the attacker's ping ago, plus the
    tenth of a second clients draw behind, at most 250 ms (`step_ago`, `stood`). Written in the
    game; a form of Rivet's only if a second large game needs the same.
47. **Hits.** A swing is swept as an arc, not as segments: each step asks which bodies' angles
    the blade passed since the last step, so a swing of 3 steps hits what one of 12 does (a test
    says so), and each swing keeps whom it struck.
48. **Animations.** Moves are data both sides read. The server sweeps from the numbers, each
    client draws the same numbers from the swing's `Moment`, so no animation event times a hit.
50. **Many NPCs.** 80 fighters are columns of an `entity struct` on the server, no Instance; each
    client draws its own bodies with one `workspace.BulkMoveTo` a frame.
60. **State machines.** A fighter's stance says which moves it allows. It caught three mistakes
    while the game was written: a muster that went straight to a fight, a dodge out of a block and
    a dodge out of a recovery, each a stop with its line in a test.
13. **Sending less.** Each bot's place and facing is 9 bytes, packed by Rivet, sent 20 times a
    second unreliably (`@latest`); 80 bots are 730 bytes a send, under Roblox's 997.

## Measured

On real Roblox 0.751, a battle of 80 bots, at -O1, timed with `os.clock` around the step for 90
seconds, 15 December 2026:

| What | Measured |
|---|---|
| The server's step, all 80 fighting | 0.8 ms mean, 2.0 ms the worst of each 10 seconds, of a 16.7 ms frame |
| Falls | about 1.1 a second a side: a battle of 200 reinforcements takes about three minutes |
| Bytes each player gets | about 15 KB a second: 730 bytes of places 20 times a second, and 60 to 130 stance changes and blows a second (counted on Roblox) at about 20 bytes each |
| Each client's drawing, 80 bots | 4.0 to 4.4 ms a frame in the owner's Studio playtest, the slow warning's count. The same work on a Roblox server, 1.11 ms; after drawing bots past 70 studs every second frame and past 150 every fourth, and sizing an arm only when it changes, 0.48 ms |
| A client hearing 80 bots at once | 5.3 ms in the owner's playtest, making 80 bodies in one go (4.7 ms on a server). Now 6 bodies a frame at most, and the bodies of bots that left dress the next ones |
| `rivet check` | 50 ms |
| `rivet place` | 0.2 s |
| The editor (`rivet lsp`, battle.rivet) | 26 ms from an edit to its errors, 23 ms to completions, under 1 ms to hover and go to definition |

## What Rivet changed for it

- **A top-level `let` of a list or struct is on both sides** while no code changes it, as a
  number is. Every weapon's moves are written once, read by the server's sweep and the client's
  drawing ([the decision](../../decisions/2026-12-15-1600-shared-tables.md)).
- **A field's bounds are kept per struct.** A bot's facing, `math.round(...) % 256`, is one byte on
  the wire; before, a field of the same name set on an entity made every struct's field of that
  name unknown, and it went as a varint.
- The stand-in player answers `GetNetworkPing()`, with 0.

## Left

- A short pause on the blade when a blow lands (feature 14). The sparks, sound and number are in.
- Players' own arms: a player's blade swings beside their character, whose arms stay as Roblox's
  walk leaves them. Bots' bodies are drawn whole.

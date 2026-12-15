# Game 23: Summit

King of the hill. A hill of three tiers rises from a moat, and a glowing crown sits on its top.
Stand in the crown alone and you score a point a second; two or more in it and nobody scores. The
first to 30 points, or whoever leads after two minutes, holds the hill and wins coins. Lava strips
burn while you stand in them, springs at the hill's foot throw you up toward the top, and a pool
heals you while you stand in it. Shove whoever is just in front of you off the hill, or sling a
pebble at the first player in your line.

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Shove | F | X | The Shove button |
| Sling a pebble | Left mouse button | R2 | The Sling button |

About 770 lines of Rivet with its tests, in eight files. Nothing in it uses `Touched`. Every area
asks Rivet who is in it: the crown each second, the lava, springs and pool when a player comes in,
for as long as they stay. The sling and the shove ask `rivet.hits`.

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The numbers, who holds the summit, where a round starts, how a spring throws; three tests |
| [look.rivet](look.rivet) | Colours |
| [hill.rivet](hill.rivet) | The hill, its crown, lava, springs and pool; two tests with players |
| [champion.rivet](champion.rivet) | Wins, the best round and coins, saved and on the leaderboard |
| [round.rivet](round.rivet) | A round: points for the crown, the goal, the winner; three tests, two with players |
| [moves.rivet](moves.rivet) | Shove and sling; two tests with players |
| [screen.rivet](screen.rivet) | The round, the summit, your wins and coins, the board |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/summit            # all ten, five with players on the stand-in server
cargo run -- test ../examples/summit --roblox   # and on a real server, where both must agree
cargo run -- place ../examples/summit           # build/place.rbxl: open it in Studio and press Play
```

The pains it removes (plan.md):

47. **Hits and areas: `Touched` misfires, raycasts need filter lists by hand, and hitboxes and
    zones come from libraries.** `on part.entered |player, stay|` runs once when a player's body
    comes into a part, and `stay` ends when they step out, die or leave, or the part goes.
    `part.players` is who is in it now. Rivet works both out each frame from where the bodies and
    parts are, never from `Touched`. `rivet.hits` gives `ray(from, to, except: [body])`, which
    names the player it hit, `players_near(at, reach, except: [player])` and `player_of(part)`.

```rivet
on lava.entered |player, stay| {
    let body = player.Character ?? return

    on RunService.Heartbeat until stay |dt| {
        body.Humanoid.TakeDamage(lava.burn * dt)
    }
}

let hit = ray(from, from + aim * SLING_REACH, except: [body]) ?? return
```

45. **What belongs to one life or one round is reset by hand,** in part: a burn, a heal and a
    sparkle end with the stay, `until stay`, with no table of who is in.

28. and 29. **Testing game logic means playing in Studio; multiplayer bugs are hard to
    reproduce,** in part: areas and rays need no physics, so tests that move players into lava, the
    crown or a pebble's line run the same off Roblox and on a real server.

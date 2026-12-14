# Game 8: Beacons

Two sides, Red and Blue, each guard a glowing beacon at their end of a field. Between rounds everyone
waits in the lobby in the sky; ten seconds after someone is there, a round splits the players into
the two sides, the smaller side taking each newcomer, and sends them to their bases. Click to fire an
orb where you point: it hits hardest up close and half as hard at the end of its reach. Q dashes you
forward. An orb that hits an enemy hurts them, and a takedown gives your side a point and you 5 coins.
Break the other beacon, or have more of yours left when the 150 seconds run out, to win 40 coins; a
draw gives 20 and a loss 10. Coins buy a better blaster in the shop (B): more damage, faster shots.
Coins, the blaster, wins and kills are saved. About 1,000 lines of Rivet, in eight files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The rules on plain values, and the nine tests that check them |
| [look.rivet](look.rivet) | Colors, and `flash` |
| [fighter.rivet](fighter.rivet) | The saved `Fighter`, and the shop's `buy` |
| [arena.rivet](arena.rivet) | The field, the bases and beacons, the lobby, Roblox's teams, and who is on which side |
| [orbs.rivet](orbs.rivet) | `fire` and `dash`, checked on the server, and each step's orbs |
| [round.rivet](round.rivet) | The round: lobby, countdown, the fight, the result |
| [screen.rivet](screen.rivet) | Each player's screen |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/beacons      # the nine tests, off Roblox, in about 0.1 s
cargo run -- place ../examples/beacons     # build/place.rbxl: open it in Studio and press Play
python3 ../tests/roblox/run.py beacons     # two test players play a round on real Roblox
```

Saving needs a published place with Studio access to API services on; in an unpublished place the
game says so in the output and plays without saving. A round needs two players to have an enemy to
hit; alone, you can still break the other beacon.

The pains it removes (plan.md):

35, 28, 31. **No test command; testing means opening Studio; no runtime off Roblox.** The rules are
    tested in Rivet, beside the code, and `rivet test` runs them on Luau's own runtime, each in a fresh
    copy of the game, with no place open. `cargo test` runs them at every optimization level, so CI
    checks them on every pull request. A test that reaches the arena or a player is a compile error
    that names the path, so the rules stay in plain functions.

```text
$ rivet test examples/beacons
ok    a newcomer joins the smaller side
ok    each side's other is the enemy
ok    an orb hits hardest up close and half as hard at its reach
...
9 tests: 9 passed, 0 failed
```

It also uses: 24 and 25 (eight files, ordered by their `use`s), 40 (the screen follows the round,
the beacons and the fighter), 11 and 16 (`fire(player, at: Vector3)`, `dash`, `buy` check every
value, with `@limit` on each), 17 and 18 (the round is one `await`ed function; the step's handler goes
with the fight's folder), 21 (the fighter is saved with a session lock), and 4 (`Side?` for a draw).

Checked on real Roblox, 2026-12-14, through `tests/roblox/run.py beacons`: two test players join and
load, the shop refuses blaster 2 at 0 coins, takes four buys at once at 1000 and drops the rest by
`@limit`, then sells up to blaster 8 and no further, no orb flies before the round, the round counts down and splits Ava to Red
and Bo to Blue (Roblox's teams too) at their bases, a dash moves Ava 22 studs and charges, orbs take Bo
down in three hits for Red's point and Ava's 5 coins, orbs break the Blue beacon and its sign follows,
Red wins and is paid and saved, Bo gets 10, the orbs go and no new ones fly, and both go back to the
lobby. Then the client's screen follows the round's clock, both beacons and kills, the side, the
fighter, the shop and the dash: 47 checks, all passed, in two runs. The place itself ran 30 s with
no error. The first run found a bug: after a beacon fell,
players could still fire for the 8 seconds before the lobby, and those orbs hung in the air, since the
step had stopped; the fight now ends every side at once (`stand_down`).

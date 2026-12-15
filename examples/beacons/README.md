# Beacons: the whole game

Game 8, grown into a round-based team game (plan step 7). Two sides, Red and Blue, each guard a
beacon at their end of a field, and two relays in front of it: while a relay stands, its beacon takes
half. Between matches everyone waits in the lobby in the sky and picks a side, or none; the pick
holds unless that side already has more. Once everyone is ready the match starts in 3 seconds,
otherwise in 20. A match lasts four minutes. Break the other beacon, or have more of yours left at
the end, to win 40 coins; a draw gives 20 and a loss 10, and each takedown 5.

Four weapons, bought and raised to level 5 in the shop (B), held with 1 to 4, fired with a click:

| Weapon | Fires | Price |
|---|---|---|
| Blaster | steady orbs, good at any range | free |
| Scatter | six pellets at once, deadly up close | 60 |
| Lance | a fast bolt that goes through everyone in its way | 120 |
| Mortar | a shell that falls where you aim, with a blast, and hits beacons half again as hard | 200 |

Four abilities, one at a time on Q: Dash (a quick jump), Shield (a bubble that stops enemy shots for
4 s), Mend (heals you and your side near you) and Turret (fires at the nearest enemy for 12 s, until
it is broken). Cover stops shots; shells arc over it. Tab shows the board: takedowns, falls, damage to
players and to beacons. The end of a match shows the winner, the best player and everyone's part.
250 coins can be bought with Robux, and each purchase is given exactly once. Coins, weapons and
their levels, abilities, wins, losses, takedowns and falls are saved.

About 2,630 lines of Rivet, in eleven files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | Sides, weapons, abilities, damage, blasts, pellets, shells, cover, prices, picking sides, winning, and the 17 tests |
| [look.rivet](look.rivet) | Colors and sizes |
| [fighter.rivet](fighter.rivet) | The saved `Fighter`, whose wins and kills are on the leaderboard, the shop's remotes, and the coin pack bought with Robux |
| [arena.rivet](arena.rivet) | Each player's part in a match, the player struct `Soldier`; the field, the tag structs `Beacon`, `Relay` and `Turret`, the bases, Roblox's teams, and the lobby |
| [combat.rivet](combat.rivet) | Hurting players, takedowns, each side's count of them, the kill feed and shields |
| [shots.rivet](shots.rivet) | Every shot in flight on the server, what it hits, and each client's copy of them |
| [weapons.rivet](weapons.rivet) | Firing, the four abilities, and the turret |
| [round.rivet](round.rivet) | The lobby's picks and ready, the match, the board and the results, the last three `synced var`s |
| [screen.rivet](screen.rivet) | Each player's screen: the clock and beacons, health, what you hold, the feed, the lobby, the board, the results |
| [shop.rivet](shop.rivet) | The shop |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/beacons      # the 17 tests, off Roblox
cargo run -- place ../examples/beacons     # build/place.rbxl: open it in Studio and press Play
python3 ../tests/roblox/run.py beacons     # a whole match and a purchase on real Roblox
```

Saving needs a published place with Studio access to API services on. The coin pack is a
developer product of the test game, product 3746135600, made by `rivet products` from its
`@product` in fighter.rivet; products.lock keeps its id. For another game, run
`cargo run -- products ../examples/beacons <place id>` (or `rivet publish`, which does it first).

## The purchase

```rivet
@product("250 coins", robux: 25)
pub server remote fn coin_pack(player: Player, fighter: Fighter) {
    fighter.coins += PACK_COINS
    fighter.packs += 1
    tell(player, "Thank you! +{PACK_COINS} coins")
}
-- on a client, the shop's button:
coin_pack.buy()
```

By hand, the same takes a `ProcessReceipt` callback that finds the player, waits for their save to
load, checks the purchase isn't already recorded, gives it, records it, writes the save, and tells
Roblox `PurchaseGranted` only once the write went through ([Roblox's guide](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing), read 2026-12-14).
Rivet writes all of it, on its session-locked save, from the one function.

## Many projectiles

Every shot is the server's: a list of structs, moved and checked each frame, sent to every client
once a frame in two lists, the shots that left and the shots that landed. Each client moves its own
copy of each part, so no shot's part crosses the network. On real Roblox, twenty test players firing
every weapon for ten seconds sent about 500 shots, with up to 64 in flight at once; the server kept 60
frames a second, and no handler ran past 4 ms. The 50,000-enemy step's Luau is the same as game 11's,
byte for byte, so its speed is unchanged.

## Checked on real Roblox

2026-12-15, through `tests/roblox/run.py beacons`, in three parts, all passed, after the game moved onto Rivet's framework (plan step 13), and again once each player's pick, ready, side and charges reached their client as `Soldier.mine` instead of five remotes:

- **A whole match** (81 checks). Two test players load. The shop refuses the Scatter at 0 coins,
  sells it, the Mortar and two levels, a Turret and a Shield. A weapon not owned can't be held, and
  nobody fires in the lobby. Both pick Red and get ready: the countdown drops to 3, Ava joins Red, and
  Bo joins Blue, since Red was ahead. Both join Roblox's teams and go to their bases. A Scatter shot
  sends six pellets, which hit Bo. Bo's shield stops every shot for 4 s. Ava's turret hits Bo, and
  Ava takes Bo down: Red's point, Ava's coins, the kill feed and the board. Shells break both Blue
  relays, then the Blue beacon. Red wins, Ava is the best player, wins and losses are paid and saved,
  and the shots and turrets go. Everyone goes back to the lobby. A test purchase of the coin pack is
  given, written to the save before Roblox hears, and given once however often Roblox asks. A product
  the game doesn't sell, or a player not on the server, waits. The client's screens follow the lobby,
  the match, the beacons' attributes, the fighter, the shop, the charge of weapon and ability, the
  feed, health, the board and the results.
- **A new server** (7 checks). Ava loads with her purchase, Roblox asks again for it and is told it
  was given, nothing is given twice, a new purchase is given, and the save holds both.
- **Many projectiles** (5 checks), as above.

It uses, as one game, what games 1 to 11 built one by one, and adds the last piece of pain 21 a shop
needs: a purchase saved at the moment it is made, exactly once.

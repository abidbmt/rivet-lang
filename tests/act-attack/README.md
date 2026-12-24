# Trying to break `rivet.act`

[act-at-once/](../act-at-once/README.md) tests what the library must do. Here is what tries to make it go wrong.

| | |
|---|---|
| `games/` | Random small games on random networks: `game.rivet` has the step, `net.rivet` the network and its machines, `hunt.rivet` plays, judges and cuts down |
| `hunt.py` | Plays new ones, side by side |
| `short/` | A short game for each fault that was found and repaired |

```sh
python3 tests/act-attack/hunt.py                              # a minute of new games
python3 tests/act-attack/hunt.py --seconds 3600 --keep /tmp/found
python3 tests/act-attack/hunt.py --seed 7010                  # one game again, cut down
```

`cargo test --test act_at_once` runs `short/` and the first 60 random games.

## What a random game has

- One to three players at 10 to 360 frames a second, foes and cars. They dash, shoot, drive, get in and out, are stunned, turn into cars, die and come back.
- 20 to 300 ms there and back and up to 100 ms more by chance. Up to 30% of what may be lost is lost, and up to 10% comes twice.
- Second-long silences, and machines, the server's too, that stand still for as long.

After the last of it nothing more is lost. A second later, and twice there and back, this must be so:

- Her own things are what the server has, and don't go back any more.
- Others are drawn where the server had them at the step the screen shows. Cars may be a tenth of a second off.
- No thing is there that the server doesn't have, and none is missing.
- Each event of others was heard once, and each of her own once. No press did two acts.
- Nothing grows.

## When it finds something

1. Run the seed again: `--seed` cuts it down to what it takes.
2. Repair the library, with a short game in `short/` that fails without the repair.
3. A mistake in `../act-at-once/library_mistakes.py` that undoes the repair shows that the short game finds it.

`KNOWN` in `games/main.rivet` names the kinds of faults that are left out while they are open. `--all` leaves nothing out.

What it can't see: anything of real Roblox, whose network may do what this one doesn't, and what a game draws with what the library tells it.

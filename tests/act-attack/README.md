# Trying to break `rivet.act`

[act-at-once/](../act-at-once/README.md) tests what the library must do. Here is what tries to make it go wrong.

| | |
|---|---|
| `games/` | Random small games on random networks: `game.rivet` has the step, `net.rivet` the network and its machines, `hunt.rivet` plays, judges and cuts down |
| `hunt.py` | Plays new ones, side by side |
| `values/` | Random values of every kind, sent as what changed since a random earlier step: each must arrive as it does whole |
| `short/` | A short game for each fault that was found and repaired |
| `waits/` | A player's things wait on the server for the hands that a stopped line held up. What that must leave alone: whom they hit, what they throw, who shoots at them, what is handed over, a replay, a machine or a server that is only slow |
| `lies/` | A player whose machine lies: what each lie gains, and what it costs the server (that on Roblox alone: `rivet test tests/act-attack/lies --verbose --roblox`) |

```sh
python3 tests/act-attack/hunt.py                              # a minute of new games
python3 tests/act-attack/hunt.py --seconds 3600 --keep /tmp/found
python3 tests/act-attack/hunt.py --seed 7010                  # one game again, cut down
```

`cargo test --test act_at_once` runs `short/`, `waits/`, `lies/`, `values/` and the first 60 random games. Each night `.github/workflows/act.yml` plays new ones for fifty minutes.

## What a random game has

- One to three players at 10 to 360 frames a second, foes and cars. They dash, shoot, drive, get in and out, are stunned, turn into cars, die and come back. In one game of three every screen runs the cars (`.Together`), and they push each other.
- In one game of three things go from hand to hand (`arena.lead`): to another player or to nobody, between two steps or in the middle of one, and there and back at once.
- 20 to 400 ms there and back and up to 100 ms more by chance. Up to 15% of what may be lost is lost, and up to 10% comes twice.
- Players leave and come back, as Roblox has it: with the same `UserId` and another `Player`. What they led is gone, or stays and is given back to them a little later, or stays and they are somebody new beside it.
- In every second batch of 40 the server's messages hold 60 bytes and not 940, so a step's news takes several of them, as on a full server.
- In three games of five the server goes along with a screen that is 18, 5 or 1 steps behind, and no further (`oldest`). In one of four a player's things wait for nobody, and in another for 6 steps at most (`waits`).
- Second-long silences, and machines, the server's too, that stand still for as long. The server does once in two seconds at most, on no network that loses more than 10%, and none gets worse just after.

After the last of it nothing more is lost. A second and twice the way there and back later, this must be so:

- Her own things are what the server has, and don't go back any more.
- Others are drawn where the server had them at the step the screen shows. Cars may be a tenth of a second off, and for a second after the server stood still as far ahead as it did.
- No thing is there that the server doesn't have, and none is missing.
- Each event of others was heard once, and each of her own once. No press did two acts.
- In every second game: what her screen told and the server never did was taken back (`screen.undone`), and nothing else is gone.
- No step of hers stopped with an error, at any time.
- Nothing grows.

## When it finds something

1. Run the seed again: `--seed` cuts it down to what it takes.
2. Repair the library, with a short game in `short/` that fails without the repair.
3. A mistake in `../act-at-once/library_mistakes.py` that undoes the repair shows that the short game finds it. Each night `.github/workflows/planted.yml` plants them all, and fails with the ones that no test sees any more.

`KNOWN` in `games/main.rivet` names the kinds of faults that are left out while they are open. `--all` leaves nothing out.

What it can't see: anything of real Roblox, whose network may do what this one doesn't, and what a game draws with what the library tells it.

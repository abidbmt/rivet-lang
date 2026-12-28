# Game 11: Quarry

An open quarry in the afternoon sun. Click a rock to strike it: the label over it counts the strikes
left, and the strike that breaks it puts its ore in your bag. Six ores, from Stone to Crystal, each
tougher and worth more than the last. Sell your bag at a cart. Coins buy better picks (40, 120, 360,
1080), which strike harder and carry more. Two gates lead deeper, to the Deep (Iron, Silver, Gold) and
the Heart (Gold, Crystal), where the cart pays half again. A gate opens for everyone once the server's
players have paid its toll together, 25 coins a click: 300 for the Iron Gate, 1500 for the Crystal Gate.
A broken rock grows back after 12 seconds, as a fresh rock of its zone. Your coins, pick, bag and the
ore you have mined are saved, and the ore names your title, from Digger to Deepwright. About 600 lines
of Rivet, in seven files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The ores, picks, bags, zones, carts, tolls and titles, and the five tests |
| [look.rivet](look.rivet) | Colors |
| [quarry.rivet](quarry.rivet) | The tag structs `Rock`, `Gate` and `Cart`, the pit, cliffs, gates, rocks and carts, and regrowing |
| [miner.rivet](miner.rivet) | The saved `Miner` with its leaderboard columns, and buying a pick |
| [digging.rivet](digging.rivet) | Striking, paying and selling, from one press the server hears, and the news of an opened gate |
| [screen.rivet](screen.rivet) | Each player's screen, and the labels over rocks, gates and carts |
| [rivet.toml](rivet.toml) | `[place] authority = "server"`: the game runs under Roblox's Server Authority |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/quarry     # the five tests, off Roblox
cargo run -- place ../examples/quarry    # build/place.rbxl: open it in Studio and press Play
cargo run -- fmt --check ../examples/quarry
python3 ../tests/roblox/run.py quarry    # two test players mine on real Roblox
```

Saving needs a published place with Studio access to API services on.

The pains it removes ([pains.md](../../pains.md)):

26. **Attributes and tags are strings with no types.** A `tag struct` names the tag and the attributes
    once. Its fields read and write like a struct's, and each has a type and a default; a misspelled
    field, a wrong type, or a client changing one, is a compile error. Parts tagged `Rock` by hand in
    Studio are rocks too. A rock holds the gate in front of it as an Instance, so nothing matches
    rocks to gates by a number.

```rivet
pub tag struct Rock: BasePart {
    ore: Ore = .Stone
    hits: int = 3
    zone: int = 1
    behind: Gate?      -- an Instance: nil once it is gone
}
Rock.add(part, ore: ore, hits: toughness(ore), zone: zone, behind: iron)
rock.hits = math.max(0, rock.hits - power(miner.pick))   -- an attribute, seen by every client
on Rock.added |rock| { paint(rock) }
if let rock = aim.part as? Rock { strike(rock) }         -- the class and the tag, checked
if let gate = shut_by(rock) { tell(player, "That rock is past the {gate.label}") }
TextLabel(Text: rock_text(rock))                         -- follows the attributes as they change
```

29. **Multiplayer bugs are hard to reproduce.** A stop on the server names the press or remote, who
    sent it and its values, and lists the last twelve calls the server heard, so the play that broke
    it can be played again:

```text
digging.rivet:8: the body is gone
  at digging.rivet:8, in near
  at digging.rivet:20, in strike
  at digging.rivet:108
  in the `on` at digging.rivet:104, sent by Cy (9943): Pick.swing.Pressed(at: Vector3(-35, 2, 31), part: Workspace.Quarry.Rock)
  the last calls the server heard, oldest first:
    Ava (9941): Pick.swing.Pressed(at: Vector3(30, 3, 100), part: Workspace.Quarry.Cart), 1.6 s before
    Ava (9941): buy_pick(), 0.6 s before
    Cy (9943): Pick.swing.Pressed(at: Vector3(-35, 2, 31), part: Workspace.Quarry.Rock), 0.0 s before
```

39. **Slow code is invisible until you profile it.** A handler, timer, `spawn` or remote that can't
    wait is timed. A run past 4 ms warns, and each shows in the MicroProfiler under its own name:

```text
slow: the remote `crunch` ran 17.6 ms in one go (a frame has 16.7 ms)
```

27, in part. `@was(old)` reads a renamed field of a tag struct from its old attribute, and every
attribute and tag name is checked by the compiler, so renaming one is one change.

It also uses: 21 (the miner is saved), 40 (the screen and the labels over parts follow), 11 and 16
(the pick's press and `buy_pick` check every value, with `@limit`), 28, 31 and 35 (the rules'
tests run off Roblox).

Checked on real Roblox, 2026-12-15, through `tests/roblox/run.py quarry`: the quarry is built with 28
rocks, each holding an ore of its zone as attributes and painted by `on Rock.added`, and each past a
gate holding that gate; a part tagged by hand is a rock; attributes of the wrong type read as the defaults; two test players load; strikes from
afar or past a closed gate are turned away; of two strikes at a rock's last, the first breaks it and
takes the ore; two players' coins open a gate together, nobody pays past its toll, and everyone hears
who opened it; the deep cart pays half again; a full bag mines no more; a pick is bought; a stop in a
press's handler names who pressed, at what, and the calls before; the client's screen and the labels over
rocks, gates and carts follow the attributes, and a rock's label names the gate it holds; once the
Crystal Gate is destroyed, the server and the client read the rocks' gate as nil and they can be mined;
a broken rock grows back after 12 s; and leaving saves: 45 checks, all passed. `tests/roblox/run.py threads` checks a slow remote's warning.

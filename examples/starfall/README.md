# Game 12: Starfall

A meadow at night, ringed by trees, with a glowing well in the middle. Stars fall from the sky, one
every two seconds at first and faster as the night goes on. A star that lands breaks into a ring of
motes of stardust, more for a bigger star, which bounce and come to rest on the grass. Walk near a
mote and it flies to you: that is dust in your hands. Stand at the well to pour it in and bank it.
A star that lands beside you knocks a third of your dust loose and throws you clear; the dust flies
off, and you can catch it again. A mote nobody gathers dims after 22 seconds and goes out at 30.
Every hundred seconds comes a star shower: twenty seconds of four times as many stars. Your banked
dust and your best single pour are saved, and the dust banked names your title, from Stargazer to
Keeper of the Sky. About 700 lines of Rivet, in eight files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The numbers, showers, bursts, bounces, knocks, spots and titles, and the eight tests |
| [look.rivet](look.rivet) | Colors |
| [sounds.rivet](sounds.rivet) | The sounds, and what a landing, a gather and a pour show |
| [meadow.rivet](meadow.rivet) | The night, the grass, the edge, the well and its pool, and the trees |
| [sky.rivet](sky.rivet) | The entity structs `Star` and `Mote`, falling, landing, bouncing, gathering, and two tests |
| [gatherer.rivet](gatherer.rivet) | The saved `Gatherer` with its leaderboard columns, gathering, banking and knocks |
| [screen.rivet](screen.rivet) | Each player's screen, and the shower's banner |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/starfall     # the ten tests, off Roblox
cargo run -- place ../examples/starfall    # build/place.rbxl: open it in Studio and press Play
cargo run -- fmt --check ../examples/starfall
python3 ../tests/roblox/run.py starfall    # two test players gather on real Roblox
```

Saving needs a published place with Studio access to API services on.

The pains it removes (plan.md):

36. **Fast code means awkward rewrites.** The fast layout, one list per field, is what an
    `entity struct` is, so the game reads like code with a table per mote. A function given a mote
    takes its slot beside it, from the loop:

```rivet
pub entity struct Mote {
    at: Vector3
    speed: Vector3
    age: number = 0
    resting: bool = false
    part: Part? = nil
}
Mote.add(at: at, speed: speed, part: part)
for mote in Mote {
    mote.age += dt
    if mote.age > MOTE_LIFE {
        mote.part?.Destroy()
        Mote.remove(mote)
        continue
    }
    drift(mote, dt)
}
```

```luau
-- what Rivet writes for the loop and for `drift`, at -O1
for _19 = 1, Mote[1] do
	local mote = _18[_19]
	if mote then
		Mote_age[_19] += dt
		...
		drift(mote, dt, _19)
local function drift(mote, dt, mote_slot)
	if not mote_slot then ... end    -- found once, when a caller didn't give it
	if Mote_resting[mote_slot or rivet_slot(Mote, mote)] then
	...
	local at = Mote_at[mote_slot] + speed * dt
```

38. **Many small tables mean collector pauses.** 50,000 motes are a few columns, and a removed mote's
    slot is used by the next one, so a frame of motes coming and going makes no new tables. On the
    50,000-mote step ([bench/mote-step](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/bench/mote-step/README.md)) Rivet's slowest steps are
    about the hand-written bar's, and a table per mote's are half again longer.

A mote's handle is checked: reading one removed stops, naming the line, and a handle is never given
twice, so an old one never reads a new mote. Moved after `Mote.remove(mote)`, the `Destroy` line
would stop with:

```text
sky.rivet:183: this Mote was removed
```

It also uses: 21 (the gatherer is saved), 40 (the screen and the leaderboard follow the dust), 28,
31 and 35 (the rules' tests run off Roblox, the entity tests too).

Checked on real Roblox, 2026-12-14, through `tests/roblox/run.py starfall`: the meadow is built with
its well, pool and 14 trees; it is night; two test players load with no dust; the leaderboard shows
dust banked and in hand; stars fall and move each step; a landing star breaks into motes, which come
to rest on the grass; walking onto a mote gathers it; one within 11 studs flies to its player; dust
poured into the well is banked, the gatherer hears so and the leaderboard shows it; a star landing
beside a gatherer knocks a third of the dust loose, which flies off before they can catch it, and
throws them clear on their own client; a mote nobody gathers goes out after 30 seconds; and leaving
saves: 22 checks, all passed.

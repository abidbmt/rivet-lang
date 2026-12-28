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
| [sky.rivet](sky.rivet) | `Star` and `Mote`, falling, landing, bouncing, gathering, and a test |
| [gatherer.rivet](gatherer.rivet) | The saved `Gatherer` with its leaderboard columns, gathering, banking and knocks |
| [screen.rivet](screen.rivet) | Each player's screen, and the shower's banner |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/starfall     # the nine tests, off Roblox
cargo run -- place ../examples/starfall    # build/place.rbxl: open it in Studio and press Play
cargo run -- fmt --check ../examples/starfall
python3 ../tests/roblox/run.py starfall    # two test players gather on real Roblox
```

Saving needs a published place with Studio access to API services on.

The pains it removes ([pains.md](../../pains.md)):

36. **Fast code means awkward rewrites.** Stars and motes are plain structs in plain lists. The build
    makes each an array and writes `retain` into the loop, so nothing is written for speed:

```rivet
pub struct Mote {
    at: Vector3
    speed: Vector3
    age: number = 0
    resting: bool = false
    part: Part? = nil
}

let motes: [Mote] = []

motes.push(Mote(at: at, speed: speed, part: part))

motes.retain(|mote| {
    mote.age += dt

    if mote.age > MOTE_LIFE {
        mote.part?.Destroy()
        return false
    }

    drift(mote, dt)
    true
})
```

```luau
-- what Rivet writes for the push and the fields, at -O1
table.insert(motes, {at, speed, 0, false, part})
...
local mote_age: number = mote[3] + dt
mote[3] = mote_age
```

38. **Many small tables mean collector pauses.** A mote is one small array, let go of when it goes
    out. A thousand coming and going a second cost 0.07 ms a step on Roblox's servers.

It also uses: 21 (the gatherer is saved), 40 (the screen and the leaderboard follow the dust), 28,
31 and 35 (the tests run off Roblox).

Checked on real Roblox, 2026-12-14, through `tests/roblox/run.py starfall`: the meadow is built with
its well, pool and 14 trees; it is night; two test players load with no dust; the leaderboard shows
dust banked and in hand; stars fall and move each step; a landing star breaks into motes, which come
to rest on the grass; walking onto a mote gathers it; one within 11 studs flies to its player; dust
poured into the well is banked, the gatherer hears so and the leaderboard shows it; a star landing
beside a gatherer knocks a third of the dust loose, which flies off before they can catch it, and
throws them clear on their own client; a mote nobody gathers goes out after 30 seconds; and leaving
saves: 22 checks, all passed.

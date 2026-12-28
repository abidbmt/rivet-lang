# Game 20: Timber

A clearing in the woods, a ring of trees around it and a mill in the middle. Press Play, walk up to
a tree and swing your axe: a small tree falls in three swings, a tall one in five. It creaks, crashes
and lies as a log. Lift the log onto your shoulder and walk it to the mill, slowly, with a heavy
walk; put it down there and it is sawn: 1 point for a small log, 4 for a middling one, 9 for a tall
one. Put it down anywhere else and it lies there. A round is two minutes; whoever sawed the most
wins it, and the woods grow back for the next.

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Chop | Left click | Right trigger | The Chop button |
| Lift or put down a log | E | X | The Lift button |

About 840 lines of Rivet, in eight files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | Reach, swings, points, the round, and three tests off Roblox |
| [look.rivet](look.rivet) | Colours |
| [assets.rivet](assets.rivet) | Every animation and sound, `asset struct`s |
| [sounds.rivet](sounds.rivet) | How far each noise in the woods carries, and the chips and dust with it |
| [forest.rivet](forest.rivet) | The clearing, the mill, the trees and logs as `tag struct`s, and how a tree falls |
| [round.rivet](round.rivet) | The controls, chopping, lifting, the mill, the round and the board; four tests with players |
| [screen.rivet](screen.rivet) | Each player's screen, the swings left on a tree, what a new woodcutter is told, and the forest's birds |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/timber            # all seven, the four with players on the stand-in server
cargo run -- test ../examples/timber --roblox   # and on a real server, where both must agree
cargo run -- place ../examples/timber           # build/place.rbxl: open it in Studio and press Play
python3 ../tests/roblox/run.py timber           # a real R15 character chops, lifts and saws: 41 checks
```

The pains it removes ([pains.md](../../pains.md)):

48. **Animations and sounds are loaded, layered and stopped by hand.** Each is named once, with its
    options, and played by name. `Axe.of(body).chop` loads the chop on that body's Animator once and
    gives the same track after. A sound of the woods is a `Recording`, heard from where it happens,
    with how far it carries said once.

```rivet
pub asset struct Axe {
    @id(522635514, priority: .Action)
    chop: Animation

    @id(9120972444)
    swish: Sound
}

client let SWISH = Recording(file: Axe.swish, loud: 0.6, carries: 17)

Axe.of(body).chop.Play()
play(SWISH, at)
```

42. **Changing Roblox's character scripts means forking them,** the part game 19 left open: a
    heavier walk. `Heavy.animate(body) until carrying` swaps the walk, run and idle in the
    character's own Animate script and puts its own back when `carrying` ends. Roblox's Animate is
    not forked, and it switches at the next step.

```rivet
pub asset struct Heavy: Moves {
    @id(616168032)
    walk: Animation

    @id(616163682)
    run: Animation

    @id(616158929)
    idle: Animation
}

Heavy.animate(body) until carrying
```

49. **Asset ids are numbers in strings,** for sounds and animations: an id is a number, and a
    string written `"rbxassetid://..."` is an error that shows the number. Images and meshes are
    still strings.

```text
assets.rivet:33:9: error[asset]: an asset id is written as its number
  33 |     @id("rbxassetid://9120811299")
     |         ^^^^^^^^^^^^^^^^^^^^^^^^^
    help: `@id(9120811299)`
```

45. **What belongs to one life is reset by hand,** in part: the hold, the heavy walk and the slow
    speed end together, with the log or the woodcutter's life, through one `Lifetime` within
    `player.life()`, so a woodcutter who dies drops the log at once, not at the next spawn.

On real Roblox (`tests/roblox/run.py timber`, 41 checks), Ava is an R15 character as Roblox makes
one. Her chop and hold load on her Animator and Roblox loads their lengths; every sound loads from
Roblox's library, and every screen is told of each noise; her Animate script holds the heavy walk,
run and idle while she carries, and her own, both idles included, after.

The sounds are from Roblox's own library (ProSoundEffects and Roblox), which every game may use;
the chop and hold are Roblox's tool animations, and the heavy moves its zombie pack.

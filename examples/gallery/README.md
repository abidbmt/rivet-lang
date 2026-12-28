# Game 25: Gallery

A night heist. Three guards walk their rounds through a gallery of six gems, each with a lantern.
Grab a gem and bring it to the fence on the terrace outside, and the fence pays for it; the gem
comes back to its stand later. A guard who hears you stops and listens, then searches where you
were. One who sees you runs after you, the alarm rings, and every guard walks faster while it
rings. Caught, you drop what you carry and are put out on the terrace. Sneak and the guards hear
nothing, and see you only close. A dropped gem goes back to its stand after a while, unless someone
takes it first.

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Grab a gem in reach | E | X | The Grab button |
| Sneak, while held | C | B | The Sneak button |

About 1,080 lines of Rivet with its tests, in eight files. Each guard, each gem and the alarm is a
state machine: its enum says where each case goes, and Rivet checks every move. The guards have no
Humanoid: the server moves them each frame.

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | The numbers, a guard's watch, a gem's hold and the alarm as state machines, the gems and the rounds; three tests |
| [look.rivet](look.rivet) | Colours |
| [hall.rivet](hall.rivet) | The gallery at night, its panels to hide behind, and the fence |
| [thieves.rivet](thieves.rivet) | Grab and Sneak, and the coins and gems a thief keeps, saved and on the leaderboard |
| [gems.rivet](gems.rivet) | The gems: grabbed, carried, dropped, sold and back on their stands; two tests with players |
| [guards.rivet](guards.rivet) | The guards: patrol, listen, chase and search; the alarm; three tests with players |
| [screen.rivet](screen.rivet) | The alarm, what you carry, your coins |
| [sounds.rivet](sounds.rivet) | The sounds, and where each is heard |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/gallery            # all eight, five with players on the stand-in server
cargo run -- test ../examples/gallery --roblox   # and on a real server, where both must agree
cargo run -- place ../examples/gallery           # build/place.rbxl: open it in Studio and press Play
```

The pains it removes ([pains.md](../../pains.md)):

60. **State machines are written by hand, and nothing checks a move between states.** A case says
    where it goes, after `->`. Where Rivet knows the case, in a `match` arm, after a set, or in a
    block tied to the case, a wrong move is an error before the game runs, and a right one costs
    nothing; elsewhere it is checked as it happens, and a wrong one stops at its line.

```rivet
pub enum Watch {
    Patrol(stop: int) -> Patrol | Listen | Chase
    Listen(at: Vector3) -> Search | Chase
    Chase(thief: Player) -> Search | Patrol
    Search(at: Vector3) -> Chase | Patrol
}
```

45. **What belongs to one life or one round is reset by hand when it ends,** in part: what belongs
    to one state is tied to it. `after(DROPPED_FOR) until gem.hold` ends when the gem moves, so a
    gem taken and dropped again starts its time again, with no count to check.

```rivet
gem.hold = .Dropped(at)

after(DROPPED_FOR) until gem.hold {
    gem.hold = .Stand
    gem.part.CFrame = on_stand(gem.kind)
    tally()
}
```

50. **NPCs: Humanoids are slow and odd in numbers,** in part: no guard has one. A guard is two
    anchored parts the server walks along its round each frame, and `rivet.hits`' `ray` says
    whether a thief is in its sight.

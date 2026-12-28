# Game 19: Fireflies

A meadow at night: grass, a dozen trees, a few stones, and fireflies drifting over it, amber, green
and blue. Press Play and swing your net at one within 9 studs to catch it: 1 point, or 2 when it
glows the colour of your jar. Change your jar whenever you like. A round is 90 seconds; whoever
caught the most wins it, and after 8 seconds the next begins. Open the scores whenever you like.

Every control works on every device, written once:

| What | Keyboard and mouse | Gamepad | Touch |
|---|---|---|---|
| Swing the net | Left click | Right trigger | The Swing button |
| Next jar | Q | Y | The Jar button |
| Scores | B | X | The Scores button |

The touch buttons show only on a phone or tablet, and the key hints only off one. Each hint is
Roblox's own picture of the key or button for the device in hand, so a gamepad shows its trigger and
a keyboard its key, and it changes the moment the player picks up the other. The screen is smaller
on a phone and bigger on a TV. About 620 lines of Rivet, in seven files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | Reach, the round, jars, points, the clock, and three tests off Roblox |
| [look.rivet](look.rivet) | Colours |
| [meadow.rivet](meadow.rivet) | The meadow, its trees and stones |
| [flies.rivet](flies.rivet) | The fireflies: where they come, how they drift, which one a net catches |
| [round.rivet](round.rivet) | The controls, an `input struct`; the round and the board, `synced var`s; four tests that press every control on every device |
| [screen.rivet](screen.rivet) | Each player's screen, its hints, the scores, and its own control, a `client input struct` |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/fireflies     # all seven, the four with players on the stand-in server
cargo run -- place ../examples/fireflies    # build/place.rbxl: open it in Studio and press Play
python3 ../tests/roblox/run.py fireflies    # on real Roblox: the controls pressed through Roblox's input actions
```

In Studio, the Device Emulator tries a phone, a tablet and a console: the touch buttons, the hints
and the screen's size follow each.

The pains it removes ([pains.md](../../pains.md)):

41. **Input and screens are fitted to each device by hand.** The controls are one declaration.
    Rivet makes Roblox's input actions from it on each client, the touch buttons for a phone, and
    sends each press to the server, which checks it. Leaving out a device is a compile error:

```rivet
pub input struct Net {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool

    @keys(.Q, .ButtonY, touch: "Jar")
    jar: bool
}

on Net.swing.Pressed |player| {
    ...
}
```

```text
round.rivet:10:5: error: `jar` has no gamepad button, so a player with a gamepad or on a console can't use it
  10 |     jar: bool
     |     ^^^
    help: give it one too, such as `.ButtonX`
```

A screen follows the device: `UserInputService.PreferredInput` and
`GuiService.ViewportDisplaySize` set what reads them again when they change, as a `var` does.

```rivet
client fn scale() -> number {
    match GuiService.ViewportDisplaySize {
        Small => 0.8
        Large => 1.6
        _ => 1
    }
}
```

By hand, each game wrote `UserInputService.InputBegan` for the keyboard, again for the gamepad,
a `TextButton` for touch, a `RemoteEvent` and its checks, and a hint for each device; Cinder,
game 18, did the first and the third and never the gamepad.

42. **Changing Roblox's controls means forking them,** in part: the controls add to Roblox's,
    never replace them. Walking, jumping and the camera stay Roblox's own scripts, with their fixes,
    and the touch buttons sit above Roblox's jump button.

Tests press each control as each device does, on the stand-in server, with no client:

```rivet
test("a swing catches the nearest firefly, with a mouse, a gamepad and a finger") {
    let ana = await join("Ana", at: Vector3(200, 3, 0))
    let_fly(.Amber, Vector3(203, 4, 0))
    press(ana, .MouseLeftButton)
    expect(caught_by("Ana") == 2)
    let_fly(.Green, Vector3(198, 3, 2))
    press(ana, .ButtonR2)
    expect(caught_by("Ana") == 3)
    let_fly(.Blue, Vector3(200, 5, -3))
    press(ana, "Swing")
    expect(caught_by("Ana") == 4)
}
```

On real Roblox (`tests/roblox/run.py fireflies`, 30 checks), the client's code builds its input
actions, touch buttons and screen; a binding that a script fires stands in for the key, and Roblox
turns it into Pressed and StateChanged as it would a key. The client sends it, the server catches
the firefly, and the screen follows. What a cheat's client sends instead is dropped.

Left out: VR, whose controllers Roblox's input actions bind as a gamepad's, and actions that read
where a player points (Roblox's `ViewportPosition` actions). None of our games needs them yet.

It uses what earlier games built: the round and the board as `synced var`s (40), tests that play
players off Roblox (31), and Roblox's own children typed (19).

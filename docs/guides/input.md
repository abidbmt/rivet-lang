# Input

A player swings with a mouse click, a gamepad's right trigger, or a button on a phone's screen. In Luau that is three pieces of code, and the server learns of each through a remote you write. In Rivet it is one `input struct`.

```rivet
input struct Controls {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool

    @keys((.Q, .E), (.ButtonL1, .ButtonR1), touch: nil)
    turn: number

    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    lean: Vector2
}
```

Each field is an action, and its type says what kind:

| Type | Action | `@keys` names |
|---|---|---|
| `bool` | a button | one key or button: `.Space`, `.MouseLeftButton`, `.ButtonR2` |
| `number`, from -1 to 1 | two keys, or a trigger | two keys, -1 then +1: `(.Q, .E)` |
| `Vector2` | four keys, or a stick | up, left, down, right: `(.W, .A, .S, .D)`, or `.Thumbstick1` |
| `Aim` | a button whose press says where the player aims, [below](#aiming) | one key or button, as a `bool` |

Every action names a keyboard or mouse key, a gamepad button, and what its touch button says, `touch: "Swing"`, or `touch: nil` for none. Leaving one out is a compile error, so no game ships without gamepad controls by accident:

```rivet,fails
input struct Controls {
    @keys(.MouseLeftButton, touch: "Swing")
    swing: bool
}
```

```text
main.rivet:3:5: error[input]: `swing` has no gamepad button, so a player with a gamepad or on a console can't use it
  3 |     swing: bool
    |     ^^^^^
   help: give it one too, such as `.ButtonX`
```

A `Vector2` has no touch button: Roblox's own thumbstick moves on a phone.

## On the server

Each client sends the server what the game hears of each action, and no more. An action the server hears only pressed sends each press alone, one call with nothing in it; one it hears only released sends each release. One whose state it reads, whose `StateChanged` it hears, or both `Pressed` and `Released`, sends each change with its state. One the server never names sends nothing. The server checks what arrives: a `bool` that isn't one, a number outside -1 to 1, and more than 60 calls a second are dropped.

```rivet
on Controls.swing.Pressed |player| {
    print("{player.Name} swings, leaning {Controls.of(player).lean.X}")
}

on Controls.swing.Released |player| {
    print("{player.Name} lets go")
}

on Controls.turn.StateChanged |player, value| {
    print("{player.Name} turns {value}")
}
```

`Controls.of(player).turn` is the action's state now. A client sends a `number` or `Vector2` at most 20 times a second, the newest last.

## What the player sees

Rivet makes Roblox's own input actions from the struct on each client: `Controls` is the `InputContext`, and `Controls.swing` its `InputAction`. So `InputActionLabel(InputAction: Controls.swing)` draws the key, button or finger for the device in hand, and `Controls.Enabled = false` turns them all off.

The touch buttons are Rivet's: a column at the right of the screen, shown only while the player plays by touch.

## Input for the screen alone

A `client input struct` stays on the client: its screens hear it, and the server can't. Use it for menus:

```rivet
client input struct Menu {
    @keys(.Tab, .ButtonSelect, touch: "Scores")
    scores: bool
}

client var showing = false

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    on Menu.scores.Pressed {
        showing = not showing
    }

    ScreenGui(Name: "Hints", ResetOnSpawn: false, Parent: gui) {
        InputActionLabel(InputAction: Controls.swing)
        TextLabel(Text: "Turning {Controls.turn.GetState()}", Visible: showing)
    }
}
```

On a client, `Controls.turn.GetState()` is its own player's state, and a screen that reads it follows it.

## Testing input

In a test, `press(ana, .ButtonR2)` is Ana pressing and letting go of a key or button, and `press(ana, "Swing")` her touch button by its text. `hold` presses without letting go, `release` lets go, and `tilt(ana, .Thumbstick1, Vector2(0, 1))` or `tilt(ana, .ButtonR2, 0.5)` moves a stick or trigger. Each goes through the same checks as a client's send:

```rivet
var swings = 0

on Controls.swing.Pressed {
    swings += 1
}

test("a swing counts on a gamepad and on a phone") {
    let ana = await join("Ana")
    press(ana, .ButtonR2)
    press(ana, "Swing")
    await task.wait(0.1)
    expect(swings == 2)
}
```

```text
$ rivet test my-game
ok    a swing counts on a gamepad and on a phone
1 test: 1 passed, 0 failed
```

A test reads what the game reads. A game that hears `swing` pressed and nothing more keeps no state for it, since no client sends one, so its tests can't read `Controls.of(ana).swing` either:

```rivet,fails
input struct Controls {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool
}

var swings = 0

on Controls.swing.Pressed {
    swings += 1
}

test("a held trigger swings once") {
    let ana = await join("Ana")
    hold(ana, .ButtonR2)
    expect(Controls.of(ana).swing)
}
```

```text
main.rivet:15:12: error[input]: the game never reads `Controls.of(player).swing`, so no client sends its state
  15 |     expect(Controls.of(ana).swing)
     |            ^^^^^^^^^^^^^^^^^^^^^^
    help: the game hears `Controls.swing` pressed, and no more: test what a press does
```

Test what a press does instead, as above: count the swings.

## Aiming

A throw, a shot or a tower goes where the player aims. That is an `Aim`: a button whose press says where.

```rivet,new
input struct Throwing {
    @keys(.MouseLeftButton, .ButtonR2)
    throw: Aim
}

var thrown: [Vector3] = []

on Throwing.throw.Pressed |player, aim| {
    thrown.push(aim.at)

    if let part = aim.part {
        print("{player.Name} hits {part.Name}")
    }
}
```

`aim.at` is the point a ray from the camera meets, up to 1,000 studs away and past the player's own character, and `aim.part` is the part there, or `nil`. Where the ray goes is up to the device in hand:

| Device | The ray goes through |
|---|---|
| Keyboard and mouse | the mouse |
| Gamepad | the middle of the screen, where Rivet shows a dot |
| Touch | the tap: a tap on the world presses the `Aim` |

So an `Aim` needs no `touch:`. A struct with several gives each a touch button, which picks the one a tap presses, the first until another is picked:

```rivet
client input struct Placing {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Turret")
    turret: Aim

    @keys(.R, .ButtonL2, touch: "Wall")
    wall: Aim
}
```

The server drops a press whose point isn't a finite `Vector3` or whose part isn't a part. What is near enough to reach is the game's to check.

In a test, a press of an `Aim` says where, at a point or at a part:

```rivet
test("a throw lands where Ana aims") {
    let ana = await join("Ana")
    press(ana, .MouseLeftButton, at: Vector3(0, 0, 20))

    let crate = Part(
        Name: "Crate",
        Position: Vector3(5, 2, 5),
        Anchored: true,
        Parent: workspace,
    )

    press(ana, .ButtonR2, at: crate)
    expect(thrown.len() == 2)
    expect(thrown[2] == Vector3(5, 2, 5))
}
```

```text
$ rivet test my-game
ok    a throw lands where Ana aims
1 test: 1 passed, 0 failed
```

Don't read `UserInputService.InputBegan` or a mouse's `Button1Down` for a game's controls: they leave out the gamepad and touch, and the server never hears them. Don't aim with a mouse's `Hit` or `Target` either: on a gamepad it is where a mouse last was, and on touch the last tap.

## Where it is in the reference

[language.md, Input](../../language.md#input).

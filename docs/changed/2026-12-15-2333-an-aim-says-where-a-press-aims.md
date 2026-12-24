# An `Aim` says where a press aims

A gamepad has no mouse, so a shot went where the mouse last was. An `Aim` is the mouse, the middle of the screen, or the tap. [Aiming](../guides/input.md#aiming)

```rivet,before
let mouse = me.GetMouse() ?? return

on Placing.turret.Pressed {
    build(.Turret, mouse.Hit.Position)
}
```

```rivet,new
client input struct Placing {
    @keys(.MouseLeftButton, .ButtonR2)
    turret: Aim
}

client {
    on Placing.turret.Pressed |aim| {
        print("a turret at {aim.at}")
    }
}
```

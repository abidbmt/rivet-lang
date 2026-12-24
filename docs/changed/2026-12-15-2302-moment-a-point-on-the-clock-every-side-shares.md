# `Moment`: a point on the clock every side shares

A round's end was sent as seconds left, again and again, or read against the wrong clock. A `Moment` is sent once, and mixing it with a plain number is an error. [A countdown everyone sees](../guides/screens.md#a-countdown-everyone-sees)

```luau,before
local ends = workspace:GetServerTimeNow() + 180
local left = ends - os.clock() -- wrong, and no error
```

```rivet,new
use rivet.time.{clock_to}

synced var ends = Moment.now()
ends = Moment.now() + 180

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        TextLabel(Text: clock_to(ends))
    }
}
```

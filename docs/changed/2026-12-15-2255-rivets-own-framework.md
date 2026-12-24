# Rivet's own framework

Seventeen games had the same 13 lines for a note on the screen. What every game writes again now comes with Rivet, written in Rivet. [Rivet's framework](../tour/13-files.md#rivets-framework)

```rivet,before
client var note = ""

client remote fn tell(text: string) {
    note = text

    after(4) {
        note = ""
    }
}
```

```rivet,new
use rivet.note.{tell}
use rivet.round.{count_down, wait_for_players}

synced var left = 0

spawn {
    await wait_for_players(2)

    await count_down(20, |seconds| {
        left = seconds
    })

    tell.all("Go!")
}
```

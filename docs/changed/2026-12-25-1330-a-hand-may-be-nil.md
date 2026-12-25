# A player's hand may be `nil`

In `rivet.act`, a hand that was `nil` at first, `gear: int? = nil`, was never sent, and nothing said so: on the road the gear keys did nothing. Now it is sent as it is written, `nil` too, for one byte a step. What can't be sent, such as a list, is an error where it is written, before the game runs. [`rivet.act`'s hands](../../framework/act.md#hands)

```rivet,before
struct Hands {
    -- Whether the driver's hand is on the gear lever, and the gear it is in.
    shifts: bool = false
    gear: int = 0
}

fn gear_of(hands: Hands) -> int? {
    if hands.shifts { hands.gear } else { nil }
}
```

```rivet,new
struct Hands {
    -- The gear the driver has chosen, `nil` while the gearbox changes by itself.
    gear: int? = nil
}
```

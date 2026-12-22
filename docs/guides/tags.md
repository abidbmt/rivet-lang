# Tags and attributes

Some things are placed in Studio, not made in code: the spinners in an obby, the doors of a house, the shops on a map. Each has a few values of its own, its speed, its price. In Luau, that is a CollectionService tag spelled as a string and attributes read by string, each read checked by hand.

In Anvil it is a `tag struct`:

```anvil
tag struct Spinner: BasePart {
    speed: number = 90
    turns: int = 0
    hub: Part?
}
```

`Spinner: BasePart` says what class it is. Any `BasePart` tagged `Spinner` is one, whether the game tagged it or someone did in Studio. Its fields are the Instance's attributes, so Roblox copies them to every client.

## Finding them

`on Spinner.added` runs for each one already in the game, then for each new one. `for x in Spinner` goes over those there now:

```anvil
on Spinner.added |spinner| {
    print("{spinner.Name} turns at {spinner.speed}")
}

on RunService.Heartbeat |dt| {
    for spinner in Spinner {
        spinner.CFrame *= CFrame.Angles(0, math.rad(spinner.speed * dt), 0)
    }
}
```

A spinner is a `BasePart` too, so `spinner.CFrame` and `spinner.Name` are there, beside its fields. `x as? Spinner` checks both the class and the tag.

## Reading and setting fields

A field reads its attribute, or the field's default when the attribute is missing or holds something else, so a read never gives a value of the wrong type. Setting one sets the attribute.

```anvil
let wheel = Spinner.add(Part(Name: "Wheel", Anchored: true, Parent: workspace), speed: 120)
wheel.turns += 1
```

`Spinner.add(part, speed: 120)` sets the fields given, then the tag; `Spinner.remove(x)` takes the tag off.

A field can hold an int, number, string, bool, `Vector3`, `Vector2`, `CFrame`, `Color3`, `UDim`, `UDim2` or an enum whose cases hold nothing. It can also hold an Instance, written optional, `hub: Part?`: it reads `nil` when the field is empty, the Instance is destroyed, or it hasn't streamed in yet. `await spinner.hub` waits until it is there.

```anvil
wheel.hub = Part(Name: "Hub", Anchored: true, Parent: workspace)

if let hub = wheel.hub {
    print("{wheel.Name} turns around {hub.Name}")
}
```

`@was(old)` reads a renamed field from its old name, so the parts already tagged in your place keep their values. A renamed tag struct keeps its tag with `@was(old)` above it, so the parts tagged in Studio are still its own; the editor's rename writes it for you.

## Only the server changes them

A change on a client would stay on that client, so it is a compile error. A client reads them, and a screen follows them:

```anvil
client {
    on Spinner.added |spinner| {
        BillboardGui(Size: UDim2(0, 100, 0, 30), Parent: spinner) {
            TextLabel(Text: "{spinner.turns} turns", Size: UDim2(1, 0, 1, 0))
        }
    }
}
```

A remote can take a tag struct: the server checks the class and the tag.

```anvil
@limit(per_second: 2)
server remote fn slow_down(player: Player, spinner: Spinner) {
    spinner.speed /= 2
}
```

Roblox copies at most 64 attributes of an Instance to clients, with names and strings of at most 50 characters, so a tag struct with more fields, or a longer name or default, is a compile error.

## Where it is in the reference

[language.md, Tags and attributes](../../language.md#tags-and-attributes).

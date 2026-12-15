# 12. Server and client

A Roblox game runs on the server and on each player's client. In Luau they are separate scripts that talk through RemoteEvents named by strings. In Rivet they are one program, and the compiler splits it.

## Which side

The top level runs on the server. `client { }` runs on each player's client:

```rivet
print("the server starts")

client {
    let me = Players.LocalPlayer!
    print("{me.Name}'s client starts")
}
```

`client let`, `client var` and `client fn` live on the client; `server fn` stays on the server. A `let` of a plain value, such as a number, a string or an enum case, is on both sides, and so is a list or struct written out of them, such as a weapon's moves, while no code changes it. A function with neither mark runs on whichever side calls it.

```rivet
let MAX_SPEED = 24

client var boosted = false

client fn boost() {
    boosted = true
    let me = Players.LocalPlayer!
    let humanoid = me.Character?.Humanoid ?? return
    humanoid.WalkSpeed = MAX_SPEED
}
```

Using a name on the wrong side is a compile error, where Luau would give `nil` at run time:

```rivet,fails
var round = 1

client {
    print(round)
}
```

```text
main.rivet:4:11: error[side]: `round` lives on the server, and this runs on the client
  4 |     print(round)
    |           ^^^^^
   help: give the client its own with `client let`, or send it in a client remote
```

## Remotes

A remote is a function one side calls and the other runs. Rivet makes the RemoteEvent, and both ends are names the compiler checks, not strings.

A `client remote fn` runs on a client. The server calls it with the player first, or with `.all` for every player. Here it sets a `client var` that a label on the player's screen shows:

```rivet
client var news = ""

client remote fn say(text: string) {
    news = text
}

on Players.entered |player| {
    say(player, "Welcome, {player.Name}")
}
```

A `server remote fn` runs on the server; a client calls it without its first value, the player who called:

```rivet
@limit(per_second: 4)
server remote fn place_wall(player: Player, at: Vector3) {
    Part(
        Name: "Wall",
        Size: Vector3(4, 6, 1),
        Position: at,
        Anchored: true,
        Parent: workspace,
    )

    say.all("{player.Name} built a wall")
}
```

Before a line of the function runs, the server checks every value a client sent against its type, all the way into structs and lists, and drops a call that doesn't fit. A client can send anything, so in Luau every handler checks by hand; here none does. `@limit(per_second: 4)` drops a player's fifth call in a second.

And the client calls the server's remote as a function, its values checked by the compiler too:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Feed", Parent: gui) {
        TextLabel(Text: news, Size: UDim2(1, 0, 0, 40))
    }

    place_wall(Vector3(0, 3, 10))
}
```

The label's `Text` reads `news`, so it is set again each time `news` changes. `Players.LocalPlayer!` is the client's own player, which is always there on a client; `PlayerGui` arrives a moment after the player does, so it is awaited ([chapter 11](11-events.md)).

Renaming a remote renames every call, since they are names, not strings. Calling one with the wrong values is a compile error on the side that calls.

## A remote that answers

A server remote can give back a value. The client waits for it with `await`:

```rivet
let PRICES = ["wall": 5, "tower": 20]

server remote fn price_of(player: Player, item: string) -> int? {
    PRICES[item]
}

client fn show_price(item: string) {
    let price = await price_of(item) ?? return
    news = "a {item} costs {price}"
}
```

A `client remote fn` gives back nothing: the server never waits on a client.

## State every client sees

A `synced var` is the server's, and every client reads it as the server last sent it. The server changes it like any `var`, and Rivet sends each change once the code running now is done, only if it differs:

```rivet
synced var round_left = 60

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Round", Parent: gui) {
        TextLabel(Text: "{round_left} s left", Size: UDim2(0, 200, 0, 40))
    }
}
```

The label follows `round_left`: when it changes, the text is set again, with no code to write. [Screens](../guides/screens.md) are built on this.

The guides go further: [remotes](../guides/remotes.md) and [state every client sees](../guides/synced.md).

Next: [files and packages](13-files.md).

# Remotes

A client asks the server to do something; the server checks the ask and does it. The server tells a client something happened. That is what remotes are for.

In Luau, each is a RemoteEvent named by a string, and every server handler checks each value by hand, since a client can send anything. In Rivet, a remote is a function marked `server remote` or `client remote`. Rivet makes the RemoteEvent, checks every value, and packs the values into as few bytes as it can.

## A client asks the server

```rivet
enum Kind {
    Wall
    Tower
}

let PRICES = [Kind.Wall: 5, .Tower: 20]

@limit(per_second: 4)
server remote fn build(player: Player, kind: Kind, at: Vector3) {
    let price = PRICES[kind] ?? return

    Part(
        Name: "Building",
        Size: Vector3(4, if kind == .Tower { 10 } else { 4 }, 4),
        Position: at,
        Anchored: true,
        Parent: workspace,
    )

    print("{player.Name} built for {price}")
}
```

A client calls it as a function, without the player, which Roblox gives the server:

```rivet
client {
    build(.Tower, Vector3(0, 0, 20))
}
```

Before the function runs, the server checks that `kind` is one of the two cases and `at` is a `Vector3` of real numbers. A call that doesn't fit is dropped before any line runs, so the function's lines can trust their values.

What the checks cover, all the way in, through each field of a struct, each item of a list or map, and each case and its values:

- every value has its type, or is `nil` only where the type has `?`
- a string is valid UTF-8 of at most 200 characters
- a list or map holds at most 200 items

`@limit` changes the caps and sets a rate:

| | |
|---|---|
| `@limit(per_second: 4)` | each player may call it 4 times a second; a call past that is dropped before anything else |
| `@limit(text: 500)` | the string value `text` may hold up to 500 characters |
| `@limit(pieces: 50)` | the list or map value `pieces` may hold up to 50 items |

```rivet
@limit(per_second: 1, text: 500)
server remote fn shout(player: Player, text: string) {
    print("{player.Name}: {text}")
}
```

## The server tells clients

A `client remote fn` runs on a client. The server calls it with the player first, or with `.all` for every player:

```rivet
client var news = ""

client remote fn built(text: string) {
    news = text
}

on Players.entered |player| {
    built(player, "Welcome! Press B to build.")
}
```

Forgetting the player is a compile error; in Luau it stops the first time it runs:

```rivet,fails
client remote fn cooled(seconds: number) {
    print(seconds)
}

on Players.PlayerAdded |player| {
    cooled(3)
}
```

```text
main.rivet:6:5: error[side]: `cooled` runs on one player's client: name the player first
  6 |     cooled(3)
    |     ^^^^^^^^^
   help: `cooled(player, 3)`, or `cooled.all(3)` for every player
```

A client remote is for a moment: something happened to this player, or everyone sees a flash. State that every screen shows, such as a round's time, is a [`synced var`](synced.md) instead.

## An ask that gets an answer

A server remote can give back a value. The client waits for it with `await`:

```rivet
enum Opening {
    Rewarded(coins: int)
    Wait(seconds: int)
}

player struct Chest {
    opened_at: number = -60
}

@limit(per_second: 2)
server remote fn open_chest(player: Player) -> Opening {
    let chest = Chest.of(player) ?? return .Wait(60)
    let last = chest.opened_at

    if os.clock() - last < 60 {
        return .Wait(math.ceil(60 - (os.clock() - last)))
    }

    chest.opened_at = os.clock()
    Opening.Rewarded(coins: 25)
}

client fn open() {
    news = match await open_chest() {
        Rewarded(coins) => "+{coins} coins"
        Wait(seconds) => "the chest opens again in {seconds} s"
    }
}
```

The last line names `Opening.Rewarded` in full: a line that starts with `.` goes on from the line before it, as a method call.

Several values come back as a tuple, as a RemoteFunction's do in Luau:

```rivet
@limit(per_second: 2)
server remote fn buy(player: Player, item: string) -> (bool, string) {
    if item != "Speed" {
        return (false, "Item not found!")
    }

    (true, "Speed bought")
}

client fn shop() {
    let (ok, message) = await buy("Speed")
    news = if ok { message } else { "no: {message}" }
}
```

None of them may be optional, since they travel as a list, which a `nil` would cut short: give back a struct, whose fields may be.

What the server sent that player before the answer arrives first. If the server drops the call, at a check or a limit, or stops inside it, the client's `await` stops, naming the line. A `client remote fn` gives back nothing, since the server never waits on a client.

## State that only needs its newest value

`@latest` before a client remote sends it unreliably: a call may be lost, and the client runs only a call newer than the last it ran. Use it for a value the server changes every frame where only the latest matters, such as a gust it makes up as it goes. A time every side counts to, such as a round's end, is a `Moment` in a `synced var` instead, sent once ([a countdown everyone sees](screens.md#a-countdown-everyone-sees)):

```rivet
@latest
client remote fn show_wind(wind: Vector3) {
    news = "the wind blows {wind.Magnitude}"
}
```

The newest still arrives: it is sent again reliably within 2 seconds, a player's first call goes reliably, and a player who joins gets the last `.all` call.

## What a remote can carry

Ints, numbers, strings, bools, Roblox's values (`Vector3`, `CFrame`, `Color3`, ...), Instances, enums, and lists, structs and maps of these, keyed by strings or enums. A client can't send a saved struct or an entity: send what they hold.

```rivet
enum Piece {
    Wall(height: int)
    Door(color: Color3)
    Torch
}

struct Plan {
    name: string?
    pieces: [Piece]
}

@limit(per_second: 1, pieces: 50)
server remote fn build_plan(player: Player, plan: Plan, pieces: [Piece]) {
    built(player, "{plan.pieces.len() + pieces.len()} pieces")
}
```

You don't pack anything by hand. Where it sends fewer bytes, Rivet packs a remote's values into one buffer: ints as varints, enum cases as a byte, vectors as three 32-bit floats, an int field whose values the program bounds in the fewest bytes that hold them, and such fields, bools and cases next to each other in a struct as one number when that takes fewer bytes, so `face` (0 to 15) and `act` (0 to 7) share a byte. The server drops a client's call whose field is out of the bounds the program gives it. The code doesn't change.

## Testing a remote

In a test, a server remote is called with the player first, and goes through the same checks and `@limit` as a client's call; `built.last(ana)` is the last value the client remote sent Ana. See [testing](testing.md).

## Where it is in the reference

[language.md, Server and client](../../language.md#server-and-client).

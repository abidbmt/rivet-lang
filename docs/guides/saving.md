# Saving

A player's coins, level and items, kept between visits. In Luau, that is a data store with retries, budgets, a session lock so two servers don't both write a save, autosaves, a save when the player leaves and when the server shuts down, and migrations when the shape changes. Most games use ProfileStore for it, about 2,200 lines. In Rivet it is a `saved struct`.

```rivet
struct Plant {
    seed: string
    spot: Vector3
}

saved struct Garden {
    coins: int = 40
    best_wave: int = 0
    plants: [Plant] = []
    seeds: [string: int] = ["carrot": 3]
}
```

Each field has a default, which a new player starts with.

## When it loads and saves

A `saved struct` loads when the player joins, and is saved:

- when they leave
- every minute
- at once when Roblox says the server will restart, usually minutes ahead
- when the server shuts down

While one server holds a player's save, no other loads it. A second server waits for the first to let go, and takes it over after 30 seconds. A failed call is tried again, backing off.

In Studio, saves are kept apart from players': every saved struct and trade lives in the data stores' scope `"studio"`. A playtest loads and writes its own saves, as a live server does, and never touches a live player's. Studio needs access to data stores, which Roblox leaves off; without it the Output says, once:

```text
Studio has no access to data stores (File, Experience Settings, Security), so saves start fresh and are not kept
```

`rivet data … --studio` reads and changes the saves Studio keeps.

## Using it

`Garden.of(player)` gives the player's save once it has loaded, so it is a `Garden?`:

```rivet
fn pay(player: Player, amount: int) {
    let garden = Garden.of(player) ?? return
    garden.coins += amount
}
```

Change it as any struct; the next save writes it. `on Garden.added` runs once a player's save has loaded, with the save, as `on X.added` runs for each player struct and each tagged Instance as it comes:

```rivet
on Garden.added |player, garden| {
    print("{player.Name} has {garden.coins} coins")
}
```

On a client, `Garden.mine` is the client's own player's save, as the server last sent it. It is never `nil` there, read-only, and a screen that reads it follows it:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Purse", Parent: gui) {
        TextLabel(Text: "{Garden.mine.coins} coins")
    }
}
```

A field marked `@leaderboard` is shown on Roblox's leaderboard as well: [Players](players.md#the-leaderboard).

## What a field can hold

Ints, numbers, strings, bools, enums whose cases hold nothing, `Vector3`, `CFrame`, `Color3`, optional values, lists, maps keyed by ints, strings or an enum's cases, sets of what such a map's keys are, and structs of these. Anything else, such as an Instance, is a compile error, rather than a save that quietly loses it:

```rivet,fails
saved struct Garden {
    coins: int = 0
    shed: Part? = nil
}
```

```text
main.rivet:3:5: error[save]: a data store can't keep `shed`: it holds Part
  3 |     shed: Part? = nil
    |     ^^^^
   help: an Instance can't be saved: save what makes it, such as its position
```

## Changing a save's shape

Games change, and old saves must still load.

- **A new field** loads as its default for a save that doesn't have it.
- **A value that no longer fits** its field, after the type changed, loads as the default.
- **A map to `bool` that became a set** loads as a set of the keys that were `true`, and **a list that became a set** as a set of its items. A set is saved as the map it is in Luau, each value a key to `true`.
- **A field the struct no longer has** is kept in the save, so taking it out and putting it back loses nothing.
- **A renamed field** loads from its old name with `@was(old)`, and **a renamed struct** keeps its saves with `@was(old)` above it:

```rivet,new
@was(Plot)
saved struct Garden {
    @was(gold)
    coins: int = 40
}
```

A saved struct's saves are in the data store of its name, and a renamed one's stay in the store of its old name, `Plot`. Nothing is moved, so servers still on the game before the rename and those after it share one store, and a player who comes back a year later still has their save.

Each build writes the game's saves.lock, which names every saved struct's data store. A store an earlier build had that no saved struct keeps now is an error, so a rename without `@was` is caught before the game runs, not after every player starts fresh. To let a store's saves go, take its line out of saves.lock ([the file](../reference/project.md#saveslock)).

The editor's rename adds `@was` for you when you rename a saved field or a saved struct.

## Robux purchases

`@product` before a `server remote fn` makes it a developer product, with the name players see in the purchase prompt and its price in Robux. On a client, `seed_pack.buy()` opens Roblox's purchase prompt. Once the player pays, the server runs it with their saved struct, exactly once for each purchase:

```rivet
@product("250 seeds", robux: 25)
server remote fn seed_pack(player: Player, garden: Garden) {
    garden.coins += 250
}

client {
    seed_pack.buy()
}
```

The purchase is recorded in the save, and the save is written before Roblox hears that it was given. So a purchase that Roblox asks about again, on this server or another after a crash, is never given twice: the hardest part of `ProcessReceipt`, done. Its lines can't wait.

Nobody copies an id from Creator Hub. `rivet products` makes the product in your game through Open Cloud, or changes it there to match the code, and writes its id into products.lock, where every build reads it; `rivet publish` does it first:

```sh
rivet products . 91749230632284
```

```text
made "250 seeds" for 25 Robux: product 3746135600
```

A product of that name made by hand is taken up, not made again. One the code no longer declares is taken off sale. Until a product is made, its button warns that it isn't on Roblox yet. The key needs Developer Products read and write.

## Trades between players

Two players' saves are two keys, and a data store can't write two keys together. Change both and let each save on its own, and a server that stops between the two writes keeps the trade in one save and not the other: a gem copied, or a gem gone. `Coffer.trade(a, b, |x, y| { ... })` changes both saves together and waits until both are written:

```rivet,new
saved struct Coffer {
    coins: int = 0
    gems: int = 0
}

fn sell(seller: Player, buyer: Player, gems: int, price: int) -> bool {
    await Coffer.trade(seller, buyer, |from, to| {
        if from.gems < gems or to.coins < price {
            return
        }

        from.gems -= gems
        to.gems += gems
        from.coins += price
        to.coins -= price
    })
}
```

Wherever the server stops, both saves hold the trade or neither does. The trade is marked "pending" in a data store of its own, `RivetTrades`, first; then each save is written holding it, with what it changed as it was before; then the mark says "done", and is removed. A save that holds a trade loads as it was before the trade unless the trade is done, and a server that loads one while its trade is still pending marks it "undone", so the server that began it can't finish it after. Five writes in all, and one more read when a save that holds a trade loads.

The function runs once neither save is in another trade, with both as they are then, so the checks belong inside it: a trade whose lines change nothing was refused. It can't wait. The trade gives `true` once both saves are written, and `false` when it was refused, when either player left, or when it couldn't be written; then what it changed is put back. Tell the players after it, not inside it:

```rivet
fn swap(seller: Player, buyer: Player) {
    if await sell(seller, buyer, 2, 10) {
        print("{buyer.Name} bought 2 gems from {seller.Name}")
    } else {
        print("the sale didn't happen")
    }
}
```

In a test, `crash()` stops the server at once, as if Roblox lost it, and `crash(after_writes: 2)` just after its next two writes to a data store: nothing more is written, its locks stay, and its players' saves are gone from it. A player who joins again waits for the lock, as on a new server, and loads what the store holds:

```rivet
test("a sale stopped halfway is in neither save") {
    let ana = await join("Ana")
    let bo = await join("Bo")
    Coffer.of(ana)!.gems = 3
    Coffer.of(bo)!.coins = 20
    await leave(ana)
    await leave(bo)
    let seller = await join("Ana")
    let buyer = await join("Bo")
    crash(after_writes: 2)

    spawn {
        await sell(seller, buyer, 2, 10)
    }

    await task.wait(5)
    let back = Coffer.of(await join("Ana"))!
    expect(back.gems == 3)
    expect(back.coins == 0)
}
```

## Data stores by hand

For data that isn't one player's, such as a global board, Roblox's data stores are there, typed as Roblox's docs say. `GetAsync`, `UpdateAsync`, `RemoveAsync` and `IncrementAsync` give the key's value and its `DataStoreKeyInfo?`. The value is `any`, so a `let` names its type, or `as?` asks:

```rivet,new
let store = DataStoreService.GetDataStore("Board")!

fn add_win(key: string) -> int {
    let (wins, _) = await store.UpdateAsync(key, |old, info| {
        let had: int = old ?? 0
        (had + 1, info?.GetUserIds() ?? [], info?.GetMetadata() ?? [:])
    })

    wins ?? 0
}

fn wins_of(key: string) -> int {
    let (saved, _) = await store.GetAsync(key)
    saved as? int ?? 0
}
```

A data store call can fail; wrap it in `catch` to handle the failure where it happens ([chapter 9](../tour/09-results.md)).

## A player's save from the command line

`rivet data` reads a player's save as the game keeps it, from any place of the game, and shows it as Rivet writes the struct. Give it the game's folder, the place's id, the saved struct and the player's user id:

```text
$ rivet data my-game 126266032320624 Garden 9101
-- player 9101's Garden, saved 2026-12-15 03:49:27 UTC
Garden(
    coins: 7
    seeds: [.Pumpkin: 0, .Carrot: 5]
    plants: [Plant(seed: .Pumpkin, spot: Vector3(-8, 0, 0), planted: 1797306545)]
)
```

A field and its new value, written in Rivet, changes the save. The value is checked against the field's type before anything is sent, and a save that a server holds, because the player is in the game, is left alone, since that server would save over the change:

```text
$ rivet data my-game 126266032320624 Garden 9101 coins = 12
$ rivet data my-game 126266032320624 Garden 9101 coins = 2.5
`coins: int`, but this is not a whole number
```

With `--studio`, it reads and changes the save Studio's playtests keep instead:

```text
$ rivet data my-game 126266032320624 Garden 9101 --studio
player 9101 has no saved Garden in Studio: the game gives them a fresh one when they join
```

It runs a Luau execution task on a server of the place, so the Open Cloud key needs that place's `universe.place.luau-execution-session` permission, as `rivet test --roblox` does.

## Testing saves

In a test, `await join("Ana")` loads Ana's save, `await leave(ana)` waits until it is written, and joining again as `"Ana"` loads it back. A test's saves are removed after it:

```rivet,new
saved struct Garden {
    coins: int = 40
}

fn pay(player: Player, amount: int) {
    let garden = Garden.of(player) ?? return
    garden.coins += amount
}

test("coins stay after leaving") {
    let ana = await join("Ana")
    pay(ana, 10)
    await leave(ana)
    let back = await join("Ana")
    expect(Garden.of(back)!.coins == 50)
}
```

```text
$ rivet test my-game
ok    coins stay after leaving
1 test: 1 passed, 0 failed
```

A test can stop the server in the middle of a trade with `crash`: [Trades between players](#trades-between-players).

## Where it is in the reference

[language.md, Saved data](../../language.md#saved-data).

# 15. A whole game

This chapter builds Coin rush, a whole game, in steps. Rounds of a minute; coins fall on the floor; whoever picks up the most wins the round. Coins are saved between visits and buy speed. Each step adds to the one before, and the program compiles after each, so you can build it alongside in `my-game/main.rivet` and play each step in Studio with `rivet dev`.

It uses most of the tour: Instances and events, enums and `match`, optional values, Results, server and client, saving, the leaderboard, a screen, controls for every device, Rivet's framework, and tests.

## Step 1: the world

The tuning numbers first, as `UPPER_CASE` `let`s, so they are easy to find. Then the floor and where players appear.

```rivet
let FLOOR_SIZE = 80          -- studs
let ROUND_SECONDS = 60
let COINS_PER_ROUND = 25
let SPEED_PRICE = 10         -- coins
let SPEED_STEP = 4           -- studs a second

Part(
    Name: "Floor",
    Size: Vector3(FLOOR_SIZE, 1, FLOOR_SIZE),
    Position: Vector3(0, -0.5, 0),
    Color: Color3.fromRGB(70, 90, 110),
    Anchored: true,
    Parent: workspace,
)

SpawnLocation(
    Size: Vector3(6, 1, 6),
    Position: Vector3(0, 0.5, 0),
    Anchored: true,
    Parent: workspace,
)
```

## Step 2: what a player keeps, and what everyone sees

A `saved struct` is kept for each player between visits. It loads when they join and saves when they leave, every minute, and when the server shuts down, with the retries and session lock a data store needs. `Purse.of(player)` gives it once loaded. `@leaderboard` puts a field on Roblox's leaderboard, in a column that follows it.

```rivet
saved struct Purse {
    @leaderboard
    coins: int = 0

    @leaderboard("Best round")
    best_round: int = 0
}
```

A `player struct` is what a player has only while here: the coins picked this round. `Runner.reset()` puts everyone's back to its defaults when a round starts.

```rivet
player struct Runner {
    picked: int = 0
}
```

The round's stage is an enum, since a round is in one of three states, and only the playing one has an end. It is a `synced var`, so every client's screen can read it. `ends` is a `Moment`, a point on the clock the server and every client share: it is sent once, and each screen counts down to it.

```rivet
enum Stage {
    Waiting
    Playing(ends: Moment)
    Over(winner: string?)
}

synced var stage = Stage.Waiting
```

## Step 3: coins

A coin pays once. Two touches can arrive in the same moment, so it notes that it was taken before it pays. Each coin ends with the round it belongs to: `round` is a `Lifetime`, which the round ends, and the coin is made `until round`, so it is cleared away if nobody took it.

```rivet
fn random_spot() -> Vector3 {
    let half = FLOOR_SIZE // 2 - 4
    Vector3(math.random(-half, half), 2, math.random(-half, half))
}

fn drop_coin(round: Lifetime) {
    let coin = Part(
        Name: "Coin",
        Shape: .Cylinder,
        Size: Vector3(0.6, 3, 3),
        Position: random_spot(),
        Color: Color3.fromRGB(255, 200, 40),
        Material: .Neon,
        Anchored: true,
        CanCollide: false,
        Parent: workspace,
    ) until round

    on coin.entered |player| {
        let purse = Purse.of(player) ?? return
        let runner = Runner.of(player) ?? return
        coin.Destroy()
        purse.coins += 1
        runner.picked += 1
    }
}
```

`on coin.entered` runs when a player's body comes into the coin, once for each player, and destroying the coin ends it, so it pays once. `?? return` twice: the player's purse may not have loaded yet, or the player may have just left. After those lines, the code has both.

## Step 4: rounds

The winner is whoever picked the most. Nobody, if nobody picked any:

```rivet
fn winner() -> Player? {
    var top: Player? = nil
    var most = 0

    for player in Players.playing() {
        let runner = Runner.of(player) ?? continue

        if runner.picked > most {
            top = player
            most = runner.picked
        }
    }

    top
}
```

A round drops its coins, says when it ends, waits until then, ends its `Lifetime` so every coin left goes, and keeps each player's best. `wait_for_players` comes with Rivet, in its framework:

```rivet
use rivet.round.{wait_for_players}

fn play_round() {
    let round = Lifetime()
    Runner.reset()

    for _ in 1..COINS_PER_ROUND {
        drop_coin(round)
    }

    stage = .Playing(ends: Moment.now() + ROUND_SECONDS)
    await task.wait(ROUND_SECONDS)
    round.end()

    for player in Players.playing() {
        let runner = Runner.of(player) ?? continue
        let purse = Purse.of(player) ?? continue
        purse.best_round = math.max(purse.best_round, runner.picked)
    }

    stage = .Over(winner()?.Name)
}

spawn {
    loop {
        stage = .Waiting
        await wait_for_players(1)
        await task.wait(5)
        await play_round()
        await task.wait(5)
    }
}
```

`play_round` waits, so its call is written `await play_round()`, and anyone reading the loop sees that the world can change there. `spawn` runs the loop on a thread of its own, so the game's other lines go on.

## Step 5: the screen

A message for one player is a moment, not state: Rivet's framework has `tell(player, text)`, which shows a player a line for 4 seconds, and `note`, the client's line now. The screen reads `stage`, the player's own `Purse.mine` and `note`, and follows each: when one changes, the text is set again. `clock_to` writes the time left until a moment, as `"0:42"`.

```rivet
use rivet.note.{tell, note}
use rivet.time.{clock_to}

client fn stage_text() -> string {
    match stage {
        Waiting => "Waiting for the next round"
        Playing(ends) => "{clock_to(ends)} left"
        Over(winner) => "{winner ?? "Nobody"} wins the round"
    }
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Rush", ResetOnSpawn: false, Parent: gui) {
        TextLabel(
            Text: stage_text(),
            Size: UDim2(0, 320, 0, 40),
            Position: UDim2(0.5, -160, 0, 10),
            TextScaled: true,
        )

        TextLabel(
            Text: "{Purse.mine.coins} coins, best round {Purse.mine.best_round}",
            Size: UDim2(0, 320, 0, 30),
            Position: UDim2(0.5, -160, 0, 54),
        )

        TextLabel(
            Text: note,
            Size: UDim2(0, 320, 0, 30),
            Position: UDim2(0.5, -160, 1, -40),
            Visible: note != "",
        )
    }
}
```

`Purse.mine` is the client's own player's saved struct, as the server last sent it. It is never `nil` on a client, and it is read-only there: only the server changes a save.

## Step 6: buying speed, on every device

What a player does is an `input struct`, written once for a keyboard, a gamepad and touch. `speed` is a button: B on a keyboard, Y on a gamepad, and a touch button labelled "Speed" on a phone. Rivet makes Roblox's input actions from it, sends each press to the server and checks it there.

```rivet
input struct Shop {
    @keys(.B, .ButtonY, touch: "Speed")
    speed: bool
}
```

Paying is a rule the game's tests should check, so it is a function on its own, with no Roblox in it. It gives the coins left, or how many are missing:

```rivet
fn pay(coins: int, price: int) -> Result[int, int] {
    if coins < price {
        return Err(price - coins)
    }

    Ok(coins - price)
}

on Shop.speed.Pressed |player| {
    let purse = Purse.of(player) ?? return
    let humanoid = player.Character?.Humanoid ?? return

    match pay(purse.coins, SPEED_PRICE) {
        Ok(left) => {
            purse.coins = left
            humanoid.WalkSpeed += SPEED_STEP
            tell(player, "Faster! {left} coins left")
        }
        Err(short) => tell(player, "{short} more coins for speed")
    }
}
```

The server runs the handler: a client can't give itself speed or coins, since it only says it pressed B.

## Step 7: tests

The rule first, off Roblox:

```rivet
test("paying takes the price, or says how much is missing") {
    expect((pay(25, SPEED_PRICE) ?? -1) == 15)

    match pay(3, SPEED_PRICE) {
        Ok(_) => expect(false)
        Err(short) => expect(short == 7)
    }
}
```

Then the whole path, with a player on the stand-in server: Ana joins standing on the floor, has 12 coins, presses B, and is faster and poorer.

```rivet
test("a player buys speed with B") {
    let ana = await join("Ana", at: Vector3(0, 3, 0))
    let purse = Purse.of(ana)!
    purse.coins = 12
    press(ana, .B)
    await task.wait(0.1)
    expect(purse.coins == 2)
    expect(ana.Character!.Humanoid.WalkSpeed == 20)
    expect(tell.last(ana) == "Faster! 2 coins left")
}
```

```text
$ rivet test my-game
ok    paying takes the price, or says how much is missing
ok    a player buys speed with B
2 tests: 2 passed, 0 failed
```

## Play it

```text
$ rivet place my-game
$ rivet dev my-game
```

Open `my-game/build/place.rbxl` in Studio, sync the two Rivet folders once as `rivet dev` says, and press Play. To try it with two players, use Studio's Test tab, Clients and Servers, with 2 players.

## Where to go from here

The game is about 200 lines. Some ways to grow it, each with its guide:

- Split it into files: `rules.rivet` for `pay` and the numbers, `round.rivet`, `screen.rivet` ([chapter 13](13-files.md)).
- A duel for coins between two players: move them with `Purse.trade`, so both saves change or neither does ([trades](../guides/saving.md#trades-between-players)).
- A coin pack for Robux, granted exactly once with `@product` ([saving](../guides/saving.md)).
- A sound and an animation when a coin is picked up ([animations and sounds](../guides/assets.md)).
- Coins placed in Studio and tagged, rather than made in code ([tags and attributes](../guides/tags.md)).
- A thousand coins, stepped by one `retain` ([many things at once](../guides/entities.md)).
- Publish it and read its live errors by Rivet line ([shipping](../guides/shipping.md)).

The [guides](../guides/README.md) take each job further, and [the reference](../reference/README.md) has every form.

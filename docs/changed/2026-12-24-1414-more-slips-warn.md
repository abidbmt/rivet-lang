# More slips warn

Each of these ran and did something else than it says, and somebody met it in a game that passed its tests. No form changes. [All warnings](../errors.md#warnings)

```rivet,before
struct Coin {
    left: int = 3
}

let coins: [Coin] = []

-- Moves the rest down as it goes, so the coin after one it removes waits a turn.
fn tick() {
    for (i, coin) in coins.enumerate() {
        coin.left -= 1

        if coin.left == 0 {
            coins.remove(i)
        }
    }
}

-- Everybody with 10 or more is bronze.
fn rank(points: int) -> string {
    if points >= 10 {
        "bronze"
    } else if points >= 50 {
        "silver"
    } else {
        "none"
    }
}

-- Never ends, so no line after it runs, and no test begins.
loop {
    await task.wait(1)
    tick()
    print(rank(coins.len()))
}
```

```rivet,new
struct Coin {
    left: int = 3
}

let coins: [Coin] = []

fn tick() {
    for coin in coins {
        coin.left -= 1
    }

    coins.retain(|coin| coin.left > 0)
}

fn rank(points: int) -> string {
    if points >= 50 {
        "silver"
    } else if points >= 10 {
        "bronze"
    } else {
        "none"
    }
}

every(1) {
    tick()
    print(rank(coins.len()))
}
```

Five more: two players' saves changed one after the other, which `Purse.trade` saves both or neither of; a property set on two lines in a row; a function's ScreenGui with a `Parent` of its own, made inside another Instance's block; `CharacterAutoLoads = false` where the server makes the world, which a player with no character is hardly sent; and a screen that calls a function value, or is made in one, which is set once.

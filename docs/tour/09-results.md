# 9. Results and errors

Some work can fail: a purchase the player can't afford, a data store that is busy. In Luau, failure is a `nil`, a string, or an error you catch with `pcall`, and it is easy to ignore. In Anvil it is a value: a `Result`.

`Result[T, E]` is either `Ok(value)`, a `T`, or `Err(error)`, an `E`.

```anvil
enum BuyError {
    TooPoor
    SoldOut
}

fn buy(coins: int, price: int) -> Result[int, BuyError] {
    if price > coins {
        return Err(.TooPoor)
    }

    Ok(coins - price)
}
```

## Looking at a Result

`match` takes it apart, and an arm can name the error's case:

```anvil
match buy(25, 10) {
    Ok(left) => print("bought, {left} left")
    Err(TooPoor) => print("too poor")
    Err(SoldOut) => print("sold out")
}
```

`Err(why)` takes any error, to pass it on or show it.

`??` gives a value instead of an error, as it does for `nil`:

```anvil
let left = buy(5, 10) ?? 5
print(left)
```

A Result nobody looks at is a compile error, since what went wrong would be lost:

```anvil,fails
fn buy(coins: int, price: int) -> Result[int, string] {
    if price > coins { Err("too poor") } else { Ok(coins - price) }
}

buy(5, 10)
```

```text
main.av:5:1: error[result]: this gives back a Result, and nothing looks at it: what went wrong would be lost
  5 | buy(5, 10)
    | ^^^^^^^^^^
   help: `try` it, `match` it, or `?? fallback`; `let _ = ...` drops it on purpose
```

## try passes it on

`try` before a call gives its value when it is `Ok`, and when it is `Err`, gives back that error at once from the function it is in:

```anvil
fn buy_two(coins: int) -> Result[int, BuyError] {
    let after_first = try buy(coins, 10)
    buy(after_first, 10)
}

print(buy_two(25) ?? 0)
```

The function's own errors must be of the same type, so the error type tells you every way it can fail.

## Stopping on purpose

`error("message")` stops with a message. Use it for a bug, not a case to handle: a state the game should never reach. `warn("message")` prints a warning and goes on.

```anvil
fn price_of(item: string) -> int {
    match item {
        "wall" => 5
        "turret" => 20
        _ => error("no price for {item}")
    }
}

print(price_of("wall"))
```

A stop in a game shows the Anvil lines it passed through, not the Luau's ([chapter 11](11-events.md)).

```text
$ anvil run tour/main.av
bought, 15 left
5
5
5
```

## Roblox calls that fail

A Roblox method that can fail, such as a data store call, stops the thread with an error. `try` before one catches the error as a `string`, and passes it on:

```anvil
fn name_of(id: User) -> Result[string, string] {
    Ok(try await Players.GetNameFromUserIdAsync(id))
}
```

`catch` gives it where the call is, as a `Result[T, string]`:

```anvil
fn shown_name(id: User) -> string {
    catch await Players.GetNameFromUserIdAsync(id) ?? "someone"
}
```

`await` is there because the call waits for Roblox's answer; [chapter 11](11-events.md) is about waiting.

Next: [instances](10-instances.md).

# 9. Results and errors

Some work can fail: a purchase the player can't afford, a data store that is busy. In Luau, failure is a `nil`, a string, or an error you catch with `pcall`, and it is easy to ignore. In Rivet it is a value: a `Result`.

`Result[T, E]` is either `Ok(value)`, a `T`, or `Err(error)`, an `E`.

```rivet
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

```luau,beside
local function buy(coins: number, price: number): (number?, string?)
	if price > coins then
		return nil, "TooPoor"
	end

	return coins - price, nil
end
```

## Looking at a Result

`match` takes it apart, and an arm can name the error's case:

```rivet
match buy(25, 10) {
    Ok(left) => print("bought, {left} left")
    Err(TooPoor) => print("too poor")
    Err(SoldOut) => print("sold out")
}
```

```luau,beside
local left, why = buy(25, 10)

if left ~= nil then
	print(`bought, {left} left`)
elseif why == "TooPoor" then
	print("too poor")
elseif why == "SoldOut" then
	print("sold out")
end
```

`Err(why)` takes any error, to pass it on or show it.

`??` gives a value instead of an error, as it does for `nil`:

```rivet
let left = buy(5, 10) ?? 5
print(left)
```

```luau,beside
local leftOr = buy(5, 10) or 5
print(leftOr)
```

A Result nobody looks at is a compile error, since what went wrong would be lost:

```rivet,fails
fn buy(coins: int, price: int) -> Result[int, string] {
    if price > coins { Err("too poor") } else { Ok(coins - price) }
}

buy(5, 10)
```

```text
main.rivet:5:1: error[result]: this gives back a Result, and nothing looks at it: what went wrong would be lost
  5 | buy(5, 10)
    | ^^^^^^^^^^
   help: `try` it, `match` it, or `?? fallback`; `let _ = ...` drops it on purpose
```

## try passes it on

`try` before a call gives its value when it is `Ok`, and when it is `Err`, gives back that error at once from the function it is in:

```rivet
fn buy_two(coins: int) -> Result[int, BuyError] {
    let after_first = try buy(coins, 10)
    buy(after_first, 10)
}

print(buy_two(25) ?? 0)
```

```luau,beside
local function buyTwo(coins: number): (number?, string?)
	local afterFirst, problem = buy(coins, 10)

	if afterFirst == nil then
		return nil, problem
	end

	return buy(afterFirst, 10)
end

print(buyTwo(25) or 0)
```

The function's own errors must be of the same type, so the error type tells you every way it can fail.

## Stopping on purpose

`error("message")` stops with a message. Use it for a bug, not a case to handle: a state the game should never reach. `warn("message")` prints a warning and goes on.

```rivet
fn price_of(item: string) -> int {
    match item {
        "wall" => 5
        "turret" => 20
        _ => error("no price for {item}")
    }
}

print(price_of("wall"))
```

```luau,beside
local PRICES = { wall = 5, turret = 20 }

local function priceOf(item: string): number
	return PRICES[item] or error(`no price for {item}`)
end

print(priceOf("wall"))
```

A stop in a game shows the Rivet lines it passed through, not the Luau's ([chapter 11](11-events.md)).

```text
$ rivet run tour/main.rivet
bought, 15 left
5
5
5
```

## Roblox calls that fail

A Roblox method that can fail, such as a data store call, stops the thread with an error. `try` before one catches the error as a `string`, and passes it on:

```rivet
fn name_of(id: User) -> Result[string, string] {
    Ok(try await Players.GetNameFromUserIdAsync(id))
}
```

```luau,beside
local function nameOf(id: number): (boolean, string)
	return pcall(function()
		return Players:GetNameFromUserIdAsync(id)
	end)
end
```

`catch` gives it where the call is, as a `Result[T, string]`:

```rivet
fn shown_name(id: User) -> string {
    catch await Players.GetNameFromUserIdAsync(id) ?? "someone"
}
```

```luau,beside
local function shownName(id: number): string
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(id)
	end)

	return if ok then name else "someone"
end
```

Both take in the calls that give it its object and its values: `catch await DataStoreService.GetDataStore("coins")!.GetAsync(key)` catches a stop in `GetDataStore` too.

`await` is there because the call waits for Roblox's answer; [chapter 11](11-events.md) is about waiting.

Next: [instances](10-instances.md).

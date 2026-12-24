# Results: a failure with a reason, and `try`

A `pcall` gives an error that is text or anything, and a failure nobody looks at goes unseen. A `Result` nobody looks at is an error. [Results and errors](../tour/09-results.md)

```luau,before
local ok, result = pcall(buy, coins, price)

if not ok then
	warn(result)
end
```

```rivet,new
enum No {
    TooPoor
}

fn buy(coins: int, price: int) -> Result[int, No] {
    if price > coins {
        return Err(.TooPoor)
    }

    Ok(coins - price)
}

fn buy_two(coins: int, price: int) -> Result[int, No] {
    let left = try buy(coins, price)
    buy(left, price)
}

print(buy_two(25, 10) ?? 0)
```

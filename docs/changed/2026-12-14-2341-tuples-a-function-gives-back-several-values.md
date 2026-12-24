# Tuples: a function gives back several values

[Tuples](../tour/08-collections.md#tuples)

```luau,before
local function lowHigh(items: { number }): (number, number)
	return math.min(table.unpack(items)), math.max(table.unpack(items))
end
```

```rivet,new
fn split(coins: int, people: int) -> (int, int) {
    (coins // people, coins % people)
}

let (each, left) = split(100, 3)
print("{each} {left}")
```

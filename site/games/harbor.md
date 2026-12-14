# Game 10: Harbor

A fishing pier at dusk. Cast, wait for the float to dip, land the fish, and sell your bucket at a market whose prices drift. Coins are whole numbers, and one `best` works for any list.

## beside: Whole coins, shared out
rivet: rules.rivet "pub fn share(chest: int"

An `int` is always whole: `//` and `%` give ints, and `/` gives a number, which can't go back into an int unless it is rounded. By hand, every number is a float, and a stray `/` makes a coin count of 33.333 that nothing notices.

```luau
type Share = { each: number, left: number }

local function share(chest: number, people: number): Share
	if people == 0 then
		return { each = 0, left = chest }
	end

	return { each = chest // people, left = chest % people }
end
```

## beside: One `best` for any list
rivet: rules.rivet "pub fn best[T]"

The types are learned at each call: `best(bucket, |c| c.weight)` gives a `Catch?`, and a closure that reads a field the item doesn't have is an error at that call.

```luau
local function best<T>(items: { T }, score: (T) -> number): T?
	local top: T? = nil
	local high = 0

	for _, item in items do
		local s = score(item)

		if top == nil or s > high then
			top = item
			high = s
		end
	end

	return top
end
```

## slip: A division where a whole number goes
rules.rivet: `Share(each: chest // people, left: chest % people)` → `Share(each: chest / people, left: chest % people)`

In Luau, 100 coins for 3 people pays 33.333 each, saved and shown that way.

## slip: A weight added up as coins
market.rivet: `let sale = total(angler.bucket, |c| worth(c, want(c.fish)))` → `let sale = total(angler.bucket, |c| c.weight)`

In Luau, the sale pays kilograms as coins, 12.75 of them, and nothing says so.

## slip: A typo in a field, inside a closure
screen.rivet: `let top = best(Angler.mine.bucket, |c| c.weight)` → `let top = best(Angler.mine.bucket, |c| c.wieght)`

In Luau, `c.wieght` is `nil`, and `nil > high` stops the screen when the first fish is landed.

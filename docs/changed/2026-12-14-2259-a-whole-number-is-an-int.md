# A whole number is an `int`

Counts and indexes stay whole; a fraction can't get in. An `int` goes wherever a `number` does. [Whole numbers and numbers](../tour/02-values.md#whole-numbers-and-numbers)

```luau,before
local coins = 40 -- a number, like 2.5
```

```rivet,new
var coins = 40
coins += 5
let half = coins / 2
print("{coins // 2} {half}")
```

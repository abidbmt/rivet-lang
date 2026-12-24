# An `int` stays whole

A division by zero gives `inf` in Luau, and a price with a fraction got into a sum. [Whole numbers and numbers](../tour/02-values.md#whole-numbers-and-numbers)

```luau,before
local each = chest // people -- inf when nobody is here
```

```rivet,new
let chest = 100
let people = 3
let each = chest // people
let price: int = math.round(2.5 * 5)
print("{each} {price}")
```

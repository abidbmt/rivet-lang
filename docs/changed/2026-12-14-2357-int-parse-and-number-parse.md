# `int.parse` and `number.parse`

Luau's `tonumber` also reads "inf" and "nan", which a player can send to break a sum. [Strings to numbers](../tour/02-values.md#strings-to-numbers)

```luau,before
local amount = tonumber(text)
```

```rivet,new
let amount = int.parse("25") ?? 0
print(amount)
```

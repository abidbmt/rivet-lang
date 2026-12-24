# Numbers and counts for players: `rivet.text`

Every game wrote its commas and its "1 coin, 2 coins" again, often wrong for negative numbers. [Numbers and counts](../guides/text.md#numbers-and-counts)

```luau,before
local function addCommas(n: number): string
	return tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse()
end
```

```rivet,new
use rivet.text.{count, grouped, ordinal, short}

print("{grouped(-123456)} {short(45_600_000)} {ordinal(22)} {count(3, "goose", "geese")}")
```

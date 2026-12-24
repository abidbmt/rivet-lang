# A function written in place: `|x| x > 0`

[Function values](../tour/03-functions.md#function-values)

```luau,before
local alive = filter(healths, function(health)
	return health > 0
end)
```

```rivet,new
let healths = [30, 0, 12]
let alive = healths.filter(|health| health > 0)
print(alive.len())
```

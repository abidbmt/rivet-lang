# Any number of values: `string...`

Luau's `...` has no types. Inside, it is a list. [Any number of values](../tour/03-functions.md#any-number-of-values)

```luau,before
local function announce(round: number, ...: string)
	print(`Round {round}: {table.concat({ ... }, ", ")}`)
end
```

```rivet,new
fn announce(round: int, winners: string...) {
    print("Round {round}: {winners.join(", ")}")
}

announce(3, "Ana", "Bo")

let finalists = ["Cy", "Di"]
announce(4, finalists...)
```

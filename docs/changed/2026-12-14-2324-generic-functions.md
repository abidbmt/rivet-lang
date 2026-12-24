# Generic functions

One function for a list of any type. [Generic functions](../tour/03-functions.md#generic-functions)

```luau,before
local function best<T>(items: { T }, score: (T) -> number): T?
	local top: T? = nil
	local most = -math.huge

	for _, item in items do
		if score(item) > most then
			top = item
			most = score(item)
		end
	end

	return top
end
```

```rivet,new
fn best[T](items: [T], score: fn(T) -> number) -> T? {
    var top: T? = nil
    var most = -math.huge

    for item in items {
        if score(item) > most {
            top = item
            most = score(item)
        }
    }

    top
}

print(best(["a", "long", "word"], |w| string.len(w)) ?? "none")
```

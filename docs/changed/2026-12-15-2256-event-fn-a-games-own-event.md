# `event fn`: a game's own event

A signal library passes any values, and its handlers are let go of by hand. An event says what it carries, and is fired by calling it. [Events of your own](../tour/11-events.md#events-of-your-own)

```luau,before
local honeyMade = Signal.new() -- (jars: number, by: string)

honeyMade:Connect(function(jars, by)
	print(`{by} made {jars}`)
end)

honeyMade:Fire(2, "Ana")
```

```rivet,new
event fn honey_made(jars: int, by: string)

on honey_made |jars, by| {
    print("{by} made {jars}")
}

honey_made(2, "Ana")
```

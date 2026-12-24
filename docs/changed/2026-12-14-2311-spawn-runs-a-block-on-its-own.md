# `spawn` runs a block on its own

[spawn](../tour/11-events.md#spawn)

```luau,before
task.spawn(function()
	while true do
		task.wait(5)
		print("a new round")
	end
end)
```

```rivet,new
spawn {
    await task.wait(5)
    print("a new round")
}

print("the game goes on")
```

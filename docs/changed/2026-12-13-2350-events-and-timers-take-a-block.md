# Events and timers take a block

The commonest nesting in game code reads as a block.

```luau,before
part.Destroying:Connect(function()
	print("gone")
end)

task.delay(5, function()
	print("five seconds later")
end)
```

```rivet,new
let part = Part(Parent: workspace)

on part.Destroying {
    print("gone")
}

after(5) {
    print("five seconds later")
}
```

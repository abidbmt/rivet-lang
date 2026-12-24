# `until`: a handler, a timer or a thread ends with its owner

A handler added in a function was never removed, which is a leak. Now leaving out when it ends is an error. [Lifetimes and cleanup](../guides/lifetimes.md)

```luau,before
local trove = Trove.new()
trove:AttachToInstance(arena)

trove:Connect(RunService.Heartbeat, function(dt)
	print(dt)
end)
```

```rivet,new
fn sweep(arena: Folder) {
    on RunService.Heartbeat until arena |dt| {
        print(dt)
    }

    after(5) until arena {
        print("five seconds in")
    }
}

sweep(Folder(Parent: workspace))
```

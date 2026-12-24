# `catch` gives a Roblox call's error as a value

[Roblox calls that fail](../tour/09-results.md#roblox-calls-that-fail)

```luau,before
local ok, box = pcall(workspace.FindFirstChild, workspace, "Box")
```

```rivet,new
match catch workspace.FindFirstChild("Box") {
    Ok(box) => print(box?.Name ?? "no box")
    Err(problem) => warn("Roblox said: {problem}")
}
```

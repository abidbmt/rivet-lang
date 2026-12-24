# An Instance that may be missing says so

`Parent`, `FindFirstChild` and `GetPlayerFromCharacter` give `nil` in real games. [What may be nil](../tour/10-instances.md#what-may-be-nil)

```luau,before
local player = Players:GetPlayerFromCharacter(hit.Parent)
print(player.Name) -- stops when a rolling ball touches it
```

```rivet,new
on workspace.ChildAdded |child| {
    let model = child as? Model ?? return
    let player = Players.GetPlayerFromCharacter(model) ?? return
    print(player.Name)
}
```


The first day: the look everything since builds on. Three ways to write Rivet were laid side by side over the same game code, and braces won.

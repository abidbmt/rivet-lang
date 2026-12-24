# `on part.entered`: who walks into a part

`Touched` fires for each foot, and `TouchEnded` as a leg lifts. `entered` gives the player, once, and `stay` ends as they leave. [Areas and hits](../guides/areas.md)

```luau,before
pad.Touched:Connect(function(hit)
	local player = Players:GetPlayerFromCharacter(hit.Parent)

	if player and not inside[player] then
		inside[player] = true
		print(player.Name)
	end
end)
```

```rivet,new
let pad = Part(Size: Vector3(8, 1, 8), Anchored: true, Parent: workspace)

on pad.entered |player, stay| {
    print("{player.Name} is on the pad")

    every(1) until stay {
        print("still there")
    }
}
```

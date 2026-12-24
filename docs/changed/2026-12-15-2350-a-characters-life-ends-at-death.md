# A character's life ends at death

A character stays in the world for seconds after it dies, so work tied to its body ran on in the dead. `Players.spawned` gives the life, which ends at death. [A character's life](../guides/lifetimes.md#a-characters-life)

```luau,before
local function onCharacter(character)
	local heartbeat = RunService.Heartbeat:Connect(function()
		regen(character)
	end)

	character:WaitForChild("Humanoid").Died:Once(function()
		heartbeat:Disconnect()
	end)
end
```

```rivet,new
on Players.spawned |_, character, life| {
    on RunService.Heartbeat until life |dt| {
        character.Humanoid.Health += dt
    }
}
```

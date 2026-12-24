# `input struct`: a player's controls, once for every device

A key, a gamepad button and a touch button were three pieces of code and a remote. [Input](../guides/input.md)

```luau,before
UserInputService.InputBegan:Connect(function(input, typing)
	if not typing and (input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonY) then
		nextJar:FireServer()
	end
end)
```

```rivet,new
input struct Net {
    @keys(.Q, .ButtonY, touch: "Jar")
    jar: bool
}

on Net.jar.Pressed |player| {
    print("{player.Name} takes the next jar")
}
```

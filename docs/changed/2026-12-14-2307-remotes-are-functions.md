# Remotes are functions

A `RemoteEvent` is found by name, and takes anything. A remote is called as a function, its values checked on arrival. [Remotes](../guides/remotes.md)

```luau,before
ReplicatedStorage.Build.OnServerEvent:Connect(function(player, kind)
	if type(kind) ~= "string" then
		return
	end

	print(player.Name, kind)
end)
```

```rivet,new
server remote fn build(player: Player, kind: string) {
    print("{player.Name} {kind}")
}

client remote fn say(text: string) {
    print(text)
}

say.all("The base held!")

client {
    build("Tower")
}
```

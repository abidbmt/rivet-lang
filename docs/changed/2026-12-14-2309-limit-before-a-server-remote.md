# `@limit` before a server remote

A client can call a remote a thousand times a second. [A client asks the server](../guides/remotes.md#a-client-asks-the-server)

```luau,before
if not castLimit:check(player) then
	return
end
```

```rivet,new
@limit(per_second: 6)
server remote fn cast(player: Player, at: Vector3) {
    print("{player.Name} casts at {at}")
}
```

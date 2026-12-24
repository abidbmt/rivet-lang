# A string a client sends is at most 200 characters

A very long one could stop the server. A remote that takes more says so. [What a remote can carry](../guides/remotes.md#what-a-remote-can-carry)

```luau,before
if type(text) ~= "string" or #text > 800 or (utf8.len(text) or 501) > 500 then
	return
end
```

```rivet,new
@limit(per_second: 1, text: 500)
server remote fn shout(player: Player, text: string) {
    print("{player.Name}: {text}")
}
```

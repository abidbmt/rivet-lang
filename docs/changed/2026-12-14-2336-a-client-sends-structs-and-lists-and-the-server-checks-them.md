# A client sends structs and lists, and the server checks them

A client can send anything. The check of every field, by its type, was the longest part of a remote. [What a remote can carry](../guides/remotes.md#what-a-remote-can-carry)

```luau,before
if type(design) ~= "table" or type(design.name) ~= "string" or type(design.sails) ~= "number" then
	return
end
```

```rivet,new
struct Design {
    name: string
    sails: int
}

@limit(per_second: 1)
server remote fn launch(player: Player, design: Design) {
    print("{player.Name} launches {design.name}, with {design.sails} sails")
}
```

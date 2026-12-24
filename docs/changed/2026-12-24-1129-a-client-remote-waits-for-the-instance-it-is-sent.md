# A client remote waits for the Instance it is sent

A part sent the moment it was made arrived as `nil`, though its type said `Part`. Now the function runs once it is there, for 10 seconds, and nothing in a game changes. `Model?` runs at once. A list of Instances can't be given back by a remote or held by a `synced var`, since nothing would wait for them. [Remotes](../guides/remotes.md#an-instance-the-player-may-not-have-yet)

```rivet,before
struct Lot {
    model: Model
    price: int
}

synced var lots: [Lot] = []
```

```rivet,new
struct Lot {
    model: Model?
    price: int
}

synced var lots: [Lot] = []
```

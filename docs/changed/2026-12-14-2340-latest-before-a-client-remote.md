# `@latest` before a client remote

State sent many times a second needs only its newest value, so it may go the fast way that drops some. [State that only needs its newest value](../guides/remotes.md#state-that-only-needs-its-newest-value)

```luau,before
local showRound = Instance.new("UnreliableRemoteEvent")
```

```rivet,new
client var seconds = 0

@latest
client remote fn show_time(left: int) {
    seconds = left
}

show_time.all(30)

client {
    print(seconds)
}
```

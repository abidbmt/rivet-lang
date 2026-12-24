# `WaitForChild` with a name alone is never `nil`

It waits until the child is there, so there is nothing to check. With a time to give up, it may be `nil`.

```rivet,before
let coins = await stats.WaitForChild("Coins") ?? return
```

```rivet,piece
let coins = await stats.WaitForChild("Coins")
let gems = await stats.WaitForChild("Gems", 10) ?? return
```

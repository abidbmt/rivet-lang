# `saved struct`: what a player keeps

Loading, saving, retries and two servers with one save, which every game gets wrong once. [Saving](../guides/saving.md)

```luau,before
local ok, data = pcall(store.GetAsync, store, player.UserId)
-- retries, a lock against a second server, defaults, saving on leave and on shutdown
```

```rivet,new
saved struct Progress {
    coins: int = 40
}

fn pay(player: Player, amount: int) {
    let progress = Progress.of(player) ?? return
    progress.coins += amount
}

on Players.entered |player| {
    pay(player, 5)
}
```

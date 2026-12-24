# A word before a declaration makes it a game's

`saved struct`, `server remote fn`, `tag struct`: each new kind reuses `struct` and `fn`, with its options as `@words` above it, so no name is taken from you.

```luau,before
-- Each of these is a library, or a module of your own.
```

```rivet,new
saved struct Progress {
    @leaderboard
    coins: int = 0
}

@limit(per_second: 4)
server remote fn wave(player: Player) {
    print("{player.Name} waves")
}
```

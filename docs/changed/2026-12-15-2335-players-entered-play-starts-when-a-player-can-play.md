# `Players.entered`: play starts when a player can play

Roblox names a player before their save has loaded, so a round began with someone who couldn't play yet. `Players.entered` comes once they can, and `Players.playing()` lists them. [Waiting for players](../guides/players.md#waiting-for-players)

```rivet,before
on Players.PlayerAdded |player| {
    print("{player.Name} joins {Players.GetPlayers().len() - 1} others")
}
```

```rivet,new
on Players.entered |player| {
    print("{player.Name} joins {Players.playing().len() - 1} others")
}
```

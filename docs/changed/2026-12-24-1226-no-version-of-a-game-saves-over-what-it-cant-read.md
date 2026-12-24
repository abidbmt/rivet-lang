# No version of a game saves over what it can't read

A value a server couldn't read became the field's default, and the next save wrote that default over it. It happened to players who went from a new server to an old one while an update went round, and to everyone when an update changed a field's type by mistake. Now the value stays saved until the game sets the field, and an older server lets a player go whose save it can't read. [While an update goes round](../guides/saving.md#while-an-update-goes-round)

```rivet,before
-- On a server from before `Legend` was added
print(Hero.of(player)!.rank)  -- Rookie, and saved as that
```

```rivet,new
enum Rank {
    Rookie
    Veteran
}

saved struct Hero {
    rank: Rank = .Rookie
}

-- On the same server: there is no save to change, and the game may hear why
on Hero.not_loaded |player, why| {
    print("{player.Name} needs a newer server: {why}")
}
```

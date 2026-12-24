# Defaults, and values named in a call

`teleport(player, spot, true)`: which value is `true`? [Defaults and named values](../tour/03-functions.md#defaults-and-named-values)

```rivet,before
fn heal(health: number, amount: number?) -> number {
    health + (amount ?? 10)
}
```

```rivet,new
fn heal(health: number, amount: number = 10) -> number {
    health + amount
}

print("{heal(50)} {heal(50, amount: 25)}")
```

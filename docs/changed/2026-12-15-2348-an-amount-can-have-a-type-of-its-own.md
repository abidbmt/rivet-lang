# An amount can have a type of its own

Tickets went where coins go, since both were an `int`. `type Coins: int` goes where an `int` goes, and no other `int` passes for it. [Values and types](../tour/02-values.md)

```rivet,before
type Coins = int
type Tickets = int
```

```rivet,new
type Coins: int
type Tickets: int

var purse: Coins = 40
let fare: Coins = 5
purse -= fare
print(purse)
```

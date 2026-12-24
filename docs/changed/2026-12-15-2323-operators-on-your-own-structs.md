# Operators on your own structs

Adding two costs was a function with a name of its own. The method is named by its operator. [Operators](../tour/05-structs.md#operators)

```rivet,before
let total = add_loads(cart, load)
```

```rivet,new
value struct Load {
    stone: int
    iron: int

    fn +(self, other: Load) -> Load {
        Load(stone: self.stone + other.stone, iron: self.iron + other.iron)
    }
}

var cart = Load(stone: 0, iron: 0)
cart += Load(stone: 1, iron: 4)
print(cart)
```

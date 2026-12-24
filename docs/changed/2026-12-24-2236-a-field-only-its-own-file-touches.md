# A field only its own file touches

`@private` before a field: no file but the struct's own reads it or sets it, and a library's is open to that library's files. A `Since` of `rivet.act` was the reason. Its insides could be written from any game, and each time one was, it was wrong somewhere: on a young server, or on one side only. [Structs](../../language.md#structs)

```rivet,before
struct Fuel {
    -- Only `fill` and `burn` may set this.
    litres: number = 0
}
```

```rivet,new
struct Fuel {
    @private
    litres: number = 0

    fn fill(self, litres: number) {
        self.litres = math.min(self.litres + litres, 50)
    }

    fn burn(self, litres: number) -> bool {
        self.litres = math.max(self.litres - litres, 0)
        self.litres > 0
    }
}

let tank = Fuel()
tank.fill(80)
print(tank.burn(12))
```

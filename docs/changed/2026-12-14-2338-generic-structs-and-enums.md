# Generic structs and enums

A box for each type it holds, written once. [Generic structs](../tour/05-structs.md#generic-structs)

```rivet,before
struct IntBox {
    value: int
}

struct TextBox {
    value: string
}
```

```rivet,new
struct Box[T] {
    value: T
}

let coins = Box(value: 5)
let name = Box(value: "Ana")
print("{coins.value} {name.value}")
```

# Traits: what several types can do

A function for anything with a price took a second function that gives the price. [Traits](../tour/05-structs.md#traits)

```rivet,before
fn cheapest[T](items: [T], price: fn(T) -> int) -> T?
```

```rivet,new
trait Priced {
    fn price(self) -> int
}

struct Rope: Priced {
    length: int

    fn price(self) -> int {
        self.length * 2
    }
}

fn total[T: Priced](items: [T]) -> int {
    var sum = 0

    for item in items {
        sum += item.price()
    }

    sum
}

print(total([Rope(length: 3), Rope(length: 5)]))
```

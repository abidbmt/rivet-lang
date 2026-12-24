# A `let` that a function makes is on both sides

As one written out is. A client had to make its own beside the server's, under a second name, and every function that both sides run was handed the one or the other. Now the client that reads `field` runs `farm()` itself, and has its own. [Server and client](../../language.md#server-and-client)

```rivet,before
let field = farm()
client let my_field = farm()

fn high(field: Field, at: Vector3) -> number {
    field.ground(at)
}

client {
    print(high(my_field, Vector3.zero))
}

print(high(field, Vector3.zero))
```

```rivet,new
struct Field {
    walls: [Vector3] = []

    fn ground(self, at: Vector3) -> number {
        if self.walls.any(|wall| wall.X == at.X) { 3 } else { 0 }
    }
}

fn farm() -> Field {
    let field = Field()

    for x in 1..4 {
        field.walls.push(Vector3(x * 8, 0, 0))
    }

    field
}

let field = farm()

fn high(at: Vector3) -> number {
    field.ground(at)
}

client {
    print(high(Vector3.zero))
}

print(high(Vector3.zero))
```

Only where each side makes the same. One that rolls a number, reads a clock, an Instance or a `var`, or changes something stays the server's, and the error where a client reads it says which. [The two sides](../errors.md#x-lives-on-the-server-and-this-runs-on-the-client)

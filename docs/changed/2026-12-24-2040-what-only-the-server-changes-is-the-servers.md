# What only the server changes is the server's

A `let` of a struct is on both sides, each its own copy. A top line that changed it through a method, `field.wall(...)`, changed the server's alone: the players had no walls, and nothing said so. Now it is an error where a client reads it, as `list.push(x)` was. [The two sides](../errors.md#x-lives-on-the-server-and-this-runs-on-the-client)

```rivet,before
struct Field {
    walls: [Vector3] = []

    fn wall(self, at: Vector3) {
        self.walls.push(at)
    }
}

let field = Field()
field.wall(Vector3(0, 0, 9))

client {
    print(field.walls.len())
}
```

```rivet
struct Field {
    walls: [Vector3] = []

    fn wall(self, at: Vector3) {
        self.walls.push(at)
    }
}

fn made() -> Field {
    let field = Field()
    field.wall(Vector3(0, 0, 9))
    field
}

let field = made()
client let mine = made()

client {
    print(mine.walls.len())
}

print(field.walls.len())
```

The other way round it is the same: one that the client's code alone changes is the client's. What both sides' code changes, each in its own copy, stays on both. So does what a list or another struct holds too, `Car(shells: [SOLID])`, and what the other side never reads.

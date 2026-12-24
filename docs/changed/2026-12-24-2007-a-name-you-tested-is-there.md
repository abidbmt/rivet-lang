# A name you tested is there

A `let`, a parameter or a loop's name never changes. Still, after `if mate == nil { return }`, each use of `mate` asked for a `!`, or a second name was made for it. Now it is what the test said it is, with nothing more to write. A `var`, a field and a call can change, so there the error says why and writes the `if let`. [A name you tested](../tour/07-nil.md#a-name-you-tested)

```rivet,before
struct Man {
    name: string
    health: int = 100
}

fn heal(mate: Man?) {
    if mate == nil {
        print("nobody is near")
        return
    }

    mate!.health += 40
    print("{mate!.name} has {mate!.health}")
}
```

```rivet,new
struct Man {
    name: string
    health: int = 100
}

fn heal(mate: Man?) {
    if mate == nil {
        print("nobody is near")
        return
    }

    mate.health += 40
    print("{mate.name} has {mate.health}")
}
```

# Values in a pattern stand in their order

`Move(to, from)` swapped the two with no word. A value's own name at another's place is now an error.

```rivet,before
match step {
    Move(to, from) => (to - from).Magnitude
    Rest => 0
}
```

```rivet,new
enum Step {
    Move(from: Vector3, to: Vector3)
    Rest
}

fn length(step: Step) -> number {
    match step {
        Move(from, to) => (to - from).Magnitude
        Rest => 0
    }
}

print(length(.Rest))
```

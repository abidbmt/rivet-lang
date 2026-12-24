# `if let` with several values, and `while let`

```rivet,before
loop {
    let (name, points) = next_row() ?? break
    print(name, points)
}
```

```rivet,new
var rows = [("Ana", 3), ("Bo", 9)]

while let (name, points) = rows.pop() {
    print("{name} {points}")
}
```

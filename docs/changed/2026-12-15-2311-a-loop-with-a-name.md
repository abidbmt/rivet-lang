# A loop with a name

Leaving two loops at once took a flag the outer one tested. [Loops](../tour/04-control-flow.md#loops)

```rivet,before
var missed = false

for wall in walls {
    if missed {
        break
    }
}
```

```rivet,new
let rows = [[1, 2], [3, 0], [5, 6]]

search: for row in rows {
    for n in row {
        if n == 0 {
            print("found it")
            break search
        }
    }
}
```

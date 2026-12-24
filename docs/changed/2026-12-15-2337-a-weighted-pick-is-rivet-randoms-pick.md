# A weighted pick is `rivet.random`'s `pick`

Three games wrote the same loop over weights. A test gives the roll.

```rivet,before
var left = math.random(1, 100)

for find in Find.cases {
    left -= find.weight()

    if left <= 0 {
        return find
    }
}
```

```rivet,new
use rivet.random.{pick}

let finds = ["bottle cap", "old coin"]
let found = pick(finds, |find| if find == "old coin" { 1 } else { 9 }, math.random())
print(found ?? "nothing")
```

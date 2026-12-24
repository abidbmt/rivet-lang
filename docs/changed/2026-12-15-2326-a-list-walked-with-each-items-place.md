# A list walked with each item's place

`for` gave the items or the places, never both. [Lists](../tour/08-collections.md#lists)

```rivet,before
for i in 1..fish.len() {
    print("{i}. {fish[i]}")
}
```

```rivet,new
let fish = ["perch", "carp"]

for (i, name) in fish.enumerate() {
    print("{i}. {name}")
}
```

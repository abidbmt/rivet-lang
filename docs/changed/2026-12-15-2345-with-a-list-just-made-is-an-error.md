# `==` with a list just made is an error

It asks whether two are the same list, so it was always false. The error says what to write. [The same one](../tour/08-collections.md#the-same-one)

```rivet,before
if carried == [] {
    print("nothing carried")
}
```

```rivet,new
let carried: [string] = []

if carried.len() == 0 {
    print("nothing carried")
}
```

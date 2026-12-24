# Every case of an enum is `.cases`

A list of the cases written by hand misses the next one added. Rivet has the list. `rivet fix` takes the old `fn all()` out. [Every case](../tour/06-enums.md#every-case)

```rivet,before
enum Ore {
    Stone
    Iron

    fn all() -> [Ore] {
        [.Stone, .Iron]
    }
}

for ore in Ore.all() {
    print(ore)
}
```

```rivet,new
enum Ore {
    Stone
    Iron
}

for ore in Ore.cases {
    print(ore)
}
```

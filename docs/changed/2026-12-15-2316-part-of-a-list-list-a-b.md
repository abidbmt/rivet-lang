# Part of a list: `list[a..b]`

The last five lines of a feed were copied by a loop. [Lists](../tour/08-collections.md#lists)

```rivet,before
let last: [string] = []

for i in feed.len() - 4..feed.len() {
    last.push(feed[i])
}
```

```rivet,new
let feed = ["a", "b", "c", "d", "e", "f"]
let last = feed[feed.len() - 4..feed.len()]
print(last.join(" "))
```

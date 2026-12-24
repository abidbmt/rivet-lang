# `list.remove`, `list.join`, `map.len` and `map.clear`

```luau,before
table.remove(names, 1)
print(table.concat(names, ", "))
```

```rivet,new
let names = ["Ana", "Bo", "Cy"]
names.remove(1)
print(names.join(", "))

let picks = ["Ana": "red"]
print(picks.len())
picks.clear()
```

# Square brackets for lists, maps and generics

A list and a map look different, and `{` is always a block.

```luau,before
local list: { number } = { 1, 2 }
local map: { [string]: number } = { Ana = 9 }
local empty = {}
```

```rivet,new
let list = [1, 2]
let map = ["Ana": 9]
let empty: [string: int] = [:]
print("{list.len()} {map.len()} {empty.len()}")
```

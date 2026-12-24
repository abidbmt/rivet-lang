# Luau's own library, as Luau types it

`table.find` gave `any` or refused its values. Each now has Luau's own type, and a call Rivet has a method for says so.

```rivet,before
let at = table.find(wares, "lamp", 1)
```

```rivet,new
let wares = string.split("rope,lamp", ",")
print("{wares.contains("lamp")} {string.upper(wares[1])}")
```

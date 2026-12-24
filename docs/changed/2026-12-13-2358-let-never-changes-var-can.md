# `let` never changes, `var` can

```luau,before
local speed = 16
local coins = 0
coins += 1
```

```rivet,new
let speed = 16
var coins = 0
coins += 1
print("{speed} {coins}")
```

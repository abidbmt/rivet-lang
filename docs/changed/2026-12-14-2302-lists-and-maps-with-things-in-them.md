# Lists and maps with things in them

A list can't hold `nil`, and reading past its end stops at that line. [Lists, maps, sets and tuples](../tour/08-collections.md)

```luau,before
local primes = { 2, 3, 5 }
print(primes[9]) -- nil, found much later
```

```rivet,new
let primes = [2, 3, 5]
primes.push(7)
let prices = ["wall": 5, "turret": 20]
print("{primes[4]} {prices["wall"] ?? 0}")
```

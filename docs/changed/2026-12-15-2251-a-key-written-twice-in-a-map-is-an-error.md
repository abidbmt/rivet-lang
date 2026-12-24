# A key written twice in a map is an error

The first value was lost with no word.

```rivet,before
let prices = ["sword": 10, "shield": 8, "sword": 12]
```

```rivet,new
let prices = ["sword": 12, "shield": 8]
print(prices.len())
```

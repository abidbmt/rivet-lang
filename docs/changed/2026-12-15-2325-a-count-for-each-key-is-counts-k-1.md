# A count for each key is `counts[k] += 1`

A missing key counts from 0. A list's place takes `+=` too. [Maps](../tour/08-collections.md#maps)

```rivet,before
bag[ore] = (bag[ore] ?? 0) + 1
```

```rivet,new
let bag: [string: int] = [:]
bag["iron"] += 1
print(bag["iron"] ?? 0)
```

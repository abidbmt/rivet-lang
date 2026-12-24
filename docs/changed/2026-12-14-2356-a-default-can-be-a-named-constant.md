# A default can be a named constant

```rivet,before
struct World {
    max_id: int = 256
}
```

```rivet,new
let MAX_ID = 256

struct World {
    max_id: int = MAX_ID
}

print(World().max_id)
```

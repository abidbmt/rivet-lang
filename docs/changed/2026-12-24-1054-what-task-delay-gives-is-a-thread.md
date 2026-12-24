# What `task.delay` gives is a `thread`

It was `any`, which fits every type, so `let n: int = task.delay(1, spin)` compiled and stopped inside Luau. `after(1) { ... }` stays the form to write. [Types](../../language.md#types)

```rivet,before
let spinning: any = coroutine.running()
```

```rivet,new
let spinning: thread = coroutine.running()
```

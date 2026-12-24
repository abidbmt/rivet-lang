# A default reads another file's number

A default could read a `let` of its own file alone, so a number that several files share was written again in each. Now it reads any `let` the file names with `use`, as long as its value is written out. [Functions](../tour/03-functions.md)

```rivet,before
-- The same number as in body.rivet.
let METRE = 1 / 0.28

struct Arm {
    long: number = 0.56 * METRE
}
```

```rivet,new
-- body.rivet
pub let METRE = 1 / 0.28
```

```rivet
use body.{METRE}

struct Arm {
    long: number = 0.56 * METRE
}

let arm = Arm()
```

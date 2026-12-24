# A function inside a function

```rivet,before
let step = |n: int| print(n)   -- couldn't call itself
```

```rivet,new
fn count_down(from: int) {
    fn step(n: int) {
        if n > 0 {
            print(n)
            step(n - 1)
        }
    }

    step(from)
}

count_down(3)
```

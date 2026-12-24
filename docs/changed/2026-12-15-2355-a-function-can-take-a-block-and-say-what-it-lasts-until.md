# A function can take a block, and say what it lasts until

`every` could wait and end `until` something only because the compiler knew it. Now a function of yours can too. [A function that lasts](../guides/lifetimes.md#a-function-that-lasts)

```rivet,before
fn patrol(stops: [string], at: fn(string), life: Lifetime) {
    spawn until life {
        for stop in stops {
            at(stop)
            await task.wait(5)
        }
    }
}

let round = Lifetime()
patrol(["gate", "tower"], |stop| print(stop), round)
```

```rivet,new
fn patrol(stops: [string], at: block(string)) until life {
    spawn until life {
        for stop in stops {
            await at(stop)
            await task.wait(5)
        }
    }
}

let round = Lifetime()

patrol(["gate", "tower"]) until round |stop| {
    print(stop)
}
```

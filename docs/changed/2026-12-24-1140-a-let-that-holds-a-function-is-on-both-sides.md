# A `let` that holds a function is on both sides

As one of plain values is. A name with a function in it was the server's alone, so a client had to make its own. What the function uses is checked on each side that reads the name. [Server and client](../../language.md#server-and-client)

```rivet,before
struct Rule {
    reach: number
    fits: fn(number) -> bool
}

fn rule() -> Rule {
    Rule(reach: 12, fits: |far| far < 12)
}

client {
    print("{rule().fits(4)}")
}
```

```rivet,new
struct Rule {
    reach: number
    fits: fn(number) -> bool
}

let rule = Rule(reach: 12, fits: |far| far < 12)

client {
    print("{rule.fits(4)}")
}
```

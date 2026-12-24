# `until` a state ends with its case

A timer checked whether its state was still there when it rang, with a count to tell one time from the next. [Until a state](../guides/lifetimes.md#until-a-state)

```rivet,before
gem.drops += 1
let drop = gem.drops

after(12) {
    if gem.drops == drop and gem.hold == .Dropped {
        gem.hold = .Stand
    }
}
```

```rivet,new
enum Hold {
    Stand -> Dropped
    Dropped -> Stand
}

struct Gem {
    hold: Hold = .Stand
}

fn drop(gem: Gem) {
    gem.hold = .Dropped

    after(12) until gem.hold {
        gem.hold = .Stand
    }
}

drop(Gem())
```

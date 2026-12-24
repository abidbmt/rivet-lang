# `any`, `all`, `count`, `first`, `last` and `least` on a list

A list had `find`, `filter` and `contains`. So "is anybody down" was `find(...) != nil`, "how many" was a list made to be counted, and the nearest man was two names set in a loop. Each now has its word, and the Luau is the loop you would write. `least` with a `-` before the number finds the greatest. [Lists](../tour/08-collections.md#lists)

```rivet,before
struct Man {
    name: string
    away: number
    down: bool = false
}

fn who_to_help(men: [Man]) -> Man? {
    if men.find(|man| man.down) == nil {
        return nil
    }

    print("{men.filter(|man| man.down).len()} are down")
    var best: Man? = nil
    var nearest = 60.0

    for man in men {
        if man.down and man.away < nearest {
            best = man
            nearest = man.away
        }
    }

    best
}
```

```rivet,new
struct Man {
    name: string
    away: number
    down: bool = false
}

fn who_to_help(men: [Man]) -> Man? {
    if not men.any(|man| man.down) {
        return nil
    }

    print("{men.count(|man| man.down)} are down")
    men.least(|man| if man.down and man.away < 60 { man.away } else { nil })
}
```

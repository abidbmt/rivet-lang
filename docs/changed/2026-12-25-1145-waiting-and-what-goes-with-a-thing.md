# Waiting, and what goes with a thing

A game that waited worked out the step at which it would be over, and compared steps wherever it asked. The seven large games did so in about 280 places, with `<` in one and `<=` in the next. An `Until` of `rivet.act` holds it. [Until](../../framework/act.md#until)

```rivet,before
use rivet.act.{RATE}

struct Nerve {
    ducks: int = 0
}

let luck = Random()

fn feel(nerve: Nerve, tick: int, shot_at: bool) -> bool {
    if shot_at {
        nerve.ducks = tick + math.floor(2 * RATE * luck.NextNumber(0.6, 1.4))
    }

    tick < nerve.ducks
}
```

```rivet,new
use rivet.act.{Until}

struct Nerve {
    ducks: Until = Until()
}

let luck = Random()

fn feel(nerve: Nerve, shot_at: bool) -> bool {
    if shot_at {
        nerve.ducks.lasts(2 * luck.NextNumber(0.6, 1.4))
    }

    nerve.ducks.runs()
}
```

What a file kept of each soldier or jet lay in a map by its id, and most games never emptied it: who left the F-16 left their jet in the sky. A `beside` goes with its thing. [What a file keeps of each thing](../../framework/act.md#what-a-file-keeps-of-each-thing)

```rivet,before
let strains: [int: Strain] = [:]

fn strain_of(man: Man) -> Strain {
    let strain = strains[man.id] ?? Strain()
    strains[man.id] = strain
    strain
}
```

```rivet,new
use rivet.act.{beside, host, Nothing, Rules, Step, Thing}

struct Near {}

struct Hands {}

struct Strain {
    hard: number = 0
}

type Man = Thing[Near, Nothing, Nothing, Hands]

fn step(_man: Man, _at: Step[Near, Nothing, Nothing, Hands, Nothing]) {}

let arena = host(Rules(near: Near(), own: Nothing(), kept: Nothing(), hands: Hands(), step: step))
let strains = beside(arena.at, |_| Strain())

fn tire(man: Man) {
    strains.of(man).hard += 1
}
```

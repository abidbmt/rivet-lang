# A step names what only the server has, under `if at.server`

A step of `rivet.act` runs on the server and on the player's machine, so naming the server's list of shots in it was an error, also under `if at.server`. A game had to hand the server's functions in, or leave a note in `kept` for a loop of the server's to find. Now what stands under `if at.server` is in no client's code, and names what it needs. [Acting at once](../guides/at-once.md#the-usual-slip)

```rivet,before
struct Work {
    launch: fn(Gunner)
}

fn rules(work: Work?) -> Rules[Nothing, Nothing, Nothing, Hands, string] {
    Rules(
        near: Nothing(),
        own: Nothing(),
        kept: Nothing(),
        hands: Hands(),
        step: |gunner, at| step(gunner, at, work),
    )
}

fn step(gunner: Gunner, at: Now, work: Work?) {
    if gunner.hands.fire.take() {
        if let work = work {
            work.launch(gunner)
        }
    }
}

let field = host(rules(Work(launch: launch)))
client let screen = screen_of(rules(nil), Players.LocalPlayer!, heard)
```

```rivet,new
use rivet.act.{host, screen_of, Nothing, Press, Rules, Step, Thing}

struct Hands {
    fire: Press = Press()
}

type Gunner = Thing[Nothing, Nothing, Nothing, Hands]
type Now = Step[Nothing, Nothing, Nothing, Hands, string]

let shots: [int] = []

fn launch(gunner: Gunner) {
    shots.push(gunner.id)
}

fn step(gunner: Gunner, at: Now) {
    if gunner.hands.fire.take() {
        if at.server {
            launch(gunner)
        }
    }
}

let rules = Rules(near: Nothing(), own: Nothing(), kept: Nothing(), hands: Hands(), step: step)
let field = host(rules)

client let screen = screen_of(rules, Players.LocalPlayer!, |heard| {
    print(heard)
})
```

Without the `if`, the error is at `launch(gunner)`, and says to put it under `if at.server`. A library of your own does the same with a bool marked [`@once`](../../language.md#functions-that-run-again).

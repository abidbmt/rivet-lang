# A number with several causes

<!-- guide 200
job: harm, speed or health made of things worn, wounds and mud: the fight, the tooltip and the reason somebody fell from one place
luau: `WalkSpeed *= 1.1` and later `/= 1.1`, and a tooltip with a sum of its own
-->

A sword gives 20 harm. An edge adds 4, a ring gives 25% more, and a wounded leg lets nobody run faster than 1.6 metres a second. With plain fields, three things break. A buff that ends leaves a rest behind, the tooltip shows another number than the fight counts, and nobody learns why they lost.

`rivet.causes`, part of Rivet's framework, works such a number out from a list of what holds now. The fight, the number on the screen and the lines under it all ask the same place.

## What the causes are

```rivet
use rivet.causes.{Cause, Causes, Change}

enum Measure {
    Harm
    Pace
}

let WORN: Causes[Measure] = Causes(all: || [
    Cause(name: "Whetted edge", changes: [Change(of: .Harm, add: 4)]),
    Cause(name: "Glass ring", changes: [Change(of: .Harm, share: 0.25)]),
    Cause(name: "Oak shield", changes: [Change(of: .Pace, share: -0.04)]),
    Cause(name: "Mud", changes: [Change(of: .Pace, times: 0.7)]),
    Cause(name: "Wounded leg", changes: [Change(of: .Pace, most: 1.6)]),
])
```

- `Measure` names the numbers that anything changes. It is your own enum.
- A `Cause` has a name, for the player, and may change several numbers.
- `Causes(all: || [...])` takes a function, so that the server and every client each make their own.

A game with a list of items already makes its causes from that: `Causes(all: || ITEMS.map(|item| Cause(name: item.name, changes: item.changes)))`.

A `Change` says how, and the order is always this one, whatever was put on first:

| Written | What it does | Two of them |
|---|---|---|
| `add: 4` | 4 more | add up |
| `share: 0.25` | 25% more of what the adds made | add up: 0.25 and 0.2 are 0.45 |
| `times: 0.7` | the whole of it times 0.7 | one after the other: 0.7 and 0.5 are 0.35 |
| `least: 1`, `most: 1.6` | never below, never above | the tighter counts, and `most` over `least` |

Use `share` for what a player collects, so that five rings don't multiply. Use `times` for what must bite however much they wear, such as mud.

## Ask for the number

What holds now is a list of places in `WORN`. Nothing is put on a number or taken off it:

```rivet
let sword = 20
let holds = [2, 1]      -- the ring and the edge

print(WORN.total(holds, .Harm, sword))
print(WORN.total([], .Harm, sword))
```

```text
$ rivet run main.rivet
30
20
```

In Luau, the usual way changes the number itself, and changes it back:

```luau
local pace = 5.4
pace *= 1.1 -- boots on
pace *= 0.7 -- into the mud
pace /= 1.1 -- boots off
pace /= 0.7 -- out of the mud
print(pace == 5.4) -- false: 5.400000000000001
```

Here the same list gives the same number to the last digit, in whatever order its causes came, and an empty list gives the number you began with.

An answer is remembered, so many may ask often: about 0.3 microseconds with three causes.

## Show what it is made of

`sum` gives the same number with its parts, and `shown` writes them for a screen:

```rivet
fn tooltip(holds: [int]) -> string {
    let (total, lines) = WORN.sum(holds, .Harm, sword).shown(places: 1)
    "{total} harm: {lines.map(|line| "{line.text} {line.from}").join(", ")}"
}

print(tooltip(holds))
```

```text
$ rivet run main.rivet
30
20
30.0 harm: 20.0 yours, +4.0 Whetted edge, +6.0 Glass ring
```

The lines always add up to the total shown, also when each is rounded. For a number kept in studs and shown in metres, give `unit: 0.28`. A cause that changes nothing has no line.

## For a while, and while standing somewhere

What holds is worked out from what your game knows anyway: a list of things worn, a wound, a place, a clock. Write that once, in one function:

```rivet
struct Runner {
    wears: [int] = []
    wounded: bool = false
    in_mud: bool = false

    -- Until when the feast lasts.
    fed: Moment? = nil
}

let MUD = 4
let LEG = 5

fn holds_of(runner: Runner) -> [int] {
    let holds = runner.wears.copy()

    if runner.in_mud {
        holds.push(MUD)
    }

    if runner.wounded {
        holds.push(LEG)
    }

    holds
}

fn pace(runner: Runner) -> number {
    WORN.total(holds_of(runner), .Pace, 5.4)
}

test("whoever is out of the mud runs as before") {
    let runner = Runner(wears: [3])
    let before = pace(runner)
    runner.in_mud = true
    expect(pace(runner) < before)
    runner.in_mud = false
    expect(pace(runner) == before)
}
```

A cause that ends has no line of code that takes it off, so none can be forgotten.

In a step of [`rivet.act`](at-once.md) keep what holds in the thing's `near`: worn things, `wounded`, a `Since` for a feast. Each side works the number out from that, so both have the same one, and when the step goes back, the causes go back with it. Don't send the number.

## Say why

A number of one moment, such as a blow, needs no list. A `Sum` takes its causes in the order you write them:

```rivet
use rivet.causes.{Sum}

fn harm_of(open: bool, shield: bool) -> Sum {
    let sum = WORN.sum(holds, .Harm, sword, "the skeleton's cut")

    if open {
        sum.times("you stood open", 1.5)
    }

    if shield {
        sum.times("your shield", 1 / 3)
    }

    sum
}

let (took, why) = harm_of(true, false).shown()
print("{took}: {why.map(|line| "{line.text} {line.from}").join(", ")}")
```

```text
$ rivet run main.rivet
30
20
30.0 harm: 20.0 yours, +4.0 Whetted edge, +6.0 Glass ring
45: 20 the skeleton's cut, +4 Whetted edge, +6 Glass ring, +15 you stood open
```

`total` is the harm that the fight takes. There are also `add`, `at_least`, `at_most`, and `to("the front plate", 640)` for a number that your own rule worked out, such as a shell's speed behind each plate.

Send what went into the sum, not its words: who struck, with which blow, whether the shield was up. The screen makes the same sum from that. The [crypt](../../examples/crypt/why.rivet) does it: whoever falls reads what the last blows were.

## Many numbers at once

A fighter's step may read ten numbers of what they wear. Make the whole table once, and let `Answers` remember it:

```rivet
use rivet.causes.{Answers}

struct Fighter {
    harm: number
    pace: number
}

let KINDS = [Fighter(harm: 20, pace: 5.4), Fighter(harm: 34, pace: 3)]

let DRESSED: Answers[Fighter] = Answers(make: |worn, kind| Fighter(
    harm: WORN.total(worn, .Harm, KINDS[kind].harm),
    pace: WORN.total(worn, .Pace, KINDS[kind].pace),
))

print(DRESSED.find([1, 3], 2).harm)
```

`make` runs once for each list and kind, and again a second later at the soonest, so a number you [change while you play](tuning.md) shows. It may read only what it is given and what never changes. Never change what `find` gives you: the next one who asks gets the same table.

## When a plain field is right

Most numbers have one cause. Health that goes down, coins, a timer, a door's angle: write `health -= harm`. Use this when at least two causes meet in one number and one of them can end, or when a player should read what the number is made of.

An ore that is worth 1.5 times as much behind each machine is a plain field too. Nothing there ends.

## Where to go next

- [Acting at once](at-once.md), for the step that both sides run.
- [Screens](screens.md), to show the lines.
- [Change a number while you play](tuning.md).

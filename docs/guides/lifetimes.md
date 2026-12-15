# Lifetimes and cleanup

A round makes parts, connects handlers and starts timers. When the round ends, all of it must go, or the next round runs with the last one's handlers still firing. In Luau, that is a Maid, Janitor or Trove you fill by hand and remember to clean. In Rivet, a handler, timer or thread says what it ends with, and the compiler makes sure it says.

Three tools:

- **`until x`** ends a handler, timer or `spawn` block with an Instance or a `Lifetime`.
- **A `Lifetime`** is something code ends: a round, a power-up, a menu being open.
- **`defer`** runs a block when the block it is in ends, however it ends.

## until an Instance

`until arena` ends the handler, timer or thread when `arena` is destroyed:

```rivet
fn start_match(seconds: int) {
    let arena = Folder(Name: "Arena", Parent: workspace)

    on RunService.Heartbeat until arena |dt| {
        print(dt)
    }

    after(seconds) until arena {
        print("time is up")
    }

    every(10) until arena {
        print("ten seconds more")
    }

    spawn until arena {
        await task.wait(seconds)
        arena.Destroy()
    }
}
```

Inside a function, a handler on an event that never ends, such as a service's or `workspace`'s, must say `until`, or it is a compile error: each call would add one more. So must an `every`, which never ends by itself, and any function that lasts `until` (below). A handler on an Instance's own event, `part.Touched`, ends with the Instance, so it needs no `until`.

Roblox tells Rivet of a destroy at the end of the moment it happened in, since signals are deferred, so a handler already due in that moment still runs once.

## A Lifetime

`Lifetime()` makes one. `until life` ties a handler, timer or thread to it, `on life.ended` runs once it ends, and `life.end()` ends it:

```rivet
fn light_up(lamp: Model, lit: Lifetime) {
    let glow = PointLight(Parent: lamp)

    on RunService.Heartbeat until lit {
        glow.Brightness = 1 + math.sin(os.clock() * 4)
    }

    on lit.ended {
        glow.Destroy()
    }
}

fn switch_lamp(lamp: Model, button: ClickDetector) {
    var lit: Lifetime? = nil

    on button.MouseClick {
        if let now = lit {
            now.end()
            lit = nil
        } else {
            let fresh = Lifetime(within: lamp)
            light_up(lamp, fresh)
            lit = fresh
        }
    }
}
```

`Lifetime(within: lamp)` also ends when `lamp` is destroyed, or when another `Lifetime` it is within ends. What is tied to one ends last tied first, the lifetimes within it end too, and ending it again does nothing. Anything tied to it after it ended ends at once: a `spawn` block never starts, and an `ended` block runs.

## until a state

A state machine's place, a struct's field or a top-level `var` whose enum says where each case goes ([the tour](../tour/06-enums.md#states-that-go-somewhere)), is something to tie to as well. `until gem.hold` ends a handler, timer or `spawn` block when the place is set again, to any case, its own too:

```rivet
enum Hold {
    Stand -> Carried
    Carried(by: Player) -> Dropped
    Dropped(at: Vector3) -> Carried | Stand
}

struct Gem {
    part: Part
    hold: Hold = .Stand
}

fn drop(gem: Gem) {
    match gem.hold {
        Carried(_) => {
            let at = gem.part.Position
            gem.hold = .Dropped(at)

            after(12) until gem.hold {
                gem.hold = .Stand
            }
        }
        Stand | Dropped(_) => {}
    }
}
```

A gem dropped goes back to its stand after 12 seconds, unless someone picks it up first: picking it up moves it to `Carried`, which ends the timer. In Luau that is a counter or a flag set on pick-up and read when the timer fires. Inside the block Rivet knows the case, `Dropped`, so the move to `Stand` is checked before the game runs.

## defer

`defer` runs its block when the block it is in ends: at its last line, at a `return`, `break` or `continue`, at a `?? return` or `try` that leaves, at a stop, or when `until` ends its thread.

```rivet
fn shield(character: Model, arena: Folder) {
    spawn until arena {
        let bubble = ForceField(Parent: character)

        defer {
            bubble.Destroy()
        }

        await task.wait(10)
    }
}
```

The bubble goes after 10 seconds, or as soon as the arena does, whichever is first. Several `defer`s run last first. A `defer` can't wait, nothing in it leaves it, and it goes inside a function, handler, timer or `spawn` block, never straight in the top level, which ends while the game goes on.

## A function that lasts

A function that starts something which outlasts its call says so, `until life` after its values. Inside, `life` is what the call's `until` names, as a `Lifetime`, and what the function starts is tied to it. A function given lines after its call takes them as a `block`, its last value, and runs them with `await`:

```rivet
fn patrol(stops: [string], seconds: number, at: block(string)) until life {
    spawn until life {
        loop {
            for stop in stops {
                await at(stop)
                await task.wait(seconds)
            }
        }
    }
}

fn guard_arena() {
    let arena = Folder(Name: "Arena", Parent: workspace)

    patrol(["gate", "tower"], 5) until arena |stop| {
        print("the guard is at the {stop}")
    }
}
```

The call reads like `every`, and is checked like it: inside a function, a call without `until` is a compile error, and `life.end()` inside `patrol` is one too, since the life is the caller's. `every` itself is written this way, in Rivet's framework. A stop in the lines given ends that run alone, and the patrol goes on.

## Which to use

- Something made for an Instance's life, such as a handler on a part or a sound in a model: nothing, or `until` the Instance.
- Something made for a stretch of time that code decides, such as a round or a power-up: a `Lifetime`, ended by `life.end()`.
- Something that belongs to one state of a thing, such as a dropped gem's way home: `until` the state's place.
- Something one thread holds while it runs: `defer`.
- A function that starts something for its caller: `until life` after its values, and the caller says what it lasts until.

## Where it is in the reference

[language.md, Waiting and lifetimes](../../language.md#waiting-and-lifetimes).

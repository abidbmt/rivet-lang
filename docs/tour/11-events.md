# 11. Events and waiting

## on

`on` runs its block each time an event fires, with the event's values named between bars:

```rivet
let pad = Part(
    Name: "Pad",
    Size: Vector3(8, 1, 8),
    Anchored: true,
    Parent: workspace,
)

on pad.Touched |hit| {
    print("{hit.Name} touched the pad")
}

on pad.entered |player| {
    print("{player.Name} stepped on the pad")
}

on Players.PlayerAdded |player| {
    print("{player.Name} is joining")
}

on Players.entered |player| {
    print("{player.Name} can play")
}
```

`Touched` is Roblox's: it fires for every part that bumps the pad, many times a step. `entered` is Rivet's: it runs once when a player's body comes into the pad, and not again until they step off. It runs the same off Roblox, so a test can play it.

`PlayerAdded` is Roblox's too: it fires as a player starts joining, while their device may still be loading, or showing a pre-roll ad. `Players.entered` runs once they can play, so that is where play starts. `Players.playing()` is who can play now.

A handler can leave out values it doesn't use, or all of them. An event a method gives works the same:

```rivet
on pad.GetPropertyChangedSignal("Color") {
    print("the pad is a new colour")
}
```

## Timers

`after(n)` runs its block once, `n` seconds later. The code after it goes on at once.

```rivet
on Players.entered |player| {
    after(5) {
        print("{player.Name} has been here 5 seconds")
    }
}
```

`every(n)` runs its block every `n` seconds, the first `n` seconds on:

```rivet
every(1) {
    pad.Transparency = if pad.Transparency == 0 { 0.5 } else { 0 }
}
```

It keeps its schedule from where it started: each turn runs in the first frame after it is due, so after a minute it has run 60 times, and the 60th is as close to the minute as the first was to a second. A loop that waits a second after each turn falls behind by up to a frame each time, half a second over 40 turns. A turn that stops ends that turn alone; the next still runs. `every` is written in Rivet, in Rivet's framework, and a function of yours can take lines after its call the same way ([lifetimes](../guides/lifetimes.md#a-function-that-lasts)).

## Waiting

Some calls wait: a data store's answer, `task.wait`, a model streaming in. While one waits, other code runs, so when it comes back the world may have changed: the player may have left, the part may be gone. In Luau nothing marks such a call. In Rivet each one is written with `await`, so you can see every place the world can change under you:

```rivet
fn count_down(seconds: int) {
    var left = seconds

    while left > 0 {
        print(left)
        await task.wait(1)
        left -= 1
    }
}
```

A function whose lines wait can wait itself, so its calls are written with `await` too. Leaving out an `await` is a compile error:

```rivet,fails
fn rest() {
    await task.wait(2)
}

fn round() {
    rest()
}
```

```text
main.rivet:6:5: error[await]: `rest` can wait, and other code runs meanwhile: write `await` before the call
  6 |     rest()
    |     ^^^^^^
```

## spawn

`spawn` runs its block on a thread of its own, at once, so the lines after it go on while it waits:

```rivet
spawn {
    await count_down(3)
    print("go")
}
```

## Waiting for what isn't there yet

A character's parts, a model streaming in to a client, a player's `Backpack`: some things arrive a moment after you'd like. `await x as? T` waits until `x` holds every child that `T` names:

```rivet
on Players.PlayerAdded |player| {
    on player.CharacterAdded |body| {
        let character = await body as? Character ?? return
        character.Humanoid.WalkSpeed = 20
    }
}
```

It gives `nil` if `body` is destroyed first, so a wait never outlives what it waits on, and one that waits more than 5 seconds warns once, naming its line and what is missing. Compare Luau's `WaitForChild`, which can wait forever.

## Handlers that end

A handler lives as long as its event, so a handler made inside a round, a life or a match must end with it. `until x` ends a handler, timer or `spawn` block when the Instance `x` is destroyed:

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

Rivet makes you say it: a handler inside a function, on an event that never ends, is a compile error without `until`, and so is an `every`, since each call would add one more and none would ever go.

```rivet,fails
fn start_match() {
    on RunService.Heartbeat |dt| {
        print(dt)
    }
}
```

```text
main.rivet:2:8: error[event]: this event never ends, and these lines can run more than once: each run adds a handler, and none is ever removed
  2 |     on RunService.Heartbeat |dt| {
    |        ^^^^^^^^^^^^^^^^^^^^
   help: say when it ends, as in `on RunService.Heartbeat until arena |dt| { }`, or move it to the top level
```

This is the work Maid, Janitor and Trove do in Luau, as part of the language. [Lifetimes and cleanup](../guides/lifetimes.md) has the rest: a `Lifetime` that code ends, `on life.ended`, an Instance made `until` one, and `defer`.

## When something stops

A stop in a handler, timer, `spawn` or remote is shown with the Rivet lines it passed through and where its thread started, not the Luau's:

```text
rules.rivet:129: an int // by 0
  at rules.rivet:129, in share
  at market.rivet:27, in share_chest
  in the `spawn` at market.rivet:73
```

On the server, it also lists the last remote calls the server heard, with who sent them, so a bug that needs two players can be played again.

Next: [server and client](12-server-client.md).

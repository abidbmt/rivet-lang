# Many things at once

<!-- guide 210
job: thousands of bullets, motes or enemies
luau: one table per field by hand, pools
-->

Bullets, sparks, motes, enemies: things a game makes by the thousand. In Rivet they are what one of them is, a `struct`, and a list:

```rivet
struct Spark {
    at: Vector3
    speed: Vector3 = Vector3(0, 10, 0)
    age: number = 0
}

let sparks: [Spark] = []
```

```luau,beside
-- One list a field, kept in step by hand, since a table with names for each spark is slow
local sparkAt: { Vector3 } = {}
local sparkSpeed: { Vector3 } = {}
local sparkAge: { number } = {}
local sparks = 0
```

In Luau, a table with names for each spark is slow to walk, so fast Luau keeps one list per field, by hand. Rivet writes the fast Luau for you: a struct is an array there, `spark[1]` for `spark.at`, and a list whose things nobody else holds is one list per field.

## Adding, stepping and taking out

`push` adds one. `retain` goes over them all once: what its function does to each is done on the way, and one it gives `false` for is taken out.

```rivet
on RunService.Heartbeat |dt| {
    sparks.push(Spark(at: Vector3(0, 5, 0)))

    sparks.retain(|spark| {
        spark.age += dt
        spark.at += spark.speed * dt
        spark.age < 3
    })
}
```

```luau,beside
local RunService = game:GetService("RunService")

local function addSpark(at: Vector3)
	sparks += 1
	sparkAt[sparks] = at
	sparkSpeed[sparks] = Vector3.new(0, 10, 0)
	sparkAge[sparks] = 0
end

RunService.Heartbeat:Connect(function(dt)
	addSpark(Vector3.new(0, 5, 0))
	local kept = 0

	for i = 1, sparks do
		local age = sparkAge[i] + dt
		local speed = sparkSpeed[i]

		if age < 3 then
			-- Spark i stays: it moves up into the gaps, in every list
			kept += 1
			sparkAt[kept] = sparkAt[i] + speed * dt
			sparkSpeed[kept] = speed
			sparkAge[kept] = age
		end
	end

	for i = kept + 1, sparks do
		sparkAt[i], sparkSpeed[i], sparkAge[i] = nil, nil, nil
	end

	sparks = kept
end)
```

`return false` ends one's turn early, as soon as it is done, and `return true` keeps it:

```rivet
fn blow_out(at: Vector3) {
    sparks.retain(|spark| {
        if (spark.at - at).Magnitude < 8 {
            return false
        }

        spark.speed += Vector3(0, 1, 0)
        true
    })
}
```

What the function pushes into the list stays, and is met the next time. A step that takes nothing out is a plain loop, `for spark in sparks { ... }`, and `sparks.len()` counts them.

A field left out is an error, and so is a thing of one kind in another's list. With lists by hand, the first leaves a hole in one list, so `#moteSpeed` is no longer how many motes there are; the second moves another mote's values under this one, and shows as dust in the wrong place frames later:

```rivet,fails
struct Star {
    at: Vector3
}

struct Mote {
    at: Vector3
    speed: Vector3
}

let motes: [Mote] = []
motes.push(Mote(at: Vector3(0, 0, 0)))
motes.push(Star(at: Vector3(0, 90, 0)))
```

```text
main.rivet:11:12: error[values]: `Mote` needs `speed`
  11 | motes.push(Mote(at: Vector3(0, 0, 0)))
     |            ^^^^^^^^^^^^^^^^^^^^^^^^^^
main.rivet:12:12: error[wrong-type]: expected Mote, and this is Star
  12 | motes.push(Star(at: Vector3(0, 90, 0)))
     |            ^^^^^^^^^^^^^^^^^^^^^^^^^^^
```

## One that others keep

A squad, a target or a driver keeps an enemy by name: `foe: Soldier? = nil`. Taking the enemy out of its list doesn't make the others forget it, so it says itself that it is out, and who keeps one asks:

```rivet
struct Soldier {
    at: Vector3
    health: number = 100
    fallen: bool = false
    foe: Soldier? = nil
}

let army: [Soldier] = []

fn step_army(foes: [Soldier]) {
    army.retain(|one| {
        if one.health <= 0 {
            one.fallen = true
            return false
        }

        if one.foe?.fallen ?? true {
            one.foe = foes.least(|other| (other.at - one.at).Magnitude)
        }

        true
    })
}
```

A screen that shows one goes on showing it [until its `var` is set](screens.md#lists-and-choices-for-if-and-match-in-the-tree).

## Where they live

The list lives on the server, or on each client with `client let`. A client's own sparks are made there, and nothing about them is sent:

```rivet
client let glows: [Spark] = []

client {
    glows.push(Spark(at: Vector3(0, 5, 0)))
}
```

## How fast

One step of all of them on Roblox's servers, not native (25 December 2026). A server has 16.7 ms for each:

| | One step |
|---|---|
| 1,000 things in one loop | 0.04 ms |
| 10,000 things in one loop | 0.42 ms |
| 50,000 things in one loop | 2.3 ms |
| 50,000 enemies, each handed to a function, three kept by name | 2.0 ms |
| 1,600 units at war, the whole game's step ([the frontier](../../examples/frontier/README.md)) | 4.7 ms |

This is their step alone. What shows them, a Part or a light each, is measured apart ([a smooth picture](smooth.md)). [bench/targets](../../bench/targets/README.md) measures the same work against careful hand-written Luau.

## Where it is in the reference

[language.md, Lists](../../language.md#lists).

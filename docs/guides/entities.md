# Many things at once

<!-- guide 210
job: thousands of bullets, motes or enemies
luau: one table per field by hand, pools
-->

Bullets, motes, sparks, enemies: things a game makes by the thousand each second and throws away. As one Luau table each, they are slow to walk and leave garbage the collector must sweep, so fast Luau keeps one list per field, by hand, with a free list for the gaps. That is what an `entity struct` writes for you.

```rivet
entity struct Spark {
    at: Vector3
    speed: Vector3 = Vector3(0, 10, 0)
    age: number = 0
}
```

```luau,beside
-- One list a field, kept in step by hand: fast, since nothing is made per spark
local sparkAt: { Vector3 } = {}
local sparkSpeed: { Vector3 } = {}
local sparkAge: { number } = {}
local sparks = 0
```

Each field is one column, so a hundred thousand sparks are three tables, and a spark keeps its place while it lives: nothing new for the collector each frame.

## Adding, walking and removing

```rivet
on RunService.Heartbeat |dt| {
    Spark.add(at: Vector3(0, 5, 0))

    for spark in Spark {
        spark.age += dt

        if spark.age > 3 {
            Spark.remove(spark)
            continue
        }

        spark.at += spark.speed * dt
    }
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
	local i = 1

	while i <= sparks do
		sparkAge[i] += dt

		if sparkAge[i] > 3 then
			-- Spark i goes: the last one moves into its place, in every list
			sparkAt[i], sparkSpeed[i], sparkAge[i] = sparkAt[sparks], sparkSpeed[sparks], sparkAge[sparks]
			sparkAt[sparks], sparkSpeed[sparks], sparkAge[sparks] = nil, nil, nil
			sparks -= 1
			continue -- i again, since another spark is there now
		end

		sparkAt[i] += sparkSpeed[i] * dt
		i += 1
	end
end)
```

`Spark.add(...)` gives a handle, a whole number never used again, with the fields given and the defaults. `Spark.remove(x)` takes one out, and does nothing for one already out. `for x in Spark` goes over every one, in no set order: one removed is skipped, and one added during the loop may take a removed one's place and be visited. A loop over them can't wait.

`Spark.has(x)` asks whether one is still there, and `Spark.len()` counts them. Reading or setting a field of one removed stops, naming the line, rather than reading another spark's value. A screen that shows one that is removed [keeps its last words](screens.md#lists-and-choices-for-if-and-match-in-the-tree).

```rivet
let first = Spark.add(at: Vector3(0, 0, 0))
print("{Spark.len()} sparks, the first still here: {Spark.has(first)}")
```

A field left out is an error, and so is a handle of one kind given to another. With lists by hand, the first leaves a hole in one list, so `#moteSpeed` is no longer how many motes there are; the second moves another mote's values under this one, and shows as dust in the wrong place frames later:

```rivet,fails
entity struct Star {
    at: Vector3
}

entity struct Mote {
    at: Vector3
    speed: Vector3
}

let star = Star.add(at: Vector3(0, 90, 0))
Mote.add(at: Vector3(0, 0, 0))
Mote.remove(star)
```

```text
main.rivet:11:1: error[values]: `Mote.add` needs `speed`, which has no default
  11 | Mote.add(at: Vector3(0, 0, 0))
     | ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
main.rivet:12:13: error[wrong-type]: expected Mote, and this is Star
  12 | Mote.remove(star)
     |             ^^^^
```

## Or a list of structs

A list of plain structs holds thousands too, since Rivet writes each struct as an array in the Luau, `mob[1]` for `mob.at`. Which one is faster depends on who else holds the things. One step on Roblox's servers (25 December 2026), of 50,000 enemies in the first two rows:

| | `entity struct` | List of structs |
|---|---|---|
| One loop does it all, and nobody else holds one | **1.1 ms** | 2.3 ms |
| Each is handed to a function, and three are kept by name | 4.3 ms | **2.0 ms** |
| A whole game's step: 1,600 units at war ([the frontier](../../examples/frontier/README.md)) | 5.8 ms | **4.7 ms** |

So sparks, motes and bullets are an `entity struct`: they come and go by the thousand, and leave the collector nothing to sweep. Soldiers, enemies and cars are a list of structs: a squad, a target or a driver keeps one by name. Below some thousands it matters little, 0.02 ms against 0.04 for 1,000 things in one loop: take whichever reads better.

```rivet
struct Soldier {
    at: Vector3
    foe: Soldier? = nil
}

let army: [Soldier] = []

fn aim(one: Soldier, others: [Soldier]) {
    one.foe = others.least(|other| (other.at - one.at).Magnitude)
}
```

## Where they live

On the server, or on each client with `client entity struct`. They can't be saved or sent through a remote: send what they hold. They have [no methods yet](../not-yet.md#a-method-on-an-entity-or-a-tag): write a function.

```rivet
client entity struct Glow {
    life: number = 1
}

client {
    let glow = Glow.add()
    glow.life -= 0.5
}
```

## How fast

The 50,000-enemy step, `bench/wave-step`, and 50,000 motes coming and going, are measured against careful hand-written Luau doing the same work; [bench/targets](../../bench/targets/README.md) has the targets and the results.

## Where it is in the reference

[language.md, Entities](../../language.md#entities).

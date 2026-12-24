# A big game's files

<!-- guide 290
job: one job a file, the numbers in one place, rules that know little
luau: ModuleScripts, load order, a `Utils` that grows
-->

A small game is one `main.rivet`. When it grows, what gets hard is not the size but finding things: where is the reload, and what else breaks if I change it? This guide shows how [the farm](../../examples/farm), a rifle fight, is laid out. On 24 December 2026 it was 30 files and 5,663 lines.

How files, `pub` and `use` work is in [Files and packages](../tour/13-files.md).

## One job each

A file has one job, and you can say it in a line. The farm's README is that list:

| File | What it holds |
|---|---|
| `numbers.rivet` | Every number that tunes the feel |
| `soldier.rivet` | What a soldier is, and who knows what of them |
| `walk.rivet` | Walking, running, crouching, leaning, stairs and climbing |
| `gun.rivet` | The carbine: the trigger, the kick, the magazine |
| `bullet.rivet` | A bullet's flight |
| `harm.rivet` | What a hit does |
| `keys.rivet` | The controls |
| `view.rivet` | The camera at the soldier's eye |
| `sounds.rivet` | The sounds |
| `main.rivet` | Starts it all |

If the line needs an "and" between two things that change for different reasons, it is two files. If two files always change together, it is one. Name a file for what a player would call it, `gun`, not for what kind of code it is, `utils` or `manager`: nobody looks for a reload in `utils`.

There are no folders for server and client. The gun's rules run on both sides, and the compiler knows which line may run where. Split by job, and a change to the gun stays in the gun's file.

The rest of this page makes a small gun the same way, in five files.

## Numbers in one place

While `rivet dev` runs, you can [change each of these as you play](tuning.md).

```rivet
-- numbers.rivet
pub struct Shooting {
    rounds: int = 30
    per_minute: number = 700
    speed: number = 880    -- metres a second
}

pub struct Harm {
    head: int = 100
    body: int = 45
}

pub struct Numbers {
    shooting: Shooting = Shooting()
    harm: Harm = Harm()
}

pub synced var numbers = Numbers()
```

```luau,beside
-- ReplicatedStorage/Numbers.luau
local Numbers = {
	shooting = {
		rounds = 30,
		perMinute = 700,
		speed = 880, -- metres a second
	},
	harm = {
		head = 100,
		body = 45,
	},
}

-- Read by both sides. A change on the server while the game runs doesn't reach the clients.
return Numbers
```

Who tunes the game opens one file and needs to know no other. Each number has a name and its unit. As a `synced var` they can change while the game runs, and every screen follows.

A number only one file needs, such as how long the bolt takes, stays in that file, as a `let` at its top.

## Rules that know little

`bullet.rivet` moves a bullet. It knows no player, no gun and no Instance:

```rivet
-- bullet.rivet
use numbers.{numbers}

let FALL = 9.81    -- metres a second, each second

pub struct Flight {
    at: Vector3
    velocity: Vector3
}

pub fn shot(from: Vector3, way: Vector3) -> Flight {
    Flight(at: from, velocity: way.Unit * numbers.shooting.speed)
}

pub fn fly(flight: Flight, dt: number) {
    flight.velocity -= Vector3(0, FALL * dt, 0)
    flight.at += flight.velocity * dt
}

test("a bullet falls while it flies") {
    let flight = shot(Vector3.zero, Vector3(0, 0, -1))

    for _ in 1..60 {
        fly(flight, 1 / 60)
    }

    expect(flight.at.Z < -879)
    expect(math.abs(flight.at.Y + 4.99) < 0.1)
}
```

```luau,beside
-- ReplicatedStorage/Bullet.luau
local Numbers = require(script.Parent.Numbers)

export type Flight = { at: Vector3, velocity: Vector3 }

local FALL = 9.81
local Bullet = {}

function Bullet.shot(from: Vector3, way: Vector3): Flight
	return { at = from, velocity = way.Unit * Numbers.shooting.speed }
end

function Bullet.fly(flight: Flight, dt: number)
	flight.velocity -= Vector3.new(0, FALL * dt, 0)
	flight.at += flight.velocity * dt
end

return Bullet
```

Such a file is easy to test, and its test stands in it, under what it tests. Put as much of the game as you can in files like this one.

`FALL` has no `pub`, so no other file sees it. Give `pub` only to what another file needs: that is what you must be careful with when you change it. The rest you can change freely.

## Hand it in

The gun fires. What a bullet then does to somebody is another file's job, and only the server's. If `gun.rivet` used `harm.rivet`, a change to the harm could break the gun. So the gun is handed what to do with a shot:

```rivet
-- gun.rivet
use bullet.{Flight, shot}
use numbers.{numbers}

pub struct Gun {
    fired: int = 0
    next: number = 0
}

pub fn pull(gun: Gun, now: number, from: Vector3, way: Vector3, launch: fn(Flight)) {
    if gun.fired == numbers.shooting.rounds or now < gun.next {
        return
    }

    gun.fired += 1
    gun.next = now + 60 / numbers.shooting.per_minute
    launch(shot(from, way))
}

test("a held trigger fires no faster than the gun") {
    let gun = Gun()
    var shots = 0

    for tick in 0..59 {
        pull(gun, tick / 60, Vector3.zero, Vector3(0, 0, -1), |_| { shots += 1 })
    }

    expect(shots >= 10 and shots <= 12)
    expect(gun.fired == shots)
}
```

```luau,beside
-- ReplicatedStorage/Gun.luau
local Bullet = require(script.Parent.Bullet)
local Numbers = require(script.Parent.Numbers)

export type Gun = { fired: number, next: number }
local Gun = {}

function Gun.new(): Gun
	return { fired = 0, next = 0 }
end

function Gun.pull(gun: Gun, now: number, from: Vector3, way: Vector3, launch: (Bullet.Flight) -> ())
	if gun.fired == Numbers.shooting.rounds or now < gun.next then
		return
	end

	gun.fired += 1
	gun.next = now + 60 / Numbers.shooting.perMinute
	launch(Bullet.shot(from, way))
end

return Gun
```

The test hands in a function that counts, and needs no enemy to shoot at. In the farm the same `gun.rivet` runs on the player's own machine, where a shot only shows, and on the server, where it can kill.

The farm does the same with what a soldier's doings sound like: the arena keeps a list of functions, and each file that plays or shows something adds its own. The arena doesn't know what listens.

## `main.rivet` puts it together

```rivet
-- harm.rivet
use bullet.{Flight}

pub var flying: [Flight] = []

pub fn launch(flight: Flight) {
    flying.push(flight)
}
```

```rivet
use bullet.{fly}
use gun.{Gun, pull}
use harm.{flying, launch}

player struct Shooter {
    gun: Gun = Gun()
}

input struct Keys {
    @keys(.MouseLeftButton, .ButtonR2)
    @limit(per_second: 12)
    fire: Aim
}

on Keys.fire.Pressed |player, aim| {
    let shooter = Shooter.of(player) ?? return
    let eye = player.Character?.Head?.Position ?? return
    pull(shooter.gun, os.clock(), eye, aim.at - eye, launch)
}

on RunService.Heartbeat |dt| {
    for flight in flying {
        fly(flight, dt)
    }

    flying.retain(|flight| flight.at.Y > -50)
}
```

```luau,beside
-- ServerScriptService/Main.server.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Bullet = require(ReplicatedStorage.Bullet)
local Harm = require(ServerScriptService.Harm)
local Shots = require(ServerScriptService.Shots) -- the remote, its checks, and a gun for each player

Shots.start(Harm.launch)

RunService.Heartbeat:Connect(function(dt)
	for i = #Harm.flying, 1, -1 do
		local flight = Harm.flying[i]
		Bullet.fly(flight, dt)

		if flight.at.Y <= -50 then
			table.remove(Harm.flying, i)
		end
	end
end)
```

`main.rivet` only starts things and hands them to each other. Read it first in a game you don't know: it says what there is. The farm's is 46 lines.

All five are one game, and every test in them runs:

```text
$ rivet test range
ok    a bullet falls while it flies
ok    a held trigger fires no faster than the gun
2 tests: 2 passed, 0 failed
```

## What the compiler keeps for you

- **No load order.** A file runs after the files it uses. In Luau, two modules that `require` each other fail when the game starts; in Rivet, functions and types can be used both ways round.
- **A name that isn't there, or isn't for you, is an error** where you ask for it:

```rivet,fails
use rivet.hits.{params}
```

```text
main.rivet:1:17: error[files]: `params` is not `pub` in rivet/hits.rivet
  1 | use rivet.hits.{params}
    |                 ^^^^^^
   help: mark it `pub` there for other files to use it
```

- **A change shows where it matters.** Give `pull` one more value, and each call in the game that lacks it is an error, in every file at once. In the editor, rename works across all files.
- **`rivet doc my-game`** lists what each file has, with the comment above it. Write that comment for somebody who will not read the code.

## When a file gets too long

There is no right length. Split when you scroll past one half to work in the other. The farm's longest, `played.rivet`, is 893 lines that play the game by a script for its tests, so it stands on its own. `bots.rivet` is 705, since thinking is one job with many parts. Most are under 200.

## Where to go next

- [Working in a team](teams.md): the same files, with several people in them.
- [Several places](places.md): a lobby and its matches, sharing files.
- [Testing](testing.md).

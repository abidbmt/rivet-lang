# Speed

<!-- guide 280
job: what a step costs, where the time and the bytes go, and the two changes that help most
luau: the MicroProfiler and `os.clock()`, by hand
-->

A server runs a game's code 60 times a second, so all of it together has 16.7 ms each time. When it takes longer, every player feels it. This guide shows how to find what costs, and the two changes that help most: do it less often, and send less.

Rivet writes the fast Luau for you, so there is nothing to tune in how a line is written ([Fast by default](shipping.md#fast-by-default)). What is left is what the game does, and how often.

## What real games cost

| What | On a real Roblox server, a step | Measured |
|---|---|---|
| [The farm](../../examples/farm): 20 riflemen, all bots | 2.1 ms in the middle, 1.6 of it what the bots think; 4.2 ms at most in 99 steps of 100 | 24 December 2026 |
| 200 fighters over `rivet.act`, all in a fight | 3.0 to 3.3 ms, and 4.3 with their messages | 24 December 2026 |
| 200 soldiers with rifles | 4.8 ms on one core | 24 December 2026 |
| The farm with 200 soldiers, all bots | 14 to 16 ms on five servers of eight, 18 on two and 25 on one; 18 to 21 on all eight before the [three savings](#do-it-less-often) of that day | 31 December 2026 |

The farm's own limit is 4 ms in 99 steps of 100, which it is just over. Players watching cost more on top: eight of them about 0.8 ms (weighed off Roblox). Set a limit for your game too, early: it is easier to stay under a number than to get back under it.

## Find what costs

Don't guess. In the farm, moving, aiming, bullets and hits for twenty men together take 0.5 ms. The bots' thoughts take three times as much.

- **While you play,** Rivet warns when a handler, a timer or a remote runs longer than 4 ms in one go, and names it: ``slow: the remote `crunch` ran 17.6 ms in one go``. It warns of [the screens](screens.md#a-window-that-is-switched-off) when they take over 1 ms of every frame.
- **`rivet profile`** says where the time went, by Rivet's names and lines. Record in Studio's Script Profiler, export the file, and give it that. With no file it runs the program off Roblox, for code that needs no Roblox.

Here is a crowd of bots, each looking for the nearest other one in every step:

```rivet
struct Bot {
    at: Vector3
    enemy: int = 0
}

-- The nearest other bot, by its place in the list.
fn nearest(bots: [Bot], me: int) -> int {
    var best = 0
    var closest = math.huge

    for (i, other) in bots.enumerate() {
        let away = (other.at - bots[me].at).Magnitude

        if i != me and away < closest {
            best = i
            closest = away
        }
    }

    best
}

fn think(bots: [Bot]) {
    for (i, bot) in bots.enumerate() {
        bot.enemy = nearest(bots, i)
    }
}

fn crowd(count: int) -> [Bot] {
    let bots: [Bot] = []

    for i in 1..count {
        bots.push(Bot(at: Vector3(i * 7 % 101, 0, i * 13 % 97)))
    }

    bots
}
```

```luau,beside
type Bot = { at: Vector3, enemy: number }

-- The nearest other bot, by its place in the list.
local function nearest(bots: { Bot }, me: number): number
	local best = 0
	local closest = math.huge
	local here = bots[me].at

	for i, other in bots do
		local away = (other.at - here).Magnitude

		if i ~= me and away < closest then
			best = i
			closest = away
		end
	end

	return best
end

local function think(bots: { Bot })
	for i, bot in bots do
		bot.enemy = nearest(bots, i)
	end
end

local function crowd(count: number): { Bot }
	local bots = table.create(count)

	for i = 1, count do
		bots[i] = { at = Vector3.new(i * 7 % 101, 0, i * 13 % 97), enemy = 0 }
	end

	return bots
end
```

With a line that runs `think(crowd(200))` two hundred times, `rivet profile` says:

```text
$ rivet profile range
243.6 ms profiled by luau --profile
   all   self
100.0%   0.5%  the top level, main.rivet
 97.7%  97.7%  nearest, main.rivet:7
  1.8%   1.5%  crowd, main.rivet:38
         0.3%  Luau's collector, freeing what the game no longer holds
```

`all` is the time in a function and all it calls, `self` the time in its own lines. Here one function is nearly everything. Read `self` from the top, and leave the rest alone.

## Do it less often

`nearest` looks at every bot for every bot: 200 bots make 40,000 looks in a step. The first thing to ask is not how to make a look faster, but who needs an answer 60 times a second. Nobody changes their mind that often. So let a sixth of them think in each step:

```rivet
-- Each bot thinks ten times a second, a sixth of them in each step.
fn think_in_turn(bots: [Bot], tick: int) {
    for (i, bot) in bots.enumerate() {
        if (i + tick) % 6 == 0 {
            bot.enemy = nearest(bots, i)
        }
    }
}
```

```luau,beside
-- Each bot thinks ten times a second, a sixth of them in each step.
local function thinkInTurn(bots: { Bot }, tick: number)
	for i, bot in bots do
		if (i + tick) % 6 == 0 then
			bot.enemy = nearest(bots, i)
		end
	end
end
```

`(i + tick) % 6` is what spreads them. With `tick % 6 == 0` all would think in the same step, and that step would be as slow as before.

The farm goes further. Its bots look around in turns like these, and make a plan only every quarter to half a second, each at its own moment. A person takes about as long to react, so nobody can tell.

Who decides less often has to look that much further ahead. When the farm's bots went from 60 decisions a second to 30, they came 10 cm closer to a player who stopped before them than anybody may, and more of their bullets went into a wall: they stopped by where they were, not by where they would be at the next decision, and fired by where the rifle would point one step later. A fifth of the server's time was saved, and 96 fights before and after counted as many dead. Only two tests, each about one thing, saw it.

Whoever does something every few frames has to begin at a different number than the others, or all take the same turn. The crypt's bodies far from the camera are worked out every second to fourth frame, and each counted from 0 as it came: so all eleven fell into one frame, and it took three times as long as the next. Counted from their own `id`, `frames % 3 == 0`, the frames over 5 ms fell from 193 to 39 in two minutes (off Roblox, 25 December 2026).

## Time one thing

A `bench` stands beside a test, and times what is in its `measure`:

```rivet
bench("200 bots, each thinking in every step") {
    let bots = crowd(200)

    measure {
        think(bots)
    }

    expect(bots[1].enemy > 0)
}

bench("200 bots, a sixth of them in each step") {
    let bots = crowd(200)
    var tick = 0

    measure {
        think_in_turn(bots, tick)
        tick += 1
    }

    expect(tick > 0)
}
```

```luau,beside
-- Run with Luau's own command, away from the game.
local function measure(name: string, runs: number, step: (number) -> ())
	local start = os.clock()

	for run = 1, runs do
		step(run)
	end

	print(name, (os.clock() - start) / runs * 1e6, "µs a run")
end

local bots = crowd(200)

measure("200 bots, each thinking in every step", 1000, function()
	think(bots)
end)

measure("200 bots, a sixth of them in each step", 1000, function(run)
	thinkInTurn(bots, run)
end)
```

```text
$ rivet bench range
200 bots, each thinking in every step
      interpreted   1.20 ms a run   ±1.5%   803 runs
      native        1.13 ms a run   ±0.9%   861 runs
200 bots, a sixth of them in each step
      interpreted    200 µs a run   ±1.2%   4,943 runs
      native         198 µs a run   ±10%   4,799 runs
```

A sixth of the work, a sixth of the time. Your numbers will differ: these are from one machine on one day, so compare only what you time on the same machine, one right after the other. `native` is how a Roblox server runs the functions Rivet marks for it: what each frame reaches, and what loops. You mark nothing yourself.

A bench runs off Roblox and is only as good as its question. Whether the whole game holds is measured on a real server, with as many players as it will have.

## Send less

A message costs the server time to send, and each player's connection to receive. `rivet test --verbose` counts the bytes. Here forty trucks are parked, and four of them drive:

```rivet,new
struct Truck {
    id: int
    at: Vector3
}

let trucks: [Truck] = []
client var shown: [int: Vector3] = [:]

client remote fn show_trucks(trucks: [Truck]) {
    for truck in trucks {
        shown[truck.id] = truck.at
    }
}

test("all forty, twenty times a second") {
    await join("Ana")
    park()

    for tick in 1..60 {
        drive(tick)
        show_trucks.all(trucks)
        await task.wait(1 / 20)
    }
}

fn park() {
    for i in 1..40 {
        trucks.push(Truck(id: i, at: Vector3(i * 10, 0, 0)))
    }
}

fn drive(tick: int) {
    trucks[tick % 4 + 1].at += Vector3(0, 0, 1)
}
```

```text
$ rivet test range --verbose
ok    all forty, twenty times a second
      it printed:
      sent: 9923 bytes a second to each of 1 players, most 9923, in 18.7 calls a second, over 3.2 s
      sent most: show_trucks 9923
      Ana's side: 19 Instances, 60 calls heard, 0 sent, 0 lost
1 test: 1 passed, 0 failed
```

Send a truck when it has moved, and all of them once to a player who joins:

```rivet
var sent: [int: Vector3] = [:]

fn send_moved() {
    let moved = trucks.filter(|truck| sent[truck.id] != truck.at)

    if moved.len() > 0 {
        show_trucks.all(moved)
    }

    for truck in moved {
        sent[truck.id] = truck.at
    }
}

on Players.entered |player| {
    show_trucks(player, trucks)
}

test("those that moved, twenty times a second") {
    await join("Ana")
    park()

    for tick in 1..60 {
        drive(tick)
        send_moved()
        await task.wait(1 / 20)
    }
}
```

```luau,beside
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

type Truck = { id: number, at: Vector3 }
local trucks: { Truck } = {}
local sent: { [number]: Vector3 } = {}

local showTrucks = Instance.new("RemoteEvent")
showTrucks.Name = "ShowTrucks"
showTrucks.Parent = ReplicatedStorage

local function sendMoved()
	local moved: { Truck } = {}

	for _, truck in trucks do
		if sent[truck.id] ~= truck.at then
			sent[truck.id] = truck.at
			table.insert(moved, truck)
		end
	end

	if #moved > 0 then
		showTrucks:FireAllClients(moved)
	end
end

Players.PlayerAdded:Connect(function(player)
	showTrucks:FireClient(player, trucks)
end)
```

```text
$ rivet test range --verbose
ok    all forty, twenty times a second
      it printed:
      sent: 9926 bytes a second to each of 1 players, most 9926, in 19.0 calls a second, over 3.2 s
      sent most: show_trucks 9926
      Ana's side: 19 Instances, 61 calls heard, 0 sent, 0 lost
ok    those that moved, twenty times a second
      it printed:
      sent: 609 bytes a second to each of 1 players, most 609, in 19.0 calls a second, over 3.2 s
      sent most: show_trucks 609
      Ana's side: 19 Instances, 61 calls heard, 0 sent, 0 lost
2 tests: 2 passed, 0 failed
```

[Salient](../../examples/salient), a war for 200 players, found the same. Its first draft sent each player 11,730 bytes a second. It sent every squad to the whole side each time somebody joined one, and every truck twenty times a second. Sending each squad once for each change, and a parked truck once a second, made it 2,639 (off Roblox, 15 December 2026).

What to ask of each message, in this order:

1. Does this player need it at all? Someone behind a hill, two hundred studs away, may not. `rivet.act` has `reach` for that, and `sees` for [what a hill hides](seeing.md).
2. Has it changed since they were told?
3. How often do they need it? [`@latest`](remotes.md#state-that-only-needs-its-newest-value) is for what changes all the time.

How the values are packed into bytes is Rivet's work. How fine a number is sent is yours to say, at its field: [`@sent(nearest: 1 / 256)`](remotes.md#how-fine-a-number-goes).

## In a step of `rivet.act`

[A step](at-once.md) runs 60 times a second for each thing, and again for a player whose screen went back. So keep a step to what its own thing does. A look at every other thing, `at.things()`, costs as `nearest` does above: do it only while a blow is out or a shot is fired. What a bot thinks belongs in `arena.before`, a few bots at a time.

## Thousands of things

A list of structs holds thousands: 50,000 enemies, each handed to a function, take 2.0 ms a step on Roblox's servers, and 10,000 sparks in one loop 0.4 (25 December 2026). [Many things at once](entities.md) shows how one `retain` steps them. [Frontier](../../examples/frontier) steps 1,600 units at war in 4.7 ms with it.

## Where to go next

- [A smooth picture](smooth.md): what a frame on the player's screen goes into.
- [Shipping](shipping.md#slow-code): the profile and the warnings of a live game.
- [Testing](testing.md#a-full-server): a full server in a test.
- [Many things at once](entities.md) and [Acting at once](at-once.md).

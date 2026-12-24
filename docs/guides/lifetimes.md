# Lifetimes and cleanup

<!-- guide 190
job: handlers, timers and parts that end with a round
luau: Maid, Janitor, Trove
-->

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

```luau,beside
-- With Janitor: each thing added by hand, one line forgotten is one leak
local RunService = game:GetService("RunService")
local Janitor = require(script.Parent.Janitor)

local function startMatch(seconds: number)
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace

	local janitor = Janitor.new()
	janitor:LinkToInstance(arena)

	janitor:Add(RunService.Heartbeat:Connect(function(dt)
		print(dt)
	end), "Disconnect")

	janitor:Add(task.delay(seconds, function()
		print("time is up")
	end), true)

	janitor:Add(task.spawn(function()
		while true do
			task.wait(10)
			print("ten seconds more")
		end
	end), true)

	janitor:Add(task.spawn(function()
		task.wait(seconds)
		arena:Destroy()
	end), true)
end
```

Inside a function, a handler on an event that never ends, such as a service's or `workspace`'s, must say `until`, or it is a compile error: each call would add one more. So must an `every`, which never ends by itself, and any function that lasts `until` (below). A handler on an Instance's own event, `part.Touched`, ends with the Instance, so it needs no `until`.

Roblox tells Rivet of a destroy at the end of the moment it happened in, since signals are deferred, so a handler already due in that moment still runs once.

```rivet,fails
fn start_match() {
    every(10) {
        print("ten seconds more")
    }
}
```

```text
main.rivet:2:5: error[lifetime]: `every` lasts until its `until`, and these lines can run more than once: each run starts one more, and none is ever ended
  2 |     every(10) {
    |     ^^^^^^^^^
   help: say when it ends, as in `every(10) until arena { }`, or move it to the top level
```

## A Lifetime

`Lifetime()` makes one. `until life` ties a handler, timer or thread to it, or an Instance made, which it destroys; `on life.ended` runs once it ends, and `life.end()` ends it:

```rivet
fn light_up(lamp: Model, lit: Lifetime) {
    let glow = PointLight(Parent: lamp) until lit

    on RunService.Heartbeat until lit {
        glow.Brightness = 1 + math.sin(os.clock() * 4)
    }

    on lit.ended {
        print("the lamp is dark")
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

```luau,beside
local function lightUp(lamp: Model): () -> ()
	local glow = Instance.new("PointLight")
	glow.Parent = lamp

	local beat = RunService.Heartbeat:Connect(function()
		glow.Brightness = 1 + math.sin(os.clock() * 4)
	end)

	return function()
		beat:Disconnect()
		glow:Destroy()
		print("the lamp is dark")
	end
end

local function switchLamp(lamp: Model, button: ClickDetector)
	local darken: (() -> ())? = nil

	local function off()
		if darken then
			darken()
			darken = nil
		end
	end

	button.MouseClick:Connect(function()
		if darken then
			off()
		else
			darken = lightUp(lamp)
		end
	end)

	lamp.Destroying:Once(off) -- or the Heartbeat runs on without a lamp
end
```

`Lifetime(within: lamp)` also ends when `lamp` is destroyed, or when another `Lifetime` it is within ends. What is tied to one ends last tied first, the lifetimes within it end too, and ending it again does nothing. Anything tied to it after it ended ends at once: a `spawn` block never starts, and an `ended` block runs.

## An Instance made until

`until` after an Instance made destroys it when its owner ends, a `Lifetime`, an Instance or a state, as it ends a handler. What a round marks goes with the round:

```rivet
fn mark(body: Model, round: Lifetime) {
    Highlight(FillColor: Color3.fromRGB(255, 60, 60), Parent: body) until round

    let tag = BillboardGui(Size: UDim2.fromOffset(120, 30), Parent: body) until round {
        TextLabel(Text: "Seeker", Size: UDim2.fromScale(1, 1))
    }

    print(tag.Name)
}
```

```luau,beside
-- What a round marks goes in a list the round's end goes over
local roundThings: { Instance } = {}

local function mark(body: Model)
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(255, 60, 60)
	highlight.Parent = body
	table.insert(roundThings, highlight)

	local tag = Instance.new("BillboardGui")
	tag.Size = UDim2.fromOffset(120, 30)

	local label = Instance.new("TextLabel")
	label.Text = "Seeker"
	label.Size = UDim2.fromScale(1, 1)
	label.Parent = tag
	tag.Parent = body
	table.insert(roundThings, tag)
	print(tag.Name)
end

local function endRound()
	for _, thing in roundThings do
		thing:Destroy()
	end

	table.clear(roundThings)
end
```

In Luau each is destroyed by hand, in a list a reset goes over or a bag's `Add`, and one left out stays on the next round. `until` goes before an Instance's children, and after a copy, `part.Clone() until round`, which it destroys if there is one. One made `until` a lifetime that has ended is destroyed at once. What a lifetime holds ends last tied first, so an `on round.ended` block tied after the Instance still finds it there.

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

```luau,beside
type Gem = {
	part: Part,
	hold: "Stand" | "Carried" | "Dropped",
	by: Player?,
	at: Vector3?,
	changes: number,
}

local function drop(gem: Gem)
	if gem.hold ~= "Carried" then
		return
	end

	gem.hold = "Dropped"
	gem.by = nil
	gem.at = gem.part.Position
	gem.changes += 1 -- and in every other place that sets hold

	local change = gem.changes

	task.delay(12, function()
		if gem.changes == change then -- nobody has picked it up since
			gem.hold = "Stand"
			gem.at = nil
			gem.changes += 1
		end
	end)
end
```

A gem dropped goes back to its stand after 12 seconds, unless someone picks it up first: picking it up moves it to `Carried`, which ends the timer. In Luau that is a counter or a flag set on pick-up and read when the timer fires. Inside the block Rivet knows the case, `Dropped`, so the move to `Stand` is checked before the game runs.

## A character's life

A character lives from its spawn until it dies, it is taken away for a new one, or its player leaves. `on Players.spawned` runs once for each life, and its `life` ends at whichever comes first, so a regen or a carried load stops at the death:

```rivet
on Players.spawned |player, character, life| {
    on RunService.Heartbeat until life |dt| {
        character.Humanoid.Health += dt
    }

    on life.ended {
        print("{player.Name} is down")
    }
}

fn sprint(player: Player) {
    let life = player.life() ?? return
    let humanoid = player.Character?.Humanoid ?? return
    humanoid.WalkSpeed = 24

    after(3) until life {
        humanoid.WalkSpeed = 16
    }
}
```

```luau,beside
local Players = game:GetService("Players")

local function onCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid

	local beat = RunService.Heartbeat:Connect(function(dt)
		humanoid.Health += dt
	end)

	local over = false

	local function finish() -- a death, a new body or a player who leaves: whichever is first
		if not over then
			over = true
			beat:Disconnect()
			print(`{player.Name} is down`)
		end
	end

	humanoid.Died:Once(finish)
	character.Destroying:Once(finish)

	player.CharacterRemoving:Once(finish)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
end)

local function sprint(player: Player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid == nil or humanoid.Health <= 0 then
		return
	end

	humanoid.WalkSpeed = 24

	task.delay(3, function()
		if humanoid.Parent and humanoid.Health > 0 then
			humanoid.WalkSpeed = 16
		end
	end)
end
```

`player.life()` is the life now, or `nil` while their character is dead or not there, so a press or a remote ties its timer to it, and does nothing for a dead player. In Luau that is `CharacterAdded`, then `Died` and `CharacterRemoving` heard each time, and a Maid cleaned in both; most libraries clean only when the body is destroyed, seconds after the death, at the next spawn. So `until body` under `CharacterAdded` warns, naming `life`. A dead body's own things, a corpse's glow, still go `until` the body.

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

```luau,beside
local function shield(character: Model, arena: Folder)
	local bubble = Instance.new("ForceField")
	bubble.Parent = character

	local wait = task.delay(10, function()
		bubble:Destroy()
	end)

	arena.Destroying:Once(function()
		if coroutine.status(wait) == "suspended" then
			task.cancel(wait)
		end

		bubble:Destroy()
	end)
end
```

The bubble goes after 10 seconds, or as soon as the arena does, whichever is first. Several `defer`s run last first. A `defer` can't wait, nothing in it leaves it (a loop inside it can `break`), and it goes inside a function, handler, timer or `spawn` block, never straight in the top level, which ends while the game goes on.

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

```luau,beside
-- The caller gets a function that stops it, and has to remember to call it
local function patrol(stops: { string }, seconds: number, at: (string) -> ()): () -> ()
	local thread = task.spawn(function()
		while true do
			for _, stop in stops do
				at(stop)
				task.wait(seconds)
			end
		end
	end)

	return function()
		task.cancel(thread)
	end
end

local function guardArena()
	local arena = Instance.new("Folder")
	arena.Name = "Arena"
	arena.Parent = workspace

	local stop = patrol({ "gate", "tower" }, 5, function(stop)
		print(`the guard is at the {stop}`)
	end)

	arena.Destroying:Once(stop)
end
```

The call reads like `every`, and is checked like it: inside a function, a call without `until` is a compile error, and `life.end()` inside `patrol` is one too, since the life is the caller's. `every` itself is written this way, in Rivet's framework. A stop in the lines given ends that run alone, and the patrol goes on.

## Which to use

- Something made for an Instance's life, such as a handler on a part or a sound in a model: nothing, or `until` the Instance.
- Something made for a stretch of time that code decides, such as a round or a power-up: a `Lifetime`, ended by `life.end()`.
- Something that belongs to one state of a thing, such as a dropped gem's way home: `until` the state's place.
- Something for one life of a character, such as a regen or a carried log: `until life`, from `on Players.spawned` or `player.life()`.
- Something one thread holds while it runs: `defer`.
- A function that starts something for its caller: `until life` after its values, and the caller says what it lasts until.

## Where it is in the reference

[language.md, Waiting and lifetimes](../../language.md#waiting-and-lifetimes).

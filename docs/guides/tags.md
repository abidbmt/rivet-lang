# Tags and attributes

<!-- guide 160
job: things placed in Studio, with fields of their own
luau: CollectionService, attributes by string
-->

Some things are placed in Studio, not made in code: the spinners in an obby, the doors of a house, the shops on a map. Each has a few values of its own, its speed, its price. In Luau, that is a CollectionService tag spelled as a string and attributes read by string, each read checked by hand.

In Rivet it is a `tag struct`:

```rivet
tag struct Spinner: BasePart {
    speed: number = 90
    turns: int = 0
    hub: Part?
}
```

```luau,beside
-- "Spinner" and each attribute's name are strings, wherever they are used.
local function speedOf(spinner: BasePart): number
	local speed = spinner:GetAttribute("speed")
	return if type(speed) == "number" then speed else 90
end

local function turnsOf(spinner: BasePart): number
	local turns = spinner:GetAttribute("turns")
	return if type(turns) == "number" then turns else 0
end
```

`Spinner: BasePart` says what class it is. Any `BasePart` tagged `Spinner` is one, whether the game tagged it or someone did in Studio. Its fields are the Instance's attributes, so Roblox copies them to every client.

## Finding them

`on Spinner.added` runs for each one already in the game, then for each new one. `for x in Spinner` goes over those there now:

```rivet
on Spinner.added |spinner| {
    print("{spinner.Name} turns at {spinner.speed}")
}

on RunService.Heartbeat |dt| {
    for spinner in Spinner {
        spinner.CFrame *= CFrame.Angles(0, math.rad(spinner.speed * dt), 0)
    }
}
```

```luau,beside
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local function onSpinner(spinner: Instance)
	if spinner:IsA("BasePart") then -- a tag can be on anything
		print(`{spinner.Name} turns at {speedOf(spinner)}`)
	end
end

for _, spinner in CollectionService:GetTagged("Spinner") do
	task.spawn(onSpinner, spinner)
end

CollectionService:GetInstanceAddedSignal("Spinner"):Connect(onSpinner)

RunService.Heartbeat:Connect(function(dt)
	for _, spinner in CollectionService:GetTagged("Spinner") do
		if spinner:IsA("BasePart") then
			spinner.CFrame *= CFrame.Angles(0, math.rad(speedOf(spinner) * dt), 0)
		end
	end
end)
```

A spinner is a `BasePart` too, so `spinner.CFrame` and `spinner.Name` are there, beside its fields. `x as? Spinner` checks both the class and the tag.

## Reading and setting fields

A field reads its attribute, or the field's default when the attribute is missing or holds something else, so a read never gives a value of the wrong type. Setting one sets the attribute.

```rivet
let wheel = Spinner.add(Part(Name: "Wheel", Anchored: true, Parent: workspace), speed: 120)
wheel.turns += 1
```

```luau,beside
local wheel = Instance.new("Part")
wheel.Name = "Wheel"
wheel.Anchored = true
wheel.Parent = workspace
wheel:SetAttribute("speed", 120)
wheel:SetAttribute("turns", turnsOf(wheel) + 1)
wheel:AddTag("Spinner")
```

`Spinner.add(part, speed: 120)` sets the fields given, then the tag; `Spinner.remove(x)` takes the tag off.

A field can hold an int, number, string, bool, `Vector3`, `Vector2`, `CFrame`, `Color3`, `UDim`, `UDim2` or an enum whose cases hold nothing. It can also hold an Instance, written optional, `hub: Part?`: it reads `nil` when the field is empty, the Instance is destroyed, or it hasn't streamed in yet. `await spinner.hub` waits until it is there.

```rivet
wheel.hub = Part(Name: "Hub", Anchored: true, Parent: workspace)

if let hub = wheel.hub {
    print("{wheel.Name} turns around {hub.Name}")
}
```

```luau,beside
local hub = Instance.new("Part")
hub.Name = "Hub"
hub.Anchored = true
hub.Parent = workspace

wheel:SetAttribute("hub", hub) -- kept as an InstanceHandle

local handle = wheel:GetAttribute("hub")

if typeof(handle) == "InstanceHandle" then
	local found = handle:Get() -- nil when it is gone or not streamed in

	if found and found:IsA("Part") then
		print(`{wheel.Name} turns around {found.Name}`)
	end
end
```

`@was(old)` reads a renamed field from its old name, so the parts already tagged in your place keep their values. A renamed tag struct keeps its tag with `@was(old)` above it, so the parts tagged in Studio are still its own; the editor's rename writes it for you.

A field's name and its value are checked. In Luau, `GetAttribute("sped")` is `nil`, and an attribute set to a misspelt string is read as nothing anyone checks for:

```rivet,fails
enum Ore {
    Stone
    Iron
}

tag struct Rock: BasePart {
    ore: Ore = .Stone
    hits: int = 3
}

on Rock.added |rock| {
    rock.ore = "Iorn"
    print(rock.hit)
}
```

```text
main.rivet:12:16: error[wrong-type]: expected Ore, and this is string
  12 |     rock.ore = "Iorn"
     |                ^^^^^^
    help: a case of Ore is written with a dot: `.Iron`
main.rivet:13:16: error[no-member]: `Rock` has no field `hit`, and BasePart has no `hit`
  13 |     print(rock.hit)
     |                ^^^
    help: did you mean `hits`?
```

## Only the server changes them

A change on a client would stay on that client, so it is a compile error. A client reads them, and a screen follows them:

```rivet
client {
    on Spinner.added |spinner| {
        BillboardGui(Size: UDim2(0, 100, 0, 30), Parent: spinner) {
            TextLabel(Text: "{spinner.turns} turns", Size: UDim2(1, 0, 1, 0))
        }
    }
}
```

```luau,beside
-- In a LocalScript
local function label(spinner: Instance)
	if not spinner:IsA("BasePart") then
		return
	end

	local board = Instance.new("BillboardGui")
	board.Size = UDim2.new(0, 100, 0, 30)

	local text = Instance.new("TextLabel")
	text.Text = `{turnsOf(spinner)} turns`
	text.Size = UDim2.new(1, 0, 1, 0)
	text.Parent = board
	board.Parent = spinner

	spinner:GetAttributeChangedSignal("turns"):Connect(function()
		text.Text = `{turnsOf(spinner)} turns`
	end)
end

for _, spinner in CollectionService:GetTagged("Spinner") do
	label(spinner)
end

CollectionService:GetInstanceAddedSignal("Spinner"):Connect(label)
```

A remote can take a tag struct: the server checks the class and the tag.

```rivet
@limit(per_second: 2)
server remote fn slow_down(player: Player, spinner: Spinner) {
    spinner.speed /= 2
}
```

```luau,beside
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local slowDown = Instance.new("RemoteEvent")
slowDown.Name = "SlowDown"
slowDown.Parent = ReplicatedStorage

slowDown.OnServerEvent:Connect(function(_player, spinner)
	-- ...and at most 2 a second from each player, as in the remotes guide
	if typeof(spinner) ~= "Instance" or not spinner:IsA("BasePart") or not spinner:HasTag("Spinner") then
		return
	end

	spinner:SetAttribute("speed", speedOf(spinner) / 2)
end)
```

## How much fits

An Instance has at most 64 attributes, with names and strings of at most 50 bytes, and all of them together hold 1,024. A letter of English is one byte, `é` two, a letter of Japanese three. A field takes its name's letters, 6 bytes more, and its value:

| A field that holds | Bytes |
|---|---|
| a bool | 1 |
| an int or a number, a `Vector2`, a `UDim` | 8 |
| a `Vector3`, a `Color3` | 12 |
| a `UDim2` | 16 |
| a `CFrame` | 49 |
| an Instance | 5 |
| a string, an enum's case | its bytes and 4 |

So 17 fields such as `corner_1: CFrame?` are too many, and so are 50 numbers whose names have 7 letters. Rivet counts as if every field is set, and the first with no room is a compile error.

How long a string is shows only as the game runs. Sixteen of 50 letters have no room once their names have 5, so the line that sets one with no room stops there, in `rivet test` as on Roblox, and says which field of which Instance it was.

Lines a player reads, or a long list, go in a `synced var`. What no client needs stays in a struct on the server.

## Where it is in the reference

[language.md, Tags and attributes](../../language.md#tags-and-attributes).

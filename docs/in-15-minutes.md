# Rivet in 15 minutes

You know Luau, or another language. This page makes a small shooting range, a piece a minute, and meets most of Rivet on the way. The gun's rules come from [the farm](../examples/farm), a game being made in Rivet.

**In the browser:** on [Rivet's page](https://claude.ai/artifact/CqYVsvD4rKMn2W1DHUDQG5), **Try it** opens a sample in the playground with the ones before it, and shows the Luau it becomes. Nothing to install.

**On your computer:** [install Rivet](start.md), make a folder `range`, and add each piece to the end of `range/main.rivet`. At part 6 the file starts again.

The Luau each piece replaces is beside it.

## 1. Names and values

`let` is a name that never changes, `var` one that does. Types are worked out: `ROUNDS` is an `int`, a whole number, and `RELOAD` a `number`. Every string can hold values in `{}`.

```rivet
let ROUNDS = 30
let RELOAD = 2.4    -- seconds

print("{ROUNDS} rounds, and {RELOAD} seconds to change them")
```

```luau,beside
local ROUNDS = 30
local RELOAD = 2.4 -- seconds

print(`{ROUNDS} rounds, and {RELOAD} seconds to change them`)
```

## 2. Your own types

A `struct` is a type with named fields. `[int]` is a list of ints. You make one by its name, and leave out what has a default:

```rivet
struct Gun {
    rounds: int = ROUNDS
    spare: [int] = [ROUNDS, ROUNDS]
}

let gun = Gun()
let nearly_empty = Gun(rounds: 2)
print("{gun.rounds} in one, {nearly_empty.rounds} in the other")
```

```luau,beside
type Gun = {
	rounds: number,
	spare: { number },
}

local function newGun(rounds: number?): Gun
	return { rounds = rounds or ROUNDS, spare = { ROUNDS, ROUNDS } }
end

local gun = newGun()
local nearlyEmpty = newGun(2)
print(`{gun.rounds} in one, {nearlyEmpty.rounds} in the other`)
```

A field you misspell is an error as you type, not a `nil` in a game.

## 3. One of a few cases

An `enum` is one of its cases, and a case can carry values. Pulling a trigger gives a shot, with the rounds left, or a click:

```rivet
enum Pull {
    Shot(left: int)
    Click
}

fn pull(gun: Gun) -> Pull {
    if gun.rounds == 0 {
        return .Click
    }

    gun.rounds -= 1
    Pull.Shot(left: gun.rounds)
}
```

```luau,beside
type Pull = { kind: "Shot", left: number } | { kind: "Click" }

local function pull(gun: Gun): Pull
	if gun.rounds == 0 then
		return { kind = "Click" }
	end

	gun.rounds -= 1
	return { kind = "Shot", left = gun.rounds }
end
```

A function's last line is its value. Where the type is known, a case is written short: `.Click`. At the start of a line it is written whole, `Pull.Shot(...)`, since a line that starts with `.` goes on from the line above.

`match` takes an enum apart. `1..3` counts from 1 to 3:

```rivet
for _ in 1..3 {
    match pull(nearly_empty) {
        Shot(left) => print("bang, {left} left")
        Click => print("click")
    }
}
```

```luau,beside
for _ = 1, 3 do
	local pulled = pull(nearlyEmpty)

	if pulled.kind == "Shot" then
		print(`bang, {pulled.left} left`)
	else
		print("click")
	end
end
```

Forget a case, and Rivet names it. Add a case to an enum later, and it names every `match` in the game that needs a line for it:

```rivet,fails
enum Pull {
    Shot(left: int)
    Click
}

fn heard(pull: Pull) -> string {
    match pull {
        Shot(_) => "bang"
    }
}
```

```text
main.rivet:7:5: error[match]: this `match` misses `Click`
  7 |     match pull {
    |     ^^^^^^^^^^^^
   help: add `Click => ...`, or `_ => ...` for the rest
```

## 4. What may not be there

A list may be empty, so `pop()` gives an `int?`: an int, or `nil`. Rivet doesn't let you use it as an int until you say what happens without one. `??` does that: `a ?? b` is `a`, or `b` when `a` is `nil`. Here `b` is `return false`, which leaves the function:

```rivet
-- The fullest magazine goes in, and the old one back with what it holds.
fn reload(gun: Gun) -> bool {
    gun.spare.sort(|a, b| a < b)
    let fullest = gun.spare.pop() ?? return false

    if gun.rounds > 0 {
        gun.spare.push(gun.rounds)
    }

    gun.rounds = fullest
    true
}

print(if reload(nearly_empty) { "{nearly_empty.rounds} again" } else { "nothing left" })
```

```luau,beside
-- The fullest magazine goes in, and the old one back with what it holds.
local function reload(gun: Gun): boolean
	table.sort(gun.spare)
	local fullest = table.remove(gun.spare)

	if fullest == nil then
		return false
	end

	if gun.rounds > 0 then
		table.insert(gun.spare, gun.rounds)
	end

	gun.rounds = fullest
	return true
end

print(if reload(nearlyEmpty) then `{nearlyEmpty.rounds} again` else "nothing left")
```

`|a, b| a < b` is a function written on the spot. `if` gives a value too.

Run what there is so far. It needs no Studio:

```text
$ rivet run range/main.rivet
30 rounds, and 2.4 seconds to change them
30 in one, 2 in the other
bang, 1 left
bang, 0 left
click
30 again
```

## 5. A test

A test stands beside the code it checks. The game never runs it:

```rivet
test("a change keeps the rounds that were left") {
    let gun = Gun(rounds: 5, spare: [12, 30])
    expect(reload(gun))
    expect(gun.rounds == 30)
    expect(gun.spare.contains(5))
}
```

```text
$ rivet test range
ok    a change keeps the rounds that were left
1 test: 1 passed, 0 failed
```

That is the language. The rest is Roblox.

**Start the file again here:** the pieces below make a game of their own, in place of what `range/main.rivet` holds. `rivet run` has no Roblox in it, so from here `rivet check range` says if a piece is right, and the test in part 11 runs them all.

## 6. Things in the world

You keep Roblox's API. A part is made with its properties named, and `Parent` is set last whatever order you write:

```rivet,new
let ROUNDS = 30
let RELOAD = 2.4    -- seconds

struct Gun {
    rounds: int = ROUNDS
    reloading: bool = false
}

let PLATES = [Vector3(-8, 4, -60), Vector3(0, 4, -90), Vector3(8, 4, -120)]

for at in PLATES {
    Part(
        Name: "Plate",
        Size: Vector3(3, 3, 0.5),
        Position: at,
        Color: Color3.fromRGB(230, 230, 235),
        Anchored: true,
        Parent: workspace,
    )
}
```

```luau,beside
local ROUNDS = 30
local RELOAD = 2.4 -- seconds

type Gun = { rounds: number, reloading: boolean }

local PLATES = { Vector3.new(-8, 4, -60), Vector3.new(0, 4, -90), Vector3.new(8, 4, -120) }

for _, at in PLATES do
	local plate = Instance.new("Part")
	plate.Name = "Plate"
	plate.Size = Vector3.new(3, 3, 0.5)
	plate.Position = at
	plate.Color = Color3.fromRGB(230, 230, 235)
	plate.Anchored = true
	plate.Parent = workspace
end
```

## 7. What each player has

A `player struct` is made for each player who joins, and gone when they leave. `@leaderboard` shows a field in Roblox's player list:

```rivet
player struct Shooter {
    gun: Gun = Gun()

    @leaderboard
    hits: int = 0
}

on Players.entered |player, stay| {
    print("{player.Name} steps up")

    on stay.ended {
        print("{player.Name} leaves")
    }
}
```

```luau,beside
local Players = game:GetService("Players")

type Shooter = { gun: Gun, hits: IntValue }
local shooters: { [Player]: Shooter } = {}

local function onPlayerAdded(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"

	local hits = Instance.new("IntValue")
	hits.Name = "Hits"
	hits.Parent = stats

	stats.Parent = player
	shooters[player] = { gun = { rounds = ROUNDS, reloading = false }, hits = hits }
	print(`{player.Name} steps up`)
end

Players.PlayerAdded:Connect(onPlayerAdded)

for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player)
	shooters[player] = nil
	print(`{player.Name} leaves`)
end)
```

`on` hears an event, and `|player, stay|` names what it gives. `stay` lasts as long as the player is here: `stay.ended` is when they leave. Write `saved struct` instead, and the hits are kept between visits: [Saving](guides/saving.md).

## 8. State every screen shows

A `synced var` is set by the server and read by every client. `after` runs its block once, seconds later:

```rivet
synced var down = 0

fn knock(plate: BasePart) {
    plate.CanQuery = false
    plate.Transparency = 0.8
    down += 1

    after(3) {
        plate.CanQuery = true
        plate.Transparency = 0
        down -= 1
    }
}
```

```luau,beside
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local down = Instance.new("IntValue")
down.Name = "Down"
down.Parent = ReplicatedStorage

local function knock(plate: BasePart)
	plate.CanQuery = false
	plate.Transparency = 0.8
	down.Value += 1

	task.delay(3, function()
		plate.CanQuery = true
		plate.Transparency = 0
		down.Value -= 1
	end)
end
```

## 9. A shot

An `input struct` is the game's controls, for keyboard and mouse, gamepad and touch at once. Each client sends its presses, and the server hears them with the player who pressed. It checks each one, and `@limit` drops those that come too fast.

A plain button is a `bool`, and `touch:` is what its button on a phone says. An `Aim` is a press that says where: the mouse, the middle of the screen on a gamepad, or a tap on the world on a phone, so it needs no button there:

```rivet
use rivet.hits.{ray}

input struct Keys {
    @keys(.MouseLeftButton, .ButtonR2)
    @limit(per_second: 10)
    fire: Aim

    @keys(.R, .ButtonX, touch: "Reload")
    reload: bool
}

on Keys.reload.Pressed |player| {
    let gun = Shooter.of(player)?.gun ?? return

    if gun.reloading {
        return
    }

    gun.reloading = true

    after(RELOAD) {
        gun.reloading = false
        gun.rounds = ROUNDS
    }
}

on Keys.fire.Pressed |player, aim| {
    let shooter = Shooter.of(player) ?? return
    let gun = shooter.gun
    let body = player.Character ?? return
    let eye = body.Head?.Position ?? return

    if gun.rounds == 0 or gun.reloading {
        return
    }

    gun.rounds -= 1
    let way = (aim.at - eye).Unit * 500
    let hit = ray(eye, eye + way, except: [body]) ?? return

    if hit.part.Name == "Plate" {
        knock(hit.part)
        shooter.hits += 1
    }
}
```

```luau,beside
-- On the server
local fireRemote = Instance.new("RemoteEvent")
fireRemote.Name = "Fire"
fireRemote.Parent = ReplicatedStorage

local lastShot: { [Player]: number } = {}

Players.PlayerRemoving:Connect(function(player)
	lastShot[player] = nil
end)

fireRemote.OnServerEvent:Connect(function(player, at)
	if typeof(at) ~= "Vector3" or at ~= at or at.Magnitude == math.huge then
		return
	end

	local now = os.clock()

	if now - (lastShot[player] or 0) < 0.1 then
		return
	end

	lastShot[player] = now
	local shooter = shooters[player]
	local character = player.Character
	local head = character and character:FindFirstChild("Head")

	if shooter == nil or head == nil or not head:IsA("BasePart") then
		return
	end

	local gun = shooter.gun

	if gun.rounds == 0 or gun.reloading then
		return
	end

	gun.rounds -= 1
	player:SetAttribute("Rounds", gun.rounds)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character :: Instance }
	local hit = workspace:Raycast(head.Position, (at - head.Position).Unit * 500, params)

	if hit and hit.Instance.Name == "Plate" then
		knock(hit.Instance)
		shooter.hits.Value += 1
	end
end)

local reloadRemote = Instance.new("RemoteEvent")
reloadRemote.Name = "Reload"
reloadRemote.Parent = ReplicatedStorage

reloadRemote.OnServerEvent:Connect(function(player)
	local shooter = shooters[player]

	if shooter == nil or shooter.gun.reloading then
		return
	end

	local gun = shooter.gun
	gun.reloading = true
	player:SetAttribute("Reloading", true)

	task.delay(RELOAD, function()
		gun.reloading = false
		gun.rounds = ROUNDS
		player:SetAttribute("Reloading", false)
		player:SetAttribute("Rounds", gun.rounds)
	end)
end)

-- In a LocalScript
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local function onReload(_: string, state: Enum.UserInputState)
	if state == Enum.UserInputState.Begin then
		reloadRemote:FireServer()
	end
end

ContextActionService:BindAction("Reload", onReload, true, Enum.KeyCode.R, Enum.KeyCode.ButtonX)
ContextActionService:SetTitle("Reload", "Reload")

local function aimAt(screen: Vector2)
	local camera = workspace.CurrentCamera :: Camera
	local through = camera:ViewportPointToRay(screen.X, screen.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { Players.LocalPlayer.Character :: Instance }
	local hit = workspace:Raycast(through.Origin, through.Direction * 1000, params)
	fireRemote:FireServer(if hit then hit.Position else through.Origin + through.Direction * 1000)
end

UserInputService.InputBegan:Connect(function(input, taken)
	if taken then
		return
	end

	local camera = workspace.CurrentCamera :: Camera

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		aimAt(UserInputService:GetMouseLocation())
	elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
		aimAt(camera.ViewportSize / 2)
	end
end)

UserInputService.TouchTapInWorld:Connect(function(screen, taken)
	if not taken then
		aimAt(screen)
	end
end)
```

`Shooter.of(player)` is that player's own, or `nil` when they have left. `body.Head?.Position` is the head's place, or `nil` without a head. `ray` gives the first part between two points, skipping what is in `except`.

For a message that isn't a key, such as buying from a screen, there are remotes: a [`server remote fn`](guides/remotes.md) is called like any function.

## 10. A screen

Code runs on the server unless it says `client`. `Shooter.mine` is this player's own `Shooter`, as the server has it: when a field changes there, Rivet sends it. A label follows what its text reads, so it changes too, with nothing to connect:

```rivet
fn line(gun: Gun, down: int) -> string {
    if gun.reloading { "Reloading..." } else { "{down} down, {gun.rounds} rounds left" }
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Range", Parent: gui) {
        TextLabel(
            Text: line(Shooter.mine.gun, down),
            Size: UDim2(1, 0, 0, 40),
        )
    }
}
```

```luau,beside
local player = Players.LocalPlayer
local downValue = ReplicatedStorage:WaitForChild("Down") :: IntValue

local gui = Instance.new("ScreenGui")
gui.Name = "Range"

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 0, 40)
label.Parent = gui

local function show()
	label.Text = if player:GetAttribute("Reloading")
		then "Reloading..."
		else `{downValue.Value} down, {player:GetAttribute("Rounds") or 30} rounds left`
end

downValue.Changed:Connect(show)
player:GetAttributeChangedSignal("Rounds"):Connect(show)
player:GetAttributeChangedSignal("Reloading"):Connect(show)
show()
gui.Parent = player:WaitForChild("PlayerGui")
```

`await` marks what waits: here, until Roblox has given the player their `PlayerGui`. `!` says you are sure it isn't `nil`: when it is, the game stops there and names the line.

The usual slip is to change on a client what the server holds. In Luau that changes one player's copy, and nobody sees why the numbers differ:

```rivet,fails
player struct Shooter {
    rounds: int = 30
}

client fn cheat() {
    Shooter.mine.rounds = 999
}
```

```text
main.rivet:6:5: error[side]: `Shooter` is the server's, sent to this client: a change here would be lost
  6 |     Shooter.mine.rounds = 999
    |     ^^^^^^^^^^^^^^^^^^^^^^^^^
   help: change it on the server, from a server remote
```

## 11. Play it, without playing it

A test can have a player join, aim, fire and reload. The seconds in it pass at once:

```rivet
test("a hit knocks a plate down, and it comes back") {
    let ana = await join("Ana", at: Vector3(0, 4, 0))
    await task.wait(1)

    press(ana, .MouseLeftButton, at: Vector3(0, 4, -90))
    await task.wait(1)
    expect(Shooter.of(ana)!.hits == 1)
    expect(down == 1)

    await task.wait(3)
    expect(down == 0)
}

test("a gun being reloaded doesn't fire") {
    let ana = await join("Ana", at: Vector3(0, 4, 0))
    await task.wait(1)
    let gun = Shooter.of(ana)!.gun
    gun.rounds = 5

    press(ana, .R)
    await task.wait(1)
    expect(line(gun, down) == "Reloading...")
    press(ana, .MouseLeftButton, at: Vector3(0, 4, -90))
    await task.wait(2)
    expect(down == 0)
    expect(gun.rounds == ROUNDS)
}
```

```text
$ rivet test range
ok    a hit knocks a plate down, and it comes back
ok    a gun being reloaded doesn't fire
2 tests: 2 passed, 0 failed
2 tests printed something: --verbose shows it
```

`press` takes a key, a gamepad button such as `.ButtonX`, or the words on a phone's button, `press(ana, "Reload")`. A test's lines are the server's, so it can't look at Ana's screen. That is why the text is made by a function, `line`, which a test can call. [Testing](guides/testing.md#players) has all a test's player can do.

`rivet dev range` then puts it in Studio, and again each time you save: [Get started](start.md).

## What you have met

| | |
|---|---|
| Values | `let`, `var`, `struct`, `enum`, `match`, lists, `T?` and `??` |
| Roblox | Instances with their properties named, `on`, `after`, `await` |
| A game | `player struct`, `@leaderboard`, `synced var`, `input struct`, `client`, screens |
| Being sure | errors as you type, `test`, players in a test |

Three things to know that no sample showed:

- **A game is many files.** Each is read by name, `use harm.{hurt}`, and sees only what the other says is `pub`: [Files](tour/13-files.md).
- **This shot is late.** It counts when the server hears it. A gun that fires at once on the player's own screen is `rivet.act`: [Acting at once](guides/at-once.md).
- **All of Roblox is there,** and Luau modules and Wally packages too: [Packages and Luau](guides/packages.md).

## Next

- [The tour](tour/README.md) takes the same road slowly, with every rule.
- [What Rivet has today](today.md) shows every form in a few lines.
- [Coming from Luau](from-luau.md) puts the two side by side in tables.

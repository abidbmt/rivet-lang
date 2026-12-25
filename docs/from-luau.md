# Coming from Luau

You know Luau and Roblox. This page puts each Luau habit beside the Rivet that replaces it, so you can read the tour fast and write Rivet the way it is meant to be written. Every Rivet sample compiles, and every Luau one is valid Luau.

Rivet compiles to Luau and runs on Roblox's own engine, so everything you know about Roblox's classes, services and events still holds. What changes is what the compiler checks for you, and how much you write. What you will look for and not find is in [What Rivet can't do yet](not-yet.md).

## The syntax in one table

| Luau | Rivet |
|---|---|
| `local x = 1` | `let x = 1`, or `var x = 1` if it changes |
| `local function f(a: number): number` | `fn f(a: number) -> number` |
| `local function f(...: number)`, then `{...}` | `fn f(values: number...)`, a list inside |
| `f(table.unpack(list))` | `f(list...)`, with no limit on its length |
| `if a then ... elseif b then ... else ... end` | `if a { ... } else if b { ... } else { ... }` |
| `for i = 1, 10 do ... end` | `for i in 1..10 { ... }` |
| `for _, v in list do` / `for k, v in map do` | `for v in list` / `for (k, v) in map` |
| `for i, v in list do` | `for (i, v) in list.enumerate()` |
| `for k, v in string.gmatch(text, "(%a+)=(%d+)") do` | `for (k, v) in string.gmatch(text, "(%a+)=(%d+)")`, its captures counted |
| `while x do ... end`, `repeat ... until x` | `while x { ... }`, `loop { ... }` with `break` |
| `task.delay(5, f)` | `after(5) { ... }` |
| `task.spawn` of `while true do task.wait(5) ... end` | `every(5) { ... }`, on a schedule that doesn't drift |
| `~=`, `..`, `#t` | `!=`, `"{a}{b}"` or `+`, `t.len()` |
| `obj:Method(x)` | `obj.Method(x)` |
| `Instance.new("Part")` | `Part(...)` |
| `Vector3.new(1, 2, 3)` | `Vector3(1, 2, 3)` |
| `Enum.Material.Neon` | `.Neon` where the type is known |
| `return a, b` | `(a, b)`, a tuple |
| `x and y or z` | `if x { y } else { z }` |
| `nil` | `nil`, but only where a type has `?` |
| `part :: BasePart` | `part as? BasePart ?? return`: checked once, a `BasePart` after |
| `tostring(x)` | `"{x}"`, which shows a list, map or struct too |
| `tonumber(text)` | `int.parse(text)` or `number.parse(text)`, each an optional |
| `table.insert(list, x)`, `table.concat(list, ", ")` | `list.push(x)`, `list.join(", ")`; the `table` call works, typed, and warns |
| `table.find(list, x)`, a loop to find one | `list.contains(x)`, `list.find(\|x\| ...)`, `list.any(\|x\| ...)` |
| a loop that keeps the nearest so far | `list.least(\|x\| ...)`, the item with the least number |
| `table.remove(list)` | `list.pop()`, which gives `nil` on an empty list |
| `table.insert(conns, e:Connect(f))`, then each `c:Disconnect()` | `let conns = Lifetime()`, `on e until conns { ... }`, then `conns.end()` |
| `table.move(list, a, b, 1, {})` | `list[a..b]`, a new list of the items at `a` to `b` |
| `grid[x .. "," .. y]`, a key joined from its parts | `grid[Tile(x: x, y: y)]`, a `value struct` key |
| `counts[k] = (counts[k] or 0) + 1` | `counts[k] += 1`: a missing entry starts at 0 |
| `list[i] = list[i] + x`, `list[i] += x` | `list[i] += x`, which stops past either end |
| `local x, y = tile.x, tile.y` | `let Tile(x, y) = tile` |
| `Players.PlayerRemoving` | `on Players.entered \|player, stay\|`, with `on stay.ended` inside ([joining and leaving](guides/players.md#joining-and-leaving)) |
| `event:Wait()` | `on event until owner { ... }` for one of Roblox's events; `await scored` waits for a game's own ([events of your own](tour/11-events.md#events-of-your-own)) |
| `require(script.Parent.Shop)`, a `ModuleScript`'s table | `use shop.{buy}`, and `pub` before what other files may use ([files](tour/13-files.md)) |
| `_G.round`, a `BindableEvent` between scripts | `pub var round`, `pub event fn scored(player: Player)` ([events of your own](tour/11-events.md#events-of-your-own)) |
| `setmetatable(t, { __add = add })` | `fn +(self, other: Money) -> Money` inside the struct |
| `assert(ok, "why")` | `assert(ok, "why")`, or `assert(ok)`, which names the check |
| `player.Presence == Enum.PlayerPresence.Connected`, waited for on `GetPropertyChangedSignal("Presence")` | `on Players.entered \|player\|`, and `Players.playing()` for who can play now |

A block's last line is its value, so most functions have no `return`.

## Values that may be nil

```luau,beside
local function heal(player: Player, amount: number)
	local character = player.Character
	if character == nil then
		return
	end
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + amount)
end
```

```rivet
fn heal(player: Player, amount: number) {
    let humanoid = player.Character?.Humanoid ?? return
    humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + amount)
}
```

A type without `?` is never `nil`, and using a `T?` as a `T` is a compile error that says where to handle it. `?? return` leaves; `?.` reads through a `nil`; `if let` runs a block when a value is there. As in Luau, a local you tested is there: past `if character == nil { return }`, `character` is a `Model`. A field isn't, since something may set it in between. Roblox's own children, a character's `Humanoid` and `HumanoidRootPart`, are typed, so there is no `FindFirstChild` and `IsA` to reach them. [Tour, chapter 7](tour/07-nil.md).

## Tables: lists, maps and structs

Luau has one table. Rivet has a type for each job, so a misspelt field is a compile error, not a `nil`:

```luau,beside
local coin = { value = 5, size = 2 }
local prices = { wall = 5, turret = 20 }
local spots = {}
table.insert(spots, Vector3.new(0, 1, 0))
print(#spots, coin.valeu) -- nil, and nothing says so
```

```rivet,new
struct Coin {
    value: int
    size: number = 2
}

let coin = Coin(value: 5)
let prices = ["wall": 5, "turret": 20]
let spots: [Vector3] = []
spots.push(Vector3(0, 1, 0))
print("{spots.len()} spots, {coin.value} coins, a wall for {prices["wall"] ?? 0}")
```

A list counts from 1 as Luau's do, holds no `nil` and has no holes, so `len()` never lies; reading past its end stops, naming the line. [Tour, chapters 5 and 8](tour/05-structs.md).

## Classes and metatables

```luau,beside
local Token = {}
Token.__index = Token

function Token.new(value: number)
	return setmetatable({ value = value, spent = false }, Token)
end

function Token:worth(bonus: number): number
	if self.spent then
		return 0
	end
	return self.value + bonus
end

local token = Token.new(10)
print(token:worth(2))
```

```rivet,new
struct Token {
    value: int
    spent: bool = false

    fn worth(self, bonus: int) -> int {
        if self.spent { 0 } else { self.value + bonus }
    }
}

let token = Token(value: 10)
print(token.worth(2))
```

No metatable, no `__index`, and no `:` to forget: a method is called with `.`, and `self` is passed for you. A field whose name began with `_` says `@private`, and no other file can touch it.

## String enums

```luau,beside
type Goal = "walking" | "hitting" | "stunned"

local function speedOf(goal: Goal): number
	if goal == "walking" then
		return 16
	elseif goal == "hitting" then
		return 0
	end
	return 4 -- "stunned", or a typo such as "stuned"
end
```

```rivet,new
enum Goal {
    Walking
    Hitting(target: Model)
    Stunned(until_time: number)

    fn speed(self) -> number {
        match self {
            Walking => 16
            Hitting(_) => 0
            Stunned(_) => 4
        }
    }
}
```

A case can carry values only it has, and `match` must handle every case: add one, and each `match` that misses it stops compiling. What each case does goes inside the enum, as a method: `goal.speed()`. In the Luau, an enum case is a number or a short table, so it is as fast as your strings. [Tour, chapter 6](tour/06-enums.md).

## pcall

```luau,beside
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("Coins")

local ok, result = pcall(function()
	return store:GetAsync("player-1")
end)
if not ok then
	warn("not loaded: " .. tostring(result))
end
```

```rivet,new
let store = DataStoreService.GetDataStore("Coins")!

fn load(key: string) -> int {
    match catch await store.GetAsync(key) {
        Ok((value, _)) => value as? int ?? 0
        Err(message) => {
            warn("not loaded: {message}")
            0
        }
    }
}
```

`catch` gives a Roblox call's failure as a `Result`; `try` passes it on. Your own code that can fail gives back a `Result[T, E]`, and a Result nobody looks at is a compile error. `await` marks a call that waits. [Tour, chapter 9](tour/09-results.md).

## Building Instances

```luau,beside
local part = Instance.new("Part")
part.Name = "Coin"
part.Size = Vector3.new(1, 4, 4)
part.Material = Enum.Material.Neon
part.Anchored = true
part.Parent = workspace
```

```rivet,new
let part = Part(
    Name: "Coin",
    Size: Vector3(1, 4, 4),
    Material: .Neon,
    Anchored: true,
    Parent: workspace,
)
```

`Parent` is set last whatever order you write it in, and each property is checked against Roblox's API. Children go in a block after their parent. [Tour, chapter 10](tour/10-instances.md).

## Remotes

```luau,beside
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local buildRemote = Instance.new("RemoteEvent")
buildRemote.Name = "Build"
buildRemote.Parent = ReplicatedStorage

local KINDS = { Wall = true, Tower = true }

buildRemote.OnServerEvent:Connect(function(player, kind, at)
	if type(kind) ~= "string" or not KINDS[kind] then
		return
	end
	if typeof(at) ~= "Vector3" or at ~= at then
		return
	end
	print(player.Name, kind, at)
end)

-- in a LocalScript
buildRemote:FireServer("Tower", Vector3.new(0, 0, 20))
```

```rivet,new
enum Kind {
    Wall
    Tower
}

@limit(per_second: 4)
server remote fn build(player: Player, kind: Kind, at: Vector3) {
    print("{player.Name} builds at {at.X}, {at.Z}")
}

client {
    build(.Tower, Vector3(0, 0, 20))
}
```

One program for both sides. Rivet makes the RemoteEvent, checks every value the client sent before the function runs, limits the rate, and packs the values into a buffer when that sends fewer bytes. Using a server name on the client is a compile error. A RemoteFunction's `OnServerInvoke` is a server remote that gives back a value, or several, `-> (bool, string)`, which the client waits for with `await`. [Tour, chapter 12](tour/12-server-client.md); [remotes](guides/remotes.md).

## ProfileStore

```luau,beside
local ProfileStore = require(script.Parent.ProfileStore)
local Store = ProfileStore.New("Garden", { coins = 40 })
local profiles = {}

game:GetService("Players").PlayerAdded:Connect(function(player)
	local profile = Store:StartSessionAsync(tostring(player.UserId), {
		Cancel = function()
			return player.Parent ~= game:GetService("Players")
		end,
	})
	if profile == nil then
		player:Kick("Could not load your data")
		return
	end
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Your data was loaded elsewhere")
	end)
	profiles[player] = profile
end)

game:GetService("Players").PlayerRemoving:Connect(function(player)
	local profile = profiles[player]
	if profile ~= nil then
		profile:EndSession()
	end
end)
```

```rivet,new
saved struct Garden {
    coins: int = 40
}

fn pay(player: Player, amount: int) {
    let garden = Garden.of(player) ?? return
    garden.coins += amount
}
```

The session lock, retries, autosaves, the save on leaving and on shutdown, defaults for new fields and `@was` for renamed ones are part of `saved struct`. A field that can't be saved, such as an Instance, is a compile error. [Saving](guides/saving.md).

## leaderstats

```luau,beside
local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"

	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Parent = stats

	stats.Parent = player
end)

local function win(player: Player)
	local wins = player.leaderstats.Wins
	wins.Value += 1
end
```

```rivet,new
saved struct Racer {
    @leaderboard
    wins: int = 0
}

fn win(player: Player) {
    let racer = Racer.of(player) ?? return
    racer.wins += 1
}
```

The column follows the field; nothing keeps a folder of values in step by hand. A `player struct` field can be a column too, for what isn't kept between visits. [Players](guides/players.md).

## Maid, Janitor and Trove

```luau,beside
local RunService = game:GetService("RunService")
local Janitor = require(script.Parent.Janitor)

local function startMatch(arena: Folder)
	local janitor = Janitor.new()
	janitor:Add(RunService.Heartbeat:Connect(function(dt)
		print(dt)
	end))
	janitor:Add(arena.AncestryChanged:Connect(function()
		if arena.Parent == nil then
			janitor:Destroy()
		end
	end))
end
```

```rivet,new
fn start_match(arena: Folder) {
    on RunService.Heartbeat until arena |dt| {
        print(dt)
    }
}
```

`until` ends a handler, timer or thread with an Instance or a `Lifetime`, and a handler on an event that never ends must say one, or it is a compile error. `defer` cleans up when a block ends. [Lifetimes and cleanup](guides/lifetimes.md).

## WaitForChild

```luau,beside
local character = player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid -- may wait forever
humanoid.WalkSpeed = 20
```

```rivet,new
on Players.PlayerAdded |player| {
    on player.CharacterAdded |body| {
        let character = await body as? Character ?? return
        character.Humanoid.WalkSpeed = 20
    }
}
```

`await x as? T` waits until `x` holds everything `T` names, and gives `nil` if `x` is destroyed first, so a wait never outlives what it waits on. [Tour, chapter 11](tour/11-events.md).

## CollectionService and attributes

```luau,beside
local CollectionService = game:GetService("CollectionService")

for _, part in CollectionService:GetTagged("Spinner") do
	local speed = part:GetAttribute("Speed")
	if typeof(speed) ~= "number" then
		speed = 90
	end
	print(part.Name, speed)
end
```

```rivet,new
tag struct Spinner: BasePart {
    speed: number = 90
}

for spinner in Spinner {
    print("{spinner.Name} turns at {spinner.speed}")
}
```

[Tags and attributes](guides/tags.md).

## UserInputService

```luau,beside
local UserInputService = game:GetService("UserInputService")

UserInputService.InputBegan:Connect(function(input, typing)
	if typing then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.KeyCode == Enum.KeyCode.ButtonR2 then
		swingRemote:FireServer()
	end
end)
-- and touch buttons, by hand
```

```rivet,new
input struct Controls {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool
}

on Controls.swing.Pressed |player| {
    print("{player.Name} swings")
}
```

[Input](guides/input.md).

## Fusion and React

```luau,beside
local Players = game:GetService("Players")
local Fusion = require(script.Parent.Fusion)
local scope = Fusion.scoped(Fusion)
local coins = scope:Value(0)

scope:New("ScreenGui")({
	Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	[Fusion.Children] = {
		scope:New("TextLabel")({
			Text = scope:Computed(function(use)
				return `{use(coins)} coins`
			end),
		}),
	},
})
```

```rivet,new
client var coins = 0

client remote fn got(total: int) {
    coins = total
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Coins", Parent: gui) {
        TextLabel(Text: "{coins} coins")
    }
}
```

A property follows each `var` it reads, with no `Value` or `Computed` to wrap it in. [Screens](guides/screens.md).

## TestEZ

```luau,beside
return function()
	describe("pickSide", function()
		it("puts a newcomer on the smaller side", function()
			expect(pickSide(3, 2)).to.equal("Blue")
		end)
	end)
end
```

```rivet,new
enum Side {
    Red
    Blue
}

fn pick_side(red: int, blue: int) -> Side {
    if blue < red { .Blue } else { .Red }
}

test("a newcomer joins the smaller side") {
    expect(pick_side(3, 2) == .Blue)
}
```

`rivet test` runs it off Roblox, with no Studio and nothing to install. Tests can wait without waiting and play players. [Testing](guides/testing.md).

## Debounce

A `Touched` fires many times for one step onto a pad, so Luau code keeps a debounce. `entered` runs once for each time a player comes in, so there is nothing to hold back.

```luau,beside
local Players = game:GetService("Players")
local pad = workspace:WaitForChild("Pad") :: BasePart
local busy: { [Player]: boolean } = {}

pad.Touched:Connect(function(part)
	local character = part:FindFirstAncestorOfClass("Model")
	local player = if character then Players:GetPlayerFromCharacter(character) else nil

	if player == nil or busy[player] then
		return
	end

	busy[player] = true
	print(`{player.Name} is on the pad`)
	task.wait(1)
	busy[player] = nil
end)
```

```rivet,new
let pad = Part(Name: "Pad", Size: Vector3(12, 1, 12), Anchored: true, Parent: workspace)

on pad.entered |player| {
    print("{player.Name} is on the pad")
}
```

[Areas and hits](guides/areas.md).

## A cooldown

A cooldown is a `Moment` in a `player struct`: when the player may do it again. Nothing has to be emptied when they leave, and their own screen can read it as `Caster.mine.ready`.

```luau,beside
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local castRemote = Instance.new("RemoteEvent")
castRemote.Name = "Cast"
castRemote.Parent = ReplicatedStorage

local COOLDOWN = 2
local readyAt: { [Player]: number } = {}

castRemote.OnServerEvent:Connect(function(player)
	local now = workspace:GetServerTimeNow()

	if now < (readyAt[player] or 0) then
		return
	end

	readyAt[player] = now + COOLDOWN
	print(`{player.Name} casts`)
end)

Players.PlayerRemoving:Connect(function(player)
	readyAt[player] = nil
end)
```

```rivet,new
let COOLDOWN = 2

player struct Caster {
    ready: Moment = Moment.now()
}

@limit(per_second: 4)
server remote fn cast(player: Player) {
    let caster = Caster.of(player) ?? return
    let now = Moment.now()

    if now < caster.ready {
        return
    }

    caster.ready = now + COOLDOWN
    print("{player.Name} casts")
}
```

[Players](guides/players.md).

## TweenService

Roblox's own, called as any service. The goal is a map from each property's name to where it ends.

```luau,beside
local TweenService = game:GetService("TweenService")

local function open(door: Part)
	local goal = { Position = door.Position + Vector3.new(0, 10, 0) }
	local tween = TweenService:Create(door, TweenInfo.new(1, Enum.EasingStyle.Quad), goal)

	tween.Completed:Once(function()
		print("open")
	end)

	tween:Play()
end
```

```rivet,new
fn open(door: Part) {
    let goal = ["Position": door.Position + Vector3(0, 10, 0)]
    let tween = TweenService.Create(door, TweenInfo.new(1, .Quad), goal) ?? return

    on tween.Completed until door {
        print("open")
    }

    tween.Play()
}
```

## Respawn, teleport and kill

A character's life is one of Rivet's events: `on Players.spawned` runs for each new body, and its `life` ends at the death. The rest is Roblox's own.

```luau,beside
local Players = game:GetService("Players")
Players.RespawnTime = 3

local function sendTo(player: Player, spot: CFrame)
	local character = player.Character

	if character ~= nil then
		character:PivotTo(spot)
	end
end

local function kill(player: Player)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil

	if humanoid ~= nil then
		humanoid.Health = 0
	end
end

local function newBody(player: Player)
	player:LoadCharacterAsync()
end
```

```rivet,new
Players.RespawnTime = 3

fn send_to(player: Player, spot: CFrame) {
    player.Character?.PivotTo(spot)
}

fn kill(player: Player) {
    let body = player.Character ?? return
    body.Humanoid.Health = 0
}

fn new_body(player: Player) {
    await player.LoadCharacterAsync()
}

on Players.spawned |player, _, life| {
    print("{player.Name} is back")

    on life.ended {
        print("{player.Name} is down")
    }
}
```

[A character's life](guides/lifetimes.md#a-characters-life).

## The toolchain

| Luau | Rivet |
|---|---|
| Rojo, `rojo serve` and its plugin | `rivet dev`, with Rivet's plugin, which finds it by itself |
| `rojo build` | `rivet place` |
| Wally, pesde | `rivet add` |
| A Luau game | `rivet convert`, which writes it as Rivet |
| luau-lsp | `rivet lsp`, and the VS Code extension |
| StyLua | `rivet fmt` |
| Selene | `rivet check` |
| TestEZ, Jest-Lua, run-in-roblox | `rivet test` |

## What Rivet leaves out, on purpose

- **Globals.** Every name is declared; a typo is an error, never a new global.
- **`:` beside `.`.** One way to call a method.
- **Metatables.** Structs, with methods, cover classes; enums cover tagged tables.
- **A `nil` anywhere.** Only where a type says `?`.
- **Truthiness.** `if`, `and`, `or` and `not` take a `bool`, so `0` and `""` don't surprise anyone.
- **A bare `...` and several return values.** A function's extra values are a typed list, `prices: int...`, and what it gives back is one value, which may be a tuple.

## Luau from Rivet

Rivet uses Luau packages from Wally and pesde with their own types, and Luau modules already in your place, and the Luau that stays uses the game's Rivet files with their types, so a game can move to Rivet a part at a time. [Packages and Luau](guides/packages.md).

`rivet convert` moves a whole Rojo game, or a place file, at once: it writes each script and module as Rivet, keeps as Luau, in the game's `place/` folder, what Rivet can't write yet, and lists the forms of Rivet's worth rewriting parts in by hand. [Every command](reference/commands.md).

# Screens

<!-- guide 110
job: a screen that shows the game's state and keeps up with it
luau: `Instance.new` chains, React or Fusion
-->

A screen in Rivet is written once, as a tree of Instances whose properties read the game's state. When what a property reads changes, the property is set again. There is no handler that sets `.Text`, and no library: no React, no Fusion, no `Instance.new` chains.

## A tree of Instances

An Instance's children go in a block after it. The tree is made, then put into its parent at once:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Hello", ResetOnSpawn: false, Parent: gui) {
        Frame(Size: UDim2(0, 240, 0, 80), Position: UDim2(0, 20, 0, 20)) {
            UICorner(CornerRadius: UDim(0, 8))
            TextLabel(Text: "Hello", Size: UDim2(1, 0, 1, 0))
        }
    }
}
```

```luau,beside
-- In a LocalScript
local Players = game:GetService("Players")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local screen = Instance.new("ScreenGui")
screen.Name = "Hello"
screen.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 80)
frame.Position = UDim2.new(0, 20, 0, 20)

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local label = Instance.new("TextLabel")
label.Text = "Hello"
label.Size = UDim2.new(1, 0, 1, 0)
label.Parent = frame

frame.Parent = screen
screen.Parent = playerGui
```

## Properties that follow

A property follows what its value reads, through every function the value calls. When a `var` it reads changes, the property is set again:

```rivet
client var coins = 0
client var picked = "Sword"

client fn coin_text() -> string {
    if coins == 1 { "1 coin" } else { "{coins} coins" }
}

client remote fn got_coins(total: int) {
    coins = total
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Coins", ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: coin_text(), Size: UDim2(0, 200, 0, 40))

        TextLabel(
            Text: "Holding the {picked}",
            Position: UDim2(0, 0, 0, 44),
            Size: UDim2(0, 200, 0, 30),
        )
    }
}
```

```luau,beside
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local coins = 0
local picked = "Sword"

local function coinText(): string
	return if coins == 1 then "1 coin" else `{coins} coins`
end

local coinScreen = Instance.new("ScreenGui")
coinScreen.Name = "Coins"
coinScreen.ResetOnSpawn = false

local coinLabel = Instance.new("TextLabel")
coinLabel.Text = coinText()
coinLabel.Size = UDim2.new(0, 200, 0, 40)
coinLabel.Parent = coinScreen

local pickedLabel = Instance.new("TextLabel")
pickedLabel.Text = `Holding the {picked}`
pickedLabel.Position = UDim2.new(0, 0, 0, 44)
pickedLabel.Size = UDim2.new(0, 200, 0, 30)
pickedLabel.Parent = coinScreen
coinScreen.Parent = playerGui

local gotCoins = ReplicatedStorage:WaitForChild("GotCoins") :: RemoteEvent

gotCoins.OnClientEvent:Connect(function(total: number)
	coins = total
	coinLabel.Text = coinText()
end)

local function pick(name: string) -- the one way to change picked, or a label is left behind
	picked = name
	pickedLabel.Text = `Holding the {picked}`
end
```

When `got_coins` sets `coins`, the first label's text is set again; the second label reads nothing that changed, so nothing is done to it. Changes one after another, `first = top` then `last = bottom`, set what follows them once, after both.

Setting a `var` to what it holds already sets what follows it again too. Code that runs in every frame asks first:

```rivet
client var blow = 0.0       -- how dark a hit makes the screen, 1 to 0

client {
    on RunService.PreRender |dt| {
        if blow > 0 {
            blow = math.max(0, blow - dt)
        }
    }
}
```

Say a property where the Instance is made. A line after it is a line like any other, which runs once, and it warns:

```rivet,warns
client var chosen = "Oak"

client remote fn choose(sword: string) {
    chosen = sword
}

on Players.entered |player| {
    choose(player, "Iron")
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Swords", Parent: gui) {
        for sword in ["Oak", "Iron", "Gold"] {
            let label = TextLabel(Text: sword)
            label.TextTransparency = if sword == chosen { 0 } else { 0.5 }
        }
    }
}
```

```text
main.rivet:18:38: warning: this line sets `TextTransparency` once, as the screen is made, so it won't follow `chosen`
  18 |             label.TextTransparency = if sword == chosen { 0 } else { 0.5 }
     |                                      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    help: give it as the Instance is made, `TextLabel(TextTransparency: ...)`: that follows what it reads
```

`TextLabel(Text: sword, TextTransparency: if sword == chosen { 0 } else { 0.5 })` follows `chosen`. Where a function makes the label, give it the value, `sword_label(sword, sword == chosen)`, and let it say the property as it makes it.

What is in a struct, list or map is followed too, and the change may be made through any name: a `var`'s, a `let`'s, a loop's, or that of a function given one of the rows. Every label below shows the new coins after `pay_all`, and after `pay`:

```rivet
struct Row {
    name: string
    coins: int = 0
}

client var rows = [Row(name: "Ana"), Row(name: "Bo")]

client fn board() -> Frame {
    Frame() {
        for row in rows {
            TextLabel(Text: "{row.name}: {row.coins} coins")
        }
    }
}

client fn pay(row: Row, coins: int) {
    row.coins += coins
}

client fn pay_all() {
    for row in rows {
        pay(row, 5)
    }
}
```

The screen may read it through any name as well. `tag` below is given one foe, and its label shows that foe's health for as long as it stands:

```rivet
struct Foe {
    name: string
    body: Part
    health: number = 100
}

let foes: [Foe] = []

fn tag(foe: Foe) {
    BillboardGui(Size: UDim2.fromOffset(120, 40), Parent: foe.body) {
        TextLabel(Text: "{foe.name}: {math.ceil(foe.health)}", Size: UDim2.fromScale(1, 1))

        if foe.health < 20 {
            TextLabel(Text: "Weak", Size: UDim2.fromScale(1, 1), Position: UDim2.fromScale(0, 1))
        }
    }
}

fn add_foe(name: string) {
    let foe = Foe(name: name, body: Part(Name: name, Anchored: true, Parent: workspace))
    foes.push(foe)
    tag(foe)
}

fn poison(dt: number) {
    for foe in foes {
        foe.health -= dt
    }
}

add_foe("Rat")

on RunService.Heartbeat |dt| {
    poison(dt)
}
```

```luau,beside
local function tag(foe: Foe)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(120, 40)

	local health = Instance.new("TextLabel")
	health.Size = UDim2.fromScale(1, 1)
	health.Parent = gui

	local weak: TextLabel? = nil
	gui.Parent = foe.body

	local shown = ""
	local connection

	connection = RunService.Heartbeat:Connect(function()
		if not gui.Parent then
			connection:Disconnect() -- or it runs for every foe there ever was
			return
		end

		local text = `{foe.name}: {math.ceil(foe.health)}`

		if text ~= shown then
			shown = text
			health.Text = text
		end

		if foe.health < 20 and not weak then
			local label = Instance.new("TextLabel")
			label.Text = "Weak"
			label.Size = UDim2.fromScale(1, 1)
			label.Position = UDim2.fromScale(0, 1)
			label.Parent = gui
			weak = label
		elseif foe.health >= 20 and weak then
			weak:Destroy()
			weak = nil
		end
	end)
end
```

A change is shown at once, but for two: what the game's code of each frame changes, as `poison` does, and what a parameter or a loop's name holds. Those are read once a frame, and set only where they differ, so a foe hit a hundred times in a frame has its label set once.

A loop over such a list is read whole in every frame while its window is open. The evening's map made a row for each of its field's 2,753 boxes, some of which move, and cost 3 ms of every frame. What stands still is picked once, into a list of its own:

```rivet
struct Box {
    at: Vector3
    size: Vector3
}

struct Patch {
    at: UDim2
    size: UDim2
}

let boxes = [Box(at: Vector3(10, 0, 20), size: Vector3(4, 3, 1))]

client let PATCHES = boxes.map(|box| Patch(
    at: UDim2.fromScale(box.at.X / 100, box.at.Z / 100),
    size: UDim2.fromScale(box.size.X / 100, box.size.Z / 100),
))

client fn ground(into: Frame) {
    for patch in PATCHES {
        Frame(Position: patch.at, Size: patch.size, Parent: into)
    }
}
```

A loop that makes a label each turn meets this too. Every label below follows `y`, so all of them would end where the last one is; Rivet warns, and shows the line that keeps each turn's value:

```rivet,warns
fn rows(names: [string], into: Frame) {
    var y = 0

    for name in names {
        TextLabel(Text: name, Position: UDim2.fromOffset(0, y), Parent: into)
        y += 30
    }
}

rows(["Ana", "Bo"], Frame(Parent: workspace))
```

```text
main.rivet:5:41: warning: each `TextLabel` made here follows `y`, which line 6 sets again before anything waits, so all of them end with the last value
  5 |         TextLabel(Text: name, Position: UDim2.fromOffset(0, y), Parent: into)
    |                                         ^^^^^^^^^^^^^^^^^^^^^^
   help: keep the value as it is now, on the line before: `let position = UDim2.fromOffset(0, y)`
```

What a property can follow:

- a `var` or `client var`
- a [`synced var`](synced.md), as the server last sent it
- `Purse.mine`, the client's own [saved struct](saving.md), and `Runner.mine`, its own [player struct](players.md#what-their-screen-shows-of-it-mine)
- a [tag struct's](tags.md) field
- a [`client input struct`'s](input.md) state, `Menu.scores.GetState()`
- a property of a service: `UserInputService.PreferredInput` and `GuiService.ViewportDisplaySize`
- a property of any Instance: [`humanoid.Health`](#a-health-bar), `camera.ViewportSize`, another label's `Text`
- who can play, `"{Players.playing().len()} here"`, and whether a player lives, `me.life() == nil`
- the clock, `Moment.now()`, [every frame](#a-countdown-everyone-sees)

### A window that is switched off

A window whose `ScreenGui` has `Enabled` false costs next to nothing. What it reads once a frame, the clock and long lists among it, waits, and is right in the first picture that shows it again, so nobody sees an old value. The evening's map cost 3 ms of every frame while it was closed, and costs 0.01 now, both off Roblox.

```rivet
client var is_open = false

client fn switch_scores() {
    is_open = not is_open
}

client fn scores(names: [string], ends: Moment) -> ScreenGui {
    ScreenGui(Enabled: is_open) {
        TextLabel(Text: "{math.ceil(ends - Moment.now())} seconds left")

        for name in names {
            TextLabel(Text: name)
        }
    }
}
```

```luau,beside
local isOpen = false
local switched = Instance.new("BindableEvent")

local function switchScores()
	isOpen = not isOpen
	switched:Fire()
end

local function scores(names: { string }, ends: number): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Enabled = isOpen

	local left = Instance.new("TextLabel")
	left.Parent = gui

	local list = Instance.new("Frame")
	list.Parent = gui

	local shownNames: { string } = {}

	local function draw()
		if not gui.Enabled then
			return -- or a closed window costs as much as an open one
		end

		local text = `{math.ceil(ends - workspace:GetServerTimeNow())} seconds left`

		if left.Text ~= text then
			left.Text = text
		end

		if table.concat(names, "\n") ~= table.concat(shownNames, "\n") then
			shownNames = table.clone(names)
			list:ClearAllChildren()

			for _, name in names do
				local label = Instance.new("TextLabel")
				label.Text = name
				label.Parent = list
			end
		end
	end

	local everyFrame = RunService.PreRender:Connect(draw)
	local shown = switched.Event:Connect(function()
		gui.Enabled = isOpen
		draw() -- or its first picture shows what was there when it closed
	end)

	gui.Destroying:Once(function()
		everyFrame:Disconnect()
		shown:Disconnect()
	end)

	return gui
end
```

This goes on while a window is off:

- what is told of a change, a `var`, a synced name or `.mine`: it is set as it changes, which costs nothing in a frame without one
- the `ScreenGui`'s own properties, such as `Enabled: Moment.now() < ends`
- a `Sound`, which is heard with no window open
- a `for`, an `if` or a `match` that does more than show: one whose lines set a name outside it, send, print, or call what may do so
- a screen in the world, a `SurfaceGui` or a `BillboardGui`, and what is in nothing yet
- a window that is on, and hides its frame with `Visible: false`: to hide what costs much, switch its `ScreenGui` off

Code that looks into a window that is off finds it as it would be now: `label.Text`, `frame.AbsoluteSize` and `rows.GetChildren()` work it out first. Only a [Luau package](packages.md) that reads the window by itself finds it as it was when it closed, and `ChildRemoved` tells of a row that went meanwhile as the window opens.

When all screens together take over 1 ms in nearly every frame, Rivet says so, and names the loop that takes most of it. The MicroProfiler shows them as `screens`, with each loop of 32 rows or more by its place:

```text
slow: the screens take 2.9 ms of every frame (a frame has 16.7 ms), most of it the `for` at map.rivet:181
```

### A health bar

Roblox changes a Humanoid's `Health`, not your code. A property that reads it follows it all the same, and goes on with the next character when the player comes back:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: "{me.Character?.Humanoid.Health ?? 0}", Size: UDim2.fromOffset(200, 40))
    }
}
```

```luau,beside
-- In a LocalScript
local Players = game:GetService("Players")
local me = Players.LocalPlayer

local screen = Instance.new("ScreenGui")
screen.ResetOnSpawn = false

local label = Instance.new("TextLabel")
label.Size = UDim2.fromOffset(200, 40)
label.Parent = screen
screen.Parent = me:WaitForChild("PlayerGui")

local function follow(character)
	local humanoid = character:WaitForChild("Humanoid")

	local function show()
		label.Text = tostring(humanoid.Health)
	end

	show()
	humanoid.HealthChanged:Connect(show)
end

me.CharacterAdded:Connect(follow)

if me.Character then
	follow(me.Character)
end
```

Roblox changes a few properties without a signal: a Part's `Position` and `CFrame`, a sound's `TimePosition`, `mouse.X`. In Luau a label of one shows the first value for good, unless a loop sets it. In Rivet it is read again every frame, as the clock is, and set when what it shows changed:

```rivet
let lift = Part(Name: "Lift", Anchored: true, Parent: workspace)

SurfaceGui(Parent: lift) {
    TextLabel(Text: "{math.round(lift.Position.Y)} m", Size: UDim2.fromScale(1, 1))
}
```

An `if` or `match` that reads one asks every frame, and is made again only when its answer changes:

```rivet
let lift = Part(Name: "Lift", Anchored: true, Parent: workspace)

SurfaceGui(Parent: lift) {
    if lift.Position.Y > 50 {
        TextLabel(Text: "High", Size: UDim2.fromScale(1, 1))
    }
}
```

One that gives what it read a name could be made again every frame, so it is an error, and so is a `for` that skips some of its rows:

```rivet,fails
let lift = Part(Name: "Lift", Anchored: true, Parent: workspace)

fn floor() -> number? {
    if lift.Position.Y > 0 { lift.Position.Y // 12 } else { nil }
}

SurfaceGui(Parent: lift) {
    if let floor = floor() {
        TextLabel(Text: "Floor {floor}", Size: UDim2.fromScale(1, 1))
    }
}
```

```text
main.rivet:8:5: error[screen]: this block reads `Part.Position`, which Roblox changes without telling, so it would be made again every frame
  8 |     if let floor = floor() {
    |     ^^^^^^^^^^^^^^^^^^^^^^^^
   help: ask it in a plain `if`, which is made again only when its answer changes: `if part.Position.Y < 0 { ... }`
```

Roblox says of no property which of the two it is, so all of them were tried on a real server: 1,552 told, and [the others are listed](../../compiler/roblox/tells.txt).

### What is built in the world stays

A Part, a light or a sound isn't a screen: it stays as it was built. Each Part of this sea stays where the loop put it, and a wall given `Vector3(from * 4, 0, z)` stays there when `from` goes on:

```rivet
fn sea() {
    var x = 0

    while x < 1024 {
        Part(Name: "Sea", Position: Vector3(x, 0, 0), Anchored: true, Parent: workspace)
        x += 64
    }
}

sea()
```

What is there to change it later still moves it: a name at the top of a file, a `var` a handler sets, `Purse.mine`, a [tag's](tags.md) field, a service's property and the clock. This door opens and closes:

```rivet
fn door(at: Vector3) {
    var is_open = false
    let door = Part(Position: at, Transparency: if is_open { 0.8 } else { 0 }, Anchored: true, Parent: workspace)
    let prompt = ProximityPrompt(ActionText: if is_open { "Close" } else { "Open" }, Parent: door)

    on prompt.Triggered {
        is_open = not is_open
    }
}

door(Vector3(0, 4, 0))
```

A Gui on a Part, a `ProximityPrompt` and a value on the leaderboard show something, so they follow all they read, as a screen does. A value made with what a function was given, `IntValue(Name: "Worth", Value: ore.worth)`, keeps the worth the ore had then.

### A client's copy of a save

A client can read its copy of a save, not change it. In Luau the copy changes, the server's doesn't, and the screen shows gears the player doesn't have until the next send:

```rivet,fails
saved struct Workshop {
    gears: int = 0
}

client fn hire(cost: int) {
    Workshop.mine.gears -= cost
}
```

```text
main.rivet:6:5: error[side]: `Workshop` is the server's, sent to this client: a change here would be lost
  6 |     Workshop.mine.gears -= cost
    |     ^^^^^^^^^^^^^^^^^^^^^^^^^^^
   help: change it on the server, from a server remote
```

## Buttons

`let` names a child, and `on` handles its event:

```rivet
client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Pick", ResetOnSpawn: false, Parent: gui) {
        let bow = TextButton(Text: "Bow", Visible: picked != "Bow") {
            UICorner(CornerRadius: UDim(0, 8))
        }

        on bow.Activated {
            picked = "Bow"
        }
    }
}
```

```luau,beside
local pickScreen = Instance.new("ScreenGui")
pickScreen.Name = "Pick"
pickScreen.ResetOnSpawn = false

local bow = Instance.new("TextButton")
bow.Text = "Bow"
bow.Visible = picked ~= "Bow"
bow.Parent = pickScreen

local bowCorner = Instance.new("UICorner")
bowCorner.CornerRadius = UDim.new(0, 8)
bowCorner.Parent = bow
pickScreen.Parent = playerGui

bow.Activated:Connect(function()
	pick("Bow")
	bow.Visible = false
end)
```

The button hides once the bow is picked, since `Visible` reads `picked`.

## Lists and choices: for, if and match in the tree

A `UIListLayout` or `UIGridLayout` lays the children out in the order written. In Roblox one sorts them by name unless its `SortOrder` says otherwise, so a list's Frames show above the title written before them; Rivet sets `SortOrder` to `LayoutOrder` where you write none.

The order holds when a list changes too: a row that moves up in `names` moves up on the screen, and a row an `if` makes again comes back to its line. Rivet gives the children their `LayoutOrder` for that. Give one of them a `LayoutOrder` yourself, `TextLabel(Text: name, LayoutOrder: -score)` say, and the order of that list is yours.

A `for` in the tree makes a row for each item, and an `if` or `match` is made again when its answer changes:

```rivet
client var names: [string] = []

client remote fn show_names(list: [string]) {
    names = list
}

client fn name_row(name: string) -> Frame {
    Frame(Size: UDim2(1, 0, 0, 30)) {
        TextLabel(Text: name, Size: UDim2(1, 0, 1, 0))
    }
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Names", ResetOnSpawn: false, Parent: gui) {
        Frame(Size: UDim2(0, 200, 0, 300), Visible: names.len() > 0) {
            UIListLayout()

            for name in names {
                name_row(name)
            }
        }

        if names.len() == 0 {
            TextLabel(Text: "Nobody yet")
        }
    }
}

on Players.entered {
    let list: [string] = []

    for player in Players.playing() {
        list.push(player.Name)
    }

    show_names.all(list)
}
```

```luau,beside
local nameScreen = Instance.new("ScreenGui")
nameScreen.Name = "Names"
nameScreen.ResetOnSpawn = false

local list = Instance.new("Frame")
list.Size = UDim2.new(0, 200, 0, 300)
list.Visible = false
list.Parent = nameScreen

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local nobody = Instance.new("TextLabel")
nobody.Text = "Nobody yet"
nobody.Parent = nameScreen
nameScreen.Parent = playerGui

local rows: { [string]: Frame } = {}

local function nameRow(name: string): Frame
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 30)

	local text = Instance.new("TextLabel")
	text.Text = name
	text.Size = UDim2.new(1, 0, 1, 0)
	text.Parent = row
	return row
end

local showNames = ReplicatedStorage:WaitForChild("ShowNames") :: RemoteEvent

showNames.OnClientEvent:Connect(function(names: { string })
	for name, row in rows do -- the rows of names that went
		if not table.find(names, name) then
			row:Destroy()
			rows[name] = nil
		end
	end

	for i, name in names do -- and of names that came
		local row = rows[name] or nameRow(name)
		row.LayoutOrder = i
		row.Parent = list
		rows[name] = row
	end

	list.Visible = #names > 0
	nobody.Visible = #names == 0
end)
```

A `for x in list` keeps each row whose item is the same as before, so a list where one name is added makes one row, not all of them. A `for (i, x) in list.enumerate()` keeps each row whose item is the same at the same place: a name added at the end makes one row, and one taken out makes again only the rows after it, whose places moved. A `for i in a..b` keeps each row whose `i` is still in the range.

An `if` stays while its answer does, however often what it reads is set. This label is made once, when the first squad is picked, and its text is set again with each one more:

```rivet
client var picked: [int] = []

client fn keys() -> Frame {
    Frame() {
        if picked.len() > 0 {
            TextLabel(Text: "{picked.len()} picked")
        }
    }
}
```

`if let deal = offer` stays while `offer` holds the same, and a `match` stays while its case and what that holds are the same.

What a screen shows may be taken out of the game's list meanwhile: its label goes on showing it until `target` is set. So the line that takes it out sets it:

```rivet
struct Boss {
    name: string
    health: int = 100
}

client let bosses: [Boss] = []
client var target: Boss? = nil

client fn boss_label() -> Frame {
    Frame() {
        if let boss = target {
            TextLabel(Text: "{boss.name}: {boss.health}")
        }
    }
}

client fn finish(boss: Boss) {
    bosses.retain(|one| one != boss)

    if target == boss {
        target = nil
    }
}
```

Two things make a row or a block again more often:

- A line of its own that reads what changes and is no property, `label.Text = "{picked.len()} picked"`. Only making the block again runs it again, so that happens at each change.
- A handler that changes the item or asks for it, `thing.count += 1`. Then an item that holds the same but is another one makes the row again, so the button never changes one that is gone.

## Parts of a screen as functions

A function whose last line makes an Instance with a block gives it; calling it in a tree puts it there, as `name_row` does above. A call of such a function takes a block of children too, which go in after the function's own:

```rivet
client fn card(title: string) -> Frame {
    Frame(Size: UDim2(0, 200, 0, 100)) {
        UIListLayout()
        TextLabel(Text: title)
    }
}

client fn pages(count: int) -> Frame {
    var page = 1

    card("Pages") {
        for i in page..math.min(page + 2, count) {
            TextLabel(Text: "page {i}")
        }

        let next = TextButton(Text: "Next")

        on next.Activated {
            page = math.min(page + 1, count)
        }
    }
}
```

```luau,beside
local function card(title: string): Frame
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 200, 0, 100)
	Instance.new("UIListLayout").Parent = frame

	local heading = Instance.new("TextLabel")
	heading.Text = title
	heading.Parent = frame
	return frame
end

local function pages(count: number): Frame
	local page = 1
	local frame = card("Pages")
	local shown: { TextLabel } = {}

	local next = Instance.new("TextButton")
	next.Text = "Next"
	next.LayoutOrder = 100
	next.Parent = frame

	local function draw() -- called wherever page changes
		for _, label in shown do
			label:Destroy()
		end

		table.clear(shown)

		for i = page, math.min(page + 2, count) do
			local label = Instance.new("TextLabel")
			label.Text = `page {i}`
			label.LayoutOrder = i
			label.Parent = frame
			table.insert(shown, label)
		end
	end

	next.Activated:Connect(function()
		page = math.min(page + 1, count)
		draw()
	end)

	draw()
	return frame
end
```

A `var` inside such a function, `page` here, belongs to the Instances that call made: each card has its own, and it ends with them.

What such a function is given follows too, as it would written in place. `label("{coins} coins")` sets the label's text again when `coins` changes, through every function that passes it on, and a `let` in such a function follows what it read, so the `if` below is made again when the bow is bought:

```rivet
client var coins = 0
client var owned: [string] = []

client remote fn got(total: int, items: [string]) {
    coins = total
    owned = items
}

client fn label(text: string) -> TextLabel {
    TextLabel(Text: text, Size: UDim2(1, 0, 0, 30))
}

client fn item_row(item: string) -> Frame {
    let have = owned.contains(item)

    Frame(Size: UDim2(1, 0, 0, 30)) {
        if have {
            label("{item}: yours")
        } else {
            label("{item}: 50 coins")
        }
    }
}

client fn wallet() -> Frame {
    Frame(Size: UDim2(0, 200, 0, 60)) {
        UIListLayout()
        label("{coins} coins")
        item_row("Bow")
    }
}

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Wallet", ResetOnSpawn: false, Parent: gui) {
        wallet()
    }
}

on Players.entered |player| {
    got(player, 50, ["Bow"])
}
```

```luau,beside
local wallet = Instance.new("Frame")
wallet.Size = UDim2.new(0, 200, 0, 60)
Instance.new("UIListLayout").Parent = wallet

local function line(parent: Instance): TextLabel
	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, 0, 0, 30)
	text.Parent = parent
	return text
end

local coinLine = line(wallet)
local bowLine = line(wallet)

local function update(total: number, owned: { string }) -- each line that reads either
	coinLine.Text = `{total} coins`
	bowLine.Text = if table.find(owned, "Bow") then "Bow: yours" else "Bow: 50 coins"
end

update(0, {})

local walletScreen = Instance.new("ScreenGui")
walletScreen.Name = "Wallet"
walletScreen.ResetOnSpawn = false
wallet.Parent = walletScreen
walletScreen.Parent = playerGui

local got = ReplicatedStorage:WaitForChild("Got") :: RemoteEvent
got.OnClientEvent:Connect(update)
```

A `let` anywhere else keeps the value it was given, and so does a `Moment`: `let opened = Moment.now()` stays when the screen opened. What changes in a struct, list or map a `let` holds is followed. A value that changes something as it is worked out is worked out once, and the property that reads it [warns](../errors.md#warnings), naming what it won't follow.

## Seeing a screen without playing

A `story` shows one screen on its own, with the values it reads made up. `rivet story` prints it, an Instance a line. Then it says what is wrong with it on a phone held either way, a tablet, a computer and a TV, each also with Roblox's largest text and words 40% longer:

| It says | When |
|---|---|
| is cut off, runs out of its box, has no room | words or a button don't show whole |
| lies on, is under | words cover words, or lie under Roblox's buttons or the game's touch buttons |
| a finger needs 44 | a button is too small to tap |
| shows an empty box for ✕ | no font of Roblox's has the sign: `×` is there, and so are ✓, → and the emoji |
| the button is gone and a gamepad is still on it | a press destroyed the button, and Roblox picks no other: a `window` does |
| a gamepad can't pick it | a gamepad can't reach it, or only a mouse explains it (`MouseEnter` without `SelectionGained`) |
| it stopped | pressing it stopped with an error, with the line |
| too small to read | a warning that fails nothing |

`rivet story my-game --pictures shots` draws it on each. `rivet test` shows each once, so a screen that is wrong somewhere fails the game's tests.

```rivet
story("a card titled Pages") {
    card("Pages")
}
```

```text
$ rivet story my-game
FAIL  a card titled Pages
  ScreenGui  "Story"
    Frame  size {0, 200}, {0, 100}
      UIListLayout
      TextLabel  text "Pages"  size {0, 0}, {0, 0}

  wrong  every device: "Pages" is cut off by the screen's left edge: 16 of its 32 pixels
  wrong  every device: "Pages" runs out of its box: it is 32 wide, and the box 0
  wrong  every device with the largest text and longer words: "Paagees" is under Roblox's own buttons, in the corner
  small  every device: "Pages" is 12 high, too small to read there

```

## A screen that fits every device

`rivet.window` holds what a screen needs so that it fits. `fit()` in a ScreenGui draws all of it half as large again on a TV. `room()` is how wide and high the screen is, in the pixels the ScreenGui is written in. `finger()` is the least height of a button: 44 by touch, 34 otherwise.

A property of a service is followed too. `UserInputService.PreferredInput` is keyboard and mouse, gamepad or touch, whichever the player used last:

```rivet
use rivet.window.{fit, room}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Fit", ResetOnSpawn: false, Parent: gui) {
        fit()

        TextLabel(
            Text: if UserInputService.PreferredInput == .Touch { "Tap to buy" } else { "Click to buy" },
            Size: UDim2(if room().X < 600 { 1 } else { 0.5 }, -24, 0, 0),
            AutomaticSize: .Y,
            TextWrapped: true,
            TextSize: 24,
        )
    }
}
```

```luau,beside
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local fitScreen = Instance.new("ScreenGui")
fitScreen.Name = "Fit"
fitScreen.ResetOnSpawn = false

local scale = Instance.new("UIScale")
scale.Parent = fitScreen

local hint = Instance.new("TextLabel")
hint.AutomaticSize = Enum.AutomaticSize.Y
hint.TextWrapped = true
hint.TextSize = 24
hint.Parent = fitScreen

local camera = workspace.CurrentCamera

local function fit()
	scale.Scale = if GuiService.ViewportDisplaySize == Enum.DisplaySize.Large then 1.5 else 1
	local narrow = camera.ViewportSize.X / scale.Scale < 600
	hint.Size = UDim2.new(if narrow then 1 else 0.5, -24, 0, 0)
end

local function forDevice()
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	hint.Text = if touch then "Tap to buy" else "Click to buy"
end

fit()
forDevice()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(fit)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(forDevice)
fitScreen.Parent = playerGui
```

Four habits keep a screen whole on a phone and with Roblox's largest text:

- Words get `TextWrapped: true` and `AutomaticSize: .Y`, not a height of their own. Roblox lets such a text grow only as high as the window it scrolls in, and leaves out its last lines. So what can be longer, as whose work is in the game, is several labels in one list. And words below a panel go beside it, not in it at `UDim2.fromScale(0, 1)`: what grows gets no room beyond the end of its parent, and is one line high there.
- A list that can grow goes in a `ScrollingFrame` with `AutomaticCanvasSize: .Y`.
- A `UISizeConstraint` keeps a panel from growing on a computer, and its `Size` is a share of the screen.
- A phone held upright gets one column: `if room().X < 600`.

## A bag, with a mouse, a finger or a gamepad

A window opens over the game. `Window(keys: Keys)` knows whether it is open, and `window("Bag", bag)` is its ScreenGui. While it is open the mouse is free and the game's keys are off, their touch buttons with them. They are on again once no window needs them off, if they were before or the game turned them on meanwhile. A gamepad always has something in it picked, and B, or Backspace on a keyboard, closes it. One window is open at a time. It is a `var`, so that a screen that reads `bag.open`, such as `Visible: not bag.open`, follows it:

```rivet
use rivet.window.{Window, finger, window}

input struct Keys {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Cut")
    cut: bool
}

client input struct Menu {
    @keys(.C, .ButtonY, touch: "Bag")
    bag: bool
}

saved struct Pack {
    things: [string] = ["Bone grip"]
    worn: string = "Bone grip"
}

server remote fn wear(player: Player, name: string) {
    let pack = Pack.of(player) ?? return

    if pack.things.contains(name) {
        pack.worn = name
    }
}

client var bag = Window(keys: Keys)

client fn row(name: string) -> TextButton {
    let pick = TextButton(
        Text: if Pack.mine.worn == name { "{name}, worn" } else { name },
        Size: UDim2(1, 0, 0, finger()),
        AutomaticSize: .Y,
        TextWrapped: true,
        TextSize: 22,
    )

    on pick.Activated {
        wear(name)
    }

    pick
}

client fn bag_screen() -> ScreenGui {
    window("Bag", bag) {
        Frame(
            AnchorPoint: Vector2(0.5, 0.5),
            Position: UDim2.fromScale(0.5, 0.5),
            Size: UDim2(1, -24, 1, -24),
        ) {
            UISizeConstraint(MaxSize: Vector2(500, 600))

            let close = TextButton(
                Text: "×",
                AnchorPoint: Vector2(1, 0),
                Position: UDim2(1, 0, 0, 0),
                Size: UDim2(0, 44, 0, 44),
                TextSize: 34,
            )

            on close.Activated {
                bag.hide()
            }

            ScrollingFrame(
                Position: UDim2(0, 0, 0, 52),
                Size: UDim2(1, 0, 1, -52),
                CanvasSize: UDim2(0, 0, 0, 0),
                AutomaticCanvasSize: .Y,
            ) {
                UIListLayout(Padding: UDim(0, 6))

                for name in Pack.mine.things {
                    row(name)
                }
            }
        }
    }
}

client {
    bag_screen().Parent = await Players.LocalPlayer!.PlayerGui

    on Menu.bag.Pressed {
        bag.toggle()
    }
}

story("a full bag") {
    for i in 1..20 {
        Pack.mine.things.push("Ring {i}")
    }

    bag.show()
    bag_screen()
}
```

The story opens the window as the key does. `rivet story` then shows it on each device, with the largest text too, and presses every button in it.

The crypt's bag is this one with its own colours and lettering: [things.rivet](../../examples/crypt/things.rivet). `rivet.window` has no colours, fonts or rounded corners, so two games' windows need not look alike.

## A countdown everyone sees

A `Moment` is a point on the clock the server and every client share, so a round's end set on the server is the same moment on each screen. A property that reads `Moment.now()` follows the clock, set again each frame; `clock_to` from `rivet.time` writes the time left as `"1:05"`:

```rivet
use rivet.time.{clock_to}

synced var round_ends = Moment.now()

fn start_round() {
    round_ends = Moment.now() + 120
}

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    ScreenGui(Name: "Round", ResetOnSpawn: false, Parent: gui) {
        TextLabel(Text: "{clock_to(round_ends)} left", Visible: Moment.now() < round_ends)
    }
}
```

```luau,beside
-- On the server: the end is sent once, not each second
local roundEnds = Instance.new("NumberValue")
roundEnds.Name = "RoundEnds"
roundEnds.Parent = ReplicatedStorage

local function startRound()
	roundEnds.Value = workspace:GetServerTimeNow() + 120
end

-- In a LocalScript
local RunService = game:GetService("RunService")
local ends = ReplicatedStorage:WaitForChild("RoundEnds") :: NumberValue

local clockScreen = Instance.new("ScreenGui")
clockScreen.Name = "Round"
clockScreen.ResetOnSpawn = false

local clock = Instance.new("TextLabel")
clock.Parent = clockScreen
clockScreen.Parent = playerGui

local shownText = ""

RunService.PreRender:Connect(function()
	local left = math.max(math.ceil(ends.Value - workspace:GetServerTimeNow()), 0)
	local text = string.format("%d:%02d left", left // 60, left % 60)
	clock.Visible = left > 0

	if text ~= shownText then -- set only when it changes, not each frame
		shownText = text
		clock.Text = text
	end
end)
```

An `if` that reads the clock is made again when its answer changes, not every frame, so what shows only for a while can be a block of its own:

```rivet
synced var storm_starts = Moment.now()

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Storm", ResetOnSpawn: false, Parent: gui) {
        if Moment.now() < storm_starts and Moment.now() > storm_starts - 10 {
            TextLabel(Text: "The storm is coming")
        }
    }
}
```

A moment shown as it is would read "1797302940.2 left", as it does in Luau. Rivet asks what you meant:

```rivet,fails
synced var round_ends = Moment.now()

client fn round_text() -> string {
    "{round_ends} left"
}
```

```text
main.rivet:4:7: error[wrong-type]: a `{value}` in a string is never a moment's own number
  4 |     "{round_ends} left"
    |       ^^^^^^^^^^
   help: a moment is shown as the time to it or since it: `{clock_to(ends)}`, from `use rivet.time.{clock_to}`
```

## Screens in the world

A `SurfaceGui` or `BillboardGui` is built the same way, on the server or a client:

```rivet
var round = 1

SurfaceGui(Name: "Round", Parent: workspace) {
    TextLabel(Text: "Round {round}", Size: UDim2(1, 0, 1, 0))
}

fn next_round() {
    round += 1
}
```

```luau,beside
local round = 1

local board = Instance.new("SurfaceGui")
board.Name = "Round"

local roundLabel = Instance.new("TextLabel")
roundLabel.Text = `Round {round}`
roundLabel.Size = UDim2.new(1, 0, 1, 0)
roundLabel.Parent = board
board.Parent = workspace

local function nextRound()
	round += 1
	roundLabel.Text = `Round {round}`
end
```

## Where it is in the reference

[language.md, Screens](../../language.md#screens). The style guide's [screens section](../style.md#screens) shows the habits to keep.

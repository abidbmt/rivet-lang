# Input

<!-- guide 130
job: controls for keyboard, gamepad and touch, written once
luau: `UserInputService` per device, ContextActionService
-->

A player swings with a mouse click, a gamepad's right trigger, or a button on a phone's screen. In Luau that is three pieces of code, and the server learns of each through a remote you write. In Rivet it is one `input struct`.

```rivet
input struct Controls {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool

    @keys((.Q, .E), (.ButtonL1, .ButtonR1), touch: nil)
    turn: number

    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    lean: Vector2
}
```

```luau,beside
-- StarterPlayerScripts/Controls.client.luau: Roblox's input actions, by hand
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local sendRemote = ReplicatedStorage:WaitForChild("Controls") :: RemoteEvent
local context = Instance.new("InputContext")
context.Name = "Controls"

local function action(name: string, kind: Enum.InputActionType): InputAction
	local made = Instance.new("InputAction")
	made.Name = name
	made.Type = kind
	made.Parent = context
	return made
end

local swing = action("swing", Enum.InputActionType.Bool)

for _, key in { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2 } do
	local binding = Instance.new("InputBinding")
	binding.KeyCode = key
	binding.Parent = swing
end

local turn = action("turn", Enum.InputActionType.Direction1D)

for _, pair in { { Enum.KeyCode.Q, Enum.KeyCode.E }, { Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1 } } do
	local binding = Instance.new("InputBinding")
	binding.Down = pair[1]
	binding.Up = pair[2]
	binding.Parent = turn
end

local lean = action("lean", Enum.InputActionType.Direction2D)
local keys = Instance.new("InputBinding")
keys.Up = Enum.KeyCode.W
keys.Left = Enum.KeyCode.A
keys.Down = Enum.KeyCode.S
keys.Right = Enum.KeyCode.D
keys.Parent = lean

local stick = Instance.new("InputBinding")
stick.KeyCode = Enum.KeyCode.Thumbstick1
stick.Parent = lean

-- The touch button, shown only while the player plays by touch
local touchGui = Instance.new("ScreenGui")
touchGui.Name = "TouchButtons"
touchGui.ResetOnSpawn = false

local button = Instance.new("TextButton")
button.Text = "Swing"
button.AnchorPoint = Vector2.new(1, 1)
button.Position = UDim2.new(1, -16, 0.6, 0)
button.Size = UDim2.new(0.12, 0, 0.12, 0)
button.SizeConstraint = Enum.SizeConstraint.RelativeYY
button.Parent = touchGui

local touch = Instance.new("InputBinding")
touch.UIButton = button
touch.Parent = swing

local function forDevice()
	touchGui.Enabled = UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

forDevice()
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(forDevice)
touchGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

for _, each in { swing, turn, lean } do
	each.StateChanged:Connect(function(state) -- and at most 20 a second for a stick
		sendRemote:FireServer(each.Name, state)
	end)
end

context.Parent = ReplicatedStorage
```

Each field is an action, and its type says what kind:

| Type | Action | `@keys` names |
|---|---|---|
| `bool` | a button | one key or button: `.Space`, `.MouseLeftButton`, `.ButtonR2` |
| `number`, from -1 to 1 | two keys, or a trigger | two keys, -1 then +1: `(.Q, .E)` |
| `Vector2` | four keys, or a stick | up, left, down, right: `(.W, .A, .S, .D)`, or `.Thumbstick1` |
| `Aim` | a button whose press says where the player aims, [below](#aiming) | one key or button, as a `bool` |

Every action names a keyboard or mouse key, a gamepad button, and what its touch button says, `touch: "Swing"`, or `touch: nil` for none. Leaving one out is a compile error, so no game ships without gamepad controls by accident:

```rivet,fails
input struct Controls {
    @keys(.MouseLeftButton, touch: "Swing")
    swing: bool
}
```

```text
main.rivet:3:5: error[input]: `swing` has no gamepad button, so a player with a gamepad or on a console can't use it
  3 |     swing: bool
    |     ^^^^^
   help: give it one too, such as `.ButtonX`
```

A `Vector2` has no touch button: Roblox's own thumbstick moves on a phone. It shows only for a player with a character of Roblox's. A game that moves its own things, as with [`rivet.act`](at-once.md), takes `rivet.thumb` for walking and `rivet.gaze` for looking, and then both thumbs work on a phone:

```rivet
use rivet.gaze.{Gaze}
use rivet.thumb.{Thumb}

client input struct Moves {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    walk: Vector2
}

client let gaze = Gaze()
client let thumb = Thumb()

client {
    gaze.run(Moves)
    thumb.run(Moves)

    on RunService.PreRender {
        let way = thumb.walk(Moves.walk.GetState())
        print("goes {way}, looks to {gaze.yaw}")
    }
}
```

### Keys Roblox uses too

Roblox listens to some keys itself. Shift is the one that Rivet frees for a game that binds it, with nothing to write for it:

| Key | What Roblox does with it | In a game that binds it |
|---|---|---|
| `.LeftShift`, `.RightShift` | locks the mouse, for players whose settings have shift lock on | off: `StarterPlayer.EnableMouseLockOption` is `false`. A game that wants both sets it to `true` in a line of its own |
| `.ButtonSelect`, `.BackSlash` | picks a button of the screen, if there is one, and the stick then goes from button to button | both happen. A screen that opens over the game is a [`Window`](screens.md#a-bag-with-a-mouse-a-finger-or-a-gamepad), which has a button picked by itself; then `GuiService.AutoSelectGuiEnabled = false` in a `client` block leaves the stick to the player |
| `.Tab` | shows and hides the list of players | both happen. `StarterGui.SetCoreGuiEnabled(.PlayerList, false)` in a `client` block takes the list away |
| `.Slash` | opens the chat | both happen |
| `.O`, `.I`, `.Left`, `.Right` | its own camera zooms and turns | the game isn't told, as long as the camera is Roblox's (seen with O on 25 December 2026). With a camera of its own, `.Scriptable`, it is. `Priority` and `Sink` of the context don't help |
| `.Escape`, `.F9`, `.F11`, `.F12`, `.Print`, and a gamepad's `.ButtonStart` | its menu, its console, the whole screen, a video, a picture | an error: no game can have them |

A player changes the keys themselves in [the settings](settings.md).

Shift with F1 to F5 shows Roblox's own statistics, so a game whose players run with Shift leaves F1 to F5 alone.

## On the server

Each client sends the server what the game hears of each action, and no more. An action the server hears only pressed sends each press alone, one call with nothing in it; one it hears only released sends each release. One whose state it reads, whose `StateChanged` it hears, or both `Pressed` and `Released`, sends each change with its state. One the server never names sends nothing. The server checks what arrives: a `bool` that isn't one, a number outside -1 to 1, and more than 60 calls a second are dropped.

```rivet
on Controls.swing.Pressed |player| {
    print("{player.Name} swings, leaning {Controls.of(player).lean.X}")
}

on Controls.swing.Released |player| {
    print("{player.Name} lets go")
}

on Controls.turn.StateChanged |player, value| {
    print("{player.Name} turns {value}")
}
```

```luau,beside
-- On the server
local controls = Instance.new("RemoteEvent")
controls.Name = "Controls"
controls.Parent = ReplicatedStorage

type State = { swing: boolean, turn: number, lean: Vector2 }

local states: { [Player]: State } = {}
local calls: { [Player]: { at: number, count: number } } = {}

controls.OnServerEvent:Connect(function(player, name, value)
	-- At most 60 calls a second from each player.
	local now = os.clock()
	local window = calls[player]

	if window == nil or now - window.at >= 1 then
		window = { at = now, count = 0 }
		calls[player] = window
	end

	window.count += 1

	if window.count > 60 then
		return
	end

	local state = states[player] or { swing = false, turn = 0, lean = Vector2.zero }
	states[player] = state

	if name == "swing" and type(value) == "boolean" and value ~= state.swing then
		state.swing = value
		print(if value then `{player.Name} swings, leaning {state.lean.X}` else `{player.Name} lets go`)
	elseif name == "turn" and type(value) == "number" and math.abs(value) <= 1 then
		state.turn = value
		print(`{player.Name} turns {value}`)
	elseif name == "lean" and typeof(value) == "Vector2" and value.Magnitude <= 1.01 then
		state.lean = value
	end
end)

Players.PlayerRemoving:Connect(function(player)
	states[player] = nil
	calls[player] = nil
end)
```

`Controls.of(player).turn` is the action's state now. A client sends a `number` or `Vector2` at most 20 times a second, the newest last.

An action holds the value its type says. A stick is a `Vector2`, so asking whether it is pressed is an error; in Luau the `InputAction`'s `Pressed` is there on a stick too, and never fires:

```rivet,fails
input struct Controls {
    @keys((.W, .A, .S, .D), .Thumbstick1, touch: nil)
    lean: Vector2
}

on Controls.lean.Pressed |player| {
    print("{player.Name} leans")
}
```

```text
main.rivet:6:18: error[input]: `lean` is a `Vector2`: only a `bool` is pressed and released
  6 | on Controls.lean.Pressed |player| {
    |                  ^^^^^^^
   help: `on Controls.lean.StateChanged` runs on each change
```

### How often

`@limit(per_second: 4)` before a button lets each player press it 4 times a second, as it does a [remote](remotes.md). A press past that is dropped before any handler runs, and so its release changes nothing:

```rivet,new
input struct Controls {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    @limit(per_second: 4)
    swing: bool

    @keys((.Q, .E), (.ButtonL1, .ButtonR1), touch: nil)
    turn: number
}

on Controls.swing.Pressed |player| {
    print("{player.Name} swings")
}

on Controls.turn.StateChanged |player, value| {
    print("{player.Name} turns {value}")
}
```

A button or an `Aim` takes a limit. A `number` or `Vector2` doesn't: each change carries its state, so a change dropped would leave the server's state wrong until the next, and a client sends them at most 20 times a second already.

### When a handler stops

A stop in a handler names the player and the press, and the press is among the last calls the server heard, as a remote's call is ([shipping](shipping.md#live-errors-by-rivet-line)):

```text
fishing.rivet:87: the body is gone
  at fishing.rivet:87
  in the `on` at fishing.rivet:77, sent by Ava (9911): Fishing.cast.Pressed(at: Vector3(12, 0.5, -90), part: Workspace.Harbor.Sea)
  the last calls the server heard, oldest first:
    Ava (9911): sell(), 2.2 s before
    Ava (9911): buy_rod(), 0.3 s before
    Ava (9911): Fishing.cast.Pressed(at: Vector3(12, 0.5, -90), part: Workspace.Harbor.Sea), 0.0 s before
```

Each press and release goes among them, an `Aim`'s with its point and part. A `number`'s or `Vector2`'s changes don't, since up to 20 a second would push out the calls a bug is played again from; a stop in a `StateChanged` handler still names its change, `Controls.turn.StateChanged(0.5)`.

## What the player sees

Rivet makes Roblox's own input actions from the struct on each client: `Controls` is the `InputContext`, and `Controls.swing` its `InputAction`. `Controls.Enabled = false` turns them all off. To turn them on again write `turn_on(Controls)` of `rivet.steer`: a W that was held all the while [counts then](traps.md#a-key-that-was-held-does-nothing).

To show a player which key to press, `use rivet.keycap.{keycap}` and write `keycap(Controls.swing)`: a cap with the key's name, a mouse with the button lit, both keys side by side, or the gamepad's picture, for the device in hand. By touch it is empty, since the button is on the screen. `keycap(Controls.swing, high: 24)` draws it smaller, beside small words.

Roblox has a label for this too, `InputActionLabel`, but only Studio has it so far (read on 25 December 2026): you would see the key, and your players would not. Rivet [warns of it](../errors.md#warnings).

The touch buttons are Rivet's: at the right of the screen above Roblox's jump button, three high and as many columns as they need, shown only while the player plays by touch and the struct is on (`Keys.Enabled`).

## Input for the screen alone

A `client input struct` stays on the client: its screens hear it, and the server can't. Use it for menus:

```rivet
use rivet.keycap.{keycap}

client input struct Menu {
    @keys(.Tab, .ButtonSelect, touch: "Scores")
    scores: bool
}

client var showing = false

client {
    let me = Players.LocalPlayer!
    let gui = await me.PlayerGui ?? return

    on Menu.scores.Pressed {
        showing = not showing
    }

    ScreenGui(Name: "Hints", ResetOnSpawn: false, Parent: gui) {
        keycap(Controls.swing)
        TextLabel(Text: "Turning {Controls.turn.GetState()}", Visible: showing)
    }
}
```

```luau,beside
-- In a LocalScript: a key and a gamepad button; the touch button is made as Swing's is
local menu = Instance.new("InputContext")
menu.Name = "Menu"

local scores = Instance.new("InputAction")
scores.Name = "scores"
scores.Type = Enum.InputActionType.Bool
scores.Parent = menu

for _, key in { Enum.KeyCode.Tab, Enum.KeyCode.ButtonSelect } do
	local binding = Instance.new("InputBinding")
	binding.KeyCode = key
	binding.Parent = scores
end

menu.Parent = ReplicatedStorage

local hints = Instance.new("ScreenGui")
hints.Name = "Hints"
hints.ResetOnSpawn = false

-- The key's name alone: a mouse button and a gamepad's button each need a picture
local hint = Instance.new("TextLabel")
hint.Parent = hints

local function show_key()
	local binding = swing.PreferredBinding
	hint.Text = if binding then UserInputService:GetStringForKeyCode(binding.KeyCode) else ""
end

show_key()
swing:GetPropertyChangedSignal("PreferredBinding"):Connect(show_key)

local turning = Instance.new("TextLabel")
turning.Text = "Turning 0"
turning.Visible = false
turning.Parent = hints
hints.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

scores.Pressed:Connect(function()
	turning.Visible = not turning.Visible
end)

turn.StateChanged:Connect(function(state)
	turning.Text = `Turning {state}`
end)
```

On a client, `Controls.turn.GetState()` is its own player's state, and a screen that reads it follows it.

## Testing input

In a test, `press(ana, .ButtonR2)` is Ana pressing and letting go of a key or button, and `press(ana, "Swing")` her touch button by its text. `hold` presses without letting go, `release` lets go, and `tilt(ana, .Thumbstick1, Vector2(0, 1))` or `tilt(ana, .ButtonR2, 0.5)` moves a stick or trigger. Each goes through the same checks as a client's send:

```rivet
var swings = 0

on Controls.swing.Pressed {
    swings += 1
}

test("a swing counts on a gamepad and on a phone") {
    let ana = await join("Ana")
    press(ana, .ButtonR2)
    press(ana, "Swing")
    await task.wait(0.1)
    expect(swings == 2)
}
```

```text
$ rivet test my-game
ok    a swing counts on a gamepad and on a phone
1 test: 1 passed, 0 failed
1 test printed something: --verbose shows it
```

A test reads what the game reads. A game that hears `swing` pressed and nothing more keeps no state for it, since no client sends one, so its tests can't read `Controls.of(ana).swing` either:

```rivet,fails
input struct Controls {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool
}

var swings = 0

on Controls.swing.Pressed {
    swings += 1
}

test("a held trigger swings once") {
    let ana = await join("Ana")
    hold(ana, .ButtonR2)
    expect(Controls.of(ana).swing)
}
```

```text
main.rivet:15:12: error[input]: the game never reads `Controls.of(player).swing`, so no client sends its state
  15 |     expect(Controls.of(ana).swing)
     |            ^^^^^^^^^^^^^^^^^^^^^^
    help: the game hears `Controls.swing` pressed, and no more: test what a press does
```

Test what a press does instead, as above: count the swings.

A press of a key nothing hears is an error too, not a test that passes by chance:

```rivet,fails
input struct Controls {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Swing")
    swing: bool
}

on Controls.swing.Pressed |player| {
    print("{player.Name} swings")
}

test("a swing on a gamepad") {
    let ana = await join("Ana")
    press(ana, .ButtonX)
}
```

```text
main.rivet:12:16: error[input]: no action is bound to `.ButtonX`
  12 |     press(ana, .ButtonX)
     |                ^^^^^^^^
    help: a test presses what the game's `input struct`s name in `@keys(...)` and what a player's screen shows, by its words; it can't use a `ClickDetector`, so it calls the function its `on` calls
```

The keys of a `client input struct` are pressed the same way. Ana's own client runs in the test, and what it sends the server for a key has arrived by the test's next line. `press` goes down and up at once, so what a client reads each frame with `GetState()` takes a `hold`:

```rivet,new
client input struct Keys {
    @keys(.R, .ButtonX, touch: "Reload")
    reload: bool

    @keys(.LeftShift, .ButtonL3, touch: "Run")
    run: bool
}

var reloads = 0

server remote fn reload(player: Player) {
    reloads += 1
}

client {
    on Keys.reload.Pressed {
        -- Nobody reloads while they run.
        if not Keys.run.GetState() {
            reload()
        }
    }
}

test("a runner can't reload") {
    let ana = await join("Ana")
    hold(ana, .LeftShift)
    press(ana, .R)
    expect(reloads == 0)

    release(ana, .LeftShift)
    press(ana, .R)
    expect(reloads == 1)
}
```

Such a test runs on the stand-in server with `--roblox` too, since a test server has no client.

## Aiming

A throw, a shot or a tower goes where the player aims. That is an `Aim`: a button whose press says where.

```rivet,new
input struct Throwing {
    @keys(.MouseLeftButton, .ButtonR2)
    throw: Aim
}

var thrown: [Vector3] = []

on Throwing.throw.Pressed |player, aim| {
    thrown.push(aim.at)

    if let part = aim.part {
        print("{player.Name} hits {part.Name}")
    }
}
```

```luau,beside
-- In a LocalScript
local Workspace = game:GetService("Workspace")

local throwRemote = ReplicatedStorage:WaitForChild("Throw") :: RemoteEvent

local function throwAt(screen: Vector2)
	local camera = Workspace.CurrentCamera :: Camera
	local ray = camera:ViewportPointToRay(screen.X, screen.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { Players.LocalPlayer.Character :: Instance }

	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	local at = if hit then hit.Position else ray.Origin + ray.Direction * 1000
	throwRemote:FireServer(at, if hit then hit.Instance else nil)
end

UserInputService.InputBegan:Connect(function(input, taken)
	if taken then
		return
	end

	local camera = Workspace.CurrentCamera :: Camera

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		throwAt(UserInputService:GetMouseLocation())
	elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
		throwAt(camera.ViewportSize / 2)
	end
end)

UserInputService.TouchTapInWorld:Connect(function(screen, taken)
	if not taken then
		throwAt(screen)
	end
end)

-- On the server
local throws = Instance.new("RemoteEvent")
throws.Name = "Throw"
throws.Parent = ReplicatedStorage

local thrown: { Vector3 } = {}

throws.OnServerEvent:Connect(function(player, at, part)
	if typeof(at) ~= "Vector3" or at ~= at or at.Magnitude == math.huge then
		return
	end

	if part ~= nil and not (typeof(part) == "Instance" and part:IsA("BasePart")) then
		return
	end

	table.insert(thrown, at)

	if part then
		print(`{player.Name} hits {part.Name}`)
	end
end)
```

`aim.at` is the point a ray from the camera meets, up to 1,000 studs away and past the player's own character, and `aim.part` is the part there, or `nil`. Where the ray goes is up to the device in hand:

| Device | The ray goes through |
|---|---|
| Keyboard and mouse | the mouse |
| Gamepad | the middle of the screen, where Rivet shows a dot |
| Touch | the tap: a tap on the world presses the `Aim` |

So an `Aim` needs no `touch:`. A struct with several gives each a touch button, which picks the one a tap presses, the first until another is picked:

```rivet
input struct Placing {
    @keys(.MouseLeftButton, .ButtonR2, touch: "Turret")
    turret: Aim

    @keys(.R, .ButtonL2, touch: "Wall")
    wall: Aim
}
```

The server drops a press whose point isn't a finite `Vector3` or whose part isn't a part. What is near enough to reach is the game's to check.

In a test, a press of an `Aim` says where, at a point or at a part:

```rivet
test("a throw lands where Ana aims") {
    let ana = await join("Ana")
    press(ana, .MouseLeftButton, at: Vector3(0, 0, 20))

    let crate = Part(
        Name: "Crate",
        Position: Vector3(5, 2, 5),
        Anchored: true,
        Parent: workspace,
    )

    press(ana, .ButtonR2, at: crate)
    expect(thrown.len() == 2)
    expect(thrown[2] == Vector3(5, 2, 5))
}
```

```text
$ rivet test my-game
ok    a throw lands where Ana aims
1 test: 1 passed, 0 failed
1 test printed something: --verbose shows it
```

Don't read `UserInputService.InputBegan` or a mouse's `Button1Down` for a game's controls: they leave out the gamepad and touch, and the server never hears them. Don't aim with a mouse's `Hit` or `Target` either: on a gamepad it is where a mouse last was, and on touch the last tap.

## Heads and hands, for VR

In a headset the player's head and hands are input too. A `CFrame` in an `input struct` is one of them: `@track` names which, and `@reach` how far it may be from the body, so the server can tell a hand from one a client made up.

```rivet,new
input struct Body {
    @track(.Head)
    @reach(3)
    head: CFrame

    @track(.RightHand)
    @reach(4)
    right: CFrame

    @keys(.MouseLeftButton, .ButtonR2, vr: .ButtonR1, touch: "Grab")
    grab: bool

    @keys(.R, .ButtonX, vr: nil, touch: "Reload")
    reload: bool
}

var grabbed: [Vector3] = []

on Body.grab.Pressed |player| {
    grabbed.push(Body.of(player).right.Position)
}
```

```luau,beside
-- In a LocalScript
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")

local poses = ReplicatedStorage:WaitForChild("Poses") :: UnreliableRemoteEvent
local lastSent = 0

RunService.PreRender:Connect(function()
	if not VRService.VREnabled or os.clock() - lastSent < 1 / 20 then
		return -- without a headset, the head and hand need a stand-in of their own
	end

	lastSent = os.clock()
	local camera = workspace.CurrentCamera :: Camera
	local head = camera.CFrame * VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local right = camera.CFrame * VRService:GetUserCFrame(Enum.UserCFrame.RightHand)
	poses:FireServer(head, right)
end)

-- On the server: a client can send any pose
local heard = Instance.new("UnreliableRemoteEvent")
heard.Name = "Poses"
heard.Parent = ReplicatedStorage

local function within(pose: CFrame, from: Vector3, reach: number): CFrame
	local offset = pose.Position - from

	if offset.Magnitude <= reach then
		return pose
	end

	return pose.Rotation + from + offset.Unit * reach
end

local bodies: { [Player]: { head: CFrame, right: CFrame } } = {}

heard.OnServerEvent:Connect(function(player, head, right)
	if typeof(head) ~= "CFrame" or typeof(right) ~= "CFrame" or head ~= head or right ~= right then
		return
	end

	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

	if root and root:IsA("BasePart") then
		local at = within(head, root.Position, 3)
		bodies[player] = { head = at, right = within(right, at.Position, 4) }
	end
end)

Players.PlayerRemoving:Connect(function(player)
	bodies[player] = nil
end)
```

`Body.of(player).right` is where the server last heard the hand, and `on Body.right.StateChanged |player, at|` runs on each change. A client sends the hands before each press and release, so a grab finds the hand where it was when the player gripped, and between presses at most 20 times a second while one moves. The server drops a pose that isn't a finite `CFrame`, and pulls one past its reach back: the head to 3 studs of the character's root, the hand to 4 of the head.

A headset's controllers report as a gamepad, so `vr: .ButtonR1` binds the grip in place of the action's gamepad buttons while a headset is worn, and `vr: nil` binds none: a player in a headset reloads with their hands.

Without a headset Rivet stands in for the poses, so the same game plays at a computer, on a gamepad or on a phone:

| | In a headset | Without one |
|---|---|---|
| `.Head` | where the player's head is | the camera |
| `.RightHand` | the right controller | 2.2 studs along the aim, through the mouse or the middle of the screen |
| `.LeftHand` | the left controller | low before the camera |

On a client, `Body.right.GetState()` is where the hand is now, in the world.

In a test, `pose(ana, .RightHand, CFrame(1, 4, -2))` moves Ana's hand there, as her headset would, through the same checks:

```rivet
test("a grab finds the hand where it was") {
    let ana = await join("Ana", at: Vector3(0, 3, 0))
    pose(ana, .RightHand, CFrame(1, 4, -2))
    press(ana, .MouseLeftButton)
    await task.wait(0.1)
    expect(grabbed[1] == Vector3(1, 4, -2))
}
```

```text
$ rivet test my-game
ok    a grab finds the hand where it was
1 test: 1 passed, 0 failed
```

## Where it is in the reference

[language.md, Input](../../language.md#input).

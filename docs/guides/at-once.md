# Acting at once

<!-- guide 50
job: a dash, a blow or a car that shows at once on its player's screen, while the server decides
luau: the same rule written once a side, and the code that undoes a wrong guess
-->

A player presses Q and dashes. Their own screen must show it at once, and the server must still decide, or a changed client dashes forever. In Luau you write the dash twice, once for each side, and then the code that puts the player's screen right when the server says no.

With `rivet.act`, part of Rivet's framework, you write it once, as a **step**: a function that runs 60 times a second on the player's machine and on the server. When the two come out different, the player's screen goes back to what the server says and runs the steps since again. Elsewhere this is called client prediction with rollback, or hiding lag. Use it for what a player leads: a dash, a fighter, a car.

This guide makes one dash, start to finish. [Every part of it](../../framework/act.md) is on a page of its own, with a game where runners dash into each other.

## What a dash is

First, plain values: what a runner is now, what their player presses, and what others hear.

```rivet
use rivet.act.{host, screen_of, Nothing, Press, Rules, Since, Step, Thing}

let DASH = 0.25    -- seconds

struct Near {
    dashing: bool = false
    since: Since = Since()
    left: int = 3
}

struct Hands {
    dash: Press = Press()
}

enum Sound {
    Swish(runner: int)
}

type Runner = Thing[Near, Nothing, Nothing, Hands]
type Now = Step[Near, Nothing, Nothing, Hands, Sound]
```

- `Near` is what every player near is told. The server sends what changed in it, so there is no remote per change.
- `Since` counts how long something has gone on. `since.start()` starts it, `since.age()` is the seconds since. It counts wherever `Near` holds it, on every side.
- `Press` is a key pressed once.
- The two `Nothing`s are for what only the runner's own player knows, and what only the server knows. This dash has neither.

## The step

The step is the whole rule of the dash. It reads one runner, and changes that runner:

```rivet
fn step(runner: Runner, at: Now) {
    let near = runner.near

    if near.dashing and near.since.age() >= DASH {
        near.dashing = false
        near.since.start()
    } else if not near.dashing and near.left > 0 and runner.hands.dash.take() {
        near.left -= 1
        near.dashing = true
        near.since.start()
        at.tell(.Swish(runner.id))
    }
}

let rules = Rules(near: Near(), own: Nothing(), kept: Nothing(), hands: Hands(), step: step)
```

`take()` is true once for each press. `at.tell` lets everyone near hear the swish once: the dasher at once, the others from the server. When the player's machine runs steps again after going back, nothing sounds twice.

`rules` holds what a new runner starts with, and the step. Both sides are made from it.

## The two sides

The client has a `screen`, and the server a `host`. They send each other what they need by themselves: the keys one way, and the other way what changed in each `Near` and what a player hears.

```rivet
client let screen = screen_of(rules, Players.LocalPlayer!, |sound| {
    match sound {
        Swish(runner) => print("swish {runner}")
    }
})

let runners = host(rules)
runners.run()

on Players.entered |player, stay| {
    let runner = runners.add(player)

    on stay.ended {
        runners.remove(runner)
    }
}

client input struct Keys {
    @keys(.Q, .ButtonX, touch: "Dash")
    dash: bool
}

client {
    screen.follow(Keys)
    screen.run()

    screen.drawn = |_| {
        let runner = screen.own() ?? return
        let body = runner.player?.Character ?? return
        body.Humanoid.WalkSpeed = if runner.near.dashing { 70 } else { 16 }
    }
}
```

```luau,beside
-- Both scripts, with the remotes Dash and Answer made in ReplicatedStorage.

-- StarterPlayerScripts/Dash.client.luau
do
	local ContextActionService = game:GetService("ContextActionService")
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")

	local DASH = 0.25
	local left = 3
	local dashEnds = 0
	local waiting = 0 -- presses the server hasn't answered

	local function onDash(_: string, state: Enum.UserInputState)
		local now = os.clock()

		if state ~= Enum.UserInputState.Begin or left <= 0 or now < dashEnds then
			return
		end

		left -= 1
		waiting += 1
		dashEnds = now + DASH
		print(`swish {Players.LocalPlayer.Name}`)
		ReplicatedStorage.Dash:FireServer()
	end

	ContextActionService:BindAction("Dash", onDash, true, Enum.KeyCode.Q, Enum.KeyCode.ButtonX)

	ReplicatedStorage.Answer.OnClientEvent:Connect(function(kind: string, serverLeft: number, who: Player)
		if kind == "swish" then
			print(`swish {who.Name}`)
			return
		end

		if kind ~= "left" then
			waiting -= 1
		end

		left = serverLeft - waiting

		if kind == "no" then
			dashEnds = 0
		end
	end)

	RunService.PreRender:Connect(function()
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if humanoid then
			humanoid.WalkSpeed = if os.clock() < dashEnds then 70 else 16
		end
	end)
end

-- ServerScriptService/Dash.server.luau
do
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	local DASH = 0.25
	local SLACK = 0.1 -- two presses can come closer together than they were sent
	local runners: { [Player]: { left: number, dashEnds: number } } = {}

	local function onPlayerAdded(player: Player)
		runners[player] = { left = 3, dashEnds = 0 }
	end

	Players.PlayerAdded:Connect(onPlayerAdded)

	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end

	Players.PlayerRemoving:Connect(function(player)
		runners[player] = nil
	end)

	ReplicatedStorage.Dash.OnServerEvent:Connect(function(player)
		local runner = runners[player]
		local now = os.clock()

		if runner == nil then
			return
		end

		if runner.left <= 0 or now < runner.dashEnds - SLACK then
			ReplicatedStorage.Answer:FireClient(player, "no", runner.left)
			return
		end

		runner.left -= 1
		runner.dashEnds = now + DASH
		ReplicatedStorage.Answer:FireClient(player, "yes", runner.left)

		for _, other in Players:GetPlayers() do
			if other ~= player then
				ReplicatedStorage.Answer:FireClient(other, "swish", 0, player)
			end
		end
	end)
end
```

`screen.hands` is what the player presses: `screen.follow(Keys)` lets each hand go as the key of the same name, `dash` as `dash`. `screen.own()` is their runner, as it is after the last step on their machine, so the next frame already runs at 70. `screen.drawn` is called once a frame, after the steps.

For one dash, the Luau is work but it holds. It grows with everything that can cut the dash short: a stun or a parry needs its own answer from the server and its own way back on the client. Here, each is a few more lines in `step`.

## What the server does by itself

Outside the step, the server changes a runner like any other value, and every screen hears of it. Here it gives the dashes back every six seconds:

```rivet
every(6) {
    for runner in runners.at.things() {
        runner.near.left = 3
    }
}
```

```luau,beside
-- In Dash.server.luau, where `runners` is.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local runners: { [Player]: { left: number, dashEnds: number } } = {}

task.spawn(function()
	while true do
		task.wait(6)

		for player, runner in runners do
			runner.left = 3
			ReplicatedStorage.Answer:FireClient(player, "left", runner.left)
		end
	end
end)
```

## The usual slip

A step runs on both sides and may run again, so it keeps what it changes in its own thing. A `var` of the file isn't put back when the server disagrees, and the compiler refuses it:

```rivet,fails
use rivet.act.{screen_of, Nothing, Press, Rules, Since, Step, Thing}

let DASH = 0.25    -- seconds

struct Near {
    dashing: bool = false
    since: Since = Since()
    left: int = 3
}

struct Hands {
    dash: Press = Press()
}

enum Sound {
    Swish(runner: int)
}

type Runner = Thing[Near, Nothing, Nothing, Hands]
type Now = Step[Near, Nothing, Nothing, Hands, Sound]

var dashes = 0

fn step(runner: Runner, at: Now) {
    let near = runner.near

    if near.dashing and near.since.age() >= DASH {
        near.dashing = false
        near.since.start()
    } else if not near.dashing and near.left > 0 and runner.hands.dash.take() {
        near.left -= 1
        dashes += 1
        near.dashing = true
        near.since.start()
        at.tell(.Swish(runner.id))
    }
}

let rules = Rules(near: Near(), own: Nothing(), kept: Nothing(), hands: Hands(), step: step)

client let screen = screen_of(rules, Players.LocalPlayer!, |sound| {
    match sound {
        Swish(runner) => print("swish {runner}")
    }
})
```

```text
main.rivet:32:9: error[again]: `step` can go back and run this again, and `dashes` doesn't go back with it
  32 |         dashes += 1
     |         ^^^^^^^^^^^
    help: keep it in `runner`, which does; what only the server does goes under `if at.server`
```

It refuses the rest of what would come out different the second time, and says what to write:

| In a step | Write |
|---|---|
| `os.clock()`, `Moment.now()` | `at.now()`, a `Since`, or an [`Until`](../../framework/act.md#until) |
| `math.random()` | `Random(at.tick).NextNumber()` |
| `runner.player?.Character` | `at.place(runner)`, or a value the server put in `kept` or `near` |
| a sound, a remote, a new Part | `at.tell(...)`, and make it where the screen hears it |
| `for (id, foe) in near.foes`, when it matters who comes first | its keys in a list, sorted: a map has another order on each side |
| what only the server does: damage, a coin, a shot in its list | the same line, under `if at.server`: no client is sent it, so it may name what the server alone has |

The compiler can't look into a function value the step gets from elsewhere, such as one kept in a struct, nor into a Luau package. So in Studio and in `rivet test` each step on a player's machine also runs twice from the same start, and stops when the two come out different:

```text
a step run twice from the same start gave another `near.speed`: it reads or changes something outside its thing, which isn't put back when the server disagrees
```

One slip neither finds: another thing's `near` read straight, where `at.seen(other).near` was meant, what the player saw when they acted.

## Test it with a slow connection

Without a delay, the server's answer is there before anyone sees a difference. So the test runs with one:

```rivet
test("a dash uses one up, and with none left there is no dash") {
    let ana = await join("Ana")
    await task.wait(2)
    let runner = runners.of(ana)[1]

    press(ana, .Q)
    await task.wait(1)
    expect(runner.near.left == 2)

    -- The server takes the rest while her press is on its way: she dashes, and goes back.
    press(ana, .Q)
    await task.wait(0.1)
    runner.near.left = 0
    await task.wait(1)
    expect(runner.near.left == 0)
    expect(not runner.near.dashing)
}
```

```text
$ rivet test dash --ping 150 --loss 2
ok    a dash uses one up, and with none left there is no dash
1 test: 1 passed, 0 failed
1 test printed something: --verbose shows it
```

`--ping 150` is a player far from the server, and `--loss 2` loses two messages in a hundred. `screen.backs` counts how often a screen went back.

## Where to go next

- [Acting at once, every part](../../framework/act.md): what only one player knows, hitting others where the dasher saw them, drawing others smoothly, a freeze on a hit, cars.
- [What others move, on your screen](others-move.md): people, cars and who sits in them, drawn evenly.
- [Input](input.md), for the keys, and [Remotes](remotes.md), for what need not show at once, such as buying.
- [Testing](testing.md), for players in a test.

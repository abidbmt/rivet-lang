# Game 22: Clocktower

A tower with a stair winding round it and a bell at the top. The glowing steps stand only on their beat and the iron pistons rise and fall, on every screen at once. Ring the bell fastest before the three-minute climb ends. Every time in the game is a `Moment`, on the clock the server and every client share, sent once and counted from on each screen.

## beside: A climb ends at a moment, sent once
rivet: round.rivet "pub fn begin_round"

The server sets when the climb ends and when each climber started, once. By hand, the server counts the seconds down and sends each one, or sends a time that each client reads against its own clock:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local TimeLeft = ReplicatedStorage.Remotes.TimeLeft
local ROUND = 180

local function beginRound()
	local now = workspace:GetServerTimeNow()

	for _, row in board do
		row.started = now
		row.best = nil
		row.rings = 0
	end

	BoardChanged:FireAllClients(board)

	for _, player in Players:GetPlayers() do
		toBase(player)
	end

	for left = ROUND, 1, -1 do
		TimeLeft:FireAllClients(left)
		task.wait(1)
	end
end
```

## beside: The screen counts down by itself
rivet: screen.rivet "client fn round_text"

`clock_to(ends)` reads the shared clock, so the label is worked out every frame and set only when the text changes, once a second. By hand, a handler on every frame formats the time and sets the text:

```luau
local RunService = game:GetService("RunService")

local function clock(seconds: number, places: number?): string
	local scale = 10 ^ (places or 0)
	local ticks = math.floor(math.max(seconds, 0) * scale + 0.000001)
	local whole = ticks // scale
	local text = string.format("%d:%02d", whole // 60, whole % 60)

	if places and places > 0 then
		text ..= string.format(".%0" .. places .. "d", ticks % scale)
	end

	return text
end

local function clockTo(ends: number): string
	return clock(math.ceil(ends - workspace:GetServerTimeNow() - 0.000001))
end

local last = nil

RunService.PreRender:Connect(function()
	local text

	if round.kind == "Waiting" then
		text = "Waiting for a climber"
	elseif round.kind == "Climbing" then
		text = `Ring the bell at the top: {clockTo(round.ends)} left`
	else
		local who = if round.winner
			then `{round.winner} rang fastest, in {clock(round.took, 2)}`
			else "Nobody rang the bell"
		text = `{who}. Next climb in {clockTo(round.next)}`
	end

	if text ~= last then
		last = text
		roundLabel.Text = text
	end
end)
```

## beside: Steps that stand on their beat, on every screen at once
rivet: clockwork.rivet "Beat(odd) => {"

Each client works out from the shared clock whether a step stands, so every player sees it vanish at the same moment and the server sends nothing. By hand, a loop on every frame sets each step:

```luau
local RunService = game:GetService("RunService")

local beats = {}

for n = 1, STEPS do
	local kind = stepKind(n)

	if kind.kind == "Beat" then
		local part = Instance.new("Part")
		part.Name = `Beat {n}`
		part.Size = Vector3.new(7, 1, 6)
		part.CFrame = stepAt(n)
		part.Color = if kind.odd then BEAT_ODD else BEAT_EVEN
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.Parent = clockwork
		table.insert(beats, { part = part, odd = kind.odd })
	end
end

RunService.PreRender:Connect(function()
	local since = workspace:GetServerTimeNow() - woundAt.Value

	for _, beat in beats do
		local look = stepLook(beat.odd, since)
		local stands = standing(beat.odd, since)

		if beat.part.Transparency ~= look then
			beat.part.Transparency = look
		end

		if beat.part.CanCollide ~= stands then
			beat.part.CanCollide = stands
		end
	end
end)
```

## beside: A gift kept in a save, due at the same time on any server
rivet: keeper.rivet "pub server remote fn open_gift"

The save keeps a moment, so the next server reads the same time. By hand, `os.time()` is whole seconds and a different clock from the one clients read, and the remote's rate is limited by hand:

```luau
local GIFT_EVERY = 72000
local lastOpened: { [Player]: number } = {}

OpenGift.OnServerEvent:Connect(function(player: Player)
	local now = os.clock()

	if lastOpened[player] and now - lastOpened[player] < 0.5 then
		return
	end

	lastOpened[player] = now
	local data = profiles[player] and profiles[player].Data

	if not data then
		return
	end

	if data.gift and os.time() < data.gift then
		return
	end

	data.coins += GIFT_COINS
	data.gift = os.time() + GIFT_EVERY
	Tell:FireClient(player, `A gift of {GIFT_COINS} coins`)
end)
```

## slip: A climb timed on one side's own clock
climbers.rivet: `let took = Moment.now() - started` → `let took = os.clock() - started`

In Luau, `os.clock() - started` is a number like -1797300000, and the board shows a climb of minus fifty-seven years.

## slip: A moment shown as its number
screen.rivet: `Climbing(ends) => "Ring the bell at the top: {clock_to(ends)} left"` → `Climbing(ends) => "Ring the bell at the top: {ends} left"`

In Luau, the label reads "Ring the bell at the top: 1797302940.2 left".

## slip: Seconds where a moment goes
round.rivet: `next: Moment.now() + REST` → `next: REST`

In Luau, the next climb is due in 1970, so the countdown reads 0:00 for the whole rest.

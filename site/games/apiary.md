# Game 21: Apiary

A meadow of flowers around a hive. Press E by a flower to sip its nectar, and E at the hive to empty your pouch into it. Every 30 nectar the hive makes a jar of honey, shared out in coins by what each bee brought, and the whole meadow blooms again. Quests ask for nectar gathered, nectar brought, or a hand in a jar. The meadow, the hive, the quests and the purse are each in their own file, and talk only through five events.

## beside: The game's events, declared once
rivet: events.rivet "pub event fn joined" to "pub event fn quest_done"

Each event names its values and their types. Firing one is a call, hearing it is `on`, and both are checked against this line. By hand, a signal library is required in a shared module, and nothing says what each signal carries:

```luau
-- Events.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Packages.Signal)

local Events = {}

-- (player)
Events.Joined = Signal.new()

-- (player, flower, nectar)
Events.Gathered = Signal.new()

-- (player, nectar)
Events.Brought = Signal.new()

-- (jars, shares)
Events.HoneyMade = Signal.new()

-- (player, quest)
Events.QuestDone = Signal.new()

return Events
```

## beside: The hive hears what is brought, and fires when honey is made
rivet: hive.rivet "on brought" to "honey_made(jars, paid)"

The handler runs inside the call, before `brought(player, nectar)` returns, after every handler connected before it. Each bee's `Share` goes when it leaves. By hand, with sleitnick/signal, the newest handler runs first, a stop in one is lost when the next reuses its thread, and `shares` keeps a bee who left until the next jar:

```luau
Events.Brought:Connect(function(player: Player, nectar: number)
	shares[player] = (shares[player] or 0) + nectar
	hive.nectar += nectar

	if hive.nectar < FULL then
		return
	end

	local jars = hive.nectar // FULL
	hive.nectar %= FULL
	hive.jars += jars
	local paid = shares
	shares = {}
	Events.HoneyMade:Fire(jars, paid)
end)
```

## beside: A quest hears only while it lasts
rivet: quests.rivet "match quest" to "spawn until life"

`until life` lets go of each handler when the quest ends, and `await honey_made` waits for the next jar. By hand, each connection is kept and disconnected when the quest is done or its bee leaves:

```luau
local connections = {}

local function finish()
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
end

if quest.kind == "Gather" then
	table.insert(connections, Events.Gathered:Connect(function(who, _, nectar)
		if who == player then
			count(nectar)
		end
	end))
elseif quest.kind == "Bring" then
	table.insert(connections, Events.Brought:Connect(function(who, nectar)
		if who == player then
			count(nectar)
		end
	end))
end

table.insert(connections, player.AncestryChanged:Connect(function(_, parent)
	if parent == nil then
		finish()
	end
end))
```

## beside: A test that fires the events itself
rivet: hive.rivet "a full hive makes a jar" to "expect(row_of(ed)!.coins == 11)"

The test fires `brought` as a bee would and waits for `honey_made`, so the hive is tested without the bees, the flowers or the screen. By hand, the signals are module state, and a test needs the whole place.

```luau
-- By hand: no test. In Studio, Play with two players, fill the hive, and count the coins.
```

## slip: An event fired with the wrong value
hive.rivet: `    honey_made(jars, paid)` → `    honey_made(paid, jars)`

In Luau, `HoneyMade:Fire(paid, jars)` runs, and the purse stops with "attempt to iterate over a number" when it pays.

## slip: A handler that names one value too many
meadow.rivet: `on gathered |_, flower| {` → `on gathered |_, flower, nectar, more| {`

In Luau, the extra name is nil, and nothing says so until it is used.

## slip: A quest that hears forever
quests.rivet: `            on brought until life |who, nectar| {` → `            on brought |who, nectar| {`

In Luau, the forgotten connection keeps counting after the quest is done, and a bee that leaves and comes back counts twice.

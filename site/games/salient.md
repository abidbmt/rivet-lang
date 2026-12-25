# Large game: Salient

Combined arms at scale, its first stage. Two armies of up to 100 each fight over a lane of five points on a map of 2,048 studs a side: squads and roles, rounds that fly and drop, wounds a medic treats, supply trucks driven out to forward bases, and spawn waves every 15 seconds. Each hit is judged where the shooter saw the target, and each player is sent only what is near them.

## beside: Where the shooter saw them
rivet: near.rivet "pub fn seen_at" to "Seen(at: when, frame: near.frame.Rotation + at, down: near.down)"

The server keeps each body's last half second, and a shot is judged against the body as it was when the shooter fired, a tenth of a second of view delay before. Rivet's `Moment` is the shared clock, so the client's moment means the same time on the server, and the optional before and after say when there was no sample. By hand the same comes from `workspace:GetServerTimeNow()` and two nils checked in turn:

```luau
local function seenAt(soldier, when)
	local before, after = nil, nil
	for _, seen in soldier.seen do
		if seen.at <= when then
			if before == nil or before.at < seen.at then
				before = seen
			end
		elseif after == nil or seen.at < after.at then
			after = seen
		end
	end
	if before == nil then
		return after
	end
	if after == nil then
		return before
	end
	local t = (when - before.at) / (after.at - before.at)
	local near = if t < 0.5 then before else after
	local at = before.frame.Position:Lerp(after.frame.Position, t)
	return { at = when, frame = near.frame.Rotation + at, down = near.down }
end
```

## beside: Trucks to whoever is near
rivet: trucks.rivet "pub fn send_trucks" to "        if send_turn % 20 == 0"

Each player gets the trucks near them, twenty times a second while one moves and once a second while they are parked. `show_trucks` is a remote whose list of structs Rivet packs into one buffer and checks on the way in. By hand, the list goes as a table of tables, every field a key on every send, and the client trusts it:

```luau
local showTrucks = ReplicatedStorage.Remotes.ShowTrucks
local sendTurn = 0

local function sendTrucks()
	sendTurn += 1
	local near = {}
	for _, truck in trucks do
		local shown = view(truck)
		for _, player in watchers(truck.frame.Position, TRUCK_REACH) do
			near[player] = near[player] or {}
			table.insert(near[player], shown)
		end
	end
	for _, player in Players:GetPlayers() do
		local list = near[player] or {}
		local moving = false
		for _, t in list do
			if t.speed ~= 0 or t.driver ~= nil then
				moving = true
			end
		end
		if sendTurn % 20 == 0 or moving then
			showTrucks:FireClient(player, list)
		end
	end
end
```

## slip: Damage for the wrong part
guns.rivet: `hurt(victim, wound(round.gun, zone), round.by)` → `hurt(victim, wound(zone, round.gun), round.by)`

In Luau the gun and the body part are both strings or numbers, so the swap runs, and every hit does the damage of a table lookup that gives nil.

## slip: A friend told apart by the wrong field
guns.rivet: `soldier.side == round.side` → `soldier.side == round.by`

In Luau a side compared with a player is never equal, so every round hits friends too, and nothing says why.

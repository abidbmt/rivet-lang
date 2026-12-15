-- Pain 67: how game code in the collection asks which Roblox it runs on, on a server of the test place:
-- python3 tools/roblox-run.py research/bench/watch-probe.luau
-- Each guard is called 10,000 times; the cost is per call, with what it gave or the error it raised.
print(`Roblox {version()}`)

local N = 10000

local function time(label, guard)
	local ok, value = pcall(guard)
	local start = os.clock()
	for _ = 1, N do
		pcall(guard)
	end
	local cost = (os.clock() - start) / N * 1e6
	local said = if ok then `gives {tostring(value)}` else `raises "{tostring(value)}"`
	print(`guard | {label} | {string.format("%.3f", cost)} µs | {said}`)
end

time("UserSettings():IsUserFeatureEnabled, in pcall (Animate, PlayerModule's FlagUtil)", function()
	return UserSettings():IsUserFeatureEnabled("UserNoUpdateOnLoop")
end)
time("UserSettings():IsUserFeatureEnabled, a name Roblox never had", function()
	return UserSettings():IsUserFeatureEnabled("UserNoSuchFlagAtAll")
end)
time("game:GetEngineFeature, in pcall (Foundation's BaseMenuItem)", function()
	return game:GetEngineFeature("GuiObjectInputSink")
end)
time("game:GetFastFlag, in pcall (roblox-ui-renderer's capture)", function()
	return game:GetFastFlag("UserNoUpdateOnLoop")
end)
time("game:DefineFastFlag, in pcall (roblox/signals' flags)", function()
	return game:DefineFastFlag("SignalsCompactSignal", false)
end)
time("settings():GetFFlag, in pcall (rodeo's network simulator)", function()
	return settings():GetFFlag("UserNoUpdateOnLoop")
end)
time("a property that may not be there yet, in pcall", function()
	return (workspace :: any).NextGenerationPhysicsSolver
end)
time("a method that may not be there yet, in pcall", function()
	return (workspace :: any).GetServerTimeNow ~= nil
end)
local cached = (function()
	local ok, value = pcall(function()
		return UserSettings():IsUserFeatureEnabled("UserNoUpdateOnLoop")
	end)
	return ok and value
end)()
time("the answer kept in a local, read in pcall", function()
	return cached
end)
local start = os.clock()
local hits = 0
for _ = 1, N do
	if cached then
		hits += 1
	end
end
print(`guard | the answer kept in a local, read bare | {string.format("%.3f", (os.clock() - start) / N * 1e6)} µs | gives {tostring(cached)}`)

-- Roblox's three-phase switches (Enum.RolloutState) on this place: which a script can read, and their values.
for _, name in
	{
		"NextGenerationPhysicsSolver",
		"UseFixedSimulation",
		"NextGenerationReplication",
		"PlayerScriptsUseInputActionSystem",
		"TouchEventsUseCollisionGroups",
		"UseNewLuauTypeSolver",
		"ImprovedPhysicsReplication",
		"AuthorityMode",
		"SignalBehavior",
		"StreamingEnabled",
	}
do
	local ok, value = pcall(function()
		return (workspace :: any)[name]
	end)
	print(`switch | Workspace.{name} | {if ok then tostring(value) else `raises "{tostring(value)}"`}`)
end

-- PlaceSettings: 0.751 removed 146 of its 184 members, which Rivet's api.txt (0.750) still lists.
local placeSettings = game:GetService("PlaceSettings")
for _, ask in
	{
		{ "GetAvatarType (gone in 0.751)", function()
			return (placeSettings :: any):GetAvatarType()
		end },
		{ "GetEnableJumping (kept)", function()
			return (placeSettings :: any):GetEnableJumping()
		end },
		{ "GetActiveRollouts", function()
			local names = (placeSettings :: any):GetActiveRollouts()
			local said = {}
			for _, name in names do
				table.insert(said, `{name} = {tostring((placeSettings :: any):GetRolloutState(name))}`)
			end
			return `{#names}: {table.concat(said, ", ")}`
		end },
	}
do
	local ok, value = pcall(ask[2])
	print(`settings | PlaceSettings.{ask[1]} | {if ok then tostring(value) else `raises "{tostring(value)}"`}`)
end

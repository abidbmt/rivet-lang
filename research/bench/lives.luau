--!stand-in stand-in-lives.luau
-- Pain 45: every library in the collection that ties a game's work to one life of a character, on
-- one job, beside three ways by hand and Anvil. A life's work is what a game gives a character: a
-- regen each frame (RunService.Heartbeat), a handler for a touch on its root (the root's Hit
-- event), and a shield after a second (task.delay). Each version wires them as its README or docs
-- do, and ends them when it ends the life.
-- What each does: a player joins and lives three lives. The first dies (off Roblox only: a
-- Humanoid never dies in a Luau execution task, which the task asks first) and respawns after
-- Players.RespawnTime; the second is loaded again while alive (LoadCharacter, a teleport home, a
-- new round); the third leaves the game. Each run of a life's work counts against where that life
-- is then: alive, dead, removed after its death, replaced while alive, or gone with its player. A
-- version that ends a life's work when the life ends counts no run after it. Each runs twice: with
-- a removed character destroyed in the moment it is removed, and a frame on.
-- What each costs: 200 lives of one player, each spawned, its work set up, and ended by the next
-- spawn, beside "nothing", spawns with no work; the middle of 5 rounds, in microseconds a life.
-- Built and run by research/bench/lives.sh.

local RunService = __bench_game:GetService("RunService")
local Players = __bench_game:GetService("Players")
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(...)
	local at = Packages.node_modules["@rbxts"]
	for _, name in { ... } do
		at = at[name]
	end
	return TS.import(Packages, at)
end
local function nevermore(package: string, name: string)
	return require(Packages.Nevermore[package].Shared[name])
end

-- A life's work: three things that run while it lives, each counted against the life.
local function work(character)
	local life = anvil_bench.life_of(character)
	local function ran()
		anvil_bench.ran(life)
	end
	local hit = character:FindFirstChild("HumanoidRootPart"):FindFirstChild("Hit")
	return RunService.Heartbeat:Connect(ran), hit.Event:Connect(ran), task.delay(1, ran)
end

local versions = {}
local function add(name: string, start: () -> ())
	table.insert(versions, { name, start })
end

add("nothing", function() end)

-- The way WCS's docs end a character's wrap: "always destroy the wrap when the humanoid dies".
add("by hand: Died", function()
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			local humanoid = character:WaitForChild("Humanoid")
			local regen, touch, shield = work(character)
			humanoid.Died:Once(function()
				regen:Disconnect()
				touch:Disconnect()
				task.cancel(shield)
			end)
		end)
	end)
end)

-- Traitor's fix for a disguise left on after death: end with the character's Destroying.
add("by hand: Destroying", function()
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			local regen, touch, shield = work(character)
			character.Destroying:Once(function()
				regen:Disconnect()
				touch:Disconnect()
				task.cancel(shield)
			end)
		end)
	end)
end)

add("by hand: Died and CharacterRemoving", function()
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			local humanoid = character:WaitForChild("Humanoid")
			local regen, touch, shield = work(character)
			local ends = {}
			local function finish()
				for _, connection in ends do
					connection:Disconnect()
				end
				regen:Disconnect()
				touch:Disconnect()
				task.cancel(shield)
			end
			table.insert(ends, humanoid.Died:Once(finish))
			table.insert(ends, player.CharacterRemoving:Once(finish))
		end)
	end)
end)

add("Janitor: LinkToInstance", function()
	local Janitor = require(Packages.Janitor)
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			local janitor = Janitor.new()
			local regen, touch, shield = work(character)
			janitor:Add(regen, "Disconnect")
			janitor:Add(touch, "Disconnect")
			janitor:Add(shield, true)
			janitor:LinkToInstance(character)
		end)
	end)
end)

add("Trove: AttachToInstance", function()
	local Trove = require(Packages.Trove)
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			local trove = Trove.new()
			local regen, touch, shield = work(character)
			trove:Add(regen)
			trove:Add(touch)
			trove:Add(shield)
			trove:AttachToInstance(character)
		end)
	end)
end)

add("better-maid: LinkToInstance", function()
	local Maid = rbxts("better-maid", "out", "maid").Maid
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			local maid = Maid.new()
			local regen, touch, shield = work(character)
			maid:Add(regen, "Disconnect")
			maid:Add(touch, "Disconnect")
			maid:Add(shield, true)
			maid:LinkToInstance(character)
		end)
	end)
end)

add("trash: linkToInstance", function()
	local Trash = rbxts("trash", "out").Trash
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			local trash = Trash.new()
			local regen, touch, shield = work(character)
			trash:add(regen)
			trash:add(touch)
			trash:add(shield)
			trash:linkToInstance(character)
		end)
	end)
end)

add("Seam's Bucket: AttachToInstance", function()
	local Bucket = require(Packages.Bucket)
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			local bucket = Bucket.new()
			local regen, touch, shield = work(character)
			bucket:Add(regen)
			bucket:Add(touch)
			bucket:Add(shield)
			bucket:AttachToInstance(character)
		end)
	end)
end)

add("zycore: CharacterWatcher", function()
	local CharacterWatcher = rbxts("zycore", "out", "char-watcher", "CharacterWatcher").CharacterWatcher
	Players.PlayerAdded:Connect(function(player)
		local watcher = CharacterWatcher.new(player)
		local ending = {}
		watcher.onAdded:connect(function(character)
			local regen, touch, shield = work(character)
			ending[character] = function()
				regen:Disconnect()
				touch:Disconnect()
				task.cancel(shield)
			end
		end)
		watcher.onRemoving:connect(function(character)
			local finish = ending[character]
			ending[character] = nil
			if finish then
				finish()
			end
		end)
		watcher:watch()
	end)
end)

add("RbxObservers: observeCharacter", function()
	local Observers = require(Packages.Observers)
	Observers.observeCharacter(function(_, character)
		local regen, touch, shield = work(character)
		return function()
			regen:Disconnect()
			touch:Disconnect()
			task.cancel(shield)
		end
	end)
end)

add("roblox-observers: observeCharacters", function()
	local observeCharacters = require(Packages.RobloxObservers).observeCharacters
	observeCharacters(function(character)
		local regen, touch, shield = work(character)
		return function()
			regen:Disconnect()
			touch:Disconnect()
			task.cancel(shield)
		end
	end)
end)

add("Nevermore: observeLastAliveHumanoidBrio", function()
	local RxCharacterUtils = nevermore("characterutils", "RxCharacterUtils")
	local Maid = nevermore("maid", "Maid")
	local maids = {}
	Players.PlayerAdded:Connect(function(player)
		local maid = Maid.new()
		maids[player] = maid
		maid:GiveTask(RxCharacterUtils.observeLastAliveHumanoidBrio(player):Subscribe(function(brio)
			if brio:IsDead() then
				return
			end
			local humanoid = brio:GetValue()
			local lifeMaid = brio:ToMaid()
			local regen, touch, shield = work(humanoid.Parent)
			lifeMaid:GiveTask(regen)
			lifeMaid:GiveTask(touch)
			lifeMaid:GiveTask(shield)
		end))
	end)
	Players.PlayerRemoving:Connect(function(player)
		local maid = maids[player]
		maids[player] = nil
		if maid then
			maid:DoCleaning()
		end
	end)
end)

add("Nevermore: HumanoidTracker", function()
	local HumanoidTracker = nevermore("humanoidtracker", "HumanoidTracker")
	local Maid = nevermore("maid", "Maid")
	local maids = {}
	Players.PlayerAdded:Connect(function(player)
		local tracker = HumanoidTracker.new(player)
		local maid = Maid.new()
		maids[player] = maid
		maid:GiveTask(tracker)
		maid:GiveTask(tracker.AliveHumanoid
			:ObserveBrio(function(humanoid)
				return humanoid ~= nil
			end)
			:Subscribe(function(brio)
				if brio:IsDead() then
					return
				end
				local humanoid = brio:GetValue()
				local lifeMaid = brio:ToMaid()
				local regen, touch, shield = work(humanoid.Parent)
				lifeMaid:GiveTask(regen)
				lifeMaid:GiveTask(touch)
				lifeMaid:GiveTask(shield)
			end))
	end)
	Players.PlayerRemoving:Connect(function(player)
		local maid = maids[player]
		maids[player] = nil
		if maid then
			maid:DoCleaning()
		end
	end)
end)

-- Its module connects to Players as it loads, so each start loads it afresh.
add("players-tracker: OnSpawned and OnDied", function()
	__bundle.reset()
	local loaded = {}
	for key in _G do
		if type(key) ~= "string" then
			table.insert(loaded, key)
		end
	end
	for _, key in loaded do
		_G[key] = nil -- the last runtime's marks, which the new one would refuse
	end
	TS = require(Packages.rbxts_include.RuntimeLib)
	local PlayersTracker = rbxts("players-tracker", "out").PlayersTracker
	Players.PlayerAdded:Connect(function(player)
		local tracker = PlayersTracker.GetTracker(player)
		tracker.OnSpawned:Connect(function()
			local regen, touch, shield = work(tracker:GetCharacter())
			tracker.OnDied:Once(function()
				regen:Disconnect()
				touch:Disconnect()
				task.cancel(shield)
			end)
		end)
	end)
end)

-- RobloxianDemo's Player, which @rbxts/player-hooks wraps; its README's CharacterAdded.
add("player-hooks: CharacterAdded", function()
	local Player = require(Packages.Hooks._Index.robloxiandemo_player.player)
	Players.PlayerAdded:Connect(function(player)
		local hook = Player.New(player)
		hook:CharacterAdded(function(character)
			work(character)
		end)
	end)
end)

add("Anvil: Lifetime(within: body) ended on Died", function()
	local anvil = require(Packages.Game["anvil-program"])
	Players.PlayerAdded:Connect(function(player)
		anvil.track(player, function(body)
			anvil_bench.ran(anvil_bench.life_of(body))
		end)
	end)
end)

local function chosen(name: string): boolean
	return __only == nil or table.find(string.split(__only, ","), name) ~= nil
end

-- What the server printed as an error while a version ran, on Roblox; off Roblox the stand-in
-- prints each error as it comes.
local errors = {}
if not __standin then
	game:GetService("LogService").MessageOut:Connect(function(message, kind)
		if kind == Enum.MessageType.MessageError then
			table.insert(errors, message)
		end
	end)
end

-- Does a Humanoid die in a Luau execution task? One with its parts loose, on a floor.
if not __standin then
	local floor = Instance.new("Part")
	floor.Anchored = true
	floor.Size = Vector3.new(40, 1, 40)
	floor.Parent = workspace
	local rig = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Position = Vector3.new(0, 4, 0)
	root.Parent = rig
	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = rig
	rig.Parent = workspace
	game:GetService("RunService").Heartbeat:Wait()
	local died = false
	humanoid.Died:Connect(function()
		died = true
	end)
	humanoid.Health = 0
	for _ = 1, 60 do
		game:GetService("RunService").Heartbeat:Wait()
	end
	print(`probe | all | a Humanoid's Health set to 0 in a Luau execution task | Died fired in 60 frames: {died}`)
	rig:Destroy()
	floor:Destroy()
end

-- @rbxts/player-hooks as npm has it: its main module, which the versions above go around.
do
	local ok, err = pcall(rbxts, "player-hooks", "src", "Player")
	print(`probe | all | @rbxts/player-hooks' main module loads | {if ok then "yes" else `no: {string.match(tostring(err), "[^:]*$")}`}`)
end

-- Three lives of one player, and where each run of their work fell.
local function behaviour(name: string, start: () -> (), label: string)
	anvil_bench.fresh()
	table.clear(errors)
	local ok, err = pcall(start)
	if not ok then
		print(`{label} | {name} | stops at its start: {err}`)
		return
	end
	anvil_bench.settle()
	local player = anvil_bench.join("Ana", 1)
	anvil_bench.settle()
	local first = anvil_bench.spawn(player)
	anvil_bench.pass(0.5)
	anvil_bench.touch(first)
	anvil_bench.settle()
	if __standin then
		anvil_bench.die(player)
		anvil_bench.pass(0.5)
		anvil_bench.touch(first)
		anvil_bench.pass(anvil_bench.RESPAWN_TIME - 0.5)
	end
	local second = anvil_bench.spawn(player)
	anvil_bench.pass(0.5)
	anvil_bench.touch(second)
	anvil_bench.pass(1.5)
	local third = anvil_bench.spawn(player)
	anvil_bench.pass(0.5)
	anvil_bench.touch(third)
	anvil_bench.pass(1.5)
	anvil_bench.leave(player)
	anvil_bench.pass(1.5)
	anvil_bench.wait(5)
	anvil_bench.pass(0.5)
	local worked, after = 0, {}
	for _, character in { first, second, third } do
		local life = anvil_bench.life_of(character)
		if life.alive > 0 then
			worked += 1
		end
		for state, runs in life.after do
			after[state] = (after[state] or 0) + runs
		end
	end
	local parts = {}
	for _, state in { "dead", "removed after death", "replaced", "left" } do
		if (state == "dead" or state == "removed after death") and not __standin then
			continue
		end
		table.insert(parts, `{after[state] or 0} {state}`)
	end
	local stops = if #errors > 0 then `; {#errors} errors, the first: {errors[1]}` else ""
	print(`{label} | {name} | worked in {worked} of 3 lives | runs after a life ended: {table.concat(parts, ", ")} | Heartbeat handlers left: {anvil_bench.heartbeat_handlers()}{stops}`)
end

-- 200 lives of one player: each spawned, set up, and ended by the next spawn. Each life is timed
-- alone, so the real frames the bench lets pass on Roblox between lives are not counted; the
-- versions take turns, 5 rounds, and each prints the middle round.
local LIVES, ROUNDS = 200, 5
local timed = {}
for _, version in versions do
	local name, start = version[1], version[2]
	if chosen(name) then
		behaviour(name, start, "lives")
		anvil_bench.DESTROY_LATER = true
		behaviour(name, start, "lives, a removed character destroyed a frame on")
		anvil_bench.DESTROY_LATER = false
		table.insert(timed, { name = name, start = start, times = {} })
	end
end
local function setup(version)
	anvil_bench.fresh()
	version.start()
	anvil_bench.settle()
	local player = anvil_bench.join("Ana", 1)
	anvil_bench.settle()
	return player
end
for _ = 1, ROUNDS do
	for _, version in timed do
		local player = setup(version)
		local total = 0
		for _ = 1, LIVES do
			anvil_bench.breathe()
			local t0 = __clock()
			anvil_bench.spawn(player)
			anvil_bench.wait(1 / 30)
			total += __clock() - t0
		end
		table.insert(version.times, total)
		anvil_bench.breathe(true)
	end
end
for _, version in timed do
	table.sort(version.times)
	print(string.format("a life, spawned, set up and ended | %s | %.3f us", version.name, version.times[math.ceil(ROUNDS / 2)] / LIVES * 1e6))
end
for _, version in timed do
	local player = setup(version)
	for _ = 1, LIVES do
		anvil_bench.breathe()
		anvil_bench.spawn(player)
		anvil_bench.wait(1 / 30)
	end
	print(`left | {version.name} | Heartbeat handlers after {LIVES} lives: {anvil_bench.heartbeat_handlers()}`)
end
anvil_bench.fresh()

-- Pain 18: every cleanup bag in the collection that runs as Luau, on the same two jobs. The
-- roblox-ts packages run with roblox-ts's own RuntimeLib, as they do in a game.
--   character: a new bag, 5 connections, 3 parts, a function and a thread go in, then it ends them all.
--   many: a new bag, 1,000 connections go in, then it ends them all.
-- "by hand" keeps the same things in locals and a list and ends each by hand: the bar.
-- Built and run by research/bench/run.sh cleanup.

local Maid = require(Packages.Maid)
local Janitor = require(Packages.Janitor)
local Trove = require(Packages.Trove)
local Fusion = require(Packages.Fusion)
local Scythe = require(Packages.Scythe)
local ItemGroup = require(Packages.ItemGroup)
local BerryBin = require(Packages.BerryBin)
local RedBin = require(Packages.RedBin)
local createScope = require(Packages.CreateScope)
local vide = require(Packages.Vide)
local Dumpster = require(Packages.Dumpster).Dumpster
local BetterJanitor = require(Packages.BetterJanitor).Janitor
local Cleanser = require(Packages.Cleanser)
local TS = require(Packages.rbxts_include.RuntimeLib)
local BetterMaid = TS.import(Packages, Packages.node_modules["@rbxts"]["better-maid"].out.maid).Maid
local Trash = TS.import(Packages, Packages.node_modules["@rbxts"].trash.out).Trash

local bindable, event
local function newEvent()
	bindable = if __standin then nil else Instance.new("BindableEvent")
	event = if __standin then __newSignal() else bindable.Event
end
newEvent()
local fired = 0
local function noop() end
local function counting() fired += 1 end
local handler = noop
local holder = Instance.new("Folder")

local function part()
	local p = Instance.new("Part")
	p.Parent = holder
	return p
end
local function thread()
	return task.delay(1e6, handler)
end

-- Each candidate: make() -> bag, add(bag, item), clean(bag). Items are made the same way for all.
local candidates = {
	{ "by hand", function() return {} end, function(bag, item) table.insert(bag, item) end, function(bag)
		for _, item in bag do
			local t = typeof(item)
			if t == "RBXScriptConnection" then item:Disconnect()
			elseif t == "Instance" then item:Destroy()
			elseif t == "function" then item()
			elseif t == "thread" then task.cancel(item) end
		end
		table.clear(bag)
	end },
	{ "Maid (Nevermore)", Maid.new, function(bag, item) bag:GiveTask(item) end, function(bag) bag:DoCleaning() end },
	{ "Janitor", Janitor.new, function(bag, item) bag:Add(item, if typeof(item) == "function" then true else nil) end, function(bag) bag:Cleanup() end },
	{ "Trove", Trove.new, function(bag, item) bag:Add(item) end, function(bag) bag:Clean() end },
	{ "Fusion scope", function() return {} end, function(bag, item) table.insert(bag, item) end, function(bag) Fusion.doCleanup(bag); table.clear(bag) end },
	{ "Scythe", Scythe.scope, function(bag, item) Scythe.add(bag, item) end, function(bag) Scythe.destroy(bag) end },
	{ "ItemGroup", function() return { ItemGroup.create(ItemGroup.cleanup.disconnect), ItemGroup.create(ItemGroup.cleanup.destroy), ItemGroup.create(ItemGroup.cleanup.call), ItemGroup.create(task.cancel) } end,
		function(bag, item)
			local t = typeof(item)
			bag[if t == "RBXScriptConnection" then 1 elseif t == "Instance" then 2 elseif t == "function" then 3 else 4]:add(item)
		end,
		function(bag) for _, g in bag do g:free() end end },
	{ "Bin (berry-blossom)", BerryBin.new, function(bag, item) bag:Add(item) end, function(bag) bag:Clean() end },
	{ "Bin (red-blox)", function() local add, clean = RedBin(); return { add, clean } end,
		function(bag, item) if type(item) ~= "thread" then bag[1](item) else task.cancel(item) end end,
		function(bag) bag[2]() end },
	{ "create-scope", function() return (createScope()) end, function(bag, item) bag(item) end, function(bag) bag() end },
	{ "Dumpster (@rbxts)", Dumpster.new,
		function(bag, item) if type(item) ~= "thread" then bag:dump(item) else task.cancel(item) end end,
		function(bag) bag:burn() end },
	{ "better-janitor (@rbxts)", BetterJanitor.new, function(bag, item)
			local t = typeof(item)
			if t == "RBXScriptConnection" then bag:addConnection(item)
			elseif t == "Instance" then bag:addInstance(item)
			elseif t == "function" then bag:addFn(item)
			else bag:addTask(item) end
		end, function(bag) bag:cleanup() end },
	{ "better-maid (@rbxts)", BetterMaid.new, function(bag, item) bag:Add(item) end, function(bag) bag:Cleanup() end },
	{ "trash (@rbxts)", Trash.new, function(bag, item) bag:add(item) end, function(bag) bag:purge() end },
	{ "Cleanser (@rbxts)", function() return Cleanser.New() end, function(bag, item) bag:Grant(item) end, function(bag) bag:Cleanse() end },
	{ "Vide root", function() return {} end, function(bag, item) table.insert(bag, item) end, function(bag)
		-- Vide's cleanup() works only inside a running scope, so the items are handed to one root.
		local destroy = vide.root(function()
			for _, item in bag do vide.cleanup(item) end
		end)
		destroy()
		table.clear(bag)
	end },
}

local function character(c)
	return function(n)
		local make, add, clean = c[2], c[3], c[4]
		for _ = 1, n do
			local bag = make()
			for _ = 1, 5 do add(bag, event:Connect(handler)) end
			for _ = 1, 3 do add(bag, part()) end
			add(bag, function() end)
			add(bag, thread())
			clean(bag)
		end
		__flush() -- what a library deferred is part of its cost
	end
end
local function many(c)
	return function(n)
		local make, add, clean = c[2], c[3], c[4]
		for _ = 1, n do
			local bag = make()
			for _ = 1, 1000 do add(bag, event:Connect(handler)) end
			clean(bag)
		end
		__flush()
	end
end

-- Before timing, each bag is checked on both jobs: once it ends, no part may be left and no
-- handler may run when the event fires. A bag that fails is named and left out of the timing.
local ok = {}
handler = counting
for _, c in candidates do
	newEvent()
	character(c)(1)
	many(c)(1)
	fired = 0
	if __standin then event:Fire() else bindable:Fire() end
	__flush()
	local left = #holder:GetChildren()
	ok[c] = fired == 0 and left == 0
	if not ok[c] then
		print(`check | {c[1]} | left {fired} handlers connected and {left} parts`)
		for _, p in holder:GetChildren() do p:Destroy() end
	end
	if not __standin then task.wait() end -- a frame, so deferred calls don't nest past Roblox's limit
end
handler = noop
newEvent()

local list = {}
for _, c in candidates do if ok[c] then table.insert(list, { c[1], character(c) }) end end
__bench("cleanup, a character's bag of 10", 2000, 9, list)
list = {}
for _, c in candidates do if ok[c] then table.insert(list, { c[1], many(c) }) end end
__bench("cleanup, a bag of 1,000 connections", 20, 9, list)

-- Pain 38: every pool in the collection, on two jobs. Tables: 10,000 bullets live, each a small
-- table; every frame each moves and ages, and the 500 whose life ends are replaced, by a new table
-- or one from the pool. The median frame, the 1 in 100 slower, and the slowest of 600 say what the
-- collector costs.
-- Parts, on Roblox only: each frame 100 bullets are fired as Parts and the 100 fired 30 frames
-- before go, so 3,000 are out at once; each frame is timed with the work a pool put off to the end
-- of the frame. Each library is used as its README uses it, beside the same by hand and in Rivet.
-- Built and run by research/bench/pools.sh.

local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name, path)
	local package = Packages.node_modules["@rbxts"][name]
	return TS.import(Packages, if path then package[path] else package)
end
local rivet = require(Packages.RivetPools)
local roblox = not __standin

local LIVE, TURN, LIFE = 10000, 500, 20
local FRAMES = 600
local DT = 1 / 60

local function median(xs)
	local s = table.clone(xs)
	table.sort(s)
	return s[(#s + 1) // 2]
end

-- 1. Tables. A bullet is { x, z, vx, vz, life }; bullet k moves by (k % 7 - 3, k % 5 - 2).
local made = 0
local function fresh(b)
	made += 1
	b.x, b.z, b.vx, b.vz, b.life = 0, 0, made % 7 - 3, made % 5 - 2, LIFE
	return b
end

-- Each form: start() makes the 10,000, step() runs one frame, sum() adds up where they are.
local forms = {}
local function form(name, f)
	f.name = name
	table.insert(forms, f)
end

local function listForm(take, give)
	local bullets = {}
	return {
		start = function()
			made = 0
			table.clear(bullets)
			for i = 1, LIVE do
				local b = fresh(take())
				b.life = i % LIFE + 1
				bullets[i] = b
			end
		end,
		step = function()
			for i = 1, LIVE do
				local b = bullets[i]
				b.x += b.vx * DT
				b.z += b.vz * DT
				b.life -= 1
				if b.life == 0 then
					give(b)
					bullets[i] = fresh(take())
				end
			end
		end,
		sum = function()
			local sum = 0
			for _, b in bullets do
				sum += b.x + b.z
			end
			return sum
		end,
	}
end

-- By hand, written out: a new table for each new bullet, or the old one's fields set again.
local function byHand(reuse)
	local bullets = {}
	return {
		start = function()
			made = 0
			table.clear(bullets)
			for i = 1, LIVE do
				local b = fresh({})
				b.life = i % LIFE + 1
				bullets[i] = b
			end
		end,
		step = function()
			for i = 1, LIVE do
				local b = bullets[i]
				b.x += b.vx * DT
				b.z += b.vz * DT
				b.life -= 1
				if b.life == 0 then
					made += 1
					if reuse then
						b.x, b.z, b.vx, b.vz, b.life = 0, 0, made % 7 - 3, made % 5 - 2, LIFE
					else
						bullets[i] = { x = 0, z = 0, vx = made % 7 - 3, vz = made % 5 - 2, life = LIFE }
					end
				end
			end
		end,
		sum = function()
			local sum = 0
			for _, b in bullets do
				sum += b.x + b.z
			end
			return sum
		end,
	}
end
form("by hand: a new table", byHand(false))
form("by hand: the old table reused", byHand(true))

form("Rivet: a struct in a list", {
	start = function()
		rivet.start_shots(LIVE)
	end,
	step = function()
		rivet.step_shots(DT)
	end,
	sum = rivet.sum_shots,
})
form("Rivet: an entity struct", {
	start = function()
		rivet.start_bullets(LIVE)
	end,
	step = function()
		rivet.step_bullets(DT)
	end,
	sum = rivet.sum_bullets,
})

local GoodPool = require(Packages.GoodPool)
local goodPool = GoodPool.new(function()
	return {}
end, function() end)
form("GoodPool", listForm(function()
	return goodPool:Get()
end, function(b)
	goodPool:Return(b)
end))

local createPool = require(Packages.createPool)
local cpool = createPool(LIVE, function()
	return {}
end)
form("create-pool (create-utils)", listForm(function()
	return cpool()
end, function(b)
	cpool(b)
end))

local ObjectPool = rbxts("object-pool", "out").ObjectPool
local objectPool = ObjectPool.new({
	initialSize = LIVE,
	factory = function()
		return {}
	end,
})
form("ObjectPool (@rbxts/object-pool)", listForm(function()
	return objectPool:get()
end, function(b)
	objectPool:release(b)
end))

-- @rbxts/allocator: a pool is a class that extends ObjectPool; an object is started with
-- UseObject(data) and handed the function that gives it back.
local Allocator = rbxts("allocator", "out")
local AllocPool = setmetatable({}, { __index = Allocator.ObjectPool })
AllocPool.__index = AllocPool
function AllocPool.new(...)
	local self = setmetatable({}, AllocPool)
	return self:constructor(...) or self
end
function AllocPool:constructor(...)
	Allocator.ObjectPool.constructor(self, ...)
end
local started
function AllocPool:CreateObj()
	return {}
end
function AllocPool:StartObj(value, _data, dispose)
	value.dispose = dispose
	started = value
end
function AllocPool:DisposeObj() end
function AllocPool:DestroyObj() end
-- EObjectPoolType is a const enum, so the compiled package has only its numbers: Unbounded is 0.
local UNBOUNDED = 0
local allocPool = AllocPool.new(LIVE, UNBOUNDED)
form("@rbxts/allocator, ObjectPool", listForm(function()
	allocPool:UseObject(nil)
	return started
end, function(b)
	b.dispose()
end))
local manualPool = Allocator.ManualObjectPool.new(LIVE, UNBOUNDED, function()
	return {}
end, function() end)
form("@rbxts/allocator, ManualObjectPool", listForm(function()
	return manualPool:UseObj()
end, function(b)
	manualPool:FreeObj(b)
end))

-- Before each form, the collector finishes what the form before left: a full collection off
-- Roblox, and on Roblox, where a script cannot ask for one, two seconds of frames.
local function settle()
	if roblox then
		task.wait(2)
	else
		collectgarbage("collect")
	end
end

for _, f in forms do
	settle()
	local ok, message = pcall(f.start)
	if not ok then
		print(`tables | {f.name} | does not start: {message}`)
		continue
	end
	for _ = 1, 60 do
		f.step()
	end
	local times = table.create(FRAMES)
	for k = 1, FRAMES do
		-- Roblox stops a script that runs too long without a wait; the wait is not timed.
		if roblox and k % 60 == 0 then
			task.wait()
		end
		local t = os.clock()
		f.step()
		times[k] = os.clock() - t
	end
	local sorted = table.clone(times)
	table.sort(sorted)
	local p99, worst = sorted[math.ceil(FRAMES * 0.99)], sorted[FRAMES]
	print(`tables, a frame of 10,000 bullets, 500 replaced | {f.name} | {string.format("%.0f", median(times) * 1e6)} µs | 1 in 100 slower than {string.format("%.0f", p99 * 1e6)} µs | slowest of {FRAMES}: {string.format("%.0f", worst * 1e6)} µs | sum {string.format("%.3f", f.sum())}`)
end

if not roblox then
	return
end

-- 2. Parts, on Roblox. Bullet k is fired at (k % 200, 5, k // 200 % 200).
local PER, KEEP = 100, 30
local folder = Instance.new("Folder")
folder.Name = "PoolsBench"
folder.Parent = workspace
local template = Instance.new("Part")
template.Anchored = true
template.Size = Vector3.new(1, 1, 1)
local FAR = CFrame.new(0, 10e8, 0)

local function spot(k)
	return CFrame.new(k % 200, 5, k // 200 % 200)
end

-- Each form: fire(k) gives a Part placed at spot(k); drop(part) ends it.
local parts = {}
local function part(name, f)
	f.name = name
	table.insert(parts, f)
end

part("by hand: Instance.new and Destroy", {
	fire = function(k)
		local p = Instance.new("Part")
		p.Anchored = true
		p.Size = Vector3.new(1, 1, 1)
		p.CFrame = spot(k)
		p.Parent = folder
		return p
	end,
	drop = function(p)
		p:Destroy()
	end,
})
part("by hand: Clone and Destroy", {
	fire = function(k)
		local p = template:Clone()
		p.CFrame = spot(k)
		p.Parent = folder
		return p
	end,
	drop = function(p)
		p:Destroy()
	end,
})
do
	local spare = {}
	part("by hand: a list, moved far away", {
		fire = function(k)
			local p = table.remove(spare)
			if not p then
				p = template:Clone()
				p.Parent = folder
			end
			p.CFrame = spot(k)
			return p
		end,
		drop = function(p)
			p.CFrame = FAR
			table.insert(spare, p)
		end,
	})
end
do
	local spare, moving, cframes = {}, {}, {}
	part("by hand: a list, moved with BulkMoveTo", {
		fire = function(k)
			local p = table.remove(spare)
			if not p then
				p = template:Clone()
				p.Parent = folder
			end
			table.insert(moving, p)
			table.insert(cframes, spot(k))
			return p
		end,
		drop = function(p)
			table.insert(moving, p)
			table.insert(cframes, FAR)
			table.insert(spare, p)
		end,
		frameEnd = function()
			workspace:BulkMoveTo(moving, cframes, Enum.BulkMoveMode.FireCFrameChanged)
			table.clear(moving)
			table.clear(cframes)
		end,
	})
end
part("Rivet: Part(...) and Destroy", {
	fire = function(k)
		local c = spot(k)
		return rivet.fire(c.X, c.Z, folder)
	end,
	drop = rivet.drop,
})

local PartCache = require(Packages.PartCache)
part("PartCache (synergence)", {
	start = function(f)
		f.cache = PartCache.new(template, KEEP * PER + PER, folder)
	end,
	fire = function(k, f)
		local p = f.cache:GetPart()
		p.CFrame = spot(k)
		return p
	end,
	drop = function(p, f)
		f.cache:ReturnPart(p)
	end,
})

local ObjectCache = require(Packages.ObjectCache)
part("ObjectCache (Pyseph)", {
	start = function(f)
		f.cache = ObjectCache.new(template, KEEP * PER + PER, folder)
	end,
	fire = function(k, f)
		return f.cache:GetPart(spot(k))
	end,
	drop = function(p, f)
		f.cache:ReturnPart(p)
	end,
})

part("@rbxts/objectcache", {
	start = function(f)
		local Cache = rbxts("objectcache", "out")
		f.cache = (Cache.ObjectCache or Cache.default or Cache).new(template, KEEP * PER + PER, folder)
	end,
	fire = function(k, f)
		return f.cache:GetPart(spot(k))
	end,
	drop = function(p, f)
		f.cache:ReturnPart(p)
	end,
})

part("GoodPool, forInstance", {
	start = function(f)
		f.pool = GoodPool.forInstance("Part", function(p)
			p.Parent = nil
			p.Anchored = true
			p.Size = Vector3.new(1, 1, 1)
		end)
		f.pool:Preload(KEEP * PER + PER)
	end,
	fire = function(k, f)
		local p = f.pool:Get()
		p.CFrame = spot(k)
		p.Parent = folder
		return p
	end,
	drop = function(p, f)
		f.pool:Return(p)
	end,
})

part("create-pool (create-utils)", {
	start = function(f)
		f.pool = createPool(KEEP * PER + PER, function()
			local p = template:Clone()
			p.CFrame = FAR
			p.Parent = folder
			return p
		end, function(p)
			p.CFrame = FAR
		end)
	end,
	fire = function(k, f)
		local p = f.pool()
		p.CFrame = spot(k)
		return p
	end,
	drop = function(p, f)
		f.pool(p)
	end,
})

part("InstancePool (@rbxts/object-pool)", {
	start = function(f)
		local InstancePool = rbxts("object-pool", "out").InstancePool
		f.pool = InstancePool.new({ template = template, parent = folder, initialSize = KEEP * PER + PER })
	end,
	fire = function(k, f)
		local p = f.pool:get()
		p.CFrame = spot(k)
		return p
	end,
	drop = function(p, f)
		f.pool:release(p)
	end,
})

do
	local PartPool = setmetatable({}, { __index = Allocator.ObjectPool })
	PartPool.__index = PartPool
	function PartPool.new(...)
		local self = setmetatable({}, PartPool)
		return self:constructor(...) or self
	end
	function PartPool:constructor(...)
		Allocator.ObjectPool.constructor(self, ...)
	end
	local current
	function PartPool:CreateObj()
		return { Part = template:Clone() }
	end
	function PartPool:StartObj(value, at, dispose)
		value.Part.CFrame = at
		value.Part.Parent = folder
		value.dispose = dispose
		current = value
	end
	function PartPool:DisposeObj(value)
		value.Part.Parent = nil
	end
	function PartPool:DestroyObj(value)
		value.Part:Destroy()
	end
	part("@rbxts/allocator, ObjectPool", {
		start = function(f)
			f.pool = PartPool.new(KEEP * PER + PER, UNBOUNDED)
			f.pool:Init()
		end,
		fire = function(k, f)
			f.pool:UseObject(spot(k))
			return current
		end,
		drop = function(value)
			value.dispose()
		end,
	})
end

part("@rbxts/allocator, ManualObjectPool", {
	start = function(f)
		f.pool = Allocator.ManualObjectPool.new(KEEP * PER + PER, UNBOUNDED, function()
			local p = template:Clone()
			p.CFrame = FAR
			p.Parent = folder
			return p
		end, function(p)
			p:Destroy()
		end, function(p)
			p.CFrame = FAR
		end)
	end,
	fire = function(k, f)
		local p = f.pool:UseObj()
		p.CFrame = spot(k)
		return p
	end,
	drop = function(p, f)
		f.pool:FreeObj(p)
	end,
})

part("InstanceCache (@rbxts/instance-cache)", {
	start = function(f)
		local InstanceCache = rbxts("instance-cache", "dist").InstanceCache
		f.cache = InstanceCache.new(template, {}, folder, KEEP * PER + PER)
		f.taken, f.back = 0, 0
	end,
	fire = function(k, f)
		local p = f.cache:Get(folder)
		p.CFrame = spot(k)
		return p
	end,
	drop = function(p, f)
		if f.cache:Return(p) then
			f.back += 1
		else
			-- What the cache did not take back would stay in the world: the bench ends it.
			p:Destroy()
		end
		f.taken += 1
	end,
})

-- One frame: fire PER, drop the PER fired KEEP frames before, then let what was put off to the end
-- of the frame run (`task.defer` of this thread, so it runs after what the pool deferred).
local me = coroutine.running()
local function frameEnd()
	task.defer(me)
	coroutine.yield()
end
for _, f in parts do
	local ok, message = pcall(function()
		if f.start then
			f.start(f)
		end
	end)
	if not ok then
		print(`parts | {f.name} | does not start: {string.gsub(tostring(message), "\n.*", "")}`)
		continue
	end
	local out = {}
	local k = 0
	local times = {}
	local frames = 0
	local failed = nil
	for frame = 1, KEEP + 90 do
		local t = os.clock()
		local fine, err = pcall(function()
			for _ = 1, PER do
				k += 1
				table.insert(out, f.fire(k, f))
			end
			if #out > KEEP * PER then
				for i = 1, PER do
					f.drop(out[i], f)
				end
				table.move(out, PER + 1, #out, 1)
				for i = #out - PER + 1, #out do
					out[i] = nil
				end
			end
			if f.frameEnd then
				f.frameEnd()
			end
		end)
		if not fine then
			failed = err
			break
		end
		frameEnd()
		local took = os.clock() - t
		if frame > KEEP then
			table.insert(times, took)
		end
		frames += 1
		-- Roblox stops a chain of more than 80 defers in one frame.
		if frames % 40 == 0 then
			task.wait()
		end
	end
	if failed then
		print(`parts | {f.name} | stops: {string.gsub(tostring(failed), "\n.*", "")}`)
		continue
	end
	-- Check: the parts out are where they were fired, and the rest are not in sight.
	local inSight = 0
	for _, p in folder:GetDescendants() do
		if p:IsA("BasePart") and p.Parent ~= nil and p.Position.Y < 1000 then
			inSight += 1
		end
	end
	local extra = ""
	if f.taken then
		extra = ` | taken back: {f.back} of {f.taken}`
	end
	print(`parts, a frame of 100 fired and 100 ended | {f.name} | {string.format("%.0f", median(times) * 1e6)} µs | parts in sight {inSight}{extra}`)
	for _, p in out do
		if typeof(p) == "Instance" then
			p:Destroy()
		elseif type(p) == "table" and p.Part then
			p.Part:Destroy()
		end
	end
	folder:ClearAllChildren()
	task.wait()
end
folder:Destroy()

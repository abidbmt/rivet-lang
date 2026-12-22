--!optimize 2
-- Tag structs two ways on real Roblox: on CollectionService's tag signals and
-- GetTagged (as Anvil writes them through PR 41), and on Collections
-- (CreateCollection). Each job runs nine times per way, the ways taking turns,
-- and prints the middle run. A Luau execution task: python3 tools/roblox-run.py
-- bench/tags/tags.luau. See README.md.
local N = 10000
local RUNS = 9
local tags = game:GetService("CollectionService")

-- The tag signals way: runtime.rs TAGS as of PR 41.
local function tagged_signals(tag: string, class: string): { any }
	local out = {}
	for _, i in tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end
	return out
end
local function signal_signals(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end
			local seen = setmetatable({}, { __mode = "k" })
			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end
			local gone = tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)
			local came = tags:GetInstanceAddedSignal(tag):Connect(run)
			for _, i in tags:GetTagged(tag) do
				task.spawn(run, i)
			end
			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end

-- The Collections way.
local every = {}
local function tagged_collections(tag: string, class: string): { any }
	local c = every[tag]
	if c == nil then
		c = tags:CreateCollection(class .. "." .. tag, game)
		every[tag] = c
	end
	local out = table.create(c:GetCount())
	c:ForEach(function(i)
		table.insert(out, i)
	end)
	return out
end
local function signal_collections(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			local c = tags:CreateCollection(class .. "." .. tag, game)
			local live = true
			local function run(i)
				if live then
					f(i)
				end
			end
			if added then
				c.OnAdded = run
			else
				c.OnRemoved = run
			end
			return {
				Disconnect = function()
					live = false
					c:Destroy()
				end,
			}
		end,
	}
end

-- A loop's Collection, let go of between jobs so none is left to slow the next.
local function done_collections(tag: string)
	if every[tag] ~= nil then
		every[tag]:Destroy()
		every[tag] = nil
	end
end

local WAYS = {
	{ name = "tag signals", tagged = tagged_signals, signal = signal_signals, done = function() end },
	{ name = "Collections", tagged = tagged_collections, signal = signal_collections, done = done_collections },
}

-- A field read as Anvil writes it: the attribute, checked, or the default.
local function hits(i: Instance): any
	local v = i:GetAttribute("hits")
	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end
	return 3
end

local folder = Instance.new("Folder")
folder.Name = "TagBench"
local parts = table.create(N)
for k = 1, N do
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Position = Vector3.new(k % 100, 1000 + k // 100, 0)
	p:SetAttribute("hits", k % 5)
	p.Parent = folder
	parts[k] = p
end
folder.Parent = workspace

-- Waits until a handler has run `want` times, then gives the time from its
-- first run to its last: the engine's dispatch included, the frame waited
-- for left out.
local runs, first, last = 0, 0, 0
local function heard(_)
	runs += 1
	local now = os.clock()
	if runs == 1 then
		first = now
	end
	last = now
end
local function settle(want: number): number
	local deadline = os.clock() + 20
	while runs < want and os.clock() < deadline do
		task.wait()
	end
	assert(runs == want, `{runs} runs, {want} wanted`)
	return last - first
end
local function reset()
	runs, first, last = 0, 0, 0
end
local function tag_all(tag: string)
	for k = 1, N do
		parts[k]:AddTag(tag)
	end
end
local function untag_all(tag: string)
	for k = 1, N do
		parts[k]:RemoveTag(tag)
	end
end

-- Each job gives the time its own code took, then the handlers' (0 when it
-- has none), in seconds.
local JOBS = {
	-- `on Rock.added` already connected, then 10,000 parts tagged.
	{ "add", function(way, tag)
		local c = way.signal(tag, "BasePart", true):Connect(heard)
		task.wait()
		reset()
		local t0 = os.clock()
		tag_all(tag)
		local own = os.clock() - t0
		local span = settle(N)
		c:Disconnect()
		return own, span
	end },
	-- `on Rock.added` connected while 10,000 are tagged already.
	{ "start", function(way, tag)
		tag_all(tag)
		task.wait()
		reset()
		local t0 = os.clock()
		local c = way.signal(tag, "BasePart", true):Connect(heard)
		local own = os.clock() - t0
		local span = settle(N)
		c:Disconnect()
		return own, span
	end },
	-- `on Rock.removed` connected, then the tag taken off 10,000.
	{ "remove", function(way, tag)
		tag_all(tag)
		local c = way.signal(tag, "BasePart", false):Connect(heard)
		task.wait()
		reset()
		local t0 = os.clock()
		untag_all(tag)
		local own = os.clock() - t0
		local span = settle(N)
		c:Disconnect()
		return own, span
	end },
	-- 10,000 parts tagged after a `for rock in Rock` has run once, with no
	-- handler: what a loop's Collection costs every tag change.
	{ "add after a loop", function(way, tag)
		way.tagged(tag, "BasePart")
		task.wait()
		local t0 = os.clock()
		tag_all(tag)
		return os.clock() - t0, 0
	end },
	-- `for rock in Rock { n += 1 }`, the loop having run once before.
	{ "loop", function(way, tag)
		tag_all(tag)
		task.wait()
		way.tagged(tag, "BasePart")
		local t0 = os.clock()
		local n = 0
		for _, _ in way.tagged(tag, "BasePart") do
			n += 1
		end
		local own = os.clock() - t0
		assert(n == N, `{n} looped`)
		return own, 0
	end },
	-- `for rock in Rock { sum += rock.hits }`, the loop having run once before.
	{ "loop + field", function(way, tag)
		tag_all(tag)
		task.wait()
		way.tagged(tag, "BasePart")
		local t0 = os.clock()
		local sum = 0
		for _, rock in way.tagged(tag, "BasePart") do
			sum += hits(rock)
		end
		local own = os.clock() - t0
		assert(sum == 2 * N, `{sum} summed`)
		return own, 0
	end },
}

local function middle(xs: { number }): string
	table.sort(xs)
	return string.format("%.2f", xs[(#xs + 1) // 2])
end

print(`Roblox {version()}, {N} parts, the middle of {RUNS} runs, in ms: all, then own code + handlers`)
print("job | tag signals | Collections")
for _, j in JOBS do
	local name, run_job = j[1], j[2]
	local all, own, span = { {}, {} }, { {}, {} }, { {}, {} }
	for run = 1, RUNS do
		for w, way in WAYS do
			-- Each way and run its own tag, so nothing one left behind is counted.
			local tag = `Bench{w}_{run}_{name:gsub("%W", "")}`
			local a, b = run_job(way, tag)
			table.insert(all[w], (a + b) * 1000)
			table.insert(own[w], a * 1000)
			table.insert(span[w], b * 1000)
			untag_all(tag)
			way.done(tag)
			task.wait()
		end
	end
	local function cell(w)
		if span[w][1] == 0 then
			return middle(all[w])
		end
		return `{middle(all[w])} ({middle(own[w])} + {middle(span[w])})`
	end
	print(`{name} | {cell(1)} | {cell(2)}`)
end

-- What a loop right after tagging sees, each way.
local seen = {}
for w, way in WAYS do
	local tag = `Seen{w}`
	way.tagged(tag, "BasePart")
	parts[1]:AddTag(tag)
	seen[w] = #way.tagged(tag, "BasePart")
	parts[1]:RemoveTag(tag)
	way.done(tag)
end
print(`a loop right after one part is tagged sees | {seen[1]} | {seen[2]}`)
folder:Destroy()

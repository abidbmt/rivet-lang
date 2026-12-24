-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local towers = {size = {}, hits = {}}
local spots: {any} = {Vector3.new(0, 1, 0), Vector3.new(4, 1, 0)}
local base = Instance.new("Part")
base.Name = "Base"
base.Anchored = true
base.Parent = workspace

base.Changed:Connect(rivet_thread("`on` at roblox-reads.rivet:10", @native function(name: string)
	do
		local towers_size: {number} = towers.size

		for t = 1, #towers_size do
			towers_size[t] += 1
		end
	end
end, true))

base.Touched:Connect(rivet_thread("`on` at roblox-reads.rivet:16", @native function(hit)
	do
		local towers_hits: {number} = towers.hits

		for t = 1, #towers.size do
			towers_hits[t] += 1
		end
	end
end, true))

local function grow(t: {any})
	local before: number = t.size
	base.Transparency = 0.5
	print(before + t.size)
end

local function count(t: {any})
	local t_hits: number = t.hits
	local before: number = t_hits
	base.Transparency = 0.25
	print(before + t_hits)
end

local function wait_for(t: {any})
	local before: number = t.hits
	local found = workspace:WaitForChild("Base", 5)
	print(before + t.hits)
end

@native local function place()
	local spots: {any} = spots

	do
		local towers_size: {number} = towers.size

		for t = 1, #towers_size do
			print((spots[1] + spots[2] * towers_size[t]).X)
		end
	end
end

@native local function place_slowly()
	do
		local towers_size: {number} = towers.size

		for t = 1, #towers_size do
			local found = workspace:WaitForChild("Base", 5)
			print((spots[1] + spots[2] * towers_size[t]).X)
		end
	end
end

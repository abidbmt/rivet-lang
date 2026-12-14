--!optimize 2
-- Written by Rivet from roblox-reads.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end
local towers = {size = {}, hits = {}}
local spots = {Vector3.new(0, 1, 0), Vector3.new(4, 1, 0)}
local base = Instance.new("Part")
base.Name = "Base"
base.Anchored = true
base.Parent = workspace
base.Changed:Connect(function(name)
	do
		local towers_size = towers.size
		for t = 1, #towers_size do
			towers_size[t] += 1
		end
	end
end)
base.Touched:Connect(function(hit)
	do
		local towers_hits = towers.hits
		for t = 1, #towers.size do
			towers_hits[t] += 1
		end
	end
end)
local function grow(t)
	local before = t.size
	base.Transparency = 0.5
	print(before + t.size)
end
local function count(t)
	local t_hits = t.hits
	local before = t_hits
	base.Transparency = 0.25
	print(before + t_hits)
end
local function wait_for(t)
	local before = t.hits
	local found = workspace:WaitForChild("Base", 5)
	print(before + t.hits)
end
local function place()
	local spots = spots
	do
		local towers_size = towers.size
		for t = 1, #towers_size do
			print(((spots[1] or rivet_past_end(spots, 1)) + (spots[2] or rivet_past_end(spots, 2)) * towers_size[t]).X)
		end
	end
end
local function place_slowly()
	do
		local towers_size = towers.size
		for t = 1, #towers_size do
			local found = workspace:WaitForChild("Base", 5)
			print(((spots[1] or rivet_past_end(spots, 1)) + (spots[2] or rivet_past_end(spots, 2)) * towers_size[t]).X)
		end
	end
end
return nil

-- OctoTree 0.3.1 (Sleitnick/rbxts-octree, MIT): a node for every mob, moved each step, and a
-- radius search from each tower; the nearest of what it finds, the lowest id among equals, is the
-- tower's. It reads Vector3's Magnitude, which Luau's vector has not, so it runs on Roblox only.
--!roblox-only
--!mount OctoTree=Sleitnick_rbxts-octree/src
local OctoTree = require(Packages.OctoTree)
local octree = OctoTree.new()
local nodes = table.create(COUNT)
local found = {}

local function step(dt: number, best: { number })
	move(dt)
	for k = 1, COUNT do
		local node = nodes[k]
		if node then
			octree:ChangeNodePosition(node, position[k])
		else
			nodes[k] = octree:CreateNode(position[k], k)
		end
	end
	for t = 1, TOWERS do
		table.clear(found)
		for i, node in octree:SearchRadius(towers[t], RANGE) do
			found[i] = node.Object
		end
		best[t] = nearest_of(towers[t], found)
	end
end

run("octotree", step)

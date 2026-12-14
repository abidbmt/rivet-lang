-- Octree 11.20.0 (Quenty/NevermoreEngine, src/octree, MIT): a node for every mob, moved each step,
-- and a radius search from each tower; the nearest of what it finds, the lowest id among equals,
-- is the tower's. Nevermore's loader and its Draw, which only shows regions in Studio, are stood
-- in for by the files in nevermore/.
--!mount Octree/Octree=Quenty_NevermoreEngine/src/octree/src/Shared/Octree.lua
--!mount Octree/OctreeNode=Quenty_NevermoreEngine/src/octree/src/Shared/OctreeNode.lua
--!mount Octree/OctreeRegionUtils=Quenty_NevermoreEngine/src/octree/src/Shared/OctreeRegionUtils.lua
--!mount Octree/loader=./nevermore/loader.luau
--!mount Octree/Draw=./nevermore/draw.luau
local Octree = require(Packages.Octree.Octree)
local octree = Octree.new()
local nodes = table.create(COUNT)

local function step(dt: number, best: { number })
	move(dt)
	for k = 1, COUNT do
		local node = nodes[k]
		if node then
			node:SetPosition(position[k])
		else
			nodes[k] = octree:CreateNode(position[k], k)
		end
	end
	for t = 1, TOWERS do
		best[t] = nearest_of(towers[t], (octree:RadiusSearch(towers[t], RANGE)))
	end
end

run("nevermore-octree", step)

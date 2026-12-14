-- QuickZone 1.6.0-beta.1 (LDGerrits/QuickZone, MIT): each tower's range is a ball zone, made once,
-- and each step every mob asks QuickZone for the zones at its point, as the target asks its grid,
-- in id order, so the first of equals is the lowest id. Its scheduler is off: no observer runs.
-- It builds zones from CFrames as it loads, so it runs on Roblox only.
--!roblox-only
--!mount QuickZone=LDGerrits_QuickZone/src
local QuickZone = require(Packages.QuickZone)
QuickZone:setEnabled(false)
local tower_of = {}
for t = 1, TOWERS do
	local at = towers[t]
	local zone = QuickZone.Zone.new({
		cframe = CFrame.new(at.X, at.Y, at.Z),
		size = Vector3.new(RANGE * 2, RANGE * 2, RANGE * 2),
		shape = "Ball",
	})
	tower_of[zone] = t
end
QuickZone:rebuild()
local nearest = table.create(TOWERS, 0)

local function step(dt: number, best: { number })
	move(dt)
	for t = 1, TOWERS do
		best[t] = 0
		nearest[t] = RANGE2
	end
	for k = 1, COUNT do
		local p = position[k]
		for zone in QuickZone:iterZonesAtPoint(p) do
			local t = tower_of[zone]
			local at = towers[t]
			local dx, dz = p.X - at.X, p.Z - at.Z
			local d = dx * dx + dz * dz
			if d < nearest[t] or d == nearest[t] and best[t] == 0 then
				nearest[t] = d
				best[t] = k
			end
		end
	end
end

run("quickzone", step)

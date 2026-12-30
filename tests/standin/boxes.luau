-- Where a box says that it touches another, one flat on the other and turned otherwise: straight down, and at a slant.
local r = Random.new(21)
for _, way in { "down", "far", "slanted", "sideways" } do
	for k = 1, 12 do
		ask(`{way} {k}`, function()
			local wall = part(C(300, 3000, 300) * A(0, if k % 3 == 0 then r:NextNumber(-3, 3) else 0, 0), V(r:NextInteger(4, 12), 10, r:NextInteger(4, 12)))
			local size = V(r:NextInteger(1, 6), r:NextInteger(1, 4), r:NextInteger(1, 6))
			local high = if way == "far" then r:NextNumber(20, 60) else r:NextNumber(1, 12)
			local at = C(300 + r:NextNumber(-3, 3), 3005 + size.Y / 2 + high, 300 + r:NextNumber(-3, 3)) * A(0, r:NextNumber(-3, 3), 0)
			local go = V(0, -80, 0)
			if way == "slanted" then go = V(r:NextNumber(-20, 20), -80, r:NextNumber(-20, 20))
			elseif way == "sideways" then go = V(r:NextNumber(-60, 60), -80, r:NextNumber(-60, 60)) end
			local hit = workspace:Blockcast(at, size, go)
			if hit == nil then return "nothing" end
			local p = hit.Position
			return string.format("%.4f %.4f %.4f", p.X, p.Y, p.Z), hit.Normal, string.format("%.5f", hit.Distance)
		end)
	end
end
local function turned() return A(r:NextNumber(-3, 3), r:NextNumber(-3, 3), r:NextNumber(-3, 3)) end
local function told(hit)
	if hit == nil then return "nothing" end
	local p, n = hit.Position, hit.Normal
	return string.format("%.4f %.4f %.4f", p.X, p.Y, p.Z), string.format("%.4f %.4f %.4f", n.X, n.Y, n.Z), string.format("%.5f", hit.Distance)
end
for _, way in { "tilted", "both", "grows", "level", "huge", "tiny", "grows, tilted" } do
	for k = 1, 12 do
		ask(`{way} {k}`, function()
			local grows, by = 0, 1
			if way == "huge" then by = 40 elseif way == "tiny" then by = 0.05 end
			local wall = V(r:NextInteger(4, 12), 10, r:NextInteger(4, 12)) * by
			part(C(300, 3000, 300) * (if way == "both" then turned() elseif way == "huge" then A(0, r:NextNumber(-3, 3), 0) else C()), wall)
			local size = V(r:NextInteger(1, 6), r:NextInteger(1, 4), r:NextInteger(1, 6)) * by
			local up = wall.Y / 2 + vector.magnitude(size) / 2 + r:NextNumber(1, 12) * (if way == "both" then 1.5 else 1)
			local aside = V(r:NextNumber(-3, 3), up, r:NextNumber(-3, 3)) * V(by, 1, by)
			local turn = if way == "level" then C() elseif way == "tilted" or way == "both" or way == "grows, tilted" then turned() else A(0, r:NextNumber(-3, 3), 0)
			local cast = RaycastParams.new()
			if string.find(way, "grows") then cast.SizeGradient = r:NextNumber(-0.9, 2) end
			return told(workspace:Blockcast(C(V(300, 3000, 300) + aside) * turn, size, V(r:NextNumber(-9, 9), -80, r:NextNumber(-9, 9)), cast))
		end)
	end
end

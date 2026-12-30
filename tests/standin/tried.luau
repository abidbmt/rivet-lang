-- The reasons that my first questions didn't touch where it counts.
local g: any = game
for k = 1, 8 do
	ask("u84 colours " .. k, function()
		local o = {}; local r = Random.new(100 + k)
		for _ = 1, 200 do table.insert(o, tostring(BrickColor.new(Color3.fromRGB(r:NextInteger(0, 255), r:NextInteger(0, 255), r:NextInteger(0, 255))).Number)) end
		return table.concat(o, ",")
	end)
end
for _, eps in { 0.1, 0.01, 0.001, 0.0001 } do
	ask("u80 fuzzy from a turned one " .. eps, function()
		local r = Random.new(9); local o = {}
		for _ = 1, 12 do
			local b = A(r:NextNumber(-3, 3), r:NextNumber(-3, 3), r:NextNumber(-3, 3)); local t = {}
			for k = 0.6, 1.5, 0.05 do table.insert(t, if (b * CFrame.fromAxisAngle(V(1, 2, 3), eps * k)):FuzzyEq(b, eps) then "1" else "0") end
			table.insert(o, table.concat(t))
		end
		return table.concat(o, " ")
	end)
end
local function grid(from, step, n, size)
	local f = new("Folder", workspace, "Grid"); local order = {}
	for x = 0, n - 1 do for y = 0, n - 1 do for z = 0, n - 1 do table.insert(order, { x, y, z }) end end end
	Random.new(3):Shuffle(order)
	for _, c in order do part(V(c[1], c[2], c[3]) * step + from, Vector3.one * size, f, `{c[1]}{c[2]}{c[3]}`) end
	local o = {}; for _, p in workspace:GetPartBoundsInBox(CFrame.new(from + Vector3.one * step * (n - 1) / 2), Vector3.one * step * (n + 1)) do if p:IsDescendantOf(f) then table.insert(o, p.Name) end end
	return table.concat(o, " ")
end
for _, c in { { 8, 3, 0.2 }, { 16, 3, 0.2 }, { 32, 3, 0.2 }, { 200, 3, 0.2 }, { 8, 4, 0.2 }, { 30, 3, 6 }, { 12, 3, 9 } } do
	ask(`u86 step {c[1]} by {c[2]} of {c[3]}`, function() return grid(V(1004, 5004, 1004), c[1], c[2], c[3]) end)
	ask(`u86 round nought step {c[1]} by {c[2]} of {c[3]}`, function() return grid(V(-c[1] + 4, 5004, -c[1] + 4), c[1], c[2], c[3]) end)
end
for k = 1, 6 do ask("u87 turned box " .. k, function() part(V(300, 3085, 300), V(10, 11, 10)); local r = workspace:Blockcast(C(300 + k, 3100, 300) * A(0, math.rad(15 * k), 0), V(4, 2, 6), V(0, -20, 0)); return r and r.Position end) end
ask("u79 angles", function() local r = Random.new(2); local o = {}; for _ = 1, 40 do local a, b = A(r:NextNumber(-3, 3), r:NextNumber(-3, 3), 1), A(1, r:NextNumber(-3, 3), 0); table.insert(o, X(a:AngleBetween(b))) end; return table.concat(o, " ") end)

-- Casts and overlaps at random boxes and balls: `python3 tests/standin/check.py` asks both a real server and Rivet's stand-in.
-- Roblox's answers of 0.751 are beside this file. Of these the stand-in may also say that it doesn't know (README.md).
local function num(v) if v ~= v then return "nan" end; if math.abs(v) < 1e-5 then v = 0 end; return string.format("%.5g", v) end
local show
show = function(v)
	local t = typeof(v)
	if t == "number" then return num(v)
	elseif t == "Instance" then return v.ClassName .. ":" .. v.Name
	elseif t == "Vector3" then return `<{num(v.X)}, {num(v.Y)}, {num(v.Z)}>`
	elseif t == "Vector2" then return `<{num(v.X)}, {num(v.Y)}>`
	elseif t == "Color3" then return `rgb({num(v.R)}, {num(v.G)}, {num(v.B)})`
	elseif t == "CFrame" then local c = { v:GetComponents() }; for i, n in c do c[i] = num(n) end; return `cf({table.concat(c, ", ")})`
	elseif t == "table" and getmetatable(v) ~= nil then return tostring(v)
	elseif t == "table" then local a = {}; if #v > 0 then for i, x in v do a[i] = show(x) end else for k, x in v do table.insert(a, `{tostring(k)}={show(x)}`) end; table.sort(a) end; return `\{{table.concat(a, "; ")}}`
	end
	return (string.gsub(string.gsub(tostring(v), "\n", " / "), "0x%x+", "0x"))
end
local function ask(k, f)
	local r = table.pack(pcall(f)); local t = {}
	for i = 2, r.n do t[i - 1] = show(r[i]) end
	print(`{k} = {if r[1] then "" else "STOPS: "}{table.concat(t, " | ")}`)
end
local function new(class, parent, name) local i = Instance.new(class); i.Name = name or class; i.Parent = parent; return i :: any end
local function part(at, size, parent, name) local p = Instance.new("Part"); p.Anchored = true; p.Size = size or Vector3.new(4, 4, 4); if typeof(at) == "CFrame" then p.CFrame = at else p.Position = at or Vector3.new(0, 3000, 0) end; p.Name = name or "Part"; p.Parent = parent or workspace; return p :: any end
local function log(f, wait) local l = {}; f(function(x) table.insert(l, show(x)) end); task.wait(wait or 0.2); return table.concat(l, ", ") end
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
do
for _, i in workspace:GetChildren() do if i:IsA("BasePart") and not i:IsA("Terrain") then i.Parent = nil end end
local r = Random.new(77)
local function dir(l) return r:NextUnitVector() * l end
local function turn() return A(r:NextNumber(-3, 3), r:NextNumber(-3, 3), r:NextNumber(-3, 3)) end
local world = new("Folder", workspace)
for i = 1, 40 do local p = part(C(r:NextNumber(-30, 30), r:NextNumber(200, 260), r:NextNumber(-30, 30)) * (if i % 4 == 0 then CFrame.identity else turn()), V(r:NextNumber(1, 14), r:NextNumber(1, 14), r:NextNumber(1, 14)), world, `{if i % 5 == 0 then "ball" else "box"}{i}`); if i % 5 == 0 then p.Shape = Enum.PartType.Ball end; if i % 7 == 0 then p.CanCollide = false end; if i % 11 == 0 then p.CanQuery = false; p.CanCollide = false end end
local boxes = {}; for _, p in world:GetChildren() do if p.Name:sub(1, 3) == "box" then table.insert(boxes, p) end end
local only = RaycastParams.new(); only.FilterType = Enum.RaycastFilterType.Include; only.FilterDescendantsInstances = boxes
local solid = RaycastParams.new(); solid.RespectCanCollide = true
local function n3(x) return string.format("%.3f", if math.abs(x) < 5e-4 then 0 else x) end
local function hit(h) return if h then `{h.Instance.Name} {n3(h.Distance)} {string.format("%.2f %.2f %.2f", h.Normal.X + 0, h.Normal.Y + 0, h.Normal.Z + 0)}` else "none" end
local function from() return V(r:NextNumber(-40, 40), r:NextNumber(190, 270), r:NextNumber(-40, 40)) end
local function names(l) local t = {}; for i, k in l do t[i] = k.Name end; table.sort(t); return table.concat(t, " ") end
for i = 1, 150 do local a, d = from(), dir(60); ask(`ray {i}`, function() return hit(workspace:Raycast(a, d, if i % 3 == 0 then solid else nil)) end) end
for i = 1, 120 do local a, d, b = from(), dir(50), r:NextNumber(0.3, 4); ask(`ball {i}`, function() return hit(workspace:Spherecast(a, b, d)) end) end
for i = 1, 120 do local a, d, s, t = from(), dir(50), V(r:NextNumber(0.5, 5), r:NextNumber(0.5, 5), r:NextNumber(0.5, 5)), turn(); ask(`block {i}`, function() return hit(workspace:Blockcast(C(a) * t, s, d, only)) end) end
for i = 1, 100 do local a, s, t = from(), V(r:NextNumber(1, 25), r:NextNumber(1, 25), r:NextNumber(1, 25)), turn(); ask(`in box {i}`, function() return names(workspace:GetPartBoundsInBox(C(a) * t, s)) end) end
for i = 1, 100 do local a, s = from(), r:NextNumber(1, 14); ask(`in ball {i}`, function() return names(workspace:GetPartBoundsInRadius(a, s)) end) end
end

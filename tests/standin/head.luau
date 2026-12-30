-- What every file of questions begins with that has no such lines of its own (`check.py`).
local function num(v) if v ~= v then return "nan" end; if math.abs(v) < 1e-6 then v = 0 end; return string.format("%.6g", v) end
local function X(v) return string.format("%.9g", v) end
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
local function ask(k: string, f: any)
	local r: any = nil
	local before = {}; for _, c in workspace:GetChildren() do before[c] = true end
	local me = coroutine.running(); local waits = false
	task.spawn(function() r = table.pack(pcall(f)); if waits then waits = false; task.spawn(me) end end)
	if not r then waits = true; local c = task.delay(4, function() if waits then waits = false; task.spawn(me) end end); coroutine.yield(); if r then pcall(task.cancel, c) end end
	-- What a question leaves behind, because it ended early, is not there for the next one.
	for _, c in workspace:GetChildren() do if not before[c] then c:Destroy() end end
	if not r then print(`{k} = STILL WAITS`) return end
	local t = {}
	for i = 2, r.n do t[i - 1] = show(r[i]) end
	-- What no log shows is written as its number.
	print((string.gsub(`{k} = {if r[1] then "" else "STOPS: "}{table.concat(t, " | ")}`, "[%c%z]", function(c) return `\\{string.byte(c)}` end)))
end
-- What a question made stays until the last answer: a tween doesn't hold what it moves, so without this it ended or not by chance.
local kept = {}
local function new(class: any, parent: any, name: any?): any local i = Instance.new(class); table.insert(kept, i); i.Name = name or class; i.Parent = parent; return i :: any end
local function part(at: any?, size: any?, parent: any?, name: any?): any local p = Instance.new("Part"); p.Anchored = true; p.Size = size or Vector3.new(4, 4, 4); if typeof(at) == "CFrame" then p.CFrame = at else p.Position = at or Vector3.new(0, 3000, 0) end; p.Name = name or "Part"; p.Parent = parent or workspace; return p :: any end
local function log(f: any, wait: any?) local l = {}; f(function(x: any) table.insert(l, show(x)) end); task.wait(wait or 0.2); return table.concat(l, ", ") end
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local RS = game:GetService("RunService"); local TS = game:GetService("TweenService"); local CS = game:GetService("CollectionService"); local Debris = game:GetService("Debris")

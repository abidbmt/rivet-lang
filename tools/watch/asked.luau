--!nocheck
-- What Roblox takes for each thing that a game asks of it, in millionths of a second, for `timed.py`. Asked of a real server:
--     python3 tools/roblox-run.py tools/watch/asked.luau | grep -P "\t[\d.]+$" > tools/watch/asked.tsv
-- A new name goes in here as `timed.luau` counts it. `=X` sets a value that is new, `==X` one that stands there already.

local clock = os.clock

-- A little of everything that games do, the same everywhere: how long it takes says how fast a machine is.
local function work()
	local sum, list, made = 0, {}, nil
	for k = 1, 20000 do
		local v = vector.create(k, k * 0.5, 1)
		sum += vector.magnitude(v * 2 - vector.one)
		list[k % 64 + 1] = { at = v, n = k }
		made = list[k % 7 + 1]
		sum += if made ~= nil then made.n + math.floor(made.at.x) else 1
	end
	for _ = 1, 40 do
		for _, one in list do
			sum += math.sin(one.n)
		end
		table.sort(list, function(a, b)
			return a.n < b.n
		end)
	end
	return sum
end

local best = math.huge
for _ = 1, 30 do
	local at = clock()
	work()
	best = math.min(best, clock() - at)
end
print(string.format("a piece of work\t%.3f", best * 1e6))

local MANY = 4000
local folder = Instance.new("Folder")
folder.Parent = workspace
-- The fastest of seven rounds, less what the round itself takes.
local function each(name: string, set, f)
	local took, empty = math.huge, math.huge
	for _ = 1, 7 do
		local at = clock()
		for k = 1, MANY do
			f(set[k % #set + 1], k)
		end
		took = math.min(took, clock() - at)
		at = clock()
		for k = 1, MANY do
			local _ = set[k % #set + 1], k
		end
		empty = math.min(empty, clock() - at)
		task.wait()
	end
	print(string.format("%s\t%.3f", name, (took - empty) / MANY * 1e6))
end
local function made(count: number, kind: string, parents)
	local out = {}
	for k = 1, count do
		out[k] = Instance.new(kind)
		out[k].Parent = parents[k % #parents + 1]
	end
	return out
end

local parts = made(400, "Part", { folder })
for k, part in parts do
	part.Anchored = true
	part.CFrame = CFrame.new(k * 5 % 300, 20, k * 5 // 300 * 5)
end
local few = table.move(parts, 1, 40, 1, {})
local bones, sounds, ends = made(400, "Bone", parts), made(40, "Sound", few), made(40, "Attachment", few)
local lamps, puffs, beams = made(40, "PointLight", few), made(40, "ParticleEmitter", few), made(40, "Beam", few)
local screen = made(1, "ScreenGui", { game:GetService("StarterGui") })
local labels = made(60, "TextLabel", screen)
local lines = made(60, "UIStroke", labels)
local color = made(1, "ColorCorrectionEffect", { game:GetService("Lighting") })
local faders = made(40, "AudioFader", few)
local camera = Instance.new("Camera")
local A = CFrame.new(1, 30, 1) * CFrame.Angles(0.1, 0.2, 0.3)
local B = CFrame.new(2, 31, 3)

-- Another value at each round of the set.
local function step(set, k: number, of: number): number
	return k // #set % of / of
end

each("=CFrame", parts, function(x, k) x.CFrame = CFrame.new(k % 200, 20 + k % 13, k % 77) end)
each("==CFrame", parts, function(x) x.CFrame = B end)
each("=Transform", bones, function(x, k) x.Transform = if step(bones, k, 2) == 0 then A else B end)
each("==Transform", bones, function(x) x.Transform = A end)
each("=WorldPosition", ends, function(x, k) x.WorldPosition = vector.create(k % 40, 3, k // 40) end)
each("=WorldCFrame", ends, function(x, k) x.WorldCFrame = CFrame.new(k % 40, 3, k // 40) end)
each("=Transparency", parts, function(x, k) x.Transparency = step(parts, k, 7) end)
each("==a value", parts, function(x) x.Transparency = 0.5 end)
each("=Color", parts, function(x, k) x.Color = Color3.new(step(parts, k, 7), 0, 0) end)
each("=Visible", labels, function(x, k) x.Visible = step(labels, k, 2) == 0 end)
each("=Position", labels, function(x, k) x.Position = UDim2.fromOffset(k // 60, 4) end)
each("=Rotation", labels, function(x, k) x.Rotation = k // 60 % 90 end)
each("=Size", labels, function(x, k) x.Size = UDim2.fromOffset(100 + k // 60 % 9, 40) end)
each("=BackgroundTransparency", labels, function(x, k) x.BackgroundTransparency = step(labels, k, 9) end)
each("=BackgroundColor3", labels, function(x, k) x.BackgroundColor3 = Color3.new(step(labels, k, 9), 0, 0) end)
each("=TextColor3", labels, function(x, k) x.TextColor3 = Color3.new(step(labels, k, 9), 0, 0) end)
each("=Text", labels, function(x, k) x.Text = if step(labels, k, 2) == 0 then "one of them" else "two of them" end)
each("==Text", labels, function(x) x.Text = "one of them" end)
each("=Thickness", lines, function(x, k) x.Thickness = 1 + step(lines, k, 9) end)
each("=Volume", sounds, function(x, k) x.Volume = step(sounds, k, 9) end)
each("=PlaybackSpeed", sounds, function(x, k) x.PlaybackSpeed = 1 + step(sounds, k, 9) end)
each("=Gain", faders, function(x, k) x.Volume = step(faders, k, 9) end)
each("=Brightness", lamps, function(x, k) x.Brightness = 1 + step(lamps, k, 9) end)
each("=Enabled", lamps, function(x, k) x.Enabled = step(lamps, k, 2) == 0 end)
each("=Rate", puffs, function(x, k) x.Rate = k // 40 % 9 end)
each("=Width0", beams, function(x, k) x.Width0 = 1 + step(beams, k, 9) end)
each("=Saturation", color, function(x, k) x.Saturation = k % 9 / 10 end)
each("=a value", color, function(x, k) x.Contrast = k % 9 / 10 end)
each("read", parts, function(x) local _ = x.Position end)
each(":FindFirstChild", parts, function(x) local _ = x:FindFirstChild("Sound") end)
each(":IsA", parts, function(x) local _ = x:IsA("BasePart") end)
each(":GetAttribute", parts, function(x) local _ = x:GetAttribute("a") end)
each(":SetAttribute", parts, function(x, k) x:SetAttribute("a", k) end)
each(":GetChildren", parts, function(x) local _ = x:GetChildren() end)
each(":PivotTo", parts, function(x, k) x:PivotTo(CFrame.new(k % 200, 20 + k % 13, k % 77)) end)
each(":WorldToViewportPoint", { camera }, function(x, k) local _ = x:WorldToViewportPoint(vector.create(k, 3, -20)) end)
each(":GetServerTimeNow", { workspace }, function(x) local _ = x:GetServerTimeNow() end)
local params = RaycastParams.new()
each(":Raycast", { workspace }, function(x, k)
	local _ = x:Raycast(vector.create(k % 200, 60, k % 77), vector.create(0, -80, 0), params)
end)
local nothing = function() end
each("task.spawn", parts, function() task.spawn(nothing) end)
each("task.defer", parts, function() task.defer(nothing) end)
local bell = Instance.new("BindableEvent")
bell.Event:Connect(nothing)
each(":Fire", { bell }, function(x) x:Fire(1) end)
each("signal:Connect", { bell }, function(x) x.Event:Connect(nothing):Disconnect() end)
each("Instance.new", parts, function() local _ = Instance.new("Part") end)

local places, bulk = {}, math.huge
for n = 1, 20 do
	for k = 1, #parts do
		places[k] = CFrame.new(k, 30 + n % 2, 3)
	end
	local at = clock()
	workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	bulk = math.min(bulk, clock() - at)
end
print(string.format("BulkMoveTo of a part\t%.3f", bulk / #parts * 1e6))

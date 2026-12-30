--!nocheck
-- Real Roblox at one moment (`tools/still.py`): the camera stands in one of the game's six views, the game stops, everything
-- is written into the output, and then there is time for a picture of the window. `eye`, `SECONDS`, `dump`, `views` and `row`
-- are put before it: which views, 1 being the player's own look, and how many moments of each, a twentieth of a second
-- apart, since a fault of what moves shows in no single one.
local Run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer

if not game:IsLoaded() then
	game.Loaded:Wait()
end
local Content = game:GetService("ContentProvider")
local waits, quiet = os.clock(), 0
while quiet < 2 and os.clock() - waits < 60 do
	quiet = if Content.RequestQueueSize == 0 then quiet + task.wait(0.25) else task.wait(0.25) * 0
end

local ask = game:GetService("ReplicatedStorage"):WaitForChild("StillStops")
local which = views[1]
local stopped = false
local at = nil
-- A view that follows somebody stays with the same one.
local found = {}
local world = setmetatable({}, {
	__index = function(_, name)
		return function(_, ...)
			return (workspace :: any)[name](workspace, ...)
		end
	end,
})
function world:FindFirstChild(name: string, deep: boolean?)
	if found[name] == nil or not found[name]:IsDescendantOf(workspace) then
		found[name] = workspace:FindFirstChild(name, deep)
	end
	return found[name]
end
-- View 0: beside somebody who runs, of all of them the one with the most others round him. A game can give him another body
-- on the way, so he is whoever stands nearest to where he was.
local followed: Vector3? = nil
local aside = Vector3.zero
local function hips(): { Vector3 }
	local all = {}
	for _, bone in workspace:QueryDescendants("Bone") do
		if bone.Parent:IsA("BasePart") and not (player.Character and bone:IsDescendantOf(player.Character)) then
			table.insert(all, bone.TransformedWorldCFrame.Position)
		end
	end
	return all
end
local function nearest(all: { Vector3 }, to: Vector3): Vector3?
	local best, far = nil, 4
	for _, at in all do
		if (at - to).Magnitude < far then
			best, far = at, (at - to).Magnitude
		end
	end
	return best
end
local function follows()
	local first = hips()
	local now, went = table.clone(first), {}
	for _ = 1, 5 do
		task.wait(0.1)
		local all = hips()
		for k, was in now do
			now[k] = nearest(all, was)
		end
	end
	local most = -1
	for k, at in now do
		went[k] = (at - first[k]) * Vector3.new(1, 0, 1)
		if went[k].Magnitude < 4 then
			continue
		end
		local near = 0
		for _, other in now do
			near += if (other - at).Magnitude < 25 then 1 else 0
		end
		-- The first place beside him from which nothing hides him.
		for _, from in { Vector3.new(7, 5, -6), Vector3.new(-7, 5, -6), Vector3.new(7, 5, 6), Vector3.new(-7, 5, 6) } do
			local beside = CFrame.lookAt(Vector3.zero, went[k]) * from
			if near > most and not workspace:Raycast(at + beside.Unit * 2, beside * 1.2) then
				most, followed, aside = near, at, beside
			end
		end
	end
end
local function hold()
	if not stopped and followed then
		followed = nearest(hips(), followed) or followed
		at = CFrame.lookAt(followed :: Vector3 + aside, followed :: Vector3 + Vector3.yAxis * 3)
	elseif not stopped and which > 0 then
		at = eye(world, CFrame, Vector3, SECONDS[which]) or at
	end
	if at then
		workspace.CurrentCamera.CFrame = at
		workspace.CurrentCamera.FieldOfView = 70
	end
end
Run:BindToRenderStep("Still", 10000, hold)
Run.PreRender:Connect(hold)

-- The game stops, on the server too, or goes on.
local function stop(now: boolean)
	workspace:SetAttribute("Stopped", now)
	ask:FireServer(now)
	stopped = now
	at = if now then at or workspace.CurrentCamera.CFrame else nil
	for _, one in workspace:GetDescendants() do
		if one:IsA("Animator") then
			for _, track in one:GetPlayingAnimationTracks() do
				track:AdjustSpeed(if now then 0 else 1)
			end
		end
	end
end

-- Clouds drift by a clock that nobody can read, smoke and what runs along a beam too, and what stands on a screen isn't the world. A game
-- may switch something on again later.
local function plain(one: Instance)
	if SCREENS and one:IsA("LayerCollector") then
		return
	end
	-- A wire hangs still.
	if one:IsA("Beam") and (one.Texture == "" or one.TextureSpeed == 0) then
		return
	end
	for _, class in { "Clouds", "ParticleEmitter", "Beam", "Trail", "LayerCollector", "Highlight", "Fire", "Smoke", "Sparkles" } do
		if one:IsA(class) then
			local thing = one :: any
			thing.Enabled = false
			thing:GetPropertyChangedSignal("Enabled"):Connect(function()
				if thing.Enabled then
					thing.Enabled = false
				end
			end)
		end
	end
end
for _, all in { workspace, player:WaitForChild("PlayerGui") } do
	for _, one in all:GetDescendants() do
		plain(one)
	end
	all.DescendantAdded:Connect(plain)
end
game:GetService("GuiService").TouchControlsEnabled = false
pcall(function()
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
end)
while which == 0 and followed == nil do
	follows()
end
-- The game lays its grass and its pictures for whoever stands there.
task.wait(if which == 0 then 2 else 10)

-- Each line is told once, by the next number, and a moment is told by the numbers of its lines.
local numbers, count, told, kept = {}, 0, 0, {}
local function tell(line: string)
	print("STILL " .. line)
	table.insert(kept, `STILL {line}\n`)
	told += 1
	if told % 60 == 0 then
		task.wait()
	end
end
-- In the app the server keeps it, a piece at a time.
local function keep()
	local all = table.concat(kept)
	kept = {}
	for at = 1, if KEEP then #all else 0, 40000 do
		ask:FireServer(string.sub(all, at, at + 39999))
		task.wait()
	end
	if KEEP then
		ask:FireServer("")
	end
end
local function written()
	local out = {}
	dump(function(line)
		table.insert(out, line)
	end)
	return out
end
local function run_of(from: number, to: number): string
	return if from == to then `{from}` else `{from}-{to}`
end

for n = 1, row * #views do
	if views[(n - 1) // row + 1] ~= which then
		which = views[(n - 1) // row + 1]
		task.wait(10)
	end
	if (n - 1) % row == 0 then
		tell(`VIEW {which}`)
	end
	stop(true)
	task.wait(if (n - 1) % row == 0 then 3 else 0.25)
	local before, runs = written(), {}
	local from, to = -1, -1
	for _, line in before do
		local number = numbers[line]
		if number == nil then
			count += 1
			number = count
			numbers[line] = number
			tell("+ " .. line)
		end
		if number == to + 1 then
			to = number
		else
			table.insert(runs, run_of(from, to))
			from, to = number, number
		end
	end
	table.insert(runs, run_of(from, to))
	for i = 2, #runs, 100 do
		tell(`N {n} {table.concat(runs, " ", i, math.min(i + 99, #runs))}`)
	end
	tell(`PICTURE NOW {n}`)
	-- Whoever takes it says so with the attribute `Taken`.
	local since = os.clock()
	while (workspace:GetAttribute("Taken") or 0) < n and os.clock() - since < 20 do
		task.wait()
	end
	-- Nothing moved while the picture was taken, or it isn't the moment that stands above.
	local after, moved, first = written(), 0, nil
	for i, line in before do
		if after[i] ~= line then
			moved += 1
			first = first or `{line} -> {after[i]}`
		end
	end
	tell(`OVER {n}, lines that changed: {moved}`)
	if first then
		tell(`FIRST {first}`)
	end
	stop(false)
	task.wait(0.05)
	if n % row == 0 then
		keep()
	end
end
print("STILL ALL OVER")

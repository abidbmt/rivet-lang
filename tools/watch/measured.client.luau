-- Turns a game's own camera to its six views in the real Roblox app, and writes on the screen how long a frame took
-- in each (`tools/app.py`). Nobody presses a key. `eye`, `GAME`, `NUMBER`, `ALL`, `SECONDS` and `MORE` are put before it.
-- Between the views and the overload the game plays itself: `plays/play.rivet` and the game's own file beside it.
local Players, Run, Stats = game:GetService("Players"), game:GetService("RunService"), game:GetService("Stats")
local Replicated = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local said = Replicated:WaitForChild("Measured") :: RemoteFunction

local screen = Instance.new("ScreenGui")
screen.Name, screen.DisplayOrder, screen.IgnoreGuiInset, screen.ResetOnSpawn = "Measured", 2147483647, true, false
screen.ScreenInsets = Enum.ScreenInsets.None
local line = Instance.new("TextLabel")
line.AnchorPoint, line.Position, line.Size = Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.new(1, 0, 0, 30)
line.BackgroundColor3, line.TextColor3, line.BorderSizePixel = Color3.new(0, 0, 0), Color3.new(1, 1, 1), 0
line.FontFace, line.TextSize = Font.fromEnum(Enum.Font.RobotoMono), 20
line.TextXAlignment, line.Text = Enum.TextXAlignment.Left, "  loading"
line.Parent = screen
screen.Parent = player:WaitForChild("PlayerGui")

local function show(words: string)
	line.Text = `  {NUMBER} of {ALL}  {GAME}  {words}`
end

-- This server may be an older version's, whose game was measured already.
local again = said:InvokeServer("begin")
if again then
	show("was measured already. Close the app and open it again in half a minute.")
	return
end

-- The seconds of the six pictures count from when everything is loaded, at most a minute later.
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local Content = game:GetService("ContentProvider")
local waits, quiet = os.clock(), 0
while quiet < 2 and os.clock() - waits < 60 do
	show(`loading, {Content.RequestQueueSize} files left`)
	quiet = if Content.RequestQueueSize == 0 then quiet + task.wait(0.25) else task.wait(0.25) * 0
end
local loaded = os.clock() - waits
local zero = time()

-- A view that goes with a thing is worked out again each time: a game moves its things while it draws, and a camera that
-- was worked out before that lags a frame behind them (the owner saw the F-16 stutter on 29 December 2026).
local want, stays, plays_now, camera, watch = nil, nil, false, nil, nil
local function look()
	-- The game's own picture comes a little sooner here, so that all of it lasts under a minute.
	return if plays_now then nil else stays or eye(workspace, CFrame, Vector3, time() - zero + SECONDS[1] - 6) or nil
end
local function hold()
	want = look()
	if want and camera then
		if camera.CFrame ~= want then
			camera.CFrame = want
		end
		if camera.FieldOfView ~= 70 then
			camera.FieldOfView = 70
		end
	end
end
Run:BindToRenderStep("Measured", 10000, function()
	if workspace.CurrentCamera ~= camera then
		camera = workspace.CurrentCamera
		if watch then
			watch:Disconnect()
		end
		watch = camera and camera.Changed:Connect(hold)
	end
	hold()
end)
Run.PreRender:Connect(hold)

local function number(name: string): number
	local ok, value = pcall(function()
		return (Stats :: any)[name]
	end)
	return if ok and typeof(value) == "number" then value else -1
end

-- What Roblox itself counts: the mean of each over a view's two seconds. Times are given in ms, the rest as they are.
local TIMES = { "HeartbeatTime", "PhysicsStepTime" }
local COUNTS = { "SceneDrawcallCount", "SceneTriangleCount", "ShadowsDrawcallCount", "ShadowsTriangleCount", "UI2DDrawcallCount",
	"InstanceCount", "PrimitivesCount", "MovingPrimitivesCount", "ContactsCount", "DataReceiveKbps", "DataSendKbps", "PhysicsReceiveKbps", "PhysicsSendKbps" }

-- Right after a frame was drawn: how many were, in how many the camera stood where it should, and how far off it was at most.
local drawn, held, slip = 0, 0, 0
Run.PreAnimation:Connect(function()
	local should = look()
	local off = if should and camera then (camera.CFrame.Position - should.Position).Magnitude else 0
	drawn, held, slip = drawn + 1, held + (if off < 0.05 then 1 else 0), math.max(slip, off)
end)

local size, sizes = nil, 0 -- how large the picture is, and how many sizes it had while it was measured

-- What the frames took on this side, for as long as `goes` says so.
local function measure(goes: (number) -> boolean)
	Run.PreRender:Wait()
	local frames, cpu, gpu, more = {}, 0, 0, {}
	-- Each frame by itself, in hundredths of a ms, and where the eye is and looks in every tenth one.
	local each, eyes = { ms = {}, cpu = {}, gpu = {}, draws = {}, threes = {} }, {}
	local over_60, over_30, longest, longest_at, began = 0, 0, 0, 0, time()
	drawn, held, slip = 0, 0, 0
	while goes(#frames) do
		local passed = Run.PreRender:Wait()
		table.insert(frames, passed)
		over_60 += if passed > 1 / 60 then 1 else 0
		over_30 += if passed > 1 / 30 then 1 else 0
		if passed > longest then
			longest, longest_at = passed, time() - began
		end
		local processor, card = number("RenderCPUFrameTime"), number("RenderGPUFrameTime")
		cpu += processor
		gpu += card
		table.insert(each.ms, math.round(passed * 100000))
		table.insert(each.cpu, math.round(processor * 100000))
		table.insert(each.gpu, math.round(card * 100000))
		table.insert(each.draws, math.round(number("SceneDrawcallCount")))
		table.insert(each.threes, math.round(number("SceneTriangleCount")))
		if #frames % 10 == 1 and camera then
			local at, to = camera.CFrame.Position, camera.CFrame.LookVector
			table.insert(eyes, string.format("%.2f %.2f %.2f %.4f %.4f %.4f %.1f", at.X, at.Y, at.Z, to.X, to.Y, to.Z, camera.FieldOfView))
		end
		for _, name in TIMES do
			more[name] = (more[name] or 0) + number(name) * 1000
		end
		for _, name in COUNTS do
			more[name] = (more[name] or 0) + number(name)
		end
		if camera and camera.ViewportSize ~= size then
			size, sizes = camera.ViewportSize, sizes + 1
		end
	end
	table.sort(frames)
	local sum = 0
	for _, passed in frames do
		sum += passed
	end
	local n = math.max(#frames, 1)
	frames[1] = frames[1] or 0
	for name, all in more do
		more[name] = all / n
	end
	return {
		frames = n, mean = sum / n * 1000, late = frames[math.ceil(n * 0.95)] * 1000, worst = frames[n] * 1000,
		cpu = cpu / n * 1000, gpu = gpu / n * 1000, held = held / math.max(drawn, 1), slip = slip,
		over_60 = over_60, over_30 = over_30, worst_at = longest_at, seconds = time() - began,
		each = each, eyes = eyes,
		draws = more.SceneDrawcallCount, threes = more.SceneTriangleCount, more = more, memory = Stats:GetTotalMemoryUsageMb(),
	} :: any
end

local rows = {}
for k, second in SECONDS do
	-- Two seconds of each view are measured, and then the picture's time comes: taking one stops the game for up to 0.4 s
	-- (measured in Studio on 29 December 2026). The words on the screen don't change while it measures.
	local due = zero + second - SECONDS[1] + 6
	while time() < due - 1.6 do
		show(string.format("view %d of %d in %.0f s", k, #SECONDS, due - time()))
		task.wait(0.25)
	end
	show(string.format("view %d of %d  measuring", k, #SECONDS))
	task.spawn(said.InvokeServer, said, "view", k)
	local row = measure(function()
		return time() < due + 0.4
	end)
	row.view = k
	table.insert(rows, row)
	task.spawn(said.InvokeServer, said, "over", k)
	show(string.format("view %d of %d  PICTURE NOW", k, #SECONDS))
	task.wait(2)
end

local sixth: CFrame = want or workspace.CurrentCamera.CFrame

-- The game plays itself. Each part of it goes by a name, and a part that doesn't end is given up.
local plays = {}
if PLAYS then
	plays_now = true
	workspace:SetAttribute("Doing", nil)
	workspace:SetAttribute("Play", true)
	local until_, was = time() + 75, nil
	while workspace:GetAttribute("Play") ~= "over" and time() < until_ do
		local what = workspace:GetAttribute("Doing")
		if what == nil or what == was then
			Run.PreRender:Wait()
			continue
		end
		was = what
		show(`plays: {what}`)
		task.spawn(said.InvokeServer, said, "view", `plays: {what}`)
		local row = measure(function()
			return workspace:GetAttribute("Doing") == what and workspace:GetAttribute("Play") ~= "over" and time() < until_
		end)
		task.spawn(said.InvokeServer, said, "over", `plays: {what}`)
		row.what, row.more = what, nil
		table.insert(plays, row)
	end
	plays_now = false
end

-- Far more of a thing than the game has, in steps, until a frame takes a tenth of a second.
local loads = {}
if MORE then
	local from = sixth
	stays = from
	local at = from * CFrame.new(0, 0, -60)
	local mine = Instance.new("Folder")
	mine.Name, mine.Parent = "More", workspace

	-- What the game has most of, five meshes of it: trees and grass in the open, stones and walls elsewhere.
	local kinds: { [string]: { part: MeshPart, count: number } } = {}
	for _, one in workspace:GetDescendants() do
		if one:IsA("MeshPart") and one.Transparency < 1 and one.Size.Magnitude > 3 and one.Size.Magnitude < 200 then
			local kind = kinds[one.MeshId]
			if kind then
				kind.count += 1
			else
				kinds[one.MeshId] = { part = one, count = 1 }
			end
		end
	end
	local most = {}
	for _, kind in kinds do
		table.insert(most, kind)
	end
	table.sort(most, function(a, b)
		return if a.count == b.count then a.part.MeshId < b.part.MeshId else a.count > b.count
	end)
	local sounds = {}
	for _, one in game:GetDescendants() do
		if one:IsA("Sound") and one.TimeLength > 0 and not table.find(sounds, one.SoundId) then
			table.insert(sounds, one.SoundId)
		end
	end
	table.sort(sounds)

	local chance = Random.new(1)
	local function near(wide: number): Vector3
		return at.Position + Vector3.new(chance:NextNumber(-wide, wide), chance:NextNumber(-4, 12), chance:NextNumber(-wide, wide))
	end
	local put: { [string]: (number) -> () } = {
		meshes = function(count)
			for i = 1, if #most == 0 then 0 else count do
				local one = most[(i - 1) % math.min(5, #most) + 1].part:Clone()
				one:ClearAllChildren()
				one.Anchored, one.CanCollide, one.CanQuery, one.CanTouch = true, false, false, false
				one.CFrame = one.CFrame.Rotation + near(150)
				one.Parent = mine
			end
		end,
		sounds = function(count)
			for i = 1, if #sounds == 0 then 0 else count do
				local from = Instance.new("Attachment")
				from.Position = near(60)
				from.Parent = workspace.Terrain
				from:SetAttribute("More", true)
				local one = Instance.new("Sound")
				one.SoundId, one.Looped, one.Volume = sounds[(i - 1) % #sounds + 1], true, 0.05
				one.Parent = from
				one:Play()
			end
		end,
		lights = function(count)
			for _ = 1, count do
				local lamp = Instance.new("Part")
				lamp.Size, lamp.Anchored, lamp.CanCollide, lamp.CastShadow = Vector3.one, true, false, false
				lamp.Position = near(50)
				local light = Instance.new("PointLight")
				light.Range, light.Shadows, light.Parent = 30, true, lamp
				lamp.Parent = mine
			end
		end,
		smoke = function(count)
			for _ = 1, count do
				local from = Instance.new("Attachment")
				from.Position = near(50)
				from.Parent = workspace.Terrain
				from:SetAttribute("More", true)
				local cloud = Instance.new("ParticleEmitter")
				cloud.Rate, cloud.Lifetime, cloud.Size = 40, NumberRange.new(3), NumberSequence.new(6)
				cloud.Transparency, cloud.Parent = NumberSequence.new(0.7), from
				cloud:Emit(100)
			end
		end,
	}
	local function clear()
		mine:ClearAllChildren()
		for _, one in workspace.Terrain:GetChildren() do
			if one:GetAttribute("More") then
				one:Destroy()
			end
		end
	end

	for _, load in MORE do
		for _, count in load.counts do
			show(`overloaded: {count} {load.what}`)
			local here = put[load.what]
			if here then
				here(count)
			else
				said:InvokeServer("more", { what = load.what, count = count, at = at })
			end
			-- Crates cost the most while they fall on each other, so all of that is measured.
			task.wait(if load.what == "crates" then 0.5 else 2.5)
			task.spawn(said.InvokeServer, said, "view", `{load.what} {count}`)
			local began = time()
			local least = if load.what == "crates" then 6 else 2.5
			local row = measure(function(frames)
				local passed = time() - began
				return passed < least or frames < 100 and passed < 8
			end)
			task.spawn(said.InvokeServer, said, "over", `{load.what} {count}`)
			row.what, row.count, row.more = load.what, count, nil
			table.insert(loads, row)
			if here then
				clear()
			end
			if row.mean > 100 then
				break
			end
		end
		said:InvokeServer("more", { what = "nothing", count = 0, at = at })
		task.wait(1.5)
	end
end

-- Two runs are compared only when these are the same. A game's script can't read the frame limit and the volume:
-- they stand in Roblox's settings file.
local set = {}
local mine = UserSettings():GetService("UserGameSettings")
for _, name in { "SavedQualityLevel", "MouseSensitivity", "ControlMode", "ComputerMovementMode", "ComputerCameraMovementMode" } do
	pcall(function()
		set[name] = tostring((mine :: any)[name])
	end)
end
pcall(function()
	set.FullScreen = tostring(mine:InFullScreen())
end)
local Guis = game:GetService("GuiService")
for _, name in { "ReducedMotionEnabled", "PreferredTransparency", "PreferredTextSize" } do
	pcall(function()
		set[name] = tostring((Guis :: any)[name])
	end)
end
local quality = set.SavedQualityLevel or "?"
local tags = {}
for _, tag in Enum.DeveloperMemoryTag:GetEnumItems() do
	tags[tag.Name] = math.round(Stats:GetMemoryUsageMbForTag(tag) * 10) / 10
end
local seen = workspace.CurrentCamera.ViewportSize
local missed = workspace:GetAttribute("Missed")
-- The frames go out in lines of a hundred, for whoever asks the running game: its log cuts a line after a thousand letters.
-- In the app they come from what the server writes down.
local Http = game:GetService("HttpService")
local frames = {}
for _, list in { rows, plays, loads } do
	for _, r in list do
		local what = if r.view then `view {r.view}` elseif r.count then `{r.count} {r.what}` else r.what
		for from = 1, #r.each.ms, 100 do
			local some: { [string]: any } = { what = what, from = from }
			for name, values in r.each do
				some[name] = table.move(values, from, math.min(from + 99, #values), 1, {})
			end
			some.eyes = table.move(r.eyes, (from + 9) // 10, math.min((from + 9) // 10 + 9, #r.eyes), 1, {})
			table.insert(frames, Http:JSONEncode(some))
		end
	end
end
local all = { game = GAME, rows = rows, plays = plays, missed = missed, loads = loads, quality = quality, wide = seen.X, high = seen.Y, sizes = sizes, loaded = loaded, version = version(), set = set, tags = tags,
	studio = Run:IsStudio(), place = tostring(workspace:GetAttribute("Version")) }
local kept, theirs = said:InvokeServer("end", all)
all.server = theirs
-- The whole of it, for whoever reads the output: a line each.
print("MEASURED " .. Http:JSONEncode({ game = GAME, place = all.place, version = all.version, wide = seen.X, high = seen.Y, sizes = sizes, loaded = loaded, set = set, tags = tags, server = theirs }))
for _, r in rows do
	r.each, r.eyes = nil, nil
	print("MEASURED VIEW " .. Http:JSONEncode(r))
end
for _, r in plays do
	r.each, r.eyes = nil, nil
	print("MEASURED PLAY " .. Http:JSONEncode(r))
end
if missed ~= nil then
	print("MEASURED MISSED " .. Http:JSONEncode({ what = missed }))
end
for _, r in loads do
	r.each, r.eyes = nil, nil
	print("MEASURED LOAD " .. Http:JSONEncode(r))
end
for _, some in frames do
	print("MEASURED FRAMES " .. some)
end

local table_ = Instance.new("TextLabel")
table_.Size, table_.BackgroundColor3, table_.TextColor3 = UDim2.fromScale(1, 1), Color3.new(0, 0, 0), Color3.new(1, 1, 1)
table_.FontFace, table_.TextSize = line.FontFace, 22
table_.TextXAlignment, table_.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Center
local text = {
	`   {NUMBER} of {ALL}  {all.place}  Roblox {all.version}  {seen.X} x {seen.Y}  {quality}  loaded in {math.round(loaded)} s`, "",
	"   view   frames   mean ms   95%   worst    cpu    gpu   draws   triangles   memory MB   camera held",
}
for _, r in rows do
	table.insert(text, string.format("   %4d   %6d   %7.2f  %5.1f  %6.1f  %5.2f  %5.2f   %5d   %9d   %9.0f   %10.0f%%",
		r.view, r.frames, r.mean, r.late, r.worst, r.cpu, r.gpu, r.draws, r.threes, r.memory, r.held * 100))
end
for _, r in plays do
	table.insert(text, string.format("   %-34s %6.2f ms  95%% %6.1f  worst %7.1f   over 16.7 ms: %d of %d", r.what, r.mean, r.late, r.worst, r.over_60, r.frames))
end
for _, r in loads do
	table.insert(text, string.format("   %-22s %6.2f ms  95%% %6.1f  worst %7.1f", `{r.count} {r.what}`, r.mean, r.late, r.worst))
end
table.insert(text, "")
table.insert(text, if kept then "   DONE, and written down." else "   DONE, but not written down: this picture is needed.")
table.insert(text, if NUMBER < ALL then "   The next game comes by itself, or after opening the app again in half a minute." else "   That was the last. Close the app.")
table_.Text = table.concat(text, "\n")
table_.Parent = screen
line.Visible = false

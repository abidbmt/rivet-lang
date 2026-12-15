--!form board
-- The clocks a round shows, timed for one form: `rivet_form` holds its functions and
-- `rivet_form_name` its name. A board of 20 climbers, each with a stopwatch to a tenth of a
-- second, under the round's count down, all on the clock the server and every client share, set
-- again every frame. Off Roblox a frame is the stand-in's `__frame`, which fires Heartbeat, and the
-- time is the whole frame's; a Luau execution task can't fire a frame, so this job runs off Roblox
-- only.
local form, name = rivet_form, rivet_form_name
local CLIMBERS, FRAMES, RUNS = 20, 3000, 5

local holder = Instance.new("ScreenGui")
holder.Parent = game:GetService("StarterGui")
local root = form.board(holder, CLIMBERS)
__frame()

local function middle(times: { number }): number
	table.sort(times)
	return times[(#times + 1) // 2]
end

local times = {}

for _ = 1, RUNS do
	local started = os.clock()

	for _ = 1, FRAMES do
		__frame()
	end

	table.insert(times, (os.clock() - started) / FRAMES)
end

local texts = {}

for _, d in root:GetChildren() do
	if d:IsA("TextLabel") then
		table.insert(texts, d.Text)
	end
end

table.sort(texts)
print(`{string.format("%.3f", middle(times) * 1e6)} us a frame, {name}: {table.concat(texts, ", ")}`)

-- Written by `rivet place --sliders`: hands the match each number turned on
-- the panel, on the server and on every player's screen, and prints it. A
-- printed line stands in Studio's log, where `python3 tools/here.py` finds it
-- (framework/here.rivet says how one is made). In Studio alone.

if not game:GetService("RunService"):IsStudio() then
	return
end

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

-- The game, its code's name, and each number's name, file and value.
local SAID = HttpService:JSONDecode(RIVET_SAID)

local began = os.clock()
local ours: { number } = SAID.values
local yours = table.clone(ours)
local playing = "ours"
local seq = 1
local lines = 0

-- What was last printed of each number.
local told = table.clone(ours)

local function text(value: number): string
	return string.format("%.10g", value)
end

local function say(what: string)
	lines += 1
	-- A place without a version of its own is known by its code.
	local version = workspace:GetAttribute("Version") or `code-{SAID.code}`
	print(
		`RIVET-HERE {os.time()}-number{lines} number 0/0 game={SAID.game} version={version} {what} at={string.format(
			"%.1f",
			os.clock() - began
		)}`
	)
end

local event = Instance.new("RemoteEvent")
event.Name = "RivetSliders"

-- What every panel shows; the list of numbers is in each client's script.
local function state(): string
	local played = if playing == "ours" then ours else yours
	local other = if playing == "ours" then yours else ours
	local values, apart = {}, {}
	for n, value in played do
		values[n] = string.format("%.17g", value)
		if other[n] ~= value then
			apart[tostring(n)] = other[n]
		end
	end
	return HttpService:JSONEncode({
		seq = seq,
		code = SAID.code,
		playing = playing,
		values = table.concat(values, " "),
		other = if next(apart) then apart else nil,
	})
end

-- The game's own script takes the numbers from here, says from which step
-- they hold, and tells every client (compiler/src/runtime.rs, `numbers`).
local function put()
	seq += 1
	local values = {}
	for n, value in if playing == "ours" then ours else yours do
		values[n] = string.format("%.17g", value)
	end
	local asked: any = ServerStorage:WaitForChild("RivetNumbersAsk")
	asked.Value = `{SAID.code}\n{table.concat(values, " ")}`
	event:FireAllClients(state())
end

event.OnServerEvent:Connect(function(player: Player, path: any, body: any)
	if path == "hello" then
		event:FireClient(player, state())
	elseif path == "/number" and type(body) == "table" then
		local n, value = body.n, body.value
		if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge or not ours[n] then
			return
		end
		-- Ours stay as they are: whoever turns one plays theirs.
		playing = "yours"
		yours[n] = value
		put()
		if body.done and value ~= told[n] then
			say(`file={SAID.files[n]} name={SAID.names[n]} from={text(told[n])} to={text(value)} ours={text(ours[n])}`)
			told[n] = value
		end
	elseif path == "/compare" then
		playing = if playing == "ours" then "yours" else "ours"
		put()
		say(`plays={playing}`)
	end
end)
event.Parent = ReplicatedStorage

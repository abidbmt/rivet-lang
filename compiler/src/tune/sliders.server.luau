-- Written by `rivet place --sliders`: hands the match each number turned on
-- the panel, on the server and on every player's screen. A number is only
-- tried until Keep is pressed, and everything goes back. Nothing is written
-- anywhere before Send is: then each number that isn't the game's is printed.
-- A printed line stands in Studio's log, where `python3 tools/here.py` finds
-- it (framework/here.rivet says how one is made). In Studio alone.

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
-- What is tried, what Keep kept of it, and both as they were before Back.
local yours = table.clone(ours)
local kept = table.clone(ours)
local before: { yours: { number }, kept: { number } }? = nil
local playing = "ours"
local seq = 1
local lines, sends = 0, 0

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

-- How many numbers two sets have apart.
local function apart_from(one: { number }, other: { number }): number
	local count = 0
	for n, value in one do
		if other[n] ~= value then
			count += 1
		end
	end
	return count
end

-- Back goes one step at a time, to what is kept and then to the game's own.
-- There it has no further to go, and takes itself back.
local function undoes(): boolean
	return before ~= nil and apart_from(yours, ours) == 0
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
		tried = apart_from(yours, kept),
		kept = apart_from(kept, ours),
		turned = apart_from(yours, ours),
		undo = undoes(),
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
		before = nil
		put()
	elseif path == "/compare" then
		playing = if playing == "ours" then "yours" else "ours"
		put()
	elseif path == "/keep" then
		kept = table.clone(yours)
		before = nil
		playing = "yours"
		put()
	elseif path == "/back" then
		if before and undoes() then
			yours, kept, before = before.yours, before.kept, nil
		else
			before = before or { yours = yours, kept = kept }
			if apart_from(yours, kept) == 0 then
				kept = table.clone(ours)
			end
			yours = table.clone(kept)
		end
		playing = "yours"
		put()
	elseif path == "/send" then
		-- Which press it was: a later one says it all again, and counts.
		sends += 1
		for n, value in yours do
			if value ~= ours[n] then
				say(`sent={sends} file={SAID.files[n]} name={SAID.names[n]} to={text(value)} ours={text(ours[n])}`)
			end
		end
	end
end)
event.Parent = ReplicatedStorage

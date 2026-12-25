-- `rivet test --roblox` on a running server (`servers.rs`, `tests.rs`): this
-- Script runs the tests one after another, each as a copy of the Script
-- `RivetTest` it holds, with the game's packages and what it keeps of its
-- place inside. Destroying a Script stops every thread and connection it
-- made, so nothing of one test runs on in the next. The world is put back
-- after each test as it was before the first. What can't be put back ends
-- this server's part: Rivet starts another for the tests left.
--
-- Rivet reads how far it is from this Script's children, with tasks of their
-- own, so a task's 300 seconds never end a test, and the results that are in
-- are safe when the server dies. A task can't call into a Script, but reads
-- and sets what is in the place.
local PICKS = string.split("RIVET_PICKS", " ")
local CAREFUL = RIVET_CAREFUL
local PROPERTIES = RIVET_PROPERTIES
-- The most a test's printed lines may hold, from the last back: a
-- StringValue holds 200,000 characters.
local MOST = 190000
local began = os.clock()
-- The task that put this here ends first: a test that never waits would stop
-- it with itself.
task.wait()

-- Each result by its number, from 1; how it ended, once it has; and in the
-- attribute `have`, how many of the results Rivet has.
local results = 0
local running_since = os.clock()
local over = Instance.new("StringValue")
over.Name = "Over"
over.Parent = script
script:SetAttribute("have", 0)
script:SetAttribute("results", 0)
local picks = Instance.new("StringValue")
picks.Name = "Picks"
picks.Value = "RIVET_PICKS"
picks.Parent = script
script:SetAttribute("last", RIVET_LAST)
script:SetAttribute("idle", false)

-- Whether the test asked the data stores for more than the server may. A save
-- asked for again within six seconds of the last waits in the same queue with
-- the same words, on any server: then there is some left to ask for.
local DataStoreService = game:GetService("DataStoreService")
local STORE_ASKS = { Enum.DataStoreRequestType.GetAsync, Enum.DataStoreRequestType.UpdateAsync }
local asked_too_much = false
local function note_stores(message: string)
	if string.find(message, "ServerThrottled", 1, true) then
		asked_too_much = true
	elseif string.find(message, "DataStore request was added to queue", 1, true) then
		for _, t in STORE_ASKS do
			local ok, n = pcall(DataStoreService.GetRequestBudgetForRequestType, DataStoreService, t)
			asked_too_much = asked_too_much or not ok or n < 1
		end
	end
end

local said = {} :: { string }
local errors = {} :: { string }
game:GetService("LogService").MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageError then
		-- A stop is the test's failure, which the test says once; the stack
		-- under it is left as where it stopped, as Luau writes a line.
		local what = string.split(message, "\n")[1]
		local at, line = string.match(message, "Script '([^']+)', Line (%d+)")
		if at ~= nil and string.find(what, `{at}:{line}`, 1, true) == nil then
			what = `{at}:{line}: {what}`
		end
		table.insert(errors, what)
		return
	elseif kind == Enum.MessageType.MessageWarning then
		note_stores(message)
		message = "[warning] " .. message
	end
	table.insert(said, message)
end)

local function heard_result(): boolean
	for i = #said, 1, -1 do
		if string.sub(said[i], 1, 10) == "--rivet--\n" then
			return true
		end
	end
	return false
end

local function finish(pick: number, result: string)
	local text = table.concat(said, "\n")
	table.clear(said)
	table.clear(errors)
	if #text > MOST then
		text = "(the first lines are left out)\n" .. string.sub(text, -MOST)
	end
	text = `{pick} {string.format("%.1f", os.clock() - running_since)}\n{text}\n{result}`
	if utf8.len(text) == nil then
		text = string.gsub(text, "[\128-\255]", "?")
	end
	results += 1
	local value = Instance.new("StringValue")
	value.Name = tostring(results)
	value.Value = text
	value.Parent = script
	script:SetAttribute("results", results)
end

-- What the server says of itself is said here at once: a printed line can
-- take some frames to be heard while the server starts.
local function print(line: string)
	table.insert(said, line)
end
print("--rivet-roblox-- " .. version())
-- The task that put this here read the place's switches, which a Script can't.
print(script:WaitForChild("Switches").Value)
-- RIVET_ASSETS
-- The place's own Scripts started with the server, and stop here: a test
-- meets the game under test alone.
for _, name in { "Workspace", "ServerScriptService", "ServerStorage", "ReplicatedStorage" } do
	for _, s in game:GetService(name):GetDescendants() do
		if s.ClassName == "Script" and s ~= script and not s:IsDescendantOf(script) and s.Enabled then
			print("--rivet-place-script-- " .. s:GetFullName())
			s:Destroy()
		end
	end
end
finish(0, "")

-- The world as saved. What can be copied is copied whole; what Roblox won't
-- copy or let go stays, with its properties and what is in it looked after
-- the same way.
local PhysicsService = game:GetService("PhysicsService")
local CollectionService = game:GetService("CollectionService")
local STAY = {
	Terrain = true,
	Camera = true,
	StarterPlayerScripts = true,
	StarterCharacterScripts = true,
}
local WHERE = {
	"Workspace",
	"Lighting",
	"MaterialService",
	"ReplicatedFirst",
	"ReplicatedStorage",
	"ServerScriptService",
	"ServerStorage",
	"SoundService",
	"StarterGui",
	"StarterPack",
	"StarterPlayer",
	"Teams",
	"TextChatService",
	"LocalizationService",
}
type Saved = {
	at: Instance,
	props: { [string]: { any } },
	attributes: { [string]: any },
	tags: { string },
	copies: { Instance },
	stays: { [Instance]: Saved },
}

local function save(at: Instance): Saved
	local saved: Saved = {
		at = at,
		props = {},
		attributes = at:GetAttributes(),
		tags = CollectionService:GetTags(at),
		copies = {},
		stays = {},
	}
	for _, p in PROPERTIES[at.ClassName] or {} do
		local read, v = pcall(function()
			return (at :: any)[p]
		end)
		if read then
			saved.props[p] = { v }
		end
	end
	for _, k in at:GetChildren() do
		if k == script then
			continue
		end
		local copied, copy = false, nil :: Instance?
		if not STAY[k.ClassName] and at.ClassName ~= "TextChatService" and k.Archivable then
			copied, copy = pcall(k.Clone, k)
		end
		if copied and copy ~= nil then
			table.insert(saved.copies, copy)
		else
			saved.stays[k] = save(k)
		end
	end
	return saved
end

-- Puts it back, and gives what could not be.
local function put_back(saved: Saved): string?
	local at = saved.at
	local wrong: string? = nil
	for _, k in at:GetChildren() do
		if saved.stays[k] == nil and k ~= script then
			pcall(k.Destroy, k)
			if k.Parent ~= nil then
				wrong = `{k:GetFullName()} can't be taken away`
			end
		end
	end
	for k, inside in saved.stays do
		if k.Parent ~= at and not pcall(function()
			k.Parent = at
		end) then
			wrong = `{at:GetFullName()} lost its {k.Name}`
		else
			wrong = put_back(inside) or wrong
		end
	end
	for _, copy in saved.copies do
		copy:Clone().Parent = at
	end
	for p, v in saved.props do
		local put = pcall(function()
			if (at :: any)[p] ~= v[1] then
				(at :: any)[p] = v[1]
			end
		end)
		if not put then
			wrong = `{at:GetFullName()}'s {p} can't be set back`
		end
	end
	-- Only what changed is set: Roblox keeps attributes of its own here,
	-- which no script may set.
	local now = at:GetAttributes()
	for name in now do
		if saved.attributes[name] == nil then
			at:SetAttribute(name, nil)
		end
	end
	for name, v in saved.attributes do
		if now[name] ~= v then
			at:SetAttribute(name, v)
		end
	end
	for _, tag in CollectionService:GetTags(at) do
		if table.find(saved.tags, tag) == nil then
			CollectionService:RemoveTag(at, tag)
		end
	end
	for _, tag in saved.tags do
		CollectionService:AddTag(at, tag)
	end
	return wrong
end

local world = {} :: { Saved }
for name in PROPERTIES do
	if table.find(WHERE, name) == nil then
		table.insert(WHERE, name)
	end
end
for _, name in WHERE do
	local found, service = pcall(game.FindService, game, name)
	if found and service ~= nil then
		table.insert(world, save(service))
	end
end
local Terrain = workspace.Terrain
local cells = Terrain:CountCells()
local groups = {} :: { [string]: boolean }
for _, g in PhysicsService:GetRegisteredCollisionGroups() do
	groups[g.name] = true
end

local function clean(): string?
	local wrong: string? = nil
	for _, saved in world do
		wrong = put_back(saved) or wrong
	end
	if Terrain:CountCells() ~= cells then
		if cells > 0 then
			return "the test changed the place's terrain"
		end
		Terrain:Clear()
	end
	for _, g in PhysicsService:GetRegisteredCollisionGroups() do
		if not groups[g.name] then
			PhysicsService:UnregisterCollisionGroup(g.name)
		end
	end
	table.clear(_G)
	table.clear(shared)
	return wrong
end

-- A server may ask its data stores only so often: on Roblox 0.751, 580
-- gets in its first seconds, and after them 180, which come back one to three
-- a second. So a test begins once there is twice what the hungriest test here
-- took, not once all are back, which takes a minute. One that then asks for
-- more than there is runs again at the end, first on a new server.
local took = 20
local function budgets(): { [EnumItem]: number }
	local out = {}
	for _, t in STORE_ASKS do
		local ok, n = pcall(DataStoreService.GetRequestBudgetForRequestType, DataStoreService, t)
		if ok then
			out[t] = n
		end
	end
	return out
end
local function await_budgets()
	local began_to_wait = os.clock()
	while os.clock() - began_to_wait < 90 do
		local before = budgets()
		local enough = true
		for _, n in before do
			enough = enough and n >= 2 * took
		end
		if enough then
			return
		end
		task.wait(1)
		local rising = false
		for t, n in budgets() do
			rising = rising or n > before[t]
		end
		if not rising then
			return
		end
	end
end

local model = script:WaitForChild("RivetTest")
local i = 0
while true do
	-- Rivet hands a server its tests in parts, in `Picks`, since
	-- several servers share them: `last` once it has no more. `idle` asks.
	while PICKS[i + 1] == nil and not script:GetAttribute("last") do
		script:SetAttribute("idle", true)
		task.wait()
		PICKS = string.split(picks.Value, " ")
	end
	script:SetAttribute("idle", false)
	i += 1
	local pick = tonumber(PICKS[i])
	if pick == nil then
		break
	end
	-- With `CAREFUL`, after a server died, a test starts once Rivet has
	-- every result before it, so the one a server dies in is known.
	while CAREFUL and script:GetAttribute("have") < results do
		task.wait()
	end
	running_since = os.clock()
	asked_too_much = false
	local was, takes = budgets(), 0
	local s = model:Clone()
	s:SetAttribute("rivet_pick", pick)
	-- It starts in a thread of its own: one that never waits is stopped with
	-- every thread that waits on it.
	task.defer(function()
		s.Parent = game:GetService("ServerScriptService")
	end)
	local result = ""
	while s:GetAttribute("rivet_done") == nil do
		local lasted = os.clock() - running_since
		local first = errors[1] or ""
		if s:GetAttribute("rivet_started") == nil and lasted > 30 then
			result = "--rivet--\nerror\nthe test's Script did not start: " .. first
			break
		elseif lasted > 20 and string.find(first, "exhausted allowed execution time", 1, true) then
			result = "--rivet--\nerror\n" .. first
			break
		elseif lasted > RIVET_LIMIT + 90 then
			result = "--rivet--\nerror\nthe test did not end: " .. first
			break
		end
		-- It ends early, and removes its players' saves, to run again.
		if i > 1 and s:GetAttribute("rivet_stop") == nil and asked_too_much then
			s:SetAttribute("rivet_stop", true)
		end
		-- A fall by hundreds at once is Roblox's, as its first seconds end.
		local now, fell = budgets(), 0
		for t, n in now do
			fell = math.max(fell, was[t] - n)
		end
		was, takes = now, takes + (if fell < 100 then fell else 0)
		took = math.clamp(takes, took, 90)
		task.wait()
	end
	-- What it said last, its result, comes in some frames after it was said.
	local ended = os.clock()
	while result == "" and os.clock() - ended < 10 and not heard_result() do
		task.wait()
	end
	task.wait()
	s:Destroy()
	if i > 1 and asked_too_much then
		table.clear(said)
		result = "--rivet-again--"
	end
	finish(pick, result)
	local put, wrong = pcall(clean)
	if not put then
		wrong = "the world could not be put back: " .. tostring(wrong)
	end
	task.wait()
	local goes_on = i < #PICKS or not script:GetAttribute("last")
	if wrong == nil and goes_on then
		await_budgets()
	end
	table.clear(said)
	table.clear(errors)
	if wrong ~= nil and goes_on then
		over.Value = "unclean " .. wrong
		return
	end
end
over.Value = `done in {math.floor(os.clock() - began)} s`

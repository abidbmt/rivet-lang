--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local function rivet_luau_module(module: any, path: string, ...: string): any
	for i = 1, select("#", ...) do
		local name = select(i, ...)

		if type(module) ~= "table" or type(module[name]) ~= "function" then
			error(`{path} has no function {name}`, 0)
		end
	end

	return module
end

local message = rivet_luau_module(require("@game/ReplicatedStorage/API/Interface/Message"), "@game/ReplicatedStorage/API/Interface/Message", "Chat")
local profiles = rivet_luau_module(require("@game/ServerScriptService/PlayerData/ProfileManager"), "@game/ServerScriptService/PlayerData/ProfileManager", "UpdateProfile")
require("@game/ServerScriptService/Labs/LabsRequiresPrivateServer")
require("@game/ReplicatedStorage/Shared/DevTools/HostPermissions")
require("@game/ServerScriptService/Player/SetupPlayer")
require("@game/ServerScriptService/RoundHandler")
require("@game/ServerScriptService/Player/InitialReplication")
require("@game/ServerScriptService/Player/InteractInteractable")
require("@game/ReplicatedStorage/Shared/Actions/StandardDoor")
require("@game/ServerScriptService/Character/Drown")
require("@game/ServerScriptService/Character/Burn")
require("@game/ServerScriptService/Character/FallDamage")
require("@game/ReplicatedStorage/Compat/InitialiseCompat")
require("@game/ServerScriptService/ServerCommandExecute")
require("@game/ReplicatedStorage/Shared/SetDefaultSoundGroup")
require("@game/ServerScriptService/Combat/CombatEvents")
require("@game/ReplicatedStorage/Shared/Logging")
require("@game/ServerScriptService/Chat/FilterDead")
require("@game/ServerScriptService/Chat/QuickChatServer")
require("@game/ServerScriptService/Chat/RelayPadlocks")
require("@game/ServerScriptService/Player/ChatTags")
require("@game/ServerScriptService/Chat/LastWords")
require("@game/ServerScriptService/Actions/TransferCredits")
require("@game/ServerScriptService/Actions/PossessProp")
require("@game/ServerScriptService/Combat/ItemFire")
require("@game/ServerScriptService/SpawnBoss")
require("@game/ServerScriptService/DNA/AddItemTrace")
require("@game/ServerScriptService/DNA/AddKillTrace")
require("@game/ServerScriptService/Actions/Konami")
require("@game/ServerScriptService/VoiceChat/TeamVoice")
require("@game/ServerScriptService/VoiceChat/SetupVoice")
require("@game/ServerScriptService/Actions/SoundPlayerServer")
require("@game/ServerScriptService/ServerBrowser/ServerHeartbeat")
require("@game/ServerScriptService/ServerBrowser/ServerList")
require("@game/ServerScriptService/UpdateServer")
local rivet_thread

do
	local map, files, shift = "1 0 409 13 413 0 414 7 429 8 446 11 450 17 451 18 457 20 458 21 461 24 462 26 470 28 471 29 474 32 484 34 485 35 488 38 491 42 492 43 499 44 505 46 508 52 509 53 511 55 512 56 513 58 516 61 517 62 518 64 521 70 522 72 531 73 538 83 539 84 547 86 548 87 549 88 552 91 555 0", {"remotes.rivet", 0, "camera.rivet", 8, "character.rivet", 39, "chat.rivet", 47, "maps.rivet", 65, "settings.rivet", 74, "main.rivet", 92}, debug.info(1, "l") - 59
	local source = debug.info(1, "s")
	local starts, lines

	-- The Rivet place, as `file:line`, of one of this module's Luau lines.
	local function place(luau: number): string?
		if starts == nil then
			starts, lines = {}, {}

			for at, line in string.gmatch(map, "(%d+) (%d+)") do
				table.insert(starts, tonumber(at))
				table.insert(lines, tonumber(line))
			end
		end

		local low, high, found = 1, #starts, 0

		while low <= high do
			local mid = (low + high) // 2

			if starts[mid] <= luau - shift then
				found, low = mid, mid + 1
			else
				high = mid - 1
			end
		end

		local line = lines[found]

		if line == nil or line == 0 then
			return nil
		end

		for i = #files - 1, 1, -2 do
			if files[i + 1] < line then
				return `{files[i]}:{line - files[i + 1]}`
			end
		end

		return nil
	end

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end

	-- On Roblox, a stop's first line (its Rivet place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil

	pcall(function()
		local service = game:GetService("LogService")

		if service.Warn ~= nil then
			logs = service
		end
	end)

	local slow, begin, finish = {}, debug.profilebegin, debug.profileend

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

			if timed then
				local took = os.clock() - t

				if finish then
					finish()
				end

				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					local ms = string.format("%.1f", took * 1000)

					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end

			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end

				local text = `{message}\n  in the {started}`
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function rivet_hex(colour: Color3): string
	return string.format("#%02x%02x%02x", math.floor(colour.R * 255 + 0.5), math.floor(colour.G * 255 + 0.5), math.floor(colour.B * 255 + 0.5))
end

local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end

	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]

		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_ClientServer = {"Folder", "Crouch", "RemoteEvent", "RotateHead", "UnreliableRemoteEvent", "SaveSettings", "RemoteEvent"}
local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_kids_Assets = {"Folder", "ReplicatedMapList", "Folder"}
local rivet_joined = {}
local rivet_per_players = {}

local function rivet_per_player(fresh: () -> any, keys: { string }, life: { string }?)
	local handlers = {}
	local kind = { of = {}, fresh = fresh, keys = keys }

	kind.added = {
		Connect = function(_, f)
			table.insert(handlers, f)

			for _, p in rivet_joined do
				local x = kind.of[p]

				if x ~= nil then
					task.spawn(f, p, x)
				end
			end

			return {
				Disconnect = function()
					local i = table.find(handlers, f)

					if i ~= nil then
						table.remove(handlers, i)
					end
				end,
			}
		end,
	}

	kind.handlers = handlers
	table.insert(rivet_per_players, kind)
	return kind
end

local function rivet_join(p: Player)
	if table.find(rivet_joined, p) ~= nil then
		return
	end

	table.insert(rivet_joined, p)

	for _, kind in rivet_per_players do
		local x = kind.fresh()
		kind.of[p] = x

		for _, f in kind.handlers do
			task.spawn(f, p, x)
		end
	end
end

local function rivet_per_player_start()
	local Players = game:GetService("Players")
	Players.PlayerAdded:Connect(rivet_join)

	Players.PlayerRemoving:Connect(function(p)
		task.defer(function()
			local i = table.find(rivet_joined, p)

			if i ~= nil then
				table.remove(rivet_joined, i)
			end

			for _, kind in rivet_per_players do
				kind.of[p] = nil
			end
		end)
	end)

	for _, p in Players:GetPlayers() do
		rivet_join(p)
	end
end

local function rivet_reset(kind: any)
	for _, x in kind.of do
		local fresh = kind.fresh()

		for _, k in kind.keys do
			x[k] = fresh[k]
		end
	end
end

local Head = rivet_per_player(function()
	return {next_turn = 0}
end, { "next_turn" })

rivet_per_player_start()
local _1
local it = ReplicatedStorage:FindFirstChild("Remotes")

if it ~= nil then
	_1 = it:FindFirstChild("ClientServer")
else
	_1 = nil
end

local from_clients = rivet_as_kids(_1, rivet_kids_ClientServer)

if from_clients == nil then
	from_clients = error("`ReplicatedStorage.FindFirstChild(\"Remotes\")?.FindFirstChild(\"ClientServer\") as? ClientServer` is nil")
end

local to_clients
local it_ = ReplicatedStorage:FindFirstChild("Remotes")

if it_ ~= nil then
	to_clients = it_:FindFirstChild("ServerClient")
else
	to_clients = nil
end

if to_clients ~= nil and not to_clients:IsA("Folder") then
	to_clients = nil
end

if to_clients == nil then
	to_clients = error("`ReplicatedStorage.FindFirstChild(\"Remotes\")?.FindFirstChild(\"ServerClient\") as? Folder` is nil")
end

local joints = Instance.new("UnreliableRemoteEvent")
joints.Name = "CameraJoints"
joints.Parent = to_clients

rivet_child_sure(from_clients, "RotateHead").OnServerEvent:Connect(rivet_thread("`on` at camera.rivet:9", function(player, angle)
	local head: {any} = Head.of[player]

	if head == nil then
		return
	end

	if head.next_turn > os.clock() then
		return
	end

	head.next_turn = os.clock() + 0.05
	local _2 = if type(angle) == "number" then angle else nil

	if _2 == nil then
		return
	end

	local angle: number = _2

	if not math.isfinite(angle) then
		return
	end

	local body = player.Character

	if body ~= nil and not body:IsA("Model") then
		body = nil
	end

	if body == nil then
		return
	end

	if body:HasTag("Ragdoll") then
		return
	end

	joints:FireAllClients(body, math.clamp(angle, -1.4, 1.4))
end, true))

rivet_child_sure(from_clients, "Crouch").OnServerEvent:Connect(rivet_thread("`on` at character.rivet:3", function(player, crouching)
	local _3 = if type(crouching) == "boolean" then crouching else nil

	if _3 == nil then
		return
	end

	local crouching: boolean = _3
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return
	end

	rivet_child_sure(body, "Humanoid"):SetAttribute("IsCrouching", crouching)
end, true))

local JOINED: Color3 = Color3.fromRGB(100, 207, 100)
local LEFT: Color3 = Color3.fromRGB(255, 213, 98)

Players.PlayerAdded:Connect(rivet_thread("`on` at chat.rivet:8", function(player)
	local line: string = `<font color="{rivet_hex(JOINED)}">{rivet_rich(player.Name)} has joined the server.</font>`
	message.Chat(line, "All")
end, true))

Players.PlayerRemoving:Connect(rivet_thread("`on` at chat.rivet:14", function(player)
	local line: string = `<font color="{rivet_hex(LEFT)}">{rivet_rich(player.Name)} has left the server.</font>`
	message.Chat(line, "All")
end, true))

local list = rivet_child_sure(rivet_as_kids(ReplicatedStorage:FindFirstChild("Assets"), rivet_kids_Assets) or error("`ReplicatedStorage.FindFirstChild(\"Assets\") as? Assets` is nil"), "ReplicatedMapList")
local _5 = ServerStorage:FindFirstChild("Maps")
if _5 ~= nil and not _5:IsA("Folder") then _5 = nil end
local _4 = _5

if _4 == nil then
	_4 = error("`ServerStorage.FindFirstChild(\"Maps\") as? Folder` is nil")
end

for _, map in _4:GetChildren() do
	do
		local _6 = Instance.new("Configuration")
		_6.Name = map.Name
		_6.Parent = list
	end
end

rivet_child_sure(from_clients, "SaveSettings").OnServerEvent:Connect(rivet_thread("`on` at settings.rivet:9", function(player, settings)
	local _7 = if type(settings) == "string" then settings else nil

	if _7 == nil then
		return
	end

	local settings: string = _7

	if string.len(settings) > 10000 then
		rivet_logs:Warn("Settings length exceeds max {LONGEST} characters!", { LONGEST = 10000 })
		return
	end

	profiles.UpdateProfile(player, "Settings", settings)
end, true))

return nil

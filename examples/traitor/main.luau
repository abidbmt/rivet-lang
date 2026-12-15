--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require("@game/ServerScriptService/Labs/LabsRequiresPrivateServer")
require("@game/ReplicatedStorage/Shared/DevTools/HostPermissions")
require("@game/ServerScriptService/ReplicateMapList")
require("@game/ServerScriptService/Player/SetupPlayer")
require("@game/ServerScriptService/PlayerData/SaveData")
require("@game/ServerScriptService/Character/ReplicateCameraJoints")
require("@game/ServerScriptService/RoundHandler")
require("@game/ServerScriptService/Player/InitialReplication")
require("@game/ServerScriptService/Player/InteractInteractable")
require("@game/ReplicatedStorage/Shared/Actions/StandardDoor")
require("@game/ServerScriptService/Character/Drown")
require("@game/ServerScriptService/Character/Burn")
require("@game/ServerScriptService/Character/CrouchedStatus")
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
require("@game/ServerScriptService/Chat/JoinMessage")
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

local function rivet_luau_module(module: any, path: string, ...: string): any
	for i = 1, select("#", ...) do
		local name = select(i, ...)

		if type(module) ~= "table" or type(module[name]) ~= "function" then
			error(`{path} has no function {name}`, 0)
		end
	end

	return module
end

local map_object_of = rivet_luau_module(require("@game/ReplicatedStorage/API/GetMapObject"), "@game/ReplicatedStorage/API/GetMapObject")
local rounds = rivet_luau_module(require("@game/ServerScriptService/RoundHandler"), "@game/ServerScriptService/RoundHandler", "BlockNewRounds", "GetRound", "SetForcedGamemode", "SetForcedMap", "UpdateLoadedGamemodes")
local fall_damage_of = rivet_luau_module(require("@game/ReplicatedStorage/Shared/Character/CalculateFallDamage"), "@game/ReplicatedStorage/Shared/Character/CalculateFallDamage")
require("@game/ServerScriptService/Labs/LabsRequiresPrivateServer")
require("@game/ReplicatedStorage/Shared/DevTools/HostPermissions")
require("@game/ServerScriptService/ReplicateMapList")
require("@game/ServerScriptService/Player/SetupPlayer")
require("@game/ServerScriptService/PlayerData/SaveData")
require("@game/ServerScriptService/Character/ReplicateCameraJoints")
require("@game/ServerScriptService/RoundHandler")
require("@game/ServerScriptService/Player/InitialReplication")
require("@game/ServerScriptService/Player/InteractInteractable")
require("@game/ReplicatedStorage/Shared/Actions/StandardDoor")
require("@game/ServerScriptService/Character/Drown")
require("@game/ServerScriptService/Character/Burn")
require("@game/ServerScriptService/Character/CrouchedStatus")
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
require("@game/ServerScriptService/Chat/JoinMessage")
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
	local map, files, shift = "1 0 299 18 300 19 301 20 302 21 304 25 305 26 306 27 307 28 308 29 314 30 320 31 321 33 324 34 325 35 328 38 331 39 332 40 335 43 336 40 338 46 339 47 346 48 354 50 355 51 358 54 364 55 370 56 376 57 378 59 379 60 382 63 384 65 385 66 389 0", {"fall_damage.rivet", 0, "main.rivet", 68}, debug.info(1, "l") - 99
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

local rivet_kids_Remotes__ClientServer = {"Folder", "Fell", "RemoteEvent"}
local rivet_kids_Remotes = {"Folder", "ClientServer", rivet_kids_Remotes__ClientServer}
local rivet_kids_MapStructure = {"Instance", "Dynamic", "Instance"}
local remotes = rivet_as_kids(ReplicatedStorage:FindFirstChild("Remotes"), rivet_kids_Remotes) or error("`ReplicatedStorage.FindFirstChild(\"Remotes\") as? Remotes` is nil")
local characters = workspace:FindFirstChild("Characters") or error("`workspace.FindFirstChild(\"Characters\")` is nil")
local below: RaycastParams = RaycastParams.new()
below.RespectCanCollide = false

local function absorbed(body, position: vector, round: {any}, damage: number, attacker: {any})
	local map = rivet_as_kids(round:GetMap().Structure, rivet_kids_MapStructure, false) or error("`round.GetMap().Structure as? MapStructure` is nil")
	below.IncludeInstances = {characters, rivet_child_sure(map, "Dynamic")}
	below.ExcludeInstances = {body}
	local hit: RaycastResult = workspace:Raycast(position, -Vector3.yAxis * 10, below)

	if hit == nil then
		return damage
	end

	local object = map_object_of(hit.Instance, {"Prop", "Character"})

	if object == nil then
		return damage
	end

	local stomp: {any} = {["Amount"] = damage, ["Source"] = "Stomp", ["Attacker"] = attacker}
	local prop: {any}? = round:GetProp(object)

	if prop ~= nil then
		local health: number = prop:GetHealth() or 0
		return if prop:TryTakeDamage(stomp) then damage - health else damage
	end

	local other: {any}? = round:GetParticipant(object.Name)

	if other ~= nil then
		local health: number = other:GetHealth()
		return if other:TryTakeDamage(stomp) then damage - health else damage
	end

	return damage
end

rivet_child_sure(rivet_child_sure(remotes, "ClientServer"), "Fell").OnServerEvent:Connect(rivet_thread("`on` at fall_damage.rivet:46", function(player, velocity, position)
	local _1 = if type(velocity) == "number" then velocity else nil

	if _1 == nil then
		return
	end

	local velocity: number = _1
	local _2 = if typeof(position) == "Vector3" then position else nil

	if _2 == nil then
		return
	end

	local position: vector = _2

	if not math.isfinite(velocity) then
		return
	end

	local participant: {any} = rounds.GetRound():GetParticipant(player.Name)

	if participant == nil then
		return
	end

	local body = participant:GetCharacter()

	if body == nil then
		return
	end

	local _root = body.PrimaryPart

	if _root == nil then
		return
	end

	local damage: number = fall_damage_of(velocity)

	if damage == 0 then
		return
	end

	local left: number = absorbed(body, position, participant.Round, damage, participant)

	if left > 0 then
		participant:TryTakeDamage({["Amount"] = left, ["Source"] = "Fall"})
	end
end, true))

return nil

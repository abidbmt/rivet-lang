-- Rivet's Studio plugin. While `rivet dev` runs, it keeps the place open in
-- Studio in step with the game's build: Rivet's two folders and everything in
-- them, scripts, packages, their data and models, and what the game keeps in
-- its place/ folder, whose changes in Studio it sends back to be written there. `rivet setup` and `rivet dev`
-- put it in Studio's plugins folder; compiler/README.md, "`rivet dev`", says
-- how the two talk.

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local EncodingService = game:GetService("EncodingService")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local RunService = game:GetService("RunService")
local SerializationService = game:GetService("SerializationService")
local ServerScriptService = game:GetService("ServerScriptService")

-- Only a plugin may use the script editor; elsewhere, such as an Open Cloud
-- task that runs this file to check it, sources are set directly.
local editor = nil
do
	local ok, service = pcall(game.GetService, game, "ScriptEditorService")
	if ok then
		editor = service
	end
end

-- What `rivet dev` speaks. Kept in step with compiler/src/sync.rs.
local PROTOCOL = 1
local FIRST_PORT = 34890
local LAST_PORT = 34894

local Sync = {}

-- A build as `rivet dev` sends it: JSON, with its model in base64 when the
-- plugin doesn't have that build yet.
function Sync.decode(body: string)
	local build = HttpService:JSONDecode(body)
	if build.model then
		local bytes = EncodingService:Base64Decode(buffer.fromstring(build.model))
		build.roots = SerializationService:DeserializeInstancesAsync(bytes)
		build.model = nil
	end
	return build
end

-- What the script editor shows, which may be newer than `Source`.
local function source(script: LuaSourceContainer): string
	if editor then
		local ok, text = pcall(editor.GetEditorSource, editor, script)
		if ok then
			return text
		end
	end
	return (script :: any).Source
end

local function setSource(script: LuaSourceContainer, text: string)
	if editor then
		local ok, document = pcall(editor.FindScriptDocument, editor, script)
		if ok and document then
			local done = pcall(editor.UpdateSourceAsync, editor, script, function()
				return text
			end)
			if done then
				return
			end
		end
	end
	(script :: any).Source = text
end

-- The instance at a path of names: a service, then its children. A child that
-- isn't there is made: one named for a class, such as StarterPlayerScripts, of
-- that class, any other a Folder.
local function at(path: { string }, upto: number): Instance
	local instance = game:GetService(path[1])
	for i = 2, upto do
		local child = instance:FindFirstChild(path[i])
		if not child then
			local ok, made = pcall(Instance.new, path[i])
			child = if ok then made else Instance.new("Folder")
			child.Name = path[i]
			child.Parent = instance
		end
		instance = child
	end
	return instance
end

-- An instance as Studio writes it to a file, as a string, which `rivet dev`
-- reads back.
function Sync.serialize(instance: Instance): string
	return buffer.tostring(SerializationService:SerializeInstancesAsync({ instance }))
end

-- Notes what a new instance holds, so later builds compare against it.
local function remember(instance: Instance, key: string, build, state)
	if build.whole[key] then
		state.seen[key] = build.whole[key]
		return
	end
	if instance:IsA("LuaSourceContainer") then
		state.sent[key] = (instance :: any).Source
	end
	for _, child in instance:GetChildren() do
		remember(child, key .. "/" .. child.Name, build, state)
	end
end

-- Makes `old`, in the place, hold what `new`, from the build, holds. A script
-- or a value keeps its instance and takes the new text, so an open script
-- stays open; a child is matched by name and class; a model or anything else
-- Rivet doesn't write itself is put in whole when the build's copy changed.
local function same(old: Instance, new: Instance, key: string, build, state, counts)
	if old:IsA("LuaSourceContainer") then
		local text = (new :: any).Source
		local was = source(old :: LuaSourceContainer)
		if was ~= text then
			if state.sent[key] ~= nil and state.sent[key] ~= was then
				table.insert(counts.edited, old:GetFullName())
			end
			setSource(old :: LuaSourceContainer, text)
			counts.scripts += 1
		end
		state.sent[key] = text
		if old:IsA("Script") and (old :: any).RunContext ~= (new :: any).RunContext then
			(old :: any).RunContext = (new :: any).RunContext
		end
	elseif old.ClassName == "StringValue" then
		if (old :: any).Value ~= (new :: any).Value then
			(old :: any).Value = (new :: any).Value
			counts.values += 1
		end
	end
	for name, value in new:GetAttributes() do
		if old:GetAttribute(name) ~= value then
			old:SetAttribute(name, value)
		end
	end

	local olds = {}
	for _, child in old:GetChildren() do
		local id = child.Name .. "\0" .. child.ClassName
		olds[id] = olds[id] or {}
		table.insert(olds[id], child)
	end
	for _, child in new:GetChildren() do
		local list = olds[child.Name .. "\0" .. child.ClassName]
		local match = list and table.remove(list, 1)
		local childKey = key .. "/" .. child.Name
		if not match then
			remember(child, childKey, build, state)
			child.Parent = old
			counts.added += 1
		elseif build.whole[childKey] then
			if state.seen[childKey] ~= build.whole[childKey] then
				child.Parent = old
				match:Destroy()
				state.seen[childKey] = build.whole[childKey]
				counts.replaced += 1
			end
		else
			same(match, child, childKey, build, state, counts)
		end
	end
	for _, list in olds do
		for _, rest in list do
			rest:Destroy()
			counts.removed += 1
		end
	end
end

-- Puts a build into the place: each instance Rivet owns made to hold what the
-- build holds, or taken out when the build has none. One undo step in Studio.
-- `state` is what this place got from earlier builds,
-- `{ sent = {}, seen = {}, kept = {} }` at first.
function Sync.apply(build, state)
	local started = os.clock()
	local counts = { scripts = 0, values = 0, added = 0, removed = 0, replaced = 0, edited = {} }
	local recording = nil
	do
		local ok, id = pcall(ChangeHistoryService.TryBeginRecording, ChangeHistoryService, `Rivet build {build.good}`)
		if ok then
			recording = id
		end
	end
	local wrappers = {}
	for _, root in build.roots do
		wrappers[root.Name] = root
	end
	for i, path in build.owns do
		local name = path[#path]
		local parent = at(path, #path - 1)
		local key = table.concat(path, "/")
		local wrapper = wrappers[tostring(i)]
		local new = wrapper and wrapper:FindFirstChild(name)
		local old = parent:FindFirstChild(name)
		if build.whole[key] then
			-- An instance the game keeps in place/: put in whole when its
			-- file changed, and left as Studio has it otherwise.
			if new and (old == nil or state.seen[key] ~= build.whole[key]) then
				new.Parent = parent
				if old then
					old:Destroy()
					counts.replaced += 1
				else
					counts.added += 1
				end
				state.seen[key] = build.whole[key]
				state.kept[key] = Sync.serialize(new)
			end
			continue
		end
		if old and new and old.ClassName ~= new.ClassName then
			old:Destroy()
			counts.removed += 1
			old = nil
		end
		if old and new then
			same(old, new, key, build, state, counts)
		elseif new then
			remember(new, key, build, state)
			new.Parent = parent
			counts.added += 1
		elseif old then
			old:Destroy()
			counts.removed += 1
		end
	end
	for _, root in build.roots do
		root:Destroy()
	end
	if recording then
		pcall(ChangeHistoryService.FinishRecording, ChangeHistoryService, recording, Enum.FinishRecordingOperation.Commit)
	end
	counts.ms = math.round((os.clock() - started) * 1000)
	return counts
end

-- The path a kept instance is named by: its service's class, then the names
-- down to it, `Workspace/Map`; nil for a service, Rivet's own folders, or a
-- name no file can hold.
function Sync.keyOf(instance: Instance): string?
	local names = {}
	local at = instance
	while at.Parent and at.Parent ~= game do
		if string.find(at.Name, "[/\\:*?\"<>|%c]") or at.Name == "" or at.Name == "." or at.Name == ".." then
			return nil
		end
		table.insert(names, 1, at.Name)
		at = at.Parent
	end
	if at.Parent ~= game or #names == 0 then
		return nil
	end
	table.insert(names, 1, at.ClassName)
	local key = table.concat(names, "/")
	if string.sub(key, 1, 25) == "ServerScriptService/Rivet" or string.find(key, "^StarterPlayer/StarterPlayerScripts/Rivet") then
		return nil
	end
	return key
end

-- Watches each instance the game keeps, as the latest build names them, and
-- calls `changed(key, instance)` half a second after Studio last changed one:
-- a property of it or of anything in it, or something put in or taken out.
function Sync.watch(build, state, changed)
	for _, list in state.watching or {} do
		for _, c in list do
			c:Disconnect()
		end
	end
	state.watching = {}
	for _, path in build.owns do
		local key = table.concat(path, "/")
		if not build.whole[key] then
			continue
		end
		local ok, parent = pcall(at, path, #path - 1)
		local instance = ok and parent:FindFirstChild(path[#path])
		if not instance then
			continue
		end
		local list = {}
		state.watching[key] = list
		local stamp = 0
		local function mark()
			stamp += 1
			local mine = stamp
			task.delay(0.5, function()
				if stamp == mine and instance.Parent then
					changed(key, instance)
				end
			end)
		end
		local function follow(i: Instance)
			table.insert(list, i.Changed:Connect(mark))
		end
		follow(instance)
		for _, d in instance:GetDescendants() do
			follow(d)
		end
		table.insert(list, instance.DescendantAdded:Connect(function(d)
			follow(d)
			mark()
		end))
		table.insert(list, instance.DescendantRemoving:Connect(mark))
	end
end

-- What Studio holds of a kept instance, when it differs from what the
-- plugin last had of it, as `rivet dev` takes it: base64.
function Sync.changes(state, key: string, instance: Instance): (string?, string?)
	local bytes = Sync.serialize(instance)
	if state.kept[key] == bytes then
		return nil, nil
	end
	return bytes, buffer.tostring(EncodingService:Base64Encode(buffer.fromstring(bytes)))
end

-- Puts a build into a running playtest: Rivet's folders are made again from
-- the build, the client's first, and the old ones taken out, which stops the
-- run their scripts started. The new server script then takes out what the
-- last run made and starts the game again with the players in it; each client
-- restarts when it says so (`follow`). Returns how long it took, in ms.
function Sync.restart(build): number
	local started = os.clock()
	local wrappers = {}
	for _, root in build.roots do
		wrappers[root.Name] = root
	end
	-- Only Rivet's two folders, the first two `owns`: what the game keeps
	-- in the place, its map, stays as the playtest has it.
	for i = math.min(#build.owns, 2), 1, -1 do
		local path = build.owns[i]
		local name = path[#path]
		local parent = at(path, #path - 1)
		local wrapper = wrappers[tostring(i)]
		local new = wrapper and wrapper:FindFirstChild(name)
		local old = parent:FindFirstChild(name)
		if old then
			old:Destroy()
		end
		if new then
			new.Parent = parent
		end
	end
	for _, root in build.roots do
		root:Destroy()
	end
	return math.round((os.clock() - started) * 1000)
end

-- What a build changed, as a few words.
function Sync.said(counts): string
	local parts = {}
	local function say(n: number, one: string, many: string)
		if n == 1 then
			table.insert(parts, `1 {one}`)
		elseif n > 1 then
			table.insert(parts, `{n} {many}`)
		end
	end
	say(counts.scripts, "script changed", "scripts changed")
	say(counts.values, "value changed", "values changed")
	say(counts.added, "instance added", "instances added")
	say(counts.replaced, "model replaced", "models replaced")
	say(counts.removed, "instance removed", "instances removed")
	if #parts == 0 then
		return "nothing changed"
	end
	return table.concat(parts, ", ")
end

-- The game whose folder this place holds, as `rivet place` and this plugin
-- mark it.
local function placeGame(): string?
	local folder = ServerScriptService:FindFirstChild("Rivet")
	return folder and folder:GetAttribute("RivetGame")
end

-- Studio may ask the owner, once, to let this plugin reach 127.0.0.1. Said
-- once if they said no.
local refused = false

local function request(port: number, method: string, path: string, body: string?)
	local ok, response = pcall(HttpService.RequestAsync, HttpService, {
		Url = `http://127.0.0.1:{port}{path}`,
		Method = method,
		Headers = if body then { ["Content-Type"] = "application/json" } else nil,
		Body = body,
	})
	if ok then
		return response
	end
	if not refused and string.find(string.lower(tostring(response)), "permission") then
		refused = true
		warn("[Rivet] Studio doesn't let Rivet's plugin reach rivet dev on 127.0.0.1: allow it in Plugins, Manage Plugins, Rivet")
	end
	return nil
end

-- Starts a playtest, as `rivet play` or the editor asked, telling the
-- playtest's own copies of this plugin where `rivet dev` is, so they send it
-- the output.
local function play(info)
	local ok, test = pcall(game.GetService, game, "StudioTestService")
	if not ok then
		return
	end
	local active = true
	pcall(function()
		active = test.EditModeActive
	end)
	if not active then
		print("[Rivet] a playtest is already running: stop it, then play again")
		return
	end
	print(`[Rivet] playtest asked for by rivet dev`)
	task.spawn(function()
		local done, err = pcall(test.ExecutePlayModeAsync, test, { rivetPort = info.port, rivetGame = info.game })
		if not done then
			warn(`[Rivet] Studio didn't start the playtest: {err}`)
		end
	end)
end

-- Every `rivet dev` running on this computer, by asking each of its ports.
local function find(all: boolean)
	local found = {}
	for port = FIRST_PORT, if all then LAST_PORT else FIRST_PORT do
		local response = request(port, "GET", "/rivet")
		if response and response.StatusCode == 200 then
			local ok, info = pcall(HttpService.JSONDecode, HttpService, response.Body)
			if ok and type(info) == "table" and info.rivet then
				info.port = port
				table.insert(found, info)
			end
		end
	end
	return found
end

local function start(plugin: Plugin)
	local toolbar = plugin:CreateToolbar("Rivet")
	local button = toolbar:CreateButton(
		"RivetSync",
		"Sync this place with `rivet dev`. A place `rivet dev` made syncs by itself.",
		"",
		"Sync"
	)
	button.ClickableWhenViewportHidden = true

	local keepButton = toolbar:CreateButton(
		"RivetKeep",
		"Keep the selected instances in the game's files, in place/, so Studio's changes to them are saved there",
		"",
		"Keep"
	)
	keepButton.ClickableWhenViewportHidden = true

	local connected = nil -- the `rivet dev` this place syncs with
	local current = nil -- what this place got from it
	local paused = false
	local adopt = nil -- a game the owner asked to sync here
	local told = {}
	local found = {}

	button.Click:Connect(function()
		if connected then
			paused = true
			print(`[Rivet] stopped syncing {connected.game}; press Sync to start again`)
		elseif #found > 0 then
			paused = false
			adopt = found[1].game
		else
			paused = false
			print("[Rivet] no `rivet dev` is running: start it in your game's folder")
		end
	end)

	-- Sends Studio's copy of a kept instance to `rivet dev`, which writes its
	-- file; `keep` asks it to keep one it doesn't yet.
	local function send(info, state, key: string, instance: Instance, keep: boolean)
		local bytes, text = Sync.changes(state, key, instance)
		if not bytes then
			return
		end
		local response = request(info.port, "POST", "/kept", HttpService:JSONEncode({
			key = key,
			model = text,
			keep = keep,
			seen = state.seen[key],
		}))
		local ok, said = pcall(HttpService.JSONDecode, HttpService, response and response.Body or "")
		if response and response.StatusCode == 200 and ok then
			state.kept[key] = bytes
			state.seen[key] = said.hash
			print(`[Rivet] saved {string.gsub(key, "/", ".")} to the game's files`)
		else
			warn(`[Rivet] {string.gsub(key, "/", ".")} not saved: {if ok and said.error then said.error else "rivet dev didn't answer"}`)
		end
	end

	keepButton.Click:Connect(function()
		if not connected or not current then
			print("[Rivet] Keep saves to the game's files while this place syncs with rivet dev")
			return
		end
		local picked = game:GetService("Selection"):Get()
		if #picked == 0 then
			print("[Rivet] select what to keep in the game's files first")
		end
		for _, instance in picked do
			local key = Sync.keyOf(instance)
			if key then
				send(connected, current, key, instance, true)
			else
				warn(`[Rivet] {instance:GetFullName()} can't be kept: keep what is inside a service, outside Rivet's folders`)
			end
		end
	end)

	local function session(info)
		connected = info
		button:SetActive(true)
		local state = { sent = {}, seen = {}, kept = {}, version = 0, good = 0, played = 0 }
		current = state
		print(`[Rivet] syncing {info.game} with rivet dev in {info.dir}`)
		if info.protocol ~= PROTOCOL then
			warn("[Rivet] this plugin and rivet dev differ: restart Studio, which loads the plugin rivet dev put in")
		end
		local warned = false
		while not paused do
			local response = request(
				info.port,
				"GET",
				`/sync?after={state.version}&good={state.good}&place={HttpService:UrlEncode(game.Name)}`
			)
			if not response then
				-- A wait that timed out, or rivet dev gone: only the second ends the sync.
				if request(info.port, "GET", "/rivet") then
					continue
				end
				break
			end
			if response.StatusCode == 200 then
				local build = Sync.decode(response.Body)
				if build.roots and not paused then
					local counts = Sync.apply(build, state)
					state.good = build.good
					print(`[Rivet] build {build.good}: {Sync.said(counts)} ({counts.ms} ms)`)
					for _, name in counts.edited do
						warn(`[Rivet] {name} was changed in Studio; the build put Rivet's back. Change the .rivet file instead`)
					end
					Sync.watch(build, state, function(key, instance)
						if connected == info and current == state then
							send(info, state, key, instance, false)
						end
					end)
					request(info.port, "POST", "/synced", HttpService:JSONEncode({
						version = build.good,
						place = game.Name,
						said = Sync.said(counts),
						ms = counts.ms,
						edited = counts.edited,
					}))
				end
				if build.error then
					warn(`[Rivet] not built, so the place keeps build {state.good}:\n{build.error}`)
				end
				if build.play and build.play > state.played and not paused then
					state.played = build.play
					play(info)
				end
				if build.authority == "server" and not warned
					and workspace.AuthorityMode ~= Enum.AuthorityMode.Server
				then
					warned = true
					warn("[Rivet] rivet.toml asks for Server Authority and this place doesn't have it: run `rivet place` and open build/place.rbxl")
				end
				state.version = build.version
			elseif response.StatusCode ~= 204 then
				break
			end
		end
		button:SetActive(false)
		Sync.watch({ owns = {}, whole = {} }, state, function() end)
		current = nil
		if paused then
			connected = nil
			return
		end
		print(`[Rivet] rivet dev stopped; the place keeps build {state.good}`)
		connected = nil
	end

	local tick = 0
	while true do
		if not paused then
			found = find(tick % 5 == 0)
			local mine = placeGame()
			local chosen = nil
			for _, info in found do
				if info.game == mine or info.game == adopt then
					chosen = info
					break
				end
			end
			if chosen then
				session(chosen)
			else
				for _, info in found do
					if not told[info.game] then
						told[info.game] = true
						local holds = if mine then `holds {mine}` else "holds no Rivet game"
						print(`[Rivet] rivet dev is running {info.game}. This place {holds}: press Sync in the Plugins tab to sync {info.game} into it`)
					end
				end
			end
		end
		tick += 1
		task.wait(2)
	end
end

-- In a playtest's server: each build `rivet dev` makes restarts the game.
local function live()
	local mine = placeGame()
	if not mine then
		return
	end
	local place = `{game.Name} (playtest)`
	local told = false
	while true do
		local info = nil
		for _, found in find(true) do
			if found.game == mine then
				info = found
			end
		end
		if info then
			if not told then
				told = true
				print(`[Rivet] this playtest restarts {mine} with each build rivet dev makes`)
			end
			local version = info.version
			while true do
				local response = request(info.port, "GET", `/sync?after={version}&good=0&playtest=1&place={HttpService:UrlEncode(place)}`)
				if not response then
					if request(info.port, "GET", "/rivet") then
						continue
					end
					break
				end
				if response.StatusCode == 200 then
					local build = Sync.decode(response.Body)
					version = build.version
					if build.error then
						warn(`[Rivet] not built, so the playtest keeps running build {build.good}:\n{build.error}`)
						if build.roots then
							for _, root in build.roots do
								root:Destroy()
							end
						end
					elseif build.roots then
						local ms = Sync.restart(build)
						local said = "the game restarted, players kept"
						print(`[Rivet] build {build.good}: {said} ({ms} ms)`)
						request(info.port, "POST", "/synced", HttpService:JSONEncode({
							version = build.good,
							place = place,
							said = said,
							ms = ms,
							edited = {},
						}))
					end
				elseif response.StatusCode ~= 204 then
					break
				end
			end
		end
		task.wait(2)
	end
end

-- In a playtest's client: when the server's game starts again, the client's
-- part starts again too, from the client's folder the build put in.
function Sync.follow(player: Player)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local seen = ReplicatedStorage:GetAttribute("RivetRun") or 0
	ReplicatedStorage:GetAttributeChangedSignal("RivetRun"):Connect(function()
		local run = ReplicatedStorage:GetAttribute("RivetRun") or 0
		if run <= math.max(seen, 1) then
			seen = math.max(seen, run)
			return
		end
		seen = run
		local scripts = player:FindFirstChildOfClass("PlayerScripts")
		local starter = game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
		local new = starter and starter:FindFirstChild("Rivet")
		if not scripts or not new then
			return
		end
		local old = scripts:FindFirstChild("Rivet")
		if old then
			old:Destroy()
		end
		new:Clone().Parent = scripts
	end)
end

-- In a playtest, Studio runs this plugin again in the playtest's server and
-- client. There it sends their output to `rivet dev`, which prints it named
-- by Rivet's lines: to the `rivet dev` that started the playtest, or, for one
-- started by Studio's Play button, the one of this place's game.
local function forward()
	local port = nil
	do
		local ok, test = pcall(game.GetService, game, "StudioTestService")
		if ok then
			local got, args = pcall(test.GetTestArgs, test)
			if got and type(args) == "table" and type(args.rivetPort) == "number" then
				port = args.rivetPort
			end
		end
	end
	if not port then
		local mine = placeGame()
		for _, info in find(true) do
			if mine == nil or info.game == mine then
				port = info.port
				break
			end
		end
	end
	if not port then
		return
	end
	local side = if RunService:IsServer() then "server" else "client"
	local lines = {}
	LogService.MessageOut:Connect(function(text, kind)
		table.insert(lines, { text = text, kind = kind.Name })
	end)
	local function flush()
		if #lines == 0 then
			return
		end
		local sending = lines
		lines = {}
		request(port, "POST", "/output", HttpService:JSONEncode({ side = side, lines = sending }))
	end
	pcall(function()
		game:BindToClose(flush)
	end)
	while true do
		task.wait(0.2)
		flush()
	end
end

if plugin then
	if RunService:IsEdit() then
		task.spawn(start, plugin)
	elseif RunService:IsRunning() then
		local player = game:GetService("Players").LocalPlayer
		if player then
			Sync.follow(player)
		elseif RunService:IsServer() then
			task.spawn(live)
		end
		task.spawn(forward)
	end
end

return Sync

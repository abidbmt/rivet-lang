-- Rivet's Studio plugin, its own code, on a real Roblox server: tests/roblox/sync.py
-- puts it in the function below and sends, as the task's binary input, what
-- `rivet dev` sent for five builds of a game and one of Beacons, each beside
-- the main.luau and client.luau it built, joined by NUL bytes. Each build goes
-- into this server's place as the plugin puts it into Studio's, and every
-- check prints `ok` or `FAIL`. Nothing is saved.
local INPUT = buffer.tostring(({ ... })[1].BinaryInput)

local Sync = (function(plugin)
	{{PLUGIN}}
end)(nil)

local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local parts = string.split(INPUT, "\0")
local failed = 0
local checked = 0

local function check(name: string, ok: boolean, detail: string?)
	checked += 1
	if ok then
		print(`ok {name}`)
	else
		failed += 1
		print(`FAIL {name}{if detail then ": " .. detail else ""}`)
	end
end

local function clear()
	for _, parent in { ServerScriptService, StarterPlayer:FindFirstChild("StarterPlayerScripts") } do
		local old = parent and parent:FindFirstChild("Rivet")
		if old then
			old:Destroy()
		end
	end
end

local function server()
	return ServerScriptService:FindFirstChild("Rivet")
end

local function client()
	local scripts = StarterPlayer:FindFirstChild("StarterPlayerScripts")
	return scripts and scripts:FindFirstChild("Rivet")
end

-- One build: decoded and applied, with how long each took.
local function sync(at: number, state)
	local body = parts[at]
	local started = os.clock()
	local build = Sync.decode(body)
	local decoded = (os.clock() - started) * 1000
	local counts = Sync.apply(build, state)
	print(
		`build {build.version} of {build.game}: {#body} bytes sent, read in {math.round(decoded)} ms, put in the place in {counts.ms} ms: {Sync.said(counts)}`
	)
	return build, counts, parts[at + 1], parts[at + 2]
end

print(`Roblox {version()}, place {game.PlaceId}`)
clear()
local state = { sent = {}, seen = {}, kept = {} }

-- Build 1: everything is new.
local _, counts, main, clientText = sync(1, state)
local folder = server()
check("the server folder is in", folder ~= nil)
check("it names its game", folder and folder:GetAttribute("RivetGame") == "kits", tostring(folder and folder:GetAttribute("RivetGame")))
check("main is the build's", folder and folder.main.Source == main)
check("the client folder is in", client() ~= nil)
check("client is the build's", client() and client():FindFirstChild("client") and client().client.Source == clientText)
check("two folders and the kept Map added", counts.added == 3, tostring(counts.added))
local map = workspace:FindFirstChild("Map")
check("the kept Map is in the Workspace", map ~= nil and map:IsA("Model") and map:FindFirstChild("Floor") ~= nil)
check("Studio's copy of it is as sent", Sync.changes(state, "Workspace/Map", map) == nil)
local first = {
	main = folder.main,
	lamp = folder:FindFirstChild("lamp", true),
	sign = folder:FindFirstChild("sign", true),
	notes = folder:FindFirstChild("notes", true),
	client = client(),
}
check("a package's model is in", first.lamp ~= nil and first.lamp:IsA("Part"))
check("a package's text is in", first.notes ~= nil and first.notes.Value == "one\n", first.notes and first.notes.Value)

-- Someone changes main in Studio; build 2 changes main too.
folder.main.Source = "-- changed in Studio\n" .. folder.main.Source
_, counts, main = sync(4, state)
check("main is the same instance", server().main == first.main)
check("main is build 2's", server().main.Source == main)
check("one script changed", counts.scripts == 1, tostring(counts.scripts))
check("the change in Studio is named", #counts.edited == 1 and string.find(counts.edited[1], "main") ~= nil, table.concat(counts.edited, ", "))
check("an unchanged model stays", server():FindFirstChild("lamp", true) == first.lamp)
check("the client folder stays", client() == first.client)

-- Build 3: a package's model and text changed, main didn't.
_, counts = sync(7, state)
local lamp = server():FindFirstChild("lamp", true)
check("no script changed", counts.scripts == 0, tostring(counts.scripts))
check("the changed model is replaced", lamp ~= first.lamp and lamp:IsA("Part") and lamp.Size == Vector3.new(2, 3, 4), lamp and tostring(lamp.Size))
check("the other model stays", server():FindFirstChild("sign", true) == first.sign)
check("the text is the same instance", server():FindFirstChild("notes", true) == first.notes)
check("the text is build 3's", first.notes.Value == "two\n", first.notes.Value)
check("models replaced", counts.replaced >= 1, tostring(counts.replaced))
check("values changed", counts.values >= 1, tostring(counts.values))

-- Build 4: the game has no client any more.
_, counts = sync(10, state)
check("the client folder is gone", client() == nil)
check("main stays", server().main == first.main)
check("one instance removed", counts.removed == 1, tostring(counts.removed))

check("the kept Map stays as Studio has it", workspace:FindFirstChild("Map") == map)

-- Build 5: the Map's file changed on disk, so Studio's copy is replaced.
local build5
build5, counts = sync(13, state)
local newMap = workspace:FindFirstChild("Map")
check("the Map is replaced", newMap ~= map and counts.replaced == 1, tostring(counts.replaced))
check("its Floor is where the file says", newMap.Floor.Position == Vector3.new(8, 0.5, 0), tostring(newMap.Floor.Position))
check("the new copy isn't sent back", Sync.changes(state, "Workspace/Map", newMap) == nil)

-- A person moves the Floor in Studio: the plugin hears it, and sends it.
local heard = nil
Sync.watch(build5, state, function(key, instance)
	heard = key
end)
newMap.Floor.Position = Vector3.new(12, 0.5, 0)
local waited = os.clock()
while heard == nil and os.clock() - waited < 3 do
	task.wait(0.1)
end
check("the move is heard, once still", heard == "Workspace/Map", tostring(heard))
local bytes, text = Sync.changes(state, "Workspace/Map", newMap)
check("it is sent", bytes ~= nil and text ~= nil)
print(`KEPT:{text}`)
state.kept["Workspace/Map"] = bytes
check("and not again", Sync.changes(state, "Workspace/Map", newMap) == nil)
check("a part is kept by its path", Sync.keyOf(newMap.Floor) == "Workspace/Map/Floor")
check("a service is not", Sync.keyOf(workspace) == nil)
check("Rivet's own folder is not", Sync.keyOf(server().main) == nil)
Sync.watch({ owns = {}, whole = {} }, state, function() end)
newMap:Destroy()

-- Beacons, the biggest game, into a place that holds another game: then
-- the same build again, which changes nothing.
local beacons = { sent = {}, seen = {}, kept = {} }
_, counts, main = sync(16, beacons)
check("beacons' main is in", server().main.Source == main)
check("it names beacons", server():GetAttribute("RivetGame") == "beacons")
check("beacons' client is in", client() ~= nil)
_, counts = sync(16, beacons)
check("the same build changes nothing", Sync.said(counts) == "nothing changed", Sync.said(counts))

clear()
print(`{checked - failed} of {checked} checks passed`)
return if failed == 0 then "passed" else "failed"

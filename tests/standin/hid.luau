-- What the comparer let pass until 2026-12-31, and what is like it.
local function told(f) return function() local r = table.pack(pcall(f)); task.wait(0.05); return table.unpack(r, 1, r.n) end end

-- A method of every Instance that a service has once more, called on the other.
ask("tags one function", function() return game.GetTags == CS.GetTags, game.HasTag == CS.HasTag, game.GetTags == workspace.GetTags end)
ask("tags of a service, by an Instance's", function() return game.GetTags(CS), game.HasTag(CS, "a"), (pcall(game.AddTag, CS, "hid")), game.GetTags(CS), game.HasTag(CS, "hid"), (pcall(game.RemoveTag, CS, "hid")), game.GetTags(CS) end)
for name, args in { GetTags = {}, HasTag = { "a" }, AddTag = { "a" }, RemoveTag = { "a" } } do
	local list = args
	ask(`{name} of a service, by an Instance's`, function() return pcall(game[name], CS, table.unpack(list)) end)
	ask(`{name} of a service, by an Instance's, for a part`, function() return pcall(game[name], CS, part(), table.unpack(list)) end)
	ask(`{name} of an Instance, by the service's`, function() return pcall(CS[name], part(), table.unpack(list)) end)
	ask(`{name} of an Instance, by the service's, for a part`, function() return pcall(CS[name], part(), part(), table.unpack(list)) end)
	ask(`{name} of a table, by an Instance's`, function() return pcall(game[name], {}, table.unpack(list)) end)
	ask(`{name} of nothing, by an Instance's`, function() return pcall(game[name]) end)
end
for _, name in { "GetTags", "HasTag", "AddTag", "RemoveTag" } do
	for by, f in { ["an Instance's"] = game[name], ["the service's"] = CS[name] } do
		ask(`{name}, {by}, of the service, with nothing more`, function() return pcall(f, CS) end)
		ask(`{name}, {by}, of the service, with nil`, function() return pcall(f, CS, nil) end)
		ask(`{name}, {by}, of the service, with a part alone`, function() return pcall(f, CS, part()) end)
		ask(`{name}, {by}, of the service, with nil and a tag`, function() return pcall(f, CS, nil, "a") end)
		ask(`{name}, {by}, of the service, with a table`, function() return pcall(f, CS, {}) end)
	end
end
for _, name in { "GetChildren", "IsA", "GetAttributes", "Destroy", "GetPivot", "GetPlayers", "Raycast" } do
	ask(`{name} by another's`, function() return pcall((if name == "GetPivot" or name == "Raycast" then workspace elseif name == "GetPlayers" then game:GetService("Players") else CS)[name], Instance.new("Folder"), "Folder") end)
end

for _, seed in { 2 ^ 31, 2 ^ 32, 2 ^ 32 + 5, 2 ^ 53, 2 ^ 53 + 2, 2 ^ 60, 2 ^ 62, 2 ^ 63, 2 ^ 64, 1e300, -1, -2 ^ 31, -2 ^ 53, -2 ^ 60, -2 ^ 63, -1e300, 0.5, -0.5, 1.999, math.huge, -math.huge, 0 / 0 } do
	ask(`a seed of {seed}`, told(function() local r = Random.new(seed); return r:NextInteger(1, 1000000), r:NextInteger(1, 1000000) end))
end
ask("two seeds beyond 2^53", function() return Random.new(2 ^ 60) == Random.new(0), Random.new(2 ^ 53) == Random.new(0), Random.new(2 ^ 53 - 1) == Random.new(0) end)

for _, n in { 200, 7000, 7996, 7997, 7999, 8000 } do
	for _, way in { "spawn", "defer", "delay" } do
		ask(`task.{way} with {n} more`, told(function()
			local got = "never ran"
			local function f(...) got = `{select("#", ...)} {select(-1, ...)}` end
			local args = table.create(n, 1); args[n] = "last"
			if way == "delay" then task.delay(0, f, table.unpack(args)) else (task :: any)[way](f, table.unpack(args)) end
			task.wait(0.1)
			return got
		end))
	end
end
local function further(n: number, ...) if n == 0 then return ... end return further(n - 1, n, ...) end
for _, way in { "spawn", "defer", "delay" } do
	for _, n in { 7999, 8000, 8020 } do
		ask(`task.{way} with {n}, some of them put before`, function()
			local got = "never ran"
			local function f(...) got = `{select("#", ...)} {select(-1, ...)}` end
			local function go(...) if way == "delay" then task.delay(0, f, ...) else (task :: any)[way](f, ...) end end
			go(further(n - 7900, table.unpack(table.create(7900, "last"))))
			task.wait(0.1)
			return got
		end)
	end
	ask(`task.{way} with 7999 nils`, function()
		local got = "never ran"
		local function f(...) got = `{select("#", ...)} {select(-1, ...)}` end
		if way == "delay" then task.delay(0, f, table.unpack({}, 1, 7996)) else (task :: any)[way](f, table.unpack({}, 1, 7996)) end
		task.wait(0.1)
		return got
	end)
end
for _, n in { 200, 7990, 7991, 7992, 7993, 7994, 7995, 7996, 7997, 7999, 8000 } do
	ask(`an event with {n}`, told(function()
		local got, e = "never came", Instance.new("BindableEvent")
		e.Event:Connect(function(...) got = `{select("#", ...)} {select(-1, ...)}` end)
		local args = table.create(n, 1); args[n] = "last"
		e:Fire(table.unpack(args)); task.wait(0.1)
		return got
	end))
end

local ran = {}
local callable = setmetatable({}, { __call = function(_, ...) table.insert(ran, `called with {select("#", ...)}`) end })
local function old(name, f)
	ask(name, told(function() table.clear(ran); local r = table.pack(pcall(f)); task.wait(0.3); table.insert(ran, 1, `{r[1]} {show(r[2])}`); return table.concat(ran, ", ") end))
end
local function runs(...) table.insert(ran, `ran with {select("#", ...)}`) end
old("spawn()", function() return (spawn :: any)() end)
old("spawn(nil)", function() return (spawn :: any)(nil) end)
old("spawn(1)", function() return (spawn :: any)(1) end)
old("spawn(a string)", function() return (spawn :: any)("x") end)
old("spawn(a table)", function() return (spawn :: any)({}) end)
old("spawn(a callable table)", function() return (spawn :: any)(callable) end)
old("spawn(f, 1)", function() return (spawn :: any)(runs, 1) end)
old("spawn(a thread)", function() return (spawn :: any)(coroutine.create(runs)) end)
old("delay()", function() return (delay :: any)() end)
old("delay(0)", function() return (delay :: any)(0) end)
old("delay(f)", function() return (delay :: any)(runs) end)
old("delay(0, nil)", function() return (delay :: any)(0, nil) end)
old("delay(0, 1)", function() return (delay :: any)(0, 1) end)
old("delay(0, a callable table)", function() return (delay :: any)(0, callable) end)
old("delay(nil, f)", function() return (delay :: any)(nil, runs) end)
old("delay(\"0.1\", f)", function() return (delay :: any)("0.1", runs) end)
old("delay(\"x\", f)", function() return (delay :: any)("x", runs) end)
old("delay(0, f, 1)", function() return (delay :: any)(0, runs, 1) end)
old("task.spawn(a callable table)", function() return typeof((task.spawn :: any)(callable)) end)
old("task.delay(0, a callable table)", function() return typeof((task.delay :: any)(0, callable)) end)

-- What tells of a sound that begins and ends.
local function heard(class, f)
	return function()
		local a = Instance.new(class) :: any
		local out = {}
		a.Changed:Connect(function(name) table.insert(out, `Changed {name}{if name == "IsPlaying" then ` {a.IsPlaying}` else ""}`) end)
		a:GetPropertyChangedSignal("IsPlaying"):Connect(function() table.insert(out, "its signal") end)
		if class ~= "AudioTextToSpeech" then a.Ended:Connect(function() table.insert(out, "Ended") end) end
		f(a, function(x) table.insert(out, x) end)
		task.wait(0.3)
		a:Destroy()
		-- Words can't be fetched in an execution task, and it goes on trying once they play.
		local now = table.find(out, "now")
		for k = #out, now, -1 do
			if class == "AudioTextToSpeech" and (out[k] == "Changed IsLoaded" or out[k] == "Changed TimeLength") then table.remove(out, k) end
		end
		return table.concat(out, ", ")
	end
end
local FILE = "rbxasset://sounds/action_jump.mp3"
local first = new("AudioPlayer", workspace); first.Asset = FILE
local began = os.clock(); while not first.IsReady and os.clock() - began < 5 do task.wait() end
for _, class in { "AudioPlayer", "AudioTextToSpeech" } do
	local stop = if class == "AudioPlayer" then "Stop" else "Pause"
	local function set(a) if class == "AudioPlayer" then a.Asset = FILE else a.Text = "hello" end end
	ask(`{class} plays`, heard(class, function(a, say) set(a); a.Parent = workspace; task.wait(0.1); say("now"); a:Play(); say("played") end))
	ask(`{class} plays twice and stops twice`, heard(class, function(a, say) set(a); a.Parent = workspace; task.wait(0.1); say("now"); a:Play(); a:Play(); say("played"); task.wait(0.05); say("later"); a[stop](a); a[stop](a); say("stopped") end))
	ask(`{class} plays and stops at once`, heard(class, function(a, say) set(a); a.Parent = workspace; task.wait(0.1); say("now"); a:Play(); a[stop](a); say("both") end))
	ask(`{class} without a file`, heard(class, function(a, say) a.Parent = workspace; say("now"); a:Play(); say("played"); task.wait(0.05); a[stop](a); say("stopped") end))
	ask(`{class} without a parent`, heard(class, function(a, say) set(a); say("now"); a:Play(); say("played"); task.wait(0.05); a[stop](a); say("stopped") end))
	ask(`{class} stops without having played`, heard(class, function(a, say) set(a); a.Parent = workspace; task.wait(0.1); say("now"); a[stop](a); say("stopped") end))
end
for _, way in { "both", "Changed", "its signal" } do
	ask(`AudioPlayer to its end, {way}`, function()
		local a = new("AudioPlayer", workspace); a.Asset = FILE
		local s = os.clock(); while not a.IsReady and os.clock() - s < 5 do task.wait() end
		local out = {}
		if way ~= "its signal" then a.Changed:Connect(function(n) table.insert(out, `Changed {n} {a.IsPlaying}`) end) end
		if way ~= "Changed" then a:GetPropertyChangedSignal("IsPlaying"):Connect(function() table.insert(out, `its signal {a.IsPlaying}`) end) end
		a.Ended:Connect(function() table.insert(out, "Ended") end)
		a:Play(); task.wait(a.TimeLength + 0.6)
		return table.concat(out, ", ")
	end)
end
ask("AudioPlayer AutoPlay", heard("AudioPlayer", function(a, say) a.Asset = FILE; a.AutoPlay = true; say("now"); a.Parent = workspace; say("in the tree") end))
ask("a Sound plays and stops", function() local s = new("Sound", workspace); s.SoundId = FILE; task.wait(0.2); local out = {}; s.Changed:Connect(function(n) table.insert(out, n) end); s:GetPropertyChangedSignal("Playing"):Connect(function() table.insert(out, "Playing's signal") end); s:Play(); task.wait(0.1); table.insert(out, "stop"); s:Stop(); task.wait(0.1); return table.concat(out, ", ") end)
for _, way in { "spawn", "defer", "delay" } do
	for _, n in { 7999, 8000, 8001 } do
		ask(`task.{way} of a thread that waits, with {n}`, function()
			local got = "never ran"
			local co = coroutine.create(function() local function last(...) got = `{select("#", ...)} {select(-1, ...)}` end last(coroutine.yield()) end)
			coroutine.resume(co)
			local function go(...) if way == "delay" then task.delay(0, co, ...) else (task :: any)[way](co, ...) end end
			go(further(n - 7900, table.unpack(table.create(7900, "last"))))
			task.wait(0.1)
			return got
		end)
	end
end

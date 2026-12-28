-- Rivet's Studio plugin in a playtest, in the server and in each client of
-- Rivet's stand-in for Roblox (`compiler/src/standin/`), with a made-up
-- `rivet dev` on the server's side. `tests/numbers.rs` puts it before the
-- plugin, on each side; what it keeps to of Studio's:
--
-- - only the server's copy of a plugin may use HttpService;
-- - a plugin may make 500 requests a minute;
-- - a playtest's plugins have no widget.
--
-- A place made with `rivet place --sliders` is played here too, with its own
-- scripts in the plugin's place and no `rivet dev`.
--
-- SAID is `rivet dev`'s first answer about the game's numbers.
local SAID = [==[RIVET_SAID]==]

local on_client = game:GetService("RunService"):IsClient()
local real = game
local inside = rivet_s.inside

local JSON = {}
do
	local ESCAPES = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\t"] = "\\t", ["\r"] = "\\r" }
	function JSON.write(v: any): string
		if v == nil then
			return "null"
		elseif type(v) == "number" then
			return string.format("%.17g", v)
		elseif type(v) == "string" then
			return `"{string.gsub(v, '["\\%c]', ESCAPES)}"`
		elseif type(v) ~= "table" then
			return tostring(v)
		end
		local parts = {}
		if #v > 0 or next(v) == nil then
			for _, one in ipairs(v) do
				table.insert(parts, JSON.write(one))
			end
			return `[{table.concat(parts, ",")}]`
		end
		for key, one in v do
			assert(type(key) == "string", "JSON holds a list or names, not both")
			table.insert(parts, `{JSON.write(key)}:{JSON.write(one)}`)
		end
		return `\{{table.concat(parts, ",")}}`
	end
	function JSON.read(text: string): any
		local at = 1
		local value
		local function skip()
			at = string.find(text, "[^%s]", at) or #text + 1
		end
		local function string_(): string
			local out = {}
			at += 1
			while true do
				local c = string.sub(text, at, at)
				if c == '"' then
					at += 1
					return table.concat(out)
				elseif c == "\\" then
					local e = string.sub(text, at + 1, at + 1)
					table.insert(out, ({ n = "\n", t = "\t", r = "\r" })[e] or e)
					at += 2
				else
					table.insert(out, c)
					at += 1
				end
			end
		end
		function value(): any
			skip()
			local c = string.sub(text, at, at)
			if c == "{" or c == "[" then
				local out = {}
				at += 1
				skip()
				while not string.find(string.sub(text, at, at), "[%]}]") do
					local key: any = #out + 1
					if c == "{" then
						key = string_()
						skip()
						at += 1
					end
					out[key] = value()
					skip()
					if string.sub(text, at, at) == "," then
						at += 1
						skip()
					end
				end
				at += 1
				return out
			elseif c == '"' then
				return string_()
			end
			local word = string.match(text, "^[%w%.%+%-]+", at) :: string
			at += #word
			if word == "true" then
				return true
			elseif word == "false" then
				return false
			elseif word == "null" then
				return nil
			end
			return assert(tonumber(word), word)
		end
		return value()
	end
end

-- `rivet dev`, as far as a match's plugin sees it: what `sync.rs` answers.
local dev = JSON.read(SAID)
local first = string.split(dev.values, " ")
local asked = {} -- when each request of the last minute was made
local output: any = nil

local function answer(request): any
	local path, query = string.match(request.Url, "^http://localhost:34890(/%w+)%??(.*)$")
	if path == nil then
		error("HttpError: ConnectFail", 0)
	end
	local function is(name: string): string?
		return string.match(`&{query}`, `&{name}=([^&]*)`)
	end
	local function ok(v)
		return { StatusCode = 200, Body = JSON.write(v) }
	end
	local body = if request.Body then JSON.read(request.Body) else nil
	if path == "/rivet" then
		return ok({ rivet = "0", protocol = 1, game = "numbers", dir = "/numbers", version = 1, starts = 1 })
	elseif path == "/sync" then
		task.wait(15)
		return { StatusCode = 204, Body = "" }
	elseif path == "/numbers" then
		local after, till = tonumber(is("after")) :: number, os.clock() + 15
		while dev.seq <= after do
			if os.clock() > till then
				return { StatusCode = 204, Body = "" }
			end
			task.wait()
		end
		local said = table.clone(dev)
		if tonumber(is("have")) :: number >= dev.listed then
			said.list = nil
		end
		return ok(said)
	elseif path == "/number" then
		assert(body.code == dev.code)
		local values = string.split(dev.values, " ")
		values[body.n] = string.format("%.17g", body.value)
		dev.values = table.concat(values, " ")
	elseif path == "/compare" then
		-- The other set is what the numbers were at first.
		local other = dev.held or table.concat(first, " ")
		dev.held, dev.values = dev.values, other
		dev.playing = if dev.playing == "A" then "B" else "A"
	elseif path == "/output" then
		for _, line in body.lines do
			output.Value ..= `[{line.side}] {line.text}\n`
		end
		return ok({})
	else
		error(`rivet dev has no {path}`)
	end
	dev.seq += 1
	return ok({ seq = dev.seq })
end

local signals = {}
local function signal(name: string)
	signals[name] = signals[name] or {}
	return {
		Connect = function(_, f)
			table.insert(signals[name], f)
		end,
	}
end
local function fire(name: string, ...)
	for _, f in signals[name] or {} do
		task.spawn(f, ...)
	end
end

local held = {}
local services: { [string]: any } = {
	HttpService = {
		JSONEncode = function(_, v)
			return JSON.write(v)
		end,
		JSONDecode = function(_, text)
			return JSON.read(text)
		end,
		UrlEncode = function(_, text)
			return text
		end,
		RequestAsync = function(_, request)
			if on_client then
				error("Http requests can only be executed by game server", 0)
			end
			local now = os.clock()
			while asked[1] and now - asked[1] > 60 do
				table.remove(asked, 1)
			end
			table.insert(asked, now)
			if #asked > 500 then
				error("Number of requests exceeded limit", 0)
			end
			task.wait(0.01)
			return answer(request)
		end,
	},
	RunService = {
		IsEdit = function()
			return false
		end,
		IsRunning = function()
			return true
		end,
		IsServer = function()
			return not on_client
		end,
		IsStudio = function()
			return true
		end,
		RenderStepped = if on_client then real:GetService("RunService").RenderStepped else nil,
	},
	LogService = { MessageOut = signal("said") },
	ScriptEditorService = {},
	UserInputService = {
		-- As in a game that aims with the mouse.
		MouseBehavior = Enum.MouseBehavior.LockCenter,
		MouseIconEnabled = false,
		InputBegan = signal("key"),
		GetFocusedTextBox = function()
			return nil
		end,
		IsKeyDown = function(_, key)
			return held[key.Name] == true
		end,
		GetMouseLocation = function()
			return Vector2.new(held.mouse or 0, 0)
		end,
	},
}
local studio = {
	GetService = function(_, name: string)
		if name == "CoreGui" or name == "StudioTestService" then
			error(`no {name} here`, 0)
		end
		return services[name] or real:GetService(name)
	end,
	BindToClose = function() end,
	Name = "numbers",
}

local settings_ = {}
local plugin = {
	CreateToolbar = function()
		return {
			CreateButton = function(_, name: string)
				return {
					Click = signal(name),
					SetActive = function() end,
				}
			end,
		}
	end,
	CreateDockWidgetPluginGuiAsync = function()
		error("a playtest shows no widget")
	end,
	GetSetting = function(_, name: string)
		return settings_[name]
	end,
	SetSetting = function(_, name: string, value)
		settings_[name] = value
	end,
}

local server_storage = real:GetService("ServerStorage")
local store = real:GetService("ReplicatedStorage")
if on_client then
	-- The test presses a key or a button, and drags a number's slider, by
	-- naming it in `Pressed`; what the player then sees is said in Studio's
	-- output.
	task.spawn(function()
		local pressed = store:WaitForChild("Pressed")
		pressed:GetPropertyChangedSignal("Value"):Connect(function()
			local what, on = string.match(pressed.Value, "^(%S+) ?(.*)$")
			local own = real:GetService("Players").LocalPlayer.PlayerGui
			local gui = own:FindFirstChild("RivetNumbers") or own.RivetSliders
			if what == "drag" then
				local row = gui.Panel:FindFirstChild(on, true)
				local track = row.Track
				inside.rec[track].props.AbsolutePosition = Vector2.new(100, 0)
				inside.rec[track].props.AbsoluteSize = Vector2.new(200, 22)
				local let_go = nil
				local input = {
					UserInputType = Enum.UserInputType.MouseButton1,
					UserInputState = Enum.UserInputState.Begin,
					GetPropertyChangedSignal = function()
						return {
							Connect = function(_, f)
								let_go = f
								return { Disconnect = function() end }
							end,
						}
					end,
				}
				held.mouse = 100
				inside.fire(track, "InputBegan", input)
				for x = 1, 20 do
					held.mouse = 100 + 10 * x
					task.wait(0.05)
				end
				input.UserInputState = Enum.UserInputState.End
				let_go()
			elseif what == "press" then
				-- Named twice, it is a double-click.
				for name in string.gmatch(on, "%S+") do
					inside.fire(gui.Panel:FindFirstChild(name, true), "Activated")
				end
			elseif what == "buttons" then
				local texts = {}
				for _, name in { "Keep", "Back", "Send" } do
					table.insert(texts, gui.Panel:FindFirstChild(name, true).Text)
				end
				store.Shows:FireServer(table.concat(texts, " | "))
				return
			elseif what ~= "look" then
				held.LeftShift = on == "Shift"
				fire("key", { UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode[what] })
			end
			task.wait(1)
			local rows = {}
			for _, row in gui.Panel:GetDescendants() do
				if row.Name == "Value" then
					table.insert(rows, `{row.Parent.Name}={row.Text}`)
				end
			end
			local toast = gui:FindFirstChildOfClass("TextLabel")
			local seen = if gui.Panel.Visible then "panel" elseif toast.Visible then toast.Text else "game"
			-- The panel's mouse is the player's, and the game's again after.
			local input = services.UserInputService
			local free = input.MouseBehavior == Enum.MouseBehavior.Default
			if free ~= gui.Panel.Visible or input.MouseIconEnabled ~= free then
				seen = `{seen}, with the mouse {if free then "free" else "held"}`
			end
			fire("said", `{seen}: {table.concat(rows, " ")}`, Enum.MessageType.MessageOutput)
			store.Shows:FireServer(`{seen}: {table.concat(rows, " ")}`)
		end)
	end)
else
	local folder = Instance.new("Folder")
	folder.Name = "Rivet"
	folder:SetAttribute("RivetGame", "numbers")
	folder.Parent = real:GetService("ServerScriptService")
	for name, parent in { Dev = server_storage, Output = server_storage, Pressed = store, Shown = store } do
		local value = Instance.new("StringValue")
		value.Name = name
		value.Parent = parent
	end
	output = server_storage.Output
	local shows = Instance.new("RemoteEvent")
	shows.Name = "Shows"
	shows.OnServerEvent:Connect(function(_, text: string)
		store.Shown.Value = text
	end)
	shows.Parent = store
	-- A test saves other numbers by naming them all in `Dev`.
	server_storage.Dev:GetPropertyChangedSignal("Value"):Connect(function()
		dev.values = string.split(server_storage.Dev.Value, "\n")[2]
		dev.seq += 1
	end)
end

-- Studio's colors: dark, as by default.
local function settings()
	local theme = {
		GetColor = function(): Color3
			return Color3.new(0.2, 0.2, 0.2)
		end,
	}
	return { Studio = { Theme = theme } }
end

local panel = {}
local beside = {
	WaitForChild = function()
		return panel
	end,
}
local game, script = studio, { Panel = panel, Parent = beside }
local function print(text: string)
	if output then
		output.Value ..= `{text}\n`
	end
end
local function require(module)
	assert(module == panel)
	return (function() RIVET_PANEL end)()
end

--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 146 235 147 236 148 237 149 238 150 239 151 240 152 242 153 243 154 244 155 245 156 246 157 247 158 248 159 249 160 252 161 253 163 252 164 256 165 257 166 258 167 259 168 260 172 256 173 267 174 268 178 269 182 270 186 271 188 267 189 274 191 275 195 276 202 277 206 278 207 279 211 0", {"main.rivet", 0}, debug.info(1, "l") - 8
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
	local function trace(message: any): string
		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)
			return if at then `{at}: ` else nil
		end)
		local out = { text }
		local level = 2
		while true do
			local s, l, name = debug.info(level, "sln")
			if s == nil then
				break
			end
			local at = s == source and place(l)
			if at then
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end
			level += 1
		end
		return table.concat(out, "\n")
	end
	-- The last remote calls the server heard, for a stop to name: who sent
	-- what, in order. `how` says how to write each value: an Instance by its
	-- place, an enum's case, a string in quotes.
	local heard, at, hearing = {}, 0, setmetatable({}, { __mode = "k" })
	function rivet_heard(player: Player, name: string, how: string, ...: any)
		local call = { os.clock(), player, name, how, table.pack(...) }
		at = at % 12 + 1
		heard[at] = call
		hearing[coroutine.running()] = call
	end
	local function said(v: any, how: string): string
		if v == nil then
			return "nil"
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "e" then
			return `.{v}`
		elseif how == "s" then
			return string.format("%q", v)
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		end
		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end
	local function call_text(call: { any }): string
		local values = {}
		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end
		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
	end
	local slow, begin, finish = {}, debug.profilebegin, debug.profileend
	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?
	): (...any) -> ()
		return function(...)
			local t = 0
			if timed then
				if begin then
					begin(started)
				end
				t = os.clock()
			end
			local ok, message = xpcall(f, trace, ...)
			if timed then
				local took = os.clock() - t
				if finish then
					finish()
				end
				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms in one go (a frame has 16.7 ms)`)
				end
			end
			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end
				local text = `{message}\n  in the {started}`
				local this = hearing[coroutine.running()]
				if this ~= nil and string.sub(started, 1, 6) == "remote" then
					text ..= `, sent by {call_text(this)}`
				end
				if at > 0 then
					text ..= "\n  the last calls the server heard, oldest first:"
					local now = os.clock()
					for k = 1, 12 do
						local call = heard[(at + k - 1) % 12 + 1]
						if call ~= nil then
							text ..= `\n    {call_text(call)}, {string.format("%.1f", now - call[1])} s before`
						end
					end
				end
				error(text, 0)
			end
		end
	end
end
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_status = rivet_remotes:WaitForChild("status")
local remote_shout = rivet_remotes:WaitForChild("shout")
local remote_knocked = rivet_remotes:WaitForChild("knocked")
local status_label = Instance.new("TextLabel")
status_label.Size = UDim2.new(0, 420, 0, 36)
status_label.Position = UDim2.new(0.5, -210, 0, 12)
status_label.BackgroundTransparency = 0.4
status_label.TextScaled = true
status_label.Text = "Joining"
local shout_label = Instance.new("TextLabel")
shout_label.Size = UDim2.new(0, 600, 0, 60)
shout_label.Position = UDim2.new(0.5, -300, 0.3, 0)
shout_label.BackgroundTransparency = 1
shout_label.TextScaled = true
shout_label.TextColor3 = Color3.fromRGB(255, 255, 255)
shout_label.TextStrokeTransparency = 0
shout_label.Text = ""
local function status(text: string)
	status_label.Text = text
end
remote_status.OnClientEvent:Connect(rivet_thread("remote `status`", status, true))
local function shout(text: string)
	shout_label.Text = text
	task.delay(3, rivet_thread("`after` at main.rivet:258", function()
		if shout_label.Text == text then
			shout_label.Text = ""
		end
	end, true))
end
remote_shout.OnClientEvent:Connect(rivet_thread("remote `shout`", shout, true))
@native local function knocked(push: vector)
	local player = Players.LocalPlayer
	if player == nil then
		return
	end
	local character = player.Character
	if character == nil then
		return
	end
	local root = character.PrimaryPart
	if root == nil then
		return
	end
	root.AssemblyLinearVelocity = push
end
remote_knocked.OnClientEvent:Connect(rivet_thread("remote `knocked`", knocked, true))
do
	local function _1()
		local player = Players.LocalPlayer
		if player == nil then
			return
		end
		local gui = player:WaitForChild("PlayerGui", 10)
		if gui ~= nil and not gui:IsA("PlayerGui") then
			gui = nil
		end
		if gui == nil then
			return
		end
		local screen = Instance.new("ScreenGui")
		screen.Name = "Lobby"
		screen.ResetOnSpawn = false
		screen.Parent = gui
		status_label.Parent = screen
		shout_label.Parent = screen
	end
	_1()
end
return nil

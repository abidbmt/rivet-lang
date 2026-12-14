--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 141 29 142 30 143 31 144 30 145 32 146 30 147 33 148 30 149 29 150 37 151 38 152 39 153 38 154 40 155 38 156 41 157 38 158 42 159 38 160 37 161 387 162 388 163 389 164 390 165 391 166 393 167 394 168 395 169 396 170 397 171 398 172 399 173 400 174 402 175 404 176 405 178 404 179 408 180 409 182 408 183 412 184 413 185 414 193 413 194 417 196 418 200 419 207 420 211 421 212 422 213 423 217 424 218 425 222 426 229 427 233 428 235 430 236 431 237 432 242 0", {"main.rivet", 0}, debug.info(1, "l") - 9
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
		return tostring(v)
	end
	local function call_text(call: { any }): string
		local values = {}
		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end
		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
	end
	local slow, begin, finish = {}, debug.profilebegin, debug.profileend
	function rivet_thread(started: string, f: (...any) -> ...any, timed: boolean?): (...any) -> ()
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
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_cast = rivet_remotes:WaitForChild("cast")
local remote_cooled = rivet_remotes:WaitForChild("cooled")
local remote_told = rivet_remotes:WaitForChild("told")
local function label(ability: string)
	if ability == "Sword" then
		return "Sword"
	elseif ability == "Fireball" then
		return "Fireball"
	else
		return "Heal"
	end
end
local function ability_named(name: string)
	if name == "Sword" then
		return "Sword"
	elseif name == "Fireball" then
		return "Fireball"
	elseif name == "Heal" then
		return "Heal"
	else
		return nil
	end
end
local bar = Instance.new("TextLabel")
bar.Size = UDim2.new(0, 480, 0, 32)
bar.Position = UDim2.new(0.5, -240, 1, -140)
bar.BackgroundTransparency = 0.4
bar.TextScaled = true
local feed = Instance.new("TextLabel")
feed.Size = UDim2.new(0, 360, 0, 28)
feed.Position = UDim2.new(0.5, -180, 0, 12)
feed.BackgroundTransparency = 1
feed.TextScaled = true
feed.TextColor3 = Color3.fromRGB(255, 255, 255)
feed.TextStrokeTransparency = 0
feed.Text = "Pick a tool with 1, 2 or 3, then click to use it"
local ready_at: {any} = {}
local function cooled(ability: string, seconds: number)
	ready_at[ability] = os.clock() + seconds
end
remote_cooled.OnClientEvent:Connect(rivet_thread("remote `cooled`", cooled, true))
local function told(text: string)
	feed.Text = text
end
remote_told.OnClientEvent:Connect(rivet_thread("remote `told`", told, true))
local function waiting(ability: string, now: number)
	local left: number = (ready_at[ability] or 0) - now
	if left <= 0 then
		return `{label(ability)} ready`
	else
		local _1 = label(ability)
		local _2 = math.ceil(left)
		if _2 * 0 ~= 0 then rivet_whole("math.ceil") end
		return `{_1} {_2}`
	end
end
do
	local function _3()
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
		screen.Name = "Arena"
		screen.ResetOnSpawn = false
		screen.Parent = gui
		bar.Parent = screen
		feed.Parent = screen
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		mouse.Button1Down:Connect(rivet_thread("`on` at main.rivet:424", function()
			local character = player.Character
			if character == nil then
				return
			end
			local tool = character:FindFirstChildOfClass("Tool")
			if tool ~= nil and not tool:IsA("Tool") then
				tool = nil
			end
			if tool == nil then
				return
			end
			local ability: string = ability_named(tool.Name)
			if ability == nil then
				return
			end
			remote_cast:FireServer(ability, mouse.Hit.Position)
		end, true))
		RunService.RenderStepped:Connect(rivet_thread("`on` at main.rivet:430", @native function(dt: number)
			local now: number = os.clock()
			bar.Text = `{waiting("Sword", now)}    {waiting("Fireball", now)}    {waiting("Heal", now)}`
		end, true))
	end
	_3()
end
return nil

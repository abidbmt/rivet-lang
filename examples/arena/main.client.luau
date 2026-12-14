--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local rivet_thread
do
	local map, files, shift = "1 0 75 29 76 30 77 31 78 30 79 32 80 30 81 33 82 30 83 29 84 37 85 38 86 39 87 38 88 40 89 38 90 41 91 38 92 42 93 38 94 37 95 387 96 388 97 389 98 390 99 391 100 393 101 394 102 395 103 396 104 397 105 398 106 399 107 400 108 402 109 404 110 405 112 404 113 408 114 409 116 408 117 412 118 413 119 414 127 413 128 417 130 418 134 419 141 420 145 421 146 422 147 423 151 424 152 425 156 426 163 427 167 428 169 430 170 431 171 432 176 0", {"main.rivet", 0}, debug.info(1, "l") - 7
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
	function rivet_thread(started: string, f: (...any) -> ...any): (...any) -> ()
		return function(...)
			local ok, message = xpcall(f, trace, ...)
			if not ok then
				error(`{message}\n  in the {started}`, 0)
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
local function label(ability)
	if ability == "Sword" then
		return "Sword"
	elseif ability == "Fireball" then
		return "Fireball"
	else
		return "Heal"
	end
end
local function ability_named(name)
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
local ready_at = {}
local function cooled(ability, seconds)
	ready_at[ability] = os.clock() + seconds
end
remote_cooled.OnClientEvent:Connect(rivet_thread("remote `cooled`", cooled))
local function told(text)
	feed.Text = text
end
remote_told.OnClientEvent:Connect(rivet_thread("remote `told`", told))
local function waiting(ability, now)
	local left = (ready_at[ability] or 0) - now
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
			local ability = ability_named(tool.Name)
			if ability == nil then
				return
			end
			remote_cast:FireServer(ability, mouse.Hit.Position)
		end))
		RunService.RenderStepped:Connect(rivet_thread("`on` at main.rivet:430", function(dt)
			local now = os.clock()
			bar.Text = `{waiting("Sword", now)}    {waiting("Fireball", now)}    {waiting("Heal", now)}`
		end))
	end
	_3()
end
return nil

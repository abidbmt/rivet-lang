--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread
do
	local map, files, shift = "1 0 71 366 72 367 73 368 74 369 75 370 76 371 77 374 78 375 80 374 81 378 83 379 87 380 94 381 99 382 103 383 104 384 105 385 107 387 108 388 110 390 116 0", {"main.rivet", 0}, debug.info(1, "l") - 7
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
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_build = rivet_remotes:WaitForChild("build")
local remote_say = rivet_remotes:WaitForChild("say")
local message = Instance.new("TextLabel")
message.Size = UDim2.new(0, 480, 0, 36)
message.Position = UDim2.new(0.5, -240, 1, -96)
message.BackgroundTransparency = 0.4
message.TextScaled = true
message.Text = "Click to place a turret (20 coins). Press R for a wall (5 coins)."
local function say(text)
	message.Text = text
end
remote_say.OnClientEvent:Connect(rivet_thread("remote `say`", say))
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
		local _2 = Instance.new("ScreenGui")
		_2.Name = "Wave"
		_2.ResetOnSpawn = false
		_2.Parent = gui
		message.Parent = _2
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		UserInputService.InputBegan:Connect(rivet_thread("`on` at main.rivet:383", function(input, typing)
			if typing then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				remote_build:FireServer("Turret", mouse.Hit.Position)
			elseif input.KeyCode == Enum.KeyCode.R then
				remote_build:FireServer("Wall", mouse.Hit.Position)
			end
		end))
	end
	_1()
end
return nil

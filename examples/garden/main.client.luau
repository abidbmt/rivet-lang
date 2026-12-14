--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local rivet_thread
do
	local map, files, shift = "1 0 74 236 75 237 76 238 77 239 78 240 79 241 80 244 81 245 82 246 83 247 84 248 85 249 86 252 87 253 89 252 90 294 92 295 96 296 103 297 107 298 108 299 109 300 113 301 114 302 115 303 117 305 118 306 120 308 122 310 124 312 126 314 128 316 134 0", {"main.rivet", 0}, debug.info(1, "l") - 7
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
local remote_tap = rivet_remotes:WaitForChild("tap")
local remote_pick = rivet_remotes:WaitForChild("pick")
local remote_buy = rivet_remotes:WaitForChild("buy")
local remote_paint = rivet_remotes:WaitForChild("paint")
local remote_say = rivet_remotes:WaitForChild("say")
local message = Instance.new("TextLabel")
message.Size = UDim2.new(0, 640, 0, 36)
message.Position = UDim2.new(0.5, -320, 1, -96)
message.BackgroundTransparency = 0.4
message.TextScaled = true
message.Text = "Loading your garden"
local help = Instance.new("TextLabel")
help.Size = UDim2.new(0, 640, 0, 24)
help.Position = UDim2.new(0.5, -320, 1, -56)
help.BackgroundTransparency = 0.6
help.TextScaled = true
help.Text = "Click your plot to plant or harvest. 1, 2, 3 pick a seed. B buys one. C paints your plot."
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
		local screen = Instance.new("ScreenGui")
		screen.Name = "Garden"
		screen.ResetOnSpawn = false
		screen.Parent = gui
		message.Parent = screen
		help.Parent = screen
		local mouse = player:GetMouse()
		if mouse == nil then
			return
		end
		UserInputService.InputBegan:Connect(rivet_thread("`on` at main.rivet:301", function(input, typing)
			if typing then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				remote_tap:FireServer(mouse.Hit.Position)
			elseif input.KeyCode == Enum.KeyCode.One then
				remote_pick:FireServer("Carrot")
			elseif input.KeyCode == Enum.KeyCode.Two then
				remote_pick:FireServer("Pumpkin")
			elseif input.KeyCode == Enum.KeyCode.Three then
				remote_pick:FireServer("Sunflower")
			elseif input.KeyCode == Enum.KeyCode.B then
				remote_buy:FireServer()
			elseif input.KeyCode == Enum.KeyCode.C then
				remote_paint:FireServer()
			end
		end))
	end
	_1()
end
return nil

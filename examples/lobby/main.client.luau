--!optimize 2
-- Written by Rivet from main.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread
do
	local map, files, shift = "1 0 71 233 72 234 73 235 74 236 75 237 76 238 77 240 78 241 79 242 80 243 81 244 82 245 83 246 84 247 85 250 86 251 88 250 89 254 90 255 91 256 92 257 93 258 97 254 98 265 99 266 103 267 107 268 111 269 113 265 114 272 116 273 120 274 127 275 131 276 132 277 136 0", {"main.rivet", 0}, debug.info(1, "l") - 6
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
local function status(text)
	status_label.Text = text
end
remote_status.OnClientEvent:Connect(rivet_thread("remote `status`", status))
local function shout(text)
	shout_label.Text = text
	task.delay(3, rivet_thread("`after` at main.rivet:256", function()
		if shout_label.Text == text then
			shout_label.Text = ""
		end
	end))
end
remote_shout.OnClientEvent:Connect(rivet_thread("remote `shout`", shout))
local function knocked(push)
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
remote_knocked.OnClientEvent:Connect(rivet_thread("remote `knocked`", knocked))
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

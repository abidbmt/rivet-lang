--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from poses.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local RunService = game:GetService("RunService")
local rivet_thread

do
	local map, files, shift = "1 0 547 32 548 33 549 34 550 35 554 0", {"poses.rivet", 0}, debug.info(1, "l") - 9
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

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end

	-- On Roblox, a stop's first line (its Rivet place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil

	pcall(function()
		local service = game:GetService("LogService")

		if service.Warn ~= nil then
			logs = service
		end
	end)

	local slow, begin, finish = {}, debug.profilebegin, debug.profileend

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

			if timed then
				local took = os.clock() - t

				if finish then
					finish()
				end

				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					local ms = string.format("%.1f", took * 1000)

					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end

			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end

				local text = `{message}\n  in the {started}`
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_input_Body_grab = rivet_remotes:WaitForChild("input Body.grab")
local remote_input_Body_reload = rivet_remotes:WaitForChild("input Body.reload")
local remote_input_Body_poses = rivet_remotes:WaitForChild("input Body poses")
local remote_input_Body_poses_stream = rivet_remotes:WaitForChild("input Body poses~")

local rivet_touch_column: Frame? = nil

local function rivet_touch_button(text: string, binding: InputBinding)
	local column = rivet_touch_column

	if column == nil then
		local input = game:GetService("UserInputService")
		local player = game:GetService("Players").LocalPlayer

		local gui = player and player:WaitForChild("PlayerGui", math.huge)

		if gui == nil then
			return
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "Rivet touch"
		screen.ResetOnSpawn = false

		screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch

		input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			screen.Enabled = input.PreferredInput == Enum.PreferredInput.Touch
		end)

		-- A column at the right, above Roblox's jump button, each button
		-- a seventh of the screen's height across.
		column = Instance.new("Frame")
		column.Name = "Buttons"
		column.AnchorPoint = Vector2.new(1, 1)
		column.Position = UDim2.new(1, -16, 0.6, 0)
		column.Size = UDim2.new(0.15, 0, 0.6, 0)
		column.SizeConstraint = Enum.SizeConstraint.RelativeYY
		column.BackgroundTransparency = 1
		local list = Instance.new("UIListLayout")
		list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0.03, 0)
		list.Parent = column
		column.Parent = screen
		screen.Parent = gui
		rivet_touch_column = column
	end

	local button = Instance.new("TextButton")
	button.Name = text
	button.Text = text
	button.LayoutOrder = -#column:GetChildren()
	button.Size = UDim2.new(1, 0, 1, 0)
	button.BackgroundColor3 = Color3.new(0, 0, 0)
	button.BackgroundTransparency = 0.45
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = button
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.15, 0)
	pad.PaddingRight = UDim.new(0.15, 0)
	pad.Parent = button
	button.Parent = column
	binding.UIButton = button
end

-- A headset's controllers report as a gamepad, so while one is worn an
-- action with a `vr:` button has that bound in place of its gamepad's.
local rivet_vr = game:GetService("VRService")

local function rivet_pad(keys): boolean
	for _, v in keys do
		if typeof(v) == "EnumItem" and ((v.Value >= 1000 and v.Value <= 1025) or (v.Value >= 1051 and v.Value <= 1056)) then
			return true
		end
	end

	return false
end

local function rivet_input(name: string, actions: { any }, before: (() -> ())?)
	local context = Instance.new("InputContext")
	context.Name = name

	local out = {}

	-- Where the server hears a head or hand, it goes before each press.
	local function fire(remote, ...)
		if before ~= nil then
			before()
		end

		remote:FireServer(...)
	end

	for _, a in actions do
		local action = Instance.new("InputAction")
		action.Name = a[1]
		action.Type = Enum.InputActionType[a[2]]

		local pad, vr = {}, {}

		for _, keys in a[3] do
			local binding = Instance.new("InputBinding")

			for k, v in keys do
				binding[k] = v
			end

			binding.Parent = action

			if a[7] ~= nil and rivet_pad(keys) then
				table.insert(pad, binding)
			end
		end

		-- `vr: nil` is `false`: no button while a headset is worn.
		if a[7] ~= nil then
			if a[7] then
				local binding = Instance.new("InputBinding")

				binding.Name = "VR"

				for k, v in a[7] do
					binding[k] = v
				end

				table.insert(vr, binding)
			end

			local function worn()
				for _, b in pad do
					b.Parent = if rivet_vr.VREnabled then nil else action
				end

				for _, b in vr do
					b.Parent = if rivet_vr.VREnabled then action else nil
				end
			end

			worn()
			rivet_vr:GetPropertyChangedSignal("VREnabled"):Connect(worn)
		end

		if a[4] ~= nil then
			local binding = Instance.new("InputBinding")
			binding.Name = "Touch"
			binding.Parent = action
			task.spawn(rivet_touch_button, a[4], binding)
		end

		action.Parent = context
		out[a[1]] = action

		local hears, remote = a[5], a[6]

		if remote ~= nil then
			if hears == "presses" then
				action.Pressed:Connect(function()
					fire(remote)
				end)
			elseif hears == "releases" then
				action.Released:Connect(function()
					fire(remote)
				end)
			elseif a[2] == "Bool" then
				action.StateChanged:Connect(function(v)
					fire(remote, v == true)
				end)
			else
				local last, waiting = -1, false

				local function send()
					waiting = false
					last = os.clock()
					remote:FireServer(action:GetState())
				end

				action.StateChanged:Connect(function()
					if waiting then
						return
					end

					local wait = last + 0.05 - os.clock()

					if wait <= 0 then
						send()
					else
						waiting = true
						task.delay(wait, send)
					end
				end)
			end
		end
	end

	context.Parent = game:GetService("ReplicatedStorage")
	return context, out
end

local rivet_pose_vr = game:GetService("VRService")

local rivet_pose_input = game:GetService("UserInputService")

local function rivet_pose(track: Enum.UserCFrame): CFrame
	local camera = workspace.CurrentCamera

	if rivet_pose_vr.VREnabled and rivet_pose_vr:GetUserCFrameEnabled(track) then
		local o = rivet_pose_vr:GetUserCFrame(track)
		return camera.CFrame * (o.Rotation + o.Position * camera.HeadScale)
	end

	local view = camera.CFrame

	if track == Enum.UserCFrame.Head then
		return view
	elseif track == Enum.UserCFrame.LeftHand then
		return view * CFrame.new(-0.9, -1, -1.6)
	end

	local ray

	if rivet_pose_input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local mouse = rivet_pose_input:GetMouseLocation()
		ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	else
		local size = camera.ViewportSize
		ray = camera:ViewportPointToRay(size.X / 2, size.Y / 2)
	end

	local at = ray.Origin + ray.Direction * 2.2 - view.UpVector * 0.5
	return CFrame.lookAt(at, ray.Origin + ray.Direction * 200)
end

local function rivet_moved(a: CFrame, b: CFrame?): boolean
	return b == nil
		or (a.Position - b.Position).Magnitude > 0.01
		or a.LookVector:Dot(b.LookVector) < 0.99995
		or a.UpVector:Dot(b.UpVector) < 0.99995
end

local function rivet_poses(defs: { any }, sure: RemoteEvent?, stream: UnreliableRemoteEvent?)
	local out = {}

	local heard = {}

	for _, d in defs do
		local track = Enum.UserCFrame[d[2]]
		local pose = {}
		local list = {}

		local watching = false

		function pose.GetState(_)
			return rivet_pose(track)
		end

		local changed = {}

		function changed.Connect(_, f)
			local c = { Connected = true }

			function c.Disconnect()
				c.Connected = false
			end

			table.insert(list, { c, f })

			if not watching then
				watching = true

				local was = nil

				game:GetService("RunService").RenderStepped:Connect(function()
					local now = rivet_pose(track)

					if not rivet_moved(now, was) then
						return
					end

					was = now

					for _, h in table.clone(list) do
						if h[1].Connected then
							task.spawn(h[2], now)
						end
					end
				end)
			end

			return c
		end

		pose.StateChanged = changed

		out[d[1]] = pose

		if d[3] then
			table.insert(heard, track)
		end
	end

	if sure == nil or stream == nil or #heard == 0 then
		return out, nil
	end

	local n, sent, last = 0, {}, -1

	local function now()
		local v = table.create(#heard)

		for i, track in heard do
			v[i] = rivet_pose(track)
		end

		return v
	end

	game:GetService("RunService").Heartbeat:Connect(function()
		local clock = os.clock()

		if clock - last < 0.05 then
			return
		end

		local v = now()

		local moved = false

		for i, cf in v do
			if rivet_moved(cf, sent[i]) then
				moved = true
				break
			end
		end

		if moved then
			last = clock
			n += 1
			sent = v
			stream:FireServer(n, table.unpack(v))
		end
	end)

	return out, function()
		n += 1
		sent = now()
		sure:FireServer(n, table.unpack(sent))
	end
end

local input_Body_poses, input_Body_before = rivet_poses({
	{ "head", "Head", false },
	{ "right", "RightHand", true },
	{ "left", "LeftHand", false },
}, remote_input_Body_poses, remote_input_Body_poses_stream)

local input_Body, input_Body_actions = rivet_input("Body", {
	{ "grab", "Bool", { { KeyCode = Enum.KeyCode.MouseLeftButton }, { KeyCode = Enum.KeyCode.ButtonR2 } }, "Grab", "presses", remote_input_Body_grab, { KeyCode = Enum.KeyCode.ButtonR1 } },
	{ "reload", "Bool", { { KeyCode = Enum.KeyCode.R }, { KeyCode = Enum.KeyCode.ButtonX } }, "Reload", "presses", remote_input_Body_reload, false },
}, input_Body_before)

for k, v in input_Body_poses do input_Body_actions[k] = v end

do
	RunService.RenderStepped:Connect(rivet_thread("`on` at poses.rivet:33", @native function()
		local hand: CFrame = input_Body_actions.right:GetState()
		print(hand.Position.X)
	end, true))
end

return nil

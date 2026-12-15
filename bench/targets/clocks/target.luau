-- By hand: the labels made once, and one Heartbeat handler that reads the server's time once a
-- frame, works out each label's text, and sets it only when it changed, as careful code does.
local function clock(seconds: number, places: number): string
	if places > 0 then
		local scale = 10 ^ places
		local ticks = math.floor(math.max(seconds, 0) * scale + 1e-6)
		return string.format(`%s.%0{places}d`, clock(ticks // scale, 0), ticks % scale)
	end

	local whole = math.floor(math.max(seconds, 0) + 1e-6)

	if whole < 3600 then
		return string.format("%d:%02d", whole // 60, whole % 60)
	end

	return string.format("%d:%02d:%02d", whole // 3600, whole // 60 % 60, whole % 60)
end

local function board(holder: Instance, count: number): Frame
	local now = workspace:GetServerTimeNow()
	local ends = now + 180
	local root = Instance.new("Frame")
	local left = Instance.new("TextLabel")
	left.Parent = root
	local names, starts, labels, shown = {}, {}, {}, {}

	for i = 1, count do
		names[i] = `Climber {i}`
		starts[i] = now - i * 1.5
		local label = Instance.new("TextLabel")
		label.Parent = root
		labels[i] = label
	end

	local shown_left = nil

	local function frame()
		local now = workspace:GetServerTimeNow()
		local text = clock(math.ceil(ends - now - 1e-6), 0) .. " left"

		if text ~= shown_left then
			shown_left = text
			left.Text = text
		end

		for i = 1, count do
			local text = names[i] .. " " .. clock(now - starts[i], 1)

			if text ~= shown[i] then
				shown[i] = text
				labels[i].Text = text
			end
		end
	end

	frame()
	game:GetService("RunService").Heartbeat:Connect(frame)
	root.Parent = holder
	return root
end

return { board = board }

-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_clock: number? = nil

local rivet_shows = {
	rivet_set(), -- the clock
}

game:GetService("RunService").PreRender:Connect(rivet_thread("screens", @native function()
	local from = os.clock()
	rivet_clock = workspace:GetServerTimeNow()
	rivet_show(rivet_shows[1])
	rivet_clock = nil
	rivet_spend(os.clock() - from)
end, true, function() rivet_clock = nil end))

local round: number = 1
local asked: number = 0

local function announce(text: string)
	asked += 1
	return `{text} ({asked})`
end

local function since(start: number)
	local _1 = math.floor((rivet_clock or workspace:GetServerTimeNow()) - start)
	if _1 * 0 ~= 0 then rivet_whole("math.floor") end
	return _1
end

local function label(text: string, text_get, text_sets)
	local _2 = Instance.new("TextLabel")

	local function _3()
		local text: string = if text_get then text_get() else text
		_2.Text = text
	end

	rivet_follow_given(_2, _3, text_sets)
	_2.TextScaled = true
	return _2
end

local function lines(texts: {any})
	local _4 = Instance.new("TextLabel")
	_4.Text = table.concat(texts, ", ")
	return _4
end

local function banner()
	local title: string = announce(`Round {round}`)
	local opened: number = (rivet_clock or workspace:GetServerTimeNow())
	local frame = Instance.new("Frame")
	frame.Name = "Banner"

	do
		do
			local _5 = Instance.new("TextLabel")
			_5.Text = title
			_5.Parent = frame
		end

		label(announce(`Round {round}`)).Parent = frame
		lines({"Money", `Round {round}`}).Parent = frame

		local function _6()
			return `Open for {since(opened)}s`
		end

		label(_6(), _6, { rivet_shows[1] }).Parent = frame
	end

	return frame
end

do
	local function _7()
		local gui = rivet_wait_kids(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"), "PlayerGui", "PlayerGui", "set-once.rivet:34")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Hud"

		do
			banner().Parent = screengui
		end

		screengui.Parent = gui

		task.delay(60, rivet_thread("`after` at set-once.rivet:40", function()
			round += 1
		end, true))
	end

	_7()
end

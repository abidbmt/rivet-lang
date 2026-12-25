-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_shows = {
	rivet_set(), -- round
	rivet_set(), -- Logbook.money
	rivet_set(), -- Logbook.owned
	rivet_set(), -- the entries of every Set[Plane]
}

local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_buy = rivet_remotes:WaitForChild("buy")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.buy(a1)
		local out, at = buffer.create(1), 0
		buffer.writeu8(out, at, a1)
		return out
	end
end

local Logbook = rivet_mine("Logbook", function()
	return {money = 300, owned = {[0] = true}}
end, {
	{"money", "int", nil},
	{"owned", {key = {cases = {"Trainer", "Jet"}}, set = true}, nil},
}, rivet_shows[2], rivet_shows[3], rivet_shows[4])

local named

local function rivet_text_Plane(value: number)
	if value == 0 then
		return "Trainer"
	else
		return "Jet"
	end
end

local round: number = 1

local function label(text: string, size: UDim2, text_get, text_sets)
	local _1 = Instance.new("TextLabel")

	local function _2()
		local text: string = if text_get then text_get() else text
		_1.Text = text
	end

	rivet_follow_given(_1, _2, text_sets)
	_1.Size = size
	_1.TextScaled = true
	return _1
end

local function stat(name: string, value: number, value_get, value_sets)
	local function _3()
		local value: number = if value_get then value_get() else value
		return `{name}: {value}`
	end

	return label(_3(), UDim2.new(1, 0, 0, 30), _3, value_sets)
end

local function plane_row(plane: number)
	local function owned_get()
		return Logbook.record.owned[plane] ~= nil
	end

	local frame = Instance.new("Frame")
	frame.Name = rivet_text_Plane(plane)

	do
		local function _4(part: number)
			if part == 1 then
				label("Fly", UDim2.new(0, 100, 0, 44)).Parent = frame
			else
				local button = Instance.new("TextButton")
				button.Text = "Buy"
				button.Size = UDim2.new(0, 100, 0, 44)
				button.Parent = frame

				button.Activated:Connect(rivet_thread("`on` at screens-given.rivet:46", function()
					local _5 = buffer.create(1)
					buffer.writeu8(_5, 0, plane)
					remote_buy:FireServer(_5)
				end, true))
			end
		end

		local function _6()
			local owned: boolean = owned_get()
			return if owned then 1 else 0
		end

		rivet_part(frame, _6, _4, rivet_shows[3], rivet_shows[4])
	end

	return frame
end

local function hud()
	local frame_ = Instance.new("Frame")
	frame_.Name = "Hud"

	do
		local function _7()
			return `Round {round}`
		end

		label(_7(), UDim2.new(1, 0, 0, 30), _7, { rivet_shows[1] }).Parent = frame_

		local function _8()
			return Logbook.record.money
		end

		stat("Money", _8(), _8, { rivet_shows[2] }).Parent = frame_
		plane_row(1).Parent = frame_
	end

	return frame_
end

local function dial(red, name, red_get, red_sets, name_get, name_sets)
	local function word_times_get()
		local name = if name_get then name_get() else name
		return name
	end

	local function word_get()
		local word_times = word_times_get()
		return word_times[1]
	end

	local function times_get()
		local word_times = word_times_get()
		return word_times[2]
	end

	local function ends_get()
		local times: number = times_get()
		return {times, times * 2}
	end

	local function x_twice_get()
		local ends = ends_get()
		return ends
	end

	local x_twice = x_twice_get()

	local function twice_get()
		local x_twice = x_twice_get()
		return x_twice[2]
	end

	local _9 = Instance.new("TextLabel")

	local function _10()
		local red = if red_get then red_get() else red
		local word: string = word_get()
		local times: number = times_get()
		local twice: number = twice_get()
		local low_high = red

		if low_high ~= nil then
			local low: number = low_high[1]
			local high: number = low_high[2]
			_9.Text = `{word} x{times}, x{twice}: red from {low} to {high}`
		else
			_9.Text = `{word} x{times}`
		end
	end

	rivet_follow_given(_9, _10, rivet_given({}, red_sets, name_sets))
	_9.Size = UDim2.new(0.9, 0, 0, 40)
	_9.TextScaled = true
	return _9
end

local function dials()
	local frame__ = Instance.new("Frame")
	frame__.Name = "Dials"
	frame__.Size = UDim2.new(1, 0, 1, 0)

	do
		do
			local _11 = Instance.new("UIListLayout")
			_11.HorizontalAlignment = Enum.HorizontalAlignment.Center
			_11.VerticalAlignment = Enum.VerticalAlignment.Center
			_11.SortOrder = Enum.SortOrder.LayoutOrder
			_11.Parent = frame__
		end

		local function _12()
			return {round, 9}
		end

		dial(_12(), {"rpm", 1}, _12, { rivet_shows[1] }).Parent = frame__

		local function _13()
			return if round > 1 then {round, 8} else nil
		end

		local function _14()
			return {"km/h", round + 1}
		end

		dial(_13(), _14(), _13, { rivet_shows[1] }, _14, { rivet_shows[1] }).Parent = frame__

		local function _15()
			return {named(round)}
		end

		dial(nil, _15(), nil, nil, _15, { rivet_shows[1] }).Parent = frame__
	end

	return frame__
end

function named(times: number)
	return "turns", times * 10
end

do
	local function _16()
		local gui = rivet_wait_kids(Players.LocalPlayer or error("`Players.LocalPlayer` is nil"), "PlayerGui", "PlayerGui", "screens-given.rivet:88")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Hud"

		do
			hud().Parent = screengui
		end

		screengui.Parent = gui

		task.delay(60, rivet_thread("`after` at screens-given.rivet:94", function()
			round += 1
			rivet_show(rivet_shows[1])
		end, true))
	end

	_16()
end

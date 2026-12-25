-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_clock: number? = nil

local rivet_ticks: { { { any } } } = { { {}, {}, {} }, { {}, {}, {} } }
local rivet_tick_names = { "`Text` at screens-off.rivet:35", "`Volume` at screens-off.rivet:52" }

local rivet_shows = {
	rivet_set(), -- the clock
}

rivet_clocked = rivet_shows[1]

game:GetService("RunService").PreRender:Connect(rivet_thread("screens", @native function()
	local from = os.clock()
	rivet_clock = workspace:GetServerTimeNow()
	rivet_show(rivet_always)
	rivet_frame()
	rivet_clock = nil
	rivet_spend(os.clock() - from)
end, true, function() rivet_clock = nil end))

local began: number = (rivet_clock or workspace:GetServerTimeNow())

@native local function age()
	return (rivet_clock or workspace:GetServerTimeNow()) - began
end

@native local function near(n: number)
	local out: {any} = {}
	local _1 = math.floor(n)
	if _1 * 0 ~= 0 then rivet_whole("math.floor") end

	for i = 1, _1 do
		table.insert(out, i)
	end

	return out
end

local seen: number = 0

local function label(text: string, text_get, text_sets)
	local _2 = Instance.new("TextLabel")

	local function _3()
		local text: string = if text_get then text_get() else text
		_2.Text = text
	end

	rivet_follow_given(_2, _3, text_sets)
	return _2
end

local function hum(volume: number)
	local _4 = Instance.new("Sound")
	_4.Volume = volume
	return _4
end

table.insert(rivet_tick_runs, @native function(_5: { { any } })
	local _6, _7 = _5[1], _5[2]

	for _8 = #_6, 1, -1 do
		local _10 = math.round(age()) + 0
		if _10 * 0 ~= 0 then rivet_whole("math.round") end
		local _9 = `{_10}`

		if _9 ~= _7[_8] then
			_7[_8] = _9
			_6[_8].Text = _9
		end
	end
end)

table.insert(rivet_tick_runs, @native function(_11: { { any } })
	local _12, _13 = _11[1], _11[2]

	for _14 = #_12, 1, -1 do
		local _15 = math.min(age(), 1)

		if _15 ~= _13[_14] then
			_13[_14] = _15
			_12[_14].Volume = _15
		end
	end
end)

local function window()
	local screengui = Instance.new("ScreenGui")
	screengui.Name = "Window"
	screengui.Enabled = false

	do
		do
			local _16 = Instance.new("TextLabel")
			local _18 = math.round(age()) + 0
			if _18 * 0 ~= 0 then rivet_whole("math.round") end
			local _17 = `{_18}`
			_16.Text = _17
			rivet_wait_row(rivet_tick(rivet_ticks[1], _16, _17), 1)
			_16.Parent = screengui
		end

		local function _19()
			local _20 = math.round(age()) + 0
			if _20 * 0 ~= 0 then rivet_whole("math.round") end
			return `{_20}`
		end

		label(_19(), _19, { rivet_shows[1] }).Parent = screengui
		local frame = Instance.new("Frame")
		frame.Name = "Rows"

		do
			@native local function _21()
				local function _22(i: number, _23)
					do
						local _24 = Instance.new("TextLabel")
						_24.Name = `Row{i}`
						_24.Text = `{i}`
						_24.Parent = frame
						rivet_made(_23, _24)
					end
				end

				for _, i: number in near(age()) do
					rivet_row(i, _22)
				end
			end

			rivet_rows(frame, _21, true, "deep", "`for` at screens-off.rivet:39", rivet_shows[1])
		end

		frame.Parent = screengui
		local frame_ = Instance.new("Frame")

		do
			local function _25(part: number)
				if part == 1 then
					do
						local _26 = Instance.new("TextLabel")
						_26.Text = "late"
						_26.Parent = frame_
					end
				end
			end

			local function _27()
				return if age() > 10 then 1 else 0
			end

			rivet_part(frame_, _27, _25, rivet_shows[1])
		end

		frame_.Parent = screengui
		hum(math.min(age(), 1)).Parent = screengui

		do
			local _28 = Instance.new("Sound")
			local _29 = math.min(age(), 1)
			_28.Volume = _29
			rivet_tick(rivet_ticks[2], _28, _29)
			_28.Parent = screengui
		end

		local frame__ = Instance.new("Frame")

		do
			local function _30(part_: number)
				if part_ == 1 then
					seen += 1

					do
						local _31 = Instance.new("TextLabel")
						_31.Text = "later"
						_31.Parent = frame__
					end
				end
			end

			local function _32()
				return if age() > 20 then 1 else 0
			end

			rivet_part(frame__, _32, _30, rivet_always)
		end

		frame__.Parent = screengui
	end

	return screengui
end

do
	local function _33()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "screens-off.rivet:65")

		if gui == nil then
			return
		end

		local shown = window()
		shown.Parent = gui

		shown:GetPropertyChangedSignal("Enabled"):Connect(rivet_thread("`on` at screens-off.rivet:69", function()
			local rows = rivet_look(shown):FindFirstChild("Rows")

			if rows == nil then
				return
			end

			rivet_logs:Output("{rows.GetChildren().len()} rows, {seen}", { ["rows.GetChildren().len()"] = #rivet_look(rows):GetChildren(), seen = seen })
		end, true))

		shown.Enabled = true
	end

	_33()
end

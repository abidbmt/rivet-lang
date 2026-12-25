-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local RunService = game:GetService("RunService")

local rivet_clock: number? = nil

local rivet_ticks: { { { any } } } = { { {}, {}, {} } }
local rivet_tick_names = { "`Text` at made-once.rivet:48" }
local rivet_shows = {
	false,
	rivet_set(), -- the clock
}

game:GetService("RunService").Heartbeat:Connect(rivet_thread("screens", @native function()
	local from = os.clock()
	rivet_clock = workspace:GetServerTimeNow()
	rivet_tick_all(rivet_shows[2])
	rivet_clock = nil
	rivet_spend(os.clock() - from)
end, true, function() rivet_clock = nil end))

local foes: {any} = {{name = "Rat", target = nil, health = 100}, {name = "Bat", target = nil, health = 100}}
local rat: {any} = foes[1] or rivet_past_end(foes, 1)

RunService.Heartbeat:Connect(rivet_thread("`on` at made-once.rivet:13", @native function(dt: number)
	for _, foe: {any} in foes do
		foe.health -= dt
	end
end, true))

local function worst()
	local rat_health_: number = rat.health
	return if rat_health_ < 50 then rat_health_ else nil
end

local function mark(height: number?, height_get, height_sets)
	local frame = Instance.new("Frame")

	do
		local function _1(part: number, height: number)
			if part == 1 then
				do
					local _2 = Instance.new("TextLabel")
					_2.Text = `{height}`
					_2.Parent = frame
				end
			end
		end

		local function _3()
			local height: number? = if height_get then height_get() else height
			local height: number? = height

			if height ~= nil then
				return 1, height
			else
				return 0, nil
			end
		end

		rivet_part_named(frame, _3, _1, "is", table.unpack(height_sets or {}))
	end

	return frame
end

table.insert(rivet_tick_runs, @native function(_4: { { any } })
	local _5, _6 = _4[1], _4[2]

	for _7 = #_5, 1, -1 do
		local _8 = `{rat.health}`

		if _8 ~= _6[_7] then
			_6[_7] = _8
			_5[_7].Text = _8
		end
	end
end)

@native local function board()
	local _9 = table.create(#foes)

	for _10, foe: {any} in foes do
		local _11 = foe.name
		local _12 = math.ceil(foe.health) + 0
		if _12 * 0 ~= 0 then rivet_whole("math.ceil") end
		_9[_10] = `{_11}: {_12}`
	end

	local lines: {any} = _9
	local lines_shows = rivet_set()
	table.insert(lines, "the end")
	rivet_show(lines_shows)
	local frame_ = Instance.new("Frame")

	do
		do
			local rat_health__: number = rat.health
			local health: number? = if rat_health__ < 50 then rat_health__ else nil

			if health ~= nil then
				do
					local _13 = Instance.new("TextLabel")
					_13.Text = `{health}`
					_13.Parent = frame_
				end
			end
		end

		local function _14(part_: number)
			if part_ == 1 then
				do
					local _15 = Instance.new("TextLabel")
					_15.Text = rat.name .. " is hurt"
					_15.Parent = frame_
				end
			end
		end

		local function _16()
			return if rat.health < 50 then 1 else 0
		end

		rivet_part(frame_, _16, _14, rivet_shows[2])

		do
			local _17 = {}
			local _18 = 0

			for _, foe: {any} in foes do
				if foe.health > 0 then
					_18 += 1
					_17[_18] = foe
				end
			end

			for _, foe: {any} in _17 do
				do
					local _19 = Instance.new("TextLabel")
					_19.Text = foe.name
					_19.Parent = frame_
				end
			end
		end

		do
			local _20 = Instance.new("TextLabel")
			local _21 = `{rat.health}`
			_20.Text = _21
			rivet_tick(rivet_ticks[1], _20, _21)
			_20.Parent = frame_
		end

		do
			local _22 = Instance.new("TextLabel")

			local function _23()
				_22.Text = table.concat(lines, " ")
			end

			rivet_follow(_22, _23, lines_shows)
			_22.Parent = frame_
		end
	end

	return frame_
end

board().Parent = workspace

local function _24()
	local rat_health: number = rat.health
	return if rat_health < 50 then rat_health else nil
end

mark(_24(), _24, {}).Parent = workspace

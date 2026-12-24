-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local RunService = game:GetService("RunService")

local rivet_clock: number? = nil
local rivet_ticks = { { {}, {}, {} } }

local rivet_shows = {
	false,
	rivet_set(), -- the clock
}

game:GetService("RunService").Heartbeat:Connect(@native function() rivet_clock = workspace:GetServerTimeNow() local ok, message = pcall(rivet_tick_all, rivet_shows[2]) rivet_clock = nil if not ok then error(message, 0) end end)
local foes: {any} = {{name = "Rat", target = nil, health = 100}, {name = "Bat", target = nil, health = 100}}
local rat: {any} = foes[1] or rivet_past_end(foes, 1)

RunService.Heartbeat:Connect(rivet_thread("`on` at made-once.rivet:13", @native function(dt: number)
	for _, foe: {any} in foes do
		foe.health -= dt
	end
end, true))

local function worst()
	local rat_health: number = rat.health
	return if rat_health < 50 then rat_health else nil
end

local function mark(height: number?, height_get, height_sets)
	local frame = Instance.new("Frame")

	do
		local function _1()
			local height: number? = if height_get then height_get() else height
			local height: number? = height

			if height ~= nil then
				do
					local _2 = Instance.new("TextLabel")
					_2.Text = `{height}`
					_2.Parent = frame
				end
			end
		end

		rivet_remake(frame, _1, table.unpack(height_sets or {}))
	end

	return frame
end

table.insert(rivet_tick_runs, @native function()
	local _3 = rivet_ticks[1]
	local _4, _5 = _3[1], _3[2]

	for _6 = #_4, 1, -1 do
		local _7 = `{rat.health}`

		if _7 ~= _5[_6] then
			_5[_6] = _7
			_4[_6].Text = _7
		end
	end
end)

local function board()
	local function _8(foe: {any})
		local _9 = foe.name
		local _10 = math.ceil(foe.health) + 0
		if _10 * 0 ~= 0 then rivet_whole("math.ceil") end
		return `{_9}: {_10}`
	end

	local _11 = table.create(#foes)

	for _12, _13 in foes do
		_11[_12] = _8(_13)
	end

	local lines: {any} = _11
	local lines_shows = rivet_set()
	table.insert(lines, "the end")
	rivet_show(lines_shows)
	local frame_ = Instance.new("Frame")

	do
		do
			local health: number? = worst()

			if health ~= nil then
				do
					local _14 = Instance.new("TextLabel")
					_14.Text = `{health}`
					_14.Parent = frame_
				end
			end
		end

		local function _15(part: number)
			if part == 1 then
				do
					local _16 = Instance.new("TextLabel")
					_16.Text = rat.name .. " is hurt"
					_16.Parent = frame_
				end
			end
		end

		local function _17()
			return if rat.health < 50 then 1 else 0
		end

		rivet_part(frame_, _17, _15, rivet_shows[2])

		do
			local _18 = {}
			local _19 = 0

			for _, foe: {any} in foes do
				if foe.health > 0 then
					_19 += 1
					_18[_19] = foe
				end
			end

			for _, foe: {any} in _18 do
				do
					local _20 = Instance.new("TextLabel")
					_20.Text = foe.name
					_20.Parent = frame_
				end
			end
		end

		do
			local _21 = Instance.new("TextLabel")
			local _22 = `{rat.health}`
			_21.Text = _22
			rivet_tick(rivet_ticks[1], _21, _22)
			_21.Parent = frame_
		end

		do
			local _23 = Instance.new("TextLabel")

			local function _24()
				_23.Text = table.concat(lines, " ")
			end

			rivet_follow(_23, _24, lines_shows)
			_23.Parent = frame_
		end
	end

	return frame_
end

board().Parent = workspace

local function _25()
	return worst()
end

mark(_25(), _25, {}).Parent = workspace

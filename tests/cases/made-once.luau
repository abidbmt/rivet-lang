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
	local rat_health_: number = rat.health
	return if rat_health_ < 50 then rat_health_ else nil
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

@native local function board()
	local _8 = table.create(#foes)

	for _9, foe: {any} in foes do
		local _10 = foe.name
		local _11 = math.ceil(foe.health) + 0
		if _11 * 0 ~= 0 then rivet_whole("math.ceil") end
		_8[_9] = `{_10}: {_11}`
	end

	local lines: {any} = _8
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
					local _12 = Instance.new("TextLabel")
					_12.Text = `{health}`
					_12.Parent = frame_
				end
			end
		end

		local function _13(part: number)
			if part == 1 then
				do
					local _14 = Instance.new("TextLabel")
					_14.Text = rat.name .. " is hurt"
					_14.Parent = frame_
				end
			end
		end

		local function _15()
			return if rat.health < 50 then 1 else 0
		end

		rivet_part(frame_, _15, _13, rivet_shows[2])

		do
			local _16 = {}
			local _17 = 0

			for _, foe: {any} in foes do
				if foe.health > 0 then
					_17 += 1
					_16[_17] = foe
				end
			end

			for _, foe: {any} in _16 do
				do
					local _18 = Instance.new("TextLabel")
					_18.Text = foe.name
					_18.Parent = frame_
				end
			end
		end

		do
			local _19 = Instance.new("TextLabel")
			local _20 = `{rat.health}`
			_19.Text = _20
			rivet_tick(rivet_ticks[1], _19, _20)
			_19.Parent = frame_
		end

		do
			local _21 = Instance.new("TextLabel")

			local function _22()
				_21.Text = table.concat(lines, " ")
			end

			rivet_follow(_21, _22, lines_shows)
			_21.Parent = frame_
		end
	end

	return frame_
end

board().Parent = workspace

local function _23()
	local rat_health: number = rat.health
	return if rat_health < 50 then rat_health else nil
end

mark(_23(), _23, {}).Parent = workspace

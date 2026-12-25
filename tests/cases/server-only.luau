-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Mine = rivet_entity("Mine", {"at"})
local Mine_at = Mine.at

local function rivet_add_Mine(v1)
	local free = Mine[3]
	local s = #free

	if s > 0 then
		local f = free[s]
		free[s] = nil
		s = f
	else
		s = Mine[1] + 1
		Mine[1] = s
	end

	Mine[2] += 1
	local n = (Mine[4][s] or 0) + 1
	Mine[4][s] = n
	local h = s + n * 16777216
	Mine[5][s] = h
	Mine_at[s] = v1
	return h
end

local SECRET: string = `the winning lane is {math.random(1, 4)}`
local flying = {by = {}, at = {}}
local launched: number = 0

local function launch(car: {any}, at: number)
	do
		local _1 = car[1]
		local _2 = #flying.by + 1
		flying.by[_2] = _1
		flying.at[_2] = at
	end

	launched += 1
end

@native local function fly_on(car: {any}, lap: {any})
	if not lap[1] then
		return
	end

	do
		local flying_by: {number}, flying_at: {number} = flying.by, flying.at
		local _3 = 0
		local _4 = #flying_by

		for shell = 1, _4 do
			if flying_at[shell] > car[2] - 100 then
				_3 += 1

				if _3 ~= shell then
					flying_by[_3] = flying_by[shell]
					flying_at[_3] = flying_at[shell]
				end
			end
		end

		for _5 = _4, _3 + 1, -1 do
			flying_by[_5] = nil
			flying_at[_5] = nil
		end
	end
end

@native local function hidden(car: {any})
	local near: number = 0
	local car_at: number = car[2]

	do
		local _6, Mine_at_ = Mine[5], Mine.at

		for _7 = 1, Mine[1] do
			local mine = _6[_7]

			if mine then
				local _8: number = Mine_at_[_7] - car_at

				if -5 < _8 and _8 < 5 then
					near += 1
				end
			end
		end
	end

	return near
end

@native local function step(car: {any}, lap: {any})
	local car_at_: number = car[2] + 1
	car[2] = car_at_
	local lap_server: boolean = lap[1]
	local sure: boolean = lap_server and #flying.by < 9

	if lap_server then
		launch(car, car_at_)
	end

	if lap_server and car_at_ > 3 then
		launch(car, -1)
	elseif car_at_ > 50 then
		car[2] = 0
	end

	local load: number = if lap_server then #flying.by else car[3]
	local mines: number = if not lap_server then 0 else hidden(car)
	car[3] = load + mines
	local launched_ = launched

	for i = 1, 3 do
		if not lap_server then
			continue
		end

		launched_ += i
	end

	launched = launched_
	local _9 = car[4]

	if _9 == "Crashed" and lap_server then
		local hard = car[5]
		launched += hard
	elseif _9 == "Crashed" then
		car[3] = 0
	end

	do
		local _10 = {1}
		local _11 = 0

		for _12 = 1, #_10 do
			local _ = _10[_12]

			if sure then
				rivet_logs:Output("{SECRET == \"\"} {launched}", { ["SECRET == \"\""] = tostring(SECRET == ""), launched = launched })
			end

			_11 += 1
			_10[_11] = _
		end

		for _12 = #_10, _11 + 1, -1 do
			_10[_12] = nil
		end
	end

	fly_on(car, lap)
	local car_at__: number = car[2]

	if car_at__ < 0 or not lap_server then
		return
	end

	local _ = rivet_add_Mine(car_at__)
end

local racing: {any} = {step}
local car: {any} = {2, 0, 0, "Crashed", 100}

for tick = 1, 4 do
	racing[1](car, {true, tick})
end

rivet_logs:Output("{car.at} {car.fires} {launched} {flying.len()}", { ["car.at"] = car[2], ["car.fires"] = car[3], launched = launched, ["flying.len()"] = #flying.by })

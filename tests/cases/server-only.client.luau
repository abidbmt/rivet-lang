-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function fly_on(car: {any}, lap: {any})
end

@native local function step(car: {any}, lap: {any})
	local car_at_: number = car[2] + 1
	car[2] = car_at_
	local lap_server: boolean = lap[1]
	local sure: boolean = lap_server

	if car_at_ > 50 then
		car[2] = 0
	end

	local load: number = car[3]
	car[3] = load + 0

	for i = 1, 3 do
		if not lap_server then
			continue
		end
	end

	local _1 = car[4]

	if _1 == "Crashed" then
		car[3] = 0
	end

	do
		local _2 = {1}
		local _3 = 0

		for _4 = 1, #_2 do
			local _ = _2[_4]
			_3 += 1
			_2[_3] = _
		end

		for _4 = #_2, _3 + 1, -1 do
			_2[_4] = nil
		end
	end

	fly_on(car, lap)
end

local racing: {any} = {step}

do
	local mine: {any} = {1, 0, 0, "Rolling", false}
	local racing_step = racing[1]

	for tick = 1, 3 do
		racing_step(mine, {false, tick})
	end

	rivet_logs:Output("{mine.at} {mine.fires}", { ["mine.at"] = mine[2], ["mine.fires"] = mine[3] })
end

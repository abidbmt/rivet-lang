-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function fly_on(car: {any}, lap: {any})
	if not lap.server then
		return
	end
end

@native local function step(car: {any}, lap: {any})
	local car_at_: number = car.at + 1
	car.at = car_at_
	local lap_server: boolean = lap.server
	local sure: boolean = lap_server

	if car_at_ > 50 then
		car.at = 0
	end

	local load: number = car.fires
	car.fires = load + 0

	for i = 1, 3 do
		if not lap_server then
			continue
		end
	end

	local _1 = car.doing

	if _1 == "Crashed" then
		car.fires = 0
	end

	do
		local _2 = {1}
		local _3 = 0

		for _4 = 1, #_2 do
			local _ = _2[_4]

			if true then
				_3 += 1
				_2[_3] = _
			end
		end

		for _4 = #_2, _3 + 1, -1 do
			_2[_4] = nil
		end
	end

	fly_on(car, lap)

	if car.at < 0 or not lap_server then
		return
	end
end

local racing: {any} = {step = step}

do
	local mine: {any} = {id = 1, at = 0, fires = 0, doing = "Rolling", doing_1 = false}
	local racing_step = racing.step

	for tick = 1, 3 do
		racing_step(mine, {server = false, tick = tick})
	end

	rivet_logs:Output("{mine.at} {mine.fires}", { ["mine.at"] = mine.at, ["mine.fires"] = mine.fires })
end

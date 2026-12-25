-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local road: RaycastParams = RaycastParams.new()

local function _1(car: {any})
	local car_steps: number = car[4] + 1
	car[4] = car_steps
	local dice: Random = Random.new(car_steps)
	local car_fall: number = car[3] + dice:NextNumber()
	car[3] = car_fall
	local car_player = car[1]
	local mine: boolean = car_player == Players.LocalPlayer or ((if car_player ~= nil then car_player.UserId else nil) or 0) % 2 == 0
	local hit: RaycastResult? = workspace:Raycast(car[2], Vector3.new(0, -5, 0), road)
	car[3] = car_fall + (if hit == nil and mine then workspace.Gravity / 60 else 0)
	local hit: RaycastResult? = hit

	if hit ~= nil then
		car[2] = hit.Position + hit.Normal
	end
end

local drive: {any} = {_1}
drive[1]({nil, Vector3.zero, 0, 0})

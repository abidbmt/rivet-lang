-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local road: RaycastParams = RaycastParams.new()

local function _1(car: {any})
	local car_steps: number = car.steps + 1
	car.steps = car_steps
	local dice: Random = Random.new(car_steps)
	local car_fall: number = car.fall + dice:NextNumber()
	car.fall = car_fall
	local car_player = car.player
	local mine: boolean = car_player == Players.LocalPlayer or ((if car_player ~= nil then car_player.UserId else nil) or 0) % 2 == 0
	local hit: RaycastResult? = workspace:Raycast(car.at, Vector3.new(0, -5, 0), road)
	car.fall = car_fall + (if hit == nil and mine then workspace.Gravity / 60 else 0)
	local hit: RaycastResult? = hit

	if hit ~= nil then
		car.at = hit.Position + hit.Normal
	end
end

local drive: {any} = {step = _1}
drive.step({player = nil, at = Vector3.zero, fall = 0, steps = 0})

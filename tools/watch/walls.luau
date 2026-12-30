--!nocheck
-- The mouse of `--play walls`: while the player stands with a wall at their back, the look goes once round, and then a
-- little on, so that the next way is another one. `watch.py` holds the keys in the same seconds.
local ROUND, SPEED = 4, 90 -- seconds, and degrees in each

return function(S, sides, walks: number)
	local I = S.inside
	local moved = setmetatable({}, {
		__type = "InputObject",
		__index = function(_, k)
			return ({
				UserInputType = S.Enum.UserInputType.MouseMovement, UserInputState = S.Enum.UserInputState.Change,
				Position = vector.create(640, 360, 0),
				Delta = vector.create(SPEED / 60 / 0.2, 0, 0),
			})[k]
		end,
	})
	local begun = nil

	return function()
		local side = sides.all[1]
		if side == nil or not side.started then
			return
		end
		begun = begun or I.frame()
		local at = ((I.frame() - begun) / 60 - 5) % (walks + ROUND + 1)
		if at < walks then
			return
		end
		local input = I.rec[I.methods.GetService(side.game, "UserInputService")]
		local heard = input.signals.InputChanged
		if heard ~= nil and #heard["\0list"] > 0 then
			I.on(side, function()
				heard["\0now"](moved, false)
				I.run_deferred()
			end)
		end
	end
end

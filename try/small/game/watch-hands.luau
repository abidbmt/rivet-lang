--!nocheck
-- Somebody plays here who sees the picture first (`tools/play.py`). After each line of theirs the game stands still until
-- the next one comes: the look is written down (`seen.luau`), and then so many letters that Luau can't go on before
-- somebody reads them. Nobody does before the next line lies in `hand-<n>.luau`.

local FILLS = string.rep(" ", 1000)
local TAPS = 6 -- frames that a key is down, a tenth of a second

return function(S, sides)
	local I = S.inside
	local rec = I.rec
	local lines, at, waits = 0, {}, 0
	local held, mouse = {}, nil

	local function bound(side)
		local found = {}
		for _, context in rec[side.services.ReplicatedStorage].kids do
			if rec[context].class.name == "InputContext" then
				for _, action in rec[context].kids do
					if rec[action].class.name == "InputAction" then
						for _, binding in rec[action].kids do
							if rec[binding].class.name == "InputBinding" then
								table.insert(found, {
									name = `{rec[context].props.Name}.{rec[action].props.Name}`,
									type = rec[action].props.Type,
									by = rec[binding].props,
								})
							end
						end
					end
				end
			end
		end
		return found
	end

	local function name_of(key): string?
		return if key == nil then nil else key.Name
	end

	-- `UserInputService` hears each key and button, whether an action has it or not. `taken`: a box for text had it.
	local BUTTONS = { MouseLeftButton = "MouseButton1", MouseRightButton = "MouseButton2", MouseMiddleButton = "MouseButton3" }
	local function told(side, name: string, down: boolean, taken: boolean): boolean
		local s = rec[side.services.UserInputService].signals[if down then "InputBegan" else "InputEnded"]
		if s == nil or #s["\0list"] == 0 then
			return false
		end
		local button = BUTTONS[name]
		local input = setmetatable({
			Position = vector.zero, Delta = vector.zero,
			UserInputType = S.Enum.UserInputType[button or "Keyboard"],
			UserInputState = S.Enum.UserInputState[if down then "Begin" else "End"],
			KeyCode = S.Enum.KeyCode[if button then "Unknown" else name],
		}, { __type = "InputObject", rivet_own = true })
		I.on(side, function()
			s["\0now"](input, taken)
			I.run_deferred()
		end)
		return true
	end

	-- A key goes down or up: each action that has it hears so, a walk by all the keys of its four that are down.
	local function key(side, name: string, down: boolean)
		held[name] = down or nil
		local reads = told(side, name, down, false)
		for _, one in bound(side) do
			local by = one.by
			local function far(plus, minus): number
				return (if held[name_of(plus) or ""] then 1 else 0) - (if held[name_of(minus) or ""] then 1 else 0)
			end
			if name_of(by.KeyCode) == name then
				reads = true
				sides.input(side.p, one.name, down)
			elseif name_of(by.Up) == name or name_of(by.Down) == name or name_of(by.Left) == name or name_of(by.Right) == name then
				reads = true
				local x, y = far(by.Right, by.Left), far(by.Up, by.Down)
				sides.input(side.p, one.name, if one.type == S.Enum.InputActionType.Direction1D then (if by.Up ~= nil then y else x) else S.Vector2.new(x, y))
			end
		end
		if not reads then
			print(`\1~\tno action hears {name}`)
		end
	end

	local function moved(side, x: number, y: number)
		side.mouse_went = S.Vector2.new(x, y)
		local s = rec[side.services.UserInputService].signals.InputChanged
		if s == nil or #s["\0list"] == 0 then
			return
		end
		local input = setmetatable({
			Position = vector.create(640 + x, 360 + y, 0), Delta = vector.create(x, y, 0),
			UserInputType = S.Enum.UserInputType.MouseMovement, UserInputState = S.Enum.UserInputState.Change,
			KeyCode = S.Enum.KeyCode.Unknown,
		}, { __type = "InputObject", rivet_own = true })
		I.on(side, function()
			s["\0now"](input, false)
			I.run_deferred()
		end)
	end

	S.hands_do = { key = key, moved = moved, told = told }

	-- Before each frame of the player's.
	return function(): ()
		local side = sides.all[1]
		if side == nil or not side.started or S.look_now == nil then
			return
		end
		while waits <= 0 do
			local step = table.remove(at, 1)
			if step == nil then
				S.look_now(lines)
				lines += 1
				print(`\1>\t{lines}`)
				for _ = 1, 300 do
					print("\1" .. FILLS)
				end
				at = require(`./hand-{lines}`)
			elseif step[1] == "wait" then
				waits = math.round(step[2] / I.FRAME)
			elseif step[1] == "hold" then
				key(side, step[2], true)
			elseif step[1] == "release" then
				key(side, step[2], false)
			elseif step[1] == "press" then
				key(side, step[2], true)
				table.insert(at, 1, { "release", step[2] })
				waits = TAPS
			elseif step[1] == "mouse" then
				local frames = math.max(math.round(step[4] / I.FRAME), 1)
				mouse = { step[2] / frames, step[3] / frames, frames }
				waits = frames
			elseif step[1] == "click" then
				local ok, why = pcall(sides.press, side.p, step[2])
				if not ok then
					print(`\1~\t{why}`)
				end
			end
		end
		waits -= 1
		if mouse ~= nil then
			moved(side, mouse[1], mouse[2])
			mouse[3] -= 1
			mouse = if mouse[3] > 0 then mouse else nil
		end
	end
end

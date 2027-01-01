--!nocheck
-- Somebody plays the game in a window (`tools/window.py`): after each frame what they see goes out (`seen.luau`), and what
-- their hands did since comes in. The window answers when the next frame is due, so the game runs as fast as the clock.

return function(S, sides, hands)
	local I = S.inside
	local rec = I.rec
	local out = {}
	local swap = rivet_native.swap

	-- What `seen.luau` says, without the letter that tells it from the game's own words.
	function S.says(line: string)
		table.insert(out, string.sub(line, 2))
	end

	local function camera(side)
		return rec[rec[side.services.Workspace].props.CurrentCamera].props
	end

	local function tell(i, name: string, ...)
		local s = rec[i].signals[name]
		if s ~= nil then
			s["\0now"](...)
		end
	end

	-- The button under the pointer: of several the one that is drawn last.
	local function button_at(side, x: number, y: number)
		local best, high = nil, nil
		local screens = I.methods.FindFirstChildOfClass(side.player, "PlayerGui")
		for order, screen in if screen ~= nil then rec[screen].kids else {} do
			if rec[screen].class.name ~= "ScreenGui" or not screen.Enabled then
				continue
			end
			local count = 0
			local function look(i, over)
				for _, k in rec[i].kids do
					if I.is_a(rec[k].class, "GuiObject") and k.Visible then
						local at, size = k.AbsolutePosition, k.AbsoluteSize
						local inside = x >= at.X and y >= at.Y and x < at.X + size.X and y < at.Y + size.Y
						count += 1
						local own = (screen.DisplayOrder * 1000 + order) * 1e7 + (over + k.ZIndex) * 1e4 + count
						if inside and I.is_a(rec[k].class, "GuiButton") and k.Active and k.Interactable and (high == nil or own > high) then
							best, high = k, own
						end
						if inside or not k.ClipsDescendants then
							look(k, over + k.ZIndex)
						end
					end
				end
			end
			look(screen, 0)
		end
		return best
	end

	local pointer = nil
	local function theirs(side, f)
		I.on(side, function()
			side.pressed = true
			f()
			I.run_deferred()
			side.pressed = nil
		end)
	end

	local function points(side, x: number, y: number)
		side.pointer = S.Vector2.new(x, y)
		pointer = { x, y - side.screen.top }
		theirs(side, function()
			local button = button_at(side, pointer[1], pointer[2])
			if side.over ~= button then
				if side.over ~= nil and rec[side.over] ~= nil then
					tell(side.over, "MouseLeave", x, y)
				end
				side.over = button
				if button ~= nil then
					tell(button, "MouseEnter", x, y)
				end
			end
		end)
	end

	local function clicks(side)
		theirs(side, function()
			local button = side.over
			if button == nil or rec[button] == nil then
				return
			end
			local at = side.pointer
			tell(button, "MouseButton1Down", at.X, at.Y)
			tell(button, "MouseButton1Click")
			tell(button, "MouseButton1Up", at.X, at.Y)
			tell(button, "Activated", sides.click(at), 0)
		end)
	end

	-- The wheel: how far, and away from the player is above 0.
	local function turned(side, far: number)
		local input = setmetatable({
			Position = vector.create(side.pointer.X, side.pointer.Y, far), Delta = vector.zero,
			UserInputType = S.Enum.UserInputType.MouseWheel, UserInputState = S.Enum.UserInputState.Change,
			KeyCode = S.Enum.KeyCode.Unknown,
		}, { __type = "InputObject", rivet_own = true })
		theirs(side, function()
			tell(side.services.UserInputService, "InputChanged", input, false)
		end)
	end

	local holds = nil
	local events = {}

	-- Before each frame of the player's: what their hands did.
	local function feel()
		local side = sides.all[1]
		if side == nil or not side.started then
			return
		end
		local free = rec[side.services.UserInputService].props.MouseBehavior ~= S.Enum.MouseBehavior.LockCenter
		for _, event in events do
			local what = event[1]
			if what == "k" then
				if free and event[2] == "MouseLeftButton" then
					if event[3] == "1" then
						clicks(side)
					end
				else
					sides.holds(side.p, event[2], event[3] == "1")
					hands.key(side, event[2], event[3] == "1")
				end
			elseif what == "m" then
				hands.moved(side, tonumber(event[2]), tonumber(event[3]))
			elseif what == "w" then
				turned(side, tonumber(event[2]))
			elseif what == "p" and free then
				points(side, tonumber(event[2]), tonumber(event[3]))
			end
		end
		table.clear(events)
	end

	-- After it: what they see, and then it waits for the window.
	local function shows()
		local side = sides.all[1]
		if side ~= nil and side.started then
			local held = rec[side.services.UserInputService].props.MouseBehavior.Name ~= "Default"
			if held ~= holds then
				holds = held
				table.insert(out, `g\t{if held then 1 else 0}`)
			end
		end
		table.insert(out, "A\t0\n")
		local line = swap(table.concat(out, "\n"))
		table.clear(out)
		if line == nil then
			error("nobody is at the window any more", 0)
		end
		for _, event in string.split(line, "\t") do
			if event ~= "" then
				table.insert(events, string.split(event, " "))
			end
		end
	end

	return feel, shows
end

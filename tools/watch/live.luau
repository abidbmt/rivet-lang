--!nocheck
-- Somebody plays the game in a window (`tools/window.py`): after each frame what they see goes out (`seen.luau`), and what
-- their hands did since comes in. The window answers when the next frame is due, so the game runs as fast as the clock.

return function(S, sides, hands)
	local I = S.inside
	local rec = I.rec
	local told = rivet_native.told
	-- A script's weak table then keeps what the world holds. To tell the two apart takes 30 ms, which somebody who plays sees.
	rivet_native.world_rest(math.huge)
	S.live = true -- `seen.luau` tells it all there
	-- So many frames the player's side leaves out from here on, since the last ones took too long: the next one it runs has their
	-- time as well, and the server's go on. So the game keeps to the clock, as Roblox does.
	S.left_out = 0

	-- Somebody plays on past what the test server doesn't know: only the thread that asked ends, as after any error, and the
	-- window keeps each such line for whoever mends it.
	local missed = {}
	function S.on_gap(what: string, at: string)
		local line = string.gsub(`The test server {what} ({at})`, "%c", " ")
		if missed[line] == nil then
			missed[line] = true
			print(line)
			told.tell(line)
		end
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

	-- The button or the box for text under the pointer: of several the one that is drawn last.
	local function button_at(side, x: number, y: number)
		local best, high = nil, nil
		local screens = I.methods.FindFirstChildOfClass(side.player, "PlayerGui")
		for order, screen in if screens ~= nil then rec[screens].kids else {} do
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
						local hears = I.is_a(rec[k].class, "GuiButton") and k.Active or rec[k].class.name == "TextBox" and k.TextEditable
						if inside and hears and k.Interactable and (high == nil or own > high) then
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

	local function mouse(side, kind: string, state: string)
		return setmetatable({
			Position = vector.create(pointer[1], pointer[2], 0), Delta = vector.zero,
			UserInputType = S.Enum.UserInputType[kind], UserInputState = S.Enum.UserInputState[state],
			KeyCode = S.Enum.KeyCode.Unknown,
		}, { __type = "InputObject", rivet_own = true })
	end

	local function points(side, x: number, y: number)
		side.pointer = S.Vector2.new(x, y)
		pointer = { x, y - side.screen.top }
		theirs(side, function()
			tell(side.services.UserInputService, "InputChanged", mouse(side, "MouseMovement", "Change"), false)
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

	-- The left button over the game's screens, down and up. What goes down on one button and up on another presses neither.
	local pressed = nil
	local function clicks(side, down: boolean)
		if pointer == nil then
			return
		end
		theirs(side, function()
			local button = side.over
			if button ~= nil and rec[button] == nil then
				button = nil
			end
			local at, service = side.pointer, side.services.UserInputService
			if down then
				pressed = button
				local box = side.writes
				if box ~= nil and box ~= button then
					S.hands.release(box)
				end
				local input = mouse(side, "MouseButton1", "Begin")
				if button ~= nil then
					tell(button, "InputBegan", input)
				end
				tell(service, "InputBegan", input, button ~= nil)
				if button == nil then
					return
				elseif rec[button].class.name == "TextBox" then
					S.hands.capture(button)
				else
					tell(button, "MouseButton1Down", at.X, at.Y)
				end
				return
			end
			local input = mouse(side, "MouseButton1", "End")
			tell(service, "InputEnded", input, button ~= nil)
			if button == nil then
				return
			end
			tell(button, "InputEnded", input)
			if rec[button].class.name ~= "TextBox" then
				if button == pressed then
					tell(button, "MouseButton1Click")
				end
				tell(button, "MouseButton1Up", at.X, at.Y)
				if button == pressed then
					tell(button, "Activated", sides.click(at), 0)
				end
			end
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

	-- What somebody types goes into the box that has the keyboard: letters, by `t` and their numbers, and the keys that
	-- a box knows. It says whether there is one, for then no action of the game hears the key.
	local function types(side, event): boolean
		local box = side.writes
		if box == nil or rec[box].props.CursorPosition == -1 then
			return false
		end
		local function put(text: string, at: number)
			I.set(box, rec[box], "Text", text)
			I.set(box, rec[box], "CursorPosition", at)
		end
		theirs(side, function()
			local text, at = box.Text, box.CursorPosition
			if event[1] == "t" then
				local letter = utf8.char(tonumber(event[2]) :: number)
				put(string.sub(text, 1, at - 1) .. letter .. string.sub(text, at), at + #letter)
			elseif event[3] == "0" then
				return
			elseif event[2] == "Backspace" and at > 1 then
				local from = utf8.offset(text, -1, at) or at - 1
				put(string.sub(text, 1, from - 1) .. string.sub(text, at), from)
			elseif event[2] == "Left" and at > 1 then
				put(text, utf8.offset(text, -1, at) or at - 1)
			elseif event[2] == "Right" and at <= #text then
				put(text, utf8.offset(text, 2, at) or at + 1)
			elseif event[2] == "Return" or event[2] == "Escape" then
				S.hands.release(box, event[2] == "Return")
			end
		end)
		return true
	end

	local holds, looks = nil, 0
	local events = {}

	-- Before each frame of the player's: what their hands did.
	local function feel()
		local side = sides.all[1]
		if side == nil then
			return
		end
		-- It is their place, so they may ask for what only an owner may.
		for _, game in { S.game, side.game } do
			rec[game].props.CreatorId = rec[side.player].props.UserId
		end
		if not side.started then
			return
		end
		local free = rec[side.services.UserInputService].props.MouseBehavior ~= S.Enum.MouseBehavior.LockCenter
		for _, event in events do
			local what = event[1]
			if what == "k" then
				if free and event[2] == "MouseLeftButton" then
					clicks(side, event[3] == "1")
				else
					sides.holds(side.p, event[2], event[3] == "1")
					-- A key that goes up is always heard: it may have gone down before the box had the keyboard.
					if not types(side, event) or event[3] == "0" then
						hands.key(side, event[2], event[3] == "1")
					else
						hands.told(side, event[2], true, true)
					end
				end
			elseif what == "t" or what == "e" then
				types(side, event)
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
				told.tell("g", if held then 1 else 0)
			end
		end
		told.tell("A", 0)
		-- At the start nearly all of the game waits to become machine code, and nobody plays yet: that goes best all at once.
		looks += 1
		local line = told.swap(looks > 600)
		if line == nil then
			error("nobody is at the window any more", 0)
		end
		for _, event in string.split(line, "\t") do
			if string.sub(event, 1, 2) == "z " then
				S.left_out = tonumber(string.sub(event, 3)) :: number
			elseif event ~= "" then
				table.insert(events, string.split(event, " "))
			end
		end
	end

	return feel, shows
end

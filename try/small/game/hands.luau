--!optimize 2
--!nolint
-- What a player does with their hands, as a script sees it: the actions that keys move, and the box that somebody writes
-- in. A script may move both by itself, on a server too, and there each answer was asked of real Roblox (0.753, 2026-12-30,
-- `tests/standin/acted.luau` and `focus.luau`).
return function(S)
	local I = S.inside
	local rec, get, gap, fail, fire, in_game = I.rec, I.get, I.gap, I.fail, I.fire, I.in_game
	local class_methods = I.class_methods
	I.own_sources[debug.info(1, "s")] = true
	local Vector2 = S.Vector2
	local api = {}

	-----------------------------------------------------------------------
	-- Actions
	-----------------------------------------------------------------------

	-- What each kind of action is while nobody holds anything, and what it takes.
	local AT_REST = {
		Bool = false, Direction1D = 0, Direction2D = Vector2.new(0, 0), Direction3D = vector.zero,
		ViewportPosition = Vector2.new(-1, -1),
	}
	local TAKES = {
		Bool = "bool", Direction1D = "number", Direction2D = "Vector2", Direction3D = "Vector3",
		ViewportPosition = "Vector2",
	}
	local function kind_of(r): string
		local kind = r.props.Type
		return if kind ~= nil and AT_REST[kind.Name] ~= nil then kind.Name else "Bool"
	end
	function api.state(i): any
		local r = rec[i]
		return if r.state == nil then AT_REST[kind_of(r)] else r.state
	end
	-- `at_once`: Roblox's own input comes before a frame's handlers. What a script fires is told of with its other events.
	local function goes(i, value, at_once: boolean?)
		if api.state(i) == value then
			return
		end
		local r = rec[i]
		r.state = value
		local function tell(name: string, ...)
			local s = r.signals[name]
			if s ~= nil then
				s[if at_once then "\0now" else "\0fire"](...)
			end
		end
		if type(value) == "boolean" then
			tell(if value then "Pressed" else "Released")
		end
		tell("StateChanged", value)
	end
	api.act = goes
	local function rests(i, at_once: boolean?)
		if rec[i].state ~= nil then
			goes(i, AT_REST[kind_of(rec[i])], at_once)
		end
	end
	-- Whether a script may fire it: anywhere in the game, or somewhere in a context, unless the one right above is off.
	local function works(i, r): boolean
		local up = r.parent
		if up == nil or r.props.Enabled == false or rec[up].class.name == "InputContext" and rec[up].props.Enabled == false then
			return false
		end
		while up ~= nil and rec[up].class.name ~= "InputContext" do
			up = rec[up].parent
		end
		return up ~= nil or in_game(i)
	end
	local function fires(i, value, whose: string)
		local r = rec[i]
		local kind = kind_of(r)
		local is = S.typeof(value)
		if value == nil then
			fail("Argument 1 missing or nil")
		elseif (if is == "boolean" then "bool" else is) ~= TAKES[kind] then
			fail(`{whose}:Fire() on InputActionType.{kind} should be called with a {TAKES[kind]} state`)
		elseif works(i, r) then
			goes(i, if is == "number" then vector.create(value, 0, 0).x else value)
		end
	end
	class_methods.InputAction = {
		GetState = function(i)
			return api.state(i)
		end,
		Fire = function(i, value)
			fires(i, value, "Action")
		end,
	}
	-- The action that a binding moves: the first one above it.
	local function moved_by(i): any
		local up = rec[i].parent
		while up ~= nil and rec[up].class.name ~= "InputAction" do
			up = rec[up].parent
		end
		return up
	end
	-- One that comes to an action lets it go.
	function api.bound(i)
		local action = moved_by(i)
		if action ~= nil then
			rests(action)
		end
	end
	-- A `Scriptable` binding says what its action is.
	class_methods.InputBinding = {
		Fire = function(i, value)
			local action = moved_by(i)
			if get(i, rec[i], "Type").Name ~= "Scriptable" then
				fail("InputBinding:Fire() can only be called when Type is Scriptable")
			elseif action ~= nil then
				fires(action, value, "InputBinding")
			end
		end,
	}

	-----------------------------------------------------------------------
	-- The box that is written in
	-----------------------------------------------------------------------

	-- Each side has one box at most, `side.writes`, and it has the focus while its cursor stands somewhere.
	local function cursor(i): number
		return get(i, rec[i], "CursorPosition")
	end
	local function focused(i): boolean
		return rec[i].side.writes == i and cursor(i) ~= -1
	end
	local function service(side, name: string, i)
		local input = side.services.UserInputService
		if input ~= nil then
			fire(input, name, i)
		end
	end
	local moves = false -- the cursor, here, and not a script
	local function to(i, at: number)
		moves = true
		I.set(i, rec[i], "CursorPosition", at)
		I.set(i, rec[i], "SelectionStart", -1)
		moves = false
	end
	-- Whether the text goes because the box takes the focus: then its cursor goes after it.
	local clears = false
	function api.clears(): boolean
		return clears
	end
	function api.capture(i)
		local r = rec[i]
		local side = r.side
		if focused(i) then
			return
		end
		local inside = in_game(i)
		local other = side.writes
		if inside and other ~= nil and other ~= i and focused(other) then
			fire(other, "FocusLost", false, nil)
		end
		if get(i, r, "ClearTextOnFocus") then
			clears = true
			I.set(i, r, "Text", "")
			clears = false
		end
		to(i, #get(i, r, "Text") + 1)
		fire(i, "Focused")
		if inside then
			side.writes = i
			service(side, "TextBoxFocused", i)
		end
	end
	function api.release(i, entered: boolean?)
		if focused(i) then
			to(i, -1)
			rec[i].side.writes = nil
			fire(i, "FocusLost", entered == true, nil)
			service(rec[i].side, "TextBoxFocusReleased", i)
		end
	end
	class_methods.TextBox = {
		IsFocused = focused, CaptureFocus = api.capture, ReleaseFocus = api.release,
	}
	class_methods.UserInputService.GetFocusedTextBox = function(i)
		local box = rec[i].side.writes
		return if box ~= nil and focused(box) then box else nil
	end
	-- Whether the box that is written in goes along when `i` goes elsewhere: then it loses the focus.
	function api.written_in(i, side): any
		local box, up = side.writes, side.writes
		while up ~= nil and up ~= i do
			up = rec[up].parent
		end
		return if up ~= nil and focused(box) then box else nil
	end

	-----------------------------------------------------------------------
	-- Pages
	-----------------------------------------------------------------------

	-- The pages of a `UIPageLayout` that show, in their order (0.753, 2026-12-31, `tests/standin/pages.luau`).
	local function pages_of(i): { any }
		local up = rec[i].parent
		local pages, place = {}, {}
		for n, k in if up == nil then {} else rec[up].kids do
			if rec[k].class.is.GuiObject and get(k, rec[k], "Visible") then
				table.insert(pages, k)
				place[k] = n
			end
		end
		local by = if get(i, rec[i], "SortOrder").Name == "Name" then "Name" else "LayoutOrder"
		table.sort(pages, function(a, b)
			local x, y = get(a, rec[a], by), get(b, rec[b], by)
			if x == y then
				return place[a] < place[b]
			end
			return x < y
		end)
		return pages
	end
	-- One that shows stays the current page when it is hidden, until it goes.
	function S.page_of(i): any
		local r = rec[i]
		if r.parent ~= nil and not S.lays_out(i, r) then
			return r.page
		end
		if r.page == nil or r.parent ~= nil and rec[r.page].parent ~= r.parent then
			r.page = pages_of(i)[1]
		end
		return r.page
	end
	function S.slides(layout): boolean
		return rec[layout].slides ~= nil
	end
	local function turn(i, page)
		local r = rec[i]
		if page == S.page_of(i) then
			return
		end
		r.page = page
		local long = if get(i, r, "Animated") then get(i, r, "TweenTime") else 0
		if long > 0 and in_game(i) then
			local slide = {}
			r.slides = slide
			S.task.delay(long, function()
				if r.slides == slide then
					r.slides = nil
					S.stirred(i, r, "CurrentPage")
				end
			end)
		else
			r.slides = nil
		end
		I.changed(i, "CurrentPage")
	end
	local function turn_by(i, by: number)
		local pages = pages_of(i)
		local at = table.find(pages, S.page_of(i))
		if at ~= nil then
			at += by
			if get(i, rec[i], "Circular") then
				at = (at - 1) % #pages + 1
			end
			turn(i, pages[math.clamp(at, 1, #pages)])
		end
	end
	class_methods.UIPageLayout = {
		Next = function(i)
			turn_by(i, 1)
		end,
		Previous = function(i)
			turn_by(i, -1)
		end,
		JumpToIndex = function(i, index: number)
			local pages = pages_of(i)
			if #pages > 0 then
				turn(i, pages[math.clamp(math.round(index) + 1, 1, #pages)])
			end
		end,
		JumpTo = function(i, page: any)
			if page == nil then
				fail("nil Instance passed to PageLayout JumpTo")
			elseif not rec[page].class.is.GuiObject then
				fail(`{get(page, rec[page], "Name")} passed to PageLayout JumpTo is not a GuiObject`)
			elseif table.find(pages_of(i), page) == nil then
				fail(`{get(page, rec[page], "Name")} passed to PageLayout JumpTo is not part of the layout`)
			end
			turn(i, page)
		end,
	}

	-----------------------------------------------------------------------
	-- What a property that was set does to them
	-----------------------------------------------------------------------

	api.after = {
		InputAction = function(i, r, key: string, v)
			if key == "Enabled" and v == false then
				rests(i)
			elseif key == "Type" then
				r.state = nil
				if v.Name == "Bool" then
					fire(i, "Released")
				end
				fire(i, "StateChanged", AT_REST[kind_of(r)])
			end
		end,
		-- Keys that are switched off are let go.
		InputContext = function(_, r, key: string, v)
			if key == "Enabled" and v == false then
				for _, action in r.kids do
					if rec[action].class.name == "InputAction" then
						rests(action)
					end
				end
			end
		end,
		-- A cursor that a script puts somewhere gives the box the focus, and nothing is told of it.
		TextBox = function(i, r, key: string, v, old)
			if key == "CursorPosition" and not moves then
				if v == -1 and r.side.writes == i then
					r.side.writes = nil
				elseif v ~= -1 and old == -1 and in_game(i) then
					r.side.writes = i
				end
			end
		end,
	}
	-- An action is let go when it, or what it lies in, goes elsewhere.
	function api.left(i)
		rests(i)
	end
	S.hands = api
end

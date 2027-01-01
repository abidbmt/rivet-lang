--!optimize 2
--!nolint
-- What a test's player can press: a button that their screen shows and nothing lies over, and a prompt that Roblox
-- shows them. `press` and random play ask here, so neither does what no player could.
return function(S)
	local I = S.inside
	local rec, methods, is_a = I.rec, I.methods, I.is_a
	local Vector2, Enum = S.Vector2, S.Enum
	I.own_sources[debug.info(1, "s")] = true
	local M = {}

	-----------------------------------------------------------------------
	-- Buttons
	-----------------------------------------------------------------------

	-- How an object and what it lies in are turned, from the outermost inwards: each about its own middle.
	local function turns(node)
		local out = {}
		while node ~= nil do
			if is_a(rec[node.object].class, "GuiObject") and node.object.Rotation % 360 ~= 0 then
				table.insert(out, 1, { node.x + node.w / 2, node.y + node.h / 2, math.rad(node.object.Rotation) })
			end
			node = node.up
		end
		return out
	end
	local function turned(by, x: number, y: number, way: number): (number, number)
		local c, s = math.cos(by[3] * way), math.sin(by[3] * way)
		local dx, dy = x - by[1], y - by[2]
		return by[1] + dx * c - dy * s, by[2] + dx * s + dy * c
	end
	-- Where Roblox says that an object stands whose parents are turned: its middle goes with them, and the corner that it
	-- names lies up and left of that by half its size (0.753, 2026-12-31, `tests/cases/test-turned.rivet` has its numbers). Where no screen is
	-- the outermost, `loose`, turns nothing.
	function S.goes_with(node, loose): (number, number)
		local x, y = node.x + node.w / 2, node.y + node.h / 2
		local all = turns(node.up)
		for n = #all, if loose ~= nil and loose.Rotation % 360 ~= 0 then 2 else 1, -1 do
			x, y = turned(all[n], x, y, 1)
		end
		return x - node.w / 2, y - node.h / 2
	end
	-- Whether a point of the screen lies on it, where it shows.
	local function holds(node, x: number, y: number): boolean
		local cut = node.up.cut
		if x < cut[1] or y < cut[2] or x > cut[3] or y > cut[4] then
			return false
		end
		for _, by in if node.turned then turns(node) else {} do
			x, y = turned(by, x, y, -1)
		end
		return x >= node.x and y >= node.y and x <= node.x + node.w and y <= node.y + node.h
	end

	local function screen_of(i)
		while i ~= nil and not is_a(rec[i].class, "LayerCollector") do
			i = rec[i].parent
		end
		return i
	end
	-- All that a player's screen shows, the last on top, each with the screen's own `DisplayOrder`.
	local function whole_screen(side)
		local guis = {}
		for _, gui in methods.GetDescendants(methods.FindFirstChildOfClass(side.player, "PlayerGui")) do
			if rec[gui].class.name == "ScreenGui" and gui.Enabled then
				table.insert(guis, { gui = gui, order = gui.DisplayOrder, n = #guis })
			end
		end
		table.sort(guis, function(a, b)
			return if a.order == b.order then a.n < b.n else a.order < b.order
		end)
		local all = {}
		for _, one in guis do
			for _, node in S.layout().drawn(S.laid_out(one.gui, side)) do
				table.insert(all, { node = node, gui = one.gui, order = one.order })
			end
		end
		return all
	end

	local function named(i): string
		local text = if is_a(rec[i].class, "TextButton") then i.Text else ""
		return if text ~= "" then `the button "{text}"` else `\`{i.Name}\`, a {rec[i].class.name}`
	end

	-- Where on the screen a player can press a button, or why nowhere, or else what can't be said about it. What takes no
	-- click lets it through, as Roblox's page on `Active` says. Whether a button that is itself switched off does, no page
	-- says. `false`: it hangs in the world, on no screen.
	function M.button(side, button): (any, string?, string?)
		local root = screen_of(button)
		if root == nil or rec[root].class.name ~= "ScreenGui" then
			return false
		end
		local laid = S.laid_out(root, side)
		if laid.unsure[1] ~= nil then
			return nil, nil, laid.unsure[1]
		end
		local at = laid.at[button]
		if at == nil or not at.shown then
			return nil, "isn't shown"
		elseif at.w < 0.5 or at.h < 0.5 then
			return nil, `has no size: it is {math.round(at.w)} by {math.round(at.h)}`
		end
		local screen, cut = side.screen, at.up.cut
		local all, above = whole_screen(side), nil
		for k, one in all do
			if one.node.object == button then
				above = k
			end
		end
		local over, unsure, seen = nil, nil, false
		local function free(x: number, y: number): boolean
			if x < 0 or y < 0 or x > screen.size.X or y > screen.size.Y or not holds(at, x, y) then
				return false
			end
			seen = true
			if x < screen.buttons and y < screen.top then
				over = "Roblox's own buttons at the top left"
				return false
			end
			for k = #all, 1, -1 do
				local one = all[k]
				local i = one.node.object
				local level = one.gui ~= root and one.order == all[above].order
				if k == above or k < above and not level then
					continue
				end
				local class = rec[i].class
				local off = is_a(class, "GuiButton") and not (i.Active and i.Interactable)
					or class.name == "ScrollingFrame" and not i.Active
				if (i.Active or off) and holds(one.node, x, y) then
					if off or level then
						unsure = unsure or `can't say whether {named(i)} takes the press that is meant for {named(button)} under it`
					else
						over = over or named(i)
					end
					return false
				end
			end
			return true
		end
		local around = if at.turned then turns(at) else {}
		for k = 0, 81 do
			-- First its middle, then 81 places all over it.
			local x = at.x + at.w * (if k == 0 then 0.5 else ((k - 1) % 9 + 0.5) / 9)
			local y = at.y + at.h * (if k == 0 then 0.5 else ((k - 1) // 9 + 0.5) / 9)
			for n = #around, 1, -1 do
				x, y = turned(around[n], x, y, 1)
			end
			if free(x, y) then
				return Vector2.new(math.floor(x), math.floor(y))
			end
		end
		if unsure ~= nil then
			return nil, nil, unsure
		elseif over ~= nil then
			return nil, `lies under {over}`
		end
		-- The first around it that cuts it off, or else the screen's own edge.
		local up = at.up
		while up ~= nil and up.up ~= nil do
			if up.cut ~= up.up.cut and (at.x >= up.cut[3] or at.y >= up.cut[4] or at.x + at.w <= up.cut[1] or at.y + at.h <= up.cut[2])
				and not (at.x >= up.up.cut[3] or at.y >= up.up.cut[4] or at.x + at.w <= up.up.cut[1] or at.y + at.h <= up.up.cut[2])
			then
				return nil, `is cut off by {named(up.object)}`
			end
			up = up.up
		end
		local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
		for k = 0, 3 do
			local x, y = at.x + at.w * (k % 2), at.y + at.h * (k // 2)
			for n = #around, 1, -1 do
				x, y = turned(around[n], x, y, 1)
			end
			x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
		end
		return nil,
			`lies outside the screen of {screen.size.X} by {screen.size.Y}: it goes from {math.round(x0)}, {math.round(y0)} to {math.round(x1)}, {math.round(y1)}`
	end

	-- Scrolls to a button as a player does, where a list has it outside of what it shows.
	function M.scroll(side, button)
		local root = screen_of(button)
		if root == nil or rec[root].class.name ~= "ScreenGui" then
			return
		end
		local lists = {}
		local i = rec[button].parent
		while i ~= root do
			if rec[i].class.name == "ScrollingFrame" and i.ScrollingEnabled then
				table.insert(lists, 1, i)
			end
			i = rec[i].parent
		end
		for _, list in lists do
			local laid = S.laid_out(root, side)
			local frame, at = laid.at[list], laid.at[button]
			if frame == nil or at == nil or frame.reach == nil then
				return
			end
			local was = list.CanvasPosition
			local function to(from: number, mid: number, start: number, room: number, reach: number): number
				return if mid >= start and mid <= start + room then from else math.clamp(from + mid - (start + room / 2), 0, reach)
			end
			local x = to(was.X, at.x + at.w / 2, frame.x, frame.window.X, frame.reach.X)
			local y = to(was.Y, at.y + at.h / 2, frame.y, frame.window.Y, frame.reach.Y)
			if x ~= was.X or y ~= was.Y then
				list.CanvasPosition = Vector2.new(x, y)
			end
		end
	end

	-- A game that holds the mouse in the middle of the screen leaves a player none to press with, unless a button that
	-- shows is `Modal`.
	function M.mouse_held(side): boolean
		local input = side.services.UserInputService
		if input == nil or input.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
			return false
		end
		for _, one in whole_screen(side) do
			local i = one.node.object
			if is_a(rec[i].class, "GuiButton") and i.Modal then
				return false
			end
		end
		return true
	end

	-----------------------------------------------------------------------
	-- Prompts
	-----------------------------------------------------------------------

	local function place_of(i): vector?
		local class = rec[i].class
		return if is_a(class, "Attachment") then i.WorldPosition
			elseif is_a(class, "BasePart") then i.Position
			elseif is_a(class, "Model") then i:GetPivot().Position
			else nil
	end

	-- The prompts of a player's world, the nearest first.
	function M.prompts(side, here: vector?)
		local found = {}
		for _, i in if here then methods.GetDescendants(side.services.Workspace) else {} do
			if rec[i].class.name == "ProximityPrompt" and i.Enabled then
				local at = place_of(rec[i].parent)
				if at ~= nil then
					table.insert(found, {
						i = i, far = vector.magnitude(at - here :: vector), within = i.MaxActivationDistance, holds = i.HoldDuration, at = at,
					})
				end
			end
		end
		table.sort(found, function(a, b)
			return a.far < b.far
		end)
		return found
	end

	-- What lies between two places, but for what a look leaves out: what nobody sees or runs into, and what is under
	-- `least`, how clear a part may be and still hides what is behind it.
	local function between(side, from: vector, to: vector, left_out: { any }, least: number)
		local how = S.RaycastParams.new()
		how.FilterType = Enum.RaycastFilterType.Exclude
		how.FilterDescendantsInstances = left_out
		while true do
			local hit = I.class_methods.WorldRoot.Raycast(side.services.Workspace, from, to - from, how)
			if hit == nil or hit.Instance.Transparency < least and hit.Instance.CanCollide then
				return hit
			end
			how:AddToFilter(hit.Instance)
		end
	end

	-- What hides a prompt from a player, or nil. Their camera must see it (create.roblox.com/docs, `RequiresLineOfSight`,
	-- read 2026-12-30). They turn it about their head and bring it close as they like, so it is looked for from the head
	-- and from all around it, as far out as the camera begins and wherever nothing pulls it in, in 5 heights of 8. A game
	-- that holds the camera says where it is.
	local BEGINS = 12.5
	local AROUND = {}
	for _, up in { 0, 30, 55, 80, -30 } do
		for k = 0, 7 do
			local flat, turn = math.cos(math.rad(up)), math.rad(k * 45)
			table.insert(AROUND, vector.create(flat * math.sin(turn), math.sin(math.rad(up)), flat * math.cos(turn)))
		end
	end
	local function wall_before(side, one, head: vector?)
		local on = rec[one.i].parent
		local left_out = { on }
		if is_a(rec[on].class, "Attachment") then
			table.insert(left_out, rec[on].parent)
		end
		local player = side.player
		local body = rec[player].props.Character
		local own = {}
		if body ~= nil and body ~= I.NIL then
			table.insert(left_out, body)
			own[1] = body
		end
		local camera = side.services.Workspace.CurrentCamera
		if camera.CameraType == Enum.CameraType.Scriptable or head == nil then
			local hit = between(side, camera.CFrame.Position, one.at, left_out, 1)
			return hit and hit.Instance
		end
		local first = between(side, head, one.at, left_out, 1)
		local least, most = player.CameraMinZoomDistance, player.CameraMaxZoomDistance
		if first == nil and least <= 1 or player.CameraMode == Enum.CameraMode.LockFirstPerson then
			return first and first.Instance
		end
		local far, hides = math.clamp(BEGINS, least, math.max(least, most)), first
		for _, way in AROUND do
			local stop = between(side, head, head + way * far, own, 0.25)
			local free = if stop ~= nil then math.max(stop.Distance - 0.5, 0) else far
			for _, part in { 1, 0.5 } do
				local hit = between(side, head + way * free * part, one.at, left_out, 1)
				if hit == nil then
					return nil
				end
				hides = hides or hit
			end
		end
		return hides.Instance
	end

	-- Why Roblox shows a player no such prompt though they stand near enough, or nil. A player turns to what they press,
	-- so of two on one key they get the one they mean, unless both hang in one place or the game holds the camera: where
	-- the camera points decides (create.roblox.com/docs, Proximity prompts, read 2026-12-30). Then what can't be said.
	function M.hidden(side, one, all, head: vector?): (string?, string?)
		local service = side.services.ProximityPromptService
		if service ~= nil and service.Enabled == false then
			return "`ProximityPromptService.Enabled` is false"
		end
		local camera = side.services.Workspace.CurrentCamera
		local held = camera.CameraType == Enum.CameraType.Scriptable
		if one.i.RequiresLineOfSight then
			local wall = wall_before(side, one, head)
			if wall ~= nil then
				return `\`{wall.Name}\` stands between, and \`RequiresLineOfSight\` is true`
			end
		end
		local how = one.i.Exclusivity
		if how == Enum.ProximityPromptExclusivity.AlwaysShow then
			return nil
		end
		local from = camera.CFrame.Position
		local function off(o): number
			return vector.angle(camera.CFrame.LookVector, o.at - from)
		end
		for _, other in all do
			local same = if how == Enum.ProximityPromptExclusivity.OneGlobally
				then other.i.Exclusivity == how
				else other.i.Exclusivity ~= Enum.ProximityPromptExclusivity.AlwaysShow and other.i.KeyboardKeyCode == one.i.KeyboardKeyCode
			if other.i ~= one.i and same and other.far <= other.within then
				if vector.magnitude(other.at - one.at) < 0.05 then
					return nil, `can't say which of two prompts in one place Roblox shows, "{one.i.ActionText}" or "{other.i.ActionText}"`
				elseif held and off(other) < off(one) then
					return `the camera points at the prompt "{other.i.ActionText}" on the same key`
				end
			end
		end
		return nil
	end
	return M
end

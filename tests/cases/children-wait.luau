--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from children-wait.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread

do
	local map, files, shift = "1 0 356 13 357 14 371 13 373 17 374 18 375 19 382 22 383 23 384 24 388 25 395 24 400 31 401 32 404 33 405 34 411 35 413 37 414 38 421 41 427 42 428 43 431 44 433 46 434 47 437 50 440 51 442 53 445 56 448 57 450 59 451 60 455 61 462 60 465 65 471 66 472 67 476 69 477 70 482 71 489 74 495 75 498 0", {"children-wait.rivet", 0}, debug.info(1, "l") - 8
	local source = debug.info(1, "s")
	local starts, lines

	-- The Rivet place, as `file:line`, of one of this module's Luau lines.
	local function place(luau: number): string?
		if starts == nil then
			starts, lines = {}, {}

			for at, line in string.gmatch(map, "(%d+) (%d+)") do
				table.insert(starts, tonumber(at))
				table.insert(lines, tonumber(line))
			end
		end

		local low, high, found = 1, #starts, 0

		while low <= high do
			local mid = (low + high) // 2

			if starts[mid] <= luau - shift then
				found, low = mid, mid + 1
			else
				high = mid - 1
			end
		end

		local line = lines[found]

		if line == nil or line == 0 then
			return nil
		end

		for i = #files - 1, 1, -2 do
			if files[i + 1] < line then
				return `{files[i]}:{line - files[i + 1]}`
			end
		end

		return nil
	end

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end

	-- On Roblox, a stop's first line (its Rivet place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil

	pcall(function()
		local service = game:GetService("LogService")

		if service.Warn ~= nil then
			logs = service
		end
	end)

	local slow, begin, finish = {}, debug.profilebegin, debug.profileend

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

			if timed then
				local took = os.clock() - t

				if finish then
					finish()
				end

				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					local ms = string.format("%.1f", took * 1000)

					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end

			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end

				local text = `{message}\n  in the {started}`
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

local rivet_logs = nil

pcall(function()
	local service = game:GetService("LogService")

	if service.Output ~= nil and service.Warn ~= nil then
		rivet_logs = service
	end
end)

if rivet_logs == nil then
	local function fill(template: string, values: { [string]: any }): string
		local out, at = {}, 1

		while true do
			local brace = string.find(template, "[{}]", at)

			if brace == nil then
				table.insert(out, string.sub(template, at))
				return table.concat(out)
			end

			table.insert(out, string.sub(template, at, brace - 1))
			local c = string.sub(template, brace, brace)
			local close = string.find(template, "}", brace + 1, true)

			if string.sub(template, brace + 1, brace + 1) == c then
				table.insert(out, c)
				at = brace + 2
			elseif c == "{" and close ~= nil then
				local v = values[string.sub(template, brace + 1, close - 1)]
				table.insert(out, if v == nil then string.sub(template, brace, close) else tostring(v))
				at = close + 1
			else
				table.insert(out, c)
				at = brace + 1
			end
		end
	end

	rivet_logs = {
		Output = function(_, template: string, values: { [string]: any })
			print(fill(template, values))
		end,
		Warn = function(_, template: string, values: { [string]: any })
			warn(fill(template, values))
		end,
	}
end

local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end

	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]

		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function rivet_lacks(x: Instance, kind: any): string?
	if type(kind) == "string" then
		return if x:IsA(kind) then nil else `{x:GetFullName()} is not a {kind}`
	end

	if not x:IsA(kind[1]) then
		return `{x:GetFullName()} is not a {kind[1]}`
	end

	for i = 2, #kind, 2 do
		local c = x:FindFirstChild(kind[i])

		if c == nil then
			return `{x:GetFullName()} has no {kind[i]}`
		end

		local m = rivet_lacks(c, kind[i + 1])

		if m ~= nil then
			return m
		end
	end

	return nil
end

local function rivet_wait_kids(x: Instance?, name: string?, kind: any, at: string): Instance?
	if x == nil then
		return nil
	end

	local function look(): Instance?
		local c = if name == nil then x else x:FindFirstChild(name)

		if c == nil then
			return nil
		elseif type(kind) == "string" then
			return if c:IsA(kind) then c else nil
		end

		return rivet_as_kids(c, kind)
	end

	local found = look()

	if found ~= nil then
		return found
	end

	local me, done = coroutine.running(), false

	local function finish(v: Instance?)
		if not done then
			done = true

			if coroutine.status(me) == "suspended" then
				task.spawn(me, v)
			end
		end
	end

	local added = x.DescendantAdded:Connect(function()
		local c = look()

		if c ~= nil then
			finish(c)
		end
	end)

	local gone = x.Destroying:Connect(function()
		finish(nil)
	end)

	task.delay(5, function()
		if not done then
			local c = if name == nil then x else x:FindFirstChild(name)
			local why = if c == nil then `{x:GetFullName()} has no {name}` else rivet_lacks(c, kind)
			warn(`{at}: still waiting after 5 s: {why}`)
		end
	end)

	local v = coroutine.yield()
	added:Disconnect()
	gone:Disconnect()
	return v
end

local function rivet_child(x: Instance, name: string, class: string): Instance?
	local c = x:FindFirstChild(name)

	if c ~= nil and c:IsA(class) then
		return c
	end

	return nil
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_kids_Chest__Base = {"BasePart", "Hinge", "Attachment"}
local rivet_kids_Chest = {"Model", "Lid", "BasePart", "Base", rivet_kids_Chest__Base}

local function root_of(player)
	local it_
	local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it ~= nil then
		it_ = rivet_child_sure(it, "HumanoidRootPart")
	else
		it_ = nil
	end

	if it_ ~= nil then
		return it_.Position
	else
		return nil
	end
end

local function fill(chest, parts: number)
	task.delay(0.2, rivet_thread("`after` at children-wait.rivet:18", function()
		do
			local _1 = Instance.new("Part")
			_1.Name = "Lid"
			_1.Parent = chest
		end
	end, true))

	if parts > 1 then
		task.delay(0.4, rivet_thread("`after` at children-wait.rivet:23", function()
			local part = Instance.new("Part")
			part.Name = "Base"

			do
				do
					local _2 = Instance.new("Attachment")
					_2.Name = "Hinge"
					_2.Parent = part
				end
			end

			part.Parent = chest
		end, true))
	end
end

task.spawn(rivet_thread("`spawn` at children-wait.rivet:31", function()
	local whole = Instance.new("Model")
	whole.Name = "Whole"
	whole.Parent = workspace
	fill(whole, 2)
	local chest = rivet_wait_kids(whole, nil, rivet_kids_Chest, "children-wait.rivet:34")

	if chest == nil then
		return
	end

	rivet_logs:Output("whole: {chest.Lid.Name} {chest.Base.Hinge.Name}", { ["chest.Lid.Name"] = rivet_child_sure(chest, "Lid").Name, ["chest.Base.Hinge.Name"] = rivet_child_sure(rivet_child_sure(chest, "Base"), "Hinge").Name })

	task.delay(0.3, rivet_thread("`after` at children-wait.rivet:37", function()
		do
			local _3 = Instance.new("PointLight")
			_3.Name = "Glow"
			_3.Parent = chest
		end
	end, true))

	local glow = rivet_wait_kids(chest, "Glow", "PointLight", "children-wait.rivet:41")

	if glow == nil then
		return
	end

	rivet_logs:Output("glow: {glow.Name}", { ["glow.Name"] = glow.Name })
	local gone = Instance.new("Model")
	gone.Name = "Gone"
	gone.Parent = workspace
	fill(gone, 1)

	task.delay(1, rivet_thread("`after` at children-wait.rivet:46", function()
		gone:Destroy()
	end, true))

	local never = rivet_wait_kids(gone, nil, rivet_kids_Chest, "children-wait.rivet:50")

	if never ~= nil then
		rivet_logs:Output("gone: {never.Name}", { ["never.Name"] = never.Name })
	else
		print("gone: nil")
	end

	local slow = Instance.new("Model")
	slow.Name = "Slow"
	slow.Parent = workspace
	fill(slow, 1)

	task.delay(6, rivet_thread("`after` at children-wait.rivet:59", function()
		local part_ = Instance.new("Part")
		part_.Name = "Base"

		do
			do
				local _4 = Instance.new("Attachment")
				_4.Name = "Hinge"
				_4.Parent = part_
			end
		end

		part_.Parent = slow
	end, true))

	local late = rivet_wait_kids(slow, nil, rivet_kids_Chest, "children-wait.rivet:65")

	if late == nil then
		return
	end

	rivet_logs:Output("slow: {late.Name}", { ["late.Name"] = late.Name })
	local body = Instance.new("Model")
	body.Name = "Body"
	body.Parent = workspace

	task.delay(0.1, rivet_thread("`after` at children-wait.rivet:69", function()
		do
			local _5 = Instance.new("Humanoid")
			_5.Parent = body
		end

		do
			local _6 = Instance.new("Part")
			_6.Name = "HumanoidRootPart"
			_6.Parent = body
		end
	end, true))

	local character = rivet_wait_kids(body, nil, rivet_kids_Character, "children-wait.rivet:74")

	if character == nil then
		return
	end

	rivet_logs:Output("character: {character.Humanoid.Health} {character.Head == nil}", { ["character.Humanoid.Health"] = rivet_child_sure(character, "Humanoid").Health, ["character.Head == nil"] = tostring(rivet_child(character, "Head", "BasePart") == nil) })
end))

return nil

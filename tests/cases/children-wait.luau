--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from children-wait.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 338 13 339 14 353 13 355 17 356 18 357 19 364 22 365 23 366 24 370 25 377 24 382 31 383 32 386 33 387 34 393 35 395 37 396 38 403 41 409 42 410 43 413 44 415 46 416 47 419 50 422 51 424 53 427 56 430 57 432 59 433 60 437 61 444 60 447 65 453 66 454 67 458 69 459 70 464 71 471 74 477 75 480 0", {"children-wait.rivet", 0}, debug.info(1, "l") - 8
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

	local function trace(message: any): string
		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)
			return if at then `{at}: ` else nil
		end)

		local out = { text }
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at then
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		return table.concat(out, "\n")
	end

	-- The last remote calls the server heard, for a stop to name: who sent
	-- what, in order. `how` says how to write each value: an Instance by its
	-- place, an enum's case, a string in quotes.
	local heard, at, hearing = {}, 0, setmetatable({}, { __mode = "k" })

	function rivet_heard(player: Player, name: string, how: string, ...: any)
		local call = { os.clock(), player, name, how, table.pack(...) }
		at = at % 12 + 1
		heard[at] = call
		hearing[coroutine.running()] = call
	end

	local function said(v: any, how: string): string
		if v == nil then
			return "nil"
		elseif how == "i" and typeof(v) == "Instance" then
			return v:GetFullName()
		elseif how == "e" then
			return `.{v}`
		elseif how == "s" then
			return string.format("%q", v)
		elseif typeof(v) == "Vector3" then
			return `Vector3({v.X}, {v.Y}, {v.Z})`
		end

		return if how == "c" then `.{v[1]}(…)` elseif type(v) == "table" then "{…}" else tostring(v)
	end

	local function call_text(call: { any }): string
		local values = {}

		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end

		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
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

	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			local ok, message = xpcall(f, trace, ...)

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
				local this = hearing[coroutine.running()]

				if this ~= nil and string.sub(started, 1, 6) == "remote" then
					text ..= `, sent by {call_text(this)}`
				end

				if at > 0 then
					text ..= "\n  the last calls the server heard, oldest first:"
					local now = os.clock()

					for k = 1, 12 do
						local call = heard[(at + k - 1) % 12 + 1]

						if call ~= nil then
							text ..= `\n    {call_text(call)}, {string.format("%.1f", now - call[1])} s before`
						end
					end
				end

				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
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

	print(`whole: {rivet_child_sure(chest, "Lid").Name} {rivet_child_sure(rivet_child_sure(chest, "Base"), "Hinge").Name}`)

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

	print(`glow: {glow.Name}`)
	local gone = Instance.new("Model")
	gone.Name = "Gone"
	gone.Parent = workspace
	fill(gone, 1)

	task.delay(1, rivet_thread("`after` at children-wait.rivet:46", function()
		gone:Destroy()
	end, true))

	local never = rivet_wait_kids(gone, nil, rivet_kids_Chest, "children-wait.rivet:50")

	if never ~= nil then
		print(`gone: {never.Name}`)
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

	print(`slow: {late.Name}`)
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

	print(`character: {rivet_child_sure(character, "Humanoid").Health} {rivet_child(character, "Head", "BasePart") == nil}`)
end))

return nil

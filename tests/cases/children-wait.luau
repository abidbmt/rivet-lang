--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from children-wait.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread
do
	local map, files, shift = "1 0 215 11 216 12 228 11 229 15 230 16 231 17 237 19 238 20 239 21 242 22 248 21 252 28 253 29 256 30 257 31 261 32 262 33 263 34 269 36 273 37 274 38 277 39 278 40 279 41 281 43 283 44 285 46 287 48 290 49 291 50 292 51 295 52 301 51 303 55 307 56 308 57 311 58 312 59 316 60 322 62 326 63 328 0", {"children-wait.rivet", 0}, debug.info(1, "l") - 7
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
	task.delay(0.2, rivet_thread("`after` at children-wait.rivet:16", function()
		do
			local _1 = Instance.new("Part")
			_1.Name = "Lid"
			_1.Parent = chest
		end
	end, true))
	if parts > 1 then
		task.delay(0.4, rivet_thread("`after` at children-wait.rivet:20", function()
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
task.spawn(rivet_thread("`spawn` at children-wait.rivet:28", function()
	local whole = Instance.new("Model")
	whole.Name = "Whole"
	whole.Parent = workspace
	fill(whole, 2)
	local chest = rivet_wait_kids(whole, nil, rivet_kids_Chest, "children-wait.rivet:31")
	if chest == nil then
		return
	end
	print(`whole: {rivet_child_sure(chest, "Lid").Name} {rivet_child_sure(rivet_child_sure(chest, "Base"), "Hinge").Name}`)
	task.delay(0.3, rivet_thread("`after` at children-wait.rivet:33", function()
		do
			local _3 = Instance.new("PointLight")
			_3.Name = "Glow"
			_3.Parent = chest
		end
	end, true))
	local glow = rivet_wait_kids(chest, "Glow", "PointLight", "children-wait.rivet:36")
	if glow == nil then
		return
	end
	print(`glow: {glow.Name}`)
	local gone = Instance.new("Model")
	gone.Name = "Gone"
	gone.Parent = workspace
	fill(gone, 1)
	task.delay(1, rivet_thread("`after` at children-wait.rivet:40", function()
		gone:Destroy()
	end, true))
	local never = rivet_wait_kids(gone, nil, rivet_kids_Chest, "children-wait.rivet:43")
	if never ~= nil then
		print(`gone: {never.Name}`)
	else
		print("gone: nil")
	end
	local slow = Instance.new("Model")
	slow.Name = "Slow"
	slow.Parent = workspace
	fill(slow, 1)
	task.delay(6, rivet_thread("`after` at children-wait.rivet:50", function()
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
	local late = rivet_wait_kids(slow, nil, rivet_kids_Chest, "children-wait.rivet:55")
	if late == nil then
		return
	end
	print(`slow: {late.Name}`)
	local body = Instance.new("Model")
	body.Name = "Body"
	body.Parent = workspace
	task.delay(0.1, rivet_thread("`after` at children-wait.rivet:58", function()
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
	local character = rivet_wait_kids(body, nil, rivet_kids_Character, "children-wait.rivet:62")
	if character == nil then
		return
	end
	print(`character: {rivet_child_sure(character, "Humanoid").Health} {rivet_child(character, "Head", "BasePart") == nil}`)
end))
return nil

--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from children.rivet at -O1. Edit the Rivet file, not this one.
local Players = game:GetService("Players")
local rivet_thread, rivet_heard
do
	local map, files, shift = "1 0 177 17 178 18 182 19 183 20 187 21 189 22 191 24 201 25 203 28 204 29 208 30 209 29 210 33 211 34 212 35 213 36 214 37 218 0", {"children.rivet", 0}, debug.info(1, "l") - 8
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
		return tostring(v)
	end
	local function call_text(call: { any }): string
		local values = {}
		for k = 1, call[5].n do
			table.insert(values, said(call[5][k], string.sub(call[4], k, k)))
		end
		return `{call[2].Name} ({call[2].UserId}): {call[3]}({table.concat(values, ", ")})`
	end
	local slow, begin, finish = {}, debug.profilebegin, debug.profileend
	function rivet_thread(started: string, f: (...any) -> ...any, timed: boolean?): (...any) -> ()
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
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms in one go (a frame has 16.7 ms)`)
				end
			end
			if not ok then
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
				error(text, 0)
			end
		end
	end
end
local rivet_fits
local function rivet_kid_fits(c: Instance, kind: any): boolean
	if type(kind) == "string" then
		return c:IsA(kind)
	end
	return rivet_fits(c, kind)
end
function rivet_fits(x: Instance, kids: { any }): boolean
	if not x:IsA(kids[1]) then
		return false
	end
	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		if c == nil or not rivet_kid_fits(c, kids[i + 1]) then
			return false
		end
	end
	return true
end
local function rivet_as_kids(x: Instance?, kids: { any }): Instance?
	if x ~= nil and rivet_fits(x, kids) then
		return x
	end
	return nil
end
local function rivet_child(x: Instance, name: string, class: string): Instance?
	local c = x:FindFirstChild(name)
	if c ~= nil and c:IsA(class) then
		return c
	end
	return nil
end
local function rivet_child_sure(x: Instance, name: string, class: string, ...): Instance
	local c = x:FindFirstChild(name)
	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	elseif not c:IsA(class) then
		error(`{c:GetFullName()} is a {c.ClassName}, not a {class}`, 2)
	end
	return c
end
local rivet_kids_Chest__Controller = {"AnimationController", "Animator", "Animator"}
local rivet_kids_Chest = {"Model", "Controller", rivet_kids_Chest__Controller, "Open", "Animation"}
local rivet_kids_Body = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local function open(found)
	local chest = rivet_as_kids(found, rivet_kids_Chest)
	if chest == nil then
		return
	end
	local track = rivet_child_sure(rivet_child_sure(chest, "Controller", "AnimationController"), "Animator", "Animator"):LoadAnimation(rivet_child_sure(chest, "Open", "Animation"))
	local it = track
	if it ~= nil then
		it:Play()
	end
	local glow = rivet_child(chest, "Glow", "BasePart")
	if glow ~= nil then
		glow.Transparency = 1
	end
	local it__
	local it_ = rivet_child(chest, "Lock", "BasePart")
	if it_ ~= nil then
		it__ = rivet_child(it_, "Sparks", "ParticleEmitter")
	else
		it__ = nil
	end
	if it__ ~= nil then
		it__:Emit(10)
	end
	print(chest.Name)
end
local function near(player, at)
	local body = rivet_as_kids(player.Character, rivet_kids_Body)
	if body == nil then
		return false
	end
	return rivet_child_sure(body, "Humanoid", "Humanoid").Health > 0 and vector.magnitude(rivet_child_sure(body, "HumanoidRootPart", "BasePart").Position - at) < 10
end
workspace.ChildAdded:Connect(rivet_thread("`on` at children.rivet:33", function(child)
	open(child)
	for _, player in Players:GetPlayers() do
		if near(player, Vector3.new(0, 0, 0)) then
			print(player.Name)
		end
	end
end, true))
return nil

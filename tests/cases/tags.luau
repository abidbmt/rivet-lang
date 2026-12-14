--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from tags.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread, rivet_heard

do
	local map, files, shift = "1 0 320 21 321 22 326 23 327 22 329 26 330 27 332 29 333 30 334 31 335 32 339 37 340 38 341 39 344 42 345 39 347 46 348 47 349 49 352 50 355 53 358 54 361 57 362 58 368 59 369 60 373 63 374 64 377 67 378 68 381 71 382 72 388 73 389 74 390 75 393 78 394 79 397 78 406 0", {"tags.rivet", 0}, debug.info(1, "l") - 8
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

local rivet_tags = game:GetService("CollectionService")

local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end

	i:AddTag(tag)
	return i
end

local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end

	return nil
end

local function rivet_tagged(tag: string, class: string): { any }
	local out = {}

	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end

	return out
end

local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end

			local seen = setmetatable({}, { __mode = "k" })

			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end

			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)

			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)

			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end

			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end

local function rivet_Rock_ore(i: Instance): any
	local v = i:GetAttribute("ore")

	if v == "Stone" or v == "Gold" then
		return v
	end

	return "Stone"
end

local function rivet_Rock_hits(i: Instance): any
	local v = i:GetAttribute("hits")
	if v == nil then v = i:GetAttribute("hp") end

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 3
end

local function rivet_Rock_vein(i: Instance): any
	local v = i:GetAttribute("vein")

	if typeof(v) == "InstanceHandle" then
		v = v:Get()

		if v ~= nil and v.Parent ~= nil and v:IsA("BasePart") and v:HasTag("Rock") then
			return v
		end
	end

	return nil
end

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_hit = Instance.new("RemoteEvent")
remote_hit.Name = "hit"
remote_hit.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function make(at: vector)
	local part = Instance.new("Part")
	part.Name = "Rock"
	part.Position = at
	part.Anchored = true
	part.Parent = workspace
	return rivet_tag(part, "Rock", "ore", "Gold", "hits", 5)
end

local function strike(rock)
	rock:SetAttribute("hits", rivet_Rock_hits(rock) - 1)

	if rivet_Rock_hits(rock) <= 0 then
		rock.Transparency = 0.5
		rock:SetAttribute("glow", Color3.fromRGB(255, 200, 40))
		rock:RemoveTag("Rock")
	end
end

@native local function first_rock()
	for _, rock in rivet_tagged("Rock", "BasePart") do
		return rock
	end

	return nil
end

local function link(rock, next)
	rock:SetAttribute("vein", next)
	local vein = rivet_Rock_vein(rock)

	if vein ~= nil then
		print(`{rock.Name} runs on to {vein.Name}`)
	end

	local _1 = workspace:FindFirstChild("Cart")
	if _1 ~= nil and not _1:IsA("Model") then _1 = nil end
	rock:SetAttribute("cart", _1)
	rock:SetAttribute("cart", nil)
end

local function worn()
	local rock = first_rock()

	if rock == nil then
		return
	end

	rock:SetAttribute("hits", rivet_Rock_hits(rock) * 2)
	local rock_ = make(Vector3.new(0, 0, 0))
	rock_:SetAttribute("hits", rivet_Rock_hits(rock_) + 1)
end

rivet_tag_signal("Rock", "BasePart", true):Connect(rivet_thread("`on` at tags.rivet:63", function(rock)
	print(`{rock.Name} holds {if rivet_Rock_ore(rock) == "Gold" then "gold" else "stone"}`)
end, true))

rivet_tag_signal("Rock", "BasePart", false):Connect(rivet_thread("`on` at tags.rivet:67", function(rock)
	print(rivet_Rock_hits(rock))
end, true))

workspace.ChildAdded:Connect(rivet_thread("`on` at tags.rivet:71", function(child)
	local rock = rivet_as_tag(child, "Rock", "BasePart")

	if rock == nil then
		return
	end

	strike(rock)
	worn()
	link(rock, make(rock.Position + Vector3.new(0, 0, 4)))
end, true))

local function hit(player, rock)
	strike(rock)
end

remote_hit.OnServerEvent:Connect(rivet_thread("remote `hit`", function(player, rock)
	if not (typeof(rock) == "Instance" and rock:IsA("BasePart") and rock:HasTag("Rock")) then
		return
	end

	rivet_heard(player, "hit", "i", rock)
	hit(player, rock)
end, true))

return nil

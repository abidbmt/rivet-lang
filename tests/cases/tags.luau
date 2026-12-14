--!optimize 2
-- Written by Rivet from tags.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread
do
	local map, files, shift = "1 0 144 17 145 18 150 19 151 18 152 22 153 23 154 24 155 25 156 26 157 27 160 32 161 33 162 34 164 36 165 34 166 39 167 40 171 41 172 42 175 45 176 46 178 49 179 50 181 53 182 54 186 55 187 56 189 59 190 60 192 59 198 0", {"tags.rivet", 0}, debug.info(1, "l") - 5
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
	function rivet_thread(started: string, f: (...any) -> ...any): (...any) -> ()
		return function(...)
			local ok, message = xpcall(f, trace, ...)
			if not ok then
				error(`{message}\n  in the {started}`, 0)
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
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_hit = Instance.new("RemoteEvent")
remote_hit.Name = "hit"
remote_hit.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local function make(at)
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
local function first_rock()
	for _, rock in rivet_tagged("Rock", "BasePart") do
		return rock
	end
	return nil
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
rivet_tag_signal("Rock", "BasePart", true):Connect(rivet_thread("`on` at tags.rivet:45", function(rock)
	print(`{rock.Name} holds {if rivet_Rock_ore(rock) == "Gold" then "gold" else "stone"}`)
end))
rivet_tag_signal("Rock", "BasePart", false):Connect(rivet_thread("`on` at tags.rivet:49", function(rock)
	print(rivet_Rock_hits(rock))
end))
workspace.ChildAdded:Connect(rivet_thread("`on` at tags.rivet:53", function(child)
	local rock = rivet_as_tag(child, "Rock", "BasePart")
	if rock == nil then
		return
	end
	strike(rock)
	worn()
end))
local function hit(player, rock)
	strike(rock)
end
remote_hit.OnServerEvent:Connect(rivet_thread("remote `hit`", function(player, rock)
	if not (typeof(rock) == "Instance" and rock:IsA("BasePart") and rock:HasTag("Rock")) then
		return
	end
	hit(player, rock)
end))
return nil

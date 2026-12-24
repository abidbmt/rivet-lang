-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local rivet_names_Ore = {"Stone", "Gold"}

local function rivet_Rock_ore(i: Instance): any
	local v = i:GetAttribute("ore")
	local c = if type(v) == "string" then table.find(rivet_names_Ore, v) else nil

	if c ~= nil then
		return c - 1
	end

	return 0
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
	return rivet_tag(part, "Rock", "ore", rivet_names_Ore[1 + 1], "hits", 5)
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
		rivet_logs:Output("{rock.Name} runs on to {vein.Name}", { ["rock.Name"] = rock.Name, ["vein.Name"] = vein.Name })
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
	print(rock.Name .. " holds " .. (if rivet_Rock_ore(rock) == 1 then "gold" else "stone"))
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

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rock
	hit(player, rock)
end, true, nil, 1))

rivet_said[1] = {"hit", false, "i"}
rivet_watch(remote_hit, "hit", "an Instance the server doesn't have, as one a client made", function(rock) return (typeof(rock) == "Instance" and rock:IsA("BasePart") and rock:HasTag("Rock")) end)

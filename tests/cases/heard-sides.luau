-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_say = Instance.new("RemoteEvent")
remote_say.Name = "say"
remote_say.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")

local function is_hurt(humanoid)
	return humanoid.Health < 50
end

local function looks_hurt(player)
	local body = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if body == nil then
		return false
	end

	return is_hurt(rivet_child_sure(body, "Humanoid"))
end

local function say(player)
	rivet_logs:Output("{player.Name}: {looks_hurt(player)}", { ["player.Name"] = player.Name, ["looks_hurt(player)"] = tostring(looks_hurt(player)) })
end

remote_say.OnServerEvent:Connect(rivet_thread("remote `say`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 1
	say(player)
end, true, nil, 1))

rivet_said[1] = {"say", false}

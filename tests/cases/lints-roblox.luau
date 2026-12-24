-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_thread, rivet_ring, rivet_stamp, rivet_said

local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_tell = Instance.new("RemoteEvent")
remote_tell.Name = "tell"
remote_tell.Parent = rivet_remotes
local remote_shout = Instance.new("RemoteEvent")
remote_shout.Name = "shout"
remote_shout.Parent = rivet_remotes
local remote_launch = Instance.new("RemoteEvent")
remote_launch.Name = "launch"
remote_launch.Parent = rivet_remotes
local remote_land = Instance.new("RemoteEvent")
remote_land.Name = "land"
remote_land.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local rivet_readuint, rivet_readint
local rivet_pack, rivet_unpack = {}, {}

do
	rivet_readuint, rivet_readint = readuint, readint

	function rivet_unpack.launch(b, x)
		if type(b) ~= "buffer" then
			return false
		end

		local len, at = buffer.len(b), 0
		local a1
		a1, at = readint(b, at, len)

		if a1 == nil then
			return false
		end

		if at ~= len then
			return false
		end

		return true, a1
	end
end

local function launch(player, rivet_b)
	if type(rivet_b) ~= "buffer" then
		return
	end

	local rivet_len, rivet_at = buffer.len(rivet_b), 0
	local speed
	speed, rivet_at = rivet_readint(rivet_b, rivet_at, rivet_len)

	if speed == nil then
		return
	end

	if rivet_at ~= rivet_len then
		return
	end

	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3], rivet_r[4] = rivet_r[1], player, rivet_stamp + 1, rivet_b
	remote_tell:FireClient(player, `speed {speed}`)
end

remote_launch.OnServerEvent:Connect(rivet_thread("remote `launch`", launch, true, nil, 1))
rivet_said[1] = {"launch", rivet_unpack.launch, "v"}

local function land(player)
	print("landed")
end

remote_land.OnServerEvent:Connect(rivet_thread("remote `land`", function(player)
	local rivet_r = rivet_ring
	rivet_ring, rivet_r[2], rivet_r[3] = rivet_r[1], player, rivet_stamp + 2
	land(player)
end, true, nil, 2))

rivet_said[2] = {"land", false}

Players.PlayerAdded:Connect(rivet_thread("`on` at lints-roblox.rivet:19", function(player)
	print("joined")
end, true))

workspace.ChildAdded:Connect(rivet_thread("`on` at lints-roblox.rivet:23", function(child)
	print(child.Name)
end, true))

local red: Color3 = Color3.new(255, 0, 0)
local fine: Color3 = Color3.new(1, 0.5, 0)
local hot: Color3 = Color3.new(200, 40, 0)
local part = Instance.new("Part")
part.Color = red
part.Parent = workspace
part.Color = fine
part.Color = hot
local spot: CFrame = CFrame.new(1, 2, 3)
spot:Inverse()
Vector3.new(1, 2, 3)
print(spot.X)

--!optimize 2
-- Written by Rivet from limit.rivet at -O1. Edit the Rivet file, not this one.
local rivet_remotes = Instance.new("Folder")
rivet_remotes.Name = "RivetRemotes"
local remote_cast = Instance.new("RemoteEvent")
remote_cast.Name = "cast"
remote_cast.Parent = rivet_remotes
local remote_report = Instance.new("RemoteEvent")
remote_report.Name = "report"
remote_report.Parent = rivet_remotes
local remote_free = Instance.new("RemoteEvent")
remote_free.Name = "free"
remote_free.Parent = rivet_remotes
rivet_remotes.Parent = game:GetService("ReplicatedStorage")
local function rivet_limit(per_second: number): (Player) -> boolean
	local most = math.max(per_second, 1)
	local buckets = {}
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)
	return function(player)
		local now = os.clock()
		local bucket = buckets[player]
		if bucket == nil then
			bucket = { most, now }
			buckets[player] = bucket
		end
		local calls = math.min(most, bucket[1] + (now - bucket[2]) * per_second)
		bucket[2] = now
		if calls < 1 then
			bucket[1] = calls
			return false
		end
		bucket[1] = calls - 1
		return true
	end
end
local remote_cast_limit = rivet_limit(4)
local remote_report_limit = rivet_limit(0.5)
local function cast(player, ability, at)
	print(`{player.Name} casts at {at.X}`)
end
remote_cast.OnServerEvent:Connect(function(player, ability, at)
	if not remote_cast_limit(player) then
		return
	end
	if not (ability == "Sword" or ability == "Heal") then
		return
	end
	if not (typeof(at) == "Vector3" and (at.X + at.Y + at.Z) * 0 == 0) then
		return
	end
	cast(player, ability, at)
end)
local function report(player, text)
	print(text)
end
remote_report.OnServerEvent:Connect(function(player, text)
	if not remote_report_limit(player) then
		return
	end
	if not (type(text) == "string") then
		return
	end
	report(player, text)
end)
local function free(player)
	print(player.Name)
end
remote_free.OnServerEvent:Connect(function(player)
	free(player)
end)
return nil

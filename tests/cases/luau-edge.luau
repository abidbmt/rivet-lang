-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local network = ReplicatedStorage:FindFirstChild("network") or error("`ReplicatedStorage.FindFirstChild(\"network\")` is nil")
local hits = network:FindFirstChild("hit")

if hits ~= nil and not hits:IsA("BindableEvent") then
	hits = nil
end

if hits == nil then
	hits = error("`network.FindFirstChild(\"hit\") as? BindableEvent` is nil")
end

local log = network:FindFirstChild("log")

if log ~= nil and not log:IsA("BindableEvent") then
	log = nil
end

if log == nil then
	log = error("`network.FindFirstChild(\"log\") as? BindableEvent` is nil")
end

hits.Event:Connect(rivet_thread("`on` at luau-edge.rivet:7", function(who, target, at, kind)
	local player = who

	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		player = nil
	end

	if player == nil then
		return
	end

	local part = target

	if not (typeof(part) == "Instance" and part:IsA("BasePart")) then
		part = nil
	end

	if part == nil then
		return
	end

	local spot: vector = (if typeof(at) == "Vector3" then at else nil) or part.Position
	local name: string = (if type(kind) == "string" then kind else nil) or "none"
	log:Fire("hit", player.Name, part, spot.X, name)
	log:Fire()
end, true))

local _1 = rivet_playing()
hits:Fire(_1[1] or rivet_past_end(_1, 1), workspace:FindFirstChild("Goblin"), Vector3.new(1, 2, 3), "slash")

for _, player in rivet_playing() do
	local body = player.Character

	if body ~= nil and not body:IsA("Model") then
		body = nil
	end

	if body == nil then
		continue
	end

	log:Fire("body", body.PrimaryPart)
end

-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local random: Random = Random.new(os.clock())
local spots: {any} = {Vector3.new(0, 1, 0), Vector3.new(4, 1, 0), Vector3.new(8, 1, 0)}
local template = Instance.new("Part")
template.Name = "Crate"
template.Anchored = true
template.Size = Vector3.new(2, 2, 2)

local function place_crate()
	local crate = template:Clone()

	if crate == nil then
		return nil
	end

	local _1 = random:NextInteger(1, #spots)
	crate.Position = spots[_1] or rivet_past_end(spots, _1)
	crate.Parent = workspace

	rivet_until(crate:GetPropertyChangedSignal("Position"):Connect(rivet_thread("`on` at roblox-signatures.rivet:11", function()
		rivet_logs:Output("{crate.Name} moved to {crate.Position.Y}", { ["crate.Name"] = crate.Name, ["crate.Position.Y"] = crate.Position.Y })
	end, true)), crate)

	return crate
end

local function play(animator, animation)
	local track = animator:LoadAnimation(animation)
	track:Play()
	return track
end

local crate = place_crate()

if crate ~= nil then
	crate.Position = Vector3.new(0, 5, 0)
end

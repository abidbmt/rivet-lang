-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_kids_Chest__Controller = {"AnimationController", "Animator", "Animator"}
local rivet_kids_Chest = {"Model", "Controller", rivet_kids_Chest__Controller, "Open", "Animation"}
local rivet_kids_Body = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}

local function rivet_is_Body(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Humanoid")

	if c1 == nil or not c1:IsA("Humanoid") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("HumanoidRootPart")

	if c2 == nil or not c2:IsA("BasePart") then
		return nil, nil, nil
	end

	return x, c1, c2
end

local function open(found)
	local chest = rivet_as_kids(found, rivet_kids_Chest)

	if chest == nil then
		return
	end

	local track = rivet_child_sure(rivet_child_sure(chest, "Controller"), "Animator"):LoadAnimation(rivet_child_sure(chest, "Open"))
	track:Play()
	local glow = rivet_child(chest, "Glow", "BasePart")

	if glow ~= nil then
		glow.Transparency = 1
	end

	local it_
	local it = rivet_child(chest, "Lock", "BasePart")

	if it ~= nil then
		it_ = rivet_child(it, "Sparks", "ParticleEmitter")
	else
		it_ = nil
	end

	if it_ ~= nil then
		it_:Emit(10)
	end

	print(chest.Name)
end

local function near(player, at: vector)
	local body, _1, _2 = rivet_is_Body(player.Character, false)

	if body == nil then
		return false
	end

	return _1.Health > 0 and vector.magnitude(_2.Position - at) < 10
end

workspace.ChildAdded:Connect(rivet_thread("`on` at children.rivet:38", @native function(child)
	open(child)

	for _, player in rivet_playing() do
		if near(player, Vector3.new(0, 0, 0)) then
			print(player.Name)
		end
	end
end, true))

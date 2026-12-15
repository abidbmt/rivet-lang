--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from kept-children.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end

	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]

		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

local function rivet_child_sure(x: Instance, name: string, ...): Instance
	local c = x:FindFirstChild(name)

	if c == nil then
		error(`{x:GetFullName()} has no {name}`, 2)
	end

	return c
end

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

local function health_twice(found, between)
	local body, _1 = rivet_is_Body(found)

	if body == nil then
		return 0
	end

	local before: number = _1.Health
	between(body)
	return before + rivet_child_sure(body, "Humanoid").Health
end

local function swap(body)
	rivet_child_sure(body, "Humanoid"):Destroy()

	do
		local _2 = Instance.new("Humanoid")
		_2.Health = 50
		_2.Parent = body
	end
end

return nil

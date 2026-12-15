--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from sound-again.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_template(item: any): Instance
	local t = item.template

	if t == nil then
		t = Instance.new(item.class)
		t.Name = item.name

		if item.class == "Animation" then
			t.AnimationId = item.id
		else
			t.SoundId = item.id

			for k, v in item.props do
				t[k] = v
			end
		end

		item.template = t
	end

	return t
end

local function rivet_animator(x: Instance, ...): Animator
	if x:IsA("Animator") then
		return x
	end

	local holder = x

	if x:IsA("Model") then
		holder = x:FindFirstChildOfClass("Humanoid") or x:FindFirstChildOfClass("AnimationController")

		if holder == nil then
			error(`{x:GetFullName()} has no Humanoid or AnimationController to play an animation`, 3)
		end
	end

	local a = holder:FindFirstChildOfClass("Animator")

	if a == nil then
		if game:GetService("RunService"):IsClient() then
			error(`{holder:GetFullName()} has no Animator yet: the server makes it`, 3)
		end

		a = Instance.new("Animator")
		a.Parent = holder
	end

	return a
end

local rivet_held = setmetatable({}, { __mode = "k" })
local rivet_voices = setmetatable({}, { __mode = "k" })

local function rivet_asset(item: any, x: Instance, ...): any
	local held = rivet_held[x]

	if held == nil then
		held = {}
		rivet_held[x] = held

		x.Destroying:Connect(function()
			rivet_held[x] = nil
		end)
	end

	local v = held[item]

	if v == nil then
		if item.class == "Animation" then
			v = rivet_animator(x):LoadAnimation(rivet_template(item))

			for k, value in item.props do
				v[k] = value
			end
		else
			v = rivet_template(item):Clone()
			v.Parent = x
			rivet_voices[v] = {}
		end

		held[item] = v
	end

	return v
end

local function rivet_sound_play(s: Sound)
	local copies = rivet_voices[s]

	if copies == nil or not s.IsPlaying or s.Looped then
		s:Play()
		return
	end

	local copy = s:Clone()
	copy.TimePosition = 0
	copy.Parent = s.Parent
	copies[copy] = true

	copy.Ended:Once(function()
		copies[copy] = nil
		copy:Destroy()
	end)

	copy:Play()
end

local function rivet_sound_stop(s: Sound)
	s:Stop()
	local copies = rivet_voices[s]

	if copies ~= nil then
		for copy in copies do
			copy:Destroy()
		end

		table.clear(copies)
	end
end

local asset_Axe = {
	swish = { name = "swish", class = "Sound", id = "rbxasset://sounds/swordslash.wav", props = { Volume = 0.5, RollOffMaxDistance = 60 } },
	birds = { name = "birds", class = "Sound", id = "rbxassetid://9116971178", props = { Looped = true } },
}

local function rig(name: string)
	local model = Instance.new("Model")
	model.Name = name

	do
		do
			local _1 = Instance.new("Humanoid")
			_1.Parent = model
		end
	end

	model.Parent = workspace
	return model
end

local function swing(body)
	rivet_sound_play(rivet_asset(asset_Axe.swish, body))
end

@native local function sounds(body, name: string)
	local found: {any} = {}

	for _, child in body:GetChildren() do
		local sound = child

		if not sound:IsA("Sound") then
			sound = nil
		end

		if sound ~= nil then
			if sound.Name == name then
				table.insert(found, sound)
			end
		end
	end

	return found
end

local function playing(body, name: string)
	local _2 = sounds(body, name)
	local _3 = {}
	local _4 = 0

	for _, s in _2 do
		if s.IsPlaying then
			_4 += 1
			_3[_4] = s
		end
	end

	return #_3
end

return nil

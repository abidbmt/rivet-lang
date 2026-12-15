--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from tree-by-hand.rivet at -O1. Edit the Rivet file, not this one.
local function dummy_by_hand(home: vector)
	local model = Instance.new("Model")
	model.Name = "Dummy"
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.CFrame = CFrame.new(home)
	root.Anchored = true
	root.Parent = model

	do
		local _1 = Instance.new("Humanoid")
		_1.Parent = model
	end

	model.PrimaryPart = root
	model.Parent = workspace
	return root
end

local function dummy(home: vector)
	local model_ = Instance.new("Model")
	model_.Name = "Dummy"
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.CFrame = CFrame.new(home)
	root.Anchored = true
	root.Parent = model_

	do
		local _2 = Instance.new("Humanoid")
		_2.Parent = model_
	end

	model_.Parent = workspace
	return root
end

local function tag_by_hand(target)
	local tag = Instance.new("StringValue")
	tag.Name = "Tag"
	tag.Value = "hit"
	local source = Instance.new("ObjectValue")
	source.Name = "Source"
	source.Parent = tag
	tag.Parent = target
end

local function lamp(stand)
	local bulb = Instance.new("Part")
	bulb.Name = "Bulb"
	bulb.Anchored = true
	bulb.Parent = stand

	do
		local _3 = Instance.new("PointLight")
		_3.Parent = bulb
	end

	local spare = Instance.new("Part")
	spare.Name = "Spare"
	spare.Parent = stand
end

local function card(stand)
	local card_ = Instance.new("Frame")
	card_.Name = "Card"
	local _4 = Instance.new("UICorner")
	_4.Parent = card_
	_4.CornerRadius = UDim.new(0, 8)
	card_.Parent = stand
end

local stand = Instance.new("Folder")
stand.Name = "Stand"
stand.Parent = workspace
lamp(stand)
card(stand)
tag_by_hand(dummy_by_hand(Vector3.new(0, 3, 0)))
tag_by_hand(dummy(Vector3.new(5, 3, 0)))
return nil

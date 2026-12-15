local runService = game:GetService("RunService")

local MODULES
local module = {}

local allHydraulics = {}

function module.Register(model)
	--Registers the model for constant leg size updating
	local erStr = type(model) == "userdata" and model.Name or tostring(model)
	assert(not allHydraulics[model],"Attempting to re-register model \""..erStr.."\" in HydraulicLib")
	
	--Gotta find our essentials
	local adjustableHeight = model.PrimaryPart:FindFirstChild("AdjustableHeight")
	if not adjustableHeight then
		return
	end
	
	allHydraulics[model] = {
		legsArray = model.Model.Legs:GetChildren();
		feetArray = model.Model.Feet:GetChildren();
		underbaseSize = model.Model.Underbase.PrimaryPart.Size;
		feetSize = model.Model.Underbase.PrimaryPart.Size;
	}
end

function module.Unregister(model)
	--Stops the model from constant leg size updating
	allHydraulics[model] = nil
end

function module.Resize(model,arrayData)
	--One-time resize
	
	if not model or not model.PrimaryPart then
		if model then
			allHydraulics[model] = nil
		end
		return
	end
	
	local adjustableHeight = model.PrimaryPart:FindFirstChild("AdjustableHeight")
	if not adjustableHeight then
		return
	end
	
	if not arrayData then
		arrayData = {
			legsArray = model.Model.Legs:GetChildren();
			feetArray = model.Model.Feet:GetChildren();
			underbaseSize = model.Model.Underbase.PrimaryPart.Size;
			feetSize = model.Model.Underbase.PrimaryPart.Size;
		}
	end
	
	--Gotta get the base part
	local Base = model.Parent and model.Parent:FindFirstChild("Base")
	if not Base then
		return
	end
	
	local modelSizeY = model.PrimaryPart.Size.y
	local feetSizeY = arrayData.feetSize.y
	local underbaseSizeY = arrayData.underbaseSize.y
	local originHeight = Base.Position.y + Base.Size.y*.5
	local totalDelta = model.PrimaryPart.Position.y - modelSizeY*.5 - originHeight
	local legLength = totalDelta - feetSizeY - underbaseSizeY
	
	local feetHeight = originHeight + feetSizeY*.5
	
	legLength = legLength < 0 and .1 or legLength
	
	for _,part in next,arrayData.legsArray do
		part.Size = Vector3.new(part.Size.x,legLength,part.Size.z)
		
		local a = model.PrimaryPart:FindFirstChild(part.Name)
		if a then
			local top = a.WorldCFrame
			part.CFrame = top * CFrame.new(0,-legLength*.5,0)
		end
	end
	
	local footConstruct = {}
	for _,footModel in next,arrayData.feetArray do
		--Grab our original offsets
		for _,footPart in next,footModel:GetChildren() do
			if footPart ~= footModel.PrimaryPart then
				footConstruct[footPart] = footModel.PrimaryPart.CFrame:inverse() * footPart.CFrame
			end
		end
	end
	
	for _,footModel in next,arrayData.feetArray do
		if footModel.ClassName == "Model" then
			
			local connectionAttachment = footModel.PrimaryPart.ConnectionPoint
			local inFootOffset = connectionAttachment.CFrame:inverse()
			local correspondingLeg = model.Model.Legs[footModel.Name]
			
			local footCF = correspondingLeg.CFrame * CFrame.new(0,-legLength*.5,0) * inFootOffset
			for _,footPart in next,footModel:GetChildren() do
				if footPart ~= footModel.PrimaryPart then
					footPart.CFrame = footCF * footConstruct[footPart]
				else
					footPart.CFrame = footCF
				end
			end
		end
	end
	
end

function setAllPartProperties(model,prop,val,exclusiveT)
	if type(exclusiveT) ~= 'table' then
		exclusiveT = {exclusiveT}
	end
	
	local function isExcluded(obj)
		for i = 1,#exclusiveT do
			if obj == exclusiveT[i] then
				return true
			end
		end
		return false
	end
	
	local function recursive(obj)
		for _,v in next,obj:GetChildren() do
			recursive(v)
		end
		--print(obj,
		if obj:IsA'BasePart' and not isExcluded(obj) then
			obj[prop] = val
		end
	end
	
	recursive(model)
end

function module.init(modules)
	MODULES = modules
end

runService.Heartbeat:Connect(function()
	for model,modelData in next,allHydraulics do
		module.Resize(model,modelData)
	end
end)

return module
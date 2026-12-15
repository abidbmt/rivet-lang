local count = 0
local finished = false
local donzo = false

local function check()
	if script.Parent.Ice.Transparency == 0 and script.Parent.Fire.Transparency == 0 and script.Parent.Lightning.Transparency == 0 then
		local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
		if owner and (not owner.InnoElementPending.Value) and (not owner.InnoElementComplete.Value) then
			owner.InnoElementPending.Value = true
			game.ReplicatedStorage.Hint:FireClient(owner,"The elements have been fused! Go see the Innovator!")
		end
	end
end

local sum = 0

script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 50 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,15)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+15RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Plastic"
			hit.BrickColor=BrickColor.new("Medium stone grey")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Mid gray")
			wait(0.08)
			hit.BrickColor=BrickColor.new("White")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
						
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					cash.Value = cash.Value + math.floor(hit.Cash.Value*2)				
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.floor(hit.Cash.Value*2))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.4,1,0.6),1,298181829)
					
					if not finished then
						if hit.Name == "Fire Mine" then
							script.Parent.Fire.Transparency = 0
							check()
						elseif hit.Name == "Ice Mine" then
							script.Parent.Ice.Transparency = 0
							check()
						elseif hit.Name == "Lightning Mine" then
							script.Parent.Lightning.Transparency = 0
							check()
						end
					end	
					
					if not donzo then
						if owner.InnoEventProgress.Value < 1000 then
							sum = sum + (hit.Reflectance * 3) + 0.1
							if sum >= 2 then
								sum = 0
								owner.InnoEventProgress.Value = owner.InnoEventProgress.Value + 1
								game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,tostring(owner.InnoEventProgress.Value).."/1000",Color3.new(1,1,0.1),2,245520987)

							end
						else
							donzo = true
							game.ReplicatedStorage.Hint:FireClient(owner,"The generator is ready! Talk to the Innovator to finish the quest!")
						end
					end
										
				end
			end
		end)
		hit:Destroy()
	end
end)
script.Parent.Ice.Transparency = 1
script.Parent.Fire.Transparency = 1
script.Parent.Lightning.Transparency = 1

wait(1)

local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
if owner then
	if owner.InnoElementComplete.Value or owner.InnoElementPending.Value then
		finished = true
		script.Parent.Ice.Transparency = 0
		script.Parent.Fire.Transparency = 0
		script.Parent.Lightning.Transparency = 0
	end
	if owner.InnoRocketComplete.Value then
		donzo = true
	end
end
local count = 0
local amount = 0
local function Particle(Position)
	spawn(function()
	local Part = Instance.new("Part")
		Part.Size = Vector3.new(1,1,1)
		Part.Transparency = 1
		Part.CanCollide = false
		Part.Name = "DripPart"
		local Drip = script.Parent.Drip:Clone()
		Drip.Parent = Part
		Drip.PlaybackSpeed = math.random(90,110)/100
		Drip.Volume = math.random(20,40)/100
		local Boom = script.Parent.Boom:Clone()
		Boom.Parent = Part
		Part.Parent = script.Parent
		Part.CFrame = Position
		Boom.Enabled = true
		Drip:Play()
		wait(0.1)
		Boom.Enabled = false
		wait(0.6)
		Part:Destroy()
	end)
end

script.Parent.Lava.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
		
		if hit:FindFirstChild("Hyper") and hit.Reflectance > 0 then
			count = count + 1
			amount = amount + (hit.Cash.Value * 10)
			
			if count >= 150 then
				script.Parent.Fuse.Transparency = 0
				local Click = Instance.new("ClickDetector", script.Parent.Fuse)
				script.Parent.Fuse.Worth.Value = amount
				script.Parent.Fuse.Fire.Enabled = true
				script.Parent.Fuse.PointLight.Enabled = true
				script.Parent.Fuse.Sound:Play()
				count = 0
				amount = 0
			end
			
			script.Parent.Lava.Mesh.Scale = Vector3.new(0.95,count/15,0.95)
			script.Parent.Lava.Transparency = 1 - count/150
			
			Particle(hit.CFrame)
		end
	
		hit:Destroy()
	end
end)


local Debounce = true
game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		if Debounce and script.Parent.Fuse:FindFirstChild("ClickDetector") then
			Debounce = false

				script.Parent.Fuse.Fire.Enabled = false
				script.Parent.Fuse.PointLight.Enabled = false
			script.Parent.Fuse.ClickDetector:Destroy()
			
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
			local amount = script.Parent.Fuse.Worth.Value
			if cash then
				cash.Value = cash.Value + amount
				
				local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
				local Money = MoneyLib.HandleMoney(amount)
				game.ServerStorage.Currency:Fire(owner,script.Parent.Fuse,"+"..Money,Color3.new(1,1,1),1,298181829)
					
			end		
			pcall(function()
				game.BadgeService:AwardBadge(owner.userId,685906217)
			end)
			
			script.Parent.Fuse.Worth.Value = 0
			script.Parent.Fuse.Transparency = 0.9	
		
		
			wait(0.5)
			Debounce = true
	
		end
	end
end)
wait(math.random(1,1000)/500)
repeat wait() until script.Parent.Parent.Parent:FindFirstChild("Producing")
local lib = require(game.ReplicatedStorage.OreLibrary)
local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)

local Amount = 0

local Count = 0

print("doing Something")
script.Parent.Absorb.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and hit.BrickColor == BrickColor.new("Medium stone grey") then
		hit:Destroy()
		Count = Count + 1
		script.Parent.Screen.SurfaceGui.TextLabel.Text = Count

	end
end)

local function Drop()
	if Count > 0 then
		Count = Count - 1
		script.Parent.Screen.SurfaceGui.TextLabel.Text = Count
		if script.Parent.Parent.Parent.Producing.Value then
		
					
		local part,cash = lib.newOre(script.Parent.Parent, script.Parent.Parent.Name)



			cash.Value = 500
			part.TopSurface = "Smooth"
			part.BottomSurface = "Smooth"
			part.BrickColor = BrickColor.new("Dark stone grey")
			part.CFrame = script.Parent.Return.CFrame
			part.Size=Vector3.new(1,1,1) -- Size of the drops
			Amount = Amount + 1
			if Amount == 100 then
				pcall(function()
		--			game:GetService("BadgeService"):AwardBadge(owner.userId,684166979)
				end)
			end
		end
	end
end

local function Award()
	if Count > 0 then
		Count = Count - 1
		owner.EventSteel.Value = owner.EventSteel.Value + 1
		local Amount = owner.EventSteel.Value
		if Amount > 50 then
			game.ServerStorage.Currency:Fire(owner,script.Parent.Button,"Inventory Full",Color3.new(0.4,0.4,0.4),1,373341604)
		else
			game.ServerStorage.Currency:Fire(owner,script.Parent.Button,"+1 Steel ("..Amount.."/50)",Color3.new(0.7,0.7,0.7),1,373341604)
			if Amount == 50 then
				game.ReplicatedStorage.Hint:FireClient(owner,"Visit the Innovator to claim your reward!")
			end
		end

	end
end

local Debounce = true
game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent and Player == owner then
		if Debounce then
			if owner.EventStage.Value == 1 then
				Award()
			else
				Drop()		
			end
			Debounce = false
			script.Parent.Button.BrickColor = BrickColor.new("Black")
			script.Parent.Button.PointLight.Enabled = false
			wait(0.2)
			Debounce = true
			script.Parent.Button.BrickColor = BrickColor.new("Lime green")
			script.Parent.Button.PointLight.Enabled = true
		end
	end
end)
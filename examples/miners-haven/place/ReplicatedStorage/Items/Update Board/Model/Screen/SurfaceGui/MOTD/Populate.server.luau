
	local function getItemFromId(Id)
		for i,Item in pairs(game.ReplicatedStorage.Items:GetChildren()) do
			if Item.ItemId.Value == Id then
				return Item
			end
		end
	end
	
	local GUI = game.StarterGui:FindFirstChild("GUI") or game.ReplicatedStorage:FindFirstChild("GUI")	
	
	local BG = GUI.MOTD.BG:Clone()
	BG.Parent = script.Parent
	
	local Body = GUI.MOTD.Body:Clone()
	Body.Parent = script.Parent
	
	if script.Parent.Body.newitems.Visible then
		local max = #game.ReplicatedStorage.Items:GetChildren()
		--local min = script.Parent.NewItemId.Value
		local min = GUI.MOTD.NewItemId.Value
		local count = (max - min + 1)
		local total = count
		
		if count > 1 then
			for i = 0,((max-min)) do
				local Item = getItemFromId(min + i)
				if Item and Item:FindFirstChild("Omit") then
					total = total - 1
				end
			end
		end
		
		if count > 1 then
			for i = 0,((max-min)) do
				local Item = getItemFromId(min + i)
				if Item and Item:FindFirstChild("Omit") == nil then
					local Button = script.Parent.Body.newitems.SampleItem:Clone()
					Button.Name = Item.Name
					Button.ItemId.Value = Item.ItemId.Value
					Button.Thumbnail.Image = "rbxassetid://"..Item.ThumbnailId.Value
					local Tier = game.ReplicatedStorage.Tiers:FindFirstChild(Item.Tier.Value)
					if Tier then
						Button.ImageColor3 = Tier.TierBackground.Value
						Button.Inner.ImageColor3 = Tier.TierBackground.Value						
					end
					if count * 92 > script.Parent.Body.newitems.Items.AbsoluteSize.X then
						Button.Size = UDim2.new(1/total,0,1,0)
					else
						Button.Size = UDim2.new(0,92,0,92)
					end					
					Button.Visible = true
					if Button.AbsoluteSize.Y > Button.AbsoluteSize.X then
						Button.Thumbnail.SizeConstraint = Enum.SizeConstraint.RelativeYY
					else
						Button.Thumbnail.SizeConstraint = Enum.SizeConstraint.RelativeXX
					end
					Button.Parent = script.Parent.Body.newitems.Items
				end  
			end
			
		
			
		else
			script.Parent.Body.newitems.Visible = false
		end
	end	
	

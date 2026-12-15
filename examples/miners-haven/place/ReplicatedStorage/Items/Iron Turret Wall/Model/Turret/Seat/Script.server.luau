local Seat = script.Parent
local Tool = Seat.Parent.Turret

Seat.DescendantAdded:connect(function(Weld)
	if Weld.Name == "SeatWeld" and Weld:IsA("Weld") then
		if Weld.Part1 then
			local Char = Weld.Part1.Parent
			local Player = game.Players:GetPlayerFromCharacter(Char)
			if Player then
				Tool:clone().Parent = Player.Backpack
			end
		end
	end
end)

Seat.DescendantRemoving:connect(function(Weld)
	if Weld:IsA("Weld") then
		if Weld.Part1 then
			local Char = Weld.Part1.Parent
			local Player = game.Players:GetPlayerFromCharacter(Char)
			if Player then
				if Player.Backpack:FindFirstChild("Turret") then
					Player.Backpack.Turret.Main.ResetIcon:Invoke()
				elseif Player.Character ~= nil and Player.Character:FindFirstChild("Turret") then
					Player.Character.Turret.Main.ResetIcon:Invoke()
				end
			end
		end
	end
end)

Seat.ChildAdded:connect(function(seatWeld)
	if seatWeld.Name == "SeatWeld" and seatWeld:IsA("Weld") then
		local rootPart = seatWeld.Part1
		local torso = rootPart.Parent:FindFirstChild("Torso")
		local humanoid = rootPart.Parent:FindFirstChild("Humanoid")
		
		if rootPart and torso and humanoid and game.Players:GetPlayerFromCharacter(rootPart.Parent) then
			rootPart.CFrame = Seat.CFrame * CFrame.new(0,Seat.Size.Y/2 + 1.5,0)
			humanoid.Sit = true
			if torso:FindFirstChild("Left Hip") then
				torso["Left Hip"].DesiredAngle = -1.57
			end
			if torso:FindFirstChild("Left Shoulder") then
				torso["Left Shoulder"].DesiredAngle = -1.57
			end
			if torso:FindFirstChild("Right Hip") then
				torso["Right Hip"].DesiredAngle = 1.57
			end
			if torso:FindFirstChild("Right Shoulder") then
				torso["Right Shoulder"].DesiredAngle = 1.57
			end
		else
			spawn(function()
				seatWeld:Destroy()
			end)
		end
	end
end)
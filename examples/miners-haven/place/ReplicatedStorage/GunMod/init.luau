local GunMod = {}
GunMod.Damage = function(Hum, Dmg, Dealer)

	local Emn=game.Players:GetPlayerFromCharacter(Hum.Parent)
	if Emn then
		if Emn == Dealer then
			return "Self"
		elseif Emn.TeamColor == Dealer.TeamColor and not Emn.Neutral and not Dealer.Neutral then
			return "Friendly"
		end
	end

	if Hum.Parent:FindFirstChild("ForceField") or Hum:FindFirstChild("Safe") then
		return "ForceField"
	end
	local Tag = Instance.new("ObjectValue")
	Tag.Value = Dealer
	Tag.Parent = Hum
	game.Debris:AddItem(Tag,5)
	Hum:TakeDamage(Dmg)
	return "Hit"

end

GunMod.localIni = function(lscript)

	print(lscript:GetFullName())
	local Tool = lscript.Parent
	
	local Player=game.Players.LocalPlayer
	local Handle = Tool:WaitForChild("Handle")
	local GUI = script:WaitForChild("Ammo")
	
	local Human
	
	local Active = true
	local Script = Tool:WaitForChild("Gun")
	local Func = Script:WaitForChild("Func")
	
	local Delay = Func:InvokeServer("Delay")
	
	local HitSound = Instance.new("Sound")
	HitSound.SoundId = "rbxassetid://160432334"
	HitSound.Volume = 1
	HitSound.Parent = GUI
	
	local ShieldSound = Instance.new("Sound")
	ShieldSound.SoundId = "rbxassetid://147535646"
	ShieldSound.Volume = 1
	ShieldSound.Parent = GUI
	
	local MaxAmmo = Tool:WaitForChild("MaxAmmo")
	local GUILength = 50
	local GUIHeight = 10
	if MaxAmmo.Value >= 1000 then
		GUILength = 280
		GUIHeight = 24
	elseif MaxAmmo.Value >= 300 then
		GUILength = 280
		GUIHeight = 20
	elseif MaxAmmo.Value >= 200 then
		GUILength = 250
		GUIHeight = 16
	elseif MaxAmmo.Value >= 100 then
		GUILength = 230
		GUIHeight = 14
	elseif MaxAmmo.Value >= 60 then
		GUILength = 200
		GUIHeight = 12
	elseif MaxAmmo.Value >= 40 then
		GUILength = 180
	elseif MaxAmmo.Value >= 30 then
		GUILength = 150
	elseif MaxAmmo.Value >= 20 then
		GUILength = 120
	elseif MaxAmmo.Value >= 15 then
		GUILength = 90
	elseif MaxAmmo.Value >= 10 then
		GUILength = 70  
	end
	
	GUI.Frame.Size = UDim2.new(0,GUILength,0,GUIHeight)
	GUI.Frame.Position = UDim2.new(0.5,-(GUILength/2),0.9,-(50 + GUIHeight/2))
	
	
	function Reload(mouse)
		if Active and Human and Human.Health > 0 then
			local Reloading = true
			spawn(function()
				while Reloading do
					GUI.Frame.Reload.Text = "."
					wait(0.2)
					GUI.Frame.Reload.Text = ".."
					wait(0.2)
					GUI.Frame.Reload.Text = "..."
					wait(0.2)
					GUI.Frame.Reload.Text = ""
				end
			end)
			Active = false
			mouse.Icon="rbxasset://textures\\GunWaitCursor.png"
			if Tool.Handle:FindFirstChild("Reload") then
				Tool.Handle.Reload:Play()
			end
			Func:InvokeServer("Reload")
			mouse.Icon="rbxasset://textures\\GunCursor.png"
			Active = true
			Reloading = false
		end
	end
	
	function Fire(Pos, mouse)
		if Active and Human and Human.Health > 0 then
			Active = false
			
			spawn(function()
				wait(Delay)
				Active = true
				local Auto = Tool:FindFirstChild("Auto")
				if Auto and MouseDown and Tool.Ammo.Value > 0 then
					Fire(mouse.hit.p, mouse)
				end
			end)
	
			if Handle and Handle:FindFirstChild("Fire") then
				Tool.Handle.Fire:Play()
			end
	
			local Succ = Func:InvokeServer("Fire",Pos)
	

			
			if Succ == "Hit" and HitSound then
	
				GUI.Frame.BackgroundColor3 = Color3.new(1, 139/255, 139/255)
				GUI.Frame.BorderColor3 = Color3.new(1, 139/255, 139/255)
				GUI.Frame.BorderSizePixel = GUI.Frame.BorderSizePixel + 3
				local HS = HitSound:Clone()
				HS.Parent = HitSound.Parent
				HS:Play()
				game.Debris:AddItem(HS,0.3)
				wait(0.2)
				GUI.Frame.BorderSizePixel = GUI.Frame.BorderSizePixel - 3
				if GUI.Frame.BorderSizePixel == 3 then
					GUI.Frame.BackgroundColor3 = Color3.new(139/255, 139/255, 139/255)
					GUI.Frame.BorderColor3 = Color3.new(139/255, 139/255, 139/255)
				end
				
			elseif Succ == "ForceField" and HitSound then
				GUI.Frame.BackgroundColor3 = Color3.new(139/255, 139/255, 1)
				GUI.Frame.BorderColor3 = Color3.new(139/255, 139/255, 1)
				GUI.Frame.BorderSizePixel = GUI.Frame.BorderSizePixel + 3
				local HS = ShieldSound:Clone()
				HS.Parent = HitSound.Parent
				HS:Play()
				game.Debris:AddItem(HS,0.4)	
				wait(0.35)
				GUI.Frame.BorderSizePixel = GUI.Frame.BorderSizePixel - 3
				if GUI.Frame.BorderSizePixel == 3 then
					GUI.Frame.BackgroundColor3 = Color3.new(139/255, 139/255, 139/255)
					GUI.Frame.BorderColor3 = Color3.new(139/255, 139/255, 139/255)
				end				
			end
			
		end
	end
	
	function mouseDown(mouse)
		MouseDown=true
		
	
		if Tool.Ammo.Value > 0 then
			Fire(mouse.hit.p, mouse)
		else
			Reload(mouse)
		end
	
	
	end
	
	Tool.Ammo.Changed:connect(function()
		if Tool.Ammo.Value <= 0 then
			GUI.Frame.Reload.Text = "RELOAD"
			GUI.Frame.Reload.Visible = true
		else
			GUI.Frame.Reload.Visible = false
		end
		GUI.Frame.Progress.Size = UDim2.new(Tool.Ammo.Value / Tool.MaxAmmo.Value, 0, 1, 0)
	end)
	
	function mouseUp(mouse)
		MouseDown=false
	end
	
	keyDown=function(mouse,key)
		if key=="r" then
			Reload(mouse)
		end
	end
	
	-- gamepad reload
	game:GetService("UserInputService").InputBegan:connect(function(Input,Processed)
		if not Processed and Input.KeyCode == Enum.KeyCode.ButtonX and Equipped then
			Reload(game.Players.LocalPlayer:GetMouse())
		end
	end)
	
	
	local ini = false
	Tool.Equipped:connect(function(mouse)
		mouse.Icon="rbxasset://textures\\GunCursor.png"
		Equipped = true
		GUI.Parent = game.Players.LocalPlayer.PlayerGui
		Human = lscript.Parent.Parent:FindFirstChild("Humanoid")
		mouse.Button1Down:connect(function() mouseDown(mouse) end)
		mouse.Button1Up:connect(function() mouseUp(mouse) end)
		mouse.KeyDown:connect(function(key) keyDown(mouse,key) end)
		
	end)
	
	Tool.Unequipped:connect(function()
		Equipped=false
		GUI.Parent = lscript
	end)

end

return GunMod

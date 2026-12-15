wait()
local Tool = script.Parent
local Handle = Tool.Handle

local Event = game.ReplicatedStorage:WaitForChild('GunEvent')

local Player = game.Players.LocalPlayer
local Char = Player.Character

local Damage, Firerate, Spread = 15, 0.06, 3
local MouseDown = false
local Cooling = false

Char:WaitForChild("Humanoid")


function fire(Mouse)
	local Shots = {}
	while MouseDown and not Cooling do
		local Spread = Spread
		local MinSpread = -(Spread/100)*(Mouse.Hit.p - Handle.Value.Position).magnitude
		local MaxSpread = (Spread/100)*(Mouse.Hit.p - Handle.Value.Position).magnitude
		
		local RayEnd = Vector3.new(
			Mouse.Hit.p.x + math.random(MinSpread, MaxSpread),
			Mouse.Hit.p.y + math.random(MinSpread, MaxSpread),
			Mouse.Hit.p.z + math.random(MinSpread, MaxSpread)
		)
		
		--make and do a hit test along the ray
		local ray = Ray.new(Handle.Value.CFrame.p, (RayEnd - Handle.Value.CFrame.p).unit*999)
		local hit, position = game.Workspace:FindPartOnRayWithIgnoreList(ray, {Char, Handle.Value})
	
	
		--draw the ray
		--[[local distance = (position - Handle.Value.CFrame.p).magnitude
		local laser = Instance.new("Part", Handle.Value.Parent)
		laser.Name	  = "laser"
		laser.BrickColor    = BrickColor.new("Bright yellow")
		laser.Anchored      = true
		laser.CanCollide    = false
		laser.TopSurface    = Enum.SurfaceType.Smooth
		laser.BottomSurface = Enum.SurfaceType.Smooth
		laser.formFactor    = Enum.FormFactor.Custom
		laser.Size	  = Vector3.new(0.2, 0.2, distance)
		laser.CFrame	= CFrame.new(position, Handle.Value.CFrame.p) * CFrame.new(0, 0, -distance/2)]]
		
		Handle.Value.Fire:play()
	
		--add it to debris so it disappears after 0.1 seconds
		Cooling = true
		wait(Firerate)
		Cooling = false
		Shots[1] = {Handle.Value.CFrame.p, hit, position}
		Event:FireServer('Fire', Shots, Handle.Value.Fire, Damage)
	end
end

local Mousee
Char.Humanoid.Changed:connect(function(Property)
	if Property == "Jump" then
		if Mousee ~= nil then
			Mousee.Icon = ""
		end
		Tool:Destroy() -- Remove tool on unequip (can I even do that locally?)
	end
end)

Tool.Selected:connect(function(Mouse)
	Mousee = Mouse
	Mouse.Icon = "rbxasset://textures/GunCursor.png"
	Mouse.Button1Down:connect(function()
		MouseDown = true
		fire(Mouse)
	end)
	Mouse.Button1Up:connect(function()
		MouseDown = false
	end)
end)

script.ResetIcon.OnInvoke = function()
	script.Parent:Destroy()
end


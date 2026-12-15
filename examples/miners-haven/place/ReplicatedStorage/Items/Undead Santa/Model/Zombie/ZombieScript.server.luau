wait()
script.Parent.Head.Respawn:Play()
wait(1) -- Won't do anything for a full second after being spawned
local Owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Parent.Owner.Value)


script.Parent.Torso.Touched:connect(function(Hit)
	if not Hit:IsDescendantOf(script.Parent.Parent) then
		script.Parent.Humanoid.Jump = true
	end
end)

local HitDebounce = true

local Idle = true


function tagHumanoid(humanoid, player)
	local creator_tag = Instance.new("ObjectValue")
	creator_tag.Value = player
	creator_tag.Name = "creator"
	creator_tag.Parent = humanoid
end

function untagHumanoid(humanoid)
	if humanoid ~= nil then
		local tag = humanoid:findFirstChild("creator")
		if tag ~= nil then
			tag.Parent = nil
		end
	end
end

local function shouldAttack(Player)
	if Player.ActiveTycoon.Value == Owner.PlayerTycoon.Value then
		return false
	end
	return true
end

function Hit(Part)
	if Part.Parent:FindFirstChild("Humanoid") then
		local Player = game.Players:GetPlayerFromCharacter(Part.Parent)
		if (Player == nil and not Part:IsDescendantOf(script.Parent.Parent.Parent.Parent)) or (Player ~= nil and Player ~= Owner and shouldAttack(Player)) then
			if HitDebounce then
				HitDebounce = false
				script.Parent.Head.Hit:Play()
				local Humanoid = Part.Parent.Humanoid
				Part.Parent.Humanoid:TakeDamage(30)
				tagHumanoid(Humanoid, Owner)
				if Player and Player:FindFirstChild("Bitten") == nil then
					game.ServerStorage.AwardBadge:Invoke(Player,264703739)
				end
				if Part.Parent:FindFirstChild("ForceField") == nil then
					Part.Parent.Humanoid.WalkSpeed = Part.Parent.Humanoid.WalkSpeed * 0.7 
					if Part.Parent:FindFirstChild("Left Leg") then
						Part.Parent["Left Leg"]:Destroy()
					elseif Part.Parent:FindFirstChild("Right Leg") then
						Part.Parent["Right Leg"]:Destroy()
					elseif Part.Parent:FindFirstChild("Left Arm") then
						Part.Parent["Left Arm"]:Destroy()
					elseif Part.Parent:FindFirstChild("Right Arm") then
						Part.Parent["Right Arm"]:Destroy()
					end						
				end
				wait(1)
				untagHumanoid(Humanoid)
				HitDebounce = true
			end
		end
	end
end

script.Parent.ArmA.Touched:connect(Hit)
script.Parent.ArmB.Touched:connect(Hit)
script.Parent["Left Leg"].Touched:connect(Hit)
script.Parent["Right Leg"].Touched:connect(Hit)

function Scan()
	local ShortestDistance = 75
	local Target
	for i,v in pairs(game.Players:GetPlayers()) do
		if v ~= Owner and shouldAttack(v) then
			if v.Character and v.Character.HumanoidRootPart then
				local Distance = (v.Character.HumanoidRootPart.Position - script.Parent.Torso.Position).magnitude
				local RadDis = (v.Character.HumanoidRootPart.Position - script.Parent.Parent.Pad.Position).magnitude
				if Distance < ShortestDistance and RadDis <= 90 then
					-- Picks the closest target within spawn pad radius. Follows farther than it triggers.
					if v.Character.Humanoid and v.Character.Humanoid.Health > 0 then
						Target = v.Character.HumanoidRootPart
					end
				end
			end
		end 
	end
	return Target
end


while true do
	if script.Parent.Humanoid.Health <= script.Parent.Humanoid.MaxHealth - 5 then
		script.Parent.Humanoid.Health = script.Parent.Humanoid.Health + 5
	elseif script.Parent.Humanoid.Health < script.Parent.Humanoid.MaxHealth then
		script.Parent.Humanoid.Health = script.Parent.Humanoid.MaxHealth		
	end
	
	local Target = Scan()
	if Target then
		if Idle then
			script.Parent.Head.Growl.Pitch = math.random(90,110)/100
			script.Parent.Head.Growl:Play()
		end
		Idle = false
		script.Parent.Humanoid:MoveTo(Target.Position, Target)
	else
		Idle = true
		script.Parent.Humanoid:MoveTo(script.Parent.Parent.Pad.Position, script.Parent.Parent.Pad)
	end
	if Idle then
		wait(2)
	else
		wait(6)
	end
end
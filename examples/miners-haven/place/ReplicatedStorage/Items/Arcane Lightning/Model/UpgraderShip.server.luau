local max = 50
local last = os.time()

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		local multi = script.Parent.Charge.Value / max
		if hit:FindFirstChild("ArcaneBolt") == nil then
			
			local tag=Instance.new("BoolValue",hit)
			tag.Name="ArcaneBolt"
			hit.Cash.Value = math.floor(hit.Cash.Value * script.Parent.Charge.Value)
			hit.Reflectance = hit.Reflectance + (0.3 * max)
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.Color = Color3.fromRGB(248 * multi, 217 * multi, 109 * multi)
		end
	end
end)

local function update()
	local multi = script.Parent.Charge.Value / max
	for i,Part in pairs(script.Parent:GetChildren()) do
		if Part.Name == "Upgrader" or Part.Name == "ChargePart" then
			Part.Color = Color3.fromRGB(248 * multi, 217 * multi, 109 * multi)
		end
	end
	script.Parent.Upgrade.PointLight.Brightness = multi * 3
	script.Parent.BeamPart.Beam.LightEmission = multi 
	if script.Parent.Charge.Value == 0 then
		script.Parent.BeamPart.Beam.Enabled = false
	else
		script.Parent.BeamPart.Beam.Enabled = true
	end
end

script.Parent.Charge.Changed:connect(update)
update()

local Debounce = true
game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		if Debounce then
			Debounce = false
			Target.BrickColor = BrickColor.new("Black")
			Target.PointLight.Enabled = false
			if script.Parent.Charge.Value < 50 then
				script.Parent.Charge.Value = script.Parent.Charge.Value + 1
			end
			last = os.time()
			wait(0.15)
			Debounce = true
			Target.Color = Color3.fromRGB(91,154,76)
			Target.PointLight.Enabled = true
		end
	end
end)

while script.Parent do
	wait(1)
	if script.Parent.Charge.Value > 0 and os.time() - last > 30 then
		script.Parent.Charge.Value = script.Parent.Charge.Value - 1
	end
end

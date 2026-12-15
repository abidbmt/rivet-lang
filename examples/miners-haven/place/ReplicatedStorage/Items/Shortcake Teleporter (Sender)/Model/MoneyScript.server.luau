local Enabled = false
script.Parent.Lava.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and hit:FindFirstChild("TPTag") == nil then
		if Enabled then
			
		else
			hit:Destroy()
		end
	end
end)
function check()
	if script.Parent.Parent.Parent:FindFirstChild("Shortcake Teleporter (Reciever)") then
		script.Parent.Lava.Color = Color3.fromRGB(255, 152, 220)
		script.Parent.Lava.Color = Color3.fromRGB(255, 102, 204)
		Enabled = true
		script.Parent.Lava.CanCollide = false
		script.Parent.MiniLava.CanCollide = false
		script.Parent.MiniLava.PointLight.Enabled = true
		
		script.Parent.Light.PointLight.Enabled = true
		script.Parent.Light.ParticleEmitter.Enabled = true
	else
		script.Parent.Lava.BrickColor = BrickColor.new("Black")
		script.Parent.MiniLava.BrickColor = BrickColor.new("Black")
		Enabled = false
		script.Parent.MiniLava.PointLight.Enabled = false
		
		script.Parent.Light.PointLight.Enabled = false
		script.Parent.Light.ParticleEmitter.Enabled = false				
	end
	wait(5)
	return true
end

script.Parent.Parent.Parent.ChildAdded:connect(check)
script.Parent.Parent.Parent.ChildRemoved:connect(check)

check()

while check() do end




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
	if script.Parent.Parent.Parent:FindFirstChild("Orange Teleporter (Receiver)") then
		script.Parent.Lava.BrickColor = BrickColor.new("Deep orange")
		script.Parent.MiniLava.BrickColor = BrickColor.new("Deep orange")
		Enabled = true
		script.Parent.Lava.CanCollide = false
		script.Parent.MiniLava.CanCollide = false
		script.Parent.MiniLava.PointLight.Enabled = true
	else
		script.Parent.Lava.BrickColor = BrickColor.new("Black")
		script.Parent.MiniLava.BrickColor = BrickColor.new("Black")
		Enabled = false
		script.Parent.MiniLava.PointLight.Enabled = false		
	end
	wait(5)
	return true
end

script.Parent.Parent.Parent.ChildAdded:connect(check)
script.Parent.Parent.Parent.ChildRemoved:connect(check)

check()

while check() do end




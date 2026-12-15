script.Parent.Scan.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Scanned") == nil then
			hit.Cash.Value = hit.Cash.Value * 5
			hit.Reflectance = hit.Reflectance + 0.05
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Scanned"
			if hit:FindFirstChild("Fire") == nil then
				local fire = Instance.new("Fire",hit)
				wait(4)
				if fire ~= nil and fire.Parent == hit then
					hit:Destroy()
				end
			end
	
		else
						script.Parent.Scan.BrickColor = BrickColor.new("Black")
			script.Parent.Scan.Error:Play()
			wait(0.15)
			script.Parent.Scan.BrickColor = BrickColor.new("Deep orange")
		end
	end
end)


while true do
	for i=1,30 do
		script.Parent.Scan.CFrame = script.Parent.Scan.CFrame - (script.Parent.Scan.Position - script.Parent.Des2.Position)/20
		wait()
	end
	for i=1,30 do
		script.Parent.Scan.CFrame = script.Parent.Scan.CFrame - (script.Parent.Scan.Position - script.Parent.Des1.Position)/20
		wait()
	end
end
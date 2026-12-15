script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("FreonBomb") == nil then
			local tag=Instance.new("StringValue")
			tag.Name="FreonBomb"
			
			tag.Value = hit.Material.Name
			tag.Parent = hit
			hit.Material = "Ice"
			local connection = hit.ChildAdded:connect(function(Child)
				if Child:IsA("Fire") then
					wait()
					Child:Destroy()
				end
			end)
			script.Parent.Upgrade.Freeze:Play()
		end
	end
end)
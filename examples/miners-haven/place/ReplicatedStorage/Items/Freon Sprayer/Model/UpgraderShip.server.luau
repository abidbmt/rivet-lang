script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and hit:FindFirstChild("Fire") then
		hit.Fire:Destroy()
	end
end)
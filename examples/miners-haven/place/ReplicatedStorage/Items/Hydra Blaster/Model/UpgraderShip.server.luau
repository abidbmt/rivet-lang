script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		for i=1,3 do
			
			if hit and hit:FindFirstChild("Cash") then
			
				hit.Cash.Value = hit.Cash.Value * 7
				hit.Reflectance = hit.Reflectance + 0.15
				
				local chance = math.random(1,10)
				
				if chance >=9 then -- One in five chance
					script.Parent.FirePart.Error:Play()
					script.Parent.FirePart.Explode:Play() -- Too much???
					
					local Explode = Instance.new("Explosion",workspace)
					Explode.BlastRadius = Explode.BlastRadius * 1.2
					Explode.Position = hit.Position
					wait()
					if chance == 10 then
						hit:Destroy()
					end
				else
					if hit:FindFirstChild("Fire") == nil then
						local fire = Instance.new("Fire",hit)
						wait(3)
						if fire ~= nil and fire.Parent == hit then
							hit:Destroy()
						end
					end
				end
			end
			wait()
		end
	end
end)
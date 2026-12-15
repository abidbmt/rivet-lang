wait()

function check()
	if not game.ServerStorage.NightTime.Value == true then
		for i,v in next,script.Parent.Lights:GetChildren() do
			if v:IsA"BasePart" then
				v.Material = Enum.Material.SmoothPlastic
				v.BrickColor = BrickColor.new("Black")
			end
			for _,l in next,v:GetChildren() do
				if l:IsA"Light" then
					l.Enabled = false
				end
			end
		end
	else
		for i,v in next,script.Parent.Lights:GetChildren() do
			if v:IsA"BasePart" then
				v.Material = Enum.Material.Neon
				v.BrickColor = BrickColor.new("Pink")
			end
			for _,l in next,v:GetChildren() do
				if l:IsA"Light" then
					l.Enabled = true
				end
			end
		end	
	end
end

game.ServerStorage.NightTime.Changed:connect(check)
check()
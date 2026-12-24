-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local RunService = game:GetService("RunService")
local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}

local function rivet_is_Character(x: Instance?, class: boolean?)
	if x == nil or class ~= false and not x:IsA("Model") then
		return nil, nil, nil
	end

	local c1 = x:FindFirstChild("Humanoid")

	if c1 == nil or not c1:IsA("Humanoid") then
		return nil, nil, nil
	end

	local c2 = x:FindFirstChild("HumanoidRootPart")

	if c2 == nil or not c2:IsA("BasePart") then
		return nil, nil, nil
	end

	return x, c1, c2
end

Players.PlayerAdded:Connect(rivet_thread("`on` at until-body.rivet:3", function(player)
	rivet_until(player.CharacterAdded:Connect(rivet_thread("`on` at until-body.rivet:4", function(body)
		local character, _1, _2 = rivet_is_Character(body, false)

		if character == nil then
			return
		end

		local root = _2
		local carrying = rivet_life(body)

		rivet_until(RunService.Heartbeat:Connect(rivet_thread("`on` at until-body.rivet:9", @native function()
			local character_Humanoid = rivet_child_sure(character, "Humanoid")
			character_Humanoid.Health += 1
		end, true)), character)

		rivet_until(task.delay(3, rivet_thread("`after` at until-body.rivet:13", function()
			rivet_logs:Output("{player.Name} still standing", { ["player.Name"] = player.Name })
		end, true)), root)

		carrying:Connect(rivet_thread("`on` at until-body.rivet:17", function()
			rivet_logs:Output("{player.Name} put it down", { ["player.Name"] = player.Name })
		end, true))
	end, true)), player)
end, true))

rivet_live.spawned():Connect(rivet_thread("`on` at until-body.rivet:23", function(player, character, life)
	local glow = Instance.new("Highlight")
	glow.Parent = character

	rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at until-body.rivet:26", @native function()
		local character_Humanoid_ = rivet_child_sure(character, "Humanoid")
		character_Humanoid_.Health += 1
	end, true)), life)

	rivet_tie(task.delay(3, rivet_thread("`after` at until-body.rivet:30", function()
		rivet_logs:Output("{player.Name} still standing", { ["player.Name"] = player.Name })
	end, true)), life)

	life:Connect(rivet_thread("`on` at until-body.rivet:34", function()
		glow.FillColor = Color3.new(0.4, 0.4, 0.4)
	end, true))
end, true))

-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_kids_Chest__Base = {"BasePart", "Hinge", "Attachment"}
local rivet_kids_Chest = {"Model", "Lid", "BasePart", "Base", rivet_kids_Chest__Base}

local function root_of(player)
	local it_
	local it = rivet_as_kids(player.Character, rivet_kids_Character, false)

	if it ~= nil then
		it_ = rivet_child_sure(it, "HumanoidRootPart")
	else
		it_ = nil
	end

	if it_ ~= nil then
		return it_.Position
	else
		return nil
	end
end

local function fill(chest, parts: number)
	task.delay(0.2, rivet_thread("`after` at children-wait.rivet:18", function()
		do
			local _1 = Instance.new("Part")
			_1.Name = "Lid"
			_1.Parent = chest
		end
	end, true))

	if parts > 1 then
		task.delay(0.4, rivet_thread("`after` at children-wait.rivet:23", function()
			local part = Instance.new("Part")
			part.Name = "Base"

			do
				do
					local _2 = Instance.new("Attachment")
					_2.Name = "Hinge"
					_2.Parent = part
				end
			end

			part.Parent = chest
		end, true))
	end
end

task.spawn(rivet_thread("`spawn` at children-wait.rivet:31", function()
	local whole = Instance.new("Model")
	whole.Name = "Whole"
	whole.Parent = workspace
	fill(whole, 2)
	local chest = rivet_wait_kids(whole, nil, rivet_kids_Chest, "children-wait.rivet:34")

	if chest == nil then
		return
	end

	rivet_logs:Output("whole: {chest.Lid.Name} {chest.Base.Hinge.Name}", { ["chest.Lid.Name"] = rivet_child_sure(chest, "Lid").Name, ["chest.Base.Hinge.Name"] = rivet_child_sure(rivet_child_sure(chest, "Base"), "Hinge").Name })

	task.delay(0.3, rivet_thread("`after` at children-wait.rivet:37", function()
		do
			local _3 = Instance.new("PointLight")
			_3.Name = "Glow"
			_3.Parent = chest
		end
	end, true))

	local glow = rivet_wait_kids(chest, "Glow", "PointLight", "children-wait.rivet:41")

	if glow == nil then
		return
	end

	rivet_logs:Output("glow: {glow.Name}", { ["glow.Name"] = glow.Name })
	local gone = Instance.new("Model")
	gone.Name = "Gone"
	gone.Parent = workspace
	fill(gone, 1)

	task.delay(1, rivet_thread("`after` at children-wait.rivet:46", function()
		gone:Destroy()
	end, true))

	local never = rivet_wait_kids(gone, nil, rivet_kids_Chest, "children-wait.rivet:50")

	if never ~= nil then
		rivet_logs:Output("gone: {never.Name}", { ["never.Name"] = never.Name })
	else
		print("gone: nil")
	end

	local slow = Instance.new("Model")
	slow.Name = "Slow"
	slow.Parent = workspace
	fill(slow, 1)

	task.delay(6, rivet_thread("`after` at children-wait.rivet:59", function()
		local part_ = Instance.new("Part")
		part_.Name = "Base"

		do
			do
				local _4 = Instance.new("Attachment")
				_4.Name = "Hinge"
				_4.Parent = part_
			end
		end

		part_.Parent = slow
	end, true))

	local late = rivet_wait_kids(slow, nil, rivet_kids_Chest, "children-wait.rivet:65")

	if late == nil then
		return
	end

	rivet_logs:Output("slow: {late.Name}", { ["late.Name"] = late.Name })
	local body = Instance.new("Model")
	body.Name = "Body"
	body.Parent = workspace

	task.delay(0.1, rivet_thread("`after` at children-wait.rivet:69", function()
		do
			local _5 = Instance.new("Humanoid")
			_5.Parent = body
		end

		do
			local _6 = Instance.new("Part")
			_6.Name = "HumanoidRootPart"
			_6.Parent = body
		end
	end, true))

	local character = rivet_wait_kids(body, nil, rivet_kids_Character, "children-wait.rivet:74")

	if character == nil then
		return
	end

	rivet_logs:Output("character: {character.Humanoid.Health} {character.Head == nil}", { ["character.Humanoid.Health"] = rivet_child_sure(character, "Humanoid").Health, ["character.Head == nil"] = tostring(rivet_child(character, "Head", "BasePart") == nil) })
end))

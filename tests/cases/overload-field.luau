-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function light(part, lamp: {any})
	part.BrickColor = BrickColor.new(lamp.color)
	part.Transparency = lamp.level / 10
end

workspace.ChildAdded:Connect(rivet_thread("`on` at overload-field.rivet:12", function(child)
	local part = child

	if not part:IsA("BasePart") then
		part = nil
	end

	if part == nil then
		return
	end

	light(part, {color = "Really red", level = 3})
end, true))

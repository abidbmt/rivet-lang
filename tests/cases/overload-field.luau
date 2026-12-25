-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function light(part, lamp: {any})
	part.BrickColor = BrickColor.new(lamp[1])
	part.Transparency = lamp[2] / 10
end

workspace.ChildAdded:Connect(rivet_thread("`on` at overload-field.rivet:12", function(child)
	local part = child

	if not part:IsA("BasePart") then
		part = nil
	end

	if part == nil then
		return
	end

	light(part, {"Really red", 3})
end, true))

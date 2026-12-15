function TransformModel(objects, center, new, recurse)
	-- void TransformModel (table parts, CFrame center, CFrame new_center [, bool recurse ] )
	for _,object in pairs(objects) do
		if object:IsA("BasePart") then
			object.CFrame = new:toWorldSpace(center:toObjectSpace(object.CFrame))
		end
		if recurse then
			TransformModel(object:GetChildren(), center, new, true)
		end
	end
end

return TransformModel

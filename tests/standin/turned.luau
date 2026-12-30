-- What an attachment tells of when it is turned or moved by each of its many names, from each of these ways to each.
local ways = {
	{ "none", CFrame.identity }, { "yaw", CFrame.Angles(0, 1.2, 0) }, { "pitch", CFrame.Angles(0.5, 0, 0) },
	{ "roll", CFrame.Angles(0, 0, 0.7) }, { "moved", CFrame.new(1, 2, 3) },
	{ "all", CFrame.new(3, 2, 1) * CFrame.Angles(0.3, 0.6, 0.9) }, { "quarter", CFrame.Angles(0, math.pi / 2, 0) },
}
local names = { "Position", "Orientation", "CFrame", "Axis", "SecondaryAxis" }
local function heard(under: CFrame, from: CFrame, change: (any) -> ()): string
	local part = Instance.new("Part")
	part.Anchored, part.CFrame, part.Parent = true, under, workspace
	local a = Instance.new("Attachment")
	a.CFrame, a.Parent = from, part
	task.wait()
	local told = {}
	a.Changed:Connect(function(name) table.insert(told, name) end)
	change(a)
	task.wait()
	part:Destroy()
	return table.concat(told, " ")
end
for _, where in { { "at zero", CFrame.identity }, { "elsewhere", CFrame.new(5, 6, 7) * CFrame.Angles(0.1, 0.2, 0.3) } } do
	for _, name in names do
		for _, by in { name, `World{name}` } do
			for _, from in ways do
				for _, to in ways do
					ask(`{where[1]}, {by}, {from[1]} to {to[1]}`, function()
						return heard(where[2], from[2], function(a)
							local other = Instance.new("Attachment")
							other.CFrame, other.Parent = to[2], a.Parent;
							a[by] = (other :: any)[by]
						end)
					end)
				end
				ask(`{where[1]}, {by}, {from[1]} put back`, function()
					return heard(where[2], from[2], function(a) a:ResetPropertyToDefault(by) end)
				end)
			end
		end
	end
end
-- And where that leaves it, to the last bit, set twice to the same.
local function bits(at: CFrame): string
	local out = { at:GetComponents() } :: { any }
	for k, n in out do
		out[k] = string.format("%08x", (string.unpack("<I4", string.pack("<f", n))))
	end
	return table.concat(out, " ")
end
local rng = Random.new(4)
local function n(most: number): number return rng:NextNumber(-most, most) end
local under = Instance.new("Part")
under.Anchored, under.CFrame, under.Parent = true, CFrame.new(5, 6, 7) * CFrame.Angles(0.1, 0.2, 0.3), workspace
for _, name in names do
	for _, by in { name, `World{name}` } do
		for k = 1, 20 do
			local a = Instance.new("Attachment") :: any
			a.CFrame, a.Parent = CFrame.new(n(3), n(3), n(3)) * CFrame.Angles(n(3), n(3), n(3)), under
			a[by] = if name == "CFrame" then CFrame.new(n(3), n(3), n(3)) * CFrame.Angles(n(3), n(3), n(3)) else Vector3.new(n(170), n(170), n(170))
			ask(`{by} {k}, its bits`, function() return bits(a.CFrame) end)
			ask(`{by} {k}, its bits as it is set to what it reads as`, function() a[by] = a[by]; return bits(a.CFrame) end)
		end
	end
end
for _, by in { "Orientation", "Rotation" } do
	for k = 1, 20 do
		ask(`a part's {by} {k}, its bits`, function()
			local part = Instance.new("Part") :: any
			part[by] = Vector3.new(n(170), n(170), n(170))
			return bits(part.CFrame)
		end)
	end
end

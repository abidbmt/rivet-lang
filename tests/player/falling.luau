-- Parts that fall freely on a player's own machine, every frame: the same as `held.luau` asks a server.
-- `say(key, value)` takes each part's start and then, as numbers of 32 bits, its speed and place after each frame.
return function(say)
	local RunService = game:GetService("RunService")
	local N, FRAMES = 60, 120
	local r = Random.new(31)
	local parts, frames = {}, table.create(FRAMES)
	for i = 1, N do
		local p = Instance.new("Part")
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.Size = Vector3.new(0.2 * 80 ^ r:NextNumber(), 0.2 * 80 ^ r:NextNumber(), 0.2 * 80 ^ r:NextNumber())
		p.CustomPhysicalProperties = PhysicalProperties.new(0.05 * 1000 ^ r:NextNumber(), 0.3, 0.5)
		p.Position = Vector3.new(r:NextNumber(-300, 300), r:NextNumber(2000, 6000), r:NextNumber(-300, 300))
		p.AssemblyLinearVelocity = if i % 4 == 0 then Vector3.zero else r:NextUnitVector() * 600 ^ r:NextNumber()
		if i == 1 then p.Size = Vector3.one * 0.3 p.AssemblyLinearVelocity = Vector3.new(500, 0, 0) end
		parts[i] = p
		local s, v, at = p.Size, p.AssemblyLinearVelocity, p.Position
		say(`fall start {i}`, `{s.X} {s.Y} {s.Z} {v.X} {v.Y} {v.Z} {at.X} {at.Y} {at.Z} {p.CurrentPhysicalProperties.Density} {p.Mass}`)
	end
	say("fall gravity", `{workspace.Gravity} {version()}`)
	local b = buffer.create(N * FRAMES * 24)
	local frame = 0
	for _, p in parts do p.Parent = workspace end
	local heard = RunService.PostSimulation:Connect(function(dt)
		frame += 1
		if frame > FRAMES then return end
		frames[frame] = `{dt}`
		for i, p in parts do
			local at = ((i - 1) * FRAMES + frame - 1) * 24
			local v, x = p.AssemblyLinearVelocity, p.Position
			buffer.writef32(b, at, v.X) buffer.writef32(b, at + 4, v.Y) buffer.writef32(b, at + 8, v.Z)
			buffer.writef32(b, at + 12, x.X) buffer.writef32(b, at + 16, x.Y) buffer.writef32(b, at + 20, x.Z)
		end
	end)
	repeat task.wait() until frame > FRAMES
	heard:Disconnect()
	say("fall frames", table.concat(frames, " "))
	for i, p in parts do
		local out = table.create(FRAMES * 6)
		for k = 0, FRAMES * 6 - 1 do out[k + 1] = string.format("%08x", buffer.readu32(b, (i - 1) * FRAMES * 24 + k * 4)) end
		say(`fall part {i}`, table.concat(out))
		p:Destroy()
	end
end

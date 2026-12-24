-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
Players.CharacterAutoLoads = false
local tries: number = 0

for i = 1, 20 do
	do
		local _1 = Instance.new("Part")
		_1.Name = "Rock"
		_1.Position = Vector3.new(i * 100, 0, 0)
		_1.Anchored = true
		_1.Parent = workspace
	end
end

while true do
	task.wait(1)
	tries += 1

	if tries > 3 then
		break
	end
end

task.spawn(rivet_thread("`spawn` at slips-world.rivet:20", @native function()
	while true do
		task.wait(tries)
		tries += 1
	end
end))

while true do
	task.wait(5)
	rivet_logs:Output("{tries} tries", { tries = tries })
end

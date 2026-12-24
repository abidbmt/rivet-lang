-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function Instance_label(self)
	return self.ClassName .. " " .. self.Name
end

local function Folder_tick(self, times: number, shown, life)
	task.spawn(rivet_tie(coroutine.create(rivet_thread("`spawn` at impl-class.rivet:10", @native function()
		local n: number = 0

		while n < times do
			n += 1
			rivet_run(shown, n)
			task.wait(0.5)
		end
	end)), life))
end

local arena = Instance.new("Folder")
arena.Name = "Arena"
arena.Parent = workspace
print(Instance_label(arena))

local _1 = rivet_thread("`tick` at impl-class.rivet:25", function(n: number)
	rivet_logs:Output("tick {n}", { n = n })
end, true)

Folder_tick(arena, 5, _1, rivet_life(arena))

task.spawn(rivet_thread("`spawn` at impl-class.rivet:29", function()
	task.wait(1.2)
	arena:Destroy()
	print("gone")
end))

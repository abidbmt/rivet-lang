-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local RunService = game:GetService("RunService")
local function light_up(lamp, lit)
	local glow = Instance.new("PointLight")
	glow.Parent = lamp

	rivet_tie(RunService.Heartbeat:Connect(rivet_thread("`on` at made-until-by-hand.rivet:5", @native function()
		glow.Brightness = 1 + math.sin(os.clock() * 4)
	end, true)), lit)

	lit:Connect(rivet_thread("`on` at made-until-by-hand.rivet:9", function()
		glow:Destroy()
	end, true))
end

local function mark(body, round)
	local spark = Instance.new("Sparkles")
	spark.Parent = body

	round:Connect(rivet_thread("`on` at made-until-by-hand.rivet:17", function()
		print("round over")
		spark:Destroy()
	end, true))
end

local lamp = Instance.new("Model")
lamp.Parent = workspace
local lit = setmetatable({ a = false, b = false, items = false, up = false }, rivet_lives)
light_up(lamp, lit)
mark(lamp, lit)
rivet_life_end(lit)

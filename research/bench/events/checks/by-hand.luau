--!strict
-- By hand, a list: game 21's `gathered`, typed by the game.
-- events-checks.py makes two slips in copies.
type Handler = (bee: Model, flower: Part, nectar: number) -> ()

local gathered: { Handler } = {}

local function fire(bee: Model, flower: Part, nectar: number)
	for _, handler in gathered do
		handler(bee, flower, nectar)
	end
end

local function connect(handler: Handler)
	table.insert(gathered, handler)
end

local total = 0

connect(function(bee, flower, nectar)
	total += nectar
end)

fire(Instance.new("Model"), Instance.new("Part"), 5)

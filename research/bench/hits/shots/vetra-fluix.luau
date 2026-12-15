-- STAND-IN for the Fluix pool Vetra requires from its author's game
-- (game.ReplicatedStorage.Shared.Modules.Utilities.Fluix), which its repository doesn't hold:
-- a list of free objects, made by `Factory` when empty, `Reset` as each comes back.
local Fluix = {}
Fluix.__index = Fluix

function Fluix.new(config)
	return setmetatable({ config = config, free = {}, out = 0 }, Fluix)
end

function Fluix:Acquire(init)
	local object = table.remove(self.free) or self.config.Factory()
	self.out += 1
	if init then
		init(object)
	end
	return object
end

function Fluix:Release(object)
	if self.config.Reset then
		self.config.Reset(object)
	end
	self.out -= 1
	if #self.free < (self.config.MaxSize or math.huge) then
		table.insert(self.free, object)
	end
end

function Fluix:Seed(count)
	for _ = 1, count do
		table.insert(self.free, self.config.Factory())
	end
end

function Fluix:GetStats()
	return { Free = #self.free, InUse = self.out }
end

function Fluix:Destroy()
	table.clear(self.free)
end

return Fluix

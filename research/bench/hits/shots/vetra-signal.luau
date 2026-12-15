-- STAND-IN for the Signal Vetra requires from its author's game
-- (game.ReplicatedStorage.Shared.Modules.Utilities.Signal), which its repository doesn't hold:
-- as little as Vetra calls, each handler called at once.
local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ handlers = {} }, Signal)
end

function Signal:Connect(f)
	local handlers = self.handlers
	table.insert(handlers, f)
	return {
		Connected = true,
		Disconnect = function(connection)
			connection.Connected = false
			local i = table.find(handlers, f)
			if i then
				table.remove(handlers, i)
			end
		end,
	}
end

function Signal:HasListeners()
	return #self.handlers > 0
end

function Signal:Fire(...)
	for _, f in self.handlers do
		f(...)
	end
end

Signal.FireSync = Signal.Fire

function Signal:DisconnectAll()
	table.clear(self.handlers)
end

Signal.Destroy = Signal.DisconnectAll

return Signal

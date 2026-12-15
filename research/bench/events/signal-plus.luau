-- signal-plus (@rbxts/signal-plus 1.0.0-beta.4, rbxts-libraries, MIT), from Luau: its
-- package.json's main, src/Signal, required where npm installs it. TypeScript itself refuses the
-- import: the package has no src/Signal/index.d.ts, which its package.json names as its types. The
-- module re-exports robloxiandemo/signal 0.1.9, whose README names each signal: `new
-- Signal("Local_Signal")`. Its Wait polls once a frame, so it is asked, not timed.
return function(Packages)
	local Signal = require(game:GetService("ReplicatedStorage").node_modules["@rbxts"]["signal-plus"].src.Signal)
	local made = 0
	return {
		make = function()
			made += 1
			return Signal.new(`gathered{made}`)
		end,
		on = function(e, f)
			return e:Connect(f)
		end,
		off = function(_, c)
			c:Disconnect()
		end,
		fire = function(e, ...)
			e:Fire(...)
		end,
		ask_wait = function(e)
			return e:Wait()
		end,
		once = function(e, f)
			return e:ConnectOnce(f)
		end,
	}
end

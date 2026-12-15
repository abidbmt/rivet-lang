-- Echo: on the client, a pool of voices, the swish an element in a root of its own, played by
-- firing its signal, as Echo's README does. The root plays in 2D, named "Axe": a root on the axe
-- itself asks each frame whether the axe is still in `game`, which the stand-in's game, a table,
-- cannot answer for a real Instance.
return function(ctx)
	ctx.client(true)
	ctx.real_folders()
	local Echo = require(ctx.Packages.Echo)
	Echo.configure({
		mode = "Legacy",
		-- A Sound never ends on a Luau execution task's server, so a voice never comes back to the
		-- pool: the pool holds a voice for every swish of the run, so each play takes a free one,
		-- as on a client, where a 0.65 s swish every 0.3 s keeps three at most.
		cache = { Legacy = { initial = 1024 } },
	})

	local function Swish(): any
		local ref = Echo.createRef()
		Echo.createSignal("Axe/Swish", function()
			local handle = ref.current
			if handle then
				handle:play()
			end
		end)
		return Echo.createElement("Sound", {
			Name = "Swish",
			SoundId = ctx.SWISH,
			ref = ref,
		})
	end
	Echo:root("Axe", Echo.createElement(Swish))

	return function()
		Echo.useSignal("Axe/Swish")
	end
end

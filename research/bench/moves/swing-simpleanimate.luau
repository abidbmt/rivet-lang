-- SimpleAnimate: the character's controller, with the slash as an action, as its quick start does.
-- The id is the number alone, as its own default animations write it: the library puts
-- "rbxassetid://" before it, so the "rbxassetid://..." its guide writes is an invalid id.
return function(ctx)
	local SimpleAnimate = require(ctx.Packages.SimpleAnimate)
	local controller = SimpleAnimate.new(ctx.character, true)
	controller.Action:CreateAction("chop", {
		{ id = ctx.CHOP, weight = 10, speed = 1, fadeTime = 0.1 },
	})

	return function()
		controller.Action:PlayAction("chop")
	end
end

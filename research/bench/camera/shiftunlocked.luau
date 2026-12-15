-- ShiftUnlocked's camera (Yiannis123Git, 2.2.0), as its Setup page starts it, with the mouse locked.
return function(ctx)
	ctx.start_player_module()
	local ShiftUnlocked = require(ctx.Packages.ShiftUnlocked)
	local camera = ShiftUnlocked.new()
	camera.MouseLocked = true
	camera:SetEnabled(true)
end

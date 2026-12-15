-- Roblox's own camera, locked in first person: a game sets the player's CameraMode.
return function(ctx)
	ctx.player.CameraMode = Enum.CameraMode.LockFirstPerson
	ctx.start_player_module()
end

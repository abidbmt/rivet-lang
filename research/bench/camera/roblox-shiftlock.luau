-- Roblox's own camera with shift lock, which only the player turns on: Shift Lock Switch in
-- Roblox's settings, then Shift. A game can allow it (StarterPlayer.EnableMouseLockOption, on by
-- default), not turn it on.
return function(ctx)
	ctx.setting("ControlMode", Enum.ControlMode.MouseLockSwitch)
	ctx.start_player_module()
	ctx.frame()
	ctx.key(Enum.KeyCode.LeftShift, true)
	ctx.frame()
	ctx.key(Enum.KeyCode.LeftShift, false)
end

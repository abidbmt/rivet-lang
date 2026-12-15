-- Animations (wrello): the server's module, the slash named in its AnimationIds module under a
-- rig type of the game's, the character registered as that type and its tracks loaded, as its
-- README does (PlayTrack asks for a loaded track).
return function(ctx)
	local Animations = require(ctx.Packages.Animations.Package.AnimationsServer)
	Animations:Init({
		AutoRegisterPlayers = false,
		BootstrapDepsFolder = ctx.Packages.AnimationsDeps,
	})
	Animations:Register(ctx.character, "Woodcutter")
	Animations:LoadAllTracks(ctx.character)

	return function()
		Animations:PlayTrack(ctx.character, "chop", 0.1)
	end
end

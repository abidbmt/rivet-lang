-- reel: the walk loaded once, each character's rig read once, bound and prepared as its README's
-- playback example does, solved each frame and written to the joints.
return function(ctx)
	local reel = require(ctx.Packages.reel)
	local asset = reel.animation.load_keyframe_sequence(ctx.sequence)
	local rigs, states, prepared = {}, {}, {}
	-- reel asks for kinematic AnimationConstraints; a joint that is not is made one, and counted.
	local made = 0
	for i, character in ctx.rigs do
		for _, joint in ctx.joints(character) do
			if joint:IsA("AnimationConstraint") and not joint.IsKinematic then
				joint.IsKinematic = true
				made += 1
			end
		end
		local rig = reel.rig.load_rig(character)
		local binding = reel.animation.bind_animation(asset, rig.desc)
		states[i] = { binding = binding, time_position = 0, weight = 1, priority = nil }
		prepared[i] = reel.solver.prepare_tracks({ { asset = asset, state = states[i] } })
		rigs[i] = rig
	end
	ctx.probe("joints made kinematic for reel", made)
	local time = 0

	local function step(dt: number)
		time = (time + dt) % asset.length
		for i, rig in rigs do
			states[i].time_position = time
			reel.solver.solve_prepared(rig, prepared[i])
			for index, motor in rig.motors do
				motor.Transform = rig.transforms[index]
			end
		end
	end

	local function pose(i: number): { [string]: CFrame }
		local out = {}
		for name, joint in ctx.joints(ctx.rigs[i]) do
			out[name] = joint.Transform
		end
		return out
	end

	return step, pose
end

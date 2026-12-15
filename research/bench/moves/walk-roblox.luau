-- Roblox's Animator: each character's Animator plays the walk, looped, and steps a frame.
-- Roblox steps its Animators itself in a game; a Luau execution task's server does not, so the
-- bench calls Animator:StepAnimations, which is that step, Roblox's own code.
return function(ctx)
	local walk = Instance.new("Animation")
	walk.AnimationId = `rbxassetid://{ctx.WALK}`
	local animators, tracks = {}, {}
	for i, rig in ctx.rigs do
		animators[i] = rig:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
		tracks[i] = animators[i]:LoadAnimation(walk)
		tracks[i].Looped = true
	end
	for _, track in tracks do
		while track.Length == 0 do
			task.wait()
		end
		track:Play(0)
	end

	local function step(dt: number)
		for _, animator in animators do
			animator:StepAnimations(dt)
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

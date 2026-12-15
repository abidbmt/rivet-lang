-- crunchyroll: each character described once by its joints, the walk loaded from the
-- KeyframeSequence Roblox's AnimationClipProvider gives, solved each frame at the time it is at,
-- the joints written as its README's player does (Transform = the solved pose). Its result is the
-- limbs' CFrames in the world too, which it works out each frame unless told to skip them.
return function(ctx)
	local crunchyroll = require(ctx.Packages.crunchyroll)

	-- A character as crunchyroll describes one: each joint's C0 and C1 from Roblox's R15 joints,
	-- by the name of the part it moves, under the part it hangs from.
	local function describe(rig: Model)
		local nodes = { HumanoidRootPart = { name = "HumanoidRootPart", c0 = CFrame.identity, c1 = CFrame.identity, children = {} } }
		local under = {}
		for name, joint in ctx.joints(rig) do
			local part0, c0, c1
			if joint:IsA("Motor6D") then
				part0, c0, c1 = joint.Part0, joint.C0, joint.C1
			else
				part0, c0, c1 = joint.Attachment0.Parent, joint.Attachment0.CFrame, joint.Attachment1.CFrame
			end
			nodes[name] = nodes[name] or { name = name, children = {} }
			nodes[name].c0, nodes[name].c1 = c0, c1
			under[name] = part0.Name
		end
		for name, parent in under do
			nodes[parent] = nodes[parent] or { name = parent, c0 = CFrame.identity, c1 = CFrame.identity, children = {} }
			table.insert(nodes[parent].children, nodes[name])
		end
		return nodes.HumanoidRootPart
	end

	local rigs, joints = {}, {}
	local asset
	for i, rig in ctx.rigs do
		rigs[i] = crunchyroll.create_rig(describe(rig))
		joints[i] = ctx.joints(rig)
		asset = asset or crunchyroll.load_keyframe_sequence(ctx.sequence, rigs[i])
	end
	local roots = {}
	for i, rig in ctx.rigs do
		roots[i] = rig:FindFirstChild("HumanoidRootPart").CFrame
	end
	local time = 0
	local playing = { [asset] = { priority = 1, start_fade_time = 0, stop_fade_time = 0, weight = 1, alpha = 0 } }

	local function transform(rig, index: number): CFrame
		local t = rig.limb_transforms[index]
		local p, q = t.position, t.quat_vector
		return CFrame.new(p.x, p.y, p.z, q.x, q.y, q.z, t.quat_scalar)
	end

	local function step(dt: number)
		time = (time + dt) % asset.length
		playing[asset].alpha = time / asset.length
		for i, rig in rigs do
			crunchyroll.solve_animation(rig, playing, roots[i])
			local js = joints[i]
			for index, limb in rig.limbs do
				local joint = js[limb.name]
				if joint then
					joint.Transform = transform(rig, index)
				end
			end
		end
	end

	local function pose(i: number): { [string]: CFrame }
		local out = {}
		for name, joint in joints[i] do
			out[name] = joint.Transform
		end
		return out
	end

	return step, pose
end

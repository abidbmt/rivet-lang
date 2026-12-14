-- The play: what reaches the damage manager over ten seconds, the same for the original and the port. Read
-- after roblox.luau, world.luau and the program. The clock moves a tenth of a second a frame; at each frame
-- the waits that are due go on, then the frame's events fire, then the handlers they queued run, deferred.
-- A client's hit comes in through the playerRequest_damageEntity remote; a monster's through the bindable
-- the monster manager fires; an animation through the bindable Vesteria's animation module fires.

local net = ReplicatedStorage.network
local P = Players
local W = workspace.entityManifestCollection
local function hit(player, target, sourceType, sourceId, sourceTag, guid)
	print(`  {player.Name} hits {target.Name} ({sourceType} {sourceId} {sourceTag} {guid})`)
	net.playerRequest_damageEntity.OnServerEvent:Fire(player, target, target.Position, sourceType, sourceId, sourceTag, guid)
end
local function monster(player, m, attack)
	net.playerRequest_damageEntity_server:Fire(player, m, player.Character.PrimaryPart.Position, "monster", attack)
end
local function anim(player, sequence, name, executionData)
	net.playerAnimationReplicated:Fire(player, sequence, name, executionData or {})
end
-- What a client sends with a bow's shot. A Rivet field can't be named `cast-origin`, so the same table
-- also carries each value under a name the port can declare (README, "Where Rivet hurt", hyphen-keys).
local function shot(origin, target, charge)
	return { ["cast-origin"] = origin, castOrigin = origin, ["mouse-world-position"] = target,
		mouseWorldPosition = target, bowChargeTime = charge, canceled = false }
end
local ann, bo, cy = P.Ann, P.Bo, P.Cy
local annBox, boBox, cyBox = ann.Character.PrimaryPart, bo.Character.PrimaryPart, cy.Character.PrimaryPart
local goblin, spider, ogre = W.Goblin, W.Spider, W.Ogre

local script = {
	[5] = function() anim(ann, "swordAnimations", "strike1") end,
	[6] = function() hit(ann, goblin, "equipment", nil, nil, nil) end,
	[8] = function() anim(ann, "swordAnimations", "strike2") end,
	[11] = function() anim(ann, "swordAnimations", "strike3") end,
	[12] = function() hit(ann, goblin, "equipment", nil, nil, nil) end,       -- the third slash
	[13] = function() anim(ann, "swordAnimations", "strike2") end,           -- not after a third: refused
	[15] = function() monster(ann, goblin, "slash") end,
	[17] = function() monster(ann, spider, "spit") end,                      -- the spider's own damage
	[20] = function() anim(bo, "bowAnimations", "stretching_bow") end,
	[30] = function() anim(bo, "bowAnimations", "firing_bow", shot(boBox.Position, spider.Position, 1)) end,
	[32] = function() hit(bo, spider, "equipment", nil, nil, "bo-shot-1") end,
	[33] = function() hit(bo, spider, "equipment", nil, "ranger stance", "bo-shot-1") end,   -- a second hit of one shot
	[34] = function() hit(bo, spider, "equipment", nil, "ranger stance", "bo-shot-2") end,
	[40] = function() hit(cy, boBox, "ability", 9, "fireball", "cy-fire-1") end,
	[43] = function() hit(cy, boBox, "ability", 9, "fireball", "cy-fire-2") end,           -- too fast
	[45] = function() hit(ann, goblin, "ability", 5, "spin", "ann-whirl-1") end,
	[46] = function() hit(ann, goblin, "ability", 5, "spin", "ann-whirl-2") end,           -- past its lockout
	[47] = function() hit(ann, goblin, "ability", 5, "kick", "ann-whirl-1") end,           -- a tag it doesn't know
	[48] = function() hit(ann, cyBox, "equipment", nil, nil, nil) end,                       -- can't hit Cy
	[49] = function() hit(ann, goblin, "ability", 5, "spin", "nope") end,                  -- no such cast
	[50] = function() hit(cy, goblin, "equipment", nil, "magic-ball", nil) end,             -- no ball was shot
	[51] = function() hit(cy, goblin, "equipment", nil, nil, nil) end,
	[55] = function() monster(bo, ogre, "smash") end,
	[56] = function() monster(bo, ogre, "smash") end,
	[60] = function()
		for i = 3, 8 do hit(bo, annBox, "equipment", nil, nil, `bo-shot-{i}`) end
	end,
	[70] = function() hit(bo, annBox, "equipment", nil, nil, "bo-shot-9") end,              -- after Ann fell
	[81] = function() hit(bo, spider, "equipment", nil, nil, "bo-shot-10") end,             -- arrows too old
	[85] = function()
		print("  Bo leaves")
		Players.PlayerRemoving:Fire(bo)
	end,
}

resume_deferred()
for frame = 1, 100 do
	clock = frame / 10
	wake_due()
	resume_deferred()
	local f = script[frame]
	if f then
		print(`{string.format("%.1f", clock)}:`)
		f()
		resume_deferred()
	end
end
local function health(i) return string.format("%.10g", i.health.Value) end
print(`end: Ann {health(annBox)}, Bo {health(boBox)}, Cy {health(cyBox)}, Goblin {health(goblin)}, Spider {health(spider)}, Ogre {health(ogre)}`)

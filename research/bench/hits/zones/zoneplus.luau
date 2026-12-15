-- ZonePlus 3.2.0 (ForeverHD's, as @rbxts/zone-plus holds it: Scyfren/rbxts-zone-plus, ISC): a
-- Zone of the part, each body tracked as an item, `itemEntered` and `itemExited`, at its
-- defaults (accuracy High, a check each 0.1 s; detection Centre, the root).
return function(world, Packages)
	local ZonePlus = require(Packages.ZonePlus)
	return {
		watch = function(part, bodies, came, went)
			local zone = ZonePlus.Zone.new(part)
			for _, body in bodies do
				zone:trackItem(body)
			end
			zone.itemEntered:Connect(came)
			zone.itemExited:Connect(went)
			return function()
				zone:destroy()
			end
		end,
	}
end

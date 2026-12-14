--!strict
-- The library is copied beside this file by classes.sh.
local petra = require("./petra")
type This = petra.This

local Fires = petra.trait("Fires", function(impl)
	impl.fire = petra.fn() :: (This) -> number
end)
local Gun = petra.struct(Fires)({ ammo = petra.prop() :: { ["$ field $"]: number } })({
	Fires = {
		fire = function(self): number
			self.ammo -= 1
			return self.ammo
		end,
	},
})
local gun = Gun({ ammo = 10 })
gun.fire()
gun.ammmo = 5
return gun

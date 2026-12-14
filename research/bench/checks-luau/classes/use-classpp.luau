--!strict
-- The library is copied beside this file by classes.sh, its requires of `script` as string requires.
local ClassPP = require("./ClassPP")
local Gun = ClassPP.class("Gun")({
	Public = {
		ammo = 10,
		fire = function(self): number
			self.ammo -= 1
			return self.ammo
		end,
	},
})
local gun = Gun.new()
gun.fire()
gun.ammmo = 5
return gun
